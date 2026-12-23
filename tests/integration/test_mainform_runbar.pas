unit test_mainform_runbar;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Menus, fpcunit, testregistry, tyControls.TreeView,
  tyfpcode.ui.runbar, tyfpcode.ui.projectsframe, test_design_support;

type
  TMainFormRunBarTests = class(TTyDesignWindowTestCase)
  private
    FCompilers: string;
    function Bar: TTyRunBarFrame;
    function Projects: TTyProjectsFrame;
    function ProjectPath: string;
    procedure ChooseIn(AMenu: TPopupMenu; const ACaption: string);
    procedure DoubleClickNode(const AText: string);
    procedure OpenTool;
    procedure RunUntil(const AText: string);
    function NodeWith(const AText: string): TTyTreeNodeItem;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheTitleBarBuildsAndRuns;
    procedure AProjectThatNamesNoProgramRuns;
    procedure TheModeIsChosenInTheTitleBar;
    procedure ThePlatformIsChosenInTheTree;
    procedure TheChoiceComesBackWithTheProject;
    procedure TheTitleBarMakesRoom;
    procedure TheLayoutButtonsStandTogether;
    procedure AnAddedCompilerOffersItsPlatforms;
    procedure WithoutAProjectThereIsNothingToChoose;
  end;

implementation

uses
  Windows, Types, Forms, Controls, tyControls.Button, tyControls.Memo,
  tyControls.Form, tyControls.GlyphButtons, tyControls.ToolWindows,
  tyfpcode.app.controller, tyfpcode.core.settings,
  tyfpcode.create.builtin, tyfpcode.mainform, tyfpcode.ui.newitemflow,
  tyfpcode.ui.projectview, test_project_support, test_support;

type
  TTyControlAccess = class(TControl);

const
  FoldersVariable = 'TYFPCODE_COMPILER_FOLDERS';
  RunDeadlineMs = 60000;

var
  ChosenFolder: string;

function AnswerFolder(const ATitle, AStart: string;
  out AFolder: string): Boolean;
begin
  AFolder := ChosenFolder;
  Result := AFolder <> '';
end;

procedure TMainFormRunBarTests.SetUp;
begin
  FCompilers := CreateTestDirectory('tyfpcode-compilers-');
  InstallFakeCompiler(FCompilers + PathDelim + 'usual', ['i386-win32',
    'aarch64-linux']);
  SetEnvironmentVariable(PChar(FoldersVariable), PChar(FCompilers +
    PathDelim + 'usual'));
  BrowseNewItemFolder := @AnswerFolder;
  inherited SetUp;
end;

procedure TMainFormRunBarTests.TearDown;
var
  FailedPath: string;
begin
  inherited TearDown;
  SetEnvironmentVariable(PChar(FoldersVariable), nil);
  AssertTrue(RemoveTestTree(FCompilers, GetTickCount64 +
    TestTreeRemovalDeadlineMs, FailedPath));
end;

function TMainFormRunBarTests.Bar: TTyRunBarFrame;
begin
  Result := Form.FindComponent('RunBar') as TTyRunBarFrame;
end;

function TMainFormRunBarTests.Projects: TTyProjectsFrame;
begin
  Result := Form.FindComponent('ProjectsFrame') as TTyProjectsFrame;
end;

function TMainFormRunBarTests.ProjectPath: string;
begin
  Result := Root + 'Tool' + PathDelim + 'Tool.lpi';
end;

procedure TMainFormRunBarTests.OpenTool;
begin
  if not FileExists(ProjectPath) then
    CreateTemplateProject(BuiltinConsoleId, 'Tool', Root + 'Tool');
  Form.Show;
  AssertTrue('the project opens', Form.OpenDocument(ProjectPath));
  Form.Poll;
end;

procedure TMainFormRunBarTests.ChooseIn(AMenu: TPopupMenu;
  const ACaption: string);
var
  Index: Integer;
begin
  for Index := 0 to AMenu.Items.Count - 1 do
    if AMenu.Items[Index].Caption = ACaption then
    begin
      AMenu.Items[Index].Click;
      Form.Poll;
      Exit;
    end;
  Fail('the menu does not offer ' + ACaption);
end;

function TMainFormRunBarTests.NodeWith(const AText: string): TTyTreeNodeItem;
var
  Index: Integer;
begin
  for Index := 0 to Projects.Surface.Count - 1 do
  begin
    Result := Projects.Surface.NodeForTest(Index);
    if Result.Text = AText then
      Exit;
  end;
  Result := nil;
