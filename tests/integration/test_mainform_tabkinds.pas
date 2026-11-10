unit test_mainform_tabkinds;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Menus, fpcunit, testregistry,
  tyControls.TabSet, tyControls.ToolWindows, tyControls.TreeView,
  tyControls.Memo, tyControls.Button, ATSynEdit,
  tyfpcode.app.controller, tyfpcode.app.editortabs, tyfpcode.core.settings, tyfpcode.mainform,
  tyfpcode.ui.tabbody, tyfpcode.ui.sourcecontrolframe,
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
begin
  if Assigned(FForm) then
    FForm.NoteSourceSnapshot(nil);
  FreeAndNil(FForm);
  FreeAndNil(FRepository);
  AssertTrue('the test tree is removed: ' + FailedPath,
    RemoveTestTree(ExcludeTrailingPathDelimiter(FRoot),
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath));
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  inherited TearDown;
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
  FForm.FilterCommandCenter('help');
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
  for Page in ['help', 'fpdoc', 'explorer', 'merge'] do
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
  Name: string;
begin
  AssertNull('MergeWin is gone', FindOwnedComponent(FForm, 'MergeWin'));
  FForm.FilterCommandCenter('merge');
  for Name in FForm.QuickPickTitlesForTest do
    AssertTrue('no layout row opens a merge page: ' + Name,
      Pos('Merge', Name) = 0);
  FForm.StageShelfForTest('merge', False);
  AssertEquals('a saved merge page falls back to output', 'output',
    FForm.ShelfPageForTest);
end;

initialization
  RegisterTest(TMainFormTabKindsTests);
end.
