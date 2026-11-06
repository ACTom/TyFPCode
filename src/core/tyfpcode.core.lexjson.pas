unit tyfpcode.core.lexjson;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyJsonLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  JsonStateCode = 0;
  JsonStateBlockComment = 1;

function TTyJsonLexer.Name: string;
begin
  Result := 'JSON';
end;

function TTyJsonLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, Probe: Integer;
  State: Integer;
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
      State := JsonStateCode;
    end;
    Builder.Add(tkComment, Start, Pos - Start);
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  if State = JsonStateBlockComment then
    ReadBlockComment;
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
      State := JsonStateBlockComment;
      ReadBlockComment;
    end
    else if ALine[Pos] = '"' then
    begin
      Inc(Pos);
      while (Pos <= Len) and (ALine[Pos] <> '"') do
      begin
        if ALine[Pos] = '\' then
          Inc(Pos);
        Inc(Pos);
      end;
      if Pos <= Len then
        Inc(Pos);
      Probe := Pos;
      while IsBlank(At(Probe)) do
        Inc(Probe);
      if At(Probe) = ':' then
        Builder.Add(tkKey, Start, Pos - Start)
      else
        Builder.Add(tkString, Start, Pos - Start);
    end
    else if IsAsciiDigit(ALine[Pos]) or ((ALine[Pos] = '-') and IsAsciiDigit(At(Pos + 1))) then
    begin
      Inc(Pos);
      while IsAsciiDigit(At(Pos)) or (At(Pos) = '.') or (At(Pos) = 'e') or
        (At(Pos) = 'E') or (((At(Pos) = '+') or (At(Pos) = '-')) and
        ((At(Pos - 1) = 'e') or (At(Pos - 1) = 'E'))) do
        Inc(Pos);
      Builder.Add(tkNumber, Start, Pos - Start);
    end
    else if IsAsciiLetter(ALine[Pos]) then
    begin
      while IsAsciiLetter(At(Pos)) do
        Inc(Pos);
      Word := Copy(ALine, Start, Pos - Start);
      if (Word = 'true') or (Word = 'false') or (Word = 'null') then
        Builder.Add(tkKeyword, Start, Pos - Start)
      else
        Builder.Add(tkText, Start, Pos - Start);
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
  RegisterLineLexer(TTyJsonLexer.Create, ['.json', '.jsonc']);
end.
