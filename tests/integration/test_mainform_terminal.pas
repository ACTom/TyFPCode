unit test_mainform_terminal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, Menus, fpcunit, testregistry,
  ATSynEdit, tyControls.Memo,
  tyControls.DropButtons, tyControls.GlyphButtons, tyControls.PageControl,
  tyControls.Terminal, tyControls.Terminal.Buffer, tyControls.ToolWindows,
  tyfpcode.mainform, tyfpcode.term.session, tyfpcode.term.shells,
  test_mainform_support, test_support;

type
  TMainFormTerminalTests = class(TTestCase)
  private
    FForm: TMainForm;
    function ChildNamed(const AName: string): TControl;
    function CountEditors: Integer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheWorkbenchOwnsItsTerminalSurface;
    procedure TheTerminalKnowsItRunsUnderConPty;
    procedure NoLegacyTerminalRemains;
    procedure OpeningNothingSpawnsNoTerminalChild;
    procedure TheWorkbenchStillConstructsExactlyOneCodeEditor;
  end;

  TMainFormShellTabTests = class(TTestCase)
  private
    FForm: TQueuedTerminalMainForm;
    FKept: TKeptSettings;
    FRoot: string;
    function Button: TTyDropDownButton;
    function Last: TQueuedTerminalProvider;
    function Pages: TTyPageControl;
    function Titles: string;
    procedure ShowTheTerminal;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AClickOnTheTabStartsAShell;
    procedure NothingStartsWhileItIsHidden;
    procedure TheArrowListsTheShellsOfTheMachine;
    procedure AChosenShellStartsInTheFolderOfTheProject;
    procedure TheDefaultShellIsChosenThere;
    procedure AShellThatEndsWellTakesItsTabAlong;
    procedure AShellThatFailsKeepsItsText;
    procedure ClosingTheLastOneClosesThePanel;
  end;

implementation

procedure TMainFormTerminalTests.SetUp;
begin
  inherited SetUp;
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormTerminalTests.TearDown;
begin
  FForm.Free;
  FForm := nil;
  inherited TearDown;
end;

function TMainFormTerminalTests.ChildNamed(const AName: string): TControl;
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

function TMainFormTerminalTests.CountEditors: Integer;
var
  I: Integer;
begin
  Result := 0;
  Result := Result + CountOwnedComponents(FForm, TATSynEdit);
end;

procedure TMainFormTerminalTests.TheTerminalKnowsItRunsUnderConPty;
var
  Terminal: TTyTerminalView;
begin
  Terminal := ChildNamed('TerminalControl') as TTyTerminalView;
  AssertTrue('the terminal is told it sits behind ConPTY',
    Terminal.Core.WindowsPty.Backend = twpConPty);
  AssertTrue('and which Windows build runs it',
    Terminal.Core.WindowsPty.BuildNumber > 0);
  AssertTrue('the colours come from the theme',
    Terminal.ColorSource = tsrcTheme);
end;

procedure TMainFormTerminalTests.NoLegacyTerminalRemains;
begin
  AssertNull('no legacy terminal memo', FForm.FindComponent('TerminalMemo'));
  AssertNull('no legacy terminal input',
    FForm.FindComponent('TerminalInput'));
  AssertNull('no legacy terminal host', FForm.FindComponent('TerminalHost'));
end;

procedure TMainFormTerminalTests.TheWorkbenchOwnsItsTerminalSurface;
var
  MainMenu: TMainMenu;
begin
  AssertNull('TerminalHost is gone', FForm.FindComponent('TerminalHost'));
  AssertTrue('the terminal view is a TyControls terminal',
    ChildNamed('TerminalControl') is TControl);
  AssertTrue('the terminal pages live in the window',
    ChildNamed('TerminalPages').Parent = ChildNamed('TerminalWin'));
  AssertNull('the legacy terminal memo is gone',
    FForm.FindComponent('TerminalMemo'));
  AssertNull('the legacy terminal input is gone',
    FForm.FindComponent('TerminalInput'));
  MainMenu := FForm.FindComponent('MainMenu') as TMainMenu;
  AssertNotNull('the workbench menu is reachable', MainMenu);
  AssertNotNull('the View menu shows the terminal',
    MainMenu.Items.Find('&View').Find('Terminal'));
end;

procedure TMainFormTerminalTests.OpeningNothingSpawnsNoTerminalChild;
begin
  AssertFalse('constructing the workbench starts no terminal child',
    FForm.TerminalOpen);
end;

procedure TMainFormTerminalTests.TheWorkbenchStillConstructsExactlyOneCodeEditor;
begin
  AssertEquals('Welcome hides the code views at launch', 0,
    FForm.VisibleEditorCountForTest);
end;

procedure TMainFormShellTabTests.SetUp;
begin
  inherited SetUp;
  QueuedTerminalProviders := nil;
  FKept := TKeptSettings.Create;
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('shelltabs'));
  FForm := TQueuedTerminalMainForm.Create(nil);
  FForm.Show;
end;

procedure TMainFormShellTabTests.TearDown;
var
  Failed: string;
begin
  FreeAndNil(FForm);
  FKept.PutBack;
  FreeAndNil(FKept);
  RemoveTestTree(FRoot, GetTickCount64 + 30000, Failed);
  inherited TearDown;
end;

