unit test_controller_build;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.controller, tyfpcode.build.diagnostics,
  tyfpcode.core.process, tyfpcode.core.toolchain, tyfpcode.core.textsurface,
  tyfpcode.build.outputsurface,
  test_controller, test_editor_binding, test_support;

type
  TControllerBuildIntegrationTests = class(TTestCase)
  private
    FController: TAppController;
    FDialogs: TFakeAppDialogs;
    FDialogsRef: ITyAppDialogs;
    FEditorSurface: TFakeTextSurface;
    FEditorSurfaceRef: ITyTextSurface;
    FOutputSurface: TFakeOutputSurface;
    FOutputSurfaceRef: ITyOutputSurface;
    FOutputView: TTyOutputView;
    FRoot: string;
    function DriveToIdle(ATimeoutMs: QWord): Boolean;
    function DriveUntilRowContains(const AMarker: string;
      ATimeoutMs: QWord): Boolean;
    function StageCorpusProject(const ALprText: RawByteString): string;
    function StageFixture(const AName: string): string;
    function WriteSource(const AName: string; const AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RealFpcBuildOfABrokenSourceBindsItsDiagnostic;
    procedure RealLazBuildOfAProjectProducesTheDeclaredArtifact;
    procedure RealLazBuildOfABrokenProjectNavigatesIntoTheNamedUnit;
    procedure RealHelloRunsTheEditedProgramAndReportsExitZero;
    procedure RealLoopIsStoppedAndItsTerminationIsObserved;
  end;

implementation

const
  ProductVersionForTests = '0.1.0.99';
  RealBuildPollMs = 5;
  RealBuildTimeoutMs = QWord(120000);
  RealRunTimeoutMs = QWord(60000);
  RealStopTimeoutMs = QWord(15000);

function RealWorkerPath: string;
begin
  Result := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..' + PathDelim +
    'build' + PathDelim + 'bin' + PathDelim + 'tyfpcode-langworker.exe');
end;

function RealPrimaryConfigPath: string;
begin
  Result := ExpandFileName(ExtractFilePath(ParamStr(0)) +
    '..' + PathDelim + 'build' + PathDelim + 'lazarus-config');
end;

procedure TControllerBuildIntegrationTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('ty fpcode controller build ');

  FEditorSurface := TFakeTextSurface.Create;
  FEditorSurfaceRef := FEditorSurface;
  FOutputSurface := TFakeOutputSurface.Create;
  FOutputSurfaceRef := FOutputSurface;
  FDialogs := TFakeAppDialogs.Create;
  FDialogsRef := FDialogs;

  FOutputView := TTyOutputView.Create(FOutputSurfaceRef);
  FController := TAppController.Create(
    TTyEditorView.Create(FEditorSurfaceRef), FOutputView, FDialogsRef,
    TFpcToolchainSource.Create, TProcessSessionFactory.Create,
    ProductVersionForTests, RealPrimaryConfigPath, RealWorkerPath);
end;

procedure TControllerBuildIntegrationTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FController.Free;
  FController := nil;
  FOutputView := nil;
  FDialogsRef := nil;
  FDialogs := nil;
  FOutputSurfaceRef := nil;
  FOutputSurface := nil;
  FEditorSurfaceRef := nil;
  FEditorSurface := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the integration tree is removed; a surviving entry means a ' +
    'live child still owns it: ' + FailedPath, Removed);
end;

function TControllerBuildIntegrationTests.WriteSource(const AName: string;
  const AText: string): string;
var
  Stream: TFileStream;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  Stream := TFileStream.Create(Result, fmCreate);
  try
    if Length(AText) > 0 then
      Stream.WriteBuffer(AText[1], Length(AText));
  finally
    Stream.Free;
  end;
end;

function TControllerBuildIntegrationTests.DriveToIdle(
  ATimeoutMs: QWord): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + ATimeoutMs;
  while (FController.OperationState <> aosIdle) and
    (GetTickCount64 < Deadline) do
  begin
    FController.Poll;
    Sleep(RealBuildPollMs);
  end;
  Result := FController.OperationState = aosIdle;
end;

function TControllerBuildIntegrationTests.DriveUntilRowContains(
  const AMarker: string; ATimeoutMs: QWord): Boolean;
var
  Deadline: QWord;
  I: Integer;
begin
  Deadline := GetTickCount64 + ATimeoutMs;
  repeat
    FController.Poll;
    for I := 0 to FOutputSurface.Rows.Count - 1 do
      if Pos(AMarker, FOutputSurface.Rows[I]) > 0 then
        Exit(True);
    Sleep(RealBuildPollMs);
  until (GetTickCount64 >= Deadline) or
    (FController.OperationState = aosIdle);
  Result := False;
end;

function TControllerBuildIntegrationTests.StageFixture(
  const AName: string): string;
