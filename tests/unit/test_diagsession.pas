unit test_diagsession;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.diag.session;

type
  TDiagSessionTests = class(TTestCase)
  published
    procedure LaunchReachesCompletedWithEventsKept;
    procedure AttachStopKeepsTargetAlive;
    procedure CollectorCrashKeepsPartialData;
    procedure TargetExitNeverImpliesCollectorSuccess;
  end;

implementation

procedure TDiagSessionTests.LaunchReachesCompletedWithEventsKept;
var
  Session: TTyDiagSession;
begin
  Session := TTyDiagSession.Create('diag-1', ddmLaunch);
  try
    Session.BeginValidating;
    Session.BeginPreparing;
    Session.StartRunning;
    Session.NoteEvent('collector started for diag-1');
    Session.BeginFinalizing;
    Session.BeginAnalyzing;
    Session.Complete;
    AssertTrue('a launched session completes',
      Session.State = ddsCompleted);
    AssertEquals('completed sessions keep every event', 1,
      Session.EventCount);
  finally
    Session.Free;
  end;
end;

procedure TDiagSessionTests.AttachStopKeepsTargetAlive;
var
  Reason: string;
  Session: TTyDiagSession;
begin
  Session := TTyDiagSession.Create('diag-2', ddmAttach);
  try
    Session.BeginValidating;
    Session.BeginPreparing;
    Session.StartRunning;
    AssertTrue('attach stop keeps the target alive',
      Session.StopCollection(Reason));
    AssertTrue('the stop names the alive target',
      Pos('alive', Reason) > 0);
    AssertTrue('attach stop never kills by default',
      Session.TargetAlive);
  finally
    Session.Free;
  end;
end;

procedure TDiagSessionTests.CollectorCrashKeepsPartialData;
var
  Session: TTyDiagSession;
begin
  Session := TTyDiagSession.Create('diag-3', ddmLaunch);
  try
    Session.BeginValidating;
    Session.BeginPreparing;
    Session.StartRunning;
    Session.NoteEvent('sample batch 1');
    Session.FailCollector('the collector exited during sampling');
    AssertTrue('a crashed collector enters failed',
      Session.State = ddsFailed);
    AssertEquals('failed sessions keep partial events', 1,
      Session.EventCount);
    AssertTrue('the collector crash is named',
      Pos('collector', Session.LastReason) > 0);
  finally
    Session.Free;
  end;
end;

procedure TDiagSessionTests.TargetExitNeverImpliesCollectorSuccess;
var
  Session: TTyDiagSession;
begin
  Session := TTyDiagSession.Create('diag-4', ddmLaunch);
  try
    Session.BeginValidating;
    Session.BeginPreparing;
    Session.StartRunning;
    Session.NoteTargetExit(0);
    AssertFalse('target exit never finalizes the collector',
      Session.CollectorFinalized);
    AssertTrue('the session still runs after target exit',
      Session.State = ddsRunning);
  finally
    Session.Free;
  end;
end;

initialization
  RegisterTest(TDiagSessionTests);

end.
