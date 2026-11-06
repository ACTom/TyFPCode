unit test_mainform_shell;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Menus, ExtCtrls, LCLType, fpcunit,
  testregistry, ATSynEdit, tyControls.Form, tyControls.Button,
  tyControls.GlyphButtons, tyControls.ToolWindows, tyControls.Memo,
  tyfpcode.mainform, tyfpcode.ui.theme, test_support,
  test_mainform_support;

type
  TMainFormShellTests = class(TTestCase)
  private
    FForm: TMainForm;
    function Editor(const AName: string): TATSynEdit;
    function ThemeItem(const ACaption: string): TMenuItem;
    function Named(const AName: string): TComponent;
    function Bar(const AName: string): TTyToolWindowBar;
    procedure PressCtrl(AKey: Word; AShift: TShiftState);
    procedure CollectRepeats(AControl: TControl; const ATitle: string;
      AFound: TStrings);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SwitchingThemeRecoloursEveryEditorAtOnce;
    procedure TheThemeMenuShowsTheActiveTheme;
    procedure TheTitleBarDrawsTheIconItself;
    procedure TheCommandCenterButtonOpensTheCommandCenter;
    procedure TheCommandCenterButtonSitsInTheTitleBar;
    procedure LayoutTogglesCollapseAndRestore;
    procedure ShortcutsToggleTheBarsFromTheKeyboard;
    procedure TheRightToggleShowsOnlyWithARightWindow;
    procedure NoViewRepeatsItsContainersTitle;
    procedure TheEditorAreaHasNoTitle;
  end;

implementation

const
  EditorNames: array[0..2] of string = ('CodeEditor', 'SecondEditor',
    'ThirdEditor');

procedure TMainFormShellTests.SetUp;
begin
  inherited SetUp;
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

procedure TMainFormShellTests.TearDown;
begin
  FForm.SelectTheme(ptDark);
  FreeAndNil(FForm);
  inherited TearDown;
end;

function TMainFormShellTests.Editor(const AName: string): TATSynEdit;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertTrue(AName + ' is an editor', Found is TATSynEdit);
  Result := TATSynEdit(Found);
end;

function TMainFormShellTests.ThemeItem(const ACaption: string): TMenuItem;
var
  Menu: TComponent;
  ViewTop, ThemeTop: TMenuItem;
begin
  Menu := FForm.FindComponent('MainMenu');
  AssertTrue('the main menu exists', Menu is TMainMenu);
  ViewTop := TMainMenu(Menu).Items.Find('&View');
  AssertNotNull('the View menu exists', ViewTop);
  ThemeTop := ViewTop.Find('Theme');
  AssertNotNull('View has a Theme menu', ThemeTop);
  Result := ThemeTop.Find(ACaption);
  AssertNotNull('Theme offers ' + ACaption, Result);
end;

function TMainFormShellTests.Named(const AName: string): TComponent;
begin
  Result := FindOwnedComponent(FForm, AName);
  AssertNotNull(AName + ' exists', Result);
end;

function TMainFormShellTests.Bar(const AName: string): TTyToolWindowBar;
begin
  Result := Named(AName) as TTyToolWindowBar;
end;

procedure TMainFormShellTests.PressCtrl(AKey: Word; AShift: TShiftState);
var
  Key: Word;
begin
  Key := AKey;
  FForm.OnKeyDown(FForm, Key, AShift);
  AssertEquals('the shortcut is consumed', 0, Key);
end;

procedure TMainFormShellTests.SwitchingThemeRecoloursEveryEditorAtOnce;
const
  LightBackground = TColor($FFFFFF);
  DarkBackground = TColor($1F1F1F);
  LightGutterInk = TColor($81766E);
var
  Name: string;
begin
  FForm.SelectTheme(ptLight);
  for Name in EditorNames do
  begin
    AssertEquals(Name + ' takes the light background', LightBackground,
      Editor(Name).Colors.TextBG);
    AssertEquals(Name + ' takes the light gutter ink', LightGutterInk,
      Editor(Name).Colors.GutterFont);
  end;
  FForm.SelectTheme(ptDark);
  for Name in EditorNames do
    AssertEquals(Name + ' takes the dark background', DarkBackground,
      Editor(Name).Colors.TextBG);
end;

procedure TMainFormShellTests.TheThemeMenuShowsTheActiveTheme;
begin
  FForm.SelectTheme(ptLight);
  AssertTrue('Light is checked', ThemeItem('Light').Checked);
  AssertFalse('Dark is not checked', ThemeItem('Dark').Checked);
  ThemeItem('Dark').Click;
  AssertTrue('clicking Dark applies it', ActiveProductTheme = ptDark);
  AssertTrue('Dark is checked', ThemeItem('Dark').Checked);
  AssertFalse('Light is not checked', ThemeItem('Light').Checked);
end;

procedure TMainFormShellTests.TheTitleBarDrawsTheIconItself;
begin
  AssertTrue('the title bar draws the program icon',
    (Named('AppTitleBar') as TTyTitleBar).ShowIcon);
  AssertNull('no TImage stands in for it',
    FindOwnedComponentOfClass(FForm, TImage));
end;

procedure TMainFormShellTests.TheCommandCenterButtonOpensTheCommandCenter;
begin
  AssertFalse('the command center starts closed',
    (Named('CommandCenterHost') as TControl).Visible);
  (Named('CommandCenterButton') as TTyButton).Click;
  AssertTrue('the button opens the command center',
    (Named('CommandCenterHost') as TControl).Visible);