function TMainFormShellTabTests.Last: TQueuedTerminalProvider;
begin
  Result := QueuedTerminalProviders[High(QueuedTerminalProviders)];
end;

function TMainFormShellTabTests.Pages: TTyPageControl;
begin
  Result := FindOwnedComponent(FForm, 'TerminalPages') as TTyPageControl;
end;

function TMainFormShellTabTests.Button: TTyDropDownButton;
begin
  Result := FindOwnedComponent(FForm, 'TerminalNewTabButton') as
    TTyDropDownButton;
end;

function TMainFormShellTabTests.Titles: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to Pages.PageCount - 1 do
    Result := Result + Pages.Pages[Index].Caption + '|';
end;

procedure TMainFormShellTabTests.ShowTheTerminal;
begin
  FForm.SelectBottomPageForTest('terminal');
  FForm.Poll;
end;

procedure TMainFormShellTabTests.AClickOnTheTabStartsAShell;
begin
  ShowTheTerminal;
  AssertTrue('one runs at once', FForm.TerminalOpen);
  AssertEquals('named after its shell', DetectShells[0].Name + '|', Titles);
  AssertEquals('nobody is told to do it by hand', '',
    Trim(FForm.TerminalControlTextForTest));
  FForm.Poll;
  AssertEquals('and only one', 1, Pages.PageCount);
end;

procedure TMainFormShellTabTests.NothingStartsWhileItIsHidden;
begin
  FForm.SelectBottomPageForTest('problems');
  FForm.Poll;
  AssertFalse(FForm.TerminalOpen);
  AssertEquals(0, Pages.PageCount);
end;

procedure TMainFormShellTabTests.TheArrowListsTheShellsOfTheMachine;
var
  Index: Integer;
  Shells: TTyShellProfileArray;
begin
  Shells := DetectShells;
  Button.OnDropDown(Button);
  AssertTrue('there are some', Length(Shells) > 1);
  for Index := 0 to High(Shells) do
    AssertEquals(Shells[Index].Name,
      Button.DropDownMenu.Items[Index].Caption);
  AssertEquals('a line', '-',
    Button.DropDownMenu.Items[Length(Shells)].Caption);
  AssertEquals('and the default to choose', Length(Shells),
    Button.DropDownMenu.Items[Length(Shells) + 1].Count);
end;

procedure TMainFormShellTabTests.AChosenShellStartsInTheFolderOfTheProject;
begin
  WriteTestFile(FRoot + 'a.pas', 'unit a;');
  AssertTrue(FForm.OpenDocument(FRoot + 'a.pas'));
  ShowTheTerminal;
  AssertTrue('the first one too', SameFileName(FRoot,
    IncludeTrailingPathDelimiter(Last.StartedDirectory)));
  Button.OnDropDown(Button);
  Button.DropDownMenu.Items[1].Click;
  FForm.Poll;
  AssertEquals(DetectShells[0].Name + '|' + DetectShells[1].Name + '|',
    Titles);
  AssertEquals('with its arguments', Trim(DetectShells[1].Executable + ' ' +
    string.Join(' ', DetectShells[1].Arguments)), Last.StartedProgram);
  AssertTrue(SameFileName(FRoot, IncludeTrailingPathDelimiter(
    Last.StartedDirectory)));
end;

procedure TMainFormShellTabTests.TheDefaultShellIsChosenThere;
var
  Choices: TMenuItem;
begin
  Button.OnDropDown(Button);
  Choices := Button.DropDownMenu.Items[Button.DropDownMenu.Items.Count - 1];
  AssertTrue('the first is the one', Choices[0].Checked);
  Choices[1].Click;
  ShowTheTerminal;
  AssertEquals(DetectShells[1].Name + '|', Titles);
end;

procedure TMainFormShellTabTests.AShellThatEndsWellTakesItsTabAlong;
begin
  ShowTheTerminal;
  Button.OnClick(Button);
  AssertEquals(2, Pages.PageCount);
  Last.EndWith(0);
  FForm.Poll;
  FForm.Poll;
  AssertEquals('exit closes the tab', 1, Pages.PageCount);
  AssertTrue('the other one goes on', FForm.TerminalOpen);
end;

procedure TMainFormShellTabTests.AShellThatFailsKeepsItsText;
begin
  ShowTheTerminal;
  Last.EndWith(3);
  FForm.Poll;
  FForm.Poll;
  AssertEquals(1, Pages.PageCount);
  AssertTrue(FForm.TerminalControlTextForTest, Pos('exit 3',
    FForm.TerminalControlTextForTest) > 0);
end;

procedure TMainFormShellTabTests.ClosingTheLastOneClosesThePanel;
var
  Bar: TTyToolWindowBar;
begin
  ShowTheTerminal;
  Bar := FindOwnedComponent(FForm, 'BottomBar') as TTyToolWindowBar;
  AssertFalse(Bar.Collapsed);
  (FindOwnedComponent(FForm, 'TerminalCloseTabButton') as
    TTySpeedButton).Click;
  FForm.Poll;
  AssertEquals(0, Pages.PageCount);
  AssertTrue('nothing is left to show', Bar.Collapsed);
  ShowTheTerminal;
  AssertEquals('it comes back with a new one', 1, Pages.PageCount);
end;

initialization
  RegisterTest(TMainFormTerminalTests);
  RegisterTest(TMainFormShellTabTests);

end.
