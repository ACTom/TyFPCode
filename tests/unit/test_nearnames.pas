unit test_nearnames;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.nearnames,
  test_support;

type
  TNearNamesTests = class(TTestCase)
  private
    FLines: TStringArray;
    FPlace: TTyNearPlace;
    function LineAt(AIndex: Integer): UnicodeString;
    function Names: string;
    function ReadingMs: Int64;
    procedure Look(const AText: string);
  published
    procedure ParametersAndVariablesAreNear;
    procedure TheClassOfAMethodIsTold;
    procedure AFunctionHasItsResult;
    procedure ANestedRoutineSeesTheOuterOne;
    procedure WhatANestedRoutineDeclaredEndsWithIt;
    procedure AFinishedRoutineIsNotNear;
    procedure UnfinishedCodeDoesNotMatter;
    procedure ConstantsAndTypesCount;
    procedure RecordsInDeclarationsAreSkipped;
    procedure AForwardRoutineHasNoBody;
    procedure CommentsAndTextsAreNoDeclarations;
    procedure TheInnerNameHidesTheOuter;
    procedure OutsideARoutineNothingIsNear;
    procedure ALongRoutineIsReadInTime;
  end;

implementation

function TNearNamesTests.LineAt(AIndex: Integer): UnicodeString;
begin
  Result := UTF8Decode(FLines[AIndex]);
end;

procedure TNearNamesTests.Look(const AText: string);
var
  Before: string;
  Line: Integer;
