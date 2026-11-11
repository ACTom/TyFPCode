unit test_launchprofile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support, test_controller,
  test_editor_binding,
  tyfpcode.app.controller, tyfpcode.core.launchprofile,
  tyfpcode.core.process,
  tyfpcode.core.textsurface, tyfpcode.build.outputsurface,
  tyfpcode.build.outputchannels;

type
  TLaunchProfileTests = class(TTestCase)
  private
    FController: TAppController;
    FDialogs: TFakeAppDialogs;
    FDialogsRef: ITyAppDialogs;
    FEditorSurface: TFakeTextSurface;
    FEditorSurfaceRef: ITyTextSurface;
    FOutputSurface: TFakeOutputSurface;
    FOutputSurfaceRef: ITyOutputSurface;
    FOutputChannels: TTyOutputChannels;
    FOutputView: TTyOutputView;
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FTempDir: string;
    FToolchains: TFakeToolchainSource;
    FToolchainsRef: ITyToolchainSource;
    function DemoProfile(const AProjectPath, AExecutable: string
      ): TTyLaunchProfile;
    function MessagesContain(const AFragment: string): Boolean;
    function SidecarPath: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SidecarRoundTripPreservesEveryField;
    procedure MissingSidecarLoadsEmpty;
    procedure MalformedSidecarReportsAndLoadsNothing;
    procedure RunProfileRunsTheNamedExecutableWithItsArguments;
    procedure RunProfileRefusesAMissingExecutable;
    procedure RunProfileRefusesAnUnresolvedProject;
  end;

implementation

const
  ProfileProductVersion = '0.1.0.99';
  ProfileConfigPath = 'C:\fake\lazarus-config';
  ProfileWorkerPath = 'C:\fake\tyfpcode-langworker.exe';

procedure TLaunchProfileTests.SetUp;
var
  EditorView: TTyEditorView;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('ty fpcode launchprofile ');

  FEditorSurface := TFakeTextSurface.Create;
  FEditorSurfaceRef := FEditorSurface;
  FOutputSurface := TFakeOutputSurface.Create;
  FOutputSurfaceRef := FOutputSurface;
  FDialogs := TFakeAppDialogs.Create;
  FDialogsRef := FDialogs;
  FToolchains := TFakeToolchainSource.Create;
  FToolchainsRef := FToolchains;
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;

  EditorView := TTyEditorView.Create(FEditorSurfaceRef);
  FOutputChannels := TTyOutputChannels.Create(FOutputSurfaceRef);
  FOutputView := FOutputChannels.View(tocBuild);
  FController := TAppController.Create(EditorView, FOutputChannels, FDialogsRef,
    FToolchainsRef, FProcessesRef, ProfileProductVersion,
    ProfileConfigPath, ProfileWorkerPath);
end;

procedure TLaunchProfileTests.TearDown;
var
  FailedPath: string;
