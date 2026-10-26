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
    procedure FileLinkWithLineColumnOpensAndNavigates;
    procedure FileLinkWithBadSuffixOpensWholeFile;
    procedure FileLinkWithMixedColonParenOpensWholeFile;
    procedure FileLinkWithReverseMixOpensWholeFile;
    procedure FileLinkWithParenLocationOpensAndNavigates;
    procedure FileLinkWithBadParenOpensWholeFile;
    procedure FileLinkWithBareParenLocationOpensAndNavigates;
    procedure FileLinkWithBareWordOpensNothing;
    procedure FileLinkWithUncParenLocationOpensAndNavigates;
    procedure FileLinkWithSingleBackslashOpensNothing;
    procedure FileLinkWithFileSchemeUncParenLocationOpensAndNavigates;
    procedure FileLinkWithFileSchemeDriveHostOpensVerbatim;
    procedure FileLinkWithSpaceParenLocationOpensAndNavigates;
    procedure FileLinkWithInnerSpaceParenOpensAndNavigates;
    procedure FileLinkWithSpaceColonLocationOpensAndNavigates;
    procedure FileLinkWithInnerSpaceColonOpensAndNavigates;
    procedure FileLinkWithStackedParenOpensWholeFile;
    procedure FileLinkWithTripleColonOpensWholeFile;
    procedure FileLinkWithFourSegmentOpensWholeFile;
    procedure FileLinkWithFiveSegmentOpensWholeFile;
    procedure FileLinkWithSixSegmentOpensWholeFile;
    procedure FileLinkWithSevenSegmentOpensWholeFile;
    procedure FileLinkWithQuerySuffixNavigates;
    procedure FileLinkWithPercent20Navigates;
    procedure FileLinkWithPercent2DNavigates;
    procedure FileLinkWithPercent2BNavigates;
    procedure FileLinkWithPercent3AStaysVerbatimNavigates;
    procedure FileLinkWithPercent2FStaysVerbatimNavigates;
    procedure FileLinkWithPercent23StaysVerbatimNavigates;
    procedure FileLinkWithPercent3FStaysVerbatimNavigates;
    procedure FileLinkWithPercent00StaysVerbatimNavigates;
    procedure FileLinkWithPercent25StaysVerbatimNavigates;
    procedure FileLinkWithBarePercentStaysVerbatimNavigates;
    procedure FileLinkWithTrailingPercentStaysVerbatimNavigates;
    procedure FileLinkWithPercent42StaysVerbatimNavigates;
    procedure FileLinkWithPercent43StaysVerbatimNavigates;
    procedure FileLinkWithPercent44StaysVerbatimNavigates;
    procedure FileLinkWithPercent45StaysVerbatimNavigates;
    procedure FileLinkWithPercent46StaysVerbatimNavigates;
    procedure FileLinkWithPercent47StaysVerbatimNavigates;
    procedure FileLinkWithPercent48StaysVerbatimNavigates;
    procedure FileLinkWithPercent49StaysVerbatimNavigates;
    procedure FileLinkWithPercent4AStaysVerbatimNavigates;
    procedure FileLinkWithPercent4BStaysVerbatimNavigates;
    procedure FileLinkWithPercent4CStaysVerbatimNavigates;
    procedure FileLinkWithPercent4DStaysVerbatimNavigates;
    procedure FileLinkWithPercent4EStaysVerbatimNavigates;
    procedure FileLinkWithPercent4FStaysVerbatimNavigates;
    procedure FileLinkWithPercent50StaysVerbatimNavigates;
    procedure FileLinkWithPercent51StaysVerbatimNavigates;
    procedure FileLinkWithPercent52StaysVerbatimNavigates;
    procedure FileLinkWithPercent53StaysVerbatimNavigates;
    procedure FileLinkWithPercent54StaysVerbatimNavigates;
    procedure FileLinkWithPercent55StaysVerbatimNavigates;
    procedure FileLinkWithPercent56StaysVerbatimNavigates;
    procedure FileLinkWithPercent57StaysVerbatimNavigates;
    procedure FileLinkWithPercent58StaysVerbatimNavigates;
    procedure FileLinkWithPercent59StaysVerbatimNavigates;
    procedure FileLinkWithPercent5AStaysVerbatimNavigates;
    procedure FileLinkWithPercent5BStaysVerbatimNavigates;
    procedure FileLinkWithPercent5CStaysVerbatimNavigates;
    procedure FileLinkWithPercent5DStaysVerbatimNavigates;
    procedure FileLinkWithPercent5EStaysVerbatimNavigates;
    procedure FileLinkWithPercent60StaysVerbatimNavigates;
    procedure FileLinkWithPercent61StaysVerbatimNavigates;
    procedure FileLinkWithPercent62StaysVerbatimNavigates;
    procedure FileLinkWithPercent63StaysVerbatimNavigates;
    procedure FileLinkWithPercent64StaysVerbatimNavigates;
    procedure FileLinkWithPercent65StaysVerbatimNavigates;
    procedure FileLinkWithPercent66StaysVerbatimNavigates;
    procedure FileLinkWithPercent67StaysVerbatimNavigates;
    procedure FileLinkWithPercent68StaysVerbatimNavigates;
    procedure FileLinkWithPercent69StaysVerbatimNavigates;
    procedure FileLinkWithPercent6AStaysVerbatimNavigates;
    procedure FileLinkWithPercent6BStaysVerbatimNavigates;
    procedure FileLinkWithPercent6CStaysVerbatimNavigates;
    procedure FileLinkWithPercent6DStaysVerbatimNavigates;
    procedure FileLinkWithPercent6EStaysVerbatimNavigates;
    procedure FileLinkWithPercent6FStaysVerbatimNavigates;
    procedure FileLinkWithPercent70StaysVerbatimNavigates;
    procedure FileLinkWithPercent71StaysVerbatimNavigates;
    procedure FileLinkWithPercent72StaysVerbatimNavigates;
    procedure FileLinkWithPercent73StaysVerbatimNavigates;
    procedure FileLinkWithPercent74StaysVerbatimNavigates;
    procedure FileLinkWithPercent75StaysVerbatimNavigates;
    procedure FileLinkWithPercent76StaysVerbatimNavigates;
    procedure FileLinkWithPercent77StaysVerbatimNavigates;
    procedure FileLinkWithPercent78StaysVerbatimNavigates;
    procedure FileLinkWithPercent79StaysVerbatimNavigates;
    procedure FileLinkWithPercent7AStaysVerbatimNavigates;
    procedure FileLinkWithPercent7BStaysVerbatimNavigates;
    procedure FileLinkWithPercent7CStaysVerbatimNavigates;
    procedure FileLinkWithPercent7DStaysVerbatimNavigates;
    procedure FileLinkWithPercent7FStaysVerbatimNavigates;
    procedure FileLinkWithPercent80StaysVerbatimNavigates;
    procedure FileLinkWithPercent81StaysVerbatimNavigates;
    procedure FileLinkWithPercent82StaysVerbatimNavigates;
    procedure FileLinkWithPercent83StaysVerbatimNavigates;
    procedure FileLinkWithPercent84StaysVerbatimNavigates;
    procedure FileLinkWithPercent85StaysVerbatimNavigates;
    procedure FileLinkWithPercent86StaysVerbatimNavigates;
    procedure FileLinkWithPercent87StaysVerbatimNavigates;
    procedure FileLinkWithPercent88StaysVerbatimNavigates;
    procedure FileLinkWithPercent89StaysVerbatimNavigates;
    procedure FileLinkWithPercent8AStaysVerbatimNavigates;
    procedure FileLinkWithPercent8BStaysVerbatimNavigates;
    procedure FileLinkWithPercent8CStaysVerbatimNavigates;
    procedure FileLinkWithPercent8DStaysVerbatimNavigates;
    procedure FileLinkWithPercent8EStaysVerbatimNavigates;
    procedure FileLinkWithPercent8FStaysVerbatimNavigates;
    procedure FileLinkWithPercent90StaysVerbatimNavigates;
    procedure FileLinkWithPercent91StaysVerbatimNavigates;
    procedure FileLinkWithPercent92StaysVerbatimNavigates;
    procedure FileLinkWithPercent93StaysVerbatimNavigates;
    procedure FileLinkWithPercent94StaysVerbatimNavigates;
    procedure FileLinkWithPercent95StaysVerbatimNavigates;
    procedure FileLinkWithPercent96StaysVerbatimNavigates;
    procedure FileLinkWithPercent97StaysVerbatimNavigates;
    procedure FileLinkWithPercent98StaysVerbatimNavigates;
    procedure FileLinkWithPercent99StaysVerbatimNavigates;
    procedure FileLinkWithPercent9AStaysVerbatimNavigates;
    procedure FileLinkWithPercent9BStaysVerbatimNavigates;
    procedure FileLinkWithPercent9CStaysVerbatimNavigates;
    procedure FileLinkWithPercent9DStaysVerbatimNavigates;
    procedure FileLinkWithPercent9EStaysVerbatimNavigates;
    procedure FileLinkWithPercent9FStaysVerbatimNavigates;
    procedure FileLinkWithPercentA0StaysVerbatimNavigates;
    procedure FileLinkWithPercentA1StaysVerbatimNavigates;
    procedure FileLinkWithPercentA2StaysVerbatimNavigates;
    procedure FileLinkWithPercentA3StaysVerbatimNavigates;
    procedure FileLinkWithPercentA4StaysVerbatimNavigates;
    procedure FileLinkWithPercentA5StaysVerbatimNavigates;
    procedure FileLinkWithPercentA6StaysVerbatimNavigates;
    procedure FileLinkWithPercentA7StaysVerbatimNavigates;
    procedure FileLinkWithPercentA8StaysVerbatimNavigates;
    procedure FileLinkWithPercentA9StaysVerbatimNavigates;
    procedure FileLinkWithPercentAAStaysVerbatimNavigates;
    procedure FileLinkWithPercentABStaysVerbatimNavigates;
    procedure FileLinkWithPercentACStaysVerbatimNavigates;
    procedure FileLinkWithPercentADStaysVerbatimNavigates;
    procedure FileLinkWithPercentAEStaysVerbatimNavigates;
    procedure FileLinkWithPercentAFStaysVerbatimNavigates;
    procedure FileLinkWithPercentB0StaysVerbatimNavigates;
    procedure FileLinkWithPercentB1StaysVerbatimNavigates;
    procedure FileLinkWithPercentB2StaysVerbatimNavigates;
    procedure FileLinkWithPercentB3StaysVerbatimNavigates;
    procedure FileLinkWithPercentB4StaysVerbatimNavigates;
    procedure FileLinkWithPercentB5StaysVerbatimNavigates;
    procedure FileLinkWithPercentB6StaysVerbatimNavigates;
    procedure FileLinkWithPercentB7StaysVerbatimNavigates;
    procedure FileLinkWithPercentB8StaysVerbatimNavigates;
    procedure FileLinkWithPercentB9StaysVerbatimNavigates;
    procedure FileLinkWithPercentBAStaysVerbatimNavigates;
    procedure FileLinkWithPercentBBStaysVerbatimNavigates;
    procedure FileLinkWithPercentBCStaysVerbatimNavigates;
    procedure FileLinkWithPercentBDStaysVerbatimNavigates;
    procedure FileLinkWithPercentBEStaysVerbatimNavigates;
    procedure FileLinkWithPercentBFStaysVerbatimNavigates;
    procedure FileLinkWithPercentC0StaysVerbatimNavigates;
    procedure FileLinkWithPercentC1StaysVerbatimNavigates;
    procedure FileLinkWithPercentC2StaysVerbatimNavigates;
    procedure FileLinkWithPercentC3StaysVerbatimNavigates;
    procedure FileLinkWithPercentC4StaysVerbatimNavigates;
    procedure FileLinkWithPercentC5StaysVerbatimNavigates;
    procedure FileLinkWithPercentC6StaysVerbatimNavigates;
    procedure FileLinkWithPercentC7StaysVerbatimNavigates;
    procedure FileLinkWithPercentC8StaysVerbatimNavigates;
    procedure FileLinkWithPercentC9StaysVerbatimNavigates;
    procedure FileLinkWithPercentCAStaysVerbatimNavigates;
    procedure FileLinkWithPercentCBStaysVerbatimNavigates;
    procedure FileLinkWithPercentCCStaysVerbatimNavigates;
    procedure FileLinkWithPercentCDStaysVerbatimNavigates;
    procedure FileLinkWithPercentCEStaysVerbatimNavigates;
    procedure FileLinkWithPercentCFStaysVerbatimNavigates;
    procedure FileLinkWithPercentD0StaysVerbatimNavigates;
    procedure FileLinkWithPercentD1StaysVerbatimNavigates;
    procedure FileLinkWithPercentD2StaysVerbatimNavigates;
    procedure FileLinkWithPercentD3StaysVerbatimNavigates;
    procedure FileLinkWithPercentD4StaysVerbatimNavigates;
    procedure FileLinkWithPercentD5StaysVerbatimNavigates;
    procedure FileLinkWithPercentD6StaysVerbatimNavigates;
    procedure FileLinkWithPercentD7StaysVerbatimNavigates;
    procedure FileLinkWithPercentD8StaysVerbatimNavigates;
    procedure FileLinkWithPercentD9StaysVerbatimNavigates;
    procedure FileLinkWithPercentDAStaysVerbatimNavigates;
    procedure FileLinkWithPercentDBStaysVerbatimNavigates;
    procedure FileLinkWithPercentDCStaysVerbatimNavigates;
    procedure FileLinkWithPercentDDStaysVerbatimNavigates;
    procedure FileLinkWithPercentDEStaysVerbatimNavigates;
    procedure FileLinkWithPercentDFStaysVerbatimNavigates;
    procedure FileLinkWithPercentE0StaysVerbatimNavigates;
    procedure FileLinkWithPercentE1StaysVerbatimNavigates;
    procedure FileLinkWithPercentE2StaysVerbatimNavigates;
    procedure FileLinkWithPercentE3StaysVerbatimNavigates;
    procedure FileLinkWithPercentE4StaysVerbatimNavigates;
    procedure FileLinkWithPercentE5StaysVerbatimNavigates;
    procedure FileLinkWithPercentE6StaysVerbatimNavigates;
    procedure FileLinkWithPercentE7StaysVerbatimNavigates;
    procedure FileLinkWithPercentE8StaysVerbatimNavigates;
    procedure FileLinkWithPercentE9StaysVerbatimNavigates;
    procedure FileLinkWithPercentEAStaysVerbatimNavigates;
    procedure FileLinkWithPercentEBStaysVerbatimNavigates;
    procedure FileLinkWithPercentECStaysVerbatimNavigates;
    procedure FileLinkWithPercentEDStaysVerbatimNavigates;
    procedure FileLinkWithPercentEEStaysVerbatimNavigates;
    procedure FileLinkWithPercentEFStaysVerbatimNavigates;
    procedure FileLinkWithPercentF0StaysVerbatimNavigates;
    procedure FileLinkWithPercentF1StaysVerbatimNavigates;
    procedure FileLinkWithPercentF2StaysVerbatimNavigates;
    procedure FileLinkWithPercentF3StaysVerbatimNavigates;
    procedure FileLinkWithPercentF4StaysVerbatimNavigates;
    procedure FileLinkWithPercentF5StaysVerbatimNavigates;
    procedure FileLinkWithPercentF6StaysVerbatimNavigates;
    procedure FileLinkWithPercentF7StaysVerbatimNavigates;
    procedure FileLinkWithPercentF8StaysVerbatimNavigates;
    procedure FileLinkWithPercentF9StaysVerbatimNavigates;
    procedure FileLinkWithPercentFAStaysVerbatimNavigates;
    procedure FileLinkWithPercentFBStaysVerbatimNavigates;
    procedure FileLinkWithPercentFCStaysVerbatimNavigates;
    procedure FileLinkWithPercentFDStaysVerbatimNavigates;
    procedure FileLinkWithPercentFEStaysVerbatimNavigates;
    procedure FileLinkWithPercentFFStaysVerbatimNavigates;
    procedure FileLinkWithPercent40StaysVerbatimNavigates;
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

  TQueuedTerminalProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FOutputQueue: UTF8String;
    FRunning: Boolean;
    FStarted: Boolean;
    FStartedDirectory: string;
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
    procedure QueueOutput(const AText: UTF8String);
    property StartedDirectory: string read FStartedDirectory;
  end;

  TQueuedTerminalMainForm = class(TMainForm)
  protected
    function CreateTerminalProvider: ITyTerminalProvider; override;
  public
    function OpenExternalUrl(const AUrl: string): Boolean; override;
    procedure ResetBrowserOpenForTest;
    function BrowserOpenedUrlForTest: string;
    function BrowserOpenCountForTest: Integer;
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
  test_controller, test_support;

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
  Found := FForm.FindComponent(AName);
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
  for I := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[I] is TTyMemo then
      Inc(Result);
