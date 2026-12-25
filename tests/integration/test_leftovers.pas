unit test_leftovers;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  TLeftoverTests = class(TTestCase)
  published
    procedure EverySuitePutsTheSettingsBack;
  end;

implementation

uses
  tyfpcode.core.settings, test_support;

procedure TLeftoverTests.EverySuitePutsTheSettingsBack;
var
  Path: string;
begin
  Path := TyFPCodeUserDataDirectory + UserSettingsFileName;
  if FileExists(Path) then
    Fail('a suite left its settings to the next ones: ' + ReadTestFile(Path));
end;

initialization
  RegisterTest(TLeftoverTests);
end.
