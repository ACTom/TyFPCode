unit test_treesurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, fpcunit, testregistry,
  tyControls.TreeView,
  tyfpcode.build.diagnostics, tyfpcode.core.treesurface,
  tyfpcode.ui.treesurface, tyfpcode.ui.problems, tyfpcode.ui.problemsview,
  tyfpcode.ui.problemsframe, test_support;

type
  TTreeSurfaceTests = class(TTestCase)
  private
    FExpandEvents: TStringList;
    FForm: TForm;
    FSurface: TTyVirtualTreeSurface;
    FSurfaceRef: ITyTreeSurface;
    FTree: TTyTreeView;
    function DroppingMs: Int64;
    function RerenderingMs: Int64;
    procedure HandleExpand(ANode: TTyTreeNodeId; AExpanded: Boolean);
    procedure RenderGroups(const AGroups: array of Integer);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheVirtualSurfaceShowsWhatWasAdded;
    procedure ARenderKeepsTheTreeNodesItStillNeeds;
    procedure ASmallerRenderDropsTheRest;
    procedure ARenderRaisesNoExpandEventsButTheChevronDoes;
    procedure SelectingANodeSelectsItsTreeNode;
    procedure FourThousandProblemsRerenderInsideAPoll;
    procedure DroppingThousandsOfRowsTakesOneLayout;
  end;

implementation

procedure TTreeSurfaceTests.SetUp;
begin
  FExpandEvents := TStringList.Create;
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 900, 500);
  FTree := TTyTreeView.Create(FForm);
  FTree.Parent := FForm;
  FTree.Align := alClient;
  FSurface := TTyVirtualTreeSurface.Create(FTree);
  FSurfaceRef := FSurface;
  FSurface.OnNodeExpandChanged := @HandleExpand;
end;

procedure TTreeSurfaceTests.TearDown;
begin
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  FForm.Free;
  FForm := nil;
  FExpandEvents.Free;
  FExpandEvents := nil;
end;

procedure TTreeSurfaceTests.HandleExpand(ANode: TTyTreeNodeId;
  AExpanded: Boolean);
begin
  FExpandEvents.Add(IntToStr(ANode) + '=' + BoolToStr(AExpanded, True));
end;

procedure TTreeSurfaceTests.RenderGroups(const AGroups: array of Integer);
var
  Entry, Group: Integer;
  Header: TTyTreeNodeId;
begin
  FSurfaceRef.BeginUpdate;
  try
    FSurfaceRef.Clear;
    for Group := 0 to High(AGroups) do
    begin
      Header := FSurfaceRef.AddNode(TyNoTreeNode, 'group ' + IntToStr(Group),
        'file', True);
      for Entry := 0 to AGroups[Group] - 1 do
        FSurfaceRef.AddNode(Header, 'entry ' + IntToStr(Group) + '.' +
          IntToStr(Entry), 'info', False);
    end;
  finally
    FSurfaceRef.EndUpdate;
  end;
end;

procedure TTreeSurfaceTests.TheVirtualSurfaceShowsWhatWasAdded;
var
  Alpha, AlphaFirst, Beta, BetaFirst: TTyTreeNodeId;
begin
  FSurfaceRef.BeginUpdate;
  FSurfaceRef.Clear;
  Alpha := FSurfaceRef.AddNode(TyNoTreeNode, 'alpha', 'file', True);
  AlphaFirst := FSurfaceRef.AddNode(Alpha, 'first', 'circle-x', False);
  Beta := FSurfaceRef.AddNode(TyNoTreeNode, 'beta', 'file', False);
  BetaFirst := FSurfaceRef.AddNode(Beta, 'second', 'info', False);
  FSurfaceRef.EndUpdate;
  AssertEquals('four nodes', 4, FSurface.Count);
  AssertEquals('two roots', 2, Integer(FTree.RootNodeCount));
  AssertEquals('the tree asks the surface for the text', 'alpha',
    FTree.NodeText[FSurface.TreeNodeOf(Alpha)]);
  AssertEquals('of a child too', 'second',
    FTree.NodeText[FSurface.TreeNodeOf(BetaFirst)]);
  AssertEquals('a tree node maps back to its id', BetaFirst,
    FSurface.NodeOf(FSurface.TreeNodeOf(BetaFirst)));
  AssertEquals('so does a root', Beta,
    FSurface.NodeOf(FSurface.TreeNodeOf(Beta)));
  AssertTrue('alpha is open', FTree.Expanded[FSurface.TreeNodeOf(Alpha)]);
  AssertFalse('beta is closed', FTree.Expanded[FSurface.TreeNodeOf(Beta)]);
  AssertTrue('beta still has its child',
    FTree.HasChildren[FSurface.TreeNodeOf(Beta)]);
  AssertEquals('the icon is kept', 'circle-x', FSurface.IconOf(AlphaFirst));
  AssertEquals('the text is kept', 'first', FSurface.TextOf(AlphaFirst));
end;

procedure TTreeSurfaceTests.ARenderKeepsTheTreeNodesItStillNeeds;
var
  Kept: PTyTreeNode;
begin
  RenderGroups([2, 3]);
  Kept := FSurface.TreeNodeOf(4);
  AssertEquals('the second group''s first entry', 'entry 1.0',
    FTree.NodeText[Kept]);
  RenderGroups([3, 3]);
  AssertTrue('the same tree node still shows it',
    Kept = FSurface.TreeNodeOf(5));
  AssertEquals('under its new id', 'entry 1.0', FTree.NodeText[Kept]);
  AssertEquals('the new entry shows', 'entry 0.2',
    FTree.NodeText[FSurface.TreeNodeOf(3)]);
  AssertEquals('the first group has three children', 3,
    Integer(FSurface.TreeNodeOf(0)^.ChildCount));
