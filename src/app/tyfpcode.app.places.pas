unit tyfpcode.app.places;

{$mode objfpc}{$H+}

interface

const
  RememberedPlaces = 100;

type
  TTyPlace = record
    Path: string;
    Line: Integer;
    Column: Integer;
  end;

  TTyPlaces = array of TTyPlace;

  TTyPlaceHistory = class
  private
    FBefore: TTyPlaces;
    FAfter: TTyPlaces;
    function Step(var AFrom, ATo: TTyPlaces; const ANow: TTyPlace;
      out APlace: TTyPlace): Boolean;
  public
    procedure Leave(const APlace: TTyPlace);
    function CanGoBack(const ANow: TTyPlace): Boolean;
    function CanGoForward(const ANow: TTyPlace): Boolean;
    function GoBack(const ANow: TTyPlace; out APlace: TTyPlace): Boolean;
    function GoForward(const ANow: TTyPlace; out APlace: TTyPlace): Boolean;
  end;

function PlaceAt(const APath: string; ALine, AColumn: Integer): TTyPlace;

implementation

uses
  SysUtils;

function PlaceAt(const APath: string; ALine, AColumn: Integer): TTyPlace;
begin
  Result.Path := APath;
  Result.Line := ALine;
  Result.Column := AColumn;
end;

function SamePlace(const AFirst, ASecond: TTyPlace): Boolean;
begin
  Result := (AFirst.Line = ASecond.Line) and
    SameFileName(AFirst.Path, ASecond.Path);
end;

procedure Push(var APlaces: TTyPlaces; const APlace: TTyPlace);
begin
  if APlace.Path = '' then
    Exit;
  if (Length(APlaces) > 0) and SamePlace(APlaces[High(APlaces)], APlace) then
  begin
    APlaces[High(APlaces)] := APlace;
    Exit;
  end;
  if Length(APlaces) >= RememberedPlaces then
    Delete(APlaces, 0, 1);
  APlaces := Concat(APlaces, [APlace]);
end;

procedure TTyPlaceHistory.Leave(const APlace: TTyPlace);
begin
  if APlace.Path = '' then
    Exit;
  Push(FBefore, APlace);
  FAfter := nil;
end;

function OtherThan(const APlaces: TTyPlaces; const ANow: TTyPlace): Integer;
begin
  Result := High(APlaces);
  while (Result >= 0) and SamePlace(APlaces[Result], ANow) do
    Dec(Result);
end;

function TTyPlaceHistory.Step(var AFrom, ATo: TTyPlaces;
  const ANow: TTyPlace; out APlace: TTyPlace): Boolean;
var
  Index: Integer;
begin
  APlace := Default(TTyPlace);
  Index := OtherThan(AFrom, ANow);
  Result := Index >= 0;
  if not Result then
    Exit;
  APlace := AFrom[Index];
  SetLength(AFrom, Index);
  Push(ATo, ANow);
end;

function TTyPlaceHistory.CanGoBack(const ANow: TTyPlace): Boolean;
begin
  Result := OtherThan(FBefore, ANow) >= 0;
end;

function TTyPlaceHistory.CanGoForward(const ANow: TTyPlace): Boolean;
begin
  Result := OtherThan(FAfter, ANow) >= 0;
end;

function TTyPlaceHistory.GoBack(const ANow: TTyPlace;
  out APlace: TTyPlace): Boolean;
begin
  Result := Step(FBefore, FAfter, ANow, APlace);
end;

function TTyPlaceHistory.GoForward(const ANow: TTyPlace;
  out APlace: TTyPlace): Boolean;
begin
  Result := Step(FAfter, FBefore, ANow, APlace);
end;

end.
