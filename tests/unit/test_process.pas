unit test_process;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, fpcunit, testregistry,
  tyfpcode.core.process;

const
  DetachKillWaitMs = QWord(60000);

type
  TDetachProbeSession = class(TProcessSession)
  public
    procedure EndInput;
    function OwnedPid: DWord;
  end;

  TProcessSessionTests = class(TTestCase)
  private
    FPassed: UTF8String;
    FTempDir: string;
    procedure TakeChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    function CaptureStartFailure(const ASpec: TProcessSpec): string;
    function EchoSpec: TProcessSpec;
    function EmptySpec: TProcessSpec;
    function UnreadSpec: TProcessSpec;
    function SleeperSpec: TProcessSpec;
    function PidIsAlive(APid: DWord): Boolean;
    procedure KillPid(APid: DWord);
    function WaitForPidDeath(APid: DWord): Boolean;
  protected
    procedure SetUp; override;
  published
    procedure IdleSessionIgnoresPollAndStopRequests;
    procedure StartRejectsASpecWithoutAnExecutable;
    procedure StartReportsAnExecutableThatCannotBeLaunched;
    procedure CommandTextQuotesOnlyEntriesContainingSpaces;
    procedure IdleDetachChangesNothing;
    procedure DetachReleasesARunningChildWithoutTerminatingIt;
    procedure AliveProcessAnswersTrue;
    procedure DeadProcessAnswersFalse;
    procedure WritingToAChildThatDoesNotReadReturnsAtOnce;
    procedure WhatIsWrittenArrivesWholeAndInOrder;
    procedure APassingSessionHandsOnEveryByte;
    procedure EndingTheInputDeliversWhatWasWrittenFirst;
    procedure FreeingASessionWithUnreadInputIsPrompt;
    procedure DetachingWithUnreadInputIsPrompt;
  end;

implementation

const
  UnreadBytes = 4 * 1024 * 1024;
  PromptMs = QWord(1000);
  EchoDeadlineMs = QWord(60000);
  EchoedLines = 400;

procedure TDetachProbeSession.EndInput;
begin
  CloseOwnedInput;
end;

function TDetachProbeSession.OwnedPid: DWord;
begin
  Result := OwnedProcessId;
end;

procedure TProcessSessionTests.SetUp;
begin
  inherited SetUp;
  FTempDir := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ty fpcode process' + PathDelim;
end;

function TProcessSessionTests.UnreadSpec: TProcessSpec;
begin
  Result := SleeperSpec;
  Result.KeepInputOpen := True;
end;

function TProcessSessionTests.EchoSpec: TProcessSpec;
begin
  Result := EmptySpec;
  Result.Executable := SysUtils.GetEnvironmentVariable('SystemRoot') +
    '\System32\findstr.exe';
  SetLength(Result.Arguments, 1);
  Result.Arguments[0] := '^';
  Result.KeepInputOpen := True;
  Result.MaxBufferedBytes := UnreadBytes;
end;

function TProcessSessionTests.EmptySpec: TProcessSpec;
begin
  Result.Executable := '';
  SetLength(Result.Arguments, 0);
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := 0;
end;

function TProcessSessionTests.CaptureStartFailure(
  const ASpec: TProcessSpec): string;
var
  Session: TProcessSession;
begin
  Result := '';
  Session := TProcessSession.Create;
  try
    try
      Session.Start(ASpec);
    except
      on E: Exception do
        Result := E.ClassName + '|' + E.Message;
    end;
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.IdleSessionIgnoresPollAndStopRequests;
var
  Session: TProcessSession;
begin
  Session := TProcessSession.Create;
  try
    AssertFalse('a session without a process is not running', Session.Running);
    Session.Poll;
    Session.RequestStop;
    Session.Poll;
    AssertFalse('polling an idle session starts nothing', Session.Running);
    AssertEquals('an idle session has no exit code', 0, Session.ExitCode);
    AssertEquals('an idle session records no stop outcome',
      Ord(psoNone), Ord(Session.StopOutcome));
    AssertEquals('an idle session retained no output', '',
      string(Session.StdOutText));
    AssertEquals('an idle session retained no error output', '',
      string(Session.StdErrText));
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.StartRejectsASpecWithoutAnExecutable;
var
  Spec: TProcessSpec;
begin
  Spec := EmptySpec;
  AssertEquals('starting without an executable is rejected',
    'ETyProcessError|Cannot start a process without an executable',
    CaptureStartFailure(Spec));
end;

procedure TProcessSessionTests.StartReportsAnExecutableThatCannotBeLaunched;
var
  Failure, MissingExecutable: string;
  Spec: TProcessSpec;
begin
  MissingExecutable := FTempDir + 'no such tool.exe';
  Spec := EmptySpec;
  Spec.Executable := MissingExecutable;
  Failure := CaptureStartFailure(Spec);
  AssertTrue('the failure is typed: ' + Failure,
    Pos('ETyProcessError|', Failure) = 1);
  AssertTrue('the failure explains that the process did not start: ' + Failure,
    Pos('Could not start process ', Failure) > 0);
  AssertTrue('the failure names the executable: ' + Failure,
    Pos(MissingExecutable, Failure) > 0);