end;

procedure TTreeSurfaceTests.ASmallerRenderDropsTheRest;
begin
  RenderGroups([2, 3, 1]);
  RenderGroups([1]);
  AssertEquals('one root is left', 1, Integer(FTree.RootNodeCount));
  AssertEquals('with one child', 1,
    Integer(FSurface.TreeNodeOf(0)^.ChildCount));
  AssertEquals('and the surface counts two nodes', 2, FSurface.Count);
  RenderGroups([0]);
  AssertFalse('a group with no entries has no chevron',
    FTree.HasChildren[FSurface.TreeNodeOf(0)]);
end;

procedure TTreeSurfaceTests.ARenderRaisesNoExpandEventsButTheChevronDoes;
var
  Header: PTyTreeNode;
begin
  RenderGroups([2]);
  FSurfaceRef.BeginUpdate;
  FSurfaceRef.Clear;
  FSurfaceRef.AddNode(FSurfaceRef.AddNode(TyNoTreeNode, 'group', 'file',
    False), 'entry', 'info', False);
  FSurfaceRef.EndUpdate;
  Header := FSurface.TreeNodeOf(0);
  AssertFalse('the render closed the group', FTree.Expanded[Header]);
  AssertEquals('without telling anyone', 0, FExpandEvents.Count);
  FTree.Expanded[Header] := True;
  AssertEquals('the chevron tells which node opened', '0=True',
    Trim(FExpandEvents.Text));
end;

procedure TTreeSurfaceTests.SelectingANodeSelectsItsTreeNode;
begin
  RenderGroups([2, 2]);
  FSurface.SelectNode(4);
  AssertEquals('the selection reads back', 4, FSurfaceRef.SelectedNode);
  AssertTrue('on the tree node', FTree.Selected = FSurface.TreeNodeOf(4));
end;

function TTreeSurfaceTests.RerenderingMs: Int64;
var
  Context: TTyProblemsContext;
  Diagnostic: TCompilerDiagnostic;
  Started: QWord;
  Filter: TTyProblemsFilter;
  Frame: TTyProblemsFrame;
  Index: Integer;
  Projection: TTyProblemsProjection;
begin
  Frame := TTyProblemsFrame.Create(FForm);
  Projection := TTyProblemsProjection.Create;
  try
    Frame.Parent := FForm;
    Frame.Align := alClient;
    FTree.Visible := False;
    FForm.Show;
    Diagnostic := Default(TCompilerDiagnostic);
    Diagnostic.Column := 1;
    Diagnostic.Severity := cdsHint;
    for Index := 0 to 3999 do
    begin
      Diagnostic.FileName := 'D:\work\unit' + IntToStr(Index mod 400) + '.pas';
      Diagnostic.Line := Index + 1;
      Diagnostic.MessageText := 'Hint number ' + IntToStr(Index);
      Projection.Add(Diagnostic, Index);
    end;
    Filter := Default(TTyProblemsFilter);
    Filter.Severities := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
    Context := Default(TTyProblemsContext);
    Frame.View.Render(Projection, Filter, Context);
    Application.ProcessMessages;
    for Index := 4000 to 4399 do
    begin
      Diagnostic.FileName := 'D:\work\unit' + IntToStr(Index mod 400) + '.pas';
      Diagnostic.Line := Index + 1;
      Diagnostic.MessageText := 'Hint number ' + IntToStr(Index);
      Projection.Add(Diagnostic, Index);
    end;
    Started := GetTickCount64;
    Frame.View.Render(Projection, Filter, Context);
    Frame.ProblemsTree.Repaint;
    Result := GetTickCount64 - Started;
    AssertEquals('four hundred headers and four thousand four hundred ' +
      'entries', 4800, Frame.View.RowCount);
    AssertEquals('the last row is the last hint',
      '[Hint] D:\work\unit399.pas(4400,1): Hint number 4399',
      Frame.ProblemsTree.NodeText[Frame.ProblemsTree.GetLastChild(
      Frame.ProblemsTree.GetLastChild(nil))]);
  finally
    Frame.Free;
    Projection.Free;
  end;
end;

procedure TTreeSurfaceTests.FourThousandProblemsRerenderInsideAPoll;
var
  Spent: Int64;
begin
  Spent := FastestMs(@RerenderingMs, 250);
  AssertTrue('a build''s problems render again inside a poll: ' +
    IntToStr(Spent) + 'ms', Spent < 250);
end;

function TTreeSurfaceTests.DroppingMs: Int64;
var
  Big, Small: array of Integer;
  Index: Integer;
  Started: QWord;
begin
  FForm.Show;
  SetLength(Big, 400);
  for Index := 0 to High(Big) do
    Big[Index] := 11;
  RenderGroups(Big);
  Application.ProcessMessages;
  SetLength(Small, 10);
  for Index := 0 to High(Small) do
    Small[Index] := 1;
  Started := GetTickCount64;
  RenderGroups(Small);
  Result := GetTickCount64 - Started;
  AssertEquals('ten groups are left', 10, Integer(FTree.RootNodeCount));
  AssertEquals('each with one entry', 1,
    Integer(FSurface.TreeNodeOf(0)^.ChildCount));
end;

procedure TTreeSurfaceTests.DroppingThousandsOfRowsTakesOneLayout;
var
  Spent: Int64;
begin
  Spent := FastestMs(@DroppingMs, 100);
  AssertTrue('dropping 4780 of 4800 rows takes one layout: ' +
    IntToStr(Spent) + 'ms', Spent < 100);
end;

initialization
  RegisterTest(TTreeSurfaceTests);
end.