end;

procedure TMainFormRunBarTests.DoubleClickNode(const AText: string);
begin
  AssertNotNull('the tree shows ' + AText, NodeWith(AText));
  Projects.ProjectsTree.OnNodeDblClick(Projects.ProjectsTree,
    NodeWith(AText).Node);
  Form.Poll;
end;

procedure TMainFormRunBarTests.RunUntil(const AText: string);
var
  Deadline: QWord;
  Output: TTyMemo;
begin
  Output := Form.FindComponent('OutputMemo') as TTyMemo;
  Deadline := GetTickCount64 + RunDeadlineMs;
  while ((Pos(AText, Output.Text) = 0) or
    (Form.Controller.OperationState <> aosIdle)) and
    (GetTickCount64 < Deadline) do
  begin
    Form.Poll;
    Application.ProcessMessages;
    Sleep(5);
  end;
  AssertTrue('the output says ' + AText + ':'#10 + Output.Text,
    Pos(AText, Output.Text) > 0);
end;

procedure TMainFormRunBarTests.TheTitleBarBuildsAndRuns;
var
  Written: Integer;
begin
  OpenTool;
  AssertTrue('the bar is in the title bar', Bar.Parent is TTyTitleBar);
  AssertEquals('it says the mode', 'Debug', Bar.ModeButton.Caption);
  AssertEquals('and the platform', 'Windows 64-bit',
    Bar.PlatformButton.Caption);
  AssertTrue('a project that was never built can be run',
    Bar.ProgramRunButton.Enabled);
  AssertFalse('nothing can be stopped', Bar.ProgramStopButton.Enabled);
  TTyControlAccess(Bar.ProgramRunButton).Click;
  AssertEquals('it is built first', Ord(aosBuilding),
    Ord(Form.Controller.OperationState));
  AssertTrue('and can be stopped', Bar.ProgramStopButton.Enabled);
  AssertFalse('but not started again', Bar.ProgramRunButton.Enabled);
  RunUntil('Hello from Tool.');
  AssertTrue('the program is where the project says', FileExists(Root +
    'Tool\build\win64-x86_64\Debug\Tool.exe'));
  Written := FileAge(Root + 'Tool\build\win64-x86_64\Debug\Tool.exe');
  TTyControlAccess(Bar.ProgramRunButton).Click;
  AssertEquals('what is up to date runs at once', Ord(aosRunning),
    Ord(Form.Controller.OperationState));
  RunUntil('Hello from Tool.');
  AssertEquals('without another build', Written, FileAge(Root +
    'Tool\build\win64-x86_64\Debug\Tool.exe'));
  TTyControlAccess(Bar.BuildButton).Click;
  AssertEquals('Build builds', Ord(aosBuilding),
    Ord(Form.Controller.OperationState));
  RunUntil('Tool');
  KeepPicture('RunBar-ran');
end;

procedure TMainFormRunBarTests.AProjectThatNamesNoProgramRuns;
var
  First, Last: Integer;
  Text: string;
begin
  CreateTemplateProject(BuiltinConsoleId, 'Tool', Root + 'Tool');
  Text := ReadTestFile(ProjectPath);
  while Pos('<Target>', Text) > 0 do
  begin
    First := Pos('<Target>', Text);
    Last := Pos('</Target>', Text) + Length('</Target>');
    Delete(Text, First, Last - First);
  end;
  WriteTestFile(ProjectPath, Text);
  OpenTool;
  TTyControlAccess(Bar.ProgramRunButton).Click;
  RunUntil('Hello from Tool.');
end;

procedure TMainFormRunBarTests.TheModeIsChosenInTheTitleBar;
begin
  OpenTool;
  Bar.ModeButton.OnDropDown(Bar.ModeButton);
  AssertEquals('both modes are offered', 2, Bar.ModeMenu.Items.Count);
  AssertTrue('the active one is marked', Bar.ModeMenu.Items[0].Checked);
  ChooseIn(Bar.ModeMenu, 'Release');
  AssertEquals('Release', Form.Controller.ActiveConfiguration);
  AssertEquals('Release', Bar.ModeButton.Caption);
  AssertNotNull('the tree says so too', NodeWith('Build Modes (Release)'));
  TTyControlAccess(Bar.ProgramRunButton).Click;
  RunUntil('Hello from Tool.');
  AssertTrue('and that is what is built', FileExists(Root +
    'Tool\build\win64-x86_64\Release\Tool.exe'));
