unit tyfpcode.ui.designinspector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.design.protocol;

const
  DesignerInspectorEmpty = 'Inspector - no component is selected.';
  DesignerInspectorHeaderFormat = 'Inspector - %s at design %d.';

type
  TTyDesignerInspectorView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FComponent: string;
    FRevision: Int64;
    FEventCount: Integer;
    function GetRow(AIndex: Integer): string;
    procedure Emit(const AText: string);
  public
    constructor Create;
    procedure RenderEmpty;
    procedure RenderSnapshot(const ASnapshot: TTyDesignerInspectorSnapshot);
    procedure RenderEvents(const AEventList: TTyDesignerEventList);
    function InspectorText: string;
    property Component: string read FComponent;
    property Revision: Int64 read FRevision;
    property EventCount: Integer read FEventCount;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

constructor TTyDesignerInspectorView.Create;
begin
  inherited Create;
  RenderEmpty;
end;

function TTyDesignerInspectorView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyDesignerInspectorView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
end;

procedure TTyDesignerInspectorView.RenderEmpty;
begin
  FRowCount := 0;
  FComponent := '';
  FRevision := 0;
  FEventCount := 0;
  Emit(DesignerInspectorEmpty);
end;

procedure TTyDesignerInspectorView.RenderSnapshot(
  const ASnapshot: TTyDesignerInspectorSnapshot);
var
  Index: Integer;
begin
  FRowCount := 0;
  FComponent := ASnapshot.Component;
  FRevision := ASnapshot.DesignRevision;
  Emit(Format(DesignerInspectorHeaderFormat,
    [ASnapshot.Component, ASnapshot.DesignRevision]));
  for Index := 0 to High(ASnapshot.Entries) do
    if ASnapshot.Entries[Index].ReadOnlyReason <> '' then
      Emit(ASnapshot.Entries[Index].Path + ' = ' +
        ASnapshot.Entries[Index].CurrentValue + ' [' +
        ASnapshot.Entries[Index].ReadOnlyReason + ']')
    else
      Emit(ASnapshot.Entries[Index].Path + ' = ' +
        ASnapshot.Entries[Index].CurrentValue + ' [' +
        ASnapshot.Entries[Index].Kind + ']');
end;

procedure TTyDesignerInspectorView.RenderEvents(
  const AEventList: TTyDesignerEventList);
var
  Index: Integer;
begin
  FRowCount := 0;
  FComponent := AEventList.Component;
  FRevision := AEventList.DesignRevision;
  FEventCount := Length(AEventList.Entries);
  Emit(Format(DesignerInspectorHeaderFormat,
    [AEventList.Component, AEventList.DesignRevision]));
  for Index := 0 to High(AEventList.Entries) do
    if AEventList.Entries[Index].IsEmpty then
      Emit(AEventList.Entries[Index].EventName + ' = <empty>')
    else
      Emit(AEventList.Entries[Index].EventName + ' = ' +
        AEventList.Entries[Index].HandlerName);
end;

function TTyDesignerInspectorView.InspectorText: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to FRowCount - 1 do
  begin
    if Index > 0 then
      Result := Result + #10;
    Result := Result + FRows[Index];
  end;
end;

end.
