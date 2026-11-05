unit test_diagsymbol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.diag.symbol;

type
  TDiagSymbolTests = class(TTestCase)
  published
    procedure IdenticalHashMapsExactly;
    procedure ChangedSourceMarksWithSnapshot;
  end;

implementation

procedure TDiagSymbolTests.IdenticalHashMapsExactly;
var
  Raw, Snapshot: string;
  State: TTyDiagLocationState;
  Symbolizer: TTyDiagSymbolizer;
begin
  Symbolizer := TTyDiagSymbolizer.Create;
  try
    AssertTrue('identical hash maps',
      Symbolizer.MapAddress('00401000', 'main', 'hash-a', 'hash-a',
        State, Raw, Snapshot));
    AssertTrue('identical hash is exact', State = dlsExact);
    AssertEquals('raw address is preserved', '00401000', Raw);
    AssertEquals('exact needs no snapshot', '', Snapshot);
  finally
    Symbolizer.Free;
  end;
end;

procedure TDiagSymbolTests.ChangedSourceMarksWithSnapshot;
var
  Raw, Snapshot: string;
  State: TTyDiagLocationState;
  Symbolizer: TTyDiagSymbolizer;
begin
  Symbolizer := TTyDiagSymbolizer.Create;
  try
    AssertTrue('changed source still maps',
      Symbolizer.MapAddress('00401000', 'main', 'hash-a', 'hash-b',
        State, Raw, Snapshot));
    AssertTrue('changed source marks visibly', State = dlsSourceChanged);
    AssertEquals('raw address is preserved', '00401000', Raw);
    AssertTrue('changed source falls back to a snapshot',
      Snapshot <> '');
  finally
    Symbolizer.Free;
  end;
end;

initialization
  RegisterTest(TDiagSymbolTests);

end.
