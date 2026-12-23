unit tyfpcode.core.lexbatch;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyBatchLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  BatchKeywordText = ' echo if else for in do goto call set setlocal endlocal ' +
    'exit not exist defined errorlevel shift pause cd pushd popd start ' +
    'equ neq lss leq gtr geq off on ';

function TTyBatchLexer.LineComment: UnicodeString;
begin
  Result := 'rem ';
end;

function TTyBatchLexer.Name: string;
begin
  Result := 'Batch';
end;

function TTyBatchLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, First: Integer;
  Word: string;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  AStateOut := 0;
  First := 1;
  while IsBlank(At(First)) do
    Inc(First);
  Builder.Add(tkText, 1, First - 1);
  if (At(First) = ':') and (At(First + 1) = ':') then
  begin
    Builder.Add(tkComment, First, Len - First + 1);
    Exit(Builder.Done);
  end;
  if At(First) = ':' then
  begin
    Builder.Add(tkHeading, First, Len - First + 1);
    Exit(Builder.Done);
  end;
  Pos := First;
  if At(Pos) = '@' then
  begin
    Builder.Add(tkSymbol, Pos, 1);
    Inc(Pos);
  end;
  if SameText(UTF8Encode(Copy(ALine, Pos, 3)), 'rem') and
    ((Pos + 3 > Len) or IsBlank(At(Pos + 3))) then
  begin
    Builder.Add(tkComment, Pos, Len - Pos + 1);
    Exit(Builder.Done);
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
    else if ALine[Pos] = '%' then
    begin
      Inc(Pos);
      if At(Pos) = '~' then
      begin
        while IsIdentifierPart(At(Pos)) or (At(Pos) = '~') do
          Inc(Pos);
      end
      else if IsAsciiDigit(At(Pos)) or (At(Pos) = '*') then
        Inc(Pos)
      else
      begin
        while (Pos <= Len) and (ALine[Pos] <> '%') and not IsBlank(ALine[Pos]) do
          Inc(Pos);
        if At(Pos) = '%' then
          Inc(Pos);
      end;
      Builder.Add(tkVariable, Start, Pos - Start);
    end
    else if ALine[Pos] = '!' then
    begin
      Inc(Pos);
      while (Pos <= Len) and (ALine[Pos] <> '!') and not IsBlank(ALine[Pos]) do
        Inc(Pos);
      if At(Pos) = '!' then
      begin
        Inc(Pos);
        Builder.Add(tkVariable, Start, Pos - Start);
      end
      else
        Builder.Add(tkSymbol, Start, Pos - Start);
    end
    else if ALine[Pos] = '"' then
    begin
      Inc(Pos);
      while (Pos <= Len) and (ALine[Pos] <> '"') do
        Inc(Pos);
      if Pos <= Len then
        Inc(Pos);
      Builder.Add(tkString, Start, Pos - Start);
    end
    else if IsIdentifierStart(ALine[Pos]) then
    begin
      while IsIdentifierPart(At(Pos)) or (At(Pos) = '.') or (At(Pos) = '-') do
        Inc(Pos);
      Word := LowerCase(UTF8Encode(Copy(ALine, Start, Pos - Start)));
      if System.Pos(' ' + Word + ' ', BatchKeywordText) > 0 then
        Builder.Add(tkKeyword, Start, Pos - Start)
      else
        Builder.Add(tkIdentifier, Start, Pos - Start);
    end
    else if IsAsciiDigit(ALine[Pos]) then
    begin
      while IsAsciiDigit(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkNumber, Start, Pos - Start);
    end
    else
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
    end;
  end;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyBatchLexer.Create, ['.bat', '.cmd']);
end.
