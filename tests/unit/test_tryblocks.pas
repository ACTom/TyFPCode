unit test_tryblocks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.tryblocks;

type
  TTryBlockTests = class(TTestCase)
  private
    FLines: TStringArray;
    function LineAt(AIndex: Integer): UnicodeString;
    function Same(const AFrom, ATo: string): Boolean;
    procedure Look(const ALines: array of string);
  published
    procedure LinesOutsideShareNoBlock;
    procedure TheWayIntoABlockIsSeen;
    procedure LinesOfOneBlockAreTogether;
    procedure TheHandlerIsAPlaceOfItsOwn;
    procedure ABlockInsideABlockCounts;
    procedure TwoBlocksInARowAreTwo;
    procedure LoopsAndCasesDoNotMatter;
    procedure WordsInTextsAndCommentsDoNotCount;
    procedure ARecordInARoutineEndsNoBlock;
    procedure LinesThatDoNotExistAreRefused;
  end;

implementation

function TTryBlockTests.LineAt(AIndex: Integer): UnicodeString;
begin
  Result := UTF8Decode(FLines[AIndex]);
end;

procedure TTryBlockTests.Look(const ALines: array of string);
var
  Index: Integer;
begin
  SetLength(FLines, Length(ALines));
  for Index := 0 to High(ALines) do
    FLines[Index] := ALines[Index];
end;

function TTryBlockTests.Same(const AFrom, ATo: string): Boolean;

  function Find(const AText: string): Integer;
  begin
    for Result := 0 to High(FLines) do
      if Pos(AText, FLines[Result]) > 0 then
        Exit;
    Fail('there is no line ' + AText);
  end;

begin
  Result := SameTryBlock(@LineAt, Length(FLines), Find(AFrom), Find(ATo));
end;

procedure TTryBlockTests.LinesOutsideShareNoBlock;
begin
  Look(['procedure A;', 'begin', '  One;', '  try', '    Two;', '  finally',
    '    Three;', '  end;', '  Four;', 'end;']);
  AssertTrue('past the whole block', Same('One', 'Four'));
  AssertTrue('and back', Same('Four', 'One'));
  AssertTrue('to its beginning', Same('One', 'try'));
end;

procedure TTryBlockTests.TheWayIntoABlockIsSeen;
begin
  Look(['procedure A;', 'begin', '  One;', '  try', '    Two;', '  finally',
    '    Three;', '  end;', '  Four;', 'end;']);
  AssertFalse('in', Same('One', 'Two'));
  AssertFalse('out', Same('Two', 'Four'));
end;

procedure TTryBlockTests.LinesOfOneBlockAreTogether;
begin
  Look(['begin', '  try', '    One;', '    if Two then', '    begin',
    '      Three;', '    end;', '    Four;', '  except', '  end;', 'end.']);
  AssertTrue(Same('One', 'Four'));
  AssertTrue(Same('One', 'Three'));
end;

procedure TTryBlockTests.TheHandlerIsAPlaceOfItsOwn;
begin
  Look(['begin', '  try', '    One;', '  except', '    Two;', '    Three;',
    '  end;', 'end.']);
  AssertFalse('from the block to its handler', Same('One', 'Two'));
  AssertTrue('inside the handler', Same('Two', 'Three'));
end;

procedure TTryBlockTests.ABlockInsideABlockCounts;
begin
  Look(['begin', '  try', '    One;', '    try', '      Two;',
    '    finally', '      Three;', '    end;', '    Four;', '  finally',
    '  end;', 'end.']);
  AssertFalse(Same('One', 'Two'));
  AssertTrue(Same('One', 'Four'));
end;

procedure TTryBlockTests.TwoBlocksInARowAreTwo;
begin
  Look(['begin', '  try', '    One;', '  finally', '  end;', '  try',
    '    Two;', '  finally', '  end;', 'end.']);
  AssertFalse(Same('One', 'Two'));
end;

procedure TTryBlockTests.LoopsAndCasesDoNotMatter;
begin
  Look(['begin', '  One;', '  case A of', '    1: Two;', '  end;',
    '  repeat', '    Three;', '  until B;', '  asm', '    nop', '  end;',
    '  Four;', 'end.']);
  AssertTrue(Same('One', 'Two'));
  AssertTrue(Same('Three', 'Four'));
end;

procedure TTryBlockTests.WordsInTextsAndCommentsDoNotCount;
begin
  Look(['begin', '  One(''try'');', '  // try', '  { try', '  finally }',
    '  Two;', 'end.']);
  AssertTrue(Same('One', 'Two'));
end;

procedure TTryBlockTests.ARecordInARoutineEndsNoBlock;
begin
  Look(['type', '  TA = class', '    procedure B;', '  end;',
    '  TB = class of TA;', '  TC = class;', 'procedure TA.B;', 'type',
    '  TD = record', '    E: Integer;', '  end;', 'begin', '  try',
    '    One;', '    Two;', '  finally', '  end;', '  Three;', 'end;']);
  AssertTrue(Same('One', 'Two'));
  AssertFalse(Same('Two', 'Three'));
end;

procedure TTryBlockTests.LinesThatDoNotExistAreRefused;
begin
  Look(['begin', '  One;', 'end.']);
  AssertFalse(SameTryBlock(@LineAt, Length(FLines), 1, 7));
  AssertFalse(SameTryBlock(@LineAt, Length(FLines), -1, 1));
end;

initialization
  RegisterTest(TTryBlockTests);
end.
