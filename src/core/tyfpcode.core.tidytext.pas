unit tyfpcode.core.tidytext;

{$mode objfpc}{$H+}

interface

function TidyText(const AText: UnicodeString; ATrimLines,
  AEndLastLine: Boolean): UnicodeString;

implementation

function TidyText(const AText: UnicodeString; ATrimLines,
  AEndLastLine: Boolean): UnicodeString;
var
  Count, From, Index: Integer;
  LineEnd: UnicodeString;
begin
  Result := AText;
  if ATrimLines then
  begin
    Count := 0;
    From := 0;
    for Index := 1 to Length(AText) do
    begin
      if (AText[Index] = #10) or (AText[Index] = #13) then
      begin
        while (Count > From) and ((Result[Count] = ' ') or
          (Result[Count] = #9)) do
          Dec(Count);
        Inc(Count);
        Result[Count] := AText[Index];
        From := Count;
        Continue;
      end;
      Inc(Count);
      Result[Count] := AText[Index];
    end;
    while (Count > From) and ((Result[Count] = ' ') or
      (Result[Count] = #9)) do
      Dec(Count);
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
