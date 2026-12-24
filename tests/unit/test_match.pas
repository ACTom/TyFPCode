unit test_match;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.match;

type
  TMatchTests = class(TTestCase)
  private
    procedure Check(const AText, ATyped: string; AKind: TTyMatchKind);
  published
    procedure AStartMatchesWhateverItsCase;
    procedure HumpsMatchByTheirFirstLetters;
    procedure SeveralLettersOfAHumpMayBeTyped;
    procedure AMiddleNeedsThreeLetters;
    procedure WhatDoesNotMatch;
  end;

implementation

procedure TMatchTests.Check(const AText, ATyped: string;
  AKind: TTyMatchKind);
begin
  AssertEquals(ATyped + ' in ' + AText, Ord(AKind),
    Ord(MatchOf(AText, ATyped)));
end;

procedure TMatchTests.AStartMatchesWhateverItsCase;
begin
  Check('GetFileName', 'get', tmkStart);
  Check('GetFileName', 'GETFILENAME', tmkStart);
  Check('GetFileName', '', tmkStart);
end;

procedure TMatchTests.HumpsMatchByTheirFirstLetters;
begin
  Check('GetFileName', 'gfn', tmkHumps);
  Check('GetFileName', 'fn', tmkHumps);
  Check('file_name_of', 'fno', tmkHumps);
  Check('THTMLWriter', 'hw', tmkHumps);
  Check('UTF8Encode', 'u8e', tmkHumps);
end;

procedure TMatchTests.SeveralLettersOfAHumpMayBeTyped;
begin
  Check('GetFileName', 'gfina', tmkHumps);
  Check('GetFileName', 'filen', tmkHumps);
  Check('GetFileName', 'gename', tmkHumps);
end;

procedure TMatchTests.AMiddleNeedsThreeLetters;
begin
  Check('GetFileName', 'ena', tmkMiddle);
  Check('GetFileName', 'en', tmkNone);
end;

procedure TMatchTests.WhatDoesNotMatch;
begin
  Check('GetFileName', 'gnf', tmkNone);
  Check('GetFileName', 'x', tmkNone);
  Check('Get', 'GetFile', tmkNone);
  Check('', 'a', tmkNone);
end;

initialization
  RegisterTest(TMatchTests);

end.
