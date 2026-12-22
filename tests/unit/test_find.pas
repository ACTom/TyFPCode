unit test_find;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.find;

type
  TFindTests = class(TTestCase)
  private
    FFinder: TTyFinder;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnEmptyNeedleMatchesNothing;
    procedure FindNextReportsLineAndColumnOneBased;
    procedure FindNextAdvancesPastThePreviousMatch;
    procedure FindNextWrapsToTheStart;
    procedure FindPreviousWalksBackwardsAndWraps;
    procedure CaseSensitivityIsOptional;
    procedure LettersBeyondAsciiFoldTheirCaseToo;
    procedure FindAllGivesEveryMatchItsLineAndColumn;
    procedure WholeWordRejectsAnEmbeddedMatch;
    procedure WholeWordRejectsAMatchThatEndsInsideAWord;
    procedure WholeWordRejectsAMatchThatStartsInsideAWord;
    procedure WholeWordAcceptsAMatchAtEitherEndOfTheText;
    procedure CountAllDoesNotCountOverlappingMatchesTwice;
    procedure CountAllCountsEveryMatchWithoutMoving;
    procedure ReplaceOneReplacesExactlyOneOccurrence;
    procedure ReplaceAllReplacesEveryOccurrence;
    procedure ReplaceAllWithALongerNeedleDoesNotRescanItsOwnOutput;
  end;

implementation

const
  Haystack =
    'unit sample;'#10 +
    'interface'#10 +
    'var Sample: Integer;'#10 +
    'implementation'#10 +
    'begin Sample := Sample + 1; end.'#10;

procedure TFindTests.SetUp;
begin
  inherited SetUp;
  FFinder := TTyFinder.Create;
  FFinder.Text := UnicodeString(Haystack);
end;

procedure TFindTests.TearDown;
begin
  FFinder.Free;
  FFinder := nil;
  inherited TearDown;
end;

procedure TFindTests.AnEmptyNeedleMatchesNothing;
var
  Match: TTyFindMatch;
begin
  AssertFalse('an empty needle finds nothing',
    FFinder.FindNext('', [], 1, 1, Match));
  AssertFalse('backwards either',
    FFinder.FindPrevious('', [], 5, 1, Match));
  AssertEquals('and counts nothing', 0, FFinder.CountAll('', []));
  AssertEquals('and replaces nothing', 0,
    FFinder.ReplaceAll('', UnicodeString('x'), []));
end;

procedure TFindTests.FindNextReportsLineAndColumnOneBased;
var
  Match: TTyFindMatch;
begin
  AssertTrue('the first match is found',
    FFinder.FindNext('Sample', [tfoCaseSensitive], 1, 1, Match));
  AssertEquals('on line 3', 3, Match.Line);
  AssertEquals('at column 5', 5, Match.Column);
  AssertEquals('with the needle length', 6, Match.Length);
end;

procedure TFindTests.FindNextAdvancesPastThePreviousMatch;
var
  Match: TTyFindMatch;
begin
  AssertTrue('the first match is found',
    FFinder.FindNext('Sample', [tfoCaseSensitive], 1, 1, Match));
  AssertTrue('the second match is found',
    FFinder.FindNext('Sample', [tfoCaseSensitive], Match.Line,
    Match.Column + 1, Match));
  AssertEquals('on line 5', 5, Match.Line);
  AssertEquals('at column 7', 7, Match.Column);
  AssertTrue('the third match is found',
    FFinder.FindNext('Sample', [tfoCaseSensitive], Match.Line,
    Match.Column + 1, Match));
  AssertEquals('still on line 5', 5, Match.Line);
  AssertEquals('at the later column', 17, Match.Column);
end;

procedure TFindTests.FindNextWrapsToTheStart;
var
  Match: TTyFindMatch;
begin
  AssertTrue('searching past the last match wraps',
    FFinder.FindNext('unit', [], 5, 1, Match));
  AssertEquals('back to line 1', 1, Match.Line);
  AssertEquals('at column 1', 1, Match.Column);
end;

procedure TFindTests.FindPreviousWalksBackwardsAndWraps;
var
  Match: TTyFindMatch;