begin
  Before := Copy(AText, 1, Pos('|', AText) - 1);
  FLines := string(StringReplace(AText, '|', '', [])).Split([#10]);
  Line := Length(Before.Split([#10])) - 1;
  FPlace := NamesNear(@LineAt, Line, Length(Before) -
    LastDelimiter(#10, Before));
end;

function TNearNamesTests.Names: string;
var
  Name: TTyNearName;
begin
  Result := '';
  for Name in FPlace.Names do
    Result := Result + Name.Name + ' ';
end;

procedure TNearNamesTests.ParametersAndVariablesAreNear;
begin
  Look('procedure Go(const AName: string; A, B: Integer = 5);'#10'var'#10 +
    '  i, j, sum: Integer;'#10'  Items: array of string;'#10'begin'#10 +
    '  s|'#10'end;');
  AssertEquals('AName A B i j sum Items ', Names);
  AssertEquals('AName: string', FPlace.Names[0].Declaration);
  AssertEquals('B: Integer', FPlace.Names[2].Declaration);
  AssertEquals('Items: array of string', FPlace.Names[6].Declaration);
  AssertEquals('it is no method', '', FPlace.Owner);
end;

procedure TNearNamesTests.TheClassOfAMethodIsTold;
begin
  Look('procedure TForm1.Button1Click(Sender: TObject);'#10'begin'#10'  |');
  AssertEquals('TForm1', FPlace.Owner);
  AssertEquals('Self Sender ', Names);
  Look('class function TOuter.TInner.Make: TInner; static;'#10'begin'#10 +
    '  |');
  AssertEquals('TOuter.TInner', FPlace.Owner);
end;

procedure TNearNamesTests.AFunctionHasItsResult;
begin
  Look('function Half(A: Integer): Integer; inline;'#10'begin'#10'  R|');
  AssertEquals('A Result ', Names);
  AssertEquals('Result: Integer', FPlace.Names[1].Declaration);
end;

procedure TNearNamesTests.ANestedRoutineSeesTheOuterOne;
begin
  Look('procedure Outer(A: Integer);'#10'var'#10'  Count: Integer;'#10#10 +
    '  procedure Inner(B: string);'#10'  var'#10'    Deep: Integer;'#10 +
    '  begin'#10'    |'#10'  end;'#10#10'begin'#10'end;');
  AssertEquals('A Count Inner B Deep ', Names);
  AssertTrue('its brackets open', FPlace.Names[2].TakesParameters);
end;

procedure TNearNamesTests.WhatANestedRoutineDeclaredEndsWithIt;
begin
  Look('procedure Outer(A: Integer);'#10'var'#10'  Count: Integer;'#10#10 +
    '  procedure Inner(B: string);'#10'  var'#10'    Deep: Integer;'#10 +
    '  begin'#10'    case Deep of'#10'      1: Deep := 2;'#10'    end;'#10 +
    '  end;'#10#10'begin'#10'  |'#10'end;');
  AssertEquals('A Count Inner ', Names);
end;

procedure TNearNamesTests.AFinishedRoutineIsNotNear;
begin
  Look('procedure Go(A: Integer);'#10'begin'#10'  try'#10'  finally'#10 +
    '  end;'#10'end;'#10#10'|');
  AssertEquals('', Names);
end;

procedure TNearNamesTests.UnfinishedCodeDoesNotMatter;
begin
  Look('procedure Go(A: Integer);'#10'var'#10'  sum: Integer;'#10'begin'#10 +
    '  sum := (1 + ;'#10'  for i := 1 to'#10'  if sum = then begin'#10 +
    '    s|');
  AssertEquals('A sum ', Names);
  Look('procedure Go(A: Integer);'#10'var'#10'  sum: Integer;'#10 +
    '  s|'#10'begin'#10'end;');
  AssertEquals('while it is declared', 'A sum ', Names);
end;

procedure TNearNamesTests.ConstantsAndTypesCount;
begin
  Look('procedure Go;'#10'const'#10'  Most = 5;'#10 +
    '  Names: array[0..1] of string = (''a;'', ''b'');'#10'type'#10 +
    '  TPair = record'#10'    X, Y: Integer;'#10'  end;'#10 +
    '  TKind = (kOne, kTwo);'#10'begin'#10'  |');
  AssertEquals('Most Names TPair TKind ', Names);
end;

procedure TNearNamesTests.RecordsInDeclarationsAreSkipped;
begin
  Look('procedure Go;'#10'var'#10'  Pair: record'#10'    X, Y: Integer;'#10 +
    '  end;'#10'  Call: procedure(A: Integer) of object;'#10 +
    '  After: Boolean;'#10'begin'#10'  |');
  AssertEquals('Pair Call After ', Names);
end;

procedure TNearNamesTests.AForwardRoutineHasNoBody;
begin
  Look('procedure Outer;'#10'  procedure Later(A: Integer); forward;'#10 +
    'var'#10'  Count: Integer;'#10'begin'#10'  |');
  AssertEquals('Later Count ', Names);
end;

procedure TNearNamesTests.CommentsAndTextsAreNoDeclarations;
begin
  Look('procedure Go;'#10'var'#10'  { Old: Integer; }'#10 +
    '  // Older: Integer;'#10'  Count: Integer;'#10'begin'#10 +
    '  Write(''end; begin'');'#10'  |');
  AssertEquals('Count ', Names);
end;

procedure TNearNamesTests.TheInnerNameHidesTheOuter;
begin
  Look('procedure Outer(A: Integer);'#10'  procedure Inner(A: string);'#10 +
    '  begin'#10'    |');
  AssertEquals('Inner A ', Names);
  AssertEquals('A: string', FPlace.Names[1].Declaration);
end;

procedure TNearNamesTests.OutsideARoutineNothingIsNear;
begin
  Look('unit a;'#10'interface'#10'type'#10'  TA = class'#10 +
    '    procedure B(C: Integer);'#10'    |'#10'  end;');
  AssertEquals('', Names);
  Look('|');
  AssertEquals('', Names);
end;

function TNearNamesTests.ReadingMs: Int64;
var
  Since: QWord;
begin
  Since := GetTickCount64;
  FPlace := NamesNear(@LineAt, High(FLines), 3);
  Result := GetTickCount64 - Since;
end;

procedure TNearNamesTests.ALongRoutineIsReadInTime;
var
  Index: Integer;
  Spent: Int64;
  Text: string;
begin
  Text := 'procedure Go(A: Integer);'#10'var'#10'  sum: Integer;'#10 +
    'begin'#10;
  for Index := 1 to 1000 do
    Text := Text + '  if A > 5 then begin sum := sum + A; end;'#10;
  FLines := string(Text + '  s').Split([#10]);
  Spent := FastestMs(@ReadingMs, 40);
  AssertEquals('A sum ', Names);
  AssertTrue('a thousand lines in 40 ms: ' + IntToStr(Spent), Spent < 40);
end;

initialization
  RegisterTest(TNearNamesTests);
end.
