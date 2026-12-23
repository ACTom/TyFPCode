unit test_mainform_tabkinds;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Menus, Clipbrd, fpcunit, testregistry,
  tyControls.TabSet, tyControls.ToolWindows, tyControls.TreeView,
  tyControls.Memo, tyControls.Button, tyControls.ListGroupPanel,
  tyControls.Steps, tyControls.Alert, tyControls.Empty,
  tyControls.GlyphButtons, ATSynEdit,
  tyfpcode.app.controller, tyfpcode.app.editortabs,
  tyfpcode.create.manifest, tyfpcode.core.settings, tyfpcode.mainform,
  tyfpcode.ui.tabbody, tyfpcode.ui.newitemflow, tyfpcode.ui.exportflow,
  tyfpcode.ui.deployflow, tyfpcode.run.deploy, tyfpcode.term.task,
  tyfpcode.ui.sourcecontrolframe,
  tyfpcode.ui.sourcecontrolview, tyfpcode.ui.mergeframe,
  tyfpcode.vcs.snapshot, tyfpcode.vcs.registry,
  test_support, test_mainform_support, test_controller;

type
  TTyControlAccess = class(TControl);

  TMainFormTabKindsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FDialogs: TFakeAppDialogs;
    FRepository: TTyGitRepository;
    FRoot: string;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    FSecondEditorFlips: Integer;
    procedure CountSecondEditorFlip(Sender: TObject);
    procedure PollTwiceKeepingTheSplitHidden(const AKind: string;
      AFrame: TControl);
    function Strip: TTyTabSet;
    function ExplorerFrame: TControl;
    function ExplorerMemo: TControl;
    function MakeUnit(const AName: string): string;
    function CodeEditorShowing: Boolean;
    procedure ChooseViewMenu(const ACaption: string);
    function Changes: TTySourceControlFrame;
    function MergeFrame: TTyMergeFrame;
    function ConflictItem(const AFile: string): TTyTreeNodeItem;
    function ConflictRoot: string;
    procedure StageConflicts(const AFiles: array of string);
    procedure StageCrLfConflict(const AFile: string);
    procedure OpenMergeFromMenu(const AFile: string);
    procedure PressAccept;
    procedure CopyPathOfTab(AIndex: Integer);
    function Git(const AArguments: array of string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ApiExplorerOpensAsATab;
    procedure ApiExplorerReopensTheSameTab;
    procedure TheExplorerLayoutRowOpensTheTab;
    procedure LeavingTheExplorerTabHidesItsBody;
    procedure ClosingTheExplorerTabHidesItsBody;
    procedure HelpAndFpdocHaveNoWindow;
    procedure ALayoutNamingARemovedWindowStillLoads;
    procedure ATextTabWithoutABodyIsRefused;
    procedure AConflictOpensInAMergeTab;
    procedure ADoubleClickOnAConflictOpensTheSameTab;
    procedure AFileWithoutAConflictOffersNoMergeEditor;
    procedure AMergeTabOpensWithTheConflictedText;
    procedure AcceptingTheUntouchedResultIsRefused;
    procedure AcceptingStagesTheResultAndClosesTheTab;
    procedure AcceptingKeepsTheFilesLineEndings;
    procedure AcceptingKeepsACrLfFilesLineEndings;
    procedure ARefusedAcceptKeepsTheTabOpen;
    procedure ClosingAMergeTabEndsItsSession;
    procedure CloseSavedKeepsAnEditedMergeTab;
    procedure ClosingAnEditedMergeTabAsks;
    procedure ClosingAnEditedMergeTabWithSaveStagesIt;
    procedure ClosingAnUneditedMergeTabDoesNotAsk;
    procedure SwitchingMergeTabsKeepsEachResult;
    procedure MergeHasNoPanelWindow;
    procedure ASplitStaysHiddenUnderTextAndFlowTabs;
    procedure CopyPathCopiesOnlyARealFile;
  end;

  TMainFormFlowTabsTests = class(TTestCase)
  private
    FDialogs: TFakeAppDialogs;
    FForm: TMainForm;
    FRoot: string;
    FSavedBrowse: TTyBrowseFolderFunc;
    FSavedDeployBrowse: TTyBrowseFolderFunc;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ExportFrame: TTyExportFlowFrame;
    function NewItemFrame: TTyNewItemFlowFrame;
    function DeployFrame: TTyDeployFlowFrame;
    function OpenDeployProject(AWithBuild: Boolean): string;
    procedure PollDeployDone(AFrame: TTyDeployFlowFrame);
    procedure ToDeployReview(const ADestination: string);
    function TreeText(ATree: TTyTreeView): string;
    function TreeIconOf(ATree: TTyTreeView; const AText: string): string;
    function TargetDir: string;
    function FileCount(const ADir: string): Integer;
    procedure ChooseFromMenu(const ATop, ACaption: string);
    procedure ChooseTemplate(const ADisplayName: string);
    procedure ToPreview(const AProjectName: string);
    procedure OpenExportProject;
    procedure Press(AButton: TTyButton);
    procedure StageDeployHook(const AExitCode: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure NewItemOpensAFlowTab;
    procedure EveryEntryOpensTheSameNewItemTab;
    procedure NextWaitsForATemplate;
    procedure TemplatesListByCategory;
    procedure InputsFollowTheChosenTemplate;
    procedure ANewProjectGetsAFolderOfItsOwn;
    procedure TheFolderDialogFillsTheTargetFolder;
    procedure CreatingWritesTheFilesAndClosesTheTab;
    procedure AConflictingFileDisablesCreate;
    procedure ClosingBeforeCreateWritesNothing;
    procedure ATemplateRowChoosesItsTemplateInTheOpenFlow;
    procedure AParameterNameThatIsNotAnIdentifierGetsItsOwnEdit;
    procedure ParametersDifferingOnlyInCaseGetTheirOwnEdits;
    procedure AnUnavailableTemplateShowsItsReason;
    procedure ExportPreviewsThenWrites;
    procedure ExportWithoutAProjectWritesNothing;
    procedure AFlowTabWithoutABodyIsRefused;
    procedure TemplatesHaveNoPanelWindow;
    procedure DeployCopiesTheStartupBuildToTheFolder;
    procedure DeployWithoutABuildSaysSo;
    procedure DeployWithoutAProjectSaysSo;
    procedure DeployNeedsANameAndADestination;
    procedure DeployToTheBuildFolderIsRefused;
    procedure DeployToARelativeFolderLandsUnderTheProject;
    procedure TheDeployFolderDialogFillsTheDestination;
    procedure EveryEntryOpensTheSameDeployTab;
    procedure ADeployWaitsForItsPreHookOnThePollTick;
    procedure AFailedPreHookIsShownInTheFlow;
    procedure AReopenedFlowResumesAnUnfinishedDeploy;
    procedure DeployHasNoPanelWindow;
  end;

implementation

procedure TMainFormTabKindsTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-tabkinds-'));
  FForm := TQueuedTerminalMainForm.Create(nil);
  FDialogs := TFakeAppDialogs.Create;
  FForm.SetDialogsForTest(FDialogs);
  while FForm.Controller.Documents.Count > 0 do
    FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1);
  FForm.RefreshDocumentStrip;
end;

procedure TMainFormTabKindsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  if Assigned(FForm) then
    FForm.NoteSourceSnapshot(nil);
  FreeAndNil(FForm);
  FreeAndNil(FRepository);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  Removed := RemoveTestTree(ExcludeTrailingPathDelimiter(FRoot),
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the test tree is removed: ' + FailedPath, Removed);
end;

function TMainFormTabKindsTests.Strip: TTyTabSet;
begin
  Result := FindOwnedComponent(FForm, 'DocumentTabs') as TTyTabSet;
  AssertNotNull('the document tab strip exists', Result);
end;

function TMainFormTabKindsTests.ExplorerFrame: TControl;
begin
  Result := FindOwnedComponent(FForm, 'ApiExplorerFrame') as TControl;
  AssertNotNull('the API Explorer frame exists', Result);
end;

function TMainFormTabKindsTests.ExplorerMemo: TControl;
begin
  Result := FindOwnedComponent(FForm, 'ExplorerMemo') as TControl;
  AssertNotNull('the explorer memo exists', Result);
end;

function TMainFormTabKindsTests.MakeUnit(const AName: string): string;
begin
  Result := FRoot + AName;
  WriteTestFile(Result, 'unit ' + ChangeFileExt(AName, '') + ';'#13#10'end.'#13#10);
end;

function TMainFormTabKindsTests.CodeEditorShowing: Boolean;
begin
  Result := (FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit).Visible;
end;

procedure TMainFormTabKindsTests.ChooseViewMenu(const ACaption: string);
var
  Item: TMenuItem;
  Menu: TMainMenu;
begin
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Item := Menu.Items.Find('&View').Find(ACaption);
  AssertNotNull('View has an item called ' + ACaption, Item);
  Item.Click;
  FForm.Poll;
end;

function TMainFormTabKindsTests.Changes: TTySourceControlFrame;
begin
  Result := FindOwnedComponent(FForm, 'SourceControlFrame') as
    TTySourceControlFrame;
  AssertNotNull('the source control frame exists', Result);
end;

function TMainFormTabKindsTests.MergeFrame: TTyMergeFrame;
begin
  Result := FindOwnedComponent(FForm, 'MergeFrame') as TTyMergeFrame;
  AssertNotNull('the merge frame exists', Result);
end;

function TMainFormTabKindsTests.ConflictRoot: string;
begin
  Result := FRoot + 'repo';
end;

function TMainFormTabKindsTests.Git(
  const AArguments: array of string): string;
var
  Output: UTF8String;
begin
  AssertEquals('git succeeds', 0, RunTestGit(ConflictRoot, AArguments,
    Output));
  Result := Trim(string(Output));
end;

function TMainFormTabKindsTests.ConflictItem(
  const AFile: string): TTyTreeNodeItem;
var
  Tree: TTyTreeView;
  Index, Entry: Integer;
begin
  Result := nil;
  Tree := Changes.ChangesTree;
  for Index := 0 to Tree.Items.Count - 1 do
    if (Tree.Items[Index].Parent = nil) and
      (Tree.Items[Index].Text = SourceControlGroupMerge) then
      for Entry := 0 to Tree.Items[Index].Count - 1 do
        if Pos(AFile + '  ', Tree.Items[Index].Items(Entry).Text) = 1 then
          Exit(Tree.Items[Index].Items(Entry));
end;

procedure TMainFormTabKindsTests.StageConflicts(
  const AFiles: array of string);
var
  ErrorText: string;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildTestConflictRepo(ConflictRoot, AFiles, 'one'#10'base'#10'three'#10,
    'one'#10'ours'#10'three'#10, 'one'#10'theirs'#10'three'#10);
  FRepository := TTyGitRepository.Create(ConflictRoot,
    FileSearch(GitDefaultExecutable, GetEnvironmentVariable('PATH')));
  Snapshot := FRepository.Refresh(ErrorText);
  AssertTrue('the conflict snapshot loads: ' + ErrorText,
    Assigned(Snapshot));
  FForm.NoteSourceSnapshot(Snapshot);
  FForm.Poll;
  AssertNotNull('the conflict is listed under Merge Changes',
    ConflictItem(AFiles[0]));
end;

procedure TMainFormTabKindsTests.StageCrLfConflict(const AFile: string);
var
  ErrorText: string;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildTestConflictRepo(ConflictRoot, [AFile],
    'one'#13#10'base'#13#10'three'#13#10, 'one'#13#10'ours'#13#10'three'#13#10,
    'one'#13#10'theirs'#13#10'three'#13#10);
  FRepository := TTyGitRepository.Create(ConflictRoot,
    FileSearch(GitDefaultExecutable, GetEnvironmentVariable('PATH')));
  Snapshot := FRepository.Refresh(ErrorText);
  AssertTrue('the conflict snapshot loads: ' + ErrorText,
    Assigned(Snapshot));
  FForm.NoteSourceSnapshot(Snapshot);
  FForm.Poll;
  AssertNotNull('the conflict is listed under Merge Changes',
    ConflictItem(AFile));
end;

procedure TMainFormTabKindsTests.OpenMergeFromMenu(const AFile: string);
begin
  Changes.ChangesTree.Selected := ConflictItem(AFile).Node;
  Changes.ChangesMenu.OnPopup(Changes.ChangesMenu);
  AssertTrue('a conflict offers the merge editor',
    Changes.OpenMergeItem.Visible);
  Changes.OpenMergeItem.Click;
  FForm.Poll;
end;

procedure TMainFormTabKindsTests.PressAccept;
begin
  TTyControlAccess(MergeFrame.AcceptButton).Click;
end;

procedure TMainFormTabKindsTests.ApiExplorerOpensAsATab;
var
  Active: TTyEditorTab;
begin
  ChooseViewMenu('API Explorer');
  AssertTrue('a tab is active', FForm.EditorTabs.Active >= 0);
  Active := FForm.EditorTabs[FForm.EditorTabs.Active];
  AssertTrue('it is a text tab', Active.Kind = etkText);
  AssertEquals('it is the explorer', 'api-explorer', Active.Id);
  AssertEquals('the strip names it', 'API Explorer',
    Strip.Tabs[Strip.TabIndex]);
  AssertTrue('the explorer memo sits in the editor area',
    LivesInside(ExplorerMemo, FindOwnedComponent(FForm, 'EditorHost')));
  AssertFalse('and not in the bottom bar',
    LivesInside(ExplorerMemo, FindOwnedComponent(FForm, 'BottomBar')));
  AssertTrue('the explorer is showing', ExplorerFrame.Visible);
  AssertFalse('the code editor gives way', CodeEditorShowing);
end;

procedure TMainFormTabKindsTests.ApiExplorerReopensTheSameTab;
var
  Count: Integer;
begin
  ChooseViewMenu('API Explorer');
  FForm.OpenDocument(MakeUnit('a.pas'));
  AssertTrue('the file took over',
    FForm.EditorTabs.Active <> FForm.EditorTabs.IndexOfKind(etkText));
  Count := FForm.EditorTabs.Count;
  ChooseViewMenu('API Explorer');
  AssertEquals('no second explorer tab opens', Count, FForm.EditorTabs.Count);
  AssertTrue('the explorer is active again',
    FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkText);
end;

procedure TMainFormTabKindsTests.TheExplorerLayoutRowOpensTheTab;
begin
  FForm.FilterCommandCenter('explorer');
  FForm.InvokeQuickPickItemForTest('api-explorer');
  FForm.Poll;
  AssertTrue('the layout row opened a text tab',
    FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkText);
  AssertEquals('the panel stayed where it was', 'output',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses', FForm.QuickPickShowing);
end;

procedure TMainFormTabKindsTests.LeavingTheExplorerTabHidesItsBody;
begin
  ChooseViewMenu('API Explorer');
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.Poll;
  AssertFalse('the explorer is hidden under a file', ExplorerFrame.Visible);
  AssertTrue('the code editor is back', CodeEditorShowing);
end;

procedure TMainFormTabKindsTests.ClosingTheExplorerTabHidesItsBody;
begin
  ChooseViewMenu('API Explorer');
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkText));
  AssertEquals('the explorer tab is gone', -1,
    FForm.EditorTabs.IndexOfKind(etkText));
  AssertFalse('its body is hidden', ExplorerFrame.Visible);
end;

procedure TMainFormTabKindsTests.HelpAndFpdocHaveNoWindow;
var
  Name: string;
begin
  for Name in ['HelpWin', 'FpdocWin', 'ExplorerWin', 'HelpMemo',
    'FpdocMemo'] do
    AssertNull(Name + ' is gone', FindOwnedComponent(FForm, Name));
  FForm.FilterCommandCenter('fpdoc');
  AssertEquals('no fpdoc layout row', 0,
    Length(FForm.QuickPickTitlesForTest));
  FForm.FilterCommandCenter('help:');
  AssertEquals('no help layout row', 0,
    Length(FForm.QuickPickTitlesForTest));
end;

procedure TMainFormTabKindsTests.ALayoutNamingARemovedWindowStillLoads;
const
  OldToolLayout = 'TYTOOLLAYOUT/1|left=240,0|leftWins=FilesWin,OutlineWin,' +
    'ProjectWin,SearchWin,SourceControlWin|leftActive=SourceControlWin|' +
    'right=280,0|rightWins=|rightActive=|bottom=200,0|bottomWins=OutputWin,' +
    'ProblemsWin,TerminalWin,TasksWin,TemplateWin,MergeWin,DeployWin,' +
    'HelpWin,ExplorerWin,FpdocWin|bottomActive=HelpWin|end';
var
  Page: string;
  Saved: TTyUserSettings;
  Bar: TTyToolWindowBar;
begin
  FreeAndNil(FForm);
  for Page in ['help', 'fpdoc', 'explorer', 'merge', 'template',
    'deploy'] do
  begin
    Saved := TTyUserSettings.Create(TyFPCodeUserDataDirectory);
    try
      Saved.Load;
      Saved.LayoutBottomPage := Page;
      Saved.ToolWindowLayout := OldToolLayout;
      Saved.Save;
    finally
      Saved.Free;
    end;
    FForm := TQueuedTerminalMainForm.Create(nil);
    try
      AssertEquals(Page + ' falls back to the output panel', 'output',
        FForm.ShelfPageForTest);
      Bar := FindOwnedComponent(FForm, 'BottomBar') as TTyToolWindowBar;
      AssertTrue(Page + ' leaves the output window selected',
        Bar.ActiveWindow = FindOwnedComponent(FForm, 'OutputWin'));
      AssertNull(Page + ' brings no help window back',
        FindOwnedComponent(FForm, 'HelpWin'));
    finally
      FreeAndNil(FForm);
    end;
  end;
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

procedure TMainFormTabKindsTests.ATextTabWithoutABodyIsRefused;
var
  Index: Integer;
  Refused: Boolean;
begin
  Index := FForm.EditorTabs.OpenText('no-such-body', 'Nothing');
  Refused := False;
  try
    FForm.RefreshDocumentStrip;
  except
    on ETyTabBodyError do
      Refused := True;
  end;
  FForm.EditorTabs.Close(Index);
  FForm.RefreshDocumentStrip;
  AssertTrue('an id with no body raises the tab body error', Refused);
end;

procedure TMainFormTabKindsTests.AConflictOpensInAMergeTab;
var
  Active: TTyEditorTab;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  AssertTrue('a tab is active', FForm.EditorTabs.Active >= 0);
  Active := FForm.EditorTabs[FForm.EditorTabs.Active];
  AssertTrue('it is a merge tab', Active.Kind = etkMerge);
  AssertEquals('the strip names it', 'merge.txt (Merge)',
    Strip.Tabs[Strip.TabIndex]);
  AssertEquals('one session is begun', 1,
    FForm.Controller.MergeSessionCount);
  AssertTrue('the merge frame sits in the editor area',
    LivesInside(MergeFrame, FindOwnedComponent(FForm, 'EditorHost')));
  AssertTrue('the merge frame is showing', MergeFrame.Visible);
  AssertFalse('the code editor gives way', CodeEditorShowing);
  AssertEquals('the accept button says so', 'Accept Result',
    MergeFrame.AcceptButton.Caption);
  AssertTrue('the accept button is live', MergeFrame.AcceptButton.Enabled);
  AssertTrue('the view shows the conflicted path',
    Pos('merge.txt', (FindOwnedComponent(FForm, 'MergeMemo') as TTyMemo).
      Lines.Text) > 0);
end;

procedure TMainFormTabKindsTests.ADoubleClickOnAConflictOpensTheSameTab;
var
  Count: Integer;
  Tree: TTyTreeView;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  Count := FForm.EditorTabs.Count;
  FForm.EditorTabs.Active := FForm.EditorTabs.IndexOfKind(etkWelcome);
  Tree := Changes.ChangesTree;
  Tree.OnNodeDblClick(Tree, ConflictItem('merge.txt').Node);
  FForm.Poll;
  AssertEquals('no second tab opens', Count, FForm.EditorTabs.Count);
  AssertEquals('no second session begins', 1,
    FForm.Controller.MergeSessionCount);
  AssertTrue('the merge tab is active again',
    FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkMerge);
  AssertEquals('no document was opened for the conflicted file', 0,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormTabKindsTests.AFileWithoutAConflictOffersNoMergeEditor;
var
  Paths: TTyPathStateArray;
  Snapshot: TTyRepositorySnapshot;
begin
  SetLength(Paths, 1);
  Paths[0] := Default(TTyPathState);
  Paths[0].Path := 'edited.txt';
  Paths[0].WorkTreeCode := 'M';
  Paths[0].Unstaged := True;
  Snapshot := TTyRepositorySnapshot.Create(FRoot, '', 'abc', 'main', False,
    'idx-1', 'scan-1', Paths, nil, nil, 0, 0, '', nil, Now);
  try
    FForm.NoteSourceSnapshot(Snapshot);
    FForm.Poll;
    Changes.ChangesTree.Selected := Changes.ChangesTree.Items[0].Items(0).Node;
    Changes.ChangesMenu.OnPopup(Changes.ChangesMenu);
    AssertFalse('a plain change has no merge editor',
      Changes.OpenMergeItem.Visible);
  finally
    FForm.NoteSourceSnapshot(nil);
    Snapshot.Free;
  end;
end;

procedure TMainFormTabKindsTests.AMergeTabOpensWithTheConflictedText;
var
  Shown: string;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  Shown := (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text;
  AssertTrue('the result starts with the markers: ' + Shown,
    Pos('<<<<<<<', Shown) > 0);
  AssertTrue('and our side', Pos('ours', Shown) > 0);
  AssertTrue('and their side', Pos('theirs', Shown) > 0);
  AssertTrue('the session holds it too',
    FForm.Controller.MergeSessions[0].HasResult);
  AssertTrue('the session text is the file on disk',
    string(FForm.Controller.MergeSessions[0].ResultText) =
    string(ReadTestFile(ConflictRoot + PathDelim + 'merge.txt')));
end;

procedure TMainFormTabKindsTests.AcceptingTheUntouchedResultIsRefused;
var
  Before: RawByteString;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  Before := ReadTestFile(ConflictRoot + PathDelim + 'merge.txt');
  PressAccept;
  FForm.Poll;
  AssertTrue('the tab stays', FForm.EditorTabs.IndexOfKind(etkMerge) >= 0);
  AssertEquals('the session stays', 1, FForm.Controller.MergeSessionCount);
  AssertTrue('the refusal names the markers: ' + FDialogs.Messages.Text,
    Pos('conflict markers', FDialogs.Messages.Text) > 0);
  AssertTrue('the file is still unmerged', Git(['diff', '--name-only',
    '--diff-filter=U']) <> '');
  AssertTrue('the file on disk is untouched',
    ReadTestFile(ConflictRoot + PathDelim + 'merge.txt') = Before);
end;

procedure TMainFormTabKindsTests.AcceptingStagesTheResultAndClosesTheTab;
var
  Head: string;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  Head := Git(['rev-parse', 'HEAD']);
  (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text :=
    'one'#10'resolved'#10'three';
  PressAccept;
  AssertTrue('the tab is not closed inside the click',
    FForm.EditorTabs.IndexOfKind(etkMerge) >= 0);
  AssertEquals('the result is staged', '', Git(['diff', '--name-only',
    '--diff-filter=U']));
  AssertEquals('nothing is committed', Head, Git(['rev-parse', 'HEAD']));
  AssertTrue('the resolved text reaches disk',
    Pos('resolved', string(ReadTestFile(ConflictRoot + PathDelim +
      'merge.txt'))) > 0);
  FForm.Poll;
  AssertEquals('the next tick closes the tab', -1,
    FForm.EditorTabs.IndexOfKind(etkMerge));
  AssertEquals('the session is gone', 0, FForm.Controller.MergeSessionCount);
  AssertFalse('the merge frame is hidden', MergeFrame.Visible);
  AssertEquals('no message was reported', '', FDialogs.Messages.Text);
end;

procedure TMainFormTabKindsTests.AcceptingKeepsTheFilesLineEndings;
var
  Written: string;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text :=
    'one'#10'resolved'#10'three'#10;
  PressAccept;
  AssertEquals('accept was not refused', '', FDialogs.Messages.Text);
  Written := string(ReadTestFile(ConflictRoot + PathDelim + 'merge.txt'));
  AssertTrue('the result reached disk: ' + Written,
    Pos('resolved', Written) > 0);
  AssertEquals('an LF file keeps no CR byte', 0, Pos(#13, Written));
  AssertEquals('and its exact text', 'one'#10'resolved'#10'three'#10,
    Written);
end;

procedure TMainFormTabKindsTests.AcceptingKeepsACrLfFilesLineEndings;
var
  Written: string;
begin
  StageCrLfConflict('merge.txt');
  OpenMergeFromMenu('merge.txt');
  (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text :=
    'one'#10'resolved'#10'three'#10;
  PressAccept;
  AssertEquals('accept was not refused', '', FDialogs.Messages.Text);
  Written := string(ReadTestFile(ConflictRoot + PathDelim + 'merge.txt'));
  AssertEquals('a CRLF file stays CRLF',
    'one'#13#10'resolved'#13#10'three'#13#10, Written);
end;

procedure TMainFormTabKindsTests.ARefusedAcceptKeepsTheTabOpen;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text :=
    '<<<<<<< ours'#10'one'#10'=======';
  PressAccept;
  FForm.Poll;
  AssertTrue('the tab stays', FForm.EditorTabs.IndexOfKind(etkMerge) >= 0);
  AssertEquals('the session stays', 1, FForm.Controller.MergeSessionCount);
  AssertTrue('the refusal names the markers: ' + FDialogs.Messages.Text,
    Pos('conflict markers', FDialogs.Messages.Text) > 0);
  AssertTrue('the file is still unmerged', Git(['diff', '--name-only',
    '--diff-filter=U']) <> '');
  AssertTrue('accept can be tried again', MergeFrame.AcceptButton.Enabled);
end;

procedure TMainFormTabKindsTests.ClosingAMergeTabEndsItsSession;
var
  Head: string;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  Head := Git(['rev-parse', 'HEAD']);
  (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text :=
    'unsaved';
  FDialogs.UnsavedChoice := tucDiscard;
  AssertTrue('the tab closes',
    FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkMerge)));
  AssertEquals('the session ends', 0, FForm.Controller.MergeSessionCount);
  AssertFalse('the body hides', MergeFrame.Visible);
  AssertTrue('the file is still unmerged', Git(['diff', '--name-only',
    '--diff-filter=U']) <> '');
  AssertEquals('nothing is committed', Head, Git(['rev-parse', 'HEAD']));
  AssertTrue('the file on disk keeps its markers',
    Pos('<<<<<<<', string(ReadTestFile(ConflictRoot + PathDelim +
      'merge.txt'))) > 0);
  FForm.Poll;
  AssertEquals('a later tick opens nothing back', -1,
    FForm.EditorTabs.IndexOfKind(etkMerge));
end;

procedure TMainFormTabKindsTests.CloseSavedKeepsAnEditedMergeTab;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text :=
    'edited';
  FForm.CloseSavedTabs;
  AssertTrue('the edited merge tab stays',
    FForm.EditorTabs.IndexOfKind(etkMerge) >= 0);
  AssertEquals('its session stays', 1, FForm.Controller.MergeSessionCount);
  AssertEquals('nothing was asked', 0, FDialogs.UnsavedPrompts);
end;

procedure TMainFormTabKindsTests.ClosingAnEditedMergeTabAsks;
var
  Before: RawByteString;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  Before := ReadTestFile(ConflictRoot + PathDelim + 'merge.txt');
  (FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo).Lines.Text :=
    'edited';
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('cancel stops the close',
    FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkMerge)));
  AssertEquals('it asked once', 1, FDialogs.UnsavedPrompts);
  AssertEquals('about the conflicted file', ConflictRoot + PathDelim +
    'merge.txt', FDialogs.UnsavedPath);
  AssertTrue('the tab stays', FForm.EditorTabs.IndexOfKind(etkMerge) >= 0);
  AssertEquals('the session stays', 1, FForm.Controller.MergeSessionCount);
  FForm.CloseOtherTabs(FForm.EditorTabs.IndexOfKind(etkWelcome));
  AssertEquals('a bulk close asks too', 2, FDialogs.UnsavedPrompts);
  AssertTrue('the tab still stays', FForm.EditorTabs.IndexOfKind(etkMerge) >= 0);
  FDialogs.UnsavedChoice := tucDiscard;
  AssertTrue('discard closes',
    FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkMerge)));
  AssertEquals('the tab is gone', -1, FForm.EditorTabs.IndexOfKind(etkMerge));
  AssertEquals('the session is gone', 0, FForm.Controller.MergeSessionCount);
  AssertTrue('nothing was written',
    ReadTestFile(ConflictRoot + PathDelim + 'merge.txt') = Before);
  AssertTrue('the file is still unmerged', Git(['diff', '--name-only',
    '--diff-filter=U']) <> '');
end;

procedure TMainFormTabKindsTests.ClosingAnEditedMergeTabWithSaveStagesIt;
var
  Memo: TTyMemo;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  Memo := FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo;
  FDialogs.UnsavedChoice := tucSave;
  Memo.Lines.Text := '<<<<<<< ours'#10'x';
  AssertFalse('a refused accept stops the close',
    FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkMerge)));
  AssertTrue('the refusal is reported: ' + FDialogs.Messages.Text,
    Pos('conflict markers', FDialogs.Messages.Text) > 0);
  AssertTrue('the tab stays', FForm.EditorTabs.IndexOfKind(etkMerge) >= 0);
  Memo.Lines.Text := 'one'#10'resolved'#10'three';
  AssertTrue('a good result closes',
    FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkMerge)));
  AssertEquals('the result is staged', '', Git(['diff', '--name-only',
    '--diff-filter=U']));
  AssertEquals('the session ends', 0, FForm.Controller.MergeSessionCount);
end;

procedure TMainFormTabKindsTests.ClosingAnUneditedMergeTabDoesNotAsk;
begin
  StageConflicts(['merge.txt']);
  OpenMergeFromMenu('merge.txt');
  AssertTrue('the tab closes',
    FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkMerge)));
  AssertEquals('nothing was asked', 0, FDialogs.UnsavedPrompts);
  AssertEquals('the session ends', 0, FForm.Controller.MergeSessionCount);
