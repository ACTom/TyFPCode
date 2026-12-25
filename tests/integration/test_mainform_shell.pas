unit test_mainform_shell;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Forms, Graphics, Menus, ExtCtrls, LCLType,
  fpcunit, testregistry, ATSynEdit, tyControls.Types, tyControls.Base,
  tyControls.Form, tyControls.Frame, tyControls.Button, tyControls.Panel,
  tyControls.ScrollBox,
  tyControls.GlyphButtons, tyControls.ToolWindows,
  tyControls.ToolWindows.Manager, tyControls.Memo, tyControls.StatusBar,
  tyControls.ComboBox, tyControls.TreeView, tyControls.ListView,
  tyControls.AdvancedListBox, tyControls.ColorMath,
  tyControls.Icons.Lucide,
  tyfpcode.core.treesurface, tyfpcode.ui.treesurface,
  tyfpcode.core.settings, tyfpcode.app.controller, tyfpcode.app.quickpick,
  tyfpcode.mainform, tyfpcode.ui.theme, test_support,
  test_mainform_support,
  tyfpcode.ui.apiexplorerframe,
  tyfpcode.ui.changebarframe,
  tyfpcode.ui.deployflow,
  tyfpcode.ui.explorerframe,
  tyfpcode.ui.explorersectionsframe,
  tyfpcode.ui.exportflow,
  tyfpcode.ui.mergeframe,
  tyfpcode.ui.newitemflow,
  tyfpcode.ui.notificationsframe,
  tyfpcode.ui.outlineframe,
  tyfpcode.ui.problemsframe,
  tyfpcode.ui.projectsframe,
  tyfpcode.ui.quickpickframe,
  tyfpcode.ui.refactorpreviewframe,
  tyfpcode.ui.renameframe,
  tyfpcode.ui.searchframe,
  tyfpcode.ui.sourcecontrolframe,
  tyfpcode.ui.tasksframe,
  tyfpcode.ui.welcomeframe;

type
  TMainFormShellTests = class(TTestCase)
  private
    FForm: TMainForm;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    FEditorAreaSizes: string;
    procedure NoteEditorAreaSize(Sender: TObject);
    function Editor(const AName: string): TATSynEdit;
    function ThemeItem(const ACaption: string): TMenuItem;
    function Named(const AName: string): TComponent;
    function Bar(const AName: string): TTyToolWindowBar;
    procedure PressCtrl(AKey: Word; AShift: TShiftState);
    function Manager(AForm: TMainForm): TTyToolWindowManager;
    function WindowIn(AForm: TMainForm; const AName: string): TTyToolWindow;
    procedure CollectRepeats(AControl: TControl; const ATitle: string;
      AFound: TStrings);
    procedure CollectControlsOnFrames(AParent: TWinControl; AFound: TFPList);
    procedure CollectIconLists(AParent: TWinControl; AControls, ALists: TFPList);
    procedure CheckFramesBelow(AOwner: TComponent);
    procedure CollectRoundedHolders(AParent: TWinControl; AFound: TStrings);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SwitchingThemeRecoloursEveryEditorAtOnce;
    procedure EveryEditorUsesSquareScrollbarsInBothThemes;
    procedure WhatStandsOnTheTitleBarHasItsInk;
    procedure IconsHaveOneSizeForTheirPlace;
    procedure AMenuLeavesRoomAroundItsIcons;
    procedure NoEditorShapesLigaturesItsFontDoesNotHave;
    procedure AnEditorThatGrowsCarriesNoOldPictureOver;
    procedure EditorScrollbarsTrackBothAxesAndReachTheLastPixel;
    procedure HugeScrollRangesKeepBothEndpoints;
    procedure TheThemeMenuShowsTheActiveTheme;
    procedure TheTitleBarDrawsTheIconItself;
    procedure TheCommandCenterButtonOpensTheCommandCenter;
    procedure TheCommandCenterButtonSitsInTheTitleBar;
    procedure LayoutTogglesCollapseAndRestore;
    procedure TogglingABarLaysTheEditorAreaOutOnce;
    procedure ShortcutsToggleTheBarsFromTheKeyboard;
    procedure TheRightToggleShowsOnlyWithARightWindow;
    procedure NoViewRepeatsItsContainersTitle;
    procedure TheEditorAreaHasNoTitle;
    procedure ABarHasNoSecondEdgeToDrag;
    procedure ThePanelsThatHoldTheWorkbenchAreSquare;
    procedure TheRightSideBarStartsEmptyAndHidden;
    procedure SearchIsOnTheLeftAndRefactorPreviewIsTransient;
    procedure ALayoutSavedBeforeTheShellIsIgnored;
    procedure AWindowMovedRightStaysRightAfterRestart;
    procedure TheStatusBarShowsItemsNotOneString;
    procedure TheBuildContextItemNamesProjectAndMode;
    procedure ALongProjectNameLeavesTheRightItemsVisible;
    procedure EveryToolWindowHasAnIconThatExists;
    procedure TheChosenThemeSurvivesARestart;
    procedure CtrlShiftPOpensTheCommandCenter;
    procedure AFullStatusBarFitsTheWindow;
    procedure ControlsOnAFrameTakeTheHostsBackgroundAtTheirCorners;
    procedure EveryFrameIsATyFrame;
    procedure IconsInTreesAndListsTakeTheirControlsInk;
    procedure ATreeMadeAfterTheThemeTakesItsInkAtOnce;
    procedure ADarkTreeDrawsItsIconInItsTextColour;
  end;

implementation

