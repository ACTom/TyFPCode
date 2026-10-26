unit test_deploy;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support, test_controller,
  tyfpcode.core.buildcontext, tyfpcode.core.launchprofile,
  tyfpcode.core.process, tyfpcode.run.deploy;

type
  TDeployTests = class(TTestCase)
  private
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FRegistry: TTyArtifactRegistry;
    FTempDir: string;
    function DemoContext: TTyBuildContext;
    function DemoArtifact(const AId, ASourceFile,
      APlatform: string): TTyArtifact;
    function DemoTarget(const ADestinationDirectory,
      APlatform: string): TTyDeployTarget;
    function DemoProfile(const AArtifactId, AExecutable: string
      ): TTyLaunchProfile;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure LocalCopyLandsByteIdentical;
    procedure LocalProviderNamesItsOperation;
    procedure MissingProviderReportsBuildableButNotRunnableWithoutSpawning;
    procedure UnknownArtifactIdRefusesWithoutSpawning;
    procedure ProfileArtifactIdResolvesInsteadOfPathStrings;
    procedure DeployStepRunsBetweenResolveAndLaunch;
    procedure ArtifactFromContextCarriesBuildRecord;
    procedure DirectoryTreeCopyLandsIdentical;
    procedure MissingSourceRefusesWithoutSpawning;
    procedure EmptyDestinationRefusesWithoutSpawning;
    procedure BlockedDestinationMapsCopyFailureWithoutSpawning;
    procedure EmptyArtifactIdFallsBackToExecutable;
    procedure ArtifactKindNamesCoverSpecTypes;
    procedure NonEmptyArtifactIdSurvivesSidecarRoundTrip;
  end;

implementation

procedure TDeployTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode deploy ');
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
  FRegistry := TTyArtifactRegistry.Create;
end;

procedure TDeployTests.TearDown;
var
  FailedPath: string;
