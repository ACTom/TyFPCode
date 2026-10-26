unit test_testhistory;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.test.history;

type
  TTestHistoryTests = class(TTestCase)
  published
    procedure HistoryAccumulatesWithoutErasing;
    procedure OnePassAfterRetryNeverProvesStable;
    procedure StableHistoryProvesStable;
  end;

implementation

procedure TTestHistoryTests.HistoryAccumulatesWithoutErasing;
var
  History: TTyTestHistory;
begin
  History := TTyTestHistory.Create;
  try
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'passed', 12);
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'failed', 15);
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'passed', 11);
    AssertEquals('three results accumulate', 3,
      History.ResultCount('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
        'fp=c1'));
    AssertEquals('the first result survives', 'passed',
      History.ResultAt('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
        'fp=c1', 0));
    AssertEquals('the second result survives', 'failed',
      History.ResultAt('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
        'fp=c1', 1));
  finally
    History.Free;
  end;
end;

procedure TTestHistoryTests.OnePassAfterRetryNeverProvesStable;
var
  History: TTyTestHistory;
begin
  History := TTyTestHistory.Create;
  try
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'failed', 14);
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'failed', 13);
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'passed', 12);
    AssertFalse('one pass after retry never proves stable',
      History.IsProvenStable('demo.lpi|tests.exe|TMathTests.Adds',
        'ctx-a', 'fp=c1'));
    AssertTrue('mixed evidence stays flaky',
      History.IsFlaky('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
        'fp=c1'));
  finally
    History.Free;
  end;
end;

procedure TTestHistoryTests.StableHistoryProvesStable;
var
  History: TTyTestHistory;
begin
  History := TTyTestHistory.Create;
  try
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'passed', 10);
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'passed', 11);
    History.NoteResult('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
      'fp=c1', 'passed', 9);
    AssertTrue('three passes prove stable',
      History.IsProvenStable('demo.lpi|tests.exe|TMathTests.Adds',
        'ctx-a', 'fp=c1'));
    AssertFalse('steady passes never read as flaky',
      History.IsFlaky('demo.lpi|tests.exe|TMathTests.Adds', 'ctx-a',
        'fp=c1'));
  finally
    History.Free;
  end;
end;

initialization
  RegisterTest(TTestHistoryTests);

end.
