unit tyfpcode.ui.snippetkeys;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document,
  tyfpcode.create.snippet;

const
  TySnippetTabKey = 9;
  TySnippetEscapeKey = 27;

type
  TTySnippetKeyAdapter = class
  private
    FCatalog: TTySnippetCatalog;
    FSessions: TTySnippetSessionArray;
  public
    constructor Create(ACatalog: TTySnippetCatalog);
    procedure SetSessions(const ASessions: array of TTySnippetSession);
    function HandleKey(AKey: Word; AShift: TShiftState;
      out AError: string): Boolean;
    function RouteEditorKey(var AKey: Word; AShift: TShiftState;
      out AError: string): Boolean;
    function AttachExpandedSessions(ADocument: TTyDocument;
      const ABody: UnicodeString; const ACarets: array of Integer;
      out AError: string): Boolean;
    function AttachTriggerSessions(ADocument: TTyDocument;
      const ATrigger: string; const ACarets: array of Integer;
      out AError: string): Boolean;
    function ExpandTriggerWordAtCaret(ADocument: TTyDocument;
      ACaret: Integer; out AError: string): Boolean;
    function ExpandTriggerWordAtCarets(ADocument: TTyDocument;
      const ACarets: array of Integer; out AError: string): Boolean;
  end;

function SnippetOffsetFromLineColumn(const AText: UnicodeString;
  ALine, AColumn: Integer): Integer;
function SnippetTriggerWordBeforeCaret(const AText: UnicodeString;
  ACaret: Integer; out AWord: UnicodeString;
  out AWordStart: Integer): Boolean;

implementation

constructor TTySnippetKeyAdapter.Create(ACatalog: TTySnippetCatalog);
begin
  inherited Create;
  if not Assigned(ACatalog) then
    raise EArgumentNilException.Create(
      'Snippet catalog must be assigned');
  FCatalog := ACatalog;
end;

procedure TTySnippetKeyAdapter.SetSessions(
  const ASessions: array of TTySnippetSession);
var
  Index: Integer;
begin
  SetLength(FSessions, Length(ASessions));
  for Index := 0 to High(ASessions) do
    FSessions[Index] := ASessions[Index];
end;

function TTySnippetKeyAdapter.HandleKey(AKey: Word; AShift: TShiftState;
  out AError: string): Boolean;
var
  Index: Integer;
begin
  if Length(FSessions) = 0 then
  begin
    AError := '';
    Exit(False);
  end;
  for Index := 0 to High(FSessions) do
    if FSessions[Index] = nil then
    begin
      AError := 'Snippet session ' + IntToStr(Index + 1) +
        ' requires an assigned session.';
      Exit(True);
    end;
  if AKey = TySnippetEscapeKey then
  begin
    FCatalog.CancelSessions(FSessions, AError);
    Exit(True);
  end;
  if AKey = TySnippetTabKey then
  begin
    if ssShift in AShift then
      FCatalog.RetreatSessions(FSessions, AError)
    else
      FCatalog.AdvanceSessions(FSessions, AError);
    Exit(True);
  end;
  AError := '';
  Result := False;
end;

function TTySnippetKeyAdapter.RouteEditorKey(var AKey: Word;
  AShift: TShiftState; out AError: string): Boolean;
begin
  Result := HandleKey(AKey, AShift, AError);
  if Result then
    AKey := 0;
end;

function TTySnippetKeyAdapter.AttachExpandedSessions(
  ADocument: TTyDocument; const ABody: UnicodeString;
  const ACarets: array of Integer; out AError: string): Boolean;
var
  Sessions: TTySnippetSessionArray;
begin
  Sessions := nil;
  Result := FCatalog.ExpandAtCarets(ADocument, ABody, ACarets,
    Sessions, AError);
  if Result then
    SetSessions(Sessions);
end;

function TTySnippetKeyAdapter.AttachTriggerSessions(
  ADocument: TTyDocument; const ATrigger: string;
  const ACarets: array of Integer; out AError: string): Boolean;
var
  Sessions: TTySnippetSessionArray;
begin
  Sessions := nil;
  Result := FCatalog.ExpandTriggerAtCarets(ADocument, ATrigger, ACarets,
    Sessions, AError);
  if Result then
    SetSessions(Sessions);
end;

function SnippetOffsetFromLineColumn(const AText: UnicodeString;
  ALine, AColumn: Integer): Integer;
var
  Current: Integer;
  Index: Integer;
  Limit: Integer;
  LineStart: Integer;
  Stop: Integer;
  Width: Integer;
