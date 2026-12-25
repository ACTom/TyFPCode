unit sampletests;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  TGoodTests = class(TTestCase)
  published
    procedure Adds;
    procedure Subtracts;
    procedure Waits;
  end;

  TBadTests = class(TTestCase)
  published
    procedure Fails;
    procedure Raises;
    procedure IsLeftOut;
    procedure Passes;
  end;

  TDyingTests = class(TTestCase)
  published
    procedure ComesBefore;
    procedure Dies;
    procedure ComesAfter;
  end;

  TTalkingTests = class(TTestCase)
  published
    procedure Talks;
    procedure TalksAndFails;
  end;

  TSlowTests = class(TTestCase)
  published
    procedure Sleeps;
  end;

  THelper = class(TPersistent)
  published
    procedure IsNoTest;
  end;

implementation

procedure TGoodTests.Adds;
begin
  AssertEquals(4, 2 + 2);
end;

procedure TGoodTests.Subtracts;
begin
  AssertEquals(0, 2 - 2);
end;

procedure TGoodTests.Waits;
begin
  Sleep(300);
end;

procedure TBadTests.Fails;
begin
  AssertEquals('the sum <of> two', 5, 2 + 2);
end;

procedure TBadTests.Raises;
begin
  raise EConvertError.Create('not a number');
end;

procedure TBadTests.IsLeftOut;
begin
  Ignore('later');
end;

procedure TBadTests.Passes;
begin
  AssertTrue(True);
end;

procedure TDyingTests.ComesBefore;
begin
  AssertTrue(True);
end;

procedure TDyingTests.Dies;
begin
  Halt(7);
end;

procedure TDyingTests.ComesAfter;
begin
  AssertTrue(True);
end;

procedure TTalkingTests.Talks;
begin
  WriteLn('Every word counts.');
end;

procedure TTalkingTests.TalksAndFails;
begin
  WriteLn('Failing now.');
  Fail('as said');
end;

procedure TSlowTests.Sleeps;
begin
  Sleep(20000);
end;

procedure THelper.IsNoTest;
begin
end;

initialization
  RegisterTest(TGoodTests);
  RegisterTests([TBadTests, TDyingTests]);
  RegisterTest(TTalkingTests);
  RegisterTest('Slow', TSlowTests);

finalization
  WriteLn(StdErr, 'Heap dump by heaptrc unit');
end.