begin
  AssertTrue('searching backwards from the end finds the last match',
    FFinder.FindPrevious('Sample', [tfoCaseSensitive], 5, 40, Match));
  AssertEquals('on line 5', 5, Match.Line);
  AssertEquals('at the later column', 17, Match.Column);
  AssertTrue('searching backwards again finds the one before it',
    FFinder.FindPrevious('Sample', [tfoCaseSensitive], Match.Line,
    Match.Column, Match));
  AssertEquals('still on line 5', 5, Match.Line);
  AssertEquals('at the earlier column', 7, Match.Column);
  AssertTrue('searching backwards from the start wraps',
    FFinder.FindPrevious('unit', [], 1, 1, Match));
  AssertEquals('to the only match', 1, Match.Line);
end;

procedure TFindTests.CaseSensitivityIsOptional;
var
  Match: TTyFindMatch;
begin
  AssertTrue('an insensitive search matches a different case',
    FFinder.FindNext('sample', [], 1, 1, Match));
  AssertEquals('the first insensitive match is the unit name', 1,
    Match.Line);
  AssertEquals('at the declaration column', 6, Match.Column);
  AssertTrue('a sensitive search for the same lower-case needle',
    FFinder.FindNext('sample', [tfoCaseSensitive], 1, 1, Match));
  AssertEquals('lands on the lower-case one', 1, Match.Line);
  AssertEquals('at the same column', 6, Match.Column);
  AssertTrue('a sensitive search for the capitalised needle skips it',
    FFinder.FindNext('Sample', [tfoCaseSensitive], 1, 1, Match));
  AssertEquals('and lands on the declaration', 3, Match.Line);
end;

procedure TFindTests.LettersBeyondAsciiFoldTheirCaseToo;
var
  Match: TTyFindMatch;
begin
  FFinder.Text := UnicodeString('x ') + WideChar($00E9) + 't' +
    WideChar($00E9);
  AssertTrue('a lower case letter answers its capital',
    FFinder.FindNext(UnicodeString(WideChar($00C9)) + 'T', [], 1, 1, Match));
  AssertEquals('where it stands', 3, Match.Column);
  AssertFalse('unless the case counts',
    FFinder.FindNext(UnicodeString(WideChar($00C9)) + 'T',
    [tfoCaseSensitive], 1, 1, Match));
end;

procedure TFindTests.FindAllGivesEveryMatchItsLineAndColumn;
var
  Matches: TTyFindMatches;
begin
  Matches := FFinder.FindAll('sample', []);
  AssertEquals('all four are found', 4, Length(Matches));
  AssertEquals('the first line', 1, Matches[0].Line);
  AssertEquals('the first column', 6, Matches[0].Column);
  AssertEquals('the second line', 3, Matches[1].Line);
  AssertEquals('the second column', 5, Matches[1].Column);
  AssertEquals('two share a line', 5, Matches[2].Line);
  AssertEquals('two share a line', 5, Matches[3].Line);
  AssertEquals('the last column', 17, Matches[3].Column);
  AssertEquals('an empty needle finds nothing', 0,
    Length(FFinder.FindAll('', [])));
end;

procedure TFindTests.WholeWordRejectsAnEmbeddedMatch;
var
  Match: TTyFindMatch;
begin
  AssertTrue('a substring matches without the option',
    FFinder.FindNext('ampl', [], 1, 1, Match));
  AssertFalse('and is rejected with it',
    FFinder.FindNext('ampl', [tfoWholeWord], 1, 1, Match));
  AssertTrue('a whole word still matches',
    FFinder.FindNext('Sample', [tfoWholeWord, tfoCaseSensitive], 1, 1,
    Match));
  AssertEquals('on line 3', 3, Match.Line);
  AssertEquals('at column 5', 5, Match.Column);
end;

procedure TFindTests.WholeWordRejectsAMatchThatEndsInsideAWord;
var
  Match: TTyFindMatch;
begin
  AssertTrue('a prefix of a word matches without the option',
    FFinder.FindNext('Sam', [tfoCaseSensitive], 1, 1, Match));
  AssertEquals('on line 3', 3, Match.Line);
  AssertFalse('and is rejected with it, on its right edge alone',
    FFinder.FindNext('Sam', [tfoWholeWord, tfoCaseSensitive], 1, 1, Match));
end;

