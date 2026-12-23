unit tyfpcode.debug.adapter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.debug.protocol;

type
  TTyDebugAdapterCapability = (dcpConditionalBreakpoints, dcpHitBreakpoints,
    dcpLogBreakpoints, dcpFunctionBreakpoints, dcpInstructionBreakpoints,
    dcpDataBreakpoints, dcpExceptionFilters, dcpEvaluate, dcpSetVariable);

  TTyDebugAdapterCapabilities = set of TTyDebugAdapterCapability;

  TTyPendingDebugSend = record
    Correlation: Int64;
    SessionId: string;
    StopEpoch: Int64;
  end;

  TTyDebugAdapter = class
  private
    FAccepted: Integer;
    FAdapterPath: string;
    FBuffer: string;
    FCapabilities: TTyDebugAdapterCapabilities;
    FExited: Boolean;
    FExitCode: Integer;
    FFailed: Boolean;
    FFate: string;
    FLastReason: string;
    FNextCorrelation: Int64;
    FPending: array of TTyPendingDebugSend;
    FProcesses: ITyProcessFactory;
    FRunner: ITyProcessRunner;
    FSessionId: string;
    FStopEpoch: Int64;
    function IndexOfPending(ACorrelation: Int64): Integer;
    procedure DropPending(ACorrelation: Int64);
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AAdapterPath: string);
    function Start(const ASessionId: string): Boolean;
    procedure SetCapabilities(ACapabilities: TTyDebugAdapterCapabilities);
    procedure SetStoppedEpoch(AEpoch: Int64);
    function SendBreak(const ASessionId: string; AStopEpoch: Int64;
      out AReason: string): Int64;
    function Poll(out AAccepted: Boolean; out AReason: string): Boolean;
    procedure PollCrash;
    property AcceptedCount: Integer read FAccepted;
    property Failed: Boolean read FFailed;
    property Fate: string read FFate;
    property LastReason: string read FLastReason;
  end;

function DebugAdapterCapabilityName(
  ACapability: TTyDebugAdapterCapability): string;

implementation

function DebugAdapterCapabilityName(
  ACapability: TTyDebugAdapterCapability): string;
begin
  case ACapability of
    dcpConditionalBreakpoints: Result := 'conditional';
    dcpHitBreakpoints: Result := 'hit';
    dcpLogBreakpoints: Result := 'log';
    dcpFunctionBreakpoints: Result := 'function';
    dcpInstructionBreakpoints: Result := 'instruction';
    dcpDataBreakpoints: Result := 'data';
    dcpExceptionFilters: Result := 'exception';
    dcpEvaluate: Result := 'evaluation';
    dcpSetVariable: Result := 'set-variable';
  end;
end;

constructor TTyDebugAdapter.Create(const AProcesses: ITyProcessFactory;
  const AAdapterPath: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FAdapterPath := AAdapterPath;
end;

function TTyDebugAdapter.Start(const ASessionId: string): Boolean;
var
  Spec: TProcessSpec;
begin
  FSessionId := ASessionId;
  FStopEpoch := 0;
  FBuffer := '';
  FExited := False;
  FFailed := False;
  SetLength(FPending, 0);
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  Spec.Executable := FAdapterPath;
  SetLength(Spec.Arguments, 0);
  Spec.WorkingDirectory := '';
  Spec.MaxBufferedBytes := ProcessPassesOutput;
  Spec.KeepInputOpen := True;
  SetLength(Spec.Environment, 0);
  FRunner.Start(Spec);
  Result := True;
end;

procedure TTyDebugAdapter.SetCapabilities(
  ACapabilities: TTyDebugAdapterCapabilities);
begin
  FCapabilities := ACapabilities;
end;

procedure TTyDebugAdapter.SetStoppedEpoch(AEpoch: Int64);
begin
  FStopEpoch := AEpoch;
end;

function TTyDebugAdapter.IndexOfPending(ACorrelation: Int64): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FPending) do
    if FPending[Index].Correlation = ACorrelation then
      Exit(Index);
  Result := -1;
end;

procedure TTyDebugAdapter.DropPending(ACorrelation: Int64);
var
  At, Shift: Integer;
begin
  At := IndexOfPending(ACorrelation);
  if At < 0 then
    Exit;
  for Shift := At to High(FPending) - 1 do
    FPending[Shift] := FPending[Shift + 1];
  SetLength(FPending, Length(FPending) - 1);
end;

function TTyDebugAdapter.SendBreak(const ASessionId: string;
  AStopEpoch: Int64; out AReason: string): Int64;
var
  Request: TTyDebugRequest;
  Slot: Integer;
begin
  if not (dcpConditionalBreakpoints in FCapabilities) then
  begin
    AReason :=
      'conditional breakpoints are not supported by this adapter ' +
      'and the request was refused before send.';
    Exit(0);
  end;
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
  Request := Default(TTyDebugRequest);
  Request.Verb := dbgBreak;
  Request.Correlation := Result;
  Request.SessionId := ASessionId;
  Request.StopEpoch := AStopEpoch;
  FRunner.WriteLine(TTyDebugProtocol.EncodeRequest(Request));
  Slot := Length(FPending);
  SetLength(FPending, Slot + 1);
  FPending[Slot].Correlation := Result;
  FPending[Slot].SessionId := ASessionId;
  FPending[Slot].StopEpoch := AStopEpoch;
  AReason := '';
end;

procedure TTyDebugAdapter.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyDebugAdapter.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
  FExitCode := AExitCode;
end;

function TTyDebugAdapter.Poll(out AAccepted: Boolean;
  out AReason: string): Boolean;
var
  Cut: Integer;
  Line: string;
  Probe: TTyDebugRequest;
  Response: TTyDebugResponse;
begin
  AAccepted := False;
  AReason := '';
  Result := False;
  if Assigned(FRunner) then
    FRunner.Poll;
  Cut := Pos(#10, FBuffer);
  if Cut = 0 then
    Exit;
  Line := Copy(FBuffer, 1, Cut - 1);
  Delete(FBuffer, 1, Cut);
  Line := StringReplace(Line, #13, '', [rfReplaceAll]);
  if Trim(Line) = '' then
    Exit;
  Result := True;
  if not TTyDebugProtocol.DecodeResponse(Line, Response, AReason) then
    Exit;
  DropPending(Response.Correlation);
  Probe := Default(TTyDebugRequest);
  Probe.SessionId := Response.SessionId;
  Probe.StopEpoch := Response.StopEpoch;
  if TTyDebugProtocol.IsStaleResult(Probe, FSessionId, FStopEpoch,
    AReason) then
    Exit;
  Inc(FAccepted);
  AAccepted := True;
end;

procedure TTyDebugAdapter.PollCrash;
begin
  if Assigned(FRunner) then
    FRunner.Poll;
  if not FExited then
    Exit;
  FFailed := True;
  FFate := 'exited';
  FLastReason :=
    'the debug adapter exited during launch with code ' +
    IntToStr(FExitCode) + ' and the session failed.';
end;

end.