end;

procedure TProcessSessionTests.CommandTextQuotesOnlyEntriesContainingSpaces;
var
  Spec: TProcessSpec;
begin
  Spec := EmptySpec;
  Spec.Executable := 'C:\ty tools\fpc.exe';
  SetLength(Spec.Arguments, 3);
  Spec.Arguments[0] := '-B';
  Spec.Arguments[1] := '-FEC:\ty out\artifacts';
  Spec.Arguments[2] := 'C:\src\main.lpr';
  AssertEquals('presentation quotes spaced entries only',
    '"C:\ty tools\fpc.exe" -B "-FEC:\ty out\artifacts" C:\src\main.lpr',
    FormatProcessCommand(Spec));
end;

function TProcessSessionTests.SleeperSpec: TProcessSpec;
begin
  Result.Executable := ParamStr(0);
  SetLength(Result.Arguments, 1);
  Result.Arguments[0] := '--ty-tree-sleeper';
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := 0;
  Result.KeepInputOpen := False;
end;

function TProcessSessionTests.PidIsAlive(APid: DWord): Boolean;
var
  ExitCode: DWord;
  Handle: THandle;
begin
  Result := False;
  if APid = 0 then
    Exit;
  Handle := Windows.OpenProcess(PROCESS_QUERY_INFORMATION, False, APid);
  if Handle = 0 then
    Exit;
  try
    Result := Windows.GetExitCodeProcess(Handle, ExitCode) and
      (ExitCode = STILL_ACTIVE);
  finally
    Windows.CloseHandle(Handle);
  end;
end;

procedure TProcessSessionTests.KillPid(APid: DWord);
var
  Handle: THandle;
begin
  if APid = 0 then
    Exit;
  Handle := Windows.OpenProcess(PROCESS_TERMINATE, False, APid);
  if Handle = 0 then
    Exit;
  try
    Windows.TerminateProcess(Handle, 99);
  finally
    Windows.CloseHandle(Handle);
  end;
end;

function TProcessSessionTests.WaitForPidDeath(APid: DWord): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + DetachKillWaitMs;
  repeat
    if not PidIsAlive(APid) then
      Exit(True);
    Sleep(50);
  until GetTickCount64 >= Deadline;
  Result := not PidIsAlive(APid);
end;

procedure TProcessSessionTests.IdleDetachChangesNothing;
var
  Session: TProcessSession;
begin
  Session := TProcessSession.Create;
  try
    Session.Detach;
    Session.Detach;
    AssertFalse('detaching an idle session starts nothing',
      Session.Running);
    AssertEquals('an idle detach records no stop', Ord(psoNone),
      Ord(Session.StopOutcome));
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.DetachReleasesARunningChildWithoutTerminatingIt;
var
  ChildPid: DWord;
  Session: TDetachProbeSession;
begin
  Session := TDetachProbeSession.Create;
  try
    Session.Start(SleeperSpec);
    AssertTrue('the sleeper is running', Session.Running);
    ChildPid := Session.OwnedPid;
    AssertTrue('the sleeper owns a process', ChildPid <> 0);
    Session.Detach;
    AssertFalse('a detached session owns no process', Session.Running);
    AssertEquals('a detached session records no stop', Ord(psoNone),
      Ord(Session.StopOutcome));
    AssertTrue('detaching never terminates the child',
      PidIsAlive(ChildPid));
  finally
    Session.Free;
  end;
  try
    AssertTrue('the child outlives the freed session',
      PidIsAlive(ChildPid));
  finally
    KillPid(ChildPid);
    AssertTrue('the helper is reaped', WaitForPidDeath(ChildPid));
  end;
end;

procedure TProcessSessionTests.AliveProcessAnswersTrue;
var
  ChildPid: DWord;
  Session: TDetachProbeSession;
begin
  AssertTrue('the own process is alive', CheckProcessAlive(GetProcessID));
  Session := TDetachProbeSession.Create;
  try
    Session.Start(SleeperSpec);
    AssertTrue('the sleeper is running', Session.Running);
    ChildPid := Session.OwnedPid;
    AssertTrue('the sleeper owns a process', ChildPid <> 0);
    AssertTrue('a running child verifies alive',
      CheckProcessAlive(ChildPid));
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.DeadProcessAnswersFalse;
var
  ChildPid: DWord;
  Session: TDetachProbeSession;
begin
  AssertFalse('pid zero never verifies alive', CheckProcessAlive(0));
  AssertFalse('pid one never verifies alive', CheckProcessAlive(1));
  Session := TDetachProbeSession.Create;
  try
    Session.Start(SleeperSpec);
    ChildPid := Session.OwnedPid;
    AssertTrue('the sleeper owns a process', ChildPid <> 0);
  finally
    Session.Free;
  end;
  KillPid(ChildPid);
  AssertTrue('the helper is reaped', WaitForPidDeath(ChildPid));
  AssertFalse('a reaped child verifies dead',
    CheckProcessAlive(ChildPid));
end;