end;

procedure TMainFormTabKindsTests.SwitchingMergeTabsKeepsEachResult;
var
  First, Second: Integer;
  Memo: TTyMemo;
begin
  StageConflicts(['a.txt', 'b.txt']);
  OpenMergeFromMenu('a.txt');
  Memo := FindOwnedComponent(FForm, 'MergeResultMemo') as TTyMemo;
  Memo.Lines.Text := 'edit for a';
  OpenMergeFromMenu('b.txt');
  AssertEquals('two sessions run', 2, FForm.Controller.MergeSessionCount);
  AssertTrue('the second tab starts from its own conflict',
    Pos('<<<<<<<', Memo.Lines.Text) > 0);
  AssertTrue('and not from the first edit',
    Pos('edit for a', Memo.Lines.Text) = 0);
  Memo.Lines.Text := 'edit for b';
  First := FForm.EditorTabs.IndexOfMerge(ConflictRoot + PathDelim + 'a.txt');
  Second := FForm.EditorTabs.IndexOfMerge(ConflictRoot + PathDelim + 'b.txt');
  FForm.ActivateTab(First);
  AssertEquals('the first result comes back', 'edit for a',
    Trim(Memo.Lines.Text));
  FForm.ActivateTab(Second);
  AssertEquals('the second result comes back', 'edit for b',
    Trim(Memo.Lines.Text));
  AssertEquals('the first session kept its edit', 'edit for a',
    Trim(string(FForm.Controller.MergeSessions[0].ResultText)));
  AssertEquals('the second session kept its edit', 'edit for b',
    Trim(string(FForm.Controller.MergeSessions[1].ResultText)));
  FDialogs.UnsavedChoice := tucDiscard;
  FForm.CloseTab(First);
  AssertEquals('closing the first leaves the second session', 1,
    FForm.Controller.MergeSessionCount);
  AssertEquals('and its edit', 'edit for b', Trim(Memo.Lines.Text));
