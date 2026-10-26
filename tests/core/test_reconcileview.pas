unit test_reconcileview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.multiview.reconcile, tyfpcode.ui.reconcileview;

type
  TFakeReconcileSurface = class(TInterfacedObject, ITyReconcileSurface)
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

  TReconcileViewTests = class(TTestCase)
  private
    FSurfaceRef: ITyReconcileSurface;
    FSurface: TFakeReconcileSurface;
    FView: TTyReconcileView;
    FReconciler: TTyReconciler;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure MergedResultRendersBaseLocalRemoteWithoutMarkers;
    procedure OverlappingEditRendersTheM17ConflictShape;
    procedure CancelledReconciliationRendersItsIdleLine;
  end;

implementation

const
  ReconcileBase = 'alpha'#10'beta'#10'gamma'#10;
  ReconcileRemote = 'alpha'#10'beta'#10'gamma'#10'delta'#10;
  OverlapBase = 'program sample;'#10'const N = 1;'#10'end.'#10;
  OverlapLocal = 'program sample;'#10'const N = 2;'#10'end.'#10;
  OverlapRemote = 'program sample;'#10'const N = 3;'#10'end.'#10;

constructor TFakeReconcileSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeReconcileSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeReconcileSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeReconcileSurface.BeginUpdate;
begin
end;

procedure TFakeReconcileSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeReconcileSurface.EndUpdate;
begin
end;

procedure TReconcileViewTests.SetUp;
begin
  inherited SetUp;
  FSurface := TFakeReconcileSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyReconcileView.Create(FSurfaceRef);
  FReconciler := TTyReconciler.Create;
end;

procedure TReconcileViewTests.TearDown;
begin
  FReconciler.Free;
  FReconciler := nil;
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  inherited TearDown;
end;

procedure TReconcileViewTests.MergedResultRendersBaseLocalRemoteWithoutMarkers;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(UnicodeString(ReconcileBase),
    UnicodeString(ReconcileBase), UnicodeString(ReconcileRemote));
  AssertEquals('the fixture merges', Ord(rsMerged), Ord(Outcome.Status));
  FView.Render(Outcome, UnicodeString(ReconcileBase),
    UnicodeString(ReconcileBase), UnicodeString(ReconcileRemote));
  AssertTrue('the merged heading names the merge',
    Pos('merged', LowerCase(FSurface.Rows.Text)) > 0);
  AssertTrue('the base section is shown',
    Pos('Base', FSurface.Rows.Text) > 0);
  AssertTrue('the local section is shown',
    Pos('Local', FSurface.Rows.Text) > 0);
  AssertTrue('the remote section is shown',
    Pos('Remote', FSurface.Rows.Text) > 0);
  AssertTrue('a clean merge plants no markers',
    Pos('<<<<<<<', FSurface.Rows.Text) = 0);
end;

procedure TReconcileViewTests.OverlappingEditRendersTheM17ConflictShape;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(UnicodeString(OverlapBase),
    UnicodeString(OverlapLocal), UnicodeString(OverlapRemote));
  AssertEquals('the fixture conflicts', Ord(rsConflict),
    Ord(Outcome.Status));
  FView.Render(Outcome, UnicodeString(OverlapBase),
    UnicodeString(OverlapLocal), UnicodeString(OverlapRemote));
  AssertTrue('the conflict names the overlapping-edit reason',
    Pos('overlapping-edit', FSurface.Rows.Text) > 0);
  AssertTrue('the conflict names the line',
    Pos('line 2', LowerCase(FSurface.Rows.Text)) > 0);
  AssertTrue('the conflict names the base side',
    Pos('const N = 1;', FSurface.Rows.Text) > 0);
  AssertTrue('the conflict names the local side',
    Pos('const N = 2;', FSurface.Rows.Text) > 0);
  AssertTrue('the conflict names the remote side',
    Pos('const N = 3;', FSurface.Rows.Text) > 0);
  AssertTrue('a conflict emits no merged text',
    Outcome.MergedText = UnicodeString(''));
end;

procedure TReconcileViewTests.CancelledReconciliationRendersItsIdleLine;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.Cancel;
  FView.Render(Outcome, UnicodeString(OverlapBase),
    UnicodeString(OverlapLocal), UnicodeString(OverlapRemote));
  AssertTrue('a cancellation renders its idle line',
    Pos('no reconciliation', LowerCase(FSurface.Rows.Text)) > 0);
end;

initialization
  RegisterTest(TReconcileViewTests);

end.
