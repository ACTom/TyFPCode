unit tyfpcode.core.lexjs;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyJavaScriptLexer = class(TTyLineLexer)
  private
    FTypeScript: Boolean;
  public
    constructor Create(ATypeScript: Boolean);
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  ScriptStateCode = 0;
  ScriptStateBlockComment = 1;
  ScriptStateTemplate = 2;

  ScriptKeywordText = ' break case catch class const continue debugger ' +
    'default delete do else export extends finally for function if import in ' +
    'instanceof new return super switch this throw try typeof var void while ' +
    'with yield let static async await of get set true false null undefined ';
  TypeScriptKeywordText = ' interface type enum implements declare readonly ' +
    'namespace abstract private public protected keyof as satisfies ';
  RegexAfterKeywordText = ' return typeof case do else in of new delete void ' +
    'throw yield await ';
  RegexAfterSymbols = '(,=:[!&|?{};+-*%<>~^';

type
  TTyScriptPrevious = (spNone, spSymbol, spKeyword, spValue);

constructor TTyJavaScriptLexer.Create(ATypeScript: Boolean);
begin
  inherited Create;
  FTypeScript := ATypeScript;
end;

function TTyJavaScriptLexer.LineComment: UnicodeString;
begin
  Result := '//';
end;

function TTyJavaScriptLexer.Name: string;
begin
  if FTypeScript then
    Result := 'TypeScript'
  else
    Result := 'JavaScript';
end;

function InWordList(const AWord: UnicodeString; const AList: string): Boolean;
begin
  Result := (AWord <> '') and
    (System.Pos(' ' + UTF8Encode(AWord) + ' ', AList) > 0);
end;

function IsScriptNameStart(AChar: WideChar): Boolean;
begin
  Result := IsIdentifierStart(AChar) or (AChar = '$');
end;

function IsScriptNamePart(AChar: WideChar): Boolean;
begin
  Result := IsIdentifierPart(AChar) or (AChar = '$');
end;

