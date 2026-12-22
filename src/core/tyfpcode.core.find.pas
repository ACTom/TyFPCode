unit tyfpcode.core.find;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

type
  TTyFindOption = (tfoCaseSensitive, tfoWholeWord);
  TTyFindOptions = set of TTyFindOption;

  TTyFindMatch = record
    Line: Integer;
    Column: Integer;
    Offset: Integer;
    Length: Integer;
    function IsEmpty: Boolean;
  end;

  TTyFindMatches = array of TTyFindMatch;

  TTyFinder = class
  private
    FText: UnicodeString;
    function MatchAt(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; AOffset: Integer): Boolean;
    function MatchFor(AOffset, ALength: Integer): TTyFindMatch;
    function NextOffset(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; AFrom: Integer): Integer;
  public
    function CountAll(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions): Integer;
    function FindAll(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions): TTyFindMatches;
    function FindNext(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; ALine, AColumn: Integer;
      out AMatch: TTyFindMatch): Boolean;
    function FindPrevious(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; ALine, AColumn: Integer;
      out AMatch: TTyFindMatch): Boolean;
    function ReplaceAll(const ANeedle, AReplacement: UnicodeString;
      AOptions: TTyFindOptions): Integer;
    function ReplaceOne(const AMatch: TTyFindMatch;
      const AReplacement: UnicodeString): Boolean;
    property Text: UnicodeString read FText write FText;
  end;

function OffsetForPosition(const AText: UnicodeString;
  ALine, AColumn: Integer): Integer;

implementation

function TTyFindMatch.IsEmpty: Boolean;
begin
  Result := Length = 0;
end;