var
  SourcePath: string;
begin
  SourcePath := FixtureSourcePath(AName);
  AssertTrue('the fixture source exists: ' + SourcePath,
    FileExists(SourcePath));
  Result := IncludeTrailingPathDelimiter(FRoot) + AName + '.lpr';
  CopyTestFile(SourcePath, Result);
end;

function TControllerBuildIntegrationTests.StageCorpusProject(
  const ALprText: RawByteString): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'demo.lpi';
  CopyTestFile(LpiFixturePath('lazarus_generated.lpi'), Result);
  if ALprText = '' then
    CopyTestFile(LpiFixturePath('generated.lpr'),
      IncludeTrailingPathDelimiter(FRoot) + 'generated.lpr')
  else
    WriteSource('generated.lpr', ALprText);
end;

procedure TControllerBuildIntegrationTests.
  RealLazBuildOfAProjectProducesTheDeclaredArtifact;
var
  ProjectPath: string;
begin
  ProjectPath := StageCorpusProject('');
  AssertTrue('the copied project must open',
    FController.OpenProject(ProjectPath));
  AssertTrue('lazbuild is reachable beside the bound compiler',
    FController.Project.UnitCount > 0);
  AssertTrue('the project must build', FController.Build);
  AssertTrue('lazbuild exits within the build timeout',
    DriveToIdle(RealBuildTimeoutMs));
  AssertEquals('lazbuild must succeed', 0, FController.LastExitCode);
  AssertTrue('the declared artifact must exist: ' + FController.ArtifactPath,
    FileExists(FController.ArtifactPath));
  AssertEquals('the project file is untouched by a build',
    ReadTestFile(LpiFixturePath('lazarus_generated.lpi')),
    ReadTestFile(ProjectPath));
end;

procedure TControllerBuildIntegrationTests.
  RealLazBuildOfABrokenProjectNavigatesIntoTheNamedUnit;
var
  Diagnostic: TCompilerDiagnostic;
  DiagnosticRow, I: Integer;
  ProjectPath: string;
