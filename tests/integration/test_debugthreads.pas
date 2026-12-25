unit test_debugthreads;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.debug.protocol, tyfpcode.debug.payload, test_debugworker,
  test_debugprograms, test_support;

type
  TDebugThreadCase = class(TTestCase)
  private
    FHarness: TTyDebugHarness;
    FRoot: string;
    FStop: TTyDebugStop;
  protected
    function Asked(const AExpression: string; AFrame: Integer = 0): string;
    function FramesOf(AThread: Int64): TTyDebugFrames;
    function FrameWithSource(const AFrames: TTyDebugFrames): Integer;
    function LineOf(const ASnippet: string): Integer;
    function Local(const AName: string; AFrame: Integer): string;
    function Named(const AName: string): TTyDebugThread;
    function Output: string;
    function RefusalOf(AVerb: TTyDebugVerb; const APayload: string): string;
    function Threads: TTyDebugThreads;
    procedure Go(AVerb: TTyDebugVerb);
    procedure RunToTheEnd;
    procedure StopAt(const ASnippets: array of string);
    procedure SetUp; override;
    procedure TearDown; override;
  end;

  TDebugThreadTests = class(TDebugThreadCase)
  published
    procedure EveryThreadIsTold;
    procedure AWaitingThreadIsFoundAtItsLine;
    procedure ThreadsOfWindowsAreNotOnesOwn;
    procedure LocalsOfAnotherThreadAreRead;
    procedure AnObjectOfAnotherThreadOpens;
    procedure FunctionsAreCalledInTheStoppedThread;
    procedure AStepGoesOnInTheThreadThatIsLookedAt;
    procedure AStopInAnotherThreadIsTheStoppedOne;
    procedure AThreadThatIsGoneIsRefused;
  end;

implementation

const
  ProgramName = 'threads.lpr';

procedure TDebugThreadCase.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('debugthreads');
  FHarness := TTyDebugHarness.Create;
end;

procedure TDebugThreadCase.TearDown;
var
  FailedPath: string;
begin
  FreeAndNil(FHarness);
  RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
    FailedPath);
  inherited TearDown;
end;

function TDebugThreadCase.LineOf(const ASnippet: string): Integer;
begin
  Result := DebuggeeLine(ProgramName, ASnippet);
end;

procedure TDebugThreadCase.StopAt(const ASnippets: array of string);
var
  Answer: TTyDebugResponse;
  Exceptions: TTyDebugExceptions;
  Index: Integer;
  Launch: TTyDebugLaunch;
  Places: TTyDebugBreakpointSet;
  Reason: string;
begin
  AssertTrue('the adapter starts', FHarness.Start(['--session=test'],
    Answer));
  Places := Default(TTyDebugBreakpointSet);
  Places.FileName := DebuggeeSource(ProgramName);
  SetLength(Places.Lines, Length(ASnippets));
  for Index := 0 to High(ASnippets) do
    Places.Lines[Index].Line := LineOf(ASnippets[Index]);
  FHarness.Ask(dbgBreakpoints, EncodeDebugBreakpointSet(Places), Answer);
  Exceptions := Default(TTyDebugExceptions);
  FHarness.Ask(dbgExceptions, EncodeDebugExceptions(Exceptions), Answer);
  Launch := Default(TTyDebugLaunch);
  Launch.ExecutablePath := DebuggeePath(ProgramName, DebuggeeFormat, True);
  Launch.WorkingDirectory := FRoot;
  Launch.OutputPath := IncludeTrailingPathDelimiter(FRoot) + 'out.txt';
  AssertTrue('the program starts: ' + Answer.Reason, FHarness.Ask(dbgLaunch,
    EncodeDebugLaunch(Launch), Answer) and (Answer.Outcome = dbgOk));
  repeat
    AssertTrue('it stops', FHarness.NextEvent(Answer));
  until Answer.Event = dbeStopped;
  AssertTrue(DecodeDebugStop(Answer.Payload, FStop, Reason));
end;

procedure TDebugThreadCase.Go(AVerb: TTyDebugVerb);
var
  Answer: TTyDebugResponse;
  Reason: string;
begin
  AssertTrue(FHarness.Ask(AVerb, '', Answer) and (Answer.Outcome = dbgOk));
  repeat
    AssertTrue('it stops again', FHarness.NextEvent(Answer));
  until Answer.Event in [dbeStopped, dbeExited];
  AssertTrue('it has not ended', Answer.Event = dbeStopped);
  AssertTrue(DecodeDebugStop(Answer.Payload, FStop, Reason));
end;

procedure TDebugThreadCase.RunToTheEnd;
var
  Answer: TTyDebugResponse;
  Places: TTyDebugBreakpointSet;
begin
  Places := Default(TTyDebugBreakpointSet);
  Places.FileName := DebuggeeSource(ProgramName);
  FHarness.Thread := 0;
  FHarness.Ask(dbgBreakpoints, EncodeDebugBreakpointSet(Places), Answer);
  AssertTrue(FHarness.Ask(dbgContinue, '', Answer));
  repeat
    AssertTrue('it ends', FHarness.NextEvent(Answer));
  until Answer.Event in [dbeStopped, dbeExited];
  AssertTrue('it ran to its end', Answer.Event = dbeExited);
