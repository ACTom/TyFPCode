unit tyfpcode.debug.session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDebugSessionState = (dbgsCreated, dbgsInitializing, dbgsConfiguring,
    dbgsRunning, dbgsStopped, dbgsTerminating, dbgsTerminated, dbgsFailed);

  TTyDebuggeeFate = (dbgfUnknown, dbgfExited, dbgfAlive);

  TTyDebugSession = class
  private
    FEvents: array of string;
    FFate: TTyDebuggeeFate;
    FLastReason: string;
    FSelectedFrame: Int64;
    FSelectedProcess: Int64;
    FSelectedThread: Int64;
    FSessionId: string;
    FState: TTyDebugSessionState;
    FStopEpoch: Int64;
    FStoppedThread: Int64;
    FTopFrame: Int64;
  public
    constructor Create(const ASessionId: string);
    procedure BeginInitialize;
    procedure BeginConfigure;
    procedure StartRunning;
    procedure EnterStopped(AStoppedThread, ATopFrame: Int64);
    procedure ContinueRunning;
    procedure BeginTerminate;
    procedure FinishTerminate;
    procedure Fail(const AReason: string; AFate: TTyDebuggeeFate);
    procedure NoteEvent(const AText: string);
    procedure SelectProcess(AProcessId: Int64);
    procedure SelectThread(AThreadId: Int64);
    procedure SelectFrame(AFrameId: Int64);
    function HandleIsCurrent(AEpoch: Int64): Boolean;
    function TryAcceptResult(const AResultSessionId: string;
      AResultEpoch: Int64; out AReason: string): Boolean;
    function EventText(AIndex: Integer): string;
    function EventCount: Integer;
    property Fate: TTyDebuggeeFate read FFate;
    property LastReason: string read FLastReason;
    property SelectedFrame: Int64 read FSelectedFrame;
    property SelectedProcess: Int64 read FSelectedProcess;
    property SelectedThread: Int64 read FSelectedThread;
    property SessionId: string read FSessionId;
    property State: TTyDebugSessionState read FState;
    property StopEpoch: Int64 read FStopEpoch;
    property StoppedThread: Int64 read FStoppedThread;
    property TopFrame: Int64 read FTopFrame;
  end;

  TTyDebugSessionManager = class
  private
    FActiveId: string;
    FSessions: array of TTyDebugSession;
    function IndexOf(const ASessionId: string): Integer;
  public
    destructor Destroy; override;
    function CreateSession(const ASessionId: string): TTyDebugSession;
    function Find(const ASessionId: string): TTyDebugSession;
    function Active: TTyDebugSession;
    function SetActive(const ASessionId: string): Boolean;
    function Count: Integer;
  end;

function DebugSessionStateName(AState: TTyDebugSessionState): string;
function DebuggeeFateName(AFate: TTyDebuggeeFate): string;

implementation

function DebugSessionStateName(AState: TTyDebugSessionState): string;
begin
  case AState of
    dbgsCreated: Result := 'Created';
    dbgsInitializing: Result := 'Initializing';
    dbgsConfiguring: Result := 'Configuring';
    dbgsRunning: Result := 'Running';
    dbgsStopped: Result := 'Stopped';
    dbgsTerminating: Result := 'Terminating';
    dbgsTerminated: Result := 'Terminated';
    dbgsFailed: Result := 'Failed';
  end;
end;

function DebuggeeFateName(AFate: TTyDebuggeeFate): string;
begin
  case AFate of
    dbgfUnknown: Result := 'unknown';
    dbgfExited: Result := 'exited';
    dbgfAlive: Result := 'alive';
  end;
end;

constructor TTyDebugSession.Create(const ASessionId: string);
begin
  inherited Create;
  FSessionId := ASessionId;
  FState := dbgsCreated;
  FStopEpoch := 0;
  FFate := dbgfUnknown;
end;

procedure TTyDebugSession.BeginInitialize;
begin
  FState := dbgsInitializing;
end;

procedure TTyDebugSession.BeginConfigure;
begin
  FState := dbgsConfiguring;
