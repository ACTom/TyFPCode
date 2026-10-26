unit tyfpcode.ui.startcenterview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.core.capability;

const
  StartCenterIndent = '  ';
  StartCenterRepairPrefix = '    Repair: ';
  StartCenterWrapWidth = 60;
  StartCenterContinuationIndent = '    ';

type
  ITyStartCenterSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyStartCenterView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyStartCenterSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyStartCenterSurface);
    procedure Emit(const AText: string);
    procedure EmitFolded(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyStartCenterSurface); overload;
    destructor Destroy; override;
    procedure AppendCapability(const AReport: TTyCapabilityReport);
    procedure AppendDetail(const AText: string);
    procedure AppendHeading(const AText: string);
    procedure BeginRefresh;
    procedure EndRefresh;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

const
  StartCenterGrowthFloor = 32;

type
  TTyMemoStartCenterSurface = class(TInterfacedObject, ITyStartCenterSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoStartCenterSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Start Center memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoStartCenterSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoStartCenterSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoStartCenterSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoStartCenterSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyStartCenterView.Create(AMemo: TTyMemo);
var
  Surface: ITyStartCenterSurface;
begin
  inherited Create;
  Surface := TTyMemoStartCenterSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyStartCenterView.Create(const ASurface: ITyStartCenterSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyStartCenterView.Destroy;
begin
  SetLength(FRows, 0);
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyStartCenterView.AttachSurface(
  const ASurface: ITyStartCenterSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create(
      'Start Center surface must be assigned');
  FSurface := ASurface;
  SetLength(FRows, StartCenterGrowthFloor);
  FRowCount := 0;
end;

function TTyStartCenterView.GetRow(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FRowCount) then
    Exit('');
  Result := FRows[AIndex];
end;

procedure TTyStartCenterView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, Length(FRows) * 2);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyStartCenterView.EmitFolded(const AText: string);
var
  BreakAt, Cursor: Integer;
  Remainder: string;
begin
  if Length(AText) <= StartCenterWrapWidth then
  begin
    Emit(AText);
    Exit;
  end;
  Emit(Copy(AText, 1, StartCenterWrapWidth));
  Remainder := Copy(AText, StartCenterWrapWidth + 1, MaxInt);
  while Remainder <> '' do
  begin
    if Length(StartCenterContinuationIndent + Remainder) <=
      StartCenterWrapWidth then
    begin
      Emit(StartCenterContinuationIndent + Remainder);
      Exit;
    end;
    BreakAt := StartCenterWrapWidth -
      Length(StartCenterContinuationIndent);
    Cursor := BreakAt;
    while (Cursor > 1) and (Remainder[Cursor] <> ' ') do
      Dec(Cursor);
    if Cursor <= 1 then
      Cursor := BreakAt;
    Emit(StartCenterContinuationIndent +
      Copy(Remainder, 1, Cursor));
    Remainder := TrimLeft(Copy(Remainder, Cursor + 1, MaxInt));
  end;
end;

procedure TTyStartCenterView.BeginRefresh;
begin
  FSurface.BeginUpdate;
  FSurface.Clear;
  FRowCount := 0;
end;

procedure TTyStartCenterView.EndRefresh;
begin
  FSurface.EndUpdate;
end;

procedure TTyStartCenterView.AppendHeading(const AText: string);
begin
  Emit(AText);
end;

procedure TTyStartCenterView.AppendDetail(const AText: string);
begin
  EmitFolded(StartCenterIndent + AText);
end;

procedure TTyStartCenterView.AppendCapability(
  const AReport: TTyCapabilityReport);
begin
  EmitFolded(StartCenterIndent + CapabilityDisplayName(AReport.Capability) +
    ': ' + CapabilityHealthName(AReport.Health) + ' - ' + AReport.Reason);
  if AReport.RepairHint <> '' then
    EmitFolded(StartCenterRepairPrefix + AReport.RepairHint);
end;

end.
