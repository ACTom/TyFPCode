unit test_lazbuildplan;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.build.directfpc,
  tyfpcode.build.lazbuild, tyfpcode.build.platforms, tyfpcode.core.project;

type
  TLazBuildPlanTests = class(TTestCase)
  private
    function BuildProject: TTyProject;
  published
    procedure PlanInvokesLazBuildOnTheProjectFile;
    procedure PlanCarriesThePrimaryConfigPath;
    procedure PlanOmitsThePrimaryConfigPathWhenThereIsNone;
    procedure PlanSelectsTheBuildMode;
    procedure PlanAsksForACleanRebuildOnlyWhenAsked;
    procedure PlanRunsInTheProjectRoot;
    procedure PlanNamesTheArtifactTheModeProduces;
    procedure PlanRendersADisplayCommand;
    procedure AChosenPlatformIsNamedToLazbuild;
    procedure TheProgramFollowsTheModeAndThePlatform;
    procedure ALibraryIsNamedLikeItsSystem;
  end;

implementation

uses
  test_project_support;

function TLazBuildPlanTests.BuildProject: TTyProject;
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

procedure TLazBuildPlanTests.PlanInvokesLazBuildOnTheProjectFile;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', 'D:\work\config', biBuild);
    AssertEquals('The executable is lazbuild', 'C:\lazarus\lazbuild.exe',
      Plan.ProcessSpec.Executable);
    AssertEquals('The last argument is the project file',
      'D:\work\demo\demo.lpi',
      Plan.ProcessSpec.Arguments[High(Plan.ProcessSpec.Arguments)]);
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.PlanCarriesThePrimaryConfigPath;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', 'D:\work\config', biBuild);
    AssertEquals('The primary config path is passed as --pcp',
      '--pcp=D:\work\config', Plan.ProcessSpec.Arguments[0]);
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.PlanOmitsThePrimaryConfigPathWhenThereIsNone;
var
  Index: Integer;
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', '', biBuild);
    AssertEquals('An empty config path drops the argument entirely', 2,
      Length(Plan.ProcessSpec.Arguments));
    for Index := 0 to High(Plan.ProcessSpec.Arguments) do
      AssertEquals('No empty --pcp is ever passed to lazbuild', 0,
        Pos('--pcp', Plan.ProcessSpec.Arguments[Index]));
    AssertEquals('The build mode is still first', '--bm=Debug',
      Plan.ProcessSpec.Arguments[0]);
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.PlanSelectsTheBuildMode;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Release', 'D:\work\config', biBuild);
    AssertEquals('The build mode is passed as --bm', '--bm=Release',
      Plan.ProcessSpec.Arguments[1]);
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.PlanAsksForACleanRebuildOnlyWhenAsked;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', 'D:\work\config', biBuild);
    AssertEquals('A plain build passes three arguments', 3,
      Length(Plan.ProcessSpec.Arguments));

    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', 'D:\work\config', biRebuild);
    AssertEquals('A rebuild passes four', 4,
      Length(Plan.ProcessSpec.Arguments));
    AssertEquals('A rebuild asks lazbuild to build all', '-B',
      Plan.ProcessSpec.Arguments[2]);
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.PlanRunsInTheProjectRoot;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', 'D:\work\config', biBuild);
    AssertEquals('lazbuild runs in the project root', 'D:\work\demo',
      Plan.ProcessSpec.WorkingDirectory);
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.PlanNamesTheArtifactTheModeProduces;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Release', 'D:\work\config', biBuild);
    AssertEquals('The Release artifact carries the platform extension',
      'D:\work\demo\bin\release\demo' + LazBuildArtifactExtension,
      Plan.ArtifactPath);

    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', 'D:\work\config', biBuild);
    AssertEquals('Debug takes the target of the project',
      'D:\work\demo\bin\debug\demo' + LazBuildArtifactExtension,
      Plan.ArtifactPath);
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.PlanRendersADisplayCommand;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', 'D:\work\config', biBuild);
    AssertTrue('The display command names lazbuild',
      Pos('lazbuild', Plan.DisplayCommand) > 0);
    AssertTrue('The display command names the project',
      Pos('demo.lpi', Plan.DisplayCommand) > 0);
  finally
    Project.Free;
  end;
