unit test_testrun;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.test.run;

type
  TTestRunTests = class(TTestCase)
  published
    procedure CancelRetainsCompletedPlusPartial;
    procedure FailedOnlyRerunSelectsFailures;
    procedure TimeoutMarksTimeoutWithoutLosingPriorPasses;
  end;

implementation

procedure TTestRunTests.CancelRetainsCompletedPlusPartial;
var
  Manager: TTyTestRunManager;
begin
  Manager := TTyTestRunManager.Create;
  try
    Manager.AddTest('TMathTests.Adds');
    Manager.AddTest('TMathTests.Divides');
    Manager.AddTest('TMathTests.Subtracts');
    Manager.StartAll;
    Manager.CompleteTest('TMathTests.Adds', trsPassed);
    Manager.Cancel;
    AssertTrue('the completed test stays passed',
      Manager.StateOf('TMathTests.Adds') = trsPassed);
    AssertTrue('the running test cancels',
      Manager.StateOf('TMathTests.Divides') = trsCancelled);
    AssertTrue('the queued test cancels',
      Manager.StateOf('TMathTests.Subtracts') = trsCancelled);
    AssertEquals('one result survives the cancel', 1,
      Manager.CompletedCount);
  finally
    Manager.Free;
  end;
end;

procedure TTestRunTests.FailedOnlyRerunSelectsFailures;
var
  Manager: TTyTestRunManager;
begin
  Manager := TTyTestRunManager.Create;
  try
    Manager.AddTest('TMathTests.Adds');
    Manager.AddTest('TMathTests.Divides');
    Manager.StartAll;
    Manager.CompleteTest('TMathTests.Adds', trsPassed);
    Manager.CompleteTest('TMathTests.Divides', trsFailed);
    Manager.RerunFailed;
    AssertTrue('the passed test stays passed',
      Manager.StateOf('TMathTests.Adds') = trsPassed);
    AssertTrue('the failed test reruns',
      Manager.StateOf('TMathTests.Divides') = trsRunning);
    AssertEquals('only the failed test reruns', 1, Manager.RunningCount);
  finally
    Manager.Free;
  end;
end;

procedure TTestRunTests.TimeoutMarksTimeoutWithoutLosingPriorPasses;
var
  Manager: TTyTestRunManager;
begin
  Manager := TTyTestRunManager.Create;
  try
    Manager.AddTest('TMathTests.Adds');
    Manager.AddTest('TMathTests.Divides');
    Manager.StartAll;
    Manager.CompleteTest('TMathTests.Adds', trsPassed);
    Manager.TimeoutTest('TMathTests.Divides');
    AssertTrue('the timed out test marks timeout',
      Manager.StateOf('TMathTests.Divides') = trsTimeout);
    AssertTrue('the prior pass survives the timeout',
      Manager.StateOf('TMathTests.Adds') = trsPassed);
    AssertEquals('both outcomes stay recorded', 2, Manager.CompletedCount);
  finally
    Manager.Free;
  end;
end;

initialization
  RegisterTest(TTestRunTests);

end.
