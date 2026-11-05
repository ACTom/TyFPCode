unit test_testadapter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.test.adapter, tyfpcode.test.catalog;

type
  TFakeTestRunner = class(TInterfacedObject, ITyProcessRunner)
  private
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

  TFakeTestFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FRunner: TFakeTestRunner;
    FRunnerRef: ITyProcessRunner;
  public
    function CreateRunner: ITyProcessRunner;
    property Runner: TFakeTestRunner read FRunner;
  end;

  TTestAdapterTests = class(TTestCase)
  published
    procedure ListParsesToCatalogEntries;
    procedure SelectedRunReturnsOnlySelectedStates;
    procedure CrashKeepsCompletedResults;
  end;

implementation

constructor TFakeTestRunner.Create;
begin
  inherited Create;
  FWritten := TStringList.Create;
end;

destructor TFakeTestRunner.Destroy;
begin
  FWritten.Free;
  inherited Destroy;
end;

function TFakeTestRunner.IsRunning: Boolean;
begin
  Result := FRunning and not FExited;
end;

function TFakeTestRunner.OwnedProcessId: DWord;
begin
  Result := 0;
end;

function TFakeTestRunner.StopOutcome: TProcessStopOutcome;
begin
  Result := psoNone;
end;

procedure TFakeTestRunner.Detach;
begin
  FRunning := False;
end;

procedure TFakeTestRunner.Poll;
begin
end;

procedure TFakeTestRunner.RequestStop;
begin
  FRunning := False;
end;

procedure TFakeTestRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FOnChunk := AOnChunk;
end;

procedure TFakeTestRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FOnExit := AOnExit;
end;

procedure TFakeTestRunner.Start(const ASpec: TProcessSpec);
begin
  FSpec := ASpec;
  FRunning := True;
  FExited := False;
end;

procedure TFakeTestRunner.WriteLine(const AText: string);
begin
  FWritten.Add(AText);
end;

procedure TFakeTestRunner.Answer(const AText: UTF8String);
begin
  if Assigned(FOnChunk) then
    FOnChunk(Self, AText, False);
end;

procedure TFakeTestRunner.Crash;
begin
  FExited := True;
  FRunning := False;
  if Assigned(FOnExit) then
    FOnExit(Self, 1);
end;

function TFakeTestFactory.CreateRunner: ITyProcessRunner;
begin
  FRunner := TFakeTestRunner.Create;
  FRunnerRef := FRunner;
  Result := FRunnerRef;
end;

procedure TTestAdapterTests.ListParsesToCatalogEntries;
var
  Adapter: TTyTestAdapter;
  Catalog: TTyTestCatalog;
  Factory: TFakeTestFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
begin
  Factory := TFakeTestFactory.Create;
  FactoryRef := Factory;
  Adapter := TTyTestAdapter.Create(FactoryRef, 'test-adapter.exe');
  Catalog := TTyTestCatalog.Create;
  try
    AssertTrue('the adapter starts', Adapter.Start);
    Adapter.SetCapabilities([tacList, tacRun, tacFilter]);
    AssertTrue('the list request sends', Adapter.RequestList(Reason) > 0);
    Factory.Runner.Answer(UTF8String(
      'LIST <tests><test name="TMathTests.Adds"/>' +
      '<test name="TMathTests.Divides"/></tests>' + #10));
    Adapter.Poll;
    AssertEquals('two tests list', 2, Adapter.ListedCount);
    Adapter.ImportList(Catalog, 'demo.lpi', 'tests.exe', 'ctx-a');
    AssertEquals('two tests reach the catalog', 2, Catalog.TestCount);
    AssertTrue('the first test resolves',
      Catalog.HasVariant('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a'));
  finally
    Catalog.Free;
    Adapter.Free;
  end;
end;

procedure TTestAdapterTests.SelectedRunReturnsOnlySelectedStates;
var
  Adapter: TTyTestAdapter;
  Factory: TFakeTestFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
begin
  Factory := TFakeTestFactory.Create;
  FactoryRef := Factory;
  Adapter := TTyTestAdapter.Create(FactoryRef, 'test-adapter.exe');
  try
    AssertTrue('the adapter starts', Adapter.Start);
    Adapter.SetCapabilities([tacList, tacRun, tacFilter]);
    AssertTrue('the filtered run sends',
      Adapter.RequestRun('TMathTests.Adds', Reason) > 0);
    Factory.Runner.Answer(UTF8String(
      'RESULT TMathTests.Adds=passed' + #10 +
      'RESULT TMathTests.Divides=failed' + #10));
    Adapter.Poll;
    AssertEquals('only the selected test completes', 1,
      Adapter.CompletedCount);
    AssertEquals('the selected test keeps its name', 'TMathTests.Adds',
      Adapter.CompletedName(0));
    AssertEquals('the selected test keeps its state', 'passed',
      Adapter.CompletedState(0));
  finally
    Adapter.Free;
  end;
end;

procedure TTestAdapterTests.CrashKeepsCompletedResults;
var
  Adapter: TTyTestAdapter;
  Factory: TFakeTestFactory;
  FactoryRef: ITyProcessFactory;
  Reason: string;
begin
  Factory := TFakeTestFactory.Create;
  FactoryRef := Factory;
  Adapter := TTyTestAdapter.Create(FactoryRef, 'test-adapter.exe');
  try
    AssertTrue('the adapter starts', Adapter.Start);
    Adapter.SetCapabilities([tacList, tacRun, tacFilter]);
    AssertTrue('the run sends', Adapter.RequestRun('', Reason) > 0);
    Factory.Runner.Answer(UTF8String('RESULT TMathTests.Adds=passed' + #10));
    Adapter.Poll;
    Factory.Runner.Crash;
    Adapter.Poll;
    AssertTrue('the crash surfaces', Adapter.Crashed);
    AssertEquals('completed results survive the crash', 1,
      Adapter.CompletedCount);
    AssertEquals('the surviving test keeps its state', 'passed',
      Adapter.CompletedState(0));
  finally
    Adapter.Free;
  end;
end;

initialization
  RegisterTest(TTestAdapterTests);

end.
