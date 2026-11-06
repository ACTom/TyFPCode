unit test_lexformats;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.lexer,
  tyfpcode.core.lexlfm, tyfpcode.core.lexxml, tyfpcode.core.lexini,
  tyfpcode.core.lexpo, test_lexer;

type
  TFormatLexerTests = class(TTestCase)
  private
    function Lex(const AFile: string; const ALine: UnicodeString;
      AStateIn: Integer; out AStateOut: Integer): TTyTokens;
  published
    procedure TheLazarusFormatsHaveTheirLexers;
    procedure AnXmlTagNamesItsAttributes;
    procedure AnXmlCommentCarriesOverLines;
    procedure CdataCarriesOverLines;
    procedure AnXmlDeclarationIsADirective;
    procedure AnLfmObjectLineNamesItsParts;
    procedure AnLfmBinaryBlockCarriesOverLines;
    procedure AnIniSectionIsAHeading;
    procedure AnIniCommentIsAComment;
    procedure APoFlagIsADirective;
    procedure APoStringKeepsItsEscapes;
  end;

implementation

function TFormatLexerTests.Lex(const AFile: string; const ALine: UnicodeString;
  AStateIn: Integer; out AStateOut: Integer): TTyTokens;
var
  Lexer: TTyLineLexer;
begin
  Lexer := LineLexerForFile(AFile);
  AssertNotNull(AFile + ' has a lexer', Lexer);
  Result := Lexer.Tokenize(ALine, AStateIn, AStateOut);
  AssertTiles(Self, ALine, Result);
end;

procedure TFormatLexerTests.TheLazarusFormatsHaveTheirLexers;
begin
  AssertEquals('an .lpi is XML', 'XML', LineLexerForFile('a.lpi').Name);
  AssertEquals('an .lpk is XML', 'XML', LineLexerForFile('a.lpk').Name);
  AssertEquals('an .lpg is XML', 'XML', LineLexerForFile('a.lpg').Name);
  AssertEquals('an .lfm is a form', 'Lazarus Form',
    LineLexerForFile('unit1.lfm').Name);
  AssertEquals('a .cfg is INI', 'INI', LineLexerForFile('user-settings.cfg').Name);
  AssertEquals('a .po is gettext', 'Gettext', LineLexerForFile('a.zh_CN.po').Name);
end;

procedure TFormatLexerTests.AnXmlTagNamesItsAttributes;
const
  Line = '<Unit Name="main" Default="True"/>';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.xml', Line, 0, State);
  AssertTrue('the tag name is a tag', KindAt(Tokens, 2) = tkTag);
  AssertEquals('it is the whole name', 'Unit', TokenText(Line, Tokens, 2));
  AssertTrue('Name is an attribute', KindAt(Tokens, 7) = tkAttribute);
  AssertTrue('its value is a string', KindAt(Tokens, 12) = tkString);
  AssertEquals('quotes included', '"main"', TokenText(Line, Tokens, 12));
  AssertEquals('a closed tag leaves the start state', 0, State);
end;

procedure TFormatLexerTests.AnXmlCommentCarriesOverLines;
const
  Second = 'y --> <b c="d">';
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.xml', '<a> <!-- x', 0, State);
  AssertTrue('the comment starts', KindAt(Tokens, 5) = tkComment);
  AssertTrue('an open comment carries over', State <> 0);
  Tokens := Lex('a.xml', Second, State, After);
  AssertEquals('the comment ends at -->', 'y -->', TokenText(Second, Tokens, 1));
  AssertTrue('a tag follows', KindAt(Tokens, 8) = tkTag);
  AssertTrue('with its attribute', KindAt(Tokens, 10) = tkAttribute);
  AssertEquals('and the state returns', 0, After);
end;

procedure TFormatLexerTests.CdataCarriesOverLines;
const
  Second = 'y ]]> <z/>';
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Lex('a.xml', '<![CDATA[ x', 0, State);
  AssertTrue('open CDATA carries over', State <> 0);
  Tokens := Lex('a.xml', Second, State, After);
  AssertTrue('the next line is CDATA', KindAt(Tokens, 1) = tkString);
  AssertEquals('which ends at ]]>', 'y ]]>', TokenText(Second, Tokens, 1));
  AssertEquals('and the state returns', 0, After);