end;

procedure TMainFormRunBarTests.ThePlatformIsChosenInTheTree;
begin
  OpenTool;
  AssertNotNull('the active one is told',
    NodeWith('Target Platforms (Windows 64-bit)'));
  NodeWith('Target Platforms (Windows 64-bit)').Expanded := True;
  AssertNotNull('what has a compiler is offered', NodeWith('Windows 32-bit'));
  AssertNull('what has none is not', NodeWith('macOS ARM64'));
  DoubleClickNode('Linux ARM64');
  AssertEquals('aarch64-linux', Form.Controller.ActivePlatform.Name);
  AssertEquals('the title bar follows', 'Linux ARM64',
    Bar.PlatformButton.Caption);
  AssertNotNull('and the tree', NodeWith('Target Platforms (Linux ARM64)'));
  AssertTrue('which stays open',
    NodeWith('Target Platforms (Linux ARM64)').Expanded);
  (Form.FindComponent('LeftBar') as TTyToolWindowBar).ActiveWindow :=
    Form.FindComponent('ProjectWin') as TTyToolWindow;
  Form.Poll;
  Application.ProcessMessages;
  NodeWith('Build Modes (Debug)').Expanded := True;
  KeepPicture('RunBar-tree');
  AssertFalse('it does not run here', Bar.ProgramRunButton.Enabled);
  AssertFalse('nor under the debugger', Bar.DebugButton.Enabled);
  AssertTrue('and the button says why: ' + Bar.ProgramRunButton.Hint,
    Pos('Linux ARM64', Bar.ProgramRunButton.Hint) > 0);
  AssertTrue('it can be built', Bar.BuildButton.Enabled);
  DoubleClickNode('Release');
  AssertEquals('Release', Bar.ModeButton.Caption);
end;

procedure TMainFormRunBarTests.TheChoiceComesBackWithTheProject;
var
  Again: TMainForm;
begin
  OpenTool;
  Bar.ModeButton.OnDropDown(Bar.ModeButton);
  ChooseIn(Bar.ModeMenu, 'Release');
  Bar.PlatformButton.OnDropDown(Bar.PlatformButton);
  ChooseIn(Bar.PlatformMenu, 'Linux ARM64');
  AssertEquals('it is remembered', 'Release|aarch64-linux',
    Form.Settings.ProjectChoice[ProjectPath]);
  Again := TMainForm.Create(nil);
  try
    AssertTrue(Again.OpenDocument(ProjectPath));
    Again.Poll;
    AssertEquals('Release', Again.Controller.ActiveConfiguration);
    AssertEquals('aarch64-linux', Again.Controller.ActivePlatform.Name);
  finally
    Again.Free;
  end;
end;

function InkOf(AButton: TTySpeedButton): string;
begin
  Result := '#' + IntToHex(AButton.GlyphColor and $FFFFFF, 6);
end;

procedure TMainFormRunBarTests.TheTitleBarMakesRoom;
var
  Search, Toggle: TControl;
  Wide: Integer;

  procedure AssertApart;
  begin
    AssertTrue(Format('the search box %d..%d ends before the bar at %d in %d',
      [Search.Left, Search.Left + Search.Width, Bar.Left, Form.Width]),
      not Search.Visible or (Search.Left + Search.Width <= Bar.Left));
    AssertTrue(Format('the bar %d..%d ends before the other buttons at %d ' +
      'in %d', [Bar.Left, Bar.Left + Bar.Width, Toggle.Left, Form.Width]),
      Bar.Left + Bar.Width <= Toggle.Left);
    AssertTrue('the search box can be used', (Form.Width < 800) or
      (Search.Visible and (Search.Width >= 60)));
  end;

