unit test_extsettings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.settings;

type
  TExtSettingsTests = class(TTestCase)
  published
    procedure DefaultsApplyUnderNamespacedKeys;
    procedure MistypedValuesRefuseNamingKey;
    procedure SecretEntriesRefuseWithSecretNamed;
  end;

implementation

procedure TExtSettingsTests.DefaultsApplyUnderNamespacedKeys;
var
  Settings: TTyExtensionSettings;
  Reason: string;
begin
  Settings := TTyExtensionSettings.Create('demo-ext');
  try
    Settings.AddTextSetting('greeting', 'hello');
    AssertEquals('namespaced keys carry the extension',
      'demo-ext.greeting', Settings.NamespacedKey('greeting'));
    AssertEquals('defaults apply', 'hello',
      Settings.DefaultFor('greeting'));
    AssertTrue('a valid value validates',
      Settings.TryValidate('greeting', 'hi', Reason));
  finally
    Settings.Free;
  end;
end;

procedure TExtSettingsTests.MistypedValuesRefuseNamingKey;
var
  Settings: TTyExtensionSettings;
  Reason: string;
begin
  Settings := TTyExtensionSettings.Create('demo-ext');
  try
    Settings.AddNumberSetting('retries', '3');
    AssertFalse('a mistyped number refuses',
      Settings.TryValidate('retries', 'many', Reason));
    AssertTrue('the refusal names the key',
      Pos('retries', Reason) > 0);
  finally
    Settings.Free;
  end;
end;

procedure TExtSettingsTests.SecretEntriesRefuseWithSecretNamed;
var
  Settings: TTyExtensionSettings;
  Reason: string;
begin
  Settings := TTyExtensionSettings.Create('demo-ext');
  try
    Settings.AddTextSetting('api-secret', 'none');
    AssertFalse('a secret never enters settings',
      Settings.TryValidate('api-secret', 's3cr3t', Reason));
    AssertTrue('the refusal names the secret',
      Pos('secret', LowerCase(Reason)) > 0);
  finally
    Settings.Free;
  end;
end;

initialization
  RegisterTest(TExtSettingsTests);

end.
