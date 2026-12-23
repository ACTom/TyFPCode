unit test_processtree;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, fpcunit, testregistry,
  tyfpcode.core.process, test_support;

const
  TreeHelperMidDelayMs = 1200;
  TreePidWaitMs = QWord(60000);
  TreeStopWaitMs = QWord(60000);
  TreeKillWaitMs = QWord(60000);
  TreeFloodBytes = 524288;
  TreeFloodRetentionBytes = SizeUInt(32768);
  TreeUnverifiablePid = DWord(424242);

type
  TProcessTreeTests = class(TTestCase)
  private
    FTempDir: string;
    function MidSpec(const APidFile: string): TProcessSpec;
    function SleeperSpec: TProcessSpec;
    function FloodSpec: TProcessSpec;
    function WaitForWorkerPid(const APidFile: string;
      out APid: DWord): Boolean;
    function PidIsAlive(APid: DWord): Boolean;
    procedure KillPid(APid: DWord);
    function WaitForPidDeath(APid: DWord): Boolean;
    function WaitForSettled(ASession: TTyProcessTreeSession): Boolean;
    procedure UseFastPolicy(ASession: TTyProcessTreeSession);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TreeKillReapsAGrandchildThatOutlivedItsParent;
    procedure ARunnerOfTheTreeFactoryTakesTheTreeAlong;
    procedure ADetachedTreeLivesOn;
    procedure EscalationInterruptsBeforeItTerminates;
    procedure HungChildYieldsADeadlineExceededReportNamingTheSurvivor;
    procedure FloodingChildStaysWithinTheRetentionCap;
    procedure UnverifiableDescendantIsReportedWithItsReason;
    procedure RequestStopOnAnExitedChildSettlesAtOnce;
  end;

  THungTreeSession = class(TTyProcessTreeSession)
  protected
    procedure RequestGracefulClose; override;
    procedure TerminateOwnedTree; override;
  end;

  TUnverifiableTreeSession = class(THungTreeSession)
  private
    FUnverifiablePid: DWord;
  protected
    function CheckDescendantAlive(APid: DWord;
      out AVerifiable: Boolean): Boolean; override;
  public
    property UnverifiablePid: DWord read FUnverifiablePid
      write FUnverifiablePid;
  end;

implementation

procedure THungTreeSession.RequestGracefulClose;
begin
end;

procedure THungTreeSession.TerminateOwnedTree;
begin
end;

function TUnverifiableTreeSession.CheckDescendantAlive(APid: DWord;
  out AVerifiable: Boolean): Boolean;
begin
  if APid = FUnverifiablePid then
  begin
    AVerifiable := False;
    Result := True;
    Exit;
  end;
  Result := inherited CheckDescendantAlive(APid, AVerifiable);
end;

procedure TProcessTreeTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode proctree ');
end;

procedure TProcessTreeTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the proctree temp directory is removed; a surviving entry ' +
    'means a helper still owns it: ' + FailedPath, Removed);
end;

function TProcessTreeTests.MidSpec(const APidFile: string): TProcessSpec;
begin
  Result.Executable := ParamStr(0);
  SetLength(Result.Arguments, 3);
  Result.Arguments[0] := '--ty-tree-mid';
  Result.Arguments[1] := APidFile;
  Result.Arguments[2] := IntToStr(TreeHelperMidDelayMs);
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := 0;
  Result.KeepInputOpen := False;
end;

function TProcessTreeTests.SleeperSpec: TProcessSpec;
begin
  Result.Executable := ParamStr(0);
  SetLength(Result.Arguments, 1);
  Result.Arguments[0] := '--ty-tree-sleeper';
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := 0;
  Result.KeepInputOpen := True;
end;

function TProcessTreeTests.FloodSpec: TProcessSpec;
begin
  Result.Executable := ParamStr(0);
  SetLength(Result.Arguments, 2);
  Result.Arguments[0] := '--ty-tree-flood';
  Result.Arguments[1] := IntToStr(TreeFloodBytes);
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := TreeFloodRetentionBytes;
  Result.KeepInputOpen := False;
