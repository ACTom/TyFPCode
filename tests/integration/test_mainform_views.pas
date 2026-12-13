unit test_mainform_views;

{$mode objfpc}{$H+}

interface

uses
  Windows, tyControls.TabSet,
  tyControls.Edit, tyControls.AdvancedListBox, tyControls.ListView,
  Classes, SysUtils, Controls, StdCtrls, Menus, fpcunit, testregistry,
  ATSynEdit, tyControls.Button, tyControls.Memo, tyControls.PageControl,
  tyfpcode.core.process, tyfpcode.core.settings, tyfpcode.app.controller,
  tyfpcode.mainform,
  tyfpcode.design.protocol,
  tyfpcode.term.task, tyfpcode.term.tools, tyfpcode.term.variables,
  tyfpcode.ui.layout,
  tyfpcode.vcs.registry, tyfpcode.vcs.snapshot,
  test_controller, test_support, test_mainform_support, tyControls.ToolWindows,
  tyControls.TreeView, tyControls.Empty, tyControls.Splitter,
  tyControls.Menu, tyControls.DropButtons, tyControls.GlyphButtons,
  tyfpcode.ui.tasksframe, Forms;

type
  TTyControlAccess = class(TControl);

  TMainFormViewsTests = class(TTestCase)
  private
    FDesignProcesses: TFakeProcessFactory;
    FDesignProcessesRef: ITyProcessFactory;
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    FSnapshot: TTyRepositorySnapshot;
    function ChildNamed(const AName: string): TControl;
    function CountControls(AClass: TClass): Integer;
    function DemoSnapshot: TTyRepositorySnapshot;
    function DesignMemoText: string;
    function GitExecutable: string;
    function LastDesignCorrelation(AIndex: Integer): Int64;
    function WriteFormFixture(const ADirectory,
      ABase: string): string;
    procedure AnswerDesignRequest(ACorrelation, ADesign,
      AFrame: Int64; const APayload: string);
    procedure DriveDesignToReady;
    procedure InstallDesignHost;
    function DesignCreatedLfm(const ABase: string): string;
    procedure DesignAnswerMutate(ACorrelation, ADesign, AFrame: Int64;
      const APayload: string);
    procedure DesignAnswerMissing(ACorrelation: Int64;
      const APayload: string);
    procedure DesignAnswerScene(ADesign, AFrame: Int64;
      const APayload: string);
    function ShelfHostName(AIndex: Integer): string;
    function ShelfPageId(AIndex: Integer): string;
    function SourceTreeText: string;
    function VisibleShelfHostCount: Integer;
    function VisibleShelfHostName: string;
    procedure RestoreUserSettings;
    procedure RunFixtureGit(const ADirectory: string;
      const AArguments: array of string);
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheWorkbenchCountsEveryNewSurfaceByClass;
    procedure TheWorkbenchStillConstructsExactlyOneCodeEditor;
    procedure CodeViewsHideUnprintedMarks;
    procedure BarsContainEveryCaption;
    procedure PollRefreshesEveryViewWithoutStealingFocus;
    procedure PollRefreshesCreationAndHelpWithoutStealingFocus;
    procedure PollAppliesACompletedRefreshOnALaterTick;
    procedure DeployPickerRoutesItsTarget;
    procedure MergeResultEditReachesItsSession;
    procedure MergeResultEditWithTheSameLengthRefreshes;
    procedure TasksButtonsLeaveAnEmptyNameAlone;
    procedure TasksRerunItemIsWired;
    procedure TasksRerunWithEmptyNameStartsNoRun;
    procedure TasksRerunWithoutRecordRefusesWithZeroSpawns;
    procedure TasksHistoryItemIsWired;
    procedure TasksHistoryWithEmptyHistoryRendersEmptyState;
    procedure TasksOutputItemIsWired;
    procedure TasksOutputWithEmptyNameStartsNoRun;
    procedure TasksOutputWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksNavigateItemIsWired;
    procedure TasksNavigateWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksNavigateWithKnownRunOpensStagedFileWithZeroSpawns;
    procedure TasksTrustItemIsWired;
    procedure TasksTrustWithEmptyNameStartsNoRun;
    procedure TasksTrustWithKnownNameRendersGrantWithZeroSpawns;
    procedure TasksTrustWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksPreviewItemIsWired;
    procedure TasksPreviewWithEmptyNameStartsNoRun;
    procedure TasksPreviewWithKnownNameRendersPreviewWithZeroSpawns;
    procedure TasksPreviewWithKnownNameRendersValuesWithZeroSpawns;
    procedure TasksPreviewWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksConfigureItemIsWired;
    procedure TasksConfigureWithEmptyNameStartsNoRun;
    procedure TasksConfigureWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersDefinitionWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersMatchersWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersReadinessWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersInputsWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersTerminalWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersAutoRunWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersOnOpenWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersOnSaveWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersOnSaveBehaviorWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersEnvironmentWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersTargetWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersDependsWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersProvenanceWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersDescriptionWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersContextWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersTypeWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersDependencyOrderWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersPresentationWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersCancellationWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersRestartWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersResourcesWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersGroupWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersBackgroundWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersLabelWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersIdWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersCloseWithZeroSpawns;
    procedure TasksConfigureWithKnownNameRendersDetachedWithZeroSpawns;
    procedure TasksHooksItemIsWired;
    procedure TasksHooksWithNoHooksListsNoneWithZeroSpawns;
    procedure TasksHooksWithKnownHooksRendersRowsWithZeroSpawns;
    procedure TasksToolsItemIsWired;
    procedure TasksToolsWithNoToolsListsNoneWithZeroSpawns;
    procedure TasksToolsWithKnownToolsRendersRowsWithZeroSpawns;
    procedure TasksGroupsItemIsWired;
    procedure TasksGroupWithEmptyNameListsGroupsWithZeroSpawns;
    procedure TasksGroupWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksRunToolMenuIsWired;
    procedure TasksRunToolWithEmptyNameStartsNoRun;
    procedure TasksRunToolWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksIsAListWithDetails;
    procedure NoTasksShowsTheEmptyState;
    procedure RunFromTheMenuRunsTheSelectedTask;
    procedure SelectingATaskShowsItsDefinition;
    procedure ARightPressSelectsTheTaskUnderIt;
    procedure GroupMenuShowsTheGroupOfThePickedTask;
    procedure RunToolMenuRunsTheDeclaredTool;
    procedure ReloadTasksReadsTheTasksFileAgain;
    procedure ReloadingAwayThePickedTaskClearsThePick;
    procedure APolledRefreshKeepsThePickedTaskSelected;
    procedure StopFromTheMenuStopsOnlyThePickedTask;
    procedure ShelfShowsExactlyOneBottomHost;
    procedure ShelfTabsShowEachHost;
    procedure ShelfCollapseHidesAllHostsAndRestores;
    procedure LeftSidebarCollapseHidesHostAndSplitter;
    procedure RightSidebarCollapseHidesBothHosts;
    procedure AllFourSidebarCombinationsLeaveCodeHostWithRemainder;
    procedure TitlebarMenuLeavesDragSpace;
    procedure DesignViewShowsMatchingRevisionsBesideCode;
    procedure DesignViewKillRecoversWithLfmUnchanged;
    procedure DesignCreateCommitsNewButtonAndWritesLfm;
    procedure DesignMovePlusUndoRestoresExactBytes;
    procedure DesignStaleCommitRefusesByName;
    procedure DesignInvalidLfmDisablesMutatingCommands;
    procedure DesignCreateEventCommitsPascalPlusLfmAndNavigates;
    procedure DesignStaleEventRefusesWithNothingWritten;
    procedure DesignRenameSwapsBothFilesAndUndoesBoth;
    procedure DesignMissingClassRendersUnresolvedWithMutationDisabled;
    procedure ResolvingGenerationReopensMissingFormReady;
    procedure SafeModeRendersMinimalKeyWithFailingClassAndLog;
    procedure DesignStructureTextNamesTheButton;
    procedure DebugStopRendersLocationPlusStackPlusLocals;
    procedure DebugLateEpochNeverRepaints;
    procedure DebugConsoleEvaluationWithCallsRefuses;
    procedure TestDebugLinkKeepsRunningTestWhileStopped;
    procedure TestRunRendersGroupedResults;
    procedure TestFilterNarrowsByState;
    procedure TestStaleMarksAfterEdit;
    procedure DiagSummaryRendersFunctionsPlusHotPath;
    procedure DiagLeakRendersGroupPlusSourceSpan;
    procedure DiagLostEventsRenderVisibly;
    procedure ExtListRendersPhase;
    procedure ExtRemoteRendersTextPlusCommand;
    procedure ExtCrashedRendersUnavailable;
    procedure SdkScaffoldRendersPlanRows;
    procedure SdkBindingsRenderUnitPreview;
    procedure SdkDevRootsRenderUnderRoot;
    procedure SdkTraceRendersRedacted;
    procedure SdkContractRendersVerdicts;
    procedure OpsActivationRendersAtomicRows;
    procedure OpsBindingRendersExplicitToolchain;
    procedure OpsRoutingRendersOwner;
    procedure OpsCliRendersJsonPlusHuman;
    procedure OpsBundleRendersRedactedManifest;
    procedure OpsIntentRendersOperands;
    procedure OpsStagesRenderVerdicts;
    procedure OpsShutdownRendersSummary;
    procedure OpsLocaleRendersFallbackVisibly;
    procedure OpsGatesRenderVerdicts;
    procedure OpsBudgetsRenderThresholds;
    procedure OpsLicenseRendersConclusion;
  end;

implementation


function TMainFormViewsTests.ChildNamed(const AName: string): TControl;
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

function TMainFormViewsTests.CountControls(AClass: TClass): Integer;
begin
  Result := CountOwnedComponents(FForm, TComponentClass(AClass));
end;

function TMainFormViewsTests.DemoSnapshot: TTyRepositorySnapshot;
var
  EmptyConflicts: TTyConflictStageArray;
  EmptyDiffs: TTyDiffFileArray;
  Paths: TTyPathStateArray;
begin
  SetLength(Paths, 1);
  Paths[0] := Default(TTyPathState);
  Paths[0].Path := 'edited.txt';
  Paths[0].IndexCode := ' ';
  Paths[0].WorkTreeCode := 'M';
  Paths[0].Unstaged := True;
  SetLength(EmptyDiffs, 0);
  SetLength(EmptyConflicts, 0);
  Result := TTyRepositorySnapshot.Create('D:\fake-repo', '', 'abc123',
    'main', False, 'idx-1', 'scan-1', Paths, EmptyDiffs, EmptyDiffs, 2, 1,
    '', EmptyConflicts, Now);
end;

