unit test_problems_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.build.diagnostics,
  tyfpcode.core.treesurface, tyfpcode.ui.problems, tyfpcode.ui.problemsview,
  test_tree_support;

type
  TProblemsViewTests = class(TTestCase)
  private
    FProjection: TTyProblemsProjection;
    FSurface: TRecordingTreeSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyProblemsView;
    procedure AddProblem(const AFile: string; ALine: Integer;
      ASeverity: TCompilerDiagnosticSeverity; const AText: string);
    function AllFilter: TTyProblemsFilter;
    procedure Render(const AFilter: TTyProblemsFilter);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure GroupsAndEntriesFollowTheMemoOrder;
    procedure ACollapsedGroupHasNoEntryRows;
    procedure TheTextFilterKeepsAHeaderWithAMatch;
    procedure TheTextFilterMatchesTheFileName;
    procedure SeverityPicksTheIcon;
    procedure NothingMatchingShowsNoNodes;
    procedure HundredsOfProblemsInABigProjectRenderInsideAPoll;
    procedure OpeningTheLastProblemOfABigBuildTakesOnePass;
    procedure TheRevisionMovesOnlyWhenTheProblemsChange;
  end;

implementation

procedure TProblemsViewTests.SetUp;
begin
  FProjection := TTyProblemsProjection.Create;
  FSurface := TRecordingTreeSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyProblemsView.Create(FSurfaceRef);
  AddProblem('D:\work\alpha.pas', 3, cdsError, 'First failure');
  AddProblem('D:\work\alpha.pas', 9, cdsWarning, 'Second warning');
  AddProblem('D:\work\beta.pas', 4, cdsError, 'Beta failure');
end;

procedure TProblemsViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  FProjection.Free;
  FProjection := nil;
end;

procedure TProblemsViewTests.AddProblem(const AFile: string; ALine: Integer;
  ASeverity: TCompilerDiagnosticSeverity; const AText: string);
var
  Diagnostic: TCompilerDiagnostic;
begin
  Diagnostic := Default(TCompilerDiagnostic);
  Diagnostic.FileName := AFile;
  Diagnostic.Line := ALine;
  Diagnostic.Column := 1;
  Diagnostic.Severity := ASeverity;
  Diagnostic.MessageText := AText;
  FProjection.Add(Diagnostic, ALine);
end;

function TProblemsViewTests.AllFilter: TTyProblemsFilter;
begin
  Result := Default(TTyProblemsFilter);
  Result.Severities := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Result.ProducerName := 'FPC';
  Result.LifecycleName := 'Build';
end;

procedure TProblemsViewTests.Render(const AFilter: TTyProblemsFilter);
begin
  FView.Render(FProjection, AFilter, Default(TTyProblemsContext));
end;

procedure TProblemsViewTests.GroupsAndEntriesFollowTheMemoOrder;
var
  Severities: TCompilerDiagnosticSeverities;
  Row: Integer;
begin
  Render(AllFilter);
  Severities := AllFilter.Severities;
  AssertEquals('two headers and three entries are five rows', 5,
    FView.RowCount);
  AssertEquals('row 0 is the alpha header',
    FProjection.GroupHeaderText(0, Severities),
    FSurface.TextOf(FView.NodeForRow(0)));
  AssertEquals('row 1 is its first entry',
    FProjection.GroupedRowText(0, 0, Severities),
    FSurface.TextOf(FView.NodeForRow(1)));
  AssertEquals('row 3 is the beta header',
    FProjection.GroupHeaderText(1, Severities),
    FSurface.TextOf(FView.NodeForRow(3)));
  AssertEquals('entries sit under their header', FView.NodeForRow(0),
    FSurface.ParentOf(FView.NodeForRow(2)));
  for Row := 0 to FView.RowCount - 1 do
    AssertEquals('row ' + IntToStr(Row) + ' maps back', Row,
      FView.RowForNode(FView.NodeForRow(Row)));
  AssertEquals('a header leads to its file', 'D:\work\alpha.pas',
    FView.GroupFileForNode(FView.NodeForRow(0)));
  AssertEquals('an entry is no group', '',
    FView.GroupFileForNode(FView.NodeForRow(1)));
end;

procedure TProblemsViewTests.ACollapsedGroupHasNoEntryRows;
var
  Header: TTyTreeNodeId;
  Children: TTyTreeNodeIds;
