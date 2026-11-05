unit test_exttrust;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.trust;

type
  TExtTrustTests = class(TTestCase)
  published
    procedure ProvenanceKeepsHashesWithLicenses;
    procedure FailedUpdatesKeepOldRouting;
    procedure IncompatibleGenerationsRefuseNamingMismatch;
  end;

implementation

procedure TExtTrustTests.ProvenanceKeepsHashesWithLicenses;
var
  Trust: TTyExtensionTrust;
begin
  Trust := TTyExtensionTrust.Create;
  try
    Trust.SetProvenance('demo-ext', 'hash-demo', 'MIT', 'run-activate');
    Trust.AddCapability('workspace.read');
    AssertEquals('the hash is kept', 'hash-demo', Trust.Hash);
    AssertTrue('the license is kept',
      Pos('MIT', Trust.License) > 0);
    AssertTrue('the capability is kept',
      Pos('workspace.read', Trust.CapabilitiesText) > 0);
  finally
    Trust.Free;
  end;
end;

procedure TExtTrustTests.FailedUpdatesKeepOldRouting;
var
  Update: TTyExtensionUpdate;
  Reason: string;
begin
  Update := TTyExtensionUpdate.Create;
  try
    Update.StartInstalled(1);
    AssertTrue('the old generation routes',
      Update.IsRoutingTo(1));
    Update.BeginUpdate(2);
    AssertFalse('a sick generation never takes routing',
      Update.TryActivateGeneration(2, False, Reason));
    AssertTrue('routing stays on the old generation',
      Update.IsRoutingTo(1));
    AssertFalse('nothing routes to the failed generation',
      Update.IsRoutingTo(2));
  finally
    Update.Free;
  end;
end;

procedure TExtTrustTests.IncompatibleGenerationsRefuseNamingMismatch;
var
  Update: TTyExtensionUpdate;
  Reason: string;
begin
  Update := TTyExtensionUpdate.Create;
  try
    Update.StartInstalled(1);
    Update.BeginUpdate(3);
    AssertFalse('a major jump refuses',
      Update.TryActivateGeneration(3, True, Reason, 1, 3));
    AssertTrue('the refusal names the mismatch',
      Pos('mismatch', LowerCase(Reason)) > 0);
  finally
    Update.Free;
  end;
end;

initialization
  RegisterTest(TExtTrustTests);

end.