uses
  ATSynEdit_Scrollbar, tyControls.ScrollBar, tyControls.Controller,
  tyControls.Menu, tyControls.Splitter;

type
  TTyStyledControlAccess = class(TTyCustomControl);
  TTyGraphicControlAccess = class(TTyGraphicControl);

function QueryPerformanceCounter(out ACount: Int64): LongBool; stdcall;
  external 'kernel32.dll';
function QueryPerformanceFrequency(out AFrequency: Int64): LongBool; stdcall;
  external 'kernel32.dll';

const
  ThemeNames: array[TTyProductTheme] of string = ('dark', 'light');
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
  ThemeTop.OnClick(ThemeTop);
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
  begin
    AssertEquals(Name + ' takes the dark background', DarkBackground,
      Editor(Name).Colors.TextBG);
    AssertEquals(Name + ' has no light band on the caret line''s gutter',
      TColor($282828), Editor(Name).Colors.GutterCaretBG);
    AssertEquals(Name + ' has no light fold band', DarkBackground,
      Editor(Name).Colors.GutterFoldBG);
  end;
end;

procedure TMainFormShellTests.EveryEditorUsesSquareScrollbarsInBothThemes;
var
  Name: string;
  Theme: TTyProductTheme;
  View: TATSynEdit;

  procedure CheckBar(AControl: TControl; AKind: TTyScrollBarKind);
  var
    Styled: TTyStyledControlAccess;
    State: TTyState;
    Thumb: TTyStyleSet;
  begin
    AssertTrue(Name + ' uses TyControls', AControl is TTyScrollBar);
    AssertTrue(Name + ' uses the correct axis',
      TTyScrollBar(AControl).Kind = AKind);
    Styled := TTyStyledControlAccess(AControl);
    AssertEquals(Name + ' has a square track', 0,
      Styled.CurrentStyle.BorderRadius);
    for State in [tysNormal, tysHover, tysActive] do
    begin
      Thumb := Styled.ActiveController.Model.ResolveStyle(
        'TyScrollThumb', '', [State]);
      AssertEquals(Name + ' has a square thumb', 0, Thumb.BorderRadius);
      AssertEquals(Name + ' follows the active palette',
        TyDefaultController.Model.ResolveStyle('TyScrollThumb', '',
          [State]).Background.Color, Thumb.Background.Color);
    end;
  end;

begin
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
  begin
    FForm.SelectTheme(Theme);
    AssertTrue('other scrollbars keep the theme radius',
      TyDefaultController.Model.ResolveStyle('TyScrollThumb', '',
        []).BorderRadius > 0);
    for Name in EditorNames do
    begin
      View := Editor(Name);
      AssertTrue(Name + ' enables custom scrollbars', View.OptScrollbarsNew);
      CheckBar(View.ScrollbarImplVert.Control, sbVertical);
      CheckBar(View.ScrollbarImplHorz.Control, sbHorizontal);
    end;
  end;
end;

procedure TMainFormShellTests.IconsHaveOneSizeForTheirPlace;
begin
  AssertTrue('the window has many icons', CheckIconSizes(FForm) > 20);
end;

procedure TMainFormShellTests.AMenuLeavesRoomAroundItsIcons;
const
  EditMenu = 1;
  IconSize = 14;
  CopyRow = 3;
  Edge = 6;
  LeastRoom = 4;
  RowHeight = 22;
  Strong = 30;
var
  Menus_: TTyMenuBar;
  Picture: Graphics.TBitmap;
  Theme: TTyProductTheme;

  function Inked(X, Y: Integer): Boolean;
  var
    Ground, Ink: TColor;
  begin
    Ground := Picture.Canvas.Pixels[Edge, Picture.Height div 2];
    Ink := Picture.Canvas.Pixels[X, Y];
    Result := Abs(Integer(Red(Ink)) - Red(Ground)) +
      Abs(Integer(Green(Ink)) - Green(Ground)) +
      Abs(Integer(Blue(Ink)) - Blue(Ground)) > Strong;
  end;

  function LineHasInk(AY, ALeft, ARight: Integer): Boolean;
  var
    X: Integer;
  begin
    for X := ALeft to ARight do
      if Inked(X, AY) then
        Exit(True);
    Result := False;
  end;

  function IsRule(AY: Integer): Boolean;
  var
    X: Integer;
  begin
    for X := Picture.Width div 4 to Picture.Width div 2 do
      if not Inked(X, AY) then
        Exit(False);
    Result := True;
  end;

  function ColumnHasInk(AX: Integer): Boolean;
  var
    Y: Integer;
  begin
    for Y := Edge to Picture.Height - Edge do
      if Inked(AX, Y) and not IsRule(Y) then
        Exit(True);
    Result := False;
  end;

  procedure CheckPicture(const AName: string);
  var
    Bottom, First, Last, Rows, Text_, Top_, Y: Integer;
    Middles: array[0..15] of Integer;
  begin
    First := Edge;
    while not ColumnHasInk(First) do
      Inc(First);
    Last := First;
    while ColumnHasInk(Last + 1) do
      Inc(Last);
    Text_ := Last + 1;
    while not ColumnHasInk(Text_) do
      Inc(Text_);
    AssertTrue(Format('%s: the icons are %d wide', [AName,
      Last - First + 1]), Last - First + 1 <= IconSize);
    AssertTrue(Format('%s: the icons are %d wide, too small', [AName,
      Last - First + 1]), Last - First + 1 >= IconSize - 3);
    AssertTrue(Format('%s: %d pixels between icon and text', [AName,
      Text_ - Last - 1]), Text_ - Last - 1 >= LeastRoom);
    Rows := 0;
    Top_ := 0;
    Bottom := -LeastRoom;
    for Y := Edge to Picture.Height - Edge do
    begin
      if IsRule(Y) or not LineHasInk(Y, First, Last) then
        Continue;
      if Y - Bottom > LeastRoom then
      begin
        Top_ := Y;
        Inc(Rows);
      end;
      Bottom := Y;
      AssertTrue(Format('%s: icons that nearly touch are %d high', [AName,
        Bottom - Top_ + 1]), Bottom - Top_ + 1 <= IconSize);
      Middles[Rows - 1] := (Top_ + Bottom) div 2;
    end;
    AssertEquals(AName + ': the entries with an icon', 7, Rows);
    AssertTrue(Format('%s: Paste stands %d below Copy', [AName,
      Middles[CopyRow + 1] - Middles[CopyRow]]),
      Abs(Middles[CopyRow + 1] - Middles[CopyRow] - RowHeight) < 2);
  end;

