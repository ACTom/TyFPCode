unit test_opscli;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.cli.engine;

type
  TOpsCliTests = class(TTestCase)
  published
    procedure DoctorValidatesWithHeadlessProof;
    procedure BuildRunsHeadlessly;
    procedure UnknownCommandRefusesByName;
    procedure SecretsNeverPrint;
    procedure ProjectListAnswers;
    procedure TemplateInstantiateAnswers;
    procedure InteractiveDemandRefusesUnderNoInteractive;
    procedure CancelledCommandReportsCancellation;
    procedure GatesAnswer;
  end;

implementation

procedure TOpsCliTests.DoctorValidatesWithHeadlessProof;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertTrue('doctor validates',
      Engine.TryRun('doctor', False, Human, Json));
    AssertTrue('human names doctor',
      Pos('doctor', LowerCase(Human)) > 0);
    AssertTrue('json names ok',
      Pos('"status":"ok"', Json) > 0);
    AssertTrue('headless never touches gui',
      Pos('headless', LowerCase(Human)) > 0);
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.BuildRunsHeadlessly;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertTrue('build runs',
      Engine.TryRun('build', False, Human, Json));
    AssertTrue('human names build',
      Pos('build', LowerCase(Human)) > 0);
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.UnknownCommandRefusesByName;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertFalse('unknown refuses',
      Engine.TryRun('frobnicate', False, Human, Json));
    AssertTrue('the refusal names the command',
      Pos('frobnicate', LowerCase(Human)) > 0);
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.SecretsNeverPrint;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertTrue('test runs',
      Engine.TryRun('test', False, Human, Json));
    AssertTrue('no token leaks to human',
      Pos('abc123-secret', Human) = 0);
    AssertTrue('no token leaks to json',
      Pos('abc123-secret', Json) = 0);
    AssertTrue('redaction is visible',
      (Pos('***', Human) > 0) or (Pos('redacted', LowerCase(Human)) > 0));
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.ProjectListAnswers;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertTrue('project list runs',
      Engine.TryRun('project list', True, Human, Json));
    AssertTrue('human names project list',
      Pos('project list', LowerCase(Human)) > 0);
    AssertTrue('json carries the versioned envelope',
      Pos('"v":1', Json) > 0);
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.TemplateInstantiateAnswers;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertTrue('template instantiate runs with a target',
      Engine.TryRun('template instantiate console', True, Human, Json));
    AssertTrue('human names the target',
      Pos('console', LowerCase(Human)) > 0);
    AssertTrue('json carries the versioned envelope',
      Pos('"v":1', Json) > 0);
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.InteractiveDemandRefusesUnderNoInteractive;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertFalse('a missing target never waits',
      Engine.TryRun('template instantiate', True, Human, Json));
    AssertTrue('the refusal names no-interactive',
      Pos('no-interactive', LowerCase(Human)) > 0);
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.CancelledCommandReportsCancellation;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    Engine.Cancel;
    AssertFalse('a cancelled command never runs',
      Engine.TryRun('build', True, Human, Json));
    AssertTrue('the verdict names cancellation',
      Pos('cancelled', LowerCase(Human)) > 0);
    AssertEquals('refusal exits nonzero', 1, Engine.ExitCodeFor(False));
    AssertEquals('success exits zero', 0, Engine.ExitCodeFor(True));
  finally
    Engine.Free;
  end;
end;

procedure TOpsCliTests.GatesAnswer;
var
  Engine: TTyCliEngine;
  Human, Json: string;
begin
  Engine := TTyCliEngine.Create;
  try
    AssertTrue('gates run',
      Engine.TryRun('gates', True, Human, Json));
    AssertTrue('human names gates',
      Pos('gates', LowerCase(Human)) > 0);
    AssertTrue('json carries the versioned envelope',
      Pos('"v":1', Json) > 0);
  finally
    Engine.Free;
  end;
end;

initialization
  RegisterTest(TOpsCliTests);

end.
