unit test_tidytext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.tidytext;

type
  TTidyTextTests = class(TTestCase)
  published
    procedure BlanksAtTheEndOfLinesGo;
    procedure TheLastLineIsEnded;
    procedure WhatIsNotAskedForStays;
    procedure LinesCanBeLeftAlone;
  end;

implementation

procedure TTidyTextTests.BlanksAtTheEndOfLinesGo;
begin
  AssertEquals('  a'#10#10'b'#10, UTF8Encode(TidyText('  a  '#10' '#9#10'b'#10,
    True, False)));
  AssertEquals('with the line ends of Windows', 'a'#13#10'b',
    UTF8Encode(TidyText('a '#13#10'b'#9, True, False)));
  AssertEquals('a text of blanks', '', UTF8Encode(TidyText('   ', True,
    True)));
end;

procedure TTidyTextTests.TheLastLineIsEnded;
begin
  AssertEquals('a'#10, UTF8Encode(TidyText('a', False, True)));
  AssertEquals('as the other lines are', 'a'#13#10'b'#13#10,
    UTF8Encode(TidyText('a'#13#10'b', False, True)));
  AssertEquals('once', 'a'#10, UTF8Encode(TidyText('a'#10, False, True)));
  AssertEquals('an empty file stays empty', '',
    UTF8Encode(TidyText('', False, True)));
end;

procedure TTidyTextTests.WhatIsNotAskedForStays;
begin
  AssertEquals('a  ', UTF8Encode(TidyText('a  ', False, False)));
end;

procedure TTidyTextTests.LinesCanBeLeftAlone;
begin
  AssertEquals('a'#10'b '#10'c'#10'd ', UTF8Encode(TidyText(
    'a '#10'b '#10'c '#10'd ', True, False, [1, 3])));
  AssertEquals('a'#13#10'b '#13#10'c', UTF8Encode(TidyText(
    'a '#13#10'b '#13#10'c ', True, False, [1])));
end;

initialization
  RegisterTest(TTidyTextTests);

end.
