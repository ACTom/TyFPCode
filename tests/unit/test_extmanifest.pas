unit test_extmanifest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.manifest;

type
  TExtManifestTests = class(TTestCase)
  published
    procedure ValidManifestValidatesWithNamespacedCommands;
    procedure UnconditionalStartupRefusesByName;
    procedure IncompatibleProtocolRangeRefusesNamingRange;
  end;

implementation

procedure TExtManifestTests.ValidManifestValidatesWithNamespacedCommands;
var
  Manifest: TTyExtensionManifest;
  Reason: string;
begin
  Manifest := TTyExtensionManifest.Create;
  try
    Manifest.SetIdentity('demo-ext', 'TyFPCode', '1.0.0');
    Manifest.SetProtocolRange(1, 0);
    Manifest.AddCommand('hello', 'Say hello');
    Manifest.AddActivation(exaOnCommand, 'demo-ext.hello');
    AssertTrue('a valid manifest validates',
      Manifest.TryValidate(1, 0, Reason));
    AssertEquals('one command is contributed', 1,
      Manifest.CommandCount);
    AssertEquals('command ids carry the extension namespace',
      'demo-ext.hello', Manifest.CommandId(0));
  finally
    Manifest.Free;
  end;
end;

procedure TExtManifestTests.UnconditionalStartupRefusesByName;
var
  Manifest: TTyExtensionManifest;
  Reason: string;
begin
  Manifest := TTyExtensionManifest.Create;
  try
    Manifest.SetIdentity('eager-ext', 'TyFPCode', '1.0.0');
    Manifest.SetProtocolRange(1, 0);
    Manifest.AddCommand('hello', 'Say hello');
    Manifest.AddActivation(exaStartup, '');
    AssertFalse('unconditional startup refuses',
      Manifest.TryValidate(1, 0, Reason));
    AssertTrue('the refusal names the startup rule',
      Pos('startup', LowerCase(Reason)) > 0);
  finally
    Manifest.Free;
  end;
end;

procedure TExtManifestTests.IncompatibleProtocolRangeRefusesNamingRange;
var
  Manifest: TTyExtensionManifest;
  Reason: string;
begin
  Manifest := TTyExtensionManifest.Create;
  try
    Manifest.SetIdentity('future-ext', 'TyFPCode', '2.0.0');
    Manifest.SetProtocolRange(2, 0);
    Manifest.AddCommand('hello', 'Say hello');
    Manifest.AddActivation(exaOnCommand, 'future-ext.hello');
    AssertFalse('a future protocol range refuses',
      Manifest.TryValidate(1, 0, Reason));
    AssertTrue('the refusal names the range',
      Pos('2', Reason) > 0);
  finally
    Manifest.Free;
  end;
end;

initialization
  RegisterTest(TExtManifestTests);

end.
