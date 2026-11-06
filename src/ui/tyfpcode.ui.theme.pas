unit tyfpcode.ui.theme;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyProductTheme = (ptDark, ptLight);

function ProductThemeFromName(const AName: string): TTyProductTheme;
function ProductThemeName(ATheme: TTyProductTheme): string;
procedure ApplyProductTheme(ATheme: TTyProductTheme);
function ActiveProductTheme: TTyProductTheme;
function StoredProductTheme: TTyProductTheme;

implementation

uses
  LCLType, tyControls.Controller, tyfpcode.core.settings;

const
  ProductThemeNames: array[TTyProductTheme] of string = ('dark', 'light');
  ProductThemeResources: array[TTyProductTheme] of string = (
    'TYFPCODE_THEME_DARK', 'TYFPCODE_THEME_LIGHT');

var
  CurrentTheme: TTyProductTheme = ptDark;

function ProductThemeFromName(const AName: string): TTyProductTheme;
begin
  if SameText(AName, ProductThemeNames[ptLight]) then
    Exit(ptLight);
  Result := ptDark;
end;

function ProductThemeName(ATheme: TTyProductTheme): string;
begin
  Result := ProductThemeNames[ATheme];
end;

function ThemeSource(ATheme: TTyProductTheme): string;
var
  Stream: TResourceStream;
begin
  Stream := TResourceStream.Create(HInstance, ProductThemeResources[ATheme],
    RT_RCDATA);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure ApplyProductTheme(ATheme: TTyProductTheme);
begin
  TyDefaultController.LoadThemeCss(ThemeSource(ATheme));
  CurrentTheme := ATheme;
end;

function ActiveProductTheme: TTyProductTheme;
begin
  Result := CurrentTheme;
end;

function StoredProductTheme: TTyProductTheme;
var
  Settings: TTyUserSettings;
begin
  Settings := TTyUserSettings.Create(TyFPCodeUserDataDirectory);
  try
    Settings.Load;
    Result := ProductThemeFromName(Settings.Theme);
  finally
    Settings.Free;
  end;
end;

end.
