unit tyfpcode.create.lazarusimport;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.create.builtin, tyfpcode.core.documentstore,
  tyfpcode.core.package, tyfpcode.lazarus.lpkprovider;

const
  LazarusImportTemplateVersion = 'legacy-unversioned';
  LazarusImportTemplateIdPrefix = 'lazarus-import.';
  LazarusExportTemplateIdPrefix = 'lazarus-export.';
  ImportReasonUnresolvedVariable = 'unresolved-variable';
  ImportReasonRefusedDescriptor = 'refused-descriptor';
  ImportReasonUnknownDescriptor = 'unknown-descriptor';
  RefusedDescriptorNames: array[0..11] of string = (
    'TProjectApplicationDescriptor',
    'TProjectSimpleProgramDescriptor',
    'TProjectProgramDescriptor',
    'TProjectConsoleApplicationDescriptor',
    'TProjectLibraryDescriptor',
    'TProjectManualProgramDescriptor',
    'TProjectEmptyProgramDescriptor',
    'TFileDescPascalUnitWithForm',
    'TFileDescPascalUnitWithDataModule',
    'TFileDescPascalUnitWithFrame',
    'TFileDescInheritedItem',
    'TFileDescInheritedComponent');

type
  TLazarusTemplateCompatibilityProvider = class
  public
    function IsRefusedDescriptor(
      const ADescriptorName: string): Boolean;
    function TryImportDescriptor(const ADescriptorName: string;
      out AError: string): Boolean;
    function DecidePostAction(const AKind,
      ATarget: string): TTyPostActionDecision;
    function TryBuildPlan(const ASourceDir: string;
      const AVariables, ADecisions: TStrings; const ATargetDir: string;
      out APlan: TTyGenerationPlan; out AError: string): Boolean;
    function TryExportInventory(const ASourceDir: string;
      out AIncluded, AExcluded: TStringList;
      out AError: string): Boolean;
    function TryExportDependencies(const ALpkPath: string;
      APlan: TTyGenerationPlan; out AError: string): Boolean;
    function TryBuildExportPlan(const ASourceDir, AProjectName: string;
      const ALpkPath, ATargetDir: string;
      out APlan: TTyGenerationPlan; out AError: string): Boolean;
    function CommitImport(const APlan: TTyGenerationPlan;
      const AStagingDir, ATargetDir: string;
      ADocuments: TTyDocumentStore): TTyCommitResult;
    function CommitExport(const APlan: TTyGenerationPlan;
      const AStagingDir, ATargetDir: string;
      ADocuments: TTyDocumentStore): TTyCommitResult;
  end;

function SubstituteExportText(const ASource: RawByteString;
  const AProjectName: string; out AResult: RawByteString;
  out AError: string): Boolean;

function RenameExportStem(const ARelPath, AProjectName: string
  ): string;

type
  TTyOriginDrift = (odClean, odDrifted, odMissing);

function TryCheckOriginDrift(const ATreeDir: string;
  out ADrift: TTyOriginDrift; out ADrifted: TStringList;
  out AError: string): Boolean;

implementation

uses
  IniFiles, StrUtils;

