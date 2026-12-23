unit tyfpcode.vcs.backgroundrefresh;

{$mode objfpc}{$H+}

interface

uses
  Classes, tyfpcode.core.process, tyfpcode.vcs.snapshot;

const
  DefaultRefreshRestMs = QWord(2000);
  DefaultRefreshFallbackMs = QWord(60000);

type
  TTyBackgroundRefresh = class
  private
    FCompleted: Integer;
    FError: string;
    FRoot: string;
    FSnapshot: TTyRepositorySnapshot;
    FThread: TThread;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ARoot, AGitExecutable: string;
      ARestMs: QWord = DefaultRefreshRestMs;
      AFallbackMs: QWord = DefaultRefreshFallbackMs);
    destructor Destroy; override;
    procedure Poll;
    procedure Request;
    property Completed: Integer read FCompleted;
    property Error: string read FError;
    property Root: string read FRoot;
    property Snapshot: TTyRepositorySnapshot read FSnapshot;
  end;

implementation

uses
  Math, SyncObjs, SysUtils, tyfpcode.vcs.snapshotrefresh,
  tyfpcode.vcs.worktreewatch;

const
  StepPollMs = 10;
  WatchPollMs = 250;
  RestPerRefresh = 2;

type
  TTyRefreshThread = class(TThread)
  private
    FCompleted: Integer;
    FError: string;
    FFallbackMs: QWord;
    FGitExecutable: string;
    FLock: TCriticalSection;
    FProcesses: ITyProcessFactory;
    FRestMs: QWord;
    FRoot: string;
    FSnapshot: TTyRepositorySnapshot;
    FWake: TEvent;
    procedure RefreshOnce;
    procedure WaitForReason(AWatch: TTyWorktreeWatch; ARestMs: QWord);
  protected
    procedure Execute; override;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ARoot, AGitExecutable: string; ARestMs, AFallbackMs: QWord);
    destructor Destroy; override;
    function Take(var ACompleted: Integer; var ASnapshot:
      TTyRepositorySnapshot; var AError: string): Boolean;
    procedure Finish;
    procedure Wake;
  end;

constructor TTyRefreshThread.Create(const AProcesses: ITyProcessFactory;
  const ARoot, AGitExecutable: string; ARestMs, AFallbackMs: QWord);
begin
  FProcesses := AProcesses;
  FRoot := ARoot;
  FGitExecutable := AGitExecutable;
  FRestMs := ARestMs;
  FFallbackMs := AFallbackMs;
  FLock := TCriticalSection.Create;
  FWake := TEvent.Create(nil, False, False, '');
  inherited Create(False);
end;

destructor TTyRefreshThread.Destroy;
begin
  inherited Destroy;
  FSnapshot.Free;
  FWake.Free;
  FLock.Free;
end;

procedure TTyRefreshThread.Wake;
begin
  FWake.SetEvent;
end;

procedure TTyRefreshThread.Finish;
begin
  Terminate;
  Wake;
  WaitFor;
end;

procedure TTyRefreshThread.RefreshOnce;
var
  Failure: string;
  Fresh: TTyRepositorySnapshot;
  Refresh: TTySnapshotRefresh;
begin
  Failure := '';
  Fresh := nil;
  Refresh := TTySnapshotRefresh.Create(FProcesses, FRoot, FGitExecutable);
  try
    try
      Refresh.Start;
      while (Refresh.Phase = srpRunning) and not Terminated do
      begin
        Refresh.Poll;
        if Refresh.Phase = srpRunning then
          Sleep(StepPollMs);
      end;
      if Terminated then
        Exit;
      Failure := Refresh.Error;
      Fresh := Refresh.TakeSnapshot;
    except
      on E: Exception do
        Failure := E.Message;
    end;
  finally
    Refresh.Free;
  end;
  FLock.Acquire;
  try
    if Assigned(Fresh) then
    begin
      FSnapshot.Free;
      FSnapshot := Fresh;
    end;
    FError := Failure;
    Inc(FCompleted);
  finally
    FLock.Release;
  end;
end;

procedure TTyRefreshThread.WaitForReason(AWatch: TTyWorktreeWatch;
  ARestMs: QWord);
var
  Began, Rested: QWord;
  Stirred: Boolean;
begin
  Began := GetTickCount64;
  Stirred := False;
  repeat
    if FWake.WaitFor(Min(WatchPollMs, Integer(FRestMs))) = wrSignaled then
      Exit;
    Stirred := AWatch.Changed or Stirred;
    Rested := GetTickCount64 - Began;
  until Terminated or (Stirred and (Rested >= ARestMs)) or
    (Rested >= FFallbackMs);
end;

procedure TTyRefreshThread.Execute;
var
  Began: QWord;
  Watch: TTyWorktreeWatch;
begin
  Watch := TTyWorktreeWatch.Create(FRoot);
  try
    while not Terminated do
    begin
      Watch.Changed;
      Began := GetTickCount64;
      RefreshOnce;
      if not Terminated then
        WaitForReason(Watch, Max(Int64(FRestMs),
          Int64(GetTickCount64 - Began) * RestPerRefresh));
    end;
  finally
    Watch.Free;
  end;
end;

function TTyRefreshThread.Take(var ACompleted: Integer;
  var ASnapshot: TTyRepositorySnapshot; var AError: string): Boolean;
begin
  FLock.Acquire;
  try
    Result := FCompleted <> ACompleted;
    if not Result then
      Exit;
    ACompleted := FCompleted;
    AError := FError;
    UniqueString(AError);
    if Assigned(FSnapshot) then
    begin
      ASnapshot.Free;
      ASnapshot := FSnapshot;
      FSnapshot := nil;
    end;
  finally
    FLock.Release;
  end;
end;

constructor TTyBackgroundRefresh.Create(const AProcesses: ITyProcessFactory;
  const ARoot, AGitExecutable: string; ARestMs, AFallbackMs: QWord);
begin
  inherited Create;
  FRoot := ARoot;
  FThread := TTyRefreshThread.Create(AProcesses, ARoot, AGitExecutable,
    ARestMs, AFallbackMs);
end;

destructor TTyBackgroundRefresh.Destroy;
begin
  if Assigned(FThread) then
    TTyRefreshThread(FThread).Finish;
  FThread.Free;
  FSnapshot.Free;
  inherited Destroy;
end;

procedure TTyBackgroundRefresh.Poll;
begin
  TTyRefreshThread(FThread).Take(FCompleted, FSnapshot, FError);
end;

procedure TTyBackgroundRefresh.Request;
begin
  TTyRefreshThread(FThread).Wake;
end;

end.
