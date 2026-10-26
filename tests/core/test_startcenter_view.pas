unit test_startcenter_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.capability, tyfpcode.core.startcentersurface;

type
  TFakeStartCenterSurface = class(TInterfacedObject, ITyStartCenterSurface)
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

  TStartCenterViewTests = class(TTestCase)
  private
    FSurface: TFakeStartCenterSurface;
    FSurfaceRef: ITyStartCenterSurface;
    FView: TTyStartCenterView;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BeginRefreshClearsEveryRow;
    procedure ACapabilityRowNamesItsCapabilityHealthAndReason;
    procedure ARepairHintIsRenderedOnlyWhenItExists;
    procedure HeadingsAreRenderedWithoutIndent;
    procedure RowsAreReadableByIndex;
    procedure RefreshBracketsTheSurfaceUpdate;
    procedure LongDetailRowsFoldOntoContinuationIndent;
  end;

implementation

constructor TFakeStartCenterSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeStartCenterSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeStartCenterSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeStartCenterSurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
  if FUpdateDepth > FMaximumUpdateDepth then
    FMaximumUpdateDepth := FUpdateDepth;
end;

procedure TFakeStartCenterSurface.Clear;
begin
  Inc(FClearCount);
  FRows.Clear;
end;

procedure TFakeStartCenterSurface.EndUpdate;
begin
  Dec(FUpdateDepth);
end;

procedure TStartCenterViewTests.SetUp;
begin
  inherited SetUp;
  FSurface := TFakeStartCenterSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyStartCenterView.Create(FSurfaceRef);
end;

procedure TStartCenterViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  inherited TearDown;
end;

procedure TStartCenterViewTests.BeginRefreshClearsEveryRow;
begin
  FView.BeginRefresh;
  FView.AppendHeading('First pass');
  FView.EndRefresh;
  FView.BeginRefresh;
  FView.AppendHeading('Second pass');
  FView.EndRefresh;
  AssertEquals('each refresh clears the surface', 2, FSurface.ClearCount);
  AssertEquals('only the latest pass survives', 1, FView.RowCount);
  AssertEquals('Second pass', FView[0]);
  AssertEquals('the surface holds the same single row', 1,
    FSurface.Rows.Count);
end;

procedure TStartCenterViewTests.ACapabilityRowNamesItsCapabilityHealthAndReason;
begin
  FView.BeginRefresh;
  FView.AppendCapability(MakeCapabilityReport(tciRun, tchMissing,
    'Running needs a working compiler.', ''));
  FView.EndRefresh;
  AssertEquals('  Run: Missing - Running needs a working compiler.',
    FView[0]);
end;

procedure TStartCenterViewTests.ARepairHintIsRenderedOnlyWhenItExists;
begin
  FView.BeginRefresh;
  FView.AppendCapability(MakeCapabilityReport(tciRun, tchMissing,
    'Running needs a working compiler.', 'Install Free Pascal 3.2.0.'));
  FView.EndRefresh;
  AssertEquals('a hinted report renders two rows', 2, FView.RowCount);
  AssertEquals('  Run: Missing - Running needs a working compiler.',
    FView[0]);
  AssertEquals('    Repair: Install Free Pascal 3.2.0.', FView[1]);
end;

procedure TStartCenterViewTests.HeadingsAreRenderedWithoutIndent;
begin
  FView.BeginRefresh;
  FView.AppendHeading('Capabilities');
  FView.AppendDetail('Toolchain Health - 1 Toolchain registered.');
  FView.EndRefresh;
  AssertEquals('Capabilities', FView[0]);
  AssertEquals('  Toolchain Health - 1 Toolchain registered.', FView[1]);
end;

procedure TStartCenterViewTests.RowsAreReadableByIndex;
begin
  FView.BeginRefresh;
  FView.AppendHeading('TyFPCode Start Center');
  FView.EndRefresh;
  AssertEquals('a row below the range reads as empty', '', FView[-1]);
  AssertEquals('a row above the range reads as empty', '', FView[1]);
  AssertEquals('TyFPCode Start Center', FView[0]);
end;

procedure TStartCenterViewTests.RefreshBracketsTheSurfaceUpdate;
begin
  FView.BeginRefresh;
  FView.AppendHeading('TyFPCode Start Center');
  AssertEquals('the surface is inside an update while rows are written', 1,
    FSurface.UpdateDepth);
  FView.EndRefresh;
  AssertEquals('the update is balanced when the refresh ends', 0,
    FSurface.UpdateDepth);
  AssertEquals('the update never nests', 1, FSurface.MaximumUpdateDepth);
end;

procedure TStartCenterViewTests.LongDetailRowsFoldOntoContinuationIndent;
var
  LongText: string;
begin
  LongText := StringOfChar('x', 61);
  FView.BeginRefresh;
  FView.AppendDetail(LongText);
  FView.AppendHeading('Capabilities');
  FView.AppendCapability(MakeCapabilityReport(tciRun, tchMissing,
    'Running needs a working compiler.', ''));
  FView.EndRefresh;
  AssertEquals('a 63-char detail row folds', 2, FView.RowCount - 2);
  AssertEquals('short capability row stays single',
    '  Run: Missing - Running needs a working compiler.', FView[3]);
  AssertEquals('continuation carries indent', '    ', Copy(FView[1], 1, 4));
end;

initialization
  RegisterTest(TStartCenterViewTests);

end.
