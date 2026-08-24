unit test_controller_build;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.controller, tyfpcode.build.diagnostics,
  tyfpcode.core.toolchain, tyfpcode.ui.editorview, tyfpcode.ui.outputview,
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
    function WriteSource(const AName: string; const AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RealFpcBuildOfABrokenSourceBindsItsDiagnostic;
  end;

implementation

const
  ProductVersionForTests = '0.1.0.99';
  RealBuildPollMs = 5;
  RealBuildTimeoutMs = QWord(120000);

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
    ProductVersionForTests);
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
  AssertTrue('the published command names the located compiler: ' +
    FOutputSurface.Rows[0], Pos(Toolchain.Executable,
    FOutputSurface.Rows[0]) > 0);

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

initialization
  RegisterTest(TControllerBuildIntegrationTests);

end.
