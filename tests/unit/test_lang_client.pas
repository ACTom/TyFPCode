unit test_lang_client;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_controller,
  tyfpcode.core.process, tyfpcode.lang.client, tyfpcode.lang.context,
  tyfpcode.lang.protocol;

type
  TLangClientTests = class(TTestCase)
  private
    FClient: TTyLanguageClient;
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FReceived: TStringList;
    FReceivedKinds: TStringList;
    FReceivedOutcomes: TStringList;
    function LastWritten: string;
    function SampleContext: TTyAnalysisContext;
    function OtherContext: TTyAnalysisContext;
    function SpecHasArgument(const ASpec: TProcessSpec;
      const AValue: string): Boolean;
    function WrittenCount: Integer;
    procedure HandleResponse(Sender: TObject; AKind: TTyLangRequestKind;
      const AResponse: TTyLangResponse);
    procedure Reply(ACorrelation: Int64; AOutcome: TTyLangOutcome);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure NoRequestIsIssuedWithoutACompleteContext;
    procedure TheFirstRequestReachesTheWorker;
    procedure ARequestCarriesAFreshCorrelationId;
    procedure AResponseIsRoutedToItsRequester;
    procedure AResponseCarriesTheKindThatAskedForIt;
    procedure AResponseForASupersededVersionIsDropped;
    procedure NamesOutliveTheLettersTypedSince;
    procedure AResponseWithAnUnknownIdIsDiscardedNotDispatched;
    procedure PartialLinesAreBufferedUntilComplete;
    procedure PollNeverBlocksWhenTheWorkerIsSilent;
    procedure AWorkerThatDiesIsRestartedOnTheNextRequest;
    procedure ARestartedWorkerIsResentEveryOpenMirror;
    procedure AQuestionSurvivesAContextSwitch;
    procedure AQuestionSurvivesEveryContextSwitch;
    procedure AQuestionSurvivesAWorkerThatDiesOnlyOnce;
    procedure AQuestionAboutAnOlderTextIsNotAskedAgain;
    procedure SwitchingContextRestartsTheWorkerWithNewArguments;
    procedure AWorkerStartedByAContextSwitchIsSentEveryOpenMirror;
    procedure TheWorkerRunsInAFolderOfItsOwn;
    procedure SameIdentitySetContextDoesNotRestartTheWorker;
    procedure TwoClientsWithDifferentContextsStartSeparateWorkers;
    procedure RenameRequestCarriesTheNewNameAndScope;
    procedure ClosingADocumentForgetsItsMirror;
    procedure ChangingADocumentAdvancesItsVersion;
    procedure AWorkerThatCannotStartNamesItsReasonInsteadOfRaising;
    procedure AWorkerThatStartsClearsAnEarlierStartFailure;
  end;

implementation

const
  FakeWorkerPath = 'C:\fake\tyfpcode-langworker.exe';

procedure TLangClientTests.SetUp;
begin
  inherited SetUp;
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
  FReceived := TStringList.Create;
  FReceivedOutcomes := TStringList.Create;
  FReceivedKinds := TStringList.Create;
  FClient := TTyLanguageClient.Create(FProcessesRef, FakeWorkerPath);
  FClient.OnResponse := @HandleResponse;
  FClient.SetContext(SampleContext);
end;

procedure TLangClientTests.TearDown;
begin
  FClient.Free;
  FClient := nil;
  FReceivedKinds.Free;
  FReceivedOutcomes.Free;
  FReceived.Free;
  FProcessesRef := nil;
  FProcesses := nil;
  inherited TearDown;
end;

function TLangClientTests.SampleContext: TTyAnalysisContext;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.ProjectPath := 'C:\fake\demo.lpi';
  Result.ProjectRoot := ExtractFileDir(ParamStr(0));
  Result.CompilerPath := 'C:\fake\fpc.exe';
  Result.CompilerVersion := '3.2.2';
  Result.TargetCpu := 'x86_64';
  Result.TargetOs := 'win64';
  Result.BuildMode := 'Debug';
  Result.UnitPaths := ExtractFileDir(ParamStr(0));
  Result.IncludePaths := ExtractFileDir(ParamStr(0));
  Result.Defines := '';
  Result.SourceDirectories := ExtractFileDir(ParamStr(0));
