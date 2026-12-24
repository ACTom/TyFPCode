unit test_mainform_startcenter;

{$mode objfpc}{$H+}

interface

uses
  tyControls.TabSet, tyControls.TabStrip,
  tyControls.Edit, tyControls.ComboBox,
  Classes, SysUtils, Controls, Graphics, StdCtrls, Menus, fpcunit, testregistry,
  ATSynEdit, tyControls.Memo, tyControls.PageControl, tyControls.TreeView,
  tyControls.CheckBox,
  tyfpcode.app.controller, tyfpcode.app.quickpick, tyfpcode.core.buildcontext, tyfpcode.core.launchprofile, tyfpcode.core.settings, tyfpcode.mainform,
  tyfpcode.core.workspaceedit,
  tyfpcode.build.outputsurface, tyfpcode.build.outputchannels,
  tyfpcode.ui.problems,
  tyfpcode.ui.language, tyfpcode.ui.outlineframe, tyfpcode.ui.outlineview,
  test_support, test_mainform_support;

type
  TTyControlAccess = class(TControl);

  TProblemsRows = class
  private
    FLines: TStringList;
    FTree: TTyTreeView;
    function GetLines: TStrings;
  public
    constructor Create(ATree: TTyTreeView);
    destructor Destroy; override;
    property Lines: TStrings read GetLines;
  end;

  TMainFormStartCenterTests = class(TTestCase)
  private
    FForm: TMainForm;
    FProblemsRows: TProblemsRows;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ProblemsRows: TProblemsRows;
    function ProjectsText: string;
    function ChildNamed(const AName: string): TControl;
    function CountEditors: Integer;
    function WriteSource(const AName, AText: string): string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheStartCenterIsVisibleWhenTheWorkbenchOpens;
    procedure OpeningAPascalFileHidesTheStartCenter;
    procedure TheStartCenterButtonBringsItBack;
    procedure AWorkbenchWithNoToolchainStillOpensAndEditsPascal;
    procedure TheWorkbenchStillConstructsExactlyOneCodeEditor;
    procedure TheDocumentStripShowsOneButtonPerOpenDocument;
    procedure ClickingADocumentButtonActivatesThatDocument;
    procedure TheEditorCountStaysOneWithSeveralDocumentsOpen;
    procedure ADocumentButtonMarksItsDirtyState;
    procedure TheProjectExplorerIsItsOwnLeftPanel;
    procedure TheOutlineIsASectionOfExplorer;
    procedure OpeningAProjectShowsItsMainUnit;
    procedure OpeningAProjectFillsTheProjectExplorer;
    procedure OpeningAProjectFillsTheOutlineFromTheRealWorker;
    procedure TheApplicationIconLoadsInTheLcl;
    procedure TheOutlineSpeaksChineseWhenAsked;
    procedure OpeningAGroupShowsItsTargetsWithoutOpeningDocuments;
    procedure OpeningAPackageShowsItsFilesWithoutOpeningDocuments;
    procedure SelectingABuildModeSwitchesTheActiveConfiguration;
    procedure ApplyingATargetNamesItInTheStatus;
    procedure TheLaunchListShowsGroupTargetsWithTheFirstSelected;
    procedure SwitchingDocumentsKeepsTheActiveTargetAndProfile;
    procedure SelectingAProfileNeverStartsAProcess;
    procedure TheToolchainListNamesTheBoundIdWhileOneChoiceStaysInspectable;
    procedure TheShelfOwnsAProblemsTab;
    procedure AFailingBuildRevealsProblemsWhileSuccessNeverFocuses;
    procedure ActivatingTheSecondProblemsRowOpensTheSecondDiagnosticFile;
    procedure TheProblemsFilterNarrowsTheListToErrors;
    procedure TheStatusNamesProblemTotalsWhileFiltered;
    procedure ActivatingUnderWarningsFilterOpensTheWarningFile;
    procedure TheProblemsListGroupsEntriesUnderFileHeaders;
    procedure ActivatingAHeaderRowChangesNothing;
    procedure ActivatingAGroupedEntryOpensTheRightFile;
    procedure TheProblemsScopeStaysDisabledWithNoProject;
    procedure OpeningAProjectNarrowsProblemsToProjectFiles;
    procedure TheStatusNamesInScopeTotalsUnderProjectScope;
    procedure TheContextScopeNarrowsToCurrentConfiguration;
    procedure ContextPlusProjectScopeCompose;
    procedure TheStatusNamesInContextTotalsUnderContextScope;
    procedure TheFullContextScopeNarrowsOnTargetSwitch;
    procedure FullContextPlusProjectScopePlusProfileCompose;
    procedure TheStatusNamesInFullContextTotalsUnderContextScope;
    procedure TheProducerScopeNarrowsToFpcRows;
    procedure ProducerPlusProjectScopePlusContextCompose;
    procedure TheStatusNamesInProducerTotalsUnderProducerScope;
    procedure TheLifecycleScopeNarrowsToBuildRows;
    procedure LifecyclePlusScopesCompose;
    procedure TheStatusNamesInLifecycleTotalsUnderLifecycleScope;
    procedure ActivatingAHeaderCollapsesAndReexpandsItsGroup;
    procedure CollapsedGroupComposesWithProjectScope;
    procedure StatusNamesIdenticalTotalsWhileCollapsed;
    procedure BatchIdentitySurvivesCollapseAndToggleBack;
    procedure BatchIdentitySurvivesFilterChangeAtNewRow;
    procedure BatchIdentityComposesWithProjectScope;
    procedure StableIdentitySurvivesCollapseAndToggleBack;
    procedure StableIdentitySurvivesFilterChangeAtNewRow;
    procedure StableIdentityComposesWithProjectScope;
    procedure CodeSurvivesCollapseAndToggleBack;
    procedure CodeSurvivesFilterChangeAtNewRow;
    procedure CodeComposesWithProjectScope;
    procedure OperationSurvivesCollapseAndToggleBack;
    procedure OperationSurvivesFilterChangeAtNewRow;
    procedure OperationComposesWithProjectScope;
    procedure RangeEndSurvivesCollapseAndToggleBack;
    procedure RangeEndSurvivesFilterChangeAtNewRow;
    procedure RangeEndComposesWithProjectScope;
    procedure RelatedSurvivesCollapseAndToggleBack;
    procedure RelatedSurvivesFilterChangeAtNewRow;
    procedure RelatedComposesWithProjectScope;
    procedure TagsSurvivesCollapseAndToggleBack;
    procedure TagsSurvivesFilterChangeAtNewRow;
    procedure TagsComposesWithProjectScope;
    procedure FixesSurvivesCollapseAndToggleBack;
    procedure FixesSurvivesFilterChangeAtNewRow;
    procedure FixesComposesWithProjectScope;
    procedure LiveSessionSurvivesCollapseAndToggleBack;
    procedure LiveSessionSurvivesFilterChangeAtNewRow;
    procedure LiveSessionComposesWithProjectScope;
    procedure QuickFixPreviewLeavesDocumentUnchanged;
    procedure QuickFixApplyChangesDocumentOnce;
    procedure QuickFixUnknownFixAndHeaderRowsRefuse;
    procedure QuickFixStaleBoundEditRefusesAfterAdvance;
    procedure QuickFixPreviewComposesWithProjectScope;
    procedure RetirementKeepsOtherOperationPlusLegacyRow;
    procedure RetirementEmptyAndUnknownChangeNothing;
    procedure RetirementComposesWithCollapseAndToggleBack;
    procedure RetirementComposesWithProjectScope;
    procedure OwnerGenerationRetirementKeepsOtherGenerationPlusOtherOwnerPlusLegacyPlusLive;
    procedure OwnerGenerationRetirementEmptyAndUnknownChangeNothing;
    procedure OwnerGenerationRetirementComposesWithCollapseAndToggleBack;
    procedure OwnerGenerationRetirementComposesWithProjectScope;
    procedure TargetMappingStagesUnderLocalAndNavigatesWhileUnmappedKeepsTarget;
    procedure TargetMappingEmptyStagesEverythingUnchanged;
    procedure TargetMappingClearRestoresIdentityWithoutRewritingHistory;
    procedure TargetMappingComposesWithProjectScope;
    procedure ColonMixedStagesGroupAndNavigate;
    procedure ColonSeveritiesFilterToErrors;
    procedure ColonTargetMappingMapsGccRow;
    procedure HeapTrcMixedStagesGroupAndNavigate;
    procedure HeapTrcWarningsFilterKeepsWhileErrorsDrops;
    procedure HeapTrcRejectsStageNothingAndMappingComposes;
    procedure GenericMixedStagesGroupAndNavigate;
    procedure GenericInvalidPatternStagesNothingWhileFpcSurvives;
    procedure GenericTargetMappingMapsGenericRow;
    procedure MultilineMixedStagesGroupAndNavigate;
    procedure MultilineBoundPlusFlushComposeTwoRows;
    procedure MultilineInvalidPatternStagesNothingWhileFpcSurvives;
    procedure RestageRebuildReplacesOnlyNamedBatchKeepingOthers;
    procedure RestageEmptyChangesNothing;
    procedure RestageUnknownStagesFreshWhileRetiringNothing;
    procedure RestageComposesWithCollapseAndToggleBack;
    procedure RestageComposesWithProjectScope;
    procedure BuildOperationBindsProductionRowsToItsOperation;
    procedure RunOperationKeepsProductionRowsEmpty;
    procedure IdleProductionRowsKeepEmptyOperation;
    procedure RowsAfterOperationCloseKeepEmptyOperation;
    procedure RetiringBoundOperationKeepsLegacyRows;
    procedure SecondBuildOperationRetiresOnlyFirstBuildBatch;
    procedure RunClearKeepsBuildBatchWithResynchronisedRows;
    procedure ClearOutputKeepsEveryBatch;
    procedure SurvivorActivationAfterClearOpensStoredFile;
    procedure ACommandLinePathThatIsMissingReportsAndCarriesOn;
    procedure ACommandLineProjectPathOpensAsAProject;
  end;

implementation

const
  StartCenterHostName = 'WelcomeFrame';
  StartCenterButtonName = 'StartCenterButton';

procedure TMainFormStartCenterTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormStartCenterTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormStartCenterTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-workbench-');
  FForm := TMainForm.Create(nil);
end;

constructor TProblemsRows.Create(ATree: TTyTreeView);
begin
  inherited Create;
  FTree := ATree;
  FLines := TStringList.Create;
end;

destructor TProblemsRows.Destroy;
begin
  FLines.Free;
  inherited Destroy;
end;

function TProblemsRows.GetLines: TStrings;
var
  Entry, Header: PTyTreeNode;
begin
  FLines.Clear;
  Header := FTree.GetFirstChild(nil);
  while Header <> nil do
  begin
    FLines.Add(FTree.NodeText[Header]);
    Entry := nil;
    if FTree.Expanded[Header] then
      Entry := FTree.GetFirstChild(Header);
    while Entry <> nil do
    begin
      FLines.Add(FTree.NodeText[Entry]);
      Entry := FTree.GetNextSibling(Entry);
    end;
    Header := FTree.GetNextSibling(Header);
  end;
  Result := FLines;
end;

function TMainFormStartCenterTests.ProjectsText: string;
var
  Tree: TTyTreeView;
  Index: Integer;
begin
  Tree := ChildNamed('ProjectsTree') as TTyTreeView;
  Result := '';
  for Index := 0 to Tree.Items.Count - 1 do
    Result := Result + Tree.Items[Index].Text + LineEnding;
end;

function TMainFormStartCenterTests.ProblemsRows: TProblemsRows;
begin
  if not Assigned(FProblemsRows) then
    FProblemsRows := TProblemsRows.Create(
      ChildNamed('ProblemsTree') as TTyTreeView);
  Result := FProblemsRows;
end;

procedure TMainFormStartCenterTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
  StateDirectory: string;
begin
  FreeAndNil(FProblemsRows);
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  RestoreUserSettings;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the workbench temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormStartCenterTests.ChildNamed(const AName: string): TControl;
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

function TMainFormStartCenterTests.CountEditors: Integer;
var
  I: Integer;
begin
  Result := 0;
  Result := Result + CountOwnedComponents(FForm, TATSynEdit);
end;

