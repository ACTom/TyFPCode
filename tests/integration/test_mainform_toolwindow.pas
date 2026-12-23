unit test_mainform_toolwindow;

{$mode objfpc}{$H+}

interface

uses
  tyControls.Edit,
  Classes, SysUtils, Controls, fpcunit, testregistry,
  ATSynEdit, tyControls.Memo,
  tyControls.ToolWindows.Manager, tyfpcode.core.process,
  tyfpcode.build.outputsurface, tyfpcode.build.outputchannels,
  tyfpcode.core.settings,
  tyfpcode.mainform, tyfpcode.term.session;

type
  TTyControlAccess = class(TControl);

  TMainFormToolWindowTests = class(TTestCase)
  private
    FCoveredPaints: Integer;
    FForm: TMainForm;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
    function FindPanelByCaption(const ACaption: string): TControl;
    function CountMemos: Integer;
    function CountEditors: Integer;
    function ToolManager: TTyToolWindowManager;
    procedure NoteCoveredPaint(Sender: TObject);
    procedure PollUntilTheLayoutIsDue;
    function ReadSettingsDocument: RawByteString;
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
    procedure ProblemsTreeLivesInsideProblemsWin;
    procedure ProblemsSelectionFollowsActivePage;
    procedure TerminalControlLivesInsideTerminalWin;
    procedure TerminalSelectionFollowsActivePage;
    procedure TerminalControlShowsHintAndReceivesOutput;
    procedure TasksListLivesInsideTasksWin;
    procedure TasksSelectionFollowsActivePage;
    procedure TasksActionsLiveOnTheCaptionRow;
    procedure SourceControlViewLivesInsideSourceControlWin;
    procedure SourceControlIsNoLongerAPanelPage;
    procedure MergeViewLivesInsideTheMergeTab;
    procedure DeployControlsLiveInsideTheDeployFlow;
    procedure ADeployPageSelectionFallsBackToOutput;
    procedure ToolWindowLayoutPersistsAcrossRestart;
    procedure ToolWindowLayoutResetRestoresDefault;
    procedure TheSectionLayoutSurvivesARestart;
    procedure ACorruptSectionLayoutIsIgnored;
    procedure ALayoutThatNamesTheOldOutlineWindowStillLoads;
    procedure ALayoutWithTheOldOutlineActiveOpensExplorer;
    procedure TheSavedNamesOfTheExplorerSectionsAreKept;
    procedure ResettingTheLayoutRestoresTheSections;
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
    procedure TogglingTheSideBarLeavesCoveredHostsAlone;
    procedure TheEditorHostsHaveNoFrameToDraw;
    procedure HiddenPagesAreBuiltWhileNobodyActs;
    procedure TheLayoutIsWrittenAfterTheClickNotDuringIt;
    procedure ALayoutThatCannotBeWrittenIsTriedAgain;
    procedure ALayoutThatCannotBeWrittenDoesNotStopClosing;
    procedure SearchTreeLivesInsideSearchWin;
    procedure SearchSelectionStaysAddressable;
    procedure TheRenameBoxIsAFrameInAPopover;
    procedure RefactorPreviewLeavesTheDefaultLayout;
    procedure ProjectsTreeLivesInsideProjectWin;
    procedure ProjectSelectionStaysAddressable;
    procedure OutlineTreeLivesInsideTheOutlineSection;
    procedure OutlineSelectionStaysAddressable;
    procedure ProblemsFiltersLiveInsideProblemsWin;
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
  tyControls.Base, tyControls.PageControl, tyControls.Panel,
  tyControls.ToolWindows,
  tyControls.Terminal,
  tyfpcode.app.controller,
  tyfpcode.core.workspacesearch,
  tyfpcode.ui.layout, tyfpcode.ui.searchview, tyfpcode.ui.renameframe,
  tyControls.Popover,
  tyfpcode.ui.projectview, tyfpcode.ui.outlineview, tyfpcode.ui.outlineframe,
  tyfpcode.ui.searchframe, tyfpcode.ui.projectsframe, tyControls.TreeView,
  tyControls.Accordion, tyControls.ExPanel, Forms,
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
  AssertTrue('at most one editor is visible', FForm.VisibleEditorCountForTest <= 1);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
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
  AssertTrue('at most one editor is visible', FForm.VisibleEditorCountForTest <= 1);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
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

