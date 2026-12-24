unit tyfpcode.core.lexyaml;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyYamlLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  YamlBlockScalar = 1;
  YamlIndentShift = 1;
  YamlIndentLimit = 100000;
  YamlKeywordText = ' true false null yes no on off ~ ';

function TTyYamlLexer.LineComment: UnicodeString;
begin
  Result := '#';
end;

function TTyYamlLexer.Name: string;
begin
  Result := 'YAML';
end;

function IsYamlNumber(const AText: UnicodeString): Boolean;
var
  Index, First: Integer;
begin
  Result := False;
  if AText = '' then
    Exit;
  First := 1;
  if (AText[1] = '-') or (AText[1] = '+') then
    First := 2;
  if (First > Length(AText)) or not IsAsciiDigit(AText[First]) then
    Exit;
  for Index := First to Length(AText) do
    if not (IsAsciiHexDigit(AText[Index]) or CharInSet(AText[Index],
      ['.', '_', 'x', 'X', 'o', 'e', 'E', '+', '-'])) then
      Exit;
  Result := True;
end;

function TTyYamlLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, Indent, KeyIndent, BlockIndent, Stop, Flow: Integer;
  State: Integer;
  ValueContext: Boolean;
  Text: UnicodeString;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  function BlankOrEnd(AIndex: Integer): Boolean;
  begin
    Result := (AIndex > Len) or IsBlank(ALine[AIndex]);
  end;

  function OnlyBlanks: Boolean;
  var
    Index: Integer;
  begin
    for Index := 1 to Len do
      if not IsBlank(ALine[Index]) then
        Exit(False);
    Result := True;
  end;

  function StartsBlockScalar: Boolean;
  var
    Probe: Integer;
  begin
    Probe := Pos + 1;
    while CharInSet(At(Probe), ['+', '-', '0'..'9']) do
      Inc(Probe);
    while (Probe <= Len) and IsBlank(ALine[Probe]) do
      Inc(Probe);
    Result := (Probe > Len) or (ALine[Probe] = '#');
  end;

  procedure ReadQuoted;
  var
    Quote: WideChar;
    Probe: Integer;
  begin
    Start := Pos;
    Quote := ALine[Pos];
    Inc(Pos);
    while Pos <= Len do
    begin
      if (Quote = '''') and (ALine[Pos] = '''') and (At(Pos + 1) = '''') then
        Inc(Pos, 2)
      else if ALine[Pos] = Quote then
        Break
      else
      begin
        if (Quote = '"') and (ALine[Pos] = '\') then
          Inc(Pos);
        Inc(Pos);
      end;
    end;
    if Pos <= Len then
      Inc(Pos);
    if Pos > Len + 1 then
      Pos := Len + 1;
    Probe := Pos;
    while (Probe <= Len) and IsBlank(ALine[Probe]) do
      Inc(Probe);
    if not ValueContext and (At(Probe) = ':') and BlankOrEnd(Probe + 1) then
    begin
      Builder.Add(tkKey, Start, Pos - Start);
      KeyIndent := Start - 1;
    end
    else
      Builder.Add(tkString, Start, Pos - Start);
  end;

  procedure ReadPlain;
  begin
    Start := Pos;
    while Pos <= Len do
    begin
      if (ALine[Pos] = ':') and BlankOrEnd(Pos + 1) then
        Break;
      if (ALine[Pos] = '#') and (Pos > Start) and IsBlank(ALine[Pos - 1]) then
        Break;
      if (Flow > 0) and CharInSet(ALine[Pos], [',', ']', '}']) then
        Break;
      Inc(Pos);
    end;
    Stop := Pos;
    while (Stop > Start) and IsBlank(ALine[Stop - 1]) do
      Dec(Stop);
    Text := Copy(ALine, Start, Stop - Start);
    if (Pos <= Len) and (ALine[Pos] = ':') and not ValueContext then
    begin
      Builder.Add(tkKey, Start, Stop - Start);
      KeyIndent := Start - 1;
    end
    else if IsYamlNumber(Text) then
      Builder.Add(tkNumber, Start, Stop - Start)
    else if System.Pos(' ' + LowerCase(UTF8Encode(Text)) + ' ',
      YamlKeywordText) > 0 then
      Builder.Add(tkKeyword, Start, Stop - Start)
    else
      Builder.Add(tkString, Start, Stop - Start);
    Builder.Add(tkText, Stop, Pos - Stop);
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := 0;
  Indent := 0;
  while (Indent < Len) and (ALine[Indent + 1] = ' ') do
    Inc(Indent);
  if (AStateIn and YamlBlockScalar) <> 0 then
  begin
    BlockIndent := AStateIn shr YamlIndentShift;
    if OnlyBlanks or (Indent > BlockIndent) then
    begin
      Builder.Add(tkString, 1, Len);
      AStateOut := AStateIn;
      Result := Builder.Done;
      Exit;
    end;
  end;
  KeyIndent := Indent;
  ValueContext := False;
  Flow := 0;
  Builder.Add(tkText, 1, Indent);
  Pos := Indent + 1;
  if (Pos = 1) and (((At(1) = '-') and (At(2) = '-') and (At(3) = '-')) or
    ((At(1) = '.') and (At(2) = '.') and (At(3) = '.'))) and BlankOrEnd(4) then
  begin
    Builder.Add(tkKeyword, 1, 3);
    Pos := 4;
  end;
  while Pos <= Len do
  begin
    Start := Pos;
    if IsBlank(ALine[Pos]) then
    begin
      while (Pos <= Len) and IsBlank(ALine[Pos]) do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end
    else if (ALine[Pos] = '#') and ((Pos = 1) or IsBlank(ALine[Pos - 1])) then
    begin
      Builder.Add(tkComment, Pos, Len - Pos + 1);
      Pos := Len + 1;
    end
    else if (ALine[Pos] = '-') and BlankOrEnd(Pos + 1) and not ValueContext then
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
      KeyIndent := Pos - 1;
    end
    else if (ALine[Pos] = ':') and BlankOrEnd(Pos + 1) then
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
      ValueContext := True;
    end
    else if ((ALine[Pos] = '&') or (ALine[Pos] = '*')) and
      not BlankOrEnd(Pos + 1) then
    begin
      while not BlankOrEnd(Pos) and not CharInSet(ALine[Pos], [',', ']', '}']) do
        Inc(Pos);
      Builder.Add(tkVariable, Start, Pos - Start);
    end
    else if ALine[Pos] = '!' then
    begin
      while not BlankOrEnd(Pos) do
        Inc(Pos);
      Builder.Add(tkDirective, Start, Pos - Start);
    end
    else if (ALine[Pos] = '''') or (ALine[Pos] = '"') then
      ReadQuoted
    else if ((ALine[Pos] = '|') or (ALine[Pos] = '>')) and StartsBlockScalar then
    begin
      Inc(Pos);
      while CharInSet(At(Pos), ['+', '-', '0'..'9']) do
        Inc(Pos);
      Builder.Add(tkSymbol, Start, Pos - Start);
      if KeyIndent > YamlIndentLimit then
        KeyIndent := YamlIndentLimit;
      State := YamlBlockScalar or (KeyIndent shl YamlIndentShift);
    end
    else if CharInSet(ALine[Pos], ['[', '{']) then
    begin
      Inc(Pos);
      Inc(Flow);
      Builder.Add(tkSymbol, Start, 1);
      ValueContext := True;
    end
    else if CharInSet(ALine[Pos], [']', '}', ',']) then
    begin
      Inc(Pos);
      if (ALine[Start] <> ',') and (Flow > 0) then
        Dec(Flow);
      Builder.Add(tkSymbol, Start, 1);
    end
    else
      ReadPlain;
  end;
  AStateOut := State;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyYamlLexer.Create, ['.yaml', '.yml']);
end.
