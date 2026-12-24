unit test_comparison;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.vcs.comparison,
  test_support;

type
  TComparisonTests = class(TTestCase)
  private
    function Marked(const AText: UnicodeString;
      const AParts: TTyTextParts): string;
    function Shown(const ALeft, ARight: string): string;
  published
    procedure RowsAreAligned;
    procedure MovedAndRepeatedLines;
    procedure OneSideMayBeEmpty;
    procedure OnlyTheLineEndsDiffer;
    procedure TheRowsHoldEveryLineOnce;
    procedure OneChangeIsTaken;
    procedure ALineWithoutAnEndIsKeptApart;
    procedure ChangedWordsAreMarked;
    procedure BinaryFilesAreNotCompared;
    procedure TheMainFormIsComparedQuickly;
  end;

implementation

function TComparisonTests.Shown(const ALeft, ARight: string): string;
var
  Comparison: TTyComparison;
  Row: TTyComparedRow;

  function Cell(const ASide: TTyComparedSide; ALine: Integer): string;
  begin
    if ALine = NoLine then
      Result := '-'
    else
      Result := UTF8Encode(LineText(ASide, ALine));
  end;

begin
  Result := '';
  Comparison := CompareBytes(StringReplace(ALeft, ' ', #10, [rfReplaceAll]),
    StringReplace(ARight, ' ', #10, [rfReplaceAll]));
  for Row in Comparison.Rows do
  begin
    if Row.Change <> NoChange then
      Result := Result + IntToStr(Row.Change + 1) + ':';
    Result := Result + Cell(Comparison.Left, Row.Left);
    if (Row.Left = NoLine) or (Row.Change <> NoChange) then
      Result := Result + '/' + Cell(Comparison.Right, Row.Right);
    Result := Result + ' ';
  end;
  Result := Trim(Result);
end;

procedure TComparisonTests.RowsAreAligned;
begin
  AssertEquals('the same', 'a b c', Shown('a b c', 'a b c'));
  AssertEquals('one changed', 'a 1:b/x c', Shown('a b c', 'a x c'));
  AssertEquals('one added', 'a 1:-/x b c', Shown('a b c', 'a x b c'));
  AssertEquals('one removed', 'a 1:b/- c', Shown('a b c', 'a c'));
  AssertEquals('two changes', '1:a/x b 2:c/y 2:-/z d',
    Shown('a b c d', 'x b y z d'));
  AssertEquals('fewer than before', 'a 1:b/x 1:c/- d',
    Shown('a b c d', 'a x d'));
end;

procedure TComparisonTests.MovedAndRepeatedLines;
begin
  AssertEquals('a moved line', '1:a/- b c 2:-/a', Shown('a b c', 'b c a'));
  AssertEquals('repeated lines', 'x 1:-/x y x', Shown('x y x', 'x x y x'));
  AssertEquals('repeated lines without an anchor', 'e 1:b/c e e',
    Shown('e b e e', 'e c e e'));
end;

procedure TComparisonTests.OneSideMayBeEmpty;
begin
  AssertEquals('new', '1:-/a 1:-/b', Shown('', 'a b'));
  AssertEquals('deleted', '1:a/- 1:b/-', Shown('a b', ''));
  AssertEquals('nothing', '', Shown('', ''));
end;

procedure TComparisonTests.OnlyTheLineEndsDiffer;
var
  Comparison: TTyComparison;
begin
  Comparison := CompareBytes('a'#13#10'b'#13#10, 'a'#10'b'#10);
  AssertEquals('no line is changed', 0, Length(Comparison.Changes));
  AssertTrue('but it is known', Comparison.LineEndsDiffer);
  Comparison := CompareBytes('a'#13'b'#13, 'a'#13'b'#13);
  AssertEquals('an old Mac file has lines too', 2, Length(Comparison.Rows));
  AssertFalse('and is the same', Comparison.LineEndsDiffer);
end;

procedure TComparisonTests.TheRowsHoldEveryLineOnce;
var
  Comparison: TTyComparison;
  Count, Index, Left, Right, Round: Integer;
  Text: array[0..1] of string;
  Row: TTyComparedRow;
begin
  RandSeed := 42;
  for Round := 1 to 300 do
  begin
    for Index := 0 to 1 do
    begin
      Text[Index] := '';
      for Count := 1 to Random(30) do
        Text[Index] := Text[Index] + Chr(Ord('a') + Random(6)) + #10;
    end;
    Comparison := CompareBytes(Text[0], Text[1]);
    Left := 0;
    Right := 0;
    for Row in Comparison.Rows do
    begin
      if Row.Left <> NoLine then
      begin
        AssertEquals('the left lines in order', Left, Row.Left);
        Inc(Left);
      end;
      if Row.Right <> NoLine then
      begin
        AssertEquals('the right lines in order', Right, Row.Right);
        Inc(Right);
      end;
      if Row.Change = NoChange then
        AssertTrue('a row without a change is the same on both sides',
          LineText(Comparison.Left, Row.Left) =
          LineText(Comparison.Right, Row.Right));
    end;
    AssertEquals('all left lines', Length(Comparison.Left.Lines), Left);
    AssertEquals('all right lines', Length(Comparison.Right.Lines), Right);
    Count := 0;
    while (Length(Comparison.Changes) > 0) and (Count < 100) do
    begin
      Text[0] := TakeChange(Comparison, Random(Length(
        Comparison.Changes)), True);
      Comparison := CompareBytes(Text[0], Text[1]);
      Inc(Count);
    end;
    AssertEquals('all taken, one by one, make the right text', Text[1],
      Text[0]);
  end;
end;

procedure TComparisonTests.OneChangeIsTaken;
var
  Comparison: TTyComparison;
begin
  Comparison := CompareBytes('a'#10'b'#10'c'#10'd'#10,
    'a'#13#10'x'#13#10'c'#13#10'd'#13#10'e'#13#10);
  AssertEquals('two changes', 2, Length(Comparison.Changes));
  AssertEquals('the first one only, other lines keep their ends',
    'a'#10'x'#13#10'c'#10'd'#10, TakeChange(Comparison, 0, True));
  AssertEquals('the second one only', 'a'#10'b'#10'c'#10'd'#10'e'#13#10,
    TakeChange(Comparison, 1, True));
  AssertEquals('and back', 'a'#13#10'b'#10'c'#13#10'd'#13#10'e'#13#10,
    TakeChange(Comparison, 0, False));
end;

procedure TComparisonTests.ALineWithoutAnEndIsKeptApart;
var
  Comparison: TTyComparison;
begin
  Comparison := CompareBytes('a'#10'b', 'a'#10'b'#10'c');
  AssertEquals('a line behind the last one', 'a'#10'b'#10'c',
    TakeChange(Comparison, 0, True));
  Comparison := CompareBytes('b', 'a'#10'b');
  AssertEquals('a line before it', 'a'#10'b',
    TakeChange(Comparison, 0, True));
end;

function TComparisonTests.Marked(const AText: UnicodeString;
  const AParts: TTyTextParts): string;
var
  Index: Integer;
  Text: UnicodeString;
begin
  Text := AText;
  for Index := High(AParts) downto 0 do
  begin
    Insert(']', Text, AParts[Index].Start + AParts[Index].Length);
    Insert('[', Text, AParts[Index].Start);
  end;
  Result := UTF8Encode(Text);
end;

procedure TComparisonTests.ChangedWordsAreMarked;
var
  Left, Right: TTyTextParts;
begin
  ChangedParts('  Result := Count + 1;', '  Result := Size + 12;', Left,
    Right);
  AssertEquals('  Result := [Count] + [1];',
    Marked('  Result := Count + 1;', Left));
  AssertEquals('  Result := [Size] + [12];',
    Marked('  Result := Size + 12;', Right));
  ChangedParts('a(b);', 'a(b, c);', Left, Right);
  AssertEquals('nothing is gone', 'a(b);', Marked('a(b);', Left));
  AssertEquals('what came', 'a(b[, c]);', Marked('a(b, c);', Right));
end;

procedure TComparisonTests.BinaryFilesAreNotCompared;
var
  Comparison: TTyComparison;
begin
  Comparison := CompareBytes('a'#0'b', 'a');
  AssertTrue('it is known', Comparison.Left.Binary);
  AssertFalse('of that side', Comparison.Right.Binary);
  AssertEquals('it has no lines', 0, Length(Comparison.Left.Lines));
end;

procedure TComparisonTests.TheMainFormIsComparedQuickly;
var
  Comparison: TTyComparison;
  Line: Integer;
  Left, Right: RawByteString;
  Lines: TStringList;
  Since: QWord;
begin
  Left := ReadTestFile(IncludeTrailingPathDelimiter(RepositoryRoot) +
    'ide/tyfpcode.mainform.pas');
  Lines := TStringList.Create;
  try
    Lines.Text := Left;
    for Line := Lines.Count div 100 downto 1 do
      case Line mod 3 of
        0: Lines[Line * 97] := Lines[Line * 97] + ' changed';
        1: Lines.Delete(Line * 97);
        2: Lines.Insert(Line * 97, 'inserted ' + IntToStr(Line));
      end;
    Right := Lines.Text;
  finally
    Lines.Free;
  end;
  Since := GetTickCount64;
  Comparison := CompareBytes(Left, Right);
  Since := GetTickCount64 - Since;
  AssertTrue('many changes: ' + IntToStr(Length(Comparison.Changes)),
    Length(Comparison.Changes) > 100);
  AssertTrue(Format('it takes %d ms', [Since]), Since < 400);
end;

initialization
  RegisterTest(TComparisonTests);
end.