end;

function TProcessTreeTests.WaitForWorkerPid(const APidFile: string;
  out APid: DWord): Boolean;
var
  Deadline: QWord;
  Lines: TStringList;
  Value: QWord;
begin
  APid := 0;
  Deadline := GetTickCount64 + TreePidWaitMs;
  repeat
    if FileExists(APidFile) then
    begin
      Lines := TStringList.Create;
      try
        try
          Lines.LoadFromFile(APidFile);
        except
          on EStreamError do
            Lines.Clear;
        end;
        if (Lines.Count > 0) and TryStrToQWord(Trim(Lines[0]), Value) and
          (Value <= High(DWord)) and (Value > 0) then
        begin
          APid := DWord(Value);
          Exit(True);
        end;
      finally
        Lines.Free;
      end;
    end;
    Sleep(5);
  until GetTickCount64 >= Deadline;
  Result := False;
end;

function TProcessTreeTests.PidIsAlive(APid: DWord): Boolean;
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

procedure TProcessTreeTests.KillPid(APid: DWord);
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

function TProcessTreeTests.WaitForPidDeath(APid: DWord): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + TreeKillWaitMs;
  repeat
    if not PidIsAlive(APid) then
      Exit(True);
    Sleep(50);
  until GetTickCount64 >= Deadline;
  Result := not PidIsAlive(APid);
end;

function TProcessTreeTests.WaitForSettled(
  ASession: TTyProcessTreeSession): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + TreeStopWaitMs;
  repeat
    ASession.Poll;
    if ASession.StopSettled then
      Exit(True);
    Sleep(10);
  until GetTickCount64 >= Deadline;
  Result := ASession.StopSettled;
end;

procedure TProcessTreeTests.UseFastPolicy(ASession: TTyProcessTreeSession);
begin
  ASession.InterruptDeadlineMs := 150;
  ASession.GracefulDeadlineMs := 150;
  ASession.TreeDeadlineMs := 250;
end;

function JoinTreeLog(const ALog: TTyTreeEscalationLog): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(ALog) do
    Result := Result + '[' + ALog[I] + ']';
end;

procedure TProcessTreeTests.TreeKillReapsAGrandchildThatOutlivedItsParent;
var
  MidDeadline: QWord;
  PidFile: string;
  Session: TTyProcessTreeSession;
  WorkerPid: DWord;
begin
  PidFile := IncludeTrailingPathDelimiter(FTempDir) + 'worker.pid';
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(MidSpec(PidFile));
    AssertTrue('the owned child joins a Job Object at spawn',
      Session.JobOwned);
    AssertTrue('the mid helper publishes its grandchild pid',
      WaitForWorkerPid(PidFile, WorkerPid));
    MidDeadline := GetTickCount64 + TreeKillWaitMs;
    while Session.Running and (GetTickCount64 < MidDeadline) do
      Session.Poll;
    AssertFalse('the mid helper exits while its grandchild lives',
      Session.Running);
    AssertTrue('the grandchild outlives its parent', PidIsAlive(WorkerPid));
  finally
    Session.Free;
  end;
  try
    AssertTrue('closing the tree reaps the outliving grandchild; ' +
      'worker pid=' + IntToStr(WorkerPid), WaitForPidDeath(WorkerPid));
  finally
    KillPid(WorkerPid);
  end;
end;

procedure TProcessTreeTests.ARunnerOfTheTreeFactoryTakesTheTreeAlong;
var
  Factory: ITyProcessFactory;
  PidFile: string;
  Runner: ITyProcessRunner;
  WorkerPid: DWord;
begin
  PidFile := IncludeTrailingPathDelimiter(FTempDir) + 'worker.pid';
  Factory := TTyProcessTreeFactory.Create;
  Runner := Factory.CreateRunner;
  Runner.Start(MidSpec(PidFile));
  AssertTrue('the grandchild starts', WaitForWorkerPid(PidFile, WorkerPid));
  AssertTrue('and lives', PidIsAlive(WorkerPid));
  Runner := nil;
  try
    AssertTrue('letting the runner go ends it',
      WaitForPidDeath(WorkerPid));
  finally
    KillPid(WorkerPid);
  end;
