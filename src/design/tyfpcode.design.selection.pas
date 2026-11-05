unit tyfpcode.design.selection;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDesignerSelectionModel = class
  private
    FOrigin: string;
    FPrimary: string;
    FSelected: array of string;
    function GetCount: Integer;
    function GetSelected(AIndex: Integer): string;
    function IndexOf(const AName: string): Integer;
    function IndexOfName(const ANames: array of string;
      const AName: string): Boolean;
    procedure RemoveAt(AIndex: Integer);
  public
    constructor Create;
    procedure SetSingle(const AName, AOrigin: string);
    procedure ToggleMulti(const AName, AOrigin: string);
    function MoveToParent(const AChild, AParent: string): Boolean;
    procedure Traverse(var APosition: Integer; out AName: string);
    procedure Rebind(const ANames: array of string);
    function Contains(const AName: string): Boolean;
    property Count: Integer read GetCount;
    property Primary: string read FPrimary;
    property Origin: string read FOrigin;
    property Selected[AIndex: Integer]: string read GetSelected; default;
  end;

implementation

constructor TTyDesignerSelectionModel.Create;
begin
  inherited Create;
end;

function TTyDesignerSelectionModel.GetCount: Integer;
begin
  Result := Length(FSelected);
end;

function TTyDesignerSelectionModel.GetSelected(AIndex: Integer): string;
begin
  if (AIndex >= 0) and (AIndex < Length(FSelected)) then
    Result := FSelected[AIndex]
  else
    Result := '';
end;

function TTyDesignerSelectionModel.IndexOf(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSelected) do
    if FSelected[Index] = AName then
      Exit(Index);
  Result := -1;
end;

procedure TTyDesignerSelectionModel.RemoveAt(AIndex: Integer);
var
  Index: Integer;
begin
  for Index := AIndex to High(FSelected) - 1 do
    FSelected[Index] := FSelected[Index + 1];
  SetLength(FSelected, Length(FSelected) - 1);
end;

procedure TTyDesignerSelectionModel.SetSingle(const AName,
  AOrigin: string);
begin
  SetLength(FSelected, 1);
  FSelected[0] := AName;
  FPrimary := AName;
  FOrigin := AOrigin;
end;

procedure TTyDesignerSelectionModel.ToggleMulti(const AName,
  AOrigin: string);
var
  Index: Integer;
begin
  Index := IndexOf(AName);
  if Index >= 0 then
  begin
    RemoveAt(Index);
    if FPrimary = AName then
      if Length(FSelected) > 0 then
        FPrimary := FSelected[0]
      else
        FPrimary := '';
  end
  else
  begin
    SetLength(FSelected, Length(FSelected) + 1);
    FSelected[High(FSelected)] := AName;
    if FPrimary = '' then
      FPrimary := AName;
  end;
  FOrigin := AOrigin;
end;

function TTyDesignerSelectionModel.MoveToParent(const AChild,
  AParent: string): Boolean;
begin
  Result := (IndexOf(AChild) >= 0) and (AParent <> '');
  if not Result then
    Exit;
  SetSingle(AParent, FOrigin);
end;

procedure TTyDesignerSelectionModel.Traverse(var APosition: Integer;
  out AName: string);
begin
  if Length(FSelected) = 0 then
  begin
    AName := '';
    Exit;
  end;
  APosition := (APosition + 1) mod Length(FSelected);
  AName := FSelected[APosition];
end;

procedure TTyDesignerSelectionModel.Rebind(const ANames: array of string);
var
  Index: Integer;
  Kept: array of string;
begin
  SetLength(Kept, 0);
  for Index := 0 to High(FSelected) do
    if IndexOfName(ANames, FSelected[Index]) then
    begin
      SetLength(Kept, Length(Kept) + 1);
      Kept[High(Kept)] := FSelected[Index];
    end;
  FSelected := Kept;
  if (FPrimary <> '') and (IndexOf(FPrimary) < 0) then
    if Length(FSelected) > 0 then
      FPrimary := FSelected[0]
    else
      FPrimary := '';
end;

function TTyDesignerSelectionModel.IndexOfName(
  const ANames: array of string; const AName: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(ANames) do
    if ANames[Index] = AName then
      Exit(True);
  Result := False;
end;

function TTyDesignerSelectionModel.Contains(const AName: string): Boolean;
begin
  Result := IndexOf(AName) >= 0;
end;

end.
