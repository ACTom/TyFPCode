unit tyfpcode.debug.breakpoints;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyBreakpointKind = (bpkSource, bpkFunction, bpkException, bpkData,
    bpkInstruction, bpkEphemeral);

  TTyBreakpointBindingState = (bbsPending, bbsVerified, bbsMoved,
    bbsRejected, bbsUnsupported);

  TTyBreakpointDefinition = record
    Kind: TTyBreakpointKind;
    Enabled: Boolean;
    Condition: string;
    HitCondition: string;
    LogMessage: string;
    Group: string;
    ProjectPath: string;
    LaunchProfile: string;
    SourcePath: string;
    Line: Integer;
    FunctionName: string;
  end;

  TTyBreakpointBinding = record
    State: TTyBreakpointBindingState;
    BackendMessage: string;
    Address: string;
  end;

  TTyStoredBreakpoint = record
    Id: Int64;
    Definition: TTyBreakpointDefinition;
  end;

  TTyStoredBinding = record
    BreakpointId: Int64;
    SessionId: string;
    Binding: TTyBreakpointBinding;
  end;

  TTyStoredEphemeral = record
    EphemeralId: string;
    SessionId: string;
    SourcePath: string;
    Line: Integer;
  end;

  TTyBreakpointRegistry = class
  private
    FBreakpoints: array of TTyStoredBreakpoint;
    FBindings: array of TTyStoredBinding;
    FEphemerals: array of TTyStoredEphemeral;
    FEphemeralSerial: Integer;
    FNextId: Int64;
    function IndexOfBreakpoint(AId: Int64): Integer;
    function IndexOfBinding(AId: Int64;
      const ASessionId: string): Integer;
  public
    function Add(const ADefinition: TTyBreakpointDefinition): Int64;
    function Bind(AId: Int64; const ASessionId: string;
      AState: TTyBreakpointBindingState; const ABackendMessage,
      AAddress: string): Boolean;
    function Find(AId: Int64;
      out ADefinition: TTyBreakpointDefinition): Boolean;
    function BindingFor(AId: Int64; const ASessionId: string;
      out ABinding: TTyBreakpointBinding): Boolean;
    function RequestRunToCursor(const ASessionId, ASourcePath: string;
      ALine: Integer; out AEphemeralId: string): Boolean;
    function Count: Integer;
    function EphemeralCount: Integer;
  end;

  TTyWatchDefinition = record
    Id: Int64;
    Expression: string;
  end;

  TTyWatchRegistry = class
  private
    FNextId: Int64;
    FWatches: array of TTyWatchDefinition;
    function IndexOfWatch(AId: Int64): Integer;
  public
    function Add(const AExpression: string): Int64;
    function Find(AId: Int64;
      out ADefinition: TTyWatchDefinition): Boolean;
    function Count: Integer;
  end;

implementation

function TTyBreakpointRegistry.IndexOfBreakpoint(AId: Int64): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FBreakpoints) do
    if FBreakpoints[Index].Id = AId then
      Exit(Index);
  Result := -1;
end;

function TTyBreakpointRegistry.IndexOfBinding(AId: Int64;
  const ASessionId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FBindings) do
    if (FBindings[Index].BreakpointId = AId) and
      (FBindings[Index].SessionId = ASessionId) then
      Exit(Index);
  Result := -1;
end;

function TTyBreakpointRegistry.Add(
  const ADefinition: TTyBreakpointDefinition): Int64;
var
  Slot: Integer;
begin
  Inc(FNextId);
  Slot := Length(FBreakpoints);
  SetLength(FBreakpoints, Slot + 1);
  FBreakpoints[Slot].Id := FNextId;
  FBreakpoints[Slot].Definition := ADefinition;
  Result := FNextId;
end;

function TTyBreakpointRegistry.Bind(AId: Int64; const ASessionId: string;
  AState: TTyBreakpointBindingState; const ABackendMessage,
  AAddress: string): Boolean;
var
  At: Integer;
  Slot: Integer;
begin
  Result := False;
  if IndexOfBreakpoint(AId) < 0 then
    Exit;
  At := IndexOfBinding(AId, ASessionId);
  if At < 0 then
  begin
    Slot := Length(FBindings);
    SetLength(FBindings, Slot + 1);
    FBindings[Slot].BreakpointId := AId;
    FBindings[Slot].SessionId := ASessionId;
    At := Slot;
  end;
  FBindings[At].Binding.State := AState;
  FBindings[At].Binding.BackendMessage := ABackendMessage;
  FBindings[At].Binding.Address := AAddress;
  Result := True;
end;

function TTyBreakpointRegistry.Find(AId: Int64;
  out ADefinition: TTyBreakpointDefinition): Boolean;
var
  At: Integer;
begin
  At := IndexOfBreakpoint(AId);
  Result := At >= 0;
  if Result then
    ADefinition := FBreakpoints[At].Definition
  else
    ADefinition := Default(TTyBreakpointDefinition);
end;

function TTyBreakpointRegistry.BindingFor(AId: Int64;
  const ASessionId: string; out ABinding: TTyBreakpointBinding): Boolean;
var
  At: Integer;
begin
  At := IndexOfBinding(AId, ASessionId);
  Result := At >= 0;
  if Result then
    ABinding := FBindings[At].Binding
  else
    ABinding := Default(TTyBreakpointBinding);
end;

function TTyBreakpointRegistry.RequestRunToCursor(const ASessionId,
  ASourcePath: string; ALine: Integer;
  out AEphemeralId: string): Boolean;
var
  Slot: Integer;
begin
  Inc(FEphemeralSerial);
  AEphemeralId := 'runcursor-' + IntToStr(FEphemeralSerial);
  Slot := Length(FEphemerals);
  SetLength(FEphemerals, Slot + 1);
  FEphemerals[Slot].EphemeralId := AEphemeralId;
  FEphemerals[Slot].SessionId := ASessionId;
  FEphemerals[Slot].SourcePath := ASourcePath;
  FEphemerals[Slot].Line := ALine;
  Result := True;
end;

function TTyBreakpointRegistry.Count: Integer;
begin
  Result := Length(FBreakpoints);
end;

function TTyBreakpointRegistry.EphemeralCount: Integer;
begin
  Result := Length(FEphemerals);
end;

function TTyWatchRegistry.IndexOfWatch(AId: Int64): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FWatches) do
    if FWatches[Index].Id = AId then
      Exit(Index);
  Result := -1;
end;

function TTyWatchRegistry.Add(const AExpression: string): Int64;
var
  Slot: Integer;
begin
  Inc(FNextId);
  Slot := Length(FWatches);
  SetLength(FWatches, Slot + 1);
  FWatches[Slot].Id := FNextId;
  FWatches[Slot].Expression := AExpression;
  Result := FNextId;
end;

function TTyWatchRegistry.Find(AId: Int64;
  out ADefinition: TTyWatchDefinition): Boolean;
var
  At: Integer;
begin
  At := IndexOfWatch(AId);
  Result := At >= 0;
  if Result then
    ADefinition := FWatches[At]
  else
    ADefinition := Default(TTyWatchDefinition);
end;

function TTyWatchRegistry.Count: Integer;
begin
  Result := Length(FWatches);
end;

end.
