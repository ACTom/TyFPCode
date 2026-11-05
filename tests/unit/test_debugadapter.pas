unit test_debugadapter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.debug.adapter, tyfpcode.debug.protocol;

type
  TFakeDebugRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FChunks: string;
    FExited: Boolean;
    FOnChunk: TProcessChunkEvent;
    FOnExit: TProcessExitEvent;
    FRunning: Boolean;
    FSpec: TProcessSpec;
    FWritten: TStringList;
  public
    constructor Create;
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
    procedure Answer(const AText: UTF8String);
    procedure Crash;
    property Spec: TProcessSpec read FSpec;
    property Written: TStringList read FWritten;
  end;

  TFakeDebugFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FRunner: TFakeDebugRunner;
    FRunnerRef: ITyProcessRunner;
  public
    function CreateRunner: ITyProcessRunner;
    property Runner: TFakeDebugRunner read FRunner;
  end;

  TDebugAdapterTests = class(TTestCase)
  published
    procedure UnsupportedCapabilityRefusesBeforeSend;
    procedure StaleEpochAnswerDiscards;
    procedure AdapterCrashSurfacesFate;
  end;

implementation

constructor TFakeDebugRunner.Create;
begin
  inherited Create;
  FWritten := TStringList.Create;
end;

destructor TFakeDebugRunner.Destroy;
begin
  FWritten.Free;
  inherited Destroy;
end;

function TFakeDebugRunner.IsRunning: Boolean;
begin
  Result := FRunning and not FExited;
end;

function TFakeDebugRunner.OwnedProcessId: DWord;
begin
  Result := 0;
end;

function TFakeDebugRunner.StopOutcome: TProcessStopOutcome;
begin
  Result := psoNone;
end;

procedure TFakeDebugRunner.Detach;
begin
  FRunning := False;
end;

procedure TFakeDebugRunner.Poll;
begin
end;

procedure TFakeDebugRunner.RequestStop;
begin
  FRunning := False;
end;

procedure TFakeDebugRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FOnChunk := AOnChunk;
end;

procedure TFakeDebugRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FOnExit := AOnExit;
end;

procedure TFakeDebugRunner.Start(const ASpec: TProcessSpec);
begin
  FSpec := ASpec;
  FRunning := True;
  FExited := False;
end;

procedure TFakeDebugRunner.WriteLine(const AText: string);
begin
  FWritten.Add(AText);
end;

procedure TFakeDebugRunner.Answer(const AText: UTF8String);
begin
  FChunks := FChunks + string(AText);
  if Assigned(FOnChunk) then
    FOnChunk(Self, AText, False);
end;

procedure TFakeDebugRunner.Crash;
begin
  FExited := True;
  FRunning := False;
  if Assigned(FOnExit) then
    FOnExit(Self, 1);
end;

function TFakeDebugFactory.CreateRunner: ITyProcessRunner;
begin
  FRunner := TFakeDebugRunner.Create;
  FRunnerRef := FRunner;
  Result := FRunnerRef;
end;

procedure TDebugAdapterTests.UnsupportedCapabilityRefusesBeforeSend;
var
  Adapter: TTyDebugAdapter;
  Factory: TFakeDebugFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
begin
  Factory := TFakeDebugFactory.Create;
  FactoryRef := Factory;
  Adapter := TTyDebugAdapter.Create(FactoryRef, 'adapter-debug.exe');
  try
    AssertTrue('the adapter starts', Adapter.Start('session-1'));
    Adapter.SetCapabilities([]);
    AssertEquals('an unsupported capability refuses before send', Int64(0),
      Adapter.SendBreak('session-1', 0, Reason));
    AssertTrue('the refusal names the capability',
      Pos('conditional', Reason) > 0);
    AssertEquals('nothing reaches the adapter', 0, Factory.Runner.Written.Count);
  finally
    Adapter.Free;
  end;
end;

procedure TDebugAdapterTests.StaleEpochAnswerDiscards;
var
  Accepted: Boolean;
  Adapter: TTyDebugAdapter;
  Correlation: Int64;
  Factory: TFakeDebugFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
  Response: TTyDebugResponse;
begin
  Factory := TFakeDebugFactory.Create;
  FactoryRef := Factory;
  Adapter := TTyDebugAdapter.Create(FactoryRef, 'adapter-debug.exe');
  try
    AssertTrue('the adapter starts', Adapter.Start('session-1'));
    Adapter.SetCapabilities([dcpConditionalBreakpoints]);
    Correlation := Adapter.SendBreak('session-1', 0, Reason);
    AssertTrue('the supported request sends', Correlation > 0);
    Response := Default(TTyDebugResponse);
    Response.Outcome := dbgOk;
    Response.Correlation := Correlation;
    Response.SessionId := 'session-1';
    Response.StopEpoch := 7;
    Factory.Runner.Answer(UTF8String(
      TTyDebugProtocol.EncodeResponse(Response) + #10));
    AssertTrue('the stale answer arrives', Adapter.Poll(Accepted, Reason));
    AssertFalse('the stale epoch answer discards', Accepted);
    AssertTrue('the refusal names StopEpoch',
      Pos('StopEpoch', Reason) > 0);
    AssertEquals('late results never reach the session', 0,
      Adapter.AcceptedCount);
  finally
    Adapter.Free;
  end;
end;

procedure TDebugAdapterTests.AdapterCrashSurfacesFate;
var
  Adapter: TTyDebugAdapter;
  Factory: TFakeDebugFactory;
  FactoryRef: ITyProcessFactory;
begin
  Factory := TFakeDebugFactory.Create;
  FactoryRef := Factory;
  Adapter := TTyDebugAdapter.Create(FactoryRef, 'adapter-debug.exe');
  try
    AssertTrue('the adapter starts', Adapter.Start('session-1'));
    Factory.Runner.Crash;
    Adapter.PollCrash;
    AssertTrue('the crashed adapter reports failure', Adapter.Failed);
    AssertTrue('the crash surfaces the debuggee fate',
      Adapter.Fate <> '');
    AssertTrue('the crash keeps its reason',
      Pos('exited', Adapter.LastReason) > 0);
  finally
    Adapter.Free;
  end;
end;

initialization
  RegisterTest(TDebugAdapterTests);

end.
