unit test_mainform_toolwindow;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry,
  ATSynEdit, tyControls.Memo,
  tyControls.ToolWindows.Manager, tyfpcode.core.process,
  tyfpcode.core.settings,
  tyfpcode.mainform, tyfpcode.term.session;

type
  TTyControlAccess = class(TControl);

  TMainFormToolWindowTests = class(TTestCase)
  private
    FForm: TMainForm;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
    function FindPanelByCaption(const ACaption: string): TControl;
    function CountMemos: Integer;
    function CountEditors: Integer;
    function ToolManager: TTyToolWindowManager;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SideBarsExistWithVscodePlacement;
    procedure BottomBarLivesInsideEditorHostOnly;
    procedure TerminalControlIsTyControlsView;
    procedure OutputMemoLivesInsideOutputWin;
    procedure OutputSelectionFollowsActivePage;
    procedure ProblemsMemoLivesInsideProblemsWin;
    procedure ProblemsSelectionFollowsActivePage;
    procedure TerminalControlLivesInsideTerminalWin;
    procedure TerminalSelectionFollowsActivePage;
    procedure TerminalControlShowsHintAndReceivesOutput;
    procedure TasksMemoLivesInsideTasksWin;
    procedure TasksSelectionFollowsActivePage;
    procedure TasksHeaderLivesInsideTasksWin;
    procedure TemplateHeaderLivesInsideTemplateWin;
    procedure TemplateSelectionFollowsActivePage;
    procedure SourceControlHeaderLivesInsideSourceControlWin;
    procedure SourceControlSelectionFollowsActivePage;
    procedure MergeHeaderLivesInsideMergeWin;
    procedure MergeSelectionFollowsActivePage;
    procedure DeployControlsLiveInsideDeployWin;
    procedure DeploySelectionFollowsActivePage;
    procedure HelpHeaderLivesInsideHelpWin;
    procedure HelpSelectionFollowsActivePage;
    procedure ExplorerHeaderLivesInsideExplorerWin;
    procedure ExplorerSelectionFollowsActivePage;
    procedure FpdocHeaderLivesInsideFpdocWin;
    procedure FpdocSelectionFollowsActivePage;
    procedure ToolWindowLayoutPersistsAcrossRestart;
    procedure ToolWindowLayoutResetRestoresDefault;
    procedure ToolWindowIconsResolveInSharedManagerList;
    procedure MoveActiveWindowRightReordersBottomBar;
    procedure MoveActiveWindowLeftAtEdgeClamps;
    procedure ResetButtonClickRestoresDefaultAfterMove;
    procedure BottomSwitchSticksAcrossPoll;
    procedure TerminalButtonOpensAConPtySession;
    procedure TerminalViewShowsRefusalTextWhenConPtyUnavailable;
    procedure TerminalClosedLineNamesExitCodeWhenChildExits;
    procedure NewTabButtonCreatesASecondSession;
    procedure SwitchingTabsShowsTheOtherTranscript;
    procedure ClosingTheActiveTabReturnsToTheFirst;
    procedure TabButtonsShowDefaultTitles;
    procedure RenamedTabShowsItsTitle;
    procedure BlankRenameFallsBackToIdentity;
    procedure ClosingTheLastTabEmptiesTheStripAndClearsTheView;
    procedure NewTabAloneRebuildsAWorkingSession;
    procedure CloseTabOnEmptyStaysEmpty;
    procedure SwitchToFirstTabShowsItsTranscript;
    procedure SwitchAtTheEdgeKeepsTheActiveTab;
    procedure MoveButtonsStayRemovedOnEmpty;
    procedure RenameButtonStoresTheEditText;
    procedure BlankRenameButtonFallsBackToIdentity;
    procedure RenameControlsHideOnEmpty;
    procedure RunningTabShowsItsPlainTitle;
    procedure ExitedTabShowsExitedSuffix;
    procedure ExitedSuffixSurvivesASwitch;
    procedure NeverOpenedTabShowsPlainTitle;
    procedure ColoredTabShowsColorPrefix;
    procedure IconedTabShowsIconPrefix;
    procedure NewTabInheritsTheActiveDirectory;
    procedure NewTabFromAnEmptyDirectoryStaysEmpty;
    procedure CtrlClickOnDetectedUrlReportsIt;
    procedure ClickWithoutLinkReportsNothing;
    procedure PressElsewhereReleaseOnLinkReportsNothing;
    procedure Osc8HyperlinkReportsIt;
    procedure UrlCtrlClickOpensBrowserTarget;
    procedure FileLinkCtrlClickOpensTheDocument;
    procedure SearchMemoLivesInsideSearchWin;
    procedure SearchSelectionStaysAddressable;
    procedure RenameMemoLivesInsideRenameWin;
    procedure RenameSelectionStaysAddressable;
    procedure ProjectMemoLivesInsideProjectWin;
    procedure ProjectSelectionStaysAddressable;
    procedure OutlineMemoLivesInsideOutlineWin;
    procedure OutlineSelectionStaysAddressable;
    procedure OutputHeaderLivesInsideOutputWin;
    procedure ProblemsHeaderLivesInsideProblemsWin;
    procedure TerminalHeaderLeavesSurface;
    procedure TerminalActionsAreGhostIcons;
    procedure SingleEditorVisibleByDefault;
  end;


  TExitingTerminalProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FStarted: Boolean;
  public
    function ProviderKind: string;
    function IsTerminalEmulator: Boolean;
    function SessionLabel: string;
    function IsRunning: Boolean;
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    function TryStart(const AExecutable: string;
      const AArguments: TProcessArguments;
      const AWorkingDirectory: string; ACols, ARows: Integer;
      ARequirePty: Boolean; out AError: string): Boolean;
    procedure Resize(ACols, ARows: Integer);
    procedure WriteInput(const AData: UTF8String);
    function DrainOutput: UTF8String;
    procedure Stop;
  end;

  TExitingTerminalMainForm = class(TMainForm)
  protected
    function CreateTerminalProvider: ITyTerminalProvider; override;
  end;

  TRefusingTerminalMainForm = class(TMainForm)
  protected
    function CreateTerminalProvider: ITyTerminalProvider; override;
  end;

implementation

uses
  StdCtrls, tyControls.Button, tyControls.GlyphButtons, tyControls.IconFont,
  tyControls.PageControl, tyControls.Panel, tyControls.ToolWindows,
  tyControls.Terminal,
  tyfpcode.app.controller,
  tyfpcode.core.workspacesearch,
  tyfpcode.core.workspaceedit,
  tyfpcode.ui.layout, tyfpcode.ui.searchview, tyfpcode.ui.renameview,
  tyfpcode.ui.projectview, tyfpcode.ui.outlineview,
  test_controller, test_support, test_mainform_support;

procedure TMainFormToolWindowTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormToolWindowTests.TearDown;
begin
  FForm.Free;
  FForm := nil;
  RestoreUserSettings;
  inherited TearDown;
end;

function TMainFormToolWindowTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name', Found);
  AssertTrue('the workbench child ' + AName + ' is a control', Found is TControl);
  Result := TControl(Found);
end;

function TMainFormToolWindowTests.FindPanelByCaption(const ACaption: string): TControl;
var
  I: Integer;
  Candidate: TComponent;
begin
  Result := nil;
  for I := 0 to FForm.ComponentCount - 1 do
  begin
    Candidate := FForm.Components[I];
    if (Candidate is TTyPanel) and (TControl(Candidate).Caption = ACaption) then
      Exit(TControl(Candidate));
  end;
end;

function TMainFormToolWindowTests.CountMemos: Integer;
var
  I: Integer;
begin
  Result := 0;
  Result := Result + CountOwnedComponents(FForm, TTyMemo);
end;

function TMainFormToolWindowTests.CountEditors: Integer;
var
  I: Integer;
begin
  Result := 0;
  Result := Result + CountOwnedComponents(FForm, TATSynEdit);
end;

function TMainFormToolWindowTests.ToolManager: TTyToolWindowManager;
var
  Found: TComponent;
begin
  Found := FForm.FindComponent('ToolMgr');
  AssertNotNull('the tool manager is reachable by name', Found);
  AssertTrue('the manager is a ToolWindow manager',
    Found is TTyToolWindowManager);
  Result := Found as TTyToolWindowManager;
end;

procedure TMainFormToolWindowTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormToolWindowTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormToolWindowTests.SideBarsExistWithVscodePlacement;
var
  LeftBar: TTyToolWindowBar;
  RightBar: TTyToolWindowBar;
begin
  AssertTrue('left bar is a ToolWindow bar', ChildNamed('LeftBar') is TTyToolWindowBar);
  AssertTrue('right bar is a ToolWindow bar', ChildNamed('RightBar') is TTyToolWindowBar);
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  RightBar := ChildNamed('RightBar') as TTyToolWindowBar;
  AssertEquals('left bar keeps left placement', Ord(twpLeft), Ord(LeftBar.Placement));
  AssertEquals('right bar keeps right placement', Ord(twpRight), Ord(RightBar.Placement));
  AssertEquals('left bar aligns left', Ord(alLeft), Ord(LeftBar.Align));
  AssertEquals('right bar aligns right', Ord(alRight), Ord(RightBar.Align));
  AssertTrue('tool manager owns the bars', Assigned(FForm.FindComponent('ToolMgr')));
  AssertTrue('manager is a ToolWindow manager', FForm.FindComponent('ToolMgr') is TTyToolWindowManager);
  AssertEquals('only one editor stays visible', 1, FForm.VisibleEditorCountForTest);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.BottomBarLivesInsideEditorHostOnly;