end;

procedure TMainFormTabKindsTests.MergeHasNoPanelWindow;
var
  Details, Titles: TStringArray;
  Index: Integer;
begin
  AssertNull('MergeWin is gone', FindOwnedComponent(FForm, 'MergeWin'));
  FForm.FilterCommandCenter('merge');
  Titles := FForm.QuickPickTitlesForTest;
  Details := FForm.QuickPickDetailsForTest;
  for Index := 0 to High(Titles) do
    AssertTrue('no layout row opens a merge page: ' + Titles[Index],
      (Pos('Layout', Details[Index]) <> 1) or
      (Pos('Merge', Titles[Index]) = 0));
  FForm.StageShelfForTest('merge', False);
  AssertEquals('a saved merge page falls back to output', 'output',
    FForm.ShelfPageForTest);
end;

procedure TMainFormTabKindsTests.CountSecondEditorFlip(Sender: TObject);
begin
  Inc(FSecondEditorFlips);
end;

procedure TMainFormTabKindsTests.PollTwiceKeepingTheSplitHidden(
  const AKind: string; AFrame: TControl);
var
  Second: TControl;
  Bounds: TRect;
begin
  Second := FindOwnedComponent(FForm, 'SecondEditor') as TControl;
  AssertTrue(AKind + ' shows its frame', AFrame.Visible);
  AssertFalse('the split view gives way to ' + AKind, Second.Visible);
  Bounds := AFrame.BoundsRect;
  FSecondEditorFlips := 0;
  Second.AddHandlerOnVisibleChanged(@CountSecondEditorFlip);
  try
    FForm.Poll;
    AssertTrue(AKind + ' keeps its bounds over a poll',
      EqualRect(Bounds, AFrame.BoundsRect));
    FForm.Poll;
  finally
    Second.RemoveHandlerOnVisibleChanged(@CountSecondEditorFlip);
  end;
  AssertEquals('the split view does not flip on a poll under ' + AKind, 0,
    FSecondEditorFlips);
  AssertFalse('the split view stays hidden under ' + AKind, Second.Visible);
  AssertTrue(AKind + ' keeps its bounds over two polls',
    EqualRect(Bounds, AFrame.BoundsRect));