begin
  FForm.Show;
  Menus_ := Named('MenuBar') as TTyMenuBar;
  Picture := Graphics.TBitmap.Create;
  try
    for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
    begin
      FForm.SelectTheme(Theme);
      Menus_.OpenTopForTest(EditMenu);
      Application.ProcessMessages;
      Picture.PixelFormat := pf32bit;
      Picture.SetSize(Menus_.PopupForTest.ViewForTest.Width,
        Menus_.PopupForTest.ViewForTest.Height);
      Menus_.PopupForTest.ViewForTest.PaintTo(Picture.Canvas, 0, 0);
      Menus_.PopupForTest.CloseAll;
      Application.ProcessMessages;
      CheckPicture(ThemeNames[Theme]);
      AssertEquals('no icon is drawn only when a menu opens', 1,
        (Named('MainMenu') as TMainMenu).Images.ResolutionCount);
    end;
  finally
    Picture.Free;
  end;
end;

procedure TMainFormShellTests.WhatStandsOnTheTitleBarHasItsInk;
var
  Seen: Integer;
  Theme: TTyProductTheme;

  function InkOf(const AToken: string): Cardinal;
  begin
    Result := Cardinal(TyColorFromLCL(ThemeTokenColor(AToken), 255));
  end;

  procedure Check(AControl: TControl);
  var
    Index: Integer;
    Style: TTyStyleSet;
  begin
    if (AControl is TTyCustomControl) or (AControl is TTyGraphicControl) then
    begin
      if AControl is TTyCustomControl then
        Style := TTyStyledControlAccess(AControl).StyleInState([tysNormal])
      else
        Style := TTyGraphicControlAccess(AControl).StyleInState([tysNormal]);
      if tpTextColor in Style.Present then
      begin
        AssertEquals(AControl.Name + ' (' + AControl.ClassName + ')',
          IntToHex(InkOf('--on-titlebar'), 8),
          IntToHex(Cardinal(Style.TextColor), 8));
        Inc(Seen);
      end;
    end;
    if AControl is TWinControl then
      for Index := 0 to TWinControl(AControl).ControlCount - 1 do
        Check(TWinControl(AControl).Controls[Index]);
  end;

begin
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
  begin
    FForm.SelectTheme(Theme);
    Seen := 0;
    Check(FForm.AppTitleBar);
    AssertTrue('the buttons of the bar are among them', Seen > 8);
    AssertEquals('a warning is red', IntToHex(InkOf('--danger'), 8),
      IntToHex(Cardinal(TyDefaultController.Model.ResolveStyle('TyLabel',
      'danger', []).TextColor), 8));
    AssertEquals('a remark is muted', IntToHex(Cardinal(
      TyDefaultController.Model.ResolveStyle('TyTagClose', '',
      []).TextColor), 8),
      IntToHex(Cardinal(TyDefaultController.Model.ResolveStyle('TyLabel',
      'muted', []).TextColor), 8));
  end;
end;

procedure TMainFormShellTests.NoEditorShapesLigaturesItsFontDoesNotHave;
var
  Name: string;
begin
  for Name in EditorNames do
  begin
    AssertEquals(Name + ' uses a font without ligatures', 'Consolas',
      Editor(Name).Font.Name);
    AssertFalse(Name + ' does not look for them in every word it paints',
      Editor(Name).OptShowFontLigatures);
  end;
end;

procedure TMainFormShellTests.AnEditorThatGrowsCarriesNoOldPictureOver;
const
  Rounds = 5;
var
  View: TATSynEdit;
  Round: Integer;
  Grown, Same, Elapsed: Int64;
  Directory, FailedPath: string;

  function PaintMicroseconds: Int64;
  var
    Frequency, Started, Finished: Int64;
  begin
    View.Invalidate;
    QueryPerformanceFrequency(Frequency);
    QueryPerformanceCounter(Started);
    View.Repaint;
    QueryPerformanceCounter(Finished);
    Result := (Finished - Started) * 1000000 div Frequency;
  end;