end;

function TLangClientTests.OtherContext: TTyAnalysisContext;
begin
  Result := SampleContext;
  Result.BuildMode := 'Release';
  Result.ToolchainFingerprint := 'fingerprint-release';
end;

function TLangClientTests.SpecHasArgument(const ASpec: TProcessSpec;
  const AValue: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(ASpec.Arguments) do
    if Pos(AValue, ASpec.Arguments[Index]) > 0 then
      Exit(True);
  Result := False;
end;

procedure TLangClientTests.HandleResponse(Sender: TObject;
  AKind: TTyLangRequestKind; const AResponse: TTyLangResponse);
begin
  FReceived.Add(IntToStr(AResponse.Correlation));
  FReceivedKinds.Add(RequestKindName(AKind));
  FReceivedOutcomes.Add(OutcomeName(AResponse.Outcome));
end;

function TLangClientTests.WrittenCount: Integer;
begin
  Result := 0;
  if Assigned(FProcesses.LastRunner) then
    Result := FProcesses.LastRunner.Written.Count;
end;

function TLangClientTests.LastWritten: string;
begin
  Result := '';
  if WrittenCount > 0 then
    Result := FProcesses.LastRunner.Written[WrittenCount - 1];
end;

procedure TLangClientTests.Reply(ACorrelation: Int64;
  AOutcome: TTyLangOutcome);
var
  Response: TTyLangResponse;
begin
  FillChar(Response, SizeOf(Response), 0);
  Response.Items := nil;
  Response.Reason := '';
  Response.Correlation := ACorrelation;
  Response.Outcome := AOutcome;
  FProcesses.LastRunner.QueueChunk(UTF8String(Response.Encode + #10));
  FClient.Poll;
end;

procedure TLangClientTests.NoRequestIsIssuedWithoutACompleteContext;
var
  Context: TTyAnalysisContext;
begin
  Context := SampleContext;
  Context.CompilerPath := '';
  FClient.SetContext(Context);
  AssertEquals('an incomplete context issues nothing', 0,
    FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;'));
  AssertFalse('and starts no worker', FClient.IsRunning);
end;

procedure TLangClientTests.TheFirstRequestReachesTheWorker;
var
  Correlation: Int64;
begin
  Correlation := FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertTrue('the first request is issued', Correlation > 0);
  AssertEquals('and exactly one line reaches the worker', 1, WrittenCount);
  AssertTrue('and it is the open', Pos('"kind" : "open"', LastWritten) > 0);
end;

procedure TLangClientTests.ARequestCarriesAFreshCorrelationId;
var
  First, Second: Int64;
begin
  First := FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Second := FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1,
    '', '');
  AssertTrue('both requests are issued', (First > 0) and (Second > 0));
  AssertTrue('and their ids differ', First <> Second);
end;

procedure TLangClientTests.AResponseIsRoutedToItsRequester;
var
  Correlation: Int64;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Correlation := FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1,
    '', '');
  Reply(Correlation, loOk);
  AssertEquals('exactly one response is dispatched', 1, FReceived.Count);
  AssertEquals('and it is the one asked for', IntToStr(Correlation),
    FReceived[0]);
end;

procedure TLangClientTests.AResponseCarriesTheKindThatAskedForIt;
var
  Correlation: Int64;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Correlation := FClient.RequestAt(lrkOutline, 'C:\fake\unit1.pas', 1, 1,
    '', '');
  Reply(Correlation, loOk);
  AssertEquals('one response is dispatched', 1, FReceivedKinds.Count);
  AssertEquals('and it knows which request it answers', 'outline',
    FReceivedKinds[0]);
end;

procedure TLangClientTests.AResponseForASupersededVersionIsDropped;
var
  Correlation: Int64;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Correlation := FClient.RequestAt(lrkHover, 'C:\fake\unit1.pas', 1, 1,
    '', '');
  FClient.ChangeDocument('C:\fake\unit1.pas', 2, 'unit unit1; // edited');
  Reply(Correlation, loOk);
  AssertEquals('a result for the old version never reaches the caller', 0,
    FReceived.Count);
  AssertEquals('and it is counted as dropped', 1, FClient.DroppedStale);
end;

procedure TLangClientTests.NamesOutliveTheLettersTypedSince;
var
  Correlation: Int64;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Correlation := FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1,
    '', '');
  FClient.ChangeDocument('C:\fake\unit1.pas', 2, 'unit unit12;');
  Reply(Correlation, loOk);
  AssertEquals('whoever asked decides whether they still fit', 1,
    FReceived.Count);
end;

procedure TLangClientTests.AResponseWithAnUnknownIdIsDiscardedNotDispatched;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Reply(987654, loOk);
  AssertEquals('an unrecognised id is discarded', 0, FReceived.Count);
  AssertEquals('and is not counted as stale', 0, FClient.DroppedStale);
end;

procedure TLangClientTests.PartialLinesAreBufferedUntilComplete;
var
  Correlation: Int64;
  Encoded: string;
  Response: TTyLangResponse;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Correlation := FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1,
    '', '');
  FillChar(Response, SizeOf(Response), 0);
  Response.Items := nil;
  Response.Reason := '';
  Response.Correlation := Correlation;
  Response.Outcome := loOk;
  Encoded := Response.Encode;

  FProcesses.LastRunner.QueueChunk(
    UTF8String(Copy(Encoded, 1, Length(Encoded) div 2)));
  FClient.Poll;
  AssertEquals('half a line dispatches nothing', 0, FReceived.Count);

  FProcesses.LastRunner.QueueChunk(UTF8String(
    Copy(Encoded, Length(Encoded) div 2 + 1, Length(Encoded)) + #10));
  FClient.Poll;
  AssertEquals('the completed line dispatches once', 1, FReceived.Count);
end;

procedure TLangClientTests.PollNeverBlocksWhenTheWorkerIsSilent;
var
  Index: Integer;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  for Index := 1 to 50 do
    FClient.Poll;
  AssertEquals('a silent worker dispatches nothing', 0, FReceived.Count);
end;

procedure TLangClientTests.AWorkerThatDiesIsRestartedOnTheNextRequest;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertEquals('no restart yet', 0, FClient.Restarts);

  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;

  FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1, '', '');
  AssertEquals('the next request restarts the worker', 1, FClient.Restarts);
  AssertTrue('and the client is running again', FClient.IsRunning);
end;

procedure TLangClientTests.ARestartedWorkerIsResentEveryOpenMirror;
var
  Index: Integer;
  Opens: Integer;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  FClient.OpenDocument('C:\fake\unit2.pas', 1, 'unit unit2;');
  AssertEquals('two mirrors are held', 2, FClient.MirrorCount);

  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;
  FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1, '', '');

  Opens := 0;
  for Index := 0 to FProcesses.LastRunner.Written.Count - 1 do
    if Pos('"kind" : "open"', FProcesses.LastRunner.Written[Index]) > 0 then
      Inc(Opens);
  AssertEquals('a restarted worker is told about every open document', 2,
    Opens);