begin
  OpenTool;
  Search := Form.CommandCenterButton;
  Toggle := Form.ToggleSideBarButton;
  Form.Width := 1600;
  Application.ProcessMessages;
  Form.Poll;
  AssertApart;
  AssertEquals('Run is green', '#59A869', InkOf(Bar.ProgramRunButton));
  AssertEquals('Stop is red', '#E55765', InkOf(Bar.ProgramStopButton));
  AssertTrue('there is room for everything', Bar.PlatformButton.Visible and
    Bar.ModeButton.Visible);
  AssertTrue('in the order one reads: what, then where, then the buttons',
    (Bar.ModeButton.Left < Bar.PlatformButton.Left) and
    (Bar.PlatformButton.Left < Bar.BuildButton.Left) and
    (Bar.BuildButton.Left < Bar.ProgramRunButton.Left) and
    (Bar.ProgramRunButton.Left < Bar.DebugButton.Left) and
    (Bar.DebugButton.Left < Bar.ProgramStopButton.Left));
  AssertEquals('the search box is in the middle', Form.CommandCenterButton.
    Parent.ClientWidth div 2, Search.Left + Search.Width div 2);
  KeepPictureOf(Form.AppTitleBar, 'RunBar-wide');
  for Wide := 13 downto 7 do
  begin
    Form.Width := Wide * 100;
    Application.ProcessMessages;
    Form.Poll;
    AssertApart;
  end;
  AssertFalse('the platform gives way', Bar.PlatformButton.Visible);
  AssertTrue('the buttons do not', Bar.ProgramRunButton.Visible);
  KeepPictureOf(Form.AppTitleBar, 'RunBar-narrow');
  Form.Width := 1100;
  Application.ProcessMessages;
  Form.Poll;
  AssertApart;
  AssertTrue('the order stays when the choices come back',
    (Bar.ModeButton.Left < Bar.PlatformButton.Left) and
    (Bar.PlatformButton.Left < Bar.BuildButton.Left));
  KeepPictureOf(Form.AppTitleBar, 'RunBar-usual');
end;

procedure TMainFormRunBarTests.TheLayoutButtonsStandTogether;

  procedure AssertOrder(const AWhen: string);
  begin
    Application.ProcessMessages;
    Form.Poll;
    AssertTrue(AWhen + ' the right side has something to toggle',
      Form.ToggleRightBarButton.Visible);
    AssertTrue(Format('%s the run bar %d, side bar %d, panel %d, right %d',
      [AWhen, Bar.Left, Form.ToggleSideBarButton.Left,
      Form.TogglePanelButton.Left, Form.ToggleRightBarButton.Left]),
      (Bar.Left < Form.ToggleSideBarButton.Left) and
      (Form.ToggleSideBarButton.Left < Form.TogglePanelButton.Left) and
      (Form.TogglePanelButton.Left < Form.ToggleRightBarButton.Left));
  end;

begin
  OpenTool;
  AssertFalse('nothing is on the right at first',
    Form.ToggleRightBarButton.Visible);
  Form.Width := 1600;
  Application.ProcessMessages;
  OpenDesign(SampleLfm, SampleUnit);
  WaitForDesign;
  AssertOrder('with Components beside the design');
  KeepPictureOf(Form.AppTitleBar, 'RunBar-design');
  ModuleSwitch.ItemIndex := 0;
  Application.ProcessMessages;
  AssertFalse('they go with the design', Form.ToggleRightBarButton.Visible);
  ModuleSwitch.ItemIndex := 1;
  WaitForDesign;
  AssertOrder('the second time');
end;

procedure TMainFormRunBarTests.AnAddedCompilerOffersItsPlatforms;
var
  Added: string;
begin
  OpenTool;
  Added := InstallFakeCompiler(FCompilers + PathDelim + 'other',
    ['x86_64-linux', 'aarch64-linux']);
  ChosenFolder := FCompilers + PathDelim + 'other';
  Bar.PlatformButton.OnDropDown(Bar.PlatformButton);
  ChooseIn(Bar.PlatformMenu, 'Add Cross Compiler...');
  AssertEquals('it is remembered', Added, Form.Settings.CrossCompilers);
  AssertNotNull('and offers what is new', NodeWith('Linux x64'));
  Form.Settings.CrossCompilers := '';
  Form.Settings.Save;
end;

procedure TMainFormRunBarTests.WithoutAProjectThereIsNothingToChoose;
begin
  Form.Show;
  Form.Poll;
  AssertFalse('no mode', Bar.ModeButton.Visible);
  AssertFalse('no platform', Bar.PlatformButton.Visible);
  AssertFalse('nothing to run', Bar.ProgramRunButton.Enabled);
  WriteTestFile(Root + 'alone.lpr', 'program alone;'#10'begin'#10 +
    '  WriteLn(''one file'');'#10'end.'#10);
  AssertTrue(Form.OpenDocument(Root + 'alone.lpr'));
  Form.Poll;
  AssertTrue('a single program can be run', Bar.ProgramRunButton.Enabled);
  TTyControlAccess(Bar.ProgramRunButton).Click;
  RunUntil('one file');
end;

initialization
  RegisterTest(TMainFormRunBarTests);
end.
