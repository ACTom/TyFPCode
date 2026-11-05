unit test_opsreleasecheck;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.releasecheck;

type
  TOpsReleaseCheckTests = class(TTestCase)
  published
    procedure RecordsListAllTwentyTwoRows;
    procedure BinariesListAllNinePrograms;
    procedure ExternalsResolveToPendingWithOwners;
    procedure VerdictNamesEveryPendingItem;
  end;

implementation

procedure TOpsReleaseCheckTests.RecordsListAllTwentyTwoRows;
var
  ReleaseCheck: TTyOpsReleaseCheck;
begin
  ReleaseCheck := TTyOpsReleaseCheck.Create;
  try
    AssertEquals('twenty-two acceptance rows', 22, ReleaseCheck.RequiredRecordCount);
    AssertEquals('the first row is 0.1.0', '0.1.0',
      ReleaseCheck.RequiredRecordId(0));
    AssertEquals('the last row is 0.9.0', '0.9.0',
      ReleaseCheck.RequiredRecordId(ReleaseCheck.RequiredRecordCount - 1));
    AssertTrue('0.5.1 is required', ReleaseCheck.IsRequiredRecord('0.5.1'));
  finally
    ReleaseCheck.Free;
  end;
end;

procedure TOpsReleaseCheckTests.BinariesListAllNinePrograms;
var
  ReleaseCheck: TTyOpsReleaseCheck;
  Index: Integer;
  FoundWorkbench, FoundCli: Boolean;
begin
  ReleaseCheck := TTyOpsReleaseCheck.Create;
  try
    AssertEquals('nine delivered programs', 9, ReleaseCheck.RequiredBinaryCount);
    FoundWorkbench := False;
    FoundCli := False;
    for Index := 0 to ReleaseCheck.RequiredBinaryCount - 1 do
    begin
      if ReleaseCheck.RequiredBinaryId(Index) = 'tyfpcode.exe' then
        FoundWorkbench := True;
      if ReleaseCheck.RequiredBinaryId(Index) = 'tyfpcode-cli.exe' then
        FoundCli := True;
    end;
    AssertTrue('the workbench is required', FoundWorkbench);
    AssertTrue('the cli is required', FoundCli);
  finally
    ReleaseCheck.Free;
  end;
end;

procedure TOpsReleaseCheckTests.ExternalsResolveToPendingWithOwners;
var
  ReleaseCheck: TTyOpsReleaseCheck;
  Index: Integer;
  FoundSignoff: Boolean;
begin
  ReleaseCheck := TTyOpsReleaseCheck.Create;
  try
    AssertEquals('three external gates', 3, ReleaseCheck.ExternalGateCount);
    FoundSignoff := False;
    for Index := 0 to ReleaseCheck.ExternalGateCount - 1 do
    begin
      AssertEquals('gate ' + ReleaseCheck.ExternalGateId(Index) + ' stays pending',
        'pending', ReleaseCheck.ExternalGateStatus(Index));
      AssertTrue('gate ' + ReleaseCheck.ExternalGateId(Index) + ' names an owner',
        ReleaseCheck.ExternalGateOwner(Index) <> '');
      if ReleaseCheck.ExternalGateId(Index) = 'g0g-signoff' then
        FoundSignoff := True;
    end;
    AssertTrue('the sign-off gate is listed', FoundSignoff);
  finally
    ReleaseCheck.Free;
  end;
end;

procedure TOpsReleaseCheckTests.VerdictNamesEveryPendingItem;
var
  ReleaseCheck: TTyOpsReleaseCheck;
  Index: Integer;
  Verdict: string;
begin
  ReleaseCheck := TTyOpsReleaseCheck.Create;
  try
    Verdict := ReleaseCheck.ReleaseVerdict;
    AssertTrue('the verdict names code-complete',
      Pos('code-complete', LowerCase(Verdict)) > 0);
    AssertTrue('the verdict names pending',
      Pos('pending', LowerCase(Verdict)) > 0);
    for Index := 0 to ReleaseCheck.ExternalGateCount - 1 do
      AssertTrue('the verdict names ' + ReleaseCheck.ExternalGateId(Index),
        Pos(ReleaseCheck.ExternalGateId(Index), LowerCase(Verdict)) > 0);
  finally
    ReleaseCheck.Free;
  end;
end;

initialization
  RegisterTest(TOpsReleaseCheckTests);

end.
