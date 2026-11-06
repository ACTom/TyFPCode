unit test_mainform_shell;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Menus, ExtCtrls, LCLType, fpcunit,
  testregistry, ATSynEdit, tyControls.Form, tyControls.Button,
  tyControls.GlyphButtons, tyControls.ToolWindows,
  tyControls.ToolWindows.Manager, tyControls.Memo, tyfpcode.core.settings,
  tyfpcode.mainform, tyfpcode.ui.theme, test_support,
  test_mainform_support;

type
  TMainFormShellTests = class(TTestCase)
  private
    FForm: TMainForm;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    function Editor(const AName: string): TATSynEdit;
    function ThemeItem(const ACaption: string): TMenuItem;
    function Named(const AName: string): TComponent;
    function Bar(const AName: string): TTyToolWindowBar;
    procedure PressCtrl(AKey: Word; AShift: TShiftState);
    function Manager(AForm: TMainForm): TTyToolWindowManager;
    function WindowIn(AForm: TMainForm; const AName: string): TTyToolWindow;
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
    procedure TheRightSideBarStartsEmptyAndHidden;
    procedure SearchIsOnTheLeftAndRefactorPreviewInThePanel;
    procedure ALayoutSavedBeforeTheShellIsIgnored;
    procedure AWindowMovedRightStaysRightAfterRestart;
  end;

implementation

const
  EditorNames: array[0..2] of string = ('CodeEditor', 'SecondEditor',
    'ThirdEditor');

procedure TMainFormShellTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

procedure TMainFormShellTests.TearDown;
begin
  if Assigned(FForm) then
    FForm.SelectTheme(ptDark)
  else
    ApplyProductTheme(ptDark);
  FreeAndNil(FForm);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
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

function TMainFormShellTests.Manager(AForm: TMainForm): TTyToolWindowManager;
begin
  Result := AForm.FindComponent('ToolMgr') as TTyToolWindowManager;
  AssertNotNull('the tool window manager exists', Result);
end;

function TMainFormShellTests.WindowIn(AForm: TMainForm;
  const AName: string): TTyToolWindow;
begin
  Result := AForm.FindComponent(AName) as TTyToolWindow;
  AssertNotNull(AName + ' exists', Result);
end;

procedure TMainFormShellTests.TheRightSideBarStartsEmptyAndHidden;
begin
  AssertEquals('the right bar holds no window', 0, Bar('RightBar').WindowCount);
  AssertTrue('an empty right bar hides itself', Bar('RightBar').HideWhenEmpty);
  AssertFalse('so its toggle hides too',
    (Named('ToggleRightBarButton') as TControl).Visible);
end;

procedure TMainFormShellTests.SearchIsOnTheLeftAndRefactorPreviewInThePanel;
begin
  AssertTrue('Search is on the left',
    WindowIn(FForm, 'SearchWin').Parent = Bar('LeftBar'));
  AssertTrue('the rename preview is in the panel',
    WindowIn(FForm, 'RenameWin').Parent = Bar('BottomBar'));
  AssertEquals('and is called Refactor Preview', 'Refactor Preview',
    WindowIn(FForm, 'RenameWin').Caption);
end;

procedure TMainFormShellTests.ALayoutSavedBeforeTheShellIsIgnored;
var
  OldLayout: string;
  Second: TMainForm;
begin
  AssertTrue('Outline can be moved right', Manager(FForm).MoveWindow(
    WindowIn(FForm, 'OutlineWin'), Bar('RightBar')));
  OldLayout := Manager(FForm).SaveLayoutToString;
  FreeAndNil(FForm);
  WriteTestFile(FSettingsPath, 'schema=1'#13#10'layout.toolwindow=' +
    OldLayout + #13#10);
  Second := TQueuedTerminalMainForm.Create(nil);
  try
    AssertTrue('a layout saved under the old key does not move Outline right',
      WindowIn(Second, 'OutlineWin').Parent =
      Second.FindComponent('LeftBar'));
  finally
    Second.Free;
  end;
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

procedure TMainFormShellTests.AWindowMovedRightStaysRightAfterRestart;
var
  Second: TMainForm;
begin
  AssertTrue('Outline can be moved right', Manager(FForm).MoveWindow(
    WindowIn(FForm, 'OutlineWin'), Bar('RightBar')));
  FreeAndNil(FForm);
  Second := TQueuedTerminalMainForm.Create(nil);
  try
    AssertTrue('Outline is still on the right after a restart',
      WindowIn(Second, 'OutlineWin').Parent =
      Second.FindComponent('RightBar'));
    AssertTrue('so the right toggle shows',
      (Second.FindComponent('ToggleRightBarButton') as TControl).Visible);
  finally
    Second.Free;
  end;
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

initialization
  RegisterTest(TMainFormShellTests);
end.
