unit test_opsassets;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.assets;

type
  TOpsAssetsTests = class(TTestCase)
  published
    procedure StagedActivationFlipsAtomically;
    procedure FailedHealthKeepsOldRouting;
    procedure IncompatibleGenerationRefusesNamingMismatch;
  end;

implementation

procedure TOpsAssetsTests.StagedActivationFlipsAtomically;
var
  Assets: TTyOpsAssets;
  Reason: string;
begin
  Assets := TTyOpsAssets.Create;
  try
    Assets.StartInstalled(oakCore, 1);
    AssertTrue('the old generation routes',
      Assets.IsRoutingTo(oakCore, 1));
    Assets.StageUpdate(oakCore, 2, True);
    AssertTrue('a healthy staged generation activates',
      Assets.TryActivateStaged(oakCore, True, Reason));
    AssertTrue('routing flips to the new generation',
      Assets.IsRoutingTo(oakCore, 2));
    AssertFalse('nothing routes to the old generation',
      Assets.IsRoutingTo(oakCore, 1));
  finally
    Assets.Free;
  end;
end;

procedure TOpsAssetsTests.FailedHealthKeepsOldRouting;
var
  Assets: TTyOpsAssets;
  Reason: string;
begin
  Assets := TTyOpsAssets.Create;
  try
    Assets.StartInstalled(oakCore, 1);
    Assets.StageUpdate(oakCore, 2, True);
    AssertFalse('a sick generation never takes routing',
      Assets.TryActivateStaged(oakCore, False, Reason));
    AssertTrue('the refusal names health',
      Pos('health', LowerCase(Reason)) > 0);
    AssertTrue('routing stays on the old generation',
      Assets.IsRoutingTo(oakCore, 1));
    AssertFalse('nothing routes to the failed generation',
      Assets.IsRoutingTo(oakCore, 2));
  finally
    Assets.Free;
  end;
end;

procedure TOpsAssetsTests.IncompatibleGenerationRefusesNamingMismatch;
var
  Assets: TTyOpsAssets;
  Reason: string;
begin
  Assets := TTyOpsAssets.Create;
  try
    Assets.StartInstalled(oakCore, 1);
    AssertFalse('an unstaged generation never activates',
      Assets.TryActivateStaged(oakCore, True, Reason));
    AssertTrue('the refusal names the mismatch',
      Pos('mismatch', LowerCase(Reason)) > 0);
    AssertTrue('routing stays on the installed generation',
      Assets.IsRoutingTo(oakCore, 1));
  finally
    Assets.Free;
  end;
end;

initialization
  RegisterTest(TOpsAssetsTests);

end.
