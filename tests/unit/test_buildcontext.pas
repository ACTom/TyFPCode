unit test_buildcontext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.build.directfpc, tyfpcode.build.lazbuild,
  tyfpcode.core.buildcontext, tyfpcode.core.project;

type
  TBuildContextTests = class(TTestCase)
  private
    function BuildProject: TTyProject;
    function ReleaseContext: TTyBuildContext;
  published
    procedure ContextIdentityChangesWithTheConfiguration;
    procedure ContextIdentityIsStableForTheSameInputs;
    procedure ContextIdentityChangesWithTheToolchain;
    procedure AnEmptyTargetCarriesNoDetails;
    procedure PlanWithContextMatchesTheModeOverload;
  end;

implementation

uses
  test_project_support;

function TBuildContextTests.BuildProject: TTyProject;
begin
  Result := TTyProject.Create('D:\work\demo\demo.lpi', 'D:\work\demo', '');
  Result.SetTitle('demo');
  Result.SetOutput(ProgramAt('D:\work\demo\bin\debug\demo'));
  Result.AddUnit('D:\work\demo\demo.lpr', '', True);
  Result.AddBuildMode('Debug', True);
  Result.AddBuildMode('Release', False);
  Result.SetModeOptions(nil,
    ProgramAt('D:\work\demo\bin\release\demo'));
end;

function TBuildContextTests.ReleaseContext: TTyBuildContext;
begin
  Result.ProjectPath := 'D:\work\demo\demo.lpi';
  Result.ConfigurationName := 'Release';
  Result.Target := Default(TTyBuildTarget);
  Result.ToolchainId := 'tc-first';
  Result.ToolchainFingerprint := 'fingerprint-first';
end;

procedure TBuildContextTests.ContextIdentityChangesWithTheConfiguration;
var
  DebugContext, OtherContext: TTyBuildContext;
begin
  DebugContext := ReleaseContext;
  DebugContext.ConfigurationName := 'Debug';
  OtherContext := ReleaseContext;
  AssertFalse('Two configurations have different identities',
    DebugContext.Identity = OtherContext.Identity);
end;

procedure TBuildContextTests.ContextIdentityIsStableForTheSameInputs;
begin
  AssertEquals('The same inputs keep one identity', ReleaseContext.Identity,
    ReleaseContext.Identity);
  AssertFalse('The identity is never empty',
    ReleaseContext.Identity = '');
end;

procedure TBuildContextTests.ContextIdentityChangesWithTheToolchain;
var
  OtherContext: TTyBuildContext;
begin
  OtherContext := ReleaseContext;
  OtherContext.ToolchainFingerprint := 'fingerprint-second';
  AssertFalse('Two toolchains have different identities',
    ReleaseContext.Identity = OtherContext.Identity);
end;

procedure TBuildContextTests.AnEmptyTargetCarriesNoDetails;
var
  Target: TTyBuildTarget;
begin
  Target := Default(TTyBuildTarget);
  AssertEquals('An empty target names no CPU', '', Target.TargetCpu);
  AssertEquals('An empty target names no OS', '', Target.TargetOs);
  AssertEquals('An empty target names no widget set', '', Target.WidgetSet);
  AssertEquals('An empty target names no subtarget', '', Target.SubTarget);
  AssertFalse('An empty target carries no details', Target.HasDetails);
  Target.TargetCpu := 'x86_64';
  AssertTrue('A named CPU is a detail', Target.HasDetails);
end;

procedure TBuildContextTests.PlanWithContextMatchesTheModeOverload;
var
  ContextPlan, ModePlan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    ModePlan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Release', 'D:\work\config', biBuild);
    ContextPlan := TLazBuildPlanner.PlanWithContext(
      'C:\lazarus\lazbuild.exe', Project, ReleaseContext, 'D:\work\config',
      biBuild);
    AssertEquals('The context overload plans the same command',
      ModePlan.DisplayCommand, ContextPlan.DisplayCommand);
    AssertEquals('The context overload names the same artifact',
      ModePlan.ArtifactPath, ContextPlan.ArtifactPath);
    AssertEquals('The context overload selects the same build mode',
      '--bm=Release', ContextPlan.ProcessSpec.Arguments[1]);
  finally
    Project.Free;
  end;
end;

initialization
  RegisterTest(TBuildContextTests);

end.
