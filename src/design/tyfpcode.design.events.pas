unit tyfpcode.design.events;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.workspaceedit,
  tyfpcode.lang.rename;

type
  TTyDesignerEventPlanner = class
  public
    class function ProposeHandlerName(const AComponent, AEventName,
      AUnitText: string): string; static;
    class function BuildPasFileEdit(const APath, AUnitText, AComponent,
      AEventName, AHandlerName: string; ABaseVersion: QWord;
      out AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
      static;
    class function CandidateHandlers(
      const AUnitText: string): TStringList; static;
    class function BuildRenamePasEdit(const APath, AUnitText, AOldName,
      ANewName: string; ABaseVersion: QWord;
      out AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
      static;
  end;

implementation

type
  TTyUnitLine = record
    Text: UnicodeString;
    Start: Integer;
  end;
  TTyUnitLines = array of TTyUnitLine;
  TIntegerArray = array of Integer;

function SplitUnitLines(const AText: UnicodeString): TTyUnitLines;
var
  Index, LineStart: Integer;
begin
  Result := nil;
  LineStart := 1;
  Index := 1;
  while Index <= System.Length(AText) do
  begin
    if AText[Index] = #10 then
    begin
      SetLength(Result, System.Length(Result) + 1);
      Result[High(Result)].Text :=
        Copy(AText, LineStart, Index - LineStart);
      Result[High(Result)].Start := LineStart;
      LineStart := Index + 1;
    end;
    Inc(Index);
  end;
  SetLength(Result, System.Length(Result) + 1);
  Result[High(Result)].Text := Copy(AText, LineStart, MaxInt);
  Result[High(Result)].Start := LineStart;
end;

function LineSpanLength(const ALines: TTyUnitLines; AIndex: Integer;
  ATextLength: Integer): Integer;
begin
  if AIndex < High(ALines) then
    Result := ALines[AIndex + 1].Start - ALines[AIndex].Start
  else
    Result := ATextLength - ALines[AIndex].Start + 1;
end;

function LineIndexOf(const ALines: TTyUnitLines;
  AOffset: Integer): Integer;
var
  Index: Integer;
begin
  Result := High(ALines);
  for Index := 0 to High(ALines) - 1 do
    if ALines[Index + 1].Start > AOffset then
      Exit(Index);
end;

function FileLineBreak(const AText: UnicodeString): UnicodeString;
var
  Index: Integer;
begin
  for Index := 2 to System.Length(AText) do
    if AText[Index] = #10 then
    begin
      if AText[Index - 1] = #13 then
        Exit(#13#10);
      Exit(#10);
    end;
  Result := #10;
end;

function IsIdentChar(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z')) or
    ((AChar >= '0') and (AChar <= '9')) or (AChar = '_');
end;

function StrippedEventName(const AEventName: string): string;
begin
  if (System.Length(AEventName) >= 2) and
    (LowerCase(Copy(AEventName, 1, 2)) = 'on') then
    Result := Copy(AEventName, 3, MaxInt)
  else
    Result := AEventName;
end;

function FindClassAnchor(const ALines: TTyUnitLines;
  out AFormClass: UnicodeString; out ACloseIndex: Integer): Boolean;
var
  After, Lowered: UnicodeString;
  ClassIndex, EqualPos, MarkerPos: Integer;
  Index: Integer;
begin
  Result := False;
  ClassIndex := -1;
  for Index := 0 to High(ALines) do
  begin
    Lowered := LowerCase(Trim(ALines[Index].Text));
    MarkerPos := Pos('= class', Lowered);
    if MarkerPos = 0 then
      Continue;
    After := Copy(Lowered, MarkerPos + 7, MaxInt);
    if (After <> '') and (After[1] <> '(') and (After[1] <> ' ') and
      (After[1] <> #9) then
      Continue;
    EqualPos := Pos('=', ALines[Index].Text);
    AFormClass := Trim(Copy(ALines[Index].Text, 1, EqualPos - 1));
    if not TTyRenameEditBuilder.ValidNewName(AFormClass) then
      Exit(False);
    ClassIndex := Index;
    Break;
  end;
  if ClassIndex < 0 then
    Exit(False);
  for Index := ClassIndex + 1 to High(ALines) do
    if LowerCase(Trim(ALines[Index].Text)) = 'end;' then
    begin
      ACloseIndex := Index;
      Exit(True);
    end;
  Result := False;
end;

function FindFinalEnd(const ALines: TTyUnitLines): Integer;
var
  Index: Integer;
begin
  Result := -1;
  for Index := 0 to High(ALines) do
    if LowerCase(Trim(ALines[Index].Text)) = 'end.' then
      Result := Index;
end;

function Compacted(const AText: UnicodeString): UnicodeString;
var
  Index: Integer;
begin
  Result := '';
  for Index := 1 to System.Length(AText) do
    if (AText[Index] <> ' ') and (AText[Index] <> #9) then
      Result := Result + AText[Index];
end;

function DottedHeadIsValid(const AHead: UnicodeString): Boolean;
var
  Index, PartStart: Integer;
begin
  Result := False;
  if System.Length(AHead) = 0 then
    Exit;
  PartStart := 1;
  for Index := 1 to System.Length(AHead) + 1 do
    if (Index > System.Length(AHead)) or (AHead[Index] = '.') then
    begin
      if not TTyRenameEditBuilder.ValidNewName(
        Copy(AHead, PartStart, Index - PartStart)) then
        Exit;
      PartStart := Index + 1;
    end;
  Result := True;
end;

function FindLastDot(const AHead: UnicodeString): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 1 to System.Length(AHead) do
    if AHead[Index] = '.' then
      Result := Index;
end;

function HandlerNameOnLine(const ALine: UnicodeString;
  out AName: UnicodeString): Boolean;
var
  After, Head, Inner, Rest, Tail: UnicodeString;
  ClosePos, DotPos, ParenPos: Integer;
begin
  Result := False;
  Rest := Trim(ALine);
  if LowerCase(Copy(Rest, 1, 10)) <> 'procedure ' then
    Exit;
  Rest := Copy(Rest, 11, MaxInt);
  ParenPos := Pos('(', Rest);
  if ParenPos = 0 then
    Exit;
  Head := Trim(Copy(Rest, 1, ParenPos - 1));
  Tail := Copy(Rest, ParenPos, MaxInt);
  DotPos := FindLastDot(Head);
  if DotPos > 0 then
  begin
    if not DottedHeadIsValid(Copy(Head, 1, DotPos - 1)) then
      Exit;
    AName := Copy(Head, DotPos + 1, MaxInt);
  end
  else
    AName := Head;
  if not TTyRenameEditBuilder.ValidNewName(AName) then
    Exit;
  ClosePos := Pos(')', Tail);
  if ClosePos = 0 then
    Exit;
  Inner := Compacted(LowerCase(Copy(Tail, 2, ClosePos - 2)));
  if Inner <> 'sender:tobject' then
    Exit;
  After := Trim(Copy(Tail, ClosePos + 1, MaxInt));
  if (After <> '') and (After <> ';') then
    Exit;
  Result := True;
end;

function IdentOccurrences(const AText, AName: UnicodeString
  ): TIntegerArray;
var
  Found, From: Integer;
begin
  Result := nil;
  if System.Length(AName) = 0 then
    Exit;
  From := 1;
  while From <= System.Length(AText) do
  begin
    Found := Pos(AName, Copy(AText, From, MaxInt));
    if Found = 0 then
      Break;
    Found := From + Found - 1;
    if ((Found = 1) or not IsIdentChar(AText[Found - 1])) and
      ((Found + System.Length(AName) > System.Length(AText)) or
      not IsIdentChar(AText[Found + System.Length(AName)])) then
    begin
      SetLength(Result, System.Length(Result) + 1);
      Result[High(Result)] := Found;
    end;
    From := Found + System.Length(AName);
  end;
end;

class function TTyDesignerEventPlanner.ProposeHandlerName(
  const AComponent, AEventName, AUnitText: string): string;
var
  Base, Candidate: string;
  Counter: Integer;
  Lowered: string;
begin
  Base := AComponent + StrippedEventName(AEventName);
  Lowered := LowerCase(AUnitText);
  if Pos(LowerCase(Base), Lowered) = 0 then
    Exit(Base);
  Counter := 2;
  while True do
  begin
    Candidate := Base + IntToStr(Counter);
    if Pos(LowerCase(Candidate), Lowered) = 0 then
      Exit(Candidate);
    Inc(Counter);
  end;
end;

class function TTyDesignerEventPlanner.BuildPasFileEdit(const APath,
  AUnitText, AComponent, AEventName, AHandlerName: string;
  ABaseVersion: QWord; out AEdit: TTyWorkspaceEdit;
  out AReason: string): Boolean;
var
  BodyText, BreakText, DeclText, FormClass: UnicodeString;
  CloseIndex, FinalIndex: Integer;
  Lines: TTyUnitLines;
  Text: UnicodeString;
begin
  AEdit := Default(TTyWorkspaceEdit);
  Result := False;
  if not TTyRenameEditBuilder.ValidNewName(
    UnicodeString(AHandlerName)) then
  begin
    AReason := 'the handler "' + AHandlerName +
      '" is not a valid Pascal identifier and was refused.';
    Exit;
  end;
  Text := UnicodeString(AUnitText);
  Lines := SplitUnitLines(Text);
  if not FindClassAnchor(Lines, FormClass, CloseIndex) then
  begin
    AReason := 'the owning class-block anchor was not found ' +
      'and the event was refused.';
    Exit;
  end;
  FinalIndex := FindFinalEnd(Lines);
  if (FinalIndex < 0) or (FinalIndex <= CloseIndex) then
  begin
    AReason := 'the unit final-end anchor was not found ' +
      'and the event was refused.';
    Exit;
  end;
  BreakText := FileLineBreak(Text);
  DeclText := UnicodeString('    procedure ' + AHandlerName +
    '(Sender: TObject);') + BreakText;
  BodyText := 'procedure ' + FormClass + '.' +
    UnicodeString(AHandlerName) + '(Sender: TObject);' + BreakText +
    'begin' + BreakText + BreakText + 'end;' + BreakText;
  SetLength(AEdit.Files, 1);
  AEdit.Files[0].Path := APath;
  AEdit.Files[0].BaseVersion := ABaseVersion;
  SetLength(AEdit.Files[0].Spans, 2);
  AEdit.Files[0].Spans[0].Offset := Lines[CloseIndex].Start;
  AEdit.Files[0].Spans[0].Length :=
    LineSpanLength(Lines, CloseIndex, System.Length(Text));
  AEdit.Files[0].Spans[0].ExpectedText := Copy(Text,
    AEdit.Files[0].Spans[0].Offset, AEdit.Files[0].Spans[0].Length);
  AEdit.Files[0].Spans[0].Replacement := DeclText +
    AEdit.Files[0].Spans[0].ExpectedText;
  AEdit.Files[0].Spans[1].Offset := Lines[FinalIndex].Start;
  AEdit.Files[0].Spans[1].Length :=
    LineSpanLength(Lines, FinalIndex, System.Length(Text));
  AEdit.Files[0].Spans[1].ExpectedText := Copy(Text,
    AEdit.Files[0].Spans[1].Offset, AEdit.Files[0].Spans[1].Length);
  AEdit.Files[0].Spans[1].Replacement := BodyText +
    AEdit.Files[0].Spans[1].ExpectedText;
  AReason := '';
  Result := True;
end;

class function TTyDesignerEventPlanner.CandidateHandlers(
  const AUnitText: string): TStringList;
var
  Index: Integer;
  Lines: TTyUnitLines;
  Name: UnicodeString;
begin
  Result := TStringList.Create;
  Result.CaseSensitive := False;
  Lines := SplitUnitLines(UnicodeString(AUnitText));
  for Index := 0 to High(Lines) do
    if HandlerNameOnLine(Lines[Index].Text, Name) and
      (Result.IndexOf(string(Name)) < 0) then
      Result.Add(string(Name));
end;

class function TTyDesignerEventPlanner.BuildRenamePasEdit(const APath,
  AUnitText, AOldName, ANewName: string; ABaseVersion: QWord;
  out AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
var
  BlockerLine, BlockerOffset, DeclCount, DeclOffset: Integer;
  Index: Integer;
  Lines: TTyUnitLines;
  NewName, OldName, Text: UnicodeString;
  Offsets: TIntegerArray;
begin
  AEdit := Default(TTyWorkspaceEdit);
  Result := False;
  if not TTyRenameEditBuilder.ValidNewName(UnicodeString(ANewName)) then
  begin
    AReason := 'the name "' + ANewName +
      '" is not a valid Pascal identifier and was refused.';
    Exit;
  end;
  Text := UnicodeString(AUnitText);
  OldName := UnicodeString(AOldName);
  NewName := UnicodeString(ANewName);
  Lines := SplitUnitLines(Text);
  Offsets := IdentOccurrences(Text, OldName);
  DeclCount := 0;
  DeclOffset := 0;
  for Index := 0 to High(Offsets) do
    if (Offsets[Index] + System.Length(OldName) <=
      System.Length(Text)) and
      (Text[Offsets[Index] + System.Length(OldName)] = ':') then
    begin
      Inc(DeclCount);
      DeclOffset := Offsets[Index];
    end;
  if (System.Length(Offsets) = 1) and (DeclCount = 1) then
  begin
    SetLength(AEdit.Files, 1);
    AEdit.Files[0].Path := APath;
    AEdit.Files[0].BaseVersion := ABaseVersion;
    SetLength(AEdit.Files[0].Spans, 1);
    AEdit.Files[0].Spans[0].Offset := DeclOffset;
    AEdit.Files[0].Spans[0].Length := System.Length(OldName);
    AEdit.Files[0].Spans[0].ExpectedText :=
      Copy(Text, DeclOffset, System.Length(OldName));
    AEdit.Files[0].Spans[0].Replacement := NewName;
    AReason := '';
    Exit(True);
  end;
  if System.Length(Offsets) = 0 then
  begin
    AReason := 'the name "' + AOldName +
      '" was not found in the owning unit and was refused.';
    Exit(False);
  end;
  BlockerOffset := Offsets[0];
  for Index := 0 to High(Offsets) do
    if Offsets[Index] <> DeclOffset then
    begin
      BlockerOffset := Offsets[Index];
      Break;
    end;
  BlockerLine := LineIndexOf(Lines, BlockerOffset) + 1;
  AReason := 'the rename of "' + AOldName +
    '" is blocked by a reference on line ' + IntToStr(BlockerLine) +
    ': ' + string(Trim(Lines[BlockerLine - 1].Text));
end;

end.
