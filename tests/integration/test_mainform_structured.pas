unit test_mainform_structured;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry, ATSynEdit,
  tyControls.TreeView, tyControls.ToolWindows, tyfpcode.app.controller,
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
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OutlineIsATree;
    procedure DoubleClickingAnOutlineNodeMovesTheCaret;
    procedure APollKeepsTheOutlineSelection;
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

initialization
  RegisterTest(TMainFormStructuredTests);
end.