begin
  FController.Free;
  FController := nil;
  FOutputView := nil;
  FProcessesRef := nil;
  FProcesses := nil;
  FToolchainsRef := nil;
  FToolchains := nil;
  FDialogsRef := nil;
  FDialogs := nil;
  FOutputSurfaceRef := nil;
  FOutputSurface := nil;
  FEditorSurfaceRef := nil;
  FEditorSurface := nil;
  AssertTrue('the launch profile test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TLaunchProfileTests.SidecarPath: string;
begin
  Result := LaunchProfileSidecarPath(FTempDir);
end;

function TLaunchProfileTests.DemoProfile(const AProjectPath,
  AExecutable: string): TTyLaunchProfile;
begin
  Result := Default(TTyLaunchProfile);
  Result.Name := 'demo';
  Result.ProjectPath := AProjectPath;
  Result.ConfigurationName := 'Debug';
  Result.Executable := AExecutable;
  SetLength(Result.Arguments, 2);
  Result.Arguments[0] := '--run';
  Result.Arguments[1] := 'a value with spaces';
  Result.WorkingDirectory := FTempDir;
  SetLength(Result.Environment, 1);
  Result.Environment[0].Name := 'DEMO_FLAG';
  Result.Environment[0].Value := '1';
  Result.NewConsoleWindow := True;
end;

function TLaunchProfileTests.MessagesContain(const AFragment: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to FDialogs.Messages.Count - 1 do
    if Pos(AFragment, FDialogs.Messages[Index]) > 0 then
      Exit(True);
  Result := False;
end;

procedure TLaunchProfileTests.SidecarRoundTripPreservesEveryField;
var
  ErrorReason: string;
  Loaded: TTyLaunchProfile;
  ProjectPath: string;
  Reloaded: TTyLaunchProfileStore;
  Stored: TTyLaunchProfileStore;
begin
  ProjectPath := IncludeTrailingPathDelimiter(FTempDir) + 'demo.lpi';
  WriteTestFile(ProjectPath, '<?xml version="1.0"?>' + #13#10);
  Stored := TTyLaunchProfileStore.Create(SidecarPath);
  try
    Stored.Add(DemoProfile(ProjectPath,
      IncludeTrailingPathDelimiter(FTempDir) + 'demo.exe'));
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyLaunchProfileStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one profile survives the round trip', 1, Reloaded.Count);
    AssertTrue('the profile is found by name',
      Reloaded.TryFind('demo', Loaded));
    AssertEquals('the project path survives', ProjectPath,
      Loaded.ProjectPath);
    AssertEquals('the configuration survives', 'Debug',
      Loaded.ConfigurationName);
    AssertEquals('both arguments survive', 2, Length(Loaded.Arguments));
    AssertEquals('an argument with spaces survives verbatim',
      'a value with spaces', Loaded.Arguments[1]);
    AssertEquals('the working directory survives', FTempDir,
      Loaded.WorkingDirectory);
    AssertEquals('the environment survives', 1, Length(Loaded.Environment));
    AssertEquals('the environment name survives', 'DEMO_FLAG',
      Loaded.Environment[0].Name);
    AssertEquals('the console behaviour survives', True,
      Loaded.NewConsoleWindow);
  finally
    Reloaded.Free;
  end;
end;

procedure TLaunchProfileTests.MissingSidecarLoadsEmpty;
var
  ErrorReason: string;
  Stored: TTyLaunchProfileStore;
begin
  Stored := TTyLaunchProfileStore.Create(SidecarPath);
  try
    AssertTrue('a missing sidecar is an empty store, not a failure',
      Stored.Load(ErrorReason));
    AssertEquals('and it holds no profiles', 0, Stored.Count);
  finally
    Stored.Free;
  end;
end;

procedure TLaunchProfileTests.MalformedSidecarReportsAndLoadsNothing;
var
  ErrorReason: string;
  Stored: TTyLaunchProfileStore;
begin
  AssertTrue('the sidecar directory is writable',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, 'this is not json {{{');
  Stored := TTyLaunchProfileStore.Create(SidecarPath);
  try
    AssertFalse('a malformed sidecar must not load',
      Stored.Load(ErrorReason));
    AssertEquals('and it holds no profiles', 0, Stored.Count);
    AssertTrue('the reason must name the file',
      Pos(LaunchProfilesFileName, ErrorReason) > 0);
  finally
    Stored.Free;
  end;
end;

procedure TLaunchProfileTests.RunProfileRunsTheNamedExecutableWithItsArguments;
var
  ExecutablePath, ProjectPath: string;
  Profile: TTyLaunchProfile;
begin
  ProjectPath := IncludeTrailingPathDelimiter(FTempDir) + 'demo.lpi';
  ExecutablePath := IncludeTrailingPathDelimiter(FTempDir) + 'demo.exe';
  WriteTestFile(ProjectPath, '<?xml version="1.0"?>' + #13#10);
  WriteTestFile(ExecutablePath, 'MZ');
  Profile := DemoProfile(ProjectPath, ExecutablePath);
  AssertTrue('a resolved profile runs', FController.RunProfile(Profile,
    nil));
  AssertEquals('one runner starts', 1, FProcesses.CreatedCount);
  AssertEquals('the named executable launches', ExecutablePath,
    FProcesses.LastRunner.Spec.Executable);
  AssertEquals('both arguments reach the program', 2,
    Length(FProcesses.LastRunner.Spec.Arguments));
  AssertEquals('an argument with spaces is passed verbatim',
    'a value with spaces', FProcesses.LastRunner.Spec.Arguments[1]);
  AssertEquals('the profile working directory applies', FTempDir,
    FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TLaunchProfileTests.RunProfileRefusesAMissingExecutable;
var
  Profile: TTyLaunchProfile;
  ProjectPath: string;
begin
  ProjectPath := IncludeTrailingPathDelimiter(FTempDir) + 'demo.lpi';
  WriteTestFile(ProjectPath, '<?xml version="1.0"?>' + #13#10);
  Profile := DemoProfile(ProjectPath,
    IncludeTrailingPathDelimiter(FTempDir) + 'gone.exe');
  AssertFalse('a missing executable must not run',
    FController.RunProfile(Profile, nil));
  AssertTrue('the reason must say it was not found',
    MessagesContain('not found'));
  AssertEquals('and no runner starts', 0, FProcesses.CreatedCount);
end;

procedure TLaunchProfileTests.RunProfileRefusesAnUnresolvedProject;
var
  ExecutablePath: string;
  Profile: TTyLaunchProfile;
begin
  ExecutablePath := IncludeTrailingPathDelimiter(FTempDir) + 'demo.exe';
  WriteTestFile(ExecutablePath, 'MZ');
  Profile := DemoProfile(
    IncludeTrailingPathDelimiter(FTempDir) + 'gone.lpi', ExecutablePath);
  AssertFalse('an unresolved project must not run',
    FController.RunProfile(Profile, nil));
  AssertTrue('the reason must name the project',
    MessagesContain('gone.lpi'));
  AssertEquals('and no runner starts', 0, FProcesses.CreatedCount);
end;

initialization
  RegisterTest(TLaunchProfileTests);

end.
