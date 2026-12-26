unit test_debugclient;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.debug.protocol, tyfpcode.debug.payload, tyfpcode.debug.client,
  test_debugadapter;

type
  TDebugClientTests = class(TTestCase)
  private
    FClient: TTyDebugClient;
    FFactory: TFakeDebugFactory;
    FFactoryRef: ITyProcessFactory;
    function Runner: TFakeDebugRunner;
    function WrittenRequest(AIndex: Integer): TTyDebugRequest;
    function LastRequest: TTyDebugRequest;
    procedure Answer(const ARequest: TTyDebugRequest; AOutcome: TTyDebugOutcome;
      const APayload: string; AEpoch: Int64 = 0; const AReason: string = '');
    procedure Event(AEvent: TTyDebugEvent; const APayload: string;
      AEpoch: Int64);
    procedure LaunchAndRun;
    procedure StopAt(ALine: Integer; AEpoch: Int64);
    function SampleLaunch: TTyDebugLaunch;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ALaunchStartsTheAdapterAndSendsTheBreakpointsFirst;
    procedure AStopEventStopsAndItsAnswersFillTheViews;
    procedure AnAnswerFromAnEarlierStopIsDropped;
    procedure ResumingRunsOnceTheAdapterAgrees;
    procedure TheProgramsExitEndsTheSession;
    procedure AnAdapterThatDiesFailsTheSessionAndSaysSo;
    procedure AnAnswerIsKeptUntilItIsTaken;
    procedure AnAnswerForAnEarlierStopIsGone;
    procedure APeekTellsWhetherThereIsMore;
    procedure AChangedValueIsCountedWithItsRefusal;
    procedure ExceptionsAndTheCursorGoBeforeTheLaunch;
    procedure BreakpointStatesComeFromTheAnswer;
    procedure TerminatingEndsTheSessionWithoutAFailure;
    procedure BreakpointStatesFollowTheProgramsStart;
    procedure RequestsNameTheThreadThatIsLookedAt;
    procedure EachThreadKeepsItsOwnStack;
    procedure ThreadsAreAskedOnceForAStop;
    procedure ANewStopLooksAtItsOwnThread;
    procedure AMoveIsCountedWithItsRefusal;
  end;

implementation

const
  AdapterPath = 'C:\fake\tyfpcode-debugadapter.exe';

procedure TDebugClientTests.SetUp;
begin
  inherited SetUp;
  FFactory := TFakeDebugFactory.Create;
  FFactoryRef := FFactory;
  FClient := TTyDebugClient.Create(FFactoryRef, AdapterPath);
end;

procedure TDebugClientTests.TearDown;
begin
  FClient.Free;
  FClient := nil;
  FFactoryRef := nil;
  FFactory := nil;
  inherited TearDown;
end;

function TDebugClientTests.Runner: TFakeDebugRunner;
begin
  Result := FFactory.Runner;
end;

function TDebugClientTests.WrittenRequest(AIndex: Integer): TTyDebugRequest;
var
  Reason: string;
begin
  AssertTrue('request ' + IntToStr(AIndex) + ' was written',
    AIndex < Runner.Written.Count);
  AssertTrue('and decodes', TTyDebugProtocol.DecodeRequest(
    Runner.Written[AIndex], Result, Reason));
end;

function TDebugClientTests.LastRequest: TTyDebugRequest;
begin
  Result := WrittenRequest(Runner.Written.Count - 1);
end;

procedure TDebugClientTests.Answer(const ARequest: TTyDebugRequest;
  AOutcome: TTyDebugOutcome; const APayload: string; AEpoch: Int64;
  const AReason: string);
var
  Response: TTyDebugResponse;