end;

procedure TLangClientTests.AQuestionSurvivesAContextSwitch;
var
  Correlation: Int64;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Correlation := FClient.RequestAt(lrkDefinition, 'C:\fake\unit1.pas', 1, 6,
    '', '');
  FClient.SetContext(OtherContext);
  FClient.Poll;
  AssertEquals('the new worker is started for it', 2,
    FProcesses.CreatedCount);
  AssertEquals('it hears of the text and the question', 2, WrittenCount);
  AssertTrue('the text first', Pos('"kind" : "open"',
    FProcesses.LastRunner.Written[0]) > 0);
  AssertTrue('then the question', Pos('"kind" : "definition"',
    LastWritten) > 0);
  Reply(Correlation, loOk);
  AssertEquals('and its answer arrives', 1, FReceived.Count);
  AssertEquals('definition', FReceivedKinds[0]);
end;

procedure TLangClientTests.AQuestionSurvivesEveryContextSwitch;
var
  Correlation: Int64;
  Round_: Integer;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Correlation := FClient.RequestAt(lrkDefinition, 'C:\fake\unit1.pas', 1, 6,
    '', '');
  for Round_ := 1 to 3 do
  begin
    FClient.SetContext(OtherContext);
    FClient.Poll;
    FClient.SetContext(SampleContext);
    FClient.Poll;
  end;
  AssertEquals('each switch starts a worker', 7, FProcesses.CreatedCount);
  AssertTrue('and the last one is asked too', Pos('"kind" : "definition"',
    LastWritten) > 0);
  Reply(Correlation, loOk);
  AssertEquals(1, FReceived.Count);
