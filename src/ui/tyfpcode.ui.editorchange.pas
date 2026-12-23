unit tyfpcode.ui.editorchange;

{$mode objfpc}{$H+}

interface

uses
  ATSynEdit;

procedure ReplaceEditorLines(AEditor: TATSynEdit; AFirst: Integer;
  const ALines: array of UnicodeString);
procedure TakeEditorText(AEditor: TATSynEdit; const AText: UnicodeString);

implementation

uses
  Classes, Math, tyfpcode.core.linecomment;

type
  TTyCaretPlace = record
    Caret, Finish: TPoint;
  end;

  TTyCaretPlaces = array of TTyCaretPlace;

procedure Finish(AEditor: TATSynEdit; ALine: Integer);
begin
  AEditor.Modified := True;
  AEditor.DoEventChange(ALine);
  AEditor.Update(True);
end;

function PutLines(AEditor: TATSynEdit; AFirst: Integer;
  const ALines: array of UnicodeString): Boolean;
var
  Index: Integer;
begin
  Result := False;
  AEditor.Strings.BeginUndoGroup;
  try
    for Index := 0 to High(ALines) do
      if AEditor.Strings.Lines[AFirst + Index] <> ALines[Index] then
      begin
        AEditor.Strings.Lines[AFirst + Index] := ALines[Index];
        Result := True;
      end;
  finally
    AEditor.Strings.EndUndoGroup;
  end;
end;

procedure ReplaceEditorLines(AEditor: TATSynEdit; AFirst: Integer;
  const ALines: array of UnicodeString);
begin
  if PutLines(AEditor, AFirst, ALines) then
    Finish(AEditor, AFirst);
end;

function SplitLines(const AText: UnicodeString): TTyTextLines;
var
  Count, Index, Start, Stop: Integer;
begin
  Result := nil;
  Count := 0;
  Start := 1;
  for Index := 1 to Length(AText) + 1 do
    if (Index > Length(AText)) or (AText[Index] = #10) then
    begin
      if Count = Length(Result) then
        SetLength(Result, Count * 2 + 64);
      Stop := Index;
      if (Stop > Start) and (AText[Stop - 1] = #13) then
        Dec(Stop);
      Result[Count] := Copy(AText, Start, Stop - Start);
      Inc(Count);
      Start := Index + 1;
    end;
  SetLength(Result, Count);
end;

function Joined(const ALines: TTyTextLines; AFrom, ATo: Integer):
  UnicodeString;
var
  Index: Integer;
begin
  Result := '';
  for Index := AFrom to ATo do
  begin
    if Index > AFrom then
      Result := Result + #10;
    Result := Result + ALines[Index];
  end;
end;

function ReadCarets(AEditor: TATSynEdit): TTyCaretPlaces;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, AEditor.Carets.Count);
  for Index := 0 to High(Result) do
  begin
    Result[Index].Caret := Point(AEditor.Carets[Index].PosX,
      AEditor.Carets[Index].PosY);
    Result[Index].Finish := Point(AEditor.Carets[Index].EndX,
      AEditor.Carets[Index].EndY);
  end;
end;

procedure PutCarets(AEditor: TATSynEdit; const APlaces: TTyCaretPlaces;
  ALastOld, AMoved: Integer);

  function Moved(const APlace: TPoint): TPoint;
  begin
    Result := APlace;
    if Result.Y < 0 then
      Exit;
    if Result.Y > ALastOld then
      Inc(Result.Y, AMoved);
    Result.Y := Min(Result.Y, AEditor.Strings.Count - 1);
    Result.X := Min(Result.X, AEditor.Strings.LinesLen[Result.Y]);
  end;

var
  Finish_, Start: TPoint;
  Index: Integer;
begin
  for Index := 0 to High(APlaces) do
  begin
    Start := Moved(APlaces[Index].Caret);
    Finish_ := Moved(APlaces[Index].Finish);
    if Index = 0 then
      AEditor.DoCaretSingle(Start.X, Start.Y, Finish_.X, Finish_.Y)
    else
      AEditor.Carets.Add(Start.X, Start.Y, Finish_.X, Finish_.Y);
  end;
end;

procedure TakeEditorText(AEditor: TATSynEdit; const AText: UnicodeString);
var
  After, Shift: TPoint;
  Carets: TTyCaretPlaces;
  First, LastNew, LastOld, Top: Integer;
  Lines: TTyTextLines;
begin
  Lines := SplitLines(AText);
  First := 0;
  while (First < AEditor.Strings.Count) and (First < Length(Lines)) and
    (AEditor.Strings.Lines[First] = Lines[First]) do
    Inc(First);
  LastOld := AEditor.Strings.Count - 1;
  LastNew := High(Lines);
  while (LastOld >= First) and (LastNew >= First) and
    (AEditor.Strings.Lines[LastOld] = Lines[LastNew]) do
  begin
    Dec(LastOld);
    Dec(LastNew);
  end;
  if (LastOld < First) and (LastNew < First) then
    Exit;
  Carets := ReadCarets(AEditor);
  Top := AEditor.LineTop;
  if LastOld = LastNew then
    PutLines(AEditor, First, Copy(Lines, First, LastNew - First + 1))
  else
  begin
    AEditor.Strings.BeginUndoGroup;
    try
      if LastOld < First then
      begin
        if First < AEditor.Strings.Count then
          AEditor.Strings.TextReplaceRange(0, First, 0, First,
            Joined(Lines, First, LastNew) + #10, Shift, After, False)
        else
          AEditor.Strings.TextReplaceRange(
            AEditor.Strings.LinesLen[First - 1], First - 1,
            AEditor.Strings.LinesLen[First - 1], First - 1,
            #10 + Joined(Lines, First, LastNew), Shift, After, False);
      end
      else if LastNew < First then
      begin
        if LastOld + 1 < AEditor.Strings.Count then
          AEditor.Strings.TextReplaceRange(0, First, 0, LastOld + 1, '',
            Shift, After, False)
        else if First > 0 then
          AEditor.Strings.TextReplaceRange(
            AEditor.Strings.LinesLen[First - 1], First - 1,
            AEditor.Strings.LinesLen[LastOld], LastOld, '', Shift, After,
            False);
      end
      else
        AEditor.Strings.TextReplaceRange(0, First,
          AEditor.Strings.LinesLen[LastOld], LastOld,
          Joined(Lines, First, LastNew), Shift, After, False);
    finally
      AEditor.Strings.EndUndoGroup;
    end;
  end;
  PutCarets(AEditor, Carets, LastOld, LastNew - LastOld);
  Finish(AEditor, First);
  AEditor.LineTop := Top;
end;

end.
