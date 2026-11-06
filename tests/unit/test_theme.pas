unit test_theme;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  TThemeTests = class(TTestCase)
  protected
    procedure TearDown; override;
  published
    procedure TheDarkThemeComesFromTheExecutable;
    procedure TheLightThemeComesFromTheExecutable;
    procedure TheShellSizesAreTheThemes;
    procedure TheEditorColoursAreTheThemes;
    procedure AnUnknownOrEmptyThemeNameIsDark;
    procedure ThemeNamesRoundTrip;
  end;

implementation

uses
  tyControls.Controller, tyfpcode.ui.theme;

const
  DarkSurface = '#1F1F1F';
  LightSurface = '#FFFFFF';

procedure TThemeTests.TearDown;
begin
  ApplyProductTheme(ptDark);
  inherited TearDown;
end;

procedure TThemeTests.TheDarkThemeComesFromTheExecutable;
begin
  ApplyProductTheme(ptDark);
  AssertEquals('the dark surface comes from the embedded theme', DarkSurface,
    UpperCase(TyDefaultController.Model.ResolveToken('--surface')));
  AssertTrue('the active theme is dark', ActiveProductTheme = ptDark);
end;

procedure TThemeTests.TheLightThemeComesFromTheExecutable;
begin
  ApplyProductTheme(ptLight);
  AssertEquals('the light surface comes from the embedded theme', LightSurface,
    UpperCase(TyDefaultController.Model.ResolveToken('--surface')));
  AssertTrue('the active theme is light', ActiveProductTheme = ptLight);
end;

procedure TThemeTests.TheShellSizesAreTheThemes;
var
  Theme: TTyProductTheme;
begin
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
  begin
    ApplyProductTheme(Theme);
    AssertEquals('the activity bar is 48 wide in ' + ProductThemeName(Theme),
      '48px', TyDefaultController.Model.ResolveToken('--toolwindow-strip-size'));
    AssertEquals('a side bar title row is 35 high in ' +
      ProductThemeName(Theme), '35px',
      TyDefaultController.Model.ResolveToken('--toolwindow-header-height'));
    AssertEquals('a list row is 22 high in ' + ProductThemeName(Theme),
      '22px', TyDefaultController.Model.ResolveToken('--row-height'));
  end;
end;

procedure TThemeTests.TheEditorColoursAreTheThemes;
const
  EditorTokens: array[0..11] of string = ('--code-bg', '--code-ink',
    '--code-selection-bg', '--code-selection-ink', '--code-gutter-bg',
    '--code-gutter-ink', '--code-current-line-bg', '--code-caret',
    '--code-gutter-caret-bg', '--code-gutter-fold-bg',
    '--code-gutter-separator', '--code-border');
var
  Theme: TTyProductTheme;
  Token: string;
begin
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
  begin
    ApplyProductTheme(Theme);
    for Token in EditorTokens do
      AssertTrue(Token + ' is a colour in ' + ProductThemeName(Theme),
        Pos('#', TyDefaultController.Model.ResolveToken(Token)) = 1);
  end;
end;

procedure TThemeTests.AnUnknownOrEmptyThemeNameIsDark;
begin
  AssertTrue('an empty name is dark', ProductThemeFromName('') = ptDark);
  AssertTrue('an unknown name is dark',
    ProductThemeFromName('solarized') = ptDark);
  AssertTrue('light is light', ProductThemeFromName('Light') = ptLight);
end;

procedure TThemeTests.ThemeNamesRoundTrip;
var
  Theme: TTyProductTheme;
begin
  AssertEquals('dark', ProductThemeName(ptDark));
  AssertEquals('light', ProductThemeName(ptLight));
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
    AssertTrue(ProductThemeName(Theme) + ' round-trips',
      ProductThemeFromName(ProductThemeName(Theme)) = Theme);
end;

initialization
  RegisterTest(TThemeTests);
end.
