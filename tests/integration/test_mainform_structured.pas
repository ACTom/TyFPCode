unit test_mainform_structured;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, ExtCtrls, fpcunit, testregistry, ATSynEdit,
  LCLType, tyControls.TreeView, tyControls.ToolWindows, tyControls.FileSystem,
  tyControls.ShellTreeView, tyControls.GlyphButtons, tyfpcode.app.controller,
  tyfpcode.ui.explorerframe, tyfpcode.ui.searchframe, tyControls.Edit,
  tyfpcode.ui.sourcecontrolframe, tyfpcode.ui.sourcecontrolview,
  tyfpcode.core.process, tyfpcode.vcs.registry,
  tyControls.Memo, tyControls.Button, Menus, tyControls.CheckBox,
  tyControls.Popover, tyfpcode.ui.problemsframe, tyfpcode.core.treesurface,
  tyfpcode.ui.projectsframe, tyfpcode.ui.projectview, tyfpcode.vcs.snapshot,
  tyfpcode.lang.protocol, tyfpcode.core.settings, tyfpcode.mainform,
  tyControls.Accordion, tyControls.ExPanel,
  test_support, test_mainform_support, test_controller;

type
  TMainFormStructuredTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FDialogs: TFakeAppDialogs;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    function Child(const AName: string): TComponent;
    function Editor: TATSynEdit;
    function OpenLinkedUnit: string;
    procedure StopTheTick;
    procedure HoverWithCtrl(ALine, AColumn: Integer);
    function UnderlinedText: string;
    function OpenWithOutline: string;
    function TreeItem(ATree: TTyTreeView; const AText: string): TTyTreeNodeItem;
    function MakeWorkspace: string;
    function Files: TTyExplorerFrame;
    function RootChildren: string;
    procedure Press(AKey: Word; AShift: TShiftState);
    function OpenSearchProject: string;
    function Search: TTySearchFrame;
    procedure SearchFor(const ANeedle: string);
    function HitsUnder(const AFileName: string): Integer;
    function HitItem(const APrefix: string): TTyTreeNodeItem;
    function RunGit(const ADirectory: string;
      const AArguments: array of string): string;
    function MakeRepository: string;
    function Changes: TTySourceControlFrame;
    function GroupItem(const AGroup, AFile: string): TTyTreeNodeItem;
    procedure WaitForGroup(const AGroup, AFile: string);
    procedure StageFromTheMenu(const AFile: string);
    function Problems: TTyProblemsFrame;
    function ProblemsShown: string;
    procedure StageTwoProblemFiles(out AFirst, ASecond: string);
    function WriteGroupProject(const AFolder: string): string;
    function OpenTwoProjectGroup: string;
    function Projects: TTyProjectsFrame;
    function ProjectNode(const APrefix: string): TTyTreeNodeItem;
    function ProjectEmphasised(const APrefix: string): Boolean;
    function ActivityBar: TTyToolWindowBar;
    procedure ShowWithAPlainUnit;
    function StripPoint(AWindow: TTyCustomToolWindow): TPoint;
    procedure ClickBarAt(const APoint: TPoint);
    procedure SendKeyToBar(AKey: Word);
    procedure RunCommand(const AId: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OutlineIsATree;
    procedure DoubleClickingAnOutlineNodeMovesTheCaret;
    procedure APollKeepsTheOutlineSelection;
    procedure ExplorerShowsTheWorkspaceFolder;
    procedure VersionControlFoldersAreHidden;
    procedure OpeningFromExplorerPinsTheTab;
    procedure CtrlShiftEShowsExplorer;
    procedure ExplorerWithoutAFolderShowsNoDrives;
    procedure ExplorerHasARefreshAction;
    procedure TheRefreshActionShowsOnTheHeaderBandUnderAHover;
    procedure ExplorerHoldsFoldersAndOutlineAsSections;
    procedure RevealingTheOutlineExpandsItsSection;
    procedure TheOutlineSectionHeaderTakesTheKeyboard;
    procedure TheOutlineCommandRevealsItsSection;
    procedure TheGearOpensSettingsAndTheCommandCenter;
    procedure TheActivityBarTakesTheKeyboard;
    procedure CtrlShiftEExpandsCollapsedFolders;
    procedure AClickOnAStripIconFocusesItsWindow;
    procedure AClickOnAnyStripIconLeavesTheStrip;
    procedure AClickThatCollapsesTheSideBarReturnsToTheEditor;
    procedure EnterOnAStripIconKeepsTheFocusOnTheStrip;
    procedure EscapeFromACommandCenterOpenedByTheGearReturnsToTheEditor;
    procedure EnterOnTheGearOpensItsMenu;
    procedure FocusActivityBarFromTheEditor;
    procedure FocusActivityBarFromExplorerAfterASwitch;
    procedure SearchIsATreeWithOptions;
    procedure EnterInTheQuerySearches;
    procedure ASearchAnswersWithoutTheTick;
    procedure TheCaseButtonNarrowsTheSearch;
    procedure ActivatingAHitNavigates;
    procedure AHitPastTheEndOfAnEditedDocumentStillLands;
    procedure CtrlShiftFFocusesTheQuery;
    procedure SourceControlIsOnTheLeft;
    procedure StagingFromTheMenuMovesTheFile;
    procedure UnstagingFromTheMenuMovesItBack;
    procedure CommitCommitsWhatIsStaged;
    procedure CtrlShiftGShowsSourceControl;
    procedure ProblemsIsATreeWithFilters;
    procedure RowActivationStillNavigates;
    procedure CtrlOverAnIdentifierUnderlinesIt;
    procedure ReleasingCtrlTakesTheUnderlineAway;
    procedure CtrlClickMovesTheCaretInsteadOfAddingOne;
    procedure CtrlClickGoesToTheDefinition;
    procedure ADefinitionArrivesWithoutTheTick;
    procedure AnIdlePollLeavesTheProblemsUngrouped;
    procedure DoubleClickingAProblemNavigates;
    procedure TheChevronCollapsesTheModelGroup;
    procedure ThePopoverFiltersErrors;
    procedure TheFilterBoxNarrowsByText;
    procedure ProjectsIsATree;
    procedure TheMenuActivatesAProject;
    procedure TheMenuSetsTheStartup;
    procedure TheMenuOffersWhatAppliesToTheNode;
    procedure DoubleClickingAFileOpensIt;
    procedure BuildAllIsOnTheCaptionRow;
    procedure ANewUntrackedFileAppears;
    procedure OpenOnAPackageOpensItsFile;
    procedure ALoneProjectBesideAGroupIsShown;
  end;

implementation

uses
  Types, Forms, Windows, Graphics, tyControls.Menu, tyfpcode.app.quickpick,
  ATStringProc, ATSynEdit_LineParts;

const
  StructuredTreeRemovalDeadlineMs = QWord(30000);

function TMainFormStructuredTests.ActivityBar: TTyToolWindowBar;
begin
  Result := Child('LeftBar') as TTyToolWindowBar;
end;

procedure TMainFormStructuredTests.ShowWithAPlainUnit;
var
  Path: string;
begin
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  Path := FRoot + 'plain.pas';
  WriteTestFile(Path, 'unit plain;'#13#10'interface'#13#10'implementation'#13#10 +
    'end.'#13#10);
  AssertTrue('the plain unit opens', FForm.OpenDocument(Path));
  FForm.Poll;
  Application.ProcessMessages;
  ActivityBar.ActiveWindow := Child('FilesWin') as TTyToolWindow;
  ActivityBar.Collapsed := False;
  Application.ProcessMessages;
  Editor.SetFocus;
  Application.ProcessMessages;
  AssertTrue('the editor holds the focus', Editor.Focused);
end;

function TMainFormStructuredTests.StripPoint(
  AWindow: TTyCustomToolWindow): TPoint;
var
  X, Y: Integer;
begin
  for Y := 0 to ActivityBar.ClientHeight - 1 do
    for X := 0 to 60 do
      if ActivityBar.WindowAtPos(X, Y) = AWindow then
        Exit(Types.Point(X + 4, Y + 4));
  Fail('no strip icon shows ' + AWindow.Name);
end;

procedure TMainFormStructuredTests.ClickBarAt(const APoint: TPoint);
var
  ScreenPoint: TPoint;
  Position: LPARAM;
begin
  ScreenPoint := ActivityBar.ClientToScreen(APoint);
  SetCursorPos(ScreenPoint.X, ScreenPoint.Y);
  Position := MakeLParam(Word(APoint.X), Word(APoint.Y));
  Windows.SendMessage(ActivityBar.Handle, WM_LBUTTONDOWN, MK_LBUTTON, Position);
  Windows.SendMessage(ActivityBar.Handle, WM_LBUTTONUP, 0, Position);
  Application.ProcessMessages;
end;

procedure TMainFormStructuredTests.SendKeyToBar(AKey: Word);
begin
  Windows.SendMessage(ActivityBar.Handle, WM_KEYDOWN, AKey, 0);
  Windows.SendMessage(ActivityBar.Handle, WM_KEYUP, AKey, LPARAM($C0000000));
  Application.ProcessMessages;
end;

procedure TMainFormStructuredTests.RunCommand(const AId: string);
begin
  FForm.FilterCommandCenter(AId);
  FForm.InvokeQuickPickItemForTest(AId);
  Application.ProcessMessages;
end;

procedure TMainFormStructuredTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-structured-'));
  FForm := TQueuedTerminalMainForm.Create(nil);
  FDialogs := TFakeAppDialogs.Create;
  FForm.SetDialogsForTest(FDialogs);
  FDialogs.UnsavedChoice := tucDiscard;
  while FForm.Controller.Documents.Count > 0 do
    AssertTrue('a restored document closes',
      FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1));
  FForm.RefreshDocumentStrip;
end;

procedure TMainFormStructuredTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FreeAndNil(FForm);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  if FRoot <> '' then
  begin
    Removed := RemoveTestTree(FRoot,
      GetTickCount64 + StructuredTreeRemovalDeadlineMs, FailedPath);
    FRoot := '';
    AssertTrue('the structured views test tree is removed: ' + FailedPath,
      Removed);
  end;
  inherited TearDown;
end;

function TMainFormStructuredTests.Child(const AName: string): TComponent;
begin
  Result := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench holds ' + AName, Result);
end;

function TMainFormStructuredTests.Editor: TATSynEdit;
begin
  Result := Child('CodeEditor') as TATSynEdit;
end;

function TMainFormStructuredTests.OpenLinkedUnit: string;
begin
  Result := FRoot + 'linked.pas';
  WriteTestFile(Result, 'unit linked;'#13#10'interface'#13#10 +
    'procedure Target;'#13#10'implementation'#13#10 +
    'procedure Target;'#13#10'begin'#13#10'end;'#13#10 +
    'procedure Caller;'#13#10'begin'#13#10'  Target;'#13#10'end;'#13#10 +
    'end.'#13#10);
  AssertTrue('the unit opens', FForm.OpenDocument(Result));
  FForm.Show;
  FForm.Poll;
end;

procedure TMainFormStructuredTests.HoverWithCtrl(ALine, AColumn: Integer);
var
  Spot: TATPoint;
begin
  Spot := Editor.CaretPosToClientPos(Types.Point(AColumn, ALine));
  AssertTrue('the editor moves the mouse to the window',
    Assigned(Editor.OnMouseMove));
  Editor.OnMouseMove(Editor, [ssCtrl], Spot.X + 2, Spot.Y + 2);
end;

function TMainFormStructuredTests.UnderlinedText: string;
var
  Index: Integer;
  Line: string;
begin
  Result := '';
  for Index := 0 to Editor.Attribs.Count - 1 do
    if Editor.Attribs[Index].LinePart.BorderDown = TATLineStyle.Solid then
    begin
      Line := Editor.Strings.Lines[Editor.Attribs[Index].PosY];
      Result := Result + Copy(Line, Editor.Attribs[Index].PosX + 1,
        Editor.Attribs[Index].SelX);
    end;
end;

function SharedProjectFolder(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-structured-' + AName + PathDelim;
  ForceDirectories(Result);
end;

function TMainFormStructuredTests.OpenWithOutline: string;
var
  Items: TTyLangItems;
  Text, Folder: string;
  Line: Integer;
begin
  Text := '';
  for Line := 1 to 30 do
    Text := Text + 'line' + IntToStr(Line) + #13#10;
  Result := FRoot + 'outlined.pas';
  WriteTestFile(Result, Text);
  Folder := SharedProjectFolder('outline');
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Folder + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Folder + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), Folder + 'helper.pas');
  AssertTrue('a project opens, so language features are available',
    FForm.OpenDocument(Folder + 'build_modes.lpi'));
  AssertTrue('the unit opens', FForm.OpenDocument(Result));
  Items := nil;
  SetLength(Items, 2);
  Items[0] := Default(TTyLangItem);
  Items[0].Text := 'TOutlined';
  Items[0].Detail := 'Type';
  Items[0].Line := 2;
  Items[0].Column := 1;
  Items[1] := Default(TTyLangItem);
  Items[1].Text := 'Poll';
  Items[1].Detail := 'Procedure';
  Items[1].Line := 4;
  Items[1].Column := 3;
  Items[1].Depth := 1;
  FForm.Controller.SetOutlineForTest(FForm.Controller.Document.Path,
    FForm.Controller.Document.Version, Items);
  FForm.Poll;
end;

function TMainFormStructuredTests.TreeItem(ATree: TTyTreeView;
  const AText: string): TTyTreeNodeItem;
var
  Index: Integer;
begin
  for Index := 0 to ATree.Items.Count - 1 do
    if ATree.Items[Index].Text = AText then
      Exit(ATree.Items[Index]);
  Result := nil;
  Fail('the tree ' + ATree.Name + ' shows ' + AText);
end;

function TMainFormStructuredTests.MakeWorkspace: string;
begin
  Result := FRoot + 'ws' + PathDelim;
  ForceDirectories(Result);
  WriteTestFile(Result + 'a.pas', 'unit a;'#13#10'end.'#13#10);
  ForceDirectories(Result + 'sub');
  WriteTestFile(Result + 'sub' + PathDelim + 'b.pas',
    'unit b;'#13#10'end.'#13#10);
  ForceDirectories(Result + '.git');
  WriteTestFile(Result + '.git' + PathDelim + 'config', '[core]'#13#10);
  AssertTrue('a file in the folder opens',
    FForm.OpenDocument(Result + 'a.pas'));
  FForm.Poll;
end;

function TMainFormStructuredTests.Files: TTyExplorerFrame;
begin
  Result := Child('FilesFrame') as TTyExplorerFrame;
end;

function TMainFormStructuredTests.RootChildren: string;
var
  Tree: TTyShellTreeView;
  Node: PTyTreeNode;
begin
  Tree := Files.FilesTree;
  Result := '';
  Node := Tree.GetFirstChild(Tree.GetFirst);
  while Node <> nil do
  begin
    Result := Result + Tree.NodeText[Node] + '|';
    Node := Tree.GetNextSibling(Node);
  end;
end;

procedure TMainFormStructuredTests.Press(AKey: Word; AShift: TShiftState);
var
  Key: Word;
begin
  Key := AKey;
  FForm.OnKeyDown(FForm, Key, AShift);
  AssertEquals('the shortcut is consumed', 0, Key);
end;

function TMainFormStructuredTests.OpenSearchProject: string;
var
  Folder: string;
begin
  Folder := FRoot + 'proj' + PathDelim;
  ForceDirectories(Folder);
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Folder + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Folder + 'build_modes.lpr');
  WriteTestFile(Folder + 'helper.pas', 'unit helper;'#13#10'interface'#13#10 +
    'const'#13#10'  Foo = 1;'#13#10'  Bar = foo;'#13#10'implementation'#13#10 +
    'end.'#13#10);
  AssertTrue('the search project opens',
    FForm.OpenDocument(Folder + 'build_modes.lpi'));
  Result := Folder + 'helper.pas';
end;

function TMainFormStructuredTests.Search: TTySearchFrame;
begin
  Result := Child('SearchFrame') as TTySearchFrame;
end;

procedure TMainFormStructuredTests.SearchFor(const ANeedle: string);
var
  Deadline: QWord;
  Key: Word;
begin
  Search.QueryEdit.Text := ANeedle;
  AssertTrue('the query answers keys', Assigned(Search.QueryEdit.OnKeyDown));
  Key := VK_RETURN;
  Search.QueryEdit.OnKeyDown(Search.QueryEdit, Key, []);
  AssertEquals('Enter is taken by the query', 0, Key);
  AssertTrue('the window goes on while the files are read',
    FForm.Controller.SearchPending);
  Deadline := GetTickCount64 + 60000;
  while FForm.Controller.SearchPending and (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(1);
  end;
  AssertFalse('the search answers', FForm.Controller.SearchPending);
end;

function TMainFormStructuredTests.HitsUnder(const AFileName: string): Integer;
var
  Tree: TTyTreeView;
  Index: Integer;
begin
  Tree := Search.ResultsTree;
  Result := 0;
  for Index := 0 to Tree.Items.Count - 1 do
    if (Tree.Items[Index].Parent = nil) and
      (Pos(AFileName, Tree.Items[Index].Text) = 1) then
      Exit(Tree.Items[Index].Count);
end;

function TMainFormStructuredTests.HitItem(const APrefix: string): TTyTreeNodeItem;
var
  Tree: TTyTreeView;
  Index: Integer;
begin
  Tree := Search.ResultsTree;
  for Index := 0 to Tree.Items.Count - 1 do
    if (Tree.Items[Index].Parent <> nil) and
      (Pos(APrefix, Tree.Items[Index].Text) = 1) then
      Exit(Tree.Items[Index]);
  Result := nil;
  Fail('a hit starts with ' + APrefix);
end;

function TMainFormStructuredTests.RunGit(const ADirectory: string;
  const AArguments: array of string): string;
var
  Deadline: QWord;
  Full: TProcessArguments;
  I: Integer;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  SetLength(Full, Length(AArguments) + 2);
  Full[0] := '-c';
  Full[1] := 'core.autocrlf=false';
  for I := 0 to High(AArguments) do
    Full[2 + I] := AArguments[I];
  Spec.Executable := FileSearch(GitDefaultExecutable,
    SysUtils.GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the source control tests',
    Spec.Executable <> '');
  Spec.Arguments := Full;
  Spec.WorkingDirectory := ADirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(Spec);
    Deadline := GetTickCount64 + QWord(60000);
    while Session.Running do
    begin
      Session.Poll;
      if Session.Running then
      begin
        if GetTickCount64 >= Deadline then
          Fail('git timed out in ' + ADirectory);
        Sleep(5);
      end;
    end;
    Session.Poll;
    AssertEquals('git succeeds in ' + ADirectory, 0, Session.ExitCode);
    Result := Trim(string(Session.StdOutText));
  finally
    Session.Free;
  end;
end;

function TMainFormStructuredTests.MakeRepository: string;
begin
  Result := FRoot + 'repo' + PathDelim;
  ForceDirectories(Result);
  WriteTestFile(Result + 'a.txt', 'one'#10);
  WriteTestFile(Result + 'b.txt', 'two'#10);
  RunGit(Result, ['init', '-b', 'main']);
  RunGit(Result, ['config', 'user.email', 'tyfpcode@example.invalid']);
  RunGit(Result, ['config', 'user.name', 'TyFPCode Fixture']);
  RunGit(Result, ['config', 'commit.gpgsign', 'false']);
  RunGit(Result, ['config', 'core.autocrlf', 'false']);
  RunGit(Result, ['add', '-A']);
  RunGit(Result, ['commit', '-m', 'baseline']);
  WriteTestFile(Result + 'a.txt', 'one changed'#10);
  WriteTestFile(Result + 'c.txt', 'new'#10);
  AssertTrue('a file in the repository opens',
    FForm.OpenDocument(Result + 'b.txt'));
end;

function TMainFormStructuredTests.Changes: TTySourceControlFrame;
begin
  Result := Child('SourceControlFrame') as TTySourceControlFrame;
end;

function TMainFormStructuredTests.GroupItem(const AGroup,
  AFile: string): TTyTreeNodeItem;
var
  Tree: TTyTreeView;
  Index, Entry: Integer;
begin
  Result := nil;
  Tree := Changes.ChangesTree;
  for Index := 0 to Tree.Items.Count - 1 do
    if (Tree.Items[Index].Parent = nil) and
      (Tree.Items[Index].Text = AGroup) then
      for Entry := 0 to Tree.Items[Index].Count - 1 do
        if Pos(AFile + '  ', Tree.Items[Index].Items(Entry).Text) = 1 then
          Exit(Tree.Items[Index].Items(Entry));
end;

procedure TMainFormStructuredTests.WaitForGroup(const AGroup, AFile: string);
var
  Deadline: QWord;

  function ChangesText: string;
  var
    Index: Integer;
  begin
    Result := '';
    for Index := 0 to Changes.ChangesTree.Items.Count - 1 do
      Result := Result + Changes.ChangesTree.Items[Index].Text + '|';
  end;

begin
  Deadline := GetTickCount64 + 60000;
  while (GroupItem(AGroup, AFile) = nil) and (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(20);
  end;
  AssertNotNull(AFile + ' shows under ' + AGroup + ': ' + ChangesText,
    GroupItem(AGroup, AFile));
end;

procedure TMainFormStructuredTests.StageFromTheMenu(const AFile: string);
var
  Item: TTyTreeNodeItem;
begin
  WaitForGroup(SourceControlGroupChanges, AFile);
  Item := GroupItem(SourceControlGroupChanges, AFile);
  Changes.ChangesTree.Selected := Item.Node;
  Changes.ChangesMenu.OnPopup(Changes.ChangesMenu);
  AssertTrue('an unstaged file offers Stage', Changes.StageItem.Visible);
  AssertFalse('and not Unstage', Changes.UnstageItem.Visible);
  Changes.StageItem.Click;
end;

function TMainFormStructuredTests.Problems: TTyProblemsFrame;
begin
  Result := Child('ProblemsFrame') as TTyProblemsFrame;
end;

function TMainFormStructuredTests.ProblemsShown: string;
var
  Entry, Header: PTyTreeNode;
  Tree: TTyTreeView;
begin
  Tree := Problems.ProblemsTree;
  Result := '';
  Header := Tree.GetFirstChild(nil);
  while Header <> nil do
  begin
    Result := Result + Tree.NodeText[Header] + '|';
    Entry := nil;
    if Tree.Expanded[Header] then
      Entry := Tree.GetFirstChild(Header);
    while Entry <> nil do
    begin
      Result := Result + Tree.NodeText[Entry] + '|';
      Entry := Tree.GetNextSibling(Entry);
    end;
    Header := Tree.GetNextSibling(Header);
  end;
end;

procedure TMainFormStructuredTests.StageTwoProblemFiles(out AFirst,
  ASecond: string);
begin
  AFirst := FRoot + 'probalpha.pas';
  ASecond := FRoot + 'probbeta.pas';
  WriteTestFile(AFirst,
    'unit probalpha;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  WriteTestFile(ASecond,
    'unit probbeta;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(AFirst));
  FForm.StageOutputLineForTest('Free Pascal Compiler version 3.2.2');
  FForm.StageOutputLineForTest('probalpha.pas(2,1) Error: First failure');
  FForm.StageOutputLineForTest('probbeta.pas(3,4) Warning: Second warning');
end;

function TMainFormStructuredTests.WriteGroupProject(const AFolder: string): string;
begin
  ForceDirectories(FRoot + AFolder);
  Result := FRoot + AFolder + PathDelim + AFolder + '.lpi';
  WriteTestFile(Result, '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/><General><Title Value="' +
    AFolder + '"/></General><BuildModes Count="1"><Item1 Name="Default" ' +
    'Default="True"/></BuildModes><Units Count="1"><Unit0><Filename Value="' +
    AFolder + '.lpr"/><IsPartOfProject Value="True"/></Unit0></Units>' +
    '</ProjectOptions></CONFIG>'#10);
  WriteTestFile(FRoot + AFolder + PathDelim + AFolder + '.lpr',
    'program ' + AFolder + ';'#10'begin'#10'end.'#10);
end;

function TMainFormStructuredTests.OpenTwoProjectGroup: string;
begin
  WriteGroupProject('app');
  WriteGroupProject('tool');
  ForceDirectories(FRoot + 'lib');
  CopyTestFile(LpkFixturePath('minimal.lpk'), FRoot + 'lib' + PathDelim +
    'minimal.lpk');
  CopyTestFile(LpkFixturePath('unitone.pas'), FRoot + 'lib' + PathDelim +
    'unitone.pas');
  Result := FRoot + 'work.lpg';
  WriteTestFile(Result, '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectGroup FileVersion="2"><Targets>' +
    '<Target FileName="app' + PathDelim + 'app.lpi"/>' +
    '<Target FileName="tool' + PathDelim + 'tool.lpi"/>' +
    '<Target FileName="lib' + PathDelim + 'minimal.lpk"/>' +
    '<Target FileName="gone.lpi"/>' +
    '</Targets></ProjectGroup></CONFIG>'#10);
  AssertTrue('the group opens', FForm.OpenDocument(Result));
  FForm.Poll;
end;

function TMainFormStructuredTests.Projects: TTyProjectsFrame;
begin
  Result := Child('ProjectsFrame') as TTyProjectsFrame;
end;

function TMainFormStructuredTests.ProjectNode(const APrefix: string): TTyTreeNodeItem;
var
  Tree: TTyTreeView;
  Index: Integer;
begin
  Tree := Projects.ProjectsTree;
  for Index := 0 to Tree.Items.Count - 1 do
    if Pos(APrefix, Tree.Items[Index].Text) = 1 then
      Exit(Tree.Items[Index]);
  Result := nil;
  Fail('the Projects tree shows ' + APrefix);
end;

function TMainFormStructuredTests.ProjectEmphasised(
  const APrefix: string): Boolean;
begin
  Result := Projects.Surface.NodeEmphasised(
    Projects.Surface.NodeOf(ProjectNode(APrefix).Node));
end;

procedure TMainFormStructuredTests.OutlineIsATree;
var
  Tree: TComponent;
begin
  Tree := Child('OutlineTree');
  AssertTrue('the outline is a TyControls tree', Tree is TTyTreeView);
  AssertTrue('it lives in Explorer''s Outline section',
    LivesInside(Tree, Child('OutlineSection')));
  AssertNull('no outline memo is left', FindOwnedComponent(FForm, 'OutlineMemo'));
end;

procedure TMainFormStructuredTests.DoubleClickingAnOutlineNodeMovesTheCaret;
var
  Tree: TTyTreeView;
  Item: TTyTreeNodeItem;
begin
  OpenWithOutline;
  Tree := Child('OutlineTree') as TTyTreeView;
  AssertTrue('the outline is reached through Explorer''s Outline section',
    LivesInside(Tree, Child('OutlineSection')) and
    LivesInside(Child('OutlineSection'), Child('FilesWin')));
  Item := TreeItem(Tree, 'Poll');
  AssertTrue('the method sits under its class',
    (Item.Parent <> nil) and (Item.Parent.Text = 'TOutlined'));
  Tree.Selected := Item.Node;
  AssertTrue('the tree answers double-clicks', Assigned(Tree.OnNodeDblClick));
  Tree.OnNodeDblClick(Tree, Item.Node);
  AssertEquals('the caret moves to the method''s line', 3,
    Editor.Carets[0].PosY);
end;

procedure TMainFormStructuredTests.APollKeepsTheOutlineSelection;
var
  Tree: TTyTreeView;
  Item: TTyTreeNodeItem;
begin
  OpenWithOutline;
  Tree := Child('OutlineTree') as TTyTreeView;
  Item := TreeItem(Tree, 'Poll');
  Tree.Selected := Item.Node;
  FForm.Poll;
  FForm.Poll;
  AssertTrue('an unchanged outline is not rebuilt under the selection',
    (Tree.Selected <> nil) and (Tree.NodeItem[Tree.Selected] <> nil) and
    (Tree.NodeItem[Tree.Selected].Text = 'Poll'));
end;

procedure TMainFormStructuredTests.ExplorerShowsTheWorkspaceFolder;
var
  Folder: string;
  Win: TTyToolWindow;
begin
  Folder := MakeWorkspace;
  Win := Child('FilesWin') as TTyToolWindow;
  AssertEquals('the window is called Explorer', 'Explorer', Win.Caption);
  AssertEquals('with the files icon', 'files', Win.ImageName);
  AssertTrue('it is on the left', Win.Parent = Child('LeftBar'));
  AssertTrue('the explorer frame lives in it', LivesInside(Files, Win));
  AssertTrue('its root is the workspace folder: ' + Files.FilesTree.Root,
    SameFileName(ExcludeTrailingPathDelimiter(Folder), Files.FilesTree.Root));
  AssertTrue('the tree is shown', Files.FilesTree.Visible);
  AssertTrue('the root lists the file: ' + RootChildren,
    Pos('a.pas|', RootChildren) > 0);
  AssertTrue('and the folder: ' + RootChildren, Pos('sub|', RootChildren) > 0);
end;

procedure TMainFormStructuredTests.VersionControlFoldersAreHidden;
const
  VersionControlFolders: array[0..2] of string = ('.git', '.svn', '.hg');
var
  Entry: TTyFsEntry;
  CanAdd: Boolean;
  Name: string;
begin
  MakeWorkspace;
  AssertTrue('the tree vetoes entries', Assigned(Files.FilesTree.OnAddItem));
  for Name in VersionControlFolders do
  begin
    Entry := Default(TTyFsEntry);
    Entry.Name := Name;
    Entry.IsDir := True;
    CanAdd := True;
    Files.FilesTree.OnAddItem(Files.FilesTree, FRoot, Entry, CanAdd);
    AssertFalse(Name + ' is refused', CanAdd);
  end;
  Entry := Default(TTyFsEntry);
  Entry.Name := 'sub';
  Entry.IsDir := True;
  CanAdd := True;
  Files.FilesTree.OnAddItem(Files.FilesTree, FRoot, Entry, CanAdd);
  AssertTrue('an ordinary folder is accepted', CanAdd);
  AssertEquals('the workspace root never lists .git: ' + RootChildren, 0,
    Pos('.git|', RootChildren));
end;

procedure TMainFormStructuredTests.OpeningFromExplorerPinsTheTab;
var
  Folder, Target: string;
  Index: Integer;
begin
  Folder := MakeWorkspace;
  Target := Folder + 'sub' + PathDelim + 'b.pas';
  AssertTrue('the file can be selected in the tree',
    Files.FilesTree.SelectPath(Target));
  Files.OpenSelectedForTest;
  FForm.Poll;
  Index := FForm.EditorTabs.IndexOfPath(Target);
  AssertTrue('opening from Explorer gives a tab', Index >= 0);
  AssertFalse('a pinned one, not a preview', FForm.EditorTabs[Index].Preview);
  AssertTrue('and its Document is active',
    SameFileName(Target, FForm.Controller.Document.Path));
end;

procedure TMainFormStructuredTests.CtrlShiftEShowsExplorer;
var
  LeftBar: TTyToolWindowBar;
begin
  LeftBar := Child('LeftBar') as TTyToolWindowBar;
  LeftBar.ActiveWindow := Child('SearchWin') as TTyToolWindow;
  LeftBar.Collapsed := True;
  Press(VK_E, [ssCtrl, ssShift]);
  AssertFalse('the side bar opens', LeftBar.Collapsed);
  AssertTrue('on Explorer', LeftBar.ActiveWindow = Child('FilesWin'));
end;

procedure TMainFormStructuredTests.ExplorerWithoutAFolderShowsNoDrives;
begin
  AssertFalse('no folder, no tree of drives', Files.FilesTree.Visible);
  AssertTrue('a hint says what to do instead',
    (Child('FilesEmptyLabel') as TControl).Visible);
end;

procedure TMainFormStructuredTests.ExplorerHasARefreshAction;
var
  Button: TComponent;
begin
  Button := Child('ExplorerRefreshButton');
  AssertTrue('the refresh action is a button', Button is TTySpeedButton);
  AssertTrue('in Explorer',
    LivesInside(Button, Child('FilesWin')));
  AssertTrue('on the Folders section''s header',
    TControl(Button).Parent = (Child('FoldersSection') as TTyExPanel).HeaderActions);
  MakeWorkspace;
  WriteTestFile(FRoot + 'ws' + PathDelim + 'c.pas', 'unit c;'#13#10'end.'#13#10);
  TTySpeedButton(Button).Click;
  AssertTrue('a refresh shows a new file: ' + RootChildren,
    Pos('c.pas|', RootChildren) > 0);
end;

procedure TMainFormStructuredTests.TheRefreshActionShowsOnTheHeaderBandUnderAHover;
var
  Folders: TTyExPanel;
  Actions: TWinControl;
  Button: TTySpeedButton;
  Band, Edge, Corner, Line, LineOverButton: TColor;
  RestBand: TColor;
  Spot: TPoint;

  procedure Sample;
  var
    Bitmap: Graphics.TBitmap;
    ButtonLeft, ButtonTop: Integer;
  begin
    Bitmap := Graphics.TBitmap.Create;
    try
      Bitmap.SetSize(Folders.Width, Actions.Top + Actions.Height);
      Folders.PaintTo(Bitmap.Canvas, 0, 0);
      ButtonLeft := Actions.Left + Button.Left;
      ButtonTop := Actions.Top + Button.Top;
      Band := Bitmap.Canvas.Pixels[Spot.X, Spot.Y];
      Edge := Bitmap.Canvas.Pixels[ButtonLeft + 1,
        ButtonTop + Button.Height div 2];
      Corner := Bitmap.Canvas.Pixels[ButtonLeft, ButtonTop];
      Line := Bitmap.Canvas.Pixels[Spot.X, 0];
      LineOverButton := Bitmap.Canvas.Pixels[
        ButtonLeft + Button.Width div 2, 0];
    finally
      Bitmap.Free;
    end;
  end;

begin
  ShowWithAPlainUnit;
  Folders := Child('FoldersSection') as TTyExPanel;
  Actions := Folders.HeaderActions;
  Button := Child('ExplorerRefreshButton') as TTySpeedButton;
  AssertEquals('the refresh action is a ghost button', 'ghost',
    Button.StyleClass);
  AssertEquals('at rest the action area takes no room', 0, Actions.Width);
  Spot := Types.Point(Folders.Width div 2, Actions.Top + Actions.Height div 2);
  Sample;
  RestBand := Band;
  Windows.SendMessage(Folders.Handle, WM_MOUSEMOVE, 0,
    MakeLParam(Word(Spot.X), Word(Spot.Y)));
  AssertTrue('the header takes the pointer as a hover', Folders.HeaderHot);
  AssertTrue('the action area shows under a hover', Actions.Width > 0);
  AssertTrue('the button starts below the band''s top line', Button.Top >= 1);
  AssertTrue('and ends inside the band',
    Button.Top + Button.Height <= Actions.Height);
  Spot := Types.Point(Actions.Left - 8, Actions.Top + Actions.Height div 2);
  Sample;
  AssertTrue('a hover tints the band', RestBand <> Band);
  AssertEquals('under a hover the button''s edge has the band''s colour',
    IntToHex(Band, 6), IntToHex(Edge, 6));
  AssertEquals('under a hover the button''s corner has the band''s colour',
    IntToHex(Band, 6), IntToHex(Corner, 6));
  AssertEquals('the band''s top line runs on over the button',
    IntToHex(Line, 6), IntToHex(LineOverButton, 6));
end;

procedure TMainFormStructuredTests.ExplorerHoldsFoldersAndOutlineAsSections;
var
  Sections: TTyAccordion;
  Folders, Outline: TTyExPanel;
begin
  Sections := Child('Sections') as TTyAccordion;
  AssertTrue('the sections fill Explorer',
    LivesInside(Sections, Child('FilesWin')));
  Folders := Child('FoldersSection') as TTyExPanel;
  Outline := Child('OutlineSection') as TTyExPanel;
  AssertEquals('three sections', 3, Sections.SectionCount);
  AssertTrue('Folders comes first', Sections.Section(0) = Folders);
  AssertTrue('Outline below it', Sections.Section(1) = Outline);
  AssertTrue('Bookmarks last',
    Sections.Section(2) = (Child('BookmarksSection') as TTyExPanel));
  AssertEquals('the Folders caption', 'Folders', Folders.Caption);
  AssertEquals('the Outline caption', 'Outline', Outline.Caption);
  AssertEquals('Folders is drawn as a section', 'embedded',
    Folders.StyleClass);
  AssertEquals('Outline is drawn as a section', 'embedded',
    Outline.StyleClass);
  AssertTrue('the Folders header is a tab stop', Folders.TabStop);
  AssertTrue('the Outline header is a tab stop', Outline.TabStop);
  AssertTrue('the Folders actions show under a hover or the focus',
    Folders.ActionsVisibility = eavHoverOrFocus);
  AssertFalse('Folders starts expanded', Folders.Collapsed);
  AssertFalse('Outline starts expanded', Outline.Collapsed);
  AssertTrue('the files frame is the Folders body',
    LivesInside(Files, Folders));
  AssertTrue('the outline tree is the Outline body',
    LivesInside(Child('OutlineTree'), Outline));
  AssertNull('the Outline tool window is gone',
    FindOwnedComponent(FForm, 'OutlineWin'));
end;

procedure TMainFormStructuredTests.RevealingTheOutlineExpandsItsSection;
var
  LeftBar: TTyToolWindowBar;
  Outline: TTyExPanel;
begin
  LeftBar := Child('LeftBar') as TTyToolWindowBar;
  Outline := Child('OutlineSection') as TTyExPanel;
  Outline.Collapsed := True;
  LeftBar.ActiveWindow := Child('SearchWin') as TTyToolWindow;
  LeftBar.Collapsed := True;
  FForm.RevealOutline;
  AssertFalse('the side bar opens', LeftBar.Collapsed);
  AssertTrue('on Explorer', LeftBar.ActiveWindow = Child('FilesWin'));
  AssertFalse('with the Outline section expanded', Outline.Collapsed);
end;

procedure TMainFormStructuredTests.TheOutlineSectionHeaderTakesTheKeyboard;
var
  Folders, Outline: TTyExPanel;

  procedure SendKey(AControl: TWinControl; AKey: Word);
  begin
    Windows.SendMessage(AControl.Handle, WM_KEYDOWN, AKey, 0);
    Windows.SendMessage(AControl.Handle, WM_KEYUP, AKey, LPARAM($C0000000));
    Application.ProcessMessages;
  end;

begin
  Folders := Child('FoldersSection') as TTyExPanel;
  Outline := Child('OutlineSection') as TTyExPanel;
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  Press(VK_E, [ssCtrl, ssShift]);
  Application.ProcessMessages;
  AssertTrue('the Folders header can take the focus', Folders.CanSetFocus);
  Folders.SetFocus;
  Application.ProcessMessages;
  AssertTrue('the Folders header holds the focus', Folders.Focused);
  SendKey(Folders, VK_TAB);
  AssertTrue('Tab reaches the Outline header', Outline.Focused);
  SendKey(Outline, VK_UP);
  AssertTrue('Up moves the focus to the Folders header', Folders.Focused);
  SendKey(Folders, VK_DOWN);
  AssertTrue('Down moves it back to the Outline header', Outline.Focused);
  SendKey(Outline, VK_SPACE);
  AssertTrue('Space collapses the Outline section', Outline.Collapsed);
  AssertTrue('the Outline header keeps the focus', Outline.Focused);
  SendKey(Outline, VK_SPACE);
  AssertFalse('Space again expands it', Outline.Collapsed);
end;

procedure TMainFormStructuredTests.TheOutlineCommandRevealsItsSection;
var
  LeftBar: TTyToolWindowBar;
  Outline: TTyExPanel;
begin
  LeftBar := Child('LeftBar') as TTyToolWindowBar;
  Outline := Child('OutlineSection') as TTyExPanel;
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  Outline.Collapsed := True;
  LeftBar.ActiveWindow := Child('SearchWin') as TTyToolWindow;
  LeftBar.Collapsed := True;
  FForm.FilterCommandCenter('workbench.outline');
  FForm.InvokeQuickPickItemForTest('workbench.outline');
  Application.ProcessMessages;
  AssertFalse('the side bar opens', LeftBar.Collapsed);
  AssertTrue('on Explorer', LeftBar.ActiveWindow = Child('FilesWin'));
  AssertFalse('with the Outline section expanded', Outline.Collapsed);
  AssertTrue('and the focus in the outline tree',
    (Child('OutlineTree') as TWinControl).Focused);
end;

procedure TMainFormStructuredTests.TheGearOpensSettingsAndTheCommandCenter;
var
  LeftBar: TTyToolWindowBar;
  Gear: TTyToolWindowCommand;
  Menu: TComponent;
  CenterItem, SettingsItem: TMenuItem;
begin
  LeftBar := Child('LeftBar') as TTyToolWindowBar;
  AssertTrue('the activity bar holds a command item',
    LeftBar.Commands.Count > 0);
  Gear := LeftBar.Commands[LeftBar.Commands.Count - 1];
  AssertEquals('the gear draws the settings glyph', 'settings',
    Gear.ImageName);
  AssertTrue('the settings glyph resolves', Gear.ResolvedImageIndex >= 0);
  AssertEquals('the gear is called Manage', 'Manage', Gear.Caption);
  AssertEquals('and says so in its hint', 'Manage', Gear.HintText);
  Menu := Child('ManageMenu');
  AssertTrue('the manage menu is a TyControls menu', Menu is TTyPopupMenu);
  AssertTrue('the gear drops the manage menu', Gear.DropDownMenu = Menu);
  AssertEquals('the manage menu holds two entries', 2,
    TTyPopupMenu(Menu).Items.Count);
  CenterItem := TTyPopupMenu(Menu).Items[0];
  SettingsItem := TTyPopupMenu(Menu).Items[1];
  AssertEquals('the first entry', 'Command Center', CenterItem.Caption);
  AssertEquals('the second entry', 'Settings', SettingsItem.Caption);
  SettingsItem.Click;
  AssertTrue('the settings are open', Assigned(FForm.SettingsFrame) and
    GetParentForm(FForm.SettingsFrame).Visible);
  AssertFalse('no quick pick yet', FForm.QuickPickShowing);
  CenterItem.Click;
  AssertTrue('Command Center shows the quick pick', FForm.QuickPickShowing);
  AssertTrue('listing the commands',
    FForm.QuickPickListForTest = qplCommands);
end;

procedure TMainFormStructuredTests.TheActivityBarTakesTheKeyboard;
var
  LeftBar: TTyToolWindowBar;
  Folders: TTyExPanel;
  Gear: TTyToolWindowCommand;
  Stops: TTyToolWindowStripStops;
  Stop: TTyToolWindowStripStop;
  Target: TTyCustomToolWindow;
  Center: TWinControl;
  I: Integer;

  procedure SendKey(AKey: Word);
  begin
    Windows.SendMessage(LeftBar.Handle, WM_KEYDOWN, AKey, 0);
    Windows.SendMessage(LeftBar.Handle, WM_KEYUP, AKey, LPARAM($C0000000));
    Application.ProcessMessages;
  end;

  function SameStop(const A, B: TTyToolWindowStripStop): Boolean;
  begin
    Result := (A.Kind = B.Kind) and (A.Window = B.Window) and
      (A.Command = B.Command);
  end;

begin
  LeftBar := Child('LeftBar') as TTyToolWindowBar;
  Folders := Child('FoldersSection') as TTyExPanel;
  AssertTrue('the activity bar is a tab stop', LeftBar.TabStop);
  AssertTrue('it comes after the title bar in the Tab order',
    LeftBar.TabOrder > (Child('AppTitleBar') as TWinControl).TabOrder);
  AssertTrue('and before the editor',
    LeftBar.TabOrder < (Child('EditorHost') as TWinControl).TabOrder);
  AssertTrue('the activity bar holds a command item',
    LeftBar.Commands.Count > 0);
  Gear := LeftBar.Commands[LeftBar.Commands.Count - 1];
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  LeftBar.ActiveWindow := Child('FilesWin') as TTyToolWindow;
  LeftBar.Collapsed := False;
  Application.ProcessMessages;
  AssertFalse('the window opens with the focus off the strip',
    LeftBar.Focused);
  Center := Child('CommandCenterButton') as TWinControl;
  Center.SetFocus;
  Application.ProcessMessages;
  Windows.SendMessage(Center.Handle, WM_KEYDOWN, VK_TAB, 0);
  Windows.SendMessage(Center.Handle, WM_KEYUP, VK_TAB, LPARAM($C0000000));
  Application.ProcessMessages;
  AssertTrue('Tab from the Command Center reaches the activity bar',
    LeftBar.Focused);
  AssertTrue('on the active window',
    LeftBar.FocusedStop.Window = LeftBar.ActiveWindow);
  SendKey(VK_TAB);
  AssertTrue('Tab goes on into the active window',
    Folders.Focused);
  LeftBar.SetFocus;
  Application.ProcessMessages;
  Stops := LeftBar.StripStops;
  AssertTrue('the strip has windows and the gear', Length(Stops) >= 3);
  for I := 0 to High(Stops) do
    AssertTrue('no window is in the overflow', Stops[I].Kind <> twskOverflow);
  SendKey(VK_HOME);
  AssertTrue('Home reaches the first stop',
    SameStop(LeftBar.FocusedStop, Stops[0]));
  for I := 1 to High(Stops) do
  begin
    SendKey(VK_DOWN);
    AssertTrue('Down reaches stop ' + IntToStr(I),
      SameStop(LeftBar.FocusedStop, Stops[I]));
  end;
  Stop := LeftBar.FocusedStop;
  AssertTrue('the last stop is the gear',
    (Stop.Kind = twskCommand) and (Stop.Command = Gear));
  SendKey(VK_DOWN);
  AssertTrue('Down stops at the gear',
    LeftBar.FocusedStop.Command = Gear);
  SendKey(VK_UP);
  AssertTrue('Up moves back off the gear',
    SameStop(LeftBar.FocusedStop, Stops[High(Stops) - 1]));
  SendKey(VK_HOME);
  SendKey(VK_DOWN);
  Stop := LeftBar.FocusedStop;
  AssertTrue('the second stop is a window', Stop.Kind = twskWindow);
  Target := Stop.Window;
  AssertTrue('another window than the active one',
    Target <> LeftBar.ActiveWindow);
  SendKey(VK_RETURN);
  AssertTrue('Enter switches to it', LeftBar.ActiveWindow = Target);
  AssertTrue('and the strip keeps the focus', LeftBar.Focused);
end;

procedure TMainFormStructuredTests.CtrlShiftEExpandsCollapsedFolders;
var
  Folders: TTyExPanel;
begin
  MakeWorkspace;
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  Folders := Child('FoldersSection') as TTyExPanel;
  Folders.Collapsed := True;
  ActivityBar.ActiveWindow := Child('SearchWin') as TTyToolWindow;
  Application.ProcessMessages;
  Press(VK_E, [ssCtrl, ssShift]);
  Application.ProcessMessages;
  AssertTrue('on Explorer', ActivityBar.ActiveWindow = Child('FilesWin'));
  AssertFalse('the Folders section expands', Folders.Collapsed);
  AssertTrue('before its tree takes the focus', Files.FilesTree.Focused);
end;

procedure TMainFormStructuredTests.AClickOnAStripIconFocusesItsWindow;
begin
  ShowWithAPlainUnit;
  ClickBarAt(StripPoint(Child('SearchWin') as TTyToolWindow));
  AssertTrue('the click switches to Search',
    ActivityBar.ActiveWindow = Child('SearchWin'));
  FForm.Poll;
  Application.ProcessMessages;
  AssertFalse('the strip lets the focus go', ActivityBar.Focused);
  AssertTrue('to the Search query', Search.QueryEdit.Focused);
end;

procedure TMainFormStructuredTests.AClickOnAnyStripIconLeavesTheStrip;
var
  Index: Integer;
  Window: TTyCustomToolWindow;
begin
  ShowWithAPlainUnit;
  AssertTrue('the strip shows several windows', ActivityBar.WindowCount > 1);
  for Index := ActivityBar.WindowCount - 1 downto 0 do
  begin
    Window := ActivityBar.Windows[Index];
    if Window = ActivityBar.ActiveWindow then
      Continue;
    Editor.SetFocus;
    Application.ProcessMessages;
    ClickBarAt(StripPoint(Window));
    AssertTrue('the click switches to ' + Window.Name,
      ActivityBar.ActiveWindow = Window);
    FForm.Poll;
    Application.ProcessMessages;
    AssertFalse('the strip lets the focus go after a click on ' + Window.Name,
      ActivityBar.Focused);
    AssertFalse('and the editor does not keep it for ' + Window.Name,
      Editor.Focused);
  end;
end;

procedure TMainFormStructuredTests.AClickThatCollapsesTheSideBarReturnsToTheEditor;
begin
  ShowWithAPlainUnit;
  ClickBarAt(StripPoint(Child('FilesWin') as TTyToolWindow));
  AssertTrue('a click on the active icon collapses the side bar',
    ActivityBar.Collapsed);
  FForm.Poll;
  Application.ProcessMessages;
  AssertFalse('the strip lets the focus go', ActivityBar.Focused);
  AssertTrue('back to the editor', Editor.Focused);
end;

procedure TMainFormStructuredTests.EnterOnAStripIconKeepsTheFocusOnTheStrip;
var
  Target: TTyCustomToolWindow;
begin
  ShowWithAPlainUnit;
  ActivityBar.SetFocus;
  Application.ProcessMessages;
  SendKeyToBar(VK_HOME);
  SendKeyToBar(VK_DOWN);
  Target := ActivityBar.FocusedStop.Window;
  AssertTrue('the second stop is another window',
    Assigned(Target) and (Target <> ActivityBar.ActiveWindow));
  SendKeyToBar(VK_RETURN);
  AssertTrue('Enter switches to it', ActivityBar.ActiveWindow = Target);
  FForm.Poll;
  Application.ProcessMessages;
  AssertTrue('the strip keeps the focus after a poll', ActivityBar.Focused);
end;

procedure TMainFormStructuredTests.EscapeFromACommandCenterOpenedByTheGearReturnsToTheEditor;
var
  Menu: TTyPopupMenu;
  Gear: TRect;
begin
  ShowWithAPlainUnit;
  Menu := Child('ManageMenu') as TTyPopupMenu;
  Gear := ActivityBar.CommandRect(ActivityBar.Commands.Count - 1);
  AssertFalse('the gear has a cell', Gear.IsEmpty);
  ClickBarAt(CenterPoint(Gear));
  AssertTrue('a click on the gear shows the manage menu',
    ActivePopupMenu = Menu);
  FForm.Poll;
  Application.ProcessMessages;
  Menu.Close;
  Menu.Items[0].Click;
  AssertTrue('the Command Center opens', FForm.QuickPickShowing);
  Windows.SendMessage((FindOwnedComponent(Child('QuickPickFrame'),
    'QueryEdit') as TWinControl).Handle, WM_KEYDOWN, VK_ESCAPE, 0);
  Application.ProcessMessages;
  AssertFalse('Escape closes it', FForm.QuickPickShowing);
  AssertTrue('and the focus returns to the editor',
    FForm.ActiveControl = Editor);
end;

procedure TMainFormStructuredTests.EnterOnTheGearOpensItsMenu;
var
  Menu: TTyPopupMenu;
begin
  ShowWithAPlainUnit;
  Menu := Child('ManageMenu') as TTyPopupMenu;
  ActivityBar.SetFocus;
  Application.ProcessMessages;
  SendKeyToBar(VK_END);
  AssertTrue('End reaches the gear',
    ActivityBar.FocusedStop.Command = ActivityBar.Commands[ActivityBar.Commands.Count - 1]);
  AssertTrue('no menu is showing yet', ActivePopupMenu = nil);
  SendKeyToBar(VK_RETURN);
  try
    AssertTrue('Enter on the gear shows the manage menu',
      ActivePopupMenu = Menu);
  finally
    Menu.Close;
    Application.ProcessMessages;
  end;
end;

procedure TMainFormStructuredTests.FocusActivityBarFromTheEditor;
begin
  ShowWithAPlainUnit;
  ActivityBar.ActiveWindow := Child('SearchWin') as TTyToolWindow;
  Editor.SetFocus;
  Application.ProcessMessages;
  RunCommand('workbench.activitybar');
  AssertTrue('the activity bar takes the focus', ActivityBar.Focused);
  AssertTrue('on the active window''s icon',
    ActivityBar.FocusedStop.Window = ActivityBar.ActiveWindow);
end;

procedure TMainFormStructuredTests.FocusActivityBarFromExplorerAfterASwitch;
var
  Folders: TTyExPanel;
begin
  ShowWithAPlainUnit;
  Folders := Child('FoldersSection') as TTyExPanel;
  ActivityBar.ActiveWindow := Child('SearchWin') as TTyToolWindow;
  Application.ProcessMessages;
  ActivityBar.SetFocus;
  Application.ProcessMessages;
  AssertTrue('the strip remembers Search',
    ActivityBar.FocusedStop.Window = Child('SearchWin'));
  ActivityBar.ActiveWindow := Child('FilesWin') as TTyToolWindow;
  Application.ProcessMessages;
  Folders.SetFocus;
  Application.ProcessMessages;
  AssertTrue('the focus is in Explorer', Folders.Focused);
  RunCommand('workbench.activitybar');
  AssertTrue('the activity bar takes the focus', ActivityBar.Focused);
  AssertTrue('on Explorer''s icon, not the remembered one',
    ActivityBar.FocusedStop.Window = Child('FilesWin'));
end;

procedure TMainFormStructuredTests.SearchIsATreeWithOptions;
begin
  AssertTrue('the query is a TyControls edit', Child('QueryEdit') is TTyEdit);
  AssertTrue('case is a toggle', Child('CaseButton') is TTySpeedButton);
  AssertTrue('whole word is a toggle', Child('WordButton') is TTySpeedButton);
  AssertTrue('results are a tree', Child('ResultsTree') is TTyTreeView);
  AssertTrue('in the Search window',
    LivesInside(Child('ResultsTree'), Child('SearchWin')));
  AssertNull('no search memo is left', FindOwnedComponent(FForm, 'SearchMemo'));
end;

procedure TMainFormStructuredTests.EnterInTheQuerySearches;
begin
  OpenSearchProject;
  SearchFor('Foo');
  AssertEquals('both spellings are found without the case option', 2,
    HitsUnder('helper.pas'));
end;

procedure TMainFormStructuredTests.StopTheTick;
begin
  (Child('PollTimer') as TTimer).Enabled := False;
end;

procedure TMainFormStructuredTests.ASearchAnswersWithoutTheTick;
var
  Deadline: QWord;
  Key: Word;
begin
  OpenSearchProject;
  StopTheTick;
  Search.QueryEdit.Text := 'Foo';
  Key := VK_RETURN;
  Search.QueryEdit.OnKeyDown(Search.QueryEdit, Key, []);
  Deadline := GetTickCount64 + 60000;
  while (HitsUnder('helper.pas') = 0) and (GetTickCount64 < Deadline) do
  begin
    Application.ProcessMessages;
    Sleep(1);
  end;
  AssertEquals('the hits show as soon as they are found', 2,
    HitsUnder('helper.pas'));
end;

procedure TMainFormStructuredTests.TheCaseButtonNarrowsTheSearch;
begin
  OpenSearchProject;
  Search.CaseButton.Down := True;
  SearchFor('Foo');
  AssertEquals('only the exact case is found', 1, HitsUnder('helper.pas'));
  Search.CaseButton.Down := False;
  Search.WordButton.Down := True;
  SearchFor('Fo');
  AssertEquals('a part of a word is not a whole word', 0,
    HitsUnder('helper.pas'));
end;

procedure TMainFormStructuredTests.ActivatingAHitNavigates;
var
  Item: TTyTreeNodeItem;
  Target: string;
  Index: Integer;
begin
  Target := OpenSearchProject;
  SearchFor('Foo');
  Item := HitItem('5:');
  Search.ResultsTree.OnNodeDblClick(Search.ResultsTree, Item.Node);
  FForm.Poll;
  AssertTrue('the hit''s file is active',
    SameFileName(Target, FForm.Controller.Document.Path));
  AssertEquals('on the hit''s line', 4, Editor.Carets[0].PosY);
  Index := FForm.EditorTabs.IndexOfPath(Target);
  AssertTrue('in a tab', Index >= 0);
  AssertTrue('a navigation opens a preview', FForm.EditorTabs[Index].Preview);
end;

procedure TMainFormStructuredTests.AHitPastTheEndOfAnEditedDocumentStillLands;
var
  Item: TTyTreeNodeItem;
  Target: string;
begin
  Target := OpenSearchProject;
  SearchFor('Foo');
  AssertTrue('the unit opens', FForm.OpenDocument(Target));
  FForm.Controller.Document.ReplaceText(
    UnicodeString('unit helper;'#13#10'interface'));
  FForm.Poll;
  Item := HitItem('5:');
  Search.ResultsTree.OnNodeDblClick(Search.ResultsTree, Item.Node);
  FForm.Poll;
  AssertEquals('the caret lands on the last line there is', 1,
    Editor.Carets[0].PosY);
end;

procedure TMainFormStructuredTests.CtrlShiftFFocusesTheQuery;
var
  LeftBar: TTyToolWindowBar;
  Target: string;
begin
  Target := OpenSearchProject;
  AssertTrue('the unit opens', FForm.OpenDocument(Target));
  FForm.Poll;
  Editor.DoCaretSingle(5, 3, 2, 3);
  LeftBar := Child('LeftBar') as TTyToolWindowBar;
  LeftBar.Collapsed := True;
  Press(VK_F, [ssCtrl, ssShift]);
  AssertFalse('the side bar opens', LeftBar.Collapsed);
  AssertTrue('on Search', LeftBar.ActiveWindow = Child('SearchWin'));
  AssertEquals('the one-line selection becomes the query', 'Foo',
    Search.QueryEdit.Text);
end;

procedure TMainFormStructuredTests.SourceControlIsOnTheLeft;
begin
  AssertTrue('Source Control is on the left',
    TControl(Child('SourceControlWin')).Parent = Child('LeftBar'));
  AssertTrue('its changes are a tree', Child('ChangesTree') is TTyTreeView);
  AssertTrue('with a message box', Child('MessageMemo') is TTyMemo);
  AssertTrue('and a commit button', Child('CommitButton') is TTyButton);
  AssertTrue('all in the window',
    LivesInside(Child('ChangesTree'), Child('SourceControlWin')));
  AssertNull('no source control memo is left',
    FindOwnedComponent(FForm, 'SourceControlMemo'));
end;

procedure TMainFormStructuredTests.StagingFromTheMenuMovesTheFile;
var
  Repo: string;
begin
  Repo := MakeRepository;
  WaitForGroup(SourceControlGroupChanges, 'c.txt');
  StageFromTheMenu('a.txt');
  AssertEquals('git has it staged', 'a.txt',
    RunGit(Repo, ['diff', '--cached', '--name-only']));
  WaitForGroup(SourceControlGroupStaged, 'a.txt');
end;

procedure TMainFormStructuredTests.UnstagingFromTheMenuMovesItBack;
var
  Repo: string;
  Item: TTyTreeNodeItem;
begin
  Repo := MakeRepository;
  StageFromTheMenu('a.txt');
  WaitForGroup(SourceControlGroupStaged, 'a.txt');
  Item := GroupItem(SourceControlGroupStaged, 'a.txt');
  Changes.ChangesTree.Selected := Item.Node;
  Changes.ChangesMenu.OnPopup(Changes.ChangesMenu);
  AssertTrue('a staged file offers Unstage', Changes.UnstageItem.Visible);
  AssertFalse('and not Stage', Changes.StageItem.Visible);
  Changes.UnstageItem.Click;
  AssertEquals('git has nothing staged', '',
    RunGit(Repo, ['diff', '--cached', '--name-only']));
end;

procedure TMainFormStructuredTests.CommitCommitsWhatIsStaged;
var
  Repo: string;
begin
  Repo := MakeRepository;
  StageFromTheMenu('a.txt');
  WaitForGroup(SourceControlGroupStaged, 'a.txt');
  Changes.MessageMemo.Text := 'tree commit';
  Changes.CommitButton.Click;
  AssertEquals('the commit carries the message', 'tree commit',
    RunGit(Repo, ['log', '-1', '--format=%s']));
  AssertEquals('and what was staged', 'a.txt',
    RunGit(Repo, ['show', '--name-only', '--format=', 'HEAD']));
  AssertEquals('the message box is cleared', '',
    Trim(Changes.MessageMemo.Text));
end;

procedure TMainFormStructuredTests.CtrlShiftGShowsSourceControl;
var
  LeftBar: TTyToolWindowBar;
begin
  LeftBar := Child('LeftBar') as TTyToolWindowBar;
  LeftBar.Collapsed := True;
  Press(VK_G, [ssCtrl, ssShift]);
  AssertFalse('the side bar opens', LeftBar.Collapsed);
  AssertTrue('on Source Control',
    LeftBar.ActiveWindow = Child('SourceControlWin'));
end;

procedure TMainFormStructuredTests.ProblemsIsATreeWithFilters;
const
  GoneCombos: array[0..4] of string = ('ProblemsFilterCombo',
    'ProblemsScopeCombo', 'ProblemsContextCombo', 'ProblemsProducerCombo',
    'ProblemsLifecycleCombo');
var
  Name: string;
begin
  AssertTrue('problems are a tree', Child('ProblemsTree') is TTyTreeView);
  AssertTrue('in the Problems window',
    LivesInside(Child('ProblemsTree'), Child('ProblemsWin')));
  AssertTrue('a filter box', Child('FilterEdit') is TTyEdit);
  AssertTrue('and a filter button', Child('FilterButton') is TTySpeedButton);
  AssertTrue('both on the Problems window',
    LivesInside(Child('FilterEdit'), Child('ProblemsWin')));
  AssertTrue('the button opens a popover',
    Problems.FilterPopover.Content = Problems.FilterOptions);
  AssertTrue('which holds the error check box',
    LivesInside(Problems.ErrorsCheck, Problems.FilterOptions));
  for Name in GoneCombos do
    AssertNull(Name + ' is gone', FindOwnedComponent(FForm, Name));
  AssertNull('no problems memo is left', FindOwnedComponent(FForm, 'ProblemsMemo'));
end;

procedure TMainFormStructuredTests.AnIdlePollLeavesTheProblemsUngrouped;
var
  First, Second: string;
  Groupings: Integer;
begin
  StageTwoProblemFiles(First, Second);
  FForm.Poll;
  Groupings := FForm.ProblemsGroupingsForTest;
  FForm.Poll;
  FForm.Poll;
  AssertEquals('polls with nothing new group nothing', Groupings,
    FForm.ProblemsGroupingsForTest);
  FForm.StageOutputLineForTest('probalpha.pas(5,1) Hint: A new hint');
  FForm.Poll;
  AssertTrue('a new problem is grouped',
    FForm.ProblemsGroupingsForTest > Groupings);
  AssertEquals('and shown under its file', 5, Problems.View.RowCount);
end;

procedure TMainFormStructuredTests.CtrlOverAnIdentifierUnderlinesIt;
begin
  OpenLinkedUnit;
  HoverWithCtrl(9, 4);
  AssertEquals('Ctrl over an identifier underlines it', 'Target',
    UnderlinedText);
  AssertEquals('and shows a hand', crHandPoint, Editor.Cursor);
  HoverWithCtrl(8, 1);
  AssertEquals('a keyword is no link', '', UnderlinedText);
end;

procedure TMainFormStructuredTests.ReleasingCtrlTakesTheUnderlineAway;
var
  Key: Word;
begin
  OpenLinkedUnit;
  HoverWithCtrl(9, 4);
  AssertEquals('the link is shown', 'Target', UnderlinedText);
  Key := VK_CONTROL;
  AssertTrue('the editor tells the window a key went up',
    Assigned(Editor.OnKeyUp));
  Editor.OnKeyUp(Editor, Key, []);
  AssertEquals('releasing Ctrl takes it away', '', UnderlinedText);
  AssertTrue('and the hand', Editor.Cursor <> crHandPoint);
end;

procedure TMainFormStructuredTests.CtrlClickMovesTheCaretInsteadOfAddingOne;
var
  Index: Integer;
begin
  OpenLinkedUnit;
  for Index := 0 to High(Editor.MouseActions) do
    if Editor.MouseActions[Index].MouseState = [ssLeft, ssCtrl] then
      AssertTrue('Ctrl+click is a click, as in Lazarus',
        Editor.MouseActions[Index].MouseActionId =
        TATEditorMouseAction.ClickSimple);
end;

procedure TMainFormStructuredTests.CtrlClickGoesToTheDefinition;
var
  Deadline: QWord;
  Handled: Boolean;
begin
  OpenLinkedUnit;
  HoverWithCtrl(9, 4);
  Handled := False;
  AssertTrue('the editor reports clicks to the window',
    Assigned(Editor.OnClickBefore));
  Editor.OnClickBefore(Editor, 4, 9, Handled);
  AssertFalse('the click still moves the caret', Handled);
  Deadline := GetTickCount64 + 30000;
  while (Editor.Carets[0].PosY = 0) and (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(20);
  end;
  AssertTrue('Ctrl+click lands on the declaration: ' +
    Editor.Strings.Lines[Editor.Carets[0].PosY],
    Pos('procedure Target', Editor.Strings.Lines[Editor.Carets[0].PosY]) > 0);
end;

procedure TMainFormStructuredTests.ADefinitionArrivesWithoutTheTick;
var
  Deadline: QWord;
  Handled: Boolean;
begin
  OpenLinkedUnit;
  HoverWithCtrl(9, 4);
  StopTheTick;
  Handled := False;
  Editor.OnClickBefore(Editor, 4, 9, Handled);
  Deadline := GetTickCount64 + 30000;
  while (Editor.Carets[0].PosY = 0) and (GetTickCount64 < Deadline) do
  begin
    Application.ProcessMessages;
    Sleep(1);
  end;
  AssertTrue('the caret moves as soon as the answer is there',
    Pos('procedure Target', Editor.Strings.Lines[Editor.Carets[0].PosY]) > 0);
end;

procedure TMainFormStructuredTests.RowActivationStillNavigates;
var
  First, Second: string;
begin
  StageTwoProblemFiles(First, Second);
  AssertEquals('two headers and two entries',
    4, Problems.View.RowCount);
  FForm.ActivateProblemsRowForTest(3);
  AssertTrue('row 3 opens the second file',
    SameFileName(Second, FForm.Controller.Document.Path));
  AssertEquals('row 3 is the selected node', 3,
    Problems.View.RowForNode(Problems.Surface.SelectedNode));
end;

procedure TMainFormStructuredTests.DoubleClickingAProblemNavigates;
var
  First, Second: string;
  Node: PTyTreeNode;
begin
  StageTwoProblemFiles(First, Second);
  Node := Problems.Surface.TreeNodeOf(Problems.View.NodeForRow(3));
  Problems.ProblemsTree.Selected := Node;
  Problems.ProblemsTree.OnNodeDblClick(Problems.ProblemsTree, Node);
  AssertTrue('the second file opens',
    SameFileName(Second, FForm.Controller.Document.Path));
  AssertEquals('at the warning''s line', 2, Editor.Carets[0].PosY);
end;

procedure TMainFormStructuredTests.TheChevronCollapsesTheModelGroup;
var
  First, Second: string;
  Header: TTyTreeNodeId;
begin
  StageTwoProblemFiles(First, Second);
  Header := Problems.View.NodeForRow(0);
  AssertTrue('the chevron reports to the window',
    Assigned(Problems.Surface.OnNodeExpandChanged));
  Problems.Surface.OnNodeExpandChanged(Header, False);
  FForm.Poll;
  AssertEquals('the model holds the group collapsed', 3,
    Problems.View.RowCount);
  AssertEquals('so its entry is no longer a row: ' + ProblemsShown, 0,
    Pos('First failure', ProblemsShown));
  Problems.Surface.OnNodeExpandChanged(Problems.View.NodeForRow(0), True);
  FForm.Poll;
  AssertEquals('opening it brings the entry back', 4, Problems.View.RowCount);
end;

procedure TMainFormStructuredTests.ThePopoverFiltersErrors;
var
  First, Second: string;
begin
  StageTwoProblemFiles(First, Second);
  Problems.WarningsCheck.Checked := False;
  Problems.NotesCheck.Checked := False;
  AssertTrue('only errors stay: ' + ProblemsShown,
    (Pos('First failure', ProblemsShown) > 0) and
    (Pos('Second warning', ProblemsShown) = 0));
  Problems.WarningsCheck.Checked := True;
  AssertTrue('the warning comes back: ' + ProblemsShown,
    Pos('Second warning', ProblemsShown) > 0);
end;

procedure TMainFormStructuredTests.TheFilterBoxNarrowsByText;
var
  First, Second: string;
begin
  StageTwoProblemFiles(First, Second);
  Problems.FilterEdit.Text := 'second';
  FForm.Poll;
  AssertTrue('the matching entry stays: ' + ProblemsShown,
    Pos('Second warning', ProblemsShown) > 0);
  AssertEquals('the other file goes: ' + ProblemsShown, 0,
    Pos('probalpha.pas', ProblemsShown));
  FForm.ActivateProblemsRowForTest(3);
  AssertTrue('a row kept by the filter still navigates',
    SameFileName(Second, FForm.Controller.Document.Path));
end;

procedure TMainFormStructuredTests.ProjectsIsATree;
begin
  AssertTrue('the projects are a tree', Child('ProjectsTree') is TTyTreeView);
  AssertTrue('in the Projects window',
    LivesInside(Child('ProjectsTree'), Child('ProjectWin')));
  AssertEquals('which is called Projects', 'Projects',
    TTyToolWindow(Child('ProjectWin')).Caption);
  AssertNull('no project memo is left', FindOwnedComponent(FForm, 'ProjectMemo'));
  AssertNull('the workspace selectors left the window',
    FindOwnedComponent(FForm, 'WorkspaceBar'));
end;

procedure TMainFormStructuredTests.TheMenuActivatesAProject;
begin
  OpenTwoProjectGroup;
  AssertEquals('the active project shows its bare name', 'app.lpi',
    ProjectNode('app.lpi').Text);
  AssertTrue('the first project starts active',
    ProjectEmphasised('app.lpi'));
  Projects.ProjectsTree.Selected := ProjectNode('tool.lpi').Node;
  Projects.ProjectMenu.OnPopup(Projects.ProjectMenu);
  AssertTrue('a project offers Activate', Projects.ActivateItem.Visible);
  Projects.ActivateItem.Click;
  FForm.Poll;
  AssertTrue('the tool is the active project',
    Pos('tool.lpi', FForm.Controller.ActiveProjectPath) > 0);
  AssertEquals('and the tree shows its bare name', 'tool.lpi',
    ProjectNode('tool.lpi').Text);
  AssertTrue('and draws it bold', ProjectEmphasised('tool.lpi'));
  AssertFalse('the app is no longer bold', ProjectEmphasised('app.lpi'));
  AssertTrue('the startup project stays the app',
    Pos('app.lpi', FForm.Controller.StartupProjectPath) > 0);
end;

procedure TMainFormStructuredTests.TheMenuSetsTheStartup;
begin
  OpenTwoProjectGroup;
  Projects.ProjectsTree.Selected := ProjectNode('tool.lpi').Node;
  Projects.ProjectMenu.OnPopup(Projects.ProjectMenu);
  Projects.StartupItem.Click;
  FForm.Poll;
  AssertTrue('the tool is the startup project',
    Pos('tool.lpi', FForm.Controller.StartupProjectPath) > 0);
  AssertEquals('it carries the run marker', 'play',
    ProjectNode('tool.lpi').ImageName);
  AssertTrue('the active project stays the app',
    Pos('app.lpi', FForm.Controller.ActiveProjectPath) > 0);
end;

procedure TMainFormStructuredTests.TheMenuOffersWhatAppliesToTheNode;
begin
  OpenTwoProjectGroup;
  Projects.ProjectsTree.Selected := ProjectNode('app.lpi').Node;
  Projects.ProjectMenu.OnPopup(Projects.ProjectMenu);
  AssertTrue('a project offers Set as Startup', Projects.StartupItem.Visible);
  AssertTrue('Compile', Projects.CompileItem.Visible);
  AssertTrue('Build', Projects.BuildItem.Visible);
  AssertTrue('and Open', Projects.OpenItem.Visible);
  Projects.ProjectsTree.Selected := ProjectNode('tool.lpr').Node;
  Projects.ProjectMenu.OnPopup(Projects.ProjectMenu);
  AssertTrue('a file offers Open', Projects.OpenItem.Visible);
  AssertFalse('but not Activate', Projects.ActivateItem.Visible);
  AssertFalse('nor Build', Projects.BuildItem.Visible);
  Projects.ProjectsTree.Selected := ProjectNode('gone.lpi').Node;
  Projects.ProjectMenu.OnPopup(Projects.ProjectMenu);
  AssertFalse('a broken target offers nothing to open', Projects.OpenItem.Visible);
  AssertFalse('nor to build', Projects.CompileItem.Visible);
end;

procedure TMainFormStructuredTests.DoubleClickingAFileOpensIt;
var
  Item: TTyTreeNodeItem;
begin
  OpenTwoProjectGroup;
  Item := ProjectNode('tool.lpr');
  Projects.ProjectsTree.Selected := Item.Node;
  Projects.ProjectsTree.OnNodeDblClick(Projects.ProjectsTree, Item.Node);
  FForm.Poll;
  AssertTrue('the file opens', SameFileName(FRoot + 'tool' + PathDelim +
    'tool.lpr', FForm.Controller.Document.Path));
end;

procedure TMainFormStructuredTests.BuildAllIsOnTheCaptionRow;
begin
  AssertTrue('Build All is a button', Child('ProjectsBuildAllButton') is TTySpeedButton);
  AssertTrue('on the Projects caption row',
    LivesInside(Child('ProjectsBuildAllButton'), Child('ProjectWin')));
  AssertTrue('it acts', Assigned(TTySpeedButton(Child('ProjectsBuildAllButton')).OnClick));
  AssertTrue('so does Collapse All',
    Assigned((Child('ProjectsCollapseAllButton') as TTySpeedButton).OnClick));
end;

procedure TMainFormStructuredTests.ALoneProjectBesideAGroupIsShown;
begin
  OpenTwoProjectGroup;
  WriteGroupProject('extra');
  AssertTrue('a project outside the group opens',
    FForm.OpenDocument(FRoot + 'extra' + PathDelim + 'extra.lpi'));
  FForm.Poll;
  AssertEquals('it is shown by its bare name', 'extra.lpi',
    ProjectNode('extra.lpi').Text);
  AssertTrue('and drawn bold, as the active project',
    ProjectEmphasised('extra.lpi'));
  AssertEquals('and the group''s first project is still loaded', 'app.lpi',
    ProjectNode('app.lpi').Text);
end;

procedure TMainFormStructuredTests.OpenOnAPackageOpensItsFile;
begin
  OpenTwoProjectGroup;
  Projects.ProjectsTree.Selected := ProjectNode('TestPkg').Node;
  Projects.ProjectMenu.OnPopup(Projects.ProjectMenu);
  AssertTrue('a package offers Open', Projects.OpenItem.Visible);
  Projects.OpenItem.Click;
  FForm.Poll;
  AssertTrue('its file opens as a Document',
    SameFileName(FRoot + 'lib' + PathDelim + 'minimal.lpk',
    FForm.Controller.Document.Path));
  AssertEquals('and the package is not loaded twice', 1,
    FForm.Controller.Graph.PackageCount);
end;

procedure TMainFormStructuredTests.ANewUntrackedFileAppears;
var
  Paths: TTyPathStateArray;
  Diffs: TTyDiffFileArray;
  Conflicts: TTyConflictStageArray;
  First, Second: TTyRepositorySnapshot;
begin
  SetLength(Paths, 1);
  Paths[0] := Default(TTyPathState);
  Paths[0].Path := 'edited.txt';
  Paths[0].WorkTreeCode := 'M';
  Paths[0].Unstaged := True;
  Diffs := nil;
  Conflicts := nil;
  First := TTyRepositorySnapshot.Create(FRoot, '', 'abc', 'main', False,
    'idx-1', 'scan-1', Paths, Diffs, Diffs, 0, 0, '', Conflicts, Now);
  SetLength(Paths, 2);
  Paths[1] := Default(TTyPathState);
  Paths[1].Path := 'fresh.txt';
  Paths[1].IndexCode := '?';
  Paths[1].WorkTreeCode := '?';
  Paths[1].Untracked := True;
  Second := TTyRepositorySnapshot.Create(FRoot, '', 'abc', 'main', False,
    'idx-1', 'scan-1', Paths, Diffs, Diffs, 0, 0, '', Conflicts, Now);
  try
    FForm.NoteSourceSnapshot(First);
    FForm.Poll;
    AssertNotNull('the edited file shows',
      GroupItem(SourceControlGroupChanges, 'edited.txt'));
    FForm.NoteSourceSnapshot(Second);
    FForm.Poll;
    AssertNotNull('a new untracked file shows although the index did not move',
      GroupItem(SourceControlGroupChanges, 'fresh.txt'));
  finally
    FForm.NoteSourceSnapshot(nil);
    First.Free;
    Second.Free;
  end;
end;

initialization
  RegisterTest(TMainFormStructuredTests);
end.
