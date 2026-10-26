unit tyfpcode.ops.budgets;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsBudgets = class
  public
    function BudgetCount: Integer;
    function BudgetId(AIndex: Integer): string;
    function ThresholdOf(const ABudgetId: string): string;
    function IsKnown(const ABudgetId: string): Boolean;
    function RecordMeasurement(const ABudgetId, AObserved: string;
      APassed: Boolean; out ARecord: string): Boolean;
    function TrySetThreshold(const ABudgetId, ANewThreshold: string;
      ADecisionRecord: Boolean; out AReason: string): Boolean;
  end;

implementation

const
  BudgetIds: array[0..14] of string = (
    'noop-roundtrip',
    'revision-loss',
    'host-exit',
    'install-restart',
    'input-paint',
    'warm-editable',
    'cold-editable',
    'warm-completion',
    'gesture',
    'commit',
    'build-overhead',
    'quiescent-cpu',
    'soak',
    'keyboard',
    'journeys'
  );
  BudgetThresholds: array[0..14] of string = (
    '100 percent unchanged',
    'zero',
    'zero',
    'zero',
    'p95 16ms p99 50ms',
    'p95 2s',
    'p95 5s',
    'p95 150ms',
    'p95 33ms',
    'p95 200ms',
    '5 percent over direct tool',
    'sustained below 1 percent',
    'no unbounded growth over 8h',
    '100 percent',
    '100 percent pass'
  );

function TTyOpsBudgets.BudgetCount: Integer;
begin
  Result := Length(BudgetIds);
end;

function TTyOpsBudgets.BudgetId(AIndex: Integer): string;
begin
  Result := BudgetIds[AIndex];
end;

function TTyOpsBudgets.IsKnown(const ABudgetId: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(BudgetIds) to High(BudgetIds) do
    if BudgetIds[Index] = ABudgetId then
      Exit(True);
  Result := False;
end;

function TTyOpsBudgets.ThresholdOf(const ABudgetId: string): string;
var
  Index: Integer;
begin
  for Index := Low(BudgetIds) to High(BudgetIds) do
    if BudgetIds[Index] = ABudgetId then
      Exit(BudgetThresholds[Index]);
  Result := '';
end;

function TTyOpsBudgets.RecordMeasurement(const ABudgetId,
  AObserved: string; APassed: Boolean; out ARecord: string): Boolean;
begin
  if not IsKnown(ABudgetId) then
  begin
    ARecord := 'unknown budget "' + ABudgetId + '" was refused.';
    Exit(False);
  end;
  if APassed then
    ARecord := 'budget ' + ABudgetId + ' observed ' + AObserved + ': pass.'
  else
    ARecord := 'budget ' + ABudgetId + ' observed ' + AObserved + ': fail.';
  Result := True;
end;

function TTyOpsBudgets.TrySetThreshold(const ABudgetId,
  ANewThreshold: string; ADecisionRecord: Boolean;
  out AReason: string): Boolean;
begin
  if not IsKnown(ABudgetId) then
  begin
    AReason := 'unknown budget "' + ABudgetId + '" was refused.';
    Exit(False);
  end;
  if not ADecisionRecord then
  begin
    AReason := 'budget ' + ABudgetId + ' keeps "' + ThresholdOf(ABudgetId) +
      '": threshold edits need a decision record and were refused.';
    Exit(False);
  end;
  AReason := 'budget ' + ABudgetId + ' moves to "' + ANewThreshold +
    '" under a decision record.';
  Result := True;
end;

end.
