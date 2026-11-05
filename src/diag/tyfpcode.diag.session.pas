unit tyfpcode.diag.session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDiagSessionMode = (ddmLaunch, ddmAttach, ddmImport, ddmAnalyze);

  TTyDiagSessionState = (ddsCreated, ddsValidating, ddsPreparing,
    ddsRunning, ddsCollectionPaused, ddsFinalizing, ddsAnalyzing,
    ddsCompleted, ddsFailed, ddsCancelled);

  TTyDiagSession = class
  private
    FCollectorFinalized: Boolean;
    FEvents: array of string;
    FLastReason: string;
    FMode: TTyDiagSessionMode;
    FSessionId: string;
    FState: TTyDiagSessionState;
    FTargetAlive: Boolean;
    FTargetExited: Boolean;
  public
    constructor Create(const ASessionId: string; AMode: TTyDiagSessionMode);
    procedure BeginValidating;
    procedure BeginPreparing;
    procedure StartRunning;
    procedure PauseCollection;
    procedure ResumeCollection;
    procedure BeginFinalizing;
    procedure BeginAnalyzing;
    procedure Complete;
    procedure Cancel;
    procedure FailCollector(const AReason: string);
    procedure NoteEvent(const AText: string);
    procedure NoteTargetExit(AExitCode: Integer);
    function StopCollection(out AReason: string): Boolean;
    function TerminateProgram(out AReason: string): Boolean;
    function EventText(AIndex: Integer): string;
    function EventCount: Integer;
    property CollectorFinalized: Boolean read FCollectorFinalized;
    property LastReason: string read FLastReason;
    property Mode: TTyDiagSessionMode read FMode;
    property SessionId: string read FSessionId;
    property State: TTyDiagSessionState read FState;
    property TargetAlive: Boolean read FTargetAlive;
    property TargetExited: Boolean read FTargetExited;
  end;

function DiagSessionStateName(AState: TTyDiagSessionState): string;
function DiagSessionModeName(AMode: TTyDiagSessionMode): string;

implementation

function DiagSessionStateName(AState: TTyDiagSessionState): string;
begin
  case AState of
    ddsCreated: Result := 'Created';
    ddsValidating: Result := 'Validating';
    ddsPreparing: Result := 'Preparing';
    ddsRunning: Result := 'Running';
    ddsCollectionPaused: Result := 'CollectionPaused';
    ddsFinalizing: Result := 'Finalizing';
    ddsAnalyzing: Result := 'Analyzing';
    ddsCompleted: Result := 'Completed';
    ddsFailed: Result := 'Failed';
    ddsCancelled: Result := 'Cancelled';
  end;
end;

function DiagSessionModeName(AMode: TTyDiagSessionMode): string;
begin
  case AMode of
    ddmLaunch: Result := 'Launch';
    ddmAttach: Result := 'Attach';
    ddmImport: Result := 'Import';
    ddmAnalyze: Result := 'Analyze';
  end;
end;

constructor TTyDiagSession.Create(const ASessionId: string;
  AMode: TTyDiagSessionMode);
begin
  inherited Create;
  FSessionId := ASessionId;
  FMode := AMode;
  FState := ddsCreated;
  FTargetAlive := True;
end;

procedure TTyDiagSession.BeginValidating;
begin
  FState := ddsValidating;
end;

procedure TTyDiagSession.BeginPreparing;
begin
  FState := ddsPreparing;
end;

procedure TTyDiagSession.StartRunning;
begin
  FState := ddsRunning;
end;

procedure TTyDiagSession.PauseCollection;
begin
  if FState = ddsRunning then
    FState := ddsCollectionPaused;
end;

procedure TTyDiagSession.ResumeCollection;
begin
  if FState = ddsCollectionPaused then
    FState := ddsRunning;
end;

procedure TTyDiagSession.BeginFinalizing;
begin
  FState := ddsFinalizing;
end;

procedure TTyDiagSession.BeginAnalyzing;
begin
  FState := ddsAnalyzing;
end;

procedure TTyDiagSession.Complete;
begin
  FCollectorFinalized := True;
  FState := ddsCompleted;
end;

procedure TTyDiagSession.Cancel;
begin
  FState := ddsCancelled;
end;

procedure TTyDiagSession.FailCollector(const AReason: string);
begin
  FLastReason := AReason;
  FState := ddsFailed;
end;

procedure TTyDiagSession.NoteEvent(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FEvents);
  SetLength(FEvents, Slot + 1);
  FEvents[Slot] := AText;
end;

procedure TTyDiagSession.NoteTargetExit(AExitCode: Integer);
begin
  FTargetExited := True;
  FTargetAlive := False;
end;

function TTyDiagSession.StopCollection(out AReason: string): Boolean;
begin
  if FMode = ddmAttach then
  begin
    AReason := 'the attach target stays alive and collection stopped.';
    FState := ddsFinalizing;
    Exit(True);
  end;
  AReason := 'collection stopped and the launched target was finalized.';
  FState := ddsFinalizing;
  Result := True;
end;

function TTyDiagSession.TerminateProgram(out AReason: string): Boolean;
begin
  FTargetAlive := False;
  FTargetExited := True;
  AReason := 'the launched program was terminated.';
  FState := ddsFinalizing;
  Result := True;
end;

function TTyDiagSession.EventText(AIndex: Integer): string;
begin
  Result := FEvents[AIndex];
end;

function TTyDiagSession.EventCount: Integer;
begin
  Result := Length(FEvents);
end;

end.