end;

procedure TLangClientTests.AQuestionSurvivesAWorkerThatDiesOnlyOnce;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  FClient.RequestAt(lrkDefinition, 'C:\fake\unit1.pas', 1, 6, '', '');
  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;
  FClient.Poll;
  AssertEquals('it is asked again', 2, FProcesses.CreatedCount);
  AssertTrue(Pos('"kind" : "definition"', LastWritten) > 0);
  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;
  FClient.Poll;
  FClient.Poll;
  AssertEquals('but not a third time', 2, FProcesses.CreatedCount);
  AssertFalse('and nobody waits for it any more', FClient.AwaitsAnswer);
end;

procedure TLangClientTests.AQuestionAboutAnOlderTextIsNotAskedAgain;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  FClient.RequestAt(lrkDefinition, 'C:\fake\unit1.pas', 1, 6, '', '');
  FClient.ChangeDocument('C:\fake\unit1.pas', 2, 'unit unit1; // edited');
  FClient.SetContext(OtherContext);
  FClient.Poll;
  AssertFalse('nobody waits for it any more', FClient.AwaitsAnswer);
  AssertEquals('and no worker starts for it', 1, FProcesses.CreatedCount);
end;

procedure TLangClientTests.SwitchingContextRestartsTheWorkerWithNewArguments;
var
  DebugSpec: TProcessSpec;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertEquals('one worker is running', 1, FProcesses.CreatedCount);
  DebugSpec := FProcesses.LastRunner.Spec;
  AssertTrue('the first worker analyses the Debug mode',
    SpecHasArgument(DebugSpec, '--build-mode=Debug'));

  FClient.SetContext(OtherContext);
  FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1, '', '');
  AssertEquals('the switch starts a second worker', 2,
    FProcesses.CreatedCount);
  AssertTrue('the second worker analyses the Release mode',
    SpecHasArgument(FProcesses.LastRunner.Spec, '--build-mode=Release'));
end;

procedure TLangClientTests.AWorkerStartedByAContextSwitchIsSentEveryOpenMirror;
var
  Index: Integer;
  Opens: Integer;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  FClient.OpenDocument('C:\fake\unit2.pas', 1, 'unit unit2;');
  FClient.SetContext(OtherContext);
  FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1, '', '');
  AssertEquals('the switch starts a second worker', 2,
    FProcesses.CreatedCount);
  Opens := 0;
  for Index := 0 to FProcesses.LastRunner.Written.Count - 1 do
    if Pos('"kind" : "open"', FProcesses.LastRunner.Written[Index]) > 0 then
      Inc(Opens);
  AssertEquals('the new worker is told about every open document', 2, Opens);
end;

procedure TLangClientTests.TheWorkerRunsInAFolderOfItsOwn;
var
  Folder: string;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  Folder := FProcesses.LastRunner.Spec.WorkingDirectory;
  AssertFalse('the worker does not run in the folder it analyses, which ' +
    'Windows would then refuse to delete: ' + Folder,
    SameFileName(ExcludeTrailingPathDelimiter(Folder),
    ExcludeTrailingPathDelimiter(SampleContext.ProjectRoot)));
  AssertEquals('it runs in a scratch folder of its own',
    LanguageWorkerScratchDirectory, Folder);
  AssertTrue('which exists, so the compiler probes it starts can write ' +
    'there', DirectoryExists(Folder));