end;

procedure TMainFormTabKindsTests.ASplitStaysHiddenUnderTextAndFlowTabs;
var
  Menu: TMainMenu;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  (FindOwnedComponent(FForm, 'SplitEditorButton') as TTySpeedButton).Click;
  FForm.Poll;
  AssertEquals('the split shows two views', 2,
    FForm.VisibleEditorCountForTest);
  ChooseViewMenu('API Explorer');
  PollTwiceKeepingTheSplitHidden('API Explorer', ExplorerFrame);
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Project').Find('New Project or Item...').Click;
  FForm.Poll;
  AssertTrue('New Item opened a flow tab',
    FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkFlow);
  PollTwiceKeepingTheSplitHidden('New Item',
    FindOwnedComponent(FForm, 'NewItemFlowFrame') as TControl);
  FForm.ActivateTab(FForm.EditorTabs.IndexOfPath(FRoot + 'a.pas'));
  FForm.Poll;
  AssertEquals('the split comes back with the code tab', 2,
    FForm.VisibleEditorCountForTest);
end;

procedure TMainFormTabKindsTests.CopyPathOfTab(AIndex: Integer);
var
  Menu: TPopupMenu;
  Item: TMenuItem;
begin
  Menu := FForm.FindComponent('DocumentTabMenu') as TPopupMenu;
  AssertNotNull('the strip has a context menu', Menu);
  Item := Menu.Items.Find('Copy Path');
  AssertNotNull('the tab menu offers Copy Path', Item);
  FForm.PointTabMenuAtForTest(AIndex);
  Item.Click;
end;

procedure TMainFormTabKindsTests.CopyPathCopiesOnlyARealFile;
const
  UserText = 'text the user copied';
var
  Saved: string;
begin
  Saved := Clipboard.AsText;
  try
    Clipboard.AsText := UserText;
    ChooseViewMenu('API Explorer');
    CopyPathOfTab(FForm.EditorTabs.IndexOfText('api-explorer'));
    AssertEquals('a tab with no file leaves the clipboard alone', UserText,
      Clipboard.AsText);
    StageConflicts(['merge.txt']);
    OpenMergeFromMenu('merge.txt');
    CopyPathOfTab(FForm.EditorTabs.Active);
    AssertTrue('a merge tab copies its file''s full path: ' +
      Clipboard.AsText, SameFileName(IncludeTrailingPathDelimiter(
      ConflictRoot) + 'merge.txt', Clipboard.AsText));
  finally
    Clipboard.AsText := Saved;
  end;
end;

var
  BrowseAnswer: string;
  BrowseCalls: Integer;
  BrowseStart: string;

function AnswerFolderDialog(const ATitle, AStart: string;
  out AFolder: string): Boolean;
begin
  Inc(BrowseCalls);
  BrowseStart := AStart;
  AFolder := BrowseAnswer;
  Result := BrowseAnswer <> '';
end;

procedure TMainFormFlowTabsTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-flowtabs-'));
  FSavedBrowse := BrowseNewItemFolder;
  FSavedDeployBrowse := BrowseDeployFolder;
  BrowseAnswer := '';
  BrowseCalls := 0;
  BrowseStart := '';
  BrowseNewItemFolder := @AnswerFolderDialog;
  BrowseDeployFolder := @AnswerFolderDialog;
  FForm := TQueuedTerminalMainForm.Create(nil);
  FDialogs := TFakeAppDialogs.Create;
  FForm.SetDialogsForTest(FDialogs);
  while FForm.Controller.Documents.Count > 0 do
    FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1);
  FForm.RefreshDocumentStrip;
end;

