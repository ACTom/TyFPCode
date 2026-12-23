unit test_newprojects;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.project;

type
  TNewProjectsTests = class(TTestCase)
  private
    FRoot: string;
    function Folder(const AName: string): string;
    function TextOf(const AName, AFile: string): string;
    procedure AssertHas(const AMessage, APart, AText: string);
    procedure CreateProject(const ATemplateId, AName: string);
    procedure Build(const AProjects: array of string;
      const AArguments: array of TStringArray);
    procedure BuildAll(const AProjects, AModes: array of string);
    procedure BuildTogether(const AProjects: array of string;
      const AArguments: TStringArray);
    function OutputOf(const AName, AMode: string): string;
    function OpenProject(const AName: string): TTyProject;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EveryProjectHasDebugAndRelease;
    procedure TheAnalysisSeesWhatTheModeDefines;
    procedure WhatIsBuiltStaysOutOfTheSources;
    procedure AWindowIsSharpOnEveryMonitor;
    procedure EveryProjectBuildsInBothModes;
    procedure AWindowedProgramShowsItsWindow;
    procedure TheModesAreWhatTheirNamesSay;
    procedure APackageIsBuiltByLazarus;
    procedure EveryPlatformOfThisMachineBuilds;
  end;

implementation

uses
  Process, tyfpcode.build.platforms, tyfpcode.core.toolchain,
  tyfpcode.create.builtin, tyfpcode.create.projectfile,
  tyfpcode.core.buildcontext, tyfpcode.lang.contextbuilder,
  tyfpcode.lazarus.lpiprovider, test_project_support, test_support;

const
  BuildDeadlineMs = 120000;
  ProjectIds: array[0..5] of string = (BuiltinConsoleId, BuiltinLibraryId,
    BuiltinTestProjectId, BuiltinEmptyProjectId, BuiltinVisualApplicationId,
    BuiltinLclApplicationId);
  ProjectNames: array[0..5] of string = ('Tool', 'Shared', 'Checks', 'Bare',
    'Styled', 'Plain');
  Native = 'build' + PathDelim + 'win64-x86_64' + PathDelim;

procedure TNewProjectsTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-newproject-');
end;

procedure TNewProjectsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the projects are removed: ' + FailedPath, Removed);
end;