end;

function ArmLinux: TTyPlatform;
begin
  Result.Cpu := 'aarch64';
  Result.Os := 'linux';
  Result.Compiler := 'D:\up\fpc\bin\i386-win32\fpc.exe';
end;

procedure TLazBuildPlanTests.AChosenPlatformIsNamedToLazbuild;
var
  Own: TTyPlatform;
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := BuildProject;
  try
    Plan := TLazBuildPlanner.PlanOn('C:\lazarus\lazbuild.exe', Project,
      'Release', '', biBuild, ArmLinux, True);
    AssertEquals('the system, the processor and who compiles',
      '--bm=Release --os=linux --cpu=aarch64 --compiler=' +
      ArmLinux.Compiler + ' ' + Project.Path,
      string.Join(' ', Plan.ProcessSpec.Arguments));
    Own.Cpu := 'x86_64';
    Own.Os := 'win64';
    Own.Compiler := '';
    Plan := TLazBuildPlanner.PlanOn('C:\lazarus\lazbuild.exe', Project,
      'Release', '', biBuild, Own, True);
    AssertEquals('the usual compiler is not named',
      '--bm=Release --os=win64 --cpu=x86_64 ' + Project.Path,
      string.Join(' ', Plan.ProcessSpec.Arguments));
    Own.Cpu := 'x86_64';
    Own.Os := 'darwin';
    Plan := TLazBuildPlanner.PlanOn('C:\lazarus\lazbuild.exe', Project,
      'Release', '', biBuild, Own, True);
    AssertEquals('lazbuild would take carbon, which has no 64 bits',
      '--bm=Release --os=darwin --cpu=x86_64 --ws=cocoa ' + Project.Path,
      string.Join(' ', Plan.ProcessSpec.Arguments));
    Own.Os := 'win64';
    Plan := TLazBuildPlanner.PlanOn('C:\lazarus\lazbuild.exe', Project,
      'Release', '', biBuild, Own, False);
    AssertEquals('without a choice the project decides',
      '--bm=Release ' + Project.Path,
      string.Join(' ', Plan.ProcessSpec.Arguments));
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.TheProgramFollowsTheModeAndThePlatform;
var
  Plan: TBuildPlan;
  Project: TTyProject;
begin
  Project := TTyProject.Create('D:\work\demo\demo.lpi', 'D:\work\demo', '');
  try
    Project.SetOutput(ProgramAt('D:\work\demo\build\$(TargetOS)-' +
      '$(TargetCPU)\$(BuildMode)\demo'));
    Project.AddBuildMode('Debug', True);
    Plan := TLazBuildPlanner.PlanOn('C:\lazarus\lazbuild.exe', Project,
      'Debug', '', biBuild, ArmLinux, True);
    AssertEquals('D:\work\demo\build\linux-aarch64\Debug\demo',
      Plan.ArtifactPath);
    Plan := TLazBuildPlanner.Plan('C:\lazarus\lazbuild.exe', Project,
      'Debug', '', biBuild);
    AssertEquals('at home without a platform', 0, Pos('$(',
      Plan.ArtifactPath));
  finally
    Project.Free;
  end;
end;

procedure TLazBuildPlanTests.ALibraryIsNamedLikeItsSystem;
var
  Plan: TBuildPlan;
  Project: TTyProject;
  Shared: TTyProjectOutput;
begin
  Project := BuildProject;
  try
    Shared := ProgramAt('D:\work\demo\bin\release\demo');
    Shared.IsLibrary := True;
    Project.AddBuildMode('Shared', False);
    Project.SetModeOptions(nil, Shared);
    Plan := TLazBuildPlanner.PlanOn('C:\lazarus\lazbuild.exe', Project,
      'Shared', '', biBuild, ArmLinux, True);
    AssertEquals('D:\work\demo\bin\release\libdemo.so',
      Plan.ArtifactPath);
  finally
    Project.Free;
  end;
end;

initialization
  RegisterTest(TLazBuildPlanTests);

end.
