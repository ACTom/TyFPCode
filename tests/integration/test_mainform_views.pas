unit test_mainform_views;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, fpcunit, testregistry,
  ATSynEdit, tyControls.Button, tyControls.Memo, tyControls.PageControl,
  tyfpcode.core.process, tyfpcode.core.settings, tyfpcode.app.controller,
  tyfpcode.mainform,
  tyfpcode.design.protocol,
  tyfpcode.term.task, tyfpcode.term.tools, tyfpcode.term.variables,
  tyfpcode.ui.layout,
  tyfpcode.vcs.registry, tyfpcode.vcs.snapshot,
  test_controller, test_support, tyControls.ToolWindows;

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
    procedure TasksRerunButtonIsWired;
    procedure TasksRerunWithEmptyNameStartsNoRun;
    procedure TasksRerunWithoutRecordRefusesWithZeroSpawns;
    procedure TasksHistoryButtonIsWired;
    procedure TasksHistoryWithEmptyHistoryRendersEmptyState;
    procedure TasksOutputButtonIsWired;
    procedure TasksOutputWithEmptyNameStartsNoRun;
    procedure TasksOutputWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksNavigateButtonIsWired;
    procedure TasksNavigateWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksNavigateWithKnownRunOpensStagedFileWithZeroSpawns;
    procedure TasksTrustButtonIsWired;
    procedure TasksTrustWithEmptyNameStartsNoRun;
    procedure TasksTrustWithKnownNameRendersGrantWithZeroSpawns;
    procedure TasksTrustWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksPreviewButtonIsWired;
    procedure TasksPreviewWithEmptyNameStartsNoRun;
    procedure TasksPreviewWithKnownNameRendersPreviewWithZeroSpawns;
    procedure TasksPreviewWithKnownNameRendersValuesWithZeroSpawns;
    procedure TasksPreviewWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksConfigureButtonIsWired;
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
    procedure TasksHooksButtonIsWired;
    procedure TasksHooksWithNoHooksListsNoneWithZeroSpawns;
    procedure TasksHooksWithKnownHooksRendersRowsWithZeroSpawns;
    procedure TasksToolsButtonIsWired;
    procedure TasksToolsWithNoToolsListsNoneWithZeroSpawns;
    procedure TasksToolsWithKnownToolsRendersRowsWithZeroSpawns;
    procedure TasksGroupButtonIsWired;
    procedure TasksGroupWithEmptyNameListsGroupsWithZeroSpawns;
    procedure TasksGroupWithUnknownNameRefusesWithZeroSpawns;
    procedure TasksRunToolButtonIsWired;
    procedure TasksRunToolWithEmptyNameStartsNoRun;
    procedure TasksRunToolWithUnknownNameRefusesWithZeroSpawns;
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
    procedure ExportPreviewButtonIsWired;
    procedure ExportPreviewWithOpenProjectRendersPlanWithZeroTargetWrites;
    procedure ExportPreviewWithNoProjectKeepsCatalogWithZeroDialogs;
    procedure ExportCommitButtonIsWired;
    procedure ExportCommitWithOpenProjectLandsRenamedFileWithZeroDialogs;
    procedure ExportCommitWithNoProjectKeepsCatalogWithZeroDialogs;
  end;

implementation

uses tyControls.Menu;

function TMainFormViewsTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FForm.FindComponent(AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

function TMainFormViewsTests.CountControls(AClass: TClass): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[I] is AClass then
      Inc(Result);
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
begin
  AssertEquals('the workbench constructs three ATSynEdit code views', 3,
    CountControls(TATSynEdit));
  AssertEquals('output, problems, start center, recovery, project, outline, ' +
    'workspace search, rename preview, terminal, tasks, source control, ' +
    'merge, merge result, template, help, explorer, fpdoc, ' +
    'reconciliation and design are TyControls memos', 18,
    CountControls(TTyMemo));
  AssertEquals('find, workspace search, rename, profile, target cpu, ' +
    'target os, terminal rename, task name, deploy ' +
    'target and command center are edits', 10,
    CountControls(TEdit));
  AssertTrue('the operations list is a list box',
    ChildNamed('OperationsList') is TListBox);
  AssertTrue('the notifications list is a list box',
    ChildNamed('NotificationsList') is TListBox);
  AssertTrue('the keybindings list is a list box',
    ChildNamed('KeybindingsList') is TListBox);
  AssertTrue('the tasks transcript is a TyControls memo',
    ChildNamed('TasksMemo') is TTyMemo);
  AssertTrue('the task name is an edit',
    ChildNamed('TasksNameEdit') is TEdit);
  AssertTrue('the terminal rename is an edit',
    ChildNamed('TerminalRenameEdit') is TEdit);
  AssertTrue('the task run keeps its own caption', Assigned(
    ChildNamed('TasksRunButton')));
  AssertTrue('the task stop keeps its own caption', Assigned(
    ChildNamed('TasksStopButton')));
  AssertTrue('the source control transcript is a TyControls memo',
    ChildNamed('SourceControlMemo') is TTyMemo);
  AssertTrue('the merge transcript is a TyControls memo',
    ChildNamed('MergeMemo') is TTyMemo);
  AssertTrue('the merge result is a TyControls memo',
    ChildNamed('MergeResultMemo') is TTyMemo);
  AssertTrue('the deploy target is an edit',
    ChildNamed('DeployTargetEdit') is TEdit);
  AssertTrue('the deploy target keeps its own button', Assigned(
    ChildNamed('DeployTargetButton')));
  AssertTrue('the template browser is a TyControls memo',
    ChildNamed('TemplateMemo') is TTyMemo);
  AssertTrue('the help viewer is a TyControls memo',
    ChildNamed('HelpMemo') is TTyMemo);
  AssertTrue('the API explorer is a TyControls memo',
    ChildNamed('ExplorerMemo') is TTyMemo);
  AssertTrue('the FPDoc editor is a TyControls memo',
    ChildNamed('FpdocMemo') is TTyMemo);
  AssertTrue('the reconciliation surface is a TyControls memo',
    ChildNamed('ReconcileMemo') is TTyMemo);
  AssertTrue('the second code view keeps its own name',
    Assigned(ChildNamed('SecondEditor')));
  AssertTrue('the third code view keeps its own name',
    Assigned(ChildNamed('ThirdEditor')));
end;

procedure TMainFormViewsTests.PollRefreshesCreationAndHelpWithoutStealingFocus;
var
  ActiveBefore: TControl;
  ExplorerText, FpdocText, HelpText, TemplateText: string;
begin
  ActiveBefore := FForm.ActiveControl;
  FForm.Poll;
  TemplateText := (ChildNamed('TemplateMemo') as TTyMemo).Lines.Text;
  AssertTrue('the template memo lists the builtin catalog',
    Pos('Templates - ', TemplateText) > 0);
  HelpText := (ChildNamed('HelpMemo') as TTyMemo).Lines.Text;
  AssertTrue('the help memo explains its empty state',
    Pos('no help session is open', HelpText) > 0);
  ExplorerText := (ChildNamed('ExplorerMemo') as TTyMemo).Lines.Text;
  AssertTrue('the explorer memo explains its empty state',
    Pos('no symbol graph is loaded', ExplorerText) > 0);
  FpdocText := (ChildNamed('FpdocMemo') as TTyMemo).Lines.Text;
  AssertTrue('the fpdoc memo explains its empty state',
    Pos('no FPDoc document is open', FpdocText) > 0);
  FForm.Poll;
  AssertEquals('an idle poll rewrites no template row', TemplateText,
    (ChildNamed('TemplateMemo') as TTyMemo).Lines.Text);
  AssertEquals('an idle poll rewrites no help row', HelpText,
    (ChildNamed('HelpMemo') as TTyMemo).Lines.Text);
  AssertEquals('an idle poll rewrites no explorer row', ExplorerText,
    (ChildNamed('ExplorerMemo') as TTyMemo).Lines.Text);
  AssertEquals('an idle poll rewrites no fpdoc row', FpdocText,
    (ChildNamed('FpdocMemo') as TTyMemo).Lines.Text);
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
  DocumentPages: TTyPageControl;
  TerminalPages: TTyPageControl;
begin
  DocumentPages := ChildNamed('DocumentPages') as TTyPageControl;
  TerminalPages := ChildNamed('TerminalPages') as TTyPageControl;
  AssertTrue('the document tabs are a page control',
    Assigned(DocumentPages));
  AssertTrue('the document tabs close', DocumentPages.TabsClosable);
  AssertTrue('the document tabs veto',
    Assigned(DocumentPages.OnChanging));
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
  SourceText := (ChildNamed('SourceControlMemo') as TTyMemo).Lines.Text;
  AssertTrue('the polled snapshot reaches the source control memo',
    Pos('edited.txt', SourceText) > 0);
  AssertTrue('the branch reaches the source control memo',
    Pos('main', SourceText) > 0);
  TasksText := (ChildNamed('TasksMemo') as TTyMemo).Lines.Text;
  AssertTrue('the tasks memo explains its empty state',
    Pos('no task has run', TasksText) > 0);
  MergeText := (ChildNamed('MergeMemo') as TTyMemo).Lines.Text;
  AssertTrue('the merge memo explains its empty state',
    Pos('no conflict is open', MergeText) > 0);
  FForm.Poll;
  AssertEquals('an idle poll rewrites no source control row', SourceText,
    (ChildNamed('SourceControlMemo') as TTyMemo).Lines.Text);
  AssertEquals('an idle poll rewrites no tasks row', TasksText,
    (ChildNamed('TasksMemo') as TTyMemo).Lines.Text);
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
  MemoText := (ChildNamed('SourceControlMemo') as TTyMemo).Lines.Text;
  AssertTrue('the first tick renders the empty state without waiting',
    Pos('no repository is open', MemoText) > 0);
  Guard := 0;
  while Pos('main', MemoText) = 0 do
  begin
    if Guard >= 400 then
      Fail('the background refresh never reaches the memo');
    Inc(Guard);
    Sleep(20);
    FForm.Poll;
    MemoText := (ChildNamed('SourceControlMemo') as TTyMemo).Lines.Text;
  end;
  AssertTrue('the completed refresh lists the worktree file',
    Pos('work.pas', MemoText) > 0);
  AssertTrue('a background refresh never steals editor focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormViewsTests.DeployPickerRoutesItsTarget;
begin
  (ChildNamed('DeployTargetEdit') as TEdit).Text := 'lab';
  TTyControlAccess(ChildNamed('DeployTargetButton')).Click;
  AssertEquals('the picker routes its target name', 'lab',
    FForm.Controller.DeployTarget.Name);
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
    Assigned(TTyButton(ChildNamed('TasksRunButton')).OnClick));
  AssertTrue('the task stop button is wired',
    Assigned(TTyButton(ChildNamed('TasksStopButton')).OnClick));
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksRunButton')).Click;
  AssertEquals('an empty task name starts no run', 0,
    FForm.Controller.TaskRunCount);
  TTyControlAccess(ChildNamed('TasksStopButton')).Click;
  AssertEquals('stopping with no run keeps no run', 0,
    FForm.Controller.TaskRunCount);
end;

procedure TMainFormViewsTests.TasksRerunButtonIsWired;
begin
  AssertTrue('the task rerun button is wired',
    Assigned(TTyButton(ChildNamed('TasksRerunButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksRerunWithEmptyNameStartsNoRun;
begin
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksRerunButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-task';
  TTyControlAccess(ChildNamed('TasksRerunButton')).Click;
  AssertEquals('an unrecorded rerun starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the missing record: ' + Dialogs.Messages.Text,
    Pos('The task has no recorded run: ghost-task', Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksHistoryButtonIsWired;
begin
  AssertTrue('the task history button is wired',
    Assigned(TTyButton(ChildNamed('TasksHistoryButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksHistoryWithEmptyHistoryRendersEmptyState;
begin
  AssertEquals('an empty history records nothing', 0,
    FForm.Controller.HistoryCount);
  TTyControlAccess(ChildNamed('TasksHistoryButton')).Click;
  AssertEquals('listing history starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the empty history names itself',
    Pos('History - no recorded runs.',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksOutputButtonIsWired;
begin
  AssertTrue('the task output button is wired',
    Assigned(TTyButton(ChildNamed('TasksOutputButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksOutputWithEmptyNameStartsNoRun;
begin
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksOutputButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-task';
  TTyControlAccess(ChildNamed('TasksOutputButton')).Click;
  AssertEquals('an unknown output reveals no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task has no recorded run: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksNavigateButtonIsWired;
begin
  AssertTrue('the task navigate button is wired',
    Assigned(TTyButton(ChildNamed('TasksNavigateButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksNavigateWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-task';
  TTyControlAccess(ChildNamed('TasksNavigateButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'diag-nav';
  TTyControlAccess(ChildNamed('TasksOutputButton')).Click;
  AssertTrue('the output names the staged line',
    Pos('tool.pas:9:2: build failed',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  OtherPath := IncludeTrailingPathDelimiter(FRoot) + 'other.pas';
  WriteTestFile(OtherPath,
    'unit other;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the other fixture opens', FForm.OpenDocument(OtherPath));
  RunsBefore := FForm.Controller.TaskRunCount;
  TTyControlAccess(ChildNamed('TasksNavigateButton')).Click;
  AssertEquals('navigation starts no run', RunsBefore,
    FForm.Controller.TaskRunCount);
  AssertTrue('navigation opens the staged file',
    SameText(ToolPath, FForm.Controller.Documents.Active.Path));
  AssertTrue('the output listing stands',
    Pos('tool.pas:9:2: build failed',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksTrustButtonIsWired;
begin
  AssertTrue('the task trust button is wired',
    Assigned(TTyButton(ChildNamed('TasksTrustButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksTrustWithEmptyNameStartsNoRun;
begin
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksTrustButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'review-me';
  TTyControlAccess(ChildNamed('TasksTrustButton')).Click;
  AssertEquals('a trust review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the grant names the task',
    Pos('Trust - review-me is trusted.',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the grant names the user authority',
    Pos('user origin never prompts',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksTrustWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-task';
  TTyControlAccess(ChildNamed('TasksTrustButton')).Click;
  AssertEquals('an unknown trust review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task is not declared: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksPreviewButtonIsWired;
begin
  AssertTrue('the task preview button is wired',
    Assigned(TTyButton(ChildNamed('TasksPreviewButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksPreviewWithEmptyNameStartsNoRun;
begin
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksPreviewButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'preview-me';
  TTyControlAccess(ChildNamed('TasksPreviewButton')).Click;
  AssertEquals('a preview starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the preview names the task',
    Pos('Preview - preview-me.',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the preview names the effective executable',
    Pos('executable task-exe',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the preview names the environment overrides',
    Pos('environment PREVIEW-ENV',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the preview names the execution target',
    Pos('target local-test',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the preview names the variable provenance',
    Pos('provenance ${selection}=' + VariableOriginName(tvoSelection),
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'preview-values';
  TTyControlAccess(ChildNamed('TasksPreviewButton')).Click;
  AssertEquals('a values preview starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the preview names the resolved values',
    Pos('values exe=task-exe',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the preview names the resolved environment value',
    Pos('PREVIEW-ENV=preview-value',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksPreviewWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-task';
  TTyControlAccess(ChildNamed('TasksPreviewButton')).Click;
  AssertEquals('an unknown preview starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown task: ' + Dialogs.Messages.Text,
    Pos('The task is not declared: ghost-task',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksConfigureButtonIsWired;
begin
  AssertTrue('the task configure button is wired',
    Assigned(TTyButton(ChildNamed('TasksConfigureButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksConfigureWithEmptyNameStartsNoRun;
begin
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-task';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-me';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the task',
    Pos('Definition - configure-me.',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition names the declared executable',
    Pos('declared executable task-exe',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-matchers';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a matchers configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names both matchers in order',
    Pos('declared matchers fpc-error, generic',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition carries no pattern text',
    Pos('MAGIC-PATTERN-ZZZ',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) = 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-readiness';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a readiness configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the declared rule',
    Pos('declared readiness pattern ready, timeout 5000 ms',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-inputs';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('an inputs configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names both inputs in order',
    Pos('declared inputs target, mode',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition carries no prompt text',
    Pos('MAGIC-PROMPT-ZZZ',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) = 0);
  AssertTrue('the definition carries no default text',
    Pos('MAGIC-DEFAULT-ZZZ',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) = 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-terminal';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a terminal configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the declared pty demand',
    Pos('declared terminal pty',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-autorun';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('an auto-run configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the auto-run grant',
    Pos('declared auto-run granted',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-onopen';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('an on-open configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the on-open request',
    Pos('declared on-open requested',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-onsave';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('an on-save configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the on-save request',
    Pos('declared on-save requested',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-behavior';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a behavior configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the debounce',
    Pos('declared on-save debounce 500 ms',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition names the reentry',
    Pos('declared on-save reentry queue',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition names the concurrency',
    Pos('declared on-save max-parallel 3',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition names the duration',
    Pos('declared on-save max-duration 2000 ms',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition names the cancellation',
    Pos('declared on-save cancel-running',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-environment';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('an environment configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the environment',
    Pos('declared environment PATH, TOKEN',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the definition leaks no secret value',
    Pos('MAGIC-SECRET-ZZZ',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) = 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-target';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a target configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the target',
    Pos('declared target lab',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-depends';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a depends configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the depends',
    Pos('declared depends build, lint',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-provenance';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a provenance configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the provenance',
    Pos('declared provenance workspace/team',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-description';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a description configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the description',
    Pos('declared description Rebuild the index before lunch.',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-context';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a context configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the context',
    Pos('declared context workspaceHasFolder',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-type';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a type configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the type',
    Pos('declared type process',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-order';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('an order configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the order',
    Pos('declared dependency-order sequential',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-presentation';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a presentation configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the presentation',
    Pos('declared presentation reveal-never',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-cancellation';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a cancellation configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the cancellation',
    Pos('declared cancellation terminate-tree',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-restart';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a restart configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the restart',
    Pos('declared restart retry-once',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-resources';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a resources configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the resources',
    Pos('declared resources port:8080, gpu:0',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-group';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a group configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the group',
    Pos('declared group build',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-background';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a background configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the background',
    Pos('declared background background',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-label';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a label configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the label',
    Pos('declared label Build all',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-id';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('an id configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the id',
    Pos('declared id configure-id',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-close';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a close configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the close policy',
    Pos('declared close terminate-tree',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'configure-detached';
  TTyControlAccess(ChildNamed('TasksConfigureButton')).Click;
  AssertEquals('a detached configure starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the definition names the detached grant',
    Pos('declared detached allowed',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksHooksButtonIsWired;
begin
  AssertTrue('the task hooks button is wired',
    Assigned(TTyButton(ChildNamed('TasksHooksButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksHooksWithNoHooksListsNoneWithZeroSpawns;
begin
  TTyControlAccess(ChildNamed('TasksHooksButton')).Click;
  AssertEquals('a hooks review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the hooks listing names its none rows',
    Pos('declared build pre-hook none',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the hooks listing names the debug none row',
    Pos('declared debug post-hook none',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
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
  TTyControlAccess(ChildNamed('TasksHooksButton')).Click;
  AssertEquals('a hooks review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the hooks listing names the declared hooks',
    Pos('declared build pre-hook hooks-prep',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the hooks listing names the declared hooks',
    Pos('declared deploy post-hook hooks-close',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the hooks listing names the declared debug hook',
    Pos('declared debug post-hook hooks-debug',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksToolsButtonIsWired;
begin
  AssertTrue('the task tools button is wired',
    Assigned(TTyButton(ChildNamed('TasksToolsButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksToolsWithNoToolsListsNoneWithZeroSpawns;
begin
  TTyControlAccess(ChildNamed('TasksToolsButton')).Click;
  AssertEquals('a tools review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the tools listing names its none row',
    Pos('declared external-tool none',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksToolsWithKnownToolsRendersRowsWithZeroSpawns;
var
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'tools-prep';
  Tool.Executable := 'tools-exe';
  FForm.Controller.AddExternalTool(Tool);
  TTyControlAccess(ChildNamed('TasksToolsButton')).Click;
  AssertEquals('a tools review starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the tools listing names the declared tool',
    Pos('declared external-tool tools-prep',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksGroupButtonIsWired;
begin
  AssertTrue('the task group button is wired',
    Assigned(TTyButton(ChildNamed('TasksGroupButton')).OnClick));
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksGroupButton')).Click;
  AssertEquals('a group listing starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the listing names the declared group',
    Pos('Groups - 1 declared groups.',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
  AssertTrue('the listing names the group with its count',
    Pos('build (1 tasks)',
      (ChildNamed('TasksMemo') as TTyMemo).Lines.Text) > 0);
end;

procedure TMainFormViewsTests.TasksGroupWithUnknownNameRefusesWithZeroSpawns;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-group';
  TTyControlAccess(ChildNamed('TasksGroupButton')).Click;
  AssertEquals('an unknown group starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown group: ' + Dialogs.Messages.Text,
    Pos('The task group is unknown: ghost-group',
      Dialogs.Messages.Text) > 0);
end;

procedure TMainFormViewsTests.TasksRunToolButtonIsWired;
begin
  AssertTrue('the run tool button is wired',
    Assigned(TTyButton(ChildNamed('TasksRunToolButton')).OnClick));
end;

procedure TMainFormViewsTests.TasksRunToolWithEmptyNameStartsNoRun;
begin
  (ChildNamed('TasksNameEdit') as TEdit).Text := '';
  TTyControlAccess(ChildNamed('TasksRunToolButton')).Click;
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
  (ChildNamed('TasksNameEdit') as TEdit).Text := 'ghost-tool';
  TTyControlAccess(ChildNamed('TasksRunToolButton')).Click;
  AssertEquals('an unknown tool starts no run', 0,
    FForm.Controller.TaskRunCount);
  AssertTrue('the refusal names the unknown tool: ' + Dialogs.Messages.Text,
    Pos('The external tool is not declared: ghost-tool',
      Dialogs.Messages.Text) > 0);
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
    7: Result := 'TemplateHost';
    8: Result := 'HelpHost';
    9: Result := 'ExplorerHost';
  else
    Result := 'FpdocHost';
  end;
end;

function TMainFormViewsTests.ShelfPageId(AIndex: Integer): string;
begin
  case AIndex of
    0: Result := LayoutPageOutput;
    1: Result := LayoutPageProblems;
    2: Result := LayoutPageTerminal;
    3: Result := LayoutPageTasks;
    4: Result := LayoutPageSourceControl;
    5: Result := LayoutPageMerge;
    6: Result := LayoutPageDeploy;
    7: Result := LayoutPageTemplate;
    8: Result := LayoutPageHelp;
    9: Result := LayoutPageExplorer;
  else
    Result := LayoutPageFpdoc;
  end;
end;

function TMainFormViewsTests.VisibleShelfHostCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to 10 do
    if Assigned(FForm.FindComponent(ShelfHostName(I))) then
      Inc(Result);
end;

function TMainFormViewsTests.VisibleShelfHostName: string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to 10 do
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
  AssertTrue('the problems memo lives in the problems window',
    ChildNamed('ProblemsMemo').Parent = ChildNamed('ProblemsWin'));
  AssertNull('the terminal host is gone', FForm.FindComponent('TerminalHost'));
  AssertTrue('the terminal control lives in the terminal window',
    ChildNamed('TerminalControl').Parent = ChildNamed('TerminalWin'));
  AssertNull('the tasks host is gone', FForm.FindComponent('TasksHost'));
  AssertTrue('the tasks memo lives in the tasks window',
    ChildNamed('TasksMemo').Parent = ChildNamed('TasksWin'));
  AssertNull('the template host is gone', FForm.FindComponent('TemplateHost'));
  AssertTrue('the template memo lives in the template window',
    ChildNamed('TemplateMemo').Parent = ChildNamed('TemplateWin'));
  AssertNull('the source control host is gone',
    FForm.FindComponent('SourceControlHost'));
  AssertTrue('the source control memo lives in the source control window',
    ChildNamed('SourceControlMemo').Parent = ChildNamed('SourceControlWin'));
  AssertNull('the merge host is gone', FForm.FindComponent('MergeHost'));
  AssertTrue('the merge memo lives in the merge window',
    ChildNamed('MergeMemo').Parent = ChildNamed('MergeWin'));
  AssertTrue('the merge result memo lives in the merge window',
    ChildNamed('MergeResultMemo').Parent = ChildNamed('MergeWin'));
  AssertNull('the deploy host is gone', FForm.FindComponent('DeployHost'));
  AssertTrue('the deploy edit lives in the deploy window',
    ChildNamed('DeployTargetEdit').Parent = ChildNamed('DeployWin'));
  AssertTrue('the deploy button lives in the deploy window',
    ChildNamed('DeployTargetButton').Parent = ChildNamed('DeployWin'));
  AssertNull('the help host is gone', FForm.FindComponent('HelpHost'));
  AssertTrue('the help header lives in the help window',
    ChildNamed('HelpHeader').Parent = ChildNamed('HelpWin'));
  AssertTrue('the help memo lives in the help window',
    ChildNamed('HelpMemo').Parent = ChildNamed('HelpWin'));
  AssertNull('the explorer host is gone', FForm.FindComponent('ExplorerHost'));
  AssertTrue('the explorer header lives in the explorer window',
    ChildNamed('ExplorerHeader').Parent = ChildNamed('ExplorerWin'));
  AssertTrue('the explorer memo lives in the explorer window',
    ChildNamed('ExplorerMemo').Parent = ChildNamed('ExplorerWin'));
  AssertNull('the fpdoc host is gone', FForm.FindComponent('FpdocHost'));
  AssertTrue('the fpdoc header lives in the fpdoc window',
    ChildNamed('FpdocHeader').Parent = ChildNamed('FpdocWin'));
  AssertTrue('the fpdoc memo lives in the fpdoc window',
    ChildNamed('FpdocMemo').Parent = ChildNamed('FpdocWin'));
  AssertNull('the shelf button row is gone',
    FForm.FindComponent('ShelfBar'));
  AssertEquals('hidden shelf memos stay components', 18,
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
  for I := 0 to 10 do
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
    else if I = 4 then
    begin
      AssertNull('the source control host is gone',
        FForm.FindComponent('SourceControlHost'));
      AssertEquals('selecting source control leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting source control selects the source control window',
        BottomBar.ActiveWindow = (ChildNamed('SourceControlWin') as TTyToolWindow));
    end
    else if I = 5 then
    begin
      AssertNull('the merge host is gone', FForm.FindComponent('MergeHost'));
      AssertEquals('selecting merge leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting merge selects the merge window',
        BottomBar.ActiveWindow = (ChildNamed('MergeWin') as TTyToolWindow));
    end
    else if I = 6 then
    begin
      AssertNull('the deploy host is gone', FForm.FindComponent('DeployHost'));
      AssertEquals('selecting deploy leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting deploy selects the deploy window',
        BottomBar.ActiveWindow = (ChildNamed('DeployWin') as TTyToolWindow));
    end
    else if I = 7 then
    begin
      AssertNull('the template host is gone', FForm.FindComponent('TemplateHost'));
      AssertEquals('selecting template leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting template selects the template window',
        BottomBar.ActiveWindow = (ChildNamed('TemplateWin') as TTyToolWindow));
    end
    else if I = 8 then
    begin
      AssertNull('the help host is gone', FForm.FindComponent('HelpHost'));
      AssertEquals('selecting help leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting help selects the help window',
        BottomBar.ActiveWindow = (ChildNamed('HelpWin') as TTyToolWindow));
    end
    else if I = 9 then
    begin
      AssertNull('the explorer host is gone', FForm.FindComponent('ExplorerHost'));
      AssertEquals('selecting explorer leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting explorer selects the explorer window',
        BottomBar.ActiveWindow = (ChildNamed('ExplorerWin') as TTyToolWindow));
    end
    else if I = 10 then
    begin
      AssertNull('the fpdoc host is gone', FForm.FindComponent('FpdocHost'));
      AssertEquals('selecting fpdoc leaves no old host visible', 0,
        VisibleShelfHostCount);
      AssertTrue('selecting fpdoc selects the fpdoc window',
        BottomBar.ActiveWindow = (ChildNamed('FpdocWin') as TTyToolWindow));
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
  AssertEquals('hidden shelf memos stay components', 18,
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
  for I := 0 to 10 do
    AssertNull('the ' + ShelfHostName(I) + ' is gone',
      FForm.FindComponent(ShelfHostName(I)));
  AssertTrue('a collapsed output memo stays addressable',
    ChildNamed('OutputMemo') is TTyMemo);
  AssertTrue('a collapsed fpdoc memo stays addressable',
    ChildNamed('FpdocMemo') is TTyMemo);
  AssertTrue('a collapsed problems memo stays addressable',
    ChildNamed('ProblemsMemo') is TTyMemo);
  AssertEquals('hidden shelf memos stay components', 18,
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
  AssertTrue('the project memo lives inside the project window',
    ChildNamed('ProjectMemo').Parent = ChildNamed('ProjectWin'));
  AssertTrue('the outline window lives in the left bar',
    ChildNamed('OutlineWin').Parent = ChildNamed('LeftBar'));
  AssertTrue('the outline memo lives inside the outline window',
    ChildNamed('OutlineMemo').Parent = ChildNamed('OutlineWin'));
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
  AssertTrue('the hidden project memo stays addressable',
    ChildNamed('ProjectMemo') is TTyMemo);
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
  AssertTrue('the search memo lives inside the search window',
    ChildNamed('SearchMemo').Parent = ChildNamed('SearchWin'));
  AssertTrue('the search window lives in the right bar',
    ChildNamed('SearchWin').Parent = ChildNamed('RightBar'));
  AssertTrue('the rename memo lives inside the rename window',
    ChildNamed('RenameMemo').Parent = ChildNamed('RenameWin'));
  AssertTrue('the rename window lives in the right bar',
    ChildNamed('RenameWin').Parent = ChildNamed('RightBar'));
  ActiveBefore := FForm.ActiveControl;
  (ChildNamed('RightBar') as TTyToolWindowBar).Collapsed := True;
  AssertNull('the search host is gone', FForm.FindComponent('SearchHost'));
  AssertNull('the rename host is gone', FForm.FindComponent('RenameHost'));
  AssertTrue('the code host stays visible',
    ChildNamed('CodeHost').Visible);
  AssertEquals('the code host keeps the remainder', Ord(alClient),
    Ord(ChildNamed('CodeHost').Align));
  AssertTrue('the hidden search memo stays addressable',
    ChildNamed('SearchMemo') is TTyMemo);
  AssertTrue('the hidden rename memo stays addressable',
    ChildNamed('RenameMemo') is TTyMemo);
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
  AssertTrue('the project memo lives inside the project window',
    ChildNamed('ProjectMemo').Parent = ChildNamed('ProjectWin'));
  AssertTrue('the project window lives in the left bar',
    ChildNamed('ProjectWin').Parent = ChildNamed('LeftBar'));
  AssertTrue('the outline memo lives inside the outline window',
    ChildNamed('OutlineMemo').Parent = ChildNamed('OutlineWin'));
  AssertTrue('the outline window lives in the left bar',
    ChildNamed('OutlineWin').Parent = ChildNamed('LeftBar'));
  AssertTrue('the search memo lives inside the search window',
    ChildNamed('SearchMemo').Parent = ChildNamed('SearchWin'));
  AssertTrue('the search window lives in the right bar',
    ChildNamed('SearchWin').Parent = ChildNamed('RightBar'));
  AssertTrue('the rename memo lives inside the rename window',
    ChildNamed('RenameMemo').Parent = ChildNamed('RenameWin'));
  AssertTrue('the rename window lives in the right bar',
    ChildNamed('RenameWin').Parent = ChildNamed('RightBar'));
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
  AssertTrue('the hidden project memo stays addressable',
    ChildNamed('ProjectMemo') is TTyMemo);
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
  AssertEquals('hidden side memos stay components', 18,
    CountControls(TTyMemo));
end;

procedure TMainFormViewsTests.TitlebarMenuLeavesDragSpace;
begin
  AssertTrue('the menu lives in the titlebar',
    ChildNamed('MenuBar').Parent = ChildNamed('AppTitleBar'));
  AssertEquals('the menu leaves drag space', Ord(alNone),
    Ord(ChildNamed('MenuBar').Align));
  AssertTrue('the menu shrinks to fit',
    (ChildNamed('MenuBar') as TTyMenuBar).AutoSizeWidth);
  AssertEquals('the menu starts after the icon', 28,
    ChildNamed('MenuBar').Left);
  AssertEquals('the menu sits below the drag edge', 4,
    ChildNamed('MenuBar').Top);
  AssertEquals('the menu keeps titlebar height', 26,
    ChildNamed('MenuBar').Height);
  AssertEquals('the icon keeps fixed placement', Ord(alNone),
    Ord(ChildNamed('AppIcon').Align));
  AssertEquals('the icon starts at the titlebar edge', 4,
    ChildNamed('AppIcon').Left);
  AssertEquals('the icon centers vertically', 7,
    ChildNamed('AppIcon').Top);
  AssertEquals('the icon keeps width', 20,
    ChildNamed('AppIcon').Width);
  AssertEquals('the icon keeps height', 20,
    ChildNamed('AppIcon').Height);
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

procedure TMainFormViewsTests.ExportPreviewButtonIsWired;
begin
  AssertTrue('the export preview button is wired',
    Assigned(TTyButton(ChildNamed('ExportPreviewButton')).OnClick));
end;

procedure TMainFormViewsTests.ExportPreviewWithOpenProjectRendersPlanWithZeroTargetWrites;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  LpiPath: string;
  MemoText: string;
  ProjectRoot: string;
  TargetDir: string;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FRoot := CreateTestDirectory('tyfpcode views export ');
  ProjectRoot := IncludeTrailingPathDelimiter(FRoot) + 'example-src';
  AssertTrue('create the export project root',
    ForceDirectories(ProjectRoot));
  WriteTestFile(IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteTestFile(IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpi',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10 +
    '    <General>'#10 +
    '      <Title Value="example"/>'#10 +
    '    </General>'#10 +
    '    <Units Count="1">'#10 +
    '      <Unit0><Filename Value="example.lpr"/><IsPartOfProject Value="True"/></Unit0>'#10 +
    '    </Units>'#10 +
    '  </ProjectOptions>'#10 +
    '</CONFIG>'#10);
  LpiPath := IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpi';
  AssertTrue('the export fixture opens', FForm.OpenDocument(LpiPath));
  TargetDir := IncludeTrailingPathDelimiter(FRoot) + 'export-target';
  TTyControlAccess(ChildNamed('ExportPreviewButton')).Click;
  MemoText := (ChildNamed('TemplateMemo') as TTyMemo).Lines.Text;
  AssertTrue('the export preview names the export template: ' + MemoText,
    Pos('lazarus-export', MemoText) > 0);
  AssertTrue('the export preview names the renamed program: ' + MemoText,
    Pos('__ProjName__.lpr', MemoText) > 0);
  AssertFalse('previewing writes nothing to the target',
    DirectoryExists(TargetDir));
  AssertEquals('previewing pops no dialog', 0, Dialogs.Messages.Count);
end;

procedure TMainFormViewsTests.ExportPreviewWithNoProjectKeepsCatalogWithZeroDialogs;
var
  BeforeText: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  MemoText: string;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  AssertTrue('no project is open at launch',
    not Assigned(FForm.Controller.Project));
  FForm.Poll;
  BeforeText := (ChildNamed('TemplateMemo') as TTyMemo).Lines.Text;
  TTyControlAccess(ChildNamed('ExportPreviewButton')).Click;
  MemoText := (ChildNamed('TemplateMemo') as TTyMemo).Lines.Text;
  AssertEquals('a missing project keeps the catalog', BeforeText, MemoText);
  AssertTrue('a missing project keeps the catalog rows: ' + MemoText,
    Pos('Templates - ', MemoText) > 0);
  AssertEquals('a missing project pops no dialog', 0, Dialogs.Messages.Count);
end;

procedure TMainFormViewsTests.ExportCommitButtonIsWired;
begin
  AssertTrue('the export commit button is wired',
    Assigned(TTyButton(ChildNamed('ExportCommitButton')).OnClick));
end;

procedure TMainFormViewsTests.ExportCommitWithOpenProjectLandsRenamedFileWithZeroDialogs;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  LandedPath: string;
  LandedText: string;
  LpiPath: string;
  ProjectRoot: string;
  TargetDir: string;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  FRoot := CreateTestDirectory('tyfpcode views export ');
  ProjectRoot := IncludeTrailingPathDelimiter(FRoot) + 'example-src';
  AssertTrue('create the export project root',
    ForceDirectories(ProjectRoot));
  WriteTestFile(IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteTestFile(IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpi',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10 +
    '    <General>'#10 +
    '      <Title Value="example"/>'#10 +
    '    </General>'#10 +
    '    <Units Count="1">'#10 +
    '      <Unit0><Filename Value="example.lpr"/><IsPartOfProject Value="True"/></Unit0>'#10 +
    '    </Units>'#10 +
    '  </ProjectOptions>'#10 +
    '</CONFIG>'#10);
  LpiPath := IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpi';
  AssertTrue('the export fixture opens', FForm.OpenDocument(LpiPath));
  TargetDir := IncludeTrailingPathDelimiter(FRoot) + 'export-target';
  TTyControlAccess(ChildNamed('ExportCommitButton')).Click;
  LandedPath := IncludeTrailingPathDelimiter(TargetDir) +
    '__ProjName__.lpr';
  AssertTrue('the renamed program lands', FileExists(LandedPath));
  LandedText := string(ReadTestFile(LandedPath));
  AssertTrue('no raw project name survives the landed program: ' +
    LandedText, Pos('example', LandedText) = 0);
  AssertEquals('committing pops no dialog', 0, Dialogs.Messages.Count);
end;

procedure TMainFormViewsTests.ExportCommitWithNoProjectKeepsCatalogWithZeroDialogs;
var
  BeforeText: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  MemoText: string;
  TargetDir: string;
begin
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  FForm.SetDialogsForTest(DialogsRef);
  AssertTrue('no project is open at launch',
    not Assigned(FForm.Controller.Project));
  FForm.Poll;
  BeforeText := (ChildNamed('TemplateMemo') as TTyMemo).Lines.Text;
  FRoot := CreateTestDirectory('tyfpcode views export ');
  TargetDir := IncludeTrailingPathDelimiter(FRoot) + 'export-target';
  TTyControlAccess(ChildNamed('ExportCommitButton')).Click;
  MemoText := (ChildNamed('TemplateMemo') as TTyMemo).Lines.Text;
  AssertEquals('a missing project keeps the catalog', BeforeText, MemoText);
  AssertTrue('a missing project keeps the catalog rows: ' + MemoText,
    Pos('Templates - ', MemoText) > 0);
  AssertEquals('a missing project pops no dialog', 0, Dialogs.Messages.Count);
  AssertFalse('a missing project writes no target',
    DirectoryExists(TargetDir));
end;

initialization
  RegisterTest(TMainFormViewsTests);

end.