function ReadSourceBytes(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

function IsSpecialImportFile(const AFileName: string): Boolean;
begin
  Result := SameText(AFileName, 'project.ini') or
    SameText(AFileName, 'description.txt');
end;

const
  ExportExcludedDirStems: array[0..2] of string = (
    '.git',
    'lib',
    'backup');
  ExportExcludedExtensions: array[0..7] of string = (
    '.ppu',
    '.o',
    '.or',
    '.a',
    '.so',
    '.dll',
    '.exe',
    '.res');

function IsExportExcludedDir(const ADirName: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(ExportExcludedDirStems) do
    if SameText(ADirName, ExportExcludedDirStems[Index]) then
      Exit(True);
  Result := False;
end;

function IsExportExcludedFile(const AFileName: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(ExportExcludedExtensions) do
    if SameText(ExtractFileExt(AFileName),
      ExportExcludedExtensions[Index]) then
      Exit(True);
  Result := False;
end;

procedure CollectExcludedTree(const ABase, ARelBase: string;
  AExcluded: TStringList);
var
  Entry: string;
  Info: TSearchRec;
  Rel: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ABase) + '*', faAnyFile,
    Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(ABase) + Info.Name;
      if ARelBase = '' then
        Rel := Info.Name
      else
        Rel := ARelBase + PathDelim + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
        CollectExcludedTree(Entry, Rel, AExcluded)
      else
        AExcluded.Add(Rel);
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
end;

procedure CollectExportInventory(const ABase, ARelBase: string;
  AIncluded, AExcluded: TStringList);
var
  Entry: string;
  Info: TSearchRec;
  Rel: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ABase) + '*', faAnyFile,
    Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(ABase) + Info.Name;
      if ARelBase = '' then
        Rel := Info.Name
      else
        Rel := ARelBase + PathDelim + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
      begin
        if IsExportExcludedDir(Info.Name) then
        begin
          CollectExcludedTree(Entry, Rel, AExcluded);
          Continue;
        end;
        CollectExportInventory(Entry, Rel, AIncluded, AExcluded);
      end
      else if IsSpecialImportFile(Info.Name) then
        Continue
      else if IsExportExcludedFile(Info.Name) then
        AExcluded.Add(Rel)
      else
        AIncluded.Add(Rel);
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
end;

function IsStaleTemplateOrigin(const ARelPath: string): Boolean;
var
  Index: Integer;
  Normalized: string;
begin
  Normalized := ARelPath;
  for Index := 1 to Length(Normalized) do
    if Normalized[Index] = '/' then
      Normalized[Index] := '\';
  Result := SameText(Normalized, '.tyfpcode\template-origin.json');
end;

procedure CollectImportTree(const ABase, ARelBase: string;
  ADirs, AFiles: TStringList);
var
  Entry: string;
  Info: TSearchRec;
  Rel: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ABase) + '*', faAnyFile,
    Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(ABase) + Info.Name;
      if ARelBase = '' then
        Rel := Info.Name
      else
        Rel := ARelBase + PathDelim + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
      begin
        ADirs.Add(Rel);
        CollectImportTree(Entry, Rel, ADirs, AFiles);
      end
      else if (not IsStaleTemplateOrigin(Rel)) and
        (not IsSpecialImportFile(Info.Name)) then
        AFiles.Add(Rel);
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
end;

function SortedKeyList: TStringList;
begin
  Result := TStringList.Create;
  Result.CaseSensitive := True;
  Result.Sorted := True;
end;

