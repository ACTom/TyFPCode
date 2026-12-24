unit tyfpcode.core.lexshell;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyShellLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  ShellStateCode = 0;
  ShellStateDoubleQuoted = 1;
  ShellStateSingleQuoted = 2;
  ShellKeywordText = ' if then else elif fi for while until do done case esac ' +
    'function in select return exit echo export local readonly set unset ' +
    'source shift break continue printf read cd test ';

function TTyShellLexer.LineComment: UnicodeString;
begin
  Result := '#';
end;

function TTyShellLexer.Name: string;
begin
  Result := 'Shell';
end;

function TTyShellLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start: Integer;
  State: Integer;
  Word: string;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  procedure ReadVariable;
  begin
    Start := Pos;
    Inc(Pos);
    if At(Pos) = '{' then
    begin
      while (Pos <= Len) and (ALine[Pos] <> '}') do
        Inc(Pos);
      if Pos <= Len then
        Inc(Pos);
    end
    else if IsIdentifierStart(At(Pos)) then
      while IsIdentifierPart(At(Pos)) do
        Inc(Pos)
    else if Pos <= Len then
      Inc(Pos);
    Builder.Add(tkVariable, Start, Pos - Start);
  end;

  procedure ReadDoubleQuoted;
  begin
    while Pos <= Len do
    begin
      Start := Pos;
      if ALine[Pos] = '$' then
        ReadVariable
      else if ALine[Pos] = '"' then
      begin
        Inc(Pos);
        Builder.Add(tkString, Start, 1);
        State := ShellStateCode;
        Exit;
      end
      else
      begin
        if (ALine[Pos] = '\') and (Pos < Len) then
          Inc(Pos);
        Inc(Pos);
        Builder.Add(tkString, Start, Pos - Start);
      end;
    end;
    State := ShellStateDoubleQuoted;
  end;

  procedure ReadSingleQuoted(AFrom: Integer);
  begin
    while (Pos <= Len) and (ALine[Pos] <> '''') do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos);
      State := ShellStateCode;
    end
    else
      State := ShellStateSingleQuoted;
    Builder.Add(tkString, AFrom, Pos - AFrom);
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  if State = ShellStateDoubleQuoted then
    ReadDoubleQuoted
  else if State = ShellStateSingleQuoted then
    ReadSingleQuoted(Pos);
  while Pos <= Len do
  begin
    Start := Pos;
    if IsBlank(ALine[Pos]) then
    begin
      while IsBlank(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end
    else if (ALine[Pos] = '#') and ((Pos = 1) or IsBlank(ALine[Pos - 1])) then
    begin
      Builder.Add(tkComment, Pos, Len - Pos + 1);
      Pos := Len + 1;
    end
    else if ALine[Pos] = '"' then
    begin
      Inc(Pos);
      Builder.Add(tkString, Start, 1);
      ReadDoubleQuoted;
    end
    else if ALine[Pos] = '''' then
    begin
      Inc(Pos);
      ReadSingleQuoted(Start);
    end
    else if ALine[Pos] = '$' then
      ReadVariable
    else if IsIdentifierStart(ALine[Pos]) then
    begin
      while IsIdentifierPart(At(Pos)) or (At(Pos) = '-') do
        Inc(Pos);
      Word := LowerCase(UTF8Encode(Copy(ALine, Start, Pos - Start)));
      if System.Pos(' ' + Word + ' ', ShellKeywordText) > 0 then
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
  AStateOut := State;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyShellLexer.Create, ['.sh', '.bash']);
end.