procedure TProcessSessionTests.WritingToAChildThatDoesNotReadReturnsAtOnce;
var
  Began: QWord;
  Session: TProcessSession;
begin
  Session := TProcessSession.Create;
  try
    Session.Start(UnreadSpec);
    Began := GetTickCount64;
    Session.WriteLine(StringOfChar('x', UnreadBytes));
    Session.WriteBytes(StringOfChar('y', UnreadBytes));
    AssertTrue('writing more than the pipe holds does not wait for the ' +
      'child', GetTickCount64 - Began < PromptMs);
    AssertTrue('and the child still runs', Session.Running);
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.WhatIsWrittenArrivesWholeAndInOrder;
var
  Deadline: QWord;
  Expected: string;
  Index: Integer;
  Line: string;
  Session: TDetachProbeSession;
begin
  Expected := '';
  Session := TDetachProbeSession.Create;
  try
    Session.Start(EchoSpec);
    for Index := 1 to EchoedLines do
    begin
      Line := IntToStr(Index) + StringOfChar('z', 1500);
      Expected := Expected + Line + #10;
      Session.WriteLine(Line);
    end;
    Session.EndInput;
    Deadline := GetTickCount64 + EchoDeadlineMs;
    while Session.Running and (GetTickCount64 < Deadline) do
    begin
      Session.Poll;
      Sleep(1);
    end;
    AssertFalse('the echo ends with its input', Session.Running);
    AssertEquals('every byte came back',
      Length(Expected), Length(StringReplace(string(Session.StdOutText), #13,
      '', [rfReplaceAll])));
    AssertTrue('in the order it was written', Expected =
      StringReplace(string(Session.StdOutText), #13, '', [rfReplaceAll]));
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.TakeChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if not AIsStdErr then
    FPassed := FPassed + AText;
end;

procedure TProcessSessionTests.APassingSessionHandsOnEveryByte;
const
  LineBytes = 200;
var
  Deadline: QWord;
  Expected, Line: UTF8String;
  Index: Integer;
  Session: TDetachProbeSession;
  Spec: TProcessSpec;
begin
  FPassed := '';
  Expected := '';
  Spec := EchoSpec;
  Spec.MaxBufferedBytes := ProcessPassesOutput;
  Session := TDetachProbeSession.Create;
  try
    Session.OnChunk := @TakeChunk;
    Session.Start(Spec);
    for Index := 1 to 3 * Integer(ProcessRetentionDefaultBytes) div LineBytes do
    begin
      Line := Format('%.8d', [Index]) + StringOfChar('x', LineBytes - 10);
      Expected := Expected + Line + #13#10;
      Session.WriteLine(Line + #13);
    end;
    Session.EndInput;
    Deadline := GetTickCount64 + EchoDeadlineMs;
    while Session.Running and (GetTickCount64 < Deadline) do
    begin
      Session.Poll;
      Sleep(1);
    end;
    AssertEquals('every byte arrives', Length(Expected), Length(FPassed));
    AssertTrue('and nothing of ours stands between them',
      FPassed = Expected);
    AssertEquals('nothing is kept beside it', '',
      string(Session.StdOutText));
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.EndingTheInputDeliversWhatWasWrittenFirst;
var
  Deadline: QWord;
  Session: TDetachProbeSession;
begin
  Session := TDetachProbeSession.Create;
  try
    Session.Start(EchoSpec);
    Session.WriteLine('last words');
    Session.EndInput;
    Deadline := GetTickCount64 + EchoDeadlineMs;
    while Session.Running and (GetTickCount64 < Deadline) do
    begin
      Session.Poll;
      Sleep(1);
    end;
    AssertFalse('the echo ends with its input', Session.Running);
    AssertEquals('the line written before the end arrives', 'last words',
      Trim(string(Session.StdOutText)));
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.FreeingASessionWithUnreadInputIsPrompt;
var
  Began: QWord;
  Session: TProcessSession;
begin
  Session := TProcessSession.Create;
  try
    Session.Start(UnreadSpec);
    Session.WriteLine(StringOfChar('x', UnreadBytes));
    Sleep(50);
    Began := GetTickCount64;
  finally
    Session.Free;
  end;
  AssertTrue('freeing does not wait for the child to read',
    GetTickCount64 - Began < PromptMs);
end;

procedure TProcessSessionTests.DetachingWithUnreadInputIsPrompt;
var
  Began: QWord;
  ChildPid: DWord;
  Session: TDetachProbeSession;
begin
  Session := TDetachProbeSession.Create;
  try
    Session.Start(UnreadSpec);
    ChildPid := Session.OwnedPid;
    Session.WriteLine(StringOfChar('x', UnreadBytes));
    Sleep(50);
    Began := GetTickCount64;
    Session.Detach;
    AssertTrue('detaching does not wait for the child to read',
      GetTickCount64 - Began < PromptMs);
    AssertTrue('and leaves it running', PidIsAlive(ChildPid));
  finally
    Session.Free;
    KillPid(ChildPid);
  end;
  AssertTrue('the helper is reaped', WaitForPidDeath(ChildPid));
end;

initialization
  RegisterTest(TProcessSessionTests);

end.
