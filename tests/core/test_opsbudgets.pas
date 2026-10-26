unit test_opsbudgets;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.budgets;

type
  TOpsBudgetsTests = class(TTestCase)
  published
    procedure BudgetsListEveryBudgetRow;
    procedure MeasurementsRecordWithVerdicts;
    procedure SilentThresholdEditsRefuseByName;
    procedure UnknownBudgetRefuses;
  end;

implementation

procedure TOpsBudgetsTests.BudgetsListEveryBudgetRow;
var
  Budgets: TTyOpsBudgets;
  Index: Integer;
  FoundSoak, FoundKeyboard: Boolean;
begin
  Budgets := TTyOpsBudgets.Create;
  try
    AssertEquals('fifteen budget rows', 15, Budgets.BudgetCount);
    FoundSoak := False;
    FoundKeyboard := False;
    for Index := 0 to Budgets.BudgetCount - 1 do
    begin
      if Budgets.BudgetId(Index) = 'soak' then
        FoundSoak := True;
      if Budgets.BudgetId(Index) = 'keyboard' then
        FoundKeyboard := True;
    end;
    AssertTrue('soak is listed', FoundSoak);
    AssertTrue('keyboard is listed', FoundKeyboard);
  finally
    Budgets.Free;
  end;
end;

procedure TOpsBudgetsTests.MeasurementsRecordWithVerdicts;
var
  Budgets: TTyOpsBudgets;
  Rec: string;
begin
  Budgets := TTyOpsBudgets.Create;
  try
    AssertTrue('measurement records',
      Budgets.RecordMeasurement('warm-completion', '120ms', True, Rec));
    AssertTrue('the record names the budget',
      Pos('warm-completion', Rec) > 0);
    AssertTrue('the record carries the observation',
      Pos('120ms', Rec) > 0);
  finally
    Budgets.Free;
  end;
end;

procedure TOpsBudgetsTests.SilentThresholdEditsRefuseByName;
var
  Budgets: TTyOpsBudgets;
  Reason: string;
begin
  Budgets := TTyOpsBudgets.Create;
  try
    AssertFalse('silent threshold edits never apply',
      Budgets.TrySetThreshold('soak', 'whatever', False, Reason));
    AssertTrue('the refusal names the decision record',
      Pos('decision record', LowerCase(Reason)) > 0);
  finally
    Budgets.Free;
  end;
end;

procedure TOpsBudgetsTests.UnknownBudgetRefuses;
var
  Budgets: TTyOpsBudgets;
  Rec: string;
begin
  Budgets := TTyOpsBudgets.Create;
  try
    AssertFalse('unknown budgets refuse',
      Budgets.RecordMeasurement('frobnicate', '1ms', True, Rec));
    AssertTrue('the refusal names the budget',
      Pos('frobnicate', LowerCase(Rec)) > 0);
  finally
    Budgets.Free;
  end;
end;

initialization
  RegisterTest(TOpsBudgetsTests);

end.
