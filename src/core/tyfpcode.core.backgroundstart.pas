unit tyfpcode.core.backgroundstart;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.core.process;

type
  TTyBackgroundStartFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FInner: ITyProcessFactory;
  public
    constructor Create(const AInner: ITyProcessFactory);
    function CreateRunner: ITyProcessRunner;
  end;

implementation

uses
  Classes, SysUtils;

type
  ETyBackgroundStartError = class(Exception);

  TTyStartThread = class(TThread)
  private
    FFailure: string;
    FRunner: ITyProcessRunner;
    FSpec: TProcessSpec;
  protected
    procedure Execute; override;
  public
    constructor Create(const ARunner: ITyProcessRunner;
      const ASpec: TProcessSpec);
    property Failure: string read FFailure;
  end;

  TTyBackgroundStartRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FInner: ITyProcessRunner;
    FStarter: TTyStartThread;
    FStopWanted: Boolean;
    FWaiting: array of string;
    procedure Settle;
  public
    constructor Create(const AInner: ITyProcessRunner);
    destructor Destroy; override;
    function IsRunning: Boolean;
    function OwnedProcessId: DWord;
    function StopOutcome: TProcessStopOutcome;
    procedure Detach;
    procedure Poll;
    procedure RequestStop;
    procedure SetOnChunk(AOnChunk: TProcessChunkEvent);
    procedure SetOnExit(AOnExit: TProcessExitEvent);
    procedure Start(const ASpec: TProcessSpec);
    procedure WriteLine(const AText: string);
  end;

constructor TTyStartThread.Create(const ARunner: ITyProcessRunner;
  const ASpec: TProcessSpec);
begin
  FRunner := ARunner;
  FSpec := ASpec;
  inherited Create(False);
end;

procedure TTyStartThread.Execute;
begin
  try
    FRunner.Start(FSpec);
  except
    on E: Exception do
      FFailure := E.Message;
  end;
end;

constructor TTyBackgroundStartFactory.Create(const AInner: ITyProcessFactory);
begin
  inherited Create;
  FInner := AInner;
end;

function TTyBackgroundStartFactory.CreateRunner: ITyProcessRunner;
begin
  Result := TTyBackgroundStartRunner.Create(FInner.CreateRunner);
end;

constructor TTyBackgroundStartRunner.Create(const AInner: ITyProcessRunner);
begin
  inherited Create;
  FInner := AInner;
end;

destructor TTyBackgroundStartRunner.Destroy;
begin
  if Assigned(FStarter) then
  begin
    FStarter.WaitFor;
    FreeAndNil(FStarter);
  end;
  FInner := nil;
  inherited Destroy;
end;

procedure TTyBackgroundStartRunner.Settle;
var
  Failure, Line: string;
begin
  FStarter.WaitFor;
  Failure := FStarter.Failure;
  FreeAndNil(FStarter);
  if Failure <> '' then
  begin
    SetLength(FWaiting, 0);
    FStopWanted := False;
    raise ETyBackgroundStartError.Create(Failure);
  end;
  if FStopWanted then
    FInner.RequestStop
  else
    for Line in FWaiting do
      FInner.WriteLine(Line);
  SetLength(FWaiting, 0);
  FStopWanted := False;
end;

function TTyBackgroundStartRunner.IsRunning: Boolean;
begin
  Result := Assigned(FStarter) or FInner.IsRunning;
end;

function TTyBackgroundStartRunner.OwnedProcessId: DWord;
begin
  if Assigned(FStarter) then
    Result := 0
  else
    Result := FInner.OwnedProcessId;
end;

function TTyBackgroundStartRunner.StopOutcome: TProcessStopOutcome;
begin
  if not Assigned(FStarter) then
    Result := FInner.StopOutcome
  else if FStopWanted then
    Result := psoPending
  else
    Result := psoNone;
end;

procedure TTyBackgroundStartRunner.Detach;
begin
  if Assigned(FStarter) then
    Settle;
  FInner.Detach;
end;

procedure TTyBackgroundStartRunner.Poll;
begin
  if Assigned(FStarter) then
  begin
    if not FStarter.Finished then
      Exit;
    Settle;
  end;
  FInner.Poll;
end;

procedure TTyBackgroundStartRunner.RequestStop;
begin
  if Assigned(FStarter) then
    FStopWanted := True
  else
    FInner.RequestStop;
end;

procedure TTyBackgroundStartRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FInner.SetOnChunk(AOnChunk);
end;

procedure TTyBackgroundStartRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FInner.SetOnExit(AOnExit);
end;

procedure TTyBackgroundStartRunner.Start(const ASpec: TProcessSpec);
begin
  if IsRunning then
    raise ETyBackgroundStartError.Create(
      'A process is already running in this session');
  FStarter := TTyStartThread.Create(FInner, ASpec);
end;

procedure TTyBackgroundStartRunner.WriteLine(const AText: string);
begin
  if not Assigned(FStarter) then
  begin
    FInner.WriteLine(AText);
    Exit;
  end;
  SetLength(FWaiting, Length(FWaiting) + 1);
  FWaiting[High(FWaiting)] := AText;
end;

end.
