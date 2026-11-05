unit test_generationplan;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.core.document, tyfpcode.core.documentstore, test_support;

type
  TGenerationPlanTests = class(TTestCase)
  private
    FRoot: string;
    function StagingDir: string;
    function TargetDir: string;
    function BuildUnitText(const AUnitName: string;
      AProcedures: Integer): RawByteString;
    function BuildRealisticPlan: TTyGenerationPlan;
    procedure SeedTargetForRealisticPlan;
    function SnapshotTree(const ADir: string): TStringList;
    function HasViolation(const AValidation: TTyPlanValidation;
      const AReason, ATarget: string): Boolean;
    function JournalStatuses(const AJournalPath: string;
      const AStatus: string): TStringList;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure PreviewNamesTheTreeAndConflicts;
    procedure ResolvedPlanRejectsFurtherMutation;
    procedure RealisticTreeStagesValidatesAndCommits;
    procedure PathAndNameRulesRefuseUnsafeTargets;
    procedure BinaryEncodingAndSizeRulesRefuse;
    procedure ModifyWithoutADecisionRefusesSilentOverwrite;
    procedure PascalLfmAndGraphRulesRefusePartialTrees;
    procedure ShellScriptInitializationRefusesByName;
    procedure LateStepFailureRollsBackToIdenticalBytes;
    procedure JournalFollowsTheM15Shape;
    procedure CancelDiscardsStagingAndLeavesTargetUntouched;
    procedure InvalidPlanRefusesCommit;
    procedure UnrecoverableRollbackStepIsReportedPrecisely;
    procedure CommitRoutesOpenDocumentsThroughVersionedEdits;
    procedure CommitRollbackRestoresOpenDocumentText;
    procedure CommitRefusesWhenOpenDocumentHasUnsavedChanges;
    procedure CommitReloadsACleanButStaleOpenDocument;
    procedure PendingGraphEditsPerformNoTargetWrites;
    procedure RollbackSkipsPreExistingDirectories;
    procedure ModifyRaceAtExecutionRefuses;
    procedure EscapedStepRefusesAtExecution;
    procedure CommitRefusesBinaryStepOntoAnOpenDocumentPath;
    procedure CommitWritesBinaryStepWithNoOpenDocument;
  end;

  TLateFailingCommitter = class(TTyPlanCommitter)
  public
    FailAtSeq: Integer;
    FailRestore: Boolean;
  protected
    procedure WriteStepFile(ASeq: Integer; const APath: string;
      const ABytes: RawByteString); override;
    procedure RestoreStepFile(ASeq: Integer; const ABackup,
      ATarget: string); override;
  end;

implementation

const
  OldKeepText = 'unit keep;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;
  NewKeepText = 'unit keep;'#13#10'interface'#13#10'const Version = 2;'#13#10'implementation'#13#10'end.'#13#10;
  HeldText = 'unit held;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;
  ValidLfmText = 'object MainForm: TMainForm'#13#10'  Caption = ''Hi'''#13#10'end'#13#10;
  OldIconBytes: RawByteString = 'ICON' + #0 + #$1A + 'old-tail';
  NewIconBytes: RawByteString = 'ICON' + #0 + #$1A + 'new-tail';

function HexOfBytes(const ABytes: RawByteString): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 1 to Length(ABytes) do
    Result := Result + IntToHex(Ord(ABytes[Index]), 2);
end;

procedure TLateFailingCommitter.WriteStepFile(ASeq: Integer;
  const APath: string; const ABytes: RawByteString);
begin
  if ASeq = FailAtSeq then
  begin
    inherited WriteStepFile(ASeq, APath,
      Copy(ABytes, 1, Length(ABytes) div 2));
    raise Exception.Create('injected-late-failure');
  end;
  inherited WriteStepFile(ASeq, APath, ABytes);
end;

procedure TLateFailingCommitter.RestoreStepFile(ASeq: Integer;
  const ABackup, ATarget: string);
begin
  if FailRestore then
    raise Exception.Create('cannot-restore ' + ATarget);
  inherited RestoreStepFile(ASeq, ABackup, ATarget);
end;

type
  TRacePlanCommitter = class(TTyPlanCommitter)
  public
    VictimPath: string;
  protected
    procedure BeforeBuildSteps; override;
  end;

  TEscapePlanCommitter = class(TTyPlanCommitter)
  public
    OutsidePath: string;
  protected
    function StepTargetPath(const ATargetDir,
      ARelPath: string): string; override;
  end;

procedure TRacePlanCommitter.BeforeBuildSteps;
begin
  inherited BeforeBuildSteps;
  if VictimPath <> '' then
    SysUtils.DeleteFile(VictimPath);
end;

function TEscapePlanCommitter.StepTargetPath(const ATargetDir,
  ARelPath: string): string;
begin
  if OutsidePath <> '' then
    Exit(OutsidePath);
  Result := inherited StepTargetPath(ATargetDir, ARelPath);
end;

procedure TGenerationPlanTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-genplan-');
end;

procedure TGenerationPlanTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the generation plan temp directory is removed: ' +
    FailedPath, Removed);
end;

function TGenerationPlanTests.StagingDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'staging';
end;

function TGenerationPlanTests.TargetDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'target';
end;

function TGenerationPlanTests.BuildUnitText(const AUnitName: string;
  AProcedures: Integer): RawByteString;
var
  Index: Integer;
