unit test_process_factory;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.process;

type
  TProcessFactoryTests = class(TTestCase)
  private
    FFactory: ITyProcessFactory;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EveryCreatedRunnerIsIdle;
    procedure EachCallProducesADistinctRunner;
    procedure AnIdleRunnerReportsNoStopOutcome;
  end;

implementation

procedure TProcessFactoryTests.SetUp;
begin
  inherited SetUp;
  FFactory := TProcessSessionFactory.Create;
end;

procedure TProcessFactoryTests.TearDown;
begin
  FFactory := nil;
  inherited TearDown;
end;

procedure TProcessFactoryTests.EveryCreatedRunnerIsIdle;
var
  Runner: ITyProcessRunner;
begin
  Runner := FFactory.CreateRunner;
  AssertNotNull('the factory returns a runner', Runner);
  AssertFalse('a runner that was never started is not running',
    Runner.IsRunning);
end;

procedure TProcessFactoryTests.EachCallProducesADistinctRunner;
var
  First, Second: ITyProcessRunner;
begin
  First := FFactory.CreateRunner;
  Second := FFactory.CreateRunner;
  AssertFalse('two runners from one factory are distinct instances',
    First = Second);
end;

procedure TProcessFactoryTests.AnIdleRunnerReportsNoStopOutcome;
var
  Runner: ITyProcessRunner;
begin
  Runner := FFactory.CreateRunner;
  AssertEquals('an idle runner has requested no stop', Ord(psoNone),
    Ord(Runner.StopOutcome));
end;

initialization
  RegisterTest(TProcessFactoryTests);

end.
