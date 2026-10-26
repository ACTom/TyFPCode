unit test_testdiscovery;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.test.discovery;

type
  TTestDiscoveryTests = class(TTestCase)
  published
    procedure StaticProposesProvisionalWithNoResult;
    procedure RuntimeConfirmMarksConfirmed;
    procedure StaleEntriesAreRemoved;
    procedure RenamedMethodCorrectsIdentity;
  end;

implementation

procedure TTestDiscoveryTests.StaticProposesProvisionalWithNoResult;
var
  Finder: TTyTestDiscoverer;
begin
  Finder := TTyTestDiscoverer.Create;
  try
    Finder.Propose('TMathTests', 'Adds');
    AssertEquals('one provisional entry exists', 1, Finder.ProvisionalCount);
    AssertTrue('the entry stays provisional',
      Finder.IsProvisional('TMathTests', 'Adds'));
    AssertFalse('a provisional entry never carries a result',
      Finder.HasResult('TMathTests', 'Adds'));
  finally
    Finder.Free;
  end;
end;

procedure TTestDiscoveryTests.RuntimeConfirmMarksConfirmed;
var
  Finder: TTyTestDiscoverer;
begin
  Finder := TTyTestDiscoverer.Create;
  try
    Finder.Propose('TMathTests', 'Adds');
    Finder.Confirm('TMathTests', 'Adds');
    AssertFalse('a confirmed entry leaves provisional',
      Finder.IsProvisional('TMathTests', 'Adds'));
    AssertTrue('the confirmed entry stays known',
      Finder.Contains('TMathTests', 'Adds'));
  finally
    Finder.Free;
  end;
end;

procedure TTestDiscoveryTests.StaleEntriesAreRemoved;
var
  Finder: TTyTestDiscoverer;
begin
  Finder := TTyTestDiscoverer.Create;
  try
    Finder.Propose('TMathTests', 'Adds');
    Finder.Propose('TOldTests', 'Gone');
    Finder.RemoveMissing(['TMathTests.Adds']);
    AssertTrue('the runtime entry survives',
      Finder.Contains('TMathTests', 'Adds'));
    AssertFalse('the stale entry is removed',
      Finder.Contains('TOldTests', 'Gone'));
  finally
    Finder.Free;
  end;
end;

procedure TTestDiscoveryTests.RenamedMethodCorrectsIdentity;
var
  Finder: TTyTestDiscoverer;
begin
  Finder := TTyTestDiscoverer.Create;
  try
    Finder.Propose('TMathTests', 'OldName');
    AssertTrue('the rename corrects the entry',
      Finder.Rename('TMathTests', 'OldName', 'NewName'));
    AssertFalse('the old identity is gone',
      Finder.Contains('TMathTests', 'OldName'));
    AssertTrue('the new identity is known',
      Finder.Contains('TMathTests', 'NewName'));
  finally
    Finder.Free;
  end;
end;

initialization
  RegisterTest(TTestDiscoveryTests);

end.
