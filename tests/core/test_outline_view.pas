unit test_outline_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.protocol,
  tyfpcode.ui.outlineview;

type
  TFakeOutlineSurface = class(TInterfacedObject, ITyOutlineSurface)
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

  TOutlineViewTests = class(TTestCase)
  private
    function SampleItems: TTyLangItems;
  published
    procedure RenderListsEverySymbol;
    procedure RenderOfNothingSaysSo;
    procedure RenderKeepsEachSymbolsLine;
    procedure RenderBracketsEveryUpdate;
    procedure AnUnavailableOutlineStatesItsReason;
    procedure LineForARowOutsideTheListIsZero;
  end;

implementation

constructor TFakeOutlineSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeOutlineSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeOutlineSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeOutlineSurface.BeginUpdate;
begin
  Inc(FBeginCount);
end;

procedure TFakeOutlineSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeOutlineSurface.EndUpdate;
begin
  Inc(FEndCount);
end;

function TOutlineViewTests.SampleItems: TTyLangItems;
begin
  SetLength(Result, 3);
  Result[0].Text := 'TRefsTarget';
  Result[0].Line := 8;
  Result[1].Text := 'Wanted';
  Result[1].Line := 10;
  Result[2].Text := 'PlainWanted';
  Result[2].Line := 13;
end;

procedure TOutlineViewTests.RenderListsEverySymbol;
var
  Surface: TFakeOutlineSurface;
  SurfaceRef: ITyOutlineSurface;
  View: TTyOutlineView;
begin
  Surface := TFakeOutlineSurface.Create;
  SurfaceRef := Surface;
  View := TTyOutlineView.Create(SurfaceRef);
  try
    View.Render(SampleItems);
    AssertEquals('a heading plus three symbols', 4, Surface.Rows.Count);
    AssertEquals('the heading counts them',
      Format(OutlineHeadingFormat, [3]), Surface.Rows[0]);
    AssertTrue('the first symbol is listed',
      Surface.Rows.IndexOf(OutlineRowIndent + 'TRefsTarget') > 0);
    AssertTrue('the last symbol is listed',
      Surface.Rows.IndexOf(OutlineRowIndent + 'PlainWanted') > 0);
  finally
    View.Free;
  end;
end;

procedure TOutlineViewTests.RenderOfNothingSaysSo;
var
  Empty: TTyLangItems;
  Surface: TFakeOutlineSurface;
  SurfaceRef: ITyOutlineSurface;
  View: TTyOutlineView;
begin
  Surface := TFakeOutlineSurface.Create;
  SurfaceRef := Surface;
  View := TTyOutlineView.Create(SurfaceRef);
  try
    SetLength(Empty, 0);
    View.Render(Empty);
    AssertEquals('exactly one row explains the empty state', 1,
      Surface.Rows.Count);
    AssertEquals('and it names itself', OutlineHeadingEmpty,
      Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TOutlineViewTests.RenderKeepsEachSymbolsLine;
var
  Surface: TFakeOutlineSurface;
  SurfaceRef: ITyOutlineSurface;
  View: TTyOutlineView;
begin
  Surface := TFakeOutlineSurface.Create;
  SurfaceRef := Surface;
  View := TTyOutlineView.Create(SurfaceRef);
  try
    View.Render(SampleItems);
    AssertEquals('the heading navigates nowhere', 0, View.LineForRow(0));
    AssertEquals('the first symbol keeps its line', 8, View.LineForRow(1));
    AssertEquals('the second keeps its line', 10, View.LineForRow(2));
    AssertEquals('the third keeps its line', 13, View.LineForRow(3));
  finally
    View.Free;
  end;
end;

procedure TOutlineViewTests.RenderBracketsEveryUpdate;
var
  Empty: TTyLangItems;
  Surface: TFakeOutlineSurface;
  SurfaceRef: ITyOutlineSurface;
  View: TTyOutlineView;
begin
  Surface := TFakeOutlineSurface.Create;
  SurfaceRef := Surface;
  View := TTyOutlineView.Create(SurfaceRef);
  try
    SetLength(Empty, 0);
    View.Render(SampleItems);
    View.Render(Empty);
    View.RenderUnavailable('no project');
    AssertEquals('every render begins an update', 3, Surface.BeginCount);
    AssertEquals('and every one ends it', 3, Surface.EndCount);
  finally
    View.Free;
  end;
end;

procedure TOutlineViewTests.AnUnavailableOutlineStatesItsReason;
var
  Surface: TFakeOutlineSurface;
  SurfaceRef: ITyOutlineSurface;
  View: TTyOutlineView;
begin
  Surface := TFakeOutlineSurface.Create;
  SurfaceRef := Surface;
  View := TTyOutlineView.Create(SurfaceRef);
  try
    View.RenderUnavailable('no project is open');
    AssertEquals('one row carries the reason', 1, Surface.Rows.Count);
    AssertTrue('and it is the reason given',
      Pos('no project is open', Surface.Rows[0]) > 0);
  finally
    View.Free;
  end;
end;

procedure TOutlineViewTests.LineForARowOutsideTheListIsZero;
var
  Surface: TFakeOutlineSurface;
  SurfaceRef: ITyOutlineSurface;
  View: TTyOutlineView;
begin
  Surface := TFakeOutlineSurface.Create;
  SurfaceRef := Surface;
  View := TTyOutlineView.Create(SurfaceRef);
  try
    View.Render(SampleItems);
    AssertEquals('a negative row navigates nowhere', 0, View.LineForRow(-1));
    AssertEquals('nor does one past the end', 0, View.LineForRow(99));
  finally
    View.Free;
  end;
end;

initialization
  RegisterTest(TOutlineViewTests);

end.
