unit test_opsshutdown;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.shutdown;

type
  TOpsShutdownTests = class(TTestCase)
  published
    procedure SnapshotsPrecedeDecisions;
    procedure TimeoutKeepsRecoveryWithReport;
    procedure OwnershipReleasesAfterSave;
  end;

implementation

procedure TOpsShutdownTests.SnapshotsPrecedeDecisions;
var
  Shutdown: TTyOpsShutdown;
  SnapshotsFirst, OwnershipReleased: Boolean;
  Report: string;
begin
  Shutdown := TTyOpsShutdown.Create;
  try
    AssertTrue('dirty close coordinates',
      Shutdown.TryClose(True, False, SnapshotsFirst, OwnershipReleased, Report));
    AssertTrue('snapshots persist before decisions', SnapshotsFirst);
  finally
    Shutdown.Free;
  end;
end;

procedure TOpsShutdownTests.TimeoutKeepsRecoveryWithReport;
var
  Shutdown: TTyOpsShutdown;
  SnapshotsFirst, OwnershipReleased: Boolean;
  Report: string;
begin
  Shutdown := TTyOpsShutdown.Create;
  try
    AssertTrue('timeout close coordinates',
      Shutdown.TryClose(True, True, SnapshotsFirst, OwnershipReleased, Report));
    AssertFalse('timeout never silently releases ownership', OwnershipReleased);
    AssertTrue('the verdict names recovery',
      Pos('recovery', LowerCase(Report)) > 0);
  finally
    Shutdown.Free;
  end;
end;

procedure TOpsShutdownTests.OwnershipReleasesAfterSave;
var
  Shutdown: TTyOpsShutdown;
  SnapshotsFirst, OwnershipReleased: Boolean;
  Report: string;
begin
  Shutdown := TTyOpsShutdown.Create;
  try
    AssertTrue('clean close coordinates',
      Shutdown.TryClose(False, False, SnapshotsFirst, OwnershipReleased, Report));
    AssertTrue('ownership releases after save', OwnershipReleased);
    AssertTrue('the verdict names ownership',
      Pos('ownership', LowerCase(Report)) > 0);
  finally
    Shutdown.Free;
  end;
end;

initialization
  RegisterTest(TOpsShutdownTests);

end.
