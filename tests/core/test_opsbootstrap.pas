unit test_opsbootstrap;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.bootstrap;

type
  TOpsBootstrapTests = class(TTestCase)
  published
    procedure StagesCompleteInOrderToEditable;
    procedure MalformedSettingsQuarantineWithoutBlockingOpen;
    procedure MigrationGateRefusesIncompatibleBeforeConsume;
  end;

implementation

procedure TOpsBootstrapTests.StagesCompleteInOrderToEditable;
var
  Bootstrap: TTyOpsBootstrap;
  Report: string;
begin
  Bootstrap := TTyOpsBootstrap.Create;
  try
    AssertTrue('clean bootstrap reaches editable',
      Bootstrap.TryReachEditable(True, True, False, True, True, Report));
    AssertTrue('the report opens with intent',
      Pos('intent', LowerCase(Report)) > 0);
    AssertTrue('the report closes with editable',
      Pos('editable', LowerCase(Report)) > 0);
    AssertTrue('intent precedes editable',
      Pos('intent', LowerCase(Report)) < Pos('editable', LowerCase(Report)));
  finally
    Bootstrap.Free;
  end;
end;

procedure TOpsBootstrapTests.MalformedSettingsQuarantineWithoutBlockingOpen;
var
  Bootstrap: TTyOpsBootstrap;
  Report: string;
begin
  Bootstrap := TTyOpsBootstrap.Create;
  try
    AssertTrue('quarantine still opens',
      Bootstrap.QuarantineMalformed('<broken', Report));
    AssertTrue('the verdict names quarantine',
      Pos('quarantine', LowerCase(Report)) > 0);
  finally
    Bootstrap.Free;
  end;
end;

procedure TOpsBootstrapTests.MigrationGateRefusesIncompatibleBeforeConsume;
var
  Bootstrap: TTyOpsBootstrap;
  Report: string;
begin
  Bootstrap := TTyOpsBootstrap.Create;
  try
    AssertFalse('failed migration never reaches editable',
      Bootstrap.TryReachEditable(True, True, True, False, True, Report));
    AssertTrue('the refusal names migration',
      Pos('migration', LowerCase(Report)) > 0);
  finally
    Bootstrap.Free;
  end;
end;

initialization
  RegisterTest(TOpsBootstrapTests);

end.