procedure TMainFormViewsTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormViewsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  if Assigned(FForm) then
    FForm.NoteSourceSnapshot(nil);
  FForm.Free;
  FForm := nil;
  FDesignProcessesRef := nil;
  FDesignProcesses := nil;
  if Assigned(FSnapshot) then
    FSnapshot.Free;
  FSnapshot := nil;
  RestoreUserSettings;
  if FRoot <> '' then
  begin
    Removed := RemoveTestTree(FRoot,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
    FRoot := '';
    AssertTrue('the views test tree is removed: ' + FailedPath,
      Removed);
  end;
  inherited TearDown;
end;

function TMainFormViewsTests.GitExecutable: string;
begin
  Result := FileSearch(GitDefaultExecutable,
    SysUtils.GetEnvironmentVariable('PATH'));
end;

procedure TMainFormViewsTests.RunFixtureGit(const ADirectory: string;
  const AArguments: array of string);
var
  Deadline: QWord;
  Full: TProcessArguments;
  I: Integer;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  SetLength(Full, Length(AArguments) + 8);
  Full[0] := '-c';
  Full[1] := 'core.autocrlf=false';
  Full[2] := '-c';
  Full[3] := 'user.email=tyfpcode@example.invalid';
  Full[4] := '-c';
  Full[5] := 'user.name=TyFPCode Fixture';
  Full[6] := '-c';
  Full[7] := 'commit.gpgsign=false';
  for I := 0 to High(AArguments) do
    Full[8 + I] := AArguments[I];
  Spec.Executable := GitExecutable;
  Spec.Arguments := Full;
  Spec.WorkingDirectory := ADirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(Spec);
    Deadline := GetTickCount64 + QWord(15000);
    while Session.Running do
    begin
      Session.Poll;
      if Session.Running then
      begin
        if GetTickCount64 >= Deadline then
          Fail('the fixture git command timed out in ' + ADirectory);
        Sleep(5);
      end;
    end;
    Session.Poll;
    AssertEquals('the fixture git command succeeds in ' + ADirectory,
      0, Session.ExitCode);
  finally
    Session.Free;
  end;
end;

procedure TMainFormViewsTests.TheWorkbenchCountsEveryNewSurfaceByClass;
var
  NamedEdits: Integer;

  procedure CountNamedEdits(AOwner: TComponent);
  var
    Index: Integer;
  begin
    for Index := 0 to AOwner.ComponentCount - 1 do
    begin
      if (AOwner.Components[Index] is TTyEdit) and
        (AOwner.Components[Index].Name <> '') then
        Inc(NamedEdits);
      if AOwner.Components[Index] is TFrame then
        CountNamedEdits(AOwner.Components[Index]);
    end;
  end;

begin
  NamedEdits := 0;
  CountNamedEdits(FForm);
  AssertEquals('the workbench constructs three ATSynEdit code views', 3,
    CountControls(TATSynEdit));
  AssertEquals('the views still written as text are TyControls memos',
    ExpectedMemoCount, CountControls(TTyMemo));
  AssertEquals('find, workspace search, rename, terminal rename, ' +
    'deploy target name, deploy destination, quick pick query, the ' +
    'problems filter and the new item target folder are edits; a combo ' +
    'box''s own inner edit is unnamed and not counted', 9, NamedEdits);
  AssertTrue('the operations and keybindings list in the quick pick''s ' +
    'list view', ChildNamed('ResultsList') is TTyListView);
  AssertTrue('the notifications list is an advanced list box',
    ChildNamed('NotificationsList') is TTyAdvancedListBox);
  AssertTrue('the quick pick query is an edit',
    FindOwnedComponent(ChildNamed('QuickPickFrame'), 'QueryEdit') is TTyEdit);
  AssertTrue('the tasks are a TyControls list view',
    ChildNamed('TasksList') is TTyListView);
  AssertTrue('the task details are a TyControls tree',
    ChildNamed('TaskDetails') is TTyTreeView);
  AssertTrue('the tasks have an empty state',
    ChildNamed('TasksEmpty') is TTyEmpty);
  AssertTrue('the task menu is a themed popup menu',
    FForm.TaskMenuItemForTest('RunItem').GetParentMenu is TTyPopupMenu);
  AssertNull('the task name edit is gone',
    FindOwnedComponent(FForm, 'TasksNameEdit'));
  AssertNull('the tasks memo is gone',
    FindOwnedComponent(FForm, 'TasksMemo'));
  AssertTrue('the terminal rename is an edit',
    ChildNamed('TerminalRenameEdit') is TTyEdit);
  AssertTrue('the task run sits on the caption row',
    ChildNamed('RunButton') is TTySpeedButton);
  AssertTrue('the task stop sits on the caption row',
    ChildNamed('StopButton') is TTySpeedButton);
  AssertTrue('the task more menu sits on the caption row',
    ChildNamed('MoreButton') is TTyMenuButton);
  AssertTrue('the source control changes are a TyControls tree',
    ChildNamed('ChangesTree') is TTyTreeView);
  AssertTrue('the merge transcript is a TyControls memo',
    ChildNamed('MergeMemo') is TTyMemo);
  AssertTrue('the merge result is a TyControls memo',
    ChildNamed('MergeResultMemo') is TTyMemo);
  AssertTrue('the deploy target name is an edit',
    ChildNamed('TargetNameEdit') is TTyEdit);
  AssertTrue('the deploy destination is an edit',
    ChildNamed('DestinationEdit') is TTyEdit);
  AssertTrue('the API explorer is a TyControls memo',
    ChildNamed('ExplorerMemo') is TTyMemo);
  AssertTrue('the second code view keeps its own name',
    Assigned(ChildNamed('SecondEditor')));
  AssertTrue('the third code view keeps its own name',
    Assigned(ChildNamed('ThirdEditor')));
end;

procedure TMainFormViewsTests.PollRefreshesCreationAndHelpWithoutStealingFocus;
var
  ActiveBefore: TControl;
  ExplorerText: string;
begin
  ActiveBefore := FForm.ActiveControl;
  FForm.Poll;
  ExplorerText := (ChildNamed('ExplorerMemo') as TTyMemo).Lines.Text;
  AssertTrue('the explorer memo explains its empty state',
    Pos('No symbol graph is loaded', ExplorerText) > 0);
  FForm.Poll;
  AssertEquals('an idle poll rewrites no explorer row', ExplorerText,
    (ChildNamed('ExplorerMemo') as TTyMemo).Lines.Text);
  AssertTrue('a creation refresh never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormViewsTests.TheWorkbenchStillConstructsExactlyOneCodeEditor;
var
  FailedPath: string;
  SplitPath: string;
  SplitRoot: string;
begin
  AssertEquals('the workbench constructs three ATSynEdit code views', 3,
    CountControls(TATSynEdit));
  SplitRoot := CreateTestDirectory('tyfpcode-views-split-');
  try
    SplitPath := IncludeTrailingPathDelimiter(SplitRoot) + 'split.pas';
    WriteTestFile(SplitPath, 'unit split;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the fixture opens', FForm.OpenDocument(SplitPath));
    FForm.Poll;
    AssertEquals('opening keeps a single live view', 1,
      FForm.Controller.ActiveViewCount);
  finally
    AssertTrue('the split fixture tree is removed: ' + SplitPath,
      RemoveTestTree(SplitRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TMainFormViewsTests.CodeViewsHideUnprintedMarks;
begin
  AssertFalse('the first code view paints no unprinted marks',
    (ChildNamed('CodeEditor') as TATSynEdit).OptUnprintedVisible);
  AssertFalse('the second code view paints no unprinted marks',
    (ChildNamed('SecondEditor') as TATSynEdit).OptUnprintedVisible);
  AssertFalse('the third code view paints no unprinted marks',
    (ChildNamed('ThirdEditor') as TATSynEdit).OptUnprintedVisible);
end;

procedure TMainFormViewsTests.BarsContainEveryCaption;
var
  DocumentPages: TTyTabSet;
  TerminalPages: TTyPageControl;
begin
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  TerminalPages := ChildNamed('TerminalPages') as TTyPageControl;
  AssertTrue('the document tabs are a page control',
    Assigned(DocumentPages));
  AssertTrue('the document tabs close', DocumentPages.TabsClosable);
  AssertTrue('the document tabs veto',
    Assigned(DocumentPages.OnChange));
  AssertTrue('the document tabs reorder',
    Assigned(DocumentPages.OnReorder));
  AssertTrue('the terminal tabs are a page control',
    Assigned(TerminalPages));
  AssertTrue('the terminal tabs close', TerminalPages.TabsClosable);
  AssertNull('the shelf button row is gone',
    FForm.FindComponent('ShelfBar'));
  AssertNull('the document button strip is gone',
    FForm.FindComponent('DocumentStrip'));
end;

procedure TMainFormViewsTests.PollRefreshesEveryViewWithoutStealingFocus;
var
  ActiveBefore: TControl;
  MergeText, SourceText, TasksText: string;
begin
  FSnapshot := DemoSnapshot;
  FForm.NoteSourceSnapshot(FSnapshot);
  ActiveBefore := FForm.ActiveControl;
  FForm.Poll;
  SourceText := SourceTreeText;
  AssertTrue('the polled snapshot reaches the source control tree',
    Pos('edited.txt', SourceText) > 0);
  TasksText := FForm.TasksDetailsTextForTest;
  AssertTrue('the tasks list explains its empty state',
    (ChildNamed('TasksEmpty') as TTyEmpty).Visible);
  MergeText := (ChildNamed('MergeMemo') as TTyMemo).Lines.Text;
  AssertTrue('the merge memo explains its empty state',
    Pos('No conflict is open', MergeText) > 0);
  FForm.Poll;
  AssertEquals('an idle poll rewrites no source control row', SourceText,
    SourceTreeText);
  AssertEquals('an idle poll rewrites no tasks row', TasksText,
    FForm.TasksDetailsTextForTest);
  AssertEquals('an idle poll adds no task row', 0, Length(FForm.TaskRowsForTest));
  AssertEquals('an idle poll rewrites no merge row', MergeText,
    (ChildNamed('MergeMemo') as TTyMemo).Lines.Text);
  AssertTrue('a snapshot refresh never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormViewsTests.PollAppliesACompletedRefreshOnALaterTick;
var
  ActiveBefore: TControl;
  Guard: Integer;
  MemoText: string;
  SourcePath: string;
begin
  AssertTrue('git.exe is required for the refresh suite',
    GitExecutable <> '');
  FRoot := CreateTestDirectory('tyfpcode views refresh ');
  SourcePath := IncludeTrailingPathDelimiter(FRoot) + 'work.pas';
  WriteTestFile(SourcePath,
    'unit work;'#10'interface'#10'implementation'#10'end.'#10);
  RunFixtureGit(FRoot, ['init', '-b', 'main']);
  RunFixtureGit(FRoot, ['config', 'user.email',
    'tyfpcode@example.invalid']);
  RunFixtureGit(FRoot, ['config', 'user.name', 'TyFPCode Fixture']);
  RunFixtureGit(FRoot, ['config', 'commit.gpgsign', 'false']);
  RunFixtureGit(FRoot, ['config', 'core.autocrlf', 'false']);
  RunFixtureGit(FRoot, ['add', '-A']);
  RunFixtureGit(FRoot, ['commit', '-m', 'baseline']);
  WriteTestFile(SourcePath,
    'unit work;'#10'interface'#10'implementation'#10'{edit}'#10'end.'#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  ActiveBefore := FForm.ActiveControl;
  FForm.Poll;
  MemoText := SourceTreeText;
  AssertTrue('the first tick renders the empty state without waiting',
    Pos('No repository is open', MemoText) > 0);
  Guard := 0;
  while Pos('work.pas', MemoText) = 0 do
  begin
    if Guard >= 400 then
      Fail('the background refresh never reaches the tree');
    Inc(Guard);
    Sleep(20);
    FForm.Poll;
    MemoText := SourceTreeText;
  end;
  AssertTrue('the completed refresh lists the worktree file',
    Pos('work.pas', MemoText) > 0);
  AssertTrue('a background refresh never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormViewsTests.DeployPickerRoutesItsTarget;
begin
  FForm.FilterCommandCenter('deploy');
  FForm.InvokeQuickPickItemForTest('workbench.deploy');
  (ChildNamed('TargetNameEdit') as TTyEdit).Text := 'lab';
  (ChildNamed('DestinationEdit') as TTyEdit).Text := 'deployed';
  TTyControlAccess(FindOwnedComponent(
    FindOwnedComponent(FForm, 'DeployFlowFrame'), 'NextButton') as
    TControl).Click;
  AssertEquals('the flow routes its target name', 'lab',
    FForm.Controller.DeployTarget.Name);
  AssertEquals('and its destination', 'deployed',
    FForm.Controller.DeployTarget.DestinationDirectory);
  AssertTrue('the status names the picked target',
    Pos('Deploy: lab', FForm.Controller.StatusText) > 0);
end;

procedure TMainFormViewsTests.MergeResultEditReachesItsSession;
var
  ErrorText: string;
begin
  FSnapshot := DemoSnapshot;
  AssertTrue('the merge session begins without spawning',
    FForm.Controller.BeginMerge(FSnapshot, 'notes.txt', 'base-line',
      'ours-line', 'theirs-line', ErrorText));
  FForm.EditorTabs.OpenMerge(FForm.Controller.MergeSessions[0].FullPath);
  FForm.RefreshDocumentStrip;
  (ChildNamed('MergeResultMemo') as TTyMemo).Lines.Text :=
    'resolved-line';
  FForm.Poll;
  AssertEquals('one merge session is routed', 1,
    FForm.Controller.MergeSessionCount);
  AssertTrue('the edited result reaches the session',
    FForm.Controller.MergeSessions[0].HasResult);
  AssertTrue('the session keeps the edited text',
    Pos('resolved-line',
      string(FForm.Controller.MergeSessions[0].ResultText)) > 0);
  AssertTrue('the merge memo shows the conflicted path',
    Pos('notes.txt',
      (ChildNamed('MergeMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.MergeResultEditWithTheSameLengthRefreshes;
var
  ErrorText: string;
begin
  FSnapshot := DemoSnapshot;
  AssertTrue('the merge session begins without spawning',
    FForm.Controller.BeginMerge(FSnapshot, 'notes.txt', 'base-line',
      'ours-line', 'theirs-line', ErrorText));
  FForm.EditorTabs.OpenMerge(FForm.Controller.MergeSessions[0].FullPath);
  FForm.RefreshDocumentStrip;
  (ChildNamed('MergeResultMemo') as TTyMemo).Lines.Text := 'aaa';
  FForm.Poll;
  AssertTrue('the first edit reaches the merge memo',
    Pos('aaa', (ChildNamed('MergeMemo') as TTyMemo).Lines.Text) > 0);
  (ChildNamed('MergeResultMemo') as TTyMemo).Lines.Text := 'bbb';
  FForm.Poll;
  AssertTrue('a same-length edit refreshes the merge memo',
    Pos('bbb', (ChildNamed('MergeMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksButtonsLeaveAnEmptyNameAlone;
begin
  AssertTrue('the task run button is wired',
    Assigned(TTySpeedButton(ChildNamed('RunButton')).OnClick));
  AssertTrue('the task stop button is wired',
    Assigned(TTySpeedButton(ChildNamed('StopButton')).OnClick));
  FForm.SelectTaskForTest('');
  TTyControlAccess(ChildNamed('RunButton')).Click;
  AssertEquals('an empty pick starts no run', 0,
    FForm.Controller.TaskRunCount);
  TTyControlAccess(ChildNamed('StopButton')).Click;
  AssertEquals('stopping with no run keeps no run', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksRerunItemIsWired;
begin
  AssertTrue('the task rerun item is wired',
    Assigned(FForm.TaskMenuItemForTest('RerunItem').OnClick));
end;

procedure TMainFormViewsTests.TasksRerunWithEmptyNameStartsNoRun;
begin
  FForm.SelectTaskForTest('');
  FForm.TaskMenuItemForTest('RerunItem').Click;
  AssertEquals('an empty task name starts no rerun', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksRerunWithoutRecordRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.SelectTaskForTest('ghost-task');
  FForm.TaskMenuItemForTest('RerunItem').Click;
  AssertEquals('an unrecorded rerun starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the missing record: ' + Dialogs.Messages.Text,
    Pos('The task has no recorded run: ghost-task', Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksHistoryItemIsWired;
begin
  AssertTrue('the task history item is wired',
    Assigned(FForm.TaskMenuItemForTest('HistoryItem').OnClick));
end;

procedure TMainFormViewsTests.TasksHistoryWithEmptyHistoryRendersEmptyState;
begin
  AssertEquals('an empty history records nothing', 0,
    FForm.Controller.HistoryCount);
  FForm.TaskMenuItemForTest('HistoryItem').Click;
  AssertEquals('listing history starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the empty history names itself',
    Pos('History - no recorded runs.',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksOutputItemIsWired;
begin
  AssertTrue('the task output item is wired',
    Assigned(FForm.TaskMenuItemForTest('OutputItem').OnClick));
end;

procedure TMainFormViewsTests.TasksOutputWithEmptyNameStartsNoRun;
begin
  FForm.SelectTaskForTest('');
  FForm.TaskMenuItemForTest('OutputItem').Click;
  AssertEquals('an empty task name starts no run', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksOutputWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.SelectTaskForTest('ghost-task');
  FForm.TaskMenuItemForTest('OutputItem').Click;
  AssertEquals('an unknown output reveals no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task has no recorded run: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksNavigateItemIsWired;
begin
  AssertTrue('the task navigate item is wired',
    Assigned(FForm.TaskMenuItemForTest('NavigateItem').OnClick));
end;

procedure TMainFormViewsTests.TasksNavigateWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.SelectTaskForTest('ghost-task');
  FForm.TaskMenuItemForTest('NavigateItem').Click;
  AssertEquals('an unknown navigation starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task has no recorded run: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksNavigateWithKnownRunOpensStagedFileWithZeroSpawns;
var
  ErrorText: string;
  Guard: Integer;
  OtherPath, ToolPath: string;
  RunsBefore: Integer;
  Task: TTyTask;
begin
  FRoot := CreateTestDirectory('tyfpcode views navigate ');
  ToolPath := IncludeTrailingPathDelimiter(FRoot) + 'tool.pas';
  WriteTestFile(ToolPath,
    'unit tool;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the staged fixture opens', FForm.OpenDocument(ToolPath));
  Task := Default(TTyTask);
  Task.Name := 'diag-nav';
  Task.ShellLine := 'echo tool.pas:9:2: build failed & echo.';
  Task.WorkingDirectory := FRoot;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FForm.Controller.AddTask(Task);
  AssertTrue('the fixture task starts: ' + ErrorText,
    FForm.Controller.RunTask('diag-nav', ErrorText));
  Guard := 0;
  while (FForm.Controller.TaskRunCount = 0) or
    not FForm.Controller.TaskRuns[0].ExitObserved do
  begin
    if Guard >= 400 then
      Fail('the fixture task never exits');
    Inc(Guard);
    Sleep(20);
    FForm.Poll;
  end;
  AssertEquals('one fixture run is ledgered', 1,
    FForm.Controller.TaskRunCount);
  FForm.SelectTaskForTest('diag-nav');
  FForm.TaskMenuItemForTest('OutputItem').Click;
  AssertTrue('the output names the staged line',
    Pos('tool.pas:9:2: build failed',
      FForm.TasksDetailsTextForTest) > 0);
  OtherPath := IncludeTrailingPathDelimiter(FRoot) + 'other.pas';
  WriteTestFile(OtherPath,
    'unit other;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the other fixture opens', FForm.OpenDocument(OtherPath));
  RunsBefore := FForm.Controller.TaskRunCount;
  FForm.TaskMenuItemForTest('NavigateItem').Click;
  AssertEquals('navigation starts no run', RunsBefore,
    FForm.Controller.TaskRunCount);
  AssertTrue('navigation opens the staged file',
    SameText(ToolPath, FForm.Controller.Documents.Active.Path));
  AssertTrue('the output listing stands',
    Pos('tool.pas:9:2: build failed',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksTrustItemIsWired;
begin
  AssertTrue('the task trust item is wired',
    Assigned(FForm.TaskMenuItemForTest('TrustItem').OnClick));
end;

procedure TMainFormViewsTests.TasksTrustWithEmptyNameStartsNoRun;
begin
  FForm.SelectTaskForTest('');
  FForm.TaskMenuItemForTest('TrustItem').Click;
  AssertEquals('an empty task name starts no run', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksTrustWithKnownNameRendersGrantWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'review-me';
  Task.Executable := 'task-exe';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('review-me');
  FForm.TaskMenuItemForTest('TrustItem').Click;
  AssertEquals('a trust review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the grant names the task',
    Pos('Trust - review-me is trusted.',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the grant names the user authority',
    Pos('user origin never prompts',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksTrustWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.SelectTaskForTest('ghost-task');
  FForm.TaskMenuItemForTest('TrustItem').Click;
  AssertEquals('an unknown trust review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task is not declared: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksPreviewItemIsWired;
begin
  AssertTrue('the task preview item is wired',
    Assigned(FForm.TaskMenuItemForTest('PreviewItem').OnClick));
end;

procedure TMainFormViewsTests.TasksPreviewWithEmptyNameStartsNoRun;
begin
  FForm.SelectTaskForTest('');
  FForm.TaskMenuItemForTest('PreviewItem').Click;
  AssertEquals('an empty task name starts no run', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksPreviewWithKnownNameRendersPreviewWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'preview-me';
  Task.Executable := 'task-exe';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--at=${selection}';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'PREVIEW-ENV';
  Task.Environment[0].Value := 'preview-value';
  Task.Environment[0].Secret := False;
  Task.TargetId := 'local-test';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('preview-me');
  FForm.TaskMenuItemForTest('PreviewItem').Click;
  AssertEquals('a preview starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the preview names the task',
    Pos('Preview - preview-me.',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the preview names the effective executable',
    Pos('executable task-exe',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the preview names the environment overrides',
    Pos('environment PREVIEW-ENV',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the preview names the execution target',
    Pos('target local-test',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the preview names the variable provenance',
    Pos('provenance ${selection}=' + VariableOriginName(tvoSelection),
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksPreviewWithKnownNameRendersValuesWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'preview-values';
  Task.Executable := 'task-exe';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--check';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'PREVIEW-ENV';
  Task.Environment[0].Value := 'preview-value';
  Task.Environment[0].Secret := False;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('preview-values');
  FForm.TaskMenuItemForTest('PreviewItem').Click;
  AssertEquals('a values preview starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the preview names the resolved values',
    Pos('values exe=task-exe',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the preview names the resolved environment value',
    Pos('PREVIEW-ENV=preview-value',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksPreviewWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.SelectTaskForTest('ghost-task');
  FForm.TaskMenuItemForTest('PreviewItem').Click;
  AssertEquals('an unknown preview starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task is not declared: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureItemIsWired;
begin
  AssertTrue('the task configure item is wired',
    Assigned(FForm.TaskMenuItemForTest('DefinitionItem').OnClick));
end;

procedure TMainFormViewsTests.TasksConfigureWithEmptyNameStartsNoRun;
begin
  FForm.SelectTaskForTest('');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an empty task name starts no run', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksConfigureWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.SelectTaskForTest('ghost-task');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an unknown configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task is not declared: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersDefinitionWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-me';
  Task.Executable := 'task-exe';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--check';
  Task.WorkingDirectory := 'C:\work';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-me');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the task',
    Pos('Definition - configure-me.',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition names the declared executable',
    Pos('declared executable task-exe',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersMatchersWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-matchers';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Matchers, 2);
  Task.Matchers[0].Name := 'fpc-error';
  Task.Matchers[0].Pattern := 'MAGIC-PATTERN-ZZZ-1';
  Task.Matchers[1].Name := 'generic';
  Task.Matchers[1].Pattern := 'MAGIC-PATTERN-ZZZ-2';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-matchers');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a matchers configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names both matchers in order',
    Pos('declared matchers fpc-error, generic',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition carries no pattern text',
    Pos('MAGIC-PATTERN-ZZZ',
      FForm.TasksDetailsTextForTest) = 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersReadinessWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-readiness';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Readiness.Pattern := 'ready';
  Task.Readiness.TimeoutMs := 5000;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-readiness');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a readiness configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the declared rule',
    Pos('declared readiness pattern ready, timeout 5000 ms',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersInputsWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-inputs';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Inputs, 2);
  Task.Inputs[0].Name := 'target';
  Task.Inputs[0].Prompt := 'MAGIC-PROMPT-ZZZ';
  Task.Inputs[0].DefaultValue := 'MAGIC-DEFAULT-ZZZ';
  Task.Inputs[1].Name := 'mode';
  Task.Inputs[1].Kind := tikSingleChoice;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-inputs');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an inputs configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names both inputs in order',
    Pos('declared inputs target, mode',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition carries no prompt text',
    Pos('MAGIC-PROMPT-ZZZ',
      FForm.TasksDetailsTextForTest) = 0);
  AssertTrue('the definition carries no default text',
    Pos('MAGIC-DEFAULT-ZZZ',
      FForm.TasksDetailsTextForTest) = 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersTerminalWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-terminal';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.RequiresPty := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-terminal');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a terminal configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the declared pty demand',
    Pos('declared terminal pty',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersAutoRunWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-autorun';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.AutoRun := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-autorun');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an auto-run configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the auto-run grant',
    Pos('declared auto-run granted',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersOnOpenWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-onopen';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnOpen := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-onopen');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an on-open configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the on-open request',
    Pos('declared on-open requested',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersOnSaveWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-onsave';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSave := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-onsave');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an on-save configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the on-save request',
    Pos('declared on-save requested',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersOnSaveBehaviorWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-behavior';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.DebounceMs := 500;
  Task.OnSaveBehavior.Reentry := torQueue;
  Task.OnSaveBehavior.MaxParallel := 3;
  Task.OnSaveBehavior.MaxDurationMs := 2000;
  Task.OnSaveBehavior.CancelRunning := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-behavior');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a behavior configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the debounce',
    Pos('declared on-save debounce 500 ms',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition names the reentry',
    Pos('declared on-save reentry queue',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition names the concurrency',
    Pos('declared on-save max-parallel 3',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition names the duration',
    Pos('declared on-save max-duration 2000 ms',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition names the cancellation',
    Pos('declared on-save cancel-running',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersEnvironmentWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-environment';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Environment, 2);
  Task.Environment[0].Name := 'PATH';
  Task.Environment[0].Value := 'C:\bin';
  Task.Environment[1].Name := 'TOKEN';
  Task.Environment[1].Value := 'MAGIC-SECRET-ZZZ';
  Task.Environment[1].Secret := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-environment');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an environment configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the environment',
    Pos('declared environment PATH, TOKEN',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the definition leaks no secret value',
    Pos('MAGIC-SECRET-ZZZ',
      FForm.TasksDetailsTextForTest) = 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersTargetWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-target';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.TargetId := 'lab';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-target');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a target configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the target',
    Pos('declared target lab',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersDependsWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-depends';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'build';
  Task.DependsOn[1] := 'lint';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-depends');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a depends configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the depends',
    Pos('declared depends build, lint',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersProvenanceWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-provenance';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Origin := ttoWorkspace;
  Task.Group := 'team';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-provenance');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a provenance configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the provenance',
    Pos('declared provenance workspace/team',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersDescriptionWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-description';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Description := 'Rebuild the index before lunch.';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-description');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a description configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the description',
    Pos('declared description Rebuild the index before lunch.',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersContextWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-context';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.ContextExpression := 'workspaceHasFolder';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-context');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a context configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the context',
    Pos('declared context workspaceHasFolder',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersTypeWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-type';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-type');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a type configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the type',
    Pos('declared type process',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersDependencyOrderWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-order';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.DependencyOrder := 'sequential';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-order');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an order configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the order',
    Pos('declared dependency-order sequential',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersPresentationWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-presentation';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.PresentationPolicy := 'reveal-never';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-presentation');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a presentation configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the presentation',
    Pos('declared presentation reveal-never',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersCancellationWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-cancellation';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.CancellationPolicy := 'terminate-tree';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-cancellation');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a cancellation configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the cancellation',
    Pos('declared cancellation terminate-tree',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersRestartWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-restart';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.RestartPolicy := 'retry-once';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-restart');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a restart configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the restart',
    Pos('declared restart retry-once',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersResourcesWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-resources';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.DeclaredResources, 2);
  Task.DeclaredResources[0] := 'port:8080';
  Task.DeclaredResources[1] := 'gpu:0';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-resources');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a resources configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the resources',
    Pos('declared resources port:8080, gpu:0',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersGroupWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-group';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Group := 'build';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-group');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a group configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the group',
    Pos('declared group build',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersBackgroundWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-background';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Background := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-background');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a background configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the background',
    Pos('declared background background',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersLabelWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-label';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.LabelText := 'Build all';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-label');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a label configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the label',
    Pos('declared label Build all',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersIdWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-id';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-id');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('an id configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the id',
    Pos('declared id configure-id',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersCloseWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-close';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.ClosePolicy := 'terminate-tree';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-close');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a close configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the close policy',
    Pos('declared close terminate-tree',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureWithKnownNameRendersDetachedWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'configure-detached';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.AllowDetached := True;
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('configure-detached');
  FForm.TaskMenuItemForTest('DefinitionItem').Click;
  AssertEquals('a detached configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the detached grant',
    Pos('declared detached allowed',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksHooksItemIsWired;
begin
  AssertTrue('the task hooks item is wired',
    Assigned(FForm.TaskMenuItemForTest('HooksItem').OnClick));
end;

procedure TMainFormViewsTests.TasksHooksWithNoHooksListsNoneWithZeroSpawns;
begin
  FForm.TaskMenuItemForTest('HooksItem').Click;
  AssertEquals('a hooks review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the hooks listing names its none rows',
    Pos('declared build pre-hook none',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the hooks listing names the debug none row',
    Pos('declared debug post-hook none',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksHooksWithKnownHooksRendersRowsWithZeroSpawns;
var
  Build: TTyBuildHooks;
  Debug: TTyDebugHooks;
  Deploy: TTyDeployHooks;
  Launch: TTyLaunchHooks;
begin
  Build := Default(TTyBuildHooks);
  Launch := Default(TTyLaunchHooks);
  Deploy := Default(TTyDeployHooks);
  Debug := Default(TTyDebugHooks);
  Build.PreBuildTask := 'hooks-prep';
  Deploy.PostDeployTask := 'hooks-close';
  Debug.PostDebugTask := 'hooks-debug';
  FForm.Controller.SetBuildHooks(Build);
  FForm.Controller.SetLaunchHooks(Launch);
  FForm.Controller.SetDeployHooks(Deploy);
  FForm.Controller.SetDebugHooks(Debug);
  FForm.TaskMenuItemForTest('HooksItem').Click;
  AssertEquals('a hooks review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the hooks listing names the declared hooks',
    Pos('declared build pre-hook hooks-prep',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the hooks listing names the declared hooks',
    Pos('declared deploy post-hook hooks-close',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the hooks listing names the declared debug hook',
    Pos('declared debug post-hook hooks-debug',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksToolsItemIsWired;
begin
  AssertTrue('the task tools item is wired',
    Assigned(FForm.TaskMenuItemForTest('ToolsItem').OnClick));
end;

procedure TMainFormViewsTests.TasksToolsWithNoToolsListsNoneWithZeroSpawns;
begin
  FForm.TaskMenuItemForTest('ToolsItem').Click;
  AssertEquals('a tools review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the tools listing names its none row',
    Pos('declared external-tool none',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksToolsWithKnownToolsRendersRowsWithZeroSpawns;
var
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'tools-prep';
  Tool.Executable := 'tools-exe';
  FForm.Controller.AddExternalTool(Tool);
  FForm.TaskMenuItemForTest('ToolsItem').Click;
  AssertEquals('a tools review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the tools listing names the declared tool',
    Pos('declared external-tool tools-prep',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksGroupsItemIsWired;
begin
  AssertTrue('the task groups item is wired',
    Assigned(FForm.TaskMenuItemForTest('GroupsItem').OnClick));
  AssertTrue('the task group item is wired',
    Assigned(FForm.TaskMenuItemForTest('GroupItem').OnClick));
end;

procedure TMainFormViewsTests.TasksGroupWithEmptyNameListsGroupsWithZeroSpawns;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'group-build-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Group := 'build';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('');
  FForm.TaskMenuItemForTest('GroupsItem').Click;
  AssertEquals('a group listing starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the listing names the declared group',
    Pos('Groups - 1 declared groups.',
      FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the listing names the group with its count',
    Pos('build (1 tasks)',
      FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.TasksGroupWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.SelectTaskForTest('ghost-task');
  FForm.TaskMenuItemForTest('GroupItem').Click;
  AssertEquals('an unknown task group starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task is not declared: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksRunToolMenuIsWired;
begin
  AssertTrue('the more menu holds the run tool item',
    Assigned(FForm.TaskMenuItemForTest('RunToolItem')));
  AssertTrue('the more button drops the more menu',
    Assigned(TTyMenuButton(ChildNamed('MoreButton')).DropDownMenu));
end;

procedure TMainFormViewsTests.TasksRunToolWithEmptyNameStartsNoRun;
begin
  FForm.RunToolForTest('');
  AssertEquals('an empty tool name starts no run', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksRunToolWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FForm.RunToolForTest('ghost-tool');
  AssertEquals('an unknown tool starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown tool: ' + Dialogs.Messages.Text,
    Pos('The external tool is not declared: ghost-tool',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksIsAListWithDetails;
var
  Details: TTyTreeView;
  Frame: TControl;
  List: TTyListView;
  Splitter: TTySplitter;
begin
  AssertNull('the tasks memo is gone',
    FindOwnedComponent(FForm, 'TasksMemo'));
  AssertNull('the task name edit is gone',
    FindOwnedComponent(FForm, 'TasksNameEdit'));
  List := ChildNamed('TasksList') as TTyListView;
  Splitter := ChildNamed('TaskSplitter') as TTySplitter;
  Details := ChildNamed('TaskDetails') as TTyTreeView;
  Frame := ChildNamed('TasksFrame');
  AssertTrue('the list lives in the tasks frame', List.Parent = Frame);
  AssertTrue('the splitter lives in the tasks frame', Splitter.Parent = Frame);
  AssertTrue('the details live in the tasks frame', Details.Parent = Frame);
  AssertTrue('the splitter follows the list',
    TWinControl(Frame).GetControlIndex(Splitter) >
    TWinControl(Frame).GetControlIndex(List));
  AssertTrue('the details follow the splitter',
    TWinControl(Frame).GetControlIndex(Details) >
    TWinControl(Frame).GetControlIndex(Splitter));
  AssertEquals('the list carries name, state, last result and provenance',
    4, List.Columns.Count);
end;

procedure TMainFormViewsTests.NoTasksShowsTheEmptyState;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Empty: TTyEmpty;
  List: TTyListView;
  SourcePath: string;
begin
  Empty := ChildNamed('TasksEmpty') as TTyEmpty;
  List := ChildNamed('TasksList') as TTyListView;
  FForm.Poll;
  AssertTrue('no task shows the empty state', Empty.Visible);
  AssertFalse('no task hides the list', List.Visible);
  AssertEquals('the empty state says how to add a task',
    TasksEmptyDescription, Empty.Description);
  AssertTrue('the description names the tasks file',
    Pos('.tyfpcode' + PathDelim + 'tasks.json', Empty.Description) > 0);
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FRoot := CreateTestDirectory('tyfpcode views tasks broken ');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode'));
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode' +
    PathDelim + 'tasks.json', '{"tasks": [');
  SourcePath := IncludeTrailingPathDelimiter(FRoot) + 'work.pas';
  WriteTestFile(SourcePath, 'unit work;'#10'interface'#10'implementation'#10 +
    'end.'#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  FForm.Poll;
  AssertEquals('adopting the workspace shows no dialog', 0,
    Dialogs.Messages.Count);
  AssertTrue('the broken file keeps its reason',
    FForm.Controller.TasksError <> '');
  AssertTrue('the empty state stays', Empty.Visible);
  AssertEquals('the empty state shows the reason',
    FForm.Controller.TasksError, Empty.Description);
end;

procedure TMainFormViewsTests.RunFromTheMenuRunsTheSelectedTask;
var
  Guard: Integer;
  Rows: TStringArray;
  Task: TTyTask;
begin
  FRoot := CreateTestDirectory('tyfpcode views run menu ');
  Task := Default(TTyTask);
  Task.Name := 'hello';
  Task.ShellLine := 'echo hello';
  Task.WorkingDirectory := FRoot;
  FForm.Controller.AddTask(Task);
  Task.Name := 'other';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('hello');
  AssertEquals('both declared tasks are listed', 2,
    Length(FForm.TaskRowsForTest));
  FForm.TaskMenuItemForTest('RunItem').Click;
  AssertEquals('the menu starts one run', 1, FForm.Controller.TaskRunCount);
  AssertEquals('the run is the selected task', 'hello',
    FForm.Controller.TaskRuns[0].Task.Name);
  Guard := 0;
  while not FForm.Controller.TaskRuns[0].ExitObserved do
  begin
    if Guard >= 400 then
      Fail('the selected task never exits');
    Inc(Guard);
    Sleep(20);
    FForm.Poll;
  end;
  FForm.Poll;
  Rows := FForm.TaskRowsForTest;
  AssertTrue('the run task shows its exit: ' + Rows[0],
    Pos('exit 0', Rows[0]) > 0);
  AssertTrue('the other task stays idle: ' + Rows[1],
    Pos('idle', Rows[1]) > 0);
end;

procedure TMainFormViewsTests.SelectingATaskShowsItsDefinition;
var
  List: TTyListView;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'task-exe';
  FForm.Controller.AddTask(Task);
  Task.Name := 'beta';
  FForm.Controller.AddTask(Task);
  FForm.Poll;
  List := ChildNamed('TasksList') as TTyListView;
  AssertEquals('both tasks are listed', 2, List.Items.Count);
  List.ItemIndex := 1;
  AssertTrue('selecting beta shows its definition: ' +
    FForm.TasksDetailsTextForTest,
    Pos('Definition - beta.', FForm.TasksDetailsTextForTest) > 0);
  List.ItemIndex := 0;
  AssertTrue('selecting alpha shows its definition',
    Pos('Definition - alpha.', FForm.TasksDetailsTextForTest) > 0);
  AssertEquals('and drops the other one', 0,
    Pos('Definition - beta.', FForm.TasksDetailsTextForTest));
end;

procedure TMainFormViewsTests.ARightPressSelectsTheTaskUnderIt;
var
  Found: Boolean;
  List: TTyListView;
  Task: TTyTask;
  Where: LPARAM;
  Y: Integer;
begin
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'task-exe';
  FForm.Controller.AddTask(Task);
  Task.Name := 'beta';
  FForm.Controller.AddTask(Task);
  FForm.Poll;
  List := ChildNamed('TasksList') as TTyListView;
  FForm.SelectTaskForTest('alpha');
  AssertEquals('alpha is selected first', 0, List.ItemIndex);
  Found := False;
  Y := 0;
  while (Y < List.Height) and not Found do
  begin
    Found := List.GetItemAt(8, Y) = 1;
    if not Found then
      Inc(Y);
  end;
  AssertTrue('the second row has a place in the list', Found);
  Where := LPARAM((Y shl 16) or 8);
  Windows.SendMessage(List.Handle, WM_RBUTTONDOWN, MK_RBUTTON, Where);
  AssertEquals('a right press selects the row under it', 1, List.ItemIndex);
  AssertTrue('and the task view follows',
    Pos('Definition - beta.', FForm.TasksDetailsTextForTest) > 0);
end;

procedure TMainFormViewsTests.StopFromTheMenuStopsOnlyThePickedTask;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Guard: Integer;
  StoppedRun: TTyTaskRun;
  Task: TTyTask;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FRoot := CreateTestDirectory('tyfpcode views stop menu ');
  Task := Default(TTyTask);
  Task.Name := 'long';
  Task.ShellLine := 'ping -n 30 127.0.0.1 > nul';
  Task.WorkingDirectory := FRoot;
  FForm.Controller.AddTask(Task);
  Task.Name := 'bystander';
  Task.ShellLine := 'echo bystander';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('long');
  FForm.TaskMenuItemForTest('RunItem').Click;
  AssertEquals('the long task runs', 1, FForm.Controller.TaskRunCount);
  StoppedRun := FForm.Controller.TaskRuns[0];
  AssertTrue('the long task is running', StoppedRun.Running);
  FForm.SelectTaskForTest('bystander');
  FForm.TaskMenuItemForTest('StopItem').Click;
  AssertFalse('stopping another task leaves the run alone',
    StoppedRun.StopRequested);
  FForm.SelectTaskForTest('long');
  FForm.TaskMenuItemForTest('StopItem').Click;
  AssertTrue('stopping the picked task stops its run',
    StoppedRun.StopRequested);
  Guard := 0;
  while not StoppedRun.ExitObserved do
  begin
    if Guard >= 400 then
      Fail('the stopped task never exits');
    Inc(Guard);
    Sleep(20);
    FForm.Poll;
  end;
  AssertFalse('the stopped task is no longer running',
    StoppedRun.Running);
end;

procedure TMainFormViewsTests.APolledRefreshKeepsThePickedTaskSelected;
var
  ErrorText: string;
  List: TTyListView;
  SidecarPath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views refresh pick ');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode'));
  SidecarPath := IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode' +
    PathDelim + 'tasks.json';
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"first","executable":"task-exe"},' +
    '{"name":"second","executable":"task-exe"}]}');
  AssertTrue('the tasks bind',
    FForm.Controller.BindWorkspaceTasks(FRoot, ErrorText));
  FForm.SelectTaskForTest('second');
  List := ChildNamed('TasksList') as TTyListView;
  AssertEquals('second is selected', 1, List.ItemIndex);
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"zero","executable":"task-exe"},' +
    '{"name":"first","executable":"task-exe"},' +
    '{"name":"second","executable":"task-exe"}]}');
  AssertTrue('the changed tasks bind',
    FForm.Controller.BindWorkspaceTasks(FRoot, ErrorText));
  FForm.Poll;
  AssertEquals('the new task is listed', 3, List.Items.Count);
  AssertEquals('the refresh keeps second selected, not its old row', 2,
    List.ItemIndex);
end;

procedure TMainFormViewsTests.ReloadTasksReadsTheTasksFileAgain;
var
  SidecarPath, SourcePath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views reload tasks ');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode'));
  SidecarPath := IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode' +
    PathDelim + 'tasks.json';
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"first","executable":"task-exe"}]}');
  SourcePath := IncludeTrailingPathDelimiter(FRoot) + 'work.pas';
  WriteTestFile(SourcePath, 'unit work;'#10'interface'#10'implementation'#10 +
    'end.'#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  FForm.Poll;
  AssertEquals('adopting the workspace lists its task', 1,
    Length(FForm.TaskRowsForTest));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"first","executable":"task-exe"},' +
    '{"name":"second","executable":"task-exe"}]}');
  FForm.Poll;
  AssertEquals('the file is not read again by itself', 1,
    Length(FForm.TaskRowsForTest));
  FForm.TaskMenuItemForTest('ReloadItem').Click;
  FForm.Poll;
  AssertEquals('Reload Tasks reads the file again', 2,
    Length(FForm.TaskRowsForTest));
end;

procedure TMainFormViewsTests.ReloadingAwayThePickedTaskClearsThePick;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  SidecarPath, SourcePath: string;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FRoot := CreateTestDirectory('tyfpcode views pick gone ');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode'));
  SidecarPath := IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode' +
    PathDelim + 'tasks.json';
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"alpha","executable":"task-exe"},' +
    '{"name":"beta","executable":"task-exe"}]}');
  SourcePath := IncludeTrailingPathDelimiter(FRoot) + 'work.pas';
  WriteTestFile(SourcePath, 'unit work;'#10'interface'#10'implementation'#10 +
    'end.'#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  FForm.Poll;
  FForm.SelectTaskForTest('beta');
  AssertTrue('beta is shown',
    Pos('beta', FForm.TasksDetailsTextForTest) > 0);
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"alpha","executable":"task-exe"}]}');
  FForm.TaskMenuItemForTest('ReloadItem').Click;
  FForm.Poll;
  AssertEquals('only alpha is listed', 1, Length(FForm.TaskRowsForTest));
  AssertEquals('nothing about beta stays in the details', 0,
    Pos('beta', FForm.TasksDetailsTextForTest));
  TTyControlAccess(ChildNamed('RunButton')).Click;
  TTyControlAccess(ChildNamed('StopButton')).Click;
  AssertEquals('Run with no pick starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertEquals('and shows no dialog', 0, Dialogs.Messages.Count);
end;

procedure TMainFormViewsTests.RunToolMenuRunsTheDeclaredTool;
var
  Guard: Integer;
  Item: TMenuItem;
  Tool: TTyExternalTool;
begin
  FRoot := CreateTestDirectory('tyfpcode views run tool ');
  Tool := Default(TTyExternalTool);
  Tool.Name := 'tool-a';
  Tool.Executable := GetEnvironmentVariable('SystemRoot') + PathDelim +
    'System32' + PathDelim + 'cmd.exe';
  Tool.Arguments := ['/c', 'exit', '0'];
  Tool.WorkingDirectory := FRoot;
  FForm.Controller.AddExternalTool(Tool);
  FForm.SelectTaskForTest('');
  Item := FForm.TaskMenuItemForTest('RunToolItem');
  AssertEquals('the run tool menu lists the declared tool', 1, Item.Count);
  AssertEquals('the entry is named for the tool', 'tool-a',
    Item.Items[0].Caption);
  Item.Items[0].Click;
  AssertEquals('the entry starts the tool', 1, FForm.Controller.TaskRunCount);
  AssertEquals('the run is the declared tool', 'tool-a',
    FForm.Controller.TaskRuns[0].Task.Name);
  Guard := 0;
  while not FForm.Controller.TaskRuns[0].ExitObserved do
  begin
    if Guard >= 400 then
      Fail('the tool never exits');
    Inc(Guard);
    Sleep(20);
    FForm.Poll;
  end;
end;

procedure TMainFormViewsTests.GroupMenuShowsTheGroupOfThePickedTask;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Executable := 'task-exe';
  Task.Name := 'compile';
  Task.Group := 'build';
  FForm.Controller.AddTask(Task);
  Task.Name := 'link';
  FForm.Controller.AddTask(Task);
  Task.Name := 'lint';
  Task.Group := 'check';
  FForm.Controller.AddTask(Task);
  FForm.SelectTaskForTest('link');
  FForm.TaskMenuItemForTest('GroupItem').Click;
  AssertEquals('showing a group starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the heading names the picked task''s group: ' +
    FForm.TasksDetailsTextForTest,
    Pos('Group - build (2 tasks)', FForm.TasksDetailsTextForTest) > 0);
  AssertTrue('the group lists its members',
    Pos('compile', FForm.TasksDetailsTextForTest) > 0);
  AssertEquals('and no member of another group', 0,
    Pos('lint', FForm.TasksDetailsTextForTest));
end;

function TMainFormViewsTests.ShelfHostName(AIndex: Integer): string;
begin
  case AIndex of
    0: Result := 'OutputHost';
    1: Result := 'ProblemsHost';
    2: Result := 'TerminalHost';
    3: Result := 'TasksHost';
    4: Result := 'SourceControlHost';
    5: Result := 'MergeHost';
    6: Result := 'DeployHost';
  else
    Result := 'TemplateHost';
  end;
end;

function TMainFormViewsTests.ShelfPageId(AIndex: Integer): string;
begin
  case AIndex of
    0: Result := LayoutPageOutput;
    1: Result := LayoutPageProblems;
    2: Result := LayoutPageTerminal;
    3: Result := LayoutPageTasks;
  else
    Result := LayoutPageOutput;
  end;
end;

function TMainFormViewsTests.SourceTreeText: string;
var
  Tree: TTyTreeView;
  Index: Integer;
begin
  Tree := ChildNamed('ChangesTree') as TTyTreeView;
  Result := '';
  for Index := 0 to Tree.Items.Count - 1 do
    Result := Result + Tree.Items[Index].Text + '|';
end;

function TMainFormViewsTests.VisibleShelfHostCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to 7 do
    if Assigned(FForm.FindComponent(ShelfHostName(I))) then
      Inc(Result);
end;

function TMainFormViewsTests.VisibleShelfHostName: string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to 7 do
    if Assigned(FForm.FindComponent(ShelfHostName(I))) then
      Exit(ShelfHostName(I));
end;

procedure TMainFormViewsTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormViewsTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormViewsTests.ShelfShowsExactlyOneBottomHost;
var
  ActiveBefore: TControl;
  BottomBar: TTyToolWindowBar;
  I: Integer;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  AssertEquals('the migrated output leaves no old host visible', 0,
    VisibleShelfHostCount);
  AssertEquals('a fresh workbench starts on the output page', 'output',
    FForm.ShelfPageForTest);
  AssertTrue('a fresh bottom bar selects the output window',
    BottomBar.ActiveWindow = (ChildNamed('OutputWin') as TTyToolWindow));
  AssertTrue('the output memo lives in the output window',
    ChildNamed('OutputMemo').Parent = ChildNamed('OutputWin'));
  AssertNull('the output host is gone', FForm.FindComponent('OutputHost'));
  AssertNull('the problems host is gone', FForm.FindComponent('ProblemsHost'));
  AssertTrue('the problems tree lives in the problems window',
    LivesInside(ChildNamed('ProblemsTree'), ChildNamed('ProblemsWin')));
  AssertNull('the terminal host is gone', FForm.FindComponent('TerminalHost'));
  AssertTrue('the terminal control lives in the terminal window',
    ChildNamed('TerminalControl').Parent = ChildNamed('TerminalWin'));
  AssertNull('the tasks host is gone', FForm.FindComponent('TasksHost'));
  AssertTrue('the tasks list lives in the tasks window',
    LivesInside(ChildNamed('TasksList'), ChildNamed('TasksWin')));
  AssertNull('the source control host is gone',
    FForm.FindComponent('SourceControlHost'));
  AssertTrue('the source control changes live in the source control window',
    LivesInside(ChildNamed('ChangesTree'), ChildNamed('SourceControlWin')));
  AssertTrue('which is on the left',
    ChildNamed('SourceControlWin').Parent = ChildNamed('LeftBar'));
  AssertNull('the merge host is gone', FForm.FindComponent('MergeHost'));
  AssertTrue('the merge memo lives in the editor area, not the panel',
    LivesInside(ChildNamed('MergeMemo'), ChildNamed('EditorHost')) and
    not LivesInside(ChildNamed('MergeMemo'), ChildNamed('BottomBar')));
  AssertTrue('the merge result memo lives in the editor area',
    LivesInside(ChildNamed('MergeResultMemo'), ChildNamed('EditorHost')));
  AssertNull('the deploy host is gone', FForm.FindComponent('DeployHost'));
  AssertNull('the deploy window is gone', FForm.FindComponent('DeployWin'));
  AssertTrue('the deploy flow lives in the editor area, not the panel',
    LivesInside(ChildNamed('DeployFlowFrame'), ChildNamed('EditorHost')) and
    not LivesInside(ChildNamed('DeployFlowFrame'), ChildNamed('BottomBar')));
  AssertNull('the explorer host is gone', FForm.FindComponent('ExplorerHost'));
  AssertTrue('the explorer memo lives in the editor area, not the panel',
    LivesInside(ChildNamed('ExplorerMemo'), ChildNamed('EditorHost')) and
    not LivesInside(ChildNamed('ExplorerMemo'), ChildNamed('BottomBar')));
  AssertNull('the shelf button row is gone',
    FForm.FindComponent('ShelfBar'));
  AssertEquals('hidden shelf memos stay components', ExpectedMemoCount,
    CountControls(TTyMemo));
  ActiveBefore := FForm.ActiveControl;
  FForm.Poll;
  AssertEquals('an idle poll keeps no old host visible', 0,
    VisibleShelfHostCount);
  AssertTrue('an idle poll keeps the output window selected',
    BottomBar.ActiveWindow = (ChildNamed('OutputWin') as TTyToolWindow));
  AssertTrue('a shelf poll never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormViewsTests.ShelfTabsShowEachHost;
var
  BottomBar: TTyToolWindowBar;
  I: Integer;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  for I := 0 to 3 do
  begin
    FForm.SelectBottomPageForTest(ShelfPageId(I));
    if I = 0 then
    begin
      AssertNull('the output host is gone', FForm.FindComponent('OutputHost'));
      AssertEquals('selecting output leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting output selects the output window',
        BottomBar.ActiveWindow = (ChildNamed('OutputWin') as TTyToolWindow));
    end
    else if I = 1 then
    begin
      AssertNull('the problems host is gone', FForm.FindComponent('ProblemsHost'));
      AssertEquals('selecting problems leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting problems selects the problems window',
        BottomBar.ActiveWindow = (ChildNamed('ProblemsWin') as TTyToolWindow));
    end
    else if I = 2 then
    begin
      AssertNull('the terminal host is gone', FForm.FindComponent('TerminalHost'));
      AssertEquals('selecting terminal leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting terminal selects the terminal window',
        BottomBar.ActiveWindow = (ChildNamed('TerminalWin') as TTyToolWindow));
    end
    else if I = 3 then
    begin
      AssertNull('the tasks host is gone', FForm.FindComponent('TasksHost'));
      AssertEquals('selecting tasks leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting tasks selects the tasks window',
        BottomBar.ActiveWindow = (ChildNamed('TasksWin') as TTyToolWindow));
    end
    else
    begin
      AssertNull('the ' + ShelfHostName(I) + ' is gone',
        FForm.FindComponent(ShelfHostName(I)));
      AssertEquals('only ' + ShelfHostName(I) + ' stays gone', 0,
        VisibleShelfHostCount);
    end;
    AssertEquals('the selection reaches settings', ShelfPageId(I),
      FForm.Settings.LayoutBottomPage);
  end;
  AssertEquals('hidden shelf memos stay components', ExpectedMemoCount,
    CountControls(TTyMemo));
end;

procedure TMainFormViewsTests.ShelfCollapseHidesAllHostsAndRestores;
var
  ActiveBefore: TControl;
  BottomBar: TTyToolWindowBar;
  I: Integer;
  ShownBefore: string;
begin
  BottomBar := ChildNamed('BottomBar') as TTyToolWindowBar;
  ShownBefore := VisibleShelfHostName;
  ActiveBefore := FForm.ActiveControl;
  FForm.StageShelfForTest(FForm.ShelfPageForTest, True);
  AssertEquals('collapsing the shelf hides every old host', 0,
    VisibleShelfHostCount);
  for I := 0 to 7 do
    AssertNull('the ' + ShelfHostName(I) + ' is gone',
      FForm.FindComponent(ShelfHostName(I)));
  AssertTrue('a collapsed output memo stays addressable',
    ChildNamed('OutputMemo') is TTyMemo);
  AssertTrue('a collapsed problems tree stays addressable',
    ChildNamed('ProblemsTree') is TTyTreeView);
  AssertEquals('hidden shelf memos stay components', ExpectedMemoCount,
    CountControls(TTyMemo));
  AssertTrue('the collapse reaches settings',
    FForm.Settings.LayoutBottomCollapsed);
  FForm.Poll;
  AssertEquals('a collapsed poll keeps none visible', 0,
    VisibleShelfHostCount);
  AssertTrue('a collapsed poll never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
  FForm.StageShelfForTest(FForm.ShelfPageForTest, False);
  if ShownBefore = '' then
  begin
    AssertEquals('expanding the migrated output leaves no old host visible', 0,
      VisibleShelfHostCount);
    AssertEquals('expanding keeps the output page', 'output',
      FForm.ShelfPageForTest);
    AssertTrue('expanding keeps the output window selected',
      BottomBar.ActiveWindow = (ChildNamed('OutputWin') as TTyToolWindow));
  end
  else
  begin
    AssertEquals('expanding restores a single host', 1,
      VisibleShelfHostCount);
    AssertEquals('expanding restores the previous page', ShownBefore,
      VisibleShelfHostName);
  end;
  AssertFalse('the restore reaches settings',
    FForm.Settings.LayoutBottomCollapsed);
end;

procedure TMainFormViewsTests.LeftSidebarCollapseHidesHostAndSplitter;
var
  ActiveBefore: TControl;
begin
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertTrue('the project window lives in the left bar',
    ChildNamed('ProjectWin').Parent = ChildNamed('LeftBar'));
  AssertTrue('the projects tree lives inside the project window',
    LivesInside(ChildNamed('ProjectsTree'), ChildNamed('ProjectWin')));
  AssertTrue('the outline section lives in Explorer',
    LivesInside(ChildNamed('OutlineSection'), ChildNamed('FilesWin')));
  AssertTrue('the outline tree lives inside the outline section',
    LivesInside(ChildNamed('OutlineTree'), ChildNamed('OutlineSection')));
  AssertTrue('its splitter starts open',
    ChildNamed('ProjectSplitter').Visible);
  ActiveBefore := FForm.ActiveControl;
  (ChildNamed('LeftBar') as TTyToolWindowBar).Collapsed := True;
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertFalse('collapsing hides its splitter',
    ChildNamed('ProjectSplitter').Visible);
  AssertTrue('the code host stays visible',
    ChildNamed('CodeHost').Visible);
  AssertEquals('the code host keeps the remainder', Ord(alClient),
    Ord(ChildNamed('CodeHost').Align));
  AssertTrue('the hidden projects tree stays addressable',
    ChildNamed('ProjectsTree') is TTyTreeView);
  AssertTrue('the collapse reaches settings',
    FForm.Settings.LayoutLeftCollapsed);
  FForm.Poll;
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertTrue('a sidebar poll never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
  (ChildNamed('LeftBar') as TTyToolWindowBar).Collapsed := False;
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertTrue('expanding restores its splitter',
    ChildNamed('ProjectSplitter').Visible);
  AssertFalse('the restore reaches settings',
    FForm.Settings.LayoutLeftCollapsed);
end;

procedure TMainFormViewsTests.RightSidebarCollapseHidesBothHosts;
var
  ActiveBefore: TControl;
begin
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the search results live inside the search window',
    LivesInside(ChildNamed('ResultsTree'), ChildNamed('SearchWin')));
  AssertTrue('the search window lives in the left bar',
    ChildNamed('SearchWin').Parent = ChildNamed('LeftBar'));
  AssertNull('the rename window is gone', FForm.FindComponent('RenameWin'));
  AssertTrue('the rename box waits outside the bars',
    ChildNamed('RenameFrame').Parent = ChildNamed('Surface'));
  ActiveBefore := FForm.ActiveControl;
  (ChildNamed('RightBar') as TTyToolWindowBar).Collapsed := True;
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the code host stays visible',
    ChildNamed('CodeHost').Visible);
  AssertEquals('the code host keeps the remainder', Ord(alClient),
    Ord(ChildNamed('CodeHost').Align));
  AssertTrue('the hidden search results stay addressable',
    ChildNamed('ResultsTree') is TTyTreeView);
  AssertNull('no rename memo is left', FForm.FindComponent('RenameMemo'));
  AssertTrue('the collapse reaches settings',
    FForm.Settings.LayoutRightCollapsed);
  FForm.Poll;
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('a sidebar poll never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
  (ChildNamed('RightBar') as TTyToolWindowBar).Collapsed := False;
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertFalse('the restore reaches settings',
    FForm.Settings.LayoutRightCollapsed);
end;

procedure TMainFormViewsTests.
  AllFourSidebarCombinationsLeaveCodeHostWithRemainder;
begin
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the projects tree lives inside the project window',
    LivesInside(ChildNamed('ProjectsTree'), ChildNamed('ProjectWin')));
  AssertTrue('the project window lives in the left bar',
    ChildNamed('ProjectWin').Parent = ChildNamed('LeftBar'));
  AssertTrue('the outline tree lives inside the outline section',
    LivesInside(ChildNamed('OutlineTree'), ChildNamed('OutlineSection')));
  AssertTrue('the outline section lives in Explorer',
    LivesInside(ChildNamed('OutlineSection'), ChildNamed('FilesWin')));
  AssertTrue('the search results live inside the search window',
    LivesInside(ChildNamed('ResultsTree'), ChildNamed('SearchWin')));
  AssertTrue('the search window lives in the left bar',
    ChildNamed('SearchWin').Parent = ChildNamed('LeftBar'));
  AssertNull('the rename window is gone', FForm.FindComponent('RenameWin'));
  AssertTrue('the rename box waits outside the bars',
    ChildNamed('RenameFrame').Parent = ChildNamed('Surface'));
  AssertTrue('the code host stays visible with both open',
    ChildNamed('CodeHost').Visible);
  AssertEquals('the code host keeps the remainder', Ord(alClient),
    Ord(ChildNamed('CodeHost').Align));
  (ChildNamed('LeftBar') as TTyToolWindowBar).Collapsed := True;
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the code host stays visible with left collapsed',
    ChildNamed('CodeHost').Visible);
  AssertTrue('the hidden projects tree stays addressable',
    ChildNamed('ProjectsTree') is TTyTreeView);
  (ChildNamed('RightBar') as TTyToolWindowBar).Collapsed := True;
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the code host stays visible with both collapsed',
    ChildNamed('CodeHost').Visible);
  (ChildNamed('LeftBar') as TTyToolWindowBar).Collapsed := False;
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the code host stays visible with right collapsed',
    ChildNamed('CodeHost').Visible);
  (ChildNamed('RightBar') as TTyToolWindowBar).Collapsed := False;
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the code host stays visible with both restored',
    ChildNamed('CodeHost').Visible);
  AssertEquals('hidden side memos stay components', ExpectedMemoCount,
    CountControls(TTyMemo));
end;

procedure TMainFormViewsTests.TitlebarMenuLeavesDragSpace;
begin
  AssertTrue('the menu lives in the titlebar',
    ChildNamed('MenuBar').Parent = ChildNamed('AppTitleBar'));
  AssertTrue('the menu shrinks to fit',
    (ChildNamed('MenuBar') as TTyMenuBar).AutoSizeWidth);
  AssertTrue('the menu leaves drag space before the command center',
    ChildNamed('MenuBar').Left + ChildNamed('MenuBar').Width <
    ChildNamed('CommandCenterButton').Left);
  AssertNull('the form menu stays empty', FForm.Menu);
  AssertNull('the titlebar holds no left button',
    FForm.FindComponent('LeftCollapseButton'));
  AssertNull('the titlebar holds no right button',
    FForm.FindComponent('RightCollapseButton'));
end;

const
  DesignTestHostPath = 'C:\fake\tyfpcode-designerhost.exe';
  DesignTestSessionId = 'design-test-1';
  DesignTestProfileKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';
  DesignTestButtonProfileKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4,atflatcontrols@a11815006f884f20625ba3aacedf18ef1f72ecf7|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';

procedure TMainFormViewsTests.InstallDesignHost;
begin
  FDesignProcesses := TFakeProcessFactory.Create;
  FDesignProcessesRef := FDesignProcesses;
  FForm.InstallDesignerTestHost(FDesignProcessesRef, DesignTestHostPath,
    DesignTestSessionId, DesignTestProfileKey);
end;

function TMainFormViewsTests.WriteFormFixture(const ADirectory,
  ABase: string): string;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(ADirectory) + ABase +
    '.lfm',
    'object Form1: TTyForm'#10 +
    '  Left = 0'#10 +
    '  Height = 320'#10 +
    '  Top = 0'#10 +
    '  Width = 480'#10 +
    '  Caption = ''Form1'''#10 +
    '  ClientHeight = 320'#10 +
    '  ClientWidth = 480'#10 +
    'end'#10);
  Result := IncludeTrailingPathDelimiter(ADirectory) + ABase + '.pas';
  WriteTestFile(Result,
    'unit ' + ABase + ';'#10'interface'#10'implementation'#10'end.'#10);
end;

function TMainFormViewsTests.DesignMemoText: string;
begin
  Result := (ChildNamed('DesignMemo') as TTyMemo).Lines.Text;
end;

function TMainFormViewsTests.LastDesignCorrelation(
  AIndex: Integer): Int64;
var
  Reason: string;
  Request: TTyDesignerRequest;
begin
  AssertNotNull('the designer host is running',
    FDesignProcesses.LastRunner);
  AssertTrue('a designer request reaches the host',
    FDesignProcesses.LastRunner.Written.Count > AIndex);
  AssertTrue('the designer request decodes',
    DecodeDesignerRequest(
      FDesignProcesses.LastRunner.Written[AIndex], Request, Reason));
  Result := Request.Correlation;
end;

procedure TMainFormViewsTests.AnswerDesignRequest(ACorrelation, ADesign,
  AFrame: Int64; const APayload: string);
var
  Response: TTyDesignerResponse;
begin
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoOk;
  Response.Correlation := ACorrelation;
  Response.SessionId := DesignTestSessionId;
  Response.SessionGeneration := FForm.DesignerClient.SessionGeneration;
  Response.LfmDocumentVersion := FForm.DesignerLfmVersion;
  Response.DesignRevision := ADesign;
  Response.FrameGeneration := AFrame;
  Response.Payload := APayload;
  FDesignProcesses.LastRunner.QueueChunk(
    UTF8String(Response.Encode + #10));
  FForm.Poll;
end;

procedure TMainFormViewsTests.DriveDesignToReady;
var
  FrameId, OpenId, SceneId: Int64;
begin
  AssertTrue('the form unit opens its design side',
    FForm.DesignerOpenActiveDocument);
  FForm.Poll;
  OpenId := LastDesignCorrelation(0);
  AnswerDesignRequest(OpenId, 1, 1, 'scene-form1');
  FrameId := LastDesignCorrelation(1);
  SceneId := LastDesignCorrelation(2);
  AnswerDesignRequest(FrameId, 1, 2, 'frame-form1');
  AnswerDesignRequest(SceneId, 1, 2, 'scene-form1');
end;

procedure TMainFormViewsTests.DesignViewShowsMatchingRevisionsBesideCode;
var
  ActiveBefore: TControl;
  PasPath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views design ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  ActiveBefore := FForm.ActiveControl;
  DriveDesignToReady;
  AssertEquals('the client tracks the design revision', Int64(1),
    FForm.DesignerClient.DesignRevision);
  AssertEquals('the client tracks the frame generation', Int64(2),
    FForm.DesignerClient.FrameGeneration);
  AssertEquals('the session mirrors the design revision', Int64(1),
    FForm.DesignerDesignRevision);
  AssertEquals('the session mirrors the frame generation', Int64(2),
    FForm.DesignerFrameGeneration);
  AssertTrue('the view reports the match',
    Pos('match', DesignMemoText) > 0);
  AssertTrue('the view names the design revision',
    Pos('design 1', DesignMemoText) > 0);
  AssertTrue('the view names the frame generation',
    Pos('frame 2', DesignMemoText) > 0);
  AssertTrue('the design side is visible beside the code',
    ChildNamed('DesignHost').Visible);
  AssertTrue('the code side stays visible',
    ChildNamed('CodeHost').Visible);
  AssertTrue('a design refresh never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormViewsTests.DesignViewKillRecoversWithLfmUnchanged;
var
  AcceptedBefore: string;
  ActiveBefore: TControl;
  FrameId, OpenId, SceneId: Int64;
  LfmAfter, LfmBefore: RawByteString;
  LfmPath, PasPath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designkill ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  LfmBefore := ReadTestFile(LfmPath);
  AcceptedBefore := FForm.DesignerLastValidLfm;
  AssertTrue('the open lfm is accepted', AcceptedBefore <> '');
  ActiveBefore := FForm.ActiveControl;
  FDesignProcesses.LastRunner.QueueExit(1);
  FForm.Poll;
  AssertEquals('death restarts the host without restarting the IDE', 2,
    FDesignProcesses.CreatedCount);
  AssertEquals('the generation bumps on death', Int64(2),
    FForm.DesignerClient.SessionGeneration);
  AssertTrue('death degrades the view with a restart offer',
    Pos('Restart', DesignMemoText) > 0);
  AssertTrue('death degrades the view with a safe mode offer',
    Pos('Safe Mode', DesignMemoText) > 0);
  AssertTrue('death keeps the lfm revision on screen',
    Pos('kept', DesignMemoText) > 0);
  AssertTrue('the restart offer reopens the form',
    FForm.DesignerRestart);
  FForm.Poll;
  OpenId := LastDesignCorrelation(0);
  AnswerDesignRequest(OpenId, 1, 1, 'scene-form1');
  FrameId := LastDesignCorrelation(1);
  SceneId := LastDesignCorrelation(2);
  AnswerDesignRequest(FrameId, 1, 2, 'frame-form1');
  AnswerDesignRequest(SceneId, 1, 2, 'scene-form1');
  AssertEquals('the design revision matches after recovery', Int64(1),
    FForm.DesignerDesignRevision);
  AssertEquals('the frame generation matches after recovery', Int64(2),
    FForm.DesignerFrameGeneration);
  AssertTrue('the recovered view reports the match',
    Pos('match', DesignMemoText) > 0);
  LfmAfter := ReadTestFile(LfmPath);
  AssertTrue('the lfm file survives the crash',
    LfmAfter = LfmBefore);
  AssertEquals('the last accepted lfm survives the crash',
    AcceptedBefore, FForm.DesignerLastValidLfm);
  AssertTrue('recovery never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

function TMainFormViewsTests.DesignCreatedLfm(
  const ABase: string): string;
begin
  Result := StringReplace(ABase,
    '  Caption = ''Form1''',
    '  Caption = ''Form1'''#10 +
    '  object M19Button2: TATButton'#10 +
    '    Left = 24'#10 +
    '    Height = 40'#10 +
    '    Top = 24'#10 +
    '    Width = 160'#10 +
    '    Caption = ''Button'''#10 +
    '  end', []);
end;

procedure TMainFormViewsTests.DesignAnswerMutate(ACorrelation, ADesign,
  AFrame: Int64; const APayload: string);
var
  Response: TTyDesignerResponse;
begin
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoOk;
  Response.Correlation := ACorrelation;
  Response.SessionId := DesignTestSessionId;
  Response.SessionGeneration := FForm.DesignerClient.SessionGeneration;
  Response.LfmDocumentVersion := FForm.DesignerLfmVersion;
  Response.DesignRevision := ADesign;
  Response.FrameGeneration := AFrame;
  Response.Payload := APayload;
  FDesignProcesses.LastRunner.QueueChunk(
    UTF8String(Response.Encode + #10));
  FForm.Poll;
end;

procedure TMainFormViewsTests.DesignAnswerMissing(ACorrelation: Int64;
  const APayload: string);
var
  Response: TTyDesignerResponse;
begin
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoProtocolError;
  Response.Correlation := ACorrelation;
  Response.SessionId := DesignTestSessionId;
  Response.SessionGeneration := FForm.DesignerClient.SessionGeneration;
  Response.LfmDocumentVersion := FForm.DesignerLfmVersion;
  Response.Reason :=
    'the lfm names a missing component class "TNoSuchClass".';
  Response.Payload := APayload;
  FDesignProcesses.LastRunner.QueueChunk(
    UTF8String(Response.Encode + #10));
  FForm.Poll;
end;

procedure TMainFormViewsTests.DesignAnswerScene(ADesign,
  AFrame: Int64; const APayload: string);
var
  ReasonText: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  WrittenIndex: Integer;
begin
  WrittenIndex := FDesignProcesses.LastRunner.Written.Count;
  FForm.DesignerClient.RequestScene;
  FForm.Poll;
  AssertTrue('the scene read reaches the host',
    DecodeDesignerRequest(
      FDesignProcesses.LastRunner.Written[WrittenIndex], Request,
      ReasonText));
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoOk;
  Response.Correlation := Request.Correlation;
  Response.SessionId := DesignTestSessionId;
  Response.SessionGeneration := FForm.DesignerClient.SessionGeneration;
  Response.LfmDocumentVersion := FForm.DesignerLfmVersion;
  Response.DesignRevision := ADesign;
  Response.FrameGeneration := AFrame;
  Response.Payload := APayload;
  FDesignProcesses.LastRunner.QueueChunk(
    UTF8String(Response.Encode + #10));
  FForm.Poll;
end;

procedure TMainFormViewsTests.DesignCreateCommitsNewButtonAndWritesLfm;
var
  ActiveBefore: TControl;
  CreateId: Int64;
  CreatedText: string;
  LfmPath, PasPath: string;
  Written: Integer;
begin
  FRoot := CreateTestDirectory('tyfpcode views designcreate ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  ActiveBefore := FForm.ActiveControl;
  AssertTrue('the form accepts gestures', FForm.DesignerCanMutate);
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  Written := FDesignProcesses.LastRunner.Written.Count;
  CreateId := FForm.DesignerCreateComponent('TATButton', 'M19Button2',
    'M19Form');
  AssertTrue('the create reaches the host', CreateId > 0);
  AssertEquals('exactly one line reaches the host', Written + 1,
    FDesignProcesses.LastRunner.Written.Count);
  CreatedText := DesignCreatedLfm(string(ReadTestFile(LfmPath)));
  DesignAnswerMutate(CreateId, 2, 2, CreatedText);
  AssertEquals('the create advances the design revision', Int64(2),
    FForm.DesignerDesignRevision);
  AssertTrue('the lfm file carries the new button',
    Pos('M19Button2', string(ReadTestFile(LfmPath))) > 0);
  AssertTrue('the history holds the create', FForm.DesignerHistoryCanUndo);
  AssertTrue('the selection names the new button',
    FForm.DesignerSelectedPrimary = 'M19Button2');
  AssertTrue('interaction never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormViewsTests.DesignMovePlusUndoRestoresExactBytes;
var
  BeforeMove, MovedText: string;
  CreateId, MoveId: Int64;
  LfmPath, PasPath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designundo ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  CreateId := FForm.DesignerCreateComponent('TATButton', 'M19Button2',
    'M19Form');
  DesignAnswerMutate(CreateId, 2, 2,
    DesignCreatedLfm(string(ReadTestFile(LfmPath))));
  BeforeMove := string(ReadTestFile(LfmPath));
  MoveId := FForm.DesignerMoveComponent('M19Button2', 10, 5);
  AssertTrue('the move reaches the host', MoveId > 0);
  MovedText := StringReplace(BeforeMove, 'Left = 24', 'Left = 34', []);
  MovedText := StringReplace(MovedText, 'Top = 24', 'Top = 29', []);
  DesignAnswerMutate(MoveId, 3, 3, MovedText);
  AssertTrue('the moved file differs',
    string(ReadTestFile(LfmPath)) <> BeforeMove);
  AssertTrue('undo restores', FForm.DesignerUndo);
  AssertEquals('the exact before bytes return', BeforeMove,
    string(ReadTestFile(LfmPath)));
  AssertTrue('redo reapplies', FForm.DesignerRedo);
  AssertEquals('the moved bytes return', MovedText,
    string(ReadTestFile(LfmPath)));
end;

procedure TMainFormViewsTests.DesignStaleCommitRefusesByName;
var
  FirstId, SecondId: Int64;
  FirstText, SecondText: string;
  LfmPath, PasPath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designstale ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  FirstId := FForm.DesignerCreateComponent('TATButton', 'M19Button2',
    'M19Form');
  SecondId := FForm.DesignerCreateComponent('TATButton', 'M19Button3',
    'M19Form');
  AssertTrue('both creates reach the host', (FirstId > 0) and (SecondId > 0));
  FirstText := DesignCreatedLfm(string(ReadTestFile(LfmPath)));
  SecondText := StringReplace(FirstText, 'M19Button2', 'M19Button3',
    [rfReplaceAll]);
  DesignAnswerMutate(FirstId, 2, 2, FirstText);
  DesignAnswerMutate(SecondId, 2, 2, SecondText);
  AssertTrue('the first lfm wins',
    Pos('M19Button2', string(ReadTestFile(LfmPath))) > 0);
  AssertTrue('the stale second never lands',
    Pos('M19Button3', string(ReadTestFile(LfmPath))) = 0);
  AssertTrue('the stale prepare degrades with its reason',
    Pos('stale', FForm.DesignerStateName + DesignMemoText) > 0);
end;

procedure TMainFormViewsTests.DesignInvalidLfmDisablesMutatingCommands;
var
  CreateId: Int64;
  LfmPath, PasPath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designinvalid ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  AssertTrue('the form accepts gestures', FForm.DesignerCanMutate);
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  WriteTestFile(LfmPath, 'not an lfm at all');
  FForm.Poll;
  AssertFalse('invalid text disables mutation', FForm.DesignerCanMutate);
  CreateId := FForm.DesignerCreateComponent('TATButton', 'M19Button2',
    'M19Form');
  AssertEquals('a guarded create issues nothing', 0, CreateId);
end;

procedure TMainFormViewsTests.DesignCreateEventCommitsPascalPlusLfmAndNavigates;
var
  CreateId: Int64;
  CreatedText: string;
  LfmPath, PasPath: string;
  Written: Integer;
begin
  FRoot := CreateTestDirectory('tyfpcode views designevent ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  AssertTrue('the form accepts gestures', FForm.DesignerCanMutate);
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  Written := FDesignProcesses.LastRunner.Written.Count;
  CreateId := FForm.DesignerCreateEvent('Form1', 'OnClick');
  AssertTrue('the create-event reaches the host', CreateId > 0);
  AssertEquals('exactly one line reaches the host', Written + 1,
    FDesignProcesses.LastRunner.Written.Count);
  CreatedText := StringReplace(string(ReadTestFile(LfmPath)),
    '  Caption = ''Form1''',
    '  Caption = ''Form1'''#10 + '  OnClick = Form1Click', []);
  DesignAnswerMutate(CreateId, 2, 2, CreatedText);
  AssertTrue('the lfm file carries the handler',
    Pos('Form1Click', string(ReadTestFile(LfmPath))) > 0);
  AssertTrue('the history holds the create', FForm.DesignerHistoryCanUndo);
end;

procedure TMainFormViewsTests.DesignStaleEventRefusesWithNothingWritten;
var
  BeforeText: string;
  CreateId, SecondId: Int64;
  CreatedText: string;
  LfmPath, PasPath: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designeventstale ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  BeforeText := string(ReadTestFile(LfmPath));
  CreateId := FForm.DesignerCreateEvent('Form1', 'OnClick');
  SecondId := FForm.DesignerCreateComponent('TATButton', 'M19Button2',
    'M19Form');
  AssertTrue('both requests reach the host', (CreateId > 0) and
    (SecondId > 0));
  CreatedText := StringReplace(BeforeText, '  Caption = ''Form1''',
    '  Caption = ''Form1'''#10 + '  OnClick = Form1Click', []);
  DesignAnswerMutate(CreateId, 2, 2, CreatedText);
  DesignAnswerMutate(SecondId, 2, 2, BeforeText);
  AssertTrue('the first lfm wins',
    Pos('Form1Click', string(ReadTestFile(LfmPath))) > 0);
end;

procedure TMainFormViewsTests.DesignRenameSwapsBothFilesAndUndoesBoth;
var
  BeforeText: string;
  LfmPath, PasPath: string;
  RenameId: Int64;
  RenamedText: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designrename ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  BeforeText := string(ReadTestFile(LfmPath));
  RenameId := FForm.DesignerRenameComponent('Form1', 'Form1Renamed');
  AssertTrue('the rename reaches the host', RenameId > 0);
  RenamedText := StringReplace(BeforeText, 'Form1', 'Form1Renamed',
    [rfReplaceAll]);
  DesignAnswerMutate(RenameId, 2, 2, RenamedText);
  AssertTrue('the renamed lfm lands',
    Pos('Form1Renamed', string(ReadTestFile(LfmPath))) > 0);
  AssertTrue('undo restores', FForm.DesignerUndo);
  AssertEquals('the exact before bytes return', BeforeText,
    string(ReadTestFile(LfmPath)));
end;

procedure TMainFormViewsTests.DesignMissingClassRendersUnresolvedWithMutationDisabled;
var
  LfmPath, PasPath: string;
  MissingText: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designmissing ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  MissingText :=
    'object Form1: TTyForm'#10 +
    '  object Ghost: TNoSuchClass'#10 +
    '  end'#10 +
    'end'#10;
  WriteTestFile(LfmPath, MissingText);
  FForm.Poll;
  AssertFalse('a missing class disables mutation',
    FForm.DesignerCanMutate);
  AssertTrue('the session names the missing class',
    Pos('Unresolved', FForm.DesignerStateName) > 0);
  AssertTrue('the missing class is offered as an action',
    Pos('TNoSuchClass', DesignMemoText) > 0);
end;

procedure TMainFormViewsTests.ResolvingGenerationReopensMissingFormReady;
var
  LfmPath, PasPath, ResolvedText: string;
  ReopenId: Int64;
begin
  FRoot := CreateTestDirectory('tyfpcode views designresolve ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  WriteTestFile(LfmPath,
    'object Form1: TTyForm'#10 +
    '  object Ghost: TResolvingWidget'#10 +
    '  end'#10 +
    'end'#10);
  FForm.Poll;
  AssertTrue('the session waits unresolved',
    Pos('Unresolved', FForm.DesignerStateName) > 0);
  AssertTrue('the resolving generation reopens the missing form',
    FForm.DesignerApplyResolvingGeneration('TResolvingWidget',
      DesignTestProfileKey, 7));
  ReopenId := LastDesignCorrelation(
    FDesignProcesses.LastRunner.Written.Count - 1);
  ResolvedText :=
    'object Form1: TTyForm'#10 +
    '  object OkButton: TATButton'#10 +
    '  end'#10 +
    'end'#10;
  WriteTestFile(LfmPath, ResolvedText);
  AnswerDesignRequest(ReopenId, 1, 1, ResolvedText);
  FForm.Poll;
  AssertTrue('the reopened session is ready',
    Pos('Ready', FForm.DesignerStateName) > 0);
  AssertTrue('mutation is enabled again', FForm.DesignerCanMutate);
end;

procedure TMainFormViewsTests.SafeModeRendersMinimalKeyWithFailingClassAndLog;
var
  ActiveKey, LogPath, MinimalKey, PasPath: string;
  ReopenId: Int64;
begin
  FRoot := CreateTestDirectory('tyfpcode views designsafe ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  MinimalKey := DesignTestProfileKey;
  ActiveKey := DesignTestButtonProfileKey;
  LogPath := IncludeTrailingPathDelimiter(FRoot) +
    'generation-9' + PathDelim + 'generation.log';
  AssertTrue('safe diagnostics shows',
    FForm.DesignerShowSafeDiagnostics(ActiveKey, MinimalKey,
      'TBrokenWidget', 'BrokenPkg', 'init exception', LogPath));
  AssertTrue('the safe diagnostics text names the minimal key',
    Pos('Minimal profile', FForm.DesignerSafeDiagnostics) > 0);
  AssertTrue('the safe diagnostics text names the failing class',
    Pos('TBrokenWidget', FForm.DesignerSafeDiagnostics) > 0);
  AssertTrue('the safe diagnostics text names the log path',
    Pos('generation.log', FForm.DesignerSafeDiagnostics) > 0);
  FForm.Poll;
  AssertTrue('the safe view names the minimal profile',
    Pos('Minimal profile', DesignMemoText) > 0);
  AssertTrue('the safe view names the active profile',
    Pos('Active profile', DesignMemoText) > 0);
  AssertTrue('the safe view names the failing class',
    Pos('TBrokenWidget', DesignMemoText) > 0);
  AssertTrue('the safe view names the log path',
    Pos('generation.log', DesignMemoText) > 0);
  AssertFalse('mutation stays disabled in safe mode',
    FForm.DesignerCanMutate);
  AssertTrue('the resolving reopen succeeds',
    FForm.DesignerApplyResolvingGeneration('TBrokenWidget', MinimalKey,
      7));
  ReopenId := LastDesignCorrelation(
    FDesignProcesses.LastRunner.Written.Count - 1);
  AnswerDesignRequest(ReopenId, 1, 1, 'scene-form1');
  FForm.Poll;
  AssertTrue('mutation returns only in Ready',
    FForm.DesignerCanMutate);
end;

procedure TMainFormViewsTests.DesignStructureTextNamesTheButton;
var
  CreateId: Int64;
  CreatedText: string;
  LfmPath, PasPath: string;
  ScenePayload: string;
begin
  FRoot := CreateTestDirectory('tyfpcode views designstructure ');
  PasPath := WriteFormFixture(FRoot, 'unit1');
  InstallDesignHost;
  AssertTrue('the fixture opens', FForm.OpenDocument(PasPath));
  DriveDesignToReady;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  CreateId := FForm.DesignerCreateComponent('TATButton', 'M19Button2',
    'M19Form');
  CreatedText := DesignCreatedLfm(string(ReadTestFile(LfmPath)));
  DesignAnswerMutate(CreateId, 2, 2, CreatedText);
  AssertTrue('the created button lands', Pos('M19Button2', CreatedText) > 0);
  ScenePayload :=
    '{"kind":"scene","component":"Form1","design":2,"children":[' +
    '{"name":"M19Button2","class":"TATButton","parent":"Form1"}]}';
  DesignAnswerScene(2, 2, ScenePayload);
  AssertTrue('the structure names the button',
    Pos('M19Button2', FForm.DesignerStructureText('M19')) > 0);
end;

procedure TMainFormViewsTests.DebugStopRendersLocationPlusStackPlusLocals;
var
  MemoText: string;
begin
  AssertTrue('the debug stop renders',
    FForm.DebugNoteStopped('session-1', 'main.pas(42)', 'main::Run',
      'Counter=1', 1));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the stop renders the location',
    Pos('main.pas(42)', MemoText) > 0);
  AssertTrue('the stop renders the shallow stack',
    Pos('main::Run', MemoText) > 0);
  AssertTrue('the stop renders locals',
    Pos('Counter=1', MemoText) > 0);
  AssertTrue('the location precedes the stack',
    Pos('main.pas(42)', MemoText) < Pos('main::Run', MemoText));
  AssertTrue('the stack precedes locals',
    Pos('main::Run', MemoText) < Pos('Counter=1', MemoText));
end;

procedure TMainFormViewsTests.DebugLateEpochNeverRepaints;
var
  BeforeText, MemoText: string;
  Reason: string;
begin
  AssertTrue('the fresh stop renders',
    FForm.DebugNoteStopped('session-1', 'main.pas(42)', 'main::Run',
      'Counter=1', 2));
  BeforeText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertFalse('a late result from the prior epoch never accepts',
    FForm.DebugTryAcceptResult('session-1', 1, Reason));
  AssertTrue('the refusal names StopEpoch',
    Pos('StopEpoch', Reason) > 0);
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertEquals('a late epoch never repaints', BeforeText, MemoText);
end;

procedure TMainFormViewsTests.DebugConsoleEvaluationWithCallsRefuses;
var
  Reason: string;
begin
  AssertFalse('console evaluation with calls refuses',
    FForm.DebugEvaluate('Foo(1)', Reason));
  AssertTrue('the refusal names the call policy',
    Pos('call', Reason) > 0);
end;

procedure TMainFormViewsTests.TestDebugLinkKeepsRunningTestWhileStopped;
var
  MemoText: string;
begin
  AssertTrue('the test run renders',
    FForm.TestNoteRun('TMathTests', 'TMathTests.Adds=passed'));
  AssertTrue('the debug link binds its session',
    FForm.TestDebugLink('TMathTests.Adds', 'dbg-1'));
  AssertTrue('the debug stop renders',
    FForm.DebugNoteStopped('dbg-1', 'main.pas(42)', 'main::Run',
      'Counter=1', 1));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the stopped test stays linked',
    FForm.TestDebugLinkedTest = 'TMathTests.Adds');
  AssertTrue('the stop renders the location',
    Pos('main.pas(42)', MemoText) > 0);
end;

procedure TMainFormViewsTests.TestRunRendersGroupedResults;
var
  MemoText: string;
begin
  AssertTrue('the test run renders',
    FForm.TestNoteRun('TMathTests', 'TMathTests.Adds=passed'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the run renders the suite group',
    Pos('TMathTests', MemoText) > 0);
  AssertTrue('the run renders the test result',
    Pos('TMathTests.Adds=passed', MemoText) > 0);
end;

procedure TMainFormViewsTests.TestFilterNarrowsByState;
var
  MemoText: string;
begin
  AssertTrue('the full run renders',
    FForm.TestNoteRun('TMathTests', 'TMathTests.Adds=passed'));
  AssertTrue('the narrowed run renders',
    FForm.TestApplyFilter('passed'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the filter keeps the matching state',
    Pos('passed', MemoText) > 0);
  AssertTrue('the filter renders nothing foreign',
    Pos('failed', MemoText) = 0);
end;

procedure TMainFormViewsTests.TestStaleMarksAfterEdit;
var
  MemoText: string;
begin
  AssertTrue('the test run renders',
    FForm.TestNoteRun('TMathTests', 'TMathTests.Adds=passed'));
  AssertTrue('the edit marks the entry stale',
    FForm.TestNoteSourceChanged('TMathTests', 'TMathTests.Adds'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the stale mark names the test',
    Pos('TMathTests.Adds', MemoText) > 0);
  AssertTrue('the entry marks stale visibly',
    Pos('stale', MemoText) > 0);
end;

procedure TMainFormViewsTests.DiagSummaryRendersFunctionsPlusHotPath;
var
  MemoText: string;
begin
  AssertTrue('the diagnostics summary renders',
    FForm.DiagRenderSummary('main 100', 'main>Render', 0, ''));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the summary renders functions',
    Pos('main 100', MemoText) > 0);
  AssertTrue('the summary renders the hot path',
    Pos('main>Render', MemoText) > 0);
  AssertTrue('the summary keeps its loss row visible',
    Pos('Loss:', MemoText) > 0);
end;

procedure TMainFormViewsTests.DiagLeakRendersGroupPlusSourceSpan;
var
  MemoText: string;
begin
  AssertTrue('the diagnostics leak renders',
    FForm.DiagRenderLeak('main::Alloc', 'heap.pas(42)', 128, 0, ''));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the leak renders its group',
    Pos('main::Alloc', MemoText) > 0);
  AssertTrue('the leak renders its source span',
    Pos('heap.pas(42)', MemoText) > 0);
  AssertTrue('the leak keeps its loss row visible',
    Pos('Loss:', MemoText) > 0);
end;

procedure TMainFormViewsTests.DiagLostEventsRenderVisibly;
var
  MemoText: string;
begin
  AssertTrue('program output stays on its own channel',
    FForm.DiagNoteProgramOutput('hello from target'));
  AssertTrue('the collector log stays on its own channel',
    FForm.DiagNoteCollectorLog('collector started'));
  AssertTrue('the diagnostics summary renders with loss',
    FForm.DiagRenderSummary('main 100', 'main>Render', 7,
      'trace storage hit its byte bound'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('lost events render visibly',
    Pos('7 events dropped', MemoText) > 0);
  AssertTrue('the loss reason renders visibly',
    Pos('byte bound', MemoText) > 0);
  AssertTrue('the program channel never leaks into the view',
    Pos('hello from target', MemoText) = 0);
  AssertTrue('the collector channel keeps its own entry',
    FForm.DiagCollectorLogCount = 1);
  AssertTrue('the collector entry keeps its text',
    Pos('collector started', FForm.DiagCollectorLogText(0)) > 0);
end;

procedure TMainFormViewsTests.ExtListRendersPhase;
var
  MemoText: string;
begin
  AssertTrue('the extension list renders',
    FForm.ExtRenderList('demo-ext', 'Activated'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the list names the extension',
    Pos('demo-ext', MemoText) > 0);
  AssertTrue('the list names its phase',
    Pos('Activated', MemoText) > 0);
end;

procedure TMainFormViewsTests.ExtRemoteRendersTextPlusCommand;
var
  MemoText: string;
begin
  AssertTrue('the remote view renders',
    FForm.ExtRenderRemote('demo-view', 'demo-ext.hello', 2, 2));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the view renders its text',
    Pos('demo-view', MemoText) > 0);
  AssertTrue('the view renders its command',
    Pos('demo-ext.hello', MemoText) > 0);
  AssertTrue('a fresh generation hides the placeholder',
    Pos('Unavailable', MemoText) = 0);
end;

procedure TMainFormViewsTests.ExtCrashedRendersUnavailable;
var
  MemoText: string;
begin
  AssertTrue('a crashed extension renders',
    FForm.ExtRenderUnavailable(
      'the extension crashed and was quarantined.'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the crash renders its placeholder visibly',
    Pos('Unavailable', MemoText) > 0);
  AssertTrue('the placeholder names the crash',
    Pos('crashed', MemoText) > 0);
end;

procedure TMainFormViewsTests.SdkScaffoldRendersPlanRows;
var
  MemoText: string;
begin
  AssertTrue('the sdk scaffold renders',
    FForm.SdkRenderScaffold('demo-ext',
      ['demo-ext.pas', 'demo-ext.json', 'README.md']));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the scaffold names the extension',
    Pos('demo-ext', MemoText) > 0);
  AssertTrue('the scaffold names the unit plan',
    Pos('demo-ext.pas', MemoText) > 0);
  AssertTrue('the scaffold names the manifest plan',
    Pos('demo-ext.json', MemoText) > 0);
end;

procedure TMainFormViewsTests.SdkBindingsRenderUnitPreview;
var
  MemoText: string;
begin
  AssertTrue('the sdk bindings render',
    FForm.SdkRenderBindings('unit demo_ext_bindings;' +
      #10 + 'HELLO demo-ext host-1 1.0' + #10 +
      'LEASE demo-ext host-1'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the bindings preview names the unit',
    Pos('demo_ext_bindings', MemoText) > 0);
  AssertTrue('the bindings preview names hello',
    Pos('HELLO', MemoText) > 0);
  AssertTrue('the bindings preview names the lease',
    Pos('LEASE', MemoText) > 0);
end;

procedure TMainFormViewsTests.SdkDevRootsRenderUnderRoot;
var
  MemoText: string;
begin
  AssertTrue('the sdk dev roots render',
    FForm.SdkRenderDevRoots('C:' + PathDelim + 'dev',
      'C:' + PathDelim + 'dev' + PathDelim + 'extensions',
      'C:' + PathDelim + 'dev' + PathDelim + 'state',
      'C:' + PathDelim + 'dev' + PathDelim + 'logs',
      'C:' + PathDelim + 'dev' + PathDelim + 'traces'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the dev roots name the isolated root',
    Pos('dev', MemoText) > 0);
  AssertTrue('the dev roots name extensions',
    Pos('extensions', MemoText) > 0);
  AssertTrue('the dev roots name traces',
    Pos('traces', MemoText) > 0);
end;

procedure TMainFormViewsTests.SdkTraceRendersRedacted;
var
  MemoText: string;
begin
  AssertTrue('the sdk trace renders',
    FForm.SdkRenderTrace('out', 'session-1',
      'COMMAND demo-ext.run token=abc123-secret', 1));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the secret never shows',
    Pos('abc123-secret', MemoText) = 0);
  AssertTrue('redaction is visible',
    (Pos('***', MemoText) > 0) or
    (Pos('redacted', LowerCase(MemoText)) > 0));
end;

procedure TMainFormViewsTests.SdkContractRendersVerdicts;
var
  MemoText: string;
begin
  AssertTrue('the sdk contract renders',
    FForm.SdkRenderContract('schema hello carries id session and version: pass' +
      #10 + 'stale answers discard: pass' + #10 +
      'verdict: pass with warnings only', True));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the contract names its checks',
    Pos('schema', MemoText) > 0);
  AssertTrue('the contract names its verdict',
    Pos('verdict', LowerCase(MemoText)) > 0);
end;

procedure TMainFormViewsTests.OpsActivationRendersAtomicRows;
var
  MemoText: string;
begin
  AssertTrue('the ops activation renders',
    FForm.OpsRenderActivation('core', 1, 2, False));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('activation names the asset',
    Pos('core', LowerCase(MemoText)) > 0);
  AssertTrue('activation names atomic',
    Pos('atomic', LowerCase(MemoText)) > 0);
  AssertTrue('activation names the new generation',
    Pos('2', MemoText) > 0);
end;

procedure TMainFormViewsTests.OpsBindingRendersExplicitToolchain;
var
  MemoText: string;
begin
  AssertTrue('the ops binding renders',
    FForm.OpsRenderBinding('ws-1', 'tc-1'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('binding names the workspace',
    Pos('ws-1', MemoText) > 0);
  AssertTrue('binding names the explicit toolchain',
    Pos('tc-1', MemoText) > 0);
end;

procedure TMainFormViewsTests.OpsRoutingRendersOwner;
var
  MemoText: string;
begin
  AssertTrue('the ops routing renders',
    FForm.OpsRenderRouting('ws-1', 'owner-1'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('routing names the workspace',
    Pos('ws-1', MemoText) > 0);
  AssertTrue('routing names the owner',
    Pos('owner-1', MemoText) > 0);
end;

procedure TMainFormViewsTests.OpsCliRendersJsonPlusHuman;
var
  MemoText: string;
begin
  AssertTrue('the ops cli renders',
    FForm.OpsRenderCli('doctor', 'doctor ok headless',
      '{"command":"doctor","status":"ok"}'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('cli names the human line',
    Pos('doctor ok', LowerCase(MemoText)) > 0);
  AssertTrue('cli names the json line',
    Pos('"status":"ok"', MemoText) > 0);
end;

procedure TMainFormViewsTests.OpsBundleRendersRedactedManifest;
var
  MemoText: string;
begin
  AssertTrue('the ops bundle renders',
    FForm.OpsRenderBundle('manifest token=abc123-secret'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('the secret never shows',
    Pos('abc123-secret', MemoText) = 0);
  AssertTrue('redaction is visible',
    (Pos('***', MemoText) > 0) or
    (Pos('redacted', LowerCase(MemoText)) > 0));
  AssertTrue('the manifest stays visible',
    Pos('manifest', LowerCase(MemoText)) > 0);
end;

procedure TMainFormViewsTests.OpsIntentRendersOperands;
var
  MemoText: string;
begin
  AssertTrue('the ops intent renders',
    FForm.OpsRenderIntent('proj.lpi', 'main.pas:12:3'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('intent names the operand',
    Pos('proj.lpi', MemoText) > 0);
  AssertTrue('intent names the goto target',
    Pos('main.pas', MemoText) > 0);
end;

procedure TMainFormViewsTests.OpsStagesRenderVerdicts;
var
  MemoText: string;
begin
  AssertTrue('the ops stages render',
    FForm.OpsRenderStages('stage bootstrap-intent ok' + LineEnding +
      'stage editable ok'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('stages name intent',
    Pos('intent', LowerCase(MemoText)) > 0);
  AssertTrue('stages name editable',
    Pos('editable', LowerCase(MemoText)) > 0);
end;

procedure TMainFormViewsTests.OpsShutdownRendersSummary;
var
  MemoText: string;
begin
  AssertTrue('the ops shutdown renders',
    FForm.OpsRenderShutdown('shutdown timeout: recovery preserved, ownership held'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('shutdown names recovery',
    Pos('recovery', LowerCase(MemoText)) > 0);
  AssertTrue('shutdown names ownership',
    Pos('ownership', LowerCase(MemoText)) > 0);
end;

procedure TMainFormViewsTests.OpsLocaleRendersFallbackVisibly;
var
  MemoText: string;
begin
  AssertTrue('the ops locale renders',
    FForm.OpsRenderLocale('ops.shutdown.only-en',
      'Shutdown summary (en fallback): no dirty documents lost.'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('locale names the fallback marker visibly',
    Pos('fallback marker', LowerCase(MemoText)) > 0);
end;

procedure TMainFormViewsTests.OpsGatesRenderVerdicts;
var
  MemoText: string;
begin
  AssertTrue('the ops gates render',
    FForm.OpsRenderGates('gate data-loss passed: no loss observed'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('gates name the verdict',
    Pos('data-loss', LowerCase(MemoText)) > 0);
  AssertTrue('gates name the outcome',
    Pos('passed', LowerCase(MemoText)) > 0);
end;

procedure TMainFormViewsTests.OpsBudgetsRenderThresholds;
var
  MemoText: string;
begin
  AssertTrue('the ops budgets render',
    FForm.OpsRenderBudgets('budget soak observed stable: pass.'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('budgets name the budget',
    Pos('soak', LowerCase(MemoText)) > 0);
  AssertTrue('budgets name the verdict',
    Pos('pass', LowerCase(MemoText)) > 0);
end;

procedure TMainFormViewsTests.OpsLicenseRendersConclusion;
var
  MemoText: string;
begin
  AssertTrue('the ops license renders',
    FForm.OpsRenderLicense('combined-work conclusion: GPLv2-or-later Core.'));
  MemoText := (ChildNamed('OutputMemo') as TTyMemo).Lines.Text;
  AssertTrue('license names the combined conclusion',
    Pos('combined-work conclusion', LowerCase(MemoText)) > 0);
end;

initialization
  RegisterTest(TMainFormViewsTests);

end.
