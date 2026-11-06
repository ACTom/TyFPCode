unit test_lexcommon;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexjson, tyfpcode.core.lexmarkdown, tyfpcode.core.lexshell,
  tyfpcode.core.lexbatch, tyfpcode.core.lexpowershell, test_lexer;

type
  TCommonLexerTests = class(TTestCase)
  private
    function Lex(const AFile: string; const ALine: UnicodeString;
      AStateIn: Integer; out AStateOut: Integer): TTyTokens;
  published
    procedure TheCommonFormatsHaveTheirLexers;
    procedure AJsonKeyIsNotAValue;
    procedure AJsonBlockCommentCarriesOverLines;
    procedure AMarkdownHeadingAndInlineParts;
    procedure AFencedCodeBlockCarriesOverLines;
    procedure AShellVariableInsideDoubleQuotes;
    procedure ABatchLabelIsAHeading;
    procedure ABatchRemIsAComment;
    procedure APowerShellHereStringCarriesOverLines;
    procedure APowerShellBlockCommentCarriesOverLines;
  end;

implementation

function TCommonLexerTests.Lex(const AFile: string; const ALine: UnicodeString;
  AStateIn: Integer; out AStateOut: Integer): TTyTokens;
var
  Lexer: TTyLineLexer;
begin
  Lexer := LineLexerForFile(AFile);
  AssertNotNull(AFile + ' has a lexer', Lexer);
  Result := Lexer.Tokenize(ALine, AStateIn, AStateOut);
  AssertTiles(Self, ALine, Result);
end;

procedure TCommonLexerTests.TheCommonFormatsHaveTheirLexers;
begin
  AssertEquals('JSON', 'JSON', LineLexerForFile('a.json').Name);
  AssertEquals('Markdown', 'Markdown', LineLexerForFile('README.md').Name);
  AssertEquals('shell', 'Shell', LineLexerForFile('build.sh').Name);
  AssertEquals('batch', 'Batch', LineLexerForFile('build.CMD').Name);
  AssertEquals('PowerShell', 'PowerShell', LineLexerForFile('gate.ps1').Name);
end;

procedure TCommonLexerTests.AJsonKeyIsNotAValue;
const
  Line = '  "name": "tyfpcode", "count": 12, "on": true';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.json', Line, 0, State);
  AssertTrue('a key before a colon is a key', KindAt(Tokens, 3) = tkKey);
  AssertTrue('a value is a string', KindAt(Tokens, 11) = tkString);
  AssertTrue('a number is a number', KindAt(Tokens, 33) = tkNumber);
  AssertTrue('true is a keyword', KindAt(Tokens, 43) = tkKeyword);
end;

procedure TCommonLexerTests.AJsonBlockCommentCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.jsonc', '{ /* open', 0, State);
  AssertTrue('an open block comment carries over', State <> 0);
  Tokens := Lex('a.jsonc', 'still */ "k": 1', State, After);
  AssertTrue('the next line is comment', KindAt(Tokens, 1) = tkComment);
  AssertTrue('a key follows', KindAt(Tokens, 10) = tkKey);
  AssertEquals('the state returns', 0, After);
end;

procedure TCommonLexerTests.AMarkdownHeadingAndInlineParts;
const
  Line = 'See `code` and **bold** at [docs](README.md).';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.md', '## Build and test', 0, State);
  AssertTrue('a hash line is a heading', KindAt(Tokens, 1) = tkHeading);
  Tokens := Lex('a.md', Line, 0, State);
  AssertTrue('backticks are inline code', KindAt(Tokens, 5) = tkCode);
  AssertEquals('the whole span', '`code`', TokenText(Line, Tokens, 5));
  AssertTrue('double stars are emphasis', KindAt(Tokens, 16) = tkEmphasis);
  AssertTrue('a bracketed link is a link', KindAt(Tokens, 28) = tkLink);
  AssertEquals('text and target together', '[docs](README.md)',
    TokenText(Line, Tokens, 28));
end;

procedure TCommonLexerTests.AFencedCodeBlockCarriesOverLines;
var
  State, Inside, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.md', '```pascal', 0, State);
  AssertTrue('a fence opens a code block', State <> 0);
  Tokens := Lex('a.md', 'begin **not bold** end;', State, Inside);
  AssertTrue('inside, everything is code', KindAt(Tokens, 7) = tkCode);
  AssertEquals('the block stays open', State, Inside);
  Lex('a.md', '```', Inside, After);
  AssertEquals('a closing fence ends it', 0, After);
end;

procedure TCommonLexerTests.AShellVariableInsideDoubleQuotes;
const
  Line = 'echo "home is $HOME" ''$not'' # note';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.sh', Line, 0, State);
  AssertTrue('echo is a command keyword', KindAt(Tokens, 1) = tkKeyword);
  AssertTrue('the quoted text is a string', KindAt(Tokens, 6) = tkString);
  AssertTrue('$HOME inside double quotes is a variable',
    KindAt(Tokens, 16) = tkVariable);
  AssertTrue('$not inside single quotes is not', KindAt(Tokens, 23) = tkString);
  AssertTrue('a hash starts a comment', KindAt(Tokens, 30) = tkComment);
end;

procedure TCommonLexerTests.ABatchLabelIsAHeading;
const
  Line = 'set NAME=%1 & goto :eof';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.bat', ':build', 0, State);
  AssertTrue('a label is a heading', KindAt(Tokens, 1) = tkHeading);
  Tokens := Lex('a.bat', Line, 0, State);
  AssertTrue('set is a keyword', KindAt(Tokens, 1) = tkKeyword);
  AssertTrue('%1 is a variable', KindAt(Tokens, 10) = tkVariable);
  AssertTrue('GOTO in any case is a keyword', KindAt(Tokens, 15) = tkKeyword);
end;

procedure TCommonLexerTests.ABatchRemIsAComment;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.cmd', 'REM build it', 0, State);
  AssertTrue('REM is a comment', KindAt(Tokens, 1) = tkComment);
  Tokens := Lex('a.cmd', ':: also', 0, State);
  AssertTrue('a double colon is a comment', KindAt(Tokens, 1) = tkComment);
end;

procedure TCommonLexerTests.APowerShellHereStringCarriesOverLines;
var
  State, Inside, After: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.ps1', '$text = @''', 0, State);
  AssertTrue('$text is a variable', KindAt(Tokens, 1) = tkVariable);
  AssertTrue('an open here-string carries over', State <> 0);
  Tokens := Lex('a.ps1', 'if # not code', State, Inside);
  AssertTrue('inside, it is all string', KindAt(Tokens, 1) = tkString);
  Lex('a.ps1', '''@', Inside, After);
  AssertEquals('the closing line ends it', 0, After);
end;

procedure TCommonLexerTests.APowerShellBlockCommentCarriesOverLines;
const
  Second = 'end #> Write-Output $ok';
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.ps1', '<# start', 0, State);
  AssertTrue('an open block comment carries over', State <> 0);
  Tokens := Lex('a.ps1', Second, State, After);
  AssertEquals('the comment ends at #>', 'end #>', TokenText(Second, Tokens, 1));
  AssertTrue('a cmdlet follows', KindAt(Tokens, 8) = tkIdentifier);
  AssertTrue('and a variable', KindAt(Tokens, 21) = tkVariable);
  AssertEquals('the state returns', 0, After);
end;

initialization
  RegisterTest(TCommonLexerTests);
end.
