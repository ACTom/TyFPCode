unit test_lexer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer;

type
  TLexerRegistryTests = class(TTestCase)
  published
    procedure LexersAreChosenByExtension;
    procedure TheStartStateIsZero;
  end;

procedure AssertTiles(ACase: TTestCase; const ALine: UnicodeString;
  const ATokens: TTyTokens);
function KindAt(const ATokens: TTyTokens; ACharIndex: Integer): TTyTokenKind;
function TokenText(const ALine: UnicodeString; const ATokens: TTyTokens;
  ACharIndex: Integer): UnicodeString;

implementation

uses
  tyfpcode.core.lexpascal;

procedure AssertTiles(ACase: TTestCase; const ALine: UnicodeString;
  const ATokens: TTyTokens);
var
  Index, Next: Integer;
begin
  Next := 1;
  for Index := 0 to High(ATokens) do
  begin
    ACase.AssertEquals('token ' + IntToStr(Index) + ' starts where the last ended in "' +
      UTF8Encode(ALine) + '"', Next, ATokens[Index].Start);
    ACase.AssertTrue('token ' + IntToStr(Index) + ' is not empty',
      ATokens[Index].Length > 0);
    Next := ATokens[Index].Start + ATokens[Index].Length;
  end;
  ACase.AssertEquals('the tokens end where the line ends in "' +
    UTF8Encode(ALine) + '"', Length(ALine) + 1, Next);
end;

function TokenIndexAt(const ATokens: TTyTokens; ACharIndex: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(ATokens) do
    if (ACharIndex >= ATokens[Index].Start) and
      (ACharIndex < ATokens[Index].Start + ATokens[Index].Length) then
      Exit(Index);
  Result := -1;
end;

function KindAt(const ATokens: TTyTokens; ACharIndex: Integer): TTyTokenKind;
var
  Index: Integer;
begin
  Index := TokenIndexAt(ATokens, ACharIndex);
  if Index < 0 then
    raise Exception.CreateFmt('No token covers character %d', [ACharIndex]);
  Result := ATokens[Index].Kind;
end;

function TokenText(const ALine: UnicodeString; const ATokens: TTyTokens;
  ACharIndex: Integer): UnicodeString;
var
  Index: Integer;
begin
  Index := TokenIndexAt(ATokens, ACharIndex);
  if Index < 0 then
    Exit('');
  Result := Copy(ALine, ATokens[Index].Start, ATokens[Index].Length);
end;

procedure TLexerRegistryTests.LexersAreChosenByExtension;
begin
  AssertNotNull('a .PAS file has a lexer', LineLexerForFile('C:\work\Unit1.PAS'));
  AssertEquals('it is the Pascal lexer', 'Pascal',
    LineLexerForFile('C:\work\Unit1.PAS').Name);
  AssertNull('a .txt file has none', LineLexerForFile('C:\work\notes.txt'));
  AssertNull('a file without an extension has none',
    LineLexerForFile('C:\work\Makefile'));
end;

procedure TLexerRegistryTests.TheStartStateIsZero;
var
  StateOut: Integer;
begin
  LineLexerForFile('a.pas').Tokenize('begin', 0, StateOut);
  AssertEquals('plain code leaves the start state', 0, StateOut);
end;

initialization
  RegisterTest(TLexerRegistryTests);
end.