end;

function TDebugThreadCase.Output: string;
begin
  Result := ReadTestFile(IncludeTrailingPathDelimiter(FRoot) + 'out.txt') +
    ReadTestFile(IncludeTrailingPathDelimiter(FRoot) + 'out.txt.err');
end;

function TDebugThreadCase.Threads: TTyDebugThreads;
var
  Answer: TTyDebugResponse;
  Reason: string;
begin
  AssertTrue('it is answered', FHarness.Ask(dbgThreads, '', Answer));
  AssertTrue(Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue(Reason, DecodeDebugThreads(Answer.Payload, Result, Reason));
end;

function TDebugThreadCase.Named(const AName: string): TTyDebugThread;
var
  Told: string;
begin
  Told := '';
  for Result in Threads do
  begin
    if (Result.Name = AName) or (Result.ClassName_ = AName) then
      Exit;
    Told := Told + Format(' %d %s %s %s:%d', [Result.Number, Result.Name,
      Result.ClassName_, Result.FunctionName, Result.Line]);
  end;
  Result := Default(TTyDebugThread);
  Fail('there is a thread ' + AName + ' among' + Told);
end;

function TDebugThreadCase.FramesOf(AThread: Int64): TTyDebugFrames;
var
  Answer: TTyDebugResponse;
  Reason: string;
begin
  FHarness.Thread := AThread;
  AssertTrue('it is answered', FHarness.Ask(dbgStack, '', Answer));
  AssertTrue(Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue(Reason, DecodeDebugFrames(Answer.Payload, Result, Reason));
end;

function TDebugThreadCase.FrameWithSource(
  const AFrames: TTyDebugFrames): Integer;
begin
  for Result := 0 to High(AFrames) do
    if AFrames[Result].FileName <> '' then
      Exit;
  Result := -1;
  Fail('a frame has a source');
end;

function TDebugThreadCase.Local(const AName: string;
  AFrame: Integer): string;
var
  Answer: TTyDebugResponse;
  Line: TTyDebugVariable;
  Lines: TTyDebugLines;
  Reason: string;
begin
  AssertTrue(FHarness.Ask(dbgVariables, '', Answer, AFrame));
  AssertTrue(Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue(DecodeDebugLines(Answer.Payload, Lines, Reason));
  Result := 'no ' + AName;
  for Line in Lines.Lines do
    if SameText(Line.Name, AName) then
      Exit(Line.Value);
end;

function TDebugThreadCase.Asked(const AExpression: string;
  AFrame: Integer): string;
var
  Answer: TTyDebugResponse;
  Lines: TTyDebugLines;
  Question: TTyDebugQuestion;
  Reason: string;
begin
  Question := Default(TTyDebugQuestion);
  Question.Expression := AExpression;
  Question.Reads := True;
  AssertTrue(FHarness.Ask(dbgEvaluate, EncodeDebugQuestion(Question),
    Answer, AFrame));
  if Answer.Outcome <> dbgOk then
    Exit('refused: ' + Answer.Reason);
  AssertTrue(DecodeDebugLines(Answer.Payload, Lines, Reason));
  Result := Lines.Lines[0].Value;
end;

function TDebugThreadCase.RefusalOf(AVerb: TTyDebugVerb;
  const APayload: string): string;
var
  Answer: TTyDebugResponse;
begin
  AssertTrue(FHarness.Ask(AVerb, APayload, Answer));
  AssertTrue('it is refused', Answer.Outcome <> dbgOk);
  Result := Answer.Reason;
end;

procedure TDebugThreadTests.EveryThreadIsTold;
var
  Thread: TTyDebugThread;
begin
  StopAt(['before the brief one']);
  Thread := Named('Waiter');
  AssertEquals('its class is known too', 'TWaiter', Thread.ClassName_);
  AssertTrue('it runs code of the program', Thread.IsOwn);
  AssertFalse('it is not where the program stopped', Thread.IsStopped);
  Thread := Named('TCounter');
  AssertEquals('it has given itself no name', '', Thread.Name);
  for Thread in Threads do
    if Thread.IsMain then
      Break;
  AssertTrue('the first thread stopped', Thread.IsMain and
    Thread.IsStopped);
  AssertEquals(FStop.ThreadId, Thread.Number);
  AssertEquals('Look', Thread.FunctionName);
  AssertEquals(LineOf('before the brief one'), Thread.Line);
end;

procedure TDebugThreadTests.AWaitingThreadIsFoundAtItsLine;
var
  Frames: TTyDebugFrames;
  Thread: TTyDebugThread;
begin
  StopAt(['before the brief one']);
  Thread := Named('Waiter');
  AssertEquals('Execute', Thread.FunctionName);
  AssertEquals(LineOf('FEnd.WaitFor(INFINITE)'), Thread.Line);
  AssertEquals(ProgramName, ExtractFileName(Thread.FileName));
  Frames := FramesOf(Thread.Number);
  AssertEquals('the same line in its stack', Thread.Line,
    Frames[FrameWithSource(Frames)].Line);
  AssertEquals('and in the stack of the stopped one',
    LineOf('before the brief one'), FramesOf(0)[0].Line);
end;

procedure TDebugThreadTests.ThreadsOfWindowsAreNotOnesOwn;
var
  Known, Own: Integer;
  Thread: TTyDebugThread;
begin
  StopAt(['before the brief one']);
  Known := 0;
  Own := 0;
  for Thread in Threads do
  begin
    Inc(Known);
    if Thread.IsOwn then
      Inc(Own)
    else
      AssertEquals('it has no place in the source', 0, Thread.Line);
  end;
  AssertEquals('the first one, the waiter and the counter', 3, Own);
  AssertTrue('Windows has some of its own', Known > Own);
end;

procedure TDebugThreadTests.LocalsOfAnotherThreadAreRead;
var
  Frame: Integer;
begin
  StopAt(['before the brief one']);
  Frame := FrameWithSource(FramesOf(Named('Waiter').Number));
  AssertEquals('41', Local('Turns', Frame));
  AssertEquals('''waits for the end''', Asked('FReason', Frame));
  FHarness.Thread := 0;
  AssertEquals('the stopped one has its own', '5', Local('Local', 0));
  AssertEquals('no Turns', Local('Turns', 0));
end;

procedure TDebugThreadTests.AnObjectOfAnotherThreadOpens;
var
  Answer: TTyDebugResponse;
  Frame: Integer;
  Line: TTyDebugVariable;
  Lines: TTyDebugLines;
  Opening: TTyDebugOpening;
  Reason, Seen: string;
begin
  StopAt(['before the brief one']);
  Frame := FrameWithSource(FramesOf(Named('Waiter').Number));
  AssertTrue(FHarness.Ask(dbgVariables, '', Answer, Frame));
  AssertTrue(DecodeDebugLines(Answer.Payload, Lines, Reason));
  Opening := Default(TTyDebugOpening);
  for Line in Lines.Lines do
    if Line.Name = 'Person' then
      Opening.Number := Line.Number;
  AssertTrue('it can be opened', Opening.Number > 0);
  FHarness.Thread := 0;
  AssertTrue(FHarness.Ask(dbgOpen, EncodeDebugOpening(Opening), Answer));
  AssertTrue(Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue(DecodeDebugLines(Answer.Payload, Lines, Reason));
  Seen := '';
  for Line in Lines.Lines do
    if Line.Name = 'FName' then
      Seen := Line.Value;
  AssertEquals('a number keeps its thread', '''Wanda''', Seen);
end;

procedure TDebugThreadTests.FunctionsAreCalledInTheStoppedThread;
var
  Frame: Integer;
begin
  StopAt(['before the brief one']);
  Frame := FrameWithSource(FramesOf(Named('Waiter').Number));
  AssertEquals('''WANDA''', Asked('Person.Loud', Frame));
  AssertEquals('the thread still waits', '41', Local('Turns', Frame));
  RunToTheEnd;
  AssertTrue('and the program ends well: ' + Output, Pos('end', Output) > 0);
end;

procedure TDebugThreadTests.AStepGoesOnInTheThreadThatIsLookedAt;
var
  Answer: TTyDebugResponse;
  Counter: TTyDebugThread;
  Places: TTyDebugBreakpointSet;
begin
  StopAt(['before the brief one']);
  Counter := Named('TCounter');
  Places := Default(TTyDebugBreakpointSet);
  Places.FileName := DebuggeeSource(ProgramName);
  FHarness.Ask(dbgBreakpoints, EncodeDebugBreakpointSet(Places), Answer);
  FHarness.Thread := Counter.Number;
  Go(dbgStepOver);
  AssertEquals('it stops in that thread', Counter.Number, FStop.ThreadId);
  AssertEquals(ProgramName, ExtractFileName(FStop.FileName));
end;

procedure TDebugThreadTests.AStopInAnotherThreadIsTheStoppedOne;
var
  Thread: TTyDebugThread;
begin
  StopAt(['Before := FCount;']);
  Thread := Named('TCounter');
  AssertTrue(Thread.IsStopped);
  AssertFalse(Thread.IsMain);
  AssertEquals(FStop.ThreadId, Thread.Number);
  AssertEquals('CountOne', Thread.FunctionName);
  Go(dbgStepOver);
  AssertEquals('a step stays in it', Thread.Number, FStop.ThreadId);
  AssertEquals(LineOf('FCount := Before + AStep;'), FStop.Line);
end;

procedure TDebugThreadTests.AThreadThatIsGoneIsRefused;
begin
  StopAt(['before the brief one']);
  FHarness.Thread := 999999999;
  AssertEquals('this thread has ended.', RefusalOf(dbgStack, ''));
  AssertEquals('this thread has ended.', RefusalOf(dbgVariables, ''));
  AssertEquals('this thread has ended.', RefusalOf(dbgStepOver, ''));
end;

initialization
  RegisterTest(TDebugThreadTests);

end.
