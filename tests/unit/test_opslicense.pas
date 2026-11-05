unit test_opslicense;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.license;

type
  TOpsLicenseTests = class(TTestCase)
  published
    procedure LockedWorksListEveryPinnedDependency;
    procedure ManifestNamesEveryDeliveredBinary;
    procedure StaleManifestRefusesByName;
    procedure CombinedConclusionNamesCoreLicense;
  end;

implementation

procedure TOpsLicenseTests.LockedWorksListEveryPinnedDependency;
var
  License: TTyOpsLicense;
  Index: Integer;
  FoundTyControls, FoundFlat: Boolean;
begin
  License := TTyOpsLicense.Create;
  try
    AssertEquals('five pinned works', 5, License.LockedWorkCount);
    FoundTyControls := False;
    FoundFlat := False;
    for Index := 0 to License.LockedWorkCount - 1 do
    begin
      if License.LockedWorkId(Index) = 'TyControls' then
        FoundTyControls := True;
      if License.LockedWorkId(Index) = 'ATFlatControls' then
        FoundFlat := True;
    end;
    AssertTrue('TyControls is listed', FoundTyControls);
    AssertTrue('ATFlatControls is listed', FoundFlat);
  finally
    License.Free;
  end;
end;

procedure TOpsLicenseTests.ManifestNamesEveryDeliveredBinary;
var
  License: TTyOpsLicense;
  Index: Integer;
  Manifest: string;
begin
  License := TTyOpsLicense.Create;
  try
    Manifest := License.ManifestText('rev-1', 'fp-1');
    for Index := 0 to License.DeliveredBinaryCount - 1 do
      AssertTrue('manifest names ' + License.DeliveredBinaryId(Index),
        Pos(License.DeliveredBinaryId(Index), Manifest) > 0);
    AssertTrue('manifest names the cli binary',
      Pos('tyfpcode-cli.exe', Manifest) > 0);
  finally
    License.Free;
  end;
end;

procedure TOpsLicenseTests.StaleManifestRefusesByName;
var
  License: TTyOpsLicense;
  Reason: string;
begin
  License := TTyOpsLicense.Create;
  try
    AssertFalse('a stale manifest never passes',
      License.CheckFresh('empty manifest with nothing listed', Reason));
    AssertTrue('the refusal names the staleness',
      Pos('stale', LowerCase(Reason)) > 0);
  finally
    License.Free;
  end;
end;

procedure TOpsLicenseTests.CombinedConclusionNamesCoreLicense;
var
  License: TTyOpsLicense;
begin
  License := TTyOpsLicense.Create;
  try
    AssertTrue('the conclusion names the core license',
      Pos('GPL', License.CombinedConclusion) > 0);
    AssertTrue('the conclusion names the combined work',
      Pos('combined', LowerCase(License.CombinedConclusion)) > 0);
  finally
    License.Free;
  end;
end;

initialization
  RegisterTest(TOpsLicenseTests);

end.