begin
  Result := 'unit ' + AUnitName + ';' + #13#10 + 'interface' + #13#10 +
    'uses Classes, SysUtils;' + #13#10;
  for Index := 1 to AProcedures do
    Result := Result + 'procedure Step' + IntToStr(Index) +
      '; forward;' + #13#10;
  Result := Result + 'implementation' + #13#10;
  for Index := 1 to AProcedures do
    Result := Result + 'procedure Step' + IntToStr(Index) +
      ';' + #13#10 + 'begin' + #13#10 +
      '  WriteLn(''Step' + IntToStr(Index) + ''');' + #13#10 +
      'end;' + #13#10;
  Result := Result + 'end.' + #13#10;
end;

function TGenerationPlanTests.BuildRealisticPlan: TTyGenerationPlan;
var
  Index: Integer;
  Manifest: TTyTemplateManifest;
  Resolved: TTyResolvedParameter;
  Error: string;
begin
  Result := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  Manifest := TTyTemplateManifest.Create('tpl.console',
    'Console Project', TemplateSourceBuiltin, '1.0', takProject);
  try
    Manifest.AddParameter('MainClass', tikClassName, 'TMain',
      'Main class', True, True);
    AssertTrue('the realistic plan resolves a typed parameter',
      Manifest.TryResolveValue('MainClass', 'TMain', Resolved, Error));
    Result.AddResolvedParameter(Resolved);
  finally
    Manifest.Free;
  end;
  Result.AddDirectory('src');
  Result.AddDirectory('src' + PathDelim + 'core');
  Result.AddTextFile('readme.md', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'Console template' + #13#10 + 'Gruess-' + #$C3#$BC + #$CE#$B1 +
    #$E4#$B8#$AD + '-ok' + #13#10);
  Result.AddTextFile('program.lpr', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'program generated;'#13#10'begin'#13#10'  WriteLn(''Hi'');'#13#10'end.'#13#10);
  for Index := 1 to 5 do
    Result.AddTextFile('src' + PathDelim + 'core' + PathDelim +
      'unit' + IntToStr(Index) + '.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('unit' + IntToStr(Index), 12));
  Result.AddTextFile('mainform.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf, BuildUnitText('mainform', 2));
  Result.AddTextFile('mainform.lfm', PlanTextEncodingUtf8,
    PlanLineEndingCrlf, ValidLfmText);
  Result.AddBinaryFile('icon.ico', 'ICON' + #0 + #$1A + 'binary-tail');
  Result.AddTextFile('notes.txt', PlanTextEncodingUtf8,
    PlanLineEndingCrlf, 'line1'#10'line2'#10);
  Result.AddModifyText('keep.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
  Result.AddModifyText('same.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf, OldKeepText);
  Result.AddModifyText('held.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf, NewKeepText, PlanDecisionKeep);
  Result.AddTextFile('last.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf, BuildUnitText('last', 2));
  Result.AddConflict('same.pas', 'identical',
    'the target already carries these bytes', '');
  Result.AddConflict('held.pas', 'modify',
    'the user kept the existing file', PlanDecisionKeep);
  Result.AddPostAction(PostActionOpenDocument, 'program.lpr');
  for Index := 1 to 5 do
    Result.AddGraphEdit('src' + PathDelim + 'core' + PathDelim +
      'unit' + IntToStr(Index) + '.pas', 'unit' + IntToStr(Index));
  Result.AddGraphEdit('mainform.pas', 'mainform');
  Result.AddDependency('TyControls', '3.0.0');
  Result.Resolve;
end;

procedure TGenerationPlanTests.SeedTargetForRealisticPlan;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'same.pas',
    OldKeepText);
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'held.pas',
    HeldText);
end;

procedure CollectTreeFiles(const ADir, ARelBase: string;
  AList: TStringList);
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
        CollectTreeFiles(Entry, Rel, AList)
      else
        AList.Values[Rel] := HexOfBytes(ReadTestFile(Entry));
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
end;

function TGenerationPlanTests.SnapshotTree(const ADir: string): TStringList;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.NameValueSeparator := '=';
  if DirectoryExists(ADir) then
    CollectTreeFiles(ADir, '', Result);
end;

function TGenerationPlanTests.HasViolation(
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

function TGenerationPlanTests.JournalStatuses(const AJournalPath,
  AStatus: string): TStringList;
var
  Lines: TStringList;
  Index: Integer;
begin
  Result := TStringList.Create;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(AJournalPath);
    for Index := 0 to Lines.Count - 1 do
      if Pos('"status":"' + AStatus + '"', Lines[Index]) > 0 then
        Result.Add(Lines[Index]);
  finally
    Lines.Free;
  end;
end;

procedure TGenerationPlanTests.PreviewNamesTheTreeAndConflicts;
var
  Plan: TTyGenerationPlan;
  Text: string;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddDirectory('src');
    Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('main', 1));
    Plan.AddConflict('keep.pas', 'modify',
      'the target differs and needs a decision', '');
    Plan.AddPostAction(PostActionOpenDocument, 'main.pas');
    Plan.Resolve;
    Text := Plan.Preview.Text;
    AssertTrue('the preview names the created directory',
      Pos('src', Text) > 0);
    AssertTrue('the preview names the created file',
      Pos('main.pas', Text) > 0);
    AssertTrue('the preview names the conflict target',
      Pos('keep.pas', Text) > 0);
    AssertTrue('the preview names the post action',
      Pos(PostActionOpenDocument, Text) > 0);
    AssertTrue('the preview names the template',
      Pos('tpl.console', Text) > 0);
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.ResolvedPlanRejectsFurtherMutation;
var
  Plan: TTyGenerationPlan;
  Raised: Boolean;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddDirectory('src');
    Plan.Resolve;
    AssertTrue('the plan reports itself resolved', Plan.IsResolved);
    Raised := False;
    try
      Plan.AddTextFile('late.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, BuildUnitText('late', 1));
    except
      on E: ETyPlanError do
        Raised := Pos('immutable', E.Message) > 0;
    end;
    AssertTrue('adding to a resolved plan refuses as immutable',
      Raised);
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.RealisticTreeStagesValidatesAndCommits;
var
  Committer: TTyPlanCommitter;
  ExpectedIcon: RawByteString;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  Snapshot: TStringList;
  Stager: TTyPlanStager;
  Staged: TStringList;
  Validator: TTyPlanValidator;
  Validation: TTyPlanValidation;
begin
  SeedTargetForRealisticPlan;
  Plan := BuildRealisticPlan;
  try
    AssertEquals('the realistic plan carries fifteen files', 15,
      Plan.FileCount);
    AssertEquals('the realistic plan carries two directories', 2,
      Plan.DirectoryCount);
    AssertTrue('the class name travels through planning with its kind',
      Plan.Parameters[0].InputKind = tikClassName);
    Stager := TTyPlanStager.Create;
    try
      Stager.Stage(Plan, StagingDir);
    finally
      Stager.Free;
    end;
    Staged := SnapshotTree(StagingDir);
    try
      AssertEquals('staging holds every plan file', 15, Staged.Count);
      AssertTrue('staging holds the binary icon',
        Staged.IndexOfName('icon.ico') >= 0);
    finally
      Staged.Free;
    end;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertTrue('the realistic plan validates with no violations',
      Validation.IsValid);
    Committer := TTyPlanCommitter.Create;
    try
      Result := Committer.Commit(Plan, StagingDir, TargetDir);
    finally
      Committer.Free;
    end;
    AssertTrue('the realistic commit succeeds', Result.Success);
    AssertEquals('six graph edits stay pending for the provider', 6,
      Result.GraphEditsPending);
    AssertEquals('one dependency stays pending for the provider', 1,
      Result.DependenciesPending);
    AssertEquals('no rollback step reports a non-recoverable effect',
      0, Length(Result.NonRecoverable));
    Snapshot := SnapshotTree(TargetDir);
    try
      AssertEquals('the target holds exactly the plan files', 15,
        Snapshot.Count);
    finally
      Snapshot.Free;
    end;
    AssertEquals('the modified file carries the new bytes',
      RawByteString(NewKeepText),
      ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      'keep.pas'));
    AssertEquals('the kept file is untouched',
      RawByteString(HeldText),
      ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      'held.pas'));
    ExpectedIcon := 'ICON' + #0 + #$1A + 'binary-tail';
    AssertEquals('the binary survives byte-identically',
      ExpectedIcon,
      ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      'icon.ico'));
    AssertEquals('text lands in the declared line ending',
      RawByteString('line1'#13#10'line2'#13#10),
      ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      'notes.txt'));
    AssertTrue('the commit journal exists',
      FileExists(Result.JournalPath));
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.PathAndNameRulesRefuseUnsafeTargets;
var
  Plan: TTyGenerationPlan;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  Plan := TTyGenerationPlan.Create('tpl.evil', '1.0',
    TemplateSourceLazarusImport);
  try
    Plan.AddTextFile('..' + PathDelim + 'escape.pas',
      PlanTextEncodingUtf8, PlanLineEndingCrlf,
      BuildUnitText('escape', 1));
    Plan.AddTextFile('C:' + PathDelim + 'abs.pas',
      PlanTextEncodingUtf8, PlanLineEndingCrlf,
      BuildUnitText('abs', 1));
    Plan.AddTextFile('AUX.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('aux', 1));
    Plan.AddTextFile('bad|name.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('bad', 1));
    Plan.AddTextFile('bad' + #7 + 'name.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('bad', 1));
    Plan.AddTextFile('dup.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('dup', 1));
    Plan.AddTextFile('dup.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('dup', 1));
    Plan.AddTextFile('case.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('caseone', 1));
    Plan.AddTextFile('CASE.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('casetwo', 1));
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertFalse('unsafe targets never validate', Validation.IsValid);
    AssertTrue('dotdot escape refuses',
      HasViolation(Validation, 'path-escape:dotdot', 'escape.pas'));
    AssertTrue('rooted paths refuse',
      HasViolation(Validation, 'path-escape:rooted', 'abs.pas'));
    AssertTrue('reserved names refuse',
      HasViolation(Validation, 'reserved-name', 'AUX.pas'));
    AssertTrue('illegal characters refuse',
      HasViolation(Validation, 'illegal-char', 'bad|name.pas'));
    AssertTrue('control characters refuse with their own reason',
      HasViolation(Validation, 'illegal-char:control', 'bad'));
    AssertTrue('duplicate targets refuse',
      HasViolation(Validation, 'duplicate-target', 'dup.pas'));
    AssertTrue('case collisions refuse',
      HasViolation(Validation, 'case-collision', 'CASE.pas'));
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.BinaryEncodingAndSizeRulesRefuse;
var
  Big: RawByteString;
  Plan: TTyGenerationPlan;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  SetLength(Big, PlanMaxFileBytes + 1);
  if Length(Big) > 0 then
    FillChar(Big[1], Length(Big), Ord('x'));
  Plan := TTyGenerationPlan.Create('tpl.evil', '1.0',
    TemplateSourceLazarusImport);
  try
    Plan.AddTextFile('blob.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, 'unit blob;'#13#10 + #0 + 'tail');
    Plan.AddTextFile('mystery.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, 'unit mystery;' + #$E9 + 'tail');
    Plan.AddTextFile('latin.pas', 'latin-1', PlanLineEndingCrlf,
      BuildUnitText('latin', 1));
    Plan.AddTextFile('native.pas', PlanTextEncodingUtf8, 'native',
      BuildUnitText('native', 1));
    Plan.AddTextFile('huge.txt', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, Big);
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertFalse('binary and encoding faults never validate',
      Validation.IsValid);
    AssertTrue('text substitution in binary refuses',
      HasViolation(Validation, 'binary-conflict', 'blob.pas'));
    AssertTrue('non-UTF-8 text refuses instead of transcoding',
      HasViolation(Validation, 'bad-encoding', 'mystery.pas'));
    AssertTrue('undeclared encodings refuse',
      HasViolation(Validation, 'unsupported-encoding', 'latin.pas'));
    AssertTrue('undeclared line endings refuse',
      HasViolation(Validation, 'unsupported-line-ending',
      'native.pas'));
    AssertTrue('oversized output refuses',
      HasViolation(Validation, 'too-large', 'huge.txt'));
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.ModifyWithoutADecisionRefusesSilentOverwrite;
var
  Plan: TTyGenerationPlan;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) +
    'conflict.pas', OldKeepText);
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) +
    'same.pas', OldKeepText);
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddModifyText('conflict.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, NewKeepText);
    Plan.AddModifyText('same.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, OldKeepText);
    Plan.AddModifyText('decided.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertFalse('an undecided overwrite never validates',
      Validation.IsValid);
    AssertTrue('the refusal names silent overwrite',
      HasViolation(Validation, 'silent-overwrite', 'conflict.pas'));
    AssertFalse('an identical file is not a silent overwrite',
      HasViolation(Validation, 'silent-overwrite', 'same.pas'));
    AssertFalse('a decided overwrite is not a silent overwrite',
      HasViolation(Validation, 'silent-overwrite', 'decided.pas'));
  finally
    Plan.Free;
  end;
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddModifyText('ghost.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertTrue('modifying a missing file refuses',
      HasViolation(Validation, 'modify-missing', 'ghost.pas'));
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.PascalLfmAndGraphRulesRefusePartialTrees;
var
  Plan: TTyGenerationPlan;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddTextFile('nogood.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, 'hello world');
    Plan.AddTextFile('broken.lfm', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, 'not an lfm at all');
    Plan.AddTextFile('lonely.lfm', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, ValidLfmText);
    Plan.AddGraphEdit('ghost.pas', 'ghost');
    Plan.AddDependency('', '1.0');
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertFalse('a partial tree never validates', Validation.IsValid);
    AssertTrue('non-Pascal refuses',
      HasViolation(Validation, 'invalid-pascal', 'nogood.pas'));
    AssertTrue('non-LFM refuses',
      HasViolation(Validation, 'invalid-lfm', 'broken.lfm'));
    AssertTrue('an LFM without its Pascal refuses',
      HasViolation(Validation, 'graph:orphan-lfm', 'lonely.lfm'));
    AssertTrue('a graph edit for an unknown unit refuses',
      HasViolation(Validation, 'graph:unknown-unit', 'ghost.pas'));
    AssertTrue('a dependency without an id refuses',
      HasViolation(Validation, 'invalid-dependency', ''));
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.ShellScriptInitializationRefusesByName;
var
  Offending: string;
  Plan: TTyGenerationPlan;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('main', 1));
    Plan.AddPostAction('Initialize', 'setup.sh');
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertFalse('a shell script labelled as initialization refuses',
      Validation.IsValid);
    AssertTrue('the refusal names the shell-script rule',
      HasViolation(Validation, 'shell-script-init', 'setup.sh'));
    Offending := '';
    if Length(Validation.Violations) > 0 then
      Offending := Validation.Violations[0].Detail;
    AssertTrue('the refusal names the offending action',
      (Pos('Initialize', Offending) > 0) and
      (Pos('setup.sh', Offending) > 0));
  finally
    Plan.Free;
  end;
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('main', 1));
    Plan.AddPostAction(PostActionOpenDocument, 'main.pas');
    Plan.Resolve;
    Validator := TTyPlanValidator.Create;
    try
      Validation := Validator.Validate(Plan, TargetDir);
    finally
      Validator.Free;
    end;
    AssertTrue('a presentation-only post action validates',
      Validation.IsValid);
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.LateStepFailureRollsBackToIdenticalBytes;
var
  After: TStringList;
  Before: TStringList;
  Committer: TLateFailingCommitter;
  DoneLines: TStringList;
  JournalLines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  RolledBack: TStringList;
begin
  SeedTargetForRealisticPlan;
  Before := SnapshotTree(TargetDir);
  try
    Plan := BuildRealisticPlan;
    try
      Committer := TLateFailingCommitter.Create;
      try
        Committer.FailAtSeq := 17;
        Committer.FailRestore := False;
        Result := Committer.Commit(Plan, StagingDir, TargetDir);
      finally
        Committer.Free;
      end;
      AssertFalse('the injected fault fails the commit',
        Result.Success);
      AssertEquals('the failure names the failing step', 17,
        Result.FailedSeq);
      AssertTrue('the error names the injected fault',
        Pos('injected-late-failure', Result.Error) > 0);
      AssertEquals('every completed write step rolls back', 14,
        Result.StepsRolledBack);
      AssertTrue('the commit journal exists',
        FileExists(Result.JournalPath));
      JournalLines := TStringList.Create;
      try
        JournalLines.LoadFromFile(Result.JournalPath);
        AssertEquals('every step starts', 17,
          JournalStatuses(Result.JournalPath, 'start').Count);
        DoneLines := JournalStatuses(Result.JournalPath, 'done');
        try
          AssertEquals('sixteen steps report done', 16,
            DoneLines.Count);
        finally
          DoneLines.Free;
        end;
        RolledBack := JournalStatuses(Result.JournalPath,
          'rolledback');
        try
          AssertEquals('fourteen steps report rolledback', 14,
            RolledBack.Count);
          AssertTrue('rollback runs in reverse order',
            Pos('"seq":14', RolledBack[0]) > 0);
          AssertTrue('rollback ends at the first step',
            Pos('"seq":1', RolledBack[RolledBack.Count - 1]) > 0);
        finally
          RolledBack.Free;
        end;
      finally
        JournalLines.Free;
      end;
    finally
      Plan.Free;
    end;
    After := SnapshotTree(TargetDir);
    try
      AssertEquals('rollback restores identical bytes', Before.Text,
        After.Text);
    finally
      After.Free;
    end;
  finally
    Before.Free;
  end;
end;

procedure TGenerationPlanTests.JournalFollowsTheM15Shape;
var
  Committer: TTyPlanCommitter;
  Found: Boolean;
  Index: Integer;
  Lines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddDirectory('out');
    Plan.AddTextFile('out' + PathDelim + 'new.pas',
      PlanTextEncodingUtf8, PlanLineEndingCrlf,
      BuildUnitText('new', 1));
    Plan.AddModifyText('keep.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
    Plan.Resolve;
    Committer := TTyPlanCommitter.Create;
    try
      Result := Committer.Commit(Plan, StagingDir, TargetDir);
    finally
      Committer.Free;
    end;
    AssertTrue('the journalled commit succeeds', Result.Success);
    AssertTrue('the journal path names the staging commit journal',
      Pos(PlanJournalName, Result.JournalPath) > 0);
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Result.JournalPath);
      AssertEquals('three steps journal start plus done', 6,
        Lines.Count);
      AssertTrue('the first line starts the directory step',
        (Pos('"seq":1', Lines[0]) > 0) and
        (Pos('"op":"create-dir"', Lines[0]) > 0) and
        (Pos('"status":"start"', Lines[0]) > 0));
      AssertTrue('creates journal a null before-hash',
        (Pos('"op":"create-file"', Lines[2]) > 0) and
        (Pos('"hashBefore":null', Lines[2]) > 0));
      AssertTrue('modifies journal the before-hash',
        (Pos('"op":"modify-file"', Lines[4]) > 0) and
        (Pos('"hashBefore":null', Lines[4]) = 0));
      AssertTrue('done lines carry the after-hash',
        Pos('"hashAfter":"', Lines[5]) > 0);
      Found := False;
      for Index := 0 to Lines.Count - 1 do
        if Pos('"status":"rolledback"', Lines[Index]) > 0 then
          Found := True;
      AssertFalse('a clean commit journals no rollback', Found);
    finally
      Lines.Free;
    end;
    AssertTrue('the modify backup survives beside the journal',
      FileExists(IncludeTrailingPathDelimiter(StagingDir) +
      PlanBackupFolderName + PathDelim + 'seq3.bak'));
    AssertEquals('the backup carries the original bytes',
      RawByteString(OldKeepText),
      ReadTestFile(IncludeTrailingPathDelimiter(StagingDir) +
      PlanBackupFolderName + PathDelim + 'seq3.bak'));
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.CancelDiscardsStagingAndLeavesTargetUntouched;
var
  Before: TStringList;
  After: TStringList;
  Plan: TTyGenerationPlan;
  Stager: TTyPlanStager;
begin
  SeedTargetForRealisticPlan;
  Before := SnapshotTree(TargetDir);
  try
    Plan := BuildRealisticPlan;
    try
      Stager := TTyPlanStager.Create;
      try
        Stager.Stage(Plan, StagingDir);
        AssertTrue('staging holds the plan tree before cancel',
          FileExists(IncludeTrailingPathDelimiter(StagingDir) +
          'program.lpr'));
        Stager.DiscardStaging(StagingDir);
        AssertFalse('cancel discards the staging directory',
          DirectoryExists(StagingDir));
      finally
        Stager.Free;
      end;
    finally
      Plan.Free;
    end;
    After := SnapshotTree(TargetDir);
    try
      AssertEquals('cancel leaves the target untouched', Before.Text,
        After.Text);
    finally
      After.Free;
    end;
  finally
    Before.Free;
  end;
end;

procedure TGenerationPlanTests.InvalidPlanRefusesCommit;
var
  After: TStringList;
  Before: TStringList;
  Committer: TTyPlanCommitter;
  Plan: TTyGenerationPlan;
  Raised: Boolean;
  Stager: TTyPlanStager;
begin
  SeedTargetForRealisticPlan;
  Before := SnapshotTree(TargetDir);
  try
    Plan := TTyGenerationPlan.Create('tpl.evil', '1.0',
      TemplateSourceLazarusImport);
    try
      Plan.AddTextFile('..' + PathDelim + 'escape.pas',
        PlanTextEncodingUtf8, PlanLineEndingCrlf,
        BuildUnitText('escape', 1));
      Plan.Resolve;
      Committer := TTyPlanCommitter.Create;
      try
        Raised := False;
        try
          Committer.Commit(Plan, StagingDir, TargetDir);
        except
          on E: ETyPlanError do
            Raised := Pos('path-escape:dotdot', E.Message) > 0;
        end;
        AssertTrue('committing an invalid plan refuses by reason',
          Raised);
      finally
        Committer.Free;
      end;
      Stager := TTyPlanStager.Create;
      try
        AssertTrue('leftover staging exists before discard',
          ForceDirectories(StagingDir));
        WriteTestFile(IncludeTrailingPathDelimiter(StagingDir) +
          'leftover.txt', 'leftover');
        Stager.DiscardStaging(StagingDir);
        AssertFalse('an invalid plan discards staging',
          DirectoryExists(StagingDir));
      finally
        Stager.Free;
      end;
    finally
      Plan.Free;
    end;
    After := SnapshotTree(TargetDir);
    try
      AssertEquals('a refused commit writes nothing', Before.Text,
        After.Text);
    finally
      After.Free;
    end;
  finally
    Before.Free;
  end;
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddDirectory('src');
    Committer := TTyPlanCommitter.Create;
    try
      Raised := False;
      try
        Committer.Commit(Plan, StagingDir, TargetDir);
      except
        on E: ETyPlanError do
          Raised := Pos('not resolved', E.Message) > 0;
      end;
      AssertTrue('committing an unresolved plan refuses', Raised);
    finally
      Committer.Free;
    end;
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.UnrecoverableRollbackStepIsReportedPrecisely;
var
  Committer: TLateFailingCommitter;
  JournalLines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddModifyText('keep.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
    Plan.AddTextFile('new.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('new', 1));
    Plan.Resolve;
    Committer := TLateFailingCommitter.Create;
    try
      Committer.FailAtSeq := 2;
      Committer.FailRestore := True;
      Result := Committer.Commit(Plan, StagingDir, TargetDir);
    finally
      Committer.Free;
    end;
    AssertFalse('the commit fails', Result.Success);
    AssertEquals('no rollback step completes', 0,
      Result.StepsRolledBack);
    AssertEquals('exactly one effect is non-recoverable', 1,
      Length(Result.NonRecoverable));
    AssertTrue('the non-recoverable effect names its target',
      Pos('keep.pas', Result.NonRecoverable[0]) > 0);
    JournalLines := TStringList.Create;
    try
      JournalLines.LoadFromFile(Result.JournalPath);
      AssertEquals('start, done, start, failed journal the run', 4,
        JournalLines.Count);
    finally
      JournalLines.Free;
    end;
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.CommitRoutesOpenDocumentsThroughVersionedEdits;
var
  Committer: TTyPlanCommitter;
  Document: TTyDocument;
  Lines: TStringList;
  Plan: TTyGenerationPlan;
  PriorVersion: QWord;
  Result: TTyCommitResult;
  Store: TTyDocumentStore;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  Store := TTyDocumentStore.Create;
  try
    Store.Open(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas');
    Document := Store.Documents[0];
    AssertFalse('the opened document starts clean',
      Document.Modified);
    PriorVersion := Document.Version;
    Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
      TemplateSourceBuiltin);
    try
      Plan.AddTextFile('new.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, BuildUnitText('new', 1));
      Plan.AddModifyText('keep.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
      Plan.Resolve;
      Committer := TTyPlanCommitter.Create;
      try
        Result := Committer.Commit(Plan, StagingDir, TargetDir,
          Store);
      finally
        Committer.Free;
      end;
      AssertTrue('the document-routed commit succeeds',
        Result.Success);
      AssertEquals('the disk carries the committed bytes',
        RawByteString(NewKeepText),
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'keep.pas'));
      AssertTrue('the open document carries the committed text',
        Pos(UnicodeString('Version = 2'), Document.Text) > 0);
      AssertTrue('the commit lands as one versioned edit',
        Document.Version = PriorVersion + 1);
      AssertFalse('the saved commit leaves nothing unsaved',
        Document.Modified);
      Lines := TStringList.Create;
      try
        Lines.LoadFromFile(Result.JournalPath);
        AssertEquals('the same journal carries both steps', 4,
          Lines.Count);
      finally
        Lines.Free;
      end;
    finally
      Plan.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TGenerationPlanTests.CommitRollbackRestoresOpenDocumentText;
var
  Committer: TLateFailingCommitter;
  Document: TTyDocument;
  Plan: TTyGenerationPlan;
  PriorText: UnicodeString;
  PriorVersion: QWord;
  Result: TTyCommitResult;
  Store: TTyDocumentStore;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  Store := TTyDocumentStore.Create;
  try
    Store.Open(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas');
    Document := Store.Documents[0];
    PriorText := Document.Text;
    PriorVersion := Document.Version;
    Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
      TemplateSourceBuiltin);
    try
      Plan.AddModifyText('keep.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
      Plan.AddTextFile('new.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, BuildUnitText('new', 1));
      Plan.Resolve;
      Committer := TLateFailingCommitter.Create;
      try
        Committer.FailAtSeq := 2;
        Committer.FailRestore := False;
        Result := Committer.Commit(Plan, StagingDir, TargetDir,
          Store);
      finally
        Committer.Free;
      end;
      AssertFalse('the injected fault fails the commit',
        Result.Success);
      AssertEquals('the disk carries the prior bytes again',
        RawByteString(OldKeepText),
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'keep.pas'));
      AssertFalse('the partial file is gone',
        FileExists(IncludeTrailingPathDelimiter(TargetDir) +
        'new.pas'));
      AssertEquals('rollback restores the prior document text',
        PriorText, Document.Text);
      AssertTrue('the two versioned edits both happened',
        Document.Version = PriorVersion + 2);
      AssertTrue('the restored text arrives as an unsaved edit',
        Document.Modified);
      AssertEquals('only the completed step rolls back', 1,
        Result.StepsRolledBack);
    finally
      Plan.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TGenerationPlanTests.CommitRefusesWhenOpenDocumentHasUnsavedChanges;
var
  Committer: TTyPlanCommitter;
  Document: TTyDocument;
  Lines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  Store: TTyDocumentStore;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  Store := TTyDocumentStore.Create;
  try
    Store.Open(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas');
    Document := Store.Documents[0];
    Document.ReplaceText(UnicodeString('user unsaved work'));
    AssertTrue('the user edit is unsaved', Document.Modified);
    Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
      TemplateSourceBuiltin);
    try
      Plan.AddModifyText('keep.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
      Plan.Resolve;
      Committer := TTyPlanCommitter.Create;
      try
        Result := Committer.Commit(Plan, StagingDir, TargetDir,
          Store);
      finally
        Committer.Free;
      end;
      AssertFalse('a clobbering commit fails', Result.Success);
      AssertEquals('the failure names the step', 1,
        Result.FailedSeq);
      AssertTrue('the error names the unsaved changes',
        Pos('unsaved changes', Result.Error) > 0);
      AssertEquals('the disk keeps the prior bytes',
        RawByteString(OldKeepText),
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'keep.pas'));
      AssertTrue('the user edit survives the refusal',
        Pos(UnicodeString('user unsaved work'), Document.Text) > 0);
      Lines := TStringList.Create;
      try
        Lines.LoadFromFile(Result.JournalPath);
        AssertEquals('start plus failed journal the refusal', 2,
          Lines.Count);
      finally
        Lines.Free;
      end;
    finally
      Plan.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TGenerationPlanTests.CommitReloadsACleanButStaleOpenDocument;
var
  Committer: TTyPlanCommitter;
  Document: TTyDocument;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  Store: TTyDocumentStore;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  Store := TTyDocumentStore.Create;
  try
    Store.Open(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas');
    Document := Store.Documents[0];
    WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) +
      'keep.pas', BuildUnitText('other', 1));
    AssertFalse('the opened document is clean but stale',
      Document.Modified);
    AssertTrue('the disk moved under the document',
      Document.ExternallyChanged);
    Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
      TemplateSourceBuiltin);
    try
      Plan.AddModifyText('keep.pas', PlanTextEncodingUtf8,
        PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
      Plan.Resolve;
      Committer := TTyPlanCommitter.Create;
      try
        Result := Committer.Commit(Plan, StagingDir, TargetDir,
          Store);
      finally
        Committer.Free;
      end;
      AssertTrue('the commit succeeds after the reload',
        Result.Success);
      AssertEquals('the disk carries the committed bytes',
        RawByteString(NewKeepText),
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'keep.pas'));
      AssertTrue('the reloaded document carries the committed text',
        Pos(UnicodeString('Version = 2'), Document.Text) > 0);
    finally
      Plan.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TGenerationPlanTests.PendingGraphEditsPerformNoTargetWrites;
var
  Committer: TTyPlanCommitter;
  Found: Boolean;
  Index: Integer;
  Lines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  Snapshot: TStringList;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddTextFile('unit1.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('unit1', 1));
    Plan.AddGraphEdit('unit1.pas', 'unit1');
    Plan.AddDependency('TyControls', '3.0.0');
    Plan.Resolve;
    Committer := TTyPlanCommitter.Create;
    try
      Result := Committer.Commit(Plan, StagingDir, TargetDir);
    finally
      Committer.Free;
    end;
    AssertTrue('the commit succeeds', Result.Success);
    AssertEquals('the file step commits', 1, Result.StepsCommitted);
    AssertEquals('the graph edit stays pending', 1,
      Result.GraphEditsPending);
    AssertEquals('the dependency stays pending', 1,
      Result.DependenciesPending);
    Snapshot := SnapshotTree(TargetDir);
    try
      AssertEquals('only the file step writes its target', 1,
        Snapshot.Count);
      AssertTrue('the written target is the plan file',
        Snapshot.IndexOfName('unit1.pas') >= 0);
    finally
      Snapshot.Free;
    end;
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Result.JournalPath);
      AssertEquals('one step journals start plus done', 2,
        Lines.Count);
      Found := False;
      for Index := 0 to Lines.Count - 1 do
        if Pos('"op":"graph', Lines[Index]) > 0 then
          Found := True;
      AssertFalse('no graph op reaches the journal', Found);
    finally
      Lines.Free;
    end;
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.RollbackSkipsPreExistingDirectories;
var
  Committer: TLateFailingCommitter;
  Found: Boolean;
  Index: Integer;
  Lines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  RolledBack: TStringList;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  AssertTrue('the directory already exists before the commit',
    ForceDirectories(IncludeTrailingPathDelimiter(TargetDir) +
    'out'));
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddDirectory('out');
    Plan.AddTextFile('out' + PathDelim + 'new.pas',
      PlanTextEncodingUtf8, PlanLineEndingCrlf,
      BuildUnitText('new', 1));
    Plan.AddTextFile('boom.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('boom', 1));
    Plan.Resolve;
    Committer := TLateFailingCommitter.Create;
    try
      Committer.FailAtSeq := 3;
      Committer.FailRestore := False;
      Result := Committer.Commit(Plan, StagingDir, TargetDir);
    finally
      Committer.Free;
    end;
    AssertFalse('the injected fault fails the commit',
      Result.Success);
    AssertEquals('only the written file rolls back', 1,
      Result.StepsRolledBack);
    RolledBack := JournalStatuses(Result.JournalPath, 'rolledback');
    try
      AssertEquals('one step reports rolledback', 1,
        RolledBack.Count);
      AssertTrue('the file step rolls back',
        Pos('"seq":2', RolledBack[0]) > 0);
    finally
      RolledBack.Free;
    end;
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Result.JournalPath);
      Found := False;
      for Index := 0 to Lines.Count - 1 do
        if (Pos('"seq":1', Lines[Index]) > 0) and
          (Pos('"status":"rolledback"', Lines[Index]) > 0) then
          Found := True;
      AssertFalse('the pre-existing directory never rolls back',
        Found);
    finally
      Lines.Free;
    end;
    AssertTrue('the pre-existing directory survives',
      DirectoryExists(IncludeTrailingPathDelimiter(TargetDir) +
      'out'));
    AssertFalse('the written file is gone',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'out' +
      PathDelim + 'new.pas'));
    AssertFalse('the partial file is gone',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) +
      'boom.pas'));
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.ModifyRaceAtExecutionRefuses;
var
  Committer: TRacePlanCommitter;
  Lines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddModifyText('keep.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, NewKeepText, PlanDecisionOverwrite);
    Plan.Resolve;
    Committer := TRacePlanCommitter.Create;
    try
      Committer.VictimPath :=
        IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas';
      Result := Committer.Commit(Plan, StagingDir, TargetDir);
    finally
      Committer.Free;
    end;
    AssertFalse('the raced commit fails', Result.Success);
    AssertEquals('the failure names the step', 1, Result.FailedSeq);
    AssertTrue('the error names the missing target',
      Pos('does not exist', Result.Error) > 0);
    AssertFalse('nothing recreates the raced file',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) +
      'keep.pas'));
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Result.JournalPath);
      AssertEquals('start plus failed journal the race', 2,
        Lines.Count);
    finally
      Lines.Free;
    end;
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.EscapedStepRefusesAtExecution;
var
  Committer: TEscapePlanCommitter;
  Lines: TStringList;
  Outside: string;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  Snapshot: TStringList;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  Outside := IncludeTrailingPathDelimiter(FRoot) + 'outside.txt';
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
    TemplateSourceBuiltin);
  try
    Plan.AddTextFile('inner.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, BuildUnitText('inner', 1));
    Plan.Resolve;
    Committer := TEscapePlanCommitter.Create;
    try
      Committer.OutsidePath := Outside;
      Result := Committer.Commit(Plan, StagingDir, TargetDir);
    finally
      Committer.Free;
    end;
    AssertFalse('the escaped step fails the commit', Result.Success);
    AssertEquals('the failure names the step', 1, Result.FailedSeq);
    AssertTrue('the error names the escape',
      Pos('escapes the destination', Result.Error) > 0);
    AssertFalse('nothing lands outside the target',
      FileExists(Outside));
    Snapshot := SnapshotTree(TargetDir);
    try
      AssertEquals('the target stays empty', 0, Snapshot.Count);
    finally
      Snapshot.Free;
    end;
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Result.JournalPath);
      AssertEquals('start plus failed journal the escape', 2,
        Lines.Count);
    finally
      Lines.Free;
    end;
  finally
    Plan.Free;
  end;
end;

procedure TGenerationPlanTests.CommitRefusesBinaryStepOntoAnOpenDocumentPath;
var
  Committer: TTyPlanCommitter;
  Lines: TStringList;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  Store: TTyDocumentStore;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'icon.ico',
    OldIconBytes);
  Store := TTyDocumentStore.Create;
  try
    Store.Open(IncludeTrailingPathDelimiter(TargetDir) +
      'icon.ico');
    Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
      TemplateSourceBuiltin);
    try
      Plan.AddModifyBinary('icon.ico', NewIconBytes,
        PlanDecisionOverwrite);
      Plan.Resolve;
      Committer := TTyPlanCommitter.Create;
      try
        Result := Committer.Commit(Plan, StagingDir, TargetDir,
          Store);
      finally
        Committer.Free;
      end;
      AssertFalse('a binary step onto an open document fails',
        Result.Success);
      AssertEquals('the failure names the step', 1,
        Result.FailedSeq);
      AssertTrue('the error names the reason',
        Pos(PlanReasonBinaryOpenDocument, Result.Error) > 0);
      AssertTrue('the error names the document',
        Pos('icon.ico', Result.Error) > 0);
      AssertEquals('the disk keeps the prior bytes',
        OldIconBytes,
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'icon.ico'));
      Lines := TStringList.Create;
      try
        Lines.LoadFromFile(Result.JournalPath);
        AssertEquals('start plus failed journal the refusal', 2,
          Lines.Count);
      finally
        Lines.Free;
      end;
    finally
      Plan.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TGenerationPlanTests.CommitWritesBinaryStepWithNoOpenDocument;
var
  Committer: TTyPlanCommitter;
  Plan: TTyGenerationPlan;
  Result: TTyCommitResult;
  Store: TTyDocumentStore;
begin
  AssertTrue('create the commit target',
    ForceDirectories(TargetDir));
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'keep.pas',
    OldKeepText);
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'icon.ico',
    OldIconBytes);
  Store := TTyDocumentStore.Create;
  try
    Store.Open(IncludeTrailingPathDelimiter(TargetDir) +
      'keep.pas');
    Plan := TTyGenerationPlan.Create('tpl.console', '1.0',
      TemplateSourceBuiltin);
    try
      Plan.AddModifyBinary('icon.ico', NewIconBytes,
        PlanDecisionOverwrite);
      Plan.Resolve;
      Committer := TTyPlanCommitter.Create;
      try
        Result := Committer.Commit(Plan, StagingDir, TargetDir,
          Store);
      finally
        Committer.Free;
      end;
      AssertTrue('the binary commit succeeds', Result.Success);
      AssertEquals('the disk carries the committed bytes',
        NewIconBytes,
        ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
        'icon.ico'));
    finally
      Plan.Free;
    end;
  finally
    Store.Free;
  end;
end;

initialization
  RegisterTest(TGenerationPlanTests);

end.
