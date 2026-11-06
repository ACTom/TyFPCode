unit test_lexdata;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexyaml, tyfpcode.core.lexsql, tyfpcode.core.lexc,
  tyfpcode.core.lexdiff, tyfpcode.core.lexini, test_lexer;

type
  TDataLexerTests = class(TTestCase)
  private
    function Lex(const AFile: string; const ALine: UnicodeString;
      AStateIn: Integer; out AStateOut: Integer): TTyTokens;
  published
    procedure YamlKeysCommentsAndAnchors;
    procedure AYamlBlockScalarCarriesOverLines;
    procedure SqlKeywordsAreCaseInsensitive;
    procedure ASqlStringDoublesItsQuote;
    procedure ASqlBlockCommentCarriesOverLines;
    procedure CPreprocessorContinuesAfterABackslash;
    procedure CKeywordsStringsAndComments;
    procedure DiffLinesByTheirFirstCharacter;
    procedure MakefileFpcAndTomlAreIni;
    procedure LinesInsideAHunkAreNeverHeaders;
  end;

implementation

function TDataLexerTests.Lex(const AFile: string; const ALine: UnicodeString;
  AStateIn: Integer; out AStateOut: Integer): TTyTokens;
var
  Lexer: TTyLineLexer;
begin
  Lexer := LineLexerForFile(AFile);
  AssertNotNull(AFile + ' has a lexer', Lexer);
  Result := Lexer.Tokenize(ALine, AStateIn, AStateOut);
  AssertTiles(Self, ALine, Result);
end;

procedure TDataLexerTests.YamlKeysCommentsAndAnchors;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  AssertEquals('.yml is YAML', 'YAML', LineLexerForFile('a.yml').Name);
  Tokens := Lex('a.yaml', 'base: &b # note', 0, State);
  AssertTrue('the key', KindAt(Tokens, 1) = tkKey);
  AssertTrue('an anchor', KindAt(Tokens, 7) = tkVariable);
  AssertTrue('a comment', KindAt(Tokens, 10) = tkComment);
  AssertEquals('nothing carries over', 0, State);
end;

procedure TDataLexerTests.AYamlBlockScalarCarriesOverLines;
var
  First, Second, Third: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.yml', 'run: |', 0, First);
  AssertTrue('a block scalar carries over', First <> 0);
  Tokens := Lex('a.yml', '  echo a: b', First, Second);
  AssertEquals('an indented line inside it is one string', 1, Length(Tokens));
  AssertTrue('a string', Tokens[0].Kind = tkString);
  Tokens := Lex('a.yml', 'next: 1', Second, Third);
  AssertTrue('a line back at the key''s indent is a key again',
    KindAt(Tokens, 1) = tkKey);
  AssertEquals('and the scalar is over', 0, Third);
end;

procedure TDataLexerTests.SqlKeywordsAreCaseInsensitive;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.sql', 'select Name from T where id = :id', 0, State);
  AssertTrue('select is a keyword', KindAt(Tokens, 1) = tkKeyword);
  AssertTrue('from is a keyword', KindAt(Tokens, 13) = tkKeyword);
  AssertTrue('a name is not', KindAt(Tokens, 8) = tkIdentifier);
  AssertTrue('a parameter is a variable', KindAt(Tokens, 31) = tkVariable);
  Tokens := Lex('a.SQL', 'SELECT 1', 0, State);
  AssertTrue('in any case', KindAt(Tokens, 1) = tkKeyword);
end;

