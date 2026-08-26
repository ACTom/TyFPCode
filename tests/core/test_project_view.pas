unit test_project_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.project,
  tyfpcode.ui.projectview;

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
    procedure RenderOfNoProjectSaysSo;
    procedure RenderBracketsEveryUpdate;
    procedure RowsAreReadableWithoutASurface;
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

initialization
  RegisterTest(TProjectViewTests);

end.