begin
  if Length(AText) = 0 then
    Exit(1);
  if ALine < 1 then
    ALine := 1;
  if AColumn < 1 then
    AColumn := 1;
  Current := 1;
  LineStart := 1;
  Index := 1;
  Limit := Length(AText);
  while (Index <= Limit) and (Current < ALine) do
  begin
    if (AText[Index] = #13) and (Index < Limit) and
      (AText[Index + 1] = #10) then
    begin
      Inc(Index, 2);
      Inc(Current);
      LineStart := Index;
    end
    else if AText[Index] = #10 then
    begin
      Inc(Index);
      Inc(Current);
      LineStart := Index;
    end
    else
      Inc(Index);
  end;
  if Current < ALine then
    Exit(Limit + 1);
  Stop := LineStart;
  while Stop <= Limit do
  begin
    if (AText[Stop] = #13) and (Stop < Limit) and
      (AText[Stop + 1] = #10) then
      Break;
    if AText[Stop] = #10 then
      Break;
    Inc(Stop);
  end;
  Width := Stop - LineStart;
  if AColumn > Width + 1 then
    AColumn := Width + 1;
  Result := LineStart + AColumn - 1;
end;

function SnippetTriggerWordBeforeCaret(const AText: UnicodeString;
  ACaret: Integer; out AWord: UnicodeString;
  out AWordStart: Integer): Boolean;
var
  Ch: WideChar;
  Cursor: Integer;
begin
  AWord := '';
  AWordStart := 0;
  if (ACaret < 1) or (ACaret > Length(AText) + 1) then
    Exit(False);
  Cursor := ACaret - 1;
  while Cursor > 0 do
  begin
    Ch := AText[Cursor];
    if not (((Ch >= 'A') and (Ch <= 'Z')) or
      ((Ch >= 'a') and (Ch <= 'z')) or
      ((Ch >= '0') and (Ch <= '9')) or (Ch = '_')) then
      Break;
    Dec(Cursor);
  end;
  if Cursor = ACaret - 1 then
    Exit(False);
  AWordStart := Cursor + 1;
  AWord := Copy(AText, AWordStart, ACaret - AWordStart);
  Result := True;
end;

function TTySnippetKeyAdapter.ExpandTriggerWordAtCaret(
  ADocument: TTyDocument; ACaret: Integer;
  out AError: string): Boolean;
begin
  Result := ExpandTriggerWordAtCarets(ADocument, [ACaret], AError);
end;

function TTySnippetKeyAdapter.ExpandTriggerWordAtCarets(
  ADocument: TTyDocument; const ACarets: array of Integer;
  out AError: string): Boolean;
var
  Cursor: Integer;
  Current: UnicodeString;
  Index: Integer;
  Inner: Integer;
  Listed: TStringList;
  NewText: UnicodeString;
  Order: array of Integer;
  Starts: array of Integer;
  Text: UnicodeString;
  Word: UnicodeString;
  WordStart: Integer;
begin
  if ADocument = nil then
  begin
    AError := 'Snippet multi-caret expansion requires a document.';
    Exit(False);
  end;
  if Length(ACarets) = 0 then
  begin
    AError := '';
    Exit(False);
  end;
  Text := ADocument.Text;
  SetLength(Starts, Length(ACarets));
  Word := '';
  for Index := 0 to High(ACarets) do
  begin
    if not SnippetTriggerWordBeforeCaret(Text, ACarets[Index],
      Current, WordStart) then
    begin
      AError := '';
      Exit(False);
    end;
    if Index = 0 then
      Word := Current
    else if Current <> Word then
    begin
      AError := '';
      Exit(False);
    end;
    Starts[Index] := WordStart;
  end;
  if not FCatalog.HasTrigger(string(Word)) then
  begin
    AError := '';
    Exit(False);
  end;
  for Index := 0 to High(ACarets) do
  begin
    Listed := FCatalog.ApplicableAt(ADocument, ACarets[Index]);
    try
      if Listed.IndexOf(string(Word)) < 0 then
      begin
        AError := '';
        Exit(False);
      end;
    finally
      Listed.Free;
    end;
  end;
  SetLength(Order, Length(ACarets));
  for Index := 0 to High(Order) do
    Order[Index] := Index;
  for Index := 1 to High(Order) do
  begin
    Cursor := Order[Index];
    Inner := Index - 1;
    while (Inner >= 0) and (ACarets[Order[Inner]] < ACarets[Cursor]) do
    begin
      Order[Inner + 1] := Order[Inner];
      Dec(Inner);
    end;
    Order[Inner + 1] := Cursor;
  end;
  NewText := Text;
  for Index := 0 to High(Order) do
  begin
    Cursor := Order[Index];
    if (Index > 0) and
      (Starts[Cursor] = Starts[Order[Index - 1]]) then
    begin
      AError := '';
      Exit(False);
    end;
    NewText := Copy(NewText, 1, Starts[Cursor] - 1) +
      Copy(NewText, ACarets[Cursor], MaxInt);
  end;
  ADocument.ReplaceText(NewText);
  Result := AttachTriggerSessions(ADocument, string(Word), Starts,
    AError);
end;

end.
