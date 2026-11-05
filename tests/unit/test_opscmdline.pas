unit test_opscmdline;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.cmdline;

type
  TOpsCmdlineTests = class(TTestCase)
  published
    procedure OperandsCarryGotoLineColumnShape;
    procedure ConflictingSwitchesRefuseByName;
    procedure DoubleDashSealsSwitchesAsOperands;
    procedure HelpNamesTheStableSurface;
  end;

implementation

procedure TOpsCmdlineTests.OperandsCarryGotoLineColumnShape;
var
  Intent: TTyOpsLaunchIntent;
  Reason: string;
begin
  Intent := TTyOpsLaunchIntent.Create;
  try
    AssertTrue('goto plus line plus column parses',
      Intent.TryParse(['proj.lpi', '--goto', 'main.pas:12:3'], Reason));
    AssertTrue('the operand survives',
      Pos('proj.lpi', Intent.OperandText) > 0);
    AssertTrue('the goto target survives',
      Pos('main.pas', Intent.GotoText) > 0);
  finally
    Intent.Free;
  end;
end;

procedure TOpsCmdlineTests.ConflictingSwitchesRefuseByName;
var
  Intent: TTyOpsLaunchIntent;
  Reason: string;
begin
  Intent := TTyOpsLaunchIntent.Create;
  try
    AssertFalse('new plus reuse window refuses',
      Intent.TryParse(['--new-window', '--reuse-window'], Reason));
    AssertTrue('the refusal names the conflict',
      Pos('reuse-window', LowerCase(Reason)) > 0);
  finally
    Intent.Free;
  end;
end;

procedure TOpsCmdlineTests.DoubleDashSealsSwitchesAsOperands;
var
  Intent: TTyOpsLaunchIntent;
  Reason: string;
begin
  Intent := TTyOpsLaunchIntent.Create;
  try
    AssertTrue('sealed switches parse as operands',
      Intent.TryParse(['--', '--new-window'], Reason));
    AssertTrue('the sealed switch lands in operands',
      Pos('--new-window', Intent.OperandText) > 0);
  finally
    Intent.Free;
  end;
end;

procedure TOpsCmdlineTests.HelpNamesTheStableSurface;
var
  Intent: TTyOpsLaunchIntent;
begin
  Intent := TTyOpsLaunchIntent.Create;
  try
    AssertTrue('help names goto',
      Pos('--goto', Intent.HelpText) > 0);
    AssertTrue('help names temporary profile',
      Pos('--temporary-profile', Intent.HelpText) > 0);
    AssertTrue('help names locale',
      Pos('--locale', Intent.HelpText) > 0);
  finally
    Intent.Free;
  end;
end;

initialization
  RegisterTest(TOpsCmdlineTests);

end.
