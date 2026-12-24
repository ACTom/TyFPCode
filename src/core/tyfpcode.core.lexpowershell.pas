unit tyfpcode.core.lexpowershell;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyPowerShellLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  PowerShellStateCode = 0;
  PowerShellStateBlockComment = 1;
  PowerShellStateSingleHere = 2;
  PowerShellStateDoubleHere = 3;
  PowerShellKeywordText = ' begin break catch class continue data do ' +
    'dynamicparam else elseif end exit filter finally for foreach from ' +
    'function if in param process return switch throw trap try until using ' +
    'var while ';

function TTyPowerShellLexer.LineComment: UnicodeString;
begin
  Result := '#';
end;

function TTyPowerShellLexer.Name: string;
begin
  Result := 'PowerShell';
end;

function TTyPowerShellLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start: Integer;
  State: Integer;
  Word: string;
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
    while (Pos <= Len) and not ((ALine[Pos] = '#') and (At(Pos + 1) = '>')) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos, 2);
      State := PowerShellStateCode;
    end;
    Builder.Add(tkComment, Start, Pos - Start);
  end;

  function IsWordChar(AChar: WideChar): Boolean;
  begin
    Result := IsIdentifierPart(AChar);
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  if (State = PowerShellStateSingleHere) or (State = PowerShellStateDoubleHere) then
  begin
    if State = PowerShellStateSingleHere then
      Quote := ''''
    else
      Quote := '"';
    if (Len >= 2) and (ALine[1] = Quote) and (ALine[2] = '@') then
    begin
      Builder.Add(tkString, 1, 2);
      Pos := 3;
      State := PowerShellStateCode;
    end
    else
    begin
      Builder.Add(tkString, 1, Len);
      AStateOut := State;
      Exit(Builder.Done);
    end;
  end
  else if State = PowerShellStateBlockComment then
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
    else if (ALine[Pos] = '<') and (At(Pos + 1) = '#') then
    begin
      State := PowerShellStateBlockComment;
      ReadBlockComment;
    end
    else if ALine[Pos] = '#' then
    begin
      Builder.Add(tkComment, Pos, Len - Pos + 1);
      Pos := Len + 1;
    end
    else if (ALine[Pos] = '@') and ((At(Pos + 1) = '''') or (At(Pos + 1) = '"')) and
      (Pos + 1 = Len) then
    begin
      if At(Pos + 1) = '''' then
        State := PowerShellStateSingleHere
      else
        State := PowerShellStateDoubleHere;
      Builder.Add(tkString, Pos, 2);
      Pos := Len + 1;
    end
    else if (ALine[Pos] = '''') or (ALine[Pos] = '"') then
    begin
      Quote := ALine[Pos];
      Inc(Pos);
      while Pos <= Len do
      begin
        if (Quote = '"') and (ALine[Pos] = '`') then
          Inc(Pos, 2)
        else if ALine[Pos] = Quote then
        begin
          if At(Pos + 1) = Quote then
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
      if Pos > Len + 1 then
        Pos := Len + 1;
      Builder.Add(tkString, Start, Pos - Start);
    end
    else if ALine[Pos] = '$' then
    begin
      Inc(Pos);
      while IsWordChar(At(Pos)) or (At(Pos) = ':') do
        Inc(Pos);
      Builder.Add(tkVariable, Start, Pos - Start);
    end
    else if (ALine[Pos] = '-') and IsAsciiLetter(At(Pos + 1)) and
      ((Pos = 1) or not IsWordChar(ALine[Pos - 1])) then
    begin
      Inc(Pos);
      while IsWordChar(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkSymbol, Start, Pos - Start);
    end
    else if IsIdentifierStart(ALine[Pos]) then
    begin
      while IsWordChar(At(Pos)) or ((At(Pos) = '-') and IsAsciiLetter(At(Pos + 1))) do
        Inc(Pos);
      Word := LowerCase(UTF8Encode(Copy(ALine, Start, Pos - Start)));
      if System.Pos(' ' + Word + ' ', PowerShellKeywordText) > 0 then
        Builder.Add(tkKeyword, Start, Pos - Start)
      else
        Builder.Add(tkIdentifier, Start, Pos - Start);
    end
    else if IsAsciiDigit(ALine[Pos]) then
    begin
      while IsAsciiDigit(At(Pos)) or (At(Pos) = '.') do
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
  RegisterLineLexer(TTyPowerShellLexer.Create, ['.ps1', '.psm1', '.psd1']);
end.
