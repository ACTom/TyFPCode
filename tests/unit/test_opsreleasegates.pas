unit test_opsreleasegates;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.releasegates;

type
  TOpsReleaseGatesTests = class(TTestCase)
  published
    procedure BlockersListEveryReleaseRow;
    procedure CleanStatePassesWithEvidence;
    procedure FailingProbeFailsByName;
    procedure UnknownBlockerRefuses;
  end;

implementation

procedure TOpsReleaseGatesTests.BlockersListEveryReleaseRow;
var
  Gates: TTyOpsReleaseGates;
  Index: Integer;
  FoundDataLoss, FoundLicense: Boolean;
begin
  Gates := TTyOpsReleaseGates.Create;
  try
    AssertEquals('ten release blockers', 10, Gates.BlockerCount);
    FoundDataLoss := False;
    FoundLicense := False;
    for Index := 0 to Gates.BlockerCount - 1 do
    begin
      if Gates.BlockerId(Index) = 'data-loss' then
        FoundDataLoss := True;
      if Gates.BlockerId(Index) = 'license' then
        FoundLicense := True;
    end;
    AssertTrue('data-loss is listed', FoundDataLoss);
    AssertTrue('license is listed', FoundLicense);
  finally
    Gates.Free;
  end;
end;

procedure TOpsReleaseGatesTests.CleanStatePassesWithEvidence;
var
  Gates: TTyOpsReleaseGates;
  Verdict: string;
begin
  Gates := TTyOpsReleaseGates.Create;
  try
    AssertTrue('clean state passes',
      Gates.Check('data-loss', False, 'no loss observed', Verdict));
    AssertTrue('the verdict names pass',
      Pos('pass', LowerCase(Verdict)) > 0);
    AssertTrue('the verdict carries evidence',
      Pos('no loss observed', Verdict) > 0);
  finally
    Gates.Free;
  end;
end;

procedure TOpsReleaseGatesTests.FailingProbeFailsByName;
var
  Gates: TTyOpsReleaseGates;
  Verdict: string;
begin
  Gates := TTyOpsReleaseGates.Create;
  try
    AssertFalse('a failing probe never passes',
      Gates.Check('host-crash', True, 'host leaked', Verdict));
    AssertTrue('the verdict names the blocker',
      Pos('host-crash', LowerCase(Verdict)) > 0);
  finally
    Gates.Free;
  end;
end;

procedure TOpsReleaseGatesTests.UnknownBlockerRefuses;
var
  Gates: TTyOpsReleaseGates;
  Verdict: string;
begin
  Gates := TTyOpsReleaseGates.Create;
  try
    AssertFalse('unknown blockers refuse',
      Gates.Check('frobnicate', False, '', Verdict));
    AssertTrue('the refusal names the blocker',
      Pos('frobnicate', LowerCase(Verdict)) > 0);
    AssertTrue('the refusal says unknown blocker',
      Pos('unknown blocker', LowerCase(Verdict)) > 0);
  finally
    Gates.Free;
  end;
end;

initialization
  RegisterTest(TOpsReleaseGatesTests);

end.