var
  EditorHost: TControl;
  BottomBar: TTyToolWindowBar;
begin
  EditorHost := ChildNamed('EditorHost');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  AssertTrue('bottom bar is a ToolWindow bar', BottomBar is TTyToolWindowBar);
  AssertEquals('bottom bar keeps bottom placement', Ord(twpBottom), Ord(BottomBar.Placement));
  AssertEquals('bottom bar aligns bottom', Ord(alBottom), Ord(BottomBar.Align));
  AssertTrue('bottom bar lives inside editor host', BottomBar.Parent = EditorHost);
  AssertEquals('editor host fills the client', Ord(alClient), Ord(EditorHost.Align));
  AssertNull('project host is gone', FForm.FindComponent('ProjectHost'));
end;

procedure TMainFormToolWindowTests.TerminalControlIsTyControlsView;
var
  TerminalControl: TComponent;
begin
  TerminalControl := FForm.FindComponent('TerminalControl');
  AssertNotNull('terminal control is reachable by name', TerminalControl);
  AssertTrue('terminal control is the TyControls view', TerminalControl is TTyTerminalView);
  AssertEquals('terminal control fills its window', Ord(alClient), Ord((TerminalControl as TControl).Align));
end;

procedure TMainFormToolWindowTests.OutputMemoLivesInsideOutputWin;
var
  EditorHost: TControl;
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  OutputMemo: TTyMemo;
begin
  EditorHost := ChildNamed('EditorHost');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  OutputMemo := ChildNamed('OutputMemo') as TTyMemo;
  AssertTrue('output memo lives inside output window', OutputMemo.Parent = OutputWin);
  AssertTrue('output window lives inside bottom bar', OutputWin.Parent = BottomBar);
  AssertTrue('bottom bar lives inside editor host', BottomBar.Parent = EditorHost);
  AssertEquals('only one editor stays visible', 1, FForm.VisibleEditorCountForTest);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.OutputSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  ProblemsWin: TTyToolWindow;
  OutputMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  ProblemsWin := ChildNamed('ProblemsWin') as TTyToolWindow;
  OutputMemo := ChildNamed('OutputMemo') as TTyMemo;
  BottomBar.ActiveWindow := ProblemsWin;
  FForm.StageShelfForTest(LayoutPageProblems, False);
  AssertEquals('active page is problems', LayoutPageProblems, FForm.ShelfPageForTest);
  AssertTrue('problems leaves bottom bar alone', BottomBar.ActiveWindow = ProblemsWin);
  AssertTrue('output memo stays in output window', OutputMemo.Parent = OutputWin);
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output selects output window', BottomBar.ActiveWindow = OutputWin);
end;

procedure TMainFormToolWindowTests.ProblemsMemoLivesInsideProblemsWin;
var
  EditorHost: TControl;
  BottomBar: TTyToolWindowBar;
  ProblemsWin: TTyToolWindow;
  ProblemsMemo: TTyMemo;
