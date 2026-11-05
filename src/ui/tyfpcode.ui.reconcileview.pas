unit tyfpcode.ui.reconcileview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.multiview.reconcile;

const
  ReconcileHeadingMerged = 'Reconciliation - merged.';
  ReconcileHeadingConflict = 'Reconciliation - conflict.';
  ReconcileHeadingCancelled = 'Reconciliation - no reconciliation is open.';
  ReconcileSectionBase = 'Base';
  ReconcileSectionLocal = 'Local';
  ReconcileSectionRemote = 'Remote';
  ReconcileHunkFormat = 'line %d overlapping-edit';
  ReconcileSideFormat = '  %s: %s';

type
  ITyReconcileSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyReconcileView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyReconcileSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyReconcileSurface);
    procedure Emit(const AText: string);
    procedure EmitSection(const ATitle: string; const AText: UnicodeString);
    procedure EmitHunk(const AHunk: TTyReconcileHunk);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyReconcileSurface); overload;
    destructor Destroy; override;
    procedure Render(const AResult: TTyReconcileResult;
      const ABase, ALocal, ARemote: UnicodeString);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoReconcileSurface = class(TInterfacedObject, ITyReconcileSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoReconcileSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoReconcileSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoReconcileSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoReconcileSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoReconcileSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyReconcileView.Create(AMemo: TTyMemo);
var
  Surface: ITyReconcileSurface;
begin
  inherited Create;
  Surface := TTyMemoReconcileSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyReconcileView.Create(const ASurface: ITyReconcileSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyReconcileView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyReconcileView.AttachSurface(const ASurface: ITyReconcileSurface);
begin
  FSurface := ASurface;
end;

function TTyReconcileView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyReconcileView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyReconcileView.EmitSection(const ATitle: string;
  const AText: UnicodeString);
var
  Cursor, LineStart: Integer;
  Line: string;
  Text: string;
begin
  Emit(ATitle);
  Text := string(AText);
  LineStart := 1;
  for Cursor := 1 to Length(Text) do
    if Text[Cursor] = #10 then
    begin
      Line := Copy(Text, LineStart, Cursor - LineStart);
      if (Line <> '') and (Line[Length(Line)] = #13) then
        Delete(Line, Length(Line), 1);
      Emit(Line);
      LineStart := Cursor + 1;
    end;
  if LineStart <= Length(Text) then
  begin
    Line := Copy(Text, LineStart, Length(Text) - LineStart + 1);
    if (Line <> '') and (Line[Length(Line)] = #13) then
      Delete(Line, Length(Line), 1);
    Emit(Line);
  end;
end;

procedure TTyReconcileView.EmitHunk(const AHunk: TTyReconcileHunk);
begin
  Emit(Format(ReconcileHunkFormat, [AHunk.Line]));
  Emit(Format(ReconcileSideFormat, [ReconcileSectionBase,
    string(AHunk.Base)]));
  Emit(Format(ReconcileSideFormat, [ReconcileSectionLocal,
    string(AHunk.Local)]));
  Emit(Format(ReconcileSideFormat, [ReconcileSectionRemote,
    string(AHunk.Remote)]));
  Emit(string(AHunk.Reason));
end;

procedure TTyReconcileView.Render(const AResult: TTyReconcileResult;
  const ABase, ALocal, ARemote: UnicodeString);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    case AResult.Status of
      rsMerged:
        begin
          Emit(ReconcileHeadingMerged);
          EmitSection(ReconcileSectionBase, ABase);
          EmitSection(ReconcileSectionLocal, ALocal);
          EmitSection(ReconcileSectionRemote, ARemote);
        end;
      rsConflict:
        begin
          Emit(ReconcileHeadingConflict);
          for Index := 0 to High(AResult.Hunks) do
            EmitHunk(AResult.Hunks[Index]);
        end;
    else
      Emit(ReconcileHeadingCancelled);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

end.
