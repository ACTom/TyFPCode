unit tyfpcode.core.lexxml;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyXmlLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  XmlStateText = 0;
  XmlStateComment = 1;
  XmlStateCdata = 2;
  XmlStateInTag = 3;
  XmlStateDeclaration = 4;
  XmlStateDoubleValue = 5;
  XmlStateSingleValue = 6;

function TTyXmlLexer.Name: string;
begin
  Result := 'XML';
end;

function TTyXmlLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start: Integer;
  State: Integer;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  function LooksAt(const AText: UnicodeString): Boolean;
  begin
    Result := Copy(ALine, Pos, Length(AText)) = AText;
  end;

  procedure ReadUntil(const ATerminator: UnicodeString; AKind: TTyTokenKind);
  begin
    Start := Pos;
    while (Pos <= Len) and not LooksAt(ATerminator) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos, Length(ATerminator));
      State := XmlStateText;
    end;
    Builder.Add(AKind, Start, Pos - Start);
  end;

  function IsNameChar(AChar: WideChar): Boolean;
  begin
    Result := IsIdentifierPart(AChar) or (AChar = ':') or (AChar = '-') or
      (AChar = '.') or (Ord(AChar) >= 128);
  end;

  procedure ReadValue(AQuote: WideChar);
  begin
    Start := Pos;
    if At(Pos) = AQuote then
      Inc(Pos);
    while (Pos <= Len) and (ALine[Pos] <> AQuote) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos);
      State := XmlStateInTag;
    end
    else if AQuote = '"' then
      State := XmlStateDoubleValue
    else
      State := XmlStateSingleValue;
    Builder.Add(tkString, Start, Pos - Start);
  end;

  procedure ReadInTag;
  begin
    while Pos <= Len do
    begin
      Start := Pos;
      if IsBlank(ALine[Pos]) then
      begin
        while IsBlank(At(Pos)) do
          Inc(Pos);
        Builder.Add(tkText, Start, Pos - Start);
      end
      else if (ALine[Pos] = '>') or ((ALine[Pos] = '/') and (At(Pos + 1) = '>')) then
      begin
        if ALine[Pos] = '/' then
          Inc(Pos);
        Inc(Pos);
        Builder.Add(tkSymbol, Start, Pos - Start);
        State := XmlStateText;
        Exit;
      end
      else if (ALine[Pos] = '"') or (ALine[Pos] = '''') then
        ReadValue(ALine[Pos])
      else if IsNameChar(ALine[Pos]) then
      begin
        while IsNameChar(At(Pos)) do
          Inc(Pos);
        Builder.Add(tkAttribute, Start, Pos - Start);
      end
      else
      begin
        Inc(Pos);
        Builder.Add(tkSymbol, Start, 1);
      end;
    end;
    State := XmlStateInTag;
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  case State of
    XmlStateComment: ReadUntil('-->', tkComment);
    XmlStateCdata: ReadUntil(']]>', tkString);
    XmlStateDeclaration: ReadUntil('?>', tkDirective);
    XmlStateDoubleValue:
      begin
        ReadValue('"');
        if State = XmlStateInTag then
          ReadInTag;
      end;
    XmlStateSingleValue:
      begin
        ReadValue('''');
        if State = XmlStateInTag then
          ReadInTag;
      end;
    XmlStateInTag: ReadInTag;
  end;
  while Pos <= Len do
  begin
    Start := Pos;
    if LooksAt('<!--') then
    begin
      State := XmlStateComment;
      ReadUntil('-->', tkComment);
    end
    else if LooksAt('<![CDATA[') then
    begin
      State := XmlStateCdata;
      ReadUntil(']]>', tkString);
    end
    else if LooksAt('<?') or LooksAt('<!') then
    begin
      State := XmlStateDeclaration;
      if LooksAt('<?') then
        ReadUntil('?>', tkDirective)
      else
        ReadUntil('>', tkDirective);
    end
    else if ALine[Pos] = '<' then
    begin
      Inc(Pos);
      if At(Pos) = '/' then
        Inc(Pos);
      Builder.Add(tkSymbol, Start, Pos - Start);
      Start := Pos;
      while IsNameChar(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkTag, Start, Pos - Start);
      ReadInTag;
    end
    else if ALine[Pos] = '&' then
    begin
      Inc(Pos);
      while (Pos <= Len) and (ALine[Pos] <> ';') and not IsBlank(ALine[Pos]) and
        (ALine[Pos] <> '<') do
        Inc(Pos);
      if At(Pos) = ';' then
        Inc(Pos);
      Builder.Add(tkKeyword, Start, Pos - Start);
    end
    else
    begin
      while (Pos <= Len) and (ALine[Pos] <> '<') and (ALine[Pos] <> '&') do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end;
  end;
  AStateOut := State;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyXmlLexer.Create, ['.xml', '.lpi', '.lpk', '.lpg', '.lps',
    '.xsd', '.svg', '.manifest']);
end.
