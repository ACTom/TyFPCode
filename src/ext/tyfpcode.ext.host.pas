unit tyfpcode.ext.host;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TTyExtensionState = (exsInstalled, exsResolved, exsEnabled, exsActivated,
    exsIncompatible, exsDeactivated, exsUpdating, exsCrashed, exsRestarting,
    exsQuarantined);

  TTyExtensionHost = class
  private
    FCommandId: string;
    FExtensionPath: string;
    FLastReason: string;
    FMaxRestarts: Integer;
    FProcesses: ITyProcessFactory;
    FRestarts: Integer;
    FRunner: ITyProcessRunner;
    FRouting: Boolean;
    FState: TTyExtensionState;
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AExtensionPath, ACommandId: string; AMaxRestarts: Integer);
    function Install(out AReason: string): Boolean;
    function Resolve(out AReason: string): Boolean;
    function Enable(out AReason: string): Boolean;
    function TryActivateForCommand(const ACommandId: string;
      out AReason: string): Boolean;
    procedure Poll;
    procedure Disable;
    function IsRouting: Boolean;
    function DocumentsTouched: Boolean;
    property State: TTyExtensionState read FState;
    property LastReason: string read FLastReason;
    property RestartCount: Integer read FRestarts;
  end;

function ExtStateName(AState: TTyExtensionState): string;

implementation

function ExtStateName(AState: TTyExtensionState): string;
begin
  case AState of
    exsInstalled: Result := 'Installed';
    exsResolved: Result := 'Resolved';
    exsEnabled: Result := 'Enabled';
    exsActivated: Result := 'Activated';
    exsIncompatible: Result := 'Incompatible';
    exsDeactivated: Result := 'Deactivated';
    exsUpdating: Result := 'Updating';
    exsCrashed: Result := 'Crashed';
    exsRestarting: Result := 'Restarting';
    exsQuarantined: Result := 'Quarantined';
  end;
end;

constructor TTyExtensionHost.Create(const AProcesses: ITyProcessFactory;
  const AExtensionPath, ACommandId: string; AMaxRestarts: Integer);
begin
  inherited Create;
  FProcesses := AProcesses;
  FExtensionPath := AExtensionPath;
  FCommandId := ACommandId;
  FMaxRestarts := AMaxRestarts;
  FState := exsDeactivated;
end;

function TTyExtensionHost.Install(out AReason: string): Boolean;
begin
  FRestarts := 0;
  FRouting := False;
  FState := exsInstalled;
  FLastReason := '';
  AReason := '';
  Result := True;
end;

function TTyExtensionHost.Resolve(out AReason: string): Boolean;
begin
  FState := exsResolved;
  AReason := '';
  Result := True;
end;

function TTyExtensionHost.Enable(out AReason: string): Boolean;
begin
  FState := exsEnabled;
  AReason := '';
  Result := True;
end;

function TTyExtensionHost.TryActivateForCommand(const ACommandId: string;
  out AReason: string): Boolean;
var
  Spec: TProcessSpec;
begin
  if ACommandId <> FCommandId then
  begin
    AReason := 'command "' + ACommandId + '" does not activate this host.';
    Exit(False);
  end;
  if (FState <> exsEnabled) and (FState <> exsDeactivated) and
    (FState <> exsRestarting) and (FState <> exsCrashed) then
  begin
    AReason := 'the host in state ' + ExtStateName(FState) +
      ' refuses activation.';
    Exit(False);
  end;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnExit(@HandleExit);
  Spec.Executable := FExtensionPath;
  SetLength(Spec.Arguments, 0);
  Spec.WorkingDirectory := '';
  Spec.MaxBufferedBytes := ProcessPassesOutput;
  Spec.KeepInputOpen := True;
  SetLength(Spec.Environment, 0);
  FRunner.Start(Spec);
  FState := exsActivated;
  FRouting := True;
  FLastReason := '';
  AReason := '';
  Result := True;
end;

procedure TTyExtensionHost.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  Inc(FRestarts);
  FRouting := False;
  if FRestarts > FMaxRestarts then
  begin
    FState := exsQuarantined;
    FLastReason := 'the extension crashed ' + IntToStr(FRestarts) +
      ' times and was quarantined.';
    Exit;
  end;
  FState := exsRestarting;
  FLastReason := 'the extension crashed with code ' +
    IntToStr(AExitCode) + ' and restarts with backoff.';
end;

procedure TTyExtensionHost.Poll;
begin
  if Assigned(FRunner) then
    FRunner.Poll;
end;

procedure TTyExtensionHost.Disable;
begin
  if Assigned(FRunner) then
    FRunner.RequestStop;
  FRouting := False;
  FState := exsDeactivated;
end;

function TTyExtensionHost.IsRouting: Boolean;
begin
  Result := FRouting and (FState = exsActivated);
end;

function TTyExtensionHost.DocumentsTouched: Boolean;
begin
  Result := False;
end;

end.
