unit test_parameters;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.parameters;

type
  TParameterTests = class(TTestCase)
  private
    function Part(const ADeclaration: string; AIndex: Integer): string;
    procedure Check(const AInside: string; AIndex: Integer);
  published
    procedure CommasCountTheParameters;
    procedure WhatIsInsideDoesNotCount;
    procedure TheCallEndsWithItsBracket;
    procedure TheDeclarationIsSplit;
    procedure TheRoutineThatFitsIsShown;
  end;

implementation

procedure TParameterTests.Check(const AInside: string; AIndex: Integer);
var
  Index: Integer;
begin
  AssertTrue(AInside + ' is inside', ParameterAt(AInside, Index));
  AssertEquals(AInside, AIndex, Index);
end;

function TParameterTests.Part(const ADeclaration: string;
  AIndex: Integer): string;
begin
  with ParametersOf(ADeclaration)[AIndex] do
    Result := Copy(ADeclaration, Start, Length);
end;

procedure TParameterTests.CommasCountTheParameters;
begin
  Check('', 0);
  Check('1', 0);
  Check('1,', 1);
  Check('1, 2, '#10'  3', 2);
end;

procedure TParameterTests.WhatIsInsideDoesNotCount;
begin
  Check('Max(1, 2), ', 1);
  Check('Items[1, 2]', 0);
  Check('''a, b)'', ', 1);
  Check('{ one, two) } 1, ', 1);
  Check('1, // two, three)'#10'  2', 1);
end;

procedure TParameterTests.TheCallEndsWithItsBracket;
var
  Index: Integer;
begin
  AssertFalse(ParameterAt('1, 2)', Index));
  AssertFalse('a statement ends too', ParameterAt('1;', Index));
end;

procedure TParameterTests.TheDeclarationIsSplit;
const
  Declared = 'Add(const A, B: string; var C: Integer = 5): Boolean';
begin
  AssertEquals(3, Length(ParametersOf(Declared)));
  AssertEquals('const A', Part(Declared, 0));
  AssertEquals('B: string', Part(Declared, 1));
  AssertEquals('var C: Integer = 5', Part(Declared, 2));
  AssertEquals('none', 0, Length(ParametersOf('Run: Boolean')));
  AssertEquals('none in its brackets', 0, Length(ParametersOf('Run()')));
  AssertEquals('an index', 'AIndex: Integer',
    Part('Items[AIndex: Integer]: string', 0));
end;

procedure TParameterTests.TheRoutineThatFitsIsShown;
begin
  AssertEquals(1, FittingRoutine(['A(B: C)', 'A(B, C: D)'], 1, 0));
  AssertEquals('the chosen one stays while it fits', 1,
    FittingRoutine(['A(B: C)', 'A(B, C: D)'], 0, 1));
  AssertEquals('none fits', 0, FittingRoutine(['A(B: C)'], 5, 0));
end;

initialization
  RegisterTest(TParameterTests);

end.
