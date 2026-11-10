unit test_list_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.listsurface;

type
  TStringRows = array of TStringArray;

  TRecordingListSurface = class(TInterfacedObject, ITyListSurface)
  private
    FCount: Integer;
    FEnabled: array of Boolean;
    FIcons: array of string;
    FSelected: TTyListRowId;
    FTexts: TStringRows;
    FUpdateDepth: Integer;
    procedure CheckRow(ARow: TTyListRowId);
  public
    constructor Create;
    procedure BeginUpdate;
    procedure Clear;
    function AddRow(const ATexts: array of string; const AIcon: string;
      AEnabled: Boolean): TTyListRowId;
    procedure EndUpdate;
    function SelectedRow: TTyListRowId;
    procedure SelectRow(ARow: TTyListRowId);
    procedure MoveSelection(ADelta: Integer);
    function TextOf(ARow: TTyListRowId; AColumn: Integer): string;
    function IconOf(ARow: TTyListRowId): string;
    function EnabledOf(ARow: TTyListRowId): Boolean;
    property Count: Integer read FCount;
    property Selected: TTyListRowId read FSelected;
    property UpdateDepth: Integer read FUpdateDepth;
  end;

implementation

constructor TRecordingListSurface.Create;
begin
  inherited Create;
  FSelected := TyNoListRow;
end;

procedure TRecordingListSurface.CheckRow(ARow: TTyListRowId);
begin
  if (ARow < 0) or (ARow >= FCount) then
    raise Exception.CreateFmt('No list row %d among %d.', [ARow, FCount]);
end;

procedure TRecordingListSurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
end;

procedure TRecordingListSurface.Clear;
begin
  FCount := 0;
  FSelected := TyNoListRow;
end;

function TRecordingListSurface.AddRow(const ATexts: array of string;
  const AIcon: string; AEnabled: Boolean): TTyListRowId;
var
  Column: Integer;
begin
  if FCount = Length(FTexts) then
  begin
    SetLength(FTexts, FCount + 16);
    SetLength(FIcons, FCount + 16);
    SetLength(FEnabled, FCount + 16);
  end;
  SetLength(FTexts[FCount], Length(ATexts));
  for Column := 0 to High(ATexts) do
    FTexts[FCount][Column] := ATexts[Column];
  FIcons[FCount] := AIcon;
  FEnabled[FCount] := AEnabled;
  Result := FCount;
  Inc(FCount);
end;

procedure TRecordingListSurface.EndUpdate;
begin
  if FUpdateDepth = 0 then
    raise Exception.Create('EndUpdate without BeginUpdate.');
  Dec(FUpdateDepth);
end;

function TRecordingListSurface.SelectedRow: TTyListRowId;
begin
  Result := FSelected;
end;

procedure TRecordingListSurface.SelectRow(ARow: TTyListRowId);
begin
  if ARow <> TyNoListRow then
    CheckRow(ARow);
  FSelected := ARow;
end;

procedure TRecordingListSurface.MoveSelection(ADelta: Integer);
var
  Target: Integer;
begin
  if FCount = 0 then
    Exit;
  if FSelected = TyNoListRow then
    Target := 0
  else
    Target := FSelected + ADelta;
  if Target < 0 then
    Target := 0;
  if Target > FCount - 1 then
    Target := FCount - 1;
  FSelected := Target;
end;

function TRecordingListSurface.TextOf(ARow: TTyListRowId;
  AColumn: Integer): string;
begin
  CheckRow(ARow);
  if (AColumn < 0) or (AColumn >= Length(FTexts[ARow])) then
    raise Exception.CreateFmt('No column %d in list row %d.', [AColumn, ARow]);
  Result := FTexts[ARow][AColumn];
end;

function TRecordingListSurface.IconOf(ARow: TTyListRowId): string;
begin
  CheckRow(ARow);
  Result := FIcons[ARow];
end;

function TRecordingListSurface.EnabledOf(ARow: TTyListRowId): Boolean;
begin
  CheckRow(ARow);
  Result := FEnabled[ARow];
end;

end.
