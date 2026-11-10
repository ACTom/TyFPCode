unit tyfpcode.ui.completionview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.listsurface, tyfpcode.lang.protocol,
  tyfpcode.ui.outlineicons;

type
  TTyCompletionView = class
  private
    FShown: array of string;
    FSurface: ITyListSurface;
  public
    constructor Create(const ASurface: ITyListSurface);
    destructor Destroy; override;
    function Render(const AItems: TTyLangItems;
      const APrefix: string): Integer;
    function TrySelectedText(out AText: string): Boolean;
  end;

implementation

constructor TTyCompletionView.Create(const ASurface: ITyListSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyCompletionView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

function TTyCompletionView.Render(const AItems: TTyLangItems;
  const APrefix: string): Integer;
var
  Index: Integer;
  Row: TTyListRowId;
begin
  FShown := nil;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    for Index := 0 to High(AItems) do
    begin
      if (APrefix <> '') and
        not SameText(Copy(AItems[Index].Text, 1, Length(APrefix)), APrefix) then
        Continue;
      Row := FSurface.AddRow([AItems[Index].Text, AItems[Index].Detail],
        OutlineIconName(AItems[Index].Detail, False), True);
      if Row >= Length(FShown) then
        SetLength(FShown, Row + 1);
      FShown[Row] := AItems[Index].Text;
    end;
    if Length(FShown) > 0 then
      FSurface.SelectRow(0);
  finally
    FSurface.EndUpdate;
  end;
  Result := Length(FShown);
end;

function TTyCompletionView.TrySelectedText(out AText: string): Boolean;
var
  Row: TTyListRowId;
begin
  AText := '';
  Row := FSurface.SelectedRow;
  Result := (Row >= 0) and (Row < Length(FShown));
  if Result then
    AText := FShown[Row];
end;

end.