end;

procedure TProcessTreeTests.ADetachedTreeLivesOn;
var
  Factory: ITyProcessFactory;
  PidFile: string;
  Runner: ITyProcessRunner;
  Spec: TProcessSpec;
  WorkerPid: DWord;
begin
  PidFile := IncludeTrailingPathDelimiter(FTempDir) + 'worker.pid';
  Factory := TTyProcessTreeFactory.Create;
  Runner := Factory.CreateRunner;
  Spec := MidSpec(PidFile);
  Runner.Start(Spec);
  Runner.Detach;
  Runner := nil;
  try
    AssertTrue('what was let go goes on and starts its own',
      WaitForWorkerPid(PidFile, WorkerPid));
    Sleep(300);
    AssertTrue('which lives', PidIsAlive(WorkerPid));
  finally
    KillPid(WorkerPid);
  end;
end;

procedure TProcessTreeTests.EscalationInterruptsBeforeItTerminates;
var
  Log: TTyTreeEscalationLog;
  Session: TTyProcessTreeSession;
  TerminateAt: Integer;
  I: Integer;
begin
  Session := TTyProcessTreeSession.Create;
  try
    UseFastPolicy(Session);
    Session.Start(SleeperSpec);
    AssertTrue('the owned child joins a Job Object at spawn',
      Session.JobOwned);
    Session.RequestStop;
    AssertTrue('a sleeping child stops through escalation',
      WaitForSettled(Session));
    AssertEquals('a stopped child reports no stop pending',
      Ord(psoStopped), Ord(Session.StopOutcome));
    AssertEquals('a stopped tree names no survivors', 0,
      Length(Session.EscalationReport.Survivors));
    AssertEquals('a stopped tree formats an empty report', '',
      Session.ReportText);
    Log := Session.EscalationLog;
    AssertTrue('escalation performs at least interrupt and terminate',
      Length(Log) >= 2);
    AssertEquals('escalation starts with interrupt', 'interrupt', Log[0]);
    TerminateAt := -1;
    for I := 1 to High(Log) do
      if (Log[I] = 'graceful-close') or (Log[I] = 'tree-terminate') then
        TerminateAt := I;
    AssertTrue('a terminate step follows the interrupt', TerminateAt > 0);
  finally
    Session.Free;
  end;
end;

procedure TProcessTreeTests.HungChildYieldsADeadlineExceededReportNamingTheSurvivor;
var
  ChildPid: DWord;
  Log: TTyTreeEscalationLog;
  Report: TTyTreeEscalationReport;
  Session: THungTreeSession;
begin
  Session := THungTreeSession.Create;
  try
    UseFastPolicy(Session);
    Session.Start(SleeperSpec);
    AssertTrue('the owned child joins a Job Object at spawn',
      Session.JobOwned);
    Session.RequestStop;
    AssertTrue('a hung child settles through escalation',
      WaitForSettled(Session));
    AssertEquals('a hung child exceeds its tree deadline',
      Ord(psoDeadlineExceeded), Ord(Session.StopOutcome));
    Report := Session.EscalationReport;
    AssertEquals('a hung child names exactly its survivor', 1,
      Length(Report.Survivors));
    AssertTrue('the survivor is the owned child; survivor=' +
      IntToStr(Report.Survivors[0].ProcessId) + ' child=' +
      IntToStr(Session.ProcessId),
      Report.Survivors[0].ProcessId = Session.ProcessId);
    AssertEquals('the survivor carries the deadline reason',
      'deadline-exceeded', Report.Survivors[0].Reason);
    AssertTrue('the report names the survivor pid; ' + Session.ReportText,
      Pos('ORPHAN-PID=' + IntToStr(Session.ProcessId),
      Session.ReportText) > 0);
    AssertTrue('the report carries the deadline reason; ' +
      Session.ReportText,
      Pos('deadline-exceeded', Session.ReportText) > 0);
    Log := Session.EscalationLog;
    AssertEquals('a hung child runs the full ladder; log=' + JoinTreeLog(Log),
      3, Length(Log));
    AssertEquals('the ladder starts with interrupt', 'interrupt', Log[0]);
    AssertEquals('grace follows interrupt', 'graceful-close', Log[1]);
    AssertEquals('tree kill closes the ladder', 'tree-terminate', Log[2]);
    ChildPid := Session.ProcessId;
  finally
    Session.Free;
  end;
  AssertTrue('no sleeper survives its session',
    WaitForPidDeath(ChildPid));
