unit test_capability;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.capability;

type
  TCapabilityTests = class(TTestCase)
  published
    procedure SixHealthStatesKeepTheirDeclaredOrdinals;
    procedure HealthNamesMatchTheSpecTokens;
    procedure CapabilityDisplayNamesAreStable;
    procedure AvailableMeansReadyOrDegraded;
    procedure AReportCarriesIdentifierHealthReasonAndHint;
  end;

implementation

procedure TCapabilityTests.SixHealthStatesKeepTheirDeclaredOrdinals;
begin
  AssertEquals('Ready is the first health state', 0, Ord(tchReady));
  AssertEquals('Degraded is the second health state', 1, Ord(tchDegraded));
  AssertEquals('Missing is the third health state', 2, Ord(tchMissing));
  AssertEquals('Incompatible is the fourth health state', 3,
    Ord(tchIncompatible));
  AssertEquals('NeedsConfiguration is the fifth health state', 4,
    Ord(tchNeedsConfiguration));
  AssertEquals('UnsupportedOnTarget is the sixth health state', 5,
    Ord(tchUnsupportedOnTarget));
  AssertEquals('the health enumeration holds exactly six states', 5,
    Ord(High(TTyCapabilityHealth)));
end;

procedure TCapabilityTests.HealthNamesMatchTheSpecTokens;
begin
  AssertEquals('Ready', CapabilityHealthName(tchReady));
  AssertEquals('Degraded', CapabilityHealthName(tchDegraded));
  AssertEquals('Missing', CapabilityHealthName(tchMissing));
  AssertEquals('Incompatible', CapabilityHealthName(tchIncompatible));
  AssertEquals('NeedsConfiguration',
    CapabilityHealthName(tchNeedsConfiguration));
  AssertEquals('UnsupportedOnTarget',
    CapabilityHealthName(tchUnsupportedOnTarget));
end;

procedure TCapabilityTests.CapabilityDisplayNamesAreStable;
begin
  AssertEquals('Edit Pascal', CapabilityDisplayName(tciEditPascal));
  AssertEquals('Build', CapabilityDisplayName(tciBuild));
  AssertEquals('Run', CapabilityDisplayName(tciRun));
  AssertEquals('the capability enumeration holds exactly three capabilities',
    2, Ord(High(TTyCapabilityId)));
end;

procedure TCapabilityTests.AvailableMeansReadyOrDegraded;
var
  Health: TTyCapabilityHealth;
  Report: TTyCapabilityReport;
begin
  for Health := Low(TTyCapabilityHealth) to High(TTyCapabilityHealth) do
  begin
    Report := MakeCapabilityReport(tciBuild, Health, 'reason', 'hint');
    AssertEquals('availability of ' + CapabilityHealthName(Health),
      Health in [tchReady, tchDegraded], Report.IsAvailable);
  end;
end;

procedure TCapabilityTests.AReportCarriesIdentifierHealthReasonAndHint;
var
  Report: TTyCapabilityReport;
begin
  Report := MakeCapabilityReport(tciRun, tchNeedsConfiguration,
    'The compiler configuration could not be read.',
    'Check that fpc.cfg is readable.');
  AssertEquals('the report keeps its capability', Ord(tciRun),
    Ord(Report.Capability));
  AssertEquals('the report keeps its health', Ord(tchNeedsConfiguration),
    Ord(Report.Health));
  AssertEquals('The compiler configuration could not be read.', Report.Reason);
  AssertEquals('Check that fpc.cfg is readable.', Report.RepairHint);
end;

initialization
  RegisterTest(TCapabilityTests);

end.
