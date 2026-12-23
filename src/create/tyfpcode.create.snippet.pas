unit tyfpcode.create.snippet;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document;

type
  ETySnippetError = class(Exception);

  TTySnippetPlaceholder = record
    Number: Integer;
    Start: Integer;
    Length: Integer;
  end;

  TTySnippetContext = (sicUnknown, sicUnitInterface,
    sicUnitImplementation, sicProgramMain);
  TTySnippetContexts = set of TTySnippetContext;

  TTySnippetSession = class;

  TTySnippetSessionArray = array of TTySnippetSession;

  TTySnippetCatalog = class
  private
    FNames: array of string;
    FContexts: array of TTySnippetContexts;
    FBodies: array of UnicodeString;
    FDescriptions: array of string;
    function CatalogIndexOf(const AName: string): Integer;
    function RewriteImportedMacros(
      const ABody: UnicodeString): UnicodeString;
    procedure StoreBody(const ATrigger: string;
      const ADescription: string; ABody: TStringList);
    function NavigateSessions(
      const ASessions: array of TTySnippetSession; AForward: Boolean;
      out AError: string): Boolean;
  public
    procedure Register(const AName: string;
      AContexts: TTySnippetContexts);
    function ImportDci(const AText: UnicodeString): Integer;
    function ExpandImported(ADocument: TTyDocument; ACaret: Integer;
      const ATrigger: string; out ASession: TTySnippetSession;
      out AError: string): Boolean;
    function BodyOf(const AName: string): UnicodeString;
    function HasTrigger(const ATrigger: string): Boolean;
    function Triggers: TStringArray;
    function DescriptionOf(const AName: string): string;
    function ContextAt(ADocument: TTyDocument;
      ACaret: Integer): TTySnippetContext;
    function ApplicableAt(ADocument: TTyDocument;
      ACaret: Integer): TStringList;
    function CheckMultiCaret(ADocument: TTyDocument;
      const ACarets: array of Integer; out AError: string): Boolean;
    function InsertAtCarets(ADocument: TTyDocument;
      const ABody: UnicodeString; const ACarets: array of Integer;
      out AError: string): Boolean;
    function InsertAtCaretsWithPaste(ADocument: TTyDocument;
      const ABody: UnicodeString; const ACarets: array of Integer;
      const APasteText: UnicodeString; out AError: string): Boolean;
    function ExpandAtCarets(ADocument: TTyDocument;
      const ABody: UnicodeString; const ACarets: array of Integer;
      out ASessions: TTySnippetSessionArray;
      out AError: string): Boolean;
    function ExpandTriggerAtCarets(ADocument: TTyDocument;
      const ATrigger: string; const ACarets: array of Integer;
      out ASessions: TTySnippetSessionArray;
      out AError: string): Boolean;
    function AdvanceSessions(
      const ASessions: array of TTySnippetSession;
      out AError: string): Boolean;
    function RetreatSessions(
      const ASessions: array of TTySnippetSession;
      out AError: string): Boolean;
    function ChooseChoiceAtCarets(
      const ASessions: array of TTySnippetSession;
      APlaceholderNumber: Integer; const AValue: UnicodeString;
      out AError: string): Boolean;
    function EditPlaceholderAtCarets(
      const ASessions: array of TTySnippetSession;
      const AValue: UnicodeString; out AError: string): Boolean;
    function AcceptSessions(
      const ASessions: array of TTySnippetSession;
      out AError: string): Boolean;
    function CancelSessions(
      const ASessions: array of TTySnippetSession;
      out AError: string): Boolean;
  end;

  TTySnippetSession = class
  private
    FActive: Boolean;
    FActiveOrder: Integer;
    FBaseVersion: QWord;
    FBody: UnicodeString;
    FCaretOffset: Integer;
    FChoiceItems: array of TStringList;
    FChoiceNumbers: array of Integer;
    FDocument: TTyDocument;
    FExpanded: Boolean;
    FInitialCaret: Integer;
    FInsertedLength: Integer;
    FInsertedStart: Integer;
    FOrder: array of Integer;
    FSpotLengths: array of Integer;
    FSpotNumbers: array of Integer;
    FSpotStarts: array of Integer;
    FPasteText: UnicodeString;
    FUsePaste: Boolean;
    FSelText: UnicodeString;
    FUseSel: Boolean;
    function GetActiveNumber: Integer;
    function GetCaretOffset: Integer;
    function GetPlaceholder(AIndex: Integer): TTySnippetPlaceholder;
    function GetPlaceholderCount: Integer;
    function OrderIndexOf(ANumber: Integer): Integer;
    function ChoiceIndexOf(ANumber: Integer): Integer;
    function SpotIndexOfFirst(ANumber: Integer): Integer;
    procedure ParseBody(const ABody: UnicodeString;
      out AExpanded: UnicodeString);
    function CheckExpanded(out AError: string): Boolean;
    function CheckVersion(out AError: string): Boolean;
    function InsertionText: UnicodeString;
    function InsertionTextWithPaste(
      const APasteText: UnicodeString): UnicodeString;
  public
    constructor Create(ADocument: TTyDocument; ACaretOffset: Integer;
      const ABody: UnicodeString);
    destructor Destroy; override;
    function Expand(out AError: string): Boolean;
    function ExpandWithPaste(const APasteText: UnicodeString;
      out AError: string): Boolean;
    function Surround(ASelStart, ASelLength: Integer;
      out AError: string): Boolean;
    function Advance(out AError: string): Boolean;
    function Retreat(out AError: string): Boolean;
    function EditPlaceholder(const AValue: UnicodeString;
      out AError: string): Boolean;
    function ChoiceCount(APlaceholderNumber: Integer): Integer;
    function ChoiceAt(APlaceholderNumber, AIndex: Integer): UnicodeString;
    function ChooseChoice(APlaceholderNumber: Integer;
      const AValue: UnicodeString; out AError: string): Boolean;
    procedure Accept;
    function Cancel(out AError: string): Boolean;
    property Document: TTyDocument read FDocument;
    property IsActive: Boolean read FActive;
    property WasExpanded: Boolean read FExpanded;
    property CaretOffset: Integer read GetCaretOffset;
    property InsertedStart: Integer read FInsertedStart;
    property InsertedLength: Integer read FInsertedLength;
    property PlaceholderCount: Integer read GetPlaceholderCount;
    property Placeholders[AIndex: Integer]: TTySnippetPlaceholder
      read GetPlaceholder;
    property ActiveNumber: Integer read GetActiveNumber;
    property BaseVersion: QWord read FBaseVersion;
  end;

function SeedDefaultSnippets(ACatalog: TTySnippetCatalog): Integer;

implementation

constructor TTySnippetSession.Create(ADocument: TTyDocument;
  ACaretOffset: Integer; const ABody: UnicodeString);
begin
  inherited Create;
  FDocument := ADocument;
  FInitialCaret := ACaretOffset;
  FBody := ABody;
  FCaretOffset := ACaretOffset;
  FActiveOrder := 0;
end;

destructor TTySnippetSession.Destroy;
var
  Index: Integer;
begin
  for Index := 0 to High(FChoiceItems) do
    FChoiceItems[Index].Free;
  inherited Destroy;
end;

function TTySnippetSession.ChoiceIndexOf(ANumber: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FChoiceNumbers) do
    if FChoiceNumbers[Index] = ANumber then
      Exit(Index);
  Result := -1;
end;

function TTySnippetSession.ChoiceCount(APlaceholderNumber: Integer): Integer;
var
  At: Integer;
begin
  At := ChoiceIndexOf(APlaceholderNumber);
  if At < 0 then
    Exit(0);
  Result := FChoiceItems[At].Count;
end;

function TTySnippetSession.ChoiceAt(APlaceholderNumber,
  AIndex: Integer): UnicodeString;
var
  At: Integer;
begin
  Result := '';
  At := ChoiceIndexOf(APlaceholderNumber);
  if At < 0 then
    Exit;
  if (AIndex < 0) or (AIndex >= FChoiceItems[At].Count) then
    Exit;
  Result := FChoiceItems[At][AIndex];
end;

function TTySnippetSession.GetActiveNumber: Integer;
begin
  if not FActive or not FExpanded then
    Exit(-1);
  if (FActiveOrder < 0) or (FActiveOrder >= Length(FOrder)) then
    Exit(-1);
  Result := FOrder[FActiveOrder];
end;

function TTySnippetSession.GetCaretOffset: Integer;
begin
  Result := FCaretOffset;
end;

function TTySnippetSession.GetPlaceholder(
  AIndex: Integer): TTySnippetPlaceholder;
var
  Spot: Integer;
begin
  Result := Default(TTySnippetPlaceholder);
  Result.Number := -1;
  if (AIndex < 0) or (AIndex >= Length(FOrder)) then
    Exit;
  Result.Number := FOrder[AIndex];
  Spot := SpotIndexOfFirst(FOrder[AIndex]);
  if Spot < 0 then
    Exit;
  Result.Start := FSpotStarts[Spot];
  Result.Length := FSpotLengths[Spot];
end;

function TTySnippetSession.GetPlaceholderCount: Integer;
begin
  Result := Length(FOrder);
end;

function TTySnippetSession.InsertionText: UnicodeString;
begin
  ParseBody(FBody, Result);
end;

function TTySnippetSession.InsertionTextWithPaste(
  const APasteText: UnicodeString): UnicodeString;
begin
  FPasteText := APasteText;
  FUsePaste := True;
  try
    ParseBody(FBody, Result);
  finally
    FUsePaste := False;
  end;
end;

function TTySnippetSession.OrderIndexOf(ANumber: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FOrder) do
    if FOrder[Index] = ANumber then
      Exit(Index);
  Result := -1;
end;

function TTySnippetSession.SpotIndexOfFirst(ANumber: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSpotNumbers) do
    if FSpotNumbers[Index] = ANumber then
      Exit(Index);
  Result := -1;
end;

procedure TTySnippetSession.ParseBody(const ABody: UnicodeString;
  out AExpanded: UnicodeString);