procedure TNewProjectsTests.AssertHas(const AMessage, APart, AText: string);
begin
  AssertTrue(AMessage + ':'#10 + AText, Pos(APart, AText) > 0);
end;

function TNewProjectsTests.Folder(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName + PathDelim;
end;

function TNewProjectsTests.TextOf(const AName, AFile: string): string;
begin
  AssertTrue(AFile + ' is written', FileExists(Folder(AName) + AFile));
  Result := ReadTestFile(Folder(AName) + AFile);
end;

procedure TNewProjectsTests.CreateProject(const ATemplateId, AName: string);
begin
  CreateTemplateProject(ATemplateId, AName, Folder(AName));
end;

function TNewProjectsTests.OpenProject(const AName: string): TTyProject;
var
  Reason: string = '';
begin
  AssertTrue(AName + ' is a project: ' + Reason, TTyLpiProvider.TryOpen(
    Folder(AName) + AName + '.lpi', Result, Reason));
end;

procedure TNewProjectsTests.BuildAll(const AProjects,
  AModes: array of string);
var
  Arguments: array of TStringArray;
  Index: Integer;
begin
  SetLength(Arguments, Length(AModes));
  for Index := 0 to High(AModes) do
    if AModes[Index] <> '' then
      Arguments[Index] := ['--bm=' + AModes[Index]];
  Build(AProjects, Arguments);
end;

procedure TNewProjectsTests.Build(const AProjects: array of string;
  const AArguments: array of TStringArray);
var
  Arguments: TStringArray;
begin
  for Arguments in AArguments do
    BuildTogether(AProjects, Arguments);
end;

procedure TNewProjectsTests.BuildTogether(const AProjects: array of string;
  const AArguments: TStringArray);
var
  Builds: array of TProcess;
  Deadline: QWord;
  Index: Integer;
  LazBuild: string;
  Origin: TTyToolchainOrigin;
  Reader: TStringList;

  function LogOf(AIndex: Integer): string;
  begin
    Result := IncludeTrailingPathDelimiter(FRoot) + 'build' +
      IntToStr(AIndex) + '.log';
  end;

begin
  LazBuild := FindLazBuildCandidate(Origin);
  AssertTrue('lazbuild is found', LazBuild <> '');
  SetLength(Builds, Length(AProjects));
  try
    for Index := 0 to High(Builds) do
    begin
      Builds[Index] := TProcess.Create(nil);
      Builds[Index].Executable := GetEnvironmentVariable('ComSpec');
      Builds[Index].Parameters.AddStrings(['/c', LazBuild]);
      Builds[Index].Parameters.AddStrings(AArguments);
      Builds[Index].Parameters.AddStrings([Folder(ChangeFileExt(
        AProjects[Index], '')) + AProjects[Index], '>', LogOf(Index),
        '2>&1']);
      Builds[Index].Options := [poNoConsole];
      Builds[Index].Execute;
    end;
    Deadline := GetTickCount64 + BuildDeadlineMs;
    for Index := 0 to High(Builds) do
    begin
      while Builds[Index].Running and (GetTickCount64 < Deadline) do
        Sleep(20);
      AssertFalse('the build ends', Builds[Index].Running);
      Reader := TStringList.Create;
      try
        Reader.LoadFromFile(LogOf(Index));
        AssertEquals(AProjects[Index] + ' builds with ' +
          string.Join(' ', AArguments) + ':'#10 + Reader.Text, 0,
          Builds[Index].ExitCode);
      finally
        Reader.Free;
      end;
    end;
  finally
    for Index := 0 to High(Builds) do
      if Assigned(Builds[Index]) then
      begin
        Builds[Index].WaitOnExit;
        Builds[Index].Free;
      end;
  end;
end;

function TNewProjectsTests.OutputOf(const AName, AMode: string): string;
begin
  AssertTrue(AName + ' runs in ' + AMode, RunCommand(Folder(AName) + Native +
    AMode + PathDelim + AName + '.exe', [], Result, [poNoConsole]));
end;

procedure TNewProjectsTests.EveryProjectHasDebugAndRelease;
var
  Index: Integer;
  Project: TTyProject;
begin
  for Index := 0 to High(ProjectIds) do
  begin
    CreateProject(ProjectIds[Index], ProjectNames[Index]);
    Project := OpenProject(ProjectNames[Index]);
    try
      AssertEquals(ProjectNames[Index] + ' has two modes', 2,
        Project.BuildModeCount);
      AssertEquals('Debug', Project.BuildModes[0].Name);
      AssertEquals('Release', Project.BuildModes[1].Name);
      AssertEquals('and starts with the first', 'Debug',
        Project.DefaultBuildModeName);
      AssertTrue('its program is a unit of it', Project.UnitCount > 0);
      AssertTrue('and is there', Project.Units[0].FileExists);
    finally
      Project.Free;
    end;
  end;
end;

procedure TNewProjectsTests.TheAnalysisSeesWhatTheModeDefines;
var
  Context: TTyBuildContext;
  Project: TTyProject;

  function DefinesIn(const AMode: string): string;
  begin
    Context := Default(TTyBuildContext);
    Context.ConfigurationName := AMode;
    Result := TTyAnalysisContextBuilder.FromProjectWithContext(Project,
      Default(TFpcToolchain), Context, nil, '', '').Defines;
  end;

begin
  CreateProject(BuiltinLibraryId, 'Shared');
  Project := OpenProject('Shared');
  try
    AssertEquals('DEBUG', DefinesIn('Debug'));
    AssertEquals('RELEASE', DefinesIn('Release'));
    AssertTrue('a library is known as one',
      Project.OutputFor('Debug').IsLibrary);
  finally
    Project.Free;
  end;
end;

procedure TNewProjectsTests.WhatIsBuiltStaysOutOfTheSources;
var
  Index: Integer;
  Name, Text: string;
begin
  for Index := 0 to High(ProjectIds) do
  begin
    Name := ProjectNames[Index];
    CreateProject(ProjectIds[Index], Name);
    Text := TextOf(Name, Name + '.lpi');
    AssertEquals('the program has a place of its own in every mode', 3,
      Length(Text.Split(['<Filename Value="build/$(TargetOS)-$(TargetCPU)/' +
      '$(BuildMode)/' + Name + '"/>'])));
    AssertEquals('and so have the units', 3, Length(Text.Split([
      '<UnitOutputDirectory Value="build/$(TargetOS)-$(TargetCPU)/' +
      '$(BuildMode)/units"/>'])));
    AssertHas('git leaves it alone', '/build/', TextOf(Name, '.gitignore'));
  end;
end;

procedure TNewProjectsTests.AWindowIsSharpOnEveryMonitor;
var
  Index: Integer;
  Name: string;
begin
  for Index := 4 to 5 do
  begin
    Name := ProjectNames[Index];
    CreateProject(ProjectIds[Index], Name);
    AssertHas('Windows does not stretch it', '<DpiAware Value="True/PM_V2"/>',
      TextOf(Name, Name + '.lpi'));
    AssertHas('its forms scale', '<Scaled Value="True"/>',
      TextOf(Name, Name + '.lpi'));
    AssertHas('at run time', 'Application.Scaled := True;',
      TextOf(Name, Name + '.lpr'));
    AssertEquals('it has an icon', #0#0#1#0, Copy(TextOf(Name,
      Name + '.ico'), 1, 4));
    AssertHas('that the project uses', '<Icon Value="0"/>',
      TextOf(Name, Name + '.lpi'));
  end;