begin
  FProjection.ToggleGroupCollapsed('D:\work\alpha.pas');
  Render(AllFilter);
  AssertEquals('alpha collapses to its header', 3, FView.RowCount);
  Header := FView.NodeForRow(0);
  AssertFalse('the header node is collapsed', FSurface.ExpandedOf(Header));
  Children := FSurface.ChildrenOf(Header);
  AssertEquals('its entries stay as nodes so the chevron can open it', 2,
    Length(Children));
  AssertEquals('but they are no rows', -1, FView.RowForNode(Children[0]));
  AssertEquals('row 1 is the beta header', 'D:\work\beta.pas',
    FView.GroupFileForNode(FView.NodeForRow(1)));
  AssertTrue('the beta header is expanded',
    FSurface.ExpandedOf(FView.NodeForRow(1)));
end;

procedure TProblemsViewTests.TheTextFilterKeepsAHeaderWithAMatch;
var
  Filter: TTyProblemsFilter;
  Roots: TTyTreeNodeIds;
begin
  Filter := AllFilter;
  Filter.Text := 'second WARNING';
  Render(Filter);
  Roots := FSurface.ChildrenOf(TyNoTreeNode);
  AssertEquals('only the file with a match keeps its header', 1,
    Length(Roots));
  AssertEquals('with only the matching entry', 1,
    Length(FSurface.ChildrenOf(Roots[0])));
  AssertEquals('which keeps its unfiltered row', 2,
    FView.RowForNode(FSurface.ChildrenOf(Roots[0])[0]));
  AssertEquals('a hidden row has no node', TyNoTreeNode, FView.NodeForRow(1));
  AssertEquals('the rows are those the model counts', 5, FView.RowCount);
end;

procedure TProblemsViewTests.TheTextFilterMatchesTheFileName;
var
  Filter: TTyProblemsFilter;
  Roots: TTyTreeNodeIds;
begin
  Filter := AllFilter;
  Filter.Text := 'BETA.pas';
  Render(Filter);
  Roots := FSurface.ChildrenOf(TyNoTreeNode);
  AssertEquals('the file whose name matches is kept', 1, Length(Roots));
  AssertEquals('with all its entries', 1, Length(FSurface.ChildrenOf(Roots[0])));
  AssertEquals('it is beta', 'D:\work\beta.pas',
    FView.GroupFileForNode(Roots[0]));
end;

procedure TProblemsViewTests.SeverityPicksTheIcon;
begin
  Render(AllFilter);
  AssertTrue('an error has an icon', FSurface.IconOf(FView.NodeForRow(1)) <> '');
  AssertTrue('an error and a warning look different',
    FSurface.IconOf(FView.NodeForRow(1)) <>
    FSurface.IconOf(FView.NodeForRow(2)));
  AssertEquals('two errors look alike', FSurface.IconOf(FView.NodeForRow(1)),
    FSurface.IconOf(FView.NodeForRow(4)));
end;

procedure TProblemsViewTests.NothingMatchingShowsNoNodes;
var
  Filter: TTyProblemsFilter;
begin
  Filter := AllFilter;
  Filter.Text := 'no such problem';
  Render(Filter);
  AssertEquals('no node is shown, so the tree says it is empty', 0,
    FSurface.Count);
  AssertEquals('the model still counts its rows', 5, FView.RowCount);
  AssertEquals('none of which has a node', TyNoTreeNode, FView.NodeForRow(0));
end;

procedure TProblemsViewTests.HundredsOfProblemsInABigProjectRenderInsideAPoll;
var
  Context: TTyProblemsContext;
  Elapsed, Started: QWord;
  Filter: TTyProblemsFilter;
  Index: Integer;
  Units: TStringList;