begin
  FRegistry.Free;
  FRegistry := nil;
  FProcessesRef := nil;
  FProcesses := nil;
  AssertTrue('the deploy test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TDeployTests.DemoContext: TTyBuildContext;
begin
  Result := Default(TTyBuildContext);
  Result.ProjectPath := IncludeTrailingPathDelimiter(FTempDir) + 'demo.lpi';
  Result.ConfigurationName := 'Debug';
  Result.ToolchainId := 'tc-demo';
  Result.ToolchainFingerprint := 'toolchain-demo';
end;

function TDeployTests.DemoArtifact(const AId, ASourceFile,
  APlatform: string): TTyArtifact;
var
  Outputs: array of string;
begin
  SetLength(Outputs, 1);
  Outputs[0] := ASourceFile;
  Result := ArtifactFromContext(AId, akExecutable, DemoContext, APlatform,
    ASourceFile, Outputs);
end;

function TDeployTests.DemoTarget(const ADestinationDirectory,
  APlatform: string): TTyDeployTarget;
begin
  Result := Default(TTyDeployTarget);
  Result.Name := 'local-copy';
  Result.Environment := 'local';
  Result.DestinationDirectory := ADestinationDirectory;
  Result.Platform := APlatform;
end;

function TDeployTests.DemoProfile(const AArtifactId,
  AExecutable: string): TTyLaunchProfile;
begin
  Result := Default(TTyLaunchProfile);
  Result.Name := 'demo';
  Result.ProjectPath := IncludeTrailingPathDelimiter(FTempDir) + 'demo.lpi';
  Result.ConfigurationName := 'Debug';
  Result.Executable := AExecutable;
  Result.ArtifactId := AArtifactId;
  SetLength(Result.Arguments, 1);
  Result.Arguments[0] := '--run';
  Result.WorkingDirectory := FTempDir;
end;

procedure TDeployTests.LocalCopyLandsByteIdentical;
var
  Artifact: TTyArtifact;
  Destination: string;
  ErrorText: string;
  Operation: TTyDeployOperation;
  Provider: IDeployProvider;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'demo.exe';
  WriteTestFile(Source, 'MZ-deploy-payload-77' + #10);
  Destination := IncludeTrailingPathDelimiter(FTempDir) + 'dest';
  Artifact := DemoArtifact('demo-artifact', Source, 'win64');
  Provider := TTyLocalDeployProvider.Create;
  AssertTrue('the local copy deploys', Provider.Deploy(Artifact,
    DemoTarget(Destination, 'win64'), Operation, ErrorText));
  AssertTrue('the deployed file exists: ' + Operation.DeployedLocation,
    FileExists(Operation.DeployedLocation));
  AssertEquals('the copy lands byte-identical', ReadTestFile(Source),
    ReadTestFile(Operation.DeployedLocation));
end;

procedure TDeployTests.LocalProviderNamesItsOperation;
var
  Artifact: TTyArtifact;
  Destination: string;
  ErrorText: string;
  Operation: TTyDeployOperation;
  Provider: IDeployProvider;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'tool.exe';
  WriteTestFile(Source, 'MZ-tool-payload' + #10);
  Destination := IncludeTrailingPathDelimiter(FTempDir) + 'out';
  Artifact := DemoArtifact('tool-artifact', Source, 'win64');
  Provider := TTyLocalDeployProvider.Create;
  AssertTrue('the local copy deploys', Provider.Deploy(Artifact,
    DemoTarget(Destination, 'win64'), Operation, ErrorText));
  AssertEquals('the operation names the provider', 'local-copy',
    Operation.ProviderName);
  AssertEquals('the operation names the artifact', 'tool-artifact',
    Operation.ArtifactId);
  AssertEquals('the operation names the source', Source,
    Operation.SourceLocation);
  AssertTrue('the deployed location is reported',
    Operation.DeployedLocation <> '');
end;

procedure TDeployTests.MissingProviderReportsBuildableButNotRunnableWithoutSpawning;
var
  Artifact: TTyArtifact;
  Pipeline: TTyDeployPipeline;
  Result: TTyDeployLaunchResult;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'far.exe';
  WriteTestFile(Source, 'MZ-far-payload' + #10);
  Artifact := DemoArtifact('far-artifact', Source, 'far-platform-99');
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    Pipeline.AddProvider(TTyLocalDeployProvider.Create);
    AssertFalse('an undeployable platform must not launch',
      Pipeline.ExecuteArtifact(Artifact,
        DemoTarget(IncludeTrailingPathDelimiter(FTempDir) + 'dest',
          'win64'), [], FTempDir, Result));
    AssertTrue('the outcome is not runnable', Result.NotRunnable);
    AssertTrue('the reason names the phrase: ' + Result.Reason,
      Pos('buildable but not runnable', Result.Reason) > 0);
    AssertTrue('the reason names the artifact: ' + Result.Reason,
      Pos('far-artifact', Result.Reason) > 0);
    AssertEquals('nothing spawns', 0, FProcesses.CreatedCount);
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.UnknownArtifactIdRefusesWithoutSpawning;
var
  Pipeline: TTyDeployPipeline;
  Profile: TTyLaunchProfile;
  Result: TTyDeployLaunchResult;
begin
  Profile := DemoProfile('missing-id',
    IncludeTrailingPathDelimiter(FTempDir) + 'gone.exe');
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    Pipeline.AddProvider(TTyLocalDeployProvider.Create);
    AssertFalse('an unknown artifact must not launch',
      Pipeline.ExecuteProfile(Profile, EmptyDeployTarget, Result));
    AssertTrue('the reason names the miss: ' + Result.Reason,
      Pos('not known', Result.Reason) > 0);
    AssertTrue('the reason names the id: ' + Result.Reason,
      Pos('missing-id', Result.Reason) > 0);
    AssertEquals('nothing spawns', 0, FProcesses.CreatedCount);
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.ProfileArtifactIdResolvesInsteadOfPathStrings;
var
  Artifact: TTyArtifact;
  Pipeline: TTyDeployPipeline;
  Profile: TTyLaunchProfile;
  Result: TTyDeployLaunchResult;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'real.exe';
  WriteTestFile(Source, 'MZ-real-payload' + #10);
  Artifact := DemoArtifact('demo-artifact', Source, 'win64');
  FRegistry.Add(Artifact);
  Profile := DemoProfile('demo-artifact',
    IncludeTrailingPathDelimiter(FTempDir) + 'gone.exe');
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    AssertTrue('the artifact id resolves', Pipeline.ExecuteProfile(Profile,
      EmptyDeployTarget, Result));
    AssertTrue('the resolve launches', Result.Launched);
    AssertEquals('one runner starts', 1, FProcesses.CreatedCount);
    AssertEquals('the registry output launches, not the path string',
      Source, FProcesses.LastRunner.Spec.Executable);
    AssertEquals('the profile argument reaches the program', '--run',
      FProcesses.LastRunner.Spec.Arguments[0]);
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.DeployStepRunsBetweenResolveAndLaunch;
var
  Artifact: TTyArtifact;
  Destination: string;
  Pipeline: TTyDeployPipeline;
  Profile: TTyLaunchProfile;
  Result: TTyDeployLaunchResult;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'app.exe';
  WriteTestFile(Source, 'MZ-app-payload-12' + #10);
  Artifact := DemoArtifact('app-artifact', Source, 'win64');
  FRegistry.Add(Artifact);
  Destination := IncludeTrailingPathDelimiter(FTempDir) + 'deploy';
  Profile := DemoProfile('app-artifact', Source);
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    Pipeline.AddProvider(TTyLocalDeployProvider.Create);
    AssertTrue('the deploy step launches', Pipeline.ExecuteProfile(Profile,
      DemoTarget(Destination, 'win64'), Result));
    AssertTrue('the launch is reported', Result.Launched);
    AssertEquals('one runner starts', 1, FProcesses.CreatedCount);
    AssertEquals('the deployed location launches',
      Result.DeployedLocation, FProcesses.LastRunner.Spec.Executable);
    AssertTrue('the deployed location lives under the destination: ' +
      Result.DeployedLocation,
      Pos(Destination, Result.DeployedLocation) = 1);
    AssertTrue('the deployed file exists', FileExists(
      Result.DeployedLocation));
    AssertEquals('the deployed copy is byte-identical',
      ReadTestFile(Source), ReadTestFile(Result.DeployedLocation));
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.ArtifactFromContextCarriesBuildRecord;
var
  Artifact: TTyArtifact;
  Context: TTyBuildContext;
  Outputs: array of string;
  Source: string;
begin
  Context := DemoContext;
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'ctx.exe';
  SetLength(Outputs, 1);
  Outputs[0] := Source;
  Artifact := ArtifactFromContext('ctx-artifact', akExecutable, Context,
    'win64', Source, Outputs);
  AssertEquals('the stable id survives', 'ctx-artifact', Artifact.Id);
  AssertEquals('the build record is the context identity',
    Context.Identity, Artifact.BuildRecord);
  AssertEquals('the project path follows the context',
    Context.ProjectPath, Artifact.ProjectPath);
  AssertEquals('the typed kind survives', Ord(akExecutable),
    Ord(Artifact.Kind));
end;

procedure TDeployTests.DirectoryTreeCopyLandsIdentical;
var
  Artifact: TTyArtifact;
  Destination: string;
  ErrorText: string;
  NestedFile: string;
  Operation: TTyDeployOperation;
  Outputs: array of string;
  Provider: IDeployProvider;
  SourceDirectory: string;
  TopFile: string;
begin
  SourceDirectory := IncludeTrailingPathDelimiter(FTempDir) + 'bundle';
  AssertTrue('the bundle subdirectory is made',
    ForceDirectories(IncludeTrailingPathDelimiter(SourceDirectory) + 'sub'));
  TopFile := IncludeTrailingPathDelimiter(SourceDirectory) + 'app.exe';
  NestedFile := IncludeTrailingPathDelimiter(SourceDirectory) + 'sub' +
    PathDelim + 'helper.dat';
  WriteTestFile(TopFile, 'MZ-bundle-payload' + #10);
  WriteTestFile(NestedFile, 'helper-bytes-99' + #10);
  SetLength(Outputs, 1);
  Outputs[0] := SourceDirectory;
  Artifact := ArtifactFromContext('bundle-artifact', akDeployableDirectory,
    DemoContext, 'win64', SourceDirectory, Outputs);
  Destination := IncludeTrailingPathDelimiter(FTempDir) + 'dest';
  Provider := TTyLocalDeployProvider.Create;
  AssertTrue('the directory artifact deploys', Provider.Deploy(Artifact,
    DemoTarget(Destination, 'win64'), Operation, ErrorText));
  AssertEquals('the operation names the source', SourceDirectory,
    Operation.SourceLocation);
  AssertTrue('the deployed tree exists: ' + Operation.DeployedLocation,
    DirectoryExists(Operation.DeployedLocation));
  AssertEquals('the top file lands byte-identical',
    ReadTestFile(TopFile), ReadTestFile(
      IncludeTrailingPathDelimiter(Operation.DeployedLocation) + 'app.exe'));
  AssertEquals('the nested file lands byte-identical',
    ReadTestFile(NestedFile), ReadTestFile(
      IncludeTrailingPathDelimiter(Operation.DeployedLocation) + 'sub' +
      PathDelim + 'helper.dat'));
end;

procedure TDeployTests.MissingSourceRefusesWithoutSpawning;
var
  Artifact: TTyArtifact;
  Pipeline: TTyDeployPipeline;
  Result: TTyDeployLaunchResult;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'gone.exe';
  Artifact := DemoArtifact('gone-artifact', Source, 'win64');
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    Pipeline.AddProvider(TTyLocalDeployProvider.Create);
    AssertFalse('a missing source must not launch',
      Pipeline.ExecuteArtifact(Artifact,
        DemoTarget(IncludeTrailingPathDelimiter(FTempDir) + 'dest',
          'win64'), [], FTempDir, Result));
    AssertFalse('the outcome is not a launch', Result.Launched);
    AssertFalse('the outcome is not a platform refusal',
      Result.NotRunnable);
    AssertEquals('the reason names the missing prefix',
      1, Pos(DeployArtifactMissingPrefix, Result.Reason));
    AssertTrue('the reason names the source: ' + Result.Reason,
      Pos('gone.exe', Result.Reason) > 0);
    AssertEquals('nothing spawns', 0, FProcesses.CreatedCount);
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.EmptyDestinationRefusesWithoutSpawning;
var
  Artifact: TTyArtifact;
  Pipeline: TTyDeployPipeline;
  Result: TTyDeployLaunchResult;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'app.exe';
  WriteTestFile(Source, 'MZ-app-payload' + #10);
  Artifact := DemoArtifact('app-artifact', Source, 'win64');
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    Pipeline.AddProvider(TTyLocalDeployProvider.Create);
    AssertFalse('an undeclared destination must not launch',
      Pipeline.ExecuteArtifact(Artifact, DemoTarget('', 'win64'), [],
        FTempDir, Result));
    AssertFalse('the outcome is not a launch', Result.Launched);
    AssertFalse('the outcome is not a platform refusal',
      Result.NotRunnable);
    AssertEquals('the reason names the destination prefix',
      1, Pos(DeployDestinationMissingPrefix, Result.Reason));
    AssertTrue('the reason names the artifact: ' + Result.Reason,
      Pos('app-artifact', Result.Reason) > 0);
    AssertEquals('nothing spawns', 0, FProcesses.CreatedCount);
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.BlockedDestinationMapsCopyFailureWithoutSpawning;
var
  Artifact: TTyArtifact;
  Blocker: string;
  Pipeline: TTyDeployPipeline;
  Result: TTyDeployLaunchResult;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'app.exe';
  WriteTestFile(Source, 'MZ-app-payload' + #10);
  Blocker := IncludeTrailingPathDelimiter(FTempDir) + 'blocker';
  WriteTestFile(Blocker, 'i am a file, not a directory');
  Artifact := DemoArtifact('app-artifact', Source, 'win64');
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    Pipeline.AddProvider(TTyLocalDeployProvider.Create);
    AssertFalse('a blocked destination must not launch',
      Pipeline.ExecuteArtifact(Artifact, DemoTarget(Blocker, 'win64'), [],
        FTempDir, Result));
    AssertFalse('the outcome is not a launch', Result.Launched);
    AssertFalse('the outcome is not a platform refusal',
      Result.NotRunnable);
    AssertEquals('the reason maps the copy failure',
      1, Pos(DeployCopyFailedPrefix, Result.Reason));
    AssertEquals('nothing spawns', 0, FProcesses.CreatedCount);
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.EmptyArtifactIdFallsBackToExecutable;
var
  Pipeline: TTyDeployPipeline;
  Profile: TTyLaunchProfile;
  Result: TTyDeployLaunchResult;
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(FTempDir) + 'legacy.exe';
  WriteTestFile(Source, 'MZ-legacy-payload' + #10);
  Profile := DemoProfile('', Source);
  Pipeline := TTyDeployPipeline.Create(FProcessesRef, FRegistry);
  try
    AssertTrue('an empty artifact id still launches the executable',
      Pipeline.ExecuteProfile(Profile, EmptyDeployTarget, Result));
    AssertTrue('the launch is reported', Result.Launched);
    AssertEquals('one runner starts', 1, FProcesses.CreatedCount);
    AssertEquals('the executable launches', Source,
      FProcesses.LastRunner.Spec.Executable);
    AssertEquals('the profile argument reaches the program', '--run',
      FProcesses.LastRunner.Spec.Arguments[0]);
  finally
    Pipeline.Free;
  end;
end;

procedure TDeployTests.ArtifactKindNamesCoverSpecTypes;
const
  Kinds: array[0..7] of TTyArtifactKind = (akExecutable, akLibrary,
    akPackage, akTestBinary, akDebugSymbols, akMapFile,
    akApplicationBundle, akDeployableDirectory);
  Names: array[0..7] of string = ('Executable', 'Library', 'Package',
    'TestBinary', 'DebugSymbols', 'MapFile', 'ApplicationBundle',
    'DeployableDirectory');
var
  Index: Integer;
begin
  for Index := 0 to High(Kinds) do
    AssertEquals('the kind name is stable: ' + Names[Index],
      Names[Index], ArtifactKindName(Kinds[Index]));
end;

procedure TDeployTests.NonEmptyArtifactIdSurvivesSidecarRoundTrip;
var
  ErrorReason: string;
  Loaded: TTyLaunchProfile;
  Profile: TTyLaunchProfile;
  Reloaded: TTyLaunchProfileStore;
  Stored: TTyLaunchProfileStore;
begin
  Profile := DemoProfile('artifact-77',
    IncludeTrailingPathDelimiter(FTempDir) + 'demo.exe');
  Stored := TTyLaunchProfileStore.Create(
    LaunchProfileSidecarPath(FTempDir));
  try
    Stored.Add(Profile);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyLaunchProfileStore.Create(
    LaunchProfileSidecarPath(FTempDir));
  try
    AssertTrue('the sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertEquals('one profile survives the round trip', 1, Reloaded.Count);
    AssertTrue('the profile is found by name',
      Reloaded.TryFind('demo', Loaded));
    AssertEquals('the artifact id survives', 'artifact-77',
      Loaded.ArtifactId);
    AssertEquals('the executable survives beside it', Profile.Executable,
      Loaded.Executable);
  finally
    Reloaded.Free;
  end;
end;

initialization
  RegisterTest(TDeployTests);

end.
