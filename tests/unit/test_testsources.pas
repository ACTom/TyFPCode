unit test_testsources;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.test.sources;

type
  TTestSourceTests = class(TTestCase)
  private
    function Shown(const ATexts: array of UnicodeString): string;
  published
    procedure RegisteredClassesGiveTheirPublishedMethods;
    procedure WhatIsNotRegisteredIsLeftOut;
    procedure MethodsOfAnAncestorCount;
    procedure ThePlaceIsTheBody;
    procedure OrdinaryClassesAreNoTests;
    procedure TheRunnerIsTold;
    procedure TheJobReadsTheSampleProgram;
  end;

implementation

uses
  test_support;

const
  Simple: UnicodeString = 'unit a;'#10'interface'#10'type'#10 +
    '  TFirst = class(TTestCase)'#10'  private'#10 +
    '    FCount: Integer;'#10'    procedure Hidden;'#10 +
    '  protected'#10'    procedure SetUp; override;'#10'  published'#10 +
    '    procedure One;'#10'    procedure Two;'#10 +
    '    procedure Takes(ACount: Integer);'#10'  end;'#10 +
    'implementation'#10'procedure TFirst.Hidden;'#10'begin'#10'end;'#10 +
    'procedure TFirst.One;'#10'begin'#10'end;'#10 +
    'procedure TFirst.Two;'#10'begin'#10'end;'#10;

function TTestSourceTests.Shown(
  const ATexts: array of UnicodeString): string;
var
  Index: Integer;
  Place: TTyTestPlace;
  Units: TTyTestUnits;
begin
  Units := nil;
  SetLength(Units, Length(ATexts));
  for Index := 0 to High(ATexts) do
    Units[Index] := ScanTests(ATexts[Index], 'u' + IntToStr(Index));
  Result := '';
  for Place in RegisteredTests(Units) do
    Result := Result + Format('%s.%s %s:%d-%d|', [Place.Suite, Place.Name,
      Place.Path, Place.Line, Place.LastLine]);
end;

procedure TTestSourceTests.RegisteredClassesGiveTheirPublishedMethods;
begin
  AssertEquals('TFirst.One u0:19-21|TFirst.Two u0:22-24|', Shown([Simple +
    'initialization'#10'  RegisterTest(TFirst);'#10'end.']));
  AssertEquals('several at once, some of them unknown',
    'TFirst.One u0:19-21|TFirst.Two u0:22-24|', Shown([Simple +
    'initialization'#10'  RegisterTests([TFirst, TGone]);'#10'end.']));
end;

procedure TTestSourceTests.WhatIsNotRegisteredIsLeftOut;
begin
  AssertEquals('', Shown([Simple + 'end.']));
end;

procedure TTestSourceTests.MethodsOfAnAncestorCount;
begin
  AssertEquals('TSecond.Three u1:8-10|TSecond.One u0:19-21|' +
    'TSecond.Two u0:22-25|',
    Shown([Simple + 'end.', 'unit b;'#10'interface'#10'type'#10 +
    '  TSecond = class(TFirst)'#10'  published'#10 +
    '    procedure Three;'#10'  end;'#10'procedure TSecond.Three;'#10 +
    'begin'#10'end;'#10'initialization'#10 +
    '  RegisterTest(''Group'', TSecond);'#10'end.']));
end;

procedure TTestSourceTests.ThePlaceIsTheBody;
begin
  AssertEquals('without a body it is the declaration', 'TOnly.Here u0:3-3|',
    Shown(['type'#10'  TOnly = class(TMyTestCase)'#10 +
    '    procedure Here;'#10'  end;'#10'RegisterTest(TOnly);']));
end;

procedure TTestSourceTests.OrdinaryClassesAreNoTests;
begin
  AssertEquals('', Shown(['type'#10'  TForward = class;'#10 +
    '  TKind = class of TObject;'#10'  THelper = class(TPersistent)'#10 +
    '  published'#10'    procedure IsNoTest;'#10'  end;'#10 +
    'RegisterTest(THelper);']));
end;

procedure TTestSourceTests.TheRunnerIsTold;
begin
  AssertTrue(TestRunnerOf('program a; uses SysUtils, ConsoleTestRunner;') =
    trkConsole);
  AssertTrue(TestRunnerOf('program a; uses GuiTestRunner, Forms;') =
    trkWindow);
  AssertTrue(TestRunnerOf('program a; uses Forms; // consoletestrunner') =
    trkNone);
end;

procedure TTestSourceTests.TheJobReadsTheSampleProgram;
var
  Job: TTyTestSourceJob;
  Path: string;
begin
  Path := TestsDirectory + 'fixtures' + PathDelim + 'testing' + PathDelim;
  Job := TTyTestSourceJob.Create('key', [Path + 'sample.lpr',
    Path + 'sampletests.pas', Path + 'gone.pas']);
  try
    Job.Run;
    AssertEquals('as many as the program lists', 13, Length(Job.Found));
    AssertEquals('Adds', Job.Found[0].Name);
    AssertEquals('TGoodTests', Job.Found[0].Suite);
    AssertTrue(Job.Found[0].Line > 40);
  finally
    Job.Free;
  end;
end;

initialization
  RegisterTest(TTestSourceTests);
end.
