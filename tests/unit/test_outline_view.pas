unit test_outline_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.protocol,
  tyfpcode.core.treesurface, tyfpcode.ui.outlineview, test_tree_support;

type
  TOutlineViewTests = class(TTestCase)
  private
    FSurface: TRecordingTreeSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyOutlineView;
    function SampleItems: TTyLangItems;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ItemsNestByDepth;
    procedure RenderBracketsOneUpdate;
    procedure ANodeLeadsToItsItem;
    procedure AnUnavailableOutlineSaysWhy;
    procedure IconsFollowTheKind;
    procedure RenderOfNothingSaysSo;
    procedure ADeeperFirstItemStillHasARoot;
  end;

implementation

function TOutlineViewTests.SampleItems: TTyLangItems;
begin
  SetLength(Result, 3);
  Result[0].Text := 'TRefsTarget';
  Result[0].Detail := 'Type';
  Result[0].Line := 8;
  Result[0].Depth := 0;
  Result[1].Text := 'Wanted';
  Result[1].Detail := 'Property';
  Result[1].Line := 10;
  Result[1].Depth := 1;
  Result[2].Text := 'PlainWanted';
  Result[2].Detail := 'Procedure';
  Result[2].Line := 13;
  Result[2].Depth := 0;
end;

procedure TOutlineViewTests.SetUp;
begin
  FSurface := TRecordingTreeSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyOutlineView.Create(FSurfaceRef);
end;

procedure TOutlineViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
end;

procedure TOutlineViewTests.ItemsNestByDepth;
var
  Roots, Children: TTyTreeNodeIds;
begin
  FView.Render(SampleItems);
  AssertEquals('one node per item', 3, FSurface.Count);
  Roots := FSurface.ChildrenOf(TyNoTreeNode);
  AssertEquals('the class and the procedure are roots', 2, Length(Roots));
  AssertEquals('the class first', 'TRefsTarget', FSurface.TextOf(Roots[0]));
  AssertEquals('the procedure second', 'PlainWanted',
    FSurface.TextOf(Roots[1]));
  Children := FSurface.ChildrenOf(Roots[0]);
  AssertEquals('the property sits under the class', 1, Length(Children));
  AssertEquals('it is the property', 'Wanted', FSurface.TextOf(Children[0]));
  AssertTrue('the class is expanded', FSurface.ExpandedOf(Roots[0]));
end;

procedure TOutlineViewTests.RenderBracketsOneUpdate;
begin
  FView.Render(SampleItems);
  AssertEquals('a render is one update', 1, FSurface.UpdateCount);
  AssertEquals('and it is closed', 0, FSurface.UpdateDepth);
  FView.RenderUnavailable('no project');
  AssertEquals('so is an unavailable outline', 2, FSurface.UpdateCount);
  AssertEquals('closed again', 0, FSurface.UpdateDepth);
end;

procedure TOutlineViewTests.ANodeLeadsToItsItem;
var
  Item: TTyLangItem;
  Node: TTyTreeNodeId;
begin
  FView.Render(SampleItems);
  Node := FSurface.FindText('Wanted');
  AssertTrue('the property node leads to an item',
    FView.TryItemForNode(Node, Item));
  AssertEquals('on the property''s line', 10, Item.Line);
  AssertFalse('no node leads nowhere',
    FView.TryItemForNode(TyNoTreeNode, Item));
  AssertFalse('nor does a node past the end',
    FView.TryItemForNode(FSurface.Count, Item));
end;

procedure TOutlineViewTests.AnUnavailableOutlineSaysWhy;
var
  Item: TTyLangItem;
begin
  FView.Render(SampleItems);
  FView.RenderUnavailable('no project is open');
  AssertEquals('one node carries the reason', 1, FSurface.Count);
  AssertTrue('it is the reason given',
    Pos('no project is open', FSurface.TextOf(0)) > 0);
  AssertFalse('and it leads nowhere', FView.TryItemForNode(0, Item));
end;

procedure TOutlineViewTests.IconsFollowTheKind;
begin
  FView.Render(SampleItems);
  AssertTrue('the class has an icon',
    FSurface.IconOf(FSurface.FindText('TRefsTarget')) <> '');
  AssertTrue('the procedure has an icon',
    FSurface.IconOf(FSurface.FindText('PlainWanted')) <> '');
  AssertTrue('a class and a procedure look different',
    FSurface.IconOf(FSurface.FindText('TRefsTarget')) <>
    FSurface.IconOf(FSurface.FindText('PlainWanted')));
  AssertTrue('a property looks different from a procedure',
    FSurface.IconOf(FSurface.FindText('Wanted')) <>
    FSurface.IconOf(FSurface.FindText('PlainWanted')));
end;

procedure TOutlineViewTests.RenderOfNothingSaysSo;
var
  Empty: TTyLangItems;
  Item: TTyLangItem;
begin
  Empty := nil;
  FView.Render(Empty);
  AssertEquals('exactly one node explains the empty state', 1,
    FSurface.Count);
  AssertEquals('and it says so', OutlineHeadingEmpty, FSurface.TextOf(0));
  AssertFalse('it leads nowhere', FView.TryItemForNode(0, Item));
end;

procedure TOutlineViewTests.ADeeperFirstItemStillHasARoot;
var
  Items: TTyLangItems;
begin
  Items := SampleItems;
  Items[0].Depth := 2;
  FView.Render(Items);
  AssertEquals('an item with no shallower predecessor is a root',
    TyNoTreeNode, FSurface.ParentOf(0));
  AssertEquals('every item is still shown', 3, FSurface.Count);
end;

initialization
  RegisterTest(TOutlineViewTests);
end.
