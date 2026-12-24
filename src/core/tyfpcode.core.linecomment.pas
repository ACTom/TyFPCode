unit tyfpcode.core.linecomment;

{$mode objfpc}{$H+}

interface

type
  TTyTextLines = array of UnicodeString;

function ToggleLineComment(const ALines: TTyTextLines;
  const AMark: UnicodeString): TTyTextLines;

implementation

uses
  SysUtils;

function BlanksAtStart(const ALine: UnicodeString): Integer;
begin
  Result := 0;
  while (Result < Length(ALine)) and
    ((ALine[Result + 1] = ' ') or (ALine[Result + 1] = #9)) do
    Inc(Result);
end;

function SameMark(const AText, AMark: UnicodeString): Boolean;
begin
  Result := WideLowerCase(AText) = WideLowerCase(AMark);
end;

function ToggleLineComment(const ALines: TTyTextLines;
  const AMark: UnicodeString): TTyTextLines;
var
  Blanks, Index, Shared: Integer;
  Commented: Boolean;

  function Marked(const ALine: UnicodeString): Boolean;
  begin
    Result := SameMark(Copy(ALine, BlanksAtStart(ALine) + 1,
      Length(AMark)), AMark);
  end;

begin
  Result := Copy(ALines, 0, Length(ALines));
  Shared := High(Integer);
  Commented := True;
  for Index := 0 to High(ALines) do
  begin
    Blanks := BlanksAtStart(ALines[Index]);
    if Blanks = Length(ALines[Index]) then
      Continue;
    if Blanks < Shared then
      Shared := Blanks;
    Commented := Commented and Marked(ALines[Index]);
  end;
  if Shared = High(Integer) then
    Exit;
  for Index := 0 to High(ALines) do
  begin
    Blanks := BlanksAtStart(ALines[Index]);
    if Blanks = Length(ALines[Index]) then
      Continue;
    if Commented then
    begin
      Delete(Result[Index], Blanks + 1, Length(AMark));
      if (AMark[Length(AMark)] <> ' ') and
        (Copy(Result[Index], Blanks + 1, 1) = ' ') then
        Delete(Result[Index], Blanks + 1, 1);
    end
    else if AMark[Length(AMark)] = ' ' then
      Insert(AMark, Result[Index], Shared + 1)
    else
      Insert(AMark + ' ', Result[Index], Shared + 1);
  end;
end;

end.
