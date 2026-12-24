unit tyfpcode.ui.highlight;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, ATSynEdit, ATSynEdit_Adapters,
  ATSynEdit_LineParts, ATStrings, ATStringProc, tyfpcode.core.lexer;

type
  TTyLexerHighlighter = class(TATAdapterHilite)
  private
    FLexer: TTyLineLexer;
    FStates: array of Integer;
    FValidCount: Integer;
    FColours: array[TTyTokenKind] of TColor;
    FStyles: array[TTyTokenKind] of Byte;
    function StartStateOf(AEditor: TATSynEdit; ALineIndex: Integer): Integer;
  public
    constructor Create(AOwner: TComponent; ALexer: TTyLineLexer); reintroduce;
    procedure RefreshColours;
    procedure Forget(AFromLine: Integer);
    procedure OnEditorCalcHilite(Sender: TObject; var AParts: TATLineParts;
      ALineIndex, ACharIndex, ALineLen: Integer; var AColorAfterEol: TColor;
      AMainText: Boolean); override;
    procedure OnEditorChangeEx(Sender: TObject; AChange: TATLineChangeKind;
      ALine, AItemCount: Integer); override;
    procedure OnEditorChange(Sender: TObject); override;
    function ColourOf(AKind: TTyTokenKind): TColor;
    function TryTokenAt(AEditor: TATSynEdit; ALineIndex, ACaretX: Integer;
      out AToken: TTyToken): Boolean;
    property Lexer: TTyLineLexer read FLexer;
  end;

function CodeColourOf(AKind: TTyTokenKind): TColor;

implementation

uses
  tyfpcode.ui.theme, tyfpcode.core.lexpascal, tyfpcode.core.lexlfm,
  tyfpcode.core.lexxml, tyfpcode.core.lexini, tyfpcode.core.lexpo,
  tyfpcode.core.lexjson, tyfpcode.core.lexmarkdown, tyfpcode.core.lexshell,
  tyfpcode.core.lexbatch, tyfpcode.core.lexpowershell, tyfpcode.core.lexcss,
  tyfpcode.core.lexjs, tyfpcode.core.lexhtml, tyfpcode.core.lexyaml,
  tyfpcode.core.lexsql, tyfpcode.core.lexc, tyfpcode.core.lexdiff;

const
  TokenColourNames: array[TTyTokenKind] of string = ('--code-ink',
    '--code-keyword', '--code-ink', '--code-number', '--code-string',
    '--code-comment', '--code-directive', '--code-ink', '--code-tag',
    '--code-attribute', '--code-key', '--code-heading', '--code-emphasis',
    '--code-link', '--code-inline-code', '--code-variable', '--code-inserted',
    '--code-deleted');

function CodeColourOf(AKind: TTyTokenKind): TColor;
begin
  Result := ThemeTokenColor(TokenColourNames[AKind]);
end;

constructor TTyLexerHighlighter.Create(AOwner: TComponent; ALexer: TTyLineLexer);
begin
  inherited Create(AOwner);
  if not Assigned(ALexer) then
    raise EArgumentNilException.Create('A highlighter needs a lexer');
  FLexer := ALexer;
  RefreshColours;
end;

procedure TTyLexerHighlighter.RefreshColours;
var
  Kind: TTyTokenKind;
begin
  for Kind := Low(TTyTokenKind) to High(TTyTokenKind) do
  begin
    FColours[Kind] := ThemeTokenColor(TokenColourNames[Kind]);
    FStyles[Kind] := 0;
  end;
  FStyles[tkKeyword] := afsFontBold;
  FStyles[tkHeading] := afsFontBold;
  FStyles[tkEmphasis] := afsFontItalic;
end;

function TTyLexerHighlighter.ColourOf(AKind: TTyTokenKind): TColor;
begin
  Result := FColours[AKind];
end;

procedure TTyLexerHighlighter.Forget(AFromLine: Integer);
begin
  if AFromLine < 0 then
    AFromLine := 0;
  if AFromLine + 1 < FValidCount then
    FValidCount := AFromLine + 1;
  if FValidCount < 1 then
    FValidCount := 0;