end;

procedure TProcessTreeTests.FloodingChildStaysWithinTheRetentionCap;
var
  Deadline: QWord;
  Session: TTyProcessTreeSession;
begin
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(FloodSpec);
    Deadline := GetTickCount64 + TreeStopWaitMs;
    while Session.Running and (GetTickCount64 < Deadline) do
      Session.Poll;
    AssertFalse('a flooding child exits once drained', Session.Running);
    AssertTrue('a flooding child overflows the retention cap',
      Session.StdOutTruncated);
    AssertTrue('retained output stays within the cap; retained=' +
      IntToStr(Length(Session.StdOutText)),
      SizeUInt(Length(Session.StdOutText)) <= TreeFloodRetentionBytes);
  finally
    Session.Free;
  end;
end;

procedure TProcessTreeTests.UnverifiableDescendantIsReportedWithItsReason;
var
  Report: TTyTreeEscalationReport;
  Session: TUnverifiableTreeSession;
begin
  Session := TUnverifiableTreeSession.Create;
  try
    UseFastPolicy(Session);
    Session.UnverifiablePid := TreeUnverifiablePid;
    Session.Start(SleeperSpec);
    Session.NoteDescendant(TreeUnverifiablePid, 'silent-breakaway');
    Session.RequestStop;
    AssertTrue('escalation settles past an unverifiable descendant',
      WaitForSettled(Session));
    Report := Session.EscalationReport;
    AssertEquals('an unverifiable descendant is not dropped', 2,
      Length(Report.Survivors));
    AssertEquals('the owned child keeps its deadline reason',
      'deadline-exceeded', Report.Survivors[0].Reason);
    AssertTrue('the unverifiable pid is reported; survivor=' +
      IntToStr(Report.Survivors[1].ProcessId),
      Report.Survivors[1].ProcessId = TreeUnverifiablePid);
    AssertEquals('an unverifiable descendant carries its reason',
      'unverifiable', Report.Survivors[1].Reason);
    AssertTrue('the report names the unverifiable pid; ' +
      Session.ReportText,
      Pos('ORPHAN-PID=' + IntToStr(TreeUnverifiablePid),
      Session.ReportText) > 0);
  finally
    Session.Free;
  end;
end;

procedure TProcessTreeTests.RequestStopOnAnExitedChildSettlesAtOnce;
var
  Deadline: QWord;
  Session: TTyProcessTreeSession;
begin
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(FloodSpec);
    Deadline := GetTickCount64 + TreeStopWaitMs;
    while Session.Running and (GetTickCount64 < Deadline) do
      Session.Poll;
    AssertFalse('the flooding child exits on its own', Session.Running);
    Session.RequestStop;
    Session.Poll;
    AssertTrue('stopping an exited child settles without a ladder',
      Session.StopSettled);
    AssertEquals('stopping an exited child reports no outcome',
      Ord(psoNone), Ord(Session.StopOutcome));
    AssertEquals('stopping an exited child names no survivors', 0,
      Length(Session.EscalationReport.Survivors));
    AssertEquals('stopping an exited child runs no stage', 0,
      Length(Session.EscalationLog));
  finally
    Session.Free;
  end;
end;

initialization
  RegisterTest(TProcessTreeTests);

end.
