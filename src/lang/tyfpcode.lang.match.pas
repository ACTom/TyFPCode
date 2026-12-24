unit tyfpcode.lang.match;

{$mode objfpc}{$H+}

interface

type
  TTyMatchKind = (tmkNone, tmkMiddle, tmkHumps, tmkStart);

const
  LeastTypedForHumps = 2;
  LeastTypedForMiddle = 3;

function MatchOf(const AText, ATyped: string): TTyMatchKind;

implementation

function Lower(AChar: Char): Char; inline;
begin
  if AChar in ['A'..'Z'] then
    Result := Chr(Ord(AChar) + 32)
  else
    Result := AChar;
end;

function SameAt(const AText, ATyped: string; APlace: Integer): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if APlace + Length(ATyped) - 1 > Length(AText) then
    Exit;
  for Index := 1 to Length(ATyped) do
    if Lower(AText[APlace + Index - 1]) <> Lower(ATyped[Index]) then
      Exit;
  Result := True;
end;

function StartsHump(const AText: string; APlace: Integer): Boolean;
begin
  Result := (APlace = 1) or (AText[APlace - 1] = '_') or
    ((APlace = 2) and (AText[1] in ['T', 'E', 'I', 'F', 'P']) and
    (AText[2] in ['A'..'Z'])) or
    ((AText[APlace] in ['A'..'Z']) and
    not (AText[APlace - 1] in ['A'..'Z'])) or
    ((AText[APlace] in ['A'..'Z']) and (APlace < Length(AText)) and
    (AText[APlace + 1] in ['a'..'z'])) or
    ((AText[APlace] in ['0'..'9']) and
    not (AText[APlace - 1] in ['0'..'9']));
end;

function FollowsHumps(const AText, ATyped: string; ATextPlace,
  ATypedPlace: Integer): Boolean;
var
  Place: Integer;
begin
  if ATypedPlace > Length(ATyped) then
    Exit(True);
  if (ATextPlace <= Length(AText)) and
    (Lower(AText[ATextPlace]) = Lower(ATyped[ATypedPlace])) and
    FollowsHumps(AText, ATyped, ATextPlace + 1, ATypedPlace + 1) then
    Exit(True);
  for Place := ATextPlace + 1 to Length(AText) do
    if StartsHump(AText, Place) and
      (Lower(AText[Place]) = Lower(ATyped[ATypedPlace])) and
      FollowsHumps(AText, ATyped, Place + 1, ATypedPlace + 1) then
      Exit(True);
  Result := False;
end;

function MatchesHumps(const AText, ATyped: string): Boolean;
var
  Place: Integer;
begin
  for Place := 1 to Length(AText) do
    if StartsHump(AText, Place) and
      (Lower(AText[Place]) = Lower(ATyped[1])) and
      FollowsHumps(AText, ATyped, Place + 1, 2) then
      Exit(True);
  Result := False;
end;

function MatchOf(const AText, ATyped: string): TTyMatchKind;
var
  Place: Integer;
begin
  if (ATyped = '') or SameAt(AText, ATyped, 1) then
    Exit(tmkStart);
  if (Length(ATyped) >= LeastTypedForHumps) and
    MatchesHumps(AText, ATyped) then
    Exit(tmkHumps);
  if Length(ATyped) >= LeastTypedForMiddle then
    for Place := 2 to Length(AText) - Length(ATyped) + 1 do
      if SameAt(AText, ATyped, Place) then
        Exit(tmkMiddle);
  Result := tmkNone;
end;

end.
