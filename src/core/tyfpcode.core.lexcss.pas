unit tyfpcode.core.lexcss;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyCssLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  CssModeNormal = 0;
  CssModeValue = 1;
  CssModeMask = 3;
  CssInComment = 4;
  CssDepthShift = 3;
  CssDepthLimit = 255;

function TTyCssLexer.Name: string;
begin
  Result := 'CSS';
end;

function IsCssNamePart(AChar: WideChar): Boolean;
begin
  Result := IsIdentifierPart(AChar) or (AChar = '-');
end;

function TTyCssLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, Depth, Mode: Integer;
  InComment, Decided, SelectorHere, Prelude: Boolean;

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
    while (Pos <= Len) and not ((ALine[Pos] = '*') and (At(Pos + 1) = '/')) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos, 2);
      InComment := False;
    end;
    Builder.Add(tkComment, Start, Pos - Start);
  end;

  function OpensABlockFirst: Boolean;
  var
    Probe: Integer;
  begin
    Probe := Pos;
    while Probe <= Len do
    begin
      case ALine[Probe] of
        '{': Exit(True);
        ';', '}': Exit(False);
      end;
      Inc(Probe);
    end;
    Result := False;
  end;

  function StartsANumber: Boolean;
  begin
    Result := IsAsciiDigit(ALine[Pos]) or
      ((ALine[Pos] = '.') and IsAsciiDigit(At(Pos + 1))) or
      (((ALine[Pos] = '-') or (ALine[Pos] = '+')) and
      (IsAsciiDigit(At(Pos + 1)) or ((At(Pos + 1) = '.') and
      IsAsciiDigit(At(Pos + 2)))));
  end;

  procedure ReadNumber;
  begin
    Start := Pos;
    Inc(Pos);
    while IsAsciiDigit(At(Pos)) or (At(Pos) = '.') do
      Inc(Pos);
    if At(Pos) = '%' then
      Inc(Pos)
    else
      while IsAsciiLetter(At(Pos)) do
        Inc(Pos);
    Builder.Add(tkNumber, Start, Pos - Start);
  end;

  procedure ReadString;
  var
    Quote: WideChar;
  begin
    Start := Pos;
    Quote := ALine[Pos];
    Inc(Pos);
    while (Pos <= Len) and (ALine[Pos] <> Quote) do
    begin
      if ALine[Pos] = '\' then
        Inc(Pos);
      Inc(Pos);
    end;
    if Pos <= Len then
      Inc(Pos);
    if Pos > Len + 1 then
      Pos := Len + 1;
    Builder.Add(tkString, Start, Pos - Start);
  end;

  procedure ReadName(AKind: TTyTokenKind);
  begin
    Start := Pos;
    Inc(Pos);
    while IsCssNamePart(At(Pos)) do
      Inc(Pos);
    Builder.Add(AKind, Start, Pos - Start);
  end;

  procedure EndStatement;
  begin
    Mode := CssModeNormal;
    Decided := False;
    Prelude := False;
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  Mode := AStateIn and CssModeMask;
  InComment := (AStateIn and CssInComment) <> 0;
  Depth := AStateIn shr CssDepthShift;
  Decided := False;
  SelectorHere := False;
  Prelude := False;
  if InComment then
    ReadComment;
  while Pos <= Len do
  begin
    Start := Pos;
    if IsBlank(ALine[Pos]) then
    begin
      while IsBlank(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end
    else if (ALine[Pos] = '/') and (At(Pos + 1) = '*') then
    begin
      InComment := True;
      ReadComment;
    end
    else if ALine[Pos] = '{' then
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
      if Depth < CssDepthLimit then
        Inc(Depth);
      EndStatement;
    end
    else if ALine[Pos] = '}' then
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
      if Depth > 0 then
        Dec(Depth);
      EndStatement;
    end
    else if ALine[Pos] = ';' then
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
      EndStatement;
    end
    else if (ALine[Pos] = '''') or (ALine[Pos] = '"') then
      ReadString
    else if (ALine[Pos] = '@') and IsCssNamePart(At(Pos + 1)) then
    begin
      ReadName(tkKeyword);
      Prelude := True;
      Decided := True;
      SelectorHere := False;
    end
    else if (ALine[Pos] = '-') and (At(Pos + 1) = '-') then
    begin
      ReadName(tkVariable);
      Decided := True;
      SelectorHere := False;
    end
    else if (Mode = CssModeValue) or Prelude then
    begin
      if StartsANumber then
        ReadNumber
      else if (ALine[Pos] = '#') and IsAsciiHexDigit(At(Pos + 1)) then
      begin
        Inc(Pos);
        while IsAsciiHexDigit(At(Pos)) do
          Inc(Pos);
        Builder.Add(tkNumber, Start, Pos - Start);
      end
      else if (ALine[Pos] = '!') and IsAsciiLetter(At(Pos + 1)) then
        ReadName(tkKeyword)
      else if IsIdentifierStart(ALine[Pos]) or (ALine[Pos] = '-') then
        ReadName(tkIdentifier)
      else
      begin
        Inc(Pos);
        Builder.Add(tkSymbol, Start, 1);
      end;
    end
    else
    begin
      if not Decided then
      begin
        SelectorHere := (Depth = 0) or OpensABlockFirst;
        Decided := True;
      end;
      if SelectorHere then
      begin
        if IsCssNamePart(ALine[Pos]) or (ALine[Pos] = '.') or
          (ALine[Pos] = '#') or (ALine[Pos] = ':') or (ALine[Pos] = '*') or
          (ALine[Pos] = '&') then
        begin
          Inc(Pos);
          while IsCssNamePart(At(Pos)) or (At(Pos) = '.') or (At(Pos) = '#') or
            (At(Pos) = ':') or (At(Pos) = '*') or (At(Pos) = '&') do
            Inc(Pos);
          Builder.Add(tkTag, Start, Pos - Start);
        end
        else
        begin
          Inc(Pos);
          Builder.Add(tkSymbol, Start, 1);
        end;
      end
      else if ALine[Pos] = ':' then
      begin
        Inc(Pos);
        Builder.Add(tkSymbol, Start, 1);
        Mode := CssModeValue;
      end
      else if IsIdentifierStart(ALine[Pos]) or (ALine[Pos] = '-') then
        ReadName(tkKey)
      else
      begin
        Inc(Pos);
        Builder.Add(tkSymbol, Start, 1);
      end;
    end;
  end;
  AStateOut := Mode or (Ord(InComment) * CssInComment) or
    (Depth shl CssDepthShift);
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyCssLexer.Create, ['.css', '.tycss']);
end.
