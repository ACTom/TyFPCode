unit test_extcontract;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.contract;

type
  TExtContractTests = class(TTestCase)
  published
    procedure ContractPassesOnTheMockWithEveryCheckNamed;
    procedure DowngradeRefusalNamesTheMajor;
  end;

implementation

procedure TExtContractTests.ContractPassesOnTheMockWithEveryCheckNamed;
var
  Contract: TTyExtContract;
  Report: string;
  Verdict: TTyContractVerdict;
begin
  Contract := TTyExtContract.Create;
  try
    Verdict := Contract.RunAgainstMock('demo-ext', 'host-1', 1, 1);
    AssertTrue('the contract passes on the mock', Verdict.Passed);
    Report := Contract.Report(Verdict);
    AssertTrue('schema is named', Pos('schema', Report) > 0);
    AssertTrue('majors are named', Pos('major', LowerCase(Report)) > 0);
    AssertTrue('unknown fields are named',
      Pos('unknown', LowerCase(Report)) > 0);
    AssertTrue('downgrade is named',
      Pos('downgrade', LowerCase(Report)) > 0);
    AssertTrue('cancellation is named',
      Pos('cancel', LowerCase(Report)) > 0);
    AssertTrue('stale is named', Pos('stale', LowerCase(Report)) > 0);
    AssertTrue('disconnect is named',
      Pos('disconnect', LowerCase(Report)) > 0);
    AssertTrue('crash is named', Pos('crash', LowerCase(Report)) > 0);
    AssertTrue('overload is named',
      Pos('overload', LowerCase(Report)) > 0);
    AssertTrue('rollback is named',
      Pos('rollback', LowerCase(Report)) > 0);
    AssertTrue('generation race is named',
      Pos('generation', LowerCase(Report)) > 0);
    AssertTrue('redaction is named',
      Pos('redact', LowerCase(Report)) > 0);
    AssertTrue('provider is named',
      Pos('provider', LowerCase(Report)) > 0);
  finally
    Contract.Free;
  end;
end;

procedure TExtContractTests.DowngradeRefusalNamesTheMajor;
var
  Contract: TTyExtContract;
  Reason: string;
begin
  Contract := TTyExtContract.Create;
  try
    AssertFalse('a previous major never negotiates',
      Contract.TryNegotiateMajor(0, 1, Reason));
    AssertTrue('the refusal names the major',
      Pos('0', Reason) > 0);
  finally
    Contract.Free;
  end;
end;

initialization
  RegisterTest(TExtContractTests);

end.
