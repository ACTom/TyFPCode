unit test_lexweb;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexcss, tyfpcode.core.lexjs, tyfpcode.core.lexhtml, test_lexer;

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
    procedure TheScriptFormatsHaveTheirLexers;
    procedure DivisionIsNotARegex;
    procedure ARegexIsOneString;
    procedure ATemplateLiteralCarriesOverLines;
    procedure AScriptBlockCommentCarriesOverLines;
    procedure HtmlTagsAttributesAndEntities;
    procedure StyleContentIsCss;
    procedure ScriptEndsAtItsClosingTagEvenInAString;
    procedure AnEmbeddedCommentCarriesOverLines;
    procedure AnHtmlCommentCarriesOverLines;
    procedure AnAttributeValueCarriesOverLines;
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

procedure TWebLexerTests.TheScriptFormatsHaveTheirLexers;
const
  ScriptExtensions: array[0..2] of string = ('.js', '.mjs', '.cjs');
  TypedExtensions: array[0..2] of string = ('.ts', '.mts', '.cts');
var
  Index, State: Integer;
begin
  for Index := 0 to High(ScriptExtensions) do
  begin
    AssertNotNull(ScriptExtensions[Index] + ' has a lexer',
      LineLexerForFile('a' + ScriptExtensions[Index]));
    AssertEquals(ScriptExtensions[Index] + ' is JavaScript', 'JavaScript',
      LineLexerForFile('a' + ScriptExtensions[Index]).Name);
    AssertNotNull(TypedExtensions[Index] + ' has a lexer',
      LineLexerForFile('a' + TypedExtensions[Index]));
    AssertEquals(TypedExtensions[Index] + ' is TypeScript', 'TypeScript',
      LineLexerForFile('a' + TypedExtensions[Index]).Name);
  end;
  AssertTrue('interface is a TypeScript keyword',
    KindAt(Lex('a.ts', 'interface I {}', 0, State), 1) = tkKeyword);
  AssertTrue('and a plain name in JavaScript',
    KindAt(Lex('a.js', 'interface = 1', 0, State), 1) = tkIdentifier);
end;

procedure TWebLexerTests.DivisionIsNotARegex;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.js', 'a / b / c', 0, State);
  AssertTrue('the first slash divides', KindAt(Tokens, 3) = tkSymbol);
  AssertTrue('and so does the second', KindAt(Tokens, 7) = tkSymbol);
end;

procedure TWebLexerTests.ARegexIsOneString;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.js', 'x = /a+b/g;', 0, State);
  AssertEquals('the regex and its flags are one string', '/a+b/g',
    TokenText('x = /a+b/g;', Tokens, 5));
  AssertTrue('coloured as a string', KindAt(Tokens, 5) = tkString);
end;

procedure TWebLexerTests.ATemplateLiteralCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.js', 's = `a ${b} ', 0, State);
  AssertTrue('an open template carries over', State <> 0);
  Tokens := Lex('a.js', 'c` + 1', State, After);
  AssertEquals('the template ends at its backtick', 'c`',
    TokenText('c` + 1', Tokens, 1));
  AssertTrue('as a string', KindAt(Tokens, 1) = tkString);
  AssertTrue('code follows', KindAt(Tokens, 6) = tkNumber);
  AssertEquals('and the line ends in code', 0, After);
end;

procedure TWebLexerTests.AScriptBlockCommentCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.js', 'x = 1; /* a', 0, State);
  AssertTrue('an open comment carries over', State <> 0);
  Tokens := Lex('a.js', 'b */ return', State, After);
  AssertEquals('the comment ends at its close', 'b */',
    TokenText('b */ return', Tokens, 1));
  AssertTrue('a keyword follows', KindAt(Tokens, 6) = tkKeyword);
  AssertEquals('back to code', 0, After);
end;

procedure TWebLexerTests.HtmlTagsAttributesAndEntities;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  AssertEquals('.htm is HTML', 'HTML', LineLexerForFile('a.htm').Name);
  Tokens := Lex('a.html', '<a href="x">T&amp;C</a>', 0, State);
  AssertTrue('the tag', KindAt(Tokens, 1) = tkTag);
  AssertTrue('an attribute', KindAt(Tokens, 4) = tkAttribute);
  AssertTrue('its value', KindAt(Tokens, 9) = tkString);
  AssertTrue('an entity', KindAt(Tokens, 14) = tkVariable);
  AssertTrue('the closing tag', KindAt(Tokens, 20) = tkTag);
  AssertEquals('and the line ends in text', 0, State);
end;

procedure TWebLexerTests.StyleContentIsCss;
var
  State: Integer;
  Tokens: TTyTokens;
const
  Line = '<style>p { color: red }</style> x';
begin
  Tokens := Lex('a.html', Line, 0, State);
  AssertTrue('the selector inside is CSS', KindAt(Tokens, 8) = tkTag);
  AssertTrue('and so is the property', KindAt(Tokens, 12) = tkKey);
  AssertTrue('the closing tag is a tag', KindAt(Tokens, 24) = tkTag);
  AssertTrue('text follows it', KindAt(Tokens, 33) = tkText);
  AssertEquals('back to text', 0, State);
end;

procedure TWebLexerTests.ScriptEndsAtItsClosingTagEvenInAString;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.html', '<script>s = "</script>";', 0, State);
  AssertTrue('the closing tag ends the script, string or not',
    KindAt(Tokens, 14) = tkTag);
  Tokens := Lex('a.html', '<script>s = "</div>";</script>', 0, State);
  AssertTrue('other markup in a script string stays script',
    KindAt(Tokens, 14) = tkString);
  AssertEquals('the script closes', 0, State);
end;

procedure TWebLexerTests.AnEmbeddedCommentCarriesOverLines;
var
  First, Second, Third: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.html', '<style>/* a', 0, First);
  AssertTrue('an open CSS comment carries over', First <> 0);
  Tokens := Lex('a.html', 'b */ p {}', First, Second);
  AssertEquals('the comment ends at its close', 'b */',
    TokenText('b */ p {}', Tokens, 1));
  AssertTrue('CSS follows it', KindAt(Tokens, 6) = tkTag);
  Tokens := Lex('a.html', '</style><p>', Second, Third);
  AssertTrue('the closing tag', KindAt(Tokens, 1) = tkTag);
  AssertEquals('leaves HTML as it was', 0, Third);
end;

procedure TWebLexerTests.AnHtmlCommentCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.html', 'x <!-- a', 0, State);
  AssertTrue('an open comment carries over', State <> 0);
  Tokens := Lex('a.html', 'b --> <p>', State, After);
  AssertEquals('the comment ends at its close', 'b -->',
    TokenText('b --> <p>', Tokens, 1));
  AssertTrue('a tag follows', KindAt(Tokens, 7) = tkTag);
  AssertEquals('back to text', 0, After);
end;

procedure TWebLexerTests.AnAttributeValueCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.html', '<div class="a', 0, State);
  AssertTrue('an open value carries over', State <> 0);
  Tokens := Lex('a.html', 'b" id=x>text', State, After);
  AssertEquals('the value ends at its quote', 'b"',
    TokenText('b" id=x>text', Tokens, 1));
  AssertTrue('as a string', KindAt(Tokens, 1) = tkString);
  AssertTrue('the next attribute', KindAt(Tokens, 4) = tkAttribute);
  AssertTrue('text after the tag', KindAt(Tokens, 9) = tkText);
  AssertEquals('the tag is closed', 0, After);
end;

initialization
  RegisterTest(TWebLexerTests);
end.
