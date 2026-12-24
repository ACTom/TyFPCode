unit tyfpcode.ui.theme;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, ATSynEdit, tyControls.Controller;

type
  TTyProductTheme = (ptDark, ptLight);

function ProductThemeFromName(const AName: string): TTyProductTheme;
function ProductThemeName(ATheme: TTyProductTheme): string;
procedure ApplyProductTheme(ATheme: TTyProductTheme);
function ActiveProductTheme: TTyProductTheme;
function StoredProductTheme: TTyProductTheme;
function ThemeTokenColor(const AName: string): TColor;
function EditorScrollbarTheme: TTyStyleController;
procedure ApplyEditorTheme(AEditor: TATSynEdit);

implementation

uses
  LCLType, tyfpcode.core.settings;

const
  ProductThemeNames: array[TTyProductTheme] of string = ('dark', 'light');
  ProductThemeResources: array[TTyProductTheme] of string = (
    'TYFPCODE_THEME_DARK', 'TYFPCODE_THEME_LIGHT');

var
  CurrentTheme: TTyProductTheme = ptDark;
  ScrollbarTheme: TTyStyleController;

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
var
  Source: string;
begin
  Source := ThemeSource(ATheme);
  TyDefaultController.LoadThemeCss(Source);
  if Assigned(ScrollbarTheme) and (CurrentTheme <> ATheme) then
    ScrollbarTheme.LoadThemeCss(Source);
  CurrentTheme := ATheme;
end;

function EditorScrollbarTheme: TTyStyleController;
begin
  if not Assigned(ScrollbarTheme) then
  begin
    ScrollbarTheme := TTyStyleController.Create(nil);
    ScrollbarTheme.StyleOverride :=
      'TyScrollBar, TyScrollThumb { border-radius: 0; }';
    ScrollbarTheme.LoadThemeCss(ThemeSource(CurrentTheme));
  end;
  Result := ScrollbarTheme;
end;

function ActiveProductTheme: TTyProductTheme;
begin
  Result := CurrentTheme;
end;

function ThemeTokenColor(const AName: string): TColor;
var
  Value: string;
  Rgb: Longint;
begin
  Value := Trim(TyDefaultController.Model.ResolveToken(AName));
  if (Length(Value) <> 7) or (Value[1] <> '#') or
    not TryStrToInt('$' + Copy(Value, 2, 6), Rgb) then
    raise EConvertError.CreateFmt('Theme token %s is not a #RRGGBB colour: "%s"',
      [AName, Value]);
  Result := RGBToColor((Rgb shr 16) and $FF, (Rgb shr 8) and $FF, Rgb and $FF);
end;

procedure ApplyEditorTheme(AEditor: TATSynEdit);
begin
  AEditor.Colors.TextBG := ThemeTokenColor('--code-bg');
  AEditor.Colors.TextFont := ThemeTokenColor('--code-ink');
  AEditor.Colors.TextSelBG := ThemeTokenColor('--code-selection-bg');
  AEditor.Colors.TextSelFont := ThemeTokenColor('--code-selection-ink');
  AEditor.Colors.GutterBG := ThemeTokenColor('--code-gutter-bg');
  AEditor.Colors.GutterFont := ThemeTokenColor('--code-gutter-ink');
  AEditor.Colors.CurrentLineBG := ThemeTokenColor('--code-current-line-bg');
  AEditor.Colors.Caret := ThemeTokenColor('--code-caret');
  AEditor.Colors.GutterCaretBG := ThemeTokenColor('--code-gutter-caret-bg');
  AEditor.Colors.GutterCaretFont := ThemeTokenColor('--code-ink');
  AEditor.Colors.GutterFoldBG := ThemeTokenColor('--code-gutter-fold-bg');
  AEditor.Colors.GutterFoldLine := ThemeTokenColor('--code-gutter-ink');
  AEditor.Colors.GutterSeparatorBG := ThemeTokenColor('--code-gutter-separator');
  AEditor.Colors.StateChanged := ThemeTokenColor('--code-line-changed');
  AEditor.Colors.StateAdded := ThemeTokenColor('--code-line-changed');
  AEditor.Colors.StateSaved := ThemeTokenColor('--code-line-saved');
  AEditor.Colors.CollapseLine := ThemeTokenColor('--code-gutter-separator');
  AEditor.Colors.CollapseMarkBG := ThemeTokenColor('--code-selection-bg');
  AEditor.Colors.CollapseMarkFont := ThemeTokenColor('--code-ink');
  AEditor.Colors.CollapseMarkBorder :=
    ThemeTokenColor('--code-gutter-separator');
  AEditor.Colors.RulerBG := ThemeTokenColor('--code-gutter-bg');
  AEditor.Colors.RulerFont := ThemeTokenColor('--code-gutter-ink');
  AEditor.Colors.BorderLine := ThemeTokenColor('--code-border');
  AEditor.Colors.MarginRight := ThemeTokenColor('--code-gutter-separator');
  AEditor.Colors.IndentVertLines :=
    ThemeTokenColor('--code-gutter-separator');
  AEditor.Colors.UnprintedFont := ThemeTokenColor('--code-gutter-ink');
  AEditor.Colors.MinimapBorder := ThemeTokenColor('--code-border');
  AEditor.Invalidate;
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

finalization
  ScrollbarTheme.Free;

end.
