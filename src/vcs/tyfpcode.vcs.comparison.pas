unit tyfpcode.vcs.comparison;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.encodings;

type
  TTySourceLine = record
    Start: Integer;
    Length: Integer;
    EndLength: Integer;
  end;

  TTySourceLines = array of TTySourceLine;

  TTyComparedSide = record
    Bytes: RawByteString;
    Coding: TTyTextCoding;
    Lines: TTySourceLines;
    Binary: Boolean;
  end;

  TTyChange = record
    LeftFirst: Integer;
    LeftCount: Integer;
    RightFirst: Integer;
    RightCount: Integer;
  end;

  TTyChanges = array of TTyChange;

  TTyComparedRow = record
    Left: Integer;
    Right: Integer;
    Change: Integer;
  end;

  TTyComparedRows = array of TTyComparedRow;

  TTyComparisonWanted = function: Boolean of object;

  TTyComparison = record
    Left: TTyComparedSide;
    Right: TTyComparedSide;
    Changes: TTyChanges;
    Rows: TTyComparedRows;
    LineEndsDiffer: Boolean;
  end;

  TTyTextPart = record
    Start: Integer;
    Length: Integer;
  end;

  TTyTextParts = array of TTyTextPart;

const
  NoLine = -1;
  NoChange = -1;

function ReadSide(const ABytes: RawByteString): TTyComparedSide;
function LineText(const ASide: TTyComparedSide;
  ALine: Integer): UnicodeString;
function CompareSides(const ALeft, ARight: TTyComparedSide;
  AWanted: TTyComparisonWanted = nil): TTyComparison;
function CompareBytes(const ALeft, ARight: RawByteString): TTyComparison;
function RowOfChange(const AComparison: TTyComparison;
  AChange: Integer): Integer;
function RowOfRightLine(const AComparison: TTyComparison;
  ALine: Integer): Integer;
function TakeChange(const AComparison: TTyComparison; AChange: Integer;
  AFromRight: Boolean): RawByteString;
procedure ChangedParts(const ALeft, ARight: UnicodeString; out ALeftParts,
  ARightParts: TTyTextParts);

implementation

const
  BinaryLookBytes = 8000;
  LargestTable = 6000000;
  WaySame = 0;
  WayLeft = 1;
  WayRight = 2;
  MostWordPairs = 160000;

type
  TTyNumbers = array of Integer;

  TTyLineNumbers = class
  private
    FCount: Integer;
    FHeads: array of Integer;
    FNext: array of Integer;
    FSideOf: array of Integer;
    FLineOf: array of Integer;
    FMask: Integer;
  public
    constructor Create(ALines: Integer);
    function NumberOf(const ASides: array of TTyComparedSide; ASide,
      ALine: Integer): Integer;
  end;

  TTyLineComparer = class
  private
    FChanges: TTyChanges;
    FCount: Integer;
    FLeft: TTyNumbers;
    FRight: TTyNumbers;
    FLeftSeen: TTyNumbers;
    FRightSeen: TTyNumbers;
    FLeftAt: TTyNumbers;
    FRightAt: TTyNumbers;
    FWanted: TTyComparisonWanted;
    procedure Add(ALeftFirst, ALeftLast, ARightFirst, ARightLast: Integer);
    procedure Compare(ALeftFirst, ALeftLast, ARightFirst,
      ARightLast: Integer);
    function ByAnchors(ALeftFirst, ALeftLast, ARightFirst,
      ARightLast: Integer): Boolean;
    function ByTable(ALeftFirst, ALeftLast, ARightFirst,
      ARightLast: Integer): Boolean;
  public
    constructor Create(const ALeft, ARight: TTyNumbers; ANumbers: Integer;
      AWanted: TTyComparisonWanted);
    function Run: TTyChanges;
  end;

function IsBinary(const ABytes: RawByteString;
  const ACoding: TTyTextCoding): Boolean;
var
  Index: Integer;
begin
  if ACoding.Encoding in [teUtf16Le, teUtf16Be] then
    Exit(True);
  for Index := 1 to Length(ABytes) do
    if Index > BinaryLookBytes then
      Exit(False)
    else if ABytes[Index] = #0 then
      Exit(True);
  Result := False;
end;

function ReadSide(const ABytes: RawByteString): TTyComparedSide;
var
  Count, Start, Stop: Integer;
