unit test_debugworker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, fpcunit, testregistry,
  tyfpcode.core.process, tyfpcode.debug.protocol, tyfpcode.debug.payload,
  tyfpcode.debug.client,
  test_support;

type
  TTyDebugHarness = class
  private
    FBadLines: TStringList;
    FBuffer: string;
    FEvents: array of TTyDebugResponse;
    FExitCode: Integer;
    FExited: Boolean;
    FFactory: ITyProcessFactory;
    FNextCorrelation: Int64;
    FRunner: ITyProcessRunner;
    FEpoch: Int64;
    FThread: Int64;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    function NextResponse(out AResponse: TTyDebugResponse;
      ATimeoutMs: QWord): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Start(const AArguments: array of string;
      out AStartup: TTyDebugResponse): Boolean;
    function Send(AVerb: TTyDebugVerb; const APayload: string;
      AFrame: Int64 = 0): Int64;
    function Answer(ACorrelation: Int64;
      out AResponse: TTyDebugResponse): Boolean;
    function Ask(AVerb: TTyDebugVerb; const APayload: string;
      out AResponse: TTyDebugResponse; AFrame: Int64 = 0): Boolean;
    function NextEvent(out AResponse: TTyDebugResponse): Boolean;
    function WaitForExit(ATimeoutMs: QWord): Boolean;
    procedure Stop;
    property BadLines: TStringList read FBadLines;
    property Epoch: Int64 read FEpoch write FEpoch;
    property Thread: Int64 read FThread write FThread;
  end;

  TDebugWorkerTests = class(TTestCase)
  private
    FHarness: TTyDebugHarness;
    FRoot: string;
    function OutputPath: string;
    function LaunchPayload(const AArgument: string): string;
    function BreakpointsPayload(const AFile: string;
      const ALines: array of Integer): string;
    function BreakpointWith(const ASnippet, ACondition: string;
      APassCount: Integer): string;
    function Evaluated(const AExpression: string): string;
    function EndOfProgram: Boolean;
    procedure StartAdapter;
    procedure LaunchTarget(const AArgument: string);
    function NextStop(out AStop: TTyDebugStop): Boolean;
    procedure AssertNoStrayLines;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheAdapterSaysWhichBackendItLinks;
    procedure TheStubBackendStaysAvailable;
    procedure ABreakpointStopsTheProgramWhereItWasSet;
    procedure AStoppedProgramShowsItsStackLocalsAndValues;
    procedure StepsAndContinueRunTheProgramToItsEnd;
    procedure BreakpointsSayWhereThereIsNoCode;
    procedure ARunningProgramPausesAndTerminates;
    procedure ABreakpointSetWhileRunningIsHit;
    procedure RequestsThatNeedAStopWaitWhileTheProgramRuns;
    procedure ARaisedExceptionStopsWithItsClassAndMessage;
    procedure ACrashStopsAndTheProgramThenEnds;
    procedure AValueTooLongToShowIsCut;
    procedure AClientThatGoesAwayLeavesNothingRunning;
    procedure AProgramInAFolderWithAChineseNameRuns;
    procedure VariablesOfTheLaunchReachTheProgram;
    procedure ALaunchOfAMissingProgramIsRefusedByName;
    procedure TheClientDebugsARealProgramWithoutWaiting;
    procedure AConditionStopsOnlyWhenItHolds;
    procedure AConditionThatCannotBeReadStopsAndSaysWhy;
    procedure ABreakpointPassesTheFirstHits;
    procedure AStopTellsHowOftenABreakpointWasReached;
    procedure RunToCursorStopsThereOnce;
    procedure RunToALineWithoutCodeIsRefused;
    procedure ValuesAreChangedAndReadBack;
    procedure ValuesThatCannotBeChangedSayWhy;
    procedure PointersSetsAndBytesAreChanged;
    procedure APackedFieldIsNotChanged;
    procedure ALaunchToALineWithoutCodeTellsIt;
    procedure IgnoredExceptionsAndTheirDescendantsDoNotStop;
    procedure ExceptionsNeedNotStopAtAll;
  end;

function DebuggeeSourcePath: string;
function DebuggeePath: string;
function DebuggeeLineOf(const ASnippet: string): Integer;

implementation

const
  AdapterBinaryName = 'tyfpcode-debugadapter.exe';
  RealCompilerPath = 'C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe';
  AdapterReplyTimeoutMs = QWord(30000);
  AdapterPollMs = 5;

var
  CompiledDebuggee: string;
  DebuggeeFolder: string;

function DebuggeeSourcePath: string;
begin
  Result := ExpandFileName(TestsDirectory + 'fixtures' + PathDelim +
    'debug' + PathDelim + 'target.lpr');
end;

function DebuggeePath: string;
var
  Output: string;
begin
  if CompiledDebuggee <> '' then
    Exit(CompiledDebuggee);
  DebuggeeFolder := CreateTestDirectory('tyfpcode-debuggee-');
  ForceDirectories(IncludeTrailingPathDelimiter(DebuggeeFolder) + 'lib');
  if not RunCommand(RealCompilerPath, ['-MObjFPC', '-Scghi', '-O-', '-gw3',
    '-gl', '-FE' + DebuggeeFolder,
    '-FU' + IncludeTrailingPathDelimiter(DebuggeeFolder) + 'lib',
    DebuggeeSourcePath], Output, [poNoConsole]) then
    raise Exception.Create('the debuggee did not compile: ' + Output);
  CompiledDebuggee := IncludeTrailingPathDelimiter(DebuggeeFolder) +
    'target.exe';
  if not FileExists(CompiledDebuggee) then
    raise Exception.Create('the debuggee was not written: ' + Output);
  Result := CompiledDebuggee;
end;

procedure RemoveDebuggeeFolder;
var
  FailedPath: string;
begin
  RemoveTestTree(DebuggeeFolder, GetTickCount64 + 30000, FailedPath);
end;

function DebuggeeLineOf(const ASnippet: string): Integer;
var
  Index: Integer;
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(DebuggeeSourcePath);
    for Index := 0 to Lines.Count - 1 do
      if Pos(ASnippet, Lines[Index]) > 0 then
        Exit(Index + 1);
  finally
    Lines.Free;
  end;
  raise Exception.Create('the debuggee has no line holding ' + ASnippet);
end;

constructor TTyDebugHarness.Create;
begin
  inherited Create;
  FFactory := TProcessSessionFactory.Create;
  FBadLines := TStringList.Create;
end;

