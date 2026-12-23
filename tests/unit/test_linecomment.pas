unit test_linecomment;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.lexer, tyfpcode.core.lexpascal, tyfpcode.core.lexini,
  tyfpcode.core.lexbatch, tyfpcode.core.lexmarkdown,
  tyfpcode.core.linecomment;

type
  TLineCommentTests = class(TTestCase)
  private
    function Toggled(const ALines: array of string;
      const AMark: string): string;
  published
    procedure LinesAreCommentedAtTheirSharedIndent;
    procedure CommentedLinesComeBack;
    procedure OneBareLineCommentsThemAll;
    procedure EmptyLinesStayEmpty;
    procedure AWordAsTheMarkNeedsNoCase;
    procedure EachKindOfFileHasItsMark;
  end;

implementation

function TLineCommentTests.Toggled(const ALines: array of string;
  const AMark: string): string;
var
  Index: Integer;
  Lines: TTyTextLines;
begin
  Lines := nil;
  SetLength(Lines, Length(ALines));
  for Index := 0 to High(ALines) do
    Lines[Index] := UnicodeString(ALines[Index]);
  Lines := ToggleLineComment(Lines, UnicodeString(AMark));
  Result := '';
  for Index := 0 to High(Lines) do
    Result := Result + string(Lines[Index]) + '|';
end;

procedure TLineCommentTests.LinesAreCommentedAtTheirSharedIndent;
begin
  AssertEquals('  // if A then|  //   B;|',
    Toggled(['  if A then', '    B;'], '//'));
end;

procedure TLineCommentTests.CommentedLinesComeBack;
begin
  AssertEquals('  if A then|    B;|',
    Toggled(['  // if A then', '  //   B;'], '//'));
  AssertEquals('without a blank after the mark', 'A;|',
    Toggled(['//A;'], '//'));
end;

procedure TLineCommentTests.OneBareLineCommentsThemAll;
begin
  AssertEquals('// // A;|// B;|', Toggled(['// A;', 'B;'], '//'));
end;

procedure TLineCommentTests.EmptyLinesStayEmpty;
begin
  AssertEquals('// A;||// B;|', Toggled(['A;', '', 'B;'], '//'));
  AssertEquals('nothing to comment', '|  |', Toggled(['', '  '], '//'));
end;

procedure TLineCommentTests.AWordAsTheMarkNeedsNoCase;
begin
  AssertEquals('rem echo|', Toggled(['echo'], 'rem '));
  AssertEquals('echo|', Toggled(['REM echo'], 'rem '));
end;

procedure TLineCommentTests.EachKindOfFileHasItsMark;
begin
  AssertEquals('Pascal', '//',
    string(LineLexerForFile('a.pas').LineComment));
  AssertEquals('INI', ';', string(LineLexerForFile('a.ini').LineComment));
  AssertEquals('batch', 'rem ',
    string(LineLexerForFile('a.bat').LineComment));
  AssertEquals('Markdown has none', '',
    string(LineLexerForFile('a.md').LineComment));
end;

initialization
  RegisterTest(TLineCommentTests);

end.
