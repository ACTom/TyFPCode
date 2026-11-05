unit test_diagcollector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.diag.collector;

type
  TFakeDiagRunner = class(TInterfacedObject, ITyProcessRunner)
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
    procedure Answer(const AText: UTF8String);
    procedure Crash;
    property Written: TStringList read FWritten;
  end;

  TFakeDiagFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FRunner: TFakeDiagRunner;
    FRunnerRef: ITyProcessRunner;
  public
    function CreateRunner: ITyProcessRunner;
    property Runner: TFakeDiagRunner read FRunner;
  end;

  TDiagCollectorTests = class(TTestCase)
  published
    procedure BoundedStorageDropsWithCountsKept;
    procedure PausePlusResumeKeepsMarks;
    procedure CrashKeepsFinalizedPartials;
  end;

implementation

constructor TFakeDiagRunner.Create;
begin
  inherited Create;
  FWritten := TStringList.Create;
end;

destructor TFakeDiagRunner.Destroy;
begin
  FWritten.Free;
  inherited Destroy;
end;

function TFakeDiagRunner.IsRunning: Boolean;
begin
  Result := FRunning and not FExited;
end;

function TFakeDiagRunner.OwnedProcessId: DWord;
begin
  Result := 0;
end;

function TFakeDiagRunner.StopOutcome: TProcessStopOutcome;
begin
  Result := psoNone;
end;

procedure TFakeDiagRunner.Detach;
begin
  FRunning := False;
end;

procedure TFakeDiagRunner.Poll;
begin
end;

procedure TFakeDiagRunner.RequestStop;
begin
  FRunning := False;
end;

procedure TFakeDiagRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FOnChunk := AOnChunk;
end;

procedure TFakeDiagRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FOnExit := AOnExit;
end;

procedure TFakeDiagRunner.Start(const ASpec: TProcessSpec);
begin
  FRunning := True;
  FExited := False;
end;

procedure TFakeDiagRunner.WriteLine(const AText: string);
begin
  FWritten.Add(AText);
end;

procedure TFakeDiagRunner.Answer(const AText: UTF8String);
begin
  if Assigned(FOnChunk) then
    FOnChunk(Self, AText, False);
end;

procedure TFakeDiagRunner.Crash;
begin
  FExited := True;
  FRunning := False;
  if Assigned(FOnExit) then
    FOnExit(Self, 1);
end;

function TFakeDiagFactory.CreateRunner: ITyProcessRunner;
begin
  FRunner := TFakeDiagRunner.Create;
  FRunnerRef := FRunner;
  Result := FRunnerRef;
end;

procedure TDiagCollectorTests.BoundedStorageDropsWithCountsKept;
var
  Collector: TTyDiagCollector;
  Factory: TFakeDiagFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
begin
  Factory := TFakeDiagFactory.Create;
  FactoryRef := Factory;
  Collector := TTyDiagCollector.Create(FactoryRef,
    'diag-collector.exe', 16, 1000);
  try
    AssertTrue('the collector starts', Collector.Start(Reason));
    Factory.Runner.Answer(UTF8String(
      'SAMPLE cpu=10 mem=20' + #10 +
      'SAMPLE cpu=11 mem=21' + #10 +
      'SAMPLE cpu=12 mem=22' + #10));
    Collector.Poll;
    AssertTrue('bounded storage drops with counts kept',
      Collector.DroppedBytes > 0);
    AssertTrue('kept samples stay readable',
      Collector.SampleCount > 0);
    AssertTrue('the loss names the bound',
      Pos('bound', Collector.LossReason) > 0);
  finally
    Collector.Free;
  end;
end;

procedure TDiagCollectorTests.PausePlusResumeKeepsMarks;
var
  Collector: TTyDiagCollector;
  Factory: TFakeDiagFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
begin
  Factory := TFakeDiagFactory.Create;
  FactoryRef := Factory;
  Collector := TTyDiagCollector.Create(FactoryRef,
    'diag-collector.exe', 65536, 1000);
  try
    AssertTrue('the collector starts', Collector.Start(Reason));
    Collector.Pause;
    Factory.Runner.Answer(UTF8String('MARK warmup' + #10));
    Collector.Poll;
    Collector.Resume;
    Factory.Runner.Answer(UTF8String('MARK steady' + #10));
    Collector.Poll;
    AssertEquals('both marks survive pause plus resume', 2,
      Collector.MarkCount);
    AssertEquals('the first mark survives', 'warmup',
      Collector.MarkText(0));
  finally
    Collector.Free;
  end;
end;

procedure TDiagCollectorTests.CrashKeepsFinalizedPartials;
var
  Collector: TTyDiagCollector;
  Factory: TFakeDiagFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
begin
  Factory := TFakeDiagFactory.Create;
  FactoryRef := Factory;
  Collector := TTyDiagCollector.Create(FactoryRef,
    'diag-collector.exe', 65536, 1000);
  try
    AssertTrue('the collector starts', Collector.Start(Reason));
    Factory.Runner.Answer(UTF8String('SAMPLE cpu=10 mem=20' + #10));
    Collector.Poll;
    Factory.Runner.Crash;
    Collector.Poll;
    AssertTrue('crash keeps finalized partials',
      Collector.SampleCount > 0);
    AssertTrue('the crash is named',
      Pos('exited', Collector.LastReason) > 0);
  finally
    Collector.Free;
  end;
end;

initialization
  RegisterTest(TDiagCollectorTests);

end.
