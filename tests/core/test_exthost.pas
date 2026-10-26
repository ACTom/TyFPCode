unit test_exthost;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.ext.host;

type
  TFakeExtRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FExited: Boolean;
    FOnChunk: TProcessChunkEvent;
    FOnExit: TProcessExitEvent;
    FRunning: Boolean;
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
    procedure Crash;
    property Written: TStringList read FWritten;
  end;

  TFakeExtFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FRunner: TFakeExtRunner;
    FRunnerRef: ITyProcessRunner;
  public
    function CreateRunner: ITyProcessRunner;
    property Runner: TFakeExtRunner read FRunner;
  end;

  TExtHostTests = class(TTestCase)
  published
    procedure LazyActivationFiresOnlyOnItsCommand;
    procedure CrashQuarantinesAfterBoundedRestarts;
    procedure DisableStopsRouting;
  end;

implementation

constructor TFakeExtRunner.Create;
begin
  inherited Create;
  FWritten := TStringList.Create;
end;

destructor TFakeExtRunner.Destroy;
begin
  FWritten.Free;
  inherited Destroy;
end;

function TFakeExtRunner.IsRunning: Boolean;
begin
  Result := FRunning and not FExited;
end;

function TFakeExtRunner.OwnedProcessId: DWord;
begin
  Result := 0;
end;

function TFakeExtRunner.StopOutcome: TProcessStopOutcome;
begin
  Result := psoNone;
end;

procedure TFakeExtRunner.Detach;
begin
  FRunning := False;
end;

procedure TFakeExtRunner.Poll;
begin
end;

procedure TFakeExtRunner.RequestStop;
begin
  FRunning := False;
end;

procedure TFakeExtRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FOnChunk := AOnChunk;
end;

procedure TFakeExtRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FOnExit := AOnExit;
end;

procedure TFakeExtRunner.Start(const ASpec: TProcessSpec);
begin
  FRunning := True;
  FExited := False;
end;

procedure TFakeExtRunner.WriteLine(const AText: string);
begin
  FWritten.Add(AText);
end;

procedure TFakeExtRunner.Crash;
begin
  FExited := True;
  FRunning := False;
  if Assigned(FOnExit) then
    FOnExit(Self, 1);
end;

function TFakeExtFactory.CreateRunner: ITyProcessRunner;
begin
  FRunner := TFakeExtRunner.Create;
  FRunnerRef := FRunner;
  Result := FRunnerRef;
end;

procedure TExtHostTests.LazyActivationFiresOnlyOnItsCommand;
var
  Factory: TFakeExtFactory;
  FactoryRef: ITyProcessFactory;
  Host: TTyExtensionHost;
  Reason: string;
begin
  Factory := TFakeExtFactory.Create;
  FactoryRef := Factory;
  Host := TTyExtensionHost.Create(FactoryRef, 'extdemo.exe',
    'demo-ext.hello', 2);
  try
    AssertTrue('install holds', Host.Install(Reason));
    AssertTrue('resolve holds', Host.Resolve(Reason));
    AssertTrue('enable holds', Host.Enable(Reason));
    AssertFalse('foreign commands never activate',
      Host.TryActivateForCommand('other.cmd', Reason));
    AssertFalse('nothing routes before the owned command',
      Host.IsRouting);
    AssertTrue('the owned command activates',
      Host.TryActivateForCommand('demo-ext.hello', Reason));
    AssertTrue('activation routes', Host.IsRouting);
  finally
    Host.Free;
  end;
end;

procedure TExtHostTests.CrashQuarantinesAfterBoundedRestarts;
var
  Factory: TFakeExtFactory;
  FactoryRef: ITyProcessFactory;
  Host: TTyExtensionHost;
  Reason: string;
begin
  Factory := TFakeExtFactory.Create;
  FactoryRef := Factory;
  Host := TTyExtensionHost.Create(FactoryRef, 'extdemo.exe',
    'demo-ext.hello', 2);
  try
    AssertTrue('install holds', Host.Install(Reason));
    AssertTrue('resolve holds', Host.Resolve(Reason));
    AssertTrue('enable holds', Host.Enable(Reason));
    AssertTrue('the owned command activates',
      Host.TryActivateForCommand('demo-ext.hello', Reason));
    Factory.Runner.Crash;
    Host.Poll;
    Factory.Runner.Crash;
    Host.Poll;
    Factory.Runner.Crash;
    Host.Poll;
    AssertTrue('bounded crashes quarantine',
      Host.State = exsQuarantined);
    AssertFalse('quarantine stops routing', Host.IsRouting);
    AssertFalse('crash handling never touches documents',
      Host.DocumentsTouched);
    AssertTrue('the quarantine names the crash',
      Pos('crash', LowerCase(Host.LastReason)) > 0);
  finally
    Host.Free;
  end;
end;

procedure TExtHostTests.DisableStopsRouting;
var
  Factory: TFakeExtFactory;
  FactoryRef: ITyProcessFactory;
  Host: TTyExtensionHost;
  Reason: string;
begin
  Factory := TFakeExtFactory.Create;
  FactoryRef := Factory;
  Host := TTyExtensionHost.Create(FactoryRef, 'extdemo.exe',
    'demo-ext.hello', 2);
  try
    AssertTrue('install holds', Host.Install(Reason));
    AssertTrue('resolve holds', Host.Resolve(Reason));
    AssertTrue('enable holds', Host.Enable(Reason));
    AssertTrue('the owned command activates',
      Host.TryActivateForCommand('demo-ext.hello', Reason));
    Host.Disable;
    AssertFalse('disable stops routing', Host.IsRouting);
    AssertTrue('disable parks the host',
      Host.State = exsDeactivated);
  finally
    Host.Free;
  end;
end;

initialization
  RegisterTest(TExtHostTests);

end.
