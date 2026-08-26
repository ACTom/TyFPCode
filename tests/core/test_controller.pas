unit test_controller;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.controller,
  tyfpcode.core.document, tyfpcode.core.process, tyfpcode.core.toolchain,
  tyfpcode.ui.editorview, tyfpcode.ui.outputview,
  test_editor_binding, test_support;

type
  TFakeOutputSurface = class(TInterfacedObject, ITyOutputSurface)
  private
    FRows: TStringList;
    FScrolledToEnd: Boolean;
    FScrollCount: Integer;
    FUpdateDepth: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    function IsScrolledToEnd: Boolean;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    procedure RemoveRows(AIndex, ACount: Integer);
    procedure ReplaceRow(AIndex: Integer; const AText: string);
    procedure ScrollToEnd;
    procedure SetScrolledToEnd(AValue: Boolean);
    property Rows: TStringList read FRows;
    property ScrollCount: Integer read FScrollCount;
    property UpdateDepth: Integer read FUpdateDepth;
  end;

  TFakeAppDialogs = class(TInterfacedObject, ITyAppDialogs)
  private
    FMessages: TStringList;
    FOpenAccepted: Boolean;
    FOpenPath: string;
    FOpenPrompts: Integer;
    FSaveAccepted: Boolean;
    FSavePath: string;
    FSavePrompts: Integer;
    FSuggestedSavePath: string;
    FUnsavedChoice: TTyUnsavedChoice;
    FUnsavedPath: string;
    FUnsavedPrompts: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    function AskOpenPath(out APath: string): Boolean;
    function AskSavePath(const ASuggestedPath: string;
      out APath: string): Boolean;
    function AskUnsavedChanges(const APath: string): TTyUnsavedChoice;
    procedure ReportMessage(const AMessage: string);
    procedure AcceptOpenPath(const APath: string);
    procedure AcceptSavePath(const APath: string);
    property Messages: TStringList read FMessages;
    property OpenPrompts: Integer read FOpenPrompts;
    property SavePrompts: Integer read FSavePrompts;
    property SuggestedSavePath: string read FSuggestedSavePath;
    property UnsavedChoice: TTyUnsavedChoice read FUnsavedChoice
      write FUnsavedChoice;
    property UnsavedPath: string read FUnsavedPath;
    property UnsavedPrompts: Integer read FUnsavedPrompts;
  end;

  TFakeToolchainSource = class(TInterfacedObject, ITyToolchainSource)
  private
    FBindAccepted: Boolean;
    FBoundToolchainId: string;
    FCallCount: Integer;
    FLazBuildPath: string;
    FToolchain: TFpcToolchain;
    FWorkspaceId: string;
  public
    constructor Create;
    function BindToolchain(const AToolchainId: string): Boolean;
    function BoundToolchainId: string;
    function GetWorkspaceId: string;
    function Locate: TFpcToolchain;
    function LocateLazBuild: string;
    procedure SetWorkspaceId(const AValue: string);
    procedure MakeInvalid(const AReason: string);
    procedure MakeValid(const AExecutable, AVersion: string);
    procedure RefuseBindings;
    property CallCount: Integer read FCallCount;
    property LazBuildPath: string read FLazBuildPath write FLazBuildPath;
  end;

  TFakeProcessRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FChunks: TStringList;
    FExitCode: Integer;
    FExitObserved: Boolean;
    FExitQueued: Boolean;
    FIgnoresStop: Boolean;
    FOnChunk: TProcessChunkEvent;
    FOnExit: TProcessExitEvent;
    FPollsBeforeDeadline: Integer;
    FPollsSinceStop: Integer;
    FSourceTextAtStart: string;
    FSpec: TProcessSpec;
    FStartFailure: string;
    FStartCount: Integer;
    FStopRequests: Integer;
    FWritten: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    function IsRunning: Boolean;
    function StopOutcome: TProcessStopOutcome;
    procedure Poll;
    procedure RequestStop;
    procedure SetOnChunk(AOnChunk: TProcessChunkEvent);
    procedure SetOnExit(AOnExit: TProcessExitEvent);
    procedure Start(const ASpec: TProcessSpec);
    procedure WriteLine(const AText: string);
    procedure ExceedTheStopDeadlineAfter(APolls: Integer);
    procedure FailNextStart(const AMessage: string);
    procedure IgnoreStopRequests;
    procedure QueueChunk(const AText: UTF8String);
    procedure QueueExit(AExitCode: Integer);
    property SourceTextAtStart: string read FSourceTextAtStart;
    property Spec: TProcessSpec read FSpec;
    property StartCount: Integer read FStartCount;
    property StopRequests: Integer read FStopRequests;
    property Written: TStringList read FWritten;
  end;

  TFakeProcessFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FCreatedCount: Integer;
    FLastRunner: TFakeProcessRunner;
    FLastRunnerRef: ITyProcessRunner;
    FStartFailure: string;
  public
    destructor Destroy; override;
    function CreateRunner: ITyProcessRunner;
    procedure FailEveryStart(const AMessage: string);
    property CreatedCount: Integer read FCreatedCount;
    property LastRunner: TFakeProcessRunner read FLastRunner;
  end;

  TControllerTests = class(TTestCase)
  private
    FController: TAppController;
    FDialogs: TFakeAppDialogs;
    FDialogsRef: ITyAppDialogs;
    FEditorSurface: TFakeTextSurface;
    FEditorSurfaceRef: ITyTextSurface;
    FOutputSurface: TFakeOutputSurface;
    FOutputSurfaceRef: ITyOutputSurface;
    FOutputView: TTyOutputView;
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FTempDir: string;
    FToolchains: TFakeToolchainSource;
    FToolchainsRef: ITyToolchainSource;
    function ArtifactPathFor(const AName: string): string;
    function BuildAndFinish(AExitCode: Integer): Boolean;
    function CopyCorpusProject: string;
    function OpenBuiltHello: Boolean;
    function DiagnosticLine(const APath: string; ALine, AColumn: Integer;
      const AMessage: string): string;
    function ReadSource(const AName: string): string;
    function SourcePath(const AName: string): string;
    function WriteSource(const AName: string;
      const ABytes: RawByteString): string;
    procedure DrainController;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure DirtyCloseCancelledByTheUserChangesNothing;
    procedure DirtyCloseApprovedWithSaveWritesTheFileFirst;
    procedure DirtyCloseApprovedWithDiscardLeavesTheFileUnchanged;
    procedure OpeningASecondFileLeavesTheFirstOpenAndUnprompted;
    procedure OpenDiscardsTheDiagnosticsOfTheFileItReplaces;
    procedure UnsupportedEncodingOpensReadOnlyWithAnExplanation;
    procedure MixedLineEndingsAreExplainedWhenTheFileOpens;
    procedure SaveRefusesAFileSomeoneElseChangedAndSaysSo;
    procedure BuildRefusesAnUnsupportedEncoding;
    procedure BuildRefusesContentThatCannotBeSaved;
    procedure BuildRefusesWithoutAToolchain;
    procedure BuildThatCannotStartUnwindsToIdle;
    procedure RefusalsWithoutADocumentNameTheirReason;
    procedure FailedWritesNameTheFileAndTheDirectory;
    procedure BuildSavesDirtyContentBeforePlanning;
    procedure BuildIsRefusedWhileAnotherBuildRuns;
    procedure BuildRecordsTheDocumentVersionItCompiled;
    procedure BuildPublishesTheExactCommandAndKeepsRawOutput;
    procedure BuildClearsTheOutputAndDiagnosticsOfThePreviousBuild;
    procedure DiagnosticActivationNavigatesOnlyTheActiveSource;
    procedure OpeningAProjectExposesIt;
    procedure OpeningAMalformedProjectReportsAndLeavesNone;
    procedure BuildWithAProjectSavesEveryModifiedProjectUnit;
    procedure BuildDoesNotSaveAFileOutsideTheProject;
    procedure BuildDoesNotStartWhenARequiredSaveFails;
    procedure BuildWithoutAProjectStillUsesTheDirectPlanner;
    procedure BuildWithAProjectUsesLazBuild;
    procedure BuildWithAProjectRefusesWithoutLazBuild;
    procedure LanguageIsUnavailableWithoutAProject;
    procedure OpeningAProjectStartsTheLanguageWorker;
    procedure NoLanguageRequestIsIssuedWithoutAProject;
    procedure OpeningADocumentMirrorsItToTheWorker;
    procedure EditingADocumentSendsAVersionedChange;
    procedure ClosingAProjectStopsAnalysing;
    procedure RunIsOfferedForABuiltProjectWithNoDocumentOpen;
    procedure RunIsRefusedWhileAProjectUnitIsModified;
    procedure StatusNamesTheProjectAndItsBuildMode;
    procedure StatusNamesWhatRunWouldLaunch;
    procedure StatusWithoutAProjectIsUnchanged;
    procedure ClosingAProjectRemovesItFromTheStatus;
    procedure StatusNamesTheDefaultModeNotTheFirstOne;
    procedure DiagnosticInAnotherOpenDocumentActivatesIt;
    procedure DiagnosticInAnUnopenedUnitOpensIt;
    procedure DiagnosticNavigationKeepsTheProblemsList;
    procedure PollFeedsOutputBeforeItTransitionsOnExit;
    procedure ArtifactPublishesOnlyOnExitZeroWithAnExistingFile;
    procedure SaveAsWritesTheChosenPathAndFollowsIt;
    procedure SaveAsCancelledByTheUserWritesNothing;
    procedure SaveAsOverExistingTargetInvalidatesTheArtifact;
    procedure CloseIsRefusedWhenTheUserCancels;
    procedure ClosingIsRefusedAtTheFirstDocumentTheUserCancels;
    procedure ClosingOneDocumentLeavesTheOthersOpen;
    procedure ClosingAsksAboutEveryModifiedDocument;
    procedure ClosingSkipsCleanDocumentsAndStillAsksAboutLaterOnes;
    procedure OutputViewJoinsALineSplitAcrossTwoChunks;
    procedure OutputViewKeepsACarriageReturnPairSplitAcrossTwoChunks;
    procedure OutputViewKeepsHalfLinesOfTwoStreamsApart;
    procedure OutputViewFollowsTheEndOnlyForAReaderWhoIsThere;
    procedure OutputViewBoundsItsOwnRetentionWithItsOwnMarker;
    procedure SessionTruncationMarkerIsNeverRenderedAsOutput;
    procedure StatusReportsPathDirtyToolchainOperationAndProductVersion;
    procedure RunIsUnavailableUntilABuildSucceeds;
    procedure RunRefusesAnArtifactThatNoLongerExists;
    procedure RunRefusesAnArtifactOlderThanTheOpenDocument;
    procedure RunLaunchesTheArtifactFromTheSourceDirectory;
    procedure RunNeverReadsItsOwnOutputAsCompilerDiagnostics;
    procedure RunLeavesTheArtifactOfTheBuildThatPublishedIt;
    procedure BuildAndRunAndOpenAreRefusedWhileAProgramRuns;
    procedure StopIsRequestedOnceAndHoldsUntilTheExitIsObserved;
    procedure StopReportsTheExceededDeadlineAndReleasesTheRunner;
    procedure StopUnwindsABuildWhoseCompilerWillNotFinish;
    procedure StopAbandonsACompilerThatOutlastsTheDeadline;
    procedure ShutdownStopsAnUnfinishedBuild;
    procedure ShutdownOutlastsEscalationWithoutHoldingTheWindow;
    procedure StatusNamesTheBoundToolchainWhenOneIsBound;
    procedure BuildOutputNamesTheResolvedToolchain;
  end;