end;

procedure TNewProjectsTests.EveryProjectBuildsInBothModes;
var
  Index: Integer;
  Mode: string;
begin
  for Index := 0 to 3 do
    CreateProject(ProjectIds[Index], ProjectNames[Index]);
  BuildAll(['Checks.lpi'], ['Debug']);
  BuildAll(['Tool.lpi', 'Shared.lpi', 'Checks.lpi', 'Bare.lpi'],
    ['Debug', 'Release']);
  for Mode in TStringArray.Create('Debug', 'Release') do
  begin
    AssertHas('the console program speaks', 'Hello from Tool',
      OutputOf('Tool', Mode));
    AssertHas('the test program runs its test',
      'Number of run tests: 1', OutputOf('Checks', Mode));
    AssertEquals('the empty program does nothing', '',
      OutputOf('Bare', Mode));
    AssertTrue('the library is a library', FileExists(Folder('Shared') +
      Native + Mode + PathDelim + 'Shared.dll'));
  end;
end;

procedure TNewProjectsTests.AWindowedProgramShowsItsWindow;
var
  Index: Integer;
  Mode, Seen: string;
  Shown: Boolean;
begin
  for Index := 4 to 5 do
    CreateProject(ProjectIds[Index], ProjectNames[Index]);
  BuildAll(['Styled.lpi'], ['Debug']);
  BuildAll(['Styled.lpi', 'Plain.lpi'], ['Debug', 'Release']);
  for Index := 4 to 5 do
    for Mode in TStringArray.Create('Debug', 'Release') do
    begin
      Shown := ProgramShows(Folder(ProjectNames[Index]) + Native + Mode +
        PathDelim + ProjectNames[Index] + '.exe', ProjectNames[Index], Seen);
      AssertTrue(ProjectNames[Index] + ' in ' + Mode + ' shows its window, ' +
        'not ' + Seen, Shown);
    end;
end;

