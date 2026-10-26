unit test_lazarusimport;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.create.plan, tyfpcode.create.builtin,
  tyfpcode.create.manifest,
  tyfpcode.create.lazarusimport, tyfpcode.core.documentstore,
  test_support;

type
  TLazarusImportTests = class(TTestCase)
  private
    FRoot: string;
    function SourceDir: string;
    function SourceSub(const AName: string): string;
    function StagingDir: string;
    function TargetDir: string;
    function ValidUnit(const AUnitName: string): RawByteString;
    function VarsOf(const ANames,
      AValues: array of string): TStringList;
    procedure WriteSource(const ABase, ARel: string;
      const ABytes: RawByteString);
    function CollectFiles(const ADir: string): TStringList;
    function PlanFileIndex(const APlan: TTyGenerationPlan;
      const ARel: string): Integer;
    function PlanHasFile(const APlan: TTyGenerationPlan;
      const ARel: string): Boolean;
    function HasViolation(const AValidation: TTyPlanValidation;
      const AReason, ATarget: string): Boolean;
    procedure BuildWildTemplate(const ABase: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure WildCorpusImportEmitsAResolvedPlan;
    procedure RefusedDescriptorsNeverImportSilently;
    procedure ExistingFileConflictRefusesWithoutADecision;
    procedure BinaryPassesThroughUndiffedAndNeverDiffedAsText;
    procedure NestedFilesSurviveTheWrapDespiteEngineRecurse;
    procedure UnknownVariablesRefuseNamingTheToken;
    procedure CaseOnlyTwinsRefuseAsCollision;
    procedure ScriptCarriersFollowTheImportedPolicy;
    procedure BinaryStepsOntoOpenDocumentsRefuseThroughTheCommitter;
    procedure ExportInventoryClassifiesIncludedAndExcluded;
    procedure ExportInventoryMissingSourceRefusesNamingPath;
    procedure ExportInventoryEmptyDirectoryYieldsEmptyLists;
    procedure ExportInventoryWalkWritesNothing;
    procedure ExportSubstitutionReplacesEveryOccurrence;
    procedure ExportSubstitutionEmptyProjectNameRefuses;
    procedure ExportSubstitutionWithoutNamePassesThrough;
    procedure ExportPathProjectFileLandsRenamed;
    procedure ExportPathNestedProjectFileKeepsDirectory;
    procedure ExportPathOtherFilePassesThrough;
    procedure ExportPathEmptyProjectNamePassesThrough;
    procedure ExportDependenciesRecordRequiresOntoPlan;
    procedure ExportDependenciesMissingLpkRefusesNamingPath;
    procedure ExportDependenciesEmptyRequiresRecordNothing;
    procedure ExportDependenciesMalformedLpkRefuses;
    procedure ExportPlanBuildsPreviewablePlan;
    procedure ExportPlanMissingSourceRefusesNamingPath;
    procedure ExportPlanEmptyProjectNameRefuses;
    procedure ExportPlanExcludedArtifactsStayOut;
    procedure ExportPlanLpkRequiresLandOnPlan;
    procedure ExportPlanMissingLpkRefuses;
    procedure ExportCommitWritesBuiltPlan;
    procedure ExportCommitRefusedActionWritesNothing;
    procedure ExportCommitNilPlanRefuses;
    procedure ExportOriginLandsWithIdSourceVersion;
    procedure ExportOriginHashesStagedBytes;
    procedure ExportOriginKeepsEmptyParametersWithPlanOrderPaths;
    procedure ExportCommitWritesOriginToStaging;
    procedure ImportStaleOriginReplacedByFreshOrigin;
    procedure ImportStaleOriginStaysOutOfPreview;
    procedure ImportSameBasenameElsewhereSurvives;
    procedure ImportOriginLandsWithIdSourceVersion;
    procedure ImportOriginHashesStagedBytes;
    procedure ImportOriginKeepsEmptyParametersWithPlanOrderPaths;
    procedure ImportCommitWritesOriginToStaging;
    procedure OriginDriftCleanAfterCommit;
    procedure OriginDriftNamesEditedFile;
    procedure OriginDriftNamesDeletedFile;
    procedure OriginDriftMissingWithoutOrigin;
  end;

implementation

uses
  StrUtils;

const
  WildIconBytes: RawByteString = 'ICON' + #0 + #$1A + 'tail-data';
  OldIconBytes: RawByteString = 'ICON' + #0 + #$1A + 'old-tail';
  NewIconBytes: RawByteString = 'ICON' + #0 + #$1A + 'new-tail';
  OldKeepText = 'unit keep;'#10'interface'#10'implementation'#10'end.'#10;
  OriginRelPath = '.tyfpcode' + PathDelim + 'template-origin.json';

procedure TLazarusImportTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-lazimport-');
end;

procedure TLazarusImportTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the lazarus import temp directory is removed: ' +
    FailedPath, Removed);
end;

function TLazarusImportTests.SourceDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'import';
end;