var
  BodyLen: Integer;
  CloseAt: Integer;
  DefaultText: UnicodeString;
  Digits: UnicodeString;
  Index: Integer;
  Inner: UnicodeString;
  KnownAt: Integer;
  KnownIndex: Integer;
  KnownNumbers: array of Integer;
  KnownTexts: array of UnicodeString;
  ProcFound: Boolean;
  ProcName: UnicodeString;
  CheckAt: Integer;
  ListText: UnicodeString;
  NumStart: Integer;
  NumValue: Integer;
  Part: UnicodeString;
  PartStart: Integer;
  Scan: Integer;
  ValidChoices: Boolean;

  function KnownDefault(ANumber: Integer): UnicodeString;
  var
    Slot: Integer;
  begin
    for Slot := 0 to High(KnownNumbers) do
      if KnownNumbers[Slot] = ANumber then
        Exit(KnownTexts[Slot]);
    Result := '';
  end;

  function Knows(ANumber: Integer): Boolean;
  var
    Slot: Integer;
  begin
    for Slot := 0 to High(KnownNumbers) do
      if KnownNumbers[Slot] = ANumber then
        Exit(True);
    Result := False;
  end;

  procedure NoteDefault(ANumber: Integer; const AText: UnicodeString);
  begin
    if Knows(ANumber) then
      Exit;
    SetLength(KnownNumbers, Length(KnownNumbers) + 1);
    KnownNumbers[High(KnownNumbers)] := ANumber;
    SetLength(KnownTexts, Length(KnownTexts) + 1);
    KnownTexts[High(KnownTexts)] := AText;
  end;

  function KnowsChoice(ANumber: Integer): Boolean;
  begin
    Result := ChoiceIndexOf(ANumber) >= 0;
  end;

  procedure NoteChoice(ANumber: Integer; const AListText: UnicodeString);
  var
    At: Integer;
    Items: TStringList;
    StartAt: Integer;
    StopAt: Integer;
    Piece: UnicodeString;
  begin
    if KnowsChoice(ANumber) then
      Exit;
    Items := TStringList.Create;
    try
      StartAt := 1;
      for StopAt := 1 to Length(AListText) + 1 do
        if (StopAt > Length(AListText)) or (AListText[StopAt] = ',') then
        begin
          Piece := Trim(Copy(AListText, StartAt, StopAt - StartAt));
          Items.Add(string(Piece));
          StartAt := StopAt + 1;
        end;
      At := Length(FChoiceNumbers);
      SetLength(FChoiceNumbers, At + 1);
      FChoiceNumbers[At] := ANumber;
      SetLength(FChoiceItems, At + 1);
      FChoiceItems[At] := Items;
      Items := nil;
    finally
      Items.Free;
    end;
  end;

  procedure AddSpot(ANumber, AStartInExpanded, ALength: Integer);
  begin
    SetLength(FSpotNumbers, Length(FSpotNumbers) + 1);
    FSpotNumbers[High(FSpotNumbers)] := ANumber;
    SetLength(FSpotStarts, Length(FSpotStarts) + 1);
    FSpotStarts[High(FSpotStarts)] := AStartInExpanded;
    SetLength(FSpotLengths, Length(FSpotLengths) + 1);
    FSpotLengths[High(FSpotLengths)] := ALength;
    if OrderIndexOf(ANumber) < 0 then
    begin
      SetLength(FOrder, Length(FOrder) + 1);
      FOrder[High(FOrder)] := ANumber;
    end;
  end;

  function DynamicUnitName: UnicodeString;
  var
    At: Integer;
    Keep: string;
    Stem: string;
  begin
    Result := 'unit1';
    if FDocument = nil then
      Exit;
    Stem := ChangeFileExt(ExtractFileName(FDocument.Path), '');
    Keep := '';
    for At := 1 to Length(Stem) do
      if Stem[At] in ['A'..'Z', 'a'..'z', '0'..'9', '_'] then
        Keep := Keep + Stem[At];
    if Keep = '' then
      Exit;
    if Keep[1] in ['0'..'9'] then
      Keep := '_' + Keep;
    Result := UnicodeString(Keep);
  end;

  function DynamicFileName: UnicodeString;
  begin
    Result := '';
    if FDocument = nil then
      Exit;
    Result := UnicodeString(ExtractFileName(FDocument.Path));
  end;

  function DynamicProcedureName(out AFound: Boolean): UnicodeString;
  var
    At: Integer;
    Before: string;
    Best: string;
    Cursor: Integer;
    Lower: string;
    NameFrom: Integer;
    NameTo: Integer;
    Stop: Integer;
    Word: Integer;
    Words: array[0..3] of string;
  begin
    AFound := False;
    Result := '';
    if FDocument = nil then
      Exit;
    if (FInitialCaret < 1) or
      (FInitialCaret > Length(FDocument.Text) + 1) then
      Exit;
    Before := string(Copy(FDocument.Text, 1, FInitialCaret - 1));
    Lower := LowerCase(Before);
    Words[0] := 'procedure';
    Words[1] := 'function';
    Words[2] := 'constructor';
    Words[3] := 'destructor';
    Best := '';
    At := 1;
    while At <= Length(Lower) do
    begin
      for Word := 0 to 3 do
      begin
        if Copy(Lower, At, Length(Words[Word])) <> Words[Word] then
          Continue;
        if (At > 1) and (Lower[At - 1] in ['A'..'Z', 'a'..'z',
          '0'..'9', '_']) then
          Continue;
        Stop := At + Length(Words[Word]);
        if (Stop <= Length(Lower)) and (Lower[Stop] in ['A'..'Z',
          'a'..'z', '0'..'9', '_']) then
          Continue;
        Cursor := Stop;
        while (Cursor <= Length(Before)) and
          (Before[Cursor] in [' ', #9, #10, #13]) do
          Inc(Cursor);
        NameFrom := Cursor;
        if (Cursor > Length(Before)) or
          not (Before[Cursor] in ['A'..'Z', 'a'..'z', '_']) then
          Continue;
        Inc(Cursor);
        while (Cursor <= Length(Before)) and
          (Before[Cursor] in ['A'..'Z', 'a'..'z', '0'..'9', '_',
          '.']) do
          Inc(Cursor);
        NameTo := Cursor;
        while (Cursor <= Length(Before)) and
          (Before[Cursor] in [' ', #9, #10, #13]) do
          Inc(Cursor);
        if (Cursor > Length(Before)) or
          not (Before[Cursor] in ['(', ';', ':']) then
          Continue;
        Best := Copy(Before, NameFrom, NameTo - NameFrom);
      end;
      Inc(At);
    end;
    if Best = '' then
      Exit;
    AFound := True;
    Result := UnicodeString(Best);
  end;

  function NameTaken(const AName: UnicodeString): Boolean;
  var
    At: Integer;
    LowerText: string;
    LowerName: string;
  begin
    Result := False;
    if FDocument = nil then
      Exit;
    LowerText := LowerCase(string(FDocument.Text));
    LowerName := LowerCase(string(AName));
    if LowerName = '' then
      Exit;
    At := 1;
    while At <= Length(LowerText) - Length(LowerName) + 1 do
    begin
      if Copy(LowerText, At, Length(LowerName)) = LowerName then
        if ((At = 1) or not (LowerText[At - 1] in ['A'..'Z', 'a'..'z',
          '0'..'9', '_', '.'])) and
          ((At + Length(LowerName) > Length(LowerText)) or
          not (LowerText[At + Length(LowerName)] in ['A'..'Z', 'a'..'z',
          '0'..'9', '_', '.'])) then
          Exit(True);
      Inc(At);
    end;
  end;

  function UniqueNameFor(const ABase: UnicodeString): UnicodeString;
  var
    Counter: Integer;
  begin
    Result := ABase;
    if not NameTaken(Result) then
      Exit;
    Counter := 1;
    while NameTaken(ABase + UnicodeString(IntToStr(Counter))) do
      Inc(Counter);
    Result := ABase + UnicodeString(IntToStr(Counter));
  end;

  function DynamicWordAtCursor: UnicodeString;
  var
    LeftAt: Integer;
    RightAt: Integer;
    Text: string;
  begin
    Result := '';
    if FDocument = nil then
      Exit;
    Text := string(FDocument.Text);
    if (FInitialCaret < 1) or
      (FInitialCaret > Length(Text) + 1) then
      Exit;
    LeftAt := FInitialCaret;
    while (LeftAt > 1) and (Text[LeftAt - 1] in ['A'..'Z',
      'a'..'z', '0'..'9', '_']) do
      Dec(LeftAt);
    RightAt := FInitialCaret;
    while (RightAt <= Length(Text)) and (Text[RightAt] in
      ['A'..'Z', 'a'..'z', '0'..'9', '_']) do
      Inc(RightAt);
    Result := UnicodeString(Copy(Text, LeftAt,
      RightAt - LeftAt));
  end;

  function DynamicMissingEnd: UnicodeString;
  var
    At: Integer;
    Stop: Integer;
    Text: string;
  begin
    Result := '';
    if FDocument = nil then
      Exit;
    Text := string(FDocument.Text);
    if (FInitialCaret < 1) or
      (FInitialCaret > Length(Text) + 1) then
      Exit;
    At := FInitialCaret;
    while (At <= Length(Text)) and (Text[At] in
      [' ', #9, #10, #13]) do
      Inc(At);
    Stop := At;
    while (Stop <= Length(Text)) and (Text[Stop] in ['A'..'Z',
      'a'..'z', '0'..'9', '_']) do
      Inc(Stop);
    if LowerCase(Copy(Text, At, Stop - At)) = 'end' then
      Exit;
    Result := UnicodeString(#10'end;'#10);
  end;

  function DynamicPrevWord(AParam: Integer): UnicodeString;
  var
    At: Integer;
    Last: string;
    LineEnd: Integer;
    LineStart: Integer;
    Shift: Integer;
    Text: string;
    WordEnd: Integer;
    WordStart: Integer;
    Words: array of string;
  begin
    Result := '';
    if FDocument = nil then
      Exit;
    Text := string(FDocument.Text);
    if (FInitialCaret < 1) or
      (FInitialCaret > Length(Text) + 1) then
      Exit;
    if AParam < 0 then
      Exit;
    LineStart := FInitialCaret;
    while (LineStart > 1) and not (Text[LineStart - 1] in
      [#10, #13]) do
      Dec(LineStart);
    LineEnd := FInitialCaret;
    while (LineEnd <= Length(Text)) and not (Text[LineEnd] in
      [#10, #13]) do
      Inc(LineEnd);
    SetLength(Words, 0);
    At := LineStart;
    while At < LineEnd do
    begin
      if Text[At] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '-',
        '+', '*', '(', ')', '[', ']', '.', '^', '@'] then
      begin
        WordStart := At;
        while (At < LineEnd) and (Text[At] in ['A'..'Z',
          'a'..'z', '0'..'9', '_', '-', '+', '*', '(', ')',
          '[', ']', '.', '^', '@']) do
          Inc(At);
        WordEnd := At;
        SetLength(Words, Length(Words) + 1);
        Words[High(Words)] := Copy(Text, WordStart,
          WordEnd - WordStart);
      end
      else
        Inc(At);
    end;
    if Length(Words) = 0 then
      Exit;
    if Length(Words) > 1 then
    begin
      Last := Words[High(Words)];
      for Shift := High(Words) downto 1 do
        Words[Shift] := Words[Shift - 1];
      Words[0] := Last;
    end;
    if (AParam >= 0) and (AParam < Length(Words)) then
      Result := UnicodeString(Words[AParam]);
  end;

begin
  for Index := 0 to High(FChoiceItems) do
    FChoiceItems[Index].Free;
  SetLength(FChoiceNumbers, 0);
  SetLength(FChoiceItems, 0);
  SetLength(FSpotNumbers, 0);
  SetLength(FSpotStarts, 0);
  SetLength(FSpotLengths, 0);
  SetLength(FOrder, 0);
  SetLength(KnownNumbers, 0);
  SetLength(KnownTexts, 0);
  AExpanded := '';
  BodyLen := Length(ABody);
  Index := 1;
  while Index <= BodyLen do
  begin
    if FUseSel and (Index + 3 <= BodyLen) and
      (Copy(ABody, Index, 4) = '$SEL') then
    begin
      AExpanded := AExpanded + FSelText;
      Inc(Index, 4);
      Continue;
    end;
    if ABody[Index] <> '$' then
    begin
      AExpanded := AExpanded + ABody[Index];
      Inc(Index);
      Continue;
    end;
    if (Index < BodyLen) and (ABody[Index + 1] = '$') then
    begin
      AExpanded := AExpanded + '$';
      Inc(Index, 2);
      Continue;
    end;
    if (Index < BodyLen) and (ABody[Index + 1] = '{') then
    begin
      CloseAt := Index + 2;
      while (CloseAt <= BodyLen) and (ABody[CloseAt] <> '}') do
        Inc(CloseAt);
      if CloseAt > BodyLen then
      begin
        AExpanded := AExpanded + '$';
        Inc(Index);
        Continue;
      end;
      Inner := Copy(ABody, Index + 2, CloseAt - Index - 2);
      Scan := 1;
      Digits := '';
      while (Scan <= Length(Inner)) and (Inner[Scan] in ['0'..'9']) do
      begin
        Digits := Digits + Inner[Scan];
        Inc(Scan);
      end;
      if Digits = '' then
      begin
        AExpanded := AExpanded + Copy(ABody, Index,
          CloseAt - Index + 1);
        Index := CloseAt + 1;
        Continue;
      end;
      NumValue := StrToIntDef(AnsiString(Digits), -1);
      if Scan > Length(Inner) then
      begin
        if KnowsChoice(NumValue) then
          DefaultText := KnownDefault(NumValue)
        else
          DefaultText := '';
        NoteDefault(NumValue, DefaultText);
        AddSpot(NumValue, Length(AExpanded) + 1, Length(DefaultText));
        AExpanded := AExpanded + DefaultText;
        Index := CloseAt + 1;
        Continue;
      end;
      if Inner[Scan] = '|' then
      begin
        if Inner[Length(Inner)] <> '|' then
        begin
          AExpanded := AExpanded + Copy(ABody, Index,
            CloseAt - Index + 1);
          Index := CloseAt + 1;
          Continue;
        end;
        ListText := Copy(Inner, Scan + 1, Length(Inner) - Scan - 1);
        ValidChoices := ListText <> '';
        if ValidChoices then
        begin
          PartStart := 1;
          while PartStart <= Length(ListText) + 1 do
          begin
            CheckAt := PartStart;
            while (CheckAt <= Length(ListText)) and
              (ListText[CheckAt] <> ',') do
              Inc(CheckAt);
            Part := Trim(Copy(ListText, PartStart, CheckAt - PartStart));
            if Part = '' then
            begin
              ValidChoices := False;
              Break;
            end;
            if CheckAt > Length(ListText) then
              Break;
            PartStart := CheckAt + 1;
          end;
          Index := CloseAt + 1;
        end;
        if not ValidChoices then
        begin
          AExpanded := AExpanded + Copy(ABody, Index,
            CloseAt - Index + 1);
          Index := CloseAt + 1;
          Continue;
        end;
        NoteChoice(NumValue, ListText);
        if not Knows(NumValue) then
          NoteDefault(NumValue, FChoiceItems[ChoiceIndexOf(NumValue)][0]);
        DefaultText := KnownDefault(NumValue);
        AddSpot(NumValue, Length(AExpanded) + 1, Length(DefaultText));
        AExpanded := AExpanded + DefaultText;
        Index := CloseAt + 1;
        Continue;
      end;
      if Inner[Scan] = ':' then
        DefaultText := Copy(Inner, Scan + 1, Length(Inner) - Scan)
      else
      begin
        AExpanded := AExpanded + Copy(ABody, Index,
          CloseAt - Index + 1);
        Index := CloseAt + 1;
        Continue;
      end;
      NoteDefault(NumValue, DefaultText);
      AddSpot(NumValue, Length(AExpanded) + 1, Length(DefaultText));
      AExpanded := AExpanded + DefaultText;
      Index := CloseAt + 1;
      Continue;
    end;
    if (Index < BodyLen) and (ABody[Index + 1] in ['0'..'9']) then
    begin
      NumStart := Index + 1;
      Scan := NumStart;
      while (Scan <= BodyLen) and (ABody[Scan] in ['0'..'9']) do
        Inc(Scan);
      NumValue := StrToIntDef(AnsiString(Copy(ABody, NumStart,
        Scan - NumStart)), -1);
      if Knows(NumValue) then
      begin
        DefaultText := KnownDefault(NumValue);
        AddSpot(NumValue, Length(AExpanded) + 1,
          Length(DefaultText));
        AExpanded := AExpanded + DefaultText;
      end
      else
        AddSpot(NumValue, Length(AExpanded) + 1, 0);
      Index := Scan;
      Continue;
    end;
    if (Index < BodyLen) and (ABody[Index + 1] in ['A'..'Z', 'a'..'z', '_']) then
    begin
      NumStart := Index + 1;
      Scan := NumStart;
      while (Scan <= BodyLen) and (ABody[Scan] in ['A'..'Z', 'a'..'z',
        '0'..'9', '_']) do
        Inc(Scan);
      Part := Copy(ABody, NumStart, Scan - NumStart);
      if Part = 'UnitName' then
        AExpanded := AExpanded + DynamicUnitName
      else if Part = 'FileName' then
        AExpanded := AExpanded + DynamicFileName
      else if Part = 'ProcedureName' then
      begin
        ProcName := DynamicProcedureName(ProcFound);
        if ProcFound then
        begin
          AExpanded := AExpanded + ProcName;
          if Copy(ABody, Scan, 2) = '()' then
          begin
            Index := Scan + 2;
            Continue;
          end;
        end
        else
          AExpanded := AExpanded + '$' + Part;
      end
      else if Part = 'Selection' then
      begin
        if not FUseSel then
          AExpanded := AExpanded + '$' + Part
        else
        begin
          AExpanded := AExpanded + FSelText;
          if Copy(ABody, Scan, 2) = '()' then
          begin
            Index := Scan + 2;
            Continue;
          end;
        end;
      end
      else if Part = 'Paste' then
      begin
        if not FUsePaste then
          AExpanded := AExpanded + '$' + Part
        else
        begin
          AExpanded := AExpanded + FPasteText;
          if Copy(ABody, Scan, 2) = '()' then
          begin
            Index := Scan + 2;
            Continue;
          end;
        end;
      end
      else if (Part = 'Upper') or (Part = 'Lower') then
      begin
        if Copy(ABody, Scan, 1) <> '(' then
          AExpanded := AExpanded + '$' + Part
        else
        begin
          CloseAt := Scan + 1;
          while (CloseAt <= BodyLen) and (ABody[CloseAt] <> ')') do
            Inc(CloseAt);
          if CloseAt > BodyLen then
            AExpanded := AExpanded + '$' + Part
          else
          begin
            Inner := Copy(ABody, Scan + 1, CloseAt - Scan - 1);
            if Part = 'Upper' then
              AExpanded := AExpanded + UpperCase(Inner)
            else
              AExpanded := AExpanded + LowerCase(Inner);
            Index := CloseAt + 1;
            Continue;
          end;
        end;
      end
      else if Part = 'UniqueName' then
      begin
        if Copy(ABody, Scan, 1) <> '(' then
          AExpanded := AExpanded + '$' + Part
        else
        begin
          CloseAt := Scan + 1;
          while (CloseAt <= BodyLen) and (ABody[CloseAt] <> ')') do
            Inc(CloseAt);
          if CloseAt > BodyLen then
            AExpanded := AExpanded + '$' + Part
          else
          begin
            Inner := Copy(ABody, Scan + 1, CloseAt - Scan - 1);
            if Inner = '' then
              AExpanded := AExpanded + '$' + Part
            else
            begin
              AExpanded := AExpanded + UniqueNameFor(Inner);
              Index := CloseAt + 1;
              Continue;
            end;
          end;
        end;
      end
      else if Part = 'AddSemicolon' then
      begin
        if Copy(ABody, Scan, 2) = '()' then
          Index := Scan + 2
        else
          Index := Scan;
        if (Length(AExpanded) > 0) and
          (AExpanded[Length(AExpanded)] = ';') then
          Continue;
        if (FDocument <> nil) and (FInitialCaret >= 1) and
          (FInitialCaret <= Length(FDocument.Text)) and
          (FDocument.Text[FInitialCaret] = ';') then
          Continue;
        AExpanded := AExpanded + ';';
        Continue;
      end
      else if Part = 'WordAtCursor' then
      begin
        if Copy(ABody, Scan, 2) = '()' then
          Index := Scan + 2
        else if Copy(ABody, Scan, 1) = '(' then
        begin
          AExpanded := AExpanded + '$' + Part;
          Index := Scan;
          Continue;
        end
        else
          Index := Scan;
        AExpanded := AExpanded + DynamicWordAtCursor;
        Continue;
      end
      else if Part = 'AddMissingEnd' then
      begin
        if Copy(ABody, Scan, 2) = '()' then
          Index := Scan + 2
        else if Copy(ABody, Scan, 1) = '(' then
        begin
          AExpanded := AExpanded + '$' + Part;
          Index := Scan;
          Continue;
        end
        else
          Index := Scan;
        AExpanded := AExpanded + DynamicMissingEnd;
        Continue;
      end
      else if Part = 'PrevWord' then
      begin
        if Copy(ABody, Scan, 1) <> '(' then
        begin
          AExpanded := AExpanded + '$' + Part;
          Index := Scan;
          Continue;
        end;
        CloseAt := Scan + 1;
        while (CloseAt <= BodyLen) and (ABody[CloseAt] <> ')') do
          Inc(CloseAt);
        if CloseAt > BodyLen then
        begin
          AExpanded := AExpanded + '$' + Part;
          Index := Scan;
          Continue;
        end;
        Inner := Copy(ABody, Scan + 1, CloseAt - Scan - 1);
        NumValue := StrToIntDef(AnsiString(Trim(Inner)), -1);
        if NumValue < 0 then
        begin
          AExpanded := AExpanded + '$' + Part;
          Index := Scan;
          Continue;
        end;
        AExpanded := AExpanded + DynamicPrevWord(NumValue);
        Index := CloseAt + 1;
        Continue;
      end
      else if (Part = 'Date') or (Part = 'Time') or
        (Part = 'DateTime') then
      begin
        if Copy(ABody, Scan, 1) <> '(' then
        begin
          if Part = 'Date' then
            AExpanded := AExpanded + UnicodeString(DateToStr(Now))
          else if Part = 'Time' then
            AExpanded := AExpanded + UnicodeString(TimeToStr(Now))
          else
            AExpanded := AExpanded +
              UnicodeString(DateTimeToStr(Now));
          Index := Scan;
          Continue;
        end;
        CloseAt := Scan + 1;
        while (CloseAt <= BodyLen) and (ABody[CloseAt] <> ')') do
          Inc(CloseAt);
        if CloseAt > BodyLen then
        begin
          AExpanded := AExpanded + '$' + Part;
          Index := Scan;
          Continue;
        end;
        Inner := Copy(ABody, Scan + 1, CloseAt - Scan - 1);
        if Inner = '' then
        begin
          if Part = 'Date' then
            AExpanded := AExpanded + UnicodeString(DateToStr(Now))
          else if Part = 'Time' then
            AExpanded := AExpanded + UnicodeString(TimeToStr(Now))
          else
            AExpanded := AExpanded +
              UnicodeString(DateTimeToStr(Now));
        end
        else
          AExpanded := AExpanded + UnicodeString(
            FormatDateTime(string(Inner), Now));
        Index := CloseAt + 1;
        Continue;
      end
      else
        AExpanded := AExpanded + '$' + Part;
      Index := Scan;
      Continue;
    end;
    AExpanded := AExpanded + '$';
    Inc(Index);
  end;
  KnownAt := OrderIndexOf(0);
  if (KnownAt >= 0) and (KnownAt < High(FOrder)) then
  begin
    KnownIndex := FOrder[KnownAt];
    for Scan := KnownAt to High(FOrder) - 1 do
      FOrder[Scan] := FOrder[Scan + 1];
    FOrder[High(FOrder)] := KnownIndex;
  end;
end;

function TTySnippetSession.CheckExpanded(out AError: string): Boolean;
begin
  if FExpanded then
  begin
    AError := '';
    Exit(True);
  end;
  AError := 'Snippet session has not expanded.';
  Result := False;
end;

function TTySnippetSession.CheckVersion(out AError: string): Boolean;
begin
  if FDocument.Version = FBaseVersion then
  begin
    AError := '';
    Exit(True);
  end;
  FActive := False;
  AError := 'The document changed since the snippet expanded ' +
    '(version mismatch).';
  Result := False;
end;

function TTySnippetSession.Expand(out AError: string): Boolean;
var
  After: UnicodeString;
  Before: UnicodeString;
  Expanded: UnicodeString;
  Index: Integer;
  NewText: UnicodeString;
begin
  if FExpanded then
  begin
    AError := 'Snippet session already expanded.';
    Exit(False);
  end;
  if FDocument = nil then
  begin
    AError := 'Snippet session requires a document.';
    Exit(False);
  end;
  if (FInitialCaret < 1) or
    (FInitialCaret > Length(FDocument.Text) + 1) then
  begin
    AError := 'Snippet caret is outside the document.';
    Exit(False);
  end;
  ParseBody(FBody, Expanded);
  Before := Copy(FDocument.Text, 1, FInitialCaret - 1);
  After := Copy(FDocument.Text, FInitialCaret, MaxInt);
  NewText := Before + Expanded + After;
  try
    FDocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  FInsertedStart := FInitialCaret;
  FInsertedLength := Length(Expanded);
  for Index := 0 to High(FSpotStarts) do
    Inc(FSpotStarts[Index], FInsertedStart - 1);
  FBaseVersion := FDocument.Version;
  FExpanded := True;
  FActive := Length(FOrder) > 0;
  FActiveOrder := 0;
  if FActive then
    FCaretOffset := FSpotStarts[SpotIndexOfFirst(FOrder[0])]
  else
    FCaretOffset := FInsertedStart + FInsertedLength;
  AError := '';
  Result := True;
end;

function TTySnippetSession.ExpandWithPaste(const APasteText: UnicodeString;
  out AError: string): Boolean;
var
  After: UnicodeString;
  Before: UnicodeString;
  Expanded: UnicodeString;
  Index: Integer;
  NewText: UnicodeString;
begin
  if FExpanded then
  begin
    AError := 'Snippet session already expanded.';
    Exit(False);
  end;
  if FDocument = nil then
  begin
    AError := 'Snippet session requires a document.';
    Exit(False);
  end;
  if (FInitialCaret < 1) or
    (FInitialCaret > Length(FDocument.Text) + 1) then
  begin
    AError := 'Snippet caret is outside the document.';
    Exit(False);
  end;
  FPasteText := APasteText;
  FUsePaste := True;
  try
    ParseBody(FBody, Expanded);
  finally
    FUsePaste := False;
  end;
  Before := Copy(FDocument.Text, 1, FInitialCaret - 1);
  After := Copy(FDocument.Text, FInitialCaret, MaxInt);
  NewText := Before + Expanded + After;
  try
    FDocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  FInsertedStart := FInitialCaret;
  FInsertedLength := Length(Expanded);
  for Index := 0 to High(FSpotStarts) do
    Inc(FSpotStarts[Index], FInsertedStart - 1);
  FBaseVersion := FDocument.Version;
  FExpanded := True;
  FActive := Length(FOrder) > 0;
  FActiveOrder := 0;
  if FActive then
    FCaretOffset := FSpotStarts[SpotIndexOfFirst(FOrder[0])]
  else
    FCaretOffset := FInsertedStart + FInsertedLength;
  AError := '';
  Result := True;
end;

function TTySnippetSession.Surround(ASelStart, ASelLength: Integer;
  out AError: string): Boolean;
var
  After: UnicodeString;
  Before: UnicodeString;
  Expanded: UnicodeString;
  Index: Integer;
  NewText: UnicodeString;
begin
  if FExpanded then
  begin
    AError := 'Snippet session already expanded.';
    Exit(False);
  end;
  if FDocument = nil then
  begin
    AError := 'Snippet session requires a document.';
    Exit(False);
  end;
  if ASelLength <= 0 then
  begin
    AError := 'Snippet surround requires a non-empty selection.';
    Exit(False);
  end;
  if (ASelStart < 1) or
    (ASelStart + ASelLength - 1 > Length(FDocument.Text)) then
  begin
    AError := 'Snippet selection is outside the document.';
    Exit(False);
  end;
  if (Pos('$SEL', string(FBody)) = 0) and
    (Pos('$Selection', string(FBody)) = 0) then
  begin
    AError := 'Snippet body requires a $SEL marker.';
    Exit(False);
  end;
  FSelText := Copy(FDocument.Text, ASelStart, ASelLength);
  FUseSel := True;
  try
    ParseBody(FBody, Expanded);
  finally
    FUseSel := False;
  end;
  Before := Copy(FDocument.Text, 1, ASelStart - 1);
  After := Copy(FDocument.Text, ASelStart + ASelLength, MaxInt);
  NewText := Before + Expanded + After;
  try
    FDocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  FInsertedStart := ASelStart;
  FInsertedLength := Length(Expanded);
  for Index := 0 to High(FSpotStarts) do
    Inc(FSpotStarts[Index], FInsertedStart - 1);
  FBaseVersion := FDocument.Version;
  FExpanded := True;
  FActive := Length(FOrder) > 0;
  FActiveOrder := 0;
  if FActive then
    FCaretOffset := FSpotStarts[SpotIndexOfFirst(FOrder[0])]
  else
    FCaretOffset := FInsertedStart + FInsertedLength;
  AError := '';
  Result := True;
end;

function TTySnippetSession.Advance(out AError: string): Boolean;
var
  Next: Integer;
begin
  if not CheckExpanded(AError) then
    Exit(False);
  if not CheckVersion(AError) then
    Exit(False);
  if not FActive then
  begin
    AError := 'Snippet session has no active placeholder.';
    Exit(False);
  end;
  if FActiveOrder >= High(FOrder) then
  begin
    FActive := False;
    FCaretOffset := FInsertedStart + FInsertedLength;
    AError := '';
    Exit(True);
  end;
  Inc(FActiveOrder);
  Next := SpotIndexOfFirst(FOrder[FActiveOrder]);
  FCaretOffset := FSpotStarts[Next];
  AError := '';
  Result := True;
end;

function TTySnippetSession.Retreat(out AError: string): Boolean;
var
  Prev: Integer;
begin
  if not CheckExpanded(AError) then
    Exit(False);
  if not CheckVersion(AError) then
    Exit(False);
  if not FActive then
  begin
    AError := 'Snippet session has no active placeholder.';
    Exit(False);
  end;
  if FActiveOrder > 0 then
    Dec(FActiveOrder);
  Prev := SpotIndexOfFirst(FOrder[FActiveOrder]);
  FCaretOffset := FSpotStarts[Prev];
  AError := '';
  Result := True;
end;

function TTySnippetSession.EditPlaceholder(const AValue: UnicodeString;
  out AError: string): Boolean;
var
  ActiveNum: Integer;
  Delta: Integer;
  FirstStart: Integer;
  Head: UnicodeString;
  Index: Integer;
  NewText: UnicodeString;
  Slot: Integer;
  Tail: UnicodeString;
  TotalDelta: Integer;
begin
  if not CheckExpanded(AError) then
    Exit(False);
  if not CheckVersion(AError) then
    Exit(False);
  if not FActive then
  begin
    AError := 'Snippet session has no active placeholder.';
    Exit(False);
  end;
  ActiveNum := FOrder[FActiveOrder];
  NewText := FDocument.Text;
  TotalDelta := 0;
  FirstStart := MaxInt;
  for Index := High(FSpotNumbers) downto 0 do
  begin
    if FSpotNumbers[Index] <> ActiveNum then
      Continue;
    Head := Copy(NewText, 1, FSpotStarts[Index] - 1);
    Tail := Copy(NewText, FSpotStarts[Index] + FSpotLengths[Index],
      MaxInt);
    NewText := Head + AValue + Tail;
    Delta := Length(AValue) - FSpotLengths[Index];
    for Slot := 0 to High(FSpotStarts) do
      if FSpotStarts[Slot] > FSpotStarts[Index] then
        Inc(FSpotStarts[Slot], Delta);
    FSpotLengths[Index] := Length(AValue);
    Inc(TotalDelta, Delta);
    if FSpotStarts[Index] < FirstStart then
      FirstStart := FSpotStarts[Index];
  end;
  Inc(FInsertedLength, TotalDelta);
  try
    FDocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  FBaseVersion := FDocument.Version;
  FCaretOffset := FirstStart + Length(AValue);
  AError := '';
  Result := True;
end;

function TTySnippetSession.ChooseChoice(APlaceholderNumber: Integer;
  const AValue: UnicodeString; out AError: string): Boolean;
var
  At: Integer;
  Delta: Integer;
  FirstStart: Integer;
  Found: Boolean;
  Head: UnicodeString;
  Index: Integer;
  NewText: UnicodeString;
  OrderAt: Integer;
  Slot: Integer;
  Tail: UnicodeString;
  TotalDelta: Integer;
begin
  if not CheckExpanded(AError) then
    Exit(False);
  if not CheckVersion(AError) then
    Exit(False);
  if not FActive then
  begin
    AError := 'Snippet session has no active placeholder.';
    Exit(False);
  end;
  OrderAt := OrderIndexOf(APlaceholderNumber);
  if OrderAt < 0 then
  begin
    AError := 'Snippet placeholder "' + IntToStr(APlaceholderNumber) +
      '" is not part of the session.';
    Exit(False);
  end;
  At := ChoiceIndexOf(APlaceholderNumber);
  if At < 0 then
  begin
    AError := 'Snippet placeholder "' + IntToStr(APlaceholderNumber) +
      '" has no choices.';
    Exit(False);
  end;
  Found := False;
  for Slot := 0 to FChoiceItems[At].Count - 1 do
    if FChoiceItems[At][Slot] = string(AValue) then
    begin
      Found := True;
      Break;
    end;
  if not Found then
  begin
    AError := 'Value "' + string(AValue) +
      '" is not one of the choices for placeholder "' +
      IntToStr(APlaceholderNumber) + '".';
    Exit(False);
  end;
  FActiveOrder := OrderAt;
  NewText := FDocument.Text;
  TotalDelta := 0;
  FirstStart := MaxInt;
  for Index := High(FSpotNumbers) downto 0 do
  begin
    if FSpotNumbers[Index] <> APlaceholderNumber then
      Continue;
    Head := Copy(NewText, 1, FSpotStarts[Index] - 1);
    Tail := Copy(NewText, FSpotStarts[Index] + FSpotLengths[Index],
      MaxInt);
    NewText := Head + AValue + Tail;
    Delta := Length(AValue) - FSpotLengths[Index];
    for Slot := 0 to High(FSpotStarts) do
      if FSpotStarts[Slot] > FSpotStarts[Index] then
        Inc(FSpotStarts[Slot], Delta);
    FSpotLengths[Index] := Length(AValue);
    Inc(TotalDelta, Delta);
    if FSpotStarts[Index] < FirstStart then
      FirstStart := FSpotStarts[Index];
  end;
  Inc(FInsertedLength, TotalDelta);
  try
    FDocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  FBaseVersion := FDocument.Version;
  FCaretOffset := FirstStart + Length(AValue);
  AError := '';
  Result := True;
end;

procedure TTySnippetSession.Accept;
begin
  FActive := False;
end;

function TTySnippetSession.Cancel(out AError: string): Boolean;
var
  NewText: UnicodeString;
begin
  if not CheckExpanded(AError) then
    Exit(False);
  if not CheckVersion(AError) then
    Exit(False);
  NewText := Copy(FDocument.Text, 1, FInsertedStart - 1) +
    Copy(FDocument.Text, FInsertedStart + FInsertedLength, MaxInt);
  try
    FDocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  FBaseVersion := FDocument.Version;
  FActive := False;
  FCaretOffset := FInsertedStart;
  AError := '';
  Result := True;
end;

procedure TTySnippetCatalog.Register(const AName: string;
  AContexts: TTySnippetContexts);
var
  At: Integer;
begin
  if CatalogIndexOf(AName) >= 0 then
    Exit;
  At := Length(FNames);
  SetLength(FNames, At + 1);
  FNames[At] := AName;
  SetLength(FContexts, At + 1);
  FContexts[At] := AContexts;
  SetLength(FBodies, At + 1);
  FBodies[At] := '';
  SetLength(FDescriptions, At + 1);
  FDescriptions[At] := '';
end;

function TTySnippetCatalog.CatalogIndexOf(
  const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FNames) do
    if FNames[Index] = AName then
      Exit(Index);
  Result := -1;
end;

procedure TTySnippetCatalog.StoreBody(const ATrigger: string;
  const ADescription: string; ABody: TStringList);
var
  At: Integer;
  Line: Integer;
  Text: UnicodeString;
begin
  if ATrigger = '' then
    Exit;
  At := CatalogIndexOf(ATrigger);
  if At >= 0 then
  begin
    if FBodies[At] <> '' then
      Exit;
    Text := '';
    for Line := 0 to ABody.Count - 1 do
      Text := Text + UnicodeString(ABody[Line]) + #10;
    FBodies[At] := Text;
    FDescriptions[At] := ADescription;
    Exit;
  end;
  Text := '';
  for Line := 0 to ABody.Count - 1 do
    Text := Text + UnicodeString(ABody[Line]) + #10;
  At := Length(FNames);
  SetLength(FNames, At + 1);
  FNames[At] := ATrigger;
  SetLength(FContexts, At + 1);
  FContexts[At] := [sicUnknown, sicUnitInterface,
    sicUnitImplementation, sicProgramMain];
  SetLength(FBodies, At + 1);
  FBodies[At] := Text;
  SetLength(FDescriptions, At + 1);
  FDescriptions[At] := ADescription;
end;

function TTySnippetCatalog.ImportDci(
  const AText: UnicodeString): Integer;
var
  Body: TStringList;
  CloseAt: Integer;
  Line: string;
  Lines: TStringList;
  Cursor: Integer;
  SepAt: Integer;
  Trigger: string;
  Active: UnicodeString;
  HasBody: Boolean;
  InAttributes: Boolean;
  Description: string;

  function FetchLine(var AText: UnicodeString): Boolean;
  var
    Feed: Integer;
    Stop: Integer;
  begin
    if Length(AText) = 0 then
      Exit(False);
    Stop := Pos(#10, string(AText));
    if Stop = 0 then
    begin
      Line := string(AText);
      AText := '';
      Exit(True);
    end;
    Feed := Stop;
    Line := Copy(string(AText), 1, Stop - 1);
    if (Length(Line) > 0) and (Line[Length(Line)] = #13) then
      Delete(Line, Length(Line), 1);
    AText := Copy(AText, Stop + 1, MaxInt);
    Result := Feed > 0;
  end;

begin
  Result := 0;
  Active := AText;
  Body := TStringList.Create;
  Lines := TStringList.Create;
  try
    Trigger := '';
    Description := '';
    HasBody := False;
    InAttributes := False;
    while FetchLine(Active) do
      Lines.Add(Line);
    for Cursor := 0 to Lines.Count - 1 do
    begin
      Line := Lines[Cursor];
      if (Length(Line) > 0) and (Line[1] = '[') then
      begin
        if (Trigger <> '') or HasBody then
        begin
          if (Trigger <> '') and ((CatalogIndexOf(Trigger) < 0) or
            (BodyOf(Trigger) = '')) then
          begin
            StoreBody(Trigger, Description, Body);
            if BodyOf(Trigger) <> '' then
              Inc(Result);
          end;
          Body.Clear;
        end;
        Trigger := '';
        Description := '';
        HasBody := False;
        InAttributes := False;
        CloseAt := Pos(']', Line);
        SepAt := Pos('|', Line);
        if (CloseAt > 0) and (SepAt > 1) and (SepAt < CloseAt) then
        begin
          Trigger := Trim(Copy(Line, 2, SepAt - 2));
          Description := Trim(Copy(Line, SepAt + 1,
            CloseAt - SepAt - 1));
          if Trigger = '' then
          begin
            Trigger := '';
            Description := '';
          end;
        end;
        Continue;
      end;
      if Trigger = '' then
        Continue;
      HasBody := True;
      if Line = '$(AttributesStart)' then
      begin
        InAttributes := True;
        Continue;
      end;
      if Line = '$(AttributesEnd)' then
      begin
        InAttributes := False;
        Continue;
      end;
      if InAttributes then
        Continue;
      Body.Add(Line);
    end;
    if (Trigger <> '') or HasBody then
      if (Trigger <> '') and ((CatalogIndexOf(Trigger) < 0) or
        (BodyOf(Trigger) = '')) then
      begin
        StoreBody(Trigger, Description, Body);
        if BodyOf(Trigger) <> '' then
          Inc(Result);
      end;
  finally
    Body.Free;
    Lines.Free;
  end;
end;

function TTySnippetCatalog.RewriteImportedMacros(
  const ABody: UnicodeString): UnicodeString;
var
  At: Integer;
  Base: UnicodeString;
  CloseAt: Integer;
  Counter: Integer;
  Current: UnicodeString;
  EqAt: Integer;
  HasBare: Boolean;
  HasNumeric: Boolean;
  HasUnknown: Boolean;
  InQuote: Boolean;
  Index: Integer;
  Inner: UnicodeString;
  NamePart: UnicodeString;
  OptIndex: Integer;
  OptTrimmed: UnicodeString;
  ScanAt: Integer;
  SeenCaret: Boolean;
  SyncN: Integer;
  Target: Integer;
  Tokens: array of UnicodeString;
  ValuePart: UnicodeString;
  Values: array of UnicodeString;
begin
  Result := '';
  Counter := 0;
  SetLength(Values, 0);
  SeenCaret := False;
  Index := 1;
  while Index <= Length(ABody) do
  begin
    if Copy(ABody, Index, 7) = '$Param(' then
    begin
      CloseAt := Index + 7;
      while (CloseAt <= Length(ABody)) and
        (ABody[CloseAt] <> ')') do
        Inc(CloseAt);
      if CloseAt > Length(ABody) then
      begin
        Result := Result + ABody[Index];
        Inc(Index);
        Continue;
      end;
      Inner := Copy(ABody, Index + 7, CloseAt - Index - 7);
      if Inner = '' then
      begin
        Inc(Counter);
        SetLength(Values, Counter);
        Values[Counter - 1] := '';
        Result := Result +
          UnicodeString('${' + IntToStr(Counter) + '}');
        Index := CloseAt + 1;
        Continue;
      end;
      SetLength(Tokens, 0);
      Current := '';
      InQuote := False;
      ScanAt := 1;
      while ScanAt <= Length(Inner) + 1 do
      begin
        if (ScanAt > Length(Inner)) or
          ((Inner[ScanAt] = ',') and not InQuote) then
        begin
          SetLength(Tokens, Length(Tokens) + 1);
          Tokens[High(Tokens)] := Current;
          Current := '';
          Inc(ScanAt);
          Continue;
        end;
        if Inner[ScanAt] = '"' then
          InQuote := not InQuote;
        Current := Current + Inner[ScanAt];
        Inc(ScanAt);
      end;
      if Length(Tokens) <= 1 then
      begin
        Inc(Counter);
        SetLength(Values, Counter);
        Values[Counter - 1] := Inner;
        Result := Result +
          UnicodeString('${' + IntToStr(Counter) + ':' + Inner + '}');
        Index := CloseAt + 1;
        Continue;
      end;
      Base := Trim(Tokens[0]);
      if (Length(Base) >= 2) and (Base[1] = '"') and
        (Base[Length(Base)] = '"') then
        Base := Copy(Base, 2, Length(Base) - 2);
      HasBare := False;
      HasNumeric := False;
      HasUnknown := False;
      SyncN := -1;
      for OptIndex := 1 to High(Tokens) do
      begin
        OptTrimmed := Trim(Tokens[OptIndex]);
        if (Length(OptTrimmed) >= 2) and (OptTrimmed[1] = '"') and
          (OptTrimmed[Length(OptTrimmed)] = '"') then
          OptTrimmed := Copy(OptTrimmed, 2,
            Length(OptTrimmed) - 2);
        OptTrimmed := Trim(OptTrimmed);
        EqAt := Pos('=', string(OptTrimmed));
        if EqAt > 0 then
        begin
          NamePart := Trim(Copy(OptTrimmed, 1, EqAt - 1));
          ValuePart := Trim(Copy(OptTrimmed, EqAt + 1, MaxInt));
          if (LowerCase(string(NamePart)) = 'sync') or
            (LowerCase(string(NamePart)) = 's') then
          begin
            if not HasNumeric then
            begin
              SyncN := StrToIntDef(AnsiString(ValuePart), -1);
              HasNumeric := True;
            end;
          end
          else
            HasUnknown := True;
        end
        else if (LowerCase(string(OptTrimmed)) = 'sync') or
          (LowerCase(string(OptTrimmed)) = 's') then
          HasBare := True
        else if LowerCase(string(OptTrimmed)) = 'default' then
          Continue
        else
          HasUnknown := True;
      end;
      if HasUnknown then
      begin
        Inc(Counter);
        SetLength(Values, Counter);
        Values[Counter - 1] := Inner;
        Result := Result +
          UnicodeString('${' + IntToStr(Counter) + ':' + Inner + '}');
        Index := CloseAt + 1;
        Continue;
      end;
      if HasNumeric or HasBare then
      begin
        Target := 0;
        if HasNumeric then
        begin
          if (SyncN >= 1) and (SyncN <= Counter) then
            Target := SyncN;
        end
        else
        begin
          At := Counter;
          while At >= 1 do
          begin
            if Values[At - 1] = Base then
            begin
              Target := At;
              Break;
            end;
            Dec(At);
          end;
        end;
        if Target <> 0 then
        begin
          if Values[Target - 1] = '' then
            Result := Result +
              UnicodeString('${' + IntToStr(Target) + '}')
          else
            Result := Result +
              UnicodeString('${' + IntToStr(Target) + ':' +
              Values[Target - 1] + '}');
          Index := CloseAt + 1;
          Continue;
        end;
        Inc(Counter);
        SetLength(Values, Counter);
        Values[Counter - 1] := Base;
        if Base = '' then
          Result := Result +
            UnicodeString('${' + IntToStr(Counter) + '}')
        else
          Result := Result +
            UnicodeString('${' + IntToStr(Counter) + ':' + Base + '}');
        Index := CloseAt + 1;
        Continue;
      end;
      Inc(Counter);
      SetLength(Values, Counter);
      Values[Counter - 1] := Base;
      if Base = '' then
        Result := Result +
          UnicodeString('${' + IntToStr(Counter) + '}')
      else
        Result := Result +
          UnicodeString('${' + IntToStr(Counter) + ':' + Base + '}');
      Index := CloseAt + 1;
      Continue;
    end;
    if ABody[Index] = '|' then
    begin
      if SeenCaret then
        Result := Result + '|'
      else
      begin
        SeenCaret := True;
        Result := Result + '$0';
      end;
      Inc(Index);
      Continue;
    end;
    Result := Result + ABody[Index];
    Inc(Index);
  end;
end;

function TTySnippetCatalog.ExpandImported(ADocument: TTyDocument;
  ACaret: Integer; const ATrigger: string;
  out ASession: TTySnippetSession; out AError: string): Boolean;
var
  Rewritten: UnicodeString;
begin
  ASession := nil;
  if CatalogIndexOf(ATrigger) < 0 then
  begin
    AError := 'Snippet trigger "' + ATrigger +
      '" is not in the catalog.';
    Exit(False);
  end;
  Rewritten := RewriteImportedMacros(BodyOf(ATrigger));
  ASession := TTySnippetSession.Create(ADocument, ACaret, Rewritten);
  if ASession.Expand(AError) then
    Exit(True);
  ASession.Free;
  ASession := nil;
  Result := False;
end;

function TTySnippetCatalog.Triggers: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, Length(FNames));
  for Index := 0 to High(FNames) do
    Result[Index] := FNames[Index];
end;

function TTySnippetCatalog.HasTrigger(
  const ATrigger: string): Boolean;
begin
  Result := CatalogIndexOf(ATrigger) >= 0;
end;

function SeedDefaultSnippets(ACatalog: TTySnippetCatalog): Integer;
begin
  if ACatalog = nil then
    Exit(0);
  Result := ACatalog.ImportDci(
    '[for | counted loop]'#10 +
    'for ${1:i} := ${2:0} to ${3:n} do'#10 +
    'begin'#10 +
    '  $Caret'#10 +
    'end;'#10 +
    '[if | guarded block]'#10 +
    'if ${1:cond} then'#10 +
    'begin'#10 +
    '  $Caret'#10 +
    'end;'#10 +
    '[proc | procedure skeleton]'#10 +
    'procedure ${1:DoWork};'#10 +
    'begin'#10 +
    '  $Caret'#10 +
    'end;'#10 +
    '[func | function skeleton]'#10 +
    'function ${1:Answer}: ${2:Integer};'#10 +
    'begin'#10 +
    '  Result := $Caret'#10 +
    'end;'#10 +
    '[ife | choice of two blocks]'#10 +
    'if ${1:cond} then'#10 +
    'begin'#10 +
    '  $Caret'#10 +
    'end'#10 +
    'else'#10 +
    'begin'#10 +
    'end;'#10 +
    '[forin | loop over the items of something]'#10 +
    'for ${1:Item} in ${2:Items} do'#10 +
    'begin'#10 +
    '  $Caret'#10 +
    'end;'#10 +
    '[ford | loop counting down]'#10 +
    'for ${1:i} := ${2:n} downto ${3:0} do'#10 +
    'begin'#10 +
    '  $Caret'#10 +
    'end;'#10 +
    '[whileb | loop with its condition first]'#10 +
    'while ${1:cond} do'#10 +
    'begin'#10 +
    '  $Caret'#10 +
    'end;'#10 +
    '[repeatu | loop with its condition last]'#10 +
    'repeat'#10 +
    '  $Caret'#10 +
    'until ${1:cond};'#10 +
    '[caseof | choice of many]'#10 +
    'case ${1:Value} of'#10 +
    '  ${2:0}: $Caret'#10 +
    'else'#10 +
    'end;'#10 +
    '[tryf | block with a cleanup]'#10 +
    'try'#10 +
    '  $Caret'#10 +
    'finally'#10 +
    '  ${1:Thing}.Free;'#10 +
    'end;'#10 +
    '[trye | block that handles errors]'#10 +
    'try'#10 +
    '  $Caret'#10 +
    'except'#10 +
    '  on E: ${1:Exception} do'#10 +
    'end;'#10 +
    '[createf | object that is freed again]'#10 +
    '${1:Thing} := ${2:TThing}.Create;'#10 +
    'try'#10 +
    '  $Caret'#10 +
    'finally'#10 +
    '  ${1:Thing}.Free;'#10 +
    'end;'#10 +
    '[classd | class skeleton]'#10 +
    '${1:TThing} = class(${2:TObject})'#10 +
    'private'#10 +
    'public'#10 +
    '  $Caret'#10 +
    'end;'#10);
end;

function TTySnippetCatalog.BodyOf(const AName: string): UnicodeString;
var
  At: Integer;
begin
  Result := '';
  At := CatalogIndexOf(AName);
  if At < 0 then
    Exit;
  Result := FBodies[At];
end;

function TTySnippetCatalog.DescriptionOf(
  const AName: string): string;
var
  At: Integer;
begin
  Result := '';
  At := CatalogIndexOf(AName);
  if At < 0 then
    Exit;
  Result := FDescriptions[At];
end;

function TTySnippetCatalog.ContextAt(ADocument: TTyDocument;
  ACaret: Integer): TTySnippetContext;
var
  BeginPos: Integer;
  ImplPos: Integer;
  InterfacePos: Integer;
  Lower: string;
  ProgramPos: Integer;
  Text: UnicodeString;
  UnitPos: Integer;
begin
  Result := sicUnknown;
  if ADocument = nil then
    Exit;
  Text := ADocument.Text;
  if (ACaret < 1) or (ACaret > Length(Text) + 1) then
    Exit;
  Lower := LowerCase(string(Text));
  UnitPos := Pos('unit ', Lower);
  ProgramPos := Pos('program ', Lower);
  InterfacePos := Pos('interface', Lower);
  ImplPos := Pos('implementation', Lower);
  BeginPos := Pos('begin', Lower);
  if (ProgramPos > 0) and (UnitPos = 0) then
  begin
    if (BeginPos > 0) and (ACaret >= BeginPos) then
      Exit(sicProgramMain);
    Exit(sicUnknown);
  end;
  if UnitPos = 0 then
    Exit(sicUnknown);
  if InterfacePos = 0 then
    Exit(sicUnknown);
  if ACaret < InterfacePos then
    Exit(sicUnknown);
  if (ImplPos = 0) or (ACaret < ImplPos) then
    Exit(sicUnitInterface);
  Result := sicUnitImplementation;
end;

function TTySnippetCatalog.ApplicableAt(ADocument: TTyDocument;
  ACaret: Integer): TStringList;
var
  Context: TTySnippetContext;
  Index: Integer;
begin
  Result := TStringList.Create;
  if ADocument = nil then
    Exit;
  if (ACaret < 1) or (ACaret > Length(ADocument.Text) + 1) then
  begin
    for Index := 0 to High(FNames) do
      Result.Add(FNames[Index]);
    Exit;
  end;
  Context := ContextAt(ADocument, ACaret);
  if Context = sicUnknown then
  begin
    for Index := 0 to High(FNames) do
      Result.Add(FNames[Index]);
    Exit;
  end;
  for Index := 0 to High(FNames) do
    if Context in FContexts[Index] then
      Result.Add(FNames[Index]);
end;

function MultiCaretContextName(AContext: TTySnippetContext): string;
begin
  case AContext of
    sicUnitInterface: Result := 'unit interface';
    sicUnitImplementation: Result := 'unit implementation';
    sicProgramMain: Result := 'program main';
  else
    Result := 'unknown';
  end;
end;

function TTySnippetCatalog.CheckMultiCaret(ADocument: TTyDocument;
  const ACarets: array of Integer; out AError: string): Boolean;
var
  First: TTySnippetContext;
  Found: TTySnippetContext;
  Index: Integer;
begin
  if ADocument = nil then
  begin
    AError := 'Snippet multi-caret check requires a document.';
    Exit(False);
  end;
  if Length(ACarets) = 0 then
  begin
    AError := 'Snippet multi-caret check requires at least one caret.';
    Exit(False);
  end;
  for Index := 0 to High(ACarets) do
    if (ACarets[Index] < 1) or
      (ACarets[Index] > Length(ADocument.Text) + 1) then
    begin
      AError := 'Snippet caret ' + IntToStr(Index + 1) +
        ' is outside the document (offset ' +
        IntToStr(ACarets[Index]) + ').';
      Exit(False);
    end;
  First := ContextAt(ADocument, ACarets[0]);
  for Index := 1 to High(ACarets) do
  begin
    Found := ContextAt(ADocument, ACarets[Index]);
    if Found <> First then
    begin
      AError := 'Snippet caret ' + IntToStr(Index + 1) +
        ' resolves a different context (' +
        MultiCaretContextName(Found) + ', expected ' +
        MultiCaretContextName(First) + ').';
      Exit(False);
    end;
  end;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.InsertAtCarets(ADocument: TTyDocument;
  const ABody: UnicodeString; const ACarets: array of Integer;
  out AError: string): Boolean;
var
  Caret: Integer;
  Expansions: array of UnicodeString;
  Index: Integer;
  Inner: Integer;
  NewText: UnicodeString;
  Probe: TTySnippetSession;
begin
  if ADocument = nil then
  begin
    AError := 'Snippet multi-caret insertion requires a document.';
    Exit(False);
  end;
  if not CheckMultiCaret(ADocument, ACarets, AError) then
    Exit(False);
  for Index := 0 to High(ACarets) do
    for Inner := Index + 1 to High(ACarets) do
      if ACarets[Inner] = ACarets[Index] then
      begin
        AError := 'Snippet caret ' + IntToStr(Inner + 1) +
          ' repeats an earlier caret (offset ' +
          IntToStr(ACarets[Inner]) + ').';
        Exit(False);
      end;
  SetLength(Expansions, Length(ACarets));
  for Index := 0 to High(ACarets) do
  begin
    Probe := TTySnippetSession.Create(ADocument, ACarets[Index],
      ABody);
    try
      Expansions[Index] := Probe.InsertionText;
      if Probe.PlaceholderCount > 0 then
      begin
        AError := 'Snippet multi-caret insertion supports no ' +
          'placeholder body yet; body declares placeholder ' +
          IntToStr(Probe.Placeholders[0].Number) + '.';
        Exit(False);
      end;
    finally
      Probe.Free;
    end;
  end;
  NewText := ADocument.Text;
  for Index := High(ACarets) downto 0 do
  begin
    Caret := ACarets[Index];
    NewText := Copy(NewText, 1, Caret - 1) + Expansions[Index] +
      Copy(NewText, Caret, MaxInt);
  end;
  try
    ADocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.InsertAtCaretsWithPaste(
  ADocument: TTyDocument;
  const ABody: UnicodeString; const ACarets: array of Integer;
  const APasteText: UnicodeString; out AError: string): Boolean;
var
  Caret: Integer;
  Expansions: array of UnicodeString;
  Index: Integer;
  Inner: Integer;
  NewText: UnicodeString;
  Probe: TTySnippetSession;
begin
  if ADocument = nil then
  begin
    AError := 'Snippet multi-caret insertion requires a document.';
    Exit(False);
  end;
  if not CheckMultiCaret(ADocument, ACarets, AError) then
    Exit(False);
  for Index := 0 to High(ACarets) do
    for Inner := Index + 1 to High(ACarets) do
      if ACarets[Inner] = ACarets[Index] then
      begin
        AError := 'Snippet caret ' + IntToStr(Inner + 1) +
          ' repeats an earlier caret (offset ' +
          IntToStr(ACarets[Inner]) + ').';
        Exit(False);
      end;
  SetLength(Expansions, Length(ACarets));
  for Index := 0 to High(ACarets) do
  begin
    Probe := TTySnippetSession.Create(ADocument, ACarets[Index],
      ABody);
    try
      Expansions[Index] := Probe.InsertionTextWithPaste(APasteText);
      if Probe.PlaceholderCount > 0 then
      begin
        AError := 'Snippet multi-caret insertion supports no ' +
          'placeholder body yet; body declares placeholder ' +
          IntToStr(Probe.Placeholders[0].Number) + '.';
        Exit(False);
      end;
    finally
      Probe.Free;
    end;
  end;
  NewText := ADocument.Text;
  for Index := High(ACarets) downto 0 do
  begin
    Caret := ACarets[Index];
    NewText := Copy(NewText, 1, Caret - 1) + Expansions[Index] +
      Copy(NewText, Caret, MaxInt);
  end;
  try
    ADocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.ExpandAtCarets(ADocument: TTyDocument;
  const ABody: UnicodeString; const ACarets: array of Integer;
  out ASessions: TTySnippetSessionArray;
  out AError: string): Boolean;
var
  Caret: Integer;
  Expansions: array of UnicodeString;
  Index: Integer;
  Inner: Integer;
  NewText: UnicodeString;
  Order: array of Integer;
  Probe: TTySnippetSession;
  Shift: Integer;
  Spot: Integer;
  Temp: Integer;
begin
  ASessions := nil;
  if ADocument = nil then
  begin
    AError := 'Snippet multi-caret expansion requires a document.';
    Exit(False);
  end;
  if not CheckMultiCaret(ADocument, ACarets, AError) then
    Exit(False);
  for Index := 0 to High(ACarets) do
    for Inner := Index + 1 to High(ACarets) do
      if ACarets[Inner] = ACarets[Index] then
      begin
        AError := 'Snippet caret ' + IntToStr(Inner + 1) +
          ' repeats an earlier caret (offset ' +
          IntToStr(ACarets[Inner]) + ').';
        Exit(False);
      end;
  SetLength(Expansions, Length(ACarets));
  SetLength(ASessions, Length(ACarets));
  for Index := 0 to High(ACarets) do
  begin
    Probe := TTySnippetSession.Create(ADocument, ACarets[Index],
      ABody);
    ASessions[Index] := Probe;
    Expansions[Index] := Probe.InsertionText;
  end;
  SetLength(Order, Length(ACarets));
  for Index := 0 to High(Order) do
    Order[Index] := Index;
  for Index := 1 to High(Order) do
    for Inner := Index downto 1 do
    begin
      if ACarets[Order[Inner]] >= ACarets[Order[Inner - 1]] then
        Break;
      Temp := Order[Inner];
      Order[Inner] := Order[Inner - 1];
      Order[Inner - 1] := Temp;
    end;
  NewText := ADocument.Text;
  for Index := High(Order) downto 0 do
  begin
    Caret := ACarets[Order[Index]];
    NewText := Copy(NewText, 1, Caret - 1) +
      Expansions[Order[Index]] +
      Copy(NewText, Caret, MaxInt);
  end;
  try
    ADocument.ReplaceText(NewText);
  except
    on E: Exception do
    begin
      for Index := 0 to High(ASessions) do
        ASessions[Index].Free;
      ASessions := nil;
      AError := E.Message;
      Exit(False);
    end;
  end;
  for Index := 0 to High(ACarets) do
  begin
    Probe := ASessions[Index];
    Shift := 0;
    for Inner := 0 to High(ACarets) do
      if ACarets[Inner] < ACarets[Index] then
        Shift := Shift + Length(Expansions[Inner]);
    Probe.FInsertedStart := ACarets[Index] + Shift;
    Probe.FInsertedLength := Length(Expansions[Index]);
    for Spot := 0 to High(Probe.FSpotStarts) do
      Inc(Probe.FSpotStarts[Spot], Probe.FInsertedStart - 1);
    Probe.FBaseVersion := ADocument.Version;
    Probe.FExpanded := True;
    Probe.FActive := Length(Probe.FOrder) > 0;
    Probe.FActiveOrder := 0;
    if Probe.FActive then
      Probe.FCaretOffset :=
        Probe.FSpotStarts[Probe.SpotIndexOfFirst(Probe.FOrder[0])]
    else
      Probe.FCaretOffset := Probe.FInsertedStart +
        Probe.FInsertedLength;
  end;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.ExpandTriggerAtCarets(ADocument: TTyDocument;
  const ATrigger: string; const ACarets: array of Integer;
  out ASessions: TTySnippetSessionArray; out AError: string): Boolean;
var
  Rewritten: UnicodeString;
begin
  ASessions := nil;
  if ADocument = nil then
  begin
    AError := 'Snippet multi-caret expansion requires a document.';
    Exit(False);
  end;
  if CatalogIndexOf(ATrigger) < 0 then
  begin
    AError := 'Snippet trigger "' + ATrigger + '" is not in the catalog.';
    Exit(False);
  end;
  Rewritten := RewriteImportedMacros(BodyOf(ATrigger));
  Result := ExpandAtCarets(ADocument, Rewritten, ACarets, ASessions, AError);
end;

function TTySnippetCatalog.NavigateSessions(
  const ASessions: array of TTySnippetSession; AForward: Boolean;
  out AError: string): Boolean;
var
  ActiveFlags: array of Boolean;
  ActiveOrders: array of Integer;
  CaretOffsets: array of Integer;
  Index: Integer;
  Inner: string;
  Restore: Integer;
  Verb: string;
begin
  if Length(ASessions) = 0 then
  begin
    AError := 'Snippet joint navigation requires at least one session.';
    Exit(False);
  end;
  for Index := 0 to High(ASessions) do
    if ASessions[Index] = nil then
    begin
      AError := 'Snippet session ' + IntToStr(Index + 1) +
        ' requires an assigned session.';
      Exit(False);
    end;
  SetLength(ActiveFlags, Length(ASessions));
  SetLength(ActiveOrders, Length(ASessions));
  SetLength(CaretOffsets, Length(ASessions));
  for Index := 0 to High(ASessions) do
  begin
    ActiveFlags[Index] := ASessions[Index].FActive;
    ActiveOrders[Index] := ASessions[Index].FActiveOrder;
    CaretOffsets[Index] := ASessions[Index].FCaretOffset;
  end;
  if AForward then
    Verb := 'advance'
  else
    Verb := 'retreat';
  for Index := 0 to High(ASessions) do
  begin
    if AForward then
    begin
      if ASessions[Index].Advance(Inner) then
        Continue;
    end
    else if ASessions[Index].Retreat(Inner) then
      Continue;
    for Restore := 0 to Index - 1 do
    begin
      ASessions[Restore].FActive := ActiveFlags[Restore];
      ASessions[Restore].FActiveOrder := ActiveOrders[Restore];
      ASessions[Restore].FCaretOffset := CaretOffsets[Restore];
    end;
    AError := 'Snippet session ' + IntToStr(Index + 1) +
      ' failed to ' + Verb + ': ' + Inner;
    Exit(False);
  end;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.AdvanceSessions(
  const ASessions: array of TTySnippetSession;
  out AError: string): Boolean;
begin
  Result := NavigateSessions(ASessions, True, AError);
end;

function TTySnippetCatalog.RetreatSessions(
  const ASessions: array of TTySnippetSession;
  out AError: string): Boolean;
begin
  Result := NavigateSessions(ASessions, False, AError);
end;

function TTySnippetCatalog.ChooseChoiceAtCarets(
  const ASessions: array of TTySnippetSession;
  APlaceholderNumber: Integer; const AValue: UnicodeString;
  out AError: string): Boolean;
var
  Index: Integer;
  Inner: string;
begin
  if Length(ASessions) = 0 then
  begin
    AError := 'Snippet joint choice requires at least one session.';
    Exit(False);
  end;
  for Index := 0 to High(ASessions) do
    if ASessions[Index] = nil then
    begin
      AError := 'Snippet session ' + IntToStr(Index + 1) +
        ' requires an assigned session.';
      Exit(False);
    end;
  for Index := 0 to High(ASessions) do
  begin
    if ASessions[Index].ChooseChoice(APlaceholderNumber, AValue, Inner) then
      Continue;
    AError := 'Snippet session ' + IntToStr(Index + 1) + ' ' + Inner;
    Exit(False);
  end;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.EditPlaceholderAtCarets(
  const ASessions: array of TTySnippetSession;
  const AValue: UnicodeString; out AError: string): Boolean;
var
  Index: Integer;
  Inner: string;
begin
  if Length(ASessions) = 0 then
  begin
    AError := 'Snippet joint edit requires at least one session.';
    Exit(False);
  end;
  for Index := 0 to High(ASessions) do
    if ASessions[Index] = nil then
    begin
      AError := 'Snippet session ' + IntToStr(Index + 1) +
        ' requires an assigned session.';
      Exit(False);
    end;
  for Index := 0 to High(ASessions) do
  begin
    if ASessions[Index].EditPlaceholder(AValue, Inner) then
      Continue;
    AError := 'Snippet session ' + IntToStr(Index + 1) + ' ' + Inner;
    Exit(False);
  end;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.AcceptSessions(
  const ASessions: array of TTySnippetSession;
  out AError: string): Boolean;
var
  Index: Integer;
begin
  if Length(ASessions) = 0 then
  begin
    AError := 'Snippet joint accept requires at least one session.';
    Exit(False);
  end;
  for Index := 0 to High(ASessions) do
    if ASessions[Index] = nil then
    begin
      AError := 'Snippet session ' + IntToStr(Index + 1) +
        ' requires an assigned session.';
      Exit(False);
    end;
  for Index := 0 to High(ASessions) do
    ASessions[Index].Accept;
  AError := '';
  Result := True;
end;

function TTySnippetCatalog.CancelSessions(
  const ASessions: array of TTySnippetSession;
  out AError: string): Boolean;
var
  Index: Integer;
  Inner: string;
begin
  if Length(ASessions) = 0 then
  begin
    AError := 'Snippet joint cancel requires at least one session.';
    Exit(False);
  end;
  for Index := 0 to High(ASessions) do
    if ASessions[Index] = nil then
    begin
      AError := 'Snippet session ' + IntToStr(Index + 1) +
        ' requires an assigned session.';
      Exit(False);
    end;
  for Index := 0 to High(ASessions) do
  begin
    if ASessions[Index].Cancel(Inner) then
      Continue;
    AError := 'Snippet session ' + IntToStr(Index + 1) + ' ' + Inner;
    Exit(False);
  end;
  AError := '';
  Result := True;
end;

end.
