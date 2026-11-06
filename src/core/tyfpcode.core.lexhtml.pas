unit tyfpcode.core.lexhtml;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyHtmlLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

uses
  tyfpcode.core.lexcss, tyfpcode.core.lexjs;

const
  HtmlModeText = 0;
  HtmlModeComment = 1;
  HtmlModeTag = 2;
  HtmlModeStyleTag = 3;
  HtmlModeScriptTag = 4;
  HtmlModeStyle = 5;
  HtmlModeScript = 6;
  HtmlModeMask = 15;
  HtmlInnerShift = 4;
  HtmlQuoteNone = 0;
  HtmlQuoteDouble = 1;
  HtmlQuoteSingle = 2;

function TTyHtmlLexer.Name: string;
begin
  Result := 'HTML';
end;

function IsHtmlNamePart(AChar: WideChar): Boolean;
begin
  Result := IsIdentifierPart(AChar) or (AChar = '-') or (AChar = ':') or
    (AChar = '.');
end;

function FindClosingTag(const ALine: UnicodeString; AFrom: Integer;
  const AName: UnicodeString): Integer;
var
  Lower: UnicodeString;
  Found: Integer;
begin
  Lower := LowerCase(Copy(ALine, AFrom, MaxInt));
  Found := System.Pos('</' + AName, Lower);
  if Found = 0 then
    Result := 0
  else
    Result := AFrom + Found - 1;
end;

function TTyHtmlLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, Mode, Inner, InnerOut, Closing, Probe: Integer;
  Word: UnicodeString;
  Embedded: TTyLineLexer;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  procedure ReadComment;
  begin
    Start := Pos;
    while (Pos <= Len) and not ((ALine[Pos] = '-') and (At(Pos + 1) = '-') and
      (At(Pos + 2) = '>')) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos, 3);
      Mode := HtmlModeText;
    end;
    Builder.Add(tkComment, Start, Pos - Start);
  end;

  procedure ReadEmbedded;
  var
    Name, Sample: UnicodeString;
  begin
    if Mode = HtmlModeStyle then
    begin
      Name := 'style';
      Sample := 'x.css';
    end
    else
    begin
      Name := 'script';
      Sample := 'x.js';
    end;
    Closing := FindClosingTag(ALine, Pos, Name);
    if Closing = 0 then
      Closing := Len + 1;
    Embedded := LineLexerForFile(UTF8Encode(Sample));
    if Assigned(Embedded) then
      Builder.AddLexed(Embedded, ALine, Pos, Closing - Pos, Inner, InnerOut)
    else
    begin
      Builder.Add(tkText, Pos, Closing - Pos);
      InnerOut := Inner;
    end;
    Inner := InnerOut;
    Pos := Closing;
    if Pos <= Len then
    begin
      Mode := HtmlModeText;
      Inner := 0;
    end;
  end;

  procedure ReadQuotedValue(AQuote: WideChar; AFrom: Integer);
  begin
    Start := Pos;
    Pos := AFrom;
    while (Pos <= Len) and (ALine[Pos] <> AQuote) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos);
      Inner := HtmlQuoteNone;
    end
    else if AQuote = '"' then
      Inner := HtmlQuoteDouble
    else
      Inner := HtmlQuoteSingle;
    Builder.Add(tkString, Start, Pos - Start);
  end;

  procedure ReadInTag;
  begin
    case Inner of
      HtmlQuoteDouble: ReadQuotedValue('"', Pos);
      HtmlQuoteSingle: ReadQuotedValue('''', Pos);
    end;
    if Inner <> HtmlQuoteNone then
      Exit;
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
        Builder.Add(tkTag, Start, Pos - Start);
        case Mode of
          HtmlModeStyleTag: Mode := HtmlModeStyle;
          HtmlModeScriptTag: Mode := HtmlModeScript;
        else
          Mode := HtmlModeText;
        end;
        Inner := 0;
        Exit;
      end
      else if (ALine[Pos] = '"') or (ALine[Pos] = '''') then
        ReadQuotedValue(ALine[Pos], Pos + 1)
      else if ALine[Pos] = '=' then
      begin
        Inc(Pos);
        Builder.Add(tkSymbol, Start, 1);
        if not IsBlank(At(Pos)) and (At(Pos) <> '"') and (At(Pos) <> '''') and
          (At(Pos) <> '>') and (Pos <= Len) then
        begin
          Start := Pos;
          while (Pos <= Len) and not IsBlank(ALine[Pos]) and (ALine[Pos] <> '>') do
            Inc(Pos);
          Builder.Add(tkString, Start, Pos - Start);
        end;
      end
      else if IsHtmlNamePart(ALine[Pos]) then
      begin
        while IsHtmlNamePart(At(Pos)) do
          Inc(Pos);
        Builder.Add(tkAttribute, Start, Pos - Start);
      end
      else
      begin
        Inc(Pos);
        Builder.Add(tkSymbol, Start, 1);
      end;
    end;
  end;

  procedure ReadTagStart;
  var
    Closing: Boolean;
  begin
    Start := Pos;
    Inc(Pos);
    Closing := At(Pos) = '/';
    if Closing then
      Inc(Pos);
    Probe := Pos;
    while IsHtmlNamePart(At(Pos)) do
      Inc(Pos);
    Word := LowerCase(Copy(ALine, Probe, Pos - Probe));
    Builder.Add(tkTag, Start, Pos - Start);
    if not Closing and (Word = 'style') then
      Mode := HtmlModeStyleTag
    else if not Closing and (Word = 'script') then
      Mode := HtmlModeScriptTag
    else
      Mode := HtmlModeTag;
    Inner := HtmlQuoteNone;
    ReadInTag;
  end;

  procedure ReadEntity;
  begin
    Start := Pos;
    Probe := Pos + 1;
    if At(Probe) = '#' then
      Inc(Probe);
    while IsAsciiLetter(At(Probe)) or IsAsciiDigit(At(Probe)) do
      Inc(Probe);
    if (At(Probe) = ';') and (Probe > Pos + 1) then
    begin
      Pos := Probe + 1;
      Builder.Add(tkVariable, Start, Pos - Start);
    end
    else
    begin
      Inc(Pos);
      Builder.Add(tkText, Start, 1);
    end;
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  Mode := AStateIn and HtmlModeMask;
  Inner := AStateIn shr HtmlInnerShift;
  case Mode of
    HtmlModeComment: ReadComment;
    HtmlModeTag, HtmlModeStyleTag, HtmlModeScriptTag: ReadInTag;
  end;
  while Pos <= Len do
  begin
    Start := Pos;
    if (Mode = HtmlModeStyle) or (Mode = HtmlModeScript) then
      ReadEmbedded
    else if (ALine[Pos] = '<') and (At(Pos + 1) = '!') and (At(Pos + 2) = '-') and
      (At(Pos + 3) = '-') then
    begin
      Mode := HtmlModeComment;
      ReadComment;
    end
    else if (ALine[Pos] = '<') and (At(Pos + 1) = '!') then
    begin
      while (Pos <= Len) and (ALine[Pos] <> '>') do
        Inc(Pos);
      if Pos <= Len then
        Inc(Pos);
      Builder.Add(tkDirective, Start, Pos - Start);
    end
    else if (ALine[Pos] = '<') and (IsAsciiLetter(At(Pos + 1)) or
      ((At(Pos + 1) = '/') and IsAsciiLetter(At(Pos + 2)))) then
      ReadTagStart
    else if ALine[Pos] = '&' then
      ReadEntity
    else
    begin
      while (Pos <= Len) and (ALine[Pos] <> '<') and (ALine[Pos] <> '&') do
        Inc(Pos);
      if Pos = Start then
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end;
  end;
  if (Mode = HtmlModeText) or (Mode = HtmlModeComment) then
    Inner := 0;
  AStateOut := Mode or (Inner shl HtmlInnerShift);
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyHtmlLexer.Create, ['.html', '.htm', '.xhtml']);
end.
