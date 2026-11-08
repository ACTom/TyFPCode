unit test_mainform_structured;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry, ATSynEdit,
  LCLType, tyControls.TreeView, tyControls.ToolWindows, tyControls.FileSystem,
  tyControls.ShellTreeView, tyControls.GlyphButtons, tyfpcode.app.controller,
  tyfpcode.ui.explorerframe,
  tyfpcode.lang.protocol, tyfpcode.core.settings, tyfpcode.mainform,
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
    function OpenWithOutline: string;
    function TreeItem(ATree: TTyTreeView; const AText: string): TTyTreeNodeItem;
    function MakeWorkspace: string;
    function Files: TTyExplorerFrame;
    function RootChildren: string;
    procedure Press(AKey: Word; AShift: TShiftState);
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
  end;

implementation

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
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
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

function TMainFormStructuredTests.OpenWithOutline: string;
var
  Items: TTyLangItems;
  Text: string;
  Line: Integer;
begin
  Text := '';
  for Line := 1 to 30 do
    Text := Text + 'line' + IntToStr(Line) + #13#10;
  Result := FRoot + 'outlined.pas';
  WriteTestFile(Result, Text);
  AssertTrue('a project opens, so language features are available',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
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

procedure TMainFormStructuredTests.OutlineIsATree;
var
  Tree: TComponent;
begin
  Tree := Child('OutlineTree');
  AssertTrue('the outline is a TyControls tree', Tree is TTyTreeView);
  AssertTrue('it lives in the Outline window',
    LivesInside(Tree, Child('OutlineWin')));
  AssertNull('no outline memo is left', FindOwnedComponent(FForm, 'OutlineMemo'));
end;

procedure TMainFormStructuredTests.DoubleClickingAnOutlineNodeMovesTheCaret;
var
  Tree: TTyTreeView;
  Item: TTyTreeNodeItem;
begin
  OpenWithOutline;
  Tree := Child('OutlineTree') as TTyTreeView;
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
  LeftBar.ActiveWindow := Child('OutlineWin') as TTyToolWindow;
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
  AssertTrue('on Explorer''s caption row',
    LivesInside(Button, Child('FilesWin')));
  MakeWorkspace;
  WriteTestFile(FRoot + 'ws' + PathDelim + 'c.pas', 'unit c;'#13#10'end.'#13#10);
  TTySpeedButton(Button).Click;
  AssertTrue('a refresh shows a new file: ' + RootChildren,
    Pos('c.pas|', RootChildren) > 0);
end;

initialization
  RegisterTest(TMainFormStructuredTests);
end.