function IsWordCharacter(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z')) or
    ((AChar >= '0') and (AChar <= '9')) or (AChar = '_');
end;

function UpperBeyondAscii(AChar: WideChar): WideChar;
var
  Folded: UnicodeString;
begin
  Folded := UnicodeString(WideUpperCase(UnicodeString(AChar)));
  if System.Length(Folded) = 0 then
    Exit(AChar);
  Result := Folded[1];
end;

function UpperWide(AChar: WideChar): WideChar;
begin
  if AChar >= #128 then
    Result := UpperBeyondAscii(AChar)
  else if (AChar >= 'a') and (AChar <= 'z') then
    Result := WideChar(Ord(AChar) - 32)
  else
    Result := AChar;
end;

function OffsetForPosition(const AText: UnicodeString;
  ALine, AColumn: Integer): Integer;
var
  CurrentLine, I: Integer;
begin
  if ALine <= 1 then
    Exit(AColumn);
  CurrentLine := 1;
  I := 1;
  while I <= System.Length(AText) do
  begin
    if AText[I] = #10 then
    begin
      Inc(CurrentLine);
      if CurrentLine = ALine then
        Exit(I + AColumn);
    end;
    Inc(I);
  end;
  Result := System.Length(AText) + 1;
end;

function TTyFinder.MatchFor(AOffset, ALength: Integer): TTyFindMatch;
var
  I, LineStart: Integer;
begin
  Result := Default(TTyFindMatch);
  Result.Offset := AOffset;
  Result.Length := ALength;
  Result.Line := 1;
  LineStart := 1;
  for I := 1 to AOffset - 1 do
    if FText[I] = #10 then
    begin
      Inc(Result.Line);
      LineStart := I + 1;
    end;
  Result.Column := AOffset - LineStart + 1;
end;

function TTyFinder.MatchAt(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions; AOffset: Integer): Boolean;
var
  I, NeedleLength: Integer;
begin
  Result := False;
  NeedleLength := System.Length(ANeedle);
  if NeedleLength = 0 then
    Exit;
  if AOffset < 1 then
    Exit;
  if AOffset + NeedleLength - 1 > System.Length(FText) then
    Exit;
  for I := 1 to NeedleLength do
  begin
    if tfoCaseSensitive in AOptions then
    begin
      if FText[AOffset + I - 1] <> ANeedle[I] then
        Exit;
    end
    else if UpperWide(FText[AOffset + I - 1]) <> UpperWide(ANeedle[I]) then
      Exit;
  end;
  if tfoWholeWord in AOptions then
  begin
    if (AOffset > 1) and IsWordCharacter(FText[AOffset - 1]) then
      Exit;
    if (AOffset + NeedleLength <= System.Length(FText)) and
      IsWordCharacter(FText[AOffset + NeedleLength]) then
      Exit;
  end;
  Result := True;
end;

function TTyFinder.NextOffset(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions; AFrom: Integer): Integer;
var
  I: Integer;
  First, FirstLower: WideChar;
begin
  Result := 0;
  if System.Length(ANeedle) = 0 then
    Exit;
  First := ANeedle[1];
  FirstLower := First;
  if not (tfoCaseSensitive in AOptions) then
  begin
    First := UpperWide(First);
    if (First >= 'A') and (First <= 'Z') then
      FirstLower := WideChar(Ord(First) + 32)
    else
      FirstLower := First;
  end;
  for I := AFrom to System.Length(FText) - System.Length(ANeedle) + 1 do
    if ((FText[I] = First) or (FText[I] = FirstLower) or
      (FText[I] >= #128)) and MatchAt(ANeedle, AOptions, I) then
      Exit(I);
end;

function TTyFinder.FindNext(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions; ALine, AColumn: Integer;
  out AMatch: TTyFindMatch): Boolean;
var
  Found, Start: Integer;
begin
  AMatch := Default(TTyFindMatch);
  if System.Length(ANeedle) = 0 then
    Exit(False);
  Start := OffsetForPosition(FText, ALine, AColumn);
  if Start < 1 then
    Start := 1;
  Found := NextOffset(ANeedle, AOptions, Start);
  if Found = 0 then
    Found := NextOffset(ANeedle, AOptions, 1);
  if Found = 0 then
    Exit(False);
  AMatch := MatchFor(Found, System.Length(ANeedle));
  Result := True;
end;

function TTyFinder.FindPrevious(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions; ALine, AColumn: Integer;
  out AMatch: TTyFindMatch): Boolean;
var
  Best, I, Limit: Integer;
begin
  AMatch := Default(TTyFindMatch);
  if System.Length(ANeedle) = 0 then
    Exit(False);
  Limit := OffsetForPosition(FText, ALine, AColumn) - 1;
  Best := 0;
  for I := 1 to System.Length(FText) do
  begin
    if I > Limit then
      Break;
    if MatchAt(ANeedle, AOptions, I) then
      Best := I;
  end;
  if Best = 0 then
    for I := 1 to System.Length(FText) do
      if MatchAt(ANeedle, AOptions, I) then
        Best := I;
  if Best = 0 then
    Exit(False);
  AMatch := MatchFor(Best, System.Length(ANeedle));
  Result := True;
end;

function TTyFinder.CountAll(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions): Integer;
var
  I: Integer;
begin
  Result := 0;
  if System.Length(ANeedle) = 0 then
    Exit;
  I := 1;
  while I <= System.Length(FText) do
  begin
    if MatchAt(ANeedle, AOptions, I) then
    begin
      Inc(Result);
      Inc(I, System.Length(ANeedle));
    end
    else
      Inc(I);
  end;
end;

function TTyFinder.FindAll(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions): TTyFindMatches;
var
  Count, Found, Line, LineStart, Seen: Integer;
begin
  Result := nil;
  Count := 0;
  Line := 1;
  LineStart := 1;
  Seen := 1;
  Found := NextOffset(ANeedle, AOptions, 1);
  while Found > 0 do
  begin
    while Seen < Found do
    begin
      if FText[Seen] = #10 then
      begin
        Inc(Line);
        LineStart := Seen + 1;
      end;
      Inc(Seen);
    end;
    if Count = System.Length(Result) then
      SetLength(Result, Count * 2 + 8);
    Result[Count].Line := Line;
    Result[Count].Column := Found - LineStart + 1;
    Result[Count].Offset := Found;
    Result[Count].Length := System.Length(ANeedle);
    Inc(Count);
    Found := NextOffset(ANeedle, AOptions, Found + System.Length(ANeedle));
  end;
  SetLength(Result, Count);
end;

function TTyFinder.ReplaceOne(const AMatch: TTyFindMatch;
  const AReplacement: UnicodeString): Boolean;
begin
  Result := False;
  if AMatch.IsEmpty then
    Exit;
  if AMatch.Offset < 1 then
    Exit;
  if AMatch.Offset + AMatch.Length - 1 > System.Length(FText) then
    Exit;
  FText := Copy(FText, 1, AMatch.Offset - 1) + AReplacement +
    Copy(FText, AMatch.Offset + AMatch.Length,
    System.Length(FText) - AMatch.Offset - AMatch.Length + 1);
  Result := True;
end;

function TTyFinder.ReplaceAll(const ANeedle, AReplacement: UnicodeString;
  AOptions: TTyFindOptions): Integer;
var
  Found, Scan: Integer;
begin
  Result := 0;
  if System.Length(ANeedle) = 0 then
    Exit;
  Scan := 1;
  repeat
    Found := NextOffset(ANeedle, AOptions, Scan);
    if Found = 0 then
      Break;
    FText := Copy(FText, 1, Found - 1) + AReplacement +
      Copy(FText, Found + System.Length(ANeedle),
      System.Length(FText) - Found - System.Length(ANeedle) + 1);
    Inc(Result);
    Scan := Found + System.Length(AReplacement);
  until False;
end;

end.
