unit test_diagimport;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.diag.import;

type
  TDiagImportTests = class(TTestCase)
  published
    procedure GprofKeepsProvenanceWithoutThreads;
    procedure CrashKeepsStacksWithModules;
  end;

implementation

procedure TDiagImportTests.GprofKeepsProvenanceWithoutThreads;
var
  Func, Provider, Thread: string;
  Importer: TTyDiagImporter;
  Samples: Integer;
begin
  Importer := TTyDiagImporter.Create;
  try
    AssertTrue('gprof line imports',
      Importer.ImportGprof('gprof main 100', Provider, Func, Samples,
        Thread));
    AssertEquals('gprof keeps its provenance', 'gprof', Provider);
    AssertEquals('gprof keeps its function', 'main', Func);
    AssertEquals('gprof keeps its samples', 100, Samples);
    AssertEquals('gprof never invents a thread', '', Thread);
  finally
    Importer.Free;
  end;
end;

procedure TDiagImportTests.CrashKeepsStacksWithModules;
var
  Module, Provider, Stack: string;
  Importer: TTyDiagImporter;
begin
  Importer := TTyDiagImporter.Create;
  try
    AssertTrue('crash line imports',
      Importer.ImportCrash('crash: main+0x10 in myapp.exe', Provider,
        Stack, Module));
    AssertEquals('crash keeps its provenance', 'crash', Provider);
    AssertTrue('crash keeps its stack', Pos('main', Stack) > 0);
    AssertEquals('crash keeps its module', 'myapp.exe', Module);
  finally
    Importer.Free;
  end;
end;

initialization
  RegisterTest(TDiagImportTests);

end.