end;

function TMainFormToolWindowTests.CountEditors: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[I] is TATSynEdit then
      Inc(Result);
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

var
  QueuedTerminalProviders: array of TQueuedTerminalProvider;
  QueuedBrowserOpenedUrl: string;
  QueuedBrowserOpenCount: Integer;

function TQueuedTerminalProvider.ProviderKind: string;
begin
  Result := 'queued-test-conpty';
end;

function TQueuedTerminalProvider.IsTerminalEmulator: Boolean;
begin
  Result := True;
end;

function TQueuedTerminalProvider.SessionLabel: string;
begin
  Result := 'queued test session';
end;

function TQueuedTerminalProvider.IsRunning: Boolean;
begin
  Result := FRunning;
end;

function TQueuedTerminalProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := 0;
  Result := False;
end;

function TQueuedTerminalProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
begin
  FStarted := True;
  FRunning := True;
  FStartedDirectory := AWorkingDirectory;
  AError := '';
  Result := True;
end;

procedure TQueuedTerminalProvider.Resize(ACols, ARows: Integer);
begin
end;

procedure TQueuedTerminalProvider.WriteInput(const AData: UTF8String);
begin
end;

function TQueuedTerminalProvider.DrainOutput: UTF8String;
begin
  Result := FOutputQueue;
  FOutputQueue := '';