implementation

type
  ETyFakeProcessError = class(Exception);

const
  FakeCompilerPath = 'C:\fake\fpc.exe';
  FakeCompilerVersion = '3.2.2';
  FakeLazBuildPath = 'C:\fake\lazbuild.exe';
  ProductVersionForTests = '0.1.0.99';
  PrimaryConfigPathForTests = 'C:\fake\lazarus-config';
  FakeWorkerPathForTests = 'C:\fake\tyfpcode-langworker.exe';

constructor TFakeOutputSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
  FScrolledToEnd := True;
end;

function TFakeOutputSurface.IsScrolledToEnd: Boolean;
begin
  Result := FScrolledToEnd;
end;

procedure TFakeOutputSurface.SetScrolledToEnd(AValue: Boolean);
begin
  FScrolledToEnd := AValue;
end;

destructor TFakeOutputSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeOutputSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeOutputSurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
end;

procedure TFakeOutputSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeOutputSurface.EndUpdate;
begin
  Dec(FUpdateDepth);
end;

procedure TFakeOutputSurface.RemoveRows(AIndex, ACount: Integer);
var
  I: Integer;
begin
  for I := 1 to ACount do
    FRows.Delete(AIndex);
end;

procedure TFakeOutputSurface.ReplaceRow(AIndex: Integer; const AText: string);
begin
  FRows[AIndex] := AText;
end;

procedure TFakeOutputSurface.ScrollToEnd;
begin
  Inc(FScrollCount);
end;

constructor TFakeAppDialogs.Create;
begin
  inherited Create;
  FMessages := TStringList.Create;
  FUnsavedChoice := tucCancel;
end;

destructor TFakeAppDialogs.Destroy;
begin
  FMessages.Free;
  inherited Destroy;
end;

procedure TFakeAppDialogs.AcceptOpenPath(const APath: string);
begin
  FOpenAccepted := True;
  FOpenPath := APath;
end;

procedure TFakeAppDialogs.AcceptSavePath(const APath: string);
begin
  FSaveAccepted := True;
  FSavePath := APath;
end;

function TFakeAppDialogs.AskOpenPath(out APath: string): Boolean;
begin
  Inc(FOpenPrompts);
  APath := FOpenPath;
  Result := FOpenAccepted;
end;

function TFakeAppDialogs.AskSavePath(const ASuggestedPath: string;
  out APath: string): Boolean;
begin
  Inc(FSavePrompts);
  FSuggestedSavePath := ASuggestedPath;
  APath := FSavePath;
  Result := FSaveAccepted;
end;

function TFakeAppDialogs.AskUnsavedChanges(
  const APath: string): TTyUnsavedChoice;
begin
  Inc(FUnsavedPrompts);
  FUnsavedPath := APath;
  Result := FUnsavedChoice;
end;

procedure TFakeAppDialogs.ReportMessage(const AMessage: string);
begin
  FMessages.Add(AMessage);
end;

constructor TFakeToolchainSource.Create;
begin
  inherited Create;
  FBindAccepted := True;
  FLazBuildPath := FakeLazBuildPath;
  MakeValid(FakeCompilerPath, FakeCompilerVersion);
end;

function TFakeToolchainSource.LocateLazBuild: string;
begin
  Result := FLazBuildPath;
end;

function TFakeToolchainSource.BindToolchain(
  const AToolchainId: string): Boolean;
begin
  Result := FBindAccepted;
  if Result then
    FBoundToolchainId := AToolchainId;
end;

function TFakeToolchainSource.BoundToolchainId: string;
begin
  Result := FBoundToolchainId;
end;

procedure TFakeToolchainSource.RefuseBindings;
begin
  FBindAccepted := False;
end;

function TFakeToolchainSource.GetWorkspaceId: string;
begin
  Result := FWorkspaceId;
end;

procedure TFakeToolchainSource.SetWorkspaceId(const AValue: string);
begin
  FWorkspaceId := AValue;
end;

function TFakeToolchainSource.Locate: TFpcToolchain;
begin
  Inc(FCallCount);
  Result := FToolchain;
end;

procedure TFakeToolchainSource.MakeInvalid(const AReason: string);
begin
  FToolchain.Executable := '';
  FToolchain.Version := '';
  FToolchain.TargetCpu := '';
  FToolchain.TargetOs := '';
  FToolchain.ErrorReason := AReason;
end;

procedure TFakeToolchainSource.MakeValid(const AExecutable, AVersion: string);
begin
  FToolchain.Executable := AExecutable;
  FToolchain.Version := AVersion;
  FToolchain.TargetCpu := 'x86_64';
  FToolchain.TargetOs := 'win64';
  FToolchain.ErrorReason := '';
end;

function ReadTextFile(const APath: string): string;
var
  Stream: TFileStream;
begin
  Result := '';
  if not FileExists(APath) then
    Exit;
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Length(Result) > 0 then
      Stream.ReadBuffer(Result[1], Length(Result));
  finally
    Stream.Free;
  end;
end;

constructor TFakeProcessRunner.Create;
begin
  inherited Create;
  FChunks := TStringList.Create;
  FWritten := TStringList.Create;
end;

destructor TFakeProcessRunner.Destroy;
begin
  FChunks.Free;
  FWritten.Free;
  inherited Destroy;
end;

procedure TFakeProcessRunner.WriteLine(const AText: string);
begin
  FWritten.Add(AText);
end;

function TFakeProcessRunner.IsRunning: Boolean;
begin
  Result := (FStartCount > 0) and not FExitObserved;
end;

function TFakeProcessRunner.StopOutcome: TProcessStopOutcome;
begin
  if FStopRequests = 0 then
    Result := psoNone
  else if FExitObserved then
    Result := psoStopped
  else if FIgnoresStop and (FPollsSinceStop >= FPollsBeforeDeadline) then
    Result := psoDeadlineExceeded
  else
    Result := psoPending;
end;

procedure TFakeProcessRunner.Poll;
var
  I: Integer;
  Pending: TStringList;
begin
  Inc(FPollsSinceStop);
  if FChunks.Count > 0 then
  begin
    Pending := TStringList.Create;
    try
      Pending.Assign(FChunks);
      FChunks.Clear;
      for I := 0 to Pending.Count - 1 do
        if Assigned(FOnChunk) then
          FOnChunk(Self, UTF8String(Pending[I]), False);
    finally
      Pending.Free;
    end;
  end;
  if FExitQueued and not FExitObserved then
  begin
    FExitObserved := True;
    if Assigned(FOnExit) then
      FOnExit(Self, FExitCode);
  end;
end;

procedure TFakeProcessRunner.QueueChunk(const AText: UTF8String);
begin
  FChunks.Add(string(AText));
end;

procedure TFakeProcessRunner.QueueExit(AExitCode: Integer);
begin
  FExitCode := AExitCode;
  FExitQueued := True;
end;

procedure TFakeProcessRunner.RequestStop;
begin
  Inc(FStopRequests);
  FPollsSinceStop := 0;
  if FIgnoresStop or FExitQueued then
    Exit;
  FExitCode := ProcessTerminationExitCode;
  FExitQueued := True;
end;

procedure TFakeProcessRunner.IgnoreStopRequests;
begin
  FIgnoresStop := True;
  FPollsBeforeDeadline := MaxInt;
end;

procedure TFakeProcessRunner.ExceedTheStopDeadlineAfter(APolls: Integer);
begin
  FIgnoresStop := True;
  FPollsBeforeDeadline := APolls;
end;

procedure TFakeProcessRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FOnChunk := AOnChunk;
end;

procedure TFakeProcessRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FOnExit := AOnExit;
end;

procedure TFakeProcessRunner.FailNextStart(const AMessage: string);
begin
  FStartFailure := AMessage;
end;

procedure TFakeProcessRunner.Start(const ASpec: TProcessSpec);
begin
  Inc(FStartCount);
  FSpec := ASpec;
  if Length(ASpec.Arguments) > 0 then
    FSourceTextAtStart :=
      ReadTextFile(ASpec.Arguments[High(ASpec.Arguments)]);
  if FStartFailure <> '' then
    raise ETyFakeProcessError.Create(FStartFailure);
end;

destructor TFakeProcessFactory.Destroy;
begin
  FLastRunner := nil;
  FLastRunnerRef := nil;
  inherited Destroy;
end;

procedure TFakeProcessFactory.FailEveryStart(const AMessage: string);
begin
  FStartFailure := AMessage;
end;

function TFakeProcessFactory.CreateRunner: ITyProcessRunner;
begin
  Inc(FCreatedCount);
  FLastRunner := TFakeProcessRunner.Create;
  if FStartFailure <> '' then
    FLastRunner.FailNextStart(FStartFailure);
  FLastRunnerRef := FLastRunner;
  Result := FLastRunnerRef;
end;

procedure WriteBytes(const APath: string; const ABytes: RawByteString);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(ABytes) > 0 then
      Stream.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    Stream.Free;
  end;
end;