function TTyJavaScriptLexer.Tokenize(const ALine: UnicodeString;
  AStateIn: Integer; out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, State: Integer;
  Previous: TTyScriptPrevious;
  PreviousText: UnicodeString;
  Word: UnicodeString;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  procedure ReadBlockComment;
  begin
    Start := Pos;
    while (Pos <= Len) and not ((ALine[Pos] = '*') and (At(Pos + 1) = '/')) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos, 2);
      State := ScriptStateCode;
    end;
    Builder.Add(tkComment, Start, Pos - Start);
  end;

  procedure ReadTemplate(AFrom: Integer);
  begin
    Start := Pos;
    Pos := AFrom;
    while (Pos <= Len) and (ALine[Pos] <> '`') do
    begin
      if ALine[Pos] = '\' then
        Inc(Pos);
      Inc(Pos);
    end;
    if Pos <= Len then
    begin
      Inc(Pos);
      State := ScriptStateCode;
    end;
    if Pos > Len + 1 then
      Pos := Len + 1;
    Builder.Add(tkString, Start, Pos - Start);
    Previous := spValue;
  end;

  function RegexMayStart: Boolean;
  begin
    case Previous of
      spNone: Result := True;
      spSymbol: Result := System.Pos(UTF8Encode(PreviousText),
        RegexAfterSymbols) > 0;
      spKeyword: Result := InWordList(PreviousText, RegexAfterKeywordText);
    else
      Result := False;
    end;
  end;

  function TryReadRegex: Boolean;
  var
    Probe: Integer;
    InClass: Boolean;
  begin
    Result := False;
    Probe := Pos + 1;
    InClass := False;
    while Probe <= Len do
    begin
      if ALine[Probe] = '\' then
        Inc(Probe)
      else if ALine[Probe] = '[' then
        InClass := True
      else if ALine[Probe] = ']' then
        InClass := False
      else if (ALine[Probe] = '/') and not InClass then
        Break;
      Inc(Probe);
    end;
    if Probe > Len then
      Exit;
    Inc(Probe);
    while IsAsciiLetter(At(Probe)) do
      Inc(Probe);
    Builder.Add(tkString, Pos, Probe - Pos);
    Pos := Probe;
    Previous := spValue;
    Result := True;
  end;

  procedure ReadString;
  var
    Quote: WideChar;
  begin
    Start := Pos;
    Quote := ALine[Pos];
    Inc(Pos);
    while (Pos <= Len) and (ALine[Pos] <> Quote) do
    begin
      if ALine[Pos] = '\' then
        Inc(Pos);
      Inc(Pos);
    end;
    if Pos <= Len then
      Inc(Pos);
    if Pos > Len + 1 then
      Pos := Len + 1;
    Builder.Add(tkString, Start, Pos - Start);
    Previous := spValue;
  end;

  procedure ReadNumber;
  begin
    Start := Pos;
    if (ALine[Pos] = '0') and (Pos < Len) and
      CharInSet(ALine[Pos + 1], ['x', 'X', 'b', 'B', 'o', 'O']) then
    begin
      Inc(Pos, 2);
      while IsAsciiHexDigit(At(Pos)) or (At(Pos) = '_') do
        Inc(Pos);
    end
    else
    begin
      while IsAsciiDigit(At(Pos)) or (At(Pos) = '_') or (At(Pos) = '.') do
        Inc(Pos);
      if CharInSet(At(Pos), ['e', 'E']) and (IsAsciiDigit(At(Pos + 1)) or
        (CharInSet(At(Pos + 1), ['+', '-']) and IsAsciiDigit(At(Pos + 2)))) then
      begin
        Inc(Pos, 2);
        while IsAsciiDigit(At(Pos)) do
          Inc(Pos);
      end;
    end;
    if At(Pos) = 'n' then
      Inc(Pos);
    Builder.Add(tkNumber, Start, Pos - Start);
    Previous := spValue;
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  Previous := spNone;
  PreviousText := '';
  case State of
    ScriptStateBlockComment: ReadBlockComment;
    ScriptStateTemplate: ReadTemplate(1);
  end;
  while Pos <= Len do
  begin
    Start := Pos;
    if IsBlank(ALine[Pos]) then
    begin
      while IsBlank(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end
    else if (ALine[Pos] = '/') and (At(Pos + 1) = '/') then
    begin
      Builder.Add(tkComment, Pos, Len - Pos + 1);
      Pos := Len + 1;
    end
    else if (ALine[Pos] = '/') and (At(Pos + 1) = '*') then
    begin
      State := ScriptStateBlockComment;
      ReadBlockComment;
    end
    else if (ALine[Pos] = '/') and RegexMayStart and TryReadRegex then
    else if ALine[Pos] = '`' then
    begin
      State := ScriptStateTemplate;
      ReadTemplate(Pos + 1);
    end
    else if (ALine[Pos] = '''') or (ALine[Pos] = '"') then
      ReadString
    else if IsAsciiDigit(ALine[Pos]) or
      ((ALine[Pos] = '.') and IsAsciiDigit(At(Pos + 1))) then
      ReadNumber
    else if IsScriptNameStart(ALine[Pos]) then
    begin
      while IsScriptNamePart(At(Pos)) do
        Inc(Pos);
      Word := Copy(ALine, Start, Pos - Start);
      if InWordList(Word, ScriptKeywordText) or
        (FTypeScript and InWordList(Word, TypeScriptKeywordText)) then
      begin
        Builder.Add(tkKeyword, Start, Pos - Start);
        Previous := spKeyword;
      end
      else
      begin
        Builder.Add(tkIdentifier, Start, Pos - Start);
        Previous := spValue;
      end;
      PreviousText := Word;
    end
    else
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
      if (ALine[Start] = ')') or (ALine[Start] = ']') then
        Previous := spValue
      else
        Previous := spSymbol;
      PreviousText := ALine[Start];
    end;
  end;
  AStateOut := State;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyJavaScriptLexer.Create(False), ['.js', '.mjs', '.cjs']);
  RegisterLineLexer(TTyJavaScriptLexer.Create(True), ['.ts', '.mts', '.cts']);
end.
