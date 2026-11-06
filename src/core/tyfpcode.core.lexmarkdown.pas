unit tyfpcode.core.lexmarkdown;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyMarkdownLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  MarkdownStateText = 0;
  MarkdownStateBacktickFence = 1;
  MarkdownStateTildeFence = 2;

function TTyMarkdownLexer.Name: string;
begin
  Result := 'Markdown';
end;

function TTyMarkdownLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, Indent, Hashes, Close, Target: Integer;
  Trimmed: UnicodeString;
  Marker: UnicodeString;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  function FindFrom(AFrom: Integer; const AText: UnicodeString): Integer;
  begin
    Result := AFrom;
    while Result <= Len - Length(AText) + 1 do
    begin
      if Copy(ALine, Result, Length(AText)) = AText then
        Exit;
      Inc(Result);
    end;
    Result := 0;
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  AStateOut := AStateIn;
  Trimmed := TrimLeft(ALine);
  Indent := Len - Length(Trimmed);
  if AStateIn <> MarkdownStateText then
  begin
    if ((AStateIn = MarkdownStateBacktickFence) and (Copy(Trimmed, 1, 3) = '```')) or
      ((AStateIn = MarkdownStateTildeFence) and (Copy(Trimmed, 1, 3) = '~~~')) then
      AStateOut := MarkdownStateText;
    Builder.Add(tkCode, 1, Len);
    Exit(Builder.Done);
  end;
  if Copy(Trimmed, 1, 3) = '```' then
  begin
    AStateOut := MarkdownStateBacktickFence;
    Builder.Add(tkCode, 1, Len);
    Exit(Builder.Done);
  end;
  if Copy(Trimmed, 1, 3) = '~~~' then
  begin
    AStateOut := MarkdownStateTildeFence;
    Builder.Add(tkCode, 1, Len);
    Exit(Builder.Done);
  end;
  Hashes := 0;
  while (Hashes < Length(Trimmed)) and (Trimmed[Hashes + 1] = '#') do
    Inc(Hashes);
  if (Hashes >= 1) and (Hashes <= 6) and
    ((Hashes = Length(Trimmed)) or (Trimmed[Hashes + 1] = ' ')) then
  begin
    Builder.Add(tkHeading, 1, Len);
    Exit(Builder.Done);
  end;
  if (Trimmed <> '') and (Trimmed[1] = '>') then
  begin
    Builder.Add(tkComment, 1, Len);
    Exit(Builder.Done);
  end;
  Pos := 1;
  if Indent > 0 then
  begin
    Builder.Add(tkText, 1, Indent);
    Pos := Indent + 1;
  end;
  if ((At(Pos) = '*') or (At(Pos) = '-') or (At(Pos) = '+')) and (At(Pos + 1) = ' ') then
  begin
    Builder.Add(tkSymbol, Pos, 1);
    Inc(Pos);
  end;
  while Pos <= Len do
  begin
    Start := Pos;
    if ALine[Pos] = '`' then
    begin
      Close := FindFrom(Pos + 1, '`');
      if Close > 0 then
      begin
        Pos := Close + 1;
        Builder.Add(tkCode, Start, Pos - Start);
        Continue;
      end;
    end
    else if (ALine[Pos] = '*') or (ALine[Pos] = '_') then
    begin
      if At(Pos + 1) = ALine[Pos] then
        Marker := Copy(ALine, Pos, 2)
      else
        Marker := ALine[Pos];
      Close := FindFrom(Pos + Length(Marker), Marker);
      if (Close > Pos + Length(Marker)) and not IsBlank(At(Pos + Length(Marker))) then
      begin
        Pos := Close + Length(Marker);
        Builder.Add(tkEmphasis, Start, Pos - Start);
        Continue;
      end;
    end
    else if ALine[Pos] = '[' then
    begin
      Close := FindFrom(Pos + 1, ']');
      if (Close > 0) and (At(Close + 1) = '(') then
      begin
        Target := FindFrom(Close + 2, ')');
        if Target > 0 then
        begin
          Pos := Target + 1;
          Builder.Add(tkLink, Start, Pos - Start);
          Continue;
        end;
      end;
    end;
    Inc(Pos);
    Builder.Add(tkText, Start, 1);
  end;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyMarkdownLexer.Create, ['.md', '.markdown']);
end.
