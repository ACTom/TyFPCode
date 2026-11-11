unit tyfpcode.ui.theme;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, ATSynEdit, tyControls.Types, tyControls.Base,
  tyControls.Icons.Lucide;

type
  TTyProductTheme = (ptDark, ptLight);

  TTyThemedLucideImageList = class(TTyLucideImageList)
  private
    FInkSource: TTyCustomControl;
    procedure HandleThemeChanged(Sender: TObject);
  public
    constructor CreateFor(AInkSource: TTyCustomControl);
    destructor Destroy; override;
    procedure ApplyInk;
  end;

function ProductThemeFromName(const AName: string): TTyProductTheme;
function ProductThemeName(ATheme: TTyProductTheme): string;
procedure ApplyProductTheme(ATheme: TTyProductTheme);
function ActiveProductTheme: TTyProductTheme;
function StoredProductTheme: TTyProductTheme;
function ThemeTokenColor(const AName: string): TColor;
procedure ApplyEditorTheme(AEditor: TATSynEdit);
function ControlInk(AControl: TTyCustomControl): TTyColor;

implementation

uses
  LCLType, tyControls.Controller, tyfpcode.core.settings;

const
  ProductThemeNames: array[TTyProductTheme] of string = ('dark', 'light');
  ProductThemeResources: array[TTyProductTheme] of string = (
    'TYFPCODE_THEME_DARK', 'TYFPCODE_THEME_LIGHT');

type
  TTyStyledControlAccess = class(TTyCustomControl);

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
  AEditor.Colors.RulerBG := ThemeTokenColor('--code-gutter-bg');
  AEditor.Colors.RulerFont := ThemeTokenColor('--code-gutter-ink');
  AEditor.Colors.BorderLine := ThemeTokenColor('--code-border');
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

function ControlInk(AControl: TTyCustomControl): TTyColor;
begin
  Result := TTyStyledControlAccess(AControl).StyleInState([]).TextColor;
end;

constructor TTyThemedLucideImageList.CreateFor(AInkSource: TTyCustomControl);
begin
  inherited Create(AInkSource);
  FInkSource := AInkSource;
  TyDefaultController.AddChangeListener(@HandleThemeChanged);
  ApplyInk;
end;

destructor TTyThemedLucideImageList.Destroy;
begin
  TyDefaultController.RemoveChangeListener(@HandleThemeChanged);
  inherited Destroy;
end;

procedure TTyThemedLucideImageList.ApplyInk;
begin
  GlyphColor := ControlInk(FInkSource);
end;

procedure TTyThemedLucideImageList.HandleThemeChanged(Sender: TObject);
begin
  ApplyInk;
end;

end.