procedure TMainFormFlowTabsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  BrowseNewItemFolder := FSavedBrowse;
  BrowseDeployFolder := FSavedDeployBrowse;
  FreeAndNil(FForm);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  Removed := RemoveTestTree(ExcludeTrailingPathDelimiter(FRoot),
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the test tree is removed: ' + FailedPath, Removed);
end;

function TMainFormFlowTabsTests.NewItemFrame: TTyNewItemFlowFrame;
begin
  Result := FindOwnedComponent(FForm, 'NewItemFlowFrame') as
    TTyNewItemFlowFrame;
  AssertNotNull('the New Item frame exists', Result);
end;

function TMainFormFlowTabsTests.ExportFrame: TTyExportFlowFrame;
begin
  Result := FindOwnedComponent(FForm, 'ExportFlowFrame') as
    TTyExportFlowFrame;
  AssertNotNull('the Export frame exists', Result);
end;

function TMainFormFlowTabsTests.TreeText(ATree: TTyTreeView): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to ATree.Items.Count - 1 do
    Result := Result + ATree.Items[Index].Text + '|';
end;

function TMainFormFlowTabsTests.TreeIconOf(ATree: TTyTreeView;
  const AText: string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to ATree.Items.Count - 1 do
    if ATree.Items[Index].Text = AText then
      Exit(ATree.Items[Index].ImageName);
end;

function TMainFormFlowTabsTests.TargetDir: string;
begin
  Result := FRoot + 'target';
end;

function TMainFormFlowTabsTests.FileCount(const ADir: string): Integer;
var
  Found: TSearchRec;
begin
  Result := 0;
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile,
    Found) = 0 then
  try
    repeat
      if (Found.Name <> '.') and (Found.Name <> '..') then
        Inc(Result);
    until FindNext(Found) <> 0;
  finally
    FindClose(Found);
  end;
end;

procedure TMainFormFlowTabsTests.ChooseFromMenu(const ATop,
  ACaption: string);
var
  Item: TMenuItem;
  Menu: TMainMenu;
begin
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Item := Menu.Items.Find(ATop).Find(ACaption);
  AssertNotNull(ATop + ' has an item called ' + ACaption, Item);
  Item.Click;
  FForm.Poll;
end;

procedure TMainFormFlowTabsTests.Press(AButton: TTyButton);
begin
  TTyControlAccess(AButton).Click;
end;

procedure TMainFormFlowTabsTests.ChooseTemplate(const ADisplayName: string);
var
  Group, Item: Integer;
  Panel: TTyListGroupPanel;
begin
  Panel := NewItemFrame.TemplateGroups;
  for Group := 0 to Panel.GroupCount - 1 do
    for Item := 0 to Panel.ItemCount(Group) - 1 do
      if Panel.ItemCaption(Group, Item) = ADisplayName then
      begin
        Panel.SelectItem(Group, Item);
        Exit;
      end;
  Fail('no template is listed as ' + ADisplayName);
end;

procedure TMainFormFlowTabsTests.ToPreview(const AProjectName: string);
var
  Frame: TTyNewItemFlowFrame;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  ChooseTemplate('Console Project');
  Press(Frame.NextButton);
  Frame.InputEdit('ProjectName').Text := AProjectName;
  Frame.TargetFolderEdit.Text := TargetDir;
  Press(Frame.NextButton);
end;

procedure TMainFormFlowTabsTests.NewItemOpensAFlowTab;
var
  Frame: TTyNewItemFlowFrame;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  AssertTrue('the active tab is a flow tab',
    FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkFlow);
  AssertEquals('it is called New Item', 'New Item',
    FForm.EditorTabs.Caption(FForm.EditorTabs.Active));
  AssertTrue('its frame shows', Frame.Visible);
  AssertFalse('the code editor steps aside',
    (FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit).Visible);
  AssertEquals('it starts on the template step', 0, Frame.FlowSteps.StepIndex);
  AssertEquals('there are three steps', 3, Frame.FlowSteps.Items.Count);
  AssertTrue('the steps run horizontally',
    Frame.FlowSteps.Orientation = soHorizontal);
end;

procedure TMainFormFlowTabsTests.EveryEntryOpensTheSameNewItemTab;
var
  Count, Index: Integer;
begin
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:new-from-template');
  AssertEquals('the link''s own click opens nothing', -1,
    FForm.EditorTabs.IndexOfFlow('new-item'));
  FForm.Poll;
  Index := FForm.EditorTabs.IndexOfFlow('new-item');
  AssertTrue('the Welcome link opens the flow', Index >= 0);
  AssertTrue('the tab closes', FForm.CloseTab(Index));
  FForm.FilterCommandCenter('new item');
  FForm.InvokeQuickPickItemForTest('workbench.newitem');
  Index := FForm.EditorTabs.IndexOfFlow('new-item');
  AssertTrue('the command opens the flow', Index >= 0);
  AssertTrue('the tab closes again', FForm.CloseTab(Index));
  ChooseFromMenu('&Project', 'New Project or Item...');
  AssertTrue('the menu opens the flow',
    FForm.EditorTabs.IndexOfFlow('new-item') >= 0);
  ChooseFromMenu('&Project', 'New Project or Item...');
  Count := 0;
  for Index := 0 to FForm.EditorTabs.Count - 1 do
    if FForm.EditorTabs[Index].Kind = etkFlow then
      Inc(Count);
  AssertEquals('the menu and the command reuse the one tab', 1, Count);
end;

procedure TMainFormFlowTabsTests.NextWaitsForATemplate;
var
  Frame: TTyNewItemFlowFrame;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  AssertFalse('Next is disabled with no template', Frame.NextButton.Enabled);
  AssertFalse('Back is disabled on the first step', Frame.BackButton.Enabled);
  Press(Frame.NextButton);
  AssertEquals('a click with no template stays put', 0,
    Frame.FlowSteps.StepIndex);
  ChooseTemplate('Console Project');
  AssertTrue('a template enables Next', Frame.NextButton.Enabled);
  Press(Frame.NextButton);
  AssertEquals('Next moves to the details', 1, Frame.FlowSteps.StepIndex);
  AssertTrue('Back is enabled there', Frame.BackButton.Enabled);
  Press(Frame.BackButton);
  AssertEquals('Back returns to the template', 0, Frame.FlowSteps.StepIndex);
end;

procedure TMainFormFlowTabsTests.TemplatesListByCategory;
var
  Panel: TTyListGroupPanel;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Panel := NewItemFrame.TemplateGroups;
  AssertEquals('projects and items', 2, Panel.GroupCount);
  AssertEquals('projects first', 'Projects', Panel.GroupCaption[0]);
  AssertEquals('items second', 'Items', Panel.GroupCaption[1]);
  AssertTrue('the console project is a project',
    Panel.ItemCaption(0, 0) <> '');
  AssertTrue('a group is open', Panel.Expanded[0]);
end;

procedure TMainFormFlowTabsTests.InputsFollowTheChosenTemplate;
var
  Frame: TTyNewItemFlowFrame;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  ChooseTemplate('Console Project');
  Press(Frame.NextButton);
  AssertEquals('one input for a console project', 1, Frame.InputCount);
  AssertEquals('it holds the manifest default', 'MyConsole',
    Frame.InputEdit('ProjectName').Text);
  Frame.InputEdit('ProjectName').Text := 'Edited';
  Press(Frame.BackButton);
  ChooseTemplate('Pascal Unit');
  Press(Frame.NextButton);
  AssertEquals('two inputs for a unit', 2, Frame.InputCount);
  AssertNull('the old input is gone', Frame.InputEdit('ProjectName'));
  AssertEquals('the unit name default', 'MyUnit',
    Frame.InputEdit('UnitName').Text);
  AssertEquals('the class name default', 'TMyClass',
    Frame.InputEdit('ClassName').Text);
  Press(Frame.BackButton);
  ChooseTemplate('Console Project');
  Press(Frame.NextButton);
  AssertEquals('a returning template starts from its default again',
    'MyConsole', Frame.InputEdit('ProjectName').Text);
end;

procedure TMainFormFlowTabsTests.ANewProjectGetsAFolderOfItsOwn;
var
  Frame: TTyNewItemFlowFrame;
  Projects, Usual: string;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  Usual := Frame.TargetFolderEdit.Text;
  Projects := FRoot + 'projects' + PathDelim;
  ForceDirectories(Projects + 'MyLibrary');
  Frame.ProjectsFolder := Projects;
  ChooseTemplate('Console Project');
  Press(Frame.NextButton);
  AssertEquals('named after the project', Projects + 'MyConsole',
    Frame.TargetFolderEdit.Text);
  Frame.InputEdit('ProjectName').Text := 'Tool';
  AssertEquals('and following its name', Projects + 'Tool',
    Frame.TargetFolderEdit.Text);
  Press(Frame.BackButton);
  ChooseTemplate('Library Project');
  Press(Frame.NextButton);
  AssertEquals('a name that is taken is not offered', 'MyLibrary2',
    Frame.InputEdit('LibraryName').Text);
  AssertEquals(Projects + 'MyLibrary2', Frame.TargetFolderEdit.Text);
  Press(Frame.BackButton);
  ChooseTemplate('Pascal Unit');
  Press(Frame.NextButton);
  AssertEquals('a unit stays where it was', Usual,
    Frame.TargetFolderEdit.Text);
  Press(Frame.BackButton);
  ChooseTemplate('Console Project');
  Press(Frame.NextButton);
  Frame.TargetFolderEdit.Text := FRoot + 'mine';
  Frame.InputEdit('ProjectName').Text := 'Other';
  AssertEquals('a folder that was typed stays', FRoot + 'mine',
    Frame.TargetFolderEdit.Text);
end;

procedure TMainFormFlowTabsTests.TheFolderDialogFillsTheTargetFolder;
var
  Frame: TTyNewItemFlowFrame;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  Frame.TargetFolderEdit.Text := FRoot + 'before';
  BrowseAnswer := FRoot + 'chosen';
  Press(Frame.BrowseButton);
  AssertEquals('the dialog was asked once', 1, BrowseCalls);
  AssertEquals('it started from the current folder', FRoot + 'before',
    BrowseStart);
  AssertEquals('the answer lands in the edit', FRoot + 'chosen',
    Frame.TargetFolderEdit.Text);
  BrowseAnswer := '';
  Press(Frame.BrowseButton);
  AssertEquals('a cancelled dialog changes nothing', FRoot + 'chosen',
    Frame.TargetFolderEdit.Text);
end;

procedure TMainFormFlowTabsTests.CreatingWritesTheFilesAndClosesTheTab;
var
  Frame: TTyNewItemFlowFrame;
begin
  AssertTrue('make the target folder', ForceDirectories(TargetDir));
  ToPreview('Hello');
  Frame := NewItemFrame;
  AssertEquals('the flow reached the preview', 2, Frame.FlowSteps.StepIndex);
  AssertEquals('the button now says Create', 'Create',
    Frame.NextButton.Caption);
  AssertTrue('Create is enabled', Frame.NextButton.Enabled);
  AssertTrue('the preview lists a Files node',
    Pos('Files|', TreeText(Frame.PreviewTree)) = 1);
  AssertTrue('and the files',
    Pos('create-file Hello.lpr', TreeText(Frame.PreviewTree)) > 0);
  AssertTrue('and a Then node',
    Pos('|Then|', TreeText(Frame.PreviewTree)) > 0);
  AssertEquals('previewing writes nothing', 0, FileCount(TargetDir));
  Press(Frame.NextButton);
  AssertTrue('the program lands',
    FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'Hello.lpr'));
  AssertTrue('and its unit',
    FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'mainunit.pas'));
  AssertTrue('the click itself leaves the tab',
    FForm.EditorTabs.IndexOfFlow('new-item') >= 0);
  AssertEquals('creating pops no dialog', 0, FDialogs.Messages.Count);
  AssertTrue('no staging folder is left behind',
    not DirectoryExists(Frame.StagingRoot) or
    (FileCount(Frame.StagingRoot) = 0));
  FForm.Poll;
  AssertEquals('the next poll tick closes the tab', -1,
    FForm.EditorTabs.IndexOfFlow('new-item'));
  AssertFalse('the frame hides with its tab', Frame.Visible);
