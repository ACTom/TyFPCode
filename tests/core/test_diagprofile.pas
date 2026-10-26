unit test_diagprofile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.diag.profile;

type
  TDiagProfileTests = class(TTestCase)
  published
    procedure OverlayDerivesWithoutTouchingProject;
    procedure MissingToolRefusesNamingRequirement;
    procedure HealthyCollectorSelectsByHealth;
  end;

implementation

procedure TDiagProfileTests.OverlayDerivesWithoutTouchingProject;
var
  NewContext, Reason: string;
  ProjectPath: string;
begin
  ProjectPath := 'demo.lpi';
  AssertTrue('the overlay derives a new context',
    TTyDiagBuildOverlay.DeriveContext(ProjectPath, 'ctx-base',
      '-gh -gl', NewContext, Reason));
  AssertEquals('the project path stays untouched', 'demo.lpi',
    ProjectPath);
  AssertTrue('the new context keeps the base',
    Pos('ctx-base', NewContext) > 0);
  AssertTrue('the new context carries the flags',
    Pos('-gh', NewContext) > 0);
end;

procedure TDiagProfileTests.MissingToolRefusesNamingRequirement;
var
  Health: TTyDiagCollectorHealth;
  Reason: string;
begin
  Health := Default(TTyDiagCollectorHealth);
  Health.Executable := 'missing-collector.exe';
  Health.SupportsOsCpu := True;
  Health.SupportsDebugInfo := True;
  Health.HasPrivilege := False;
  Health.Limitations := 'needs admin privilege';
  AssertFalse('a collector without privilege refuses',
    TTyDiagHealth.CheckCollector(Health, Reason));
  AssertTrue('the refusal names the requirement',
    Pos('privilege', Reason) > 0);
end;

procedure TDiagProfileTests.HealthyCollectorSelectsByHealth;
var
  Bad, Good: TTyDiagCollectorHealth;
  Picked: Integer;
begin
  Bad := Default(TTyDiagCollectorHealth);
  Bad.Executable := 'old-collector.exe';
  Bad.SupportsOsCpu := False;
  Bad.SupportsDebugInfo := True;
  Bad.HasPrivilege := True;
  Good := Default(TTyDiagCollectorHealth);
  Good.Executable := 'good-collector.exe';
  Good.SupportsOsCpu := True;
  Good.SupportsDebugInfo := True;
  Good.HasPrivilege := True;
  AssertEquals('the healthy collector selects', 1,
    TTyDiagHealth.SelectHealthy([Bad, Good], Picked));
  AssertEquals('the healthy index is picked', 1, Picked);
end;

initialization
  RegisterTest(TDiagProfileTests);

end.
