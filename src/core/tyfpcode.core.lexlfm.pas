unit tyfpcode.core.lexlfm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyLfmLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  LfmStateCode = 0;
  LfmStateBinary = 1;
  LfmKeywordText = ' object inherited inline end item ';

function TTyLfmLexer.Name: string;
begin
  Result := 'Lazarus Form';
end;

function TTyLfmLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start: Integer;
  State: Integer;
  SeenWord: Boolean;
  Word: string;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  procedure ReadBinary;
  begin
    Start := Pos;
    while (Pos <= Len) and (ALine[Pos] <> '}') do
      Inc(Pos);
    if Pos <= Len then
    begin
      Builder.Add(tkString, Start, Pos - Start);
      Builder.Add(tkSymbol, Pos, 1);
      Inc(Pos);
      State := LfmStateCode;
    end
    else
      Builder.Add(tkString, Start, Pos - Start);
  end;

  function NextNonBlankIsEquals(AFrom: Integer): Boolean;
  begin
    while IsBlank(At(AFrom)) do
      Inc(AFrom);
    Result := At(AFrom) = '=';
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  SeenWord := False;
  if State = LfmStateBinary then
    ReadBinary;
  while Pos <= Len do
  begin
    Start := Pos;
    if IsBlank(ALine[Pos]) then
    begin
      while IsBlank(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end
    else if ALine[Pos] = '{' then
    begin
      Builder.Add(tkSymbol, Pos, 1);
      Inc(Pos);
      State := LfmStateBinary;
      ReadBinary;
    end
    else if (ALine[Pos] = '''') or ((ALine[Pos] = '#') and IsAsciiDigit(At(Pos + 1))) then
    begin
      while (Pos <= Len) and ((ALine[Pos] = '''') or (ALine[Pos] = '#')) do
        if ALine[Pos] = '''' then
        begin
          Inc(Pos);
          while Pos <= Len do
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
        end
        else
        begin
          Inc(Pos);
          while IsAsciiDigit(At(Pos)) do
            Inc(Pos);
        end;
      Builder.Add(tkString, Start, Pos - Start);
    end
    else if IsAsciiDigit(ALine[Pos]) or ((ALine[Pos] = '-') and IsAsciiDigit(At(Pos + 1))) or
      ((ALine[Pos] = '$') and IsAsciiHexDigit(At(Pos + 1))) then
    begin
      Inc(Pos);
      while IsAsciiHexDigit(At(Pos)) or (At(Pos) = '.') do
        Inc(Pos);
      Builder.Add(tkNumber, Start, Pos - Start);
    end
    else if IsIdentifierStart(ALine[Pos]) then
    begin
      while IsIdentifierPart(At(Pos)) or ((At(Pos) = '.') and
        IsIdentifierStart(At(Pos + 1))) do
        Inc(Pos);
      Word := LowerCase(UTF8Encode(Copy(ALine, Start, Pos - Start)));
      if (not SeenWord) and (System.Pos(' ' + Word + ' ', LfmKeywordText) > 0) then
        Builder.Add(tkKeyword, Start, Pos - Start)
      else if (not SeenWord) and NextNonBlankIsEquals(Pos) then
        Builder.Add(tkKey, Start, Pos - Start)
      else
        Builder.Add(tkIdentifier, Start, Pos - Start);
      SeenWord := True;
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
  RegisterLineLexer(TTyLfmLexer.Create, ['.lfm', '.dfm']);
end.