end;

procedure TLangClientTests.SameIdentitySetContextDoesNotRestartTheWorker;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertEquals('one worker is running', 1, FProcesses.CreatedCount);

  FClient.SetContext(SampleContext);
  FClient.RequestAt(lrkCompletion, 'C:\fake\unit1.pas', 1, 1, '', '');
  AssertEquals('an unchanged context keeps its worker', 1,
    FProcesses.CreatedCount);
end;

procedure TLangClientTests.TwoClientsWithDifferentContextsStartSeparateWorkers;
var
  FirstSpec: TProcessSpec;
  SecondClient: TTyLanguageClient;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  FirstSpec := FProcesses.LastRunner.Spec;

  SecondClient := TTyLanguageClient.Create(FProcessesRef, FakeWorkerPath);
  try
    SecondClient.SetContext(OtherContext);
    SecondClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
    AssertEquals('two contexts run two workers', 2, FProcesses.CreatedCount);
    AssertTrue('the first worker keeps the Debug mode',
      SpecHasArgument(FirstSpec, '--build-mode=Debug'));
    AssertTrue('the second worker carries the Release mode',
      SpecHasArgument(FProcesses.LastRunner.Spec, '--build-mode=Release'));
  finally
    SecondClient.Free;
  end;
end;

procedure TLangClientTests.RenameRequestCarriesTheNewNameAndScope;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  FClient.RequestRename('C:\fake\unit1.pas', 3, 7, 'Renamed', 'C:\fake');
  AssertTrue('the rename kind reaches the worker',
    Pos('"kind" : "rename"', LastWritten) > 0);
  AssertTrue('the new name reaches the worker',
    Pos('Renamed', LastWritten) > 0);
end;

procedure TLangClientTests.ClosingADocumentForgetsItsMirror;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertEquals('one mirror is held', 1, FClient.MirrorCount);
  FClient.CloseDocument('C:\fake\unit1.pas');
  AssertEquals('and it is forgotten', 0, FClient.MirrorCount);
  AssertTrue('the close reached the worker',
    Pos('"kind" : "close"', LastWritten) > 0);
end;

procedure TLangClientTests.ChangingADocumentAdvancesItsVersion;
begin
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertEquals('the opened version is recorded', 1,
    FClient.CurrentVersion('C:\fake\unit1.pas'));
  FClient.ChangeDocument('C:\fake\unit1.pas', 7, 'unit unit1; // later');
  AssertEquals('a change advances it', 7,
    FClient.CurrentVersion('C:\fake\unit1.pas'));
  AssertTrue('and the change reached the worker',
    Pos('"kind" : "change"', LastWritten) > 0);
end;

procedure TLangClientTests.AWorkerThatCannotStartNamesItsReasonInsteadOfRaising;
begin
  FProcesses.FailEveryStart('Could not start process');
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertFalse('a client whose worker cannot start is not running',
    FClient.IsRunning);
  AssertTrue('a failed start names its own reason',
    Pos('Could not start process', FClient.StartFailureReason) > 0);
end;

procedure TLangClientTests.AWorkerThatStartsClearsAnEarlierStartFailure;
begin
  FProcesses.FailEveryStart('Could not start process');
  FClient.OpenDocument('C:\fake\unit1.pas', 1, 'unit unit1;');
  AssertTrue('the first start failed',
    FClient.StartFailureReason <> '');
  FProcesses.FailEveryStart('');
  FClient.OpenDocument('C:\fake\unit1.pas', 2, 'unit unit1; // later');
  AssertTrue('a later start that succeeds is running', FClient.IsRunning);
  AssertEquals('and forgets the earlier reason', '',
    FClient.StartFailureReason);
end;

initialization
  RegisterTest(TLangClientTests);

end.
