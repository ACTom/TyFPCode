unit test_search_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.workspacesearch, tyfpcode.ui.searchview;

type
  TFakeSearchSurface = class(TInterfacedObject, ITySearchSurface)
  private
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property Rows: TStringList read FRows;
  end;

  TSearchViewTests = class(TTestCase)
  private
    function TwoFileReport: TTyWorkspaceSearchReport;
  published
    procedure RenderListsEveryMatchWithItsPosition;
    procedure RenderOfNoMatchesSaysSo;
    procedure RenderOfAnEmptyNeedleSaysSo;
    procedure RowsAreReadableWithoutASurface;
  end;

implementation

constructor TFakeSearchSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeSearchSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeSearchSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeSearchSurface.BeginUpdate;
begin
end;

procedure TFakeSearchSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeSearchSurface.EndUpdate;
begin
end;

function TSearchViewTests.TwoFileReport: TTyWorkspaceSearchReport;
begin
  Result := Default(TTyWorkspaceSearchReport);
  SetLength(Result.Files, 2);
  Result.Files[0] := 'D:\work\demo\alpha.pas';
  Result.Files[1] := 'D:\work\demo\beta.pas';
  SetLength(Result.Results, 2);
  Result.Results[0].Path := 'D:\work\demo\alpha.pas';
  Result.Results[0].Line := 3;
  Result.Results[0].Column := 7;
  Result.Results[0].Length := 5;
  Result.Results[1].Path := 'D:\work\demo\beta.pas';
  Result.Results[1].Line := 11;
  Result.Results[1].Column := 2;
  Result.Results[1].Length := 5;
end;

procedure TSearchViewTests.RenderListsEveryMatchWithItsPosition;
var
  Surface: TFakeSearchSurface;
  SurfaceRef: ITySearchSurface;
  View: TTySearchView;
begin
  Surface := TFakeSearchSurface.Create;
  SurfaceRef := Surface;
  View := TTySearchView.Create(SurfaceRef);
  try
    View.Render(TwoFileReport, 'Wanted');
    AssertEquals('The heading names the needle',
      Format(SearchHeadingFormat, ['Wanted']), Surface.Rows[0]);
    AssertTrue('The first file match is listed',
      Surface.Rows.IndexOf('D:\work\demo\alpha.pas(3,7)') > 0);
    AssertTrue('The second file match is listed',
      Surface.Rows.IndexOf('D:\work\demo\beta.pas(11,2)') > 0);
  finally
    View.Free;
  end;
end;

procedure TSearchViewTests.RenderOfNoMatchesSaysSo;
var
  Report: TTyWorkspaceSearchReport;
  Surface: TFakeSearchSurface;
  SurfaceRef: ITySearchSurface;
  View: TTySearchView;
begin
  Report := Default(TTyWorkspaceSearchReport);
  Surface := TFakeSearchSurface.Create;
  SurfaceRef := Surface;
  View := TTySearchView.Create(SurfaceRef);
  try
    View.Render(Report, 'Missing');
    AssertTrue('An empty result says so',
      Surface.Rows.IndexOf(SearchNoMatch) > 0);
  finally
    View.Free;
  end;
end;

procedure TSearchViewTests.RenderOfAnEmptyNeedleSaysSo;
var
  Report: TTyWorkspaceSearchReport;
  Surface: TFakeSearchSurface;
  SurfaceRef: ITySearchSurface;
  View: TTySearchView;
begin
  Report := Default(TTyWorkspaceSearchReport);
  Surface := TFakeSearchSurface.Create;
  SurfaceRef := Surface;
  View := TTySearchView.Create(SurfaceRef);
  try
    View.Render(Report, '');
    AssertEquals('Exactly one row explains the empty needle', 1,
      Surface.Rows.Count);
    AssertEquals('The empty needle names itself', SearchHeadingEmpty,
      Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TSearchViewTests.RowsAreReadableWithoutASurface;
var
  Surface: TFakeSearchSurface;
  SurfaceRef: ITySearchSurface;
  View: TTySearchView;
begin
  Surface := TFakeSearchSurface.Create;
  SurfaceRef := Surface;
  View := TTySearchView.Create(SurfaceRef);
  try
    View.Render(TwoFileReport, 'Wanted');
    AssertEquals('The view keeps what it rendered', Surface.Rows.Count,
      View.RowCount);
    AssertEquals('Row zero matches the surface', Surface.Rows[0], View[0]);
  finally
    View.Free;
  end;
end;

initialization
  RegisterTest(TSearchViewTests);

end.
