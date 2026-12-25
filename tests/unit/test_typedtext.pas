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

initialization
  RegisterTest(TTypedTextTests);
end.