end;

procedure TMainFormFlowTabsTests.AConflictingFileDisablesCreate;
var
  Existing: string;
  Frame: TTyNewItemFlowFrame;
begin
  AssertTrue('make the target folder', ForceDirectories(TargetDir));
  Existing := IncludeTrailingPathDelimiter(TargetDir) + 'Hello.lpr';
  WriteTestFile(Existing, 'program somebody_elses;'#10'begin'#10'end.'#10);
  ToPreview('Hello');
  Frame := NewItemFrame;
  AssertEquals('the flow still reaches the preview', 2,
    Frame.FlowSteps.StepIndex);
  AssertFalse('a conflict disables Create', Frame.NextButton.Enabled);
  AssertEquals('the file carries a warning icon', 'triangle-alert',
    TreeIconOf(Frame.PreviewTree, 'create-file Hello.lpr'));
  AssertTrue('and its reason',
    Pos('silent-overwrite', TreeText(Frame.PreviewTree)) > 0);
  Press(Frame.NextButton);
  AssertFalse('a forced click writes no other file',
    FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'mainunit.pas'));
  AssertEquals('and leaves the existing file alone',
    'program somebody_elses;'#10'begin'#10'end.'#10,
    string(ReadTestFile(Existing)));
  FForm.Poll;
  AssertTrue('the tab stays open',
    FForm.EditorTabs.IndexOfFlow('new-item') >= 0);
  Press(Frame.BackButton);
  AssertEquals('Back returns to the details', 1, Frame.FlowSteps.StepIndex);
end;

procedure TMainFormFlowTabsTests.ClosingBeforeCreateWritesNothing;
begin
  AssertTrue('make the target folder', ForceDirectories(TargetDir));
  ToPreview('Hello');
  AssertTrue('the tab closes',
    FForm.CloseTab(FForm.EditorTabs.IndexOfFlow('new-item')));
  AssertEquals('nothing was asked', 0, FDialogs.UnsavedPrompts);
  AssertEquals('nothing was written', 0, FileCount(TargetDir));
  AssertFalse('the frame hides', NewItemFrame.Visible);
end;

procedure TMainFormFlowTabsTests.ATemplateRowChoosesItsTemplateInTheOpenFlow;
var
  Frame: TTyNewItemFlowFrame;
  Index: Integer;
  TemplateId: string;
begin
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  AssertEquals('no template yet', '', Frame.ChosenId);
  for Index := 0 to FForm.Controller.TemplateCatalog.Count - 1 do
    if FForm.Controller.TemplateCatalog.Manifests[Index].DisplayName =
      'Console Project' then
      TemplateId := FForm.Controller.TemplateCatalog.Manifests[Index]
        .TemplateId;
  FForm.FilterCommandCenter('console');
  FForm.InvokeQuickPickItemForTest(TemplateId);
  AssertEquals('the reused tab chose it', TemplateId, Frame.ChosenId);
  AssertTrue('so Next is ready', Frame.NextButton.Enabled);
  AssertEquals('still one flow tab', FForm.EditorTabs.Active,
    FForm.EditorTabs.IndexOfFlow('new-item'));
end;

procedure TMainFormFlowTabsTests.AParameterNameThatIsNotAnIdentifierGetsItsOwnEdit;
var
  Frame: TTyNewItemFlowFrame;
  Manifest: TTyTemplateManifest;
begin
  Manifest := TTyTemplateManifest.Create('test.dashed', 'Dashed Item',
    TemplateSourceBuiltin, '1.0.0', takItem);
  Manifest.AddParameter('project-name', tikFileName, 'my-default',
    'Project name', True, True);
  Manifest.AddParameter('2nd value', tikFileName, 'second', '', True, True);
  FForm.Controller.TemplateCatalog.Register(Manifest);
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  ChooseTemplate('Dashed Item');
  Press(Frame.NextButton);
  AssertEquals('Next reaches the details', 1, Frame.FlowSteps.StepIndex);
  AssertEquals('one edit per parameter', 2, Frame.InputCount);
  AssertEquals('filled with its default', 'my-default',
    Frame.InputEdit('project-name').Text);
  AssertEquals('the second too', 'second', Frame.InputEdit('2nd value').Text);
  Frame.InputEdit('project-name').Text := 'edited-name';
  Frame.TargetFolderEdit.Text := TargetDir;
  Press(Frame.NextButton);
  AssertEquals('the controller took the typed value', 'edited-name',
    Frame.InputEdit('project-name').Text);
end;

procedure TMainFormFlowTabsTests.ParametersDifferingOnlyInCaseGetTheirOwnEdits;
var
  Frame: TTyNewItemFlowFrame;
  Manifest: TTyTemplateManifest;
begin
  Manifest := TTyTemplateManifest.Create('test.cased', 'Cased Item',
    TemplateSourceBuiltin, '1.0.0', takItem);
  Manifest.AddParameter('Name', tikFileName, 'upper', '', True, True);
  Manifest.AddParameter('name', tikFileName, 'lower', '', True, True);
  FForm.Controller.TemplateCatalog.Register(Manifest);
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  ChooseTemplate('Cased Item');
  Press(Frame.NextButton);
  AssertEquals('Next reaches the details', 1, Frame.FlowSteps.StepIndex);
  AssertEquals('one edit per parameter', 2, Frame.InputCount);
  AssertEquals('the first keeps its default', 'upper',
    Frame.InputEdit('Name').Text);
  AssertEquals('the second keeps its default', 'lower',
    Frame.InputEdit('name').Text);
end;

procedure TMainFormFlowTabsTests.AnUnavailableTemplateShowsItsReason;
var
  Frame: TTyNewItemFlowFrame;
  Manifest: TTyTemplateManifest;
begin
  Manifest := TTyTemplateManifest.Create('test.missing', 'Needs A Host',
    TemplateSourceBuiltin, '1.0.0', takItem);
  Manifest.SetUnavailableReason('the Designer Host is missing');
  FForm.Controller.TemplateCatalog.Register(Manifest);
  ChooseFromMenu('&Project', 'New Project or Item...');
  Frame := NewItemFrame;
  ChooseTemplate('Needs A Host (unavailable)');
  AssertFalse('Next stays disabled', Frame.NextButton.Enabled);
  AssertTrue('the reason is shown: ' + Frame.TemplateMessageLabel.Caption,
    Pos('the Designer Host is missing',
      Frame.TemplateMessageLabel.Caption) > 0);
  ChooseTemplate('Console Project');
  AssertEquals('a usable choice clears it', '',
    Frame.TemplateMessageLabel.Caption);
  AssertTrue('and enables Next', Frame.NextButton.Enabled);
end;

procedure TMainFormFlowTabsTests.OpenExportProject;
var
  LpiPath, ProjectRoot: string;
begin
  ProjectRoot := FRoot + 'example-src';
  AssertTrue('create the export project root', ForceDirectories(ProjectRoot));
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
end;

procedure TMainFormFlowTabsTests.ExportPreviewsThenWrites;
var
  Frame: TTyExportFlowFrame;
  Landed, LandedText, Target: string;
begin
  OpenExportProject;
  ChooseFromMenu('&File', 'Export as Lazarus Template...');
  Frame := ExportFrame;
  AssertTrue('the active tab is the export flow',
    FForm.EditorTabs[FForm.EditorTabs.Active].Id = 'export-lazarus');
  AssertEquals('there are two steps', 2, Frame.FlowSteps.Items.Count);
  Target := FRoot + 'export-target';
  Press(Frame.NextButton);
  AssertEquals('Next reviews the plan', 1, Frame.FlowSteps.StepIndex);
  AssertEquals('the button now says Export', 'Export',
    Frame.NextButton.Caption);
  AssertTrue('the export preview names the export template: ' +
    TreeText(Frame.PreviewTree),
    Pos('create-file', TreeText(Frame.PreviewTree)) > 0);
  AssertTrue('the export preview names the renamed program: ' +
    TreeText(Frame.PreviewTree),
    Pos('__ProjName__.lpr', TreeText(Frame.PreviewTree)) > 0);
  AssertFalse('previewing writes nothing to the target',
    DirectoryExists(Target));
  AssertEquals('previewing pops no dialog', 0, FDialogs.Messages.Count);
  Press(Frame.NextButton);
  Landed := IncludeTrailingPathDelimiter(Target) + '__ProjName__.lpr';
  AssertTrue('the renamed program lands', FileExists(Landed));
  LandedText := string(ReadTestFile(Landed));
  AssertTrue('no raw project name survives the landed program: ' +
    LandedText, Pos('example', LandedText) = 0);
  AssertEquals('exporting pops no dialog', 0, FDialogs.Messages.Count);
  AssertTrue('the click itself leaves the tab',
    FForm.EditorTabs.IndexOfFlow('export-lazarus') >= 0);
  FForm.Poll;
  AssertEquals('the next poll tick closes the tab', -1,
    FForm.EditorTabs.IndexOfFlow('export-lazarus'));