begin
  Response := Default(TTyDebugResponse);
  Response.Outcome := AOutcome;
  Response.Correlation := ARequest.Correlation;
  Response.SessionId := ARequest.SessionId;
  Response.StopEpoch := AEpoch;
  Response.Payload := APayload;
  Response.Reason := AReason;
  Runner.Answer(UTF8String(TTyDebugProtocol.EncodeResponse(Response) + #10));
  FClient.Poll;
end;

procedure TDebugClientTests.Event(AEvent: TTyDebugEvent;
  const APayload: string; AEpoch: Int64);
var
  Response: TTyDebugResponse;
begin
  Response := Default(TTyDebugResponse);
  Response.Outcome := dbgOk;
  Response.Event := AEvent;
  Response.StopEpoch := AEpoch;
  Response.Payload := APayload;
  Runner.Answer(UTF8String(TTyDebugProtocol.EncodeResponse(Response) + #10));
  FClient.Poll;
end;

function TDebugClientTests.SampleLaunch: TTyDebugLaunch;
begin
  Result := Default(TTyDebugLaunch);
  Result.ExecutablePath := 'D:\work\app.exe';
  Result.WorkingDirectory := 'D:\work';
  Result.OutputPath := 'D:\work\output.txt';
end;

procedure TDebugClientTests.LaunchAndRun;
begin
  AssertTrue('the launch is sent', FClient.Launch(SampleLaunch));
  Answer(LastRequest, dbgOk, '');
  AssertTrue('the program runs', FClient.State = dcsRunning);
end;

procedure TDebugClientTests.StopAt(ALine: Integer; AEpoch: Int64);
var
  Stop: TTyDebugStop;
begin
  Stop := Default(TTyDebugStop);
  Stop.ThreadId := 7;
  Stop.Reason := dsrBreakpoint;
  Stop.FileName := 'D:\work\app.lpr';
  Stop.Line := ALine;
  Event(dbeStopped, EncodeDebugStop(Stop), AEpoch);
end;

procedure TDebugClientTests.ALaunchStartsTheAdapterAndSendsTheBreakpointsFirst;
var
  Breakpoints: TTyDebugBreakpointSet;
  Launch: TTyDebugLaunch;
  Reason: string;
  Request: TTyDebugRequest;
begin
  FClient.SetBreakpoints('D:\work\app.lpr', [3, 5]);
  AssertTrue('nothing starts before a launch', FFactory.Runner = nil);
  AssertTrue('the launch is sent', FClient.Launch(SampleLaunch));
  AssertEquals('the adapter it starts', AdapterPath, Runner.Spec.Executable);
  AssertTrue('and keeps its input open', Runner.Spec.KeepInputOpen);
  Request := WrittenRequest(0);
  AssertTrue('the breakpoints go first', Request.Verb = dbgBreakpoints);
  AssertTrue('with their lines', DecodeDebugBreakpointSet(Request.Payload,
    Breakpoints, Reason) and (Length(Breakpoints.Lines) = 2) and
    (Breakpoints.Lines[1].Line = 5));
  Request := WrittenRequest(1);
  AssertTrue('then the launch', Request.Verb = dbgLaunch);
  AssertTrue('of the program', DecodeDebugLaunch(Request.Payload, Launch,
    Reason) and (Launch.ExecutablePath = 'D:\work\app.exe'));
  AssertTrue('the session is starting', FClient.State = dcsStarting);
end;

procedure TDebugClientTests.AStopEventStopsAndItsAnswersFillTheViews;
var
  Frames: TTyDebugFrames;
begin
  LaunchAndRun;
  StopAt(42, 1);
  AssertTrue('the session stops', FClient.State = dcsStopped);
  AssertEquals('where the program stopped', 42, FClient.Stop.Line);
  FClient.RequestStack;
  AssertTrue('the stack is asked for', LastRequest.Verb = dbgStack);
  SetLength(Frames, 1);
  Frames[0].FunctionName := 'Work';
  Frames[0].Line := 42;
  Answer(LastRequest, dbgOk, EncodeDebugFrames(Frames), 1);
  AssertEquals('the frames arrive', 1, Length(FClient.Frames));
  AssertEquals('as answered', 'Work', FClient.Frames[0].FunctionName);
end;

procedure TDebugClientTests.AnAnswerFromAnEarlierStopIsDropped;
var
  Frames: TTyDebugFrames;
  StackRequest: TTyDebugRequest;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.RequestStack;
  StackRequest := LastRequest;
  StopAt(43, 2);
  SetLength(Frames, 1);
  Frames[0].FunctionName := 'Stale';
  Answer(StackRequest, dbgOk, EncodeDebugFrames(Frames), 1);
  AssertEquals('an answer about the earlier stop shows nothing', 0,
    Length(FClient.Frames));
  AssertEquals('the session is at the later stop', 43, FClient.Stop.Line);
end;

procedure TDebugClientTests.ResumingRunsOnceTheAdapterAgrees;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.StepOver;
  AssertTrue('a step over is sent', LastRequest.Verb = dbgStepOver);
  AssertTrue('the session waits for the adapter', FClient.State = dcsStopped);
  Answer(LastRequest, dbgOk, '', 1);
  AssertTrue('and runs once it agrees', FClient.State = dcsRunning);
  StopAt(43, 2);
  FClient.Continue_;
  AssertTrue('a continue is sent', LastRequest.Verb = dbgContinue);
  Answer(LastRequest, dbgProtocolError, '', 2, 'the program is not stopped.');
  AssertTrue('a refused continue leaves it stopped', FClient.State =
    dcsStopped);
  AssertEquals('and keeps the reason', 'the program is not stopped.',
    FClient.Reason);
end;

procedure TDebugClientTests.TheProgramsExitEndsTheSession;
begin
  LaunchAndRun;
  Event(dbeExited, EncodeDebugExitCode(3), 0);
  AssertTrue('the session ends', FClient.State = dcsExited);
  AssertEquals('with the program''s exit code', 3, FClient.ExitCode);
  AssertFalse('and is no longer active', FClient.Active);
end;

procedure TDebugClientTests.AnAdapterThatDiesFailsTheSessionAndSaysSo;
begin
  LaunchAndRun;
  Runner.Crash;
  FClient.Poll;
  AssertTrue('the session fails', FClient.State = dcsFailed);
  AssertTrue('and says the adapter stopped: ' + FClient.Reason,
    Pos('debug adapter stopped unexpectedly', FClient.Reason) > 0);
  AssertFalse('it is no longer active', FClient.Active);
end;

procedure TDebugClientTests.AnAnswerIsKeptUntilItIsTaken;
var
  First, Second: Int64;
  Lines: TTyDebugLines;
  Reason: string;
begin
  AssertEquals('nobody is there to ask', 0, FClient.AskValues(dbgVariables,
    '', 0));
  LaunchAndRun;
  AssertEquals('nor while it runs', 0, FClient.AskValues(dbgVariables, '',
    0));
  StopAt(42, 1);
  First := FClient.AskValues(dbgVariables, '', 2);
  AssertTrue(LastRequest.Verb = dbgVariables);
  AssertEquals('in the frame asked for', 2, LastRequest.FrameId);
  AssertTrue(FClient.TakeValues(First, Lines, Reason) = tasWaiting);
  Lines := Default(TTyDebugLines);
  SetLength(Lines.Lines, 1);
  Lines.Lines[0].Name := 'Total';
  Answer(LastRequest, dbgOk, EncodeDebugLines(Lines), 1);
  Second := FClient.AskValues(dbgEvaluate, 'NoSuchName', 0);
  Lines := Default(TTyDebugLines);
  SetLength(Lines.Unknown, 1);
  Lines.Unknown[0].Name := 'TShape';
  Answer(LastRequest, dbgProtocolError, EncodeDebugLines(Lines), 1,
    'Identifier not found');
  AssertTrue(FClient.TakeValues(First, Lines, Reason) = tasHere);
  AssertEquals('Total', Lines.Lines[0].Name);
  AssertTrue('once', FClient.TakeValues(First, Lines, Reason) = tasGone);
  AssertTrue(FClient.TakeValues(Second, Lines, Reason) = tasRefused);
  AssertEquals('Identifier not found', Reason);
  AssertEquals('with what it did not know', 'TShape',
    Lines.Unknown[0].Name);
end;

procedure TDebugClientTests.AnAnswerForAnEarlierStopIsGone;
var
  Asked: TTyDebugRequest;
  Lines: TTyDebugLines;
  Number: Int64;
  Reason: string;
begin
  LaunchAndRun;
  StopAt(42, 1);
  Number := FClient.AskValues(dbgVariables, '', 0);
  Asked := LastRequest;
  StopAt(43, 2);
  Lines := Default(TTyDebugLines);
  Answer(Asked, dbgOk, EncodeDebugLines(Lines), 1);
  AssertTrue(FClient.TakeValues(Number, Lines, Reason) = tasGone);
end;

procedure TDebugClientTests.APeekTellsWhetherThereIsMore;
var
  Lines: TTyDebugLines;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.Peek('Count', 0);
  AssertEquals('nothing is known yet', '', FClient.PeekedExpression);
  Lines := Default(TTyDebugLines);
  SetLength(Lines.Lines, 1);
  Lines.Lines[0].Value := '{TShape}';
  Lines.Lines[0].Number := 3;
  Answer(LastRequest, dbgOk, EncodeDebugLines(Lines), 1);
  AssertEquals('Count', FClient.PeekedExpression);
  AssertEquals('{TShape}', FClient.Peeked.Value);
  AssertEquals(3, FClient.Peeked.Number);
  FClient.Peek('NoSuchName', 0);
  Answer(LastRequest, dbgProtocolError, '', 1, 'Identifier not found');
  AssertEquals('NoSuchName', FClient.PeekedExpression);
  AssertEquals('an unknown name has no value', '', FClient.Peeked.Value);
end;

procedure TDebugClientTests.AChangedValueIsCountedWithItsRefusal;
var
  Assignment: TTyDebugAssignment;
  Before: Integer;
  Reason: string;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.SetValue('Total', '7', 1);
  AssertTrue(LastRequest.Verb = dbgSetValue);
  AssertEquals(1, LastRequest.FrameId);
  AssertTrue(DecodeDebugAssignment(LastRequest.Payload, Assignment, Reason));
  AssertEquals('Total', Assignment.Expression);
  AssertEquals('7', Assignment.Value);
  Before := FClient.Changes;
  Answer(LastRequest, dbgOk, '', 1);
  AssertEquals(1, FClient.SetCount);
  AssertEquals('', FClient.SetError);
  AssertTrue('the view hears of it', FClient.Changes > Before);
  FClient.SetValue('Total', 'x', 0);
  Answer(LastRequest, dbgProtocolError, '', 1, 'x is no number');
  AssertEquals(2, FClient.SetCount);
  AssertEquals('x is no number', FClient.SetError);
  AssertTrue('the session goes on', FClient.State = dcsStopped);
end;

procedure TDebugClientTests.ExceptionsAndTheCursorGoBeforeTheLaunch;
var
  Asked, Got: TTyDebugExceptions;
  Place: TTyDebugBreakpointSet;
  Reason: string;
begin
  Asked := Default(TTyDebugExceptions);
  Asked.Stop := True;
  Asked.Ignored := ['EAbort'];
  FClient.SetExceptions(Asked);
  FClient.RunTo('D:\workpp.lpr', 12);
  LaunchAndRun;
  AssertTrue(WrittenRequest(0).Verb = dbgExceptions);
  AssertTrue(DecodeDebugExceptions(WrittenRequest(0).Payload, Got, Reason));
  AssertEquals('EAbort', Got.Ignored[0]);
  AssertTrue(WrittenRequest(1).Verb = dbgRunTo);
  AssertTrue(DecodeDebugBreakpointSet(WrittenRequest(1).Payload, Place,
    Reason));
  AssertEquals(12, Place.Lines[0].Line);
  AssertTrue('the launch is last', WrittenRequest(2).Verb = dbgLaunch);
  AssertEquals(3, Runner.Written.Count);
  FClient.RunTo('D:\workpp.lpr', 13);
  AssertEquals('a running program cannot be sent on', 3,
    Runner.Written.Count);
  StopAt(42, 1);
  FClient.RunTo('D:\workpp.lpr', 13);
  AssertTrue(LastRequest.Verb = dbgRunTo);
  Answer(LastRequest, dbgOk, '', 1);
  AssertTrue('then it runs', FClient.State = dcsRunning);
end;

procedure TDebugClientTests.BreakpointStatesComeFromTheAnswer;
var
  States: TTyDebugBreakpointSet;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.SetBreakpoints('D:\work\app.lpr', [10, 11]);
  AssertTrue('the breakpoints are sent', LastRequest.Verb = dbgBreakpoints);
  States := Default(TTyDebugBreakpointSet);
  States.FileName := 'D:\work\app.lpr';
  SetLength(States.Lines, 2);
  States.Lines[0].Line := 10;
  States.Lines[0].State := dbsVerified;
  States.Lines[0].Hits := 6;
  States.Lines[1].Line := 11;
  States.Lines[1].State := dbsFailed;
  Answer(LastRequest, dbgOk, EncodeDebugBreakpointSet(States), 1);
  AssertTrue('a verified line', FClient.BreakpointState('D:\WORK\app.lpr',
    10) = dbsVerified);
  AssertTrue('a line with no code', FClient.BreakpointState('D:\work\app.lpr',
    11) = dbsFailed);
  AssertTrue('a line never set', FClient.BreakpointState('D:\work\app.lpr',
    12) = dbsUnknown);
end;

procedure TDebugClientTests.TerminatingEndsTheSessionWithoutAFailure;
begin
  LaunchAndRun;
  FClient.Terminate;
  AssertTrue('a terminate is sent', LastRequest.Verb = dbgTerminate);
  Answer(LastRequest, dbgOk, '');
  Runner.Crash;
  FClient.Poll;
  AssertTrue('the session ends', FClient.State = dcsExited);
  AssertEquals('without a failure', '', FClient.Reason);
end;

procedure TDebugClientTests.BreakpointStatesFollowTheProgramsStart;
var
  States: TTyDebugBreakpointSet;
begin
  FClient.SetBreakpoints('D:\work\app.lpr', [10]);
  LaunchAndRun;
  AssertTrue('before the program exists a line waits', FClient.BreakpointState(
    'D:\work\app.lpr', 10) = dbsPending);
  States := Default(TTyDebugBreakpointSet);
  States.FileName := 'D:\work\app.lpr';
  SetLength(States.Lines, 1);
  States.Lines[0].Line := 10;
  States.Lines[0].State := dbsVerified;
  Event(dbeBreakpoints, EncodeDebugBreakpointSet(States), 0);
  AssertTrue('once it starts the adapter says where it holds',
    FClient.BreakpointState('D:\work\app.lpr', 10) = dbsVerified);
  AssertTrue('and the program still runs', FClient.State = dcsRunning);
end;

procedure TDebugClientTests.RequestsNameTheThreadThatIsLookedAt;
begin
  LaunchAndRun;
  StopAt(42, 1);
  AssertEquals('the stopped one', Int64(7), FClient.Thread);
  FClient.StepOver;
  AssertEquals('needs no number', Int64(0), LastRequest.ThreadId);
  FClient.Thread := 9;
  FClient.StepOver;
  AssertEquals(Int64(9), LastRequest.ThreadId);
  FClient.AskValues(dbgVariables, '', 2);
  AssertEquals(Int64(9), LastRequest.ThreadId);
  FClient.Thread := 7;
  FClient.StepOver;
  AssertEquals('back at the stopped one', Int64(0), LastRequest.ThreadId);
end;

function OneFrame(const AName: string): string;
var
  Frames: TTyDebugFrames;
begin
  SetLength(Frames, 1);
  Frames[0].FunctionName := AName;
  Result := EncodeDebugFrames(Frames);
end;

procedure TDebugClientTests.EachThreadKeepsItsOwnStack;
var
  Count: Integer;
  Frames: TTyDebugFrames;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.RequestStack;
  Count := Runner.Written.Count;
  FClient.AskStack(7);
  AssertEquals('it is on its way already', Count, Runner.Written.Count);
  Answer(LastRequest, dbgOk, OneFrame('Main'), 1);
  FClient.AskStack(9);
  AssertEquals(Int64(9), LastRequest.ThreadId);
  AssertFalse('not here yet', FClient.FramesOf(9, Frames));
  Answer(LastRequest, dbgOk, OneFrame('Other'), 1);
  AssertTrue(FClient.FramesOf(9, Frames));
  AssertEquals('Other', Frames[0].FunctionName);
  AssertEquals('the one that is looked at', 'Main',
    FClient.Frames[0].FunctionName);
  FClient.Thread := 9;
  AssertEquals('Other', FClient.Frames[0].FunctionName);
  FClient.AskStack(11);
  Answer(LastRequest, dbgProtocolError, '', 1, 'this thread has ended.');
  AssertTrue('a refusal is an answer', FClient.FramesOf(11, Frames) and
    (Length(Frames) = 0));
end;

procedure TDebugClientTests.ThreadsAreAskedOnceForAStop;
var
  Count: Integer;
  Threads: TTyDebugThreads;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.AskThreads;
  AssertTrue(LastRequest.Verb = dbgThreads);
  Count := Runner.Written.Count;
  FClient.AskThreads;
  AssertEquals('not twice', Count, Runner.Written.Count);
  SetLength(Threads, 2);
  Threads[1].Name := 'Loader';
  Answer(LastRequest, dbgOk, EncodeDebugThreads(Threads), 1);
  AssertEquals('Loader', FClient.Threads[1].Name);
  FClient.AskThreads;
  AssertEquals('nor when they are here', Count, Runner.Written.Count);
  StopAt(43, 2);
  AssertEquals('they stay until the new ones come', 2,
    Length(FClient.Threads));
  FClient.AskThreads;
  AssertEquals('the next stop asks again', Count + 1, Runner.Written.Count);
end;

procedure TDebugClientTests.ANewStopLooksAtItsOwnThread;
var
  Frames: TTyDebugFrames;
begin
  LaunchAndRun;
  StopAt(42, 1);
  FClient.AskStack(9);
  Answer(LastRequest, dbgOk, OneFrame('Other'), 1);
  FClient.Thread := 9;
  StopAt(43, 2);
  AssertEquals(Int64(7), FClient.Thread);
  AssertFalse('old stacks are gone', FClient.FramesOf(9, Frames));
end;

procedure TDebugClientTests.AMoveIsCountedWithItsRefusal;
var
  Move_: TTyDebugMove;
  Reason: string;
begin
  LaunchAndRun;
  StopAt(42, 1);
  Move_ := Default(TTyDebugMove);
  Move_.FileName := 'D:\work\app.lpr';
  Move_.Line := 45;
  Move_.CrossesTry := True;
  FClient.MoveTo(Move_);
  AssertTrue(LastRequest.Verb = dbgMoveTo);
  AssertTrue(DecodeDebugMove(LastRequest.Payload, Move_, Reason));
  AssertEquals(45, Move_.Line);
  AssertTrue(Move_.CrossesTry);
  Answer(LastRequest, dbgProtocolError, '', 1, 'line 45 has no code.');
  AssertEquals(1, FClient.MoveCount);
  AssertEquals('line 45 has no code.', FClient.MoveError);
  AssertTrue('what was asked before is asked again',
    LastRequest.Verb = dbgStack);
  FClient.MoveTo(Move_);
  Answer(LastRequest, dbgOk, '', 1);
  AssertEquals(2, FClient.MoveCount);
  AssertEquals('', FClient.MoveError);
end;

initialization
  RegisterTest(TDebugClientTests);

end.