procedure TNewProjectsTests.TheModesAreWhatTheirNamesSay;
begin
  CreateProject(BuiltinConsoleId, 'Tool');
  WriteTestFile(Folder('Tool') + 'mainunit.pas',
    'unit mainunit;'#10'{$mode objfpc}{$H+}'#10'interface'#10 +
    'procedure Run;'#10'implementation'#10'procedure Run;'#10'begin'#10 +
    '  Write({$IFDEF DEBUG}''DEBUG ''{$ELSE}''''{$ENDIF},'#10 +
    '    {$IFDEF RELEASE}''RELEASE ''{$ELSE}''''{$ENDIF},'#10 +
    '    {$IFOPT R+}''range ''{$ELSE}''''{$ENDIF},'#10 +
    '    {$IFOPT Q+}''overflow ''{$ELSE}''''{$ENDIF},'#10 +
    '    {$IFOPT I+}''io ''{$ELSE}''''{$ENDIF},'#10 +
    '    {$IFOPT S+}''stack ''{$ELSE}''''{$ENDIF},'#10 +
    '    {$IFOPT C+}''assert ''{$ELSE}''''{$ENDIF},'#10 +
    '    {$IFOPT D+}''debug ''{$ELSE}''''{$ENDIF});'#10 +
    'end;'#10'end.'#10);
  BuildAll(['Tool.lpi'], ['Debug', 'Release']);
  AssertEquals('Debug finds mistakes',
    'DEBUG range overflow io stack assert debug ', OutputOf('Tool',
    'Debug'));
  AssertEquals('Release is fast and small', 'RELEASE io ',
    OutputOf('Tool', 'Release'));
end;

procedure TNewProjectsTests.APackageIsBuiltByLazarus;
begin
  CreateProject(BuiltinPackageId, 'Parts');
  AssertTrue('its unit has a name of its own', FileExists(Folder('Parts') +
    'partsunit.pas'));
  BuildAll(['Parts.lpk'], ['']);
  AssertTrue('and is compiled out of the sources', FileExists(
    Folder('Parts') + Native + 'partsunit.ppu'));
end;

procedure TNewProjectsTests.EveryPlatformOfThisMachineBuilds;
var
  Arguments, AtHome: array of TStringArray;
  Compiler: TFpcToolchain;
  Index: Integer;
  Platforms: TTyPlatforms;
begin
  Compiler := TFpcToolchainLocator.Find;
  AssertTrue('a compiler is found', Compiler.IsValid);
  Platforms := WithOwnPlatform(FindPlatforms(Concat([Compiler.Executable],
    CompilersIn(UsualCompilerFolders))), Compiler.Executable,
    Compiler.TargetCpu, Compiler.TargetOs);
  AssertTrue('its own platform is among them', PlatformIndex(Platforms,
    Compiler.TargetCpu, Compiler.TargetOs) >= 0);
  CreateProject(BuiltinConsoleId, 'Tool');
  CreateProject(BuiltinLibraryId, 'Shared');
  SetLength(Arguments, Length(Platforms));
  AtHome := nil;
  for Index := 0 to High(Platforms) do
  begin
    Arguments[Index] := ['--bm=Release', '--os=' + Platforms[Index].Os,
      '--cpu=' + Platforms[Index].Cpu, '--compiler=' +
      Platforms[Index].Compiler];
    if RunsHere(Platforms[Index].Cpu, Platforms[Index].Os) then
      AtHome := Concat(AtHome, [Arguments[Index]]);
  end;
  Build(['Tool.lpi'], Arguments);
  Build(['Shared.lpi'], AtHome);
  for Index := 0 to High(Platforms) do
  begin
    AssertTrue('the program for ' + Platforms[Index].Caption, FileExists(
      Folder('Tool') + SetDirSeparators(FillBuildMacros(
      ProgramFileName(NewProjectModeFolder + '/Tool', Platforms[Index].Os,
      False), 'Release', Platforms[Index].Cpu, Platforms[Index].Os))));
    if RunsHere(Platforms[Index].Cpu, Platforms[Index].Os) then
      AssertTrue('the library for ' + Platforms[Index].Caption, FileExists(
      Folder('Shared') + SetDirSeparators(FillBuildMacros(
      ProgramFileName(NewProjectModeFolder + '/Shared', Platforms[Index].Os,
      True), 'Release', Platforms[Index].Cpu, Platforms[Index].Os))));
  end;
end;

initialization
  RegisterTest(TNewProjectsTests);
end.