procedure TControllerTests.SetUp;
var
  EditorView: TTyEditorView;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('ty fpcode controller ');

  FEditorSurface := TFakeTextSurface.Create;
  FEditorSurfaceRef := FEditorSurface;
  FOutputSurface := TFakeOutputSurface.Create;
  FOutputSurfaceRef := FOutputSurface;
  FDialogs := TFakeAppDialogs.Create;
  FDialogsRef := FDialogs;
  FToolchains := TFakeToolchainSource.Create;
  FToolchainsRef := FToolchains;
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;

  EditorView := TTyEditorView.Create(FEditorSurfaceRef);
  FOutputView := TTyOutputView.Create(FOutputSurfaceRef);
  FController := TAppController.Create(EditorView, FOutputView, FDialogsRef,
    FToolchainsRef, FProcessesRef, ProductVersionForTests,
    PrimaryConfigPathForTests, FakeWorkerPathForTests);
end;

procedure TControllerTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FController.Free;
  FController := nil;
  FOutputView := nil;
  FProcessesRef := nil;
  FProcesses := nil;
  FToolchainsRef := nil;
  FToolchains := nil;
  FDialogsRef := nil;
  FDialogs := nil;
  FOutputSurfaceRef := nil;
  FOutputSurface := nil;
  FEditorSurfaceRef := nil;
  FEditorSurface := nil;
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the controller test tree is removed; a surviving entry means ' +
    'a live child still owns it: ' + FailedPath, Removed);
end;

function TControllerTests.ArtifactPathFor(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) +
    ChangeFileExt(AName, '.exe');
end;

function TControllerTests.SourcePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + AName;
end;

function TControllerTests.WriteSource(const AName: string;
  const ABytes: RawByteString): string;
begin
  Result := SourcePath(AName);
  WriteBytes(Result, ABytes);
end;

function TControllerTests.ReadSource(const AName: string): string;
begin
  Result := ReadTextFile(SourcePath(AName));
end;

function TControllerTests.DiagnosticLine(const APath: string;
  ALine, AColumn: Integer; const AMessage: string): string;
begin
  Result := APath + '(' + IntToStr(ALine) + ',' + IntToStr(AColumn) +
    ') Error: ' + AMessage;
end;

procedure TControllerTests.DrainController;
var
  Guard: Integer;
begin
  Guard := 0;
  while (FController.OperationState <> aosIdle) and (Guard < 100) do
  begin
    FController.Poll;
    Inc(Guard);
  end;
end;

function TControllerTests.BuildAndFinish(AExitCode: Integer): Boolean;
begin
  Result := FController.Build;
  if not Result then
    Exit;
  FProcesses.LastRunner.QueueExit(AExitCode);
  DrainController;
end;

function TControllerTests.OpenBuiltHello: Boolean;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  Result := FController.OpenFile(SourcePath('hello.lpr'));
  if not Result then
    Exit;
  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  Result := BuildAndFinish(0);
end;

procedure TControllerTests.DirtyCloseCancelledByTheUserChangesNothing;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertTrue('the edit marks the document dirty',
    FController.Document.Modified);

  FDialogs.UnsavedChoice := tucCancel;

  AssertFalse('a cancelled prompt refuses the close',
    FController.CloseDocument(0));
  AssertEquals('the user is asked exactly once', 1, FDialogs.UnsavedPrompts);
  AssertEquals('the prompt names the file at risk', SourcePath('first.pas'),
    FDialogs.UnsavedPath);
  AssertEquals('the document is still open', 1, FController.Documents.Count);
  AssertEquals('and it is still the same one', SourcePath('first.pas'),
    FController.Document.Path);
  AssertTrue('the unsaved edit survives', FController.Document.Modified);
  AssertEquals('the file on disk is untouched', 'unit first;',
    ReadSource('first.pas'));
end;

procedure TControllerTests.DirtyCloseApprovedWithSaveWritesTheFileFirst;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  FDialogs.UnsavedChoice := tucSave;

  AssertTrue('an approved close proceeds', FController.CloseDocument(0));
  AssertEquals('the file is written before the document goes',
    'unit edited;', ReadSource('first.pas'));
  AssertEquals('nothing remains open', 0, FController.Documents.Count);
  AssertNull('and no document is active', FController.Document);
end;

procedure TControllerTests.DirtyCloseApprovedWithDiscardLeavesTheFileUnchanged;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  FDialogs.UnsavedChoice := tucDiscard;

  AssertTrue('a discarded close proceeds', FController.CloseDocument(0));
  AssertEquals('the abandoned edit is never written', 'unit first;',
    ReadSource('first.pas'));
  AssertEquals('nothing remains open', 0, FController.Documents.Count);
end;

procedure TControllerTests.OpeningASecondFileLeavesTheFirstOpenAndUnprompted;
var
  OtherPath: string;
begin
  WriteSource('first.pas', 'unit first;');
  OtherPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertTrue('the edit marks the document dirty',
    FController.Document.Modified);

  AssertTrue('the second file opens', FController.OpenFile(OtherPath));
  AssertEquals('both documents are open', 2, FController.Documents.Count);
  AssertEquals('opening never questions the document it does not replace', 0,
    FDialogs.UnsavedPrompts);
  AssertEquals('the second document is active', OtherPath,
    FController.Document.Path);
  AssertTrue('the first keeps its unsaved edit',
    FController.Documents[0].Modified);
  AssertEquals('and nothing was written to it', 'unit first;',
    ReadSource('first.pas'));
end;

procedure TControllerTests.OpenDiscardsTheDiagnosticsOfTheFileItReplaces;
var
  OtherDirectory, OtherFile: string;
