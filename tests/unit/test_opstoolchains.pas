unit test_opstoolchains;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.toolchains;

type
  TOpsToolchainsTests = class(TTestCase)
  published
    procedure UpdatingOneToolchainCreatesNewIdentity;
    procedure ExistingWorkspaceBindingNeverMovesSilently;
    procedure FailedDiscoveryStaysRepairable;
  end;

implementation

procedure TOpsToolchainsTests.UpdatingOneToolchainCreatesNewIdentity;
var
  Chains: TTyOpsToolchains;
begin
  Chains := TTyOpsToolchains.Create;
  try
    Chains.RegisterToolchain('tc-1', 'fp-1', True);
    Chains.UpdateToolchain('tc-1', 'tc-2', 'fp-2', True);
    AssertTrue('the old identity survives the update',
      Chains.Contains('tc-1'));
    AssertTrue('the update creates a new identity',
      Chains.Contains('tc-2'));
    AssertEquals('the old fingerprint never mutates',
      'fp-1', Chains.FingerprintOf('tc-1'));
    AssertEquals('the new identity carries the new fingerprint',
      'fp-2', Chains.FingerprintOf('tc-2'));
  finally
    Chains.Free;
  end;
end;

procedure TOpsToolchainsTests.ExistingWorkspaceBindingNeverMovesSilently;
var
  Chains: TTyOpsToolchains;
  Reason: string;
begin
  Chains := TTyOpsToolchains.Create;
  try
    Chains.RegisterToolchain('tc-1', 'fp-1', True);
    Chains.RegisterToolchain('tc-2', 'fp-2', True);
    AssertTrue('the workspace binds explicitly',
      Chains.TryBindWorkspace('ws-1', 'tc-1', Reason));
    Chains.UpdateToolchain('tc-1', 'tc-3', 'fp-3', True);
    AssertEquals('an update never moves the binding silently',
      'tc-1', Chains.WorkspaceBinding('ws-1'));
    AssertTrue('an explicit rebind moves the binding',
      Chains.TryBindWorkspace('ws-1', 'tc-2', Reason));
    AssertEquals('the explicit target routes',
      'tc-2', Chains.WorkspaceBinding('ws-1'));
  finally
    Chains.Free;
  end;
end;

procedure TOpsToolchainsTests.FailedDiscoveryStaysRepairable;
var
  Chains: TTyOpsToolchains;
  Reason: string;
begin
  Chains := TTyOpsToolchains.Create;
  try
    Chains.NoteFailedDiscovery('broken-tc', 'fpc not found');
    AssertEquals('the failed candidate is kept', 1,
      Chains.RepairableCount);
    AssertEquals('the failed candidate keeps its id',
      'broken-tc', Chains.RepairableId(0));
    AssertFalse('a repairable candidate never binds',
      Chains.TryBindWorkspace('ws-1', 'broken-tc', Reason));
    AssertTrue('the refusal names the repairable state',
      Pos('repairable', LowerCase(Reason)) > 0);
  finally
    Chains.Free;
  end;
end;

initialization
  RegisterTest(TOpsToolchainsTests);

end.
