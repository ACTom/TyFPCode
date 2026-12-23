unit tyfpcode.core.lexc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyCLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  CStateCode = 0;
  CStateBlockComment = 1;
  CStateDirective = 2;

  CKeywordText = ' auto break case char const continue default do double ' +
    'else enum extern float for goto if inline int long register restrict ' +
    'return short signed sizeof static struct switch typedef union unsigned ' +
    'void volatile while _Alignas _Alignof _Atomic _Bool _Complex _Generic ' +
    '_Imaginary _Noreturn _Static_assert _Thread_local alignas alignof and ' +
    'and_eq asm bitand bitor bool catch char16_t char32_t class compl ' +
    'constexpr const_cast decltype delete dynamic_cast explicit export false ' +
    'final friend mutable namespace new noexcept not not_eq nullptr operator ' +
    'or or_eq override private protected public reinterpret_cast ' +
    'static_assert static_cast template this thread_local throw true try ' +
    'typeid typename using virtual wchar_t xor xor_eq ';

function TTyCLexer.LineComment: UnicodeString;
begin
  Result := '//';
end;

function TTyCLexer.Name: string;
begin
  Result := 'C/C++';
end;

function TTyCLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, State, Last: Integer;
  Quote: WideChar;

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
      State := CStateCode;
    end;
    Builder.Add(tkComment, Start, Pos - Start);
  end;

  procedure ReadDirectiveRest;
  begin
    Builder.Add(tkDirective, Pos, Len - Pos + 1);
    Last := Len;
    while (Last >= 1) and IsBlank(ALine[Last]) do
      Dec(Last);
    if (Last >= 1) and (ALine[Last] = '\') then
      State := CStateDirective
    else
      State := CStateCode;
    Pos := Len + 1;
  end;

  function FirstNonBlank: Integer;
  begin
    Result := 1;
    while (Result <= Len) and IsBlank(ALine[Result]) do
      Inc(Result);
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  case State of
    CStateBlockComment: ReadBlockComment;
    CStateDirective: ReadDirectiveRest;
  else
    if (FirstNonBlank <= Len) and (ALine[FirstNonBlank] = '#') then
    begin
      Builder.Add(tkText, 1, FirstNonBlank - 1);
      Pos := FirstNonBlank;
      ReadDirectiveRest;
    end;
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
      State := CStateBlockComment;
      ReadBlockComment;
    end
    else if (ALine[Pos] = '"') or (ALine[Pos] = '''') then
    begin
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
    end
    else if IsAsciiDigit(ALine[Pos]) or
      ((ALine[Pos] = '.') and IsAsciiDigit(At(Pos + 1))) then
    begin
      if (ALine[Pos] = '0') and CharInSet(At(Pos + 1), ['x', 'X']) then
      begin
        Inc(Pos, 2);
        while IsAsciiHexDigit(At(Pos)) or (At(Pos) = '''') do
          Inc(Pos);
      end
      else
      begin
        while IsAsciiDigit(At(Pos)) or (At(Pos) = '.') or (At(Pos) = '''') do
          Inc(Pos);
        if CharInSet(At(Pos), ['e', 'E']) and (IsAsciiDigit(At(Pos + 1)) or
          (CharInSet(At(Pos + 1), ['+', '-']) and IsAsciiDigit(At(Pos + 2)))) then
        begin
          Inc(Pos, 2);
          while IsAsciiDigit(At(Pos)) do
            Inc(Pos);
        end;
      end;
      while CharInSet(At(Pos), ['u', 'U', 'l', 'L', 'f', 'F']) do
        Inc(Pos);
      Builder.Add(tkNumber, Start, Pos - Start);
    end
    else if IsIdentifierStart(ALine[Pos]) then
    begin
      while IsIdentifierPart(At(Pos)) do
        Inc(Pos);
      if System.Pos(' ' + UTF8Encode(Copy(ALine, Start, Pos - Start)) + ' ',
        CKeywordText) > 0 then
        Builder.Add(tkKeyword, Start, Pos - Start)
      else
        Builder.Add(tkIdentifier, Start, Pos - Start);
    end
    else
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
    end;
  end;
  AStateOut := State;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyCLexer.Create, ['.c', '.h', '.cpp', '.hpp', '.cc', '.cxx',
    '.hh']);
end.
