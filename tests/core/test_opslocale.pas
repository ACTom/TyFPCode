unit test_opslocale;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.locale;

type
  TOpsLocaleTests = class(TTestCase)
  published
    procedure IdsResolveInBothLocales;
    procedure MissingChineseFallsBackToEnglishVisibly;
    procedure LogicKeysNeverLocalize;
    procedure LocaleSwitchNamesRestartImpact;
  end;

implementation

procedure TOpsLocaleTests.IdsResolveInBothLocales;
var
  Locale: TTyOpsLocale;
begin
  Locale := TTyOpsLocale.Create;
  try
    AssertTrue('english names the shelf',
      Pos('Shelf', Locale.Text('ops.shelf.title', 'en')) > 0);
    AssertTrue('chinese names the shelf without ascii fallback',
      Locale.Text('ops.shelf.title', 'zh-CN') <> Locale.Text('ops.shelf.title', 'en'));
  finally
    Locale.Free;
  end;
end;

procedure TOpsLocaleTests.MissingChineseFallsBackToEnglishVisibly;
var
  Locale: TTyOpsLocale;
begin
  Locale := TTyOpsLocale.Create;
  try
    AssertTrue('fallback carries the english text',
      Pos('Shutdown', Locale.Text('ops.shutdown.only-en', 'zh-CN')) > 0);
    AssertTrue('fallback is marked visibly',
      Pos('en', LowerCase(Locale.Text('ops.shutdown.only-en', 'zh-CN'))) > 0);
  finally
    Locale.Free;
  end;
end;

procedure TOpsLocaleTests.LogicKeysNeverLocalize;
var
  Locale: TTyOpsLocale;
begin
  Locale := TTyOpsLocale.Create;
  try
    AssertEquals('command ids stay invariant', 'doctor',
      Locale.LogicKey('doctor', 'zh-CN'));
    AssertEquals('setting keys stay invariant', 'layout.bottom.page',
      Locale.LogicKey('layout.bottom.page', 'zh-CN'));
  finally
    Locale.Free;
  end;
end;

procedure TOpsLocaleTests.LocaleSwitchNamesRestartImpact;
var
  Locale: TTyOpsLocale;
begin
  Locale := TTyOpsLocale.Create;
  try
    AssertTrue('the switch names restart',
      Pos('restart', LowerCase(Locale.SwitchImpact('zh-CN'))) > 0);
  finally
    Locale.Free;
  end;
end;

initialization
  RegisterTest(TOpsLocaleTests);

end.
