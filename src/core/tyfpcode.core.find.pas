unit tyfpcode.core.find;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils, uregexpr;

const
  FindLineLimitMs = QWord(5000);

type
  TTyFindOption = (tfoCaseSensitive, tfoWholeWord, tfoPattern);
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
    FPattern: TRegExpr;
    FProblem: string;
    FStopped: Boolean;
    FText: UnicodeString;
    function Compiled(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions): Boolean;
    function PatternMatches(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions): TTyFindMatches;
    function StandsAlone(AOffset, ALength: Integer): Boolean;
    function MatchAt(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; AOffset: Integer): Boolean;
    function MatchFor(AOffset, ALength: Integer): TTyFindMatch;
    function NextOffset(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; AFrom: Integer): Integer;
  public
    destructor Destroy; override;
    function ReplacementFor(const AMatch: TTyFindMatch; const ANeedle,
      AReplacement: UnicodeString; AOptions: TTyFindOptions): UnicodeString;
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
    property Problem: string read FProblem;
    property Stopped: Boolean read FStopped;
    property Text: UnicodeString read FText write FText;
  end;

function PatternProblem(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions): string;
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
  Result := not (tfoWholeWord in AOptions) or
    StandsAlone(AOffset, NeedleLength);
end;

function TTyFinder.StandsAlone(AOffset, ALength: Integer): Boolean;
begin
  Result := ((AOffset <= 1) or not IsWordCharacter(FText[AOffset - 1])) and
    ((AOffset + ALength > System.Length(FText)) or
    not IsWordCharacter(FText[AOffset + ALength]));
end;

destructor TTyFinder.Destroy;
begin
  FPattern.Free;
  inherited Destroy;
end;

function PlainProblem(const AText: string): string;
const
  Heading = 'TRegExpr compile: ';
begin
  Result := AText;
  if Copy(Result, 1, System.Length(Heading)) = Heading then
    Delete(Result, 1, System.Length(Heading));
end;

function TTyFinder.Compiled(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions): Boolean;
begin
  FProblem := '';
  FStopped := False;
  if not Assigned(FPattern) then
    FPattern := TRegExpr.Create;
  try
    FPattern.ModifierI := not (tfoCaseSensitive in AOptions);
    FPattern.ModifierS := False;
    FPattern.ModifierM := False;
    FPattern.Expression := ANeedle;
    FPattern.Compile;
  except
    on E: Exception do
      FProblem := PlainProblem(E.Message);
  end;
  Result := FProblem = '';
end;

function PatternProblem(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions): string;
var
  Finder: TTyFinder;
begin
  Result := '';
  if (ANeedle = '') or not (tfoPattern in AOptions) then
    Exit;
  Finder := TTyFinder.Create;
  try
    if not Finder.Compiled(ANeedle, AOptions) then
      Result := Finder.Problem;
  finally
    Finder.Free;
  end;
end;

function TTyFinder.PatternMatches(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions): TTyFindMatches;
var
  Count, Line, Start, Stop, Total: Integer;
  Since: QWord;

  procedure SearchLine;
  var
    At, Found: Integer;
  begin
    FPattern.InputString := Copy(FText, Start, Stop - Start);
    At := 1;
    while (At <= Stop - Start) and FPattern.ExecPos(At) do
    begin
      Found := FPattern.MatchLen[0];
      At := FPattern.MatchPos[0];
      if (Found = 0) or ((tfoWholeWord in AOptions) and
        not StandsAlone(Start + At - 1, Found)) then
      begin
        Inc(At);
        Continue;
      end;
      if Count = System.Length(Result) then
        SetLength(Result, Count * 2 + 8);
      Result[Count].Line := Line;
      Result[Count].Column := At;
      Result[Count].Offset := Start + At - 1;
      Result[Count].Length := Found;
      Inc(Count);
      Inc(At, Found);
    end;
  end;