function TMainFormStartCenterTests.WriteSource(const AName,
  AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMainFormStartCenterTests.TheStartCenterIsVisibleWhenTheWorkbenchOpens;
var
  MainMenu: TMainMenu;
begin
  AssertTrue('the start center greets the user on launch',
    ChildNamed(StartCenterHostName).Visible);
  AssertEquals('the start center host paints no name as a caption', '',
    ChildNamed(StartCenterHostName).Caption);
  MainMenu := FForm.FindComponent('MainMenu') as TMainMenu;
  AssertNotNull('the workbench menu is reachable', MainMenu);
  AssertNotNull('the help menu keeps a welcome leaf',
    MainMenu.Items.Find('&Help').Find('Welcome'));
end;

procedure TMainFormStartCenterTests.OpeningAPascalFileHidesTheStartCenter;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('hello.lpr',
    'program hello;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  AssertFalse('opening a file dismisses the start center',
    ChildNamed(StartCenterHostName).Visible);
end;

procedure TMainFormStartCenterTests.TheStartCenterButtonBringsItBack;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('hello.lpr',
    'program hello;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  AssertFalse('the start center is dismissed',
    ChildNamed(StartCenterHostName).Visible);
  FForm.ToggleStartCenterForTest;
  AssertTrue('the start center is recoverable',
    ChildNamed(StartCenterHostName).Visible);
  FForm.ToggleStartCenterForTest;
  AssertTrue('invoking Welcome again keeps it showing, as it opens or activates',
    ChildNamed(StartCenterHostName).Visible);
end;

procedure TMainFormStartCenterTests.AWorkbenchWithNoToolchainStillOpensAndEditsPascal;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('readable.pas',
    'unit readable;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('a Pascal file opens with the start center on screen',
    FForm.OpenDocument(SourcePath));
  AssertNotNull('a document is bound', FForm.Controller.Document);
  AssertEquals('the whole file is available for reading', 4,
    Length(FForm.Controller.Document.Text) -
    Length(StringReplace(string(FForm.Controller.Document.Text), #10, '',
    [rfReplaceAll])));
  FForm.Controller.Document.ReplaceText(
    'unit readable;'#13#10'interface'#13#10'implementation'#13#10#13#10'end.'#13#10);
  AssertTrue('the document accepts an edit without any toolchain',
    FForm.Controller.Document.Modified);
  AssertTrue('the edited document can be saved without any toolchain',
    FForm.Controller.CanSave);
end;

procedure TMainFormStartCenterTests.TheWorkbenchStillConstructsExactlyOneCodeEditor;
var
  I: Integer;
  Memos: Integer;
begin
  AssertEquals('Welcome hides the code views at launch', 0,
    FForm.VisibleEditorCountForTest);
  Memos := CountOwnedComponents(FForm, TTyMemo);
  AssertEquals('the views still written as text are TyControls memos',
    ExpectedMemoCount, Memos);
end;

procedure TMainFormStartCenterTests.TheProjectExplorerIsItsOwnLeftPanel;
begin
  AssertTrue('the project window lives in the left bar',
    ChildNamed('ProjectWin').Parent = ChildNamed('LeftBar'));
  AssertTrue('the projects tree lives inside the project window',
    LivesInside(ChildNamed('ProjectsTree'), ChildNamed('ProjectWin')));
  AssertNull('the project host is gone', FForm.FindComponent('ProjectHost'));
end;

procedure TMainFormStartCenterTests.TheOutlineIsASectionOfExplorer;
begin
  AssertTrue('the outline section lives in Explorer',
    LivesInside(ChildNamed('OutlineSection'), ChildNamed('FilesWin')));
  AssertTrue('the outline tree lives inside the outline section',
    LivesInside(ChildNamed('OutlineTree'), ChildNamed('OutlineSection')));
  AssertNull('the outline window is gone', FForm.FindComponent('OutlineWin'));
  AssertNull('the outline host is gone', FForm.FindComponent('OutlineHost'));
end;

procedure TMainFormStartCenterTests.OpeningAProjectShowsItsMainUnit;
var
  DocumentPages: TTyTabSet;
begin
  AssertTrue('the start center is up at launch',
    ChildNamed(StartCenterHostName).Visible);
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  AssertFalse('opening a project hides the start center',
    ChildNamed(StartCenterHostName).Visible);
  AssertTrue('the controller holds the project',
    Assigned(FForm.Controller.Project));
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  AssertEquals('a project opens its main unit', 1, DocumentPages.Tabs.Count);
  AssertTrue('a project shows the document tabs',
    DocumentPages.Visible);
end;

procedure TMainFormStartCenterTests.OpeningAProjectFillsTheProjectExplorer;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  AssertTrue('the explorer names the project file',
    Pos('build_modes.lpi', ProjectsText) > 0);
  AssertTrue('the explorer lists a declared file',
    Pos('build_modes.lpr', ProjectsText) > 0);
  AssertTrue('the explorer marks the default build mode',
    Pos('Debug', ProjectsText) > 0);
end;

procedure TMainFormStartCenterTests.OpeningAProjectFillsTheOutlineFromTheRealWorker;
var
  Tree: TTyTreeView;
  Editor: TATSynEdit;
  Deadline: QWord;
  Symbol: TTyTreeNodeItem;

  function FindSymbol: TTyTreeNodeItem;
  var
    Index: Integer;
  begin
    Result := nil;
    for Index := 0 to Tree.Items.Count - 1 do
      if Pos('HelperValue', Tree.Items[Index].Text) > 0 then
        Exit(Tree.Items[Index]);
  end;

  function ShownText: string;
  var
    Index: Integer;
  begin
    Result := '';
    for Index := 0 to Tree.Items.Count - 1 do
      Result := Result + Tree.Items[Index].Text + '|';
  end;

begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  AssertTrue('its unit must open',
    FForm.OpenDocument(LpiFixturePath('helper.pas')));
  Tree := ChildNamed('OutlineTree') as TTyTreeView;
  AssertTrue('the outline is reached through Explorer''s Outline section',
    LivesInside(Tree, ChildNamed('OutlineSection')) and
    LivesInside(ChildNamed('OutlineSection'), ChildNamed('FilesWin')));
  Deadline := GetTickCount64 + 60000;
  while (FindSymbol = nil) and (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(20);
  end;
  Symbol := FindSymbol;
  AssertTrue('the real worker must fill the outline: ' + ShownText,
    Symbol <> nil);
  Tree.Selected := Symbol.Node;
  Tree.OnNodeDblClick(Tree, Symbol.Node);
  Editor := TATSynEdit(FindOwnedComponentOfClass(FForm, TATSynEdit));
  AssertTrue('activating the row must reach the declaration, caret at ' +
    IntToStr(Editor.Carets[0].PosY),
    (Editor.Carets[0].PosY = 6) or (Editor.Carets[0].PosY = 10));
end;

procedure TMainFormStartCenterTests.TheOutlineSpeaksChineseWhenAsked;
const
  EnglishHeading = 'Nothing to show.';
  ChineseHeading = #$E6#$B2#$A1#$E6#$9C#$89#$E5#$8F#$AF#$E6#$98#$BE#$E7#$A4#$BA#$E7#$9A#$84#$E5#$86#$85#$E5#$AE#$B9#$E3#$80#$82;
  EnglishHint = 'Toggle Side Bar (Ctrl+B)';
var
  Translated: TMainForm;
begin
  AssertEquals('English is the source language', EnglishHeading,
    OutlineHeadingEmpty);
  AssertTrue('the Chinese catalogs load from ' + ProductLanguageDirectory,
    ApplyProductLanguage('zh_CN'));
  try
    AssertEquals('a resource string follows the language', ChineseHeading,
      OutlineHeadingEmpty);
    Translated := TQueuedTerminalMainForm.Create(nil);
    try
      AssertTrue('a designer-authored hint follows the language: ' +
        Translated.ToggleSideBarButton.Hint,
        (Translated.ToggleSideBarButton.Hint <> '') and
        (Translated.ToggleSideBarButton.Hint <> EnglishHint));
    finally
      Translated.Free;
    end;
  finally
    RestoreProductLanguage;
  end;
  AssertEquals('restoring brings English back', EnglishHeading,
    OutlineHeadingEmpty);
  AssertFalse('an unknown locale applies nothing',
    ApplyProductLanguage('xx_XX'));
  RestoreProductLanguage;
end;

procedure TMainFormStartCenterTests.TheApplicationIconLoadsInTheLcl;
var
  Icon: TIcon;
  ImageIndex: Integer;
begin
  Icon := TIcon.Create;
  try
    Icon.LoadFromFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.ico');
    AssertTrue('the icon carries several sizes', Icon.Count >= 4);
    for ImageIndex := 0 to Icon.Count - 1 do
    begin
      Icon.Current := ImageIndex;
      AssertTrue('every size has a width', Icon.Width > 0);
      AssertTrue('every size decodes to a handle', Icon.Handle <> 0);
    end;
  finally
    Icon.Free;
  end;
end;

procedure TMainFormStartCenterTests.OpeningAGroupShowsItsTargetsWithoutOpeningDocuments;
begin
  AssertTrue('the group fixture must open',
    FForm.OpenDocument(LpgFixturePath('group_two.lpg')));
  AssertTrue('the explorer names a group target',
    Pos('alpha.lpi', ProjectsText) > 0);
  AssertEquals('a group does not enter the document strip', 0,
    FForm.Controller.Documents.Count);
  AssertTrue('its first project target is the active project',
    Assigned(FForm.Controller.Project) and
    (Pos('alpha.lpi', FForm.Controller.ActiveProjectPath) > 0));
end;

procedure TMainFormStartCenterTests.OpeningAPackageShowsItsFilesWithoutOpeningDocuments;
begin
  AssertTrue('the package fixture must open',
    FForm.OpenDocument(LpkFixturePath('minimal.lpk')));
  AssertTrue('the explorer names the package',
    Pos('TestPkg', ProjectsText) > 0);
  AssertTrue('the explorer lists a package file',
    Pos('unitone.pas', ProjectsText) > 0);
  AssertEquals('a package does not enter the document strip', 0,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormStartCenterTests.SelectingABuildModeSwitchesTheActiveConfiguration;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('mode:Release');
  AssertEquals('the configuration follows the build context list', 'Release',
    FForm.Controller.ActiveConfiguration);
  AssertTrue('the status names the switched mode',
    Pos('[Release]', FForm.Controller.StatusText) > 0);
end;

procedure TMainFormStartCenterTests.ApplyingATargetNamesItInTheStatus;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('target:x86_64-win64');
  AssertEquals('the CPU follows the build context list', 'x86_64',
    FForm.Controller.ActiveTarget.TargetCpu);
  AssertEquals('the OS follows the build context list', 'win64',
    FForm.Controller.ActiveTarget.TargetOs);
  AssertTrue('the status names the applied target',
    Pos('x86_64-win64', FForm.Controller.StatusText) > 0);
end;

procedure TMainFormStartCenterTests.TheLaunchListShowsGroupTargetsWithTheFirstSelected;
var
  Alpha, Beta: string;
  Titles: TStringArray;
begin
  AssertTrue('the group fixture must open',
    FForm.OpenDocument(LpgFixturePath('group_two.lpg')));
  Alpha := ExpandFileName(LpgFixturePath('alpha.lpi'));
  Beta := ExpandFileName(LpgFixturePath('beta.lpi'));
  FForm.OpenQuickPick(qplLaunch);
  Titles := FForm.QuickPickTitlesForTest;
  AssertEquals('the launch list lists both targets', 2, Length(Titles));
  AssertEquals('the alpha target lists', 'alpha.lpi', Titles[0]);
  AssertEquals('the beta target lists', 'beta.lpi', Titles[1]);
  AssertEquals('the first group target is selected', 0,
    FForm.QuickPickSelectedForTest);
  AssertEquals('the startup path follows the first target',
    ExpandFileName(LpgFixturePath('alpha.lpi')),
    FForm.Controller.StartupProjectPath);
end;

procedure TMainFormStartCenterTests.SwitchingDocumentsKeepsTheActiveTargetAndProfile;
var
  FirstPath, SecondPath: string;
  Target: TTyBuildTarget;
begin
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := 'x86_64';
  Target.TargetOs := 'win64';
  FForm.Controller.SetActiveTarget(Target);
  FForm.Controller.SetActiveProfile('debug-run');
  FirstPath := WriteSource('keepfirst.pas',
    'unit keepfirst;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  SecondPath := WriteSource('keepsecond.pas',
    'unit keepsecond;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second opens', FForm.OpenDocument(SecondPath));
  AssertEquals('the target survives the document switch', 'x86_64',
    FForm.Controller.ActiveBuildContext.Target.TargetCpu);
  AssertEquals('the profile survives the document switch', 'debug-run',
    FForm.Controller.ActiveBuildContext.ProfileName);
  AssertTrue('the status still names the profile',
    Pos('debug-run', FForm.Controller.StatusText) > 0);
end;

procedure TMainFormStartCenterTests.SelectingAProfileNeverStartsAProcess;
var
  Profile: TTyLaunchProfile;
  Reason: string;
  Store: TTyLaunchProfileStore;
begin
  ForceDirectories(IncludeTrailingPathDelimiter(FRoot) + '.tyfpcode');
  Store := TTyLaunchProfileStore.Create(LaunchProfileSidecarPath(FRoot));
  try
    Profile := Default(TTyLaunchProfile);
    Profile.Name := 'debug-run';
    Store.Add(Profile);
    AssertTrue('the sidecar saves', Store.Save(Reason));
  finally
    Store.Free;
  end;
  AssertTrue('a file in the workspace opens', FForm.OpenDocument(
    WriteSource('armed.pas', 'unit armed;'#13#10'interface'#13#10 +
      'implementation'#13#10'end.'#13#10)));
  FForm.OpenQuickPick(qplLaunch);
  FForm.InvokeQuickPickItemForTest('profile:debug-run');
  AssertEquals('selecting a profile only arms the context', 'debug-run',
    FForm.Controller.ActiveProfileName);
  AssertEquals('no build or run starts from the selector', 0,
    Ord(FForm.Controller.OperationState));
end;

procedure TMainFormStartCenterTests.TheToolchainListNamesTheBoundIdWhileOneChoiceStaysInspectable;
var
  BoundId: string;
  Titles: TStringArray;
begin
  BoundId := FForm.Controller.ActiveBuildContext.ToolchainId;
  FForm.OpenQuickPick(qplToolchain);
  Titles := FForm.QuickPickTitlesForTest;
  if BoundId <> '' then
  begin
    AssertTrue('the toolchain list names the bound toolchain',
      Length(Titles) > 0);
    AssertEquals('and selects it', BoundId,
      Titles[FForm.QuickPickSelectedForTest]);
  end
  else
    AssertEquals('with no binding the toolchain list stays empty', 0,
      Length(Titles));
  if BoundId <> '' then
    AssertTrue('the status still names the effective toolchain',
      Pos(BoundId, FForm.Controller.StatusText) > 0);
end;

procedure TMainFormStartCenterTests.ACommandLinePathThatIsMissingReportsAndCarriesOn;
var
  Workbench: TTyOutputView;
begin
  FForm.OpenFromCommandLine(IncludeTrailingPathDelimiter(FRoot) +
    'there-is-no-such-file.lpi');
  Workbench := FForm.Controller.OutputChannels.View(tocWorkbench);
  AssertEquals('the missing path is reported to the workbench channel', 1,
    Workbench.RowCount);
  AssertTrue('the report names the path',
    Pos('there-is-no-such-file.lpi', Workbench.RowText(0)) > 0);
  AssertEquals('the report does not take the view', Ord(tocBuild),
    Ord(FForm.Controller.OutputChannels.Shown));
  AssertTrue('the start center is still up',
    ChildNamed(StartCenterHostName).Visible);
  AssertFalse('no project was opened',
    Assigned(FForm.Controller.Project));
end;

procedure TMainFormStartCenterTests.ACommandLineProjectPathOpensAsAProject;
begin
  FForm.OpenFromCommandLine(LpiFixturePath('build_modes.lpi'));
  AssertTrue('the project opened', Assigned(FForm.Controller.Project));
  AssertEquals('it opened its main unit as a document', 1,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormStartCenterTests.TheShelfOwnsAProblemsTab;
begin
  AssertEquals('the problems window keeps its own caption', 'Problems',
    ChildNamed('ProblemsWin').Caption);
  AssertTrue('the problems window lives in the bottom bar',
    ChildNamed('ProblemsWin').Parent = ChildNamed('BottomBar'));
  AssertTrue('the problems tree lives in the problems window',
    LivesInside(ChildNamed('ProblemsTree'), ChildNamed('ProblemsWin')));
  AssertNull('ProblemsHost is gone', FForm.FindComponent('ProblemsHost'));
  AssertTrue('the problems list is a TyControls tree',
    ChildNamed('ProblemsTree') is TTyTreeView);
end;

procedure TMainFormStartCenterTests.AFailingBuildRevealsProblemsWhileSuccessNeverFocuses;
begin
  FForm.StageShelfForTest('output', False);
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  AssertEquals('a failing build reveals the problems list', 'problems',
    FForm.ShelfPageForTest);
  FForm.StageShelfForTest('output', False);
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  AssertEquals('a succeeding build never focuses the shelf', 'output',
    FForm.ShelfPageForTest);
end;

procedure TMainFormStartCenterTests.ActivatingTheSecondProblemsRowOpensTheSecondDiagnosticFile;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('probalpha.pas',
    'unit probalpha;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  SecondPath := WriteSource('probbeta.pas',
    'unit probbeta;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  FForm.StageOutputLineForTest('Free Pascal Compiler version 3.2.2');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(3,4) Error: Second failure');
  FForm.ActivateProblemsRowForTest(3);
  AssertEquals('activating the grouped row opens the second file',
    ExpandFileName(SecondPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.TheProblemsFilterNarrowsTheListToErrors;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probgamma.pas(1,1) Hint: Third hint');
  FForm.SelectProblemsFilterForTest(1);
  Memo := ProblemsRows;
  AssertEquals('the errors filter lists one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the error row survives the filter',
    Pos('probalpha.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.TheStatusNamesProblemTotalsWhileFiltered;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsFilterForTest(1);
  FForm.Poll;
  AssertTrue('the status names the error total',
    Pos('1 error', FForm.StatusTextForTest) > 0);
  AssertTrue('the status names the warning total even while filtered',
    Pos('1 warning', FForm.StatusTextForTest) > 0);
end;

procedure TMainFormStartCenterTests.ActivatingUnderWarningsFilterOpensTheWarningFile;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('probalpha.pas',
    'unit probalpha;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  SecondPath := WriteSource('probbeta.pas',
    'unit probbeta;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(3,4) Warning: Second warning');
  FForm.SelectProblemsFilterForTest(2);
  FForm.ActivateProblemsRowForTest(1);
  AssertEquals('activating the visible warning row opens the warning file',
    ExpandFileName(SecondPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.TheProblemsListGroupsEntriesUnderFileHeaders;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  Memo := ProblemsRows;
  AssertEquals('two groups render five memo lines', 5, Memo.Lines.Count);
  AssertEquals('the first file owns the first header', 'probalpha.pas (2)',
    Memo.Lines[0]);
  AssertTrue('the first entry follows its header',
    Pos('[Error] probalpha', Memo.Lines[1]) > 0);
  AssertEquals('the second file owns the second header', 'probbeta.pas (1)',
    Memo.Lines[3]);
end;

procedure TMainFormStartCenterTests.ActivatingAHeaderRowChangesNothing;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('probalpha.pas',
    'unit probalpha;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  SecondPath := WriteSource('probbeta.pas',
    'unit probbeta;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  FForm.StageOutputLineForTest('probbeta.pas(3,4) Warning: First warning');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: Second failure');
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('activating a header leaves the active document alone',
    ExpandFileName(FirstPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.ActivatingAGroupedEntryOpensTheRightFile;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('probalpha.pas',
    'unit probalpha;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  SecondPath := WriteSource('probbeta.pas',
    'unit probbeta;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  FForm.StageOutputLineForTest('probbeta.pas(3,4) Warning: First warning');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: Second failure');
  FForm.ActivateProblemsRowForTest(1);
  AssertEquals('activating the grouped entry opens its file',
    ExpandFileName(SecondPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.TheProblemsScopeStaysDisabledWithNoProject;
var
  Memo: TProblemsRows;
  Scope: TTyCheckBox;
begin
  AssertFalse('no project is open at launch', Assigned(FForm.Controller.Project));
  Scope := ChildNamed('ProjectCheck') as TTyCheckBox;
  AssertFalse('the scope stays disabled with no project', Scope.Enabled);
  AssertFalse('the scope rests at all files', Scope.Checked);
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  Memo := ProblemsRows;
  AssertEquals('the unscoped list keeps both groups', 4, Memo.Lines.Count);
end;

procedure TMainFormStartCenterTests.OpeningAProjectNarrowsProblemsToProjectFiles;
var
  InProject: string;
  Memo: TProblemsRows;
  Output: TTyMemo;
  Scope: TTyCheckBox;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  AssertTrue('the controller holds the project',
    Assigned(FForm.Controller.Project));
  FForm.Poll;
  Scope := ChildNamed('ProjectCheck') as TTyCheckBox;
  AssertTrue('the scope enables while a project is open', Scope.Enabled);
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the scoped list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the in-project row survives the scope',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the out-of-project row leaves the list',
    Pos('outsider.pas', Memo.Lines.Text) > 0);
  Output := ChildNamed('OutputMemo') as TTyMemo;
  AssertEquals('the raw output stays whole', 2, Output.Lines.Count);
end;

procedure TMainFormStartCenterTests.TheStatusNamesInScopeTotalsUnderProjectScope;
var
  InProject: string;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  AssertTrue('the status names the in-scope error',
    Pos('1 error', FForm.StatusTextForTest) > 0);
  AssertFalse('the out-of-scope warning leaves the status',
    Pos('warning', FForm.StatusTextForTest) > 0);
end;

procedure TMainFormStartCenterTests.TheContextScopeNarrowsToCurrentConfiguration;
var
  Memo: TProblemsRows;
  Output: TTyMemo;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.StageOutputLineForTest('ctxalpha.pas(2,1) Error: First failure');
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('mode:Release');
  FForm.StageOutputLineForTest('ctxbeta.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsContextForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the context list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the current-context row survives',
    Pos('Second warning', Memo.Lines.Text) > 0);
  AssertFalse('the old-context row leaves the list',
    Pos('ctxalpha.pas', Memo.Lines.Text) > 0);
  Output := ChildNamed('OutputMemo') as TTyMemo;
  AssertEquals('the raw output stays whole', 2, Output.Lines.Count);
end;

procedure TMainFormStartCenterTests.ContextPlusProjectScopeCompose;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('mode:Release');
  FForm.StageOutputLineForTest(InProject + '(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('outsider.pas(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.SelectProblemsContextForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('both scopes keep one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the in-project in-context row survives',
    Pos('Second warning', Memo.Lines.Text) > 0);
  AssertFalse('the old-context row leaves the composed list',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the out-of-project row leaves the composed list',
    Pos('outsider.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.TheStatusNamesInContextTotalsUnderContextScope;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.StageOutputLineForTest('ctxalpha.pas(2,1) Error: First failure');
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('mode:Release');
  FForm.StageOutputLineForTest('ctxbeta.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsContextForTest(1);
  FForm.Poll;
  AssertTrue('the status names the in-context warning',
    Pos('1 warning', FForm.StatusTextForTest) > 0);
  AssertFalse('the old-context error leaves the status',
    Pos('error', FForm.StatusTextForTest) > 0);
end;

procedure TMainFormStartCenterTests.TheFullContextScopeNarrowsOnTargetSwitch;
var
  FirstTarget: TTyBuildTarget;
  Memo: TProblemsRows;
  Output: TTyMemo;
  SecondTarget: TTyBuildTarget;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FirstTarget := Default(TTyBuildTarget);
  FirstTarget.TargetCpu := 'x86_64';
  FirstTarget.TargetOs := 'win64';
  FForm.Controller.SetActiveTarget(FirstTarget);
  FForm.Controller.SetActiveProfile('P1');
  FForm.StageOutputLineForTest('fullalpha.pas(2,1) Error: First failure');
  SecondTarget := Default(TTyBuildTarget);
  SecondTarget.TargetCpu := 'aarch64';
  SecondTarget.TargetOs := 'win64';
  FForm.Controller.SetActiveTarget(SecondTarget);
  FForm.StageOutputLineForTest('fullbeta.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsContextForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the full context list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the current-target row survives',
    Pos('Second warning', Memo.Lines.Text) > 0);
  AssertFalse('the old-target row leaves the list',
    Pos('fullalpha.pas', Memo.Lines.Text) > 0);
  Output := ChildNamed('OutputMemo') as TTyMemo;
  AssertEquals('the raw output stays whole', 2, Output.Lines.Count);
end;

procedure TMainFormStartCenterTests.FullContextPlusProjectScopePlusProfileCompose;
var
  InProject: string;
  Memo: TProblemsRows;
  Target: TTyBuildTarget;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := 'x86_64';
  Target.TargetOs := 'win64';
  FForm.Controller.SetActiveTarget(Target);
  FForm.Controller.SetActiveProfile('P1');
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.Controller.SetActiveProfile('P2');
  FForm.StageOutputLineForTest(InProject + '(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('outsider.pas(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.SelectProblemsContextForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('all three scopes keep one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the in-project in-context in-profile row survives',
    Pos('Second warning', Memo.Lines.Text) > 0);
  AssertFalse('the old-profile row leaves the composed list',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the out-of-project row leaves the composed list',
    Pos('outsider.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.TheStatusNamesInFullContextTotalsUnderContextScope;
var
  FirstTarget: TTyBuildTarget;
  SecondTarget: TTyBuildTarget;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FirstTarget := Default(TTyBuildTarget);
  FirstTarget.TargetCpu := 'x86_64';
  FirstTarget.TargetOs := 'win64';
  FForm.Controller.SetActiveTarget(FirstTarget);
  FForm.Controller.SetActiveProfile('P1');
  FForm.StageOutputLineForTest('fullalpha.pas(2,1) Error: First failure');
  SecondTarget := Default(TTyBuildTarget);
  SecondTarget.TargetCpu := 'aarch64';
  SecondTarget.TargetOs := 'win64';
  FForm.Controller.SetActiveTarget(SecondTarget);
  FForm.Controller.SetActiveProfile('P2');
  FForm.StageOutputLineForTest('fullbeta.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsContextForTest(1);
  FForm.Poll;
  AssertTrue('the status names the in-context warning',
    Pos('1 warning', FForm.StatusTextForTest) > 0);
  AssertFalse('the old-context error leaves the status',
    Pos('error', FForm.StatusTextForTest) > 0);
end;

procedure TMainFormStartCenterTests.TheProducerScopeNarrowsToFpcRows;
var
  Memo: TProblemsRows;
  Output: TTyMemo;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.StageOutputLineForTest('prodalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineWithProducerForTest(
    'prodbeta.pas(5,3) Warning: Second warning', 'Designer');
  FForm.SelectProblemsProducerForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the producer list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the FPC row survives',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the other-producer row leaves the list',
    Pos('prodbeta.pas', Memo.Lines.Text) > 0);
  Output := ChildNamed('OutputMemo') as TTyMemo;
  AssertEquals('the raw output stays whole', 2, Output.Lines.Count);
end;

procedure TMainFormStartCenterTests.ProducerPlusProjectScopePlusContextCompose;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineWithProducerForTest(
    InProject + '(5,3) Warning: Second warning', 'Designer');
  FForm.StageOutputLineForTest('outsider.pas(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.SelectProblemsContextForTest(1);
  FForm.SelectProblemsProducerForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('all four scopes keep one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the in-project in-context FPC row survives',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the other-producer row leaves the composed list',
    Pos('Second warning', Memo.Lines.Text) > 0);
  AssertFalse('the out-of-project row leaves the composed list',
    Pos('outsider.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.TheStatusNamesInProducerTotalsUnderProducerScope;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.StageOutputLineForTest('prodalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineWithProducerForTest(
    'prodbeta.pas(5,3) Warning: Second warning', 'Designer');
  FForm.SelectProblemsProducerForTest(1);
  FForm.Poll;
  AssertTrue('the status names the in-producer error',
    Pos('1 error', FForm.StatusTextForTest) > 0);
  AssertFalse('the other-producer warning leaves the status',
    Pos('warning', FForm.StatusTextForTest) > 0);
end;

procedure TMainFormStartCenterTests.TheLifecycleScopeNarrowsToBuildRows;
var
  Memo: TProblemsRows;
  Output: TTyMemo;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.StageOutputLineForTest('lifealpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineWithLifecycleForTest(
    'lifebeta.pas(5,3) Warning: Second warning', 'Live');
  FForm.SelectProblemsLifecycleForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the lifecycle list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the Build row survives',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the other-lifetime row leaves the list',
    Pos('lifebeta.pas', Memo.Lines.Text) > 0);
  Output := ChildNamed('OutputMemo') as TTyMemo;
  AssertEquals('the raw output stays whole', 2, Output.Lines.Count);
end;

procedure TMainFormStartCenterTests.LifecyclePlusScopesCompose;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineWithLifecycleForTest(
    InProject + '(5,3) Warning: Second warning', 'Live');
  FForm.StageOutputLineForTest('outsider.pas(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.SelectProblemsContextForTest(1);
  FForm.SelectProblemsProducerForTest(1);
  FForm.SelectProblemsLifecycleForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('all five scopes keep one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the in-project in-context FPC Build row survives',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the other-lifetime row leaves the composed list',
    Pos('Second warning', Memo.Lines.Text) > 0);
  AssertFalse('the out-of-project row leaves the composed list',
    Pos('outsider.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.TheStatusNamesInLifecycleTotalsUnderLifecycleScope;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  FForm.StageOutputLineForTest('lifealpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineWithLifecycleForTest(
    'lifebeta.pas(5,3) Warning: Second warning', 'Live');
  FForm.SelectProblemsLifecycleForTest(1);
  FForm.Poll;
  AssertTrue('the status names the in-lifecycle error',
    Pos('1 error', FForm.StatusTextForTest) > 0);
  AssertFalse('the other-lifetime warning leaves the status',
    Pos('warning', FForm.StatusTextForTest) > 0);
end;

procedure TMainFormStartCenterTests.ActivatingAHeaderCollapsesAndReexpandsItsGroup;
var
  FirstPath, SecondPath: string;
  Memo: TProblemsRows;
  Output: TTyMemo;
begin
  FirstPath := WriteSource('probalpha.pas',
    'unit probalpha;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  SecondPath := WriteSource('probbeta.pas',
    'unit probbeta;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  Memo := ProblemsRows;
  AssertEquals('two groups render five memo lines', 5, Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('collapsing hides the entries', 3, Memo.Lines.Count);
  AssertEquals('the collapsed header carries its mark',
    'probalpha.pas (2) [+]', Memo.Lines[0]);
  Output := ChildNamed('OutputMemo') as TTyMemo;
  AssertEquals('the raw output stays whole', 3, Output.Lines.Count);
  FForm.ActivateProblemsRowForTest(2);
  AssertEquals('the visible beta row opens its file',
    ExpandFileName(SecondPath), FForm.Controller.Document.Path);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling again restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the restored header drops its mark', 'probalpha.pas (2)',
    Memo.Lines[0]);
end;

procedure TMainFormStartCenterTests.CollapsedGroupComposesWithProjectScope;
var
  InProject: string;
  Memo: TProblemsRows;
  Output: TTyMemo;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest(InProject + '(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the scoped list keeps one header plus two rows', 3,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  AssertTrue('the collapsed scoped header carries its mark',
    Pos('[+]', Memo.Lines[0]) > 0);
  AssertFalse('the out-of-project row stays out',
    Pos('outsider.pas', Memo.Lines.Text) > 0);
  Output := ChildNamed('OutputMemo') as TTyMemo;
  AssertEquals('the raw output stays whole', 3, Output.Lines.Count);
end;

procedure TMainFormStartCenterTests.StatusNamesIdenticalTotalsWhileCollapsed;
var
  BeforeStatus: string;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.Poll;
  BeforeStatus := FForm.StatusTextForTest;
  AssertTrue('the status names the error before collapse',
    Pos('1 error', BeforeStatus) > 0);
  AssertTrue('the status names the warning before collapse',
    Pos('1 warning', BeforeStatus) > 0);
  FForm.ActivateProblemsRowForTest(0);
  FForm.Poll;
  AssertTrue('the status still names the error while collapsed',
    Pos('1 error', FForm.StatusTextForTest) > 0);
  AssertTrue('the status still names the warning while collapsed',
    Pos('1 warning', FForm.StatusTextForTest) > 0);
end;

procedure TMainFormStartCenterTests.BatchIdentitySurvivesCollapseAndToggleBack;
var
  BetaIdentity: Integer;
  FirstIdentity: Integer;
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  AssertEquals('the first alpha entry owns the first identity', 1,
    FForm.ProblemsBatchIdentityForTest(1));
  BetaIdentity := FForm.ProblemsBatchIdentityForTest(4);
  AssertEquals('the beta entry owns the second identity', 2, BetaIdentity);
  AssertEquals('a header owns no identity', 0,
    FForm.ProblemsBatchIdentityForTest(0));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps its identity at its new row',
    BetaIdentity, FForm.ProblemsBatchIdentityForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  FirstIdentity := FForm.ProblemsBatchIdentityForTest(1);
  AssertEquals('the first alpha entry keeps its identity', 1,
    FirstIdentity);
end;

procedure TMainFormStartCenterTests.BatchIdentitySurvivesFilterChangeAtNewRow;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  AssertEquals('the alpha error owns the first identity under all rows',
    1, FForm.ProblemsBatchIdentityForTest(1));
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its identity at its filtered row',
    1, FForm.ProblemsBatchIdentityForTest(1));
  AssertEquals('the header owns no identity while filtered', 0,
    FForm.ProblemsBatchIdentityForTest(0));
end;

procedure TMainFormStartCenterTests.BatchIdentityComposesWithProjectScope;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest(InProject + '(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  AssertEquals('the first in-project entry owns the first identity', 1,
    FForm.ProblemsBatchIdentityForTest(1));
  AssertEquals('the second in-project entry owns the third identity', 3,
    FForm.ProblemsBatchIdentityForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the third identity at its row', 3,
    FForm.ProblemsBatchIdentityForTest(2));
  AssertEquals('the outsider row stays out of the scoped map', 0,
    FForm.ProblemsBatchIdentityForTest(4));
end;

procedure TMainFormStartCenterTests.StableIdentitySurvivesCollapseAndToggleBack;
var
  BetaValue: string;
  FirstValue: string;
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  FirstValue := FForm.ProblemsStableIdentityForTest(1);
  AssertFalse('the first alpha entry owns a stable value',
    FirstValue = '');
  BetaValue := FForm.ProblemsStableIdentityForTest(4);
  AssertFalse('the beta entry owns a stable value', BetaValue = '');
  AssertTrue('distinct entries own distinct stable values',
    FirstValue <> BetaValue);
  AssertEquals('a header owns no stable value', '',
    FForm.ProblemsStableIdentityForTest(0));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps its stable value at its new row',
    BetaValue, FForm.ProblemsStableIdentityForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its stable value', FirstValue,
    FForm.ProblemsStableIdentityForTest(1));
end;

procedure TMainFormStartCenterTests.StableIdentitySurvivesFilterChangeAtNewRow;
var
  AllValue: string;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  AllValue := FForm.ProblemsStableIdentityForTest(1);
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its stable value at its filtered row',
    AllValue, FForm.ProblemsStableIdentityForTest(1));
  AssertEquals('the header owns no stable value while filtered', '',
    FForm.ProblemsStableIdentityForTest(0));
end;

procedure TMainFormStartCenterTests.StableIdentityComposesWithProjectScope;
var
  FirstValue: string;
  InProject: string;
  Memo: TProblemsRows;
  ThirdValue: string;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest(InProject + '(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  FirstValue := FForm.ProblemsStableIdentityForTest(1);
  ThirdValue := FForm.ProblemsStableIdentityForTest(2);
  AssertFalse('the first in-project entry owns a stable value',
    FirstValue = '');
  AssertFalse('the second in-project entry owns a stable value',
    ThirdValue = '');
  AssertTrue('two in-project entries own distinct stable values',
    FirstValue <> ThirdValue);
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the third value at its row', ThirdValue,
    FForm.ProblemsStableIdentityForTest(2));
  AssertEquals('the outsider row stays out of the scoped map', '',
    FForm.ProblemsStableIdentityForTest(4));
end;

procedure TMainFormStartCenterTests.CodeSurvivesCollapseAndToggleBack;
var
  BetaCode: string;
  FirstCode: string;
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: (5000) First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: (2001) Third warning');
  FirstCode := FForm.ProblemsCodeForTest(1);
  AssertEquals('the first alpha entry owns its code', '5000', FirstCode);
  BetaCode := FForm.ProblemsCodeForTest(4);
  AssertEquals('the beta entry owns no code', '', BetaCode);
  AssertEquals('a header owns no code', '',
    FForm.ProblemsCodeForTest(0));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps its empty code at its new row',
    BetaCode, FForm.ProblemsCodeForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its code', FirstCode,
    FForm.ProblemsCodeForTest(1));
end;

procedure TMainFormStartCenterTests.CodeSurvivesFilterChangeAtNewRow;
var
  AllCode: string;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: (5000) First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: (2001) Third warning');
  AllCode := FForm.ProblemsCodeForTest(1);
  AssertEquals('the staged alpha error owns its code', '5000', AllCode);
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its code at its filtered row',
    AllCode, FForm.ProblemsCodeForTest(1));
  AssertEquals('the header owns no code while filtered', '',
    FForm.ProblemsCodeForTest(0));
end;

procedure TMainFormStartCenterTests.CodeComposesWithProjectScope;
var
  FirstCode: string;
  InProject: string;
  Memo: TProblemsRows;
  ThirdCode: string;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: (5000) First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest(InProject + '(7,1) Warning: (2001) Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  FirstCode := FForm.ProblemsCodeForTest(1);
  ThirdCode := FForm.ProblemsCodeForTest(2);
  AssertEquals('the first in-project entry owns its code', '5000',
    FirstCode);
  AssertEquals('the second in-project entry owns its code', '2001',
    ThirdCode);
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the third code at its row', ThirdCode,
    FForm.ProblemsCodeForTest(2));
  AssertEquals('the outsider row stays out of the scoped map', '',
    FForm.ProblemsCodeForTest(4));
end;

procedure TMainFormStartCenterTests.OperationSurvivesCollapseAndToggleBack;
var
  FirstOperation: string;
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(7,1) Warning: Third warning', 'op-42');
  FirstOperation := FForm.ProblemsOperationForTest(1);
  AssertEquals('the first alpha entry owns its operation', 'op-41',
    FirstOperation);
  AssertEquals('a header owns no operation', '',
    FForm.ProblemsOperationForTest(0));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps its empty owner at its new row', '',
    FForm.ProblemsOperationForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its operation', FirstOperation,
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.OperationSurvivesFilterChangeAtNewRow;
var
  AllOperation: string;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(7,1) Warning: Third warning', 'op-42');
  AllOperation := FForm.ProblemsOperationForTest(1);
  AssertEquals('the staged alpha error owns its operation', 'op-41',
    AllOperation);
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its operation at its filtered row',
    AllOperation, FForm.ProblemsOperationForTest(1));
  AssertEquals('the header owns no operation while filtered', '',
    FForm.ProblemsOperationForTest(0));
end;

procedure TMainFormStartCenterTests.OperationComposesWithProjectScope;
var
  FirstOperation: string;
  InProject: string;
  Memo: TProblemsRows;
  ThirdOperation: string;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineWithOperationForTest(
    InProject + '(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    InProject + '(7,1) Warning: Third warning', 'op-42');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  FirstOperation := FForm.ProblemsOperationForTest(1);
  ThirdOperation := FForm.ProblemsOperationForTest(2);
  AssertEquals('the first in-project entry owns its operation', 'op-41',
    FirstOperation);
  AssertEquals('the second in-project entry owns its operation', 'op-42',
    ThirdOperation);
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the third owner at its row',
    ThirdOperation, FForm.ProblemsOperationForTest(2));
  AssertEquals('the outsider row stays out of the scoped map', '',
    FForm.ProblemsOperationForTest(4));
end;

procedure TMainFormStartCenterTests.RangeEndSurvivesCollapseAndToggleBack;
var
  FirstEndColumn: Integer;
  FirstEndLine: Integer;
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  FirstEndLine := FForm.ProblemsEndLineForTest(1);
  FirstEndColumn := FForm.ProblemsEndColumnForTest(1);
  AssertEquals('the first alpha entry ends where it starts', 2, FirstEndLine);
  AssertEquals('the first alpha entry ends where it starts', 1, FirstEndColumn);
  AssertEquals('a header owns no range end', 0,
    FForm.ProblemsEndLineForTest(0));
  AssertEquals('a header owns no range end', 0,
    FForm.ProblemsEndColumnForTest(0));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps its range end at its new row', 5,
    FForm.ProblemsEndLineForTest(2));
  AssertEquals('the beta entry keeps its range end at its new row', 3,
    FForm.ProblemsEndColumnForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its range end', FirstEndLine,
    FForm.ProblemsEndLineForTest(1));
  AssertEquals('the first alpha entry keeps its range end', FirstEndColumn,
    FForm.ProblemsEndColumnForTest(1));
end;

procedure TMainFormStartCenterTests.RangeEndSurvivesFilterChangeAtNewRow;
var
  AllEndColumn: Integer;
  AllEndLine: Integer;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  AllEndLine := FForm.ProblemsEndLineForTest(1);
  AllEndColumn := FForm.ProblemsEndColumnForTest(1);
  AssertEquals('the staged alpha error ends where it starts', 2, AllEndLine);
  AssertEquals('the staged alpha error ends where it starts', 1, AllEndColumn);
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its range end at its filtered row',
    AllEndLine, FForm.ProblemsEndLineForTest(1));
  AssertEquals('the alpha error keeps its range end at its filtered row',
    AllEndColumn, FForm.ProblemsEndColumnForTest(1));
  AssertEquals('the header owns no range end while filtered', 0,
    FForm.ProblemsEndLineForTest(0));
  AssertEquals('the header owns no range end while filtered', 0,
    FForm.ProblemsEndColumnForTest(0));
end;

procedure TMainFormStartCenterTests.RangeEndComposesWithProjectScope;
var
  FirstEndColumn: Integer;
  FirstEndLine: Integer;
  InProject: string;
  Memo: TProblemsRows;
  ThirdEndColumn: Integer;
  ThirdEndLine: Integer;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineForTest(InProject + '(2,1) Error: First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest(InProject + '(7,1) Warning: Third warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  FirstEndLine := FForm.ProblemsEndLineForTest(1);
  FirstEndColumn := FForm.ProblemsEndColumnForTest(1);
  ThirdEndLine := FForm.ProblemsEndLineForTest(2);
  ThirdEndColumn := FForm.ProblemsEndColumnForTest(2);
  AssertEquals('the first in-project entry ends where it starts', 2,
    FirstEndLine);
  AssertEquals('the first in-project entry ends where it starts', 1,
    FirstEndColumn);
  AssertEquals('the second in-project entry ends where it starts', 7,
    ThirdEndLine);
  AssertEquals('the second in-project entry ends where it starts', 1,
    ThirdEndColumn);
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the third range end at its row',
    ThirdEndLine, FForm.ProblemsEndLineForTest(2));
  AssertEquals('toggling back keeps the third range end at its row',
    ThirdEndColumn, FForm.ProblemsEndColumnForTest(2));
  AssertEquals('the outsider row stays out of the scoped map', 0,
    FForm.ProblemsEndLineForTest(4));
  AssertEquals('the outsider row stays out of the scoped map', 0,
    FForm.ProblemsEndColumnForTest(4));
end;

procedure TMainFormStartCenterTests.RelatedSurvivesCollapseAndToggleBack;
var
  First: TTyRelatedLocation;
  Memo: TProblemsRows;
  Second: TTyRelatedLocation;
  Third: TTyRelatedLocation;
  Found: TTyRelatedLocation;
begin
  First.FileName := 'relone.pas';
  First.Line := 10;
  First.Column := 5;
  First.EndLine := 10;
  First.EndColumn := 9;
  First.MessageText := 'first note';
  Second.FileName := 'reltwo.pas';
  Second.Line := 20;
  Second.Column := 1;
  Second.EndLine := 20;
  Second.EndColumn := 4;
  Second.MessageText := 'second note';
  Third.FileName := 'relthree.pas';
  Third.Line := 30;
  Third.Column := 2;
  Third.EndLine := 30;
  Third.EndColumn := 6;
  Third.MessageText := 'third note';
  FForm.StageOutputLineWithRelatedForTest(
    'probalpha.pas(2,1) Error: First failure', [First, Second]);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithRelatedForTest(
    'probalpha.pas(7,1) Warning: Third warning', [Third]);
  AssertEquals('the first alpha entry owns two notes', 2,
    FForm.ProblemsRelatedCountForTest(1));
  Found := FForm.ProblemsRelatedLocationForTest(1, 0);
  AssertEquals('the first note names its file', 'relone.pas', Found.FileName);
  AssertEquals('the first note names its line', 10, Found.Line);
  AssertEquals('a header owns no notes', 0,
    FForm.ProblemsRelatedCountForTest(0));
  Found := FForm.ProblemsRelatedLocationForTest(0, 0);
  AssertEquals('a header owns no note file', '', Found.FileName);
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps zero notes at its new row', 0,
    FForm.ProblemsRelatedCountForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its notes', 2,
    FForm.ProblemsRelatedCountForTest(1));
  Found := FForm.ProblemsRelatedLocationForTest(1, 1);
  AssertEquals('the second note survives the toggle', 'reltwo.pas',
    Found.FileName);
  Found := FForm.ProblemsRelatedLocationForTest(2, 0);
  AssertEquals('the third note survives the toggle', 'relthree.pas',
    Found.FileName);
end;

procedure TMainFormStartCenterTests.RelatedSurvivesFilterChangeAtNewRow;
var
  First: TTyRelatedLocation;
  AllCount: Integer;
  Found: TTyRelatedLocation;
  Second: TTyRelatedLocation;
begin
  First.FileName := 'relone.pas';
  First.Line := 10;
  First.Column := 5;
  First.EndLine := 10;
  First.EndColumn := 9;
  First.MessageText := 'first note';
  Second.FileName := 'reltwo.pas';
  Second.Line := 20;
  Second.Column := 1;
  Second.EndLine := 20;
  Second.EndColumn := 4;
  Second.MessageText := 'second note';
  FForm.StageOutputLineWithRelatedForTest(
    'probalpha.pas(2,1) Error: First failure', [First, Second]);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  AllCount := FForm.ProblemsRelatedCountForTest(1);
  AssertEquals('the staged alpha error owns two notes', 2, AllCount);
  Found := FForm.ProblemsRelatedLocationForTest(1, 0);
  AssertEquals('the staged note names its file', 'relone.pas',
    Found.FileName);
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its notes at its filtered row',
    AllCount, FForm.ProblemsRelatedCountForTest(1));
  Found := FForm.ProblemsRelatedLocationForTest(1, 1);
  AssertEquals('the second note keeps its file at its filtered row',
    'reltwo.pas', Found.FileName);
  AssertEquals('the header owns no notes while filtered', 0,
    FForm.ProblemsRelatedCountForTest(0));
end;

procedure TMainFormStartCenterTests.RelatedComposesWithProjectScope;
var
  First: TTyRelatedLocation;
  InProject: string;
  Memo: TProblemsRows;
  Third: TTyRelatedLocation;
  Found: TTyRelatedLocation;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  First.FileName := 'relone.pas';
  First.Line := 10;
  First.Column := 5;
  First.EndLine := 10;
  First.EndColumn := 9;
  First.MessageText := 'first note';
  Third.FileName := 'relthree.pas';
  Third.Line := 30;
  Third.Column := 2;
  Third.EndLine := 30;
  Third.EndColumn := 6;
  Third.MessageText := 'third note';
  FForm.StageOutputLineWithRelatedForTest(
    InProject + '(2,1) Error: First failure', [First]);
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithRelatedForTest(
    InProject + '(7,1) Warning: Third warning', [Third]);
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  AssertEquals('the first in-project entry owns one note', 1,
    FForm.ProblemsRelatedCountForTest(1));
  AssertEquals('the second in-project entry owns one note', 1,
    FForm.ProblemsRelatedCountForTest(2));
  Found := FForm.ProblemsRelatedLocationForTest(1, 0);
  AssertEquals('the first note survives the scope', 'relone.pas',
    Found.FileName);
  Found := FForm.ProblemsRelatedLocationForTest(2, 0);
  AssertEquals('the third note survives the scope', 'relthree.pas',
    Found.FileName);
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  Found := FForm.ProblemsRelatedLocationForTest(2, 0);
  AssertEquals('toggling back keeps the third note at its row',
    'relthree.pas', Found.FileName);
  AssertEquals('the outsider row stays out of the scoped map', 0,
    FForm.ProblemsRelatedCountForTest(4));
end;

procedure TMainFormStartCenterTests.TagsSurvivesCollapseAndToggleBack;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithTagsForTest(
    'probalpha.pas(2,1) Error: First failure', ['unused', 'slow']);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithTagsForTest(
    'probalpha.pas(7,1) Warning: Third warning', ['slow']);
  AssertEquals('the first alpha entry owns two tags', 2,
    FForm.ProblemsTagCountForTest(1));
  AssertTrue('the first entry owns unused',
    FForm.ProblemsHasTagForTest(1, 'unused'));
  AssertFalse('the missing tag reads False',
    FForm.ProblemsHasTagForTest(1, 'missing'));
  AssertEquals('a header owns no tags', 0,
    FForm.ProblemsTagCountForTest(0));
  AssertFalse('a header owns no membership',
    FForm.ProblemsHasTagForTest(0, 'unused'));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps zero tags at its new row', 0,
    FForm.ProblemsTagCountForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its tags', 2,
    FForm.ProblemsTagCountForTest(1));
  AssertTrue('the second tag survives the toggle',
    FForm.ProblemsHasTagForTest(1, 'slow'));
  AssertEquals('the third entry keeps its tag', 1,
    FForm.ProblemsTagCountForTest(2));
  AssertTrue('the third tag survives the toggle',
    FForm.ProblemsHasTagForTest(2, 'slow'));
end;

procedure TMainFormStartCenterTests.TagsSurvivesFilterChangeAtNewRow;
var
  AllCount: Integer;
begin
  FForm.StageOutputLineWithTagsForTest(
    'probalpha.pas(2,1) Error: First failure', ['unused', 'slow']);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  AllCount := FForm.ProblemsTagCountForTest(1);
  AssertEquals('the staged alpha error owns two tags', 2, AllCount);
  AssertTrue('the staged entry owns unused',
    FForm.ProblemsHasTagForTest(1, 'unused'));
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its tags at its filtered row',
    AllCount, FForm.ProblemsTagCountForTest(1));
  AssertTrue('the slow tag keeps membership at its filtered row',
    FForm.ProblemsHasTagForTest(1, 'slow'));
  AssertEquals('the header owns no tags while filtered', 0,
    FForm.ProblemsTagCountForTest(0));
end;

procedure TMainFormStartCenterTests.TagsComposesWithProjectScope;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineWithTagsForTest(
    InProject + '(2,1) Error: First failure', ['unused']);
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithTagsForTest(
    InProject + '(7,1) Warning: Third warning', ['slow']);
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  AssertEquals('the first in-project entry owns one tag', 1,
    FForm.ProblemsTagCountForTest(1));
  AssertEquals('the second in-project entry owns one tag', 1,
    FForm.ProblemsTagCountForTest(2));
  AssertTrue('the first tag survives the scope',
    FForm.ProblemsHasTagForTest(1, 'unused'));
  AssertTrue('the third tag survives the scope',
    FForm.ProblemsHasTagForTest(2, 'slow'));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertTrue('toggling back keeps the third tag at its row',
    FForm.ProblemsHasTagForTest(2, 'slow'));
  AssertEquals('the outsider row stays out of the scoped map', 0,
    FForm.ProblemsTagCountForTest(4));
end;

procedure TMainFormStartCenterTests.FixesSurvivesCollapseAndToggleBack;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithFixesForTest(
    'probalpha.pas(2,1) Error: First failure', ['add uses', 'qualify name']);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithFixesForTest(
    'probalpha.pas(7,1) Warning: Third warning', ['qualify name']);
  AssertEquals('the first alpha entry owns two fixes', 2,
    FForm.ProblemsFixCountForTest(1));
  AssertTrue('the first entry owns add uses',
    FForm.ProblemsHasFixForTest(1, 'add uses'));
  AssertFalse('the missing fix reads False',
    FForm.ProblemsHasFixForTest(1, 'missing'));
  AssertEquals('a header owns no fixes', 0,
    FForm.ProblemsFixCountForTest(0));
  AssertFalse('a header owns no membership',
    FForm.ProblemsHasFixForTest(0, 'add uses'));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps zero fixes at its new row', 0,
    FForm.ProblemsFixCountForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its fixes', 2,
    FForm.ProblemsFixCountForTest(1));
  AssertTrue('the second fix survives the toggle',
    FForm.ProblemsHasFixForTest(1, 'qualify name'));
  AssertEquals('the third entry keeps its fix', 1,
    FForm.ProblemsFixCountForTest(2));
  AssertTrue('the third fix survives the toggle',
    FForm.ProblemsHasFixForTest(2, 'qualify name'));
end;

procedure TMainFormStartCenterTests.FixesSurvivesFilterChangeAtNewRow;
var
  AllCount: Integer;
begin
  FForm.StageOutputLineWithFixesForTest(
    'probalpha.pas(2,1) Error: First failure', ['add uses', 'qualify name']);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineForTest('probalpha.pas(7,1) Warning: Third warning');
  AllCount := FForm.ProblemsFixCountForTest(1);
  AssertEquals('the staged alpha error owns two fixes', 2, AllCount);
  AssertTrue('the staged entry owns add uses',
    FForm.ProblemsHasFixForTest(1, 'add uses'));
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its fixes at its filtered row',
    AllCount, FForm.ProblemsFixCountForTest(1));
  AssertTrue('the qualify name fix keeps membership at its filtered row',
    FForm.ProblemsHasFixForTest(1, 'qualify name'));
  AssertEquals('the header owns no fixes while filtered', 0,
    FForm.ProblemsFixCountForTest(0));
end;

procedure TMainFormStartCenterTests.FixesComposesWithProjectScope;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineWithFixesForTest(
    InProject + '(2,1) Error: First failure', ['add uses']);
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithFixesForTest(
    InProject + '(7,1) Warning: Third warning', ['qualify name']);
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  AssertEquals('the first in-project entry owns one fix', 1,
    FForm.ProblemsFixCountForTest(1));
  AssertEquals('the second in-project entry owns one fix', 1,
    FForm.ProblemsFixCountForTest(2));
  AssertTrue('the first fix survives the scope',
    FForm.ProblemsHasFixForTest(1, 'add uses'));
  AssertTrue('the third fix survives the scope',
    FForm.ProblemsHasFixForTest(2, 'qualify name'));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertTrue('toggling back keeps the third fix at its row',
    FForm.ProblemsHasFixForTest(2, 'qualify name'));
  AssertEquals('the outsider row stays out of the scoped map', 0,
    FForm.ProblemsFixCountForTest(4));
end;

procedure TMainFormStartCenterTests.LiveSessionSurvivesCollapseAndToggleBack;
var
  FirstSession: string;
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithLiveSessionForTest(
    'probalpha.pas(2,1) Error: First failure', 'live-doc-7');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithLiveSessionForTest(
    'probalpha.pas(7,1) Warning: Third warning', 'live-batch-3');
  FirstSession := FForm.ProblemsLiveSessionForTest(1);
  AssertEquals('the first alpha entry owns its live session', 'live-doc-7',
    FirstSession);
  AssertEquals('a header owns no live session', '',
    FForm.ProblemsLiveSessionForTest(0));
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('the beta entry keeps its empty session at its new row', '',
    FForm.ProblemsLiveSessionForTest(2));
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back restores five lines', 5, Memo.Lines.Count);
  AssertEquals('the first alpha entry keeps its live session', FirstSession,
    FForm.ProblemsLiveSessionForTest(1));
end;

procedure TMainFormStartCenterTests.LiveSessionSurvivesFilterChangeAtNewRow;
var
  AllSession: string;
begin
  FForm.StageOutputLineWithLiveSessionForTest(
    'probalpha.pas(2,1) Error: First failure', 'live-doc-7');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithLiveSessionForTest(
    'probalpha.pas(7,1) Warning: Third warning', 'live-batch-3');
  AllSession := FForm.ProblemsLiveSessionForTest(1);
  AssertEquals('the staged alpha error owns its live session', 'live-doc-7',
    AllSession);
  FForm.SelectProblemsFilterForTest(1);
  AssertEquals('the alpha error keeps its session at its filtered row',
    AllSession, FForm.ProblemsLiveSessionForTest(1));
  AssertEquals('the header owns no live session while filtered', '',
    FForm.ProblemsLiveSessionForTest(0));
end;

procedure TMainFormStartCenterTests.LiveSessionComposesWithProjectScope;
var
  FirstSession: string;
  InProject: string;
  Memo: TProblemsRows;
  ThirdSession: string;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineWithLiveSessionForTest(
    InProject + '(2,1) Error: First failure', 'live-doc-7');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithLiveSessionForTest(
    InProject + '(7,1) Warning: Third warning', 'live-batch-3');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  FirstSession := FForm.ProblemsLiveSessionForTest(1);
  ThirdSession := FForm.ProblemsLiveSessionForTest(2);
  AssertEquals('the first in-project entry owns its live session', 'live-doc-7',
    FirstSession);
  AssertEquals('the second in-project entry owns its live session', 'live-batch-3',
    ThirdSession);
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing leaves only the scoped header', 1,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the third session at its row',
    ThirdSession, FForm.ProblemsLiveSessionForTest(2));
  AssertEquals('the outsider row stays out of the scoped map', '',
    FForm.ProblemsLiveSessionForTest(4));
end;

function QuickFixWindowPath(const ARoot, AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(ARoot) + AName;
end;

function QuickFixWindowEdit(const APath: string; ABaseVersion: QWord;
  AOffset, ALength: Integer; const AExpected,
  AReplacement: UnicodeString): TTyWorkspaceEdit;
begin
  Result := Default(TTyWorkspaceEdit);
  SetLength(Result.Files, 1);
  Result.Files[0].Path := APath;
  Result.Files[0].BaseVersion := ABaseVersion;
  SetLength(Result.Files[0].Spans, 1);
  Result.Files[0].Spans[0].Offset := AOffset;
  Result.Files[0].Spans[0].Length := ALength;
  Result.Files[0].Spans[0].ExpectedText := AExpected;
  Result.Files[0].Spans[0].Replacement := AReplacement;
end;

procedure TMainFormStartCenterTests.QuickFixPreviewLeavesDocumentUnchanged;
var
  BeforeText: UnicodeString;
  Preview: TTyWorkspaceEdit;
  SourcePath: string;
begin
  SourcePath := WriteSource('quickalpha.pas', 'const X = 1;');
  AssertTrue('the fix source opens', FForm.OpenDocument(SourcePath));
  FForm.StageOutputLineWithFixesForTest(
    SourcePath + '(1,7) Error: Missing identifier', ['rename-x']);
  FForm.BindProblemsFixEditForTest(1, 'rename-x',
    QuickFixWindowEdit(SourcePath,
      FForm.Controller.Documents[FForm.Controller.Documents.Count - 1].Version,
      7, 1, 'X', 'Why'));
  BeforeText := FForm.Controller.Documents[
    FForm.Controller.Documents.Count - 1].Text;
  AssertTrue('preview finds the bound fix',
    FForm.TryPreviewProblemsFixForTest(1, 'rename-x', Preview));
  AssertEquals(1, Length(Preview.Files));
  AssertEquals('Why', Preview.Files[0].Spans[0].Replacement);
  AssertEquals('preview leaves the document unchanged', BeforeText,
    FForm.Controller.Documents[FForm.Controller.Documents.Count - 1].Text);
  AssertEquals('preview leaves the file unchanged', 'const X = 1;',
    ReadTestFile(SourcePath));
end;

procedure TMainFormStartCenterTests.QuickFixApplyChangesDocumentOnce;
var
  Reason: string;
  SourcePath: string;
begin
  SourcePath := WriteSource('quickbeta.pas', 'const X = 1;');
  AssertTrue('the fix source opens', FForm.OpenDocument(SourcePath));
  FForm.StageOutputLineWithFixesForTest(
    SourcePath + '(1,7) Error: Missing identifier', ['rename-x']);
  FForm.BindProblemsFixEditForTest(1, 'rename-x',
    QuickFixWindowEdit(SourcePath,
      FForm.Controller.Documents[FForm.Controller.Documents.Count - 1].Version,
      7, 1, 'X', 'Why'));
  AssertTrue('apply commits the bound fix',
    FForm.ApplyProblemsFixForTest(1, 'rename-x', Reason));
  AssertEquals('apply reports no reason', '', Reason);
  AssertEquals('const Why = 1;', FForm.Controller.Documents[
    FForm.Controller.Documents.Count - 1].Text);
end;

procedure TMainFormStartCenterTests.QuickFixUnknownFixAndHeaderRowsRefuse;
var
  Preview: TTyWorkspaceEdit;
  Reason: string;
  SourcePath: string;
begin
  SourcePath := WriteSource('quickgamma.pas', 'const X = 1;');
  AssertTrue('the fix source opens', FForm.OpenDocument(SourcePath));
  FForm.StageOutputLineWithFixesForTest(
    SourcePath + '(1,7) Error: Missing identifier', ['rename-x']);
  FForm.BindProblemsFixEditForTest(1, 'rename-x',
    QuickFixWindowEdit(SourcePath,
      FForm.Controller.Documents[FForm.Controller.Documents.Count - 1].Version,
      7, 1, 'X', 'Why'));
  AssertFalse('preview misses an unknown fix',
    FForm.TryPreviewProblemsFixForTest(1, 'unknown-fix', Preview));
  AssertFalse('apply refuses an unknown fix',
    FForm.ApplyProblemsFixForTest(1, 'unknown-fix', Reason));
  AssertTrue('the refusal names the fix', Reason <> '');
  AssertFalse('preview misses a header row',
    FForm.TryPreviewProblemsFixForTest(0, 'rename-x', Preview));
  AssertFalse('apply refuses a header row',
    FForm.ApplyProblemsFixForTest(0, 'rename-x', Reason));
  AssertTrue('the header refusal names the row', Reason <> '');
  AssertEquals('const X = 1;', FForm.Controller.Documents[
    FForm.Controller.Documents.Count - 1].Text);
  AssertEquals('const X = 1;', ReadTestFile(SourcePath));
end;

procedure TMainFormStartCenterTests.QuickFixStaleBoundEditRefusesAfterAdvance;
var
  Reason: string;
  SourcePath: string;
begin
  SourcePath := WriteSource('quickdelta.pas', 'const X = 1;');
  AssertTrue('the fix source opens', FForm.OpenDocument(SourcePath));
  FForm.StageOutputLineWithFixesForTest(
    SourcePath + '(1,7) Error: Missing identifier', ['rename-x']);
  FForm.BindProblemsFixEditForTest(1, 'rename-x',
    QuickFixWindowEdit(SourcePath,
      FForm.Controller.Documents[FForm.Controller.Documents.Count - 1].Version,
      7, 1, 'X', 'Why'));
  FForm.Controller.Documents[FForm.Controller.Documents.Count - 1].ReplaceText(
    'const X = 2;');
  AssertFalse('apply refuses a stale bound edit',
    FForm.ApplyProblemsFixForTest(1, 'rename-x', Reason));
  AssertTrue('the refusal names the stale file', Reason <> '');
  AssertEquals('const X = 2;', FForm.Controller.Documents[
    FForm.Controller.Documents.Count - 1].Text);
end;

procedure TMainFormStartCenterTests.QuickFixPreviewComposesWithProjectScope;
var
  InProject: string;
  Preview: TTyWorkspaceEdit;
  Reason: string;
  ScopedPath: string;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  ScopedPath := WriteSource('quickscoped.pas', 'const X = 1;');
  FForm.StageOutputLineWithFixesForTest(
    InProject + '(1,7) Error: Missing identifier', ['rename-x']);
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.BindProblemsFixEditForTest(1, 'rename-x',
    QuickFixWindowEdit(ScopedPath,
      0, 7, 1, 'X', 'Why'));
  AssertTrue('preview survives the project scope',
    FForm.TryPreviewProblemsFixForTest(1, 'rename-x', Preview));
  AssertEquals('Why', Preview.Files[0].Spans[0].Replacement);
  AssertTrue('apply commits a closed file under the project scope',
    FForm.ApplyProblemsFixForTest(1, 'rename-x', Reason));
  AssertEquals('apply reports no reason', '', Reason);
  AssertEquals('const Why = 1;', ReadTestFile(ScopedPath));
end;

procedure TMainFormStartCenterTests.RetirementKeepsOtherOperationPlusLegacyRow;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    'probgamma.pas(7,1) Warning: Third warning', 'op-42');
  AssertEquals('retiring op-41 removes one row', 1,
    FForm.RetireProblemsOperationForTest('op-41'));
  Memo := ProblemsRows;
  AssertEquals('two survivors keep one header plus one row each', 4,
    Memo.Lines.Count);
  AssertEquals('the legacy beta row survives first', '',
    FForm.ProblemsOperationForTest(1));
  AssertEquals('the op-42 gamma row survives second', 'op-42',
    FForm.ProblemsOperationForTest(3));
end;

procedure TMainFormStartCenterTests.RetirementEmptyAndUnknownChangeNothing;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  AssertEquals('retiring empty removes nothing', 0,
    FForm.RetireProblemsOperationForTest(''));
  AssertEquals('retiring unknown removes nothing', 0,
    FForm.RetireProblemsOperationForTest('unknown-9'));
  Memo := ProblemsRows;
  AssertEquals('both groups stay whole', 4, Memo.Lines.Count);
  AssertEquals('op-41 stays staged', 'op-41',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.RetirementComposesWithCollapseAndToggleBack;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(7,1) Warning: Third warning', 'op-42');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('retiring op-42 removes one row', 1,
    FForm.RetireProblemsOperationForTest('op-42'));
  AssertEquals('the collapsed alpha header plus beta group stay', 3,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the survivors', 4, Memo.Lines.Count);
  AssertEquals('op-41 stays staged', 'op-41',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.RetirementComposesWithProjectScope;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineWithOperationForTest(
    InProject + '(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    InProject + '(7,1) Warning: Third warning', 'op-42');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  AssertEquals('retiring op-41 removes one staged row', 1,
    FForm.RetireProblemsOperationForTest('op-41'));
  Memo := ProblemsRows;
  AssertEquals('the scoped list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertEquals('the op-42 row survives the scope', 'op-42',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.OwnerGenerationRetirementKeepsOtherGenerationPlusOtherOwnerPlusLegacyPlusLive;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(5,1) Warning: Third warning', 'op-42');
  FForm.StageOutputLineWithOperationForTest(
    'probdelta.pas(2,2) Error: Fifth failure', 'other-41');
  FForm.StageOutputLineForTest('probbeta.pas(8,4) Warning: Second warning');
  FForm.StageOutputLineWithLiveSessionForTest(
    'probgamma.pas(1,1) Error: Fourth failure', 'live-doc-7');
  AssertEquals('retiring op generation 41 removes one row', 1,
    FForm.RetireProblemsOwnerGenerationForTest('op', 41));
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('four survivors keep one header plus one row each', 8,
    Memo.Lines.Count);
  AssertEquals('the op-42 alpha row survives first', 'op-42',
    FForm.ProblemsOperationForTest(1));
  AssertEquals('the other-41 delta row survives second', 'other-41',
    FForm.ProblemsOperationForTest(3));
  AssertEquals('the legacy beta row survives third', '',
    FForm.ProblemsOperationForTest(5));
  AssertEquals('the live gamma row survives fourth', 'live-doc-7',
    FForm.ProblemsLiveSessionForTest(7));
end;

procedure TMainFormStartCenterTests.OwnerGenerationRetirementEmptyAndUnknownChangeNothing;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  AssertEquals('retiring empty root removes nothing', 0,
    FForm.RetireProblemsOwnerGenerationForTest('', 41));
  AssertEquals('retiring unknown pair removes nothing', 0,
    FForm.RetireProblemsOwnerGenerationForTest('unknown', 9));
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('both groups stay whole', 4, Memo.Lines.Count);
  AssertEquals('op-41 stays staged', 'op-41',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.OwnerGenerationRetirementComposesWithCollapseAndToggleBack;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(7,1) Warning: Third warning', 'op-42');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('retiring op generation 42 removes one row', 1,
    FForm.RetireProblemsOwnerGenerationForTest('op', 42));
  FForm.Poll;
  AssertEquals('the collapsed alpha header plus beta group stay', 3,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the survivors', 4, Memo.Lines.Count);
  AssertEquals('op-41 stays staged', 'op-41',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.OwnerGenerationRetirementComposesWithProjectScope;
var
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineWithOperationForTest(
    InProject + '(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    InProject + '(7,1) Warning: Third warning', 'op-42');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  AssertEquals('retiring op generation 41 removes one staged row', 1,
    FForm.RetireProblemsOwnerGenerationForTest('op', 41));
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the scoped list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertEquals('the op-42 row survives the scope', 'op-42',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.TargetMappingStagesUnderLocalAndNavigatesWhileUnmappedKeepsTarget;
var
  DummyPath: string;
  LocalPath: string;
  LocalPrefix: string;
  Memo: TProblemsRows;
begin
  DummyPath := WriteSource('mapdummy.pas',
    'unit mapdummy;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  LocalPath := WriteSource('maplocal.pas',
    'unit maplocal;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the dummy opens', FForm.OpenDocument(DummyPath));
  LocalPrefix := IncludeTrailingPathDelimiter(FRoot);
  FForm.SetProblemsTargetMappingForTest('/target/build/', LocalPrefix);
  FForm.StageOutputLineForTest(
    '/target/build/maplocal.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('/other/outside.pas(5,3) Warning: Second warning');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('mapped plus unmapped keep two groups', 4, Memo.Lines.Count);
  AssertTrue('the mapped row groups under the local name',
    Pos(LocalPath, Memo.Lines.Text) > 0);
  AssertFalse('the target text leaves the mapped group',
    Pos('/target/build/maplocal.pas', Memo.Lines.Text) > 0);
  AssertTrue('the unmapped row keeps its target name',
    Pos('/other/outside.pas', Memo.Lines.Text) > 0);
  FForm.ActivateProblemsRowForTest(1);
  AssertEquals('activating the mapped row opens the local file',
    ExpandFileName(LocalPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.TargetMappingEmptyStagesEverythingUnchanged;
var
  Memo: TProblemsRows;
begin
  FForm.SetProblemsTargetMappingForTest('', 'D:/local/build/');
  FForm.StageOutputLineForTest(
    '/target/build/alpha.pas(2,1) Error: First failure');
  FForm.SetProblemsTargetMappingForTest('/target/build/', '');
  FForm.StageOutputLineForTest(
    '/target/build/beta.pas(5,3) Warning: Second warning');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('empty mappings keep two groups', 4, Memo.Lines.Count);
  AssertTrue('the first row keeps its target name',
    Pos('/target/build/alpha.pas', Memo.Lines.Text) > 0);
  AssertTrue('the second row keeps its target name',
    Pos('/target/build/beta.pas', Memo.Lines.Text) > 0);
  AssertFalse('no local name appears without a full pair',
    Pos('D:/local/build/', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.TargetMappingClearRestoresIdentityWithoutRewritingHistory;
var
  Memo: TProblemsRows;
begin
  FForm.SetProblemsTargetMappingForTest('/target/build/', 'D:/local/build/');
  FForm.StageOutputLineForTest(
    '/target/build/alpha.pas(2,1) Error: First failure');
  FForm.ClearProblemsTargetMappingForTest;
  FForm.StageOutputLineForTest(
    '/target/build/delta.pas(5,1) Warning: Fourth warning');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('mapped plus later target keep two groups', 4,
    Memo.Lines.Count);
  AssertTrue('the first row stays local after clear',
    Pos('D:/local/build/alpha.pas', Memo.Lines.Text) > 0);
  AssertTrue('the later row stages under its target path',
    Pos('/target/build/delta.pas', Memo.Lines.Text) > 0);
  AssertEquals('the mapped batch stays first', 1,
    FForm.ProblemsBatchIdentityForTest(1));
  AssertEquals('the later batch stays second', 2,
    FForm.ProblemsBatchIdentityForTest(3));
end;

procedure TMainFormStartCenterTests.TargetMappingComposesWithProjectScope;
var
  InProject: string;
  LocalDir: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  LocalDir := IncludeTrailingPathDelimiter(ExtractFileDir(InProject));
  FForm.SetProblemsTargetMappingForTest('/remote/',
    LocalDir);
  FForm.StageOutputLineForTest('/remote/' + ExtractFileName(InProject) +
    '(2,1) Error: First failure');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the scoped list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertTrue('the mapped in-project row survives the scope',
    Pos('First failure', Memo.Lines.Text) > 0);
  AssertFalse('the out-of-project row leaves the list',
    Pos('outsider.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.ColonMixedStagesGroupAndNavigate;
var
  DummyPath: string;
  MainPath: string;
  MakePath: string;
  Memo: TProblemsRows;
begin
  DummyPath := WriteSource('colondummy.pas',
    'unit colondummy;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  MainPath := WriteSource('colonmain.c', 'int colonmain;');
  MakePath := WriteSource('colonmake', 'all:');
  AssertTrue('the dummy opens', FForm.OpenDocument(DummyPath));
  FForm.StageOutputLineForTest(MainPath + ':2:1: error: unknown identifier');
  FForm.StageOutputLineForTest(MakePath + ':3: recipe failed');
  FForm.StageOutputLineForTest('colonfpc.pas(5,3) Error: FPC failure');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('mixed colon plus FPC keep three groups', 6, Memo.Lines.Count);
  AssertTrue('the GCC row groups under its file',
    Pos('colonmain.c', Memo.Lines.Text) > 0);
  AssertTrue('the Make row groups under its file',
    Pos('colonmake', Memo.Lines.Text) > 0);
  FForm.ActivateProblemsRowForTest(1);
  AssertEquals('activating the GCC row opens its file',
    ExpandFileName(MainPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.ColonSeveritiesFilterToErrors;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('filtera.c:1:1: warning: shadowing');
  FForm.StageOutputLineForTest('filterb.c:2:2: error: bad token');
  FForm.StageOutputLineForTest('filtermake:3: recipe failed');
  FForm.SelectProblemsFilterForTest(1);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the errors filter keeps two groups', 4, Memo.Lines.Count);
  AssertFalse('the warning row leaves the list',
    Pos('filtera.c', Memo.Lines.Text) > 0);
  AssertTrue('the GCC error survives the filter',
    Pos('filterb.c', Memo.Lines.Text) > 0);
  AssertTrue('the Make error survives the filter',
    Pos('filtermake', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.ColonTargetMappingMapsGccRow;
var
  Memo: TProblemsRows;
begin
  FForm.SetProblemsTargetMappingForTest('/target/build/', 'D:/local/build/');
  FForm.StageOutputLineForTest(
    '/target/build/colonmapped.c:4:2: error: mapped failure');
  FForm.StageOutputLineForTest(
    'util.c:1:2: bogus: unknown severity');
  FForm.StageOutputLineForTest('Free Pascal Compiler version 3.2.2');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('one mapped GCC group stages', 2, Memo.Lines.Count);
  AssertTrue('the mapped GCC row groups local',
    Pos('D:/local/build/colonmapped.c', Memo.Lines.Text) > 0);
  AssertFalse('the target text leaves the mapped group',
    Pos('/target/build/colonmapped.c', Memo.Lines.Text) > 0);
  AssertFalse('the unknown severity stages nothing',
    Pos('bogus', Memo.Lines.Text) > 0);
  FForm.ClearProblemsTargetMappingForTest;
end;

procedure TMainFormStartCenterTests.GenericMixedStagesGroupAndNavigate;
var
  DummyPath: string;
  GenericPath: string;
  Memo: TProblemsRows;
begin
  DummyPath := WriteSource('genericdummy.pas',
    'unit genericdummy;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  GenericPath := WriteSource('generictool.pas',
    'unit generictool;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the dummy opens', FForm.OpenDocument(DummyPath));
  FForm.StageOutputLineForTest('genfpc.pas(5,3) Error: FPC failure');
  FForm.StageGenericLineForTest('(.+):(\d+):(\d+):\s+(.*)',
    GenericPath + ':2:1: custom failure');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('mixed FPC plus generic keep two groups', 4,
    Memo.Lines.Count);
  AssertTrue('the generic row groups under its file',
    Pos(GenericPath, Memo.Lines.Text) > 0);
  FForm.ActivateProblemsRowForTest(3);
  AssertEquals('activating the generic row opens its file',
    ExpandFileName(GenericPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.GenericInvalidPatternStagesNothingWhileFpcSurvives;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('survivorfpc.pas(2,1) Error: FPC failure');
  FForm.StageGenericLineForTest('([{)', 'tool.pas:9:2: custom failure');
  FForm.StageGenericLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    'nothing matches here');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('only the FPC group stages', 2, Memo.Lines.Count);
  AssertTrue('the FPC row survives the bad patterns',
    Pos('survivorfpc.pas', Memo.Lines.Text) > 0);
  AssertFalse('the invalid pattern stages nothing',
    Pos('tool.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.GenericTargetMappingMapsGenericRow;
var
  Memo: TProblemsRows;
begin
  FForm.SetProblemsTargetMappingForTest('/target/build/', 'D:/local/build/');
  FForm.StageGenericLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    '/target/build/genmapped.pas:4:2: mapped failure');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('one mapped generic group stages', 2, Memo.Lines.Count);
  AssertTrue('the mapped generic row groups local',
    Pos('D:/local/build/genmapped.pas (1)', Memo.Lines.Text) > 0);
  FForm.ClearProblemsTargetMappingForTest;
end;

procedure TMainFormStartCenterTests.MultilineMixedStagesGroupAndNavigate;
var
  DummyPath: string;
  MultiPath: string;
  Memo: TProblemsRows;
begin
  DummyPath := WriteSource('multidummy.pas',
    'unit multidummy;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  MultiPath := WriteSource('multitool.pas',
    'unit multitool;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the dummy opens', FForm.OpenDocument(DummyPath));
  FForm.StageOutputLineForTest('multifpc.pas(5,3) Error: FPC failure');
  FForm.StageMultilineLineForTest('(.+):(\d+):(\d+):\s+(.*)',
    MultiPath + ':2:1: build failed', 8);
  FForm.StageMultilineLineForTest('(.+):(\d+):(\d+):\s+(.*)',
    'first cause', 8);
  FForm.StageMultilineLineForTest('(.+):(\d+):(\d+):\s+(.*)',
    'second cause', 8);
  FForm.StageMultilineLineForTest('(.+):(\d+):(\d+):\s+(.*)', '', 8);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('mixed FPC plus multiline keep two groups', 4,
    Memo.Lines.Count);
  AssertTrue('the multiline row groups under its file',
    Pos(MultiPath, Memo.Lines.Text) > 0);
  AssertTrue('the joined message reaches the row',
    Pos('build failed first cause second cause', Memo.Lines.Text) > 0);
  FForm.ActivateProblemsRowForTest(3);
  AssertEquals('activating the multiline row opens its file',
    ExpandFileName(MultiPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.MultilineBoundPlusFlushComposeTwoRows;
var
  Memo: TProblemsRows;
begin
  FForm.StageMultilineLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    'boundone.pas:9:2: first failure', 2);
  FForm.StageMultilineLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    'one', 2);
  FForm.StageMultilineLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    'boundtwo.pas:3:1: second failure', 8);
  FForm.StageMultilineLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    'detail', 8);
  AssertTrue('the explicit flush completes the second row',
    FForm.FlushMultilineForTest);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('bound plus flushed rows keep two groups', 4,
    Memo.Lines.Count);
  AssertTrue('the bound row joins its continuation',
    Pos('first failure one', Memo.Lines.Text) > 0);
  AssertTrue('the flushed row joins its detail',
    Pos('second failure detail', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.MultilineInvalidPatternStagesNothingWhileFpcSurvives;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('survivorfpc.pas(2,1) Error: FPC failure');
  FForm.StageMultilineLineForTest('([{)',
    'tool.pas:9:2: build failed', 8);
  FForm.StageMultilineLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    'tool.pas:9:2: build failed', 0);
  FForm.StageMultilineLineForTest('([^:]+):(\d+):(\d+):\s+(.*)',
    'nothing matches here', 8);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('only the FPC group stages', 2, Memo.Lines.Count);
  AssertTrue('the FPC row survives the bad patterns',
    Pos('survivorfpc.pas', Memo.Lines.Text) > 0);
  AssertFalse('the invalid pattern stages nothing',
    Pos('tool.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.HeapTrcMixedStagesGroupAndNavigate;
var
  DummyPath: string;
  LeakPath: string;
  Memo: TProblemsRows;
begin
  DummyPath := WriteSource('heapdummy.pas',
    'unit heapdummy;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  LeakPath := WriteSource('heapleak.pas',
    'unit heapleak;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the dummy opens', FForm.OpenDocument(DummyPath));
  FForm.StageOutputLineForTest('heapfpc.pas(5,3) Error: FPC failure');
  FForm.StageOutputLineForTest(
    '  $00401A2E  main,  line 2 of ' + LeakPath);
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('mixed FPC plus frame keep two groups', 4, Memo.Lines.Count);
  AssertTrue('the frame row groups under its file',
    Pos(LeakPath, Memo.Lines.Text) > 0);
  FForm.ActivateProblemsRowForTest(3);
  AssertEquals('activating the frame row opens its file',
    ExpandFileName(LeakPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.HeapTrcWarningsFilterKeepsWhileErrorsDrops;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('filterfpc.pas(2,1) Error: FPC failure');
  FForm.StageOutputLineForTest(
    '  $00401A2E  main,  line 9 of filterleak.pas');
  FForm.SelectProblemsFilterForTest(1);
  Memo := ProblemsRows;
  AssertEquals('the errors filter keeps one group', 2, Memo.Lines.Count);
  AssertFalse('the frame leaves the errors list',
    Pos('filterleak.pas', Memo.Lines.Text) > 0);
  FForm.SelectProblemsFilterForTest(2);
  Memo := ProblemsRows;
  AssertEquals('the warnings filter keeps one group', 2, Memo.Lines.Count);
  AssertTrue('the frame survives the warnings filter',
    Pos('filterleak.pas', Memo.Lines.Text) > 0);
  AssertFalse('the error leaves the warnings list',
    Pos('filterfpc.pas', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.HeapTrcRejectsStageNothingAndMappingComposes;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineForTest('  $0040163B');
  FForm.StageOutputLineForTest('Call trace for block $0040A080 size 12');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('address-only plus header stage nothing', 0,
    Memo.Lines.Count);
  FForm.SetProblemsTargetMappingForTest('/target/build/', 'D:/local/build/');
  FForm.StageOutputLineForTest(
    '  $00401A2E  main,  line 4 of /target/build/heapmapped.pas');
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('one mapped frame group stages', 2, Memo.Lines.Count);
  AssertTrue('the mapped frame groups local',
    Pos('D:/local/build/heapmapped.pas (1)', Memo.Lines.Text) > 0);
  FForm.ClearProblemsTargetMappingForTest;
end;

procedure TMainFormStartCenterTests.RestageRebuildReplacesOnlyNamedBatchKeepingOthers;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    'probgamma.pas(7,1) Warning: Third warning', 'op-42');
  AssertEquals('restaging op-41 retires one row', 1,
    FForm.RestageProblemsOperationForTest('op-41',
    ['probdelta.pas(1,1) Error: Fourth failure']));
  Memo := ProblemsRows;
  AssertEquals('two survivors plus one fresh row keep three groups', 6,
    Memo.Lines.Count);
  AssertEquals('the legacy beta row survives first', '',
    FForm.ProblemsOperationForTest(1));
  AssertEquals('the op-42 gamma row survives second', 'op-42',
    FForm.ProblemsOperationForTest(3));
  AssertEquals('the fresh op-41 delta row stages last', 'op-41',
    FForm.ProblemsOperationForTest(5));
end;

procedure TMainFormStartCenterTests.RestageEmptyChangesNothing;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  AssertEquals('restaging empty changes nothing', 0,
    FForm.RestageProblemsOperationForTest('',
    ['probdelta.pas(1,1) Error: Fourth failure']));
  Memo := ProblemsRows;
  AssertEquals('both groups stay whole', 4, Memo.Lines.Count);
  AssertEquals('op-41 stays staged', 'op-41',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.RestageUnknownStagesFreshWhileRetiringNothing;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  AssertEquals('restaging unknown retires nothing', 0,
    FForm.RestageProblemsOperationForTest('unknown-9',
    ['probdelta.pas(1,1) Error: Fourth failure']));
  Memo := ProblemsRows;
  AssertEquals('the fresh row stages beside both groups', 6,
    Memo.Lines.Count);
  AssertEquals('op-41 stays staged', 'op-41',
    FForm.ProblemsOperationForTest(1));
  AssertEquals('the fresh unknown row stages last', 'unknown-9',
    FForm.ProblemsOperationForTest(5));
end;

procedure TMainFormStartCenterTests.RestageComposesWithCollapseAndToggleBack;
var
  Memo: TProblemsRows;
begin
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineWithOperationForTest(
    'probalpha.pas(7,1) Warning: Third warning', 'op-42');
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.ActivateProblemsRowForTest(0);
  Memo := ProblemsRows;
  AssertEquals('collapsing hides the alpha entries', 3, Memo.Lines.Count);
  AssertEquals('restaging op-42 retires one row', 1,
    FForm.RestageProblemsOperationForTest('op-42',
    ['probdelta.pas(1,1) Error: Fourth failure']));
  AssertEquals('the collapsed alpha header plus beta plus delta stay', 5,
    Memo.Lines.Count);
  FForm.ActivateProblemsRowForTest(0);
  AssertEquals('toggling back keeps the survivors plus the fresh row', 6,
    Memo.Lines.Count);
  AssertEquals('op-41 stays staged', 'op-41',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.RestageComposesWithProjectScope;
var
  FreshLine: string;
  InProject: string;
  Memo: TProblemsRows;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  InProject := FForm.Controller.Project.Units[0].Path;
  FForm.StageOutputLineWithOperationForTest(
    InProject + '(2,1) Error: First failure', 'op-41');
  FForm.StageOutputLineForTest('outsider.pas(5,3) Warning: Second warning');
  FForm.SelectProblemsScopeForTest(1);
  FForm.Poll;
  FreshLine := InProject + '(9,1) Error: Fourth failure';
  AssertEquals('restaging op-41 retires one staged row', 1,
    FForm.RestageProblemsOperationForTest('op-41', [FreshLine]));
  FForm.Poll;
  Memo := ProblemsRows;
  AssertEquals('the scoped list keeps one header plus one row', 2,
    Memo.Lines.Count);
  AssertEquals('the fresh op-41 row survives the scope', 'op-41',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.BuildOperationBindsProductionRowsToItsOperation;
var
  BoundOperation: string;
begin
  BoundOperation := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  AssertEquals('the production row owns the open build operation',
    BoundOperation, FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.RunOperationKeepsProductionRowsEmpty;
begin
  FForm.StageRunOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  AssertEquals('a run row never claims a build batch', '',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.IdleProductionRowsKeepEmptyOperation;
begin
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  AssertEquals('an idle row keeps the legacy empty owner', '',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.RowsAfterOperationCloseKeepEmptyOperation;
var
  BoundOperation: string;
begin
  BoundOperation := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  AssertEquals('the first row keeps the closed build operation',
    BoundOperation, FForm.ProblemsOperationForTest(1));
  AssertEquals('a row after close keeps the legacy empty owner', '',
    FForm.ProblemsOperationForTest(3));
end;

procedure TMainFormStartCenterTests.RetiringBoundOperationKeepsLegacyRows;
var
  BoundOperation: string;
  Memo: TProblemsRows;
begin
  BoundOperation := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  AssertEquals('retiring the bound operation removes one row', 1,
    FForm.RetireProblemsOperationForTest(BoundOperation));
  Memo := ProblemsRows;
  AssertEquals('the legacy row survives the retire', 2, Memo.Lines.Count);
  AssertEquals('the survivor keeps the legacy empty owner', '',
    FForm.ProblemsOperationForTest(1));
end;

procedure TMainFormStartCenterTests.SecondBuildOperationRetiresOnlyFirstBuildBatch;
var
  FirstBuild: string;
  Memo: TProblemsRows;
  SecondBuild: string;
begin
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FirstBuild := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineWithOperationForTest(
    'probgamma.pas(7,1) Warning: Third warning', 'op-42');
  FForm.StageOutputLineWithLiveSessionForTest(
    'probdelta.pas(1,1) Hint: Fourth hint', 'live-doc-7');
  SecondBuild := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probepsilon.pas(9,1) Error: Fifth failure');
  Memo := ProblemsRows;
  AssertEquals('legacy plus other plus live plus fresh keep four groups', 8,
    Memo.Lines.Count);
  AssertEquals('the legacy beta row survives first', '',
    FForm.ProblemsOperationForTest(1));
  AssertEquals('the op-42 gamma row survives second', 'op-42',
    FForm.ProblemsOperationForTest(3));
  AssertEquals('the live delta row survives third', 'live-doc-7',
    FForm.ProblemsLiveSessionForTest(5));
  AssertEquals('the fresh row owns the second build', SecondBuild,
    FForm.ProblemsOperationForTest(7));
  AssertTrue('the retired batch owns a different operation',
    FirstBuild <> SecondBuild);
end;

procedure TMainFormStartCenterTests.RunClearKeepsBuildBatchWithResynchronisedRows;
var
  BoundOperation: string;
  Memo: TProblemsRows;
begin
  BoundOperation := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  FForm.StageRunOperationForTest('demo.lpi');
  FForm.ClearOutputForTest;
  Memo := ProblemsRows;
  AssertEquals('the build batch survives the run clear', 2,
    Memo.Lines.Count);
  AssertEquals('the survivor keeps its build operation', BoundOperation,
    FForm.ProblemsOperationForTest(1));
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  AssertEquals('a run row stages after the resynchronised cursor', 4,
    Memo.Lines.Count);
  AssertEquals('the run row keeps the legacy empty owner', '',
    FForm.ProblemsOperationForTest(3));
end;

procedure TMainFormStartCenterTests.ClearOutputKeepsEveryBatch;
var
  BoundOperation: string;
  Memo: TProblemsRows;
begin
  BoundOperation := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  FForm.StageOutputLineForTest('probbeta.pas(5,3) Warning: Second warning');
  FForm.StageOutputLineWithOperationForTest(
    'probgamma.pas(7,1) Warning: Third warning', 'op-42');
  FForm.StageOutputLineWithLiveSessionForTest(
    'probdelta.pas(1,1) Hint: Fourth hint', 'live-doc-7');
  FForm.ClearOutputForTest;
  Memo := ProblemsRows;
  AssertEquals('every batch survives the clear', 8, Memo.Lines.Count);
  AssertEquals('the build alpha row survives first', BoundOperation,
    FForm.ProblemsOperationForTest(1));
  AssertEquals('the legacy beta row survives second', '',
    FForm.ProblemsOperationForTest(3));
  AssertEquals('the op-42 gamma row survives third', 'op-42',
    FForm.ProblemsOperationForTest(5));
  AssertEquals('the live delta row survives fourth', 'live-doc-7',
    FForm.ProblemsLiveSessionForTest(7));
end;

procedure TMainFormStartCenterTests.SurvivorActivationAfterClearOpensStoredFile;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('probalpha.pas',
    'unit probalpha;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  SecondPath := WriteSource('probbeta.pas',
    'unit probbeta;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  FForm.StageOutputLineForTest('probbeta.pas(3,4) Error: Second failure');
  FForm.ClearOutputForTest;
  FForm.ActivateProblemsRowForTest(1);
  AssertEquals('activating the survivor opens the stored file',
    ExpandFileName(SecondPath), FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.TheDocumentStripShowsOneButtonPerOpenDocument;
var
  DocumentPages: TTyTabSet;
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr',
    'program first;'#13#10'begin'#13#10'end.'#13#10);
  SecondPath := WriteSource('second.lpr',
    'program second;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second opens', FForm.OpenDocument(SecondPath));
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  AssertEquals('the tabs show both documents', 2, DocumentPages.Tabs.Count);
  AssertEquals('the tabs keep open order first', 'first.lpr',
    DocumentPages.Tabs[0]);
  AssertEquals('in the order they were opened', 'second.lpr',
    DocumentPages.Tabs[1]);
  AssertTrue('the tabs stay visible once a document is open',
    DocumentPages.Visible);
end;

procedure TMainFormStartCenterTests.ClickingADocumentButtonActivatesThatDocument;
var
  DocumentPages: TTyTabSet;
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr',
    'program first;'#13#10'begin'#13#10'end.'#13#10);
  SecondPath := WriteSource('second.lpr',
    'program second;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second opens', FForm.OpenDocument(SecondPath));
  AssertEquals('the second is active', ExpandFileName(SecondPath),
    FForm.Controller.Document.Path);
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  DocumentPages.TabIndex := 0;
  FForm.Poll;
  AssertEquals('selecting the first tab activates it', ExpandFileName(FirstPath),
    FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.TheEditorCountStaysOneWithSeveralDocumentsOpen;
var
  I: Integer;
  Path: string;
begin
  for I := 1 to 4 do
  begin
    Path := WriteSource(Format('unit%d.pas', [I]),
      Format('unit unit%d;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10,
        [I]));
    AssertTrue('each document opens', FForm.OpenDocument(Path));
  end;
  AssertEquals('four documents are open', 4,
    FForm.Controller.Documents.Count);
  AssertEquals('only one code view stays visible', 1,
    FForm.VisibleEditorCountForTest);
end;

procedure TMainFormStartCenterTests.ADocumentButtonMarksItsDirtyState;
var
  DocumentPages: TTyTabSet;
  Path: string;
begin
  Path := WriteSource('first.lpr',
    'program first;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the document opens', FForm.OpenDocument(Path));
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  AssertEquals('a clean document has no marker', 'first.lpr',
    DocumentPages.Tabs[0]);
  AssertFalse('and no dot', DocumentPages.TabState(0).Modified);
  FForm.Controller.Document.ReplaceText(
    UnicodeString('program first;'#13#10'begin'#13#10'end.'#13#10#13#10));
  FForm.RefreshDocumentStrip;
  AssertEquals('a modified document keeps its caption', 'first.lpr',
    DocumentPages.Tabs[0]);
  AssertEquals('and is marked by the dot', Ord(tsmModified),
    Ord(DocumentPages.TabSlotMark(0)));
end;


initialization
  RegisterTest(TMainFormStartCenterTests);

end.