begin
  Directory := CreateTestDirectory('tyfpcode-grow-');
  try
    WriteTestFile(IncludeTrailingPathDelimiter(Directory) + 'plain.txt',
      'text');
    AssertTrue('the text opens', FForm.OpenDocument(
      IncludeTrailingPathDelimiter(Directory) + 'plain.txt'));
    FForm.SetBounds(0, 0, 1280, 800);
    FForm.Show;
    Application.ProcessMessages;
    View := Editor('CodeEditor');
    AssertTrue('the editor is on show', View.IsVisible);
    View.Align := alNone;
    View.SetBounds(0, 0, 1500, 700);
    View.Repaint;
    Grown := High(Int64);
    Same := High(Int64);
    for Round := 1 to Rounds do
    begin
      View.SetBounds(0, 0, 1500 + Round * 60, 700 + Round * 40);
      Elapsed := PaintMicroseconds;
      if Elapsed < Grown then
        Grown := Elapsed;
      Elapsed := PaintMicroseconds;
      if Elapsed < Same then
        Same := Elapsed;
    end;
    AssertTrue(Format('growing paints about as fast as staying: %d us against %d us',
      [Grown, Same]), Grown < Same * 8);
  finally
    AssertTrue('the test tree is removed: ' + FailedPath,
      RemoveTestTree(Directory, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath));
  end;
end;

procedure TMainFormShellTests.EditorScrollbarsTrackBothAxesAndReachTheLastPixel;
var
  View: TATSynEdit;
  Vertical, Horizontal: TTyScrollBar;
  Directory, Path, FailedPath: string;
