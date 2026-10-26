unit test_diagheaptrc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.diag.heaptrc;

type
  TDiagHeapTrcTests = class(TTestCase)
  published
    procedure LeakGroupsMergeEqualStacks;
    procedure InvalidFreeMapsToSourceSpan;
    procedure UnfreedBlocksNeverClaimObjectGraph;
  end;

implementation

procedure TDiagHeapTrcTests.LeakGroupsMergeEqualStacks;
var
  Report: TTyHeapTrcReport;
begin
  Report := TTyHeapTrcReport.Create;
  try
    Report.NoteLeak(100, 'main.pas:10|foo');
    Report.NoteLeak(200, 'main.pas:10|foo');
    Report.NoteProcessGrowth(500);
    AssertEquals('equal stacks merge to one group', 1,
      Report.LeakGroupCount);
    AssertEquals('merged bytes total', 300, Report.LeakGroupBytes(0));
    AssertEquals('merged count totals', 2, Report.LeakGroupCalls(0));
    AssertEquals('growth never becomes a leak group', 1,
      Report.LeakGroupCount);
  finally
    Report.Free;
  end;
end;

procedure TDiagHeapTrcTests.InvalidFreeMapsToSourceSpan;
var
  Report: TTyHeapTrcReport;
begin
  Report := TTyHeapTrcReport.Create;
  try
    Report.NoteInvalidFree('main.pas:20|Bar', 'main.pas(20,5)');
    AssertEquals('one diagnostic appears', 1, Report.DiagnosticCount);
    AssertTrue('the diagnostic keeps its span',
      Pos('main.pas(20,5)', Report.DiagnosticText(0)) > 0);
  finally
    Report.Free;
  end;
end;

procedure TDiagHeapTrcTests.UnfreedBlocksNeverClaimObjectGraph;
var
  Report: TTyHeapTrcReport;
begin
  Report := TTyHeapTrcReport.Create;
  try
    Report.NoteLeak(64, 'main.pas:30|Baz');
    AssertFalse('unfreed blocks never claim an object graph',
      Report.ClaimsObjectGraph);
    AssertEquals('leaks keep their own class', 'leak-report',
      Report.MeasurementClassForLeaks);
  finally
    Report.Free;
  end;
end;

initialization
  RegisterTest(TDiagHeapTrcTests);

end.
