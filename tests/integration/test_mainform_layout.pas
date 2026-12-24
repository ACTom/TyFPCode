unit test_mainform_layout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, ExtCtrls, Menus, fpcunit, testregistry,
  tyControls.Menu, tyControls.StatusBar, tyControls.Form,
  tyfpcode.mainform, test_support, test_mainform_support;

type
  TMainFormLayoutTests = class(TTestCase)
  private
    FForm: TMainForm;
    function BottomsReported(const AClaim, ALower, AUpper: string): string;
    function CaptionsReported: string;
    function ChildBottom(const AName: string): Integer;
    function ChildNamed(const AName: string): TControl;
    function MainMenuNamed: TMainMenu;
    function MenuBarNamed: TTyMenuBar;
    function TopCaption(AIndex: Integer): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure StatusBarAnchorsTheBottomOfTheWorkbench;
    procedure OutputHostSitsAboveTheStatusBar;
    procedure NamingForTestsPaintsNoCaption;
    procedure MenuBarLivesInsideTheTitleBarZone;
    procedure TitleBarShowsTheProgramIcon;
    procedure NoToolbarRemainsOnTop;
    procedure TopLevelMenusCarryMnemonics;
  end;

implementation

const
  TitleBarName = 'AppTitleBar';
  CommandBarName = 'CommandBar';
  MenuBarName = 'MenuBar';
  MainMenuName = 'MainMenu';
  StatusBarName = 'StatusBarControl';
  OutputHostName = 'OutputHost';
  OutputWinName = 'OutputWin';
  BottomBarName = 'BottomBar';
  OutputSplitterName = 'OutputSplitter';

function TMainFormLayoutTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

function TMainFormLayoutTests.MainMenuNamed: TMainMenu;
var
  Found: TComponent;
begin
  Found := FForm.FindComponent(MainMenuName);
  AssertNotNull('the workbench main menu is reachable by name', Found);
  AssertTrue('the workbench main menu is a TMainMenu',
    Found is TMainMenu);
  Result := TMainMenu(Found);
end;

function TMainFormLayoutTests.MenuBarNamed: TTyMenuBar;
var
  Bar: TControl;
begin
  Bar := ChildNamed(MenuBarName);
  AssertTrue('the workbench menu bar is a TTyMenuBar',
    Bar is TTyMenuBar);
  Result := TTyMenuBar(Bar);
end;

function TMainFormLayoutTests.TopCaption(AIndex: Integer): string;
begin
  Result := MainMenuNamed.Items[AIndex].Caption;
end;

function TMainFormLayoutTests.ChildBottom(const AName: string): Integer;
var
  Child: TControl;
begin
  Child := ChildNamed(AName);
  Result := Child.Top + Child.Height;
end;

function TMainFormLayoutTests.BottomsReported(const AClaim, ALower,
  AUpper: string): string;
begin
  Result := AClaim + ': ' + ALower + ' bottom ' +
    IntToStr(ChildBottom(ALower)) + ', ' + AUpper + ' bottom ' +
    IntToStr(ChildBottom(AUpper));
end;

function TMainFormLayoutTests.CaptionsReported: string;
begin
  Result := StatusBarName + '=[' + ChildNamed(StatusBarName).Caption +
    '] ' + OutputSplitterName + '=[' +
    ChildNamed(OutputSplitterName).Caption + ']';
end;

procedure TMainFormLayoutTests.SetUp;
begin
  inherited SetUp;
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormLayoutTests.TearDown;
begin
  FForm.Free;
  FForm := nil;
  inherited TearDown;
end;

procedure TMainFormLayoutTests.StatusBarAnchorsTheBottomOfTheWorkbench;
begin
  AssertTrue('the status bar keeps a themed height of ' +
    IntToStr(ChildNamed(StatusBarName).Height),
    ChildNamed(StatusBarName).Height > 0);
  AssertTrue(BottomsReported('the status bar is ordered below its splitter',
    StatusBarName, OutputSplitterName),
    ChildBottom(StatusBarName) > ChildBottom(OutputSplitterName));
end;

procedure TMainFormLayoutTests.OutputHostSitsAboveTheStatusBar;
begin
  AssertNull('OutputHost is gone', FForm.FindComponent(OutputHostName));
  AssertTrue('the output window lives in the bottom bar',
    ChildNamed(OutputWinName).Parent = ChildNamed(BottomBarName));
  AssertTrue('the output memo lives in the output window',
    ChildNamed('OutputMemo').Parent = ChildNamed(OutputWinName));
end;

procedure TMainFormLayoutTests.NamingForTestsPaintsNoCaption;
var
  StatusBar: TTyStatusBar;
  Index: Integer;
begin
  AssertEquals('naming a workbench child for tests must not caption it',
    StatusBarName + '=[] ' + OutputSplitterName + '=[]', CaptionsReported);
  FForm.Poll;
  StatusBar := ChildNamed(StatusBarName) as TTyStatusBar;
  AssertTrue('the status bar reports items of its own',
    StatusBar.Panels.Count > 0);
  for Index := 0 to StatusBar.Panels.Count - 1 do
    AssertTrue('no status item shows the bar''s name',
      StatusBar.Panels[Index].Text <> StatusBarName);
end;

procedure TMainFormLayoutTests.MenuBarLivesInsideTheTitleBarZone;
var
  Bar: TTyMenuBar;
begin
  Bar := MenuBarNamed;
  AssertTrue('the menu bar is hosted in the title bar zone',
    Bar.Parent = ChildNamed(TitleBarName));
  AssertTrue('the main menu is bound through the menu bar',
    Bar.Menu = MainMenuNamed);
  AssertTrue('the form dispatches shortcuts through the menu bar',
    FForm.MenuBar = Bar);
  AssertEquals('the menu bar follows the icon in the title bar band',
    Ord(alLeft), Ord(Bar.Align));
  AssertNull('the form menu stays empty', FForm.Menu);
end;

procedure TMainFormLayoutTests.TitleBarShowsTheProgramIcon;
var
  TitleBar: TTyTitleBar;
begin
  TitleBar := ChildNamed(TitleBarName) as TTyTitleBar;
  AssertTrue('the title bar draws the program icon', TitleBar.ShowIcon);
  AssertFalse('the title bar carries no icon of its own, so it draws the program''s',
    Assigned(TitleBar.Icon) and not TitleBar.Icon.Empty);
end;

procedure TMainFormLayoutTests.NoToolbarRemainsOnTop;
begin
  AssertNull('the command toolbar is gone',
    FForm.FindComponent(CommandBarName));
end;

procedure TMainFormLayoutTests.TopLevelMenusCarryMnemonics;
const
  Tops: array[0..8] of string = ('&File', '&Edit', '&Search', '&View',
    '&Project', '&Run', '&Git', '&Tools', '&Help');
var
  Index: Integer;
begin
  AssertEquals('the workbench menu carries nine tops',
    Length(Tops), MainMenuNamed.Items.Count);
  for Index := 0 to High(Tops) do
    AssertEquals('in their order', Tops[Index], TopCaption(Index));
end;

initialization
  RegisterTest(TMainFormLayoutTests);

end.
