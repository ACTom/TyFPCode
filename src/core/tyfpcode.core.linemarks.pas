unit tyfpcode.core.linemarks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  LineMarkFree = -1;
  LinesOfAgreement = 4;
  LinesLookedAtBelow = 12;
  LineMarkSearchReach = 200;

type
  TTyLineMark = record
    Line: Integer;
    Tag: Integer;
    Text: string;
    Note: string;
  end;

  TTyLineMarkArray = array of TTyLineMark;

  TTyPlacedMark = record
    Path: string;
    Mark: TTyLineMark;
  end;

  TTyPlacedMarks = array of TTyPlacedMark;

  TTyLineMarks = class
  private type
    TMarkedFile = record
      Path: string;
      Marks: TTyLineMarkArray;
      Seen: UnicodeString;
      HasSeen: Boolean;
    end;
  private
    FFiles: array of TMarkedFile;
    FRevision: Integer;
    function FileAt(const APath: string; AWanted: Boolean): Integer;
    procedure DropFile(AIndex: Integer);
    procedure Settle(AIndex: Integer; const AText: UnicodeString);
    procedure Align(AIndex: Integer; const AOld, ANew: TStringArray;
      AFirst: Integer);
    procedure Shift(AIndex: Integer; const AText: UnicodeString);
    procedure TakeTexts(AIndex: Integer; const AText: UnicodeString);
  public
    procedure Put(const APath: string; ALine: Integer;
      ATag: Integer = LineMarkFree);
    function Remove(const APath: string; ALine: Integer;
      ATag: Integer = LineMarkFree): Boolean;
    procedure RemoveAll(const APath: string = '');
    function Toggle(const APath: string; ALine: Integer;
      ATag: Integer = LineMarkFree): Boolean;
    function Follow(const APath: string;
      const AText: UnicodeString): Boolean;
    function MarksOf(const APath: string): TTyLineMarkArray;
    function HasMark(const APath: string; ALine: Integer): Boolean;
    function NoteOf(const APath: string; ALine: Integer;
      ATag: Integer = LineMarkFree): string;
    procedure SetNote(const APath: string; ALine: Integer;
      const ANote: string; ATag: Integer = LineMarkFree);
    function TryTag(ATag: Integer; out APlace: TTyPlacedMark): Boolean;
    function All: TTyPlacedMarks;
    function Step(const APath: string; ALine: Integer; AForward: Boolean;
      out APlace: TTyPlacedMark): Boolean;
    function Count: Integer;
    function Saved: TStringArray;
    procedure Restore(const ALines: array of string);
    property Revision: Integer read FRevision;
  end;

function LinesOfText(const AText: UnicodeString): Integer;
function LineOfText(const AText: UnicodeString; ALine: Integer): string;

implementation

const
  MarkSeparator = #9;

function LineBreaksIn(const AText: UnicodeString; AFrom,
  AStop: Integer): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := AFrom to AStop do
    if AText[Index] = #10 then
      Inc(Result);
end;

function LinesOfText(const AText: UnicodeString): Integer;
begin
  Result := LineBreaksIn(AText, 1, Length(AText)) + 1;
end;

function LineOfText(const AText: UnicodeString; ALine: Integer): string;
var
  Line, Start, Stop: Integer;
