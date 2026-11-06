unit test_lexweb;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexcss, test_lexer;

type
  TWebLexerTests = class(TTestCase)
  private
    function Lex(const AFile: string; const ALine: UnicodeString;
      AStateIn: Integer; out AStateOut: Integer): TTyTokens;
  published
    procedure CssAndTycssShareTheLexer;
    procedure ASelectorLineAndADeclarationLine;
    procedure TycssFunctionsNameVariables;
    procedure ACssCommentCarriesOverLines;
    procedure AtRulesAndImportant;
  end;

implementation

function TWebLexerTests.Lex(const AFile: string; const ALine: UnicodeString;
  AStateIn: Integer; out AStateOut: Integer): TTyTokens;
var
  Lexer: TTyLineLexer;
begin
  Lexer := LineLexerForFile(AFile);
  AssertNotNull(AFile + ' has a lexer', Lexer);
  Result := Lexer.Tokenize(ALine, AStateIn, AStateOut);
  AssertTiles(Self, ALine, Result);
end;

procedure TWebLexerTests.CssAndTycssShareTheLexer;
begin
  AssertNotNull('a .tycss file has a lexer', LineLexerForFile('a.tycss'));
  AssertEquals('TyControls themes are CSS', 'CSS',
    LineLexerForFile('a.tycss').Name);
  AssertEquals('the extension matches in any case', 'CSS',
    LineLexerForFile('a.CSS').Name);
end;

procedure TWebLexerTests.ASelectorLineAndADeclarationLine;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.css', 'a.b:hover {', 0, State);
  AssertTrue('a selector is a tag', KindAt(Tokens, 1) = tkTag);
  AssertTrue('the block is open', State <> 0);
  Tokens := Lex('a.css', '  color: #fff; --x: 1px;', State, After);
  AssertTrue('a property is a key', KindAt(Tokens, 3) = tkKey);
  AssertTrue('a hex colour is a number', KindAt(Tokens, 10) = tkNumber);
  AssertTrue('a custom property is a variable', KindAt(Tokens, 16) = tkVariable);
  AssertTrue('a length is a number', KindAt(Tokens, 21) = tkNumber);
  AssertEquals('with its unit', '1px', TokenText('  color: #fff; --x: 1px;',
    Tokens, 21));
  AssertEquals('the block stays open', State, After);
end;

procedure TWebLexerTests.TycssFunctionsNameVariables;
var
  State, After: Integer;
  Tokens: TTyTokens;
const
  Line = '  --surface-hover: lighten(--surface, 8%);';
begin
  Lex('a.tycss', ':root {', 0, State);
  Tokens := Lex('a.tycss', Line, State, After);
  AssertTrue('the declared token is a variable', KindAt(Tokens, 3) = tkVariable);
  AssertTrue('the token it reads is a variable', KindAt(Tokens, 28) = tkVariable);
  AssertTrue('a percentage is a number', KindAt(Tokens, 39) = tkNumber);
  AssertEquals('with its sign', '8%', TokenText(Line, Tokens, 39));
end;

procedure TWebLexerTests.ACssCommentCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.css', '/* a', 0, State);
  AssertTrue('an open comment carries over', State <> 0);
  Tokens := Lex('a.css', 'b */ p {', State, After);
  AssertEquals('the comment ends at its close', 'b */',
    TokenText('b */ p {', Tokens, 1));
  AssertTrue('a selector follows', KindAt(Tokens, 6) = tkTag);
end;

procedure TWebLexerTests.AtRulesAndImportant;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.css', '@media (max-width: 600px) {', 0, State);
  AssertTrue('an at-rule is a keyword', KindAt(Tokens, 1) = tkKeyword);
  Lex('a.css', 'p {', 0, State);
  Tokens := Lex('a.css', 'color: red !important;', State, After);
  AssertTrue('!important is a keyword', KindAt(Tokens, 12) = tkKeyword);
end;

initialization
  RegisterTest(TWebLexerTests);
end.