begin
  FProjection.Clear;
  Units := TStringList.Create;
  try
    for Index := 0 to 199 do
      Units.Add('D:\work\unit' + IntToStr(Index) + '.pas');
    for Index := 0 to 399 do
      AddProblem('D:\work\unit' + IntToStr(Index mod 40) + '.pas', Index + 1,
        cdsHint, 'Hint number ' + IntToStr(Index));
    Filter := AllFilter;
    Filter.ProjectOnly := True;
    Context := Default(TTyProblemsContext);
    Context.ProjectUnits := Units;
    Started := GetTickCount64;
    AssertEquals('forty headers and four hundred entries', 440,
      FView.RowTotal(FProjection, Filter, Context));
    FView.Render(FProjection, Filter, Context);
    Elapsed := GetTickCount64 - Started;
    AssertEquals('every row is rendered', 440, FView.RowCount);
    AssertEquals('row 0 is the first file''s header',
      FProjection.GroupHeaderTextInProject(0, Filter.Severities, Units),
      FSurface.TextOf(FView.NodeForRow(0)));
    AssertEquals('row 1 is the first hint of the first file',
      FProjection.GroupedRowTextInProject(0, 0, Filter.Severities, Units),
      FSurface.TextOf(FView.NodeForRow(1)));
    AssertEquals('row 11 is the second file''s header',
      FProjection.GroupHeaderTextInProject(1, Filter.Severities, Units),
      FSurface.TextOf(FView.NodeForRow(11)));
    AssertTrue('four hundred problems in a two-hundred-unit project count ' +
      'and render inside a poll: ' + IntToStr(Elapsed) + 'ms', Elapsed < 500);
  finally
    Units.Free;
  end;
end;

procedure TProblemsViewTests.OpeningTheLastProblemOfABigBuildTakesOnePass;
var
  Diagnostic: TCompilerDiagnostic;
  Elapsed, Started: QWord;
  Index, LastRow, OutputRow: Integer;
  IsHeader: Boolean;
  Severities: TCompilerDiagnosticSeverities;
  Units: TStringList;
begin
  FProjection.Clear;
  for Index := 0 to 1999 do
    AddProblem('D:\work\unit' + IntToStr(Index mod 200) + '.pas', Index + 1,
      cdsHint, 'Hint number ' + IntToStr(Index));
  Severities := AllFilter.Severities;
  LastRow := 200 + 2000 - 1;
  Units := TStringList.Create;
  try
    for Index := 0 to 199 do
      Units.Add('D:\work\unit' + IntToStr(Index) + '.pas');
    Started := GetTickCount64;
    AssertTrue('the last row is a problem', FProjection.TryMemoLine(LastRow,
      Severities, IsHeader, Diagnostic, OutputRow));
    AssertFalse('and not a header', IsHeader);
    AssertEquals('the last hint of the last file', 'Hint number 1999',
      Diagnostic.MessageText);
    AssertTrue('the project scope finds it too',
      FProjection.TryMemoLineInProject(LastRow, Severities, Units, IsHeader,
      Diagnostic, OutputRow));
    AssertEquals('the same hint', 'Hint number 1999', Diagnostic.MessageText);
    AssertTrue('the last header toggles',
      FProjection.ToggleMemoHeader(LastRow - 10, Severities));
    Elapsed := GetTickCount64 - Started;
    AssertTrue('the last file is collapsed',
      FProjection.IsGroupCollapsed('D:\work\unit199.pas'));
    AssertTrue('two thousand problems in two hundred files are looked up ' +
      'inside a poll: ' + IntToStr(Elapsed) + 'ms', Elapsed < 500);
  finally
    Units.Free;
  end;
end;

procedure TProblemsViewTests.TheRevisionMovesOnlyWhenTheProblemsChange;
var
  Before: Int64;
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
begin
  Before := FProjection.Revision;
  Render(AllFilter);
  FProjection.TryMemoLine(1, AllFilter.Severities, IsHeader, Diagnostic,
    OutputRow);
  AssertEquals('reading leaves the revision', Before, FProjection.Revision);
  AddProblem('D:\work\gamma.pas', 1, cdsHint, 'Gamma hint');
  AssertTrue('a new problem moves it', FProjection.Revision > Before);
  Before := FProjection.Revision;
  FProjection.ToggleGroupCollapsed('D:\work\alpha.pas');
  AssertTrue('collapsing a file moves it', FProjection.Revision > Before);
  Before := FProjection.Revision;
  FProjection.SetTargetMapping('/remote/', 'D:\work\');
  AssertTrue('a target mapping moves it', FProjection.Revision > Before);
  Before := FProjection.Revision;
  FProjection.Clear;
  AssertTrue('clearing moves it', FProjection.Revision > Before);
end;

initialization
  RegisterTest(TProblemsViewTests);
end.