end;

procedure TMainFormFlowTabsTests.ExportWithoutAProjectWritesNothing;
var
  Frame: TTyExportFlowFrame;
begin
  AssertTrue('no project is open at launch',
    not Assigned(FForm.Controller.Project));
  ChooseFromMenu('&File', 'Export as Lazarus Template...');
  Frame := ExportFrame;
  Press(Frame.NextButton);
  AssertEquals('there is nothing to review', 0, Frame.FlowSteps.StepIndex);
  AssertTrue('the flow says why: ' + Frame.MessageLabel.Caption,
    Pos('Open a project', Frame.MessageLabel.Caption) = 1);
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  AssertFalse('nothing is written',
    DirectoryExists(FRoot + 'export-target'));
end;

procedure TMainFormFlowTabsTests.AFlowTabWithoutABodyIsRefused;
var
  Index: Integer;
  Refused: Boolean;
begin
  Index := FForm.EditorTabs.OpenFlow('no-such-flow', 'Nothing');
  Refused := False;
  try
    FForm.RefreshDocumentStrip;
  except
    on ETyTabBodyError do
      Refused := True;
  end;
  FForm.EditorTabs.Close(Index);
  FForm.RefreshDocumentStrip;
  AssertTrue('an id with no body raises the tab body error', Refused);
end;

procedure TMainFormFlowTabsTests.TemplatesHaveNoPanelWindow;
var
  Name: string;
begin
  for Name in ['TemplateWin', 'TemplateMemo', 'ExportPreviewButton',
    'ExportCommitButton', 'TemplateHost'] do
    AssertNull(Name + ' is gone', FindOwnedComponent(FForm, Name));
  FForm.StageShelfForTest('template', False);
  AssertEquals('a saved template page falls back to output', 'output',
    FForm.ShelfPageForTest);
  FForm.FilterCommandCenter('template');
  for Name in FForm.QuickPickTitlesForTest do
    AssertTrue('no layout row opens a template page: ' + Name,
      Name <> 'Template');
end;


function TMainFormFlowTabsTests.DeployFrame: TTyDeployFlowFrame;
begin
  Result := FindOwnedComponent(FForm, 'DeployFlowFrame') as
    TTyDeployFlowFrame;
  AssertNotNull('the Deploy frame exists', Result);
end;

function TMainFormFlowTabsTests.OpenDeployProject(
  AWithBuild: Boolean): string;
var
  LpiPath, ProjectRoot: string;
