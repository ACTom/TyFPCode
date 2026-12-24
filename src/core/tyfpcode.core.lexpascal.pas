unit tyfpcode.core.lexpascal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyPascalLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

function IsPascalKeyword(const AWord: UnicodeString): Boolean;

implementation

const
  PascalStateCode = 0;
  PascalStateBraceComment = 1;
  PascalStateParenComment = 2;
  PascalStateBraceDirective = 3;
  PascalStateParenDirective = 4;
  PascalStateKindMask = 7;
  PascalStateFlatComments = 8;
  PascalStateDepthShift = 4;

  PascalKeywordText = ' abstract and array as asm begin case class const ' +
    'constructor destructor dispinterface div do downto else end except ' +
    'exports file finalization finally for function generic goto if ' +
    'implementation in inherited initialization inline interface is label ' +
    'library mod nil not object of on operator or out overload override ' +
    'packed private procedure program property protected public published ' +
    'raise record reintroduce repeat resourcestring set shl shr specialize ' +
    'static strict then threadvar to try type unit until uses var virtual ' +
    'while with xor ';

procedure ApplyModeDirective(const ADirective: UnicodeString;
  var AFlat: Boolean);
var
  Text, Word: string;
  Index: Integer;
begin
  Text := LowerCase(UTF8Encode(ADirective));
  if (Copy(Text, 1, 6) <> '{$mode') and (Copy(Text, 1, 7) <> '(*$mode') then
    Exit;
  Index := System.Pos('mode', Text) + 4;
  if (Index <= Length(Text)) and (Text[Index] in ['a'..'z']) then
    Exit;
  while (Index <= Length(Text)) and (Text[Index] = ' ') do
    Inc(Index);
  Word := '';
  while (Index <= Length(Text)) and (Text[Index] in ['a'..'z', '0'..'9', '_']) do
  begin
    Word := Word + Text[Index];
    Inc(Index);
  end;
  AFlat := (Word <> 'objfpc') and (Word <> 'fpc');
end;

function IsPascalKeyword(const AWord: UnicodeString): Boolean;
begin
  Result := (AWord <> '') and
    (Pos(' ' + LowerCase(UTF8Encode(AWord)) + ' ', PascalKeywordText) > 0);
end;

function TTyPascalLexer.LineComment: UnicodeString;
begin
  Result := '//';
end;

function TTyPascalLexer.Name: string;
begin
  Result := 'Pascal';
end;

function TTyPascalLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start: Integer;
  State, Depth: Integer;
  Flat: Boolean;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  procedure FinishDirective;
  begin
    ApplyModeDirective(Copy(ALine, Start, Pos - Start), Flat);
  end;

  procedure ReadBrace(AKind: TTyTokenKind; ASkip: Integer);
  var
    Nests: Boolean;
  begin
    Start := Pos;
    Inc(Pos, ASkip);
    Nests := (AKind = tkComment) and not Flat;
    while Pos <= Len do
    begin
      if Nests and (ALine[Pos] = '{') then
        Inc(Depth)
      else if ALine[Pos] = '}' then
      begin
        if Depth = 0 then
          Break;
        Dec(Depth);
      end;
      Inc(Pos);
    end;
    if Pos <= Len then
    begin
      Inc(Pos);
      State := PascalStateCode;
    end;
    Builder.Add(AKind, Start, Pos - Start);
    if (State = PascalStateCode) and (AKind = tkDirective) then
      FinishDirective;
  end;

  procedure ReadStarParen(AKind: TTyTokenKind; ASkip: Integer);
  var
    Nests: Boolean;
  begin
    Start := Pos;
    Inc(Pos, ASkip);
    Nests := (AKind = tkComment) and not Flat;
    while Pos <= Len do
    begin
      if Nests and (ALine[Pos] = '(') and (At(Pos + 1) = '*') then
      begin
        Inc(Depth);
        Inc(Pos, 2);
        Continue;
      end;
      if (ALine[Pos] = '*') and (At(Pos + 1) = ')') then
      begin
        if Depth = 0 then
          Break;
        Dec(Depth);
        Inc(Pos, 2);
        Continue;
      end;
      Inc(Pos);
    end;
    if Pos <= Len then
    begin
      Inc(Pos, 2);
      State := PascalStateCode;
    end;
    Builder.Add(AKind, Start, Pos - Start);
    if (State = PascalStateCode) and (AKind = tkDirective) then
      FinishDirective;
  end;

  procedure ReadString;
  begin
    Start := Pos;
    while (Pos <= Len) and ((ALine[Pos] = '''') or (ALine[Pos] = '#')) do
    begin
      if ALine[Pos] = '''' then
      begin
        Inc(Pos);
        while Pos <= Len do
        begin
          if ALine[Pos] = '''' then
          begin
            if At(Pos + 1) = '''' then
              Inc(Pos, 2)
            else
            begin
              Inc(Pos);
              Break;
            end;
          end
          else
            Inc(Pos);
        end;
      end
      else
      begin
        Inc(Pos);
        if At(Pos) = '$' then
        begin
          Inc(Pos);
          while IsAsciiHexDigit(At(Pos)) do
            Inc(Pos);
        end
        else
          while IsAsciiDigit(At(Pos)) do
            Inc(Pos);
      end;
    end;
    Builder.Add(tkString, Start, Pos - Start);
  end;

  procedure ReadNumber;
  begin
    Start := Pos;
    case ALine[Pos] of
      '$':
        begin
          Inc(Pos);
          while IsAsciiHexDigit(At(Pos)) do
            Inc(Pos);
        end;
      '&':
        begin
          Inc(Pos);
          while (At(Pos) >= '0') and (At(Pos) <= '7') do
            Inc(Pos);
        end;
      '%':
        begin
          Inc(Pos);
          while (At(Pos) = '0') or (At(Pos) = '1') do
            Inc(Pos);
        end;
    else
      begin
        while IsAsciiDigit(At(Pos)) do
          Inc(Pos);
        if (At(Pos) = '.') and IsAsciiDigit(At(Pos + 1)) then
        begin
          Inc(Pos);
          while IsAsciiDigit(At(Pos)) do
            Inc(Pos);
        end;
        if ((At(Pos) = 'e') or (At(Pos) = 'E')) and
          (IsAsciiDigit(At(Pos + 1)) or (((At(Pos + 1) = '+') or
          (At(Pos + 1) = '-')) and IsAsciiDigit(At(Pos + 2)))) then
        begin
          Inc(Pos, 2);
          while IsAsciiDigit(At(Pos)) do
            Inc(Pos);
        end;
      end;
    end;
    Builder.Add(tkNumber, Start, Pos - Start);
  end;

  procedure ReadWord;
  begin
    Start := Pos;
    while IsIdentifierPart(At(Pos)) do
      Inc(Pos);
    if IsPascalKeyword(Copy(ALine, Start, Pos - Start)) then
      Builder.Add(tkKeyword, Start, Pos - Start)
    else
      Builder.Add(tkIdentifier, Start, Pos - Start);
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn and PascalStateKindMask;
  Flat := (AStateIn and PascalStateFlatComments) <> 0;
  Depth := AStateIn shr PascalStateDepthShift;
  case State of
    PascalStateBraceComment: ReadBrace(tkComment, 0);
    PascalStateBraceDirective: ReadBrace(tkDirective, 0);
    PascalStateParenComment: ReadStarParen(tkComment, 0);
    PascalStateParenDirective: ReadStarParen(tkDirective, 0);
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
    else if ALine[Pos] = '{' then
    begin
      Depth := 0;
      if At(Pos + 1) = '$' then
      begin
        State := PascalStateBraceDirective;
        ReadBrace(tkDirective, 1);
      end
      else
      begin
        State := PascalStateBraceComment;
        ReadBrace(tkComment, 1);
      end;
    end
    else if (ALine[Pos] = '(') and (At(Pos + 1) = '*') then
    begin
      Depth := 0;
      if At(Pos + 2) = '$' then
      begin
        State := PascalStateParenDirective;
        ReadStarParen(tkDirective, 2);
      end
      else
      begin
        State := PascalStateParenComment;
        ReadStarParen(tkComment, 2);
      end;
    end
    else if (ALine[Pos] = '''') or ((ALine[Pos] = '#') and
      (IsAsciiDigit(At(Pos + 1)) or (At(Pos + 1) = '$'))) then
      ReadString
    else if IsAsciiDigit(ALine[Pos]) or
      ((ALine[Pos] = '$') and IsAsciiHexDigit(At(Pos + 1))) or
      ((ALine[Pos] = '&') and (At(Pos + 1) >= '0') and (At(Pos + 1) <= '7')) or
      ((ALine[Pos] = '%') and ((At(Pos + 1) = '0') or (At(Pos + 1) = '1'))) then
      ReadNumber
    else if (ALine[Pos] = '&') and IsIdentifierStart(At(Pos + 1)) then
    begin
      Inc(Pos);
      while IsIdentifierPart(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkIdentifier, Start, Pos - Start);
    end
    else if IsIdentifierStart(ALine[Pos]) then
      ReadWord
    else if Ord(ALine[Pos]) < 128 then
    begin
      if (Pos < Len) and (((ALine[Pos] = ':') and (ALine[Pos + 1] = '=')) or
        ((ALine[Pos] = '<') and ((ALine[Pos + 1] = '=') or (ALine[Pos + 1] = '>'))) or
        ((ALine[Pos] = '>') and (ALine[Pos + 1] = '=')) or
        ((ALine[Pos] = '.') and (ALine[Pos + 1] = '.')) or
        (((ALine[Pos] = '+') or (ALine[Pos] = '-') or (ALine[Pos] = '*') or
        (ALine[Pos] = '/')) and (ALine[Pos + 1] = '='))) then
        Inc(Pos, 2)
      else
        Inc(Pos);
      Builder.Add(tkSymbol, Start, Pos - Start);
    end
    else
    begin
      Inc(Pos);
      Builder.Add(tkText, Start, 1);
    end;
  end;
  if State = PascalStateCode then
    Depth := 0;
  AStateOut := State or (Ord(Flat) * PascalStateFlatComments) or
    (Depth shl PascalStateDepthShift);
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyPascalLexer.Create, ['.pas', '.pp', '.p', '.lpr', '.dpr',
    '.inc']);
end.