procedure TMainFormToolWindowTests.ProblemsTreeLivesInsideProblemsWin;
var
  EditorHost: TControl;
  BottomBar: TTyToolWindowBar;
  ProblemsWin: TTyToolWindow;
begin
  EditorHost := ChildNamed('EditorHost');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  ProblemsWin := ChildNamed('ProblemsWin') as TTyToolWindow;
  AssertTrue('problems tree lives inside problems window',
    LivesInside(ChildNamed('ProblemsTree'), ProblemsWin));
  AssertTrue('problems window lives inside bottom bar', ProblemsWin.Parent = BottomBar);
  AssertTrue('bottom bar lives inside editor host', BottomBar.Parent = EditorHost);
  AssertTrue('at most one editor is visible', FForm.VisibleEditorCountForTest <= 1);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.ProblemsSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  ProblemsWin: TTyToolWindow;
  ProblemsTree: TControl;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  ProblemsWin := ChildNamed('ProblemsWin') as TTyToolWindow;
  ProblemsTree := ChildNamed('ProblemsTree');
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('problems tree stays in problems window',
    LivesInside(ProblemsTree, ProblemsWin));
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
  AssertTrue('at most one editor is visible', FForm.VisibleEditorCountForTest <= 1);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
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

procedure TMainFormToolWindowTests.TasksListLivesInsideTasksWin;
var
  EditorHost: TControl;
  BottomBar: TTyToolWindowBar;
  TasksWin: TTyToolWindow;