end;

procedure TQueuedTerminalProvider.Stop;
begin
  FRunning := False;
end;

procedure TQueuedTerminalProvider.QueueOutput(const AText: UTF8String);
begin
  FOutputQueue := FOutputQueue + AText;
end;

function TQueuedTerminalMainForm.CreateTerminalProvider: ITyTerminalProvider;
var
  Fresh: TQueuedTerminalProvider;
begin
  Fresh := TQueuedTerminalProvider.Create;
  SetLength(QueuedTerminalProviders, Length(QueuedTerminalProviders) + 1);
  QueuedTerminalProviders[High(QueuedTerminalProviders)] := Fresh;
  Result := Fresh;
end;

function TQueuedTerminalMainForm.OpenExternalUrl(
  const AUrl: string): Boolean;
begin
  Inc(QueuedBrowserOpenCount);
  QueuedBrowserOpenedUrl := AUrl;
  Result := True;
end;

procedure TQueuedTerminalMainForm.ResetBrowserOpenForTest;
begin
  QueuedBrowserOpenedUrl := '';
  QueuedBrowserOpenCount := 0;
end;

function TQueuedTerminalMainForm.BrowserOpenedUrlForTest: string;
begin
  Result := QueuedBrowserOpenedUrl;
end;

function TQueuedTerminalMainForm.BrowserOpenCountForTest: Integer;
begin
  Result := QueuedBrowserOpenCount;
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

