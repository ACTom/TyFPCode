unit test_testcatalog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.test.catalog;

type
  TTestCatalogTests = class(TTestCase)
  published
    procedure SameTestUnderTwoContextsKeepsTwoVariants;
    procedure ResultOnOneVariantNeverTouchesTheOther;
    procedure StableIdLookupFindsByName;
    procedure UnknownIdRefusesByName;
  end;

implementation

procedure TTestCatalogTests.SameTestUnderTwoContextsKeepsTwoVariants;
var
  Catalog: TTyTestCatalog;
  TestId: string;
begin
  Catalog := TTyTestCatalog.Create;
  try
    TestId := Catalog.RegisterTest('demo.lpi', 'tests.exe', 'TMathTests', 'Adds', 'ctx-a');
    Catalog.RegisterTest('demo.lpi', 'tests.exe', 'TMathTests', 'Adds', 'ctx-b');
    AssertTrue('the first variant exists', Catalog.HasVariant(TestId, 'ctx-a'));
    AssertTrue('the second variant exists', Catalog.HasVariant(TestId, 'ctx-b'));
    AssertTrue('two contexts keep two variants', Catalog.VariantCount(TestId) = 2);
  finally
    Catalog.Free;
  end;
end;

procedure TTestCatalogTests.ResultOnOneVariantNeverTouchesTheOther;
var
  Catalog: TTyTestCatalog;
  TestId: string;
begin
  Catalog := TTyTestCatalog.Create;
  try
    TestId := Catalog.RegisterTest('demo.lpi', 'tests.exe', 'TMathTests', 'Adds', 'ctx-a');
    Catalog.RegisterTest('demo.lpi', 'tests.exe', 'TMathTests', 'Adds', 'ctx-b');
    Catalog.NoteResult(TestId, 'ctx-a', 'passed');
    AssertEquals('the first variant keeps its result', 'passed', Catalog.ResultFor(TestId, 'ctx-a'));
    AssertEquals('the second variant stays without result', '', Catalog.ResultFor(TestId, 'ctx-b'));
  finally
    Catalog.Free;
  end;
end;

procedure TTestCatalogTests.StableIdLookupFindsByName;
var
  Catalog: TTyTestCatalog;
  Found: TTyTestEntry;
  TestId: string;
begin
  Catalog := TTyTestCatalog.Create;
  try
    TestId := Catalog.RegisterTest('demo.lpi', 'tests.exe', 'TMathTests', 'Adds', 'ctx-a');
    AssertTrue('the stable id reads back', Catalog.FindTest(TestId, Found));
    AssertEquals('the suite survives', 'TMathTests', Found.SuiteName);
    AssertEquals('the method survives', 'Adds', Found.MethodName);
  finally
    Catalog.Free;
  end;
end;

procedure TTestCatalogTests.UnknownIdRefusesByName;
var
  Catalog: TTyTestCatalog;
  Found: TTyTestEntry;
  Reason: string;
begin
  Catalog := TTyTestCatalog.Create;
  try
    AssertFalse('an unknown id refuses', Catalog.FindTest('no-such-test', Found));
    AssertFalse('an unknown variant refuses',
      Catalog.TryVariant('no-such-test', 'ctx-a', Reason));
    AssertTrue('the refusal names the id', Pos('no-such-test', Reason) > 0);
  finally
    Catalog.Free;
  end;
end;

initialization
  RegisterTest(TTestCatalogTests);

end.
