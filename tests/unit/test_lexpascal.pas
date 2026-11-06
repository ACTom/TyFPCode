unit test_lexpascal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexpascal, test_lexer;

type
  TPascalLexerTests = class(TTestCase)
  private
    FLexer: TTyLineLexer;
    function Lex(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens;
  protected
    procedure SetUp; override;
  published
    procedure KeywordsAreCaseInsensitive;
    procedure ALineIsTiledExactly;
    procedure ABraceCommentCarriesOverLines;
    procedure AParenCommentCarriesOverLines;
    procedure ADirectiveIsNotAComment;
    procedure ADirectiveCarriesOverLines;
    procedure AnUnterminatedStringEndsAtTheLineEnd;
    procedure CharacterLiteralsAreStrings;
    procedure NumbersInEveryBase;
    procedure NonAsciiTextKeepsCharacterIndices;
    procedure AnEmptyLineKeepsItsState;
    procedure BracesNestAsInObjFpc;
    procedure NestingCarriesOverLines;
    procedure ParenCommentsNestToo;
    procedure OneKindDoesNotNestInTheOther;
    procedure DelphiModeDoesNotNest;
  end;

implementation

procedure TPascalLexerTests.SetUp;
begin
  inherited SetUp;
  FLexer := LineLexerForFile('unit1.pas');
  AssertNotNull('the Pascal lexer is registered', FLexer);
end;

function TPascalLexerTests.Lex(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
begin
  Result := FLexer.Tokenize(ALine, AStateIn, AStateOut);
  AssertTiles(Self, ALine, Result);
end;

procedure TPascalLexerTests.KeywordsAreCaseInsensitive;
const
  Line = 'Begin END procedure beginner';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex(Line, 0, State);
  AssertTrue('Begin is a keyword', KindAt(Tokens, 1) = tkKeyword);
  AssertTrue('END is a keyword', KindAt(Tokens, 7) = tkKeyword);
  AssertTrue('procedure is a keyword', KindAt(Tokens, 11) = tkKeyword);
  AssertTrue('beginner is an identifier', KindAt(Tokens, 21) = tkIdentifier);
  AssertEquals('beginner is one token', 'beginner', TokenText(Line, Tokens, 21));
end;

procedure TPascalLexerTests.ALineIsTiledExactly;
const
  Line = 'x := ''a''''b'' + 12; // done';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex(Line, 0, State);
  AssertTrue('the quoted text is a string', KindAt(Tokens, 6) = tkString);
  AssertEquals('the doubled quote stays inside it', '''a''''b''',
    TokenText(Line, Tokens, 6));
  AssertTrue('12 is a number', KindAt(Tokens, 16) = tkNumber);
  AssertTrue('// starts a comment to the end', KindAt(Tokens, 20) = tkComment);
  AssertEquals('the comment runs to the end', '// done',
    TokenText(Line, Tokens, 20));
  AssertEquals('a line comment does not carry over', 0, State);
end;

procedure TPascalLexerTests.ABraceCommentCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a { b', 0, State);
  AssertTrue('the open brace starts a comment', KindAt(Tokens, 3) = tkComment);
  AssertTrue('an open brace comment carries over', State <> 0);
  Tokens := Lex('c } d', State, After);
  AssertTrue('the next line starts inside the comment',
    KindAt(Tokens, 1) = tkComment);
  AssertEquals('the comment ends at the brace', 'c }',
    TokenText('c } d', Tokens, 1));
  AssertTrue('code follows it', KindAt(Tokens, 5) = tkIdentifier);
  AssertEquals('the state returns to code', 0, After);
end;

procedure TPascalLexerTests.AParenCommentCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('x (* one', 0, State);
  AssertTrue('a paren comment carries over', State <> 0);
  Tokens := Lex('} still *) y', State, After);
  AssertEquals('a brace does not end a paren comment', '} still *)',
    TokenText('} still *) y', Tokens, 1));
  AssertEquals('the star-paren ends it', 0, After);
end;

procedure TPascalLexerTests.ADirectiveIsNotAComment;
const
  Line = '{$mode objfpc}{ note }';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex(Line, 0, State);
  AssertTrue('{$ starts a directive', KindAt(Tokens, 1) = tkDirective);
  AssertEquals('the directive ends at its brace', '{$mode objfpc}',
    TokenText(Line, Tokens, 1));
  AssertTrue('{ starts a comment', KindAt(Tokens, 15) = tkComment);
end;

procedure TPascalLexerTests.ADirectiveCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('{$IFDEF', 0, State);
  AssertTrue('an open directive carries over', State <> 0);
  Tokens := Lex('WINDOWS} x', State, After);
  AssertTrue('the next line continues the directive',
    KindAt(Tokens, 1) = tkDirective);
  AssertEquals('and leaves it at the brace', 0, After);
end;

procedure TPascalLexerTests.AnUnterminatedStringEndsAtTheLineEnd;
const
  Line = 's := ''abc';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex(Line, 0, State);
  AssertEquals('the string runs to the end', '''abc', TokenText(Line, Tokens, 6));
  AssertEquals('and does not carry over, as FPC', 0, State);
end;

procedure TPascalLexerTests.CharacterLiteralsAreStrings;
const
  Line = 'x := #13#$0A;';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex(Line, 0, State);
  AssertTrue('#13 is a string', KindAt(Tokens, 6) = tkString);
  AssertEquals('#13#$0A is one string', '#13#$0A', TokenText(Line, Tokens, 6));
end;

procedure TPascalLexerTests.NumbersInEveryBase;
const
  Line = 'a := $FF + &17 + %101 + 1.5e3;';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex(Line, 0, State);
  AssertEquals('hexadecimal', '$FF', TokenText(Line, Tokens, 6));
  AssertEquals('octal', '&17', TokenText(Line, Tokens, 12));
  AssertEquals('binary', '%101', TokenText(Line, Tokens, 18));
  AssertEquals('a real with an exponent', '1.5e3', TokenText(Line, Tokens, 25));
  AssertTrue('and each is a number', KindAt(Tokens, 25) = tkNumber);
end;

procedure TPascalLexerTests.NonAsciiTextKeepsCharacterIndices;
var
  Line: UnicodeString;
  State: Integer;
  Tokens: TTyTokens;
begin
  Line := UTF8Decode('s := ''Größe''; x := 1;');
  Tokens := Lex(Line, 0, State);
  AssertEquals('the string is seven characters', 7, Length(TokenText(Line, Tokens, 6)));
  AssertTrue('the second := starts at character 18', KindAt(Tokens, 18) = tkSymbol);
  AssertEquals('it is the assignment', ':=', TokenText(Line, Tokens, 18));
end;

procedure TPascalLexerTests.AnEmptyLineKeepsItsState;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('{ open', 0, State);
  Tokens := Lex('', State, After);
  AssertEquals('an empty line has no tokens', 0, Length(Tokens));
  AssertEquals('and passes its state on', State, After);
end;

procedure TPascalLexerTests.BracesNestAsInObjFpc;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('{ a { b } c } x', 0, State);
  AssertTrue('the text after the inner brace is still comment',
    KindAt(Tokens, 11) = tkComment);
  AssertTrue('code follows the outer brace', KindAt(Tokens, 15) = tkIdentifier);
  AssertEquals('and the line ends in code', 0, State);
end;

procedure TPascalLexerTests.NestingCarriesOverLines;
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('{ a { b', 0, State);
  Tokens := Lex('} c } x', State, After);
  AssertTrue('one brace closes only the inner comment',
    KindAt(Tokens, 3) = tkComment);
  AssertTrue('the second closes the outer', KindAt(Tokens, 7) = tkIdentifier);
  AssertEquals('back to code', 0, After);
end;

procedure TPascalLexerTests.ParenCommentsNestToo;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('(* a (* b *) c *) x', 0, State);
  AssertTrue('the inner star-paren closes only the inner comment',
    KindAt(Tokens, 14) = tkComment);
  AssertTrue('code follows the outer', KindAt(Tokens, 19) = tkIdentifier);
  AssertEquals('and the line ends in code', 0, State);
end;

procedure TPascalLexerTests.OneKindDoesNotNestInTheOther;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('{ a (* b } x', 0, State);
  AssertTrue('a star-paren inside braces opens nothing',
    KindAt(Tokens, 12) = tkIdentifier);
  AssertEquals('so the line ends in code', 0, State);
end;

procedure TPascalLexerTests.DelphiModeDoesNotNest;
var
  State, After, Last: Integer;
  Tokens: TTyTokens;
begin
  Lex('{$mode delphi}', 0, State);
  Tokens := Lex('{ a { b } c', State, After);
  AssertTrue('in Delphi mode the first brace closes the comment',
    KindAt(Tokens, 11) = tkIdentifier);
  Lex('{$MODE ObjFPC}', After, State);
  Lex('{ a { b } c', State, Last);
  AssertTrue('ObjFPC mode nests again', Last <> State);
end;

initialization
  RegisterTest(TPascalLexerTests);
end.
