unit tyfpcode.core.lexdiff;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyDiffLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

function TTyDiffLexer.Name: string;
begin
  Result := 'Diff';
end;

const
  DiffInHunk = 1;
  DiffCountLimit = 32767;
  DiffOldShift = 1;
  DiffNewShift = 16;

function StartsWith(const ALine, APrefix: UnicodeString): Boolean;
begin
  Result := Copy(ALine, 1, Length(APrefix)) = APrefix;
end;

function HunkCount(const ALine: UnicodeString; AMarker: WideChar): Integer;
var
  Pos, Value: Integer;
  HasComma: Boolean;
begin
  Result := 0;
  Pos := 1;
  while (Pos <= Length(ALine)) and (ALine[Pos] <> AMarker) do
    Inc(Pos);
  Inc(Pos);
  while (Pos <= Length(ALine)) and IsAsciiDigit(ALine[Pos]) do
    Inc(Pos);
  HasComma := (Pos <= Length(ALine)) and (ALine[Pos] = ',');
  if not HasComma then
    Exit(1);
  Inc(Pos);
  Value := 0;
  while (Pos <= Length(ALine)) and IsAsciiDigit(ALine[Pos]) do
  begin
    if Value < DiffCountLimit then
      Value := Value * 10 + Ord(ALine[Pos]) - Ord('0');
    Inc(Pos);
  end;
  if Value > DiffCountLimit then
    Value := DiffCountLimit;
  Result := Value;
end;

function TTyDiffLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Kind: TTyTokenKind;
  OldLeft, NewLeft: Integer;
  First: WideChar;
begin
  Builder := Default(TTyTokenBuilder);
  AStateOut := 0;
  if (AStateIn and DiffInHunk) <> 0 then
  begin
    OldLeft := (AStateIn shr DiffOldShift) and DiffCountLimit;
    NewLeft := (AStateIn shr DiffNewShift) and DiffCountLimit;
    if ALine = '' then
      First := ' '
    else
      First := ALine[1];
    if CharInSet(First, [' ', '-', '+', '\']) then
    begin
      case First of
        '-':
          begin
            Kind := tkDeleted;
            if OldLeft > 0 then
              Dec(OldLeft);
          end;
        '+':
          begin
            Kind := tkInserted;
            if NewLeft > 0 then
              Dec(NewLeft);
          end;
        ' ':
          begin
            Kind := tkText;
            if OldLeft > 0 then
              Dec(OldLeft);
            if NewLeft > 0 then
              Dec(NewLeft);
          end;
      else
        Kind := tkText;
      end;
      Builder.Add(Kind, 1, Length(ALine));
      if (OldLeft > 0) or (NewLeft > 0) or (First = '\') then
        AStateOut := DiffInHunk or (OldLeft shl DiffOldShift) or
          (NewLeft shl DiffNewShift);
      Result := Builder.Done;
      Exit;
    end;
  end;
  if StartsWith(ALine, '@@') then
  begin
    Kind := tkDirective;
    OldLeft := HunkCount(ALine, '-');
    NewLeft := HunkCount(ALine, '+');
    if (OldLeft > 0) or (NewLeft > 0) then
      AStateOut := DiffInHunk or (OldLeft shl DiffOldShift) or
        (NewLeft shl DiffNewShift);
  end
  else if StartsWith(ALine, '+++') or StartsWith(ALine, '---') then
    Kind := tkHeading
  else if StartsWith(ALine, 'diff ') or StartsWith(ALine, 'index ') then
    Kind := tkKeyword
  else if StartsWith(ALine, '+') then
    Kind := tkInserted
  else if StartsWith(ALine, '-') then
    Kind := tkDeleted
  else
    Kind := tkText;
  Builder.Add(Kind, 1, Length(ALine));
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyDiffLexer.Create, ['.diff', '.patch']);
end.
