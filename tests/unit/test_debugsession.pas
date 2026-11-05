unit test_debugsession;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.session;

type
  TDebugSessionTests = class(TTestCase)
  private
    function NewRunningSession(const ASessionId: string): TTyDebugSession;
  published
    procedure StopBumpsEpochAndRetiresOldHandles;
    procedure LateResultFromPriorEpochDiscards;
    procedure AdapterCrashKeepsEventsWithFateNamed;
    procedure SecondSessionNeverRepaintsFirst;
  end;

implementation

function TDebugSessionTests.NewRunningSession(
  const ASessionId: string): TTyDebugSession;
begin
  Result := TTyDebugSession.Create(ASessionId);
  Result.BeginInitialize;
  Result.BeginConfigure;
  Result.StartRunning;
end;

procedure TDebugSessionTests.StopBumpsEpochAndRetiresOldHandles;
var
  Session: TTyDebugSession;
begin
  Session := NewRunningSession('session-1');
  try
    AssertEquals('a running session starts on epoch zero', Int64(0),
      Session.StopEpoch);
    Session.EnterStopped(13, 101);
    AssertEquals('the first stop bumps the epoch', Int64(1),
      Session.StopEpoch);
    AssertTrue('the session reports stopped',
      Session.State = dbgsStopped);
    AssertFalse('the old handle retires',
      Session.HandleIsCurrent(0));
    AssertTrue('the fresh handle stays current',
      Session.HandleIsCurrent(1));
    Session.ContinueRunning;
    Session.EnterStopped(13, 102);
    AssertEquals('the second stop bumps again', Int64(2),
      Session.StopEpoch);
    AssertFalse('the first stop handle stays retired',
      Session.HandleIsCurrent(1));
    AssertTrue('the second stop handle stays current',
      Session.HandleIsCurrent(2));
  finally
    Session.Free;
  end;
end;

procedure TDebugSessionTests.LateResultFromPriorEpochDiscards;
var
  Reason: string;
  Session: TTyDebugSession;
begin
  Session := NewRunningSession('session-1');
  try
    Session.EnterStopped(13, 101);
    Session.ContinueRunning;
    Session.EnterStopped(13, 102);
    AssertFalse('a late result from the prior epoch discards',
      Session.TryAcceptResult('session-1', 1, Reason));
    AssertTrue('the refusal names StopEpoch',
      Pos('StopEpoch', Reason) > 0);
    AssertTrue('a fresh result from the current epoch accepts',
      Session.TryAcceptResult('session-1', 2, Reason));
  finally
    Session.Free;
  end;
end;

procedure TDebugSessionTests.AdapterCrashKeepsEventsWithFateNamed;
var
  Session: TTyDebugSession;
begin
  Session := NewRunningSession('session-9');
  try
    Session.NoteEvent('adapter started for session-9');
    Session.NoteEvent('breakpoint configured on main.pas');
    Session.Fail('the adapter exited during launch', dbgfExited);
    AssertTrue('a crashed adapter enters failed',
      Session.State = dbgsFailed);
    AssertEquals('failed sessions keep every event', 2,
      Session.EventCount);
    AssertTrue('the first event survives the crash',
      Pos('adapter started', Session.EventText(0)) > 0);
    AssertTrue('the debuggee fate names the exit',
      Session.Fate = dbgfExited);
    AssertTrue('the failure reason survives',
      Pos('exited', Session.LastReason) > 0);
    AssertEquals('the session identity survives the crash', 'session-9',
      Session.SessionId);
  finally
    Session.Free;
  end;
end;

procedure TDebugSessionTests.SecondSessionNeverRepaintsFirst;
var
  First, Second: TTyDebugSession;
  Manager: TTyDebugSessionManager;
begin
  Manager := TTyDebugSessionManager.Create;
  try
    First := Manager.CreateSession('session-1');
    First.BeginInitialize;
    First.BeginConfigure;
    First.StartRunning;
    First.EnterStopped(11, 201);
    First.SelectFrame(201);
    Second := Manager.CreateSession('session-2');
    Second.BeginInitialize;
    Second.BeginConfigure;
    Second.StartRunning;
    Second.EnterStopped(29, 209);
    Second.SelectFrame(209);
    AssertTrue('the second session activates',
      Manager.SetActive('session-2'));
    AssertEquals('the active session is the second one', 'session-2',
      Manager.Active.SessionId);
    AssertEquals('the first session keeps its stopped thread', Int64(11),
      First.StoppedThread);
    AssertEquals('the first session keeps its frame', Int64(201),
      First.SelectedFrame);
    AssertEquals('the second session keeps its own thread', Int64(29),
      Second.StoppedThread);
    AssertTrue('the first session reactivates',
      Manager.SetActive('session-1'));
    AssertEquals('the reactivated session answers selection', 'session-1',
      Manager.Active.SessionId);
    AssertEquals('the reactivated frame survives', Int64(201),
      Manager.Active.SelectedFrame);
  finally
    Manager.Free;
  end;
end;

initialization
  RegisterTest(TDebugSessionTests);

end.
