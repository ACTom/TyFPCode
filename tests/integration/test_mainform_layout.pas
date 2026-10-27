unit test_mainform_layout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, ExtCtrls, Menus, fpcunit, testregistry,
  tyControls.Menu, tyControls.StatusBar,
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
    function LeafCaption(ATop, ALeaf: Integer): string;
    function LeafClickAssigned(ATop, ALeaf: Integer): Boolean;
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
  AppIconName = 'AppIcon';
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

function TMainFormLayoutTests.LeafCaption(ATop, ALeaf: Integer): string;
begin
  Result := MainMenuNamed.Items[ATop].Items[ALeaf].Caption;
end;

function TMainFormLayoutTests.LeafClickAssigned(ATop,
  ALeaf: Integer): Boolean;
begin
  Result := Assigned(MainMenuNamed.Items[ATop].Items[ALeaf].OnClick);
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
begin
  AssertEquals('naming a workbench child for tests must not caption it',
    StatusBarName + '=[] ' + OutputSplitterName + '=[]', CaptionsReported);
  AssertTrue('the status bar still reports its own text, not its name: ' +
    (ChildNamed(StatusBarName) as TTyStatusBar).SimpleText,
    ((ChildNamed(StatusBarName) as TTyStatusBar).SimpleText <> '') and
    ((ChildNamed(StatusBarName) as TTyStatusBar).SimpleText <> StatusBarName));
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
  AssertEquals('the menu bar keeps fixed placement', Ord(alNone),
    Ord(Bar.Align));
  AssertEquals('the menu bar starts after the icon', 28, Bar.Left);
  AssertEquals('the menu bar sits below the drag edge', 4, Bar.Top);
  AssertEquals('the menu bar keeps titlebar height', 26, Bar.Height);
  AssertNull('the form menu stays empty', FForm.Menu);
end;

procedure TMainFormLayoutTests.TitleBarShowsTheProgramIcon;
var
  Icon: TControl;
begin
  Icon := ChildNamed(AppIconName);
  AssertTrue('the program icon is a TImage', Icon is TImage);
  AssertTrue('the program icon lives in the title bar zone',
    Icon.Parent = ChildNamed(TitleBarName));
  AssertTrue('the program icon is shown',
    Icon.Visible and (Icon.Width > 0) and (Icon.Height > 0));
  AssertNotNull('the program icon carries a picture',
    (Icon as TImage).Picture.Graphic);
  AssertEquals('the program icon keeps fixed placement', Ord(alNone),
    Ord(Icon.Align));
  AssertEquals('the program icon starts at the titlebar edge', 4,
    Icon.Left);
  AssertEquals('the program icon centers vertically', 7, Icon.Top);
  AssertEquals('the program icon keeps width', 20, Icon.Width);
  AssertEquals('the program icon keeps height', 20, Icon.Height);
end;

procedure TMainFormLayoutTests.NoToolbarRemainsOnTop;
begin
  AssertNull('the command toolbar is gone',
    FForm.FindComponent(CommandBarName));
end;

procedure TMainFormLayoutTests.TopLevelMenusCarryMnemonics;
begin
  AssertEquals('the workbench menu carries seven tops',
    7, MainMenuNamed.Items.Count);
  AssertEquals('file tops the menu', '&File', TopCaption(0));
  AssertEquals('edit follows file', '&Edit', TopCaption(1));
  AssertEquals('build follows edit', '&Build', TopCaption(2));
  AssertEquals('run follows build', '&Run', TopCaption(3));
  AssertEquals('view follows run', '&View', TopCaption(4));
  AssertEquals('terminal follows view', '&Terminal', TopCaption(5));
  AssertEquals('help closes the menu', '&Help', TopCaption(6));
  AssertEquals('file offers open', 'Open', LeafCaption(0, 0));
  AssertEquals('file offers save', 'Save', LeafCaption(0, 1));
  AssertEquals('edit offers find', 'Find', LeafCaption(1, 0));
  AssertEquals('build offers build', 'Build', LeafCaption(2, 0));
  AssertEquals('run offers run', 'Run', LeafCaption(3, 0));
  AssertEquals('run offers stop', 'Stop', LeafCaption(3, 1));
  AssertEquals('view offers start center', 'Start Center', LeafCaption(4, 0));
  AssertEquals('view offers move left', 'Move Left', LeafCaption(4, 2));
  AssertEquals('view offers move right', 'Move Right', LeafCaption(4, 3));
  AssertEquals('terminal offers terminal', 'Terminal', LeafCaption(5, 0));
  AssertTrue('open stays wired', LeafClickAssigned(0, 0));
  AssertTrue('save stays wired', LeafClickAssigned(0, 1));
  AssertTrue('build stays wired', LeafClickAssigned(2, 0));
  AssertTrue('run stays wired', LeafClickAssigned(3, 0));
  AssertTrue('stop stays wired', LeafClickAssigned(3, 1));
  AssertTrue('move left stays wired', LeafClickAssigned(4, 2));
  AssertTrue('move right stays wired', LeafClickAssigned(4, 3));
end;

initialization
  RegisterTest(TMainFormLayoutTests);

end.
