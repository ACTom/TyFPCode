unit test_debughealth;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.health;

type
  TDebugHealthTests = class(TTestCase)
  published
    procedure MissingSymbolsRefuseNamingTheRepair;
    procedure IncompatibleAdapterRefusesNamingTheLimitation;
    procedure HealthyAdapterSelectsByHealth;
  end;

implementation

function SampleHealthyAdapter: TTyDebugAdapterHealth;
begin
  Result := Default(TTyDebugAdapterHealth);
  Result.Executable := 'tyfpcode-debugadapter.exe';
  Result.Version := '1.0';
  Result.SupportsOsCpu := True;
  Result.SupportsDebugInfo := True;
  Result.RequiredOptions := '-gw3 -gl';
  Result.Capabilities := 'conditional';
  Result.Limitations := '';
end;

procedure TDebugHealthTests.MissingSymbolsRefuseNamingTheRepair;
var
  Reason, Repair, Step: string;
begin
  AssertFalse('missing symbols refuse',
    TTyDebugPreflight.Run('demo.exe', False, SampleHealthyAdapter,
      Step, Reason, Repair));
  AssertEquals('the refusal stops at symbol verification', 'verify-symbols',
    Step);
  AssertTrue('the refusal names the symbols',
    Pos('symbols', Reason) > 0);
  AssertTrue('the refusal names the repair',
    Pos('rebuild', Repair) > 0);
end;

procedure TDebugHealthTests.IncompatibleAdapterRefusesNamingTheLimitation;
var
  Adapter: TTyDebugAdapterHealth;
  Reason: string;
begin
  Adapter := SampleHealthyAdapter;
  Adapter.SupportsOsCpu := False;
  Adapter.Limitations := 'the adapter has no support on arm-linux';
  AssertFalse('an incompatible adapter refuses',
    TTyDebugPreflight.CheckAdapter(Adapter, Reason));
  AssertTrue('the refusal names the limitation',
    Pos('arm-linux', Reason) > 0);
end;

procedure TDebugHealthTests.HealthyAdapterSelectsByHealth;
var
  Bad, Good: TTyDebugAdapterHealth;
  Picked: Integer;
begin
  Bad := SampleHealthyAdapter;
  Bad.SupportsDebugInfo := False;
  Bad.Limitations := 'the adapter cannot read dwarf debug info';
  Good := SampleHealthyAdapter;
  AssertEquals('the healthy adapter selects by health', 1,
    TTyDebugPreflight.SelectAdapter([Bad, Good], Picked));
  AssertEquals('the healthy candidate wins', 1, Picked);
end;

initialization
  RegisterTest(TDebugHealthTests);

end.