procedure TDataLexerTests.ASqlStringDoublesItsQuote;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.sql', 'x = ''it''''s'';', 0, State);
  AssertEquals('a doubled quote stays inside the string', '''it''''s''',
    TokenText('x = ''it''''s'';', Tokens, 5));
end;

procedure TDataLexerTests.ASqlBlockCommentCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.sql', 'select /* a', 0, State);
  AssertTrue('an open comment carries over', State <> 0);
  Tokens := Lex('a.sql', 'b */ from', State, After);
  AssertEquals('the comment ends at its close', 'b */',
    TokenText('b */ from', Tokens, 1));
  AssertTrue('a keyword follows', KindAt(Tokens, 6) = tkKeyword);
  AssertEquals('back to code', 0, After);
end;

procedure TDataLexerTests.CPreprocessorContinuesAfterABackslash;
var
  First, Second: Integer;
  Tokens: TTyTokens;
begin
  AssertEquals('.h is C', 'C/C++', LineLexerForFile('a.h').Name);
  AssertEquals('.hpp is C++', 'C/C++', LineLexerForFile('a.hpp').Name);
  Tokens := Lex('a.h', '#define X(a) \', 0, First);
  AssertTrue('a directive', KindAt(Tokens, 1) = tkDirective);
  AssertTrue('that goes on', First <> 0);
  Tokens := Lex('a.h', '  (a + 1)', First, Second);
  AssertTrue('the next line is still the directive', KindAt(Tokens, 3) = tkDirective);
  AssertEquals('and it ends there', 0, Second);
end;

procedure TDataLexerTests.CKeywordsStringsAndComments;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.c', 'int x = 0x1Fu; /* c', 0, State);
  AssertTrue('a keyword', KindAt(Tokens, 1) = tkKeyword);
  AssertTrue('a number with its suffix', KindAt(Tokens, 9) = tkNumber);
  AssertEquals('all of it', '0x1Fu', TokenText('int x = 0x1Fu; /* c', Tokens, 9));
  AssertTrue('a comment', KindAt(Tokens, 16) = tkComment);
  AssertTrue('that carries over', State <> 0);
  Tokens := Lex('a.c', 's = "a\"b";', 0, State);
  AssertEquals('an escaped quote stays in the string', '"a\"b"',
    TokenText('s = "a\"b";', Tokens, 5));
end;

procedure TDataLexerTests.DiffLinesByTheirFirstCharacter;
var
  State: Integer;
begin
  AssertEquals('.patch is a diff', 'Diff', LineLexerForFile('a.patch').Name);
  AssertTrue('a file header', KindAt(Lex('a.diff', '+++ b/a.pas', 0, State), 1) = tkHeading);
  AssertTrue('a hunk', KindAt(Lex('a.diff', '@@ -1 +1 @@', 0, State), 1) = tkDirective);
  AssertTrue('an added line', KindAt(Lex('a.diff', '+x', 0, State), 1) = tkInserted);
  AssertTrue('a removed line', KindAt(Lex('a.diff', '-y', 0, State), 1) = tkDeleted);
  AssertTrue('a context line', KindAt(Lex('a.diff', ' z', 0, State), 2) = tkText);
  AssertTrue('the command line', KindAt(Lex('a.diff', 'diff --git a b', 0, State), 1) = tkKeyword);
end;

procedure TDataLexerTests.MakefileFpcAndTomlAreIni;
begin
  AssertEquals('Makefile.fpc is INI', 'INI', LineLexerForFile('Makefile.fpc').Name);
  AssertEquals('TOML is INI', 'INI', LineLexerForFile('a.toml').Name);
end;

procedure TDataLexerTests.LinesInsideAHunkAreNeverHeaders;
var
  Hunk, First, Second, Third: Integer;
begin
  Lex('a.diff', '@@ -1,2 +1,1 @@', 0, Hunk);
  AssertTrue('a hunk carries over', Hunk <> 0);
  AssertTrue('a removed SQL comment is a removal',
    KindAt(Lex('a.diff', '--- old comment', Hunk, First), 1) = tkDeleted);
  AssertTrue('so is a removed YAML marker',
    KindAt(Lex('a.diff', '----', First, Second), 1) = tkDeleted);
  AssertTrue('an added line', KindAt(Lex('a.diff', '+++x', Second, Third), 1) =
    tkInserted);
  AssertEquals('the hunk ends with its counts', 0, Third);
  AssertTrue('after it a file header is a header again',
    KindAt(Lex('a.diff', '--- a/next.pas', Third, First), 1) = tkHeading);
end;

initialization
  RegisterTest(TDataLexerTests);
end.