begin
  Directory := CreateTestDirectory('tyfpcode-scroll-');
  Path := IncludeTrailingPathDelimiter(Directory) + 'long.txt';
  try
    WriteTestFile(Path, StringOfChar('x', 600) + StringOfChar(#10, 500));
    AssertTrue('the long document opens', FForm.OpenDocument(Path));
    FForm.SetBounds(0, 0, 1280, 800);
    FForm.Show;
    FForm.Poll;
    Application.ProcessMessages;
  finally
    AssertTrue('the scroll fixture is removed',
      RemoveTestTree(Directory, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
  View := Editor('CodeEditor');
  AssertTrue('the editor uses a TyControls bar',
    View.ScrollbarImplVert.Control is TTyScrollBar);
  Vertical := View.ScrollbarImplVert.Control as TTyScrollBar;
  Horizontal := View.ScrollbarImplHorz.Control as TTyScrollBar;
  AssertTrue('both bars appear', Vertical.Visible and Horizontal.Visible);
  AssertEquals('the horizontal bar leaves the corner free',
    Vertical.Left, Horizontal.Left + Horizontal.Width);
  AssertEquals('the thumb represents the viewport',
    View.ScrollVert.SmoothPage, Int64(Vertical.PageSize));
  AssertEquals('the horizontal range excludes the viewport',
    View.ScrollHorz.SmoothPosLast, Int64(Horizontal.Max));
  AssertEquals('the vertical range excludes the viewport',
    View.ScrollVert.SmoothPosLast, Int64(Vertical.Max));
  Horizontal.Position := Horizontal.Max;
  AssertEquals('the right edge is reachable', View.ScrollHorz.SmoothPosLast,
    View.ScrollHorz.SmoothPos);
  Vertical.BeginThumbDrag(Vertical.Width + 1);
  Vertical.DragThumbTo(Vertical.Height);
  Vertical.EndThumbDrag;
  AssertEquals('dragging reaches the last pixel', View.ScrollVert.SmoothPosLast,
    View.ScrollVert.SmoothPos);
  View.LineTop := 10;
  View.ColumnLeft := 5;
  View.UpdateScrollbars(True);
  AssertEquals('the thumb follows vertical scrolling',
    View.ScrollVert.SmoothPos, Int64(Vertical.Position));
  AssertEquals('the thumb follows horizontal scrolling',
    View.ScrollHorz.SmoothPos, Int64(Horizontal.Position));
  View.OptScrollStyleVert := TATEditorScrollbarStyle.Hide;
  View.UpdateScrollbars(True);
  AssertEquals('the horizontal bar reclaims the corner', 0,
    Horizontal.BorderSpacing.Right);
end;

procedure TMainFormShellTests.HugeScrollRangesKeepBothEndpoints;
const
  LastPixel = Int64(High(Integer)) * 3 + 2;
  Page = 720;
var
  Adapter: TATEditorScrollbarBase;
  Scroll: TTyScrollBar;
begin
  Adapter := Editor('CodeEditor').ScrollbarImplVert;
  Scroll := Adapter.Control as TTyScrollBar;
  Adapter.OnChange := nil;
  Adapter.Update(LastPixel + Page, 16, Page, LastPixel, False);
  AssertEquals('the last pixel maps to the end', Scroll.Max, Scroll.Position);
  AssertEquals('the full range survives scaling', LastPixel, Adapter.Position);
  Scroll.Position := 0;
  AssertEquals('the start is exact', Int64(0), Adapter.Position);
  Scroll.Position := Scroll.Max;
  AssertEquals('the end is exact after a drag', LastPixel, Adapter.Position);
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
  AssertFalse('the command center starts closed', FForm.QuickPickShowing);
  (Named('CommandCenterButton') as TTyButton).Click;
  AssertTrue('the button opens the command center', FForm.QuickPickShowing);
  AssertTrue('which lists the commands',
    Length(FForm.QuickPickTitlesForTest) >= 12);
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

procedure TMainFormShellTests.NoteEditorAreaSize(Sender: TObject);
var
  Area: TControl;
begin
  Area := Sender as TControl;
  FEditorAreaSizes := FEditorAreaSizes + Format(' %dx%d',
    [Area.Width, Area.Height]);
end;

procedure TMainFormShellTests.TogglingABarLaysTheEditorAreaOutOnce;
const
  Buttons: array[0..1] of string = ('ToggleSideBarButton',
    'TogglePanelButton');
var
  Area: TWinControl;
  ButtonName, Step: string;
begin
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  Application.ProcessMessages;
  Area := Editor('CodeEditor').Parent;
  Area.AddHandlerOnResize(@NoteEditorAreaSize);
  try
    for ButtonName in Buttons do
      for Step in TStringArray.Create('first', 'second') do
      begin
        FEditorAreaSizes := '';
        (Named(ButtonName) as TTySpeedButton).Click;
        Application.ProcessMessages;
        AssertEquals('the ' + Step + ' press of ' + ButtonName +
          ' gives the editor area its final size at once',
          Format(' %dx%d', [Area.Width, Area.Height]), FEditorAreaSizes);
      end;
  finally
    Area.RemoveHandlerOnResize(@NoteEditorAreaSize);
  end;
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

procedure TMainFormShellTests.CollectRoundedHolders(AParent: TWinControl;
  AFound: TStrings);
var
  Corners: TTyCorners;
  Index: Integer;
  Holder: TTyStyledControlAccess;
begin
  if (AParent is TTyPanel) or (AParent is TTyScrollBox) then
  begin
    Holder := TTyStyledControlAccess(AParent);
    Corners := TyEffectiveCorners(Holder.CurrentStyle);
    if (Corners.TL > 0) or (Corners.TR > 0) or (Corners.BL > 0) or
      (Corners.BR > 0) then
      AFound.Add(Holder.Parent.Name + '.' + Holder.Name);
  end;
  for Index := 0 to AParent.ControlCount - 1 do
    if AParent.Controls[Index] is TWinControl then
      CollectRoundedHolders(TWinControl(AParent.Controls[Index]), AFound);
end;

procedure TMainFormShellTests.ThePanelsThatHoldTheWorkbenchAreSquare;
var
  Rounded: TStringList;
begin
  Rounded := TStringList.Create;
  try
    CollectRoundedHolders(FForm, Rounded);
    AssertEquals('a rounded panel makes everything on it repaint its corners',
      '', Trim(Rounded.CommaText));
  finally
    Rounded.Free;
  end;
end;

procedure TMainFormShellTests.ABarHasNoSecondEdgeToDrag;
var
  Bottom, Editor_, Left_, Status: TControl;
  Index: Integer;
  Surface: TWinControl;
begin
  FForm.Show;
  Application.ProcessMessages;
  Left_ := Named('LeftBar') as TControl;
  Bottom := Named('BottomBar') as TControl;
  Editor_ := Named('EditorHost') as TControl;
  Status := Named('StatusBarControl') as TControl;
  Surface := Left_.Parent;
  for Index := 0 to Surface.ControlCount - 1 do
    AssertFalse(Surface.Controls[Index].Name + ' stands beside a bar that ' +
      'is dragged by its own edge', Surface.Controls[Index] is TTySplitter);
  AssertEquals('nothing between the left bar and the editor',
    Left_.ClientToScreen(Point(Left_.Width, 0)).X,
    Editor_.ClientToScreen(Point(0, 0)).X);
  AssertEquals('nor between the panel and the status bar',
    Bottom.ClientToScreen(Point(0, Bottom.Height)).Y,
    Status.ClientToScreen(Point(0, 0)).Y);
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

procedure TMainFormShellTests.SearchIsOnTheLeftAndRefactorPreviewIsTransient;
begin
  AssertTrue('Search is on the left',
    WindowIn(FForm, 'SearchWin').Parent = Bar('LeftBar'));
  AssertNull('the old rename window is gone', FForm.FindComponent('RenameWin'));
  AssertNull('Refactor Preview opens only with a pending preview',
    FForm.FindComponent('RefactorPreviewWin'));
  AssertTrue('the panel holds Output',
    WindowIn(FForm, 'OutputWin').Parent = Bar('BottomBar'));
end;

procedure TMainFormShellTests.ALayoutSavedBeforeTheShellIsIgnored;
var
  OldLayout: string;
  Second: TMainForm;
begin
  AssertTrue('Projects can be moved right', Manager(FForm).MoveWindow(
    WindowIn(FForm, 'ProjectWin'), Bar('RightBar')));
  OldLayout := Manager(FForm).SaveLayoutToString;
  FreeAndNil(FForm);
  WriteTestFile(FSettingsPath, 'schema=1'#13#10'layout.toolwindow=' +
    OldLayout + #13#10);
  Second := TQueuedTerminalMainForm.Create(nil);
  try
    AssertTrue('a layout saved under the old key does not move Projects right',
      WindowIn(Second, 'ProjectWin').Parent =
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
  AssertTrue('Projects can be moved right', Manager(FForm).MoveWindow(
    WindowIn(FForm, 'ProjectWin'), Bar('RightBar')));
  FreeAndNil(FForm);
  Second := TQueuedTerminalMainForm.Create(nil);
  try
    AssertTrue('Projects is still on the right after a restart',
      WindowIn(Second, 'ProjectWin').Parent =
      Second.FindComponent('RightBar'));
    AssertTrue('so the right toggle shows',
      (Second.FindComponent('ToggleRightBarButton') as TControl).Visible);
  finally
    Second.Free;
  end;
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

function StatusBarOf(AForm: TMainForm): TTyStatusBar;
begin
  Result := AForm.FindComponent('StatusBarControl') as TTyStatusBar;
end;

function PanelHolding(ABar: TTyStatusBar; const AText: string): Integer;
var
  Index: Integer;
begin
  Result := -1;
  for Index := 0 to ABar.Panels.Count - 1 do
    if ABar.Panels[Index].Text = AText then
      Exit(Index);
end;

procedure TMainFormShellTests.TheStatusBarShowsItemsNotOneString;
var
  StatusBar: TTyStatusBar;
begin
  StatusBar := StatusBarOf(FForm);
  FForm.Poll;
  AssertFalse('the status bar is made of panels', StatusBar.SimplePanel);
  AssertTrue('the toolchain is one panel of its own: ' +
    FForm.StatusItemText(siToolchain),
    PanelHolding(StatusBar, FForm.StatusItemText(siToolchain)) >= 0);
  AssertTrue('the version is one panel of its own',
    PanelHolding(StatusBar, FForm.StatusItemText(siVersion)) >= 0);
  AssertEquals('the status bar is 22 high at 96 DPI', 22,
    FForm.ScaleFormTo96(StatusBar.Height));
end;

procedure TMainFormShellTests.TheBuildContextItemNamesProjectAndMode;
var
  Directory: string;
begin
  Directory := CreateTestDirectory('tyfpcode-buildcontext-');
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Directory + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Directory + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), Directory + 'helper.pas');
  AssertTrue('the project opens',
    FForm.OpenDocument(Directory + 'build_modes.lpi'));
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('mode:Release');
  FForm.Poll;
  AssertTrue('the build context names the project: ' +
    FForm.StatusItemText(siBuildContext),
    Pos('build modes', FForm.StatusItemText(siBuildContext)) = 1);
  AssertTrue('and the mode: ' + FForm.StatusItemText(siBuildContext),
    Pos('Release', FForm.StatusItemText(siBuildContext)) > 0);
  AssertTrue('the status bar shows it',
    PanelHolding(StatusBarOf(FForm), FForm.StatusItemText(siBuildContext)) >= 0);
end;

procedure TMainFormShellTests.ALongProjectNameLeavesTheRightItemsVisible;
var
  Directory, Text: string;
  StatusBar: TTyStatusBar;
  Index, Used: Integer;
begin
  Directory := CreateTestDirectory('tyfpcode-longname-');
  Text := ReadTestFile(LpiFixturePath('build_modes.lpi'));
  Text := StringReplace(Text, '<Title Value="build modes"/>',
    '<Title Value="' + StringOfChar('w', 200) + '"/>', []);
  WriteTestFile(Directory + 'build_modes.lpi', Text);
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Directory + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), Directory + 'helper.pas');
  FForm.Width := 1000;
  AssertTrue('the long-named project opens',
    FForm.OpenDocument(Directory + 'build_modes.lpi'));
  FForm.Poll;
  StatusBar := StatusBarOf(FForm);
  AssertTrue('the long name reaches the build context',
    Pos(StringOfChar('w', 200), FForm.StatusItemText(siBuildContext)) = 1);
  Used := 0;
  for Index := 0 to StatusBar.Panels.Count - 1 do
  begin
    if StatusBar.Panels[Index].Text = FForm.StatusItemText(siBuildContext) then
      AssertTrue('the long build context is capped: ' +
        IntToStr(StatusBar.Panels[Index].Width),
        StatusBar.Panels[Index].Width <= 280);
    if StatusBar.Panels[Index].Width > 0 then
      Inc(Used, StatusBar.Panels[Index].Width);
  end;
  AssertTrue(Format('the fixed panels fit the window: %d of %d',
    [Used, FForm.ScaleFormTo96(FForm.ClientWidth)]),
    Used <= FForm.ScaleFormTo96(FForm.ClientWidth));
end;

procedure TMainFormShellTests.EveryToolWindowHasAnIconThatExists;
var
  Images: TTyLucideImageList;
  Index, Seen: Integer;
  Window: TTyToolWindow;
begin
  Images := FForm.FindComponent('ToolImages') as TTyLucideImageList;
  Seen := 0;
  for Index := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[Index] is TTyToolWindow then
    begin
      Window := TTyToolWindow(FForm.Components[Index]);
      Inc(Seen);
      AssertTrue(Window.Name + ' has its icon ' + Window.ImageName,
        Images.Names.IndexOf(Window.ImageName) >= 0);
    end;
  AssertTrue('the windows are looked at', Seen > 8);
end;

procedure TMainFormShellTests.TheChosenThemeSurvivesARestart;
begin
  FForm.SelectTheme(ptLight);
  FreeAndNil(FForm);
  AssertTrue('the light theme is what the next start applies',
    StoredProductTheme = ptLight);
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

procedure TMainFormShellTests.CtrlShiftPOpensTheCommandCenter;
begin
  AssertFalse('the command center starts closed', FForm.QuickPickShowing);
  PressCtrl(VK_P, [ssCtrl, ssShift]);
  AssertTrue('Ctrl+Shift+P opens the command center', FForm.QuickPickShowing);
  AssertTrue('which lists the commands',
    Length(FForm.QuickPickTitlesForTest) >= 12);
end;

procedure TMainFormShellTests.AFullStatusBarFitsTheWindow;
var
  Directory, Text: string;
  StatusBar: TTyStatusBar;
  Index, Used: Integer;
begin
  Directory := CreateTestDirectory('tyfpcode-fullstatus-');
  Text := ReadTestFile(LpiFixturePath('build_modes.lpi'));
  Text := StringReplace(Text, '<Title Value="build modes"/>',
    '<Title Value="' + StringOfChar('w', 200) + '"/>', []);
  WriteTestFile(Directory + 'build_modes.lpi', Text);
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Directory + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), Directory + 'helper.pas');
  FForm.Width := 800;
  AssertTrue('the long-named project opens',
    FForm.OpenDocument(Directory + 'build_modes.lpi'));
  AssertTrue('a unit opens', FForm.OpenDocument(Directory + 'helper.pas'));
  FForm.StageOutputLineForTest('helper.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('helper.pas(5,3) Warning: Second warning');
  FForm.Poll;
  AssertTrue('the caret item shows', FForm.StatusItemText(siCaret) <> '');
  AssertTrue('the problems item shows', FForm.StatusItemText(siProblems) <> '');
  StatusBar := StatusBarOf(FForm);
  Used := 0;
  for Index := 0 to StatusBar.Panels.Count - 1 do
    if StatusBar.Panels[Index].Width > 0 then
      Inc(Used, StatusBar.Panels[Index].Width);
  AssertTrue(Format('every item fits an 800 wide window: %d of %d',
    [Used, FForm.ScaleFormTo96(FForm.ClientWidth)]),
    Used <= FForm.ScaleFormTo96(FForm.ClientWidth));
  AssertTrue('the caret item keeps its whole text',
    PanelHolding(StatusBar, FForm.StatusItemText(siCaret)) >= 0);
end;

procedure TMainFormShellTests.CollectControlsOnFrames(AParent: TWinControl;
  AFound: TFPList);
var
  Control: TControl;
  Index: Integer;
begin
  for Index := 0 to AParent.ControlCount - 1 do
  begin
    Control := AParent.Controls[Index];
    if (AParent is TCustomFrame) and (Control is TTyCustomControl) then
      AFound.Add(Control);
    if Control is TWinControl then
      CollectControlsOnFrames(TWinControl(Control), AFound);
  end;
end;

procedure TMainFormShellTests.ControlsOnAFrameTakeTheHostsBackgroundAtTheirCorners;
var
  Control: TControl;
  Corner: TTyColor;
  Found: TFPList;
  Host: TTyColor;
  Index: Integer;
  Theme: TTyProductTheme;
begin
  Found := TFPList.Create;
  try
    CollectControlsOnFrames(FForm, Found);
    AssertTrue('the commit button sits on the Source Control frame',
      Found.IndexOf(Named('CommitButton')) >= 0);
    for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
    begin
      FForm.SelectTheme(Theme);
      for Index := 0 to Found.Count - 1 do
      begin
        Control := TControl(Found[Index]);
        AssertTrue(Control.Name + ' resolves the fill behind its corners',
          TyResolveParentBg(Control, Corner));
        AssertTrue(Control.Name + '''s frame resolves its host''s background',
          TyResolveParentBg(Control.Parent, Host));
        AssertEquals(Control.Name + ' on ' + Control.Parent.Name + ' in the ' +
          ProductThemeName(Theme) + ' theme takes the host''s background ' +
          'at its corners', IntToHex(Host, 8), IntToHex(Corner, 8));
      end;
    end;
  finally
    Found.Free;
  end;
end;

procedure TMainFormShellTests.CollectIconLists(AParent: TWinControl;
  AControls, ALists: TFPList);
var
  Control: TControl;
  Images: TObject;
  Index: Integer;
begin
  for Index := 0 to AParent.ControlCount - 1 do
  begin
    Control := AParent.Controls[Index];
    Images := nil;
    if Control is TTyCustomTreeView then
      Images := TTyCustomTreeView(Control).Images
    else if Control is TTyListView then
      Images := TTyListView(Control).SmallImages
    else if Control is TTyCustomAdvancedListBox then
      Images := TTyCustomAdvancedListBox(Control).Images;
    if Images is TTyLucideImageList then
    begin
      AControls.Add(Control);
      ALists.Add(Images);
    end;
    if Control is TWinControl then
      CollectIconLists(TWinControl(Control), AControls, ALists);
  end;
end;

procedure TMainFormShellTests.IconsInTreesAndListsTakeTheirControlsInk;
var
  Control: TTyCustomControl;
  Controls: TFPList;
  Index: Integer;
  Lists: TFPList;
  Theme: TTyProductTheme;
begin
  Controls := TFPList.Create;
  Lists := TFPList.Create;
  try
    CollectIconLists(FForm, Controls, Lists);
    AssertTrue('the Source Control tree draws icons from a Lucide list',
      Controls.IndexOf(Named('ChangesTree')) >= 0);
    AssertTrue('the Tasks list draws icons from a Lucide list',
      Controls.IndexOf(Named('TasksList')) >= 0);
    AssertTrue('the notifications list draws icons from a Lucide list',
      Controls.IndexOf(Named('NotificationsList')) >= 0);
    for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
    begin
      FForm.SelectTheme(Theme);
      for Index := 0 to Controls.Count - 1 do
      begin
        Control := TTyCustomControl(Controls[Index]);
        AssertEquals(Control.Name + '''s icons in the ' +
          ProductThemeName(Theme) + ' theme take the ink of the control',
          IntToHex(TyGlyphColorDefault, 8),
          IntToHex(TTyLucideImageList(Lists[Index]).GlyphColor, 8));
      end;
    end;
  finally
    Lists.Free;
    Controls.Free;
  end;
end;

procedure TMainFormShellTests.ATreeMadeAfterTheThemeTakesItsInkAtOnce;
var
  Surface: TTyTreeViewSurface;
  SurfaceRef: ITyTreeSurface;
  Theme: TTyProductTheme;
  Tree: TTyTreeView;
begin
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
  begin
    FForm.SelectTheme(Theme);
    Tree := TTyTreeView.Create(nil);
    try
      Tree.Parent := FForm;
      Surface := TTyTreeViewSurface.Create(Tree);
      SurfaceRef := Surface;
      AssertEquals('a tree made in the ' + ProductThemeName(Theme) +
        ' theme draws its icons in its own ink from the start',
        IntToHex(TyGlyphColorDefault, 8),
        IntToHex(TTyLucideImageList(Tree.Images).GlyphColor, 8));
      Surface.Detach;
      SurfaceRef := nil;
    finally
      Tree.Free;
    end;
  end;
end;

procedure TMainFormShellTests.ADarkTreeDrawsItsIconInItsTextColour;
const
  Tolerance = 48;
var
  Background: TColor;
  Bitmap: TBitmap;
  BestDistance: Integer;
  BestPixel: TColor;
  Distance: Integer;
  Images: TTyLucideImageList;
  Ink: TColor;
  Item: TTyTreeNodeItem;
  Pixel: TColor;
  Tree: TTyTreeView;
  X: Integer;
  Y: Integer;
begin
  FForm.SelectTheme(ptDark);
  Tree := TTyTreeView.Create(nil);
  try
    Tree.Parent := FForm;
    Tree.SetBounds(0, 0, 200, 60);
    Images := TTyLucideImageList.Create(Tree);
    Images.Names.Add('file');
    Tree.Images := Images;
    Item := Tree.Items.Add(nil, '');
    Item.ImageName := 'file';
    Ink := TyColorToLCL(
      TTyStyledControlAccess(Tree).StyleInState([]).TextColor);
    Bitmap := TBitmap.Create;
    try
      Bitmap.SetSize(Tree.Width, Tree.Height);
      Tree.RenderTo(Bitmap.Canvas, Rect(0, 0, Tree.Width, Tree.Height),
        Tree.Font.PixelsPerInch);
      Background := Bitmap.Canvas.Pixels[Tree.Width - 4, 2];
      BestDistance := 0;
      BestPixel := Background;
      for Y := 0 to 24 do
        for X := 0 to 40 do
        begin
          Pixel := Bitmap.Canvas.Pixels[X, Y];
          Distance := Abs(Red(Pixel) - Red(Background)) +
            Abs(Green(Pixel) - Green(Background)) +
            Abs(Blue(Pixel) - Blue(Background));
          if Distance > BestDistance then
          begin
            BestDistance := Distance;
            BestPixel := Pixel;
          end;
        end;
      AssertTrue('the icon was drawn: some pixel differs from the background',
        BestDistance > 0);
      AssertTrue('the icon red is within ' + IntToStr(Tolerance) +
        ' of the text colour, got ' + IntToHex(BestPixel, 6),
        Abs(Red(BestPixel) - Red(Ink)) <= Tolerance);
      AssertTrue('the icon green is within ' + IntToStr(Tolerance) +
        ' of the text colour, got ' + IntToHex(BestPixel, 6),
        Abs(Green(BestPixel) - Green(Ink)) <= Tolerance);
      AssertTrue('the icon blue is within ' + IntToStr(Tolerance) +
        ' of the text colour, got ' + IntToHex(BestPixel, 6),
        Abs(Blue(BestPixel) - Blue(Ink)) <= Tolerance);
    finally
      Bitmap.Free;
    end;
  finally
    Tree.Free;
  end;
end;

procedure TMainFormShellTests.CheckFramesBelow(AOwner: TComponent);
var
  Index: Integer;
begin
  for Index := 0 to AOwner.ComponentCount - 1 do
  begin
    if AOwner.Components[Index] is TCustomFrame then
      AssertTrue(AOwner.Components[Index].ClassName +
        ' on the main form is a TTyFrame',
        AOwner.Components[Index] is TTyFrame);
    CheckFramesBelow(AOwner.Components[Index]);
  end;
end;

procedure TMainFormShellTests.EveryFrameIsATyFrame;
begin
  AssertTrue('TTyApiExplorerFrame is a TTyFrame', TTyApiExplorerFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyChangeBarFrame is a TTyFrame', TTyChangeBarFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyDeployFlowFrame is a TTyFrame', TTyDeployFlowFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyExplorerFrame is a TTyFrame', TTyExplorerFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyExplorerSectionsFrame is a TTyFrame', TTyExplorerSectionsFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyExportFlowFrame is a TTyFrame', TTyExportFlowFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyMergeFrame is a TTyFrame', TTyMergeFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyNewItemFlowFrame is a TTyFrame', TTyNewItemFlowFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyNotificationsFrame is a TTyFrame', TTyNotificationsFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyOutlineFrame is a TTyFrame', TTyOutlineFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyProblemsFrame is a TTyFrame', TTyProblemsFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyProjectsFrame is a TTyFrame', TTyProjectsFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyQuickPickFrame is a TTyFrame', TTyQuickPickFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyRefactorPreviewFrame is a TTyFrame', TTyRefactorPreviewFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyRenameFrame is a TTyFrame', TTyRenameFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTySearchFrame is a TTyFrame', TTySearchFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTySourceControlFrame is a TTyFrame', TTySourceControlFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyTasksFrame is a TTyFrame', TTyTasksFrame.InheritsFrom(TTyFrame));
  AssertTrue('TTyWelcomeFrame is a TTyFrame', TTyWelcomeFrame.InheritsFrom(TTyFrame));
  CheckFramesBelow(FForm);
end;

initialization
  RegisterTest(TMainFormShellTests);
end.