begin
  WriteSource('broken.lpr', 'program broken;'#10'begin'#10'end.');
  AssertTrue('open the first source',
    FController.OpenFile(SourcePath('broken.lpr')));
  AssertTrue('the build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    'broken.lpr(3,3) Error: Identifier not found'#13#10));
  FProcesses.LastRunner.QueueExit(1);
  DrainController;
  AssertTrue('the diagnostic of the first file navigates',
    FController.NavigateDiagnostic(2));

  OtherDirectory := IncludeTrailingPathDelimiter(FTempDir) + 'elsewhere';
  AssertTrue('create the second directory', ForceDirectories(OtherDirectory));
  OtherFile := IncludeTrailingPathDelimiter(OtherDirectory) + 'broken.lpr';
  WriteBytes(OtherFile, 'program broken;'#10'begin'#10'end.');

  AssertTrue('open a same-named source in another directory',
    FController.OpenFile(OtherFile));

  AssertEquals('opening a file empties the output view', 0,
    FOutputSurface.Rows.Count);
  AssertFalse('no diagnostic of the replaced file survives the open',
    FController.NavigateDiagnostic(1));
end;

procedure TControllerTests.UnsupportedEncodingOpensReadOnlyWithAnExplanation;
var
  UnsupportedBytes: RawByteString;
begin
  UnsupportedBytes := '';
  SetLength(UnsupportedBytes, 1);
  UnsupportedBytes[1] := AnsiChar($81);
  WriteSource('binary.pas', UnsupportedBytes);

  AssertTrue('an unsupported file still opens',
    FController.OpenFile(SourcePath('binary.pas')));
  AssertTrue('the surface is read-only', FEditorSurface.ReadOnly);
  AssertEquals('the user is told exactly once', 1, FDialogs.Messages.Count);
  AssertTrue('the explanation names the encoding: ' + FDialogs.Messages[0],
    Pos('encoding', FDialogs.Messages[0]) > 0);
  AssertFalse('an unsupported document cannot be saved', FController.CanSave);
end;

procedure TControllerTests.MixedLineEndingsAreExplainedWhenTheFileOpens;
begin
  WriteSource('mixed.pas', 'unit mixed;'#10'interface'#13#10'implementation');

  AssertTrue('a mixed file still opens',
    FController.OpenFile(SourcePath('mixed.pas')));

  AssertEquals('the user is told when the file opens, not when it closes', 1,
    FDialogs.Messages.Count);
  AssertEquals('the explanation names the line endings',
    AppMessageMixedLineEndings, FDialogs.Messages[0]);
  FEditorSurface.SimulateUserEdit(UnicodeString('unit mixed;'#10'edited'));
  AssertFalse('Save is greyed out for the reason already given',
    FController.CanSave);
  AssertFalse('Build is greyed out for the reason already given',
    FController.CanBuild);
end;

procedure TControllerTests.BuildRefusesAnUnsupportedEncoding;
var
  UnsupportedBytes: RawByteString;
begin
  UnsupportedBytes := '';
  SetLength(UnsupportedBytes, 1);
  UnsupportedBytes[1] := AnsiChar($81);
  WriteSource('binary.pas', UnsupportedBytes);
  AssertTrue('open the unsupported file',
    FController.OpenFile(SourcePath('binary.pas')));
  FDialogs.Messages.Clear;

  AssertFalse('an unsupported document is not built', FController.Build);
  AssertFalse('Build stays unavailable', FController.CanBuild);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);
  AssertEquals('the refusal names the unsupported encoding',
    AppMessageReadOnlyEncoding, FDialogs.Messages[0]);
  AssertEquals('idle after a refused build', Ord(aosIdle),
    Ord(FController.OperationState));
end;

procedure TControllerTests.BuildRefusesContentThatCannotBeSaved;
begin
  WriteSource('mixed.pas', 'unit mixed;'#10'interface'#13#10'implementation');
  AssertTrue('open the mixed file',
    FController.OpenFile(SourcePath('mixed.pas')));
  AssertEquals('the open already explained the line endings', 1,
    FDialogs.Messages.Count);
  FEditorSurface.SimulateUserEdit(
    UnicodeString('unit mixed;'#10'edited'#13#10'end.'));
  AssertTrue('the document is dirty', FController.Document.Modified);
  AssertFalse('mixed line endings block saving', FController.Document.CanSave);
  FDialogs.Messages.Clear;

  AssertFalse('Build is unavailable for content that cannot be saved',
    FController.CanBuild);
  AssertFalse('unsaved content that cannot be saved is not built',
    FController.Build);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);
  AssertEquals('the refusal names the line endings, not a failed write',
    AppMessageMixedLineEndings, FDialogs.Messages[0]);
  AssertEquals('the file on disk is untouched',
    'unit mixed;'#10'interface'#13#10'implementation', ReadSource('mixed.pas'));
end;

procedure TControllerTests.BuildRefusesWithoutAToolchain;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FToolchains.MakeInvalid('fpc.exe not found on PATH');
  FDialogs.Messages.Clear;

  AssertFalse('a build without a compiler is refused', FController.Build);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);
  AssertTrue('the refusal carries the locator reason: ' + FDialogs.Messages[0],
    Pos('fpc.exe not found on PATH', FDialogs.Messages[0]) > 0);
end;

procedure TControllerTests.BuildThatCannotStartUnwindsToIdle;
var
  RowsAfterFailure: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FProcesses.FailEveryStart('Could not start process C:\fake\fpc.exe');
  FDialogs.Messages.Clear;

  AssertFalse('a build that cannot start refuses', FController.Build);

  AssertEquals('the state machine unwinds to idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('Build is offered again', FController.CanBuild);
  AssertEquals('the failure is reported once', 1, FDialogs.Messages.Count);
  AssertEquals('the report carries the start failure',
    'Could not start process C:\fake\fpc.exe', FDialogs.Messages[0]);
  AssertEquals('the failure is also written into the output view',
    'Could not start process C:\fake\fpc.exe',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);

  RowsAfterFailure := FOutputSurface.Rows.Count;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the abandoned runner no longer reaches the controller',
    RowsAfterFailure, FOutputSurface.Rows.Count);
  AssertFalse('an abandoned runner cannot publish an artifact',
    FController.ArtifactAvailable);

  FProcesses.FailEveryStart('');
  AssertTrue('a later build still starts', FController.Build);
  AssertEquals('the abandoned runner was released, not reused', 2,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RefusalsWithoutADocumentNameTheirReason;
var
  Path: string;
begin
  AssertFalse('an empty workbench builds nothing', FController.Build);
  AssertEquals('the build refusal names the missing document',
    AppMessageBuildNeedsDocument, FDialogs.Messages[0]);

  AssertFalse('an empty workbench saves nothing', FController.Save);
  AssertEquals('the save refusal names the missing document',
    AppMessageSaveNeedsDocument, FDialogs.Messages[1]);

  AssertFalse('an empty workbench has nothing to save as',
    FController.SaveAs);
  AssertEquals('the save-as refusal names the missing document',
    AppMessageSaveNeedsDocument, FDialogs.Messages[2]);

  Path := SourcePath('absent.lpr');
  AssertFalse('a missing file does not open', FController.OpenFile(Path));
  AssertEquals('the open failure names the file it could not read', 0,
    Pos(AppMessageOpenFailed + Path, FDialogs.Messages[3]) - 1);

  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  FDialogs.Messages.Clear;
  AssertFalse('a second open is refused while the build runs',
    FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('the open refusal names the running operation',
    AppMessageOpenWhileBusy, FDialogs.Messages[0]);
end;

procedure TControllerTests.FailedWritesNameTheFileAndTheDirectory;
var
  BlockingFile: string;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FEditorSurface.SimulateUserEdit(UnicodeString('program hello;'#10'end.'));
  AssertEquals('make the source read-only', 0,
    FileSetAttr(SourcePath('hello.lpr'), faReadOnly));
  FDialogs.Messages.Clear;

  AssertFalse('a write that the file system refuses is reported',
    FController.Save);
  AssertEquals('the save failure names the file it could not write', 1,
    Pos(AppMessageSaveFailed + SourcePath('hello.lpr'),
    FDialogs.Messages[0]));
  AssertEquals('make the source writable again', 0,
    FileSetAttr(SourcePath('hello.lpr'), 0));

  AssertTrue('the pending edit still saves once the file allows it',
    FController.Save);
  BlockingFile := IncludeTrailingPathDelimiter(FTempDir) + 'lib';
  WriteBytes(BlockingFile, 'not a directory');
  FDialogs.Messages.Clear;

  AssertFalse('a unit output directory that cannot exist refuses the build',
    FController.Build);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal names the directory it could not create', 1,
    Pos(AppMessageUnitDirectoryFailed, FDialogs.Messages[0]));
end;

procedure TControllerTests.BuildSavesDirtyContentBeforePlanning;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  WriteLn;'#10'end.'));

  AssertTrue('a savable dirty document builds', FController.Build);
  AssertEquals('exactly one process is created', 1, FProcesses.CreatedCount);
  AssertEquals('the compiler sees the saved text, not the loaded text',
    'program hello;'#10'begin'#10'  WriteLn;'#10'end.',
    FProcesses.LastRunner.SourceTextAtStart);
  AssertFalse('the document is clean once the build starts',
    FController.Document.Modified);
  AssertEquals('the controller is building', Ord(aosBuilding),
    Ord(FController.OperationState));
end;

procedure TControllerTests.BuildIsRefusedWhileAnotherBuildRuns;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the first build starts', FController.Build);
  FDialogs.Messages.Clear;

  AssertFalse('a concurrent build is refused', FController.Build);
  AssertFalse('Build is unavailable while building', FController.CanBuild);
  AssertEquals('only one process ever exists', 1, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('the controller returns to idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('Build is available again', FController.CanBuild);
end;

procedure TControllerTests.BuildRecordsTheDocumentVersionItCompiled;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('an unbuilt document has no recorded build version', 0,
    Int64(FController.BuiltVersion));

  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  WriteLn;'#10'end.'));
  AssertTrue('the build starts', FController.Build);
  AssertEquals('the build records the version it saved and compiled',
    Int64(FController.Document.Version), Int64(FController.BuiltVersion));

  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  Halt(2);'#10'end.'));
  AssertTrue('an edit during the build moves the document ahead',
    FController.Document.Version > FController.BuiltVersion);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;

  AssertTrue('the finished build still reports success',
    FController.ArtifactAvailable or (FController.LastExitCode = 0));
  AssertTrue('the recorded version stays behind the edited document',
    FController.Document.Version > FController.BuiltVersion);

  FDialogs.UnsavedChoice := tucDiscard;
  AssertTrue('opening another file forgets the recorded version',
    FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('a freshly opened document has no recorded build version', 0,
    Int64(FController.BuiltVersion));
end;

procedure TControllerTests.BuildPublishesTheExactCommandAndKeepsRawOutput;
var
  CommandRow: string;
  I: Integer;
  Noise: string;
  SeenNoise: Boolean;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);

  CommandRow := FOutputSurface.Rows[1];
  AssertTrue('the first row names the compiler: ' + CommandRow,
    Pos(FakeCompilerPath, CommandRow) > 0);
  AssertTrue('the first row names the source: ' + CommandRow,
    Pos(SourcePath('hello.lpr'), CommandRow) > 0);
  AssertTrue('the first row requests a rebuild: ' + CommandRow,
    Pos('-B', CommandRow) > 0);

  Noise := 'Free Pascal Compiler version 3.2.2 [2021/05/16] for x86_64';
  FProcesses.LastRunner.QueueChunk(UTF8String(Noise + #13#10 +
    'Compiling hello.lpr'#13#10));
  FController.Poll;

  SeenNoise := False;
  for I := 0 to FOutputSurface.Rows.Count - 1 do
    if FOutputSurface.Rows[I] = Noise then
      SeenNoise := True;
  AssertTrue('non-diagnostic output is retained verbatim', SeenNoise);
  AssertEquals('a carriage return never becomes its own row',
    'Compiling hello.lpr',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.BuildClearsTheOutputAndDiagnosticsOfThePreviousBuild;
var
  StaleRow: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the first build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    DiagnosticLine(SourcePath('hello.lpr'), 3, 5, 'Identifier not found') +
    #13#10 + 'Compiling hello.lpr'#13#10));
  FProcesses.LastRunner.QueueExit(1);
  DrainController;
  StaleRow := 2;
  AssertTrue('the first build leaves a navigable diagnostic behind',
    FController.NavigateDiagnostic(StaleRow));
  AssertTrue('the first build leaves output behind',
    FOutputSurface.Rows.Count > 1);

  AssertTrue('the second build starts', FController.Build);

  AssertEquals('a new build starts from an empty output view', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('no row of the previous build survives', -1,
    FOutputSurface.Rows.IndexOf('Compiling hello.lpr'));
  AssertTrue('the new command row is the published command',
    Pos(FakeCompilerPath, FOutputSurface.Rows[1]) > 0);
  AssertFalse('no diagnostic of the previous build survives',
    FController.NavigateDiagnostic(StaleRow));
end;

procedure TControllerTests.DiagnosticActivationNavigatesOnlyTheActiveSource;
var
  ForeignRow, MatchingRow, PlainRow: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);

  FProcesses.LastRunner.QueueChunk(UTF8String(
    DiagnosticLine(SourcePath('hello.lpr'), 3, 5, 'Identifier not found') +
    #13#10 +
    DiagnosticLine(SourcePath('other.lpr'), 9, 2, 'Identifier not found') +
    #13#10 + 'Compiling hello.lpr'#13#10));
  FController.Poll;

  MatchingRow := FOutputSurface.Rows.Count - 3;
  ForeignRow := FOutputSurface.Rows.Count - 2;
  PlainRow := FOutputSurface.Rows.Count - 1;

  AssertTrue('a diagnostic in the open source navigates',
    FController.NavigateDiagnostic(MatchingRow));
  AssertEquals('the caret lands on the diagnostic line', 2,
    FEditorSurface.CaretLine);
  AssertEquals('the caret lands on the diagnostic column', 4,
    FEditorSurface.CaretColumn);

  FDialogs.Messages.Clear;
  AssertFalse('a diagnostic in a file that is not on disk never navigates',
    FController.NavigateDiagnostic(ForeignRow));
  AssertEquals('the caret is unmoved by an unreachable diagnostic', 2,
    FEditorSurface.CaretLine);
  AssertEquals('no document is opened for a file that is not on disk', 1,
    FController.Documents.Count);
  AssertEquals('an unreachable diagnostic reports nothing at all', 0,
    FDialogs.Messages.Count);
  AssertFalse('clicking it again still reports nothing',
    FController.NavigateDiagnostic(ForeignRow));
  AssertEquals('so a list of them cannot cascade dialogs', 0,
    FDialogs.Messages.Count);
  AssertFalse('a plain output row is not a diagnostic',
    FController.NavigateDiagnostic(PlainRow));
  AssertFalse('a row outside the output is not a diagnostic',
    FController.NavigateDiagnostic(FOutputSurface.Rows.Count + 5));
end;

function TControllerTests.CopyCorpusProject: string;
begin
  Result := SourcePath('build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Result);
  CopyTestFile(LpiFixturePath('build_modes.lpr'),
    SourcePath('build_modes.lpr'));
  CopyTestFile(LpiFixturePath('helper.pas'), SourcePath('helper.pas'));
end;

procedure TControllerTests.OpeningAProjectExposesIt;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the project is exposed', Assigned(FController.Project));
  AssertEquals('the project carries its title', 'build modes',
    FController.Project.Title);
  AssertEquals('the project declares two units', 2,
    FController.Project.UnitCount);
end;

procedure TControllerTests.OpeningAMalformedProjectReportsAndLeavesNone;
var
  Path: string;
begin
  Path := WriteSource('broken.lpi', '<CONFIG>'#13#10);
  FDialogs.Messages.Clear;
  AssertFalse('a malformed project must not open',
    FController.OpenProject(Path));
  AssertFalse('no project is left behind', Assigned(FController.Project));
  AssertEquals('exactly one message is reported', 1,
    FDialogs.Messages.Count);
  AssertTrue('the failure names the file',
    Pos('broken.lpi', FDialogs.Messages[0]) > 0);
end;

procedure TControllerTests.BuildWithAProjectSavesEveryModifiedProjectUnit;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the first unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertTrue('the second unit must open',
    FController.OpenFile(FController.Project.Units[1].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  AssertEquals('both units are modified', 2,
    FController.Documents.ModifiedCount);
  FToolchains.MakeInvalid('no compiler for this case');
  FController.Build;
  AssertEquals('both units were saved before the refusal', 0,
    FController.Documents.ModifiedCount);
end;

procedure TControllerTests.BuildDoesNotSaveAFileOutsideTheProject;
var
  StrangerPath: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  StrangerPath := WriteSource('stranger.pas',
    'unit stranger;'#13#10'end.'#13#10);
  AssertTrue('the stranger must open', FController.OpenFile(StrangerPath));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  AssertEquals('two documents are modified', 2,
    FController.Documents.ModifiedCount);
  FToolchains.MakeInvalid('no compiler for this case');
  FController.Build;
  AssertEquals('only the project unit was saved', 1,
    FController.Documents.ModifiedCount);
  AssertTrue('the file outside the project is still unsaved',
    FController.Documents[
      FController.Documents.IndexOfPath(StrangerPath)].Modified);
end;

procedure TControllerTests.BuildDoesNotStartWhenARequiredSaveFails;
var
  FirstPath: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FirstPath := FController.Project.Units[0].Path;
  AssertTrue('the first unit must open', FController.OpenFile(FirstPath));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  AssertEquals('make the project unit unwritable', 0,
    FileSetAttr(FirstPath, faReadOnly));
  try
    AssertFalse('a build must not start when a required save fails',
      FController.Build);
    AssertEquals('the controller stays idle', Ord(aosIdle),
      Ord(FController.OperationState));
  finally
    AssertEquals('make the project unit writable again', 0,
      FileSetAttr(FirstPath, 0));
  end;
end;

procedure TControllerTests.BuildWithoutAProjectStillUsesTheDirectPlanner;
var
  Path: string;
begin
  Path := WriteSource('solo.lpr',
    'program solo;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('solo.lpr must open', FController.OpenFile(Path));
  AssertFalse('no project is open', Assigned(FController.Project));
  AssertTrue('the build starts', FController.Build);
  AssertTrue('the direct compiler was invoked',
    Pos('fpc', LowerCase(FProcesses.LastRunner.Spec.Executable)) > 0);
end;

procedure TControllerTests.BuildWithAProjectUsesLazBuild;
var
  Arguments: TProcessArguments;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the build starts', FController.Build);
  AssertTrue('lazbuild was invoked',
    Pos('lazbuild', LowerCase(FProcesses.LastRunner.Spec.Executable)) > 0);
  Arguments := FProcesses.LastRunner.Spec.Arguments;
  AssertTrue('the project file was passed',
    Pos('build_modes.lpi', Arguments[High(Arguments)]) > 0);
  AssertTrue('the primary config path was passed',
    Pos(PrimaryConfigPathForTests, Arguments[0]) > 0);
end;

procedure TControllerTests.BuildWithAProjectRefusesWithoutLazBuild;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FToolchains.LazBuildPath := '';
  FDialogs.Messages.Clear;
  AssertFalse('a project build without lazbuild must be refused',
    FController.Build);
  AssertTrue('the refusal names lazbuild',
    Pos('lazbuild', LowerCase(FDialogs.Messages.Text)) > 0);
end;

function LanguageWrites(AFactory: TFakeProcessFactory;
  const AKind: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  if not Assigned(AFactory.LastRunner) then
    Exit;
  for Index := 0 to AFactory.LastRunner.Written.Count - 1 do
    if Pos('"kind" : "' + AKind + '"',
      AFactory.LastRunner.Written[Index]) > 0 then
      Inc(Result);
end;

procedure TControllerTests.LanguageIsUnavailableWithoutAProject;
var
  Reason: string;
begin
  AssertFalse('no project means no Pascal analysis',
    FController.LanguageAvailable(Reason));
  AssertEquals('and the reason says so', AppMessageLanguageNeedsProject,
    Reason);
end;

procedure TControllerTests.OpeningAProjectStartsTheLanguageWorker;
var
  Reason: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project makes Pascal analysis available',
    FController.LanguageAvailable(Reason));
  AssertEquals('and there is nothing to explain', '', Reason);
end;

procedure TControllerTests.NoLanguageRequestIsIssuedWithoutAProject;
var
  Path: string;
begin
  Path := WriteSource('solo.pas', 'unit solo;'#13#10'end.'#13#10);
  AssertTrue('solo.pas must open', FController.OpenFile(Path));
  FDialogs.Messages.Clear;
  AssertFalse('go to definition is refused without a project',
    FController.GoToDefinition(1, 1));
  AssertTrue('and it says why',
    Pos(AppMessageLanguageNeedsProject, FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.OpeningADocumentMirrorsItToTheWorker;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.Poll;
  AssertTrue('the document reaches the worker as a mirror',
    LanguageWrites(FProcesses, 'open') +
    LanguageWrites(FProcesses, 'change') > 0);
end;

procedure TControllerTests.EditingADocumentSendsAVersionedChange;
var
  Before: Integer;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.Poll;
  Before := LanguageWrites(FProcesses, 'change');

  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  FController.Poll;
  AssertTrue('an edit sends a fresh mirror',
    LanguageWrites(FProcesses, 'change') > Before);
end;

procedure TControllerTests.ClosingAProjectStopsAnalysing;
var
  Reason: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('analysis is available', FController.LanguageAvailable(Reason));
  FController.CloseProject;
  AssertFalse('closing the project ends analysis',
    FController.LanguageAvailable(Reason));
  AssertEquals('the outline is cleared too', 0, Length(FController.Outline));
end;

procedure TControllerTests.RunIsOfferedForABuiltProjectWithNoDocumentOpen;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertFalse('Run is refused before a build', FController.CanRun);
  AssertTrue('the build starts', FController.Build);
  ForceDirectories(ExtractFileDir(FController.ArtifactPath));
  WriteBytes(FController.ArtifactPath, 'a compiled artifact');
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('no document is open', 0, FController.Documents.Count);
  AssertTrue('a built project is runnable with nothing else open',
    FController.CanRun);
end;

procedure TControllerTests.RunIsRefusedWhileAProjectUnitIsModified;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the build starts', FController.Build);
  ForceDirectories(ExtractFileDir(FController.ArtifactPath));
  WriteBytes(FController.ArtifactPath, 'a compiled artifact');
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertTrue('a built project is runnable', FController.CanRun);

  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertFalse('a modified project unit makes the artifact stale',
    FController.CanRun);
  FDialogs.Messages.Clear;
  AssertFalse('Run says so rather than launching a stale binary',
    FController.Run);
  AssertTrue('the refusal names staleness',
    Pos(AppMessageRunStaleArtifact, FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.StatusNamesTheProjectAndItsBuildMode;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the status names the project',
    Pos('build modes', FController.StatusText) > 0);
  AssertTrue('the status names the build mode that will be used',
    Pos('[Debug]', FController.StatusText) > 0);
end;

procedure TControllerTests.StatusNamesWhatRunWouldLaunch;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('before a build the status says nothing is built',
    Pos(AppStatusNothingBuilt, FController.StatusText) > 0);
end;

procedure TControllerTests.StatusWithoutAProjectIsUnchanged;
var
  Path: string;
begin
  Path := WriteSource('solo.lpr',
    'program solo;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('solo.lpr must open', FController.OpenFile(Path));
  AssertEquals('no project field appears without a project', 0,
    Pos(AppStatusProjectPrefix, FController.StatusText));
end;

procedure TControllerTests.ClosingAProjectRemovesItFromTheStatus;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.CloseProject;
  AssertFalse('no project is open', Assigned(FController.Project));
  AssertEquals('the project field is gone', 0,
    Pos(AppStatusProjectPrefix, FController.StatusText));
end;

procedure TControllerTests.StatusNamesTheDefaultModeNotTheFirstOne;
var
  Path: string;
begin
  Path := WriteSource('secondary.lpi',
    '<?xml version="1.0" encoding="UTF-8"?>'#13#10 +
    '<CONFIG>'#13#10 +
    '  <ProjectOptions>'#13#10 +
    '    <General><Title Value="secondary"/></General>'#13#10 +
    '    <BuildModes Count="2">'#13#10 +
    '      <Item1 Name="Debug"/>'#13#10 +
    '      <Item2 Name="Release" Default="True"/>'#13#10 +
    '    </BuildModes>'#13#10 +
    '  </ProjectOptions>'#13#10 +
    '</CONFIG>'#13#10);
  AssertTrue('the secondary-default project must open',
    FController.OpenProject(Path));
  AssertTrue('the status names Release, the declared default',
    Pos('[Release]', FController.StatusText) > 0);
end;

procedure TControllerTests.DiagnosticInAnotherOpenDocumentActivatesIt;
var
  FirstPath: string;
  SecondPath: string;
begin
  FirstPath := WriteSource('first.pas',
    'unit first;'#13#10'end.'#13#10);
  SecondPath := WriteSource('second.pas',
    'unit second;'#13#10'begin'#13#10'end.'#13#10);

  AssertTrue('first.pas must open', FController.OpenFile(FirstPath));
  AssertTrue('second.pas must open', FController.OpenFile(SecondPath));
  AssertTrue('second.pas must be active',
    SameFileName(SecondPath, FController.Document.Path));

  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(FirstPath, 1, 6, 'something wrong'));

  AssertTrue('the diagnostic must navigate',
    FController.NavigateDiagnostic(0));
  AssertTrue('the named document becomes active',
    SameFileName(FirstPath, FController.Document.Path));
end;

procedure TControllerTests.DiagnosticInAnUnopenedUnitOpensIt;
var
  ActivePath: string;
  OtherPath: string;
begin
  ActivePath := WriteSource('active.pas',
    'unit active;'#13#10'end.'#13#10);
  OtherPath := WriteSource('other.pas',
    'unit other;'#13#10'begin'#13#10'end.'#13#10);

  AssertTrue('active.pas must open', FController.OpenFile(ActivePath));
  AssertEquals('exactly one document is open', 1,
    FController.Documents.Count);

  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(OtherPath, 2, 1, 'something wrong'));

  AssertTrue('the diagnostic must navigate',
    FController.NavigateDiagnostic(0));
  AssertEquals('the unopened unit is now open', 2,
    FController.Documents.Count);
  AssertTrue('the unopened unit is active',
    SameFileName(OtherPath, FController.Document.Path));
end;

procedure TControllerTests.DiagnosticNavigationKeepsTheProblemsList;
var
  ActivePath: string;
  OtherPath: string;
  RowsBefore: Integer;
begin
  ActivePath := WriteSource('active.pas',
    'unit active;'#13#10'end.'#13#10);
  OtherPath := WriteSource('other.pas',
    'unit other;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('active.pas must open', FController.OpenFile(ActivePath));

  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(OtherPath, 2, 1, 'first'));
  FOutputView.AppendLine(DiagnosticLine(OtherPath, 3, 1, 'second'));
  RowsBefore := FOutputView.RowCount;

  AssertTrue('the first diagnostic navigates',
    FController.NavigateDiagnostic(0));
  AssertEquals('navigating must not clear the problems list', RowsBefore,
    FOutputView.RowCount);
  AssertTrue('the second diagnostic still navigates',
    FController.NavigateDiagnostic(1));
  AssertEquals('the unit is opened once, not twice', 2,
    FController.Documents.Count);
end;

procedure TControllerTests.PollFeedsOutputBeforeItTransitionsOnExit;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    'Compiling hello.lpr'#13#10'aborted without a final newline'));
  FProcesses.LastRunner.QueueExit(3);

  FController.Poll;

  AssertEquals('one poll observes the exit', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertEquals('the observed exit code is kept', 3, FController.LastExitCode);
  AssertEquals('the terminated line reached the view', 'Compiling hello.lpr',
    FOutputSurface.Rows[2]);
  AssertEquals('the unterminated tail is flushed by the transition',
    'aborted without a final newline', FOutputSurface.Rows[3]);
  AssertEquals('the completion line is written after every output row',
    'Build finished with exit code 3',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the view holds the command, the output and the completion', 5,
    FOutputSurface.Rows.Count);
end;

procedure TControllerTests.ArtifactPublishesOnlyOnExitZeroWithAnExistingFile;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));

  AssertTrue('the first build starts', BuildAndFinish(0));
  AssertFalse('exit zero without a file publishes nothing',
    FController.ArtifactAvailable);

  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  AssertTrue('the second build starts', BuildAndFinish(1));
  AssertFalse('a nonzero exit publishes nothing even with a file',
    FController.ArtifactAvailable);

  AssertTrue('the third build starts', BuildAndFinish(0));
  AssertTrue('exit zero with an existing file publishes the artifact',
    FController.ArtifactAvailable);
  AssertEquals('the published artifact is the planned one',
    ArtifactPathFor('hello.lpr'), FController.ArtifactPath);
end;

procedure TControllerTests.SaveAsWritesTheChosenPathAndFollowsIt;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit renamed;'));
  FDialogs.AcceptSavePath(SourcePath('second.pas'));

  AssertTrue('Save As proceeds', FController.SaveAs);
  AssertEquals('the user is asked for a path exactly once', 1,
    FDialogs.SavePrompts);
  AssertEquals('the dialog is offered the current path',
    SourcePath('first.pas'), FDialogs.SuggestedSavePath);
  AssertEquals('the chosen path receives the edited text', 'unit renamed;',
    ReadSource('second.pas'));
  AssertEquals('the original file keeps the text it was opened with',
    'unit first;', ReadSource('first.pas'));
  AssertEquals('the document follows the chosen path',
    SourcePath('second.pas'), FController.Document.Path);
  AssertFalse('the document is clean after Save As',
    FController.Document.Modified);
end;

procedure TControllerTests.SaveAsCancelledByTheUserWritesNothing;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit renamed;'));
  FDialogs.Messages.Clear;

  AssertFalse('a cancelled Save As refuses', FController.SaveAs);
  AssertEquals('the user is still asked exactly once', 1,
    FDialogs.SavePrompts);
  AssertEquals('a cancelled Save As is not an error to explain', 0,
    FDialogs.Messages.Count);
  AssertFalse('a cancelled Save As writes no new file',
    FileExists(SourcePath('second.pas')));
  AssertEquals('the original file is untouched', 'unit first;',
    ReadSource('first.pas'));
  AssertEquals('the document keeps its path', SourcePath('first.pas'),
    FController.Document.Path);
  AssertTrue('the unsaved edit survives', FController.Document.Modified);
end;

procedure TControllerTests.SaveAsOverExistingTargetInvalidatesTheArtifact;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  WriteBytes(ArtifactPathFor('first.pas'), 'stand-in artifact');
  AssertTrue('the build starts', BuildAndFinish(0));
  AssertTrue('the build publishes an artifact',
    FController.ArtifactAvailable);

  FDialogs.AcceptSavePath(SourcePath('second.pas'));
  AssertTrue('Save As over an existing target proceeds', FController.SaveAs);

  AssertEquals('the existing target is overwritten', 'unit first;',
    ReadSource('second.pas'));
  AssertFalse('the artifact of the old path is no longer offered',
    FController.ArtifactAvailable);
  AssertEquals('the artifact path is forgotten', '',
    FController.ArtifactPath);
end;

procedure TControllerTests.CloseIsRefusedWhenTheUserCancels;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  AssertTrue('a clean document closes without a prompt',
    FController.ConfirmClose);
  AssertEquals('a clean document is never questioned', 0,
    FDialogs.UnsavedPrompts);

  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('a cancelled prompt refuses the close', FController.ConfirmClose);
  AssertEquals('the file on disk is untouched', 'unit first;',
    ReadSource('first.pas'));
  AssertTrue('the edit survives a cancelled close',
    FController.Document.Modified);

  FDialogs.UnsavedChoice := tucSave;
  AssertTrue('an approved close proceeds', FController.ConfirmClose);
  AssertEquals('the approved close writes the file', 'unit edited;',
    ReadSource('first.pas'));
end;

procedure TControllerTests.ClosingIsRefusedAtTheFirstDocumentTheUserCancels;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit first edited;'));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit second edited;'));
  AssertEquals('both documents are modified', 2,
    FController.Documents.ModifiedCount);
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('a cancelled close refuses', FController.ConfirmClose);
  AssertEquals('nothing was closed', 2, FController.Documents.Count);
  AssertEquals('the user was asked exactly once', 1,
    FDialogs.UnsavedPrompts);
end;

procedure TControllerTests.ClosingOneDocumentLeavesTheOthersOpen;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  AssertTrue('the clean active document closes',
    FController.CloseDocument(1));
  AssertEquals('one document remains', 1, FController.Documents.Count);
  AssertEquals('and it is the first', SourcePath('first.pas'),
    FController.Document.Path);
  AssertEquals('the editor view follows the new active document',
    UnicodeString('unit first;'), FEditorSurface.Text);
end;

procedure TControllerTests.ClosingAsksAboutEveryModifiedDocument;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit first edited;'));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit second edited;'));
  FDialogs.UnsavedChoice := tucDiscard;
  AssertTrue('discarding both allows the close', FController.ConfirmClose);
  AssertEquals('the user was asked once per modified document', 2,
    FDialogs.UnsavedPrompts);
  AssertEquals('discarding wrote neither file', 'unit first;',
    ReadSource('first.pas'));
  AssertEquals('nor the second', 'unit second;', ReadSource('second.pas'));
end;

procedure TControllerTests.ClosingSkipsCleanDocumentsAndStillAsksAboutLaterOnes;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit second edited;'));
  AssertEquals('only the second is modified', 1,
    FController.Documents.ModifiedCount);
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('a clean document does not end the questioning',
    FController.ConfirmClose);
  AssertEquals('the modified document behind it was still asked about', 1,
    FDialogs.UnsavedPrompts);
  AssertEquals('and the prompt named it', SourcePath('second.pas'),
    FDialogs.UnsavedPath);
end;

procedure TControllerTests.OutputViewJoinsALineSplitAcrossTwoChunks;
begin
  FOutputView.AppendText(UTF8String('Compiling hel'), tooStandardOutput);
  AssertEquals('an unterminated fragment is not yet a row', 0,
    FOutputSurface.Rows.Count);

  FOutputView.AppendText(
    UTF8String('lo.lpr'#13#10'Linking hello.exe'#13#10), tooStandardOutput);

  AssertEquals('the two fragments become one row and no more', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('the fragments are joined in order', 'Compiling hello.lpr',
    FOutputSurface.Rows[0]);
  AssertEquals('the following whole line is its own row',
    'Linking hello.exe', FOutputSurface.Rows[1]);
end;

procedure TControllerTests.
  OutputViewKeepsACarriageReturnPairSplitAcrossTwoChunks;
begin
  FOutputView.AppendText(UTF8String('first'#13), tooStandardOutput);
  AssertEquals('a carriage return ends the row on its own', 1,
    FOutputSurface.Rows.Count);

  FOutputView.AppendText(UTF8String(#10'second'#13#10), tooStandardOutput);

  AssertEquals('the line feed that opens the next chunk starts no row', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('the row closed by the carriage return is intact', 'first',
    FOutputSurface.Rows[0]);
  AssertEquals('the next row carries no leading remnant', 'second',
    FOutputSurface.Rows[1]);
end;

procedure TControllerTests.OutputViewKeepsHalfLinesOfTwoStreamsApart;
begin
  FOutputView.AppendText(UTF8String('out hal'), tooStandardOutput);
  FOutputView.AppendText(UTF8String('err hal'), tooStandardError);
  AssertEquals('neither half line is a row yet', 0,
    FOutputSurface.Rows.Count);

  FOutputView.AppendText(UTF8String('f one'#13#10), tooStandardOutput);
  FOutputView.AppendText(UTF8String('f two'#13#10), tooStandardError);
  FOutputView.Flush;

  AssertEquals('each stream closes exactly one row', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('the standard output halves join each other', 'out half one',
    FOutputSurface.Rows[0]);
  AssertEquals('the standard error halves join each other', 'err half two',
    FOutputSurface.Rows[1]);
end;

procedure TControllerTests.OutputViewFollowsTheEndOnlyForAReaderWhoIsThere;
begin
  FOutputSurface.SetScrolledToEnd(True);
  FOutputView.AppendLine('first');
  AssertEquals('a reader already at the end is carried along', 1,
    FOutputSurface.ScrollCount);

  FOutputSurface.SetScrolledToEnd(False);
  FOutputView.AppendText(UTF8String('second'#13#10), tooStandardOutput);

  AssertEquals('a reader who scrolled up is left where they are', 1,
    FOutputSurface.ScrollCount);
  AssertEquals('the row still arrives while they read', 2,
    FOutputSurface.Rows.Count);

  FOutputSurface.SetScrolledToEnd(True);
  FOutputView.AppendText(UTF8String('third'#13#10), tooStandardOutput);
  AssertEquals('returning to the end resumes following', 2,
    FOutputSurface.ScrollCount);
end;

procedure TControllerTests.OutputViewBoundsItsOwnRetentionWithItsOwnMarker;
var
  I: Integer;
begin
  FOutputView.RowLimit := 8;
  for I := 1 to 40 do
    FOutputView.AppendLine('row ' + IntToStr(I));

  AssertTrue('the view never exceeds its own bound',
    FOutputView.RowCount <= 8);
  AssertEquals('the view and the surface agree on every row',
    FOutputView.RowCount, FOutputSurface.Rows.Count);
  AssertTrue('the view records that it discarded rows', FOutputView.Truncated);
  AssertEquals('the marker leads the retained rows',
    OutputViewTruncationMarker, FOutputSurface.Rows[0]);
  AssertEquals('the newest row is retained', 'row 40',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the oldest row is gone', -1,
    FOutputSurface.Rows.IndexOf('row 1'));
end;

procedure TControllerTests.SessionTruncationMarkerIsNeverRenderedAsOutput;
var
  I: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);

  FProcesses.LastRunner.QueueChunk(ProcessTruncationMarker);
  FProcesses.LastRunner.QueueChunk(UTF8String('Compiling hello.lpr'#13#10));
  FController.Poll;

  for I := 0 to FOutputSurface.Rows.Count - 1 do
    AssertEquals('the session marker never claims a loss the view did not have',
      0, Pos('discarded the oldest output to stay', FOutputSurface.Rows[I]));
  AssertEquals('the surviving chunk is still rendered', 'Compiling hello.lpr',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.
  StatusReportsPathDirtyToolchainOperationAndProductVersion;
var
  Status: string;
begin
  Status := FController.StatusText;
  AssertTrue('an empty workbench names the product version: ' + Status,
    Pos(ProductVersionForTests, Status) > 0);
  AssertTrue('an empty workbench names the compiler version: ' + Status,
    Pos(FakeCompilerVersion, Status) > 0);

  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Status := FController.StatusText;
  AssertTrue('the status names the open path: ' + Status,
    Pos(SourcePath('hello.lpr'), Status) > 0);
  AssertEquals('a clean document carries no dirty marker', 0,
    Pos('*', Status));

  FEditorSurface.SimulateUserEdit(UnicodeString('program hello;'#10'end.'));
  Status := FController.StatusText;
  AssertTrue('a dirty document is marked: ' + Status, Pos('*', Status) > 0);

  AssertTrue('the build starts', FController.Build);
  Status := FController.StatusText;
  AssertTrue('the status names the running operation: ' + Status,
    Pos('Building', Status) > 0);
end;

procedure TControllerTests.RunIsUnavailableUntilABuildSucceeds;
begin
  AssertFalse('an empty workbench cannot run', FController.CanRun);
  AssertFalse('an empty workbench refuses to run', FController.Run);
  AssertEquals('the refusal names the missing build',
    AppMessageRunNeedsBuild, FDialogs.Messages[0]);

  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertFalse('an unbuilt document cannot run', FController.CanRun);

  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  AssertTrue('a failing build starts', BuildAndFinish(1));
  AssertFalse('a failed build leaves Run unavailable', FController.CanRun);
  FDialogs.Messages.Clear;
  AssertFalse('a failed build refuses to run', FController.Run);
  AssertEquals('no process is created for a refused run', 1,
    FProcesses.CreatedCount);
  AssertEquals('the refusal names the missing build',
    AppMessageRunNeedsBuild, FDialogs.Messages[0]);

  AssertTrue('a succeeding build starts', BuildAndFinish(0));
  AssertTrue('a successful build offers Run', FController.CanRun);
end;

procedure TControllerTests.RunRefusesAnArtifactThatNoLongerExists;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the build offers Run', FController.CanRun);
  AssertTrue('remove the artifact behind the controller',
    SysUtils.DeleteFile(ArtifactPathFor('hello.lpr')));
  FDialogs.Messages.Clear;

  AssertFalse('a vanished artifact is not run', FController.Run);

  AssertEquals('no process is created', 1, FProcesses.CreatedCount);
  AssertEquals('the state machine stays idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertEquals('the refusal names the artifact it could not find', 1,
    Pos(AppMessageRunArtifactMissing + ArtifactPathFor('hello.lpr'),
    FDialogs.Messages[0]));
  AssertFalse('Run is withdrawn once the artifact is known to be gone',
    FController.CanRun);
end;

procedure TControllerTests.RunRefusesAnArtifactOlderThanTheOpenDocument;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  WriteLn;'#10'end.'));
  AssertTrue('the edit moves the document past the build',
    FController.Document.Version > FController.BuiltVersion);
  FDialogs.Messages.Clear;

  AssertFalse('a stale artifact is not offered', FController.CanRun);
  AssertFalse('a stale artifact is not run', FController.Run);

  AssertEquals('no process is created', 1, FProcesses.CreatedCount);
  AssertEquals('the refusal names the stale artifact',
    AppMessageRunStaleArtifact, FDialogs.Messages[0]);
  AssertTrue('the artifact itself is still on disk',
    FileExists(ArtifactPathFor('hello.lpr')));

  AssertTrue('building the edit again starts', BuildAndFinish(0));
  AssertTrue('a rebuilt document runs again', FController.CanRun);
end;

procedure TControllerTests.RunLaunchesTheArtifactFromTheSourceDirectory;
var
  Spec: TProcessSpec;
begin
  AssertTrue('build the hello source', OpenBuiltHello);

  AssertTrue('the run starts', FController.Run);

  AssertEquals('the run creates a second process', 2,
    FProcesses.CreatedCount);
  Spec := FProcesses.LastRunner.Spec;
  AssertEquals('the run launches the compiled artifact',
    ArtifactPathFor('hello.lpr'), Spec.Executable);
  AssertEquals('the run passes no arguments of its own', 0,
    Length(Spec.Arguments));
  AssertEquals('the program runs beside its own source', FTempDir,
    Spec.WorkingDirectory);
  AssertEquals('the controller is running', Ord(aosRunning),
    Ord(FController.OperationState));
  AssertTrue('the published command names the artifact: ' +
    FOutputSurface.Rows[0],
    Pos(ArtifactPathFor('hello.lpr'), FOutputSurface.Rows[0]) > 0);
  AssertEquals('the run starts from an output view of its own', 1,
    FOutputSurface.Rows.Count);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('the completion names the run, not the build',
    'Run finished with exit code 0',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.RunNeverReadsItsOwnOutputAsCompilerDiagnostics;
var
  I, ProgramRow: Integer;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    DiagnosticLine(SourcePath('hello.lpr'), 2, 1, 'printed by the program') +
    #13#10));
  FController.Poll;

  ProgramRow := FOutputSurface.Rows.Count - 1;
  AssertEquals('the program line is rendered verbatim',
    DiagnosticLine(SourcePath('hello.lpr'), 2, 1, 'printed by the program'),
    FOutputSurface.Rows[ProgramRow]);
  for I := 0 to FOutputSurface.Rows.Count - 1 do
    AssertFalse('no row a program printed is a navigable diagnostic: row ' +
      IntToStr(I), FController.NavigateDiagnostic(I));
end;

procedure TControllerTests.RunLeavesTheArtifactOfTheBuildThatPublishedIt;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the first run starts', FController.Run);
  FProcesses.LastRunner.QueueExit(0);
  DrainController;

  AssertTrue('a program exiting zero republishes nothing it did not build',
    FController.ArtifactAvailable);
  AssertEquals('the artifact is still the one the build named',
    ArtifactPathFor('hello.lpr'), FController.ArtifactPath);
  AssertTrue('Run is offered again after a successful run',
    FController.CanRun);

  AssertTrue('the second run starts', FController.Run);
  FProcesses.LastRunner.QueueExit(3);
  DrainController;

  AssertEquals('the program exit code is kept', 3, FController.LastExitCode);
  AssertTrue('a program exiting nonzero never withdraws a good artifact',
    FController.ArtifactAvailable);
  AssertTrue('Run is offered again after a failing run', FController.CanRun);
  AssertTrue('Build is offered again after a failing run',
    FController.CanBuild);
end;

procedure TControllerTests.BuildAndRunAndOpenAreRefusedWhileAProgramRuns;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  FDialogs.Messages.Clear;

  AssertFalse('Build is unavailable while a program runs',
    FController.CanBuild);
  AssertFalse('a build is refused while a program runs', FController.Build);
  AssertEquals('the build refusal names the running operation',
    AppMessageBuildWhileBusy, FDialogs.Messages[0]);

  AssertFalse('Run is unavailable while a program runs', FController.CanRun);
  AssertFalse('a second run is refused', FController.Run);
  AssertEquals('the run refusal names the running operation',
    AppMessageRunWhileBusy, FDialogs.Messages[1]);

  AssertFalse('Open is unavailable while a program runs',
    FController.CanOpen);
  AssertFalse('an open is refused while a program runs',
    FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('the open refusal names the running operation',
    AppMessageOpenWhileBusy, FDialogs.Messages[2]);

  AssertEquals('only the build and the run ever existed', 2,
    FProcesses.CreatedCount);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertTrue('Build is available again once the program exits',
    FController.CanBuild);
end;

procedure TControllerTests.StopIsRequestedOnceAndHoldsUntilTheExitIsObserved;
var
  Runner: TFakeProcessRunner;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  Runner := FProcesses.LastRunner;
  Runner.IgnoreStopRequests;

  AssertTrue('Stop is offered while a program runs', FController.CanStop);
  AssertTrue('the stop is accepted', FController.Stop);

  AssertEquals('the controller enters the stopping state', Ord(aosStopping),
    Ord(FController.OperationState));
  AssertEquals('the child is asked to stop exactly once', 1,
    Runner.StopRequests);
  AssertFalse('a second Stop is not offered', FController.CanStop);
  AssertFalse('a second Stop is refused', FController.Stop);
  AssertEquals('a refused second Stop never reaches the child', 1,
    Runner.StopRequests);

  FController.Poll;
  FController.Poll;
  AssertEquals('the controller stays non-idle until the exit is observed',
    Ord(aosStopping), Ord(FController.OperationState));
  AssertFalse('Build stays unavailable until the exit is observed',
    FController.CanBuild);
  AssertEquals('an unobserved exit is never claimed', Ord(psoNone),
    Ord(FController.LastStopOutcome));

  Runner.QueueExit(ProcessTerminationExitCode);
  DrainController;

  AssertEquals('the observed exit returns the controller to idle',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the observed stop is recorded', Ord(psoStopped),
    Ord(FController.LastStopOutcome));
  AssertEquals('the completion names the run and its exit code',
    'Run finished with exit code ' + IntToStr(ProcessTerminationExitCode),
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.StopReportsTheExceededDeadlineAndReleasesTheRunner;
var
  Runner: TFakeProcessRunner;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  Runner := FProcesses.LastRunner;
  Runner.QueueChunk(UTF8String('TYFPCODE_RUN 000001'#13#10));
  Runner.ExceedTheStopDeadlineAfter(2);
  FController.Poll;
  AssertTrue('the stop is accepted', FController.Stop);
  FDialogs.Messages.Clear;

  FController.Poll;
  AssertEquals('a pending stop is not yet a deadline', Ord(aosStopping),
    Ord(FController.OperationState));

  FController.Poll;
  FController.Poll;

  AssertEquals('an exceeded deadline releases the state machine',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the exceeded deadline is recorded',
    Ord(psoDeadlineExceeded), Ord(FController.LastStopOutcome));
  AssertEquals('the user is told the program was abandoned', 1,
    FDialogs.Messages.Count);
  AssertEquals('the report names the exceeded stop deadline',
    AppMessageStopDeadlineExceeded, FDialogs.Messages[0]);
  AssertEquals('the output records the abandonment rather than an exit code',
    'Run abandoned: no exit was observed within the stop deadline',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the output the program did produce is kept',
    'TYFPCODE_RUN 000001', FOutputSurface.Rows[1]);
  AssertEquals('the abandoned child is never asked to stop again', 1,
    Runner.StopRequests);

  Runner.QueueChunk(UTF8String('TYFPCODE_RUN 000002'#13#10));
  Runner.QueueExit(7);
  FController.Poll;

  AssertEquals('an abandoned child can no longer write into the view', 3,
    FOutputSurface.Rows.Count);
  AssertEquals('no ghost completion follows the abandonment',
    'Run abandoned: no exit was observed within the stop deadline',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('an abandoned child can no longer report an exit code', 0,
    FController.LastExitCode);

  AssertTrue('the workbench is usable again', FController.CanBuild);
  AssertTrue('the second run starts', FController.Run);
  AssertEquals('the abandoned runner is replaced, never reused', 3,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.StopUnwindsABuildWhoseCompilerWillNotFinish;
var
  Runner: TFakeProcessRunner;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  Runner := FProcesses.LastRunner;
  Runner.IgnoreStopRequests;

  AssertTrue('Stop is offered while a compiler runs', FController.CanStop);
  AssertTrue('the stop is accepted', FController.Stop);
  AssertEquals('the compiler is asked to stop exactly once', 1,
    Runner.StopRequests);

  Runner.QueueExit(ProcessTerminationExitCode);
  DrainController;

  AssertEquals('a stopped build returns the controller to idle',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the completion names the build it interrupted',
    'Build finished with exit code ' + IntToStr(ProcessTerminationExitCode),
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertFalse('an interrupted build publishes no artifact',
    FController.ArtifactAvailable);
  AssertTrue('Open is offered again after a stopped build',
    FController.CanOpen);
  AssertTrue('Build is offered again after a stopped build',
    FController.CanBuild);
end;

procedure TControllerTests.StopAbandonsACompilerThatOutlastsTheDeadline;
var
  Runner: TFakeProcessRunner;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  AssertTrue('the build starts', FController.Build);
  Runner := FProcesses.LastRunner;
  Runner.ExceedTheStopDeadlineAfter(2);
  AssertTrue('the stop is accepted', FController.Stop);
  FDialogs.Messages.Clear;

  FController.Poll;
  AssertEquals('a pending stop is not yet a deadline', Ord(aosStopping),
    Ord(FController.OperationState));

  FController.Poll;

  AssertEquals('an exceeded deadline releases the state machine',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the output names the build it abandoned, not a run',
    'Build abandoned: no exit was observed within the stop deadline',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the exceeded deadline is recorded',
    Ord(psoDeadlineExceeded), Ord(FController.LastStopOutcome));
  AssertEquals('the user is told the compiler was abandoned once', 1,
    FDialogs.Messages.Count);
  AssertEquals('the report names the exceeded stop deadline',
    AppMessageStopDeadlineExceeded, FDialogs.Messages[0]);
  AssertFalse('an abandoned build publishes no artifact even with a file',
    FController.ArtifactAvailable);
  AssertFalse('an abandoned build leaves nothing to run',
    FController.CanRun);
  AssertTrue('Open is offered again after an abandoned build',
    FController.CanOpen);
  AssertTrue('the workbench is usable again', FController.CanBuild);
end;

procedure TControllerTests.ShutdownStopsAnUnfinishedBuild;
var
  Runner: TFakeProcessRunner;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  Runner := FProcesses.LastRunner;
  AssertTrue('the build is still running', Runner.IsRunning);

  FController.Free;
  FController := nil;

  AssertEquals('shutdown asks the owned process to stop exactly once', 1,
    Runner.StopRequests);
  AssertFalse('shutdown waits for the process to leave the running state',
    Runner.IsRunning);
end;

procedure TControllerTests.ShutdownOutlastsEscalationWithoutHoldingTheWindow;
begin
  AssertTrue('the backstop outlasts the escalation it guards',
    ControllerShutdownDeadlineMs > ProcessStopRequestDeadlineMs +
    ProcessStopForcedDeadlineMs);
  AssertTrue('the backstop adds no more than a second to that escalation, ' +
    'so closing never holds the window past the Not Responding threshold ' +
    'on our own account',
    ControllerShutdownDeadlineMs <= ProcessStopRequestDeadlineMs +
    ProcessStopForcedDeadlineMs + 1000);
end;

procedure TControllerTests.StatusNamesTheBoundToolchainWhenOneIsBound;
var
  Status: string;
begin
  FToolchains.MakeValid('C:\toolchains\fpc\fpc.exe', '3.2.2');
  Status := FController.StatusText;
  AssertEquals('an unbound status names no toolchain id', 0,
    Pos('fpc-aaaa', Status));
  AssertTrue('binding succeeds', FToolchains.BindToolchain('fpc-aaaa'));
  Status := FController.StatusText;
  AssertTrue('the resolved binding is visible in the status surface: ' +
    Status, Pos('fpc-aaaa', Status) > 0);
  AssertTrue('the status still names the compiler version: ' + Status,
    Pos('FPC 3.2.2', Status) > 0);
end;

procedure TControllerTests.BuildOutputNamesTheResolvedToolchain;
var
  StagedPath: string;
begin
  FToolchains.MakeValid('C:\toolchains\fpc\fpc.exe', '3.2.2');
  FToolchains.BindToolchain('fpc-aaaa');
  StagedPath := WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('the fixture opens', FController.OpenFile(StagedPath));
  AssertTrue('the build starts', FController.Build);
  AssertTrue('the build surface names the resolved binding: ' +
    FOutputSurface.Rows.Text,
    Pos('Toolchain: fpc-aaaa', FOutputSurface.Rows.Text) > 0);
end;

procedure TControllerTests.SaveRefusesAFileSomeoneElseChangedAndSaysSo;
begin
  WriteSource('contested.pas', 'unit contested;'#13#10);
  AssertTrue('the file opens',
    FController.OpenFile(SourcePath('contested.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit contested;'#13#10'edited'#13#10));
  FController.Poll;
  WriteSource('contested.pas', 'someone else wrote this'#13#10);

  AssertFalse('Save must refuse', FController.Save);
  AssertEquals('the user is told exactly once', 1, FDialogs.Messages.Count);
  AssertTrue('the explanation names the disk: ' + FDialogs.Messages[0],
    Pos('changed on disk', FDialogs.Messages[0]) > 0);
  AssertEquals('and the other write survives untouched',
    'someone else wrote this'#13#10,
    string(ReadTestFile(SourcePath('contested.pas'))));
  AssertTrue('the edit is still in hand', FController.Document.Modified);
end;

initialization
  RegisterTest(TControllerTests);

end.
