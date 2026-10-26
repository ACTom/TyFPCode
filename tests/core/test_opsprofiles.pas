unit test_opsprofiles;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.profiles;

type
  TOpsProfilesTests = class(TTestCase)
  published
    procedure ProvenanceResolvesThroughScopes;
    procedure TemporaryProfileNeverTouchesNormal;
    procedure MigrationFailureKeepsOldState;
    procedure PortablePathsStayRelative;
  end;

implementation

procedure TOpsProfilesTests.ProvenanceResolvesThroughScopes;
var
  Profiles: TTyOpsProfiles;
  Value, Provenance: string;
begin
  Profiles := TTyOpsProfiles.Create;
  try
    Profiles.SetScopeValue('defaults', 'theme', 'light');
    Profiles.SetScopeValue('user', 'theme', 'dark');
    Profiles.SetScopeValue('workspace', 'theme', 'contrast');
    AssertTrue('resolution finds the key',
      Profiles.TryResolve('theme', Value, Provenance));
    AssertEquals('workspace wins over user plus defaults',
      'contrast', Value);
    AssertEquals('provenance names the winning scope',
      'workspace', Provenance);
  finally
    Profiles.Free;
  end;
end;

procedure TOpsProfilesTests.TemporaryProfileNeverTouchesNormal;
var
  Profiles: TTyOpsProfiles;
  Reason: string;
begin
  Profiles := TTyOpsProfiles.Create;
  try
    Profiles.SetNormalRoot('C:' + PathDelim + 'normal');
    Profiles.SetTempRoot('C:' + PathDelim + 'temp-profile');
    AssertTrue('temp write stays under temp',
      Profiles.TryWriteTemp('settings.json', '{}', Reason));
    AssertFalse('temp root is not under normal',
      Profiles.IsTempUnderNormal);
    AssertFalse('normal root is not under temp',
      Profiles.IsNormalUnderTemp);
  finally
    Profiles.Free;
  end;
end;

procedure TOpsProfilesTests.MigrationFailureKeepsOldState;
var
  Profiles: TTyOpsProfiles;
  Reason: string;
begin
  Profiles := TTyOpsProfiles.Create;
  try
    Profiles.SetScopeValue('user', 'theme', 'dark');
    AssertFalse('failed validation refuses migration',
      Profiles.TryMigrate(False, Reason));
    AssertTrue('the refusal names migration',
      Pos('migration', LowerCase(Reason)) > 0);
    AssertTrue('old state survives the failed migration',
      Profiles.HasScopeValue('user', 'theme'));
  finally
    Profiles.Free;
  end;
end;

procedure TOpsProfilesTests.PortablePathsStayRelative;
var
  Profiles: TTyOpsProfiles;
begin
  Profiles := TTyOpsProfiles.Create;
  try
    Profiles.SetPortableRoot('C:' + PathDelim + 'portable');
    AssertTrue('a relative reference stays portable',
      Profiles.IsPortableReference('extensions/demo'));
    AssertFalse('an absolute machine path never stays portable',
      Profiles.IsPortableReference('C:' + PathDelim + 'Windows'));
  finally
    Profiles.Free;
  end;
end;

initialization
  RegisterTest(TOpsProfilesTests);

end.
