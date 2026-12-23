unit test_search_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.treesurface,
  tyfpcode.core.workspacesearch, tyfpcode.ui.searchview, test_tree_support;

type
  TSearchViewTests = class(TTestCase)
  private
    FSurface: TRecordingTreeSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTySearchView;
    function ThreeHitReport: TTyWorkspaceSearchReport;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure HitsGroupUnderTheirFile;
    procedure ASlowSearchSaysWhatItLooksFor;
    procedure AHitNodeLeadsToItsLocation;
    procedure AFileNodeLeadsNowhere;
    procedure NothingFoundSaysTheNeedle;
    procedure AnEmptyNeedleSaysSo;
    procedure RenderBracketsOneUpdate;
  end;

implementation

function TSearchViewTests.ThreeHitReport: TTyWorkspaceSearchReport;
begin
  Result := Default(TTyWorkspaceSearchReport);
  SetLength(Result.Files, 2);
  Result.Files[0] := 'D:\work\demo\alpha.pas';
  Result.Files[1] := 'D:\work\demo\beta.pas';
  SetLength(Result.Results, 3);
  Result.Results[0].Path := 'D:\work\demo\alpha.pas';
  Result.Results[0].Line := 3;
  Result.Results[0].Column := 7;
  Result.Results[0].Length := 6;
  Result.Results[0].Preview := 'Wanted := 1;';
  Result.Results[1].Path := 'D:\work\demo\alpha.pas';
  Result.Results[1].Line := 9;
  Result.Results[1].Column := 2;
  Result.Results[1].Length := 6;
  Result.Results[1].Preview := 'Wanted := 2;';
  Result.Results[2].Path := 'D:\work\demo\beta.pas';
  Result.Results[2].Line := 11;
  Result.Results[2].Column := 2;
  Result.Results[2].Length := 6;
  Result.Results[2].Preview := 'Use(Wanted);';
end;

procedure TSearchViewTests.SetUp;
begin
  FSurface := TRecordingTreeSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTySearchView.Create(FSurfaceRef);
end;

procedure TSearchViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
end;

procedure TSearchViewTests.ASlowSearchSaysWhatItLooksFor;
var
  Column, Line: Integer;
  Path: string;
  Rows: TTyTreeNodeIds;
begin
  FView.Render(ThreeHitReport, 'x');
  FView.RenderSearching('needle');
  Rows := FSurface.ChildrenOf(TyNoTreeNode);
  AssertEquals('one row', 1, Length(Rows));
  AssertEquals('names the needle', 'Searching for "needle"...',
    FSurface.TextOf(Rows[0]));
  AssertFalse('and leads nowhere',
    FView.TryHitForNode(Rows[0], Path, Line, Column));
end;

procedure TSearchViewTests.HitsGroupUnderTheirFile;
var
  Files, Hits: TTyTreeNodeIds;
begin
  FView.Render(ThreeHitReport, 'Wanted');
  Files := FSurface.ChildrenOf(TyNoTreeNode);
  AssertEquals('one node per file with hits', 2, Length(Files));
  AssertTrue('a file reads name then folder: ' + FSurface.TextOf(Files[0]),
    Pos('alpha.pas', FSurface.TextOf(Files[0])) = 1);
  AssertTrue('and names its folder',
    Pos('D:\work\demo', FSurface.TextOf(Files[0])) > 0);
  AssertTrue('a file node is expanded', FSurface.ExpandedOf(Files[0]));
  Hits := FSurface.ChildrenOf(Files[0]);
  AssertEquals('alpha holds its two hits', 2, Length(Hits));
  AssertEquals('a hit reads line then preview', '3: Wanted := 1;',
    FSurface.TextOf(Hits[0]));
  AssertEquals('beta holds one', 1, Length(FSurface.ChildrenOf(Files[1])));
end;

procedure TSearchViewTests.AHitNodeLeadsToItsLocation;
var
  Path: string;
  Line, Column: Integer;
begin
  FView.Render(ThreeHitReport, 'Wanted');
  AssertTrue('a hit leads somewhere', FView.TryHitForNode(
    FSurface.FindText('11: Use(Wanted);'), Path, Line, Column));
  AssertEquals('to its file', 'D:\work\demo\beta.pas', Path);
  AssertEquals('its line', 11, Line);
  AssertEquals('its column', 2, Column);
end;

procedure TSearchViewTests.AFileNodeLeadsNowhere;
var
  Path: string;
  Line, Column: Integer;
begin
  FView.Render(ThreeHitReport, 'Wanted');
  AssertFalse('a file node is not a hit', FView.TryHitForNode(
    FSurface.ChildrenOf(TyNoTreeNode)[0], Path, Line, Column));
  AssertFalse('no node is not a hit', FView.TryHitForNode(TyNoTreeNode,
    Path, Line, Column));
  AssertFalse('nor is one past the end', FView.TryHitForNode(FSurface.Count,
    Path, Line, Column));
end;

procedure TSearchViewTests.NothingFoundSaysTheNeedle;
var
  Path: string;
  Line, Column: Integer;
begin
  FView.Render(Default(TTyWorkspaceSearchReport), 'Missing');
  AssertEquals('one node says nothing was found', 1, FSurface.Count);
  AssertEquals('naming the needle',
    Format(SearchNothingFoundFormat, ['Missing']), FSurface.TextOf(0));
  AssertFalse('and it leads nowhere', FView.TryHitForNode(0, Path, Line,
    Column));
end;

procedure TSearchViewTests.AnEmptyNeedleSaysSo;
begin
  FView.Render(ThreeHitReport, '');
  AssertEquals('one node', 1, FSurface.Count);
  AssertEquals('asks for a term', SearchHeadingEmpty, FSurface.TextOf(0));
end;

procedure TSearchViewTests.RenderBracketsOneUpdate;
begin
  FView.Render(ThreeHitReport, 'Wanted');
  FView.RenderNothingFound('x');
  AssertEquals('each render is one update', 2, FSurface.UpdateCount);
  AssertEquals('and closed', 0, FSurface.UpdateDepth);
end;

initialization
  RegisterTest(TSearchViewTests);
end.