begin
  ProjectPath := StageCorpusProject('program generated;'#13#10 +
    '{$mode objfpc}{$H+}'#13#10'begin'#13#10 +
    '  ThisIdentifierDoesNotExist;'#13#10'end.'#13#10);
  AssertTrue('the copied project must open',
    FController.OpenProject(ProjectPath));
  AssertEquals('opening the project opens its main unit and nothing else', 1,
    FController.Documents.Count);
  AssertEquals('and the open document is that main unit',
    'generated.lpr', ExtractFileName(FController.Document.Path));
  AssertTrue('the project must build', FController.Build);
  AssertTrue('lazbuild exits within the build timeout',
    DriveToIdle(RealBuildTimeoutMs));
  AssertTrue('a broken project fails to compile',
    FController.LastExitCode <> 0);

  DiagnosticRow := -1;
  for I := 0 to FOutputView.RowCount - 1 do
    if FOutputView.TryDiagnosticAt(I, Diagnostic) then
      DiagnosticRow := I;
  AssertTrue('real lazbuild output carries a located diagnostic',
    DiagnosticRow >= 0);
  AssertTrue('the diagnostic opens the unit it names',
    FController.NavigateDiagnostic(DiagnosticRow));
  AssertEquals('the named unit is now an open document', 1,
    FController.Documents.Count);
  AssertEquals('the open document is the unit lazbuild blamed',
    'generated.lpr', ExtractFileName(FController.Document.Path));
end;

procedure TControllerBuildIntegrationTests.
  RealFpcBuildOfABrokenSourceBindsItsDiagnostic;
var
  Diagnostic: TCompilerDiagnostic;
  DiagnosticRow, I: Integer;
  SourceFile: string;
  Toolchain: TFpcToolchain;
begin
  Toolchain := TFpcToolchainLocator.Find;
  AssertTrue('locate a real FPC compiler: ' + Toolchain.ErrorReason,
    Toolchain.IsValid);

  SourceFile := WriteSource('broken.lpr', 'program broken;'#13#10 +
    'begin'#13#10'  NoSuchIdentifier := 1;'#13#10'end.'#13#10);
  AssertTrue('open the broken source', FController.OpenFile(SourceFile));
  AssertTrue('a real build starts', FController.Build);

  AssertTrue('the real compiler exits within the build timeout',
    DriveToIdle(RealBuildTimeoutMs));
  AssertTrue('a broken source fails to compile',
    FController.LastExitCode <> 0);
  AssertFalse('a failed build publishes no artifact',
    FController.ArtifactAvailable);
  AssertFalse('a failed build reports no success',
    FController.LastBuildSucceeded);
  AssertTrue('the published command names the located compiler: ' +
    FOutputSurface.Rows[1], Pos(Toolchain.Executable,
    FOutputSurface.Rows[1]) > 0);

  DiagnosticRow := -1;
  for I := 0 to FOutputView.RowCount - 1 do
    if FOutputView.TryDiagnosticAt(I, Diagnostic) then
    begin
      AssertEquals('the compiler names the source by base name alone',
        'broken.lpr', Diagnostic.FileName);
      DiagnosticRow := I;
    end;
  AssertTrue('the real compiler output carries a located diagnostic',
    DiagnosticRow >= 0);
  AssertTrue('a base name is resolved against the build working directory',
    FController.NavigateDiagnostic(DiagnosticRow));
  AssertEquals('the caret lands on the offending line', 2,
    FEditorSurface.CaretLine);
  AssertEquals('the caret lands on the offending column', 2,
    FEditorSurface.CaretColumn);
  AssertTrue('the located source is the open document',
    SameFileName(SourceFile, FController.Document.Path));
end;

procedure TControllerBuildIntegrationTests.
  RealHelloRunsTheEditedProgramAndReportsExitZero;
var
  I: Integer;
  SawEditedOutput: Boolean;
  SourceFile: string;
begin
  SourceFile := StageFixture('hello');
  AssertTrue('open the hello fixture', FController.OpenFile(SourceFile));
  FEditorSurface.SimulateUserEdit(UnicodeString('program hello;'#13#10 +
    '{$mode objfpc}{$H+}'#13#10'begin'#13#10 +
    '  WriteLn(StdOut, ''TYFPCODE_EDITED'');'#13#10 +
    '  Flush(StdOut);'#13#10'end.'#13#10));
  AssertTrue('the edited source builds', FController.Build);
  AssertTrue('the real compiler exits within the build timeout',
    DriveToIdle(RealBuildTimeoutMs));
  AssertEquals('the edited source compiles', 0, FController.LastExitCode);
  AssertTrue('the build publishes an artifact',
    FController.ArtifactAvailable);
  AssertTrue('a passing build reports success',
    FController.LastBuildSucceeded);
  AssertTrue('a freshly built document is offered to Run',
    FController.CanRun);

  AssertTrue('the compiled program starts', FController.Run);
  AssertTrue('the compiled program exits within the run timeout',
    DriveToIdle(RealRunTimeoutMs));

  AssertEquals('the program exits zero', 0, FController.LastExitCode);
  SawEditedOutput := False;
  for I := 0 to FOutputSurface.Rows.Count - 1 do
    if FOutputSurface.Rows[I] = 'TYFPCODE_EDITED' then
      SawEditedOutput := True;
  AssertTrue('the run shows the edited output', SawEditedOutput);
  AssertEquals('the completion names the run and its exit code',
    'Run finished with exit code 0',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertTrue('a successful run leaves the artifact of its build',
    FController.ArtifactAvailable);
  AssertTrue('the program can be run again', FController.CanRun);
end;

procedure TControllerBuildIntegrationTests.
  RealLoopIsStoppedAndItsTerminationIsObserved;
var
  Elapsed, StartedAt: QWord;
  SourceFile: string;
begin
  SourceFile := StageFixture('loop');
  AssertTrue('open the loop fixture', FController.OpenFile(SourceFile));
  AssertTrue('the loop source builds', FController.Build);
  AssertTrue('the real compiler exits within the build timeout',
    DriveToIdle(RealBuildTimeoutMs));
  AssertEquals('the loop source compiles', 0, FController.LastExitCode);

  AssertTrue('the endless program starts', FController.Run);
  AssertTrue('the endless program is seen running',
    DriveUntilRowContains('TYFPCODE_LOOP 000002', RealRunTimeoutMs));
  AssertEquals('the controller is running', Ord(aosRunning),
    Ord(FController.OperationState));

  StartedAt := GetTickCount64;
  AssertTrue('the stop is accepted', FController.Stop);
  AssertEquals('the controller is stopping', Ord(aosStopping),
    Ord(FController.OperationState));
  AssertTrue('the stopped program is observed leaving within the deadline',
    DriveToIdle(RealStopTimeoutMs));
  Elapsed := GetTickCount64 - StartedAt;

  AssertEquals('the stop is observed rather than abandoned',
    Ord(psoStopped), Ord(FController.LastStopOutcome));
  AssertTrue('the stop request alone ends the child before any escalation; ' +
    'elapsed=' + IntToStr(Elapsed) + 'ms',
    Elapsed < ProcessStopRequestDeadlineMs);
  AssertTrue('the output the program produced before the stop is kept',
    FOutputSurface.Rows.Count > 2);
  AssertEquals('the completion names the run it interrupted',
    'Run finished with exit code ' + IntToStr(ProcessTerminationExitCode),
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertTrue('the workbench is usable again', FController.CanBuild);
end;

initialization
  RegisterTest(TControllerBuildIntegrationTests);

end.