procedure TFindTests.WholeWordRejectsAMatchThatStartsInsideAWord;
var
  Match: TTyFindMatch;
begin
  AssertTrue('a suffix of a word matches without the option',
    FFinder.FindNext('ple', [tfoCaseSensitive], 1, 1, Match));
  AssertEquals('inside the unit name on line 1', 1, Match.Line);
  AssertEquals('at the column after its first three letters', 9,
    Match.Column);
  AssertFalse('and is rejected with it, on its left edge alone',
    FFinder.FindNext('ple', [tfoWholeWord, tfoCaseSensitive], 1, 1, Match));
end;

procedure TFindTests.CountAllDoesNotCountOverlappingMatchesTwice;
var
  Finder: TTyFinder;
begin
  Finder := TTyFinder.Create;
  try
    Finder.Text := UnicodeString('aaaa');
    AssertEquals('a self-overlapping needle counts without overlapping', 2,
      Finder.CountAll('aa', [tfoCaseSensitive]));
    Finder.Text := UnicodeString('aaaaa');
    AssertEquals('and the odd character is not a third match', 2,
      Finder.CountAll('aa', [tfoCaseSensitive]));
  finally
    Finder.Free;
  end;
end;

procedure TFindTests.WholeWordAcceptsAMatchAtEitherEndOfTheText;
var
  Finder: TTyFinder;
  Match: TTyFindMatch;
begin
  Finder := TTyFinder.Create;
  try
    Finder.Text := UnicodeString('one two');
    AssertTrue('a whole word at the very start matches',
      Finder.FindNext('one', [tfoWholeWord], 1, 1, Match));
    AssertEquals('at column 1', 1, Match.Column);
    AssertTrue('a whole word at the very end matches',
      Finder.FindNext('two', [tfoWholeWord], 1, 2, Match));
    AssertEquals('at column 5', 5, Match.Column);
  finally
    Finder.Free;
  end;
end;

procedure TFindTests.CountAllCountsEveryMatchWithoutMoving;
begin
  AssertEquals('four case-insensitive matches', 4,
    FFinder.CountAll('sample', []));
  AssertEquals('three case-sensitive ones', 3,
    FFinder.CountAll('Sample', [tfoCaseSensitive]));
  AssertEquals('and one whole-word case-sensitive one on its own line', 1,
    FFinder.CountAll('sample', [tfoWholeWord, tfoCaseSensitive]));
  AssertEquals('the text is unchanged by counting',
    UnicodeString(Haystack), FFinder.Text);
end;

procedure TFindTests.ReplaceOneReplacesExactlyOneOccurrence;
var
  Match: TTyFindMatch;
begin
  AssertTrue('the match is found',
    FFinder.FindNext('Sample', [tfoCaseSensitive], 1, 1, Match));
  AssertTrue('replacing it succeeds',
    FFinder.ReplaceOne(Match, UnicodeString('Renamed')));
  AssertEquals('one occurrence is gone', 2,
    FFinder.CountAll('Sample', [tfoCaseSensitive]));
  AssertEquals('and the replacement is present', 1,
    FFinder.CountAll('Renamed', [tfoCaseSensitive]));
end;

procedure TFindTests.ReplaceAllReplacesEveryOccurrence;
begin
  AssertEquals('three occurrences are replaced', 3,
    FFinder.ReplaceAll('Sample', UnicodeString('Renamed'),
    [tfoCaseSensitive]));
  AssertEquals('none remain', 0,
    FFinder.CountAll('Sample', [tfoCaseSensitive]));
  AssertEquals('and every replacement is present', 3,
    FFinder.CountAll('Renamed', [tfoCaseSensitive]));
  AssertEquals('the lower-case one was left alone', 1,
    FFinder.CountAll('sample', [tfoCaseSensitive]));
end;

procedure TFindTests.ReplaceAllWithALongerNeedleDoesNotRescanItsOwnOutput;
begin
  AssertEquals('every occurrence is replaced once', 3,
    FFinder.ReplaceAll('Sample', UnicodeString('SampleSample'),
    [tfoCaseSensitive]));
  AssertEquals('the replacement is not itself replaced', 6,
    FFinder.CountAll('Sample', [tfoCaseSensitive]));
end;

initialization
  RegisterTest(TFindTests);

end.