end;

procedure TFormatLexerTests.AnXmlDeclarationIsADirective;
const
  Line = '<?xml version="1.0" encoding="UTF-8"?>';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.lpi', Line, 0, State);
  AssertTrue('the declaration is a directive', KindAt(Tokens, 1) = tkDirective);
  AssertEquals('as a whole', Line, TokenText(Line, Tokens, 1));
end;

procedure TFormatLexerTests.AnLfmObjectLineNamesItsParts;
const
  Line = '  object Form1: TForm1';
  Prop = '    Caption = ''It''''s'' + #13';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('unit1.lfm', Line, 0, State);
  AssertTrue('object is a keyword', KindAt(Tokens, 3) = tkKeyword);
  AssertTrue('the name is an identifier', KindAt(Tokens, 10) = tkIdentifier);
  AssertTrue('the class is an identifier', KindAt(Tokens, 17) = tkIdentifier);
  Tokens := Lex('unit1.lfm', Prop, 0, State);
  AssertTrue('a property name is a key', KindAt(Tokens, 5) = tkKey);
  AssertTrue('its value is a string', KindAt(Tokens, 15) = tkString);
  AssertEquals('the doubled quote stays inside', '''It''''s''',
    TokenText(Prop, Tokens, 15));
  AssertTrue('#13 is a string', KindAt(Tokens, 26) = tkString);
end;

procedure TFormatLexerTests.AnLfmBinaryBlockCarriesOverLines;
const
  Second = '      0A0B0C0D }';
var
  State, After: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('unit1.lfm', '    Picture.Data = {', 0, State);
  AssertTrue('the property is a key', KindAt(Tokens, 5) = tkKey);
  AssertTrue('an open binary block carries over', State <> 0);
  Tokens := Lex('unit1.lfm', Second, State, After);
  AssertTrue('the next line is binary data', KindAt(Tokens, 7) = tkString);
  AssertEquals('the block ends at its brace', 0, After);
end;

procedure TFormatLexerTests.AnIniSectionIsAHeading;
const
  Line = '[General]';
  Pair = 'name = value with spaces';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.ini', Line, 0, State);
  AssertTrue('a section is a heading', KindAt(Tokens, 1) = tkHeading);
  Tokens := Lex('a.ini', Pair, 0, State);
  AssertTrue('the key is a key', KindAt(Tokens, 1) = tkKey);
  AssertEquals('it stops before the equals', 'name', TokenText(Pair, Tokens, 1));
  AssertTrue('the value is a string', KindAt(Tokens, 8) = tkString);
end;

procedure TFormatLexerTests.AnIniCommentIsAComment;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.ini', '; a comment', 0, State);
  AssertTrue('a semicolon line is a comment', KindAt(Tokens, 1) = tkComment);
  Tokens := Lex('a.cfg', '  # also', 0, State);
  AssertTrue('so is an indented hash', KindAt(Tokens, 3) = tkComment);
end;

procedure TFormatLexerTests.APoFlagIsADirective;
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.po', '#, object-pascal-format', 0, State);
  AssertTrue('a flag line is a directive', KindAt(Tokens, 1) = tkDirective);
  Tokens := Lex('a.po', '#: tyfpcode.ui.outlineview.x', 0, State);
  AssertTrue('a reference line is a comment', KindAt(Tokens, 1) = tkComment);
end;

procedure TFormatLexerTests.APoStringKeepsItsEscapes;
const
  Line = 'msgid "say \"hi\""';
var
  State: Integer;
  Tokens: TTyTokens;
begin
  Tokens := Lex('a.pot', Line, 0, State);
  AssertTrue('msgid is a keyword', KindAt(Tokens, 1) = tkKeyword);
  AssertEquals('the escaped quotes stay inside the string', '"say \"hi\""',
    TokenText(Line, Tokens, 7));
end;

initialization
  RegisterTest(TFormatLexerTests);
end.