begin
  Line := 1;
  Start := 1;
  while (Line < ALine) and (Start <= Length(AText)) do
  begin
    if AText[Start] = #10 then
      Inc(Line);
    Inc(Start);
  end;
  if Line < ALine then
    Exit('');
  Stop := Start;
  while (Stop <= Length(AText)) and (AText[Stop] <> #10) and
    (AText[Stop] <> #13) do
    Inc(Stop);
  Result := Trim(UTF8Encode(Copy(AText, Start, Stop - Start)));
end;

function TTyLineMarks.FileAt(const APath: string;
  AWanted: Boolean): Integer;
begin
  for Result := 0 to High(FFiles) do
    if SameFileName(FFiles[Result].Path, APath) then
      Exit;
  Result := -1;
  if not AWanted then
    Exit;
  Result := Length(FFiles);
  SetLength(FFiles, Result + 1);
  FFiles[Result].Path := APath;
end;

procedure TTyLineMarks.DropFile(AIndex: Integer);
begin
  Delete(FFiles, AIndex, 1);
end;

procedure TTyLineMarks.Put(const APath: string; ALine, ATag: Integer);
var
  At, Owner: Integer;
  Mark: TTyLineMark;
  Place: TTyPlacedMark;
begin
  if (ATag <> LineMarkFree) and TryTag(ATag, Place) then
    Remove(Place.Path, Place.Mark.Line, ATag);
  Owner := FileAt(APath, True);
  At := 0;
  while (At < Length(FFiles[Owner].Marks)) and
    (FFiles[Owner].Marks[At].Line < ALine) do
    Inc(At);
  Mark.Line := ALine;
  Mark.Tag := ATag;
  Mark.Text := '';
  Mark.Note := '';
  if FFiles[Owner].HasSeen then
    Mark.Text := LineOfText(FFiles[Owner].Seen, ALine);
  Insert(Mark, FFiles[Owner].Marks, At);
  Inc(FRevision);
end;

function TTyLineMarks.Remove(const APath: string; ALine,
  ATag: Integer): Boolean;
var
  Index, Owner: Integer;
begin
  Result := False;
  Owner := FileAt(APath, False);
  if Owner < 0 then
    Exit;
  for Index := High(FFiles[Owner].Marks) downto 0 do
    if (FFiles[Owner].Marks[Index].Line = ALine) and
      (FFiles[Owner].Marks[Index].Tag = ATag) then
    begin
      Delete(FFiles[Owner].Marks, Index, 1);
      Result := True;
    end;
  if not Result then
    Exit;
  Inc(FRevision);
  if Length(FFiles[Owner].Marks) = 0 then
    DropFile(Owner);
end;

procedure TTyLineMarks.RemoveAll(const APath: string);
var
  Index: Integer;
begin
  for Index := High(FFiles) downto 0 do
    if (APath = '') or SameFileName(FFiles[Index].Path, APath) then
    begin
      DropFile(Index);
      Inc(FRevision);
    end;
end;

function TTyLineMarks.Toggle(const APath: string; ALine,
  ATag: Integer): Boolean;
begin
  Result := not Remove(APath, ALine, ATag);
  if Result then
    Put(APath, ALine, ATag);
end;

procedure TTyLineMarks.TakeTexts(AIndex: Integer;
  const AText: UnicodeString);
var
  Index, Line, Start, Stop: Integer;
begin
  Line := 1;
  Start := 1;
  for Index := 0 to High(FFiles[AIndex].Marks) do
  begin
    while (Line < FFiles[AIndex].Marks[Index].Line) and
      (Start <= Length(AText)) do
    begin
      if AText[Start] = #10 then
        Inc(Line);
      Inc(Start);
    end;
    Stop := Start;
    while (Stop <= Length(AText)) and (AText[Stop] <> #10) and
      (AText[Stop] <> #13) do
      Inc(Stop);
    if Line = FFiles[AIndex].Marks[Index].Line then
      FFiles[AIndex].Marks[Index].Text :=
        Trim(UTF8Encode(Copy(AText, Start, Stop - Start)));
  end;
end;

procedure TTyLineMarks.Settle(AIndex: Integer; const AText: UnicodeString);
var
  Lines: TStringList;
  Index, Reach, Wanted: Integer;

  function IsThere(ALine: Integer): Boolean;
  begin
    Result := (ALine >= 1) and (ALine <= Lines.Count) and
      (Trim(Lines[ALine - 1]) = FFiles[AIndex].Marks[Index].Text);
  end;

begin
  Lines := TStringList.Create;
  try
    Lines.Text := UTF8Encode(AText);
    for Index := High(FFiles[AIndex].Marks) downto 0 do
    begin
      Wanted := FFiles[AIndex].Marks[Index].Line;
      if (FFiles[AIndex].Marks[Index].Text <> '') and
        not IsThere(Wanted) then
        for Reach := 1 to LineMarkSearchReach do
        begin
          if IsThere(Wanted - Reach) then
            Wanted := Wanted - Reach
          else if IsThere(Wanted + Reach) then
            Wanted := Wanted + Reach
          else
            Continue;
          Break;
        end;
      if Wanted > Lines.Count then
        Delete(FFiles[AIndex].Marks, Index, 1)
      else
        FFiles[AIndex].Marks[Index].Line := Wanted;
    end;
  finally
    Lines.Free;
  end;
end;

type
  TTyTextChange = record
    First: Integer;
    OldStop: Integer;
    NewStop: Integer;
  end;

function ChangeBetween(const AOld, ANew: UnicodeString): TTyTextChange;
var
  Limit, Tail: Integer;
begin
  Limit := Length(AOld);
  if Length(ANew) < Limit then
    Limit := Length(ANew);
  Result.First := 1;
  while (Result.First <= Limit) and
    (AOld[Result.First] = ANew[Result.First]) do
    Inc(Result.First);
  Tail := 0;
  while (Tail < Limit - Result.First + 1) and
    (AOld[Length(AOld) - Tail] = ANew[Length(ANew) - Tail]) do
    Inc(Tail);
  Result.OldStop := Length(AOld) - Tail;
  Result.NewStop := Length(ANew) - Tail;
end;

procedure SlideToLineStart(const AText: UnicodeString;
  var AChange: TTyTextChange; AStop: Integer);
var
  Slide: Integer;
begin
  Slide := 0;
  while (AChange.First - Slide > 1) and
    (AText[AChange.First - Slide - 1] <> #10) do
  begin
    if AText[AChange.First - Slide - 1] <> AText[AStop - Slide] then
      Exit;
    Inc(Slide);
  end;
  Dec(AChange.First, Slide);
  Dec(AChange.OldStop, Slide);
  Dec(AChange.NewStop, Slide);
end;

function LinesOf(const AText: UnicodeString; AFirst,
  ALast: Integer): TStringArray;
var
  Finish, Index, More, Start: Integer;
begin
  Start := AFirst;
  while (Start > 1) and (AText[Start - 1] <> #10) do
    Dec(Start);
  Finish := ALast + 1;
  for More := 0 to LinesLookedAtBelow do
  begin
    if More > 0 then
      Inc(Finish);
    while (Finish <= Length(AText)) and (AText[Finish] <> #10) do
      Inc(Finish);
  end;
  if Finish > Length(AText) + 1 then
    Finish := Length(AText) + 1;
  Result := string(UTF8Encode(Copy(AText, Start, Finish - Start))).Split(
    [#10]);
  for Index := 0 to High(Result) do
    Result[Index] := Trim(Result[Index]);
end;

function AgreementAt(const AOld, ANew: TStringArray; AOldLine,
  ANewLine: Integer): Integer;

  function Agree(AAway: Integer): Boolean;
  var
    InNew, InOld: Boolean;
  begin
    InOld := (AOldLine + AAway >= 0) and (AOldLine + AAway <= High(AOld));
    InNew := (ANewLine + AAway >= 0) and (ANewLine + AAway <= High(ANew));
    Result := (InOld = InNew) and (not InOld or
      (AOld[AOldLine + AAway] = ANew[ANewLine + AAway]));
  end;

var
  Away: Integer;
begin
  Result := 0;
  for Away := 1 to LinesOfAgreement do
  begin
    if not Agree(-Away) then
      Break;
    Inc(Result);
  end;
  for Away := 1 to LinesOfAgreement do
  begin
    if not Agree(Away) then
      Break;
    Inc(Result);
  end;
end;

function SameLineIn(const AOld, ANew: TStringArray; ALine: Integer): Integer;
var
  Best, Index, Score: Integer;
begin
  Result := -1;
  Best := -1;
  for Index := 0 to High(ANew) do
    if ANew[Index] = AOld[ALine] then
    begin
      Score := AgreementAt(AOld, ANew, ALine, Index);
      if (Score > Best) or ((Score = Best) and
        (Abs(Index - ALine) < Abs(Result - ALine))) then
      begin
        Best := Score;
        Result := Index;
      end;
    end;
  if (Best = 0) and (AOld[ALine] = '') then
    Result := -1;
end;

function PlaceBetween(const AOld, ANew: TStringArray;
  ALine: Integer): Integer;
var
  Above, Below: Integer;
begin
  Result := SameLineIn(AOld, ANew, ALine);
  if Result >= 0 then
    Exit;
  Above := -1;
  if ALine > 0 then
    Above := SameLineIn(AOld, ANew, ALine - 1);
  Below := High(ANew) + 1;
  if ALine < High(AOld) then
    Below := SameLineIn(AOld, ANew, ALine + 1);
  if Below = Above + 2 then
    Result := Above + 1;
end;

procedure TTyLineMarks.Align(AIndex: Integer; const AOld, ANew: TStringArray;
  AFirst: Integer);
var
  Index, Line, Place: Integer;
begin
  for Index := High(FFiles[AIndex].Marks) downto 0 do
  begin
    Line := FFiles[AIndex].Marks[Index].Line;
    if Line < AFirst then
      Continue;
    if Line > AFirst + High(AOld) then
    begin
      FFiles[AIndex].Marks[Index].Line := Line + Length(ANew) -
        Length(AOld);
      Continue;
    end;
    Place := PlaceBetween(AOld, ANew, Line - AFirst);
    if Place >= 0 then
      FFiles[AIndex].Marks[Index].Line := AFirst + Place
    else if Length(AOld) <> Length(ANew) then
      Delete(FFiles[AIndex].Marks, Index, 1);
  end;
end;

procedure TTyLineMarks.Shift(AIndex: Integer; const AText: UnicodeString);
var
  Added, Index, Line, Removed, Touched: Integer;
  Change: TTyTextChange;
  EndsWithLine, StartsLine: Boolean;
  Old: UnicodeString;
begin
  Old := FFiles[AIndex].Seen;
  Change := ChangeBetween(Old, AText);
  if Change.OldStop < Change.First then
    SlideToLineStart(AText, Change, Change.NewStop)
  else if Change.NewStop < Change.First then
    SlideToLineStart(Old, Change, Change.OldStop);
  Removed := LineBreaksIn(Old, Change.First, Change.OldStop);
  Added := LineBreaksIn(AText, Change.First, Change.NewStop);
  Touched := LineBreaksIn(AText, 1, Change.First - 1) + 1;
  if (Removed > 0) and (Added > 0) then
  begin
    Align(AIndex, LinesOf(Old, Change.First, Change.OldStop),
      LinesOf(AText, Change.First, Change.NewStop), Touched);
    Exit;
  end;
  if Removed = Added then
    Exit;
  StartsLine := (Change.First = 1) or (AText[Change.First - 1] = #10);
  EndsWithLine := (StartsLine and (Change.OldStop < Change.First)) or
    ((Change.OldStop >= Change.First) and (Old[Change.OldStop] = #10));
  for Index := High(FFiles[AIndex].Marks) downto 0 do
  begin
    Line := FFiles[AIndex].Marks[Index].Line;
    if Line < Touched then
      Continue;
    if (Line > Touched + Removed) or
      ((Line = Touched + Removed) and (EndsWithLine or (Removed > 0))) then
      FFiles[AIndex].Marks[Index].Line := Line + Added - Removed
    else if (Line >= Touched + Added) and
      ((Line > Touched) or (StartsLine and (Removed > 0))) then
      Delete(FFiles[AIndex].Marks, Index, 1);
  end;
end;

function TTyLineMarks.Follow(const APath: string;
  const AText: UnicodeString): Boolean;
var
  At: Integer;
begin
  Result := False;
  At := FileAt(APath, False);
  if (At < 0) or (FFiles[At].HasSeen and
    (Pointer(FFiles[At].Seen) = Pointer(AText))) then
    Exit;
  if FFiles[At].HasSeen then
    Shift(At, AText)
  else
    Settle(At, AText);
  FFiles[At].HasSeen := True;
  FFiles[At].Seen := AText;
  TakeTexts(At, AText);
  Inc(FRevision);
  Result := True;
  if Length(FFiles[At].Marks) = 0 then
    DropFile(At);
end;

function TTyLineMarks.MarksOf(const APath: string): TTyLineMarkArray;
var
  At: Integer;
begin
  Result := nil;
  At := FileAt(APath, False);
  if At >= 0 then
    Result := Copy(FFiles[At].Marks);
end;

function TTyLineMarks.HasMark(const APath: string; ALine: Integer): Boolean;
var
  Mark: TTyLineMark;
begin
  for Mark in MarksOf(APath) do
    if Mark.Line = ALine then
      Exit(True);
  Result := False;
end;

function TTyLineMarks.NoteOf(const APath: string; ALine,
  ATag: Integer): string;
var
  Mark: TTyLineMark;
begin
  Result := '';
  for Mark in MarksOf(APath) do
    if (Mark.Line = ALine) and (Mark.Tag = ATag) then
      Exit(Mark.Note);
end;

procedure TTyLineMarks.SetNote(const APath: string; ALine: Integer;
  const ANote: string; ATag: Integer);
var
  Index, Owner: Integer;
begin
  Owner := FileAt(APath, False);
  if Owner < 0 then
    Exit;
  for Index := 0 to High(FFiles[Owner].Marks) do
    if (FFiles[Owner].Marks[Index].Line = ALine) and
      (FFiles[Owner].Marks[Index].Tag = ATag) and
      (FFiles[Owner].Marks[Index].Note <> ANote) then
    begin
      FFiles[Owner].Marks[Index].Note := ANote;
      Inc(FRevision);
    end;
end;

function TTyLineMarks.All: TTyPlacedMarks;
var
  Mark: TTyLineMark;
  Owner: Integer;
begin
  Result := nil;
  for Owner := 0 to High(FFiles) do
    for Mark in FFiles[Owner].Marks do
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)].Path := FFiles[Owner].Path;
      Result[High(Result)].Mark := Mark;
    end;
end;

function TTyLineMarks.TryTag(ATag: Integer;
  out APlace: TTyPlacedMark): Boolean;
begin
  for APlace in All do
    if APlace.Mark.Tag = ATag then
      Exit(True);
  APlace := Default(TTyPlacedMark);
  Result := False;
end;

function TTyLineMarks.Step(const APath: string; ALine: Integer;
  AForward: Boolean; out APlace: TTyPlacedMark): Boolean;
var
  Index, Owner: Integer;
  Places: TTyPlacedMarks;
begin
  APlace := Default(TTyPlacedMark);
  Places := All;
  Result := Length(Places) > 0;
  if not Result then
    Exit;
  Owner := FileAt(APath, False);
  if Owner >= 0 then
    if AForward then
    begin
      for Index := 0 to High(Places) do
        if SameFileName(Places[Index].Path, APath) and
          (Places[Index].Mark.Line > ALine) then
        begin
          APlace := Places[Index];
          Exit;
        end;
    end
    else
      for Index := High(Places) downto 0 do
        if SameFileName(Places[Index].Path, APath) and
          (Places[Index].Mark.Line < ALine) then
        begin
          APlace := Places[Index];
          Exit;
        end;
  if Owner < 0 then
    Index := Ord(not AForward) * High(Places)
  else if AForward then
  begin
    Index := 0;
    while (Index <= High(Places)) and (FileAt(Places[Index].Path, False) <=
      Owner) do
      Inc(Index);
    if Index > High(Places) then
      Index := 0;
  end
  else
  begin
    Index := High(Places);
    while (Index >= 0) and (FileAt(Places[Index].Path, False) >= Owner) do
      Dec(Index);
    if Index < 0 then
      Index := High(Places);
  end;
  APlace := Places[Index];
end;

function TTyLineMarks.Count: Integer;
begin
  Result := Length(All);
end;

function OneField(const AText: string): string;
begin
  Result := StringReplace(StringReplace(StringReplace(AText, MarkSeparator,
    ' ', [rfReplaceAll]), #13, ' ', [rfReplaceAll]), #10, ' ',
    [rfReplaceAll]);
end;

function TTyLineMarks.Saved: TStringArray;
var
  Place: TTyPlacedMark;
begin
  Result := nil;
  for Place in All do
    Insert(IntToStr(Place.Mark.Line) + MarkSeparator +
      IntToStr(Place.Mark.Tag) + MarkSeparator + Place.Path +
      MarkSeparator + OneField(Place.Mark.Text) + MarkSeparator +
      OneField(Place.Mark.Note), Result, Length(Result));
end;

procedure TTyLineMarks.Restore(const ALines: array of string);
var
  Line, Owner, Tag: Integer;
  Mark: TTyLineMark;
  Parts: TStringArray;
  Text: string;
begin
  FFiles := nil;
  for Text in ALines do
  begin
    Parts := Text.Split([MarkSeparator]);
    if (Length(Parts) < 3) or not TryStrToInt(Parts[0], Line) or
      not TryStrToInt(Parts[1], Tag) or (Line < 1) or (Parts[2] = '') then
      Continue;
    Owner := FileAt(Parts[2], True);
    Mark.Line := Line;
    Mark.Tag := Tag;
    Mark.Text := '';
    if Length(Parts) > 3 then
      Mark.Text := Parts[3];
    Mark.Note := '';
    if Length(Parts) > 4 then
      Mark.Note := Parts[4];
    Insert(Mark, FFiles[Owner].Marks, Length(FFiles[Owner].Marks));
  end;
  Inc(FRevision);
end;

end.