begin
  ProjectRoot := FRoot + 'deploy-src';
  AssertTrue('create the deploy project root', ForceDirectories(ProjectRoot));
  WriteTestFile(IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  LpiPath := IncludeTrailingPathDelimiter(ProjectRoot) + 'example.lpi';
  WriteTestFile(LpiPath,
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
  AssertTrue('the deploy fixture opens', FForm.OpenDocument(LpiPath));
  Result := IncludeTrailingPathDelimiter(ProjectRoot) + 'bin' +
    PathDelim + 'example.exe';
  if not AWithBuild then
    Exit;
  AssertTrue('create the output folder',
    ForceDirectories(ExtractFileDir(Result)));
  WriteTestFile(Result, 'built bytes');
  FForm.Controller.RecordArtifactForTest(FForm.Controller.Project.Path,
    Result);
end;

procedure TMainFormFlowTabsTests.PollDeployDone(AFrame: TTyDeployFlowFrame);
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + 60000;
  while AFrame.Waiting and (GetTickCount64 < Deadline) do
  begin
    Sleep(20);
    FForm.Poll;
  end;
  AssertFalse('the deploy has settled before the deadline', AFrame.Waiting);
end;

procedure TMainFormFlowTabsTests.ToDeployReview(const ADestination: string);
var
  Frame: TTyDeployFlowFrame;
begin
  ChooseFromMenu('&Run', 'Deploy...');
  Frame := DeployFrame;
  Frame.TargetNameEdit.Text := 'lab';
  Frame.DestinationEdit.Text := ADestination;
  Press(Frame.NextButton);
  AssertEquals('Next reviews the build', 1, Frame.FlowSteps.StepIndex);
end;

procedure TMainFormFlowTabsTests.StageDeployHook(const AExitCode: string);
var
  Hooks: TTyDeployHooks;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'stage';
  Task.Executable := GetEnvironmentVariable('SystemRoot') + PathDelim +
    'System32' + PathDelim + 'cmd.exe';
  SetLength(Task.Arguments, 3);
  Task.Arguments[0] := '/c';
  Task.Arguments[1] := 'exit';
  Task.Arguments[2] := AExitCode;
  Task.WorkingDirectory := FRoot;
  FForm.Controller.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'stage';
  FForm.Controller.SetDeployHooks(Hooks);
end;

procedure TMainFormFlowTabsTests.DeployCopiesTheStartupBuildToTheFolder;
var
  Built, Destination: string;
  Frame: TTyDeployFlowFrame;
begin
  Built := OpenDeployProject(True);
  Destination := FRoot + 'deployed';
  ChooseFromMenu('&Run', 'Deploy...');
  Frame := DeployFrame;
  AssertTrue('the active tab is the deploy flow',
    FForm.EditorTabs[FForm.EditorTabs.Active].Id = 'deploy');
  AssertEquals('the tab is called Deploy', 'Deploy',
    FForm.EditorTabs[FForm.EditorTabs.Active].Title);
  AssertEquals('there are three steps', 3, Frame.FlowSteps.Items.Count);
  AssertEquals('it starts on the target', 0, Frame.FlowSteps.StepIndex);
  Frame.TargetNameEdit.Text := 'lab';
  Frame.DestinationEdit.Text := Destination;
  Press(Frame.NextButton);
  AssertEquals('Next reviews the build', 1, Frame.FlowSteps.StepIndex);
  AssertTrue('the review lists the project: ' + TreeText(Frame.ReviewTree),
    Pos('example.lpi|', TreeText(Frame.ReviewTree)) = 1);
  AssertTrue('and the primary output: ' + TreeText(Frame.ReviewTree),
    Pos(Built, TreeText(Frame.ReviewTree)) > 0);
  AssertTrue('and the destination: ' + Frame.ReviewDestinationLabel.Caption,
    Pos(Destination, Frame.ReviewDestinationLabel.Caption) > 0);
  AssertFalse('the empty state is hidden', Frame.ReviewEmpty.Visible);
  AssertEquals('the button now says Deploy', 'Deploy',
    Frame.NextButton.Caption);
  AssertTrue('Deploy is enabled', Frame.NextButton.Enabled);
  AssertFalse('nothing is copied before Deploy',
    FileExists(Destination + PathDelim + 'example.exe'));
  Press(Frame.NextButton);
  PollDeployDone(Frame);
  AssertEquals('the outcome is on the Deploy step', 2,
    Frame.FlowSteps.StepIndex);
  AssertTrue('the build lands in the folder',
    FileExists(Destination + PathDelim + 'example.exe'));
  AssertTrue('the outcome is shown', Frame.OutcomeAlert.Visible);
  AssertTrue('as a success', Frame.OutcomeAlert.AlertType = atSuccess);
  AssertTrue('naming where it went: ' + Frame.OutcomeAlert.Description,
    Pos(Destination, Frame.OutcomeAlert.Description) > 0);
  AssertEquals('the target name is kept', 'lab',
    FForm.Controller.DeployTarget.Name);
  AssertEquals('the destination is kept', Destination,
    FForm.Controller.DeployTarget.DestinationDirectory);
  AssertEquals('the button now says Done', 'Done', Frame.NextButton.Caption);
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  Press(Frame.NextButton);
  AssertTrue('Done finishes the flow', Frame.Finished);
  FForm.Poll;
  AssertEquals('the poll tick closes the tab', -1,
    FForm.EditorTabs.IndexOfFlow('deploy'));
end;

procedure TMainFormFlowTabsTests.DeployWithoutABuildSaysSo;
var
  Destination: string;
  Frame: TTyDeployFlowFrame;
begin
  OpenDeployProject(False);
  Destination := FRoot + 'deployed';
  ToDeployReview(Destination);
  Frame := DeployFrame;
  AssertTrue('the empty state shows', Frame.ReviewEmpty.Visible);
  AssertFalse('the tree is hidden', Frame.ReviewTree.Visible);
  AssertTrue('it says there is no build: ' + Frame.ReviewEmpty.Description,
    Pos('no recorded build', Frame.ReviewEmpty.Description) > 0);
  AssertFalse('Deploy is disabled', Frame.NextButton.Enabled);
  Press(Frame.NextButton);
  AssertEquals('pressing it does nothing', 1, Frame.FlowSteps.StepIndex);
  AssertFalse('nothing is written', DirectoryExists(Destination));
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  Press(Frame.BackButton);
  AssertEquals('Back returns to the target', 0, Frame.FlowSteps.StepIndex);
end;

procedure TMainFormFlowTabsTests.DeployWithoutAProjectSaysSo;
var
  Frame: TTyDeployFlowFrame;
begin
  ToDeployReview(FRoot + 'deployed');
  Frame := DeployFrame;
  AssertTrue('the empty state shows', Frame.ReviewEmpty.Visible);
  AssertTrue('it asks for a project: ' + Frame.ReviewEmpty.Description,
    Pos('Open a project', Frame.ReviewEmpty.Description) = 1);
  AssertFalse('Deploy is disabled', Frame.NextButton.Enabled);
end;

procedure TMainFormFlowTabsTests.DeployNeedsANameAndADestination;
var
  Frame: TTyDeployFlowFrame;
begin
  OpenDeployProject(True);
  ChooseFromMenu('&Run', 'Deploy...');
  Frame := DeployFrame;
  Frame.TargetNameEdit.Text := '  ';
  Frame.DestinationEdit.Text := FRoot + 'deployed';
  Press(Frame.NextButton);
  AssertEquals('a blank name stays on the target', 0,
    Frame.FlowSteps.StepIndex);
  AssertTrue('and says so: ' + Frame.MessageLabel.Caption,
    Pos('Name the deploy target', Frame.MessageLabel.Caption) = 1);
  Frame.TargetNameEdit.Text := 'lab';
  Frame.DestinationEdit.Text := ' ';
  Press(Frame.NextButton);
  AssertEquals('a blank destination stays on the target', 0,
    Frame.FlowSteps.StepIndex);
  AssertTrue('and says so: ' + Frame.MessageLabel.Caption,
    Pos('Choose the destination', Frame.MessageLabel.Caption) = 1);
  AssertEquals('the controller target is untouched', '',
    FForm.Controller.DeployTarget.Name);
end;

procedure TMainFormFlowTabsTests.DeployToTheBuildFolderIsRefused;
var
  Built: string;
  Frame: TTyDeployFlowFrame;
begin
  Built := OpenDeployProject(True);
  ToDeployReview(ExtractFileDir(Built));
  Frame := DeployFrame;
  AssertTrue('the empty state shows', Frame.ReviewEmpty.Visible);
  AssertFalse('the tree is hidden', Frame.ReviewTree.Visible);
  AssertTrue('it says why: ' + Frame.ReviewEmpty.Description,
    Pos('would overwrite the build output', Frame.ReviewEmpty.Description) > 0);
  AssertFalse('Deploy is disabled', Frame.NextButton.Enabled);
  Press(Frame.NextButton);
  AssertEquals('pressing it does nothing', 1, Frame.FlowSteps.StepIndex);
  AssertEquals('the build is untouched', 'built bytes',
    string(ReadTestFile(Built)));
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
end;

procedure TMainFormFlowTabsTests.DeployToARelativeFolderLandsUnderTheProject;
var
  Expected: string;
  Frame: TTyDeployFlowFrame;
begin
  OpenDeployProject(True);
  Expected := FRoot + 'deploy-src' + PathDelim + 'shipped';
  ToDeployReview('shipped');
  Frame := DeployFrame;
  AssertTrue('the review shows the resolved folder: ' +
    Frame.ReviewDestinationLabel.Caption,
    Pos(Expected, Frame.ReviewDestinationLabel.Caption) > 0);
  Press(Frame.NextButton);
  PollDeployDone(Frame);
  AssertTrue('the build lands under the project folder',
    FileExists(Expected + PathDelim + 'example.exe'));
  AssertEquals('the controller keeps the resolved folder', Expected,
    FForm.Controller.DeployTarget.DestinationDirectory);
end;

procedure TMainFormFlowTabsTests.TheDeployFolderDialogFillsTheDestination;
var
  Frame: TTyDeployFlowFrame;
begin
  ChooseFromMenu('&Run', 'Deploy...');
  Frame := DeployFrame;
  Frame.DestinationEdit.Text := FRoot + 'old';
  BrowseAnswer := FRoot + 'chosen';
  Press(Frame.BrowseButton);
  AssertEquals('the dialog is asked once', 1, BrowseCalls);
  AssertEquals('it starts at the current destination', FRoot + 'old',
    BrowseStart);
  AssertEquals('the answer fills the destination', FRoot + 'chosen',
    Frame.DestinationEdit.Text);
  BrowseAnswer := '';
  Press(Frame.BrowseButton);
  AssertEquals('a cancelled dialog changes nothing', FRoot + 'chosen',
    Frame.DestinationEdit.Text);
end;

procedure TMainFormFlowTabsTests.EveryEntryOpensTheSameDeployTab;
var
  Index: Integer;
begin
  ChooseFromMenu('&Run', 'Deploy...');
  Index := FForm.EditorTabs.IndexOfFlow('deploy');
  AssertTrue('the menu opens the flow', Index >= 0);
  DeployFrame.TargetNameEdit.Text := 'kept while open';
  FForm.FilterCommandCenter('deploy');
  FForm.InvokeQuickPickItemForTest('workbench.deploy');
  AssertEquals('the command shows the same tab', Index,
    FForm.EditorTabs.IndexOfFlow('deploy'));
  AssertEquals('an open flow keeps what was typed', 'kept while open',
    DeployFrame.TargetNameEdit.Text);
  AssertTrue('the tab closes', FForm.CloseTab(Index));
  ChooseFromMenu('&Run', 'Deploy...');
  AssertEquals('a reopened flow starts again', 'local-copy',
    DeployFrame.TargetNameEdit.Text);
end;

procedure TMainFormFlowTabsTests.ADeployWaitsForItsPreHookOnThePollTick;
var
  Destination: string;
  Frame: TTyDeployFlowFrame;
begin
  OpenDeployProject(True);
  Destination := FRoot + 'deployed';
  StageDeployHook('0');
  ToDeployReview(Destination);
  Frame := DeployFrame;
  Press(Frame.NextButton);
  AssertEquals('the Deploy step is shown', 2, Frame.FlowSteps.StepIndex);
  AssertTrue('the flow waits for the hook', Frame.Waiting);
  AssertTrue('the gear turns', Frame.DeployGear.Active);
  AssertTrue('the step says it is deploying: ' +
    Frame.DeployStatusLabel.Caption,
    Pos('Deploying', Frame.DeployStatusLabel.Caption) = 1);
  AssertFalse('no outcome is shown yet', Frame.OutcomeAlert.Visible);
  AssertFalse('Done waits', Frame.NextButton.Enabled);
  AssertFalse('Back waits', Frame.BackButton.Enabled);
  AssertFalse('the pipeline waits for the hook',
    FileExists(Destination + PathDelim + 'example.exe'));
  PollDeployDone(Frame);
  AssertFalse('the gear stops', Frame.DeployGear.Active);
  AssertTrue('the outcome is shown', Frame.OutcomeAlert.Visible);
  AssertTrue('as a success', Frame.OutcomeAlert.AlertType = atSuccess);
  AssertTrue('the build lands after the hook',
    FileExists(Destination + PathDelim + 'example.exe'));
  AssertTrue('Done is offered', Frame.NextButton.Enabled);
end;

procedure TMainFormFlowTabsTests.AFailedPreHookIsShownInTheFlow;
var
  Destination: string;
  Frame: TTyDeployFlowFrame;
begin
  OpenDeployProject(True);
  Destination := FRoot + 'deployed';
  StageDeployHook('3');
  ToDeployReview(Destination);
  Frame := DeployFrame;
  Press(Frame.NextButton);
  PollDeployDone(Frame);
  AssertTrue('the outcome is shown', Frame.OutcomeAlert.Visible);
  AssertTrue('as an error', Frame.OutcomeAlert.AlertType = atError);
  AssertTrue('with the reason: ' + Frame.OutcomeAlert.Description,
    Pos('stage', Frame.OutcomeAlert.Description) > 0);
  AssertFalse('nothing is deployed',
    FileExists(Destination + PathDelim + 'example.exe'));
  AssertTrue('Back is offered for another try', Frame.BackButton.Enabled);
  AssertEquals('the controller raises no dialog', 0,
    FDialogs.Messages.Count);
end;

procedure TMainFormFlowTabsTests.AReopenedFlowResumesAnUnfinishedDeploy;
var
  Destination: string;
  Frame: TTyDeployFlowFrame;
begin
  OpenDeployProject(True);
  Destination := FRoot + 'deployed';
  StageDeployHook('0');
  ToDeployReview(Destination);
  Frame := DeployFrame;
  Press(Frame.NextButton);
  AssertTrue('the flow waits for the hook', Frame.Waiting);
  AssertTrue('the tab closes', FForm.CloseTab(
    FForm.EditorTabs.IndexOfFlow('deploy')));
  ChooseFromMenu('&Run', 'Deploy...');
  AssertEquals('the reopened flow shows the Deploy step', 2,
    Frame.FlowSteps.StepIndex);
  AssertTrue('and still waits', Frame.Waiting);
  AssertTrue('the gear turns', Frame.DeployGear.Active);
  AssertFalse('Done waits', Frame.NextButton.Enabled);
  PollDeployDone(Frame);
  AssertTrue('the outcome is shown', Frame.OutcomeAlert.Visible);
  AssertTrue('as a success', Frame.OutcomeAlert.AlertType = atSuccess);
  AssertTrue('the build lands after the hook',
    FileExists(Destination + PathDelim + 'example.exe'));
  AssertTrue('Done is offered', Frame.NextButton.Enabled);
end;

procedure TMainFormFlowTabsTests.DeployHasNoPanelWindow;
var
  Name: string;
  Rows: TStringArray;
begin
  for Name in ['DeployWin', 'DeployTargetEdit', 'DeployTargetButton',
    'DeployHost'] do
    AssertNull(Name + ' is gone', FindOwnedComponent(FForm, Name));
  FForm.StageShelfForTest('deploy', False);
  AssertEquals('a saved deploy page falls back to output', 'output',
    FForm.ShelfPageForTest);
  FForm.FilterCommandCenter('deploy');
  Rows := FForm.QuickPickTitlesForTest;
  AssertEquals('only the command matches', 1, Length(Rows));
  AssertEquals('and it is the Deploy command', 'Deploy...', Rows[0]);
end;


initialization
  RegisterTest(TMainFormTabKindsTests);
  RegisterTest(TMainFormFlowTabsTests);
end.