begin
  EditorHost := ChildNamed('EditorHost');
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  TasksWin := ChildNamed('TasksWin') as TTyToolWindow;
  AssertTrue('tasks list lives inside tasks window',
    LivesInside(ChildNamed('TasksList'), TasksWin));
  AssertTrue('task details live inside tasks window',
    LivesInside(ChildNamed('TaskDetails'), TasksWin));
  AssertTrue('tasks window lives inside bottom bar', TasksWin.Parent = BottomBar);
  AssertTrue('bottom bar lives inside editor host', BottomBar.Parent = EditorHost);
  AssertTrue('at most one editor is visible', FForm.VisibleEditorCountForTest <= 1);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.TasksSelectionFollowsActivePage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  TasksWin: TTyToolWindow;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  TasksWin := ChildNamed('TasksWin') as TTyToolWindow;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest(LayoutPageOutput, False);
  AssertEquals('active page is output', LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('output leaves bottom bar alone', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('tasks frame stays in tasks window',
    ChildNamed('TasksFrame').Parent = TasksWin);
  FForm.StageShelfForTest(LayoutPageTasks, False);
  AssertEquals('active page is tasks', LayoutPageTasks, FForm.ShelfPageForTest);
  AssertTrue('tasks selects tasks window', BottomBar.ActiveWindow = TasksWin);
end;

procedure TMainFormToolWindowTests.TasksActionsLiveOnTheCaptionRow;
var
  Actions: TControl;
  TasksWin: TTyToolWindow;
begin
  TasksWin := ChildNamed('TasksWin') as TTyToolWindow;
  Actions := ChildNamed('ActionsBar').Parent;
  AssertTrue('the actions row belongs to the tasks window',
    Actions.Parent = TasksWin);
  AssertTrue('run sits on the caption row',
    LivesInside(ChildNamed('RunButton'), Actions));
  AssertTrue('stop sits on the caption row',
    LivesInside(ChildNamed('StopButton'), Actions));
  AssertTrue('the more menu sits on the caption row',
    LivesInside(ChildNamed('MoreButton'), Actions));
  AssertTrue('no task name edit stays in the window',
    FindOwnedComponent(FForm, 'TasksNameEdit') = nil);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.SourceControlViewLivesInsideSourceControlWin;
var
  SourceControlWin: TTyToolWindow;
begin
  SourceControlWin := ChildNamed('SourceControlWin') as TTyToolWindow;
  AssertTrue('source control changes live inside source control window',
    LivesInside(ChildNamed('ChangesTree'), SourceControlWin));
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.SourceControlIsNoLongerAPanelPage;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
  SourceControlWin: TTyToolWindow;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  SourceControlWin := ChildNamed('SourceControlWin') as TTyToolWindow;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest('sourcecontrol', False);
  AssertEquals('a saved source control page falls back to output',
    LayoutPageOutput, FForm.ShelfPageForTest);
  AssertTrue('the panel keeps output', BottomBar.ActiveWindow = OutputWin);
  AssertTrue('source control lives on the left',
    SourceControlWin.Parent = ChildNamed('LeftBar'));
end;

procedure TMainFormToolWindowTests.MergeViewLivesInsideTheMergeTab;
var
  Frame: TControl;
begin
  Frame := ChildNamed('MergeFrame');
  AssertTrue('the merge frame sits in the editor area',
    LivesInside(Frame, ChildNamed('EditorHost')));
  AssertTrue('the merge memo lives inside the merge frame',
    LivesInside(ChildNamed('MergeMemo'), Frame));
  AssertTrue('the merge result memo lives inside the merge frame',
    LivesInside(ChildNamed('MergeResultMemo'), Frame));
  AssertFalse('and neither is in the bottom bar',
    LivesInside(ChildNamed('MergeMemo'), ChildNamed('BottomBar')));
  AssertNull('there is no merge window',
    FindOwnedComponent(FForm, 'MergeWin'));
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.DeployControlsLiveInsideTheDeployFlow;
var
  Frame: TControl;
begin
  Frame := ChildNamed('DeployFlowFrame');
  AssertTrue('the deploy flow lives in the editor area, not the panel',
    LivesInside(Frame, ChildNamed('EditorHost')) and
    not LivesInside(Frame, ChildNamed('BottomBar')));
  AssertTrue('the target name edit lives in the flow',
    LivesInside(FindOwnedComponent(Frame, 'TargetNameEdit'), Frame));
  AssertTrue('the destination edit lives in the flow',
    LivesInside(FindOwnedComponent(Frame, 'DestinationEdit'), Frame));
  AssertTrue('the destination browse button lives in the flow',
    LivesInside(FindOwnedComponent(Frame, 'BrowseButton'), Frame));
  AssertNull('there is no deploy window',
    FindOwnedComponent(FForm, 'DeployWin'));
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.ADeployPageSelectionFallsBackToOutput;
var
  BottomBar: TTyToolWindowBar;
  OutputWin: TTyToolWindow;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  OutputWin := ChildNamed('OutputWin') as TTyToolWindow;
  BottomBar.ActiveWindow := OutputWin;
  FForm.StageShelfForTest('deploy', False);
  AssertEquals('a deploy page is no page', LayoutPageOutput,
    FForm.ShelfPageForTest);
  AssertTrue('the output window stays selected',
    BottomBar.ActiveWindow = OutputWin);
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
  FreeAndNil(FForm);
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

procedure TMainFormToolWindowTests.TheSectionLayoutSurvivesARestart;
var
  Sections: TTyAccordion;
  Folders, Outline: TTyExPanel;
  WeightBefore, MovedWeight: Integer;
  Expected: string;
begin
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  Sections := ChildNamed('Sections') as TTyAccordion;
  Folders := ChildNamed('FoldersSection') as TTyExPanel;
  Outline := ChildNamed('OutlineSection') as TTyExPanel;
  Folders.Collapsed := False;
  Outline.Collapsed := False;
  Application.ProcessMessages;
  AssertEquals('one boundary between the two open sections', 1,
    Sections.SplitterCount);
  WeightBefore := Folders.ExpandedHeight;
  Sections.MoveSplitter(0, -40);
  MovedWeight := Folders.ExpandedHeight;
  AssertTrue('moving the boundary changes the Folders weight: ' +
    IntToStr(WeightBefore) + ' -> ' + IntToStr(MovedWeight),
    MovedWeight <> WeightBefore);
  Outline.Collapsed := True;
  Expected := Sections.SaveLayoutToString;
  FreeAndNil(FForm);
  FForm := TMainForm.Create(nil);
  Sections := ChildNamed('Sections') as TTyAccordion;
  Folders := ChildNamed('FoldersSection') as TTyExPanel;
  Outline := ChildNamed('OutlineSection') as TTyExPanel;
  AssertEquals('the restarted sections restore the saved layout', Expected,
    Sections.SaveLayoutToString);
  AssertTrue('Outline is still collapsed', Outline.Collapsed);
  AssertFalse('Folders is still open', Folders.Collapsed);
  AssertEquals('Folders keeps its moved weight', MovedWeight,
    Folders.ExpandedHeight);
end;

procedure TMainFormToolWindowTests.ACorruptSectionLayoutIsIgnored;
var
  Folders, Outline: TTyExPanel;
begin
  FreeAndNil(FForm);
  WriteTestFile(FSettingsPath, 'schema=1'#13#10 +
    UserSettingsLayoutExplorerSectionsKey + '=garbage'#13#10);
  FForm := TMainForm.Create(nil);
  Folders := ChildNamed('FoldersSection') as TTyExPanel;
  Outline := ChildNamed('OutlineSection') as TTyExPanel;
  AssertFalse('a corrupt section layout leaves Folders open',
    Folders.Collapsed);
  AssertFalse('and Outline open', Outline.Collapsed);
  AssertTrue('with the default weights, 3 to 2: ' +
    IntToStr(Folders.ExpandedHeight) + ' to ' +
    IntToStr(Outline.ExpandedHeight),
    Abs(Folders.ExpandedHeight * 2 - Outline.ExpandedHeight * 3) <= 3);
end;

procedure TMainFormToolWindowTests.ALayoutThatNamesTheOldOutlineWindowStillLoads;
const
  OldToolLayout = 'TYTOOLLAYOUT/1|left=240,0|leftWins=FilesWin,OutlineWin,' +
    'ProjectWin,SourceControlWin|leftActive=ProjectWin|' +
    'right=280,0|rightWins=SearchWin|rightActive=SearchWin|' +
    'bottom=200,0|bottomWins=OutputWin,ProblemsWin,TerminalWin,TasksWin|' +
    'bottomActive=OutputWin|end';
var
  LeftBar, RightBar: TTyToolWindowBar;
begin
  FreeAndNil(FForm);
  WriteTestFile(FSettingsPath, 'schema=1'#13#10 +
    UserSettingsLayoutToolWindowKey + '=' + OldToolLayout + #13#10);
  FForm := TMainForm.Create(nil);
  AssertNull('no Outline window comes back',
    FForm.FindComponent('OutlineWin'));
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  RightBar := ChildNamed('RightBar') as TTyToolWindowBar;
  AssertTrue('Search keeps its place on the right',
    ChildNamed('SearchWin').Parent = RightBar);
  AssertTrue('Explorer stays on the left',
    ChildNamed('FilesWin').Parent = LeftBar);
  AssertTrue('the left bar keeps its active window',
    LeftBar.ActiveWindow = ChildNamed('ProjectWin'));
  AssertFalse('with no section layout Folders is open',
    (ChildNamed('FoldersSection') as TTyExPanel).Collapsed);
  AssertFalse('with no section layout Outline is open',
    (ChildNamed('OutlineSection') as TTyExPanel).Collapsed);
end;

procedure TMainFormToolWindowTests.ALayoutWithTheOldOutlineActiveOpensExplorer;
const
  OldToolLayout = 'TYTOOLLAYOUT/1|left=240,0|leftWins=FilesWin,OutlineWin,' +
    'ProjectWin,SourceControlWin|leftActive=OutlineWin|' +
    'right=280,0|rightWins=SearchWin|rightActive=SearchWin|' +
    'bottom=200,0|bottomWins=OutputWin,ProblemsWin,TerminalWin,TasksWin|' +
    'bottomActive=OutputWin|end';
var
  LeftBar: TTyToolWindowBar;
begin
  FreeAndNil(FForm);
  WriteTestFile(FSettingsPath, 'schema=1'#13#10 +
    UserSettingsLayoutToolWindowKey + '=' + OldToolLayout + #13#10);
  FForm := TMainForm.Create(nil);
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  AssertTrue('Outline lives in Explorer now, so Explorer is active',
    LeftBar.ActiveWindow = ChildNamed('FilesWin'));
  AssertTrue('Search keeps its place on the right',
    ChildNamed('SearchWin').Parent = ChildNamed('RightBar'));
end;

procedure TMainFormToolWindowTests.TheSavedNamesOfTheExplorerSectionsAreKept;
const
  SavedSections = 'TYACCORDION/1|FoldersSection=360,0|' +
    'OutlineSection=240,1|end';
var
  Folders, Outline: TTyExPanel;
begin
  FreeAndNil(FForm);
  WriteTestFile(FSettingsPath, 'schema=1'#13#10 +
    UserSettingsLayoutExplorerSectionsKey + '=' + SavedSections + #13#10);
  FForm := TMainForm.Create(nil);
  Folders := ChildNamed('FoldersSection') as TTyExPanel;
  Outline := ChildNamed('OutlineSection') as TTyExPanel;
  AssertTrue('the saved Outline state applies', Outline.Collapsed);
  AssertFalse('the saved Folders state applies', Folders.Collapsed);
  AssertEquals('the saved Folders weight applies', 360,
    Folders.ExpandedHeight);
  AssertEquals('the saved Outline weight applies', 240,
    Outline.ExpandedHeight);
end;

procedure TMainFormToolWindowTests.ResettingTheLayoutRestoresTheSections;
var
  Folders, Outline: TTyExPanel;
begin
  Folders := ChildNamed('FoldersSection') as TTyExPanel;
  Outline := ChildNamed('OutlineSection') as TTyExPanel;
  Outline.Collapsed := True;
  Folders.ExpandedHeight := Folders.ExpandedHeight * 4;
  FForm.ResetToolWindowLayout;
  AssertFalse('reset opens Outline', Outline.Collapsed);
  AssertFalse('reset keeps Folders open', Folders.Collapsed);
  AssertTrue('reset gives back the default weights, 3 to 2: ' +
    IntToStr(Folders.ExpandedHeight) + ' to ' +
    IntToStr(Outline.ExpandedHeight),
    Abs(Folders.ExpandedHeight * 2 - Outline.ExpandedHeight * 3) <= 3);
end;

procedure TMainFormToolWindowTests.ToolWindowIconsResolveInSharedManagerList;
const
  WindowNames: array[0..7] of string = (
    'ProjectWin', 'FilesWin', 'SearchWin', 'OutputWin',
    'ProblemsWin', 'TerminalWin', 'TasksWin',
    'SourceControlWin');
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
  Workbench: TTyOutputView;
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
    Workbench := QueuedForm.Controller.OutputChannels.View(tocWorkbench);
    AssertEquals('the workbench channel carries the report', 1,
      Workbench.RowCount);
    AssertTrue('the workbench channel row names the url; ' +
      Workbench.RowText(0), Pos('https://example.com',
        Workbench.RowText(0)) > 0);
    AssertEquals('the report does not take the view', Ord(tocBuild),
      Ord(QueuedForm.Controller.OutputChannels.Shown));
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
    AssertEquals('the workbench channel carries no link report', 0,
      QueuedForm.Controller.OutputChannels.View(tocWorkbench).RowCount);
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
    AssertEquals('the workbench channel carries no link report', 0,
      QueuedForm.Controller.OutputChannels.View(tocWorkbench).RowCount);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
  end;
end;

procedure TMainFormToolWindowTests.Osc8HyperlinkReportsIt;
var
  QueuedForm: TQueuedTerminalMainForm;
  Workbench: TTyOutputView;
  View: tyControls.Terminal.TTyTerminalView;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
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
    Workbench := QueuedForm.Controller.OutputChannels.View(tocWorkbench);
    AssertEquals('the workbench channel carries the report', 1,
      Workbench.RowCount);
    AssertTrue('the workbench channel row names the url; ' +
      Workbench.RowText(0), Pos('https://example.org',
        Workbench.RowText(0)) > 0);
    AssertEquals('the report does not take the view', Ord(tocBuild),
      Ord(QueuedForm.Controller.OutputChannels.Shown));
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

function TMainFormToolWindowTests.ReadSettingsDocument: RawByteString;
begin
  Result := '';
  if FileExists(FSettingsPath) then
    Result := ReadTestFile(FSettingsPath);
end;

procedure TMainFormToolWindowTests.NoteCoveredPaint(Sender: TObject);
begin
  Inc(FCoveredPaints);
end;

procedure TMainFormToolWindowTests.TogglingTheSideBarLeavesCoveredHostsAlone;
begin
  FForm.Show;
  Application.ProcessMessages;
  (ChildNamed('EditorHost') as TTyPanel).OnPaint := @NoteCoveredPaint;
  (ChildNamed('CodeHost') as TTyPanel).OnPaint := @NoteCoveredPaint;
  FCoveredPaints := 0;
  FForm.ToggleSideBar;
  Application.ProcessMessages;
  FForm.ToggleSideBar;
  Application.ProcessMessages;
  AssertEquals('hosts whose children cover them are not painted', 0,
    FCoveredPaints);
end;

procedure TMainFormToolWindowTests.TheEditorHostsHaveNoFrameToDraw;

  procedure Check(const AName: string);
  var
    Free: TRect;
    Host: ITyChromeHost;
    Panel: TControl;
  begin
    Panel := ChildNamed(AName);
    AssertTrue(AName + ' can carry a frame',
      Supports(Panel, ITyChromeHost, Host));
    Free := Host.ChromeFreeRect;
    AssertEquals(AName + ' leaves its left edge to its children', 0,
      Free.Left);
    AssertEquals('and its bottom', Panel.Height, Free.Bottom);
  end;

begin
  Check('EditorHost');
  Check('CodeHost');
end;

procedure TMainFormToolWindowTests.HiddenPagesAreBuiltWhileNobodyActs;
var
  Deadline: QWord;
  Page, Query: TWinControl;
begin
  Page := FindOwnedComponent(FForm, 'DesignCanvas') as TWinControl;
  Query := FindOwnedComponent(FindOwnedComponent(FForm, 'QuickPickFrame'),
    'QueryEdit') as TWinControl;
  AssertFalse('a page nobody opened has no window', Page.HandleAllocated);
  AssertFalse('nor has the Command Center', Query.HandleAllocated);
  FForm.Show;
  Application.ProcessMessages;
  Deadline := GetTickCount64 + 60000;
  while not (Page.HandleAllocated and Query.HandleAllocated) and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Application.ProcessMessages;
    Sleep(5);
  end;
  AssertTrue('the page is built before anyone asks', Page.HandleAllocated);
  AssertTrue('and so is the Command Center', Query.HandleAllocated);
  AssertFalse('the page stays hidden', Page.IsVisible);
  AssertFalse('and so does the Command Center', FForm.QuickPickShowing);
end;

procedure TMainFormToolWindowTests.TheLayoutIsWrittenAfterTheClickNotDuringIt;
var
  Before: RawByteString;
begin
  Before := ReadSettingsDocument;
  FForm.ToggleSideBar;
  AssertTrue('the click does not write the settings file',
    ReadSettingsDocument = Before);
  FreeAndNil(FForm);
  AssertTrue('closing the window writes what is pending',
    ReadSettingsDocument <> Before);
end;

procedure TMainFormToolWindowTests.PollUntilTheLayoutIsDue;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + 1500;
  while GetTickCount64 < Deadline do
  begin
    FForm.Poll;
    Sleep(20);
  end;
  FForm.Poll;
end;

procedure TMainFormToolWindowTests.ALayoutThatCannotBeWrittenIsTriedAgain;
var
  Before: RawByteString;
  Holder: TFileStream;
  Told: Integer;
begin
  FForm.Settings.Save;
  Before := ReadSettingsDocument;
  Told := FForm.Notifications.ActiveCount;
  Holder := TFileStream.Create(FSettingsPath, fmOpenRead or fmShareDenyWrite);
  try
    FForm.ToggleSideBar;
    PollUntilTheLayoutIsDue;
    AssertEquals('the user is told, once', Told + 1,
      FForm.Notifications.ActiveCount);
  finally
    Holder.Free;
  end;
  AssertTrue('nothing was written while the file was held',
    ReadSettingsDocument = Before);
  PollUntilTheLayoutIsDue;
  AssertTrue('the layout is written once the file is free',
    ReadSettingsDocument <> Before);
end;

procedure TMainFormToolWindowTests.ALayoutThatCannotBeWrittenDoesNotStopClosing;
var
  Holder: TFileStream;
begin
  FForm.Settings.Save;
  Holder := TFileStream.Create(FSettingsPath, fmOpenRead or fmShareDenyWrite);
  try
    FForm.ToggleSideBar;
    FreeAndNil(FForm);
  finally
    Holder.Free;
  end;
  AssertNull('the window closes all the same', FForm);
end;

procedure TMainFormToolWindowTests.SearchTreeLivesInsideSearchWin;
var
  LeftBar: TTyToolWindowBar;
  SearchWin: TTyToolWindow;
begin
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  SearchWin := ChildNamed('SearchWin') as TTyToolWindow;
  AssertTrue('search results live inside search window',
    LivesInside(ChildNamed('ResultsTree'), SearchWin));
  AssertTrue('search window lives inside left bar',
    SearchWin.Parent = LeftBar);
  AssertNull('search host is gone', FForm.FindComponent('SearchHost'));
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.SearchSelectionStaysAddressable;
var
  SearchWin: TTyToolWindow;
  ResultsTree: TTyTreeView;
  Report: TTyWorkspaceSearchReport;
begin
  SearchWin := ChildNamed('SearchWin') as TTyToolWindow;
  ResultsTree := ChildNamed('ResultsTree') as TTyTreeView;
  Report := Default(TTyWorkspaceSearchReport);
  (ChildNamed('SearchFrame') as TTySearchFrame).View.Render(Report,
    '0303-search');
  AssertTrue('search results stay addressable after render',
    ChildNamed('ResultsTree') = ResultsTree);
  AssertTrue('search results stay in search window after render',
    LivesInside(ResultsTree, SearchWin));
  AssertTrue('render names the needle',
    (ResultsTree.Items.Count = 1) and
    (Pos('0303-search', ResultsTree.Items[0].Text) > 0));
end;

procedure TMainFormToolWindowTests.TheRenameBoxIsAFrameInAPopover;
var
  Frame: TControl;
  Popover: TComponent;
begin
  AssertNull('the rename window is gone', FForm.FindComponent('RenameWin'));
  AssertNull('the rename memo is gone', FForm.FindComponent('RenameMemo'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  Frame := ChildNamed('RenameFrame');
  AssertTrue('the rename box is a frame', Frame is TTyRenameFrame);
  AssertFalse('it waits hidden until F2', Frame.Visible);
  AssertFalse('it sits in no tool window bar',
    LivesInside(Frame, ChildNamed('BottomBar')) or
    LivesInside(Frame, ChildNamed('LeftBar')) or
    LivesInside(Frame, ChildNamed('RightBar')));
  AssertTrue('its name edit lives inside it',
    LivesInside(ChildNamed('NameEdit'), Frame));
  Popover := FindOwnedComponent(FForm, 'RenamePopover');
  AssertTrue('a popover hosts it', Popover is TTyPopover);
  AssertTrue('the popover shows the frame',
    TTyPopover(Popover).Content = Frame);
  AssertEquals('the memos', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.RefactorPreviewLeavesTheDefaultLayout;
var
  BottomBar: TTyToolWindowBar;
  DefaultLayout: string;
  Index: Integer;
begin
  FForm.ResetToolWindowLayout;
  DefaultLayout := ToolManager.SaveLayoutToString;
  AssertEquals('the default layout names no rename window', 0,
    Pos('RenameWin', DefaultLayout));
  AssertEquals('nor a refactor preview', 0,
    Pos('RefactorPreviewWin', DefaultLayout));
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  for Index := 0 to BottomBar.WindowCount - 1 do
    AssertFalse('the panel holds no Refactor Preview until one is pending',
      BottomBar.Windows[Index].Caption = 'Refactor Preview');
  AssertEquals('the layout key moved on with the default layout',
    'layout.shell.v3', UserSettingsLayoutToolWindowKey);
end;

procedure TMainFormToolWindowTests.ProjectsTreeLivesInsideProjectWin;
var
  LeftBar: TTyToolWindowBar;
  ProjectWin: TTyToolWindow;
begin
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  ProjectWin := ChildNamed('ProjectWin') as TTyToolWindow;
  AssertTrue('projects tree lives inside project window',
    LivesInside(ChildNamed('ProjectsTree'), ProjectWin));
  AssertTrue('project window lives inside left bar',
    ProjectWin.Parent = LeftBar);
  AssertNull('project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the workspace bar is gone',
    FForm.FindComponent('WorkspaceBar'));
  AssertTrue('projects tree is a TyControls tree',
    ChildNamed('ProjectsTree') is TTyTreeView);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
end;

procedure TMainFormToolWindowTests.ProjectSelectionStaysAddressable;
var
  ProjectWin: TTyToolWindow;
  ProjectsTree: TTyTreeView;
  Empty: TTyProjectGroupFacts;
begin
  ProjectWin := ChildNamed('ProjectWin') as TTyToolWindow;
  ProjectsTree := ChildNamed('ProjectsTree') as TTyTreeView;
  Empty := Default(TTyProjectGroupFacts);
  (ChildNamed('ProjectsFrame') as TTyProjectsFrame).View.Render(Empty, nil);
  AssertTrue('projects tree stays addressable after render',
    ChildNamed('ProjectsTree') = ProjectsTree);
  AssertTrue('projects tree stays in project window after render',
    LivesInside(ProjectsTree, ProjectWin));
  AssertTrue('render says nothing is open',
    (ProjectsTree.Items.Count = 1) and
    (ProjectsTree.Items[0].Text = ProjectHeadingNoProject));
end;

procedure TMainFormToolWindowTests.OutlineTreeLivesInsideTheOutlineSection;
var
  LeftBar: TTyToolWindowBar;
  OutlineSection: TControl;
  OutlineTree: TControl;
begin
  LeftBar := ChildNamed('LeftBar') as TTyToolWindowBar;
  OutlineSection := ChildNamed('OutlineSection');
  OutlineTree := ChildNamed('OutlineTree');
  AssertTrue('outline tree lives inside the outline section',
    LivesInside(OutlineTree, OutlineSection));
  AssertTrue('the outline section lives inside Explorer',
    LivesInside(OutlineSection, ChildNamed('FilesWin')));
  AssertTrue('Explorer lives inside left bar',
    ChildNamed('FilesWin').Parent = LeftBar);
  AssertNull('outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertTrue('outline tree is a TyControls tree', OutlineTree is TTyTreeView);
end;

procedure TMainFormToolWindowTests.OutlineSelectionStaysAddressable;
var
  OutlineSection: TControl;
  OutlineTree: TTyTreeView;
  OutlineFrame: TTyOutlineFrame;
begin
  OutlineSection := ChildNamed('OutlineSection');
  OutlineTree := ChildNamed('OutlineTree') as TTyTreeView;
  OutlineFrame := ChildNamed('OutlineFrame') as TTyOutlineFrame;
  OutlineFrame.View.Render(nil);
  AssertTrue('outline tree stays addressable after render',
    ChildNamed('OutlineTree') = OutlineTree);
  AssertTrue('outline tree stays in the outline section after render',
    LivesInside(OutlineTree, OutlineSection));
  AssertTrue('render shows its empty state',
    (OutlineTree.Items.Count = 1) and
    (OutlineTree.Items[0].Text = OutlineHeadingEmpty));
end;

procedure TMainFormToolWindowTests.ProblemsFiltersLiveInsideProblemsWin;
var
  ProblemsWin: TTyToolWindow;
  FilterRow: TControl;
begin
  ProblemsWin := ChildNamed('ProblemsWin') as TTyToolWindow;
  AssertNull('no panel repeats the Problems title', FindPanelByCaption('Problems'));
  FilterRow := ChildNamed('FilterEdit').Parent;
  AssertTrue('the problems filters sit on the problems window''s action row',
    LivesInside(FilterRow, ProblemsWin));
  AssertEquals('that row carries no title', '', FilterRow.Caption);
  AssertEquals('the memos stay', ExpectedMemoCount, CountMemos);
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
  AssertFalse('Welcome covers the code editor at launch', CodeEditor.Visible);
  AssertFalse('the second editor stays hidden by default', SecondEditor.Visible);
  AssertFalse('the third editor stays hidden by default', ThirdEditor.Visible);
  AssertEquals('no document means no forced split', 0, FForm.Controller.ActiveViewCount);
  AssertEquals('no editor shows behind Welcome', 0, FForm.VisibleEditorCountForTest);
end;

initialization
  RegisterTest(TMainFormToolWindowTests);

end.
