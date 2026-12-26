unit test_typedtext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.typedtext;

type
  TTypedTextTests = class(TTestCase)
  published
    procedure TextInQuotesIsReadAsPascalReadsIt;
    procedure AnythingElseIsTheTextItself;
    procedure CharactersByNumberJoinQuotedParts;
    procedure NumbersBeyondLatinAreUnicode;
    procedure AQuoteThatIsNotClosedIsPartOfTheText;
    procedure AnyTextIsWrittenSoThatItIsReadBack;
    procedure ATextIsToldFromOtherValues;
    procedure CharactersNobodySeesAreFound;
  end;

implementation

procedure TTypedTextTests.TextInQuotesIsReadAsPascalReadsIt;
begin
  AssertEquals('Ann', TypedText('''Ann'''));
  AssertEquals('it''s', TypedText('''it''''s'''));
  AssertEquals('', TypedText(''''''));
  AssertEquals('''', TypedText(''''''''''));
  AssertEquals('spaces around do not count', 'a b', TypedText('  ''a b'' '));
end;

procedure TTypedTextTests.AnythingElseIsTheTextItself;
begin
  AssertEquals('Ann', TypedText('Ann'));
  AssertEquals('', TypedText(''));
  AssertEquals('  two spaces', TypedText('  two spaces'));
  AssertEquals('''Ann'' and Bob', TypedText('''Ann'' and Bob'));
  AssertEquals('#13', TypedText('#13'));
  AssertEquals('don''t', TypedText('don''t'));
end;

procedure TTypedTextTests.CharactersByNumberJoinQuotedParts;
begin
  AssertEquals('a'#13#10'b', TypedText('''a''#13#10''b'''));
  AssertEquals(#9'a', TypedText('#9''a'''));
  AssertEquals('a'#10, TypedText('''a''#$0A'));
end;

procedure TTypedTextTests.NumbersBeyondLatinAreUnicode;
begin
  AssertEquals('a'#$E4#$B8#$AD, TypedText('''a''#$4E2D'));
  AssertEquals('a'#$C3#$A4, TypedText('''a''#228'));
end;

procedure TTypedTextTests.AQuoteThatIsNotClosedIsPartOfTheText;
begin
  AssertEquals('''Ann', TypedText('''Ann'));
  AssertEquals('''a''#', TypedText('''a''#'));
  AssertEquals('''a''#99999999', TypedText('''a''#99999999'));
end;

procedure TTypedTextTests.AnyTextIsWrittenSoThatItIsReadBack;
var
  Text: string;
begin
  AssertEquals('''it''''s''', TextAsTyped('it''s'));
  AssertEquals('''a''#13#10''b''', TextAsTyped('a'#13#10'b'));
  AssertEquals('''''#10', TextAsTyped(#10));
  AssertEquals('''''', TextAsTyped(''));
  for Text in TStringArray.Create('', '''', '''Ann''', 'a'#0'b', #13#10,
    #9'x'#127, 'don''t', '#13', '  two  ', #$E4#$B8#$AD'!') do
    AssertEquals(Text, TypedText(TextAsTyped(Text)));
end;

procedure TTypedTextTests.ATextIsToldFromOtherValues;
begin
  AssertTrue(IsTypedText(''''''));
  AssertTrue(IsTypedText('''a''#10'));
  AssertTrue(IsTypedText('#13#10'));
  AssertFalse('it is cut', IsTypedText('''abc...'));
  AssertFalse(IsTypedText(''));
  AssertFalse(IsTypedText('nil'));
  AssertFalse(IsTypedText('{TPerson}'));
  AssertFalse(IsTypedText('12'));
end;

procedure TTypedTextTests.CharactersNobodySeesAreFound;
begin
  AssertFalse(HasUnseenCharacters('a'#9'b'#13#10));
  AssertTrue(HasUnseenCharacters('a'#0));
  AssertTrue(HasUnseenCharacters(#27'[0m'));
end;

initialization
  RegisterTest(TTypedTextTests);
end.
