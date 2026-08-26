unit tyfpcode.ui.recoveryview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.app.recovery;

const
  RecoveryHeadingTitle = 'Recovery Center';
  RecoveryHeadingNothingToRecover =
    'Recovery Center - nothing to recover.';
  RecoveryRowIndent = '  ';
  RecoveryReasonIndent = '    ';
  RecoveryDeltaMoreFormat = '%d unsaved lines more';
  RecoveryDeltaFewerFormat = '%d unsaved lines fewer';
  RecoveryDeltaSame = 'same line count';
  RecoveryRowFormat = '%s - %s - snapshot %s';

type
  ITyRecoverySurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyRecoveryView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyRecoverySurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyRecoverySurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyRecoverySurface); overload;
    destructor Destroy; override;
    procedure Render(const ARows: array of TTyRecoveryRow);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

function RecoveryDeltaText(ALineDelta: Integer): string;

implementation

uses
  DateUtils;

const
  RecoveryGrowthFloor = 32;

type
  TTyMemoRecoverySurface = class(TInterfacedObject, ITyRecoverySurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoRecoverySurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Recovery memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoRecoverySurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoRecoverySurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoRecoverySurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoRecoverySurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

function RecoveryDeltaText(ALineDelta: Integer): string;
begin
  if ALineDelta > 0 then
    Exit(Format(RecoveryDeltaMoreFormat, [ALineDelta]));
  if ALineDelta < 0 then
    Exit(Format(RecoveryDeltaFewerFormat, [-ALineDelta]));
  Result := RecoveryDeltaSame;
end;

constructor TTyRecoveryView.Create(AMemo: TTyMemo);
var
  Surface: ITyRecoverySurface;
begin
  inherited Create;
  Surface := TTyMemoRecoverySurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyRecoveryView.Create(const ASurface: ITyRecoverySurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyRecoveryView.Destroy;
begin
  SetLength(FRows, 0);
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyRecoveryView.AttachSurface(const ASurface: ITyRecoverySurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Recovery surface must be assigned');
  FSurface := ASurface;
  SetLength(FRows, RecoveryGrowthFloor);
  FRowCount := 0;
end;

function TTyRecoveryView.GetRow(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FRowCount) then
    Exit('');
  Result := FRows[AIndex];
end;

procedure TTyRecoveryView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, Length(FRows) * 2);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyRecoveryView.Render(const ARows: array of TTyRecoveryRow);
var
  I: Integer;
begin
  FSurface.BeginUpdate;
  FSurface.Clear;
  FRowCount := 0;
  if Length(ARows) = 0 then
  begin
    Emit(RecoveryHeadingNothingToRecover);
    FSurface.EndUpdate;
    Exit;
  end;
  Emit(RecoveryHeadingTitle);
  for I := Low(ARows) to High(ARows) do
  begin
    Emit(RecoveryRowIndent + Format(RecoveryRowFormat,
      [ExtractFileName(ARows[I].DocumentPath),
      RecoveryDeltaText(ARows[I].LineDelta),
      FormatDateTime('yyyy-mm-dd hh:nn',
      UnixToDateTime(ARows[I].SnapshotUnix))]));
    Emit(RecoveryReasonIndent + RecoveryStateMessage(ARows[I].State));
  end;
  FSurface.EndUpdate;
end;

end.
