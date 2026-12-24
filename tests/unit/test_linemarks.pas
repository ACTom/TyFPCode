unit test_linemarks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.linemarks;

type
  TLineMarksTests = class(TTestCase)
  private
    FMarks: TTyLineMarks;
    procedure Check(const AName: string; const ABefore,
      AAfter: UnicodeString; ALine, AExpected: Integer);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnInsertedLineAboveMovesTheMark;
    procedure AMarkStaysWithTheTextOfItsLine;
    procedure ADeletedLineTakesItsMarkAlong;
    procedure TwoChangesAtOnceKeepTheLinesBetween;
    procedure TogglingSetsAndRemoves;
    procedure ANumberIsInOnePlace;
    procedure SteppingGoesRoundThroughTheFiles;
    procedure SavedMarksComeBackWithTheirText;
    procedure ANoteStaysWithItsMark;
    procedure AMarkFindsItsLineAfterAChangeElsewhere;
    procedure FollowingTheSameTextCostsNothing;
  end;

implementation

const
  Path = 'C:\work\unit1.pas';
  Other = 'C:\work\unit2.pas';

procedure TLineMarksTests.SetUp;
begin
  FMarks := TTyLineMarks.Create;
end;

procedure TLineMarksTests.TearDown;
begin
  FMarks.Free;
end;

procedure TLineMarksTests.Check(const AName: string; const ABefore,
  AAfter: UnicodeString; ALine, AExpected: Integer);
var
  Found: TTyLineMarkArray;
begin
  FMarks.RemoveAll;
  FMarks.Put(Path, ALine);
  FMarks.Follow(Path, ABefore);
  FMarks.Follow(Path, AAfter);
  Found := FMarks.MarksOf(Path);
  if AExpected = 0 then
    AssertEquals(AName + ' removes the mark', 0, Length(Found))
  else
  begin
    AssertEquals(AName + ' keeps the mark', 1, Length(Found));
    AssertEquals(AName, AExpected, Found[0].Line);
  end;
end;