begin
  Result := nil;
  if (ANeedle = '') or not Compiled(ANeedle, AOptions) then
    Exit;
  Count := 0;
  Line := 0;
  Start := 1;
  Total := System.Length(FText);
  Since := GetTickCount64;
  while Start <= Total do
  begin
    Inc(Line);
    Stop := Start;
    while (Stop <= Total) and (FText[Stop] <> #10) and
      (FText[Stop] <> #13) do
      Inc(Stop);
    if Stop > Start then
      SearchLine;
    if GetTickCount64 - Since > FindLineLimitMs then
    begin
      FStopped := True;
      Break;
    end;
    if (Stop < Total) and (FText[Stop] = #13) and (FText[Stop + 1] = #10) then
      Inc(Stop);
    Start := Stop + 1;
  end;
  SetLength(Result, Count);
end;

function TTyFinder.ReplacementFor(const AMatch: TTyFindMatch;
  const ANeedle, AReplacement: UnicodeString;
  AOptions: TTyFindOptions): UnicodeString;
var
  Start, Stop: Integer;
begin
  Result := AReplacement;
  if not (tfoPattern in AOptions) then
    Exit;
  if not Compiled(ANeedle, AOptions) then
    Exit;
  Start := AMatch.Offset - AMatch.Column + 1;
  Stop := AMatch.Offset;
  while (Stop <= System.Length(FText)) and (FText[Stop] <> #10) and
    (FText[Stop] <> #13) do
    Inc(Stop);
  FPattern.InputString := Copy(FText, Start, Stop - Start);
  if FPattern.ExecPos(AMatch.Column) and
    (FPattern.MatchPos[0] = AMatch.Column) then
    Result := FPattern.Substitute(AReplacement);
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
  Match: TTyFindMatch;
  Matches: TTyFindMatches;
begin
  AMatch := Default(TTyFindMatch);
  if System.Length(ANeedle) = 0 then
    Exit(False);
  if tfoPattern in AOptions then
  begin
    Matches := PatternMatches(ANeedle, AOptions);
    if System.Length(Matches) = 0 then
      Exit(False);
    AMatch := Matches[0];
    for Match in Matches do
      if (Match.Line > ALine) or ((Match.Line = ALine) and
        (Match.Column >= AColumn)) then
      begin
        AMatch := Match;
        Break;
      end;
    Exit(True);
  end;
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
  Match: TTyFindMatch;
  Matches: TTyFindMatches;
begin
  AMatch := Default(TTyFindMatch);
  if System.Length(ANeedle) = 0 then
    Exit(False);
  if tfoPattern in AOptions then
  begin
    Matches := PatternMatches(ANeedle, AOptions);
    if System.Length(Matches) = 0 then
      Exit(False);
    AMatch := Matches[High(Matches)];
    if (Matches[0].Line < ALine) or ((Matches[0].Line = ALine) and
      (Matches[0].Column < AColumn)) then
      for Match in Matches do
        if (Match.Line < ALine) or ((Match.Line = ALine) and
          (Match.Column < AColumn)) then
          AMatch := Match;
    Exit(True);
  end;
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
  if tfoPattern in AOptions then
    Exit(System.Length(PatternMatches(ANeedle, AOptions)));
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
  if tfoPattern in AOptions then
    Exit(PatternMatches(ANeedle, AOptions));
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
  Found, Index, Scan: Integer;
  Matches: TTyFindMatches;
  Changed: array of UnicodeString;
begin
  Result := 0;
  if System.Length(ANeedle) = 0 then
    Exit;
  if tfoPattern in AOptions then
  begin
    Matches := PatternMatches(ANeedle, AOptions);
    Changed := nil;
    SetLength(Changed, System.Length(Matches));
    for Index := 0 to High(Matches) do
      Changed[Index] := ReplacementFor(Matches[Index], ANeedle,
        AReplacement, AOptions);
    for Index := High(Matches) downto 0 do
      ReplaceOne(Matches[Index], Changed[Index]);
    Exit(System.Length(Matches));
  end;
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
