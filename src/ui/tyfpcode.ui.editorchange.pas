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
  Classes, tyfpcode.core.linecomment;

procedure Finish(AEditor: TATSynEdit; ALine: Integer);
begin
  AEditor.Modified := True;
  AEditor.DoEventChange(ALine);
  AEditor.Update(True);
end;

procedure ReplaceEditorLines(AEditor: TATSynEdit; AFirst: Integer;
  const ALines: array of UnicodeString);
var
  Index: Integer;
begin
  AEditor.Strings.BeginUndoGroup;
  try
    for Index := 0 to High(ALines) do
      if AEditor.Strings.Lines[AFirst + Index] <> ALines[Index] then
        AEditor.Strings.Lines[AFirst + Index] := ALines[Index];
  finally
    AEditor.Strings.EndUndoGroup;
  end;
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

procedure TakeEditorText(AEditor: TATSynEdit; const AText: UnicodeString);
var
  After, Shift: TPoint;
  CaretX, CaretY, First, LastNew, LastOld, Top: Integer;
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
  CaretX := 0;
  CaretY := 0;
  if AEditor.Carets.Count > 0 then
  begin
    CaretX := AEditor.Carets[0].PosX;
    CaretY := AEditor.Carets[0].PosY;
  end;
  Top := AEditor.LineTop;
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
  if CaretY > LastOld then
    Inc(CaretY, LastNew - LastOld);
  if CaretY >= AEditor.Strings.Count then
    CaretY := AEditor.Strings.Count - 1;
  if CaretX > AEditor.Strings.LinesLen[CaretY] then
    CaretX := AEditor.Strings.LinesLen[CaretY];
  AEditor.DoCaretSingle(CaretX, CaretY);
  Finish(AEditor, First);
  AEditor.LineTop := Top;
end;

end.
