unit tyfpcode.core.lexini;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyIniLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

function TTyIniLexer.LineComment: UnicodeString;
begin
  Result := ';';
end;

function TTyIniLexer.Name: string;
begin
  Result := 'INI';
end;

function TTyIniLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, KeyEnd: Integer;
begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  AStateOut := 0;
  while (Pos <= Len) and IsBlank(ALine[Pos]) do
    Inc(Pos);
  Builder.Add(tkText, 1, Pos - 1);
  if Pos > Len then
    Exit(Builder.Done);
  Start := Pos;
  if (ALine[Pos] = ';') or (ALine[Pos] = '#') then
    Builder.Add(tkComment, Pos, Len - Pos + 1)
  else if ALine[Pos] = '[' then
    Builder.Add(tkHeading, Pos, Len - Pos + 1)
  else
  begin
    while (Pos <= Len) and (ALine[Pos] <> '=') and (ALine[Pos] <> ':') do
      Inc(Pos);
    if Pos > Len then
      Builder.Add(tkText, Start, Len - Start + 1)
    else
    begin
      KeyEnd := Pos;
      while (KeyEnd > Start) and IsBlank(ALine[KeyEnd - 1]) do
        Dec(KeyEnd);
      Builder.Add(tkKey, Start, KeyEnd - Start);
      Builder.Add(tkText, KeyEnd, Pos - KeyEnd);
      Builder.Add(tkSymbol, Pos, 1);
      Inc(Pos);
      Start := Pos;
      while (Pos <= Len) and IsBlank(ALine[Pos]) do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
      Builder.Add(tkString, Pos, Len - Pos + 1);
    end;
  end;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyIniLexer.Create, ['.ini', '.cfg', '.conf', '.desktop',
    '.editorconfig', '.fpc', '.toml']);
end.
