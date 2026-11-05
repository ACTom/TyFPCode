unit test_project_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.project,
  tyfpcode.core.projectgroup, tyfpcode.core.package,
  tyfpcode.core.workspacegraph, tyfpcode.lazarus.lpgprovider,
  tyfpcode.lazarus.lpkprovider, tyfpcode.ui.projectview, test_support;

type
  TFakeProjectSurface = class(TInterfacedObject, ITyProjectSurface)
  private
    FBeginCount: Integer;
    FEndCount: Integer;
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property BeginCount: Integer read FBeginCount;
    property EndCount: Integer read FEndCount;
    property Rows: TStringList read FRows;
  end;

  TProjectViewTests = class(TTestCase)
  private
    function BuildProject: TTyProject;
  published
    procedure RenderShowsTitleUnitsAndPackages;
    procedure RenderMarksAMissingUnit;
    procedure UnitRowsCarryTheirFilePaths;
    procedure RenderOfNoProjectSaysSo;
    procedure RenderBracketsEveryUpdate;
    procedure RowsAreReadableWithoutASurface;
    procedure WorkspaceListsGroupTargetsWithTheirModes;
    procedure WorkspaceListsPackageFilesAndRequires;
    procedure WorkspaceMarksUnresolvedNodesWithRepairText;
    procedure WorkspaceOfNothingSaysSo;
    procedure GenerationsListFingerprintWithLogPath;
  end;

implementation

constructor TFakeProjectSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeProjectSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeProjectSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeProjectSurface.BeginUpdate;
begin
  Inc(FBeginCount);
end;

procedure TFakeProjectSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeProjectSurface.EndUpdate;
begin
  Inc(FEndCount);
end;

function TProjectViewTests.BuildProject: TTyProject;
begin
  Result := TTyProject.Create('D:\work\demo\demo.lpi', 'D:\work\demo', '');
  Result.SetTitle('demo');
  Result.AddUnit('D:\work\demo\demo.lpr', '', True);
  Result.AddUnit('D:\work\demo\helper.pas', 'helper', True);
  Result.AddBuildMode('Debug', True, '');
  Result.AddPackage('LCL');
end;

procedure TProjectViewTests.RenderShowsTitleUnitsAndPackages;
var
  Project: TTyProject;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  Project := BuildProject;
  try
    View.Render(Project);
    AssertEquals('The heading names the project',
      Format(ProjectHeadingFormat, ['demo']), Surface.Rows[0]);
    AssertTrue('A declared unit is shown by its file name',
      Surface.Rows.IndexOf(ProjectRowIndent + 'demo.lpr') > 0);
    AssertTrue('A package is shown',
      Surface.Rows.IndexOf(ProjectRowIndent + 'LCL') > 0);
    AssertTrue('The default build mode is marked',
      Surface.Rows.IndexOf(ProjectRowIndent + 'Debug' +
        ProjectDefaultSuffix) > 0);
  finally
    Project.Free;
    View.Free;
  end;
end;

procedure TProjectViewTests.RenderMarksAMissingUnit;
var
  Project: TTyProject;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  Project := TTyProject.Create('D:\work\gap\gap.lpi', 'D:\work\gap', '');
  try
    Project.SetTitle('gap');
    Project.AddUnit('D:\work\gap\absent.pas', '', False);
    View.Render(Project);
    AssertTrue('A missing unit is marked, not hidden',
      Surface.Rows.IndexOf(ProjectRowIndent + 'absent.pas' +
        ProjectMissingSuffix) > 0);
  finally
    Project.Free;
    View.Free;
  end;
end;

procedure TProjectViewTests.UnitRowsCarryTheirFilePaths;
var
  Found: Boolean;
  Index: Integer;
  Project: TTyProject;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  UnitPath: string;
  View: TTyProjectView;
begin
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  Project := BuildProject;
  try
    View.Render(Project);
    Found := False;
    for Index := 0 to View.RowCount - 1 do
      if View.TryPathForRow(Index, UnitPath) and
        SameFileName(UnitPath, 'D:\work\demo\helper.pas') then
        Found := True;
    AssertTrue('a unit row resolves to its file path', Found);
  finally
    Project.Free;
    View.Free;
  end;
end;

procedure TProjectViewTests.RenderOfNoProjectSaysSo;
var
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    View.Render(nil);
    AssertEquals('Exactly one row explains the empty state', 1,
      Surface.Rows.Count);
    AssertEquals('The empty state names itself', ProjectHeadingNoProject,
      Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TProjectViewTests.RenderBracketsEveryUpdate;
var
  Project: TTyProject;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  Project := BuildProject;
  try
    View.Render(Project);
    View.Render(nil);
    AssertEquals('Every render begins an update', 2, Surface.BeginCount);
    AssertEquals('Every render ends its update', 2, Surface.EndCount);
  finally
    Project.Free;
    View.Free;
  end;
end;

procedure TProjectViewTests.RowsAreReadableWithoutASurface;
var
  Project: TTyProject;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  Project := BuildProject;
  try
    View.Render(Project);
    AssertEquals('The view keeps what it rendered', Surface.Rows.Count,
      View.RowCount);
    AssertEquals('Row zero matches the surface', Surface.Rows[0], View[0]);
  finally
    Project.Free;
    View.Free;
  end;
end;

function OpenGroupFixture(out AGroup: TTyProjectGroup): Boolean;
var
  ErrorReason: string;
begin
  Result := TTyLpgProvider.TryOpen(LpgFixturePath('group_two.lpg'), AGroup,
    ErrorReason);
end;

function OpenPackageFixture(out APackage: TTyPackage): Boolean;
var
  ErrorReason: string;
begin
  Result := TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), APackage,
    ErrorReason);