procedure TLineMarksTests.AnInsertedLineAboveMovesTheMark;
begin
  Check('a line above', 'a'#10'b'#10'c', 'a'#10'x'#10'b'#10'c', 2, 3);
  Check('a line that starts alike', 'a'#10'bar'#10'c',
    'a'#10'begin'#10'bar'#10'c', 2, 3);
  Check('Enter at the start of the line', 'a'#10'b', 'a'#10#10'b', 2, 3);
  Check('two lines at the top', 'a'#10'b', 'x'#10'y'#10'a'#10'b', 1, 3);
  Check('with carriage returns', 'a'#13#10'b'#13#10,
    'a'#13#10'x'#13#10'b'#13#10, 2, 3);
end;

procedure TLineMarksTests.AMarkStaysWithTheTextOfItsLine;
begin
  Check('a change in the line', 'a'#10'bcd'#10'e', 'a'#10'bxd'#10'e', 2, 2);
  Check('a line below', 'a'#10'b'#10'c', 'a'#10'b'#10'x'#10'c', 2, 2);
  Check('Enter at the end of the line', 'a'#10'b', 'a'#10'b'#10, 2, 2);
  Check('Enter in the middle', 'a'#10'bc'#10'd', 'a'#10'b'#10'c'#10'd', 2,
    2);
  Check('a line removed above', 'a'#10'b'#10'c', 'b'#10'c', 3, 2);
  Check('a line removed below', 'a'#10'b'#10'c', 'a'#10'b', 2, 2);
  Check('lines edited in place', 'a'#10'b'#10'c'#10'd',
    'a'#10'x'#10'y'#10'd', 3, 3);
  Check('joined with the line above', 'a'#10'b'#10'c', 'ab'#10'c', 2, 1);
end;

procedure TLineMarksTests.ADeletedLineTakesItsMarkAlong;
begin
  Check('the line itself', 'a'#10'b'#10'c', 'a'#10'c', 2, 0);
  Check('the first line', 'a'#10'b'#10'c', 'b'#10'c', 1, 0);
  Check('one of three', 'a'#10'b'#10'c'#10'd'#10'e', 'a'#10'e', 3, 0);
end;

procedure TLineMarksTests.TwoChangesAtOnceKeepTheLinesBetween;
const
  Before: UnicodeString = 'type'#10'  TA = class'#10'  end;'#10 +
    'implementation'#10'procedure One;'#10'begin'#10'end;'#10 +
    'procedure Two;'#10'begin'#10'end;'#10'end.';
  After: UnicodeString = 'type'#10'  TA = class'#10 +
    '    procedure Click;'#10'  end;'#10'implementation'#10 +
    'procedure One;'#10'begin'#10'end;'#10'procedure Two;'#10'begin'#10 +
    'end;'#10'procedure TA.Click;'#10'begin'#10'end;'#10'end.';
begin
  Check('a routine between a declaration and its body', Before, After, 5, 6);
  Check('one of two equal lines', Before, After, 6, 7);
  Check('the other one', Before, After, 9, 10);
  Check('lines gone at the top and at the end',
    'a'#10'b'#10'c'#10'd'#10'e'#10'f', 'b'#10'c'#10'd'#10'e', 4, 3);
  Check('one gone above and one new below',
    'a'#10'b'#10'c'#10'd', 'b'#10'c'#10'd'#10'e', 3, 2);
  Check('a line that changed goes with its neighbours',
    'a'#10'b'#10'old'#10'd'#10'e', 'b'#10'new'#10'd'#10'e'#10'f', 3, 2);
  Check('a line that went is gone',
    'a'#10'b'#10'c'#10'd'#10'e', 'x'#10'b'#10'd'#10'y', 3, 0);
end;

procedure TLineMarksTests.TogglingSetsAndRemoves;
begin
  AssertTrue('the first sets', FMarks.Toggle(Path, 5));
  AssertTrue('it is there', FMarks.HasMark(Path, 5));
  AssertFalse('the second removes', FMarks.Toggle(Path, 5));
  AssertFalse('it is gone', FMarks.HasMark(Path, 5));
  AssertEquals('nothing is left', 0, FMarks.Count);
end;

procedure TLineMarksTests.ANumberIsInOnePlace;
var
  Place: TTyPlacedMark;
begin
  FMarks.Toggle(Path, 5, 3);
  FMarks.Toggle(Other, 8, 3);
  AssertEquals('one place', 1, FMarks.Count);
  AssertTrue('it can be found', FMarks.TryTag(3, Place));
  AssertEquals('the later one', Other, Place.Path);
  FMarks.Toggle(Other, 8, 4);
  AssertEquals('a line can have two numbers', 2, FMarks.Count);
  FMarks.Toggle(Other, 8, 3);
  AssertFalse('the number is gone', FMarks.TryTag(3, Place));
  AssertTrue('the other stays', FMarks.TryTag(4, Place));
end;

procedure TLineMarksTests.SteppingGoesRoundThroughTheFiles;
var
  Place: TTyPlacedMark;

  procedure Expect(const AName, APath: string; ALine: Integer);
  begin
    AssertEquals(AName + ', the file', APath, Place.Path);
    AssertEquals(AName + ', the line', ALine, Place.Mark.Line);
  end;

begin
  AssertFalse('nowhere to go', FMarks.Step(Path, 1, True, Place));
  FMarks.Put(Path, 5);
  FMarks.Put(Path, 9);
  FMarks.Put(Other, 2);
  FMarks.Step(Path, 5, True, Place);
  Expect('forward in the file', Path, 9);
  FMarks.Step(Path, 9, True, Place);
  Expect('forward into the next', Other, 2);
  FMarks.Step(Other, 2, True, Place);
  Expect('forward round', Path, 5);
  FMarks.Step(Path, 5, False, Place);
  Expect('back round', Other, 2);
  FMarks.Step('C:\work\third.pas', 1, True, Place);
  Expect('from a file without marks', Path, 5);
end;

procedure TLineMarksTests.ANoteStaysWithItsMark;
var
  Again: TTyLineMarks;
  Before: Integer;
begin
  FMarks.Put(Path, 2);
  FMarks.Follow(Path, 'one'#10'two');
  Before := FMarks.Revision;
  FMarks.SetNote(Path, 2, 'a'#9'b');
  AssertTrue('a note is a change', FMarks.Revision > Before);
  Before := FMarks.Revision;
  FMarks.SetNote(Path, 2, 'a'#9'b');
  AssertEquals('the same one is not', Before, FMarks.Revision);
  FMarks.SetNote(Path, 9, 'nowhere');
  FMarks.SetNote(Other, 2, 'nowhere');
  AssertEquals('a line without a mark has none', '', FMarks.NoteOf(Path, 9));
  FMarks.Follow(Path, 'zero'#10'one'#10'two');
  AssertEquals('it moves along', 'a'#9'b', FMarks.NoteOf(Path, 3));
  Again := TTyLineMarks.Create;
  try
    Again.Restore(FMarks.Saved);
    AssertEquals('and comes back on one line', 'a b', Again.NoteOf(Path, 3));
    Again.Restore(['4'#9'0'#9 + Path + #9'text']);
    AssertEquals('an older record has none', '', Again.NoteOf(Path, 4));
    AssertEquals('but its mark', 1, Again.Count);
  finally
    Again.Free;
  end;
end;

procedure TLineMarksTests.SavedMarksComeBackWithTheirText;
var
  Again: TTyLineMarks;
  Found: TTyLineMarkArray;
begin
  FMarks.Put(Path, 2, 7);
  FMarks.Put(Path, 1);
  FMarks.Follow(Path, 'one'#10'  two'#9'x');
  Again := TTyLineMarks.Create;
  try
    Again.Restore(FMarks.Saved);
    Found := Again.MarksOf(Path);
    AssertEquals('both are back', 2, Length(Found));
    AssertEquals('in the order of the lines', 1, Found[0].Line);
    AssertEquals('the number', 7, Found[1].Tag);
    AssertEquals('the text', 'two x', Found[1].Text);
    Again.Restore(['', 'x'#9'1'#9'a', '3', '0'#9'-1'#9'a']);
    AssertEquals('broken lines are passed over', 0, Again.Count);
  finally
    Again.Free;
  end;
end;

procedure TLineMarksTests.AMarkFindsItsLineAfterAChangeElsewhere;
var
  Again: TTyLineMarks;
begin
  FMarks.Put(Path, 2);
  FMarks.Follow(Path, 'one'#10'two'#10'three');
  Again := TTyLineMarks.Create;
  try
    Again.Restore(FMarks.Saved);
    Again.Follow(Path, 'zero'#10'half'#10'one'#10'two'#10'three');
    AssertEquals('the mark is with its text', 4, Again.MarksOf(Path)[0].Line);
    Again.Restore(FMarks.Saved);
    Again.Follow(Path, 'one');
    AssertEquals('a line past the end is dropped', 0, Again.Count);
  finally
    Again.Free;
  end;
end;

procedure TLineMarksTests.FollowingTheSameTextCostsNothing;
var
  Text: UnicodeString;
begin
  Text := 'one'#10'two';
  AssertFalse('a file without marks', FMarks.Follow(Path, Text));
  FMarks.Put(Path, 1);
  AssertTrue('the first time', FMarks.Follow(Path, Text));
  AssertFalse('the same text', FMarks.Follow(Path, Text));
end;

initialization
  RegisterTest(TLineMarksTests);
end.