end;

procedure TMainFormShellTests.TheCommandCenterButtonSitsInTheTitleBar;
var
  Button: TControl;
begin
  Button := Named('CommandCenterButton') as TControl;
  AssertTrue('the button lives in the title bar',
    Button.Parent = Named('AppTitleBar'));
  AssertEquals('the title bar is 35 high at 96 DPI', 35,
    FForm.ScaleFormTo96((Named('AppTitleBar') as TControl).Height));
end;

procedure TMainFormShellTests.LayoutTogglesCollapseAndRestore;
var
  Pairs: array[0..1] of record ButtonName, BarName: string; end;
  Index: Integer;
  Before: Boolean;
begin
  Pairs[0].ButtonName := 'ToggleSideBarButton';
  Pairs[0].BarName := 'LeftBar';
  Pairs[1].ButtonName := 'TogglePanelButton';
  Pairs[1].BarName := 'BottomBar';
  for Index := Low(Pairs) to High(Pairs) do
  begin
    Before := Bar(Pairs[Index].BarName).Collapsed;
    (Named(Pairs[Index].ButtonName) as TTySpeedButton).Click;
    AssertTrue(Pairs[Index].ButtonName + ' flips ' + Pairs[Index].BarName,
      Bar(Pairs[Index].BarName).Collapsed <> Before);
    (Named(Pairs[Index].ButtonName) as TTySpeedButton).Click;
    AssertTrue(Pairs[Index].ButtonName + ' restores ' + Pairs[Index].BarName,
      Bar(Pairs[Index].BarName).Collapsed = Before);
  end;
end;

procedure TMainFormShellTests.ShortcutsToggleTheBarsFromTheKeyboard;
begin
  AssertFalse('the side bar starts open', Bar('LeftBar').Collapsed);
  PressCtrl(VK_B, [ssCtrl]);
  AssertTrue('Ctrl+B collapses the side bar', Bar('LeftBar').Collapsed);
  PressCtrl(VK_B, [ssCtrl]);
  AssertFalse('Ctrl+B restores the side bar', Bar('LeftBar').Collapsed);
  AssertFalse('the panel starts open', Bar('BottomBar').Collapsed);
  PressCtrl(VK_J, [ssCtrl, ssShift]);
  AssertTrue('Ctrl+Shift+J collapses the panel', Bar('BottomBar').Collapsed);
  PressCtrl(VK_J, [ssCtrl, ssShift]);
  AssertFalse('Ctrl+Shift+J restores the panel', Bar('BottomBar').Collapsed);
end;

procedure TMainFormShellTests.TheRightToggleShowsOnlyWithARightWindow;
begin
  AssertEquals('the right toggle shows exactly when the right bar has a window',
    Bar('RightBar').WindowCount > 0,
    (Named('ToggleRightBarButton') as TControl).Visible);
end;

function SaysTitle(const AText, ATitle: string): Boolean;
var
  Next: Char;
begin
  Result := False;
  if (ATitle = '') or (Length(AText) < Length(ATitle)) then
    Exit;
  if not SameText(Copy(AText, 1, Length(ATitle)), ATitle) then
    Exit;
  if Length(AText) = Length(ATitle) then
    Exit(True);
  Next := AText[Length(ATitle) + 1];
  Result := Next in [' ', '-', ':'];
end;

procedure TMainFormShellTests.CollectRepeats(AControl: TControl;
  const ATitle: string; AFound: TStrings);
var
  Index: Integer;
  Memo: TTyMemo;
begin
  if SameText(AControl.Caption, ATitle) and not (AControl is TTyButton) and
    not (AControl is TTySpeedButton) then
    AFound.Add(AControl.Name + ' is captioned ' + AControl.Caption);
  if AControl is TTyMemo then
  begin
    Memo := TTyMemo(AControl);
    if (Memo.Lines.Count > 0) and SaysTitle(Trim(Memo.Lines[0]), ATitle) then
      AFound.Add(Memo.Name + ' opens with ' + Memo.Lines[0]);
  end;
  if AControl is TWinControl then
    for Index := 0 to TWinControl(AControl).ControlCount - 1 do
      CollectRepeats(TWinControl(AControl).Controls[Index], ATitle, AFound);
end;

procedure TMainFormShellTests.NoViewRepeatsItsContainersTitle;
var
  Found: TStringList;
  Index, Child: Integer;
  Window: TTyToolWindow;
begin
  Found := TStringList.Create;
  try
    for Index := 0 to FForm.ComponentCount - 1 do
      if FForm.Components[Index] is TTyToolWindow then
      begin
        Window := TTyToolWindow(FForm.Components[Index]);
        for Child := 0 to Window.ControlCount - 1 do
          CollectRepeats(Window.Controls[Child], Window.Caption, Found);
        if Found.Count > 0 then
          Fail(Window.Caption + ' says its title again: ' + Found.CommaText);
      end;
  finally
    Found.Free;
  end;
end;

procedure TMainFormShellTests.TheEditorAreaHasNoTitle;
var
  Found: TStringList;
begin
  Found := TStringList.Create;
  try
    CollectRepeats(Named('EditorHost') as TControl, 'Code', Found);
    CollectRepeats(Named('EditorHost') as TControl, 'Start Center', Found);
    AssertEquals('the editor area carries no title: ' + Found.CommaText, 0,
      Found.Count);
  finally
    Found.Free;
  end;
end;

initialization
  RegisterTest(TMainFormShellTests);
end.
