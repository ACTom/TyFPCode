unit test_process;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, fpcunit, testregistry,
  tyfpcode.core.process;

const
  DetachKillWaitMs = QWord(5000);

type
  TDetachProbeSession = class(TProcessSession)
  public
    function OwnedPid: DWord;
  end;

  TProcessSessionTests = class(TTestCase)
  private
    FTempDir: string;
    function CaptureStartFailure(const ASpec: TProcessSpec): string;
    function EmptySpec: TProcessSpec;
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
  end;

implementation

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

initialization
  RegisterTest(TProcessSessionTests);

end.