end;

procedure TTyDebugSession.StartRunning;
begin
  FState := dbgsRunning;
end;

procedure TTyDebugSession.EnterStopped(AStoppedThread, ATopFrame: Int64);
begin
  Inc(FStopEpoch);
  FStoppedThread := AStoppedThread;
  FTopFrame := ATopFrame;
  FSelectedThread := AStoppedThread;
  FSelectedFrame := ATopFrame;
  FState := dbgsStopped;
end;

procedure TTyDebugSession.ContinueRunning;
begin
  FState := dbgsRunning;
end;

procedure TTyDebugSession.BeginTerminate;
begin
  FState := dbgsTerminating;
end;

procedure TTyDebugSession.FinishTerminate;
begin
  FState := dbgsTerminated;
end;

procedure TTyDebugSession.Fail(const AReason: string;
  AFate: TTyDebuggeeFate);
begin
  FLastReason := AReason;
  FFate := AFate;
  FState := dbgsFailed;
end;

procedure TTyDebugSession.NoteEvent(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FEvents);
  SetLength(FEvents, Slot + 1);
  FEvents[Slot] := AText;
end;

procedure TTyDebugSession.SelectProcess(AProcessId: Int64);
begin
  FSelectedProcess := AProcessId;
end;

procedure TTyDebugSession.SelectThread(AThreadId: Int64);
begin
  FSelectedThread := AThreadId;
end;

procedure TTyDebugSession.SelectFrame(AFrameId: Int64);
begin
  FSelectedFrame := AFrameId;
end;

function TTyDebugSession.HandleIsCurrent(AEpoch: Int64): Boolean;
begin
  Result := AEpoch = FStopEpoch;
end;

function TTyDebugSession.TryAcceptResult(const AResultSessionId: string;
  AResultEpoch: Int64; out AReason: string): Boolean;
begin
  if AResultSessionId <> FSessionId then
  begin
    AReason := 'stale SessionId "' + AResultSessionId +
      '" does not match "' + FSessionId + '" and was refused.';
    Exit(False);
  end;
  if AResultEpoch <> FStopEpoch then
  begin
    AReason := 'stale StopEpoch ' + IntToStr(AResultEpoch) +
      ' does not match ' + IntToStr(FStopEpoch) + ' and was refused.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

function TTyDebugSession.EventText(AIndex: Integer): string;
begin
  Result := FEvents[AIndex];
end;

function TTyDebugSession.EventCount: Integer;
begin
  Result := Length(FEvents);
end;

destructor TTyDebugSessionManager.Destroy;
var
  Index: Integer;
begin
  for Index := 0 to High(FSessions) do
    FSessions[Index].Free;
  inherited Destroy;
end;

function TTyDebugSessionManager.IndexOf(
  const ASessionId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSessions) do
    if FSessions[Index].SessionId = ASessionId then
      Exit(Index);
  Result := -1;
end;

function TTyDebugSessionManager.CreateSession(
  const ASessionId: string): TTyDebugSession;
var
  Slot: Integer;
begin
  Result := TTyDebugSession.Create(ASessionId);
  Slot := Length(FSessions);
  SetLength(FSessions, Slot + 1);
  FSessions[Slot] := Result;
  if FActiveId = '' then
    FActiveId := ASessionId;
end;

function TTyDebugSessionManager.Find(
  const ASessionId: string): TTyDebugSession;
var
  At: Integer;
begin
  At := IndexOf(ASessionId);
  if At >= 0 then
    Result := FSessions[At]
  else
    Result := nil;
end;

function TTyDebugSessionManager.Active: TTyDebugSession;
begin
  Result := Find(FActiveId);
end;

function TTyDebugSessionManager.SetActive(
  const ASessionId: string): Boolean;
begin
  Result := IndexOf(ASessionId) >= 0;
  if Result then
    FActiveId := ASessionId;
end;

function TTyDebugSessionManager.Count: Integer;
begin
  Result := Length(FSessions);
end;

end.
