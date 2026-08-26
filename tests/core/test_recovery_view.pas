unit test_recovery_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.recovery, tyfpcode.ui.recoveryview;

type
  TFakeRecoverySurface = class(TInterfacedObject, ITyRecoverySurface)
  private
    FClearCount: Integer;
    FRows: TStringList;
    FUpdateDepth: Integer;
    FMaximumUpdateDepth: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property ClearCount: Integer read FClearCount;
    property MaximumUpdateDepth: Integer read FMaximumUpdateDepth;
    property Rows: TStringList read FRows;
    property UpdateDepth: Integer read FUpdateDepth;
  end;

  TRecoveryViewTests = class(TTestCase)
  private
    FSurface: TFakeRecoverySurface;
    FSurfaceRef: ITyRecoverySurface;
    FView: TTyRecoveryView;
    function SampleRow(const AName: string;
      AState: TTyRecoveryState; ALineDelta: Integer): TTyRecoveryRow;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnEmptyModelRendersTheNothingToRecoverHeading;
    procedure EachRowRendersItsIdentityAndItsReason;
    procedure APositiveLineDeltaReadsAsMoreAndANegativeOneAsFewer;
    procedure AZeroLineDeltaSaysSoRatherThanSayingMore;
    procedure ARowNeedingNoActionStillRendersItsReason;
    procedure EachRenderClearsTheSurfaceAndBracketsOneUpdate;
    procedure ARenderOverManyRowsGrowsPastTheInitialCapacity;
  end;

implementation

constructor TFakeRecoverySurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeRecoverySurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeRecoverySurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeRecoverySurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
  if FUpdateDepth > FMaximumUpdateDepth then
    FMaximumUpdateDepth := FUpdateDepth;
end;

procedure TFakeRecoverySurface.Clear;
begin
  Inc(FClearCount);
  FRows.Clear;
end;

procedure TFakeRecoverySurface.EndUpdate;
begin
  Dec(FUpdateDepth);
end;

procedure TRecoveryViewTests.SetUp;
begin
  inherited SetUp;
  FSurface := TFakeRecoverySurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyRecoveryView.Create(FSurfaceRef);
end;

procedure TRecoveryViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  inherited TearDown;
end;

function TRecoveryViewTests.SampleRow(const AName: string;
  AState: TTyRecoveryState; ALineDelta: Integer): TTyRecoveryRow;
begin
  Result := Default(TTyRecoveryRow);
  Result.DocumentPath := 'C:\work\' + AName;
  Result.JournalPath := 'C:\state\journal\abcdef.journal';
  Result.WorkspaceId := 'ws-aaaa';
  Result.SnapshotUnix := 1787000000;
  Result.State := AState;
  Result.LineDelta := ALineDelta;
end;

procedure TRecoveryViewTests.AnEmptyModelRendersTheNothingToRecoverHeading;
var
  Rows: array of TTyRecoveryRow;
begin
  SetLength(Rows, 0);
  FView.Render(Rows);
  AssertEquals('one heading is rendered', 1, FView.RowCount);
  AssertEquals(RecoveryHeadingNothingToRecover, FView[0]);
  AssertEquals('the empty render balances its update too', 0,
    FSurface.UpdateDepth);
end;

procedure TRecoveryViewTests.EachRowRendersItsIdentityAndItsReason;
var
  Rows: array of TTyRecoveryRow;
begin
  SetLength(Rows, 1);
  Rows[0] := SampleRow('first.pas', trsFileUnchanged, 2);
  FView.Render(Rows);
  AssertEquals('a heading and two lines for one row', 3, FView.RowCount);
  AssertEquals(RecoveryHeadingTitle, FView[0]);
  AssertTrue('the identity line names the file',
    Pos('first.pas', FView[1]) > 0);
  AssertTrue('and carries the snapshot time',
    Pos('snapshot ', FView[1]) > 0);
  AssertEquals('the reason line is the state message',
    '    ' + RecoveryMessageFileUnchanged, FView[2]);
end;

procedure TRecoveryViewTests.APositiveLineDeltaReadsAsMoreAndANegativeOneAsFewer;
var
  Rows: array of TTyRecoveryRow;
begin
  SetLength(Rows, 2);
  Rows[0] := SampleRow('first.pas', trsFileUnchanged, 2);
  Rows[1] := SampleRow('second.pas', trsFileUnchanged, -3);
  FView.Render(Rows);
  AssertTrue('a positive delta reads as more',
    Pos('2 unsaved lines more', FView[1]) > 0);
  AssertTrue('a negative delta reads as fewer',
    Pos('3 unsaved lines fewer', FView[3]) > 0);
end;

procedure TRecoveryViewTests.AZeroLineDeltaSaysSoRatherThanSayingMore;
var
  Rows: array of TTyRecoveryRow;
begin
  SetLength(Rows, 1);
  Rows[0] := SampleRow('first.pas', trsFileChanged, 0);
  FView.Render(Rows);
  AssertTrue('a zero delta reads as the same line count',
    Pos('same line count', FView[1]) > 0);
  AssertEquals('and it is never rendered as a count of lines', 0,
    Pos('0 unsaved lines', FView[1]));
  AssertEquals('the delta text itself is the same line count',
    RecoveryDeltaSame, RecoveryDeltaText(0));
end;

procedure TRecoveryViewTests.ARowNeedingNoActionStillRendersItsReason;
var
  Rows: array of TTyRecoveryRow;
begin
  SetLength(Rows, 1);
  Rows[0] := SampleRow('first.pas', trsIdentical, 0);
  FView.Render(Rows);
  AssertEquals('a heading and two lines even for a resolved row', 3,
    FView.RowCount);
  AssertEquals('the reason line explains why it needs nothing',
    '    ' + RecoveryMessageIdentical, FView[2]);
end;

procedure TRecoveryViewTests.EachRenderClearsTheSurfaceAndBracketsOneUpdate;
var
  Rows: array of TTyRecoveryRow;
begin
  SetLength(Rows, 1);
  Rows[0] := SampleRow('first.pas', trsFileUnchanged, 1);
  FView.Render(Rows);
  FView.Render(Rows);
  AssertEquals('each render clears the surface', 2, FSurface.ClearCount);
  AssertEquals('only the latest render survives', 3, FView.RowCount);
  AssertEquals('the surface holds the same rows', 3, FSurface.Rows.Count);
  AssertEquals('the update is balanced', 0, FSurface.UpdateDepth);
  AssertEquals('and never nests', 1, FSurface.MaximumUpdateDepth);
end;

procedure TRecoveryViewTests.ARenderOverManyRowsGrowsPastTheInitialCapacity;
var
  I: Integer;
  Rows: array of TTyRecoveryRow;
begin
  SetLength(Rows, 40);
  for I := 0 to High(Rows) do
    Rows[I] := SampleRow(Format('unit%d.pas', [I]), trsFileUnchanged, I);
  FView.Render(Rows);
  AssertEquals('a heading and two lines for every row', 81, FView.RowCount);
  AssertEquals('the surface received every one of them', 81,
    FSurface.Rows.Count);
  AssertTrue('the last row survived the growth',
    Pos('unit39.pas', FView[79]) > 0);
end;

initialization
  RegisterTest(TRecoveryViewTests);

end.