begin
  Result := Default(TTyComparedSide);
  Result.Bytes := ABytes;
  Result.Coding := DetectCoding(ABytes, FallbackCodePage);
  Result.Binary := IsBinary(ABytes, Result.Coding);
  if Result.Binary then
    Exit;
  Count := 0;
  Start := 1;
  while Start <= Length(ABytes) do
  begin
    Stop := Start;
    while (Stop <= Length(ABytes)) and
      not (ABytes[Stop] in [#10, #13]) do
      Inc(Stop);
    if Count = Length(Result.Lines) then
      SetLength(Result.Lines, Count * 2 + 256);
    Result.Lines[Count].Start := Start;
    Result.Lines[Count].Length := Stop - Start;
    Result.Lines[Count].EndLength := 0;
    if Stop <= Length(ABytes) then
    begin
      Result.Lines[Count].EndLength := 1;
      if (ABytes[Stop] = #13) and (Stop < Length(ABytes)) and
        (ABytes[Stop + 1] = #10) then
        Result.Lines[Count].EndLength := 2;
    end;
    Start := Stop + Result.Lines[Count].EndLength;
    if Result.Lines[Count].EndLength = 0 then
      Start := Length(ABytes) + 1;
    Inc(Count);
  end;
  SetLength(Result.Lines, Count);
end;

function LineText(const ASide: TTyComparedSide;
  ALine: Integer): UnicodeString;
var
  Bytes: RawByteString;
  Coding: TTyTextCoding;
begin
  Result := '';
  if (ALine < 0) or (ALine > High(ASide.Lines)) then
    Exit;
  Bytes := Copy(ASide.Bytes, ASide.Lines[ALine].Start,
    ASide.Lines[ALine].Length);
  Coding := ASide.Coding;
  if Coding.Encoding = teUtf8Bom then
  begin
    Coding := TextCoding(teUtf8);
    if (ALine = 0) and (Copy(Bytes, 1, 3) = #$EF#$BB#$BF) then
      Delete(Bytes, 1, 3);
  end;
  if (Coding.Encoding = teUnsupported) or
    not TryDecodeText(Bytes, Coding, Result) then
    Result := UnicodeString(string(Bytes));
end;

constructor TTyLineNumbers.Create(ALines: Integer);
var
  Index: Integer;
begin
  inherited Create;
  FMask := 1023;
  while FMask < ALines do
    FMask := FMask * 2 + 1;
  SetLength(FHeads, FMask + 1);
  for Index := 0 to FMask do
    FHeads[Index] := -1;
  SetLength(FNext, ALines);
  SetLength(FSideOf, ALines);
  SetLength(FLineOf, ALines);
end;

{$PUSH}{$Q-}{$R-}
function HashOf(const ASide: TTyComparedSide; ALine: Integer): LongWord;
var
  Index: Integer;
begin
  Result := 2166136261;
  for Index := ASide.Lines[ALine].Start to ASide.Lines[ALine].Start +
    ASide.Lines[ALine].Length - 1 do
    Result := (Result xor Ord(ASide.Bytes[Index])) * 16777619;
end;
{$POP}

function SameLine(const ALeft: TTyComparedSide; ALeftLine: Integer;
  const ARight: TTyComparedSide; ARightLine: Integer): Boolean;
var
  Length_: Integer;
begin
  Length_ := ALeft.Lines[ALeftLine].Length;
  Result := (Length_ = ARight.Lines[ARightLine].Length) and
    ((Length_ = 0) or (CompareByte(
    ALeft.Bytes[ALeft.Lines[ALeftLine].Start],
    ARight.Bytes[ARight.Lines[ARightLine].Start], Length_) = 0));
end;

function TTyLineNumbers.NumberOf(const ASides: array of TTyComparedSide;
  ASide, ALine: Integer): Integer;
var
  Slot: Integer;
begin
  Slot := HashOf(ASides[ASide], ALine) and LongWord(FMask);
  Result := FHeads[Slot];
  while Result >= 0 do
  begin
    if SameLine(ASides[ASide], ALine, ASides[FSideOf[Result]],
      FLineOf[Result]) then
      Exit;
    Result := FNext[Result];
  end;
  Result := FCount;
  FSideOf[Result] := ASide;
  FLineOf[Result] := ALine;
  FNext[Result] := FHeads[Slot];
  FHeads[Slot] := Result;
  Inc(FCount);
end;

constructor TTyLineComparer.Create(const ALeft, ARight: TTyNumbers;
  ANumbers: Integer; AWanted: TTyComparisonWanted);
begin
  inherited Create;
  FLeft := ALeft;
  FRight := ARight;
  FWanted := AWanted;
  SetLength(FLeftSeen, ANumbers);
  SetLength(FRightSeen, ANumbers);
  SetLength(FLeftAt, ANumbers);
  SetLength(FRightAt, ANumbers);
end;

procedure TTyLineComparer.Add(ALeftFirst, ALeftLast, ARightFirst,
  ARightLast: Integer);
begin
  if (ALeftLast < ALeftFirst) and (ARightLast < ARightFirst) then
    Exit;
  if (FCount > 0) and (FChanges[FCount - 1].LeftFirst +
    FChanges[FCount - 1].LeftCount = ALeftFirst) and
    (FChanges[FCount - 1].RightFirst + FChanges[FCount - 1].RightCount =
    ARightFirst) then
  begin
    Inc(FChanges[FCount - 1].LeftCount, ALeftLast - ALeftFirst + 1);
    Inc(FChanges[FCount - 1].RightCount, ARightLast - ARightFirst + 1);
    Exit;
  end;
  if FCount = Length(FChanges) then
    SetLength(FChanges, FCount * 2 + 16);
  FChanges[FCount].LeftFirst := ALeftFirst;
  FChanges[FCount].LeftCount := ALeftLast - ALeftFirst + 1;
  FChanges[FCount].RightFirst := ARightFirst;
  FChanges[FCount].RightCount := ARightLast - ARightFirst + 1;
  Inc(FCount);
end;

function TTyLineComparer.ByAnchors(ALeftFirst, ALeftLast, ARightFirst,
  ARightLast: Integer): Boolean;
var
  Anchors, Before, Tails: TTyNumbers;
  Count, High_, Index, LastLeft, LastRight, Low_, Middle, Number,
  Place: Integer;
begin
  for Index := ALeftFirst to ALeftLast do
  begin
    FLeftSeen[FLeft[Index]] := 0;
    FRightSeen[FLeft[Index]] := 0;
  end;
  for Index := ARightFirst to ARightLast do
  begin
    FLeftSeen[FRight[Index]] := 0;
    FRightSeen[FRight[Index]] := 0;
  end;
  for Index := ALeftFirst to ALeftLast do
  begin
    Inc(FLeftSeen[FLeft[Index]]);
    FLeftAt[FLeft[Index]] := Index;
  end;
  for Index := ARightFirst to ARightLast do
  begin
    Inc(FRightSeen[FRight[Index]]);
    FRightAt[FRight[Index]] := Index;
  end;
  Tails := nil;
  Before := nil;
  SetLength(Tails, ALeftLast - ALeftFirst + 1);
  SetLength(Before, ALeftLast - ALeftFirst + 1);
  Count := 0;
  for Index := ALeftFirst to ALeftLast do
  begin
    Number := FLeft[Index];
    if (FLeftSeen[Number] <> 1) or (FRightSeen[Number] <> 1) then
      Continue;
    Low_ := 0;
    High_ := Count;
    while Low_ < High_ do
    begin
      Middle := (Low_ + High_) div 2;
      if FRightAt[FLeft[Tails[Middle]]] < FRightAt[Number] then
        Low_ := Middle + 1
      else
        High_ := Middle;
    end;
    Before[Index - ALeftFirst] := -1;
    if Low_ > 0 then
      Before[Index - ALeftFirst] := Tails[Low_ - 1];
    Tails[Low_] := Index;
    if Low_ = Count then
      Inc(Count);
  end;
  Result := Count > 0;
  if not Result then
    Exit;
  Anchors := nil;
  SetLength(Anchors, Count);
  Place := Tails[Count - 1];
  for Index := Count - 1 downto 0 do
  begin
    Anchors[Index] := Place;
    Place := Before[Place - ALeftFirst];
  end;
  SetLength(Tails, Count);
  for Index := 0 to Count - 1 do
    Tails[Index] := FRightAt[FLeft[Anchors[Index]]];
  LastLeft := ALeftFirst;
  LastRight := ARightFirst;
  for Index := 0 to Count - 1 do
  begin
    Compare(LastLeft, Anchors[Index] - 1, LastRight, Tails[Index] - 1);
    LastLeft := Anchors[Index] + 1;
    LastRight := Tails[Index] + 1;
  end;
  Compare(LastLeft, ALeftLast, LastRight, ARightLast);
end;

function TTyLineComparer.ByTable(ALeftFirst, ALeftLast, ARightFirst,
  ARightLast: Integer): Boolean;
var
  Above, Current, Swap: TTyNumbers;
  Lefts, Rights, X, Y: Integer;
  Ways: array of Byte;
begin
  Lefts := ALeftLast - ALeftFirst + 1;
  Rights := ARightLast - ARightFirst + 1;
  Result := Int64(Lefts) * Rights <= LargestTable;
  if not Result then
    Exit;
  Ways := nil;
  Above := nil;
  Current := nil;
  SetLength(Ways, Lefts * Rights);
  SetLength(Above, Rights + 1);
  SetLength(Current, Rights + 1);
  for X := Lefts - 1 downto 0 do
  begin
    for Y := Rights - 1 downto 0 do
      if FLeft[ALeftFirst + X] = FRight[ARightFirst + Y] then
      begin
        Current[Y] := Above[Y + 1] + 1;
        Ways[X * Rights + Y] := WaySame;
      end
      else if Above[Y] >= Current[Y + 1] then
      begin
        Current[Y] := Above[Y];
        Ways[X * Rights + Y] := WayLeft;
      end
      else
      begin
        Current[Y] := Current[Y + 1];
        Ways[X * Rights + Y] := WayRight;
      end;
    Swap := Above;
    Above := Current;
    Current := Swap;
  end;
  X := 0;
  Y := 0;
  while (X < Lefts) and (Y < Rights) do
    case Ways[X * Rights + Y] of
      WaySame:
        begin
          Inc(X);
          Inc(Y);
        end;
      WayLeft:
        begin
          Add(ALeftFirst + X, ALeftFirst + X, ARightFirst + Y,
            ARightFirst + Y - 1);
          Inc(X);
        end;
      WayRight:
        begin
          Add(ALeftFirst + X, ALeftFirst + X - 1, ARightFirst + Y,
            ARightFirst + Y);
          Inc(Y);
        end;
    end;
  Add(ALeftFirst + X, ALeftLast, ARightFirst + Y, ARightLast);
end;

procedure TTyLineComparer.Compare(ALeftFirst, ALeftLast, ARightFirst,
  ARightLast: Integer);
begin
  if Assigned(FWanted) and not FWanted() then
    Exit;
  while (ALeftFirst <= ALeftLast) and (ARightFirst <= ARightLast) and
    (FLeft[ALeftFirst] = FRight[ARightFirst]) do
  begin
    Inc(ALeftFirst);
    Inc(ARightFirst);
  end;
  while (ALeftFirst <= ALeftLast) and (ARightFirst <= ARightLast) and
    (FLeft[ALeftLast] = FRight[ARightLast]) do
  begin
    Dec(ALeftLast);
    Dec(ARightLast);
  end;
  if (ALeftFirst > ALeftLast) or (ARightFirst > ARightLast) or
    not (ByAnchors(ALeftFirst, ALeftLast, ARightFirst, ARightLast) or
    ByTable(ALeftFirst, ALeftLast, ARightFirst, ARightLast)) then
    Add(ALeftFirst, ALeftLast, ARightFirst, ARightLast);
end;

function TTyLineComparer.Run: TTyChanges;
begin
  Compare(0, High(FLeft), 0, High(FRight));
  SetLength(FChanges, FCount);
  Result := FChanges;
end;

procedure MakeRows(var AComparison: TTyComparison);
var
  Change, Count, Index, Left, Right, Taller: Integer;

  procedure Put(ALeft, ARight, AChange: Integer);
  begin
    AComparison.Rows[Count].Left := ALeft;
    AComparison.Rows[Count].Right := ARight;
    AComparison.Rows[Count].Change := AChange;
    Inc(Count);
  end;

  procedure PutSame(AUntil: Integer);
  begin
    while Left < AUntil do
    begin
      Put(Left, Right, NoChange);
      Inc(Left);
      Inc(Right);
    end;
  end;

begin
  SetLength(AComparison.Rows, Length(AComparison.Left.Lines) +
    Length(AComparison.Right.Lines));
  Count := 0;
  Left := 0;
  Right := 0;
  for Change := 0 to High(AComparison.Changes) do
    with AComparison.Changes[Change] do
    begin
      PutSame(LeftFirst);
      Taller := LeftCount;
      if RightCount > Taller then
        Taller := RightCount;
      for Index := 0 to Taller - 1 do
      begin
        if Index >= LeftCount then
          Put(NoLine, RightFirst + Index, Change)
        else if Index >= RightCount then
          Put(LeftFirst + Index, NoLine, Change)
        else
          Put(LeftFirst + Index, RightFirst + Index, Change);
      end;
      Left := LeftFirst + LeftCount;
      Right := RightFirst + RightCount;
    end;
  PutSame(Length(AComparison.Left.Lines));
  SetLength(AComparison.Rows, Count);
end;

function EndsOf(const ASide: TTyComparedSide; ALine: Integer): RawByteString;
begin
  Result := Copy(ASide.Bytes, ASide.Lines[ALine].Start +
    ASide.Lines[ALine].Length, ASide.Lines[ALine].EndLength);
end;

function CompareSides(const ALeft, ARight: TTyComparedSide;
  AWanted: TTyComparisonWanted): TTyComparison;
var
  Comparer: TTyLineComparer;
  Index: Integer;
  Left, Right: TTyNumbers;
  Numbers: TTyLineNumbers;
  Row: TTyComparedRow;
begin
  Result := Default(TTyComparison);
  Result.Left := ALeft;
  Result.Right := ARight;
  Left := nil;
  Right := nil;
  SetLength(Left, Length(ALeft.Lines));
  SetLength(Right, Length(ARight.Lines));
  Numbers := TTyLineNumbers.Create(Length(Left) + Length(Right));
  try
    for Index := 0 to High(Left) do
      Left[Index] := Numbers.NumberOf([ALeft, ARight], 0, Index);
    for Index := 0 to High(Right) do
      Right[Index] := Numbers.NumberOf([ALeft, ARight], 1, Index);
  finally
    Numbers.Free;
  end;
  Comparer := TTyLineComparer.Create(Left, Right, Length(Left) +
    Length(Right), AWanted);
  try
    Result.Changes := Comparer.Run;
  finally
    Comparer.Free;
  end;
  MakeRows(Result);
  for Row in Result.Rows do
    if (Row.Change = NoChange) and (EndsOf(ALeft, Row.Left) <>
      EndsOf(ARight, Row.Right)) then
    begin
      Result.LineEndsDiffer := True;
      Exit;
    end;
end;

function CompareBytes(const ALeft, ARight: RawByteString): TTyComparison;
begin
  Result := CompareSides(ReadSide(ALeft), ReadSide(ARight));
end;

function RowOfChange(const AComparison: TTyComparison;
  AChange: Integer): Integer;
begin
  for Result := 0 to High(AComparison.Rows) do
    if AComparison.Rows[Result].Change = AChange then
      Exit;
  Result := -1;
end;

function RowOfRightLine(const AComparison: TTyComparison;
  ALine: Integer): Integer;
begin
  for Result := 0 to High(AComparison.Rows) do
    if AComparison.Rows[Result].Right = ALine then
      Exit;
  Result := -1;
end;

function TakeChange(const AComparison: TTyComparison; AChange: Integer;
  AFromRight: Boolean): RawByteString;
var
  Ending: RawByteString;
  Kept, Taken: TTyComparedSide;
  KeptCount, KeptFirst, TakenCount, TakenFirst: Integer;

  procedure Append(const ASide: TTyComparedSide; AFirst, ACount: Integer);
  var
    Index: Integer;
  begin
    for Index := AFirst to AFirst + ACount - 1 do
    begin
      if (Result <> '') and not (Result[Length(Result)] in [#10, #13]) then
        Result := Result + Ending;
      Result := Result + Copy(ASide.Bytes, ASide.Lines[Index].Start,
        ASide.Lines[Index].Length + ASide.Lines[Index].EndLength);
    end;
  end;

begin
  with AComparison.Changes[AChange] do
    if AFromRight then
    begin
      Kept := AComparison.Left;
      Taken := AComparison.Right;
      KeptFirst := LeftFirst;
      KeptCount := LeftCount;
      TakenFirst := RightFirst;
      TakenCount := RightCount;
    end
    else
    begin
      Kept := AComparison.Right;
      Taken := AComparison.Left;
      KeptFirst := RightFirst;
      KeptCount := RightCount;
      TakenFirst := LeftFirst;
      TakenCount := LeftCount;
    end;
  Ending := #10;
  if (Length(Kept.Lines) > 0) and (Kept.Lines[0].EndLength > 0) then
    Ending := EndsOf(Kept, 0)
  else if (Length(Taken.Lines) > 0) and (Taken.Lines[0].EndLength > 0) then
    Ending := EndsOf(Taken, 0);
  Result := '';
  Append(Kept, 0, KeptFirst);
  Append(Taken, TakenFirst, TakenCount);
  Append(Kept, KeptFirst + KeptCount, Length(Kept.Lines) - KeptFirst -
    KeptCount);
end;

function SplitWords(const AText: UnicodeString): TTyTextParts;
var
  Count, Start, Stop: Integer;

  function IsPart(AChar: WideChar): Boolean;
  begin
    case AChar of
      'A'..'Z', 'a'..'z', '0'..'9', '_', #$80..#$FFFF: Result := True;
    else
      Result := False;
    end;
  end;

begin
  Result := nil;
  Count := 0;
  Start := 1;
  while Start <= Length(AText) do
  begin
    Stop := Start + 1;
    if IsPart(AText[Start]) then
      while (Stop <= Length(AText)) and IsPart(AText[Stop]) do
        Inc(Stop)
    else if AText[Start] = ' ' then
      while (Stop <= Length(AText)) and (AText[Stop] = ' ') do
        Inc(Stop);
    if Count = Length(Result) then
      SetLength(Result, Count * 2 + 32);
    Result[Count].Start := Start;
    Result[Count].Length := Stop - Start;
    Inc(Count);
    Start := Stop;
  end;
  SetLength(Result, Count);
end;

procedure AddPart(var AParts: TTyTextParts; AStart, ALength: Integer);
begin
  if (Length(AParts) > 0) and (AParts[High(AParts)].Start +
    AParts[High(AParts)].Length = AStart) then
  begin
    Inc(AParts[High(AParts)].Length, ALength);
    Exit;
  end;
  SetLength(AParts, Length(AParts) + 1);
  AParts[High(AParts)].Start := AStart;
  AParts[High(AParts)].Length := ALength;
end;

procedure ChangedParts(const ALeft, ARight: UnicodeString; out ALeftParts,
  ARightParts: TTyTextParts);
var
  Change: TTyChange;
  Changes: TTyChanges;
  Comparer: TTyLineComparer;
  Index: Integer;
  Known: TStringList;
  Left, Right: TTyNumbers;
  LeftWords, RightWords: TTyTextParts;

  function NumberOf(const AText: UnicodeString;
    const APart: TTyTextPart): Integer;
  var
    Word: string;
  begin
    Word := UTF8Encode(Copy(AText, APart.Start, APart.Length));
    if Known.Find(Word, Result) then
      Exit(PtrInt(Known.Objects[Result]));
    Result := Known.Count;
    Known.AddObject(Word, TObject(PtrInt(Result)));
  end;

begin
  ALeftParts := nil;
  ARightParts := nil;
  LeftWords := SplitWords(ALeft);
  RightWords := SplitWords(ARight);
  if Int64(Length(LeftWords)) * Length(RightWords) > MostWordPairs then
  begin
    AddPart(ALeftParts, 1, Length(ALeft));
    AddPart(ARightParts, 1, Length(ARight));
    Exit;
  end;
  Left := nil;
  Right := nil;
  SetLength(Left, Length(LeftWords));
  SetLength(Right, Length(RightWords));
  Known := TStringList.Create;
  try
    Known.CaseSensitive := True;
    Known.UseLocale := False;
    Known.Sorted := True;
    for Index := 0 to High(Left) do
      Left[Index] := NumberOf(ALeft, LeftWords[Index]);
    for Index := 0 to High(Right) do
      Right[Index] := NumberOf(ARight, RightWords[Index]);
  finally
    Known.Free;
  end;
  Comparer := TTyLineComparer.Create(Left, Right, Length(Left) +
    Length(Right), nil);
  try
    Changes := Comparer.Run;
  finally
    Comparer.Free;
  end;
  for Change in Changes do
  begin
    for Index := Change.LeftFirst to Change.LeftFirst +
      Change.LeftCount - 1 do
      AddPart(ALeftParts, LeftWords[Index].Start, LeftWords[Index].Length);
    for Index := Change.RightFirst to Change.RightFirst +
      Change.RightCount - 1 do
      AddPart(ARightParts, RightWords[Index].Start,
        RightWords[Index].Length);
  end;
end;

end.
