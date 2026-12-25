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
    procedure OnlyHandlersCountForABroadProgram;
    procedure ALineInsideAStatementBeginsNone;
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

procedure TTryBlockTests.OnlyHandlersCountForABroadProgram;
begin
  Look(['begin', '  a;', '  try', '    b;', '    c;', '  except',
    '    d;', '    e;', '  end;', '  f;', 'end;']);
  AssertTrue('into the body', SameHandler(@LineAt, 11, 1, 3));
  AssertTrue('out of it', SameHandler(@LineAt, 11, 4, 9));
  AssertFalse('into the handler', SameHandler(@LineAt, 11, 1, 6));
  AssertFalse('from the body into it', SameHandler(@LineAt, 11, 3, 6));
  AssertTrue('within it', SameHandler(@LineAt, 11, 6, 7));
  AssertFalse('out of the handler', SameHandler(@LineAt, 11, 7, 9));
end;

procedure TTryBlockTests.ALineInsideAStatementBeginsNone;
const
  Begins: array[0..14] of Boolean = (True, True, False, False, True, True,
    True, False, True, True, True, True, True, True, True);
var
  Index: Integer;
begin
  Look(['begin', '  Work(1,', '    2 +', '    3);', '  { a; b }',
    '  if A then', '    B', '      .C', '  else', '    D;', '  repeat',
    '    E', '  until F;', '  Text := ''x;''; // and', 'end;']);
  for Index := 0 to High(Begins) do
    AssertEquals(FLines[Index], Begins[Index], BeginsStatement(@LineAt,
      Length(FLines), Index));
  AssertFalse(BeginsStatement(@LineAt, 3, 3));
  AssertFalse(BeginsStatement(@LineAt, 3, -1));
end;

initialization
  RegisterTest(TTryBlockTests);
end.
