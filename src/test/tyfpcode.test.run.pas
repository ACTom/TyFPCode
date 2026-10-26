unit tyfpcode.test.run;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyTestRunState = (trsNotRun, trsQueued, trsRunning, trsPassed, trsFailed,
    trsError, trsSkipped, trsCancelled, trsTimeout);

  TTyTestRunEntry = record
    TestName: string;
    State: TTyTestRunState;
  end;

  TTyTestRunManager = class
  private
    FTests: array of TTyTestRunEntry;
    function IndexOf(const ATest: string): Integer;
  public
    procedure AddTest(const ATest: string);
    procedure StartAll;
    procedure CompleteTest(const ATest: string; AState: TTyTestRunState);
    procedure TimeoutTest(const ATest: string);
    procedure Cancel;
    procedure RerunFailed;
    function StateOf(const ATest: string): TTyTestRunState;
    function CompletedCount: Integer;
    function RunningCount: Integer;
    function TestCount: Integer;
  end;

function TestRunStateName(AState: TTyTestRunState): string;

implementation

function TestRunStateName(AState: TTyTestRunState): string;
begin
  case AState of
    trsNotRun: Result := 'not-run';
    trsQueued: Result := 'queued';
    trsRunning: Result := 'running';
    trsPassed: Result := 'passed';
    trsFailed: Result := 'failed';
    trsError: Result := 'error';
    trsSkipped: Result := 'skipped';
    trsCancelled: Result := 'cancelled';
    trsTimeout: Result := 'timeout';
  end;
end;

function TTyTestRunManager.IndexOf(const ATest: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTests) do
    if FTests[Index].TestName = ATest then
      Exit(Index);
  Result := -1;
end;

procedure TTyTestRunManager.AddTest(const ATest: string);
var
  Slot: Integer;
begin
  if IndexOf(ATest) >= 0 then
    Exit;
  Slot := Length(FTests);
  SetLength(FTests, Slot + 1);
  FTests[Slot].TestName := ATest;
  FTests[Slot].State := trsNotRun;
end;

procedure TTyTestRunManager.StartAll;
var
  Index: Integer;
begin
  for Index := 0 to High(FTests) do
    if FTests[Index].State = trsNotRun then
      FTests[Index].State := trsRunning;
end;

procedure TTyTestRunManager.CompleteTest(const ATest: string;
  AState: TTyTestRunState);
var
  At: Integer;
begin
  At := IndexOf(ATest);
  if At < 0 then
    Exit;
  FTests[At].State := AState;
end;

procedure TTyTestRunManager.TimeoutTest(const ATest: string);
begin
  CompleteTest(ATest, trsTimeout);
end;

procedure TTyTestRunManager.Cancel;
var
  Index: Integer;
begin
  for Index := 0 to High(FTests) do
    if FTests[Index].State in [trsRunning, trsQueued] then
      FTests[Index].State := trsCancelled;
end;

procedure TTyTestRunManager.RerunFailed;
var
  Index: Integer;
begin
  for Index := 0 to High(FTests) do
    if FTests[Index].State = trsFailed then
      FTests[Index].State := trsRunning;
end;

function TTyTestRunManager.StateOf(const ATest: string): TTyTestRunState;
var
  At: Integer;
begin
  At := IndexOf(ATest);
  if At < 0 then
    Exit(trsNotRun);
  Result := FTests[At].State;
end;

function TTyTestRunManager.CompletedCount: Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FTests) do
    if FTests[Index].State in [trsPassed, trsFailed, trsError, trsTimeout] then
      Inc(Result);
end;

function TTyTestRunManager.RunningCount: Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FTests) do
    if FTests[Index].State = trsRunning then
      Inc(Result);
end;

function TTyTestRunManager.TestCount: Integer;
begin
  Result := Length(FTests);
end;

end.