destructor TTyDebugHarness.Destroy;
begin
  Stop;
  FRunner := nil;
  FFactory := nil;
  FBadLines.Free;
  inherited Destroy;
end;

procedure TTyDebugHarness.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    FBadLines.Add('stderr: ' + string(AText))
  else
    FBuffer := FBuffer + string(AText);
end;

procedure TTyDebugHarness.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
  FExitCode := AExitCode;
end;

function TTyDebugHarness.Start(const AArguments: array of string;
  out AStartup: TTyDebugResponse): Boolean;
var
  Index: Integer;
  Spec: TProcessSpec;
begin
  Spec := Default(TProcessSpec);
  Spec.Executable := ExtractFilePath(ParamStr(0)) + AdapterBinaryName;
  SetLength(Spec.Arguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    Spec.Arguments[Index] := AArguments[Index];
  Spec.KeepInputOpen := True;
  FRunner := FFactory.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  FRunner.Start(Spec);
  Result := NextResponse(AStartup, AdapterReplyTimeoutMs);
end;

function TTyDebugHarness.NextResponse(out AResponse: TTyDebugResponse;
  ATimeoutMs: QWord): Boolean;
var
  Cut: Integer;
  Deadline: QWord;
  Line, Reason: string;
begin
  AResponse := Default(TTyDebugResponse);
  Deadline := GetTickCount64 + ATimeoutMs;
  repeat
    Cut := Pos(#10, FBuffer);
    while Cut > 0 do
    begin
      Line := StringReplace(Copy(FBuffer, 1, Cut - 1), #13, '',
        [rfReplaceAll]);
      Delete(FBuffer, 1, Cut);
      if TTyDebugProtocol.DecodeResponse(Line, AResponse, Reason) then
        Exit(True);
      FBadLines.Add(Line);
      Cut := Pos(#10, FBuffer);
    end;
    if FExited then
      raise Exception.CreateFmt('the adapter broke down with $%x',
        [FExitCode]);
    if Assigned(FRunner) then
      FRunner.Poll;
    Sleep(AdapterPollMs);
  until GetTickCount64 >= Deadline;
  Result := False;
end;

function TTyDebugHarness.Send(AVerb: TTyDebugVerb; const APayload: string;
  AFrame: Int64): Int64;
var
  Request: TTyDebugRequest;
begin
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
  Request := Default(TTyDebugRequest);
  Request.Verb := AVerb;
  Request.Correlation := Result;
  Request.SessionId := 'test';
  Request.FrameId := AFrame;
  Request.ThreadId := FThread;
  Request.StopEpoch := FEpoch;
  Request.Payload := APayload;
  FRunner.WriteLine(TTyDebugProtocol.EncodeRequest(Request));
end;

function TTyDebugHarness.Answer(ACorrelation: Int64;
  out AResponse: TTyDebugResponse): Boolean;
begin
  repeat
    Result := NextResponse(AResponse, AdapterReplyTimeoutMs);
    if not Result then
      Exit;
    if AResponse.Event <> dbeNone then
    begin
      SetLength(FEvents, Length(FEvents) + 1);
      FEvents[High(FEvents)] := AResponse;
      Continue;
    end;
    if AResponse.Correlation = ACorrelation then
      Exit(True);
  until False;
end;

function TTyDebugHarness.Ask(AVerb: TTyDebugVerb; const APayload: string;
  out AResponse: TTyDebugResponse; AFrame: Int64): Boolean;
begin
  Result := Answer(Send(AVerb, APayload, AFrame), AResponse);
end;

function TTyDebugHarness.NextEvent(out AResponse: TTyDebugResponse): Boolean;
var
  Index: Integer;
begin
  if Length(FEvents) > 0 then
  begin
    AResponse := FEvents[0];
    for Index := 0 to High(FEvents) - 1 do
      FEvents[Index] := FEvents[Index + 1];
    SetLength(FEvents, Length(FEvents) - 1);
    Exit(True);
  end;
  repeat
    Result := NextResponse(AResponse, AdapterReplyTimeoutMs);
  until not Result or (AResponse.Event <> dbeNone);
end;

function TTyDebugHarness.WaitForExit(ATimeoutMs: QWord): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + ATimeoutMs;
  while not FExited and (GetTickCount64 < Deadline) do
  begin
    if Assigned(FRunner) then
      FRunner.Poll;
    Sleep(AdapterPollMs);
  end;
  Result := FExited;
end;

procedure TTyDebugHarness.Stop;
var
  Deadline: QWord;
begin
  if not Assigned(FRunner) then
    Exit;
  if FRunner.IsRunning then
  begin
    FRunner.RequestStop;
    Deadline := GetTickCount64 + 60000;
    while FRunner.IsRunning and (GetTickCount64 < Deadline) do
    begin
      FRunner.Poll;
      Sleep(AdapterPollMs);
    end;
  end;
  FRunner := nil;
end;

procedure TDebugWorkerTests.SetUp;
begin
  inherited SetUp;
  DebuggeePath;
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-dbg-'));
  FHarness := TTyDebugHarness.Create;
end;

procedure TDebugWorkerTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FHarness.Free;
  FHarness := nil;
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 30000, FailedPath);
  inherited TearDown;
  AssertTrue('the debug test tree is removed, so no debuggee holds it: ' +
    FailedPath, Removed);
end;

function TDebugWorkerTests.OutputPath: string;
begin
  Result := FRoot + 'program output.txt';
end;

function TDebugWorkerTests.LaunchPayload(const AArgument: string): string;
var
  Launch: TTyDebugLaunch;
begin
  Launch := Default(TTyDebugLaunch);
  Launch.ExecutablePath := DebuggeePath;
  if AArgument <> '' then
    Launch.Arguments := [AArgument];
  Launch.WorkingDirectory := FRoot;
  Launch.OutputPath := OutputPath;
  Result := EncodeDebugLaunch(Launch);
end;

function DecodedLaunch(const APayload: string): TTyDebugLaunch;
var
  Reason: string;
begin
  if not DecodeDebugLaunch(APayload, Result, Reason) then
    raise Exception.Create(Reason);
end;

function TDebugWorkerTests.BreakpointsPayload(const AFile: string;
  const ALines: array of Integer): string;
var
  Breakpoints: TTyDebugBreakpointSet;
  Index: Integer;
begin
  Breakpoints := Default(TTyDebugBreakpointSet);
  Breakpoints.FileName := AFile;
  SetLength(Breakpoints.Lines, Length(ALines));
  for Index := 0 to High(ALines) do
    Breakpoints.Lines[Index].Line := ALines[Index];
  Result := EncodeDebugBreakpointSet(Breakpoints);
end;

procedure TDebugWorkerTests.StartAdapter;
var
  Startup: TTyDebugResponse;
begin
  AssertTrue('the adapter starts', FHarness.Start(['--session=test'],
    Startup));
  AssertTrue('and says so', Startup.Outcome = dbgOk);
end;

procedure TDebugWorkerTests.LaunchTarget(const AArgument: string);
var
  Answer: TTyDebugResponse;
begin
  AssertTrue('the launch is answered', FHarness.Ask(dbgLaunch,
    LaunchPayload(AArgument), Answer));
  AssertTrue('the launch succeeds: ' + Answer.Reason,
    Answer.Outcome = dbgOk);
end;

function TDebugWorkerTests.NextStop(out AStop: TTyDebugStop): Boolean;
var
  Event: TTyDebugResponse;
  Reason: string;
begin
  AStop := Default(TTyDebugStop);
  repeat
    Result := FHarness.NextEvent(Event);
  until not Result or (Event.Event <> dbeBreakpoints);
  Result := Result and (Event.Event = dbeStopped) and
    DecodeDebugStop(Event.Payload, AStop, Reason);
end;

procedure TDebugWorkerTests.AssertNoStrayLines;
begin
  AssertEquals('every line the adapter wrote is protocol: ' +
    FHarness.BadLines.Text, 0, FHarness.BadLines.Count);
end;

procedure TDebugWorkerTests.TheAdapterSaysWhichBackendItLinks;
var
  Output: string;
begin
  AssertTrue('the self-test runs', RunCommand(ExtractFilePath(ParamStr(0)) +
    AdapterBinaryName, ['--selftest'], Output, [poNoConsole]));
  AssertTrue('it names the protocol: ' + Output,
    Pos('tyfpcode-debug 1', Output) > 0);
  AssertTrue('and the debugger it links: ' + Output,
    Pos('debugger backend linked: TDbgController', Output) > 0);
end;

procedure TDebugWorkerTests.TheStubBackendStaysAvailable;
var
  Answer, Startup: TTyDebugResponse;
begin
  AssertTrue('the stub adapter starts', FHarness.Start(['--session=test',
    '--backend=stub'], Startup));
  AssertTrue('a launch is answered', FHarness.Ask(dbgLaunch, '', Answer));
  AssertEquals('by the stub', 'the stub backend launched.', Answer.Reason);
end;

procedure TDebugWorkerTests.ABreakpointStopsTheProgramWhereItWasSet;
var
  Answer: TTyDebugResponse;
  Line: Integer;
  Set_: TTyDebugBreakpointSet;
  Reason: string;
  Stop: TTyDebugStop;
begin
  Line := DebuggeeLineOf('Total := Add(ACount, Length(AText));');
  StartAdapter;
  AssertTrue('the breakpoints are answered', FHarness.Ask(dbgBreakpoints,
    BreakpointsPayload(DebuggeeSourcePath, [Line]), Answer));
  AssertTrue('they are accepted: ' + Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue('their states decode', DecodeDebugBreakpointSet(Answer.Payload,
    Set_, Reason));
  AssertTrue('before a launch they wait for the program',
    Set_.Lines[0].State = dbsPending);
  LaunchTarget('');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('on the breakpoint', Stop.Reason = dsrBreakpoint);
  AssertTrue('in the file it was set in: ' + Stop.FileName,
    SameFileName(Stop.FileName, DebuggeeSourcePath));
  AssertEquals('on its line', Line, Stop.Line);
  AssertTrue('inside the routine: ' + Stop.FunctionName,
    Pos('WORK', UpperCase(Stop.FunctionName)) > 0);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.AStoppedProgramShowsItsStackLocalsAndValues;
var
  Answer: TTyDebugResponse;
  Frames: TTyDebugFrames;
  Index: Integer;
  Names, Reason: string;
  Stop: TTyDebugStop;
  Value: TTyDebugValue;
  Variables: TTyDebugVariables;
begin
  StartAdapter;
  FHarness.Ask(dbgBreakpoints, BreakpointsPayload(DebuggeeSourcePath,
    [DebuggeeLineOf('Total := Add(ACount, Length(AText));')]), Answer);
  LaunchTarget('');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('the stack is answered', FHarness.Ask(dbgStack, '', Answer));
  AssertTrue('the stack decodes: ' + Answer.Reason, (Answer.Outcome = dbgOk)
    and DecodeDebugFrames(Answer.Payload, Frames, Reason));
  AssertTrue('it has the routine and its caller', Length(Frames) >= 2);
  AssertTrue('the routine is on top: ' + Frames[0].FunctionName,
    Pos('WORK', UpperCase(Frames[0].FunctionName)) > 0);
  AssertEquals('the caller is the program''s line',
    DebuggeeLineOf('Work(''hello'', 5);'), Frames[1].Line);
  AssertTrue('the locals are answered', FHarness.Ask(dbgVariables, '',
    Answer, 0));
  AssertTrue('the locals decode: ' + Answer.Reason, (Answer.Outcome = dbgOk)
    and DecodeDebugVariables(Answer.Payload, Variables, Reason));
  Names := '';
  for Index := 0 to High(Variables) do
  begin
    Names := Names + Variables[Index].Name + '=' + Variables[Index].Value + ' ';
    if SameText(Variables[Index].Name, 'AText') then
    begin
      AssertEquals('a string parameter shows its text', '''hello''',
        Variables[Index].Value);
      AssertTrue('and is a parameter', Variables[Index].IsParameter);
    end;
    if SameText(Variables[Index].Name, 'ACount') then
      AssertEquals('an integer shows its value', '5', Variables[Index].Value);
  end;
  AssertTrue('the parameters are listed: ' + Names,
    (Pos('AText=', Names) > 0) and (Pos('ACount=', Names) > 0));
  AssertTrue('and a record local: ' + Names, Pos('Point=', Names) > 0);
  AssertTrue('an expression is answered', FHarness.Ask(dbgEvaluate,
    'ACount * 2 + Point.Y', Answer));
  AssertTrue('it evaluates: ' + Answer.Reason, (Answer.Outcome = dbgOk) and
    DecodeDebugValue(Answer.Payload, Value, Reason));
  AssertEquals('to its value', '12', Value.Value);
  AssertTrue('an unknown name is answered', FHarness.Ask(dbgEvaluate,
    'NoSuchName', Answer));
  AssertTrue('as a refusal', Answer.Outcome = dbgProtocolError);
  AssertTrue('that names it: ' + Answer.Reason,
    Pos('NoSuchName', Answer.Reason) > 0);
  AssertTrue('a global evaluates in the caller''s frame', FHarness.Ask(
    dbgEvaluate, 'Counter', Answer, 1));
  AssertTrue('to its value: ' + Answer.Reason, (Answer.Outcome = dbgOk) and
    DecodeDebugValue(Answer.Payload, Value, Reason) and (Value.Value = '0'));
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.StepsAndContinueRunTheProgramToItsEnd;
var
  Answer, Event: TTyDebugResponse;
  Code, Line: Integer;
  Printed: TStringList;
  Reason: string;
  Stop: TTyDebugStop;
begin
  Line := DebuggeeLineOf('Total := Add(ACount, Length(AText));');
  StartAdapter;
  FHarness.Ask(dbgBreakpoints, BreakpointsPayload(DebuggeeSourcePath,
    [Line]), Answer);
  LaunchTarget('');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('a step into is accepted', FHarness.Ask(dbgStepInto, '',
    Answer) and (Answer.Outcome = dbgOk));
  AssertTrue('the step stops', NextStop(Stop));
  AssertTrue('as a step', Stop.Reason = dsrStep);
  AssertTrue('inside the function the line calls: ' + Stop.FunctionName,
    Pos('ADD', UpperCase(Stop.FunctionName)) > 0);
  AssertTrue('a step out is accepted', FHarness.Ask(dbgStepOut, '',
    Answer) and (Answer.Outcome = dbgOk));
  AssertTrue('it stops back in the routine', NextStop(Stop));
  AssertTrue('in Work: ' + Stop.FunctionName,
    Pos('WORK', UpperCase(Stop.FunctionName)) > 0);
  AssertEquals('at the start of the next line', Line + 1, Stop.Line);
  AssertTrue('a step over is accepted', FHarness.Ask(dbgStepOver, '',
    Answer) and (Answer.Outcome = dbgOk));
  AssertTrue('the step over stops', NextStop(Stop));
  AssertEquals('on the next line with code, past the empty one',
    DebuggeeLineOf('Counter := Total'), Stop.Line);
  AssertTrue('a continue is accepted', FHarness.Ask(dbgContinue, '',
    Answer) and (Answer.Outcome = dbgOk));
  AssertTrue('the program ends', FHarness.NextEvent(Event));
  AssertTrue('as an exit', Event.Event = dbeExited);
  AssertTrue('with its exit code', DecodeDebugExitCode(Event.Payload, Code,
    Reason));
  AssertEquals('of a normal end', 0, Code);
  Printed := TStringList.Create;
  try
    Printed.LoadFromFile(OutputPath);
    AssertTrue('what it printed went to its file: ' + Printed.Text,
      Pos('hello 10 2', Printed.Text) > 0);
  finally
    Printed.Free;
  end;
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.BreakpointsSayWhereThereIsNoCode;
var
  Answer: TTyDebugResponse;
  Line: Integer;
  Reason: string;
  Set_: TTyDebugBreakpointSet;
  Stop: TTyDebugStop;
begin
  Line := DebuggeeLineOf('Total := Add(ACount, Length(AText));');
  StartAdapter;
  FHarness.Ask(dbgBreakpoints, BreakpointsPayload(DebuggeeSourcePath,
    [Line]), Answer);
  LaunchTarget('');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('new breakpoints are answered', FHarness.Ask(dbgBreakpoints,
    BreakpointsPayload(DebuggeeSourcePath,
    [Line, DebuggeeLineOf('WriteLn(AText, ''') + 1]), Answer));
  AssertTrue('they decode', DecodeDebugBreakpointSet(Answer.Payload, Set_,
    Reason));
  AssertTrue('a line with code is verified', Set_.Lines[0].State =
    dbsVerified);
  AssertTrue('an empty line has no code to stop on', Set_.Lines[1].State =
    dbsFailed);
  AssertTrue('a file the program does not have is answered', FHarness.Ask(
    dbgBreakpoints, BreakpointsPayload('D:\nowhere\absent.pas', [10]),
    Answer));
  AssertTrue('it decodes', DecodeDebugBreakpointSet(Answer.Payload, Set_,
    Reason));
  AssertTrue('and waits', Set_.Lines[0].State = dbsPending);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.ARunningProgramPausesAndTerminates;
var
  Answer, Event: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  LaunchTarget('spin');
  Sleep(500);
  AssertTrue('a pause is accepted', FHarness.Ask(dbgPause, '', Answer) and
    (Answer.Outcome = dbgOk));
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('because it was paused', Stop.Reason = dsrPause);
  AssertTrue('a terminate is answered', FHarness.Ask(dbgTerminate, '',
    Answer));
  AssertTrue('and succeeds: ' + Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue('the adapter exits', FHarness.WaitForExit(10000));
  if FHarness.NextEvent(Event) then
    AssertTrue('anything left is the program''s exit',
      Event.Event = dbeExited);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.ABreakpointSetWhileRunningIsHit;
var
  Answer: TTyDebugResponse;
  Line: Integer;
  Stop: TTyDebugStop;
begin
  Line := DebuggeeLineOf('Sleep(20);');
  StartAdapter;
  LaunchTarget('spin');
  Sleep(300);
  AssertTrue('a breakpoint set while running is answered', FHarness.Ask(
    dbgBreakpoints, BreakpointsPayload(DebuggeeSourcePath, [Line]), Answer));
  AssertTrue('and accepted: ' + Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('on that breakpoint', Stop.Reason = dsrBreakpoint);
  AssertEquals('on its line', Line, Stop.Line);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.RequestsThatNeedAStopWaitWhileTheProgramRuns;
var
  Answer: TTyDebugResponse;
begin
  StartAdapter;
  LaunchTarget('spin');
  AssertTrue('a stack request while running is answered', FHarness.Ask(
    dbgStack, '', Answer));
  AssertTrue('as a refusal', Answer.Outcome = dbgProtocolError);
  AssertTrue('that says the program runs: ' + Answer.Reason,
    Pos('running', Answer.Reason) > 0);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.ARaisedExceptionStopsWithItsClassAndMessage;
var
  Stop: TTyDebugStop;
begin
  StartAdapter;
  LaunchTarget('raise');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('on the exception', Stop.Reason = dsrException);
  AssertTrue('naming its class: ' + Stop.ExceptionText,
    Pos('EConvertError', Stop.ExceptionText) > 0);
  AssertTrue('and its message: ' + Stop.ExceptionText,
    Pos('boom from Raiser', Stop.ExceptionText) > 0);
  AssertEquals('where it was raised',
    DebuggeeLineOf('raise EConvertError.Create'), Stop.Line);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.ACrashStopsAndTheProgramThenEnds;
var
  Answer, Event: TTyDebugResponse;
  Code: Integer;
  Reason: string;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  LaunchTarget('crash');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('on the crash', Stop.Reason = dsrException);
  AssertTrue('naming it: ' + Stop.ExceptionText,
    Pos('ACCESS VIOLATION', UpperCase(Stop.ExceptionText)) > 0);
  AssertTrue('a continue is accepted', FHarness.Ask(dbgContinue, '',
    Answer) and (Answer.Outcome = dbgOk));
  repeat
    AssertTrue('the program goes on to its end', FHarness.NextEvent(Event));
    if Event.Event = dbeStopped then
      FHarness.Ask(dbgContinue, '', Answer);
  until Event.Event = dbeExited;
  AssertTrue('with an exit code', DecodeDebugExitCode(Event.Payload, Code,
    Reason));
  AssertTrue('that is not a normal end: ' + IntToStr(Code), Code <> 0);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.AValueTooLongToShowIsCut;
var
  Answer: TTyDebugResponse;
  Found: Boolean;
  Index: Integer;
  Reason: string;
  Stop: TTyDebugStop;
  Variables: TTyDebugVariables;
begin
  StartAdapter;
  FHarness.Ask(dbgBreakpoints, BreakpointsPayload(DebuggeeSourcePath,
    [DebuggeeLineOf('Total := Add(ACount, Length(AText));')]), Answer);
  LaunchTarget('');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue('the locals are answered', FHarness.Ask(dbgVariables, '',
    Answer, 0) and DecodeDebugVariables(Answer.Payload, Variables, Reason));
  Found := False;
  for Index := 0 to High(Variables) do
    if SameText(Variables[Index].Name, 'Long') then
    begin
      Found := True;
      AssertTrue('a ten-thousand-character string is cut: ' +
        IntToStr(Length(Variables[Index].Value)),
        Length(Variables[Index].Value) <= DebugValueTextLimit +
        Length(DebugValueCutMarker));
      AssertTrue('and says so', Copy(Variables[Index].Value,
        Length(Variables[Index].Value) - Length(DebugValueCutMarker) + 1,
        MaxInt) = DebugValueCutMarker);
    end;
  AssertTrue('the string is listed', Found);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.AClientThatGoesAwayLeavesNothingRunning;
var
  Adapter: TProcess;
  Buffer: string;
  Chunk: array[0..4095] of Char;
  Deadline: QWord;
  Got: LongInt;
  ProgramId: Int64;
  Reason: string;
  Request: TTyDebugRequest;
  Response: TTyDebugResponse;

  procedure SendLine(AVerb: TTyDebugVerb; const APayload: string);
  var
    Line: string;
  begin
    Request := Default(TTyDebugRequest);
    Request.Verb := AVerb;
    Request.Correlation := Ord(AVerb);
    Request.Payload := APayload;
    Line := TTyDebugProtocol.EncodeRequest(Request) + #10;
    Adapter.Input.WriteBuffer(Line[1], Length(Line));
  end;

  function WaitForLine(const ANeedle: string): string;
  var
    Cut: Integer;
  begin
    Result := '';
    Deadline := GetTickCount64 + 30000;
    while GetTickCount64 < Deadline do
    begin
      Cut := Pos(#10, Buffer);
      while Cut > 0 do
      begin
        Result := Copy(Buffer, 1, Cut - 1);
        Delete(Buffer, 1, Cut);
        if Pos(ANeedle, Result) > 0 then
          Exit;
        Cut := Pos(#10, Buffer);
      end;
      if Adapter.Output.NumBytesAvailable > 0 then
      begin
        Got := Adapter.Output.Read(Chunk[0], SizeOf(Chunk));
        if Got > 0 then
          Buffer := Buffer + Copy(Chunk, 0, Got);
      end
      else
        Sleep(5);
    end;
    Result := '';
  end;

begin
  Buffer := '';
  Adapter := TProcess.Create(nil);
  try
    Adapter.Executable := ExtractFilePath(ParamStr(0)) + AdapterBinaryName;
    Adapter.Parameters.Add('--session=test');
    Adapter.Options := [poUsePipes, poNoConsole, poStderrToOutPut];
    Adapter.Execute;
    AssertTrue('the adapter starts', WaitForLine('adapter started') <> '');
    SendLine(dbgBreakpoints, BreakpointsPayload(DebuggeeSourcePath,
      [DebuggeeLineOf('Total := Add(ACount, Length(AText));')]));
    SendLine(dbgLaunch, LaunchPayload(''));
    AssertTrue('the launch is answered', TTyDebugProtocol.DecodeResponse(
      WaitForLine('program started'), Response, Reason));
    ProgramId := Response.ProcessId;
    AssertTrue('the program runs', CheckProcessAlive(DWord(ProgramId)));
    AssertTrue('and stops', WaitForLine('"stopped"') <> '');
    Adapter.CloseOutput;
    SendLine(dbgStack, '');
    Sleep(500);
    Adapter.CloseInput;
    Deadline := GetTickCount64 + 60000;
    while Adapter.Running and (GetTickCount64 < Deadline) do
      Sleep(20);
    AssertFalse('the adapter ends when its client has gone', Adapter.Running);
    AssertFalse('and takes the program with it',
      CheckProcessAlive(DWord(ProgramId)));
  finally
    if Adapter.Running then
      Adapter.Terminate(9);
    Adapter.Free;
  end;
end;

procedure TDebugWorkerTests.AProgramInAFolderWithAChineseNameRuns;
var
  Answer, Event: TTyDebugResponse;
  Folder: UnicodeString;
  Launch: TTyDebugLaunch;
  Target: string;
begin
  Folder := UnicodeString(FRoot) + #$8C03#$8BD5;
  AssertTrue('a folder with a Chinese name is made',
    ForceDirectories(UTF8Encode(Folder)));
  Target := UTF8Encode(Folder + PathDelim + 'target.exe');
  CopyTestFile(DebuggeePath, Target);
  StartAdapter;
  Launch := Default(TTyDebugLaunch);
  Launch.ExecutablePath := Target;
  Launch.WorkingDirectory := UTF8Encode(Folder);
  Launch.OutputPath := UTF8Encode(Folder + PathDelim + 'output.txt');
  AssertTrue('the launch is answered', FHarness.Ask(dbgLaunch,
    EncodeDebugLaunch(Launch), Answer));
  AssertTrue('the program in that folder starts: ' + Answer.Reason,
    Answer.Outcome = dbgOk);
  AssertTrue('and runs to its end', FHarness.NextEvent(Event) and
    (Event.Event = dbeExited));
  AssertTrue('writing its output in that folder',
    FileExists(UTF8Encode(Folder + PathDelim + 'output.txt')));
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.VariablesOfTheLaunchReachTheProgram;
var
  Answer, Event: TTyDebugResponse;
  Launch: TTyDebugLaunch;
  Printed: string;
begin
  StartAdapter;
  Launch := Default(TTyDebugLaunch);
  Launch.ExecutablePath := SysUtils.GetEnvironmentVariable('ComSpec');
  Launch.Arguments := ['/c', 'echo', '%TYFPCODE_LAUNCHED%-%SystemRoot%'];
  Launch.Environment := ['TYFPCODE_LAUNCHED=yes=1'];
  Launch.WorkingDirectory := FRoot;
  Launch.OutputPath := OutputPath;
  AssertTrue('the launch is answered', FHarness.Ask(dbgLaunch,
    EncodeDebugLaunch(Launch), Answer));
  AssertTrue('and succeeds: ' + Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue('it runs to its end', FHarness.NextEvent(Event) and
    (Event.Event = dbeExited));
  Printed := ReadTestFile(OutputPath);
  AssertTrue('the program sees it, next to those of the system: ' + Printed,
    Pos('yes=1-' + SysUtils.GetEnvironmentVariable('SystemRoot'), Printed)
    > 0);
end;

procedure TDebugWorkerTests.ALaunchOfAMissingProgramIsRefusedByName;
var
  Answer: TTyDebugResponse;
  Launch: TTyDebugLaunch;
begin
  StartAdapter;
  Launch := Default(TTyDebugLaunch);
  Launch.ExecutablePath := FRoot + 'absent.exe';
  AssertTrue('the launch is answered', FHarness.Ask(dbgLaunch,
    EncodeDebugLaunch(Launch), Answer));
  AssertTrue('as a refusal', Answer.Outcome = dbgProtocolError);
  AssertTrue('that names the program: ' + Answer.Reason,
    Pos('absent.exe', Answer.Reason) > 0);
  AssertTrue('the adapter still answers', FHarness.Ask(dbgPause, '',
    Answer) and (Answer.Outcome = dbgOk));
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.TheClientDebugsARealProgramWithoutWaiting;
var
  Asked: Int64;
  Client: TTyDebugClient;
  Factory: ITyProcessFactory;
  Line: Integer;

  function PollUntil(AState: TTyDebugClientState): Boolean;
  var
    Deadline: QWord;
  begin
    Deadline := GetTickCount64 + 30000;
    repeat
      Client.Poll;
      if Client.State = AState then
        Exit(True);
      Sleep(5);
    until GetTickCount64 > Deadline;
    Result := False;
  end;

  function PollForFrames: Boolean;
  var
    Answered: TTyAnswerState;
    Deadline: QWord;
    Lines: TTyDebugLines;
    Reason: string;
  begin
    Deadline := GetTickCount64 + 30000;
    Answered := tasWaiting;
    repeat
      Client.Poll;
      if Answered = tasWaiting then
        Answered := Client.TakeValues(Asked, Lines, Reason);
      if (Length(Client.Frames) > 0) and (Answered <> tasWaiting) then
        Exit((Answered = tasHere) and (Length(Lines.Lines) > 0));
      Sleep(5);
    until GetTickCount64 > Deadline;
    Result := False;
  end;

begin
  Line := DebuggeeLineOf('Total := Add(ACount, Length(AText));');
  Factory := TProcessSessionFactory.Create;
  Client := TTyDebugClient.Create(Factory, ExtractFilePath(ParamStr(0)) +
    AdapterBinaryName);
  try
    Client.SetBreakpoints(DebuggeeSourcePath, [Line]);
    AssertTrue('the client launches', Client.Launch(
      DecodedLaunch(LaunchPayload(''))));
    AssertTrue('the program stops: ' + Client.Reason, PollUntil(dcsStopped));
    AssertEquals('on the breakpoint''s line', Line, Client.Stop.Line);
    AssertTrue('the breakpoint is verified', Client.BreakpointState(
      DebuggeeSourcePath, Line) = dbsVerified);
    Client.RequestStack;
    Asked := Client.AskValues(dbgVariables, '', 0);
    AssertTrue('the stack and locals arrive', PollForFrames);
    Client.StepOver;
    AssertTrue('the step runs', PollUntil(dcsRunning) or
      (Client.State = dcsStopped));
    AssertTrue('and stops', PollUntil(dcsStopped));
    AssertEquals('on the next line', Line + 1, Client.Stop.Line);
    Client.Continue_;
    AssertTrue('the program ends', PollUntil(dcsExited));
    AssertEquals('normally', 0, Client.ExitCode);
    AssertEquals('with no failure', '', Client.Reason);
  finally
    Client.Free;
  end;
end;

function TDebugWorkerTests.BreakpointWith(const ASnippet,
  ACondition: string; APassCount: Integer): string;
var
  Asked: TTyDebugBreakpointSet;
begin
  Asked := Default(TTyDebugBreakpointSet);
  Asked.FileName := DebuggeeSourcePath;
  SetLength(Asked.Lines, 1);
  Asked.Lines[0].Line := DebuggeeLineOf(ASnippet);
  Asked.Lines[0].Condition := ACondition;
  Asked.Lines[0].PassCount := APassCount;
  Result := EncodeDebugBreakpointSet(Asked);
end;

function TDebugWorkerTests.Evaluated(const AExpression: string): string;
var
  Answer: TTyDebugResponse;
  Reason: string;
  Value: TTyDebugValue;
begin
  AssertTrue(AExpression + ' is answered', FHarness.Ask(dbgEvaluate,
    AExpression, Answer));
  if Answer.Outcome <> dbgOk then
    Exit('refused: ' + Answer.Reason);
  AssertTrue('the value decodes', DecodeDebugValue(Answer.Payload, Value,
    Reason));
  Result := Value.Value;
end;

function TDebugWorkerTests.EndOfProgram: Boolean;
var
  Event: TTyDebugResponse;
begin
  FHarness.Send(dbgContinue, '');
  repeat
    if not FHarness.NextEvent(Event) then
      Exit(False);
  until Event.Event <> dbeBreakpoints;
  Result := Event.Event = dbeExited;
end;

procedure TDebugWorkerTests.AConditionStopsOnlyWhenItHolds;
var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Sum := Sum + Index', '(Index = 4) or (Sum > 40)', 0), Answer));
  LaunchTarget('loop');
  AssertTrue('the program stops', NextStop(Stop));
  AssertEquals('on the breakpoint', Ord(dsrBreakpoint), Ord(Stop.Reason));
  AssertEquals('without a complaint', '', Stop.ExceptionText);
  AssertEquals('when the condition holds', '4', Evaluated('Index'));
  FHarness.Send(dbgContinue, '');
  AssertTrue('it stops again', NextStop(Stop));
  AssertEquals('when it holds the next time', '10', Evaluated('Index'));
  AssertTrue('then the program ends', EndOfProgram);
  AssertNoStrayLines;
end;

procedure TDebugWorkerTests.AConditionThatCannotBeReadStopsAndSaysWhy;
var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Sum := Sum + Index', 'NoSuchName = 4', 0), Answer));
  LaunchTarget('loop');
  AssertTrue('the program stops', NextStop(Stop));
  AssertEquals('the first time', '1', Evaluated('Index'));
  AssertTrue('and says why: ' + Stop.ExceptionText,
    Pos('NoSuchName', Stop.ExceptionText) > 0);
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Sum := Sum + Index', 'Index + 1', 0), Answer));
  FHarness.Send(dbgContinue, '');
  AssertTrue('a number is no condition', NextStop(Stop));
  AssertTrue(Stop.ExceptionText, Pos('Boolean', Stop.ExceptionText) > 0);
end;

procedure TDebugWorkerTests.ABreakpointPassesTheFirstHits;
var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Sum := Sum + Index', 'Index > 2', 5), Answer));
  LaunchTarget('loop');
  AssertTrue('the program stops', NextStop(Stop));
  AssertEquals('five hits that held the condition were passed', '8',
    Evaluated('Index'));
  FHarness.Send(dbgContinue, '');
  AssertTrue('and then every time', NextStop(Stop));
  AssertEquals('9', Evaluated('Index'));
end;

procedure TDebugWorkerTests.AStopTellsHowOftenABreakpointWasReached;
var
  Answer: TTyDebugResponse;
  Reason: string;
  States: TTyDebugBreakpointSet;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Sum := Sum + Index', '', 3), Answer));
  LaunchTarget('loop');
  States := Default(TTyDebugBreakpointSet);
  while FHarness.NextEvent(Answer) and (Answer.Event <> dbeStopped) do
    if Answer.Event = dbeBreakpoints then
      AssertTrue(DecodeDebugBreakpointSet(Answer.Payload, States, Reason));
  AssertTrue('it stopped', Answer.Event = dbeStopped);
  AssertEquals('three were passed over', 4, States.Lines[0].Hits);
  FHarness.Send(dbgContinue, '');
  AssertTrue('the next one is told first', FHarness.NextEvent(Answer) and
    (Answer.Event = dbeBreakpoints));
  AssertTrue(DecodeDebugBreakpointSet(Answer.Payload, States, Reason));
  AssertEquals(5, States.Lines[0].Hits);
end;

procedure TDebugWorkerTests.RunToCursorStopsThereOnce;
var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgRunTo, BreakpointWith('Sum := 0;', '', 0),
    Answer));
  AssertEquals(Answer.Reason, Ord(dbgOk), Ord(Answer.Outcome));
  LaunchTarget('loop');
  AssertTrue('the program stops', NextStop(Stop));
  AssertEquals('at the cursor', Ord(dsrCursor), Ord(Stop.Reason));
  AssertEquals('on its line', DebuggeeLineOf('Sum := 0;'), Stop.Line);
  AssertTrue(FHarness.Ask(dbgRunTo, BreakpointWith('Sum := Sum + Index',
    '', 0), Answer));
  AssertTrue('from a stop too', NextStop(Stop));
  AssertEquals('1', Evaluated('Index'));
  AssertTrue('no breakpoint stays behind', EndOfProgram);
end;

procedure TDebugWorkerTests.RunToALineWithoutCodeIsRefused;
var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgRunTo, BreakpointWith('Sum := 0;', '', 0),
    Answer));
  LaunchTarget('loop');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue(FHarness.Ask(dbgRunTo, BreakpointWith('TPoint3 = record', '',
    0), Answer));
  AssertEquals('it is refused', Ord(dbgProtocolError),
    Ord(Answer.Outcome));
  AssertTrue(Answer.Reason, Pos('no code', Answer.Reason) > 0);
  AssertTrue('the program can go on', EndOfProgram);
end;

procedure TDebugWorkerTests.ValuesAreChangedAndReadBack;

  procedure Change(const AName, AValue, AExpected: string);
  var
    Answer: TTyDebugResponse;
    Reason: string;
    Value: TTyDebugValue;
  begin
    AssertTrue(AName + ' is answered', FHarness.Ask(dbgSetValue,
      EncodeDebugAssignment(AName, AValue), Answer));
    AssertEquals(AName + ': ' + Answer.Reason, Ord(dbgOk),
      Ord(Answer.Outcome));
    AssertTrue(DecodeDebugValue(Answer.Payload, Value, Reason));
    AssertEquals(AName + ' reads back', AExpected, Value.Value);
  end;

var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Text := ''text''', '', 0), Answer));
  LaunchTarget('values');
  AssertTrue('the program stops', NextStop(Stop));
  Change('Colour', 'coGreen', 'coGreen');
  Change('Colours', '[coRed, coBlue]', '[coRed, coBlue]');
  Change('Count', '-42', '-42');
  Change('Flag', 'True', 'True');
  Change('Letter', '''z''', '''z''');
  Change('Ratio', '2.75', '2.75');
  Change('Share', '1.5', '1.5');
  Change('Size', '200', '200');
  Change('Count', 'Size + 1', '201');
  AssertTrue('the program ends', EndOfProgram);
  AssertEquals('the program saw all of them',
    'coGreen TRUE 201 TRUE z 2.75 1.50 200 text', Trim(StringReplace(
    ReadTestFile(OutputPath), 'done', '', [])).Split([#13, #10])[0]);
end;

procedure TDebugWorkerTests.ValuesThatCannotBeChangedSayWhy;

  procedure Refused(const AName, AValue, AReason: string);
  var
    Answer: TTyDebugResponse;
  begin
    AssertTrue(FHarness.Ask(dbgSetValue, EncodeDebugAssignment(AName,
      AValue), Answer));
    AssertEquals(AName + ' is refused', Ord(dbgProtocolError),
      Ord(Answer.Outcome));
    AssertTrue(AName + ': ' + Answer.Reason, Pos(AReason, Answer.Reason) >
      0);
  end;

var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Text := ''text''', '', 0), Answer));
  LaunchTarget('values');
  AssertTrue('the program stops', NextStop(Stop));
  Refused('Count', 'many', 'no value');
  Refused('Flag', '2', 'no value');
  Refused('Letter', 'xyz', 'no value');
  Refused('Size', '256', 'no value');
  Refused('Size', '-1', 'no value');
  Refused('Colour', 'coPink', 'no value');
  Refused('Colours', '[coRed, coPink]', 'no value');
  Refused('NoSuchName', '1', 'NoSuchName');
  AssertEquals('nothing was changed', '1', Evaluated('Count'));
end;

procedure TDebugWorkerTests.PointersSetsAndBytesAreChanged;

  procedure Change(const AName, AValue: string);
  var
    Answer: TTyDebugResponse;
  begin
    AssertTrue(AName + ' is answered', FHarness.Ask(dbgSetValue,
      EncodeDebugAssignment(AName, AValue), Answer));
    AssertEquals(AName + ' := ' + AValue + ': ' + Answer.Reason,
      Ord(dbgOk), Ord(Answer.Outcome));
  end;

  procedure Refused(const AName, AValue: string);
  var
    Answer: TTyDebugResponse;
  begin
    AssertTrue(FHarness.Ask(dbgSetValue, EncodeDebugAssignment(AName,
      AValue), Answer));
    AssertEquals(AName + ' := ' + AValue + ' is refused',
      Ord(dbgProtocolError), Ord(Answer.Outcome));
  end;

var
  Answer: TTyDebugResponse;
  Shown: string;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Counter := Number', '', 0), Answer));
  LaunchTarget('odd');
  AssertTrue('the program stops', NextStop(Stop));
  Shown := Evaluated('Link');
  Change('Link', 'nil');
  AssertTrue('it points nowhere: ' + Evaluated('Link'),
    Evaluated('Link') <> Shown);
  Change('Link', Shown);
  AssertEquals('what is shown can be entered', Shown, Evaluated('Link'));
  Change('Link', 'Other');
  AssertEquals('another pointer', Evaluated('Other'), Evaluated('Link'));
  Refused('Link', 'nonsense');
  Change('Digits', '[1, 3..5]');
  Refused('Digits', '[1, 300]');
  Refused('Digits', '[one]');
  Change('Letters', '[''a''..''c'', '','']');
  Change('Mark', '#200');
  Refused('Mark', '#300');
  AssertTrue('the program ends', EndOfProgram);
  AssertEquals('the program saw all of them',
    'odd FALSE TRUE 5 TRUE FALSE TRUE 200 123', Trim(StringReplace(
    ReadTestFile(OutputPath), 'done', '', [])).Split([#13, #10])[0]);
end;

procedure TDebugWorkerTests.APackedFieldIsNotChanged;
var
  Answer: TTyDebugResponse;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgBreakpoints, BreakpointWith(
    'Counter := Number', '', 0), Answer));
  LaunchTarget('odd');
  AssertTrue('the program stops', NextStop(Stop));
  AssertTrue(FHarness.Ask(dbgSetValue, EncodeDebugAssignment(
    'Tight.Second', '9'), Answer));
  AssertEquals('it is refused', Ord(dbgProtocolError),
    Ord(Answer.Outcome));
  AssertTrue(Answer.Reason, Pos('cannot be changed', Answer.Reason) > 0);
  AssertTrue('the program ends', EndOfProgram);
  AssertTrue('its neighbours are as they were', Pos('109 123',
    ReadTestFile(OutputPath)) > 0);
end;

procedure TDebugWorkerTests.ALaunchToALineWithoutCodeTellsIt;
var
  Answer, Event: TTyDebugResponse;
begin
  StartAdapter;
  AssertTrue(FHarness.Ask(dbgRunTo, BreakpointWith('TPoint3 = record', '',
    0), Answer));
  LaunchTarget('values');
  AssertTrue(FHarness.NextEvent(Event));
  AssertEquals('it is told', Ord(dbeRunToFailed), Ord(Event.Event));
  AssertTrue(Event.Reason, Pos('no code', Event.Reason) > 0);
  repeat
    AssertTrue('the program runs on', FHarness.NextEvent(Event));
  until Event.Event = dbeExited;
end;

procedure TDebugWorkerTests.IgnoredExceptionsAndTheirDescendantsDoNotStop;
var
  Answer: TTyDebugResponse;
  Asked: TTyDebugExceptions;
  Stop: TTyDebugStop;
begin
  StartAdapter;
  Asked.Stop := True;
  Asked.Ignored := TStringArray.Create('ENothing', 'eabort');
  AssertTrue(FHarness.Ask(dbgExceptions, EncodeDebugExceptions(Asked),
    Answer));
  AssertEquals(Answer.Reason, Ord(dbgOk), Ord(Answer.Outcome));
  LaunchTarget('quiet');
  AssertTrue('the program stops', NextStop(Stop));
  AssertEquals('not on the descendant of EAbort, but on the next',
    'EConvertError: loud', Stop.ExceptionText);
  AssertTrue('then it ends', EndOfProgram);
end;

procedure TDebugWorkerTests.ExceptionsNeedNotStopAtAll;
var
  Answer, Event: TTyDebugResponse;
  Asked: TTyDebugExceptions;
begin
  StartAdapter;
  Asked := Default(TTyDebugExceptions);
  AssertTrue(FHarness.Ask(dbgExceptions, EncodeDebugExceptions(Asked),
    Answer));
  LaunchTarget('quiet');
  repeat
    AssertTrue('something happens', FHarness.NextEvent(Event));
  until Event.Event <> dbeBreakpoints;
  AssertEquals('the program runs to its end', Ord(dbeExited),
    Ord(Event.Event));
end;

initialization
  RegisterTest(TDebugWorkerTests);

finalization
  if DebuggeeFolder <> '' then
    RemoveDebuggeeFolder;

end.