function VarIndexOf(AList: TStrings; const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to AList.Count - 1 do
    if AList.Names[Index] = AName then
      Exit(Index);
  Result := -1;
end;

function DecisionFor(ADecisions: TStrings;
  const ARelPath: string): string;
var
  Index: Integer;
begin
  Result := '';
  if ADecisions = nil then
    Exit;
  for Index := 0 to ADecisions.Count - 1 do
    if ADecisions.Names[Index] = ARelPath then
      Exit(ADecisions.ValueFromIndex[Index]);
end;

function NormalizeExclude(const ARaw: string): TStringList;
var
  Index: Integer;
  Token: string;
begin
  Result := TStringList.Create;
  Result.CaseSensitive := True;
  Token := '';
  for Index := 1 to Length(ARaw) + 1 do
    if (Index > Length(ARaw)) or (ARaw[Index] in [',', ';']) then
    begin
      Token := LowerCase(Trim(Token));
      if Token <> '' then
      begin
        if Token[1] <> '.' then
          Token := '.' + Token;
        if Result.IndexOf(Token) < 0 then
          Result.Add(Token);
      end;
      Token := '';
    end
    else
      Token := Token + ARaw[Index];
  if Result.IndexOf('.ico') < 0 then
    Result.Add('.ico');
  if Result.IndexOf('.res') < 0 then
    Result.Add('.res');
end;

function IsExcludedBinary(AExcludes: TStrings;
  const AFileName: string): Boolean;
begin
  Result := AExcludes.IndexOf(LowerCase(ExtractFileExt(AFileName)))
    >= 0;
end;

function IsBinaryContent(const ABytes: RawByteString): Boolean;
begin
  Result := (Pos(#0, ABytes) > 0) or (Pos(#$1A, ABytes) > 0);
end;

function SubstituteImportText(const ASource: RawByteString;
  AVariables: TStrings; const ARelPath: string;
  out AResult: RawByteString; out AError: string): Boolean;
var
  CloseAt: Integer;
  Rest: RawByteString;
  Token: string;
  ValueAt: Integer;
begin
  AResult := '';
  Rest := ASource;
  repeat
    CloseAt := Pos('__', Rest);
    if CloseAt = 0 then
    begin
      AResult := AResult + Rest;
      Break;
    end;
    AResult := AResult + Copy(Rest, 1, CloseAt - 1);
    Delete(Rest, 1, CloseAt + 1);
    CloseAt := Pos('__', Rest);
    if CloseAt = 0 then
    begin
      AResult := AResult + '__' + Rest;
      Break;
    end;
    Token := Copy(Rest, 1, CloseAt - 1);
    Delete(Rest, 1, CloseAt + 1);
    ValueAt := VarIndexOf(AVariables, Token);
    if ValueAt < 0 then
    begin
      AError := 'Unknown template variable "__' + Token + '__" (' +
        ImportReasonUnresolvedVariable + ') in "' + ARelPath + '".';
      Exit(False);
    end;
    AResult := AResult + AVariables.ValueFromIndex[ValueAt];
  until Rest = '';
  AError := '';
  Result := True;
end;

function RenameProjectStem(const ARelPath, AProjectFile: string;
  AVariables: TStrings; const ASourceRel: string;
  out ARenamed: RawByteString; out AError: string): Boolean;
var
  RenamedText: RawByteString;
begin
  RenamedText := ARelPath;
  if (AProjectFile <> '') and SameText(
    ChangeFileExt(ExtractFileName(ARelPath), ''), AProjectFile) then
    RenamedText := ExtractFilePath(ARelPath) + '__ProjName__' +
      ExtractFileExt(ARelPath);
  Result := SubstituteImportText(RenamedText, AVariables, ASourceRel,
    ARenamed, AError);
end;

function SubstituteExportText(const ASource: RawByteString;
  const AProjectName: string; out AResult: RawByteString;
  out AError: string): Boolean;
begin
  AResult := '';
  if AProjectName = '' then
  begin
    AError := 'The export substitution needs a project name.';
    Exit(False);
  end;
  AResult := StringReplace(ASource, AProjectName, '__ProjName__',
    [rfReplaceAll]);
  AError := '';
  Result := True;
end;

function RenameExportStem(const ARelPath, AProjectName: string
  ): string;
begin
  Result := ARelPath;
  if AProjectName = '' then
    Exit;
  if SameText(ChangeFileExt(ExtractFileName(ARelPath), ''),
    AProjectName) then
    Result := ExtractFilePath(ARelPath) + '__ProjName__' +
      ExtractFileExt(ARelPath);
end;

const
  ExportOriginDir = '.tyfpcode';
  ExportOriginFile = 'template-origin.json';
  ExportOriginSchema = 'tyfpcode-template-origin/v1';

function EscapeOriginText(const AText: string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 1 to Length(AText) do
    if AText[Index] = '\' then
      Result := Result + '\\'
    else if AText[Index] = '"' then
      Result := Result + '\"'
    else
      Result := Result + AText[Index];
end;

function OriginSlashPath(const ARelPath: string): string;
var
  Index: Integer;
begin
  Result := ARelPath;
  for Index := 1 to Length(Result) do
    if Result[Index] = '\' then
      Result[Index] := '/';
end;

function BuildExportOrigin(
  const APlan: TTyGenerationPlan): RawByteString;
var
  Index: Integer;
  Line: RawByteString;
begin
  Result := '{'#10 +
    '  "schema": "' + ExportOriginSchema + '",'#10 +
    '  "id": "' + EscapeOriginText(APlan.TemplateId) + '",'#10 +
    '  "source": "' + EscapeOriginText(APlan.Origin) + '",'#10 +
    '  "version": "' +
    EscapeOriginText(APlan.TemplateVersion) + '",'#10 +
    '  "parameters": {},'#10 + '  "files": [';
  for Index := 0 to APlan.FileCount - 1 do
  begin
    Line := '{"path": "' + EscapeOriginText(
      OriginSlashPath(APlan.Files[Index].RelPath)) +
      '", "md5": "' +
      HashOfBytes(StagedBytesFor(APlan.Files[Index])) + '"}';
    if Index = 0 then
      Result := Result + #10 + '    ' + Line
    else
      Result := Result + ','#10 + '    ' + Line;
  end;
  if APlan.FileCount = 0 then
    Result := Result + ']'
  else
    Result := Result + #10 + '  ]';
  Result := Result + #10 + '}'#10;
end;

function FoldTargetKey(const ARelPath: string): string;
var
  Index: Integer;
begin
  Result := ARelPath;
  for Index := 1 to Length(Result) do
    if Result[Index] = '/' then
      Result[Index] := '\';
  while (Result <> '') and (Result[Length(Result)] = '\') do
    SetLength(Result, Length(Result) - 1);
  Result := LowerCase(Result);
end;

function ExactTargetKey(const ARelPath: string): string;
var
  Index: Integer;
begin
  Result := ARelPath;
  for Index := 1 to Length(Result) do
    if Result[Index] = '/' then
      Result[Index] := '\';
  while (Result <> '') and (Result[Length(Result)] = '\') do
    SetLength(Result, Length(Result) - 1);
end;

function TLazarusTemplateCompatibilityProvider.IsRefusedDescriptor(
  const ADescriptorName: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(RefusedDescriptorNames) to
    High(RefusedDescriptorNames) do
    if SameText(RefusedDescriptorNames[Index], ADescriptorName) then
      Exit(True);
  Result := False;
end;

function TLazarusTemplateCompatibilityProvider.TryImportDescriptor(
  const ADescriptorName: string; out AError: string): Boolean;
begin
  if IsRefusedDescriptor(ADescriptorName) then
  begin
    AError := 'Template descriptor "' + ADescriptorName +
      '" is refused (' + ImportReasonRefusedDescriptor +
      '): code-defined descriptors execute IDE code and are never' +
      ' wrapped as declarative output.';
    Exit(False);
  end;
  AError := 'Template descriptor "' + ADescriptorName +
    '" is unknown (' + ImportReasonUnknownDescriptor +
    '): descriptor execution is never silently declarative.';
  Result := False;
end;

function TLazarusTemplateCompatibilityProvider.DecidePostAction(
  const AKind, ATarget: string): TTyPostActionDecision;
begin
  Result := TTyBuiltinPostActionPolicy.Decide(AKind, ATarget);
end;

function TLazarusTemplateCompatibilityProvider.TryBuildPlan(
  const ASourceDir: string; const AVariables, ADecisions: TStrings;
  const ATargetDir: string; out APlan: TTyGenerationPlan;
  out AError: string): Boolean;
var
  Base: string;
  Defaults: TStringList;
  Dirs: TStringList;
  Effective: TStringList;
  ExactSeen: TStringList;
  Excludes: TStringList;
  Files: TStringList;
  FoldedFirst: TStringList;
  FoldedSeen: TStringList;
  Index: Integer;
  DirSlot: Integer;
  HasOriginDir: Boolean;
  OriginPath: string;
  Ini: TMemIniFile;
  IniPath: string;
  OutBytes: RawByteString;
  OutRel: RawByteString;
  Plan: TTyGenerationPlan;
  ProjectFile: string;
  Substituted: RawByteString;
  TemplateName: string;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;

  function NoteKey(const AKey: string; out AErrorText: string
    ): Boolean;
  var
    Exact: string;
    Folded: string;
    SeenAt: Integer;
  begin
    Exact := ExactTargetKey(AKey);
    Folded := FoldTargetKey(AKey);
    if ExactSeen.IndexOf(Exact) >= 0 then
    begin
      AErrorText := PlanReasonDuplicateTarget + ' on "' + AKey +
        '".';
      Exit(False);
    end;
    SeenAt := FoldedSeen.IndexOf(Folded);
    if SeenAt >= 0 then
    begin
      AErrorText := PlanReasonCaseCollision + ' on "' + AKey +
        '" (first seen as "' + FoldedFirst[SeenAt] + '").';
      Exit(False);
    end;
    ExactSeen.Add(Exact);
    FoldedSeen.Add(Folded);
    FoldedFirst.Add(AKey);
    AErrorText := '';
    Result := True;
  end;

begin
  APlan := nil;
  Base := IncludeTrailingPathDelimiter(ASourceDir);
  if not DirectoryExists(ASourceDir) then
  begin
    AError := 'Template source directory "' + ASourceDir +
      '" does not exist.';
    Exit(False);
  end;
  Defaults := TStringList.Create;
  Defaults.NameValueSeparator := '=';
  Defaults.CaseSensitive := True;
  Effective := TStringList.Create;
  Effective.NameValueSeparator := '=';
  Effective.CaseSensitive := True;
  Dirs := SortedKeyList;
  Files := SortedKeyList;
  ExactSeen := TStringList.Create;
  ExactSeen.CaseSensitive := True;
  FoldedSeen := TStringList.Create;
  FoldedSeen.CaseSensitive := True;
  FoldedFirst := TStringList.Create;
  FoldedFirst.CaseSensitive := True;
  Excludes := nil;
  Plan := nil;
  try
    ProjectFile := '';
    TemplateName := ExtractFileName(
      ExcludeTrailingPathDelimiter(ASourceDir));
    IniPath := Base + 'project.ini';
    if FileExists(IniPath) then
    begin
      Ini := TMemIniFile.Create(IniPath);
      try
        ProjectFile := Trim(Ini.ReadString('Project',
          'ProjectFile', ''));
        if Trim(Ini.ReadString('Project', 'Name', '')) <> '' then
          TemplateName := Trim(Ini.ReadString('Project', 'Name',
            ''));
        Excludes := NormalizeExclude(Ini.ReadString('Project',
          'Exclude', ''));
        Ini.ReadSectionValues('Variables', Defaults);
      finally
        Ini.Free;
      end;
    end;
    if Excludes = nil then
      Excludes := NormalizeExclude('');
    for Index := 0 to Defaults.Count - 1 do
      Effective.Values[Defaults.Names[Index]] :=
        Defaults.ValueFromIndex[Index];
    if AVariables <> nil then
      for Index := 0 to AVariables.Count - 1 do
        Effective.Values[AVariables.Names[Index]] :=
          AVariables.ValueFromIndex[Index];
    CollectImportTree(ExcludeTrailingPathDelimiter(ASourceDir), '',
      Dirs, Files);
    Plan := TTyGenerationPlan.Create(LazarusImportTemplateIdPrefix +
      TemplateName, LazarusImportTemplateVersion,
      TemplateSourceLazarusImport);
    for Index := 0 to Dirs.Count - 1 do
    begin
      if not SubstituteImportText(Dirs[Index], Effective,
        Dirs[Index], OutRel, AError) then
      begin
        Plan.Free;
        Exit(False);
      end;
      if not NoteKey(OutRel, AError) then
      begin
        Plan.Free;
        Exit(False);
      end;
      Plan.AddDirectory(OutRel);
    end;
    for Index := 0 to Files.Count - 1 do
    begin
      if not RenameProjectStem(Files[Index], ProjectFile,
        Effective, Files[Index], OutRel, AError) then
      begin
        Plan.Free;
        Exit(False);
      end;
      if not NoteKey(OutRel, AError) then
      begin
        Plan.Free;
        Exit(False);
      end;
      OutBytes := ReadSourceBytes(Base + Files[Index]);
      if IsExcludedBinary(Excludes, Files[Index]) or
        IsBinaryContent(OutBytes) then
        Plan.AddBinaryFile(OutRel, OutBytes,
          DecisionFor(ADecisions, OutRel))
      else
      begin
        if not SubstituteImportText(OutBytes, Effective,
          Files[Index], Substituted, AError) then
        begin
          Plan.Free;
          Exit(False);
        end;
        Plan.AddTextFile(OutRel, PlanTextEncodingUtf8,
          PlanLineEndingCrlf, Substituted,
          DecisionFor(ADecisions, OutRel));
      end;
    end;
    OriginPath := ExportOriginDir + PathDelim + ExportOriginFile;
    HasOriginDir := False;
    for DirSlot := 0 to Plan.DirectoryCount - 1 do
      if SameText(Plan.Directories[DirSlot].RelPath,
        ExportOriginDir) then
      begin
        HasOriginDir := True;
        Break;
      end;
    if not HasOriginDir then
      Plan.AddDirectory(ExportOriginDir);
    Plan.AddTextFile(OriginPath, PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildExportOrigin(Plan));
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, ATargetDir);
    finally
      Validator.Free;
    end;
    if not Validation.IsValid then
    begin
      AError := 'Generation plan is invalid: ' +
        Validation.Violations[0].Reason + ' on "' +
        Validation.Violations[0].Target + '".';
      Plan.Free;
      Exit(False);
    end;
    APlan := Plan;
    AError := '';
    Result := True;
  finally
    Defaults.Free;
    Effective.Free;
    Dirs.Free;
    Files.Free;
    ExactSeen.Free;
    FoldedSeen.Free;
    FoldedFirst.Free;
    Excludes.Free;
  end;
end;

function TLazarusTemplateCompatibilityProvider.TryExportInventory(
  const ASourceDir: string; out AIncluded, AExcluded: TStringList;
  out AError: string): Boolean;
begin
  AIncluded := nil;
  AExcluded := nil;
  if not DirectoryExists(ASourceDir) then
  begin
    AError := 'The export source directory is missing: "' +
      ASourceDir + '".';
    Exit(False);
  end;
  AIncluded := SortedKeyList;
  AExcluded := SortedKeyList;
  CollectExportInventory(ASourceDir, '', AIncluded, AExcluded);
  AError := '';
  Result := True;
end;

function TLazarusTemplateCompatibilityProvider.TryExportDependencies(
  const ALpkPath: string; APlan: TTyGenerationPlan;
  out AError: string): Boolean;
var
  Index: Integer;
  Package: TTyPackage;
  Reason: string;
begin
  if APlan = nil then
  begin
    AError := 'The export dependency recording needs a plan.';
    Exit(False);
  end;
  if not TTyLpkProvider.TryOpen(ALpkPath, Package, Reason) then
  begin
    AError := Reason;
    Exit(False);
  end;
  try
    for Index := 0 to Package.RequiredCount - 1 do
      APlan.AddDependency(Package.Required[Index], '');
  finally
    Package.Free;
  end;
  AError := '';
  Result := True;
end;

function TLazarusTemplateCompatibilityProvider.TryBuildExportPlan(
  const ASourceDir, AProjectName: string;
  const ALpkPath, ATargetDir: string;
  out APlan: TTyGenerationPlan; out AError: string): Boolean;
var
  Base: string;
  Claimed: Boolean;
  DirSeen: TStringList;
  Excluded: TStringList;
  Included: TStringList;
  Index: Integer;
  OriginPath: string;
  OutBytes: RawByteString;
  OutPath: string;
  Parent: string;
  Plan: TTyGenerationPlan;
  Rel: string;
  Substituted: RawByteString;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  APlan := nil;
  if not DirectoryExists(ASourceDir) then
  begin
    AError := 'The export source directory is missing: "' +
      ASourceDir + '".';
    Exit(False);
  end;
  if AProjectName = '' then
  begin
    AError := 'The export plan needs a project name.';
    Exit(False);
  end;
  Included := SortedKeyList;
  Excluded := SortedKeyList;
  DirSeen := SortedKeyList;
  Plan := TTyGenerationPlan.Create(LazarusExportTemplateIdPrefix +
    AProjectName, LazarusImportTemplateVersion,
    TemplateSourceLazarusImport);
  try
    Base := IncludeTrailingPathDelimiter(ASourceDir);
    CollectExportInventory(ASourceDir, '', Included, Excluded);
    for Index := 0 to Included.Count - 1 do
    begin
      Rel := Included[Index];
      OutPath := RenameExportStem(Rel, AProjectName);
      Parent := ExcludeTrailingPathDelimiter(
        ExtractFilePath(OutPath));
      if (Parent <> '') and (DirSeen.IndexOf(Parent) < 0) then
      begin
        DirSeen.Add(Parent);
        Plan.AddDirectory(Parent);
      end;
      OutBytes := ReadSourceBytes(Base + Rel);
      if IsBinaryContent(OutBytes) then
        Plan.AddBinaryFile(OutPath, OutBytes)
      else
      begin
        if not SubstituteExportText(OutBytes, AProjectName,
          Substituted, AError) then
        begin
          Plan.Free;
          Exit(False);
        end;
        Plan.AddTextFile(OutPath, PlanTextEncodingUtf8,
          PlanLineEndingCrlf, Substituted);
      end;
    end;
    if ALpkPath <> '' then
      if not TryExportDependencies(ALpkPath, Plan, AError) then
      begin
        Plan.Free;
        Exit(False);
      end;
    OriginPath := ExportOriginDir + PathDelim + ExportOriginFile;
    Claimed := False;
    for Index := 0 to Plan.FileCount - 1 do
      if SameText(Plan.Files[Index].RelPath, OriginPath) then
      begin
        Claimed := True;
        Break;
      end;
    if not Claimed then
    begin
      if DirSeen.IndexOf(ExportOriginDir) < 0 then
      begin
        DirSeen.Add(ExportOriginDir);
        Plan.AddDirectory(ExportOriginDir);
      end;
      Plan.AddTextFile(OriginPath, PlanTextEncodingUtf8,
        PlanLineEndingCrlf, BuildExportOrigin(Plan));
    end;
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, ATargetDir);
    finally
      Validator.Free;
    end;
    if not Validation.IsValid then
    begin
      AError := 'Generation plan is invalid: ' +
        Validation.Violations[0].Reason + ' on "' +
        Validation.Violations[0].Target + '".';
      Plan.Free;
      Exit(False);
    end;
    APlan := Plan;
    AError := '';
    Result := True;
  finally
    Included.Free;
    Excluded.Free;
    DirSeen.Free;
  end;
end;

function TLazarusTemplateCompatibilityProvider.CommitImport(
  const APlan: TTyGenerationPlan; const AStagingDir, ATargetDir: string;
  ADocuments: TTyDocumentStore): TTyCommitResult;
var
  Committer: TTyPlanCommitter;
  Index: Integer;
begin
  Result := Default(TTyCommitResult);
  if APlan <> nil then
    for Index := 0 to APlan.PostActionCount - 1 do
      if DecidePostAction(APlan.PostActions[Index].Kind,
        APlan.PostActions[Index].Target) = padRefused then
      begin
        Result.Success := False;
        Result.GraphEditsPending := APlan.GraphEditCount;
        Result.DependenciesPending := APlan.DependencyCount;
        Result.Error := 'Post action "' +
          APlan.PostActions[Index].Kind + '" on "' +
          APlan.PostActions[Index].Target + '" is refused.';
        Exit;
      end;
  Committer := TTyPlanCommitter.Create;
  try
    Result := Committer.Commit(APlan, AStagingDir, ATargetDir,
      ADocuments);
  finally
    Committer.Free;
  end;
end;

function TLazarusTemplateCompatibilityProvider.CommitExport(
  const APlan: TTyGenerationPlan; const AStagingDir, ATargetDir: string;
  ADocuments: TTyDocumentStore): TTyCommitResult;
var
  Committer: TTyPlanCommitter;
  Index: Integer;
begin
  Result := Default(TTyCommitResult);
  if (APlan = nil) or not APlan.IsResolved then
  begin
    Result.Success := False;
    Result.Error := 'The export commit needs a resolved plan.';
    Exit;
  end;
  for Index := 0 to APlan.PostActionCount - 1 do
    if DecidePostAction(APlan.PostActions[Index].Kind,
      APlan.PostActions[Index].Target) = padRefused then
    begin
      Result.Success := False;
      Result.GraphEditsPending := APlan.GraphEditCount;
      Result.DependenciesPending := APlan.DependencyCount;
      Result.Error := 'Post action "' +
        APlan.PostActions[Index].Kind + '" on "' +
        APlan.PostActions[Index].Target + '" is refused.';
      Exit;
    end;
  Committer := TTyPlanCommitter.Create;
  try
    Result := Committer.Commit(APlan, AStagingDir, ATargetDir,
      ADocuments);
  finally
    Committer.Free;
  end;
end;

function TryCheckOriginDrift(const ATreeDir: string;
  out ADrift: TTyOriginDrift; out ADrifted: TStringList;
  out AError: string): Boolean;
var
  At: Integer;
  DiskBytes: RawByteString;
  DiskHash: string;
  EndAt: Integer;
  ExpectHash: string;
  ExpectPath: string;
  Full: string;
  Line: string;
  Origin: string;
  OriginBytes: RawByteString;
  OriginFile: string;
  Rel: string;
  Rows: TStringList;
begin
  ADrift := odMissing;
  ADrifted := nil;
  OriginFile := IncludeTrailingPathDelimiter(ATreeDir) +
    ExportOriginDir + PathDelim + ExportOriginFile;
  if not FileExists(OriginFile) then
  begin
    ADrifted := TStringList.Create;
    AError := '';
    Result := True;
    Exit;
  end;
  OriginBytes := ReadSourceBytes(OriginFile);
  Origin := string(OriginBytes);
  Rows := TStringList.Create;
  try
    At := 1;
    while True do
    begin
      At := PosEx('{"path": "', Origin, At);
      if At = 0 then
        Break;
      Inc(At, Length('{"path": "'));
      Line := Copy(Origin, At, MaxInt);
      EndAt := Pos('"', Line);
      ExpectPath := Copy(Line, 1, EndAt - 1);
      At := At + EndAt;
      At := PosEx('"md5": "', Origin, At);
      if At = 0 then
      begin
        AError := 'The template origin names no hash for "' +
          ExpectPath + '".';
        Exit(False);
      end;
      Inc(At, Length('"md5": "'));
      Line := Copy(Origin, At, MaxInt);
      EndAt := Pos('"', Line);
      ExpectHash := Copy(Line, 1, EndAt - 1);
      At := At + EndAt;
      Rows.Add(ExpectPath + '=' + ExpectHash);
    end;
    ADrifted := TStringList.Create;
    try
      for At := 0 to Rows.Count - 1 do
      begin
        ExpectPath := Rows.Names[At];
        ExpectHash := Rows.ValueFromIndex[At];
        Rel := ExpectPath;
        Rel := StringReplace(Rel, '/', PathDelim, [rfReplaceAll]);
        Full := IncludeTrailingPathDelimiter(ATreeDir) + Rel;
        if not FileExists(Full) then
        begin
          ADrifted.Add(ExpectPath);
          Continue;
        end;
        DiskBytes := ReadSourceBytes(Full);
        DiskHash := HashOfBytes(DiskBytes);
        if not SameText(DiskHash, ExpectHash) then
          ADrifted.Add(ExpectPath);
      end;
      if ADrifted.Count = 0 then
        ADrift := odClean
      else
        ADrift := odDrifted;
      AError := '';
      Result := True;
    except
      ADrifted.Free;
      raise;
    end;
  finally
    Rows.Free;
  end;
end;

end.