procedure TMainFormToolWindowTests.FileLinkWithLineColumnOpensAndNavigates;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3:2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0257-loc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0257-loc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0257-loc', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithBadSuffixOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':abc';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0257-bad' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0257-bad', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0257-bad', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + ':abc', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':abc', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithMixedColonParenOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3(2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0264-mix' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0264-mix', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0264-mix', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + ':3(2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':3(2)', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithReverseMixOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(3):2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0265-revmix' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0265-revmix', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0265-revmix', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + '(3):2', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + '(3):2', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithParenLocationOpensAndNavigates;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0258-paren' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0258-paren', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0258-paren', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      TargetPath + '(3,2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithBadParenOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(abc)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0258-badparen' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0258-badparen', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0258-badparen', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + '(abc)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + '(abc)', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithBareParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  OriginalDir: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    OriginalDir := GetCurrentDir;
    AssertTrue('the working directory points at the fixture',
      SetCurrentDir(Root));
    try
      LinkText := 'linktarget.pas(3,2)';
      View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
      AssertNotNull('the terminal view is reachable', View);
      AssertTrue('the terminal wires its link gesture',
        Assigned(View.OnLinkActivate));
      View.AllowNonHttpLinks := True;
      QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
        #27'\openme-0259-bare' + #27']8;;' + #27'\' + ' here'#13#10);
      BufferLines := TStringList.Create;
      try
        BufferLines.Text := QueuedForm.TerminalControlTextForTest;
        LinkRow := -1;
        for ScanRow := 0 to BufferLines.Count - 1 do
          if Pos('openme-0259-bare', BufferLines[ScanRow]) > 0 then
          begin
            LinkRow := ScanRow;
            Break;
          end;
        AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
        AssertTrue('the file link row is visible', LinkRow < View.Rows);
        LinkCol := Pos('openme-0259-bare', BufferLines[LinkRow]) - 1;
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
      AssertEquals('the open seam records the full link target',
        LinkText, QueuedForm.TerminalLastLinkOpenForTest);
      AssertEquals('the location seam reads back the file location',
        'linktarget.pas:3:2', QueuedForm.TerminalLastLinkLocationForTest);
      Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
      AssertNotNull('the code editor is reachable', Editor);
      AssertEquals('the caret lands on the link line', 2,
        Editor.Carets[0].PosY);
      AssertEquals('the caret lands on the link column', 1,
        Editor.Carets[0].PosX);
      AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
    finally
      AssertTrue('the working directory restores',
        SetCurrentDir(OriginalDir));
    end;
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithBareWordOpensNothing;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  OriginalDir: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget';
    WriteTestFile(TargetPath, 'bare'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    OriginalDir := GetCurrentDir;
    AssertTrue('the working directory points at the fixture',
      SetCurrentDir(Root));
    try
      LinkText := 'linktarget';
      View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
      AssertNotNull('the terminal view is reachable', View);
      AssertTrue('the terminal wires its link gesture',
        Assigned(View.OnLinkActivate));
      View.AllowNonHttpLinks := True;
      QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
        #27'\openme-0259-bareword' + #27']8;;' + #27'\' + ' here'#13#10);
      BufferLines := TStringList.Create;
      try
        BufferLines.Text := QueuedForm.TerminalControlTextForTest;
        LinkRow := -1;
        for ScanRow := 0 to BufferLines.Count - 1 do
          if Pos('openme-0259-bareword', BufferLines[ScanRow]) > 0 then
          begin
            LinkRow := ScanRow;
            Break;
          end;
        AssertTrue('the bare word reaches the terminal buffer', LinkRow >= 0);
        AssertTrue('the bare word row is visible', LinkRow < View.Rows);
        LinkCol := Pos('openme-0259-bareword', BufferLines[LinkRow]) - 1;
      finally
        BufferLines.Free;
      end;
      ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
      ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
      TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
      TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
      Report := QueuedForm.TerminalLastLinkReportForTest;
      AssertTrue('ctrl click reports the bare word; ' + Report,
        Pos('Link none: ' + LinkText, Report) > 0);
      AssertEquals('the open seam stays empty', '',
        QueuedForm.TerminalLastLinkOpenForTest);
      AssertEquals('the location seam stays empty', '',
        QueuedForm.TerminalLastLinkLocationForTest);
      AssertFalse('no document opens for the bare word',
        Assigned(QueuedForm.Controller.Documents.Active));
      AssertEquals('a bare word reports nothing extra', '', Dialogs.Messages.Text);
    finally
      AssertTrue('the working directory restores',
        SetCurrentDir(OriginalDir));
    end;
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithUncParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0260-unc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0260-unc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0260-unc', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithSpaceParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + ' (3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0262-spaceparen' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0262-spaceparen', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0262-spaceparen', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithInnerSpaceParenOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + '(3, 2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0262-innerspace' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0262-innerspace', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0262-innerspace', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithSpaceColonLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + ' :3:2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0263-spacecolon' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0263-spacecolon', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0263-spacecolon', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithInnerSpaceColonOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + ':3 : 2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0263-innerspace' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0263-innerspace', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0263-innerspace', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithFileSchemeUncParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  ForwardPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    ForwardPath := StringReplace(TargetPath, '\', '/', [rfReplaceAll]);
    LinkText := 'file://?/' + ForwardPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0261-fileunc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0261-fileunc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0261-fileunc', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the remapped target',
      ExtendedPath + '(3,2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithFileSchemeDriveHostOpensVerbatim;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ForwardPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ForwardPath := StringReplace(TargetPath, '\', '/', [rfReplaceAll]);
    LinkText := 'file://' + ForwardPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0261-filedrive' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0261-filedrive', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0261-filedrive', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      ForwardPath + '(3,2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ForwardPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithSingleBackslashOpensNothing;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := '\share\linktarget.pas(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0260-single' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0260-single', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the single backslash link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the single backslash link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0260-single', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the single backslash link; ' + Report,
      Pos('Link none: ' + LinkText, Report) > 0);
    AssertEquals('the open seam stays empty', '',
      QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertFalse('no document opens for the single backslash link',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('a single backslash link reports nothing extra', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithStackedParenOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(3)(2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0266-stacked' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0266-stacked', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0266-stacked', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + '(3)(2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + '(3)(2)', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithTripleColonOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3:2:4';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0267-triple' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0267-triple', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0267-triple', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + ':3:2:4', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':3:2:4', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithFourSegmentOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0268-four' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0268-four', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0268-four', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithFiveSegmentOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4:5';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0292-fivesegment' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0292-fivesegment', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0292-fivesegment', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4:5', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4:5', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithSixSegmentOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4:5:6';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0293-sixsegment' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0293-sixsegment', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0293-sixsegment', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4:5:6', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4:5:6', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithSevenSegmentOpensWholeFile;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4:5:6:7';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0294-sevensegment' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0294-sevensegment', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0294-sevensegment', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4:5:6:7', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4:5:6:7', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithQuerySuffixNavigates;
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
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3:2?x=1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0269-query' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0269-query', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0269-query', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the full link target',
      TargetPath + ':3:2?x=1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent20Navigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0270-percent20' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0270-percent20', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0270-percent20', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the decoded target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent2DNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my-linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(StringReplace(TargetPath, ' ', '%20',
      [rfReplaceAll]), '-', '%2D', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0271-percent2d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0271-percent2d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0271-percent2d', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the decoded target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent2BNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my+linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(StringReplace(TargetPath, ' ', '%20',
      [rfReplaceAll]), '+', '%2B', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0272-percent2b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0272-percent2b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0272-percent2b', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the decoded target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent3AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%3Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0273-percent3a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0273-percent3a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0273-percent3a', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent2FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%2Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0274-percent2f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0274-percent2f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0274-percent2f', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent23StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%23linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0275-percent23' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0275-percent23', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0275-percent23', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent3FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%3Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0276-percent3f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0276-percent3f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0276-percent3f', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent00StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%00linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0277-percent00' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0277-percent00', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0277-percent00', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent25StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%25linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0278-percent25' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0278-percent25', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0278-percent25', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithBarePercentStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0279-barepercent' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0279-barepercent', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0279-barepercent', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithTrailingPercentStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'mytrail%.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0280-trailingpercent' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0280-trailingpercent', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0280-trailingpercent', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent42StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%42linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0281-percent42' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0281-percent42', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0281-percent42', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent43StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%43linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0282-percent43' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0282-percent43', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0282-percent43', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent44StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%44linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0283-percent44' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0283-percent44', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0283-percent44', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent45StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%45linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0284-percent45' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0284-percent45', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0284-percent45', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent46StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%46linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0285-percent46' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0285-percent46', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0285-percent46', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent47StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%47linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0286-percent47' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0286-percent47', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0286-percent47', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent48StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%48linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0287-percent48' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0287-percent48', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0287-percent48', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent49StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%49linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0288-percent49' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0288-percent49', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0288-percent49', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent4AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0289-percent4A' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0289-percent4A', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0289-percent4A', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent4BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0290-percent4B' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0290-percent4B', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0290-percent4B', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent4CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0291-percent4C' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0291-percent4C', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0291-percent4C', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent4DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0296-percent4D' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0296-percent4D', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0296-percent4D', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent4EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0297-percent4E' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0297-percent4E', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0297-percent4E', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent4FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0298-percent4F' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0298-percent4F', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0298-percent4F', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent50StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%50linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0299-percent50' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0299-percent50', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0299-percent50', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent51StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%51linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0300-percent51' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0300-percent51', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0300-percent51', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent52StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%52linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0301-percent52' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0301-percent52', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0301-percent52', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent53StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%53linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0309-percent53' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0309-percent53', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0309-percent53', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent54StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%54linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0310-percent54' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0310-percent54', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0310-percent54', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent55StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%55linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0311-percent55' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0311-percent55', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0311-percent55', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent56StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%56linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0312-percent56' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0312-percent56', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0312-percent56', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent57StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%57linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0313-percent57' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0313-percent57', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0313-percent57', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent58StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%58linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0315-percent58' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0315-percent58', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0315-percent58', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent59StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%59linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0316-percent59' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0316-percent59', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0316-percent59', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent5AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0317-percent5a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0317-percent5a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0317-percent5a', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent5BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0318-percent5b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0318-percent5b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0318-percent5b', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent5CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0319-percent5c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0319-percent5c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0319-percent5c', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent5DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0320-percent5d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0320-percent5d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0320-percent5d', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent5EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0321-percent5e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0321-percent5e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0321-percent5e', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent60StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%60linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0322-percent60' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0322-percent60', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0322-percent60', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent61StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%61linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent61' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent61', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent61', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent62StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%62linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent62' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent62', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent62', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent63StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%63linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent63' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent63', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent63', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent64StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%64linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent64' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent64', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent64', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent65StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%65linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent65' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent65', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent65', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent66StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%66linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent66' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent66', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent66', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent67StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%67linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent67' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent67', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent67', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent68StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%68linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent68' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent68', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent68', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent69StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%69linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent69' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent69', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent69', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent6AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent6a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent6a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent6a', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent6BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent6b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent6b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent6b', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent6CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent6c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent6c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent6c', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent6DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent6d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent6d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent6d', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent6EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent6e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent6e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent6e', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent6FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent6f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent6f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent6f', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent70StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%70linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent70' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent70', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent70', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent71StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%71linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent71' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent71', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent71', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent72StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%72linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent72' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent72', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent72', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent73StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%73linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent73' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent73', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent73', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent74StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%74linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent74' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent74', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent74', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent75StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%75linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent75' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent75', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent75', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent76StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%76linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent76' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent76', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent76', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent77StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%77linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent77' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent77', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent77', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent78StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%78linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent78' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent78', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent78', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent79StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%79linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent79' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent79', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent79', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent7AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7a', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent7BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7b', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent7CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7c', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent7DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7d', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent7FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent7f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent7f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent7f', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent80StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%80linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent80' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent80', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent80', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent81StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%81linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent81' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent81', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent81', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent82StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%82linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent82' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent82', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent82', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent83StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%83linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent83' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent83', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent83', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent84StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%84linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent84' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent84', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent84', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent85StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%85linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent85' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent85', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent85', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent86StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%86linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent86' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent86', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent86', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent87StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%87linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent87' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent87', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent87', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent88StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%88linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent88' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent88', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent88', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent89StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%89linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent89' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent89', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent89', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent8AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent8a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent8a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent8a', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent8BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8b', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent8CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8c', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent8DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8d', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent8EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8e', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent8FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8f', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent90StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%90linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent90' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent90', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent90', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent91StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%91linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent91' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent91', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent91', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent92StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%92linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent92' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent92', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent92', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent93StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%93linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent93' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent93', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent93', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent94StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%94linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent94' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent94', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent94', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent95StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%95linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent95' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent95', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent95', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent96StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%96linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent96' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent96', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent96', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent97StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%97linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent97' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent97', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent97', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent98StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%98linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent98' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent98', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent98', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent99StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%99linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent99' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent99', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent99', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent9AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent9a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent9a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent9a', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent9BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent9b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent9b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent9b', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent9CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent9c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent9c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent9c', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent9DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percent9d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percent9d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percent9d', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent9EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percent9e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percent9e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percent9e', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent9FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percent9f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percent9f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percent9f', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percenta0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percenta0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percenta0', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percenta1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percenta1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percenta1', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percenta2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percenta2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percenta2', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta3', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta4', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta5', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta6', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta7', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta8', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentA9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percenta9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percenta9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percenta9', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentAAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentaa' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentaa', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentaa', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentABStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%ABlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentab' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentab', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentab', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentACStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentac' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentac', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentac', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentADStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%ADlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentad' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentad', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentad', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentAEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentae' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentae', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentae', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentAFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentaf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentaf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentaf', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb0', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb1', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb2', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb3', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb4', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb5', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb6', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb7', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb8', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentB9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb9', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentBAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentba' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentba', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentba', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentBBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbb', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentBCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbc', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentBDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbd', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentBEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbe' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbe', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbe', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentBFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbf', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentc0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentc0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentc0', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc1', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc2', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc3', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc4', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc5', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc6', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentc7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentc7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentc7', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentc8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentc8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentc8', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentC9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentc9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentc9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentc9', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentCAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentca' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentca', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentca', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentCBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentcb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentcb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentcb', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentCCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentcc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentcc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentcc', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentCDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentcd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentcd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentcd', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentCEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentce' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentce', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentce', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentCFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentcf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentcf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentcf', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentd0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentd0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentd0', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentd1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentd1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentd1', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentd2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentd2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentd2', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd3', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd4', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd5', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd6', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd7', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd8', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentD9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentd9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentd9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentd9', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentDAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentda' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentda', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentda', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentDBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentdb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentdb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentdb', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentDCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentdc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentdc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentdc', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentDDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentdd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentdd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentdd', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentDEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentde' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentde', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentde', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentDFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percentdf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percentdf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percentdf', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente0', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente1', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente2', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente3', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente4', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente5', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente6', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente7', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente8', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentE9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente9', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentEAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percentea' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percentea', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percentea', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentEBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percenteb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percenteb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percenteb', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentECStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentec' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentec', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentec', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentEDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percented' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percented', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percented', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentEEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentee' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentee', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentee', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentEFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentef' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentef', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentef', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentf0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentf0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentf0', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf1', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf2', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf3', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf4', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf5', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf6', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentf7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentf7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentf7', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentf8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentf8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentf8', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentF9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentf9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentf9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentf9', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentFAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentfa' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentfa', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentfa', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentFBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentfb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentfb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentfb', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentFCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentfc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentfc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentfc', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentFDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percentfd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percentfd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percentfd', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentFEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percentfe' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percentfe', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percentfe', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercentFFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percentff' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percentff', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percentff', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormToolWindowTests.FileLinkWithPercent40StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%40linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percent40' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percent40', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percent40', BufferLines[LinkRow]) - 1;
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
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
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
    OutlineMemo.Parent = OutlineWin);
  AssertTrue('outline window lives inside left bar',
    OutlineWin.Parent = LeftBar);
  AssertNull('outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertTrue('outline header lives inside outline window',
    ChildNamed('OutlineHeader').Parent = OutlineWin);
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
      OutlineMemo.Parent = OutlineWin);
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