function TLazarusImportTests.SourceSub(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

function TLazarusImportTests.StagingDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'staging';
end;

function TLazarusImportTests.TargetDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'target';
end;

function TLazarusImportTests.ValidUnit(
  const AUnitName: string): RawByteString;
begin
  Result := 'unit ' + AUnitName + ';' + #10 + 'interface' + #10 +
    'uses Classes, SysUtils;' + #10 + 'implementation' + #10 +
    'end.' + #10;
end;

function TLazarusImportTests.VarsOf(const ANames,
  AValues: array of string): TStringList;
var
  Index: Integer;
begin
  Result := TStringList.Create;
  Result.NameValueSeparator := '=';
  Result.CaseSensitive := True;
  for Index := 0 to High(ANames) do
    Result.Values[ANames[Index]] := AValues[Index];
end;

procedure TLazarusImportTests.WriteSource(const ABase, ARel: string;
  const ABytes: RawByteString);
var
  Full: string;
begin
  Full := IncludeTrailingPathDelimiter(ABase) + ARel;
  AssertTrue('create the import source parent',
    ForceDirectories(ExtractFileDir(Full)));
  WriteTestFile(Full, ABytes);
end;

procedure CollectInto(const ADir, ARelBase: string; AList: TStringList);
var
  Entry: string;
  Info: TSearchRec;
  Rel: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile,
    Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(ADir) + Info.Name;
      if ARelBase = '' then
        Rel := Info.Name
      else
        Rel := ARelBase + PathDelim + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
        CollectInto(Entry, Rel, AList)
      else
        AList.Add(Rel);
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
end;

function TLazarusImportTests.CollectFiles(
  const ADir: string): TStringList;
begin
  Result := TStringList.Create;
  if DirectoryExists(ADir) then
    CollectInto(ADir, '', Result);
end;

function TLazarusImportTests.PlanFileIndex(
  const APlan: TTyGenerationPlan; const ARel: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to APlan.FileCount - 1 do
    if APlan.Files[Index].RelPath = ARel then
      Exit(Index);
  Result := -1;
end;

function TLazarusImportTests.PlanHasFile(
  const APlan: TTyGenerationPlan; const ARel: string): Boolean;
begin
  Result := PlanFileIndex(APlan, ARel) >= 0;
end;

function TLazarusImportTests.HasViolation(
  const AValidation: TTyPlanValidation; const AReason,
  ATarget: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(AValidation.Violations) do
    if AValidation.Violations[Index].Reason = AReason then
      if (ATarget = '') or
        (Pos(ATarget, AValidation.Violations[Index].Target) > 0) then
        Exit(True);
  Result := False;
end;

procedure TLazarusImportTests.BuildWildTemplate(const ABase: string);
begin
  WriteSource(ABase, 'project.ini',
    '[Project]' + #10 +
    'ProjectFile=example' + #10 +
    'Name=WrapDemo' + #10 +
    'Exclude=.xyz' + #10 +
    '[Variables]' + #10 +
    'GREETING=HelloDefault' + #10);
  WriteSource(ABase, 'description.txt',
    'Long catalog text for WrapDemo.' + #10);
  WriteSource(ABase, 'example.lpr',
    'program example;' + #10 +
    'begin' + #10 +
    '  WriteLn(''__GREETING__'');' + #10 +
    'end.' + #10);
  WriteSource(ABase, 'example.lpi',
    '<project name="__ProjName__">' + #10 +
    '  <note>__GREETING__</note>' + #10 +
    '</project>' + #10);
  WriteSource(ABase, 'extra' + PathDelim + 'extraunit.pas',
    'unit extraunit;' + #10 +
    'interface' + #10 +
    'uses Classes, SysUtils;' + #10 +
    'const Note = ''__GREETING__'';' + #10 +
    'implementation' + #10 +
    'end.' + #10);
  WriteSource(ABase, 'icon.ico', WildIconBytes);
  WriteSource(ABase, 'notes.bak', 'Remember __GREETING__' + #10);
  WriteSource(ABase, 'skipme.xyz', 'Frozen __GREETING__ token' + #10);
end;

procedure TLazarusImportTests.WildCorpusImportEmitsAResolvedPlan;
var
  Error: string;
  IconAt: Integer;
  Index: Integer;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Staged: TStringList;
  Stager: TTyPlanStager;
  Targets: TStringList;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
  Variables: TStringList;
  Wrapped: Boolean;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    Wrapped := Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error);
    AssertTrue('the wild template wraps: ' + Error, Wrapped);
    try
      AssertTrue('the wild import resolves', Plan.IsResolved);
      AssertEquals('the wild import names its template',
        'lazarus-import.WrapDemo', Plan.TemplateId);
      AssertEquals('the wild import carries the legacy version',
        LazarusImportTemplateVersion, Plan.TemplateVersion);
      AssertEquals('the wild import names its origin',
        TemplateSourceLazarusImport, Plan.Origin);
      AssertEquals('the wild import carries seven files with origin',
        7, Plan.FileCount);
      AssertEquals('the wild import carries two directories', 2,
        Plan.DirectoryCount);
      AssertTrue('the fresh origin lands on the wild plan',
        PlanHasFile(Plan, OriginRelPath));
      AssertTrue('the project file renames through ProjName',
        PlanHasFile(Plan, 'WrappedProj.lpr'));
      AssertTrue('the project info renames through ProjName',
        PlanHasFile(Plan, 'WrappedProj.lpi'));
      AssertTrue('the nested unit survives the wrap',
        PlanHasFile(Plan, 'extra' + PathDelim + 'extraunit.pas'));
      AssertTrue('the icon survives the wrap',
        PlanHasFile(Plan, 'icon.ico'));
      AssertTrue('the backup note survives the wrap',
        PlanHasFile(Plan, 'notes.bak'));
      AssertTrue('the excluded extension survives the wrap',
        PlanHasFile(Plan, 'skipme.xyz'));
      for Index := 0 to Plan.FileCount - 1 do
      begin
        AssertFalse('project.ini never reaches the plan',
          SameText(ExtractFileName(Plan.Files[Index].RelPath),
          'project.ini'));
        AssertFalse('description.txt never reaches the plan',
          SameText(ExtractFileName(Plan.Files[Index].RelPath),
          'description.txt'));
        AssertFalse('the example stem never survives renaming',
          Pos('example.', Plan.Files[Index].RelPath) = 1);
      end;
      IconAt := PlanFileIndex(Plan, 'icon.ico');
      AssertTrue('the icon travels as binary',
        Plan.Files[IconAt].Role = pfrBinary);
      AssertTrue('the excluded extension travels as binary',
        Plan.Files[PlanFileIndex(Plan,
        'skipme.xyz')].Role = pfrBinary);
      AssertTrue('the backup note travels as text',
        Plan.Files[PlanFileIndex(Plan,
        'notes.bak')].Role = pfrText);
      Validator := TTyPlanValidator.Create;
      try
        Validation := Validator.Validate(Plan, TargetDir);
      finally
        Validator.Free;
      end;
      AssertTrue('the wild import validates clean',
        Validation.IsValid);
      Stager := TTyPlanStager.Create;
      try
        Stager.Stage(Plan, StagingDir);
      finally
        Stager.Free;
      end;
      Staged := CollectFiles(StagingDir);
      try
        AssertEquals('staging holds every wrapped file with origin',
          7, Staged.Count);
      finally
        Staged.Free;
      end;
      Targets := CollectFiles(TargetDir);
      try
        AssertEquals('the target stays untouched before commit', 0,
          Targets.Count);
      finally
        Targets.Free;
      end;
      Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
        nil);
      AssertTrue('the wild commit succeeds: ' + Result.Error,
        Result.Success);
      AssertTrue('the greeting substitutes in the program',
        Pos('HelloWrap', string(ReadTestFile(
        IncludeTrailingPathDelimiter(TargetDir) +
        'WrappedProj.lpr'))) > 0);
      AssertTrue('the program keeps its header',
        Pos('program example;',
        string(ReadTestFile(
        IncludeTrailingPathDelimiter(TargetDir) +
        'WrappedProj.lpr'))) > 0);
      AssertTrue('the project info names the project',
        Pos('WrappedProj', string(ReadTestFile(
        IncludeTrailingPathDelimiter(TargetDir) +
        'WrappedProj.lpi'))) > 0);
      AssertTrue('the greeting substitutes in the nested unit',
        Pos('HelloWrap', string(ReadTestFile(
        IncludeTrailingPathDelimiter(TargetDir) + 'extra' +
        PathDelim + 'extraunit.pas'))) > 0);
      AssertEquals('the icon survives byte-identically',
        WildIconBytes,
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'icon.ico'));
      AssertEquals('text lands in the declared line ending',
        RawByteString('Remember HelloWrap' + #13#10),
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'notes.bak'));
      AssertEquals('the excluded extension copies without ' +
        'substitution', RawByteString('Frozen __GREETING__ token' +
        #10), ReadTestFile(
        IncludeTrailingPathDelimiter(TargetDir) + 'skipme.xyz'));
    finally
      Plan.Free;
    end;
    Variables.Free;
  finally
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.RefusedDescriptorsNeverImportSilently;
const
  Knowledge: array[0..1] of string = ('TFileDescPascalUnit',
    'TFileDescText');
var
  Error: string;
  Index: Integer;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    for Index := Low(RefusedDescriptorNames) to
      High(RefusedDescriptorNames) do
    begin
      AssertTrue('the refusal list names ' +
        RefusedDescriptorNames[Index],
        Provider.IsRefusedDescriptor(
        RefusedDescriptorNames[Index]));
      AssertFalse('a refusing descriptor never imports as ' +
        'declarative output: ' + RefusedDescriptorNames[Index],
        Provider.TryImportDescriptor(
        RefusedDescriptorNames[Index], Error));
      AssertTrue('the refusal names the descriptor: ' +
        RefusedDescriptorNames[Index],
        Pos(RefusedDescriptorNames[Index], Error) > 0);
      AssertTrue('the refusal carries the descriptor reason: ' +
        RefusedDescriptorNames[Index],
        Pos(ImportReasonRefusedDescriptor, Error) > 0);
    end;
    for Index := Low(Knowledge) to High(Knowledge) do
    begin
      AssertFalse('reusable knowledge is not refused outright: ' +
        Knowledge[Index],
        Provider.IsRefusedDescriptor(Knowledge[Index]));
      AssertFalse('reusable knowledge still never imports ' +
        'silently: ' + Knowledge[Index],
        Provider.TryImportDescriptor(Knowledge[Index], Error));
      AssertTrue('the knowledge refusal names the descriptor: ' +
        Knowledge[Index], Pos(Knowledge[Index], Error) > 0);
      AssertTrue('the knowledge refusal carries its reason: ' +
        Knowledge[Index],
        Pos(ImportReasonUnknownDescriptor, Error) > 0);
    end;
  finally
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.ExistingFileConflictRefusesWithoutADecision;
var
  After: RawByteString;
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  WriteSource(SourceSub('conflict'), 'project.ini',
    '[Project]' + #10 + 'Name=ConflictDemo' + #10);
  WriteSource(SourceSub('conflict'), 'unit.pas', ValidUnit('one'));
  AssertTrue('create the conflict target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) +
    'unit.pas', ValidUnit('two'));
  Variables := VarsOf(['ProjName'], ['ConflictDemo']);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('an undecided overwrite never imports',
      Provider.TryBuildPlan(SourceSub('conflict'), Variables, nil,
      TargetDir, Plan, Error));
    AssertTrue('the refusal names silent overwrite',
      Pos(PlanReasonSilentOverwrite, Error) > 0);
    AssertTrue('the refusal names the conflicted file',
      Pos('unit.pas', Error) > 0);
    After := ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      'unit.pas');
    AssertEquals('a refused import writes nothing',
      RawByteString(ValidUnit('two')), After);
    AssertFalse('a refused import stages nothing',
      DirectoryExists(StagingDir));
  finally
    Provider.Free;
    Variables.Free;
  end;
end;

procedure TLazarusImportTests.BinaryPassesThroughUndiffedAndNeverDiffedAsText;
var
  Error: string;
  IconAt: Integer;
  IconBytes: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Stager: TTyPlanStager;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
  Wrapped: Boolean;
begin
  IconBytes := 'ICON' + #0 + #$1A + '-after-sub-tail';
  WriteSource(SourceDir, 'main.pas', ValidUnit('main'));
  WriteSource(SourceDir, 'icon.ico', IconBytes);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    Wrapped := Provider.TryBuildPlan(SourceDir, nil, nil,
      TargetDir, Plan, Error);
    AssertTrue('the mixed template wraps: ' + Error, Wrapped);
    try
      IconAt := PlanFileIndex(Plan, 'icon.ico');
      AssertTrue('the icon plans as a file', IconAt >= 0);
      AssertTrue('the 0x1A-bearing icon travels as binary',
        Plan.Files[IconAt].Role = pfrBinary);
      Validator := TTyPlanValidator.Create;
      try
        Validation := Validator.Validate(Plan, TargetDir);
      finally
        Validator.Free;
      end;
      AssertTrue('the mixed import validates clean',
        Validation.IsValid);
      AssertFalse('no binary is ever diffed as text',
        HasViolation(Validation, PlanReasonBinaryConflict, ''));
      Stager := TTyPlanStager.Create;
      try
        Stager.Stage(Plan, StagingDir);
      finally
        Stager.Free;
      end;
      Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
        nil);
      AssertTrue('the mixed commit succeeds: ' + Result.Error,
        Result.Success);
      AssertEquals('the 0x1A tail survives byte-identically',
        IconBytes,
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'icon.ico'));
    finally
      Plan.Free;
    end;
  finally
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.NestedFilesSurviveTheWrapDespiteEngineRecurse;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Stager: TTyPlanStager;
  Wrapped: Boolean;
begin
  WriteSource(SourceDir, 'project.ini',
    '[Project]' + #10 +
    'Name=NestDemo' + #10 +
    'Recurse=1' + #10);
  WriteSource(SourceDir, 'top.pas', ValidUnit('top'));
  WriteSource(SourceDir, 'extra' + PathDelim + 'extraunit.pas',
    ValidUnit('extraunit'));
  WriteSource(SourceDir, 'extra' + PathDelim + 'deep' + PathDelim +
    'deepunit.pas', ValidUnit('deepunit'));
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    Wrapped := Provider.TryBuildPlan(SourceDir, nil, nil,
      TargetDir, Plan, Error);
    AssertTrue('the nested template wraps: ' + Error, Wrapped);
    try
      AssertEquals('the nested import carries four files', 4,
        Plan.FileCount);
      AssertEquals('the nested import carries three directories', 3,
        Plan.DirectoryCount);
      AssertTrue('the nested unit survives the wrap',
        PlanHasFile(Plan, 'extra' + PathDelim + 'extraunit.pas'));
      AssertTrue('the deep unit survives the wrap',
        PlanHasFile(Plan, 'extra' + PathDelim + 'deep' +
        PathDelim + 'deepunit.pas'));
      Stager := TTyPlanStager.Create;
      try
        Stager.Stage(Plan, StagingDir);
      finally
        Stager.Free;
      end;
      Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
        nil);
      AssertTrue('the nested commit succeeds: ' + Result.Error,
        Result.Success);
      AssertEquals('the nested unit lands in the declared ending',
        RawByteString(StringReplace(string(ValidUnit('extraunit')),
        #10, #13#10, [rfReplaceAll])),
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'extra' + PathDelim + 'extraunit.pas'));
      AssertEquals('the deep unit lands in the declared ending',
        RawByteString(StringReplace(string(ValidUnit('deepunit')),
        #10, #13#10, [rfReplaceAll])),
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'extra' + PathDelim + 'deep' + PathDelim +
        'deepunit.pas'));
    finally
      Plan.Free;
    end;
  finally
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.UnknownVariablesRefuseNamingTheToken;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  WriteSource(SourceSub('mystery'), 'project.ini',
    '[Project]' + #10 + 'Name=MysteryDemo' + #10);
  WriteSource(SourceSub('mystery'), 'mystery.pas',
    'unit mystery;' + #10 +
    'interface' + #10 +
    'uses Classes, SysUtils;' + #10 +
    'const Leak = ''__UNSET__'';' + #10 +
    'implementation' + #10 +
    'end.' + #10);
  Variables := VarsOf(['GREETING'], ['Hi']);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('an unknown variable never imports',
      Provider.TryBuildPlan(SourceSub('mystery'), Variables, nil,
      TargetDir, Plan, Error));
    AssertTrue('the refusal names the unresolved reason',
      Pos(ImportReasonUnresolvedVariable, Error) > 0);
    AssertTrue('the refusal names the token',
      Pos('__UNSET__', Error) > 0);
    AssertTrue('the refusal names the file',
      Pos('mystery.pas', Error) > 0);
    WriteSource(SourceSub('known'), 'project.ini',
      '[Project]' + #10 + 'Name=KnownDemo' + #10);
    WriteSource(SourceSub('known'), 'mystery.pas',
      'unit mystery;' + #10 +
      'interface' + #10 +
      'uses Classes, SysUtils;' + #10 +
      'const Leak = ''__GREETING__'';' + #10 +
      'implementation' + #10 +
      'end.' + #10);
    AssertTrue('a known variable imports: ' + Error,
      Provider.TryBuildPlan(SourceSub('known'), Variables, nil,
      TargetDir, Plan, Error));
    try
      AssertTrue('the known import resolves', Plan.IsResolved);
    finally
      Plan.Free;
    end;
    WriteSource(SourceSub('namevar'), 'project.ini',
      '[Project]' + #10 + 'Name=NameDemo' + #10);
    WriteSource(SourceSub('namevar'), '__UNSET__.pas',
      ValidUnit('named'));
    AssertFalse('an unknown variable in a name never imports',
      Provider.TryBuildPlan(SourceSub('namevar'), Variables, nil,
      TargetDir, Plan, Error));
    AssertTrue('the name refusal names the token',
      Pos('__UNSET__', Error) > 0);
    AssertTrue('the name refusal names the reason',
      Pos(ImportReasonUnresolvedVariable, Error) > 0);
  finally
    Provider.Free;
    Variables.Free;
  end;
end;

procedure TLazarusImportTests.CaseOnlyTwinsRefuseAsCollision;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  WriteSource(SourceSub('twins'), 'project.ini',
    '[Project]' + #10 + 'Name=CaseDemo' + #10);
  WriteSource(SourceSub('twins'), 'Unit1.pas', ValidUnit('one'));
  WriteSource(SourceSub('twins'), '__C__.pas', ValidUnit('two'));
  Variables := VarsOf(['C'], ['UNIT1']);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('case-only twins never import',
      Provider.TryBuildPlan(SourceSub('twins'), Variables, nil,
      TargetDir, Plan, Error));
    AssertTrue('the twin refusal names case collision',
      Pos(PlanReasonCaseCollision, Error) > 0);
    AssertTrue('the twin refusal names both spellings',
      (Pos('UNIT1.pas', Error) > 0) and
      (Pos('Unit1.pas', Error) > 0));
  finally
    Provider.Free;
    Variables.Free;
  end;
  WriteSource(SourceSub('dups'), 'project.ini',
    '[Project]' + #10 + 'Name=DupDemo' + #10);
  WriteSource(SourceSub('dups'), 'dup.pas', ValidUnit('one'));
  WriteSource(SourceSub('dups'), '__C__.pas', ValidUnit('two'));
  Variables := VarsOf(['C'], ['dup']);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('exact twins never import',
      Provider.TryBuildPlan(SourceSub('dups'), Variables, nil,
      TargetDir, Plan, Error));
    AssertTrue('the exact refusal names duplicate target',
      Pos(PlanReasonDuplicateTarget, Error) > 0);
    AssertTrue('the exact refusal names the target',
      Pos('dup.pas', Error) > 0);
  finally
    Provider.Free;
    Variables.Free;
  end;
end;

procedure TLazarusImportTests.ScriptCarriersFollowTheImportedPolicy;
var
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Targets: TStringList;
begin
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('opening an imported document stays ' +
      'presentation-only',
      Provider.DecidePostAction(PostActionOpenDocument,
      'readme.md') = padPresentationOnly);
    AssertTrue('running an imported script needs authorization',
      Provider.DecidePostAction(PostActionRunTask,
      'setup.sh') = padRequiresAuthorization);
    AssertTrue('an imported initializer refuses',
      Provider.DecidePostAction('Initialize',
      'setup.sh') = padRefused);
    AssertTrue('an unknown imported action refuses',
      Provider.DecidePostAction('BlendCoffee',
      'main.pas') = padRefused);
    AssertTrue('an unknown action on a script refuses',
      Provider.DecidePostAction('BlendCoffee',
      'setup.sh') = padRefused);
    Plan := TTyGenerationPlan.Create('lazarus-import.scripted',
      LazarusImportTemplateVersion, TemplateSourceLazarusImport);
    try
      Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, ValidUnit('main'));
      Plan.AddPostAction('Initialize', 'setup.sh');
      Plan.Resolve;
      Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
        nil);
      AssertFalse('a refused imported action fails the commit',
        Result.Success);
      AssertTrue('the refusal names the action',
        Pos('Initialize', Result.Error) > 0);
      AssertTrue('the refusal names the script',
        Pos('setup.sh', Result.Error) > 0);
      Targets := CollectFiles(TargetDir);
      try
        AssertEquals('a refused commit writes no files', 0,
          Targets.Count);
      finally
        Targets.Free;
      end;
    finally
      Plan.Free;
    end;
    Plan := TTyGenerationPlan.Create('lazarus-import.scripted',
      LazarusImportTemplateVersion, TemplateSourceLazarusImport);
    try
      Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, ValidUnit('main'));
      Plan.AddPostAction(PostActionRunTask, 'setup.sh');
      Plan.Resolve;
      Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
        nil);
      AssertTrue('an authorized action still commits files: ' +
        Result.Error, Result.Success);
      AssertTrue('the committed file lands',
        FileExists(IncludeTrailingPathDelimiter(TargetDir) +
        'main.pas'));
    finally
      Plan.Free;
    end;
  finally
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.BinaryStepsOntoOpenDocumentsRefuseThroughTheCommitter;
var
  Decisions: TStringList;
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Store: TTyDocumentStore;
  Wrapped: Boolean;
begin
  WriteSource(SourceDir, 'project.ini',
    '[Project]' + #10 + 'Name=BindDemo' + #10);
  WriteSource(SourceDir, 'icon.ico', NewIconBytes);
  AssertTrue('create the bind target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) +
    'icon.ico', OldIconBytes);
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) +
    'keep.pas', OldKeepText);
  Decisions := TStringList.Create;
  Decisions.NameValueSeparator := '=';
  Decisions.CaseSensitive := True;
  Decisions.Values['icon.ico'] := PlanDecisionOverwrite;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    Wrapped := Provider.TryBuildPlan(SourceDir, nil, Decisions,
      TargetDir, Plan, Error);
    AssertTrue('the decided binary wraps: ' + Error, Wrapped);
    try
      Store := TTyDocumentStore.Create;
      try
        Store.Open(IncludeTrailingPathDelimiter(TargetDir) +
          'icon.ico');
        Result := Provider.CommitImport(Plan, StagingDir,
          TargetDir, Store);
        AssertFalse('a binary step onto an open document fails',
          Result.Success);
        AssertEquals('the failure names the origin step', 2,
          Result.FailedSeq);
        AssertTrue('the error names the reason',
          Pos(PlanReasonBinaryOpenDocument, Result.Error) > 0);
        AssertTrue('the error names the document',
          Pos('icon.ico', Result.Error) > 0);
        AssertEquals('the disk keeps the prior bytes',
          OldIconBytes,
          ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
          'icon.ico'));
      finally
        Store.Free;
      end;
      Store := TTyDocumentStore.Create;
      try
        Store.Open(IncludeTrailingPathDelimiter(TargetDir) +
          'keep.pas');
        Result := Provider.CommitImport(Plan, StagingDir,
          TargetDir, Store);
        AssertTrue('the binary commit succeeds without an open ' +
          'document: ' + Result.Error, Result.Success);
        AssertEquals('the disk carries the committed bytes',
          NewIconBytes,
          ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
          'icon.ico'));
      finally
        Store.Free;
      end;
    finally
      Plan.Free;
    end;
  finally
    Provider.Free;
    Decisions.Free;
  end;
end;

procedure TLazarusImportTests.ExportInventoryClassifiesIncludedAndExcluded;
var
  Error: string;
  Excluded: TStringList;
  Included: TStringList;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'main.lpr',
    'program main;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  WriteSource(SourceDir, 'icon.ico', WildIconBytes);
  WriteSource(SourceDir, 'app.exe', 'MZ' + #0 + 'fake-exe');
  WriteSource(SourceDir, 'app.res', 'RES' + #0 + 'fake-res');
  WriteSource(SourceDir, 'lib' + PathDelim + 'unit.o',
    'OBJ' + #0 + 'fake-obj');
  WriteSource(SourceDir, '.git' + PathDelim + 'config',
    '[core]'#10);
  WriteSource(SourceDir, 'backup' + PathDelim + 'unit.~pas',
    ValidUnit('unit'));
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  Included := nil;
  Excluded := nil;
  try
    AssertTrue('the export inventory collects: ' + Error,
      Provider.TryExportInventory(SourceDir, Included, Excluded,
      Error));
    AssertEquals('three source files land included', 3,
      Included.Count);
    AssertTrue('the program lands included',
      Included.IndexOf('main.lpr') >= 0);
    AssertTrue('the unit lands included',
      Included.IndexOf('unit.pas') >= 0);
    AssertTrue('the icon lands included',
      Included.IndexOf('icon.ico') >= 0);
    AssertEquals('five artifacts land excluded', 5,
      Excluded.Count);
    AssertTrue('the executable lands excluded',
      Excluded.IndexOf('app.exe') >= 0);
    AssertTrue('the compiled resource lands excluded',
      Excluded.IndexOf('app.res') >= 0);
    AssertTrue('the object file lands excluded',
      Excluded.IndexOf('lib' + PathDelim + 'unit.o') >= 0);
    AssertTrue('the version control file lands excluded',
      Excluded.IndexOf('.git' + PathDelim + 'config') >= 0);
    AssertTrue('the backup file lands excluded',
      Excluded.IndexOf('backup' + PathDelim + 'unit.~pas') >= 0);
  finally
    Included.Free;
    Excluded.Free;
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.ExportInventoryMissingSourceRefusesNamingPath;
var
  Error: string;
  Excluded: TStringList;
  Included: TStringList;
  Missing: string;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  Missing := SourceSub('absent-project');
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  Included := nil;
  Excluded := nil;
  try
    AssertFalse('a missing source directory refuses',
      Provider.TryExportInventory(Missing, Included, Excluded,
      Error));
    AssertTrue('the refusal names the source path',
      Pos(Missing, Error) > 0);
    AssertTrue('a refused inventory returns no included list',
      Included = nil);
    AssertTrue('a refused inventory returns no excluded list',
      Excluded = nil);
  finally
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.ExportInventoryEmptyDirectoryYieldsEmptyLists;
var
  Error: string;
  Excluded: TStringList;
  Included: TStringList;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  AssertTrue('create the empty export source',
    ForceDirectories(SourceDir));
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  Included := nil;
  Excluded := nil;
  try
    AssertTrue('an empty source directory collects: ' + Error,
      Provider.TryExportInventory(SourceDir, Included, Excluded,
      Error));
    AssertEquals('no file lands included', 0, Included.Count);
    AssertEquals('no file lands excluded', 0, Excluded.Count);
  finally
    Included.Free;
    Excluded.Free;
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.ExportInventoryWalkWritesNothing;
var
  Before: TStringList;
  After: TStringList;
  Error: string;
  Excluded: TStringList;
  Included: TStringList;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'main.lpr',
    'program main;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  WriteSource(SourceDir, 'lib' + PathDelim + 'unit.ppu',
    'PPU' + #0 + 'fake-ppu');
  Before := CollectFiles(SourceDir);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  Included := nil;
  Excluded := nil;
  try
    try
      AssertTrue('the walked inventory collects: ' + Error,
        Provider.TryExportInventory(SourceDir, Included,
        Excluded, Error));
      After := CollectFiles(SourceDir);
      try
        AssertEquals('the walk adds no file', Before.Count,
          After.Count);
        AssertTrue('the compiled unit lands excluded',
          Excluded.IndexOf('lib' + PathDelim + 'unit.ppu') >= 0);
      finally
        After.Free;
      end;
    finally
      Before.Free;
    end;
  finally
    Included.Free;
    Excluded.Free;
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.ExportSubstitutionReplacesEveryOccurrence;
var
  Error: string;
  ResultText: RawByteString;
begin
  AssertTrue('the export substitution applies: ' + Error,
    SubstituteExportText(
    'program example;'#10'{ example demo }'#10, 'example',
    ResultText, Error));
  AssertEquals('both occurrences land replaced',
    'program __ProjName__;'#10'{ __ProjName__ demo }'#10,
    ResultText);
  AssertTrue('no raw project name survives',
    Pos('example', ResultText) = 0);
end;

procedure TLazarusImportTests.ExportSubstitutionEmptyProjectNameRefuses;
var
  Error: string;
  ResultText: RawByteString;
begin
  ResultText := 'sentinel';
  AssertFalse('an empty project name refuses',
    SubstituteExportText('program example;'#10, '', ResultText,
    Error));
  AssertTrue('the refusal names the project name rule',
    Pos('project name', LowerCase(Error)) > 0);
  AssertEquals('a refused substitution returns no text', '',
    ResultText);
end;

procedure TLazarusImportTests.ExportSubstitutionWithoutNamePassesThrough;
var
  Error: string;
  ResultText: RawByteString;
  Source: RawByteString;
begin
  Source := 'program other;'#10'begin'#10'end.'#10;
  AssertTrue('a name-free source substitutes: ' + Error,
    SubstituteExportText(Source, 'example', ResultText, Error));
  AssertEquals('a name-free source passes through byte-identical',
    Source, ResultText);
end;

procedure TLazarusImportTests.ExportPathProjectFileLandsRenamed;
begin
  AssertEquals('the project file lands renamed',
    '__ProjName__.lpr',
    RenameExportStem('example.lpr', 'example'));
end;

procedure TLazarusImportTests.ExportPathNestedProjectFileKeepsDirectory;
begin
  AssertEquals('the nested project file keeps its directory',
    'src' + PathDelim + '__ProjName__.lpr',
    RenameExportStem('src' + PathDelim + 'example.lpr', 'example'));
end;

procedure TLazarusImportTests.ExportPathOtherFilePassesThrough;
begin
  AssertEquals('a non-project file passes through', 'unit.pas',
    RenameExportStem('unit.pas', 'example'));
end;

procedure TLazarusImportTests.ExportPathEmptyProjectNamePassesThrough;
begin
  AssertEquals('an empty project name passes through',
    'example.lpr', RenameExportStem('example.lpr', ''));
end;

procedure TLazarusImportTests.ExportDependenciesRecordRequiresOntoPlan;
var
  Before: RawByteString;
  Error: string;
  LpkPath: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  LpkPath := IncludeTrailingPathDelimiter(SourceDir) + 'export.lpk';
  WriteSource(SourceDir, 'export.lpk',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <Package Version="4">'#10 +
    '    <Name Value="ExportPkg"/>'#10 +
    '    <RequiredPkgs Count="2">'#10 +
    '      <Item1>'#10 +
    '        <PackageName Value="LazUtils"/>'#10 +
    '      </Item1>'#10 +
    '      <Item2>'#10 +
    '        <PackageName Value="FCL"/>'#10 +
    '      </Item2>'#10 +
    '    </RequiredPkgs>'#10 +
    '  </Package>'#10 +
    '</CONFIG>'#10);
  Before := ReadTestFile(LpkPath);
  Plan := TTyGenerationPlan.Create('lazarus-import.exported',
    LazarusImportTemplateVersion, TemplateSourceLazarusImport);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export dependencies record: ' + Error,
      Provider.TryExportDependencies(LpkPath, Plan, Error));
    AssertEquals('two requires land on the plan', 2,
      Plan.DependencyCount);
    AssertEquals('the first require keeps its declared order',
      'LazUtils', Plan.Dependencies[0].PackageId);
    AssertEquals('the second require keeps its declared order',
      'FCL', Plan.Dependencies[1].PackageId);
    AssertEquals('reading the package writes nothing back',
      Before, ReadTestFile(LpkPath));
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportDependenciesMissingLpkRefusesNamingPath;
var
  Error: string;
  Missing: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  Missing := SourceSub('absent-package.lpk');
  Plan := TTyGenerationPlan.Create('lazarus-import.exported',
    LazarusImportTemplateVersion, TemplateSourceLazarusImport);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('a missing package file refuses',
      Provider.TryExportDependencies(Missing, Plan, Error));
    AssertTrue('the refusal names the package path',
      Pos(Missing, Error) > 0);
    AssertEquals('a refused recording keeps the plan empty', 0,
      Plan.DependencyCount);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportDependenciesEmptyRequiresRecordNothing;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'empty.lpk',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <Package Version="4">'#10 +
    '    <Name Value="EmptyPkg"/>'#10 +
    '    <RequiredPkgs Count="0">'#10 +
    '    </RequiredPkgs>'#10 +
    '  </Package>'#10 +
    '</CONFIG>'#10);
  Plan := TTyGenerationPlan.Create('lazarus-import.exported',
    LazarusImportTemplateVersion, TemplateSourceLazarusImport);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('an empty requires section records: ' + Error,
      Provider.TryExportDependencies(
      IncludeTrailingPathDelimiter(SourceDir) + 'empty.lpk', Plan,
      Error));
    AssertEquals('no dependency lands on the plan', 0,
      Plan.DependencyCount);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportDependenciesMalformedLpkRefuses;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'broken.lpk', 'not xml at all'#10);
  Plan := TTyGenerationPlan.Create('lazarus-import.exported',
    LazarusImportTemplateVersion, TemplateSourceLazarusImport);
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('a malformed package file refuses',
      Provider.TryExportDependencies(
      IncludeTrailingPathDelimiter(SourceDir) + 'broken.lpk',
      Plan, Error));
    AssertTrue('the refusal carries a reason', Error <> '');
    AssertEquals('a refused recording keeps the plan empty', 0,
      Plan.DependencyCount);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportPlanBuildsPreviewablePlan;
var
  After: TStringList;
  Before: TStringList;
  Binary: RawByteString;
  Error: string;
  Found: Boolean;
  Index: Integer;
  Plan: TTyGenerationPlan;
  Preview: TStringList;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  WriteSource(SourceDir, 'src' + PathDelim + 'tool.pas',
    ValidUnit('tool'));
  Binary := 'BLOB' + #0 + 'example-tail';
  WriteSource(SourceDir, 'icon.bmp', Binary);
  Before := CollectFiles(SourceDir);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    AssertTrue('the export plan lands resolved', Plan.IsResolved);
    AssertEquals('the export plan names its template',
      'lazarus-export.example', Plan.TemplateId);
    AssertEquals('the nested file lands its directory', 2,
      Plan.DirectoryCount);
    AssertTrue('the project file lands renamed',
      PlanHasFile(Plan, '__ProjName__.lpr'));
    Index := PlanFileIndex(Plan, '__ProjName__.lpr');
    AssertTrue('no raw project name survives the main file',
      Pos('example', Plan.Files[Index].Content) = 0);
    AssertTrue('the unit passes through',
      PlanHasFile(Plan, 'unit.pas'));
    AssertTrue('the nested file keeps its directory',
      PlanHasFile(Plan, 'src' + PathDelim + 'tool.pas'));
    Index := PlanFileIndex(Plan, 'icon.bmp');
    AssertTrue('the binary lands in the plan', Index >= 0);
    AssertEquals('the binary passes through byte-identical',
      Binary, Plan.Files[Index].Content);
    Preview := Plan.Preview;
    try
      Found := False;
      for Index := 0 to Preview.Count - 1 do
        if Pos('__ProjName__.lpr', Preview[Index]) > 0 then
          Found := True;
      AssertTrue('the preview names the renamed entry', Found);
    finally
      Preview.Free;
    end;
    After := CollectFiles(SourceDir);
    try
      AssertEquals('building the plan writes nothing',
        Before.Count, After.Count);
    finally
      After.Free;
    end;
  finally
    Before.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportPlanMissingSourceRefusesNamingPath;
var
  Error: string;
  Missing: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  Missing := SourceSub('absent-project');
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('a missing export source refuses',
      Provider.TryBuildExportPlan(Missing, 'example', '',
      TargetDir, Plan, Error));
    AssertTrue('the refusal names the source path',
      Pos(Missing, Error) > 0);
    AssertTrue('a refused build returns no plan', Plan = nil);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportPlanEmptyProjectNameRefuses;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('an empty project name refuses',
      Provider.TryBuildExportPlan(SourceDir, '', '',
      TargetDir, Plan, Error));
    AssertTrue('the refusal names the project name rule',
      Pos('project name', LowerCase(Error)) > 0);
    AssertTrue('a refused build returns no plan', Plan = nil);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportPlanExcludedArtifactsStayOut;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  WriteSource(SourceDir, 'lib' + PathDelim + 'unit.ppu',
    'PPU' + #0 + 'fake-ppu');
  WriteSource(SourceDir, '.git' + PathDelim + 'config',
    '[core]'#10);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    AssertFalse('compiled units stay out of the plan',
      PlanHasFile(Plan, 'lib' + PathDelim + 'unit.ppu'));
    AssertFalse('version control stays out of the plan',
      PlanHasFile(Plan, '.git' + PathDelim + 'config'));
    AssertTrue('the project file lands renamed',
      PlanHasFile(Plan, '__ProjName__.lpr'));
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportPlanLpkRequiresLandOnPlan;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'export.lpk',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <Package Version="4">'#10 +
    '    <Name Value="ExportPkg"/>'#10 +
    '    <RequiredPkgs Count="1">'#10 +
    '      <Item1>'#10 +
    '        <PackageName Value="LazUtils"/>'#10 +
    '      </Item1>'#10 +
    '    </RequiredPkgs>'#10 +
    '  </Package>'#10 +
    '</CONFIG>'#10);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example',
      IncludeTrailingPathDelimiter(SourceDir) + 'export.lpk',
      TargetDir, Plan, Error));
    AssertEquals('the package require lands on the plan', 1,
      Plan.DependencyCount);
    AssertEquals('the require keeps its package identity',
      'LazUtils', Plan.Dependencies[0].PackageId);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportPlanMissingLpkRefuses;
var
  Error: string;
  Missing: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  Missing := SourceSub('absent-export.lpk');
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertFalse('a missing package file refuses',
      Provider.TryBuildExportPlan(SourceDir, 'example', Missing,
      TargetDir, Plan, Error));
    AssertTrue('the refusal names the package path',
      Pos(Missing, Error) > 0);
    AssertTrue('a refused build returns no plan', Plan = nil);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportCommitWritesBuiltPlan;
var
  Binary: RawByteString;
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Targets: TStringList;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  Binary := 'BLOB' + #0 + 'example-tail';
  WriteSource(SourceDir, 'icon.bmp', Binary);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    Result := Provider.CommitExport(Plan, StagingDir, TargetDir,
      nil);
    AssertTrue('the export commit succeeds: ' + Result.Error,
      Result.Success);
    AssertTrue('the renamed program lands',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) +
      '__ProjName__.lpr'));
    AssertTrue('no raw project name survives the landed program',
      Pos('example', string(ReadTestFile(
      IncludeTrailingPathDelimiter(TargetDir) +
      '__ProjName__.lpr'))) = 0);
    AssertTrue('the unit lands',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) +
      'unit.pas'));
    AssertEquals('the binary lands byte-identical', Binary,
      ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      'icon.bmp'));
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportCommitRefusedActionWritesNothing;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Targets: TStringList;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'setup.sh', '#!/bin/sh'#10);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    Plan.Free;
    Plan := TTyGenerationPlan.Create('lazarus-export.example',
      LazarusImportTemplateVersion, TemplateSourceLazarusImport);
    Plan.AddTextFile('__ProjName__.lpr', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, 'program example;'#10);
    Plan.AddPostAction('Initialize', 'setup.sh');
    Plan.Resolve;
    Result := Provider.CommitExport(Plan, StagingDir, TargetDir,
      nil);
    AssertFalse('a refused export action fails the commit',
      Result.Success);
    AssertTrue('the refusal names the action',
      Pos('Initialize', Result.Error) > 0);
    Targets := CollectFiles(TargetDir);
    try
      AssertEquals('a refused export commit writes no files', 0,
        Targets.Count);
    finally
      Targets.Free;
    end;
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportCommitNilPlanRefuses;
var
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Targets: TStringList;
begin
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    Result := Provider.CommitExport(nil, StagingDir, TargetDir,
      nil);
    AssertFalse('a missing export plan fails the commit',
      Result.Success);
    AssertTrue('the refusal names the resolved plan rule',
      Pos('resolved plan', LowerCase(Result.Error)) > 0);
    Targets := CollectFiles(TargetDir);
    try
      AssertEquals('a refused export commit writes no files', 0,
        Targets.Count);
    finally
      Targets.Free;
    end;
    AssertFalse('a refused export commit stages nothing',
      DirectoryExists(StagingDir));
  finally
    Provider.Free;
  end;
end;

procedure TLazarusImportTests.ExportOriginLandsWithIdSourceVersion;
var
  Error: string;
  Index: Integer;
  Origin: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    Index := PlanFileIndex(Plan, OriginRelPath);
    AssertTrue('the origin lands on the plan', Index >= 0);
    Origin := Plan.Files[Index].Content;
    AssertTrue('the origin names the template id',
      Pos('lazarus-export.example', string(Origin)) > 0);
    AssertTrue('the origin names the template source',
      Pos(TemplateSourceLazarusImport, string(Origin)) > 0);
    AssertTrue('the origin names the template version',
      Pos(LazarusImportTemplateVersion, string(Origin)) > 0);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportOriginHashesStagedBytes;
var
  Binary: RawByteString;
  Error: string;
  Index: Integer;
  Origin: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  Binary := 'BLOB' + #0 + 'example-tail';
  WriteSource(SourceDir, 'icon.bmp', Binary);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    Index := PlanFileIndex(Plan, OriginRelPath);
    AssertTrue('the origin lands on the plan', Index >= 0);
    Origin := Plan.Files[Index].Content;
    for Index := 0 to Plan.FileCount - 1 do
    begin
      if Plan.Files[Index].RelPath = OriginRelPath then
        Continue;
      AssertTrue('the origin hashes ' +
        Plan.Files[Index].RelPath,
        Pos(HashOfBytes(StagedBytesFor(Plan.Files[Index])),
        string(Origin)) > 0);
    end;
    AssertTrue('the renamed program carries its hash row',
      Pos('__ProjName__.lpr', string(Origin)) > 0);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportOriginKeepsEmptyParametersWithPlanOrderPaths;
var
  At: Integer;
  Error: string;
  Index: Integer;
  Origin: RawByteString;
  Plan: TTyGenerationPlan;
  Prior: Integer;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  WriteSource(SourceDir, 'src' + PathDelim + 'tool.pas',
    ValidUnit('tool'));
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    Index := PlanFileIndex(Plan, OriginRelPath);
    AssertTrue('the origin lands on the plan', Index >= 0);
    Origin := Plan.Files[Index].Content;
    AssertTrue('the origin carries no parameters',
      Pos('"parameters": {}', string(Origin)) > 0);
    Prior := 0;
    for Index := 0 to Plan.FileCount - 1 do
    begin
      if Plan.Files[Index].RelPath = OriginRelPath then
        Continue;
      At := PosEx(StringReplace(Plan.Files[Index].RelPath,
        PathDelim, '/', [rfReplaceAll]), string(Origin),
        Prior + 1);
      AssertTrue('the origin lists ' +
        Plan.Files[Index].RelPath + ' in plan order', At > Prior);
      Prior := At;
    end;
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ExportCommitWritesOriginToStaging;
var
  Error: string;
  Landed: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
begin
  WriteSource(SourceDir, 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteSource(SourceDir, 'unit.pas', ValidUnit('unit'));
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the export plan builds: ' + Error,
      Provider.TryBuildExportPlan(SourceDir, 'example', '',
      TargetDir, Plan, Error));
    Result := Provider.CommitExport(Plan, StagingDir, TargetDir,
      nil);
    AssertTrue('the export commit succeeds: ' + Result.Error,
      Result.Success);
    Landed := ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      OriginRelPath);
    AssertTrue('the origin lands with the template id',
      Pos('lazarus-export.example', string(Landed)) > 0);
  finally
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ImportStaleOriginReplacedByFreshOrigin;
var
  Error: string;
  Index: Integer;
  Origin: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  WriteSource(SourceDir, OriginRelPath,
    '{"schema": "stale", "id": "stale-export"}'#10);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    AssertTrue('the fresh origin lands on the plan',
      PlanHasFile(Plan, OriginRelPath));
    AssertEquals('the wild import keeps six content files plus origin',
      7, Plan.FileCount);
    Index := PlanFileIndex(Plan, OriginRelPath);
    Origin := Plan.Files[Index].Content;
    AssertTrue('the stale export id never survives',
      Pos('stale-export', string(Origin)) = 0);
    AssertTrue('the fresh import id lands',
      Pos('lazarus-import.WrapDemo', string(Origin)) > 0);
    Index := PlanFileIndex(Plan, 'WrappedProj.lpr');
    AssertTrue('the project file still renames through ProjName',
      Index >= 0);
    AssertTrue('the greeting still substitutes',
      Pos('HelloWrap', string(Plan.Files[Index].Content)) > 0);
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ImportStaleOriginStaysOutOfPreview;
var
  Error: string;
  Shown: TStringList;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  WriteSource(SourceDir, OriginRelPath,
    '{"schema": "stale", "id": "stale-export"}'#10);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Shown := Plan.Preview;
    try
      AssertTrue('the preview names the fresh origin',
        Pos(OriginRelPath, Shown.Text) > 0);
    finally
      Shown.Free;
    end;
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ImportSameBasenameElsewhereSurvives;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  WriteSource(SourceDir, OriginRelPath,
    '{"schema": "stale", "id": "stale-export"}'#10);
  WriteSource(SourceDir, 'docs' + PathDelim + 'template-origin.json',
    'Other helper text __GREETING__.'#10);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    AssertTrue('the fresh origin lands on the plan',
      PlanHasFile(Plan, OriginRelPath));
    AssertTrue('a same-named helper elsewhere survives',
      PlanHasFile(Plan, 'docs' + PathDelim +
      'template-origin.json'));
    AssertEquals('the wild import gains helper plus origin', 8,
      Plan.FileCount);
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ImportOriginLandsWithIdSourceVersion;
var
  Error: string;
  Index: Integer;
  Origin: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Index := PlanFileIndex(Plan, OriginRelPath);
    AssertTrue('the fresh origin lands on the plan', Index >= 0);
    Origin := Plan.Files[Index].Content;
    AssertTrue('the origin names the import template id',
      Pos('lazarus-import.WrapDemo', string(Origin)) > 0);
    AssertTrue('the origin names the import source',
      Pos(TemplateSourceLazarusImport, string(Origin)) > 0);
    AssertTrue('the origin names the import version',
      Pos(LazarusImportTemplateVersion, string(Origin)) > 0);
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ImportOriginHashesStagedBytes;
var
  Error: string;
  Index: Integer;
  Origin: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Index := PlanFileIndex(Plan, OriginRelPath);
    AssertTrue('the fresh origin lands on the plan', Index >= 0);
    Origin := Plan.Files[Index].Content;
    for Index := 0 to Plan.FileCount - 1 do
    begin
      if Plan.Files[Index].RelPath = OriginRelPath then
        Continue;
      AssertTrue('the origin hashes ' +
        Plan.Files[Index].RelPath,
        Pos(HashOfBytes(StagedBytesFor(Plan.Files[Index])),
        string(Origin)) > 0);
    end;
    AssertTrue('the renamed program carries its hash row',
      Pos('WrappedProj.lpr', string(Origin)) > 0);
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ImportOriginKeepsEmptyParametersWithPlanOrderPaths;
var
  At: Integer;
  Error: string;
  Index: Integer;
  Origin: RawByteString;
  Plan: TTyGenerationPlan;
  Prior: Integer;
  Provider: TLazarusTemplateCompatibilityProvider;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Index := PlanFileIndex(Plan, OriginRelPath);
    AssertTrue('the fresh origin lands on the plan', Index >= 0);
    Origin := Plan.Files[Index].Content;
    AssertTrue('the origin carries no parameters',
      Pos('"parameters": {}', string(Origin)) > 0);
    Prior := 0;
    for Index := 0 to Plan.FileCount - 1 do
    begin
      if Plan.Files[Index].RelPath = OriginRelPath then
        Continue;
      At := PosEx(StringReplace(Plan.Files[Index].RelPath,
        PathDelim, '/', [rfReplaceAll]), string(Origin),
        Prior + 1);
      AssertTrue('the origin lists ' +
        Plan.Files[Index].RelPath + ' in plan order', At > Prior);
      Prior := At;
    end;
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.ImportCommitWritesOriginToStaging;
var
  Error: string;
  Landed: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
      nil);
    AssertTrue('the import commit succeeds: ' + Result.Error,
      Result.Success);
    Landed := ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      OriginRelPath);
    AssertTrue('the origin lands with the import template id',
      Pos('lazarus-import.WrapDemo', string(Landed)) > 0);
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.OriginDriftCleanAfterCommit;
var
  Drift: TTyOriginDrift;
  Drifted: TStringList;
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Drifted := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
      nil);
    AssertTrue('the import commit succeeds: ' + Result.Error,
      Result.Success);
    AssertTrue('the drift check runs: ' + Error,
      TryCheckOriginDrift(TargetDir, Drift, Drifted, Error));
    try
      AssertTrue('the untouched tree checks clean',
        Drift = odClean);
      AssertEquals('the clean tree names no drifted path', 0,
        Drifted.Count);
    finally
      Drifted.Free;
    end;
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.OriginDriftNamesEditedFile;
var
  Drift: TTyOriginDrift;
  Drifted: TStringList;
  Error: string;
  Landed: RawByteString;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Target: string;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Drifted := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
      nil);
    AssertTrue('the import commit succeeds: ' + Result.Error,
      Result.Success);
    Target := IncludeTrailingPathDelimiter(TargetDir) +
      'WrappedProj.lpr';
    Landed := ReadTestFile(Target);
    WriteTestFile(Target, Landed + ' ');
    AssertTrue('the drift check runs: ' + Error,
      TryCheckOriginDrift(TargetDir, Drift, Drifted, Error));
    try
      AssertTrue('the edited tree checks drifted',
        Drift = odDrifted);
      AssertTrue('the drift names the edited program',
        Pos('WrappedProj.lpr', Drifted.Text) > 0);
    finally
      Drifted.Free;
    end;
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.OriginDriftNamesDeletedFile;
var
  Drift: TTyOriginDrift;
  Drifted: TStringList;
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
  Result: TTyCommitResult;
  Variables: TStringList;
begin
  BuildWildTemplate(SourceDir);
  Variables := VarsOf(['ProjName', 'GREETING'],
    ['WrappedProj', 'HelloWrap']);
  Plan := nil;
  Drifted := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    AssertTrue('the wild template wraps: ' + Error,
      Provider.TryBuildPlan(SourceDir, Variables, nil,
      TargetDir, Plan, Error));
    Result := Provider.CommitImport(Plan, StagingDir, TargetDir,
      nil);
    AssertTrue('the import commit succeeds: ' + Result.Error,
      Result.Success);
    AssertTrue('the program deletes',
      SysUtils.DeleteFile(IncludeTrailingPathDelimiter(TargetDir) +
      'WrappedProj.lpr'));
    AssertTrue('the drift check runs: ' + Error,
      TryCheckOriginDrift(TargetDir, Drift, Drifted, Error));
    try
      AssertTrue('the pruned tree checks drifted',
        Drift = odDrifted);
      AssertTrue('the drift names the deleted program',
        Pos('WrappedProj.lpr', Drifted.Text) > 0);
    finally
      Drifted.Free;
    end;
  finally
    Variables.Free;
    Provider.Free;
    Plan.Free;
  end;
end;

procedure TLazarusImportTests.OriginDriftMissingWithoutOrigin;
var
  Drift: TTyOriginDrift;
  Drifted: TStringList;
  Empty: string;
  Error: string;
begin
  Empty := IncludeTrailingPathDelimiter(FRoot) + 'empty';
  AssertTrue('the empty tree creates',
    ForceDirectories(Empty));
  Drifted := nil;
  AssertTrue('the drift check runs: ' + Error,
    TryCheckOriginDrift(Empty, Drift, Drifted, Error));
  try
    AssertTrue('the origin-free tree checks missing',
      Drift = odMissing);
    AssertEquals('the missing tree names no drifted path', 0,
      Drifted.Count);
  finally
    Drifted.Free;
  end;
end;

initialization
  RegisterTest(TLazarusImportTests);

end.
