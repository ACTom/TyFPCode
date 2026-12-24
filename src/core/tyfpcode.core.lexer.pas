unit tyfpcode.core.lexer;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

type
  TTyTokenKind = (tkText, tkKeyword, tkIdentifier, tkNumber, tkString, tkComment,
    tkDirective, tkSymbol, tkTag, tkAttribute, tkKey, tkHeading, tkEmphasis,
    tkLink, tkCode, tkVariable, tkInserted, tkDeleted);

  TTyToken = record
    Kind: TTyTokenKind;
    Start: Integer;
    Length: Integer;
  end;

  TTyTokens = array of TTyToken;

  TTyLineLexer = class
  public
    function Name: string; virtual; abstract;
    function LineComment: UnicodeString; virtual;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; virtual; abstract;
  end;

  TTyTokenBuilder = record
    Tokens: TTyTokens;
    Count: Integer;
    procedure Add(AKind: TTyTokenKind; AStart, ALength: Integer);
    procedure AddLexed(ALexer: TTyLineLexer; const ALine: UnicodeString;
      AFrom, ALength, AStateIn: Integer; out AStateOut: Integer);
    function Done: TTyTokens;
  end;

procedure RegisterLineLexer(ALexer: TTyLineLexer;
  const AExtensions: array of string);
function LineLexerForFile(const APath: string): TTyLineLexer;

function IsAsciiLetter(AChar: WideChar): Boolean;
function IsAsciiDigit(AChar: WideChar): Boolean;
function IsAsciiHexDigit(AChar: WideChar): Boolean;
function IsIdentifierStart(AChar: WideChar): Boolean;
function IsIdentifierPart(AChar: WideChar): Boolean;
function IsBlank(AChar: WideChar): Boolean;

implementation

var
  Lexers: TList = nil;
  Extensions: TStringList = nil;

function TTyLineLexer.LineComment: UnicodeString;
begin
  Result := '';
end;

procedure TTyTokenBuilder.Add(AKind: TTyTokenKind; AStart, ALength: Integer);
begin
  if ALength <= 0 then
    Exit;
  if (Count > 0) and (Tokens[Count - 1].Kind = AKind) and
    (Tokens[Count - 1].Start + Tokens[Count - 1].Length = AStart) then
  begin
    Inc(Tokens[Count - 1].Length, ALength);
    Exit;
  end;
  if Count = Length(Tokens) then
    SetLength(Tokens, Count * 2 + 8);
  Tokens[Count].Kind := AKind;
  Tokens[Count].Start := AStart;
  Tokens[Count].Length := ALength;
  Inc(Count);
end;

function TTyTokenBuilder.Done: TTyTokens;
begin
  SetLength(Tokens, Count);
  Result := Tokens;
end;

procedure TTyTokenBuilder.AddLexed(ALexer: TTyLineLexer;
  const ALine: UnicodeString; AFrom, ALength, AStateIn: Integer;
  out AStateOut: Integer);
var
  Slice: TTyTokens;
  Index: Integer;
begin
  AStateOut := AStateIn;
  if ALength <= 0 then
    Exit;
  Slice := ALexer.Tokenize(Copy(ALine, AFrom, ALength), AStateIn, AStateOut);
  for Index := 0 to High(Slice) do
    Add(Slice[Index].Kind, Slice[Index].Start + AFrom - 1, Slice[Index].Length);
end;

procedure RegisterLineLexer(ALexer: TTyLineLexer;
  const AExtensions: array of string);
var
  Extension: string;
begin
  if not Assigned(Lexers) then
  begin
    Lexers := TList.Create;
    Extensions := TStringList.Create;
    Extensions.CaseSensitive := False;
  end;
  Lexers.Add(ALexer);
  for Extension in AExtensions do
    Extensions.AddObject(LowerCase(Extension), ALexer);
end;

function LineLexerForFile(const APath: string): TTyLineLexer;
var
  Index: Integer;
begin
  Result := nil;
  if not Assigned(Extensions) then
    Exit;
  Index := Extensions.IndexOf(LowerCase(ExtractFileExt(APath)));
  if Index >= 0 then
    Result := TTyLineLexer(Extensions.Objects[Index]);
end;

function IsAsciiLetter(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z'));
end;

function IsAsciiDigit(AChar: WideChar): Boolean;
begin
  Result := (AChar >= '0') and (AChar <= '9');
end;

function IsAsciiHexDigit(AChar: WideChar): Boolean;
begin
  Result := IsAsciiDigit(AChar) or ((AChar >= 'a') and (AChar <= 'f')) or
    ((AChar >= 'A') and (AChar <= 'F'));
end;

function IsIdentifierStart(AChar: WideChar): Boolean;
begin
  Result := IsAsciiLetter(AChar) or (AChar = '_');
end;

function IsIdentifierPart(AChar: WideChar): Boolean;
begin
  Result := IsIdentifierStart(AChar) or IsAsciiDigit(AChar);
end;

function IsBlank(AChar: WideChar): Boolean;
begin
  Result := (AChar = ' ') or (AChar = #9);
end;

procedure FreeLexers;
var
  Index: Integer;
begin
  if not Assigned(Lexers) then
    Exit;
  for Index := 0 to Lexers.Count - 1 do
    TTyLineLexer(Lexers[Index]).Free;
  FreeAndNil(Lexers);
  FreeAndNil(Extensions);
end;

finalization
  FreeLexers;
end.
