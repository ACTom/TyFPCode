unit tyfpcode.core.tidytext;

{$mode objfpc}{$H+}

interface

function TidyText(const AText: UnicodeString; ATrimLines,
  AEndLastLine: Boolean): UnicodeString;
function TidyText(const AText: UnicodeString; ATrimLines,
  AEndLastLine: Boolean; const ALeave: array of Integer): UnicodeString;

implementation

function TidyText(const AText: UnicodeString; ATrimLines,
  AEndLastLine: Boolean): UnicodeString;
begin
  Result := TidyText(AText, ATrimLines, AEndLastLine, []);
end;

function Holds(const ALines: array of Integer; ALine: Integer): Boolean;
var
  Line: Integer;
begin
  for Line in ALines do
    if Line = ALine then
      Exit(True);
  Result := False;
end;

function TidyText(const AText: UnicodeString; ATrimLines,
  AEndLastLine: Boolean; const ALeave: array of Integer): UnicodeString;
var
  Count, From, Index, Line: Integer;
  LineEnd: UnicodeString;

  procedure Trim;
  begin
    if not Holds(ALeave, Line) then
      while (Count > From) and ((Result[Count] = ' ') or
        (Result[Count] = #9)) do
        Dec(Count);
  end;

begin
  Result := AText;
  if ATrimLines then
  begin
    Count := 0;
    From := 0;
    Line := 0;
    for Index := 1 to Length(AText) do
    begin
      if (AText[Index] = #10) or (AText[Index] = #13) then
      begin
        Trim;
        if (AText[Index] = #10) or (Index = Length(AText)) or
          (AText[Index + 1] <> #10) then
          Inc(Line);
        Inc(Count);
        Result[Count] := AText[Index];
        From := Count;
        Continue;
      end;
      Inc(Count);
      Result[Count] := AText[Index];
    end;
    Trim;
    SetLength(Result, Count);
  end;
  if not AEndLastLine or (Result = '') or
    (Result[Length(Result)] = #10) or (Result[Length(Result)] = #13) then
    Exit;
  LineEnd := #10;
  if Pos(#13#10, Result) > 0 then
    LineEnd := #13#10;
  Result := Result + LineEnd;
end;

end.