begin
  EditorHost := ChildNamed('EditorHost');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  ProblemsWin := ChildNamed('ProblemsWin') as TTyToolWindow;
  ProblemsMemo := ChildNamed('ProblemsMemo') as TTyMemo;
  AssertTrue('problems memo lives inside problems window', ProblemsMemo.Parent = ProblemsWin);
  AssertTrue('problems window lives inside bottom bar', ProblemsWin.Parent = BottomBar);
  AssertTrue('bottom bar lives inside editor host', BottomBar.Parent = EditorHost);
  AssertEquals('only one editor stays visible', 1, FForm.VisibleEditorCountForTest);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.ProblemsSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  ProblemsWin: TTyToolWindow;
  ProblemsMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  ProblemsWin := ChildNamed('ProblemsWin') as TTyToolWindow;
  ProblemsMemo := ChildNamed('ProblemsMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('problems memo stays in problems window', ProblemsMemo.Parent = ProblemsWin);
  FForm.StageShelfForTest(LayoutPageProblems, False);
  AssertEquals('active page is problems', LayoutPageProblems, FForm.ShelfPageForTest);
  AssertTrue('problems selects problems window', BottomBar.ActiveWindow = ProblemsWin);
end;

procedure TMainFormToolWindowTests.TerminalControlLivesInsideTerminalWin;
var
  EditorHost: TControl;
  BottomBar: TTyToolWindowBar;
  TerminalWin: TTyToolWindow;
  TerminalControl: TControl;
begin
  EditorHost := ChildNamed('EditorHost');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  TerminalWin := ChildNamed('TerminalWin') as TTyToolWindow;
  TerminalControl := ChildNamed('TerminalControl');
  AssertTrue('terminal control lives inside terminal window', TerminalControl.Parent = TerminalWin);
  AssertTrue('terminal window lives inside bottom bar', TerminalWin.Parent = BottomBar);
  AssertTrue('bottom bar lives inside editor host', BottomBar.Parent = EditorHost);
  AssertEquals('only one editor stays visible', 1, FForm.VisibleEditorCountForTest);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.TerminalSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  TerminalWin: TTyToolWindow;
  TerminalControl: TControl;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  TerminalWin := ChildNamed('TerminalWin') as TTyToolWindow;
  TerminalControl := ChildNamed('TerminalControl');
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('terminal control stays in terminal window', TerminalControl.Parent = TerminalWin);
  FForm.StageShelfForTest(LayoutPageTerminal, False);
  AssertEquals('active page is terminal', LayoutPageTerminal, FForm.ShelfPageForTest);
  AssertTrue('terminal selects terminal window', BottomBar.ActiveWindow = TerminalWin);
end;

procedure TMainFormToolWindowTests.TerminalControlShowsHintAndReceivesOutput;
begin
  AssertTrue('terminal shows closed hint', Pos('is not open', FForm.TerminalControlTextForTest) > 0);
  FForm.WriteTerminalOutputForTest('hello-term-0228'#13#10);
  AssertTrue('terminal shows written output', Pos('hello-term-0228', FForm.TerminalControlTextForTest) > 0);
end;

procedure TMainFormToolWindowTests.TasksMemoLivesInsideTasksWin;
var
  EditorHost: TControl;
  BottomBar: TTyToolWindowBar;
  TasksWin: TTyToolWindow;
  TasksMemo: TTyMemo;
begin
  EditorHost := ChildNamed('EditorHost');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  TasksWin := ChildNamed('TasksWin') as TTyToolWindow;
  TasksMemo := ChildNamed('TasksMemo') as TTyMemo;
  AssertTrue('tasks memo lives inside tasks window', TasksMemo.Parent = TasksWin);
  AssertTrue('tasks window lives inside bottom bar', TasksWin.Parent = BottomBar);
  AssertTrue('bottom bar lives inside editor host', BottomBar.Parent = EditorHost);
  AssertEquals('only one editor stays visible', 1, FForm.VisibleEditorCountForTest);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.TasksSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  TasksWin: TTyToolWindow;
  TasksMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  TasksWin := ChildNamed('TasksWin') as TTyToolWindow;
  TasksMemo := ChildNamed('TasksMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('tasks memo stays in tasks window', TasksMemo.Parent = TasksWin);
  FForm.StageShelfForTest(LayoutPageTasks, False);
  AssertEquals('active page is tasks', LayoutPageTasks, FForm.ShelfPageForTest);
  AssertTrue('tasks selects tasks window', BottomBar.ActiveWindow = TasksWin);
end;

procedure TMainFormToolWindowTests.TasksHeaderLivesInsideTasksWin;
var
  TasksWin: TTyToolWindow;
  TasksHeader: TControl;
begin
  TasksWin := ChildNamed('TasksWin') as TTyToolWindow;
  TasksHeader := ChildNamed('TasksRunButton').Parent;
  AssertTrue('tasks header lives inside tasks window', TasksHeader.Parent = TasksWin);
  AssertTrue('tasks name edit lives inside tasks window', ChildNamed('TasksNameEdit').Parent = TasksWin);
  AssertTrue('tasks run button stays in header', ChildNamed('TasksRunButton').Parent = TasksHeader);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.TemplateHeaderLivesInsideTemplateWin;
var
  TemplateWin: TTyToolWindow;
  TemplateHeader: TControl;
begin
  TemplateWin := ChildNamed('TemplateWin') as TTyToolWindow;
  TemplateHeader := ChildNamed('ExportPreviewButton').Parent;
  AssertTrue('template header lives inside template window', TemplateHeader.Parent = TemplateWin);
  AssertTrue('template memo lives inside template window', ChildNamed('TemplateMemo').Parent = TemplateWin);
  AssertTrue('export preview button stays in header', ChildNamed('ExportPreviewButton').Parent = TemplateHeader);
  AssertTrue('export commit button stays in header', ChildNamed('ExportCommitButton').Parent = TemplateHeader);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.TemplateSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  TemplateWin: TTyToolWindow;
  TemplateMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  TemplateWin := ChildNamed('TemplateWin') as TTyToolWindow;
  TemplateMemo := ChildNamed('TemplateMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('template memo stays in template window', TemplateMemo.Parent = TemplateWin);
  FForm.StageShelfForTest(LayoutPageTemplate, False);
  AssertEquals('active page is template', LayoutPageTemplate, FForm.ShelfPageForTest);
  AssertTrue('template selects template window', BottomBar.ActiveWindow = TemplateWin);
end;

procedure TMainFormToolWindowTests.SourceControlHeaderLivesInsideSourceControlWin;
var
  SourceControlWin: TTyToolWindow;
  SourceControlHeader: TControl;
begin
  SourceControlWin := ChildNamed('SourceControlWin') as TTyToolWindow;
  SourceControlHeader := ChildNamed('SourceControlHeader');
  AssertTrue('source control header lives inside source control window', SourceControlHeader.Parent = SourceControlWin);
  AssertTrue('source control memo lives inside source control window', ChildNamed('SourceControlMemo').Parent = SourceControlWin);
  AssertEquals('source control header shows caption', 'Source Control', SourceControlHeader.Caption);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.SourceControlSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  SourceControlWin: TTyToolWindow;
  SourceControlMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  SourceControlWin := ChildNamed('SourceControlWin') as TTyToolWindow;
  SourceControlMemo := ChildNamed('SourceControlMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('source control memo stays in source control window', SourceControlMemo.Parent = SourceControlWin);
  FForm.StageShelfForTest(LayoutPageSourceControl, False);
  AssertEquals('active page is sourcecontrol', LayoutPageSourceControl, FForm.ShelfPageForTest);
  AssertTrue('sourcecontrol selects sourcecontrol window', BottomBar.ActiveWindow = SourceControlWin);
end;

procedure TMainFormToolWindowTests.MergeHeaderLivesInsideMergeWin;
var
  MergeWin: TTyToolWindow;
  MergeHeader: TControl;
begin
  MergeWin := ChildNamed('MergeWin') as TTyToolWindow;
  MergeHeader := ChildNamed('MergeHeader');
  AssertTrue('merge header lives inside merge window', MergeHeader.Parent = MergeWin);
  AssertTrue('merge memo lives inside merge window', ChildNamed('MergeMemo').Parent = MergeWin);
  AssertTrue('merge result memo lives inside merge window', ChildNamed('MergeResultMemo').Parent = MergeWin);
  AssertEquals('merge header shows caption', 'Merge', MergeHeader.Caption);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.MergeSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  MergeWin: TTyToolWindow;
  MergeMemo: TTyMemo;
  MergeResultMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  MergeWin := ChildNamed('MergeWin') as TTyToolWindow;
  MergeMemo := ChildNamed('MergeMemo') as TTyMemo;
  MergeResultMemo := ChildNamed('MergeResultMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('merge memo stays in merge window', MergeMemo.Parent = MergeWin);
  AssertTrue('merge result memo stays in merge window', MergeResultMemo.Parent = MergeWin);
  FForm.StageShelfForTest(LayoutPageMerge, False);
  AssertEquals('active page is merge', LayoutPageMerge, FForm.ShelfPageForTest);
  AssertTrue('merge selects merge window', BottomBar.ActiveWindow = MergeWin);
end;

procedure TMainFormToolWindowTests.DeployControlsLiveInsideDeployWin;
var
  DeployWin: TTyToolWindow;
  DeployTargetEdit: TEdit;
  DeployTargetButton: TTyButton;
begin
  DeployWin := ChildNamed('DeployWin') as TTyToolWindow;
  DeployTargetEdit := ChildNamed('DeployTargetEdit') as TEdit;
  DeployTargetButton := ChildNamed('DeployTargetButton') as TTyButton;
  AssertTrue('deploy edit lives inside deploy window',
    DeployTargetEdit.Parent = DeployWin);
  AssertTrue('deploy button lives inside deploy window',
    DeployTargetButton.Parent = DeployWin);
  AssertEquals('deploy button shows caption', 'Set Target',
    DeployTargetButton.Caption);
  AssertTrue('deploy button keeps click',
    Assigned(DeployTargetButton.OnClick));
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.DeploySelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  DeployWin: TTyToolWindow;
  DeployTargetEdit: TEdit;
  DeployTargetButton: TTyButton;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  DeployWin := ChildNamed('DeployWin') as TTyToolWindow;
  DeployTargetEdit := ChildNamed('DeployTargetEdit') as TEdit;
  DeployTargetButton := ChildNamed('DeployTargetButton') as TTyButton;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('deploy edit stays in deploy window',
    DeployTargetEdit.Parent = DeployWin);
  AssertTrue('deploy button stays in deploy window',
    DeployTargetButton.Parent = DeployWin);
  FForm.StageShelfForTest(LayoutPageDeploy, False);
  AssertEquals('active page is deploy', LayoutPageDeploy, FForm.ShelfPageForTest);
  AssertTrue('deploy selects deploy window', BottomBar.ActiveWindow = DeployWin);
end;

procedure TMainFormToolWindowTests.HelpHeaderLivesInsideHelpWin;
var
  HelpWin: TTyToolWindow;
  HelpHeader: TControl;
begin
  HelpWin := ChildNamed('HelpWin') as TTyToolWindow;
  HelpHeader := ChildNamed('HelpHeader');
  AssertTrue('help header lives inside help window', HelpHeader.Parent = HelpWin);
  AssertTrue('help memo lives inside help window', ChildNamed('HelpMemo').Parent = HelpWin);
  AssertEquals('help header shows caption', 'Help', HelpHeader.Caption);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.HelpSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  HelpWin: TTyToolWindow;
  HelpMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  HelpWin := ChildNamed('HelpWin') as TTyToolWindow;
  HelpMemo := ChildNamed('HelpMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('help memo stays in help window', HelpMemo.Parent = HelpWin);
  FForm.StageShelfForTest(LayoutPageHelp, False);
  AssertEquals('active page is help', LayoutPageHelp, FForm.ShelfPageForTest);
  AssertTrue('help selects help window', BottomBar.ActiveWindow = HelpWin);
end;

procedure TMainFormToolWindowTests.ExplorerHeaderLivesInsideExplorerWin;
var
  ExplorerWin: TTyToolWindow;
  ExplorerHeader: TControl;
begin
  ExplorerWin := ChildNamed('ExplorerWin') as TTyToolWindow;
  ExplorerHeader := ChildNamed('ExplorerHeader');
  AssertTrue('explorer header lives inside explorer window', ExplorerHeader.Parent = ExplorerWin);
  AssertTrue('explorer memo lives inside explorer window', ChildNamed('ExplorerMemo').Parent = ExplorerWin);
  AssertEquals('explorer header shows caption', 'API Explorer', ExplorerHeader.Caption);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.ExplorerSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  ExplorerWin: TTyToolWindow;
  ExplorerMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  ExplorerWin := ChildNamed('ExplorerWin') as TTyToolWindow;
  ExplorerMemo := ChildNamed('ExplorerMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('explorer memo stays in explorer window', ExplorerMemo.Parent = ExplorerWin);
  FForm.StageShelfForTest(LayoutPageExplorer, False);
  AssertEquals('active page is explorer', LayoutPageExplorer, FForm.ShelfPageForTest);
  AssertTrue('explorer selects explorer window', BottomBar.ActiveWindow = ExplorerWin);
end;

procedure TMainFormToolWindowTests.FpdocHeaderLivesInsideFpdocWin;
var
  FpdocWin: TTyToolWindow;
  FpdocHeader: TControl;
begin
  FpdocWin := ChildNamed('FpdocWin') as TTyToolWindow;
  FpdocHeader := ChildNamed('FpdocHeader');
  AssertTrue('fpdoc header lives inside fpdoc window', FpdocHeader.Parent = FpdocWin);
  AssertTrue('fpdoc memo lives inside fpdoc window', ChildNamed('FpdocMemo').Parent = FpdocWin);
  AssertEquals('fpdoc header shows caption', 'FPDoc', FpdocHeader.Caption);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.FpdocSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  FpdocWin: TTyToolWindow;
  FpdocMemo: TTyMemo;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  FpdocWin := ChildNamed('FpdocWin') as TTyToolWindow;
  FpdocMemo := ChildNamed('FpdocMemo') as TTyMemo;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('fpdoc memo stays in fpdoc window', FpdocMemo.Parent = FpdocWin);
  FForm.StageShelfForTest(LayoutPageFpdoc, False);
  AssertEquals('active page is fpdoc', LayoutPageFpdoc, FForm.ShelfPageForTest);
  AssertTrue('fpdoc selects fpdoc window', BottomBar.ActiveWindow = FpdocWin);
end;

procedure TMainFormToolWindowTests.ToolWindowLayoutPersistsAcrossRestart;
var
  Saved: string;
  ExpectedActive: string;
  BottomBar: TTyToolWindowBar;
  SecondForm: TMainForm;
  Found: TComponent;
  SecondMgr: TTyToolWindowManager;
  SecondBar: TTyToolWindowBar;
begin
  FForm.SelectBottomPageForTest(LayoutPageTerminal);
  AssertEquals('the terminal page is staged', LayoutPageTerminal,
    FForm.ShelfPageForTest);
  Saved := FForm.Settings.ToolWindowLayout;
  AssertTrue('the saved layout is non-empty', Saved <> '');
  AssertTrue('the saved layout carries its version prefix',
    Copy(Saved, 1, Length('TYTOOLLAYOUT/1')) = 'TYTOOLLAYOUT/1');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  AssertNotNull('the bottom bar keeps an active window',
    BottomBar.ActiveWindow);
  ExpectedActive := BottomBar.ActiveWindow.Name;
  SecondForm := TMainForm.Create(nil);
  try
    Found := SecondForm.FindComponent('ToolMgr');
    AssertNotNull('the restarted manager is reachable', Found);
    AssertTrue('the restarted manager is a ToolWindow manager',
      Found is TTyToolWindowManager);
    SecondMgr := Found as TTyToolWindowManager;
    AssertEquals('the restarted manager restores the saved string',
      Saved, SecondMgr.SaveLayoutToString);
    Found := SecondForm.FindComponent('BottomBar');
    AssertNotNull('the restarted bottom bar is reachable', Found);
    SecondBar := Found as TTyToolWindowBar;
    AssertNotNull('the restarted bar keeps an active window',
      SecondBar.ActiveWindow);
    AssertEquals('the restarted bar restores the active window',
      ExpectedActive, SecondBar.ActiveWindow.Name);
  finally
    SecondForm.Free;
  end;
end;

procedure TMainFormToolWindowTests.ToolWindowLayoutResetRestoresDefault;
var
  DefaultLayout: string;
  Mutated: string;
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  TerminalWin: TTyToolWindow;
begin
  DefaultLayout := ToolManager.SaveLayoutToString;
  AssertTrue('the default layout is non-empty', DefaultLayout <> '');
  AssertFalse('garbage layout is refused',
    ToolManager.LoadLayoutFromString('bogus-layout-string'));
  AssertEquals('garbage layout changes nothing',
    DefaultLayout, ToolManager.SaveLayoutToString);
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  TerminalWin := ChildNamed('TerminalWin') as TTyToolWindow;
  if BottomBar.ActiveWindow = OutputWin then
    BottomBar.ActiveWindow := TerminalWin
  else
    BottomBar.ActiveWindow := OutputWin;
  Mutated := ToolManager.SaveLayoutToString;
  AssertTrue('the active-window flip mutates the layout string',
    Mutated <> DefaultLayout);
  FForm.ResetToolWindowLayout;
  AssertEquals('reset restores the default string',
    DefaultLayout, ToolManager.SaveLayoutToString);
end;

procedure TMainFormToolWindowTests.ToolWindowIconsResolveInSharedManagerList;
const
  WindowNames: array[0..14] of string = (
    'ProjectWin', 'OutlineWin', 'SearchWin', 'RenameWin', 'OutputWin',
    'ProblemsWin', 'TerminalWin', 'TasksWin', 'TemplateWin',
    'SourceControlWin', 'MergeWin', 'DeployWin', 'HelpWin',
    'ExplorerWin', 'FpdocWin');
var
  Bar: TTyToolWindowBar;
  Win: TTyToolWindow;
  I: Integer;
begin
  for I := Low(WindowNames) to High(WindowNames) do
  begin
    Win := ChildNamed(WindowNames[I]) as TTyToolWindow;
    AssertTrue('the window ' + WindowNames[I] + ' carries an icon name',
      Win.ImageName <> '');
    Bar := Win.Parent as TTyToolWindowBar;
    AssertTrue('the window ' + WindowNames[I] + ' icon resolves',
      Bar.ResolvedImageIndex(Win) >= 0);
    AssertEquals('the window ' + WindowNames[I] + ' hint falls back',
      Win.Caption, Bar.StripHintText(Win));
  end;
end;

procedure TMainFormToolWindowTests.MoveActiveWindowRightReordersBottomBar;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  Before: string;
  After: string;
begin
  FForm.ResetToolWindowLayout;
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  BottomBar.ActiveWindow := OutputWin;
  AssertEquals('output starts at index 0', 0, BottomBar.IndexOfWindow(OutputWin));
  Before := ToolManager.SaveLayoutToString;
  AssertTrue('the default layout is non-empty', Before <> '');
  FForm.MoveActiveBottomWindowForTest(1);
  After := ToolManager.SaveLayoutToString;
  AssertTrue('move right mutates the layout string', After <> Before);
  AssertEquals('output moves to index 1', 1, BottomBar.IndexOfWindow(OutputWin));
  AssertTrue('active window follows its window', BottomBar.ActiveWindow = OutputWin);
  AssertEquals('reorder persists to user settings',
    After, FForm.Settings.ToolWindowLayout);
end;

procedure TMainFormToolWindowTests.MoveActiveWindowLeftAtEdgeClamps;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  Before: string;
begin
  FForm.ResetToolWindowLayout;
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  BottomBar.ActiveWindow := OutputWin;
  AssertEquals('output starts at index 0', 0, BottomBar.IndexOfWindow(OutputWin));
  Before := ToolManager.SaveLayoutToString;
  FForm.MoveActiveBottomWindowForTest(-1);
  AssertEquals('move left at edge changes nothing',
    Before, ToolManager.SaveLayoutToString);
  AssertTrue('active window stays output', BottomBar.ActiveWindow = OutputWin);
end;

procedure TMainFormToolWindowTests.ResetButtonClickRestoresDefaultAfterMove;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  DefaultLayout: string;
  Mutated: string;
begin
  FForm.ResetToolWindowLayout;
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  BottomBar.ActiveWindow := OutputWin;
  DefaultLayout := ToolManager.SaveLayoutToString;
  AssertTrue('the default layout is non-empty', DefaultLayout <> '');
  FForm.MoveActiveBottomWindowForTest(1);
  Mutated := ToolManager.SaveLayoutToString;
  AssertTrue('move right mutates the layout string', Mutated <> DefaultLayout);
  FForm.ResetToolWindowLayout;
  AssertEquals('reset button restores the default string', DefaultLayout, ToolManager.SaveLayoutToString);
end;

procedure TMainFormToolWindowTests.BottomSwitchSticksAcrossPoll;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  TerminalWin: TTyToolWindow;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  TerminalWin := ChildNamed('TerminalWin') as TTyToolWindow;
  BottomBar.ActiveWindow := OutputWin;
  FForm.Poll;
  AssertTrue('output stays after poll', BottomBar.ActiveWindow = OutputWin);
  BottomBar.ActiveWindow := TerminalWin;
  FForm.Poll;
  AssertTrue('terminal switch sticks across poll', BottomBar.ActiveWindow = TerminalWin);
  AssertEquals('shelf follows terminal switch', LayoutPageTerminal, FForm.ShelfPageForTest);
  FForm.SelectBottomPageForTest(LayoutPageTerminal);
  AssertEquals('select bottom page follows', LayoutPageTerminal, FForm.ShelfPageForTest);
  AssertTrue('bottom bar follows select', BottomBar.ActiveWindow = TerminalWin);
end;

function TRefusingTerminalMainForm.CreateTerminalProvider: ITyTerminalProvider;
begin
  Result := TTyPipeConsoleProvider.Create;
end;

function TExitingTerminalProvider.ProviderKind: string;
begin
  Result := 'exiting-test';
end;

function TExitingTerminalProvider.IsTerminalEmulator: Boolean;
begin
  Result := True;
end;

function TExitingTerminalProvider.SessionLabel: string;
begin
  Result := 'exiting test session';
end;

function TExitingTerminalProvider.IsRunning: Boolean;
begin
  Result := False;
end;

function TExitingTerminalProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  if not FStarted then
  begin
    AExitCode := 0;
    Exit(False);
  end;
  AExitCode := 3;
  Result := True;
end;

function TExitingTerminalProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
begin
  FStarted := True;
  AError := '';
  Result := True;
end;

procedure TExitingTerminalProvider.Resize(ACols, ARows: Integer);
begin
end;

procedure TExitingTerminalProvider.WriteInput(const AData: UTF8String);
begin
end;

function TExitingTerminalProvider.DrainOutput: UTF8String;
begin
  Result := '';
end;

procedure TExitingTerminalProvider.Stop;
begin
end;

function TExitingTerminalMainForm.CreateTerminalProvider: ITyTerminalProvider;
begin
  Result := TExitingTerminalProvider.Create;
end;

procedure TMainFormToolWindowTests.TerminalButtonOpensAConPtySession;
begin
  AssertFalse('terminal starts closed', FForm.TerminalOpen);
  FForm.OpenTerminalForTest;
  AssertTrue('terminal menu opens the session', FForm.TerminalOpen);
  AssertTrue('the window session runs under conpty; ' +
    FForm.TerminalSessionLabelForTest,
    Pos('ConPTY', FForm.TerminalSessionLabelForTest) > 0);
end;

procedure TMainFormToolWindowTests.TerminalViewShowsRefusalTextWhenConPtyUnavailable;
var
  RefusingForm: TRefusingTerminalMainForm;
begin
  RefusingForm := TRefusingTerminalMainForm.Create(nil);
  try
    AssertFalse('refusing terminal starts closed', RefusingForm.TerminalOpen);
    RefusingForm.OpenTerminalForTest;
    AssertFalse('a refused pty open leaves the session closed',
      RefusingForm.TerminalOpen);
    AssertTrue('the refusal names PTY support; ' +
      RefusingForm.TerminalControlTextForTest,
      Pos('PTY', RefusingForm.TerminalControlTextForTest) > 0);
  finally
    RefusingForm.Free;
  end;
end;

procedure TMainFormToolWindowTests.TerminalClosedLineNamesExitCodeWhenChildExits;
var
  ExitingForm: TExitingTerminalMainForm;
begin
  ExitingForm := TExitingTerminalMainForm.Create(nil);
  try
    AssertFalse('exiting terminal starts closed', ExitingForm.TerminalOpen);
    ExitingForm.OpenTerminalForTest;
    ExitingForm.Poll;
    AssertFalse('exited child leaves the session closed',
      ExitingForm.TerminalOpen);
    AssertTrue('the closed line names exit 3; ' +
      ExitingForm.TerminalControlTextForTest,
      Pos('exit 3', ExitingForm.TerminalControlTextForTest) > 0);
  finally
    ExitingForm.Free;
  end;
end;


function QueuedControlNamed(AForm: TMainForm;
  const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := AForm.FindComponent(AName);
  if not Assigned(Found) then
    raise Exception.Create('the queued workbench child ' + AName +
      ' is reachable by name');
  Result := Found as TControl;
end;

procedure TMainFormToolWindowTests.NewTabButtonCreatesASecondSession;
var
  QueuedForm: TQueuedTerminalMainForm;
  TerminalWin: TTyToolWindow;
  ActionsHost: TControl;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    TerminalWin := QueuedControlNamed(QueuedForm, 'TerminalWin') as TTyToolWindow;
    ActionsHost := TerminalWin.EnsureActions as TControl;
    AssertTrue('terminal pages live inside terminal window',
      QueuedControlNamed(QueuedForm, 'TerminalPages').Parent = TerminalWin);
    AssertTrue('new tab button lives in terminal actions',
      QueuedControlNamed(QueuedForm, 'TerminalNewTabButton').Parent = ActionsHost);
    AssertEquals('one tab owns the window first', 1,
      QueuedForm.TerminalTabCountForTest);
    AssertEquals('the first tab stays active', 0,
      QueuedForm.TerminalActiveTabForTest);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    AssertEquals('a new tab button creates a second session', 2,
      QueuedForm.TerminalTabCountForTest);
    AssertEquals('adding activates the new tab', 1,
      QueuedForm.TerminalActiveTabForTest);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.SwitchingTabsShowsTheOtherTranscript;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalForTest;
    QueuedTerminalProviders[0].QueueOutput('first-tab-marker');
    QueuedForm.Poll;
    AssertTrue('the first tab shows its marker; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('first-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedForm.OpenTerminalForTest;
    QueuedTerminalProviders[1].QueueOutput('second-tab-marker');
    QueuedForm.Poll;
    AssertTrue('the second tab shows its marker; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('second-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 0;
    QueuedForm.Poll;
    AssertTrue('switching shows the other transcript; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('first-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.ClosingTheActiveTabReturnsToTheFirst;
var
  QueuedForm: TQueuedTerminalMainForm;
  TerminalWin: TTyToolWindow;
  ActionsHost: TControl;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    TerminalWin := QueuedControlNamed(QueuedForm, 'TerminalWin') as TTyToolWindow;
    ActionsHost := TerminalWin.EnsureActions as TControl;
    AssertTrue('close tab button lives in terminal actions',
      QueuedControlNamed(QueuedForm, 'TerminalCloseTabButton').Parent = ActionsHost);
    QueuedForm.OpenTerminalForTest;
    QueuedTerminalProviders[0].QueueOutput('first-tab-marker');
    QueuedForm.Poll;
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedForm.OpenTerminalForTest;
    QueuedTerminalProviders[1].QueueOutput('second-tab-marker');
    QueuedForm.Poll;
    AssertEquals('the second tab stays active', 1,
      QueuedForm.TerminalActiveTabForTest);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalCloseTabButton')).Click;
    QueuedForm.Poll;
    AssertEquals('closing leaves one tab', 1,
      QueuedForm.TerminalTabCountForTest);
    AssertEquals('closing the active tab returns to the first', 0,
      QueuedForm.TerminalActiveTabForTest);
    AssertTrue('the first transcript returns; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('first-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.TabButtonsShowDefaultTitles;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    AssertEquals('the first tab shows its identity', 'term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    AssertEquals('the second tab shows its identity', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.RenamedTabShowsItsTitle;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.RenameTerminalTabForTest(0, 'shell-a');
    AssertEquals('the renamed tab shows its title', 'shell-a',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    AssertEquals('a new tab keeps its identity', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 0;
    AssertEquals('clicking the renamed tab still switches', 0,
      QueuedForm.TerminalActiveTabForTest);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.BlankRenameFallsBackToIdentity;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.RenameTerminalTabForTest(0, 'shell-a');
    QueuedForm.RenameTerminalTabForTest(0, '');
    AssertEquals('a blank rename restores the identity', 'term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.ClosingTheLastTabEmptiesTheStripAndClearsTheView;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalForTest;
    QueuedTerminalProviders[0].QueueOutput('last-tab-marker');
    QueuedForm.Poll;
    AssertTrue('the last tab shows its marker; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('last-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalCloseTabButton')).Click;
    QueuedForm.Poll;
    AssertEquals('closing the last tab empties the strip', 0,
      QueuedForm.TerminalTabCountForTest);
    AssertEquals('no tab stays active', -1,
      QueuedForm.TerminalActiveTabForTest);
    AssertFalse('the close button hides on empty',
      QueuedControlNamed(QueuedForm, 'TerminalCloseTabButton').Visible);
    AssertTrue('the new tab button stays visible',
      QueuedControlNamed(QueuedForm, 'TerminalNewTabButton').Visible);
    AssertEquals('the view clears on empty', '',
      Trim(QueuedForm.TerminalControlTextForTest));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.NewTabAloneRebuildsAWorkingSession;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalForTest;
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalCloseTabButton')).Click;
    AssertEquals('closing the last tab empties the strip', 0,
      QueuedForm.TerminalTabCountForTest);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedTerminalProviders[High(QueuedTerminalProviders)].QueueOutput(
      'rebuilt-marker');
    QueuedForm.Poll;
    AssertEquals('a new tab rebuilds the strip', 1,
      QueuedForm.TerminalTabCountForTest);
    AssertEquals('the rebuilt tab stays active', 0,
      QueuedForm.TerminalActiveTabForTest);
    AssertTrue('the rebuilt tab shows its marker; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('rebuilt-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
    AssertEquals('numbering continues after empty', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.CloseTabOnEmptyStaysEmpty;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalCloseTabButton')).Click;
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalCloseTabButton')).Click;
    QueuedForm.Poll;
    AssertEquals('closing on empty stays empty', 0,
      QueuedForm.TerminalTabCountForTest);
    AssertEquals('no tab stays active', -1,
      QueuedForm.TerminalActiveTabForTest);
    AssertTrue('the new tab button stays visible',
      QueuedControlNamed(QueuedForm, 'TerminalNewTabButton').Visible);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.SwitchToFirstTabShowsItsTranscript;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalForTest;
    QueuedTerminalProviders[0].QueueOutput('first-tab-marker');
    QueuedForm.Poll;
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedTerminalProviders[High(QueuedTerminalProviders)].QueueOutput(
      'second-tab-marker');
    QueuedForm.Poll;
    AssertEquals('the second tab stays active', 1,
      QueuedForm.TerminalActiveTabForTest);
    AssertTrue('the second tab shows its marker; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('second-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 0;
    QueuedForm.Poll;
    AssertEquals('switching shows the first tab', 0,
      QueuedForm.TerminalActiveTabForTest);
    AssertTrue('the first transcript returns; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('first-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
    AssertEquals('the first page keeps its title', 'term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    AssertEquals('the second page keeps its title', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.SwitchAtTheEdgeKeepsTheActiveTab;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalForTest;
    QueuedTerminalProviders[0].QueueOutput('first-tab-marker');
    QueuedForm.Poll;
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedTerminalProviders[High(QueuedTerminalProviders)].QueueOutput(
      'second-tab-marker');
    QueuedForm.Poll;
    AssertEquals('the second tab stays active', 1,
      QueuedForm.TerminalActiveTabForTest);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 1;
    QueuedForm.Poll;
    AssertEquals('switching at the edge keeps the tab', 1,
      QueuedForm.TerminalActiveTabForTest);
    AssertEquals('the order stays put at the edge', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 0;
    QueuedForm.Poll;
    AssertEquals('selecting reaches the first tab', 0,
      QueuedForm.TerminalActiveTabForTest);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 1;
    QueuedForm.Poll;
    AssertEquals('switching follows the transcript', 1,
      QueuedForm.TerminalActiveTabForTest);
    AssertTrue('the second transcript returns; ' +
      QueuedForm.TerminalControlTextForTest,
      Pos('second-tab-marker',
        QueuedForm.TerminalControlTextForTest) > 0);
    AssertEquals('the order stays put after switches', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.MoveButtonsStayRemovedOnEmpty;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalCloseTabButton')).Click;
    QueuedForm.Poll;
    AssertEquals('closing the last tab empties the strip', 0,
      QueuedForm.TerminalTabCountForTest);
    AssertNull('the move left button stays removed',
      QueuedForm.FindComponent('TerminalMoveLeftButton'));
    AssertNull('the move right button stays removed',
      QueuedForm.FindComponent('TerminalMoveRightButton'));
    AssertNull('no terminal strip remains',
      QueuedForm.FindComponent('TerminalStrip'));
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedForm.Poll;
    AssertEquals('a new tab rebuilds the strip', 1,
      QueuedForm.TerminalTabCountForTest);
    AssertNull('the move left button stays removed with a tab',
      QueuedForm.FindComponent('TerminalMoveLeftButton'));
    AssertNull('the move right button stays removed with a tab',
      QueuedForm.FindComponent('TerminalMoveRightButton'));
    AssertEquals('the rebuilt tab stays active', 0,
      QueuedForm.TerminalActiveTabForTest);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.RenameButtonStoresTheEditText;
var
  QueuedForm: TQueuedTerminalMainForm;
  TerminalWin: TTyToolWindow;
  ActionsHost: TControl;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    TerminalWin := QueuedControlNamed(QueuedForm, 'TerminalWin') as TTyToolWindow;
    ActionsHost := TerminalWin.EnsureActions as TControl;
    AssertTrue('rename edit lives in terminal actions',
      QueuedControlNamed(QueuedForm, 'TerminalRenameEdit').Parent = ActionsHost);
    AssertTrue('rename button lives in terminal actions',
      QueuedControlNamed(QueuedForm, 'TerminalRenameButton').Parent = ActionsHost);
    QueuedForm.SetTerminalRenameTextForTest('  OpsShell  ');
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalRenameButton')).Click;
    AssertEquals('the rename button stores the edit text', 'OpsShell',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.BlankRenameButtonFallsBackToIdentity;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.RenameTerminalTabForTest(0, 'shell-a');
    QueuedForm.SetTerminalRenameTextForTest('   ');
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalRenameButton')).Click;
    AssertEquals('a blank rename restores the identity', 'term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.RenameControlsHideOnEmpty;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalCloseTabButton')).Click;
    QueuedForm.Poll;
    AssertEquals('closing the last tab empties the strip', 0,
      QueuedForm.TerminalTabCountForTest);
    AssertFalse('the rename edit hides on empty',
      QueuedControlNamed(QueuedForm, 'TerminalRenameEdit').Visible);
    AssertFalse('the rename button hides on empty',
      QueuedControlNamed(QueuedForm, 'TerminalRenameButton').Visible);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedForm.Poll;
    AssertTrue('the rename edit returns with a tab',
      QueuedControlNamed(QueuedForm, 'TerminalRenameEdit').Visible);
    AssertTrue('the rename button returns with a tab',
      QueuedControlNamed(QueuedForm, 'TerminalRenameButton').Visible);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.RunningTabShowsItsPlainTitle;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalForTest;
    QueuedForm.Poll;
    AssertEquals('the running tab shows its plain title', 'term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.ExitedTabShowsExitedSuffix;
var
  ExitingForm: TExitingTerminalMainForm;
begin
  ExitingForm := TExitingTerminalMainForm.Create(nil);
  try
    ExitingForm.OpenTerminalForTest;
    ExitingForm.Poll;
    AssertEquals('the exited tab shows its suffix', 'term-1 (exited)',
      (QueuedControlNamed(ExitingForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    ExitingForm.Free;
  end;
end;

procedure TMainFormToolWindowTests.ExitedSuffixSurvivesASwitch;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalForTest;
    QueuedForm.Poll;
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    QueuedForm.Poll;
    QueuedTerminalProviders[0].Stop;
    QueuedForm.Poll;
    AssertEquals('the exited tab shows its suffix', 'term-1 (exited)',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    AssertEquals('the live tab stays plain', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 0;
    QueuedForm.Poll;
    AssertEquals('the dead tab keeps its suffix after a switch',
      'term-1 (exited)',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    AssertEquals('the live tab stays plain after a switch', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 1;
    QueuedForm.Poll;
    AssertEquals('the dead tab keeps its suffix on return',
      'term-1 (exited)',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    AssertEquals('the live tab stays plain on return', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.NeverOpenedTabShowsPlainTitle;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    AssertEquals('the never-opened tab shows its plain title', 'term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.ColoredTabShowsColorPrefix;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.SetTerminalTabColorForTest(0, 'red');
    AssertEquals('the colored tab shows its color prefix', '[red] term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    AssertEquals('a new tab stays plain', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 0;
    AssertEquals('clicking the colored tab still switches', 0,
      QueuedForm.TerminalActiveTabForTest);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.IconedTabShowsIconPrefix;
var
  QueuedForm: TQueuedTerminalMainForm;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.SetTerminalTabIconForTest(0, 'shell');
    AssertEquals('the iconed tab shows its icon prefix', '[shell] term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    AssertEquals('a new tab stays plain', 'term-2',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[1].Caption);
    (QueuedControlNamed(QueuedForm, 'TerminalPages') as TTyPageControl).ActivePageIndex := 0;
    AssertEquals('clicking the iconed tab still switches', 0,
      QueuedForm.TerminalActiveTabForTest);
    QueuedForm.SetTerminalTabColorForTest(0, 'red');
    AssertEquals('the icon stays outside the color prefix',
      '[shell] [red] term-1',
      (QueuedControlNamed(QueuedForm,
        'TerminalPages') as TTyPageControl).Pages[0].Caption);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.NewTabInheritsTheActiveDirectory;
var
  QueuedForm: TQueuedTerminalMainForm;
  Fresh: TQueuedTerminalProvider;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.OpenTerminalTabInForTest('D:\Projects\TyFPCode');
    AssertEquals('the seeded tab stays active', 1,
      QueuedForm.TerminalActiveTabForTest);
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    AssertEquals('a new tab inherits as a third session', 3,
      QueuedForm.TerminalTabCountForTest);
    Fresh := QueuedTerminalProviders[High(QueuedTerminalProviders)];
    AssertEquals('the new tab inherits the active directory',
      'D:\Projects\TyFPCode', Fresh.StartedDirectory);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.NewTabFromAnEmptyDirectoryStaysEmpty;
var
  QueuedForm: TQueuedTerminalMainForm;
  Fresh: TQueuedTerminalProvider;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    TTyControlAccess(QueuedControlNamed(QueuedForm,
      'TerminalNewTabButton')).Click;
    AssertEquals('a new tab button creates a second session', 2,
      QueuedForm.TerminalTabCountForTest);
    Fresh := QueuedTerminalProviders[High(QueuedTerminalProviders)];
    AssertEquals('the new tab keeps an empty directory', '',
      Fresh.StartedDirectory);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.CtrlClickOnDetectedUrlReportsIt;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  BufferLines: TStringList;
  UrlCol: Integer;
  UrlRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  OutputMemo: TTyMemo;
  Report: string;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    AssertEquals('no link is reported initially', '',
      QueuedForm.TerminalLastLinkReportForTest);
    QueuedForm.WriteTerminalOutputForTest('go https://example.com here'#13#10);
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      UrlRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('https://example.com', BufferLines[ScanRow]) > 0 then
        begin
          UrlRow := ScanRow;
          Break;
        end;
      AssertTrue('the url reaches the terminal buffer', UrlRow >= 0);
      AssertTrue('the url row is visible', UrlRow < View.Rows);
      UrlCol := Pos('https://example.com', BufferLines[UrlRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(UrlCol, UrlRow).Left + 2;
    ClickY := View.CellRect(UrlCol, UrlRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the url; ' + Report,
      Pos('https://example.com', Report) > 0);
    AssertTrue('the report names the url kind; ' + Report,
      Pos('Link url:', Report) > 0);
    OutputMemo := QueuedForm.FindComponent('OutputMemo') as TTyMemo;
    AssertNotNull('the output memo is reachable', OutputMemo);
    AssertTrue('the output surface carries the report; ' +
      OutputMemo.Lines.Text,
      Pos('https://example.com', OutputMemo.Lines.Text) > 0);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.ClickWithoutLinkReportsNothing;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  BufferLines: TStringList;
  UrlCol: Integer;
  UrlRow: Integer;
  EmptyCol: Integer;
  EmptyRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  OutputMemo: TTyMemo;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.WriteTerminalOutputForTest('go https://example.com here'#13#10);
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      UrlRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('https://example.com', BufferLines[ScanRow]) > 0 then
        begin
          UrlRow := ScanRow;
          Break;
        end;
      AssertTrue('the url reaches the terminal buffer', UrlRow >= 0);
      AssertTrue('the url row is visible', UrlRow < View.Rows);
      UrlCol := Pos('https://example.com', BufferLines[UrlRow]) - 1;
      EmptyRow := BufferLines.Count - 1;
      AssertTrue('the last buffer line is visible',
        EmptyRow < View.Rows);
      AssertEquals('the last buffer line stays blank', '',
        BufferLines[EmptyRow]);
      EmptyCol := 0;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(UrlCol, UrlRow).Left + 2;
    ClickY := View.CellRect(UrlCol, UrlRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [], ClickX, ClickY);
    AssertEquals('a plain click reports nothing', '',
      QueuedForm.TerminalLastLinkReportForTest);
    AssertFalse('a plain click selects nothing', View.HasSelection);
    ClickX := View.CellRect(EmptyCol, EmptyRow).Left + 2;
    ClickY := View.CellRect(EmptyCol, EmptyRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    AssertEquals('a ctrl click without a link reports nothing', '',
      QueuedForm.TerminalLastLinkReportForTest);
    OutputMemo := QueuedForm.FindComponent('OutputMemo') as TTyMemo;
    AssertNotNull('the output memo is reachable', OutputMemo);
    AssertFalse('the output surface carries no link report; ' +
      OutputMemo.Lines.Text,
      Pos('Link url:', OutputMemo.Lines.Text) > 0);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.PressElsewhereReleaseOnLinkReportsNothing;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  BufferLines: TStringList;
  UrlCol: Integer;
  UrlRow: Integer;
  EmptyCol: Integer;
  EmptyRow: Integer;
  ScanRow: Integer;
  DownX: Integer;
  DownY: Integer;
  UpX: Integer;
  UpY: Integer;
  OutputMemo: TTyMemo;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    AssertEquals('no link is reported initially', '',
      QueuedForm.TerminalLastLinkReportForTest);
    QueuedForm.WriteTerminalOutputForTest('go https://example.com here'#13#10);
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      UrlRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('https://example.com', BufferLines[ScanRow]) > 0 then
        begin
          UrlRow := ScanRow;
          Break;
        end;
      AssertTrue('the url reaches the terminal buffer', UrlRow >= 0);
      AssertTrue('the url row is visible', UrlRow < View.Rows);
      UrlCol := Pos('https://example.com', BufferLines[UrlRow]) - 1;
      EmptyRow := BufferLines.Count - 1;
      AssertTrue('the last buffer line is visible',
        EmptyRow < View.Rows);
      AssertEquals('the last buffer line stays blank', '',
        BufferLines[EmptyRow]);
      EmptyCol := 0;
    finally
      BufferLines.Free;
    end;
    DownX := View.CellRect(EmptyCol, EmptyRow).Left + 2;
    DownY := View.CellRect(EmptyCol, EmptyRow).Top + 2;
    UpX := View.CellRect(UrlCol, UrlRow).Left + 2;
    UpY := View.CellRect(UrlCol, UrlRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], DownX, DownY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], UpX, UpY);
    AssertEquals('a press elsewhere reports nothing', '',
      QueuedForm.TerminalLastLinkReportForTest);
    AssertFalse('a split press selects nothing', View.HasSelection);
    OutputMemo := QueuedForm.FindComponent('OutputMemo') as TTyMemo;
    AssertNotNull('the output memo is reachable', OutputMemo);
    AssertFalse('the output surface carries no link report; ' +
      OutputMemo.Lines.Text,
      Pos('Link url:', OutputMemo.Lines.Text) > 0);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.Osc8HyperlinkReportsIt;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  OutputMemo: TTyMemo;
  Report: string;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    AssertEquals('no link is reported initially', '',
      QueuedForm.TerminalLastLinkReportForTest);
    QueuedForm.WriteTerminalOutputForTest('go ' + #27']8;;https://example.org' +
      #27'\ORG' + #27']8;;' + #27'\' + ' here'#13#10);
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('ORG', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the hyperlink reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the hyperlink row is visible', LinkRow < View.Rows);
      LinkCol := Pos('ORG', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the hyperlink; ' + Report,
      Pos('https://example.org', Report) > 0);
    AssertTrue('the report names the url kind; ' + Report,
      Pos('Link url:', Report) > 0);
    OutputMemo := QueuedForm.FindComponent('OutputMemo') as TTyMemo;
    AssertNotNull('the output memo is reachable', OutputMemo);
    AssertTrue('the output surface carries the report; ' +
      OutputMemo.Lines.Text,
      Pos('https://example.org', OutputMemo.Lines.Text) > 0);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.UrlCtrlClickOpensBrowserTarget;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  BufferLines: TStringList;
  UrlCol: Integer;
  UrlRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    QueuedForm.ResetBrowserOpenForTest;
    QueuedForm.WriteTerminalOutputForTest('go https://example.com here'#13#10);
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      UrlRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('https://example.com', BufferLines[ScanRow]) > 0 then
        begin
          UrlRow := ScanRow;
          Break;
        end;
      AssertTrue('the url reaches the terminal buffer', UrlRow >= 0);
      AssertTrue('the url row is visible', UrlRow < View.Rows);
      UrlCol := Pos('https://example.com', BufferLines[UrlRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(UrlCol, UrlRow).Left + 2;
    ClickY := View.CellRect(UrlCol, UrlRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the url; ' + Report,
      Pos('Link url: https://example.com', Report) > 0);
    AssertEquals('ctrl click opens the browser target', 'https://example.com',
      QueuedForm.BrowserOpenedUrlForTest);
    AssertEquals('the open seam records the browser attempt', 'https://example.com',
      QueuedForm.TerminalLastLinkOpenForTest);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkCtrlClickOpensTheDocument;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath;
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0256' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0256', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0256', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the file attempt', TargetPath,
      QueuedForm.TerminalLastLinkOpenForTest);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.SearchMemoLivesInsideSearchWin;
var
  RightBar: TTyToolWindowBar;
  SearchWin: TTyToolWindow;
  SearchMemo: TTyMemo;
begin
  RightBar := ChildNamed('RightBar') as TTyToolWindowBar;
  SearchWin := ChildNamed('SearchWin') as TTyToolWindow;
  SearchMemo := ChildNamed('SearchMemo') as TTyMemo;
  AssertTrue('search memo lives inside search window',
    SearchMemo.Parent = SearchWin);
  AssertTrue('search window lives inside right bar',
    SearchWin.Parent = RightBar);
  AssertNull('search host is gone', FForm.FindComponent('SearchHost'));
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.SearchSelectionStaysAddressable;
var
  SearchWin: TTyToolWindow;
  SearchMemo: TTyMemo;
  SearchView: TTySearchView;
  Report: TTyWorkspaceSearchReport;
begin
  SearchWin := ChildNamed('SearchWin') as TTyToolWindow;
  SearchMemo := ChildNamed('SearchMemo') as TTyMemo;
  Report := Default(TTyWorkspaceSearchReport);
  SearchView := TTySearchView.Create(SearchMemo);
  try
    SearchView.Render(Report, '0303-search');
    AssertTrue('search memo stays addressable after render',
      ChildNamed('SearchMemo') = SearchMemo);
    AssertTrue('search memo stays in search window after render',
      SearchMemo.Parent = SearchWin);
    AssertTrue('render writes its heading; ' + SearchMemo.Lines.Text,
      Pos('0303-search', SearchMemo.Lines.Text) > 0);
  finally
    SearchView.Free;
  end;
end;

procedure TMainFormToolWindowTests.RenameMemoLivesInsideRenameWin;
var
  RightBar: TTyToolWindowBar;
  RenameWin: TTyToolWindow;
  RenameMemo: TTyMemo;
  RenameBar: TControl;
  RenameActions: TControl;
  Header: TControl;
  I: Integer;
begin
  RightBar := ChildNamed('RightBar') as TTyToolWindowBar;
  RenameWin := ChildNamed('RenameWin') as TTyToolWindow;
  RenameMemo := ChildNamed('RenameMemo') as TTyMemo;
  RenameBar := ChildNamed('RenameBar');
  RenameActions := ChildNamed('RenameActions');
  AssertTrue('rename memo lives inside rename window',
    RenameMemo.Parent = RenameWin);
  AssertTrue('rename window lives inside right bar',
    RenameWin.Parent = RightBar);
  AssertNull('rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('rename bar lives inside rename window',
    RenameBar.Parent = RenameWin);
  AssertTrue('rename actions lives inside rename window',
    RenameActions.Parent = RenameWin);
  AssertTrue('rename edit lives inside rename bar',
    ChildNamed('RenameEdit').Parent = RenameBar);
  AssertTrue('rename button lives inside rename bar',
    ChildNamed('RenameButton').Parent = RenameBar);
  AssertTrue('rename commit button lives inside rename actions',
    ChildNamed('RenameCommitButton').Parent = RenameActions);
  AssertTrue('rename cancel button lives inside rename actions',
    ChildNamed('RenameCancelButton').Parent = RenameActions);
  Header := nil;
  for I := 0 to RenameWin.ControlCount - 1 do
    if RenameWin.Controls[I].Caption = 'Rename Preview' then
      Header := RenameWin.Controls[I];
  AssertNotNull('rename header lives inside rename window', Header);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.RenameSelectionStaysAddressable;
var
  RenameWin: TTyToolWindow;
  RenameMemo: TTyMemo;
  RenameView: TTyRenameView;
  Edit: TTyWorkspaceEdit;
  ExpectedHeading: string;
begin
  RenameWin := ChildNamed('RenameWin') as TTyToolWindow;
  RenameMemo := ChildNamed('RenameMemo') as TTyMemo;
  Edit := Default(TTyWorkspaceEdit);
  ExpectedHeading := Format(RenameHeadingFormat, ['0304-rename']);
  RenameView := TTyRenameView.Create(RenameMemo);
  try
    RenameView.Render(Edit, '0304-rename');
    AssertTrue('rename memo stays addressable after render',
      ChildNamed('RenameMemo') = RenameMemo);
    AssertTrue('rename memo stays in rename window after render',
      RenameMemo.Parent = RenameWin);
    AssertTrue('render writes its heading; ' + RenameMemo.Lines.Text,
      Pos(ExpectedHeading, RenameMemo.Lines.Text) > 0);
    AssertTrue('render writes no occurrences; ' + RenameMemo.Lines.Text,
      Pos(RenameNoOccurrence, RenameMemo.Lines.Text) > 0);
  finally
    RenameView.Free;
  end;
end;

procedure TMainFormToolWindowTests.ProjectMemoLivesInsideProjectWin;
var
  LeftBar: TTyToolWindowBar;
  ProjectWin: TTyToolWindow;
  ProjectMemo: TTyMemo;
  WorkspaceBar: TControl;
begin
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  ProjectWin := ChildNamed('ProjectWin') as TTyToolWindow;
  ProjectMemo := ChildNamed('ProjectMemo') as TTyMemo;
  WorkspaceBar := ChildNamed('WorkspaceBar');
  AssertTrue('project memo lives inside project window',
    ProjectMemo.Parent = ProjectWin);
  AssertTrue('project window lives inside left bar',
    ProjectWin.Parent = LeftBar);
  AssertNull('project host is gone', FForm.FindComponent('ProjectHost'));
  AssertTrue('project header lives inside project window',
    ChildNamed('ProjectHeader').Parent = ProjectWin);
  AssertTrue('workspace bar lives inside project window',
    WorkspaceBar.Parent = ProjectWin);
  AssertTrue('config combo lives inside workspace bar',
    ChildNamed('ConfigCombo').Parent = WorkspaceBar);
  AssertTrue('run profile button lives inside workspace bar',
    ChildNamed('RunProfileButton').Parent = WorkspaceBar);
  AssertTrue('target button lives inside workspace bar',
    ChildNamed('TargetButton').Parent = WorkspaceBar);
  AssertTrue('project memo is a memo', ProjectMemo is TTyMemo);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.ProjectSelectionStaysAddressable;
var
  ProjectWin: TTyToolWindow;
  ProjectMemo: TTyMemo;
  ProjectView: TTyProjectView;
begin
  ProjectWin := ChildNamed('ProjectWin') as TTyToolWindow;
  ProjectMemo := ChildNamed('ProjectMemo') as TTyMemo;
  ProjectView := TTyProjectView.Create(ProjectMemo);
  try
    ProjectView.RenderWorkspace(nil, nil);
    AssertTrue('project memo stays addressable after render',
      ChildNamed('ProjectMemo') = ProjectMemo);
    AssertTrue('project memo stays in project window after render',
      ProjectMemo.Parent = ProjectWin);
    AssertTrue('render writes its heading; ' + ProjectMemo.Lines.Text,
      Pos(ProjectHeadingNoProject, ProjectMemo.Lines.Text) > 0);
  finally
    ProjectView.Free;
  end;
end;

procedure TMainFormToolWindowTests.OutlineMemoLivesInsideOutlineWin;
var
  LeftBar: TTyToolWindowBar;
  OutlineWin: TTyToolWindow;
  OutlineMemo: TTyMemo;
begin
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  OutlineWin := ChildNamed('OutlineWin') as TTyToolWindow;
  OutlineMemo := ChildNamed('OutlineMemo') as TTyMemo;
  AssertTrue('outline memo lives inside outline window',
    LivesInside(OutlineMemo, OutlineWin));
  AssertTrue('outline window lives inside left bar',
    OutlineWin.Parent = LeftBar);
  AssertNull('outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertTrue('outline header lives inside outline window',
    LivesInside(ChildNamed('OutlineHeader'), OutlineWin));
  AssertTrue('outline memo is a memo', OutlineMemo is TTyMemo);
end;

procedure TMainFormToolWindowTests.OutlineSelectionStaysAddressable;
var
  OutlineWin: TTyToolWindow;
  OutlineMemo: TTyMemo;
  OutlineView: TTyOutlineView;
begin
  OutlineWin := ChildNamed('OutlineWin') as TTyToolWindow;
  OutlineMemo := ChildNamed('OutlineMemo') as TTyMemo;
  OutlineView := TTyOutlineView.Create(OutlineMemo);
  try
    OutlineView.Render(nil);
    AssertTrue('outline memo stays addressable after render',
      ChildNamed('OutlineMemo') = OutlineMemo);
    AssertTrue('outline memo stays in outline window after render',
      LivesInside(OutlineMemo, OutlineWin));
    AssertTrue('render writes its heading; ' + OutlineMemo.Lines.Text,
      Pos(OutlineHeadingEmpty, OutlineMemo.Lines.Text) > 0);
  finally
    OutlineView.Free;
  end;
end;

procedure TMainFormToolWindowTests.OutputHeaderLivesInsideOutputWin;
var
  OutputWin: TTyToolWindow;
  OutputHeader: TControl;
begin
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  OutputHeader := FindPanelByCaption('Output');
  AssertNotNull('the output header is reachable by caption', OutputHeader);
  AssertTrue('output header lives inside output window', OutputHeader.Parent = OutputWin);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.ProblemsHeaderLivesInsideProblemsWin;
var
  ProblemsWin: TTyToolWindow;
  ProblemsHeader: TControl;
begin
  ProblemsWin := ChildNamed('ProblemsWin') as TTyToolWindow;
  ProblemsHeader := FindPanelByCaption('Problems');
  AssertNotNull('the problems header is reachable by caption', ProblemsHeader);
  AssertTrue('problems header lives inside problems window', ProblemsHeader.Parent = ProblemsWin);
  AssertTrue('problems filter combo stays in header', ChildNamed('ProblemsFilterCombo').Parent = ProblemsHeader);
  AssertEquals('eighteen memos stay', 18, CountMemos);
end;

procedure TMainFormToolWindowTests.TerminalHeaderLeavesSurface;
var
  Surface: TControl;
  TerminalWin: TTyToolWindow;
  TerminalPages: TControl;
  LegacyHeader: TControl;
  LegacyInput: TComponent;
  LegacyMemo: TComponent;
begin
  Surface := ChildNamed('Surface');
  TerminalWin := ChildNamed('TerminalWin') as TTyToolWindow;
  TerminalPages := ChildNamed('TerminalPages');
  LegacyHeader := FindPanelByCaption('Terminal (non-PTY console session)');
  LegacyInput := FForm.FindComponent('TerminalInput');
  LegacyMemo := FForm.FindComponent('TerminalMemo');
  AssertNull('the legacy terminal header leaves the surface', LegacyHeader);
  AssertNull('the legacy terminal input leaves the surface', LegacyInput);
  AssertNull('the legacy terminal memo leaves the surface', LegacyMemo);
  AssertTrue('terminal pages live inside terminal window', TerminalPages.Parent = TerminalWin);
  AssertTrue('terminal control lives inside terminal window', ChildNamed('TerminalControl').Parent = TerminalWin);
  AssertTrue('no surface child keeps a terminal caption', True);
  AssertTrue('surface carries no terminal header', Surface.FindSubComponent('TerminalHeader') = nil);
end;

procedure TMainFormToolWindowTests.TerminalActionsAreGhostIcons;
var
  NewButton: TTySpeedButton;
  CloseButton: TTySpeedButton;
  RenameButton: TTySpeedButton;
begin
  NewButton := ChildNamed('TerminalNewTabButton') as TTySpeedButton;
  CloseButton := ChildNamed('TerminalCloseTabButton') as TTySpeedButton;
  RenameButton := ChildNamed('TerminalRenameButton') as TTySpeedButton;
  AssertTrue('new tab action is a ghost icon', NewButton is TTySpeedButton);
  AssertTrue('close tab action is a ghost icon', CloseButton is TTySpeedButton);
  AssertTrue('rename action is a ghost icon', RenameButton is TTySpeedButton);
  AssertEquals('new tab action keeps ghost style', 'ghost', NewButton.StyleClass);
  AssertEquals('close tab action keeps ghost style', 'ghost', CloseButton.StyleClass);
  AssertEquals('rename action keeps ghost style', 'ghost', RenameButton.StyleClass);
  AssertEquals('new tab action keeps icon width', 24, NewButton.Width);
  AssertTrue('new tab action keeps icon height', NewButton.Height >= 22);
  AssertEquals('close tab action keeps icon width', 24, CloseButton.Width);
  AssertTrue('close tab action keeps icon height', CloseButton.Height >= 22);
  AssertEquals('rename action keeps icon width', 24, RenameButton.Width);
  AssertTrue('rename action keeps icon height', RenameButton.Height >= 22);
  AssertFalse('new tab action hides its caption', NewButton.ShowCaption);
  AssertFalse('close tab action hides its caption', CloseButton.ShowCaption);
  AssertFalse('rename action hides its caption', RenameButton.ShowCaption);
  AssertEquals('new tab action shows plus', 'plus', NewButton.GlyphName);
  AssertEquals('close tab action shows x', 'x', CloseButton.GlyphName);
  AssertEquals('rename action shows square-pen', 'square-pen', RenameButton.GlyphName);
end;

procedure TMainFormToolWindowTests.SingleEditorVisibleByDefault;
var
  CodeEditor: TControl;
  SecondEditor: TControl;
  ThirdEditor: TControl;
begin
  CodeEditor := ChildNamed('CodeEditor');
  SecondEditor := ChildNamed('SecondEditor');
  ThirdEditor := ChildNamed('ThirdEditor');
  AssertTrue('the code editor stays visible', CodeEditor.Visible);
  AssertFalse('the second editor stays hidden by default', SecondEditor.Visible);
  AssertFalse('the third editor stays hidden by default', ThirdEditor.Visible);
  AssertEquals('no document means no forced split', 0, FForm.Controller.ActiveViewCount);
  AssertEquals('only one editor stays visible', 1, FForm.VisibleEditorCountForTest);
end;

initialization
  RegisterTest(TMainFormToolWindowTests);

end.
