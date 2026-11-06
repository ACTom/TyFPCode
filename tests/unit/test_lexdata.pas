unit test_lexdata;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexyaml, tyfpcode.core.lexsql, test_lexer;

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

initialization
  RegisterTest(TDataLexerTests);
end.