end;

function TTyLexerHighlighter.StartStateOf(AEditor: TATSynEdit;
  ALineIndex: Integer): Integer;
var
  Line: Integer;
  StateOut: Integer;
begin
  if Length(FStates) < ALineIndex + 1 then
    SetLength(FStates, ALineIndex + 1 + 256);
  if FValidCount = 0 then
  begin
    FStates[0] := 0;
    FValidCount := 1;
  end;
  for Line := FValidCount to ALineIndex do
  begin
    FLexer.Tokenize(AEditor.Strings.Lines[Line - 1], FStates[Line - 1], StateOut);
    FStates[Line] := StateOut;
  end;
  if ALineIndex + 1 > FValidCount then
    FValidCount := ALineIndex + 1;
  Result := FStates[ALineIndex];
end;

procedure TTyLexerHighlighter.OnEditorCalcHilite(Sender: TObject;
  var AParts: TATLineParts; ALineIndex, ACharIndex, ALineLen: Integer;
  var AColorAfterEol: TColor; AMainText: Boolean);
var
  Editor: TATSynEdit;
  Tokens: TTyTokens;
  StateOut, Index, Count, First, Last, Offset: Integer;
begin
  if not (Sender is TATSynEdit) then
    Exit;
  Editor := TATSynEdit(Sender);
  if not Editor.Strings.IsIndexValid(ALineIndex) then
    Exit;
  Tokens := FLexer.Tokenize(Editor.Strings.Lines[ALineIndex],
    StartStateOf(Editor, ALineIndex), StateOut);
  Count := 0;
  for Index := 0 to High(Tokens) do
  begin
    First := Tokens[Index].Start;
    Last := Tokens[Index].Start + Tokens[Index].Length;
    if Last <= ACharIndex then
      Continue;
    if First >= ACharIndex + ALineLen then
      Break;
    if First < ACharIndex then
      First := ACharIndex;
    if Last > ACharIndex + ALineLen then
      Last := ACharIndex + ALineLen;
    Offset := First - ACharIndex;
    if Count = cMaxLineParts then
    begin
      AParts[Count - 1].Len := Offset + (Last - First) - AParts[Count - 1].Offset;
      Continue;
    end;
    InitLinePart(AParts[Count]);
    AParts[Count].Offset := Offset;
    AParts[Count].Len := Last - First;
    AParts[Count].ColorFont := FColours[Tokens[Index].Kind];
    AParts[Count].ColorBG := clNone;
    AParts[Count].FontStyles := FStyles[Tokens[Index].Kind];
    Inc(Count);
  end;
end;

function TTyLexerHighlighter.TryTokenAt(AEditor: TATSynEdit;
  ALineIndex, ACaretX: Integer; out AToken: TTyToken): Boolean;
var
  Index, StateOut: Integer;
  Tokens: TTyTokens;
begin
  Result := False;
  AToken := Default(TTyToken);
  if not AEditor.Strings.IsIndexValid(ALineIndex) then
    Exit;
  Tokens := FLexer.Tokenize(AEditor.Strings.Lines[ALineIndex],
    StartStateOf(AEditor, ALineIndex), StateOut);
  for Index := 0 to High(Tokens) do
    if (ACaretX + 1 >= Tokens[Index].Start) and
      (ACaretX + 1 < Tokens[Index].Start + Tokens[Index].Length) then
    begin
      AToken := Tokens[Index];
      Exit(True);
    end;
end;

procedure TTyLexerHighlighter.OnEditorChangeEx(Sender: TObject;
  AChange: TATLineChangeKind; ALine, AItemCount: Integer);
begin
  Forget(ALine);
end;

procedure TTyLexerHighlighter.OnEditorChange(Sender: TObject);
begin
  if (Sender is TATSynEdit) and
    (TATSynEdit(Sender).Strings.Count < FValidCount) then
    Forget(TATSynEdit(Sender).Strings.Count - 1);
end;

end.
