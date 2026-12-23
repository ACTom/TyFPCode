unit tyfpcode.core.lexpo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyPoLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

function TTyPoLexer.LineComment: UnicodeString;
begin
  Result := '#';
end;

function TTyPoLexer.Name: string;
begin
  Result := 'Gettext';
end;

function TTyPoLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start: Integer;
begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  AStateOut := 0;
  if (Len >= 2) and (ALine[1] = '#') and (ALine[2] = ',') then
  begin
    Builder.Add(tkDirective, 1, Len);
    Exit(Builder.Done);
  end;
  if (Len >= 1) and (ALine[1] = '#') then
  begin
    Builder.Add(tkComment, 1, Len);
    Exit(Builder.Done);
  end;
  while Pos <= Len do
  begin
    Start := Pos;
    if ALine[Pos] = '"' then
    begin
      Inc(Pos);
      while (Pos <= Len) and (ALine[Pos] <> '"') do
      begin
        if (ALine[Pos] = '\') and (Pos < Len) then
          Inc(Pos);
        Inc(Pos);
      end;
      if Pos <= Len then
        Inc(Pos);
      Builder.Add(tkString, Start, Pos - Start);
    end
    else if IsIdentifierStart(ALine[Pos]) then
    begin
      while (Pos <= Len) and IsIdentifierPart(ALine[Pos]) do
        Inc(Pos);
      Builder.Add(tkKeyword, Start, Pos - Start);
    end
    else if ALine[Pos] = '[' then
    begin
      while (Pos <= Len) and (ALine[Pos] <> ']') do
        Inc(Pos);
      if Pos <= Len then
        Inc(Pos);
      Builder.Add(tkNumber, Start, Pos - Start);
    end
    else
    begin
      Inc(Pos);
      Builder.Add(tkText, Start, 1);
    end;
  end;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyPoLexer.Create, ['.po', '.pot']);
end.