end;

procedure TProjectViewTests.WorkspaceListsGroupTargetsWithTheirModes;
var
  Graph: TTyWorkspaceGraph;
  Group: TTyProjectGroup;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  AssertTrue('group_two.lpg must open', OpenGroupFixture(Group));
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    Graph.AddGroup(Group);
    View.RenderWorkspace(nil, Graph);
    AssertTrue('the group is listed',
      Surface.Rows.IndexOf('Group - group_two.lpg') >= 0);
    AssertTrue('the first target is listed with its modes',
      Surface.Rows.IndexOf('  alpha.lpi [Default, Release]') >= 0);
    AssertTrue('the second target is listed with its mode',
      Surface.Rows.IndexOf('  beta.lpi [Debug]') >= 0);
  finally
    View.Free;
    Graph.Free;
  end;
end;

procedure TProjectViewTests.WorkspaceListsPackageFilesAndRequires;
var
  Graph: TTyWorkspaceGraph;
  Package: TTyPackage;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  AssertTrue('minimal.lpk must open', OpenPackageFixture(Package));
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    Graph.AddPackage(Package);
    View.RenderWorkspace(nil, Graph);
    AssertTrue('the package is listed',
      Surface.Rows.IndexOf('Package - TestPkg') >= 0);
    AssertTrue('a package file is listed',
      Surface.Rows.IndexOf('  unitone.pas') >= 0);
    AssertTrue('a missing package file is marked',
      Surface.Rows.IndexOf('  missingunit.pas - missing') >= 0);
    AssertTrue('a required package is listed',
      Surface.Rows.IndexOf('  requires LazUtils') >= 0);
  finally
    View.Free;
    Graph.Free;
  end;
end;

procedure TProjectViewTests.WorkspaceMarksUnresolvedNodesWithRepairText;
var
  Graph: TTyWorkspaceGraph;
  Project: TTyProject;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Project := TTyProject.Create('D:\work\demo\demo.lpi', 'D:\work\demo', '');
  Project.SetTitle('demo');
  Project.AddPackage('GonePkg');
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    Graph.AddProject(Project);
    View.RenderWorkspace(nil, Graph);
    AssertTrue('the unresolved section is listed',
      Surface.Rows.IndexOf('Unresolved packages') >= 0);
    AssertTrue('the unresolved node carries repair text',
      Surface.Rows.IndexOf(
        '  GonePkg requested by demo.lpi - unresolved, open the providing package') >= 0);
  finally
    View.Free;
    Graph.Free;
  end;
end;

procedure TProjectViewTests.WorkspaceOfNothingSaysSo;
var
  Graph: TTyWorkspaceGraph;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    View.RenderWorkspace(nil, Graph);
    AssertEquals('Exactly one row explains the empty workspace', 1,
      Surface.Rows.Count);
    AssertEquals('The empty workspace names itself', ProjectHeadingNoProject,
      Surface.Rows[0]);
  finally
    View.Free;
    Graph.Free;
  end;
end;

procedure TProjectViewTests.GenerationsListFingerprintWithLogPath;
const
  GenerationFingerprint = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=chart@rev1|opts=-O1';
var
  Generations: TTyDesignerGenerationRows;
  Graph: TTyWorkspaceGraph;
  Surface: TFakeProjectSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeProjectSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    SetLength(Generations, 1);
    Generations[0].Fingerprint := GenerationFingerprint;
    Generations[0].OutputDirectory := 'D:\fake\generation-1';
    Generations[0].LogPath := 'D:\fake\generation-1\generation.log';
    Generations[0].Health := dghFailedView;
    Generations[0].Reason := 'the class "TChartWidget" was not registered';
    View.RenderWorkspaceWithGenerations(nil, Graph, nil, Generations);
    AssertTrue('the generation section is listed',
      Surface.Rows.IndexOf('Designer generations') >= 0);
    AssertTrue('the fingerprint is listed',
      Pos(GenerationFingerprint, Surface.Rows.Text) > 0);
    AssertTrue('the failing class is listed',
      Pos('TChartWidget', Surface.Rows.Text) > 0);
    AssertTrue('the log path is listed',
      Pos('generation.log', Surface.Rows.Text) > 0);
  finally
    View.Free;
    Graph.Free;
  end;
end;

initialization
  RegisterTest(TProjectViewTests);

end.
