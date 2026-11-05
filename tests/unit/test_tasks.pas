unit test_tasks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Sockets, ssockets, fpcunit, testregistry, test_support, test_controller,
  tyfpcode.core.process, tyfpcode.term.task, tyfpcode.term.store,
  tyfpcode.term.commandtask, tyfpcode.term.history, tyfpcode.term.variables,
  tyfpcode.term.tools, tyfpcode.term.crashledger;

type
  TTaskTests = class(TTestCase)
  private
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FTempDir: string;
    function DemoTask(const AName: string): TTyTask;
    function SidecarPath: string;
    function CrashLedgerPath: string;
    function StartRun(const ATask: TTyTask): TTyTaskRun;
    function DemoEffectCommand(const ACommandId, AParentOpId: string;
      out AError: string): Boolean;
    function ListenOnLoopback(out APort: Word): LongInt;
    function HookCommandDeps(const ACommandId: string;
      out ARegistered: Boolean): TTyTaskNameArray;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SidecarRoundTripPreservesEveryField;
    procedure BuildHooksRoundTripPreservesNames;
    procedure LaunchHooksRoundTripPreservesNames;
    procedure DeployHooksRoundTripPreservesNames;
    procedure DebugHooksRoundTripPreservesNames;
    procedure MissingSidecarLoadsEmpty;
    procedure SecretNeverReachesTheSharedFile;
    procedure RunPlanOrdersDependenciesFirst;
    procedure CycleRefusesNamingTheLoop;
    procedure UnknownTaskRefusesByName;
    procedure SharedResourceRefusesNamingResourceAndTasks;
    procedure MixedExecutionTargetsRefuseNamingBoth;
    procedure UntargetedPlusLocalCountsAsOneTarget;
    procedure DisjointResourcesResolveInOrder;
    procedure UndeclaredResourcesResolveUntouched;
    procedure UnsupportedTaskRefusesNamingTheTask;
    procedure UnsupportedDependencyRefusesNamingTheBadNode;
    procedure CommandReferenceResolvesUntouched;
    procedure ConstructionStartsNothingAndStartSpawnsOnce;
    procedure RunStreamsOutputAndExitThroughTheSession;
    procedure FloodTailsTranscriptKeepingLatestWithMarker;
    procedure ModestOutputLeavesTranscriptUnmarked;
    procedure MatcherHitBecomesADiagnostic;
    procedure MultilineRoutesStartPlusContinuationsAsOneDiagnostic;
    procedure MultilineBoundCompletesWithoutBlank;
    procedure MultilineExitFlushCompletesTrailingStart;
    procedure MultilineMalformedDegradesWhileLegacyHits;
    procedure MultilineMalformedStagesAConfigurationDiagnostic;
    procedure MultilineMalformedSiblingStillRoutesBesideTheDiagnostic;
    procedure SingleMalformedDegradesWithAConfigurationDiagnostic;
    procedure SingleValidSiblingRoutesBesideAMalformedEntry;
    procedure SingleEmptyPatternRoutesNothingWithoutADiagnostic;
    procedure ReadinessOutputSignalPromotesToReadyWhileRunning;
    procedure ReadinessStaysWatchingWhileRunningWithoutSignal;
    procedure ReadinessTimeoutDegradesWhileStillRunning;
    procedure ReadinessRuledExitWithoutSignalDegrades;
    procedure ReadinessRulelessExitStopsWithLegacyText;
    procedure ReadinessStopBeforeExitStops;
    procedure ReadinessProviderSignalsMoveOnlyOwnedStates;
    procedure ReadinessWaitAnswersReadyVersusDeadline;
    procedure ReadinessPortObservationPromotesToReadyWhileRunning;
    procedure ReadinessUnlistenedPortKeepsWatchingWithoutADiagnostic;
    procedure ReadinessPortRoundTripPreservesPort;
    procedure MissingReadinessPortDefaultsToNone;
    procedure DetachReleasesAGrantedRunWithoutAStopRequest;
    procedure ShellLineTaskRunsThroughTheShell;
    procedure ToolCarriesEnvironmentIntoTheTask;
    procedure DetachedRunDisclaimsOwnership;
    procedure ExternalToolsRoundTripPreservesEveryField;
    procedure ExternalToolTitleRoundTripPreservesTitle;
    procedure SidecarWithoutTitleKeyLoadsEmpty;
    procedure ExternalToolIconRoundTripPreservesIcon;
    procedure SidecarWithoutIconKeyLoadsEmpty;
    procedure ExternalToolOriginRoundTripPreservesOrigin;
    procedure SidecarWithoutOriginKeyLoadsUser;
    procedure UnknownToolOriginRefusesNamingIt;
    procedure ExternalToolContextRoundTripPreservesContext;
    procedure SidecarWithoutContextKeyLoadsEmpty;
    procedure ExternalToolInputRoundTripPreservesPolicy;
    procedure SidecarWithoutInputKeyLoadsEmpty;
    procedure ExternalToolOutputRoundTripPreservesPolicy;
    procedure SidecarWithoutOutputKeyLoadsEmpty;
    procedure ExternalToolPresentationRoundTripPreservesPolicy;
    procedure SidecarWithoutPresentationKeyLoadsEmpty;
    procedure ExternalToolPlacementRoundTripPreservesPlacement;
    procedure SidecarWithoutPlacementKeyLoadsEmpty;
    procedure ExternalToolTrustRoundTripPreservesRequirement;
    procedure SidecarWithoutTrustKeyLoadsEmpty;
    procedure SidecarWithoutToolsKeyLoadsEmpty;
    procedure MalformedToolEntryRefusesWithZeroTools;
    procedure CommandRoundTripPreservesReference;
    procedure RegisteredCommandExecutesRecordingAncestry;
    procedure CommandDepsCycleRefusesNamingTheLoop;
    procedure UnknownCommandRefusesByName;
    procedure HistoryRecordsStructureAndResult;
    procedure HistoryDropsOldestBeyondCap;
    procedure HistoryLastResultFindsLatest;
    procedure VariablesExpandWorkspaceFolderAndEnv;
    procedure VariablesExpandProjectDirAndActiveFile;
    procedure VariablesRefuseUnknownTokenNamingIt;
    procedure VariablesRefuseInputTokenWithSameShape;
    procedure VariablesHideSecretValuesKeepingBoundaries;
    procedure InputsRoundTripPreservesDeclarationsWithoutValues;
    procedure MultipleChoiceRoundTripsByName;
    procedure UnknownKindTextFallsBackToText;
    procedure OriginAndGroupRoundTripPreservesBoth;
    procedure MissingOriginAndGroupDefaultToWorkspaceAndEmpty;
    procedure UnknownOriginRefusesNamingIt;
    procedure ResolvedPlanCarriesOriginAndGroup;
    procedure AutoRunRoundTripPreservesGranted;
    procedure MissingAutoRunDefaultsToManual;
    procedure ResolvedPlanCarriesAutoRun;
    procedure AlwaysRunRoundTripPreservesCleanup;
    procedure MissingAlwaysRunDefaultsToFailFast;
    procedure ContinueIndependentRoundTripPreservesBranch;
    procedure MissingContinueIndependentDefaultsToFailFast;
    procedure DefaultInGroupRoundTripPreservesFlag;
    procedure MissingDefaultInGroupDefaultsToNoRole;
    procedure RedefineExecutableMarksCommandChanged;
    procedure RedefineGroupAloneMarksCommandUnchanged;
    procedure OnOpenRoundTripPreservesDeclared;
    procedure MissingOnOpenDefaultsToOff;
    procedure ResolvedPlanCarriesOnOpen;
    procedure OnSaveRoundTripPreservesDeclared;
    procedure MissingOnSaveDefaultsToOff;
    procedure ResolvedPlanCarriesOnSave;
    procedure OnSaveBehaviorRoundTripPreservesDeclared;
    procedure MissingOnSaveBehaviorDefaultsSafely;
    procedure ResolvedPlanCarriesOnSaveBehavior;
    procedure RedefineOnSaveBehaviorAloneMarksCommandUnchanged;
    procedure InputTokenResolvesFromProvidedMap;
    procedure UndeclaredInputNameRefusesNamingIt;
    procedure PasswordInputHidesValueInPreview;
    procedure VariablesExpandBuildContextTokens;
    procedure VariablesEmptyBuildContextKeepsProvenance;
    procedure VariablesRefuseUnknownToolchainNamingIt;
    procedure SelectionExpandsWithProvenance;
    procedure EmptySelectionExpandsEmptyWithProvenance;
    procedure VariablesTrailNamesTokensWithOrigins;
    procedure VariablesTrailDedupsRepeatedToken;
    procedure VariablesTrailStaysEmptyWithoutTokens;
    procedure TaskDiagnosticLineStagesFileLineColumn;
    procedure TaskPlainLineStagesNothingWhileRecording;
    procedure CrashLedgerNoteUpsertsOneEntryPerPlan;
    procedure CrashLedgerSettleDropsThePlanKey;
    procedure CrashLedgerUncleanSurvivesAReload;
    procedure CrashLedgerMissingLoadsEmpty;
    procedure CrashLedgerMalformedLoadsEmpty;
  end;

implementation

procedure TTaskTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode tasks ');
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
end;

procedure TTaskTests.TearDown;
var
  FailedPath: string;
begin
  FProcessesRef := nil;
  FProcesses := nil;
  AssertTrue('the tasks test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TTaskTests.DemoTask(const AName: string): TTyTask;
begin
  Result := Default(TTyTask);
  Result.Name := AName;
  Result.Executable := 'task-exe';
  SetLength(Result.Arguments, 1);
  Result.Arguments[0] := '--check';
  Result.WorkingDirectory := FTempDir;
end;

function TTaskTests.SidecarPath: string;
begin
  Result := TaskSidecarPath(FTempDir);
end;

function TTaskTests.StartRun(const ATask: TTyTask): TTyTaskRun;
var
  ErrorText: string;
begin
  Result := TTyTaskRun.Create(FProcessesRef, ATask);
  if not Result.Start(ErrorText) then
  begin
    Result.Free;
    Fail('the task run starts through the session: ' + ErrorText);
  end;
end;

procedure TTaskTests.SidecarRoundTripPreservesEveryField;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  ShellTask, Task: TTyTask;
  Stored: TTyTaskStore;
begin
  Task := DemoTask('build');
  Task.LabelText := 'Build all';
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'BUILD_MODE';
  Task.Environment[0].Value := 'Debug';
  Task.Environment[0].Secret := False;
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 60000;
  Task.Background := True;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'fpc';
  Task.Matchers[0].Pattern := 'Error: ';
  Task.Matchers[0].MaxLines := 8;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'clean';
  Task.DependencyOrder := 'sequential';
  Task.PresentationPolicy := 'reveal-never';
  Task.CancellationPolicy := 'terminate-tree';
  Task.RestartPolicy := 'retry-once';
  Task.ClosePolicy := 'terminate-tree';
  Task.AllowDetached := True;
  SetLength(Task.DeclaredResources, 2);
  Task.DeclaredResources[0] := 'port:8080';
  Task.DeclaredResources[1] := 'gpu:0';
  ShellTask := Default(TTyTask);
  ShellTask.Name := 'greet';
  ShellTask.ShellLine := 'echo hello-shell';
  ShellTask.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    Stored.Add(ShellTask);
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('two tasks survive the round trip', 2, Reloaded.Count);
    AssertTrue('the build task is found by name',
      Reloaded.TryFind('build', Loaded));
    AssertEquals('the label survives', 'Build all', Loaded.LabelText);
    AssertEquals('the executable survives', 'task-exe',
      Loaded.Executable);
    AssertEquals('the argument survives', '--check',
      Loaded.Arguments[0]);
    AssertEquals('the working directory survives', FTempDir,
      Loaded.WorkingDirectory);
    AssertEquals('the environment survives', 1,
      Length(Loaded.Environment));
    AssertEquals('the environment name survives', 'BUILD_MODE',
      Loaded.Environment[0].Name);
    AssertEquals('the environment value survives', 'Debug',
      Loaded.Environment[0].Value);
    AssertEquals('the matcher survives', 'Error: ',
      Loaded.Matchers[0].Pattern);
    AssertEquals('the multiline bound survives', 8,
      Loaded.Matchers[0].MaxLines);
    AssertEquals('the readiness pattern survives',
      '([^:]+):(\d+):\s+(.*)', Loaded.Readiness.Pattern);
    AssertEquals('the readiness timeout survives', 60000,
      Loaded.Readiness.TimeoutMs);
    AssertTrue('the background demand survives', Loaded.Background);
    AssertEquals('the dependency survives', 'clean', Loaded.DependsOn[0]);
    AssertEquals('the dependency order survives', 'sequential',
      Loaded.DependencyOrder);
    AssertEquals('the presentation policy survives', 'reveal-never',
      Loaded.PresentationPolicy);
    AssertEquals('the cancellation policy survives', 'terminate-tree',
      Loaded.CancellationPolicy);
    AssertEquals('the restart policy survives', 'retry-once',
      Loaded.RestartPolicy);
    AssertEquals('the close policy survives', 'terminate-tree',
      Loaded.ClosePolicy);
    AssertTrue('the detached grant survives', Loaded.AllowDetached);
    AssertEquals('the declared resources survive', 2,
      Length(Loaded.DeclaredResources));
    AssertEquals('the first resource survives', 'port:8080',
      Loaded.DeclaredResources[0]);
    AssertEquals('the second resource survives', 'gpu:0',
      Loaded.DeclaredResources[1]);
    AssertTrue('the shell task is found by name',
      Reloaded.TryFind('greet', Loaded));
    AssertEquals('the shell line survives', 'echo hello-shell',
      Loaded.ShellLine);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.BuildHooksRoundTripPreservesNames;
var
  ErrorReason: string;
  Fresh: TTyTaskStore;
  Hooks: TTyBuildHooks;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
begin
  Fresh := TTyTaskStore.Create(SidecarPath);
  try
    AssertEquals('a fresh store names no pre-build task', '',
      Fresh.BuildHooks.PreBuildTask);
    AssertEquals('a fresh store names no post-build task', '',
      Fresh.BuildHooks.PostBuildTask);
  finally
    Fresh.Free;
  end;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Hooks := Default(TTyBuildHooks);
    Hooks.PreBuildTask := 'prep';
    Hooks.PostBuildTask := 'notify';
    Stored.BuildHooks := Hooks;
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('the pre-build task survives', 'prep',
      Reloaded.BuildHooks.PreBuildTask);
    AssertEquals('the post-build task survives', 'notify',
      Reloaded.BuildHooks.PostBuildTask);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.LaunchHooksRoundTripPreservesNames;
var
  ErrorReason: string;
  Fresh: TTyTaskStore;
  Hooks: TTyLaunchHooks;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
begin
  Fresh := TTyTaskStore.Create(SidecarPath);
  try
    AssertEquals('a fresh store names no pre-launch task', '',
      Fresh.LaunchHooks.PreLaunchTask);
    AssertEquals('a fresh store names no post-run task', '',
      Fresh.LaunchHooks.PostRunTask);
  finally
    Fresh.Free;
  end;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Hooks := Default(TTyLaunchHooks);
    Hooks.PreLaunchTask := 'warm';
    Hooks.PostRunTask := 'notify';
    Stored.LaunchHooks := Hooks;
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('the pre-launch task survives', 'warm',
      Reloaded.LaunchHooks.PreLaunchTask);
    AssertEquals('the post-run task survives', 'notify',
      Reloaded.LaunchHooks.PostRunTask);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingSidecarLoadsEmpty;
var
  ErrorReason: string;
  Stored: TTyTaskStore;
begin
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a missing sidecar is an empty store, not a failure',
      Stored.Load(ErrorReason));
    AssertEquals('and it holds no tasks', 0, Stored.Count);
  finally
    Stored.Free;
  end;
end;

procedure TTaskTests.DeployHooksRoundTripPreservesNames;
var
  ErrorReason: string;
  Fresh: TTyTaskStore;
  Hooks: TTyDeployHooks;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
begin
  Fresh := TTyTaskStore.Create(SidecarPath);
  try
    AssertEquals('a fresh store names no pre-deploy task', '',
      Fresh.DeployHooks.PreDeployTask);
    AssertEquals('a fresh store names no post-deploy task', '',
      Fresh.DeployHooks.PostDeployTask);
  finally
    Fresh.Free;
  end;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Hooks := Default(TTyDeployHooks);
    Hooks.PreDeployTask := 'stage';
    Hooks.PostDeployTask := 'announce';
    Stored.DeployHooks := Hooks;
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('the pre-deploy task survives', 'stage',
      Reloaded.DeployHooks.PreDeployTask);
    AssertEquals('the post-deploy task survives', 'announce',
      Reloaded.DeployHooks.PostDeployTask);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.DebugHooksRoundTripPreservesNames;
var
  ErrorReason: string;
  Fresh: TTyTaskStore;
  Hooks: TTyDebugHooks;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
begin
  Fresh := TTyTaskStore.Create(SidecarPath);
  try
    AssertEquals('a fresh store names no post-debug task', '',
      Fresh.DebugHooks.PostDebugTask);
  finally
    Fresh.Free;
  end;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Hooks := Default(TTyDebugHooks);
    Hooks.PostDebugTask := 'collect-core';
    Stored.DebugHooks := Hooks;
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('the post-debug task survives', 'collect-core',
      Reloaded.DebugHooks.PostDebugTask);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SecretNeverReachesTheSharedFile;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Raw: RawByteString;
  Reloaded: TTyTaskStore;
  Resolved: TTyTaskEnvironmentArray;
  Stored: TTyTaskStore;
  Task, WithSecrets: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('deploy');
  SetLength(Task.Environment, 2);
  Task.Environment[0].Name := 'TARGET';
  Task.Environment[0].Value := 'local';
  Task.Environment[0].Secret := False;
  Task.Environment[1].Name := 'DEPLOY_TOKEN';
  Task.Environment[1].Value := 'token-secret-77';
  Task.Environment[1].Secret := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    Stored.SetSecret('deploy', 'DEPLOY_TOKEN', 'token-secret-77');
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
    Raw := ReadTestFile(SidecarPath);
    AssertTrue('the secret value never reaches the shared file',
      Pos('token-secret-77', string(Raw)) = 0);
    AssertTrue('the plain value still reaches the shared file',
      Pos('local', string(Raw)) > 0);
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertTrue('the task is found by name',
      Reloaded.TryFind('deploy', Loaded));
    AssertEquals('only the plain variable survives the reload', 1,
      Length(Loaded.Environment));
    AssertEquals('the survivor is the plain variable', 'TARGET',
      Loaded.Environment[0].Name);
    Reloaded.SetSecret('deploy', 'DEPLOY_TOKEN', 'token-secret-77');
    AssertTrue('the secret overlays the reloaded task',
      Reloaded.TaskWithSecrets('deploy', WithSecrets));
    TaskRun := TTyTaskRun.Create(FProcessesRef, WithSecrets);
    try
      Resolved := TaskRun.ResolvedEnvironment;
      AssertEquals('the run resolves both variables', 2,
        Length(Resolved));
      AssertEquals('the secret value resolves at run time',
        'token-secret-77', Resolved[1].Value);
    finally
      TaskRun.Free;
    end;
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.RunPlanOrdersDependenciesFirst;
var
  CompileTask, ErrorText, PackageTask: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  CompileTask := 'compile';
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask(CompileTask);
    Graph.Add(Task);
    Task := DemoTask('test');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := CompileTask;
    Graph.Add(Task);
    PackageTask := 'package';
    Task := DemoTask(PackageTask);
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'test';
    Graph.Add(Task);
    AssertTrue('the chain resolves',
      Graph.ResolveRunPlan(PackageTask, Plan, ErrorText));
    AssertEquals('the plan holds the whole chain', 3, Length(Plan));
    AssertEquals('the dependency runs first', CompileTask, Plan[0].Name);
    AssertEquals('the middle runs second', 'test', Plan[1].Name);
    AssertEquals('the target runs last', PackageTask, Plan[2].Name);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.CycleRefusesNamingTheLoop;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'beta';
    Graph.Add(Task);
    Task := DemoTask('beta');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'alpha';
    Graph.Add(Task);
    AssertFalse('a dependency cycle must not resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertTrue('the refusal names the cycle; ' + ErrorText,
      Pos('cycle', ErrorText) > 0);
    AssertTrue('the refusal names the first task; ' + ErrorText,
      Pos('alpha', ErrorText) > 0);
    AssertTrue('the refusal names the second task; ' + ErrorText,
      Pos('beta', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.UnknownTaskRefusesByName;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
begin
  Graph := TTyTaskGraph.Create;
  try
    AssertFalse('an undeclared task must not resolve',
      Graph.ResolveRunPlan('missing-task', Plan, ErrorText));
    AssertTrue('the refusal names the task; ' + ErrorText,
      Pos('missing-task', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.MixedExecutionTargetsRefuseNamingBoth;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    Task.TargetId := 'lab';
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'beta';
    Graph.Add(Task);
    Task := DemoTask('beta');
    Task.TargetId := 'remote';
    Graph.Add(Task);
    AssertFalse('a mixed-target plan must not resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertEquals('a refused plan stays empty', 0, Length(Plan));
    AssertTrue('the refusal names the first target; ' + ErrorText,
      Pos('lab', ErrorText) > 0);
    AssertTrue('the refusal names the second target; ' + ErrorText,
      Pos('remote', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.UntargetedPlusLocalCountsAsOneTarget;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    Task.TargetId := '';
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'beta';
    Graph.Add(Task);
    Task := DemoTask('beta');
    Task.TargetId := 'local';
    Graph.Add(Task);
    AssertTrue('untargeted plus local must resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertEquals('the plan keeps both tasks', 2, Length(Plan));
    AssertEquals('dependencies resolve first', 'beta', Plan[0].Name);
    AssertEquals('the root resolves last', 'alpha', Plan[1].Name);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.SharedResourceRefusesNamingResourceAndTasks;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'beta';
    SetLength(Task.DeclaredResources, 1);
    Task.DeclaredResources[0] := 'port:8080';
    Graph.Add(Task);
    Task := DemoTask('beta');
    SetLength(Task.DeclaredResources, 1);
    Task.DeclaredResources[0] := 'port:8080';
    Graph.Add(Task);
    AssertFalse('a twice-claimed resource must not resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertEquals('a refused plan stays empty', 0, Length(Plan));
    AssertTrue('the refusal names the resource; ' + ErrorText,
      Pos('port:8080', ErrorText) > 0);
    AssertTrue('the refusal names the first task; ' + ErrorText,
      Pos('alpha', ErrorText) > 0);
    AssertTrue('the refusal names the second task; ' + ErrorText,
      Pos('beta', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.DisjointResourcesResolveInOrder;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'beta';
    SetLength(Task.DeclaredResources, 1);
    Task.DeclaredResources[0] := 'port:8080';
    Graph.Add(Task);
    Task := DemoTask('beta');
    SetLength(Task.DeclaredResources, 1);
    Task.DeclaredResources[0] := 'gpu:0';
    Graph.Add(Task);
    AssertTrue('disjoint resources must resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertEquals('the plan keeps both tasks', 2, Length(Plan));
    AssertEquals('dependencies resolve first', 'beta', Plan[0].Name);
    AssertEquals('the root resolves last', 'alpha', Plan[1].Name);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.UndeclaredResourcesResolveUntouched;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'beta';
    Graph.Add(Task);
    Task := DemoTask('beta');
    Graph.Add(Task);
    AssertTrue('undeclared resources must resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertEquals('the plan keeps both tasks', 2, Length(Plan));
    AssertEquals('dependencies resolve first', 'beta', Plan[0].Name);
    AssertEquals('the root resolves last', 'alpha', Plan[1].Name);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.UnsupportedTaskRefusesNamingTheTask;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('ghost');
    Task.Executable := '';
    Task.ShellLine := '';
    Task.Command := '';
    Graph.Add(Task);
    AssertFalse('a triple-empty task must not resolve',
      Graph.ResolveRunPlan('ghost', Plan, ErrorText));
    AssertEquals('a refused plan stays empty', 0, Length(Plan));
    AssertTrue('the refusal names the task; ' + ErrorText,
      Pos('ghost', ErrorText) > 0);
    AssertTrue('the refusal names the cause; ' + ErrorText,
      Pos('unsupported', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.UnsupportedDependencyRefusesNamingTheBadNode;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'beta';
    Graph.Add(Task);
    Task := DemoTask('beta');
    Task.Executable := '';
    Task.ShellLine := '';
    Task.Command := '';
    Graph.Add(Task);
    AssertFalse('a triple-empty dependency must not resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertEquals('a refused plan stays empty', 0, Length(Plan));
    AssertTrue('the refusal names the bad node; ' + ErrorText,
      Pos('beta', ErrorText) > 0);
    AssertTrue('the refusal names the cause; ' + ErrorText,
      Pos('unsupported', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.CommandReferenceResolvesUntouched;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('alpha');
    Task.Executable := '';
    Task.ShellLine := '';
    Task.Command := 'build.project';
    Graph.Add(Task);
    AssertTrue('a command reference must resolve',
      Graph.ResolveRunPlan('alpha', Plan, ErrorText));
    AssertEquals('the plan keeps the command task', 1, Length(Plan));
    AssertEquals('the command task resolves by name', 'alpha',
      Plan[0].Name);
  finally
    Graph.Free;
  end;
end;

function TTaskTests.DemoEffectCommand(const ACommandId, AParentOpId: string;
  out AError: string): Boolean;
begin
  AError := '';
  WriteTestFile(IncludeTrailingPathDelimiter(FTempDir) + 'effect.txt',
    'effect-ran:' + AParentOpId);
  Result := True;
end;

function TTaskTests.HookCommandDeps(const ACommandId: string;
  out ARegistered: Boolean): TTyTaskNameArray;
begin
  ARegistered := ACommandId = 'build.project';
  if ARegistered then
  begin
    SetLength(Result, 1);
    Result[0] := 'A';
  end
  else
    Result := nil;
end;

procedure TTaskTests.CommandRoundTripPreservesReference;
var
  Document: string;
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('with-command');
  Task.Executable := '';
  Task.Command := 'build.project';
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the command sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertTrue('the command task is found by name',
      Reloaded.TryFind('with-command', Loaded));
    AssertEquals('the command reference survives', 'build.project',
      Loaded.Command);
    AssertEquals('a command task names no executable', '',
      Loaded.Executable);
  finally
    Reloaded.Free;
  end;
  Document := '{"schema":1,"tasks":[{"name":"plain","executable":"task-exe",'
    + '"arguments":["--check"],"shellLine":"","workingDirectory":"",'
    + '"environment":[],"matchers":[],"dependsOn":[]}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertTrue('the plain task is found by name',
      Reloaded.TryFind('plain', Loaded));
    AssertEquals('a pre-0.9.61 task loads an empty command', '',
      Loaded.Command);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.RegisteredCommandExecutesRecordingAncestry;
var
  ErrorText: string;
  Invocation: TTyCommandInvocation;
  Provider: TTyCommandTaskProvider;
begin
  Provider := TTyCommandTaskProvider.Create;
  try
    Provider.RegisterCommand('demo.effect', 'Demo effect',
      @DemoEffectCommand);
    AssertTrue('a registered command executes',
      Provider.Execute('demo.effect', 'taskrun-7', ErrorText));
    AssertEquals('one invocation is ledgered', 1,
      Provider.InvocationCount);
    Invocation := Provider.Invocations[0];
    AssertEquals('the ledger names the command', 'demo.effect',
      Invocation.CommandId);
    AssertEquals('the invocation carries its ancestry', 'taskrun-7',
      Invocation.ParentId);
    AssertEquals('the handler observed the ancestry',
      'effect-ran:taskrun-7',
      string(ReadTestFile(IncludeTrailingPathDelimiter(FTempDir) +
        'effect.txt')));
    AssertFalse('an unregistered command refuses',
      Provider.Execute('missing.cmd', 'taskrun-7', ErrorText));
    AssertTrue('the refusal names the command; ' + ErrorText,
      Pos('missing.cmd', ErrorText) > 0);
    AssertEquals('the refusal ledgers nothing more', 1,
      Provider.InvocationCount);
  finally
    Provider.Free;
  end;
end;

procedure TTaskTests.CommandDepsCycleRefusesNamingTheLoop;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('A');
    Task.Executable := '';
    Task.Command := 'build.project';
    Graph.Add(Task);
    AssertFalse('a command-closed loop must not resolve',
      Graph.ResolveRunPlanWithCommands('A', @HookCommandDeps, Plan,
        ErrorText));
    AssertTrue('the refusal names the cycle; ' + ErrorText,
      Pos('cycle', ErrorText) > 0);
    AssertTrue('the refusal names the looping task; ' + ErrorText,
      Pos('A', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.UnknownCommandRefusesByName;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('stray');
    Task.Executable := '';
    Task.Command := 'missing.cmd';
    Graph.Add(Task);
    AssertFalse('an unregistered command must not resolve',
      Graph.ResolveRunPlanWithCommands('stray', @HookCommandDeps, Plan,
        ErrorText));
    AssertTrue('the refusal names the command; ' + ErrorText,
      Pos('missing.cmd', ErrorText) > 0);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.HistoryRecordsStructureAndResult;
var
  Entry: TTyTaskHistoryEntry;
  History: TTyTaskHistory;
begin
  History := TTyTaskHistory.Create;
  try
    History.RecordRun('ship', ['compile', 'middle', 'ship'], 0,
      ttoCompleted, EncodeDate(2026, 9, 23) + EncodeTime(10, 0, 0, 0),
      EncodeDate(2026, 9, 23) + EncodeTime(10, 0, 1, 0));
    AssertEquals('one run is ledgered', 1, History.Count);
    Entry := History.Entries[0];
    AssertEquals('the entry names the task', 'ship', Entry.TaskName);
    AssertEquals('the entry carries the plan', 3, Length(Entry.PlanNames));
    AssertEquals('the plan runs dependencies first', 'compile',
      Entry.PlanNames[0]);
    AssertEquals('the entry carries the exit', 0, Entry.ExitCode);
    AssertEquals('the entry carries the outcome', Ord(ttoCompleted),
      Ord(Entry.Outcome));
    AssertTrue('the entry carries ordered times',
      Entry.FinishedAt >= Entry.StartedAt);
  finally
    History.Free;
  end;
end;

procedure TTaskTests.HistoryDropsOldestBeyondCap;
var
  History: TTyTaskHistory;
  Index: Integer;
begin
  History := TTyTaskHistory.Create;
  try
    for Index := 0 to HistoryMaxEntries + 6 do
      History.RecordRun('task-' + IntToStr(Index), [IntToStr(Index)], 0,
        ttoCompleted, 0, 0);
    AssertEquals('the ledger keeps the cap', HistoryMaxEntries,
      History.Count);
    AssertEquals('the oldest entries drop first', 'task-7',
      History.Entries[0].TaskName);
    AssertEquals('the latest entry stands', 'task-' +
      IntToStr(HistoryMaxEntries + 6),
      History.Entries[History.Count - 1].TaskName);
  finally
    History.Free;
  end;
end;

procedure TTaskTests.HistoryLastResultFindsLatest;
var
  Entry: TTyTaskHistoryEntry;
  History: TTyTaskHistory;
begin
  History := TTyTaskHistory.Create;
  try
    History.RecordRun('compile', ['compile'], 0, ttoCompleted, 0, 0);
    History.RecordRun('compile', ['compile'], 3, ttoFailed, 0, 0);
    AssertTrue('the latest result is found',
      History.LastResultFor('compile', Entry));
    AssertEquals('the latest exit wins', 3, Entry.ExitCode);
    AssertEquals('the latest outcome wins', Ord(ttoFailed),
      Ord(Entry.Outcome));
    AssertFalse('an unrun task has no result',
      History.LastResultFor('never', Entry));
  finally
    History.Free;
  end;
end;

procedure TTaskTests.VariablesExpandWorkspaceFolderAndEnv;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  Context.WorkspaceFolder := FTempDir;
  AssertTrue('the workspace folder expands',
    ResolveTaskText('run in ${workspaceFolder}', Context, Resolved,
      ErrorText));
  AssertEquals('the folder value lands', 'run in ' + FTempDir,
    Resolved.Value);
  AssertEquals('the path type lands', Ord(tvtPath), Ord(Resolved.ValueType));
  AssertEquals('the workspace origin lands', Ord(tvoWorkspace),
    Ord(Resolved.Origin));
  AssertTrue('the env token expands',
    ResolveTaskText('${env:BUILD_MODE}', Context, Resolved, ErrorText));
  AssertEquals('the env origin lands', Ord(tvoEnvironment),
    Ord(Resolved.Origin));
  AssertFalse('the env value is not sensitive', Resolved.Sensitive);
end;

procedure TTaskTests.VariablesExpandProjectDirAndActiveFile;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  Context.ProjectDir := FTempDir;
  Context.ActiveFile := FTempDir + PathDelim + 'hello.lpr';
  AssertTrue('the project dir expands',
    ResolveTaskText('${projectDir}/units', Context, Resolved, ErrorText));
  AssertTrue('the project value lands: ' + Resolved.Value,
    Pos(FTempDir, Resolved.Value) = 1);
  AssertTrue('the active file expands',
    ResolveTaskText('${activeFile}', Context, Resolved, ErrorText));
  AssertEquals('the file value lands', FTempDir + PathDelim + 'hello.lpr',
    Resolved.Value);
end;

procedure TTaskTests.VariablesRefuseUnknownTokenNamingIt;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  AssertFalse('an unknown token refuses',
    ResolveTaskText('run in ${workspacFolder}', Context, Resolved,
      ErrorText));
  AssertTrue('the refusal names the token; ' + ErrorText,
    Pos('${workspacFolder}', ErrorText) > 0);
end;

procedure TTaskTests.VariablesRefuseInputTokenWithSameShape;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  AssertFalse('an input token refuses for now',
    ResolveTaskText('${input:name}', Context, Resolved, ErrorText));
  AssertTrue('the input refusal names the token; ' + ErrorText,
    Pos('${input:name}', ErrorText) > 0);
end;

procedure TTaskTests.VariablesHideSecretValuesKeepingBoundaries;
var
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  AssertTrue('a secret env value still resolves',
    ResolveSecretText('DEPLOY_TOKEN', 'token-secret-77', Resolved,
      ErrorText));
  AssertTrue('the secret value is sensitive', Resolved.Sensitive);
  AssertEquals('the real value stays for execution', 'token-secret-77',
    Resolved.Value);
  AssertEquals('the secret value never renders', '${env:DEPLOY_TOKEN}',
    Resolved.PreviewText);
end;

procedure TTaskTests.InputsRoundTripPreservesDeclarationsWithoutValues;
var
  Document: string;
  ErrorReason: string;
  InputsAt: Integer;
  Loaded: TTyTask;
  MatchersAt: Integer;
  Reloaded: TTyTaskStore;
  Section: string;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('deploy');
  SetLength(Task.Environment, 0);
  SetLength(Task.Inputs, 3);
  Task.Inputs[0].Name := 'mode';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[0].Prompt := 'Deploy mode';
  Task.Inputs[0].DefaultValue := 'fast';
  Task.Inputs[0].Required := True;
  Task.Inputs[1].Name := 'token';
  Task.Inputs[1].Kind := tikPassword;
  Task.Inputs[1].Prompt := 'Deploy token';
  Task.Inputs[1].Required := True;
  Task.Inputs[2].Name := 'target';
  Task.Inputs[2].Kind := tikSingleChoice;
  Task.Inputs[2].Prompt := 'Deploy target';
  SetLength(Task.Inputs[2].Options, 2);
  Task.Inputs[2].Options[0] := 'staging';
  Task.Inputs[2].Options[1] := 'production';
  Task.Inputs[2].DefaultValue := 'staging';
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the inputs sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Document := string(ReadTestFile(SidecarPath));
  InputsAt := Pos('"inputs"', Document);
  MatchersAt := Pos('"matchers"', Document);
  AssertTrue('the sidecar carries the declarations', InputsAt > 0);
  Section := Copy(Document, InputsAt, MatchersAt - InputsAt);
  AssertTrue('no collected value reaches the file: ' + Section,
    Pos('value', Section) = 0);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the inputs sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('deploy', Loaded));
    AssertEquals('the declarations survive', 3, Length(Loaded.Inputs));
    AssertEquals('the text input survives', 'mode', Loaded.Inputs[0].Name);
    AssertEquals('the text kind survives', Ord(tikText),
      Ord(Loaded.Inputs[0].Kind));
    AssertEquals('the default survives', 'fast',
      Loaded.Inputs[0].DefaultValue);
    AssertEquals('the password kind survives', Ord(tikPassword),
      Ord(Loaded.Inputs[1].Kind));
    AssertEquals('the choice options survive', 2,
      Length(Loaded.Inputs[2].Options));
    AssertEquals('the choice default survives', 'staging',
      Loaded.Inputs[2].DefaultValue);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MultipleChoiceRoundTripsByName;
var
  Document: string;
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('deploy');
  SetLength(Task.Environment, 0);
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'suites';
  Task.Inputs[0].Kind := tikMultipleChoice;
  Task.Inputs[0].Prompt := 'Suites to run';
  SetLength(Task.Inputs[0].Options, 3);
  Task.Inputs[0].Options[0] := 'fast';
  Task.Inputs[0].Options[1] := 'slow';
  Task.Inputs[0].Options[2] := 'flaky';
  Task.Inputs[0].DefaultValue := 'fast,slow';
  Task.Inputs[0].Required := False;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the multichoice sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Document := string(ReadTestFile(SidecarPath));
  AssertTrue('the sidecar names the multichoice kind: ' + Document,
    Pos('multichoice', Document) > 0);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the multichoice sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('deploy', Loaded));
    AssertEquals('the declarations survive', 1, Length(Loaded.Inputs));
    AssertEquals('the multichoice kind survives', Ord(tikMultipleChoice),
      Ord(Loaded.Inputs[0].Kind));
    AssertEquals('the multichoice options survive', 3,
      Length(Loaded.Inputs[0].Options));
    AssertEquals('the multichoice default survives', 'fast,slow',
      Loaded.Inputs[0].DefaultValue);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.UnknownKindTextFallsBackToText;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"deploy","executable":"task-exe","inputs":[' +
    '{"name":"mode","kind":"wizard","prompt":"Deploy mode"}]}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('an unknown kind still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('deploy', Loaded));
    AssertEquals('the unknown kind reads as text', Ord(tikText),
      Ord(Loaded.Inputs[0].Kind));
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.OriginAndGroupRoundTripPreservesBoth;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('deploy');
  Task.Origin := ttoImported;
  Task.Group := 'build';
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the origin sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the origin sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('deploy', Loaded));
    AssertEquals('the origin survives', Ord(ttoImported),
      Ord(Loaded.Origin));
    AssertEquals('the group survives', 'build', Loaded.Group);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingOriginAndGroupDefaultToWorkspaceAndEmpty;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"deploy","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without origin still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('deploy', Loaded));
    AssertEquals('a missing origin reads as workspace',
      Ord(ttoWorkspace), Ord(Loaded.Origin));
    AssertEquals('a missing group reads empty', '', Loaded.Group);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.UnknownOriginRefusesNamingIt;
var
  ErrorReason: string;
  Stored: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"deploy","executable":"task-exe",' +
    '"origin":"wizard","group":"build"}]}');
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    AssertFalse('an unknown origin must not load',
      Stored.Load(ErrorReason));
    AssertTrue('the refusal names the origin: ' + ErrorReason,
      Pos('wizard', ErrorReason) > 0);
    AssertEquals('nothing lands from the refusal', 0, Stored.Count);
  finally
    Stored.Free;
  end;
end;

procedure TTaskTests.ResolvedPlanCarriesOriginAndGroup;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('compile');
    Task.Origin := ttoExtension;
    Task.Group := 'build';
    Graph.Add(Task);
    Task := DemoTask('ship');
    Task.Origin := ttoExtension;
    Task.Group := 'deploy';
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'compile';
    Graph.Add(Task);
    AssertTrue('the chain resolves',
      Graph.ResolveRunPlan('ship', Plan, ErrorText));
    AssertEquals('the plan holds the chain', 2, Length(Plan));
    AssertEquals('the dependency keeps its origin', Ord(ttoExtension),
      Ord(Plan[0].Origin));
    AssertEquals('the dependency keeps its group', 'build',
      Plan[0].Group);
    AssertEquals('the target keeps its origin', Ord(ttoExtension),
      Ord(Plan[1].Origin));
    AssertEquals('the target keeps its group', 'deploy',
      Plan[1].Group);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.AutoRunRoundTripPreservesGranted;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('nightly');
  Task.AutoRun := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the granted sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the granted sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('nightly', Loaded));
    AssertTrue('the grant survives', Loaded.AutoRun);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingAutoRunDefaultsToManual;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"nightly","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without autoRun still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('nightly', Loaded));
    AssertFalse('a missing autoRun reads as manual', Loaded.AutoRun);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ResolvedPlanCarriesAutoRun;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('compile');
    Task.AutoRun := True;
    Graph.Add(Task);
    Task := DemoTask('ship');
    Task.AutoRun := False;
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'compile';
    Graph.Add(Task);
    AssertTrue('the chain resolves',
      Graph.ResolveRunPlan('ship', Plan, ErrorText));
    AssertEquals('the plan holds the chain', 2, Length(Plan));
    AssertTrue('the dependency keeps its grant', Plan[0].AutoRun);
    AssertFalse('the target stays manual', Plan[1].AutoRun);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.AlwaysRunRoundTripPreservesCleanup;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('notify');
  Task.AlwaysRun := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertTrue('the cleanup task is found',
      Reloaded.TryFind('notify', Loaded));
    AssertTrue('the always-run demand survives', Loaded.AlwaysRun);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingAlwaysRunDefaultsToFailFast;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"nightly","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without alwaysRun still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('nightly', Loaded));
    AssertFalse('a missing alwaysRun reads as fail-fast', Loaded.AlwaysRun);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ContinueIndependentRoundTripPreservesBranch;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('side');
  Task.ContinueIndependent := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertTrue('the branch task is found',
      Reloaded.TryFind('side', Loaded));
    AssertTrue('the continue-independent demand survives',
      Loaded.ContinueIndependent);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingContinueIndependentDefaultsToFailFast;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"nightly","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without continueIndependent still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('nightly', Loaded));
    AssertFalse('a missing continueIndependent reads as fail-fast',
      Loaded.ContinueIndependent);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.DefaultInGroupRoundTripPreservesFlag;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('side');
  Task.Group := 'build';
  Task.DefaultInGroup := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertTrue('the branch task is found',
      Reloaded.TryFind('side', Loaded));
    AssertTrue('the default-in-group demand survives',
      Loaded.DefaultInGroup);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingDefaultInGroupDefaultsToNoRole;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"nightly","executable":"task-exe","group":"build"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without defaultInGroup still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('nightly', Loaded));
    AssertFalse('a missing defaultInGroup reads as no role',
      Loaded.DefaultInGroup);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.RedefineExecutableMarksCommandChanged;
var
  Graph: TTyTaskGraph;
  Next, Stored: TTyTask;
  Saved: TTyTaskStore;
begin
  Graph := TTyTaskGraph.Create;
  Saved := TTyTaskStore.Create(SidecarPath);
  try
    Saved.Add(DemoTask('nightly'));
    AssertTrue('the unknown name refuses',
      not Saved.Redefine(DemoTask('missing')));
    Next := DemoTask('nightly');
    Next.Executable := 'other-exe';
    Next.AutoRun := True;
    AssertTrue('the same name replaces', Saved.Redefine(Next));
    AssertEquals('the slot keeps its place', 1, Saved.Count);
    AssertTrue('the redefined task is found',
      Saved.TryFind('nightly', Stored));
    AssertEquals('the executable updates', 'other-exe',
      Stored.Executable);
    Graph.Add(DemoTask('nightly'));
    AssertTrue('the graph replaces by name', Graph.Redefine(Next));
    AssertTrue('the graph holds the new command',
      Graph.TryFind('nightly', Stored));
    AssertEquals('the graph executable updates', 'other-exe',
      Stored.Executable);
    AssertTrue('the executable change is material',
      TaskCommandChanged(DemoTask('nightly'), Next));
  finally
    Graph.Free;
    Saved.Free;
  end;
end;

procedure TTaskTests.RedefineGroupAloneMarksCommandUnchanged;
var
  Next, Stored: TTyTask;
  Saved: TTyTaskStore;
begin
  Saved := TTyTaskStore.Create(SidecarPath);
  try
    Next := DemoTask('nightly');
    Next.AutoRun := True;
    Saved.Add(Next);
    Next.Group := 'build';
    AssertTrue('the group edit replaces', Saved.Redefine(Next));
    AssertTrue('the redefined task is found',
      Saved.TryFind('nightly', Stored));
    AssertEquals('the group updates', 'build', Stored.Group);
    AssertTrue('the grant passes through', Stored.AutoRun);
    AssertFalse('the group change is not material',
      TaskCommandChanged(DemoTask('nightly'), Next));
  finally
    Saved.Free;
  end;
end;

procedure TTaskTests.OnOpenRoundTripPreservesDeclared;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('morning');
  Task.OnOpen := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the declared sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the declared sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('morning', Loaded));
    AssertTrue('the declaration survives', Loaded.OnOpen);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingOnOpenDefaultsToOff;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"morning","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without runOnOpen still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('morning', Loaded));
    AssertFalse('a missing runOnOpen reads as off', Loaded.OnOpen);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ResolvedPlanCarriesOnOpen;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('compile');
    Task.OnOpen := True;
    Graph.Add(Task);
    Task := DemoTask('ship');
    Task.OnOpen := False;
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'compile';
    Graph.Add(Task);
    AssertTrue('the chain resolves',
      Graph.ResolveRunPlan('ship', Plan, ErrorText));
    AssertEquals('the plan holds the chain', 2, Length(Plan));
    AssertTrue('the dependency keeps its declaration', Plan[0].OnOpen);
    AssertFalse('the target stays off', Plan[1].OnOpen);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.OnSaveRoundTripPreservesDeclared;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('morning');
  Task.OnSave := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the declared sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the declared sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('morning', Loaded));
    AssertTrue('the declaration survives', Loaded.OnSave);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingOnSaveDefaultsToOff;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"morning","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without runOnSave still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('morning', Loaded));
    AssertFalse('a missing runOnSave reads as off', Loaded.OnSave);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ResolvedPlanCarriesOnSave;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('compile');
    Task.OnSave := True;
    Graph.Add(Task);
    Task := DemoTask('ship');
    Task.OnSave := False;
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'compile';
    Graph.Add(Task);
    AssertTrue('the chain resolves',
      Graph.ResolveRunPlan('ship', Plan, ErrorText));
    AssertEquals('the plan holds the chain', 2, Length(Plan));
    AssertTrue('the dependency keeps its declaration', Plan[0].OnSave);
    AssertFalse('the target stays off', Plan[1].OnSave);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.OnSaveBehaviorRoundTripPreservesDeclared;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('morning');
  Task.OnSaveBehavior.DebounceMs := 750;
  Task.OnSaveBehavior.Reentry := torQueue;
  Task.OnSaveBehavior.MaxParallel := 3;
  Task.OnSaveBehavior.MaxDurationMs := 120000;
  Task.OnSaveBehavior.CancelRunning := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the declared sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the declared sidecar must load: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('morning', Loaded));
    AssertEquals('the debounce window survives', 750,
      Loaded.OnSaveBehavior.DebounceMs);
    AssertTrue('the reentry policy survives',
      Loaded.OnSaveBehavior.Reentry = torQueue);
    AssertEquals('the parallelism cap survives', 3,
      Loaded.OnSaveBehavior.MaxParallel);
    AssertEquals('the duration cap survives', 120000,
      Loaded.OnSaveBehavior.MaxDurationMs);
    AssertTrue('the cancellation survives',
      Loaded.OnSaveBehavior.CancelRunning);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingOnSaveBehaviorDefaultsSafely;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"morning","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without save keys still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('morning', Loaded));
    AssertEquals('a missing debounce reads as none', 0,
      Loaded.OnSaveBehavior.DebounceMs);
    AssertTrue('a missing reentry reads as skip',
      Loaded.OnSaveBehavior.Reentry = torSkip);
    AssertEquals('a missing parallelism reads as undeclared', 0,
      Loaded.OnSaveBehavior.MaxParallel);
    AssertEquals('a missing duration cap reads as none', 0,
      Loaded.OnSaveBehavior.MaxDurationMs);
    AssertFalse('a missing cancellation reads as off',
      Loaded.OnSaveBehavior.CancelRunning);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ResolvedPlanCarriesOnSaveBehavior;
var
  ErrorText: string;
  Graph: TTyTaskGraph;
  Plan: TTyTaskArray;
  Task: TTyTask;
begin
  Graph := TTyTaskGraph.Create;
  try
    Task := DemoTask('compile');
    Task.OnSaveBehavior.DebounceMs := 250;
    Task.OnSaveBehavior.Reentry := torRestart;
    Graph.Add(Task);
    Task := DemoTask('ship');
    SetLength(Task.DependsOn, 1);
    Task.DependsOn[0] := 'compile';
    Graph.Add(Task);
    AssertTrue('the chain resolves',
      Graph.ResolveRunPlan('ship', Plan, ErrorText));
    AssertEquals('the plan holds the chain', 2, Length(Plan));
    AssertEquals('the dependency keeps its debounce', 250,
      Plan[0].OnSaveBehavior.DebounceMs);
    AssertTrue('the dependency keeps its reentry',
      Plan[0].OnSaveBehavior.Reentry = torRestart);
    AssertEquals('the target keeps no debounce', 0,
      Plan[1].OnSaveBehavior.DebounceMs);
  finally
    Graph.Free;
  end;
end;

procedure TTaskTests.RedefineOnSaveBehaviorAloneMarksCommandUnchanged;
var
  Next: TTyTask;
begin
  Next := DemoTask('nightly');
  Next.OnSaveBehavior.DebounceMs := 500;
  Next.OnSaveBehavior.CancelRunning := True;
  AssertFalse('the behavior change is not material',
    TaskCommandChanged(DemoTask('nightly'), Next));
end;

procedure TTaskTests.InputTokenResolvesFromProvidedMap;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  SetLength(Context.InputValues, 1);
  Context.InputValues[0].Name := 'mode';
  Context.InputValues[0].Value := 'fast';
  Context.InputValues[0].Sensitive := False;
  AssertTrue('a collected input expands',
    ResolveTaskText('--mode=${input:mode}', Context, Resolved, ErrorText));
  AssertEquals('the collected value lands', '--mode=fast', Resolved.Value);
  AssertFalse('a plain input is not sensitive', Resolved.Sensitive);
end;

procedure TTaskTests.UndeclaredInputNameRefusesNamingIt;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  AssertFalse('an undeclared input refuses',
    ResolveTaskText('${input:nope}', Context, Resolved, ErrorText));
  AssertTrue('the refusal names the token; ' + ErrorText,
    Pos('${input:nope}', ErrorText) > 0);
end;

procedure TTaskTests.PasswordInputHidesValueInPreview;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  SetLength(Context.InputValues, 1);
  Context.InputValues[0].Name := 'token';
  Context.InputValues[0].Value := 'token-secret-77';
  Context.InputValues[0].Sensitive := True;
  AssertTrue('a password input still resolves',
    ResolveTaskText('${input:token}', Context, Resolved, ErrorText));
  AssertEquals('the real value stays for execution', 'token-secret-77',
    Resolved.Value);
  AssertTrue('the password value is sensitive', Resolved.Sensitive);
  AssertEquals('the password value never renders', '${input:token}',
    Resolved.PreviewText);
end;

procedure TTaskTests.VariablesExpandBuildContextTokens;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  Context.Configuration := 'Release';
  Context.TargetText := 'x86_64-win64';
  Context.BuildArtifact := FTempDir + PathDelim + 'hello.exe';
  Context.ToolchainFPC := 'C:\toolchains\fpc\fpc.exe';
  AssertTrue('the configuration expands',
    ResolveTaskText('--config=${configuration}', Context, Resolved,
      ErrorText));
  AssertEquals('the configuration value lands', '--config=Release',
    Resolved.Value);
  AssertEquals('the configuration type lands', Ord(tvtText),
    Ord(Resolved.ValueType));
  AssertEquals('the configuration origin lands', Ord(tvoConfiguration),
    Ord(Resolved.Origin));
  AssertTrue('the target expands',
    ResolveTaskText('${target}', Context, Resolved, ErrorText));
  AssertEquals('the target value lands', 'x86_64-win64', Resolved.Value);
  AssertEquals('the target origin lands', Ord(tvoTarget),
    Ord(Resolved.Origin));
  AssertTrue('the artifact expands',
    ResolveTaskText('${buildArtifact}', Context, Resolved, ErrorText));
  AssertEquals('the artifact value lands',
    FTempDir + PathDelim + 'hello.exe', Resolved.Value);
  AssertEquals('the artifact type lands', Ord(tvtPath),
    Ord(Resolved.ValueType));
  AssertEquals('the artifact origin lands', Ord(tvoArtifact),
    Ord(Resolved.Origin));
  AssertTrue('the toolchain expands',
    ResolveTaskText('${toolchain:FPC}', Context, Resolved, ErrorText));
  AssertEquals('the toolchain value lands', 'C:\toolchains\fpc\fpc.exe',
    Resolved.Value);
  AssertEquals('the toolchain type lands', Ord(tvtPath),
    Ord(Resolved.ValueType));
  AssertEquals('the toolchain origin lands', Ord(tvoToolchain),
    Ord(Resolved.Origin));
end;

procedure TTaskTests.VariablesEmptyBuildContextKeepsProvenance;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  AssertTrue('an unset configuration empties',
    ResolveTaskText('--config=${configuration}!', Context, Resolved,
      ErrorText));
  AssertEquals('the empty expansion stays visible', '--config=!',
    Resolved.Value);
  AssertEquals('the empty configuration keeps its origin',
    Ord(tvoConfiguration), Ord(Resolved.Origin));
  AssertTrue('an unset target empties',
    ResolveTaskText('${target}', Context, Resolved, ErrorText));
  AssertEquals('the unset target is empty', '', Resolved.Value);
  AssertEquals('the empty target keeps its origin', Ord(tvoTarget),
    Ord(Resolved.Origin));
  AssertTrue('an unset artifact empties',
    ResolveTaskText('${buildArtifact}', Context, Resolved, ErrorText));
  AssertEquals('the unset artifact is empty', '', Resolved.Value);
  AssertEquals('the empty artifact keeps its origin', Ord(tvoArtifact),
    Ord(Resolved.Origin));
  AssertTrue('an unset toolchain empties',
    ResolveTaskText('${toolchain:FPC}', Context, Resolved, ErrorText));
  AssertEquals('the unset toolchain is empty', '', Resolved.Value);
  AssertEquals('the empty toolchain keeps its origin', Ord(tvoToolchain),
    Ord(Resolved.Origin));
end;

procedure TTaskTests.SelectionExpandsWithProvenance;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  Context.SelectionText := 'DbGrid1.DataSource';
  AssertTrue('the selection expands',
    ResolveTaskText('--at=${selection}', Context, Resolved, ErrorText));
  AssertEquals('the selection value lands', '--at=DbGrid1.DataSource',
    Resolved.Value);
  AssertEquals('the selection type lands', Ord(tvtText),
    Ord(Resolved.ValueType));
  AssertEquals('the selection origin lands', Ord(tvoSelection),
    Ord(Resolved.Origin));
  AssertFalse('a selection is not sensitive', Resolved.Sensitive);
end;

procedure TTaskTests.EmptySelectionExpandsEmptyWithProvenance;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  AssertTrue('an empty selection empties',
    ResolveTaskText('--at=${selection}!', Context, Resolved, ErrorText));
  AssertEquals('the empty expansion stays visible', '--at=!',
    Resolved.Value);
  AssertEquals('the empty selection keeps its origin', Ord(tvoSelection),
    Ord(Resolved.Origin));
end;

procedure TTaskTests.VariablesTrailNamesTokensWithOrigins;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  Context.WorkspaceFolder := 'C:\work';
  AssertTrue('two tokens resolve',
    ResolveTaskText('${workspaceFolder} --at=${selection}', Context,
      Resolved, ErrorText));
  AssertEquals('the trail names both tokens with their origins', 2,
    Length(Resolved.ProvenanceTrail));
  AssertEquals('the first pair names workspace',
    '${workspaceFolder}=' + VariableOriginName(tvoWorkspace),
    Resolved.ProvenanceTrail[0]);
  AssertEquals('the second pair names selection',
    '${selection}=' + VariableOriginName(tvoSelection),
    Resolved.ProvenanceTrail[1]);
end;

procedure TTaskTests.VariablesTrailDedupsRepeatedToken;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  AssertTrue('a repeated token resolves',
    ResolveTaskText('${target} vs ${target}', Context, Resolved,
      ErrorText));
  AssertEquals('a repeated token trails once', 1,
    Length(Resolved.ProvenanceTrail));
  AssertEquals('the repeated pair names target',
    '${target}=' + VariableOriginName(tvoTarget),
    Resolved.ProvenanceTrail[0]);
end;

procedure TTaskTests.VariablesTrailStaysEmptyWithoutTokens;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  AssertTrue('a literal resolves',
    ResolveTaskText('task-exe --check', Context, Resolved, ErrorText));
  AssertEquals('a literal trails nothing', 0,
    Length(Resolved.ProvenanceTrail));
end;

procedure TTaskTests.VariablesRefuseUnknownToolchainNamingIt;
var
  Context: TTyVariableContext;
  ErrorText: string;
  Resolved: TTyResolvedValue;
begin
  Context := Default(TTyVariableContext);
  Context.ToolchainFPC := 'C:\toolchains\fpc\fpc.exe';
  AssertFalse('an unknown toolchain refuses',
    ResolveTaskText('${toolchain:XYZ}', Context, Resolved, ErrorText));
  AssertTrue('the refusal names the token; ' + ErrorText,
    Pos('${toolchain:XYZ}', ErrorText) > 0);
end;

procedure TTaskTests.ConstructionStartsNothingAndStartSpawnsOnce;
var
  ErrorText: string;
  TaskRun: TTyTaskRun;
begin
  TaskRun := TTyTaskRun.Create(FProcessesRef, DemoTask('build'));
  try
    AssertEquals('constructing a run spawns nothing', 0,
      FProcesses.CreatedCount);
    AssertTrue('the explicit run action starts', TaskRun.Start(ErrorText));
    AssertEquals('the run spawns exactly one session', 1,
      FProcesses.CreatedCount);
    AssertTrue('a second start while running spawns nothing more',
      TaskRun.Start(ErrorText));
    AssertEquals('still exactly one session', 1,
      FProcesses.CreatedCount);
    AssertTrue('the run is running', TaskRun.Running);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.RunStreamsOutputAndExitThroughTheSession;
var
  TaskRun: TTyTaskRun;
begin
  TaskRun := StartRun(DemoTask('build'));
  try
    FProcesses.LastRunner.QueueChunk('hello-task-line' + #10);
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertTrue('the session output streams into the transcript',
      Pos('hello-task-line', string(TaskRun.Transcript)) > 0);
    AssertTrue('the session exit is observed', TaskRun.ExitObserved);
    AssertEquals('the exit code arrives', 0, TaskRun.ExitCode);
    AssertFalse('the run stops running', TaskRun.Running);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.FloodTailsTranscriptKeepingLatestWithMarker;
const
  FloodChunks = 130;
  FloodBodyBytes = 10 * 1024;
var
  Flooded: Integer;
  TaskRun: TTyTaskRun;
begin
  TaskRun := StartRun(DemoTask('flood'));
  try
    for Flooded := 1 to FloodChunks do
      FProcesses.LastRunner.QueueChunk(StringOfChar('x', FloodBodyBytes) +
        'tail-' + IntToStr(Flooded) + #10);
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertTrue('the flooded transcript stays within the retention cap',
      SizeUInt(Length(TaskRun.Transcript)) <= ProcessRetentionDefaultBytes);
    AssertTrue('the tail carries the truncation marker',
      Pos(ProcessTruncationMarker, string(TaskRun.Transcript)) > 0);
    AssertTrue('the tail keeps the latest lines',
      Pos('tail-' + IntToStr(FloodChunks), string(TaskRun.Transcript)) > 0);
    AssertTrue('the tail drops the oldest lines',
      Pos('tail-1' + #10, string(TaskRun.Transcript)) = 0);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ModestOutputLeavesTranscriptUnmarked;
var
  TaskRun: TTyTaskRun;
begin
  TaskRun := StartRun(DemoTask('modest'));
  try
    FProcesses.LastRunner.QueueChunk('hello-task-line' + #10);
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertEquals('a modest transcript keeps its bytes',
      'hello-task-line' + #10, string(TaskRun.Transcript));
    AssertTrue('a modest transcript carries no marker',
      Pos(ProcessTruncationMarker, string(TaskRun.Transcript)) = 0);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.MatcherHitBecomesADiagnostic;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'fpc-error';
  Task.Matchers[0].Pattern := 'Error: ';
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk(
      'unit1.pas(10,5) Error: something broke' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('one matcher hit becomes one diagnostic', 1,
      Length(TaskRun.Diagnostics));
    AssertEquals('the diagnostic names the task', 'build',
      TaskRun.Diagnostics[0].TaskName);
    AssertTrue('the diagnostic carries the line',
      Pos('something broke', TaskRun.Diagnostics[0].MessageText) > 0);
    AssertFalse('the stdout hit keeps its stream identity',
      TaskRun.Diagnostics[0].IsStdErr);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.MultilineRoutesStartPlusContinuationsAsOneDiagnostic;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk('tool.pas:9:2: build failed' + #10);
    FProcesses.LastRunner.QueueChunk('first cause' + #10);
    FProcesses.LastRunner.QueueChunk('second cause' + #10);
    FProcesses.LastRunner.QueueChunk('' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('one sequence becomes one diagnostic', 1,
      Length(TaskRun.Diagnostics));
    AssertEquals('the diagnostic names the task', 'build',
      TaskRun.Diagnostics[0].TaskName);
    AssertEquals('the diagnostic parses the file', 'tool.pas',
      TaskRun.Diagnostics[0].FileName);
    AssertEquals('the diagnostic parses the line', 9,
      TaskRun.Diagnostics[0].Line);
    AssertEquals('the diagnostic parses the column', 2,
      TaskRun.Diagnostics[0].Column);
    AssertEquals('the diagnostic joins the message',
      'build failed first cause second cause',
      TaskRun.Diagnostics[0].MessageText);
    AssertEquals('the diagnostic keeps the start line',
      'tool.pas:9:2: build failed', TaskRun.Diagnostics[0].RawLine);
    AssertFalse('the stdout sequence keeps its stream identity',
      TaskRun.Diagnostics[0].IsStdErr);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.MultilineBoundCompletesWithoutBlank;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 2;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk('tool.pas:9:2: build failed' + #10);
    FProcesses.LastRunner.QueueChunk('one' + #10);
    FProcesses.LastRunner.QueueChunk('two' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the bound completes one diagnostic', 1,
      Length(TaskRun.Diagnostics));
    AssertEquals('the bound joins exactly two lines',
      'build failed one', TaskRun.Diagnostics[0].MessageText);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.MultilineExitFlushCompletesTrailingStart;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk('tool.pas:9:2: build failed' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the trailing start completes at run end', 1,
      Length(TaskRun.Diagnostics));
    AssertEquals('the trailing diagnostic keeps the start message',
      'build failed', TaskRun.Diagnostics[0].MessageText);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.MultilineMalformedDegradesWhileLegacyHits;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 2);
  Task.Matchers[0].Name := 'broken';
  Task.Matchers[0].Pattern := '([{)';
  Task.Matchers[0].MaxLines := 8;
  Task.Matchers[1].Name := 'fpc-error';
  Task.Matchers[1].Pattern := 'Error: ';
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk(
      'unit1.pas(10,5) Error: something broke' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the malformed matcher plus the hit stage two', 2,
      Length(TaskRun.Diagnostics));
    AssertTrue('the diagnostic reports the malformed pattern',
      Pos('Invalid regular expression',
        TaskRun.Diagnostics[0].MessageText +
        TaskRun.Diagnostics[1].MessageText) > 0);
    AssertTrue('the legacy matcher still hits',
      Pos('something broke', TaskRun.Diagnostics[0].MessageText +
        TaskRun.Diagnostics[1].MessageText) > 0);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.MultilineMalformedStagesAConfigurationDiagnostic;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'broken';
  Task.Matchers[0].Pattern := '([{)';
  Task.Matchers[0].MaxLines := 8;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk(
      'unit1.pas(10,5) Error: something broke' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the malformed matcher stages one diagnostic', 1,
      Length(TaskRun.Diagnostics));
    AssertEquals('the diagnostic names the task', 'build',
      TaskRun.Diagnostics[0].TaskName);
    AssertEquals('the diagnostic carries no file', '',
      TaskRun.Diagnostics[0].FileName);
    AssertEquals('the diagnostic carries no line', 0,
      TaskRun.Diagnostics[0].Line);
    AssertTrue('the diagnostic reports the malformed pattern',
      Pos('Invalid regular expression',
        TaskRun.Diagnostics[0].MessageText) > 0);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.MultilineMalformedSiblingStillRoutesBesideTheDiagnostic;
var
  Routed: Boolean;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
  I: Integer;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 2);
  Task.Matchers[0].Name := 'broken';
  Task.Matchers[0].Pattern := '([{)';
  Task.Matchers[0].MaxLines := 8;
  Task.Matchers[1].Name := 'fpc-error';
  Task.Matchers[1].Pattern := 'Error: ';
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk(
      'unit1.pas(10,5) Error: something broke' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the malformed entry plus the hit stage two', 2,
      Length(TaskRun.Diagnostics));
    Routed := False;
    for I := 0 to High(TaskRun.Diagnostics) do
      if Pos('something broke',
        TaskRun.Diagnostics[I].MessageText) > 0 then
        Routed := True;
    AssertTrue('the valid sibling still routes', Routed);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.SingleMalformedDegradesWithAConfigurationDiagnostic;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'broken';
  Task.Matchers[0].Pattern := '([{)';
  Task.Matchers[0].MaxLines := 0;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk(
      'unit1.pas(10,5) Error: something broke' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the malformed matcher stages one diagnostic', 1,
      Length(TaskRun.Diagnostics));
    AssertEquals('the diagnostic names the task', 'build',
      TaskRun.Diagnostics[0].TaskName);
    AssertEquals('the diagnostic carries no file', '',
      TaskRun.Diagnostics[0].FileName);
    AssertEquals('the diagnostic carries no line', 0,
      TaskRun.Diagnostics[0].Line);
    AssertTrue('the diagnostic reports the malformed pattern',
      Pos('Invalid regular expression',
        TaskRun.Diagnostics[0].MessageText) > 0);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.SingleValidSiblingRoutesBesideAMalformedEntry;
var
  Routed: Boolean;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
  I: Integer;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 2);
  Task.Matchers[0].Name := 'broken';
  Task.Matchers[0].Pattern := '([{)';
  Task.Matchers[0].MaxLines := 0;
  Task.Matchers[1].Name := 'fpc-error';
  Task.Matchers[1].Pattern := 'Error: ';
  Task.Matchers[1].MaxLines := 0;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk(
      'unit1.pas(10,5) Error: something broke' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the malformed entry plus the hit stage two', 2,
      Length(TaskRun.Diagnostics));
    Routed := False;
    for I := 0 to High(TaskRun.Diagnostics) do
      if Pos('something broke',
        TaskRun.Diagnostics[I].MessageText) > 0 then
        Routed := True;
    AssertTrue('the valid sibling still routes', Routed);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.SingleEmptyPatternRoutesNothingWithoutADiagnostic;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'empty';
  Task.Matchers[0].Pattern := '';
  Task.Matchers[0].MaxLines := 0;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk(
      'unit1.pas(10,5) Error: something broke' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('the empty pattern stages nothing', 0,
      Length(TaskRun.Diagnostics));
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessOutputSignalPromotesToReadyWhileRunning;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('serve');
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 60000;
  TaskRun := StartRun(Task);
  try
    AssertEquals('the run starts watching', Ord(rsWatching),
      Ord(TaskRun.Readiness));
    FProcesses.LastRunner.QueueChunk('server:8080: listening on' + #10);
    FProcesses.LastRunner.QueueChunk('' + #10);
    TaskRun.Poll;
    AssertEquals('the ready line promotes the running run', Ord(rsReady),
      Ord(TaskRun.Readiness));
    AssertTrue('the run keeps running after the promotion', TaskRun.Running);
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertEquals('the exited run stops', Ord(rsStopped),
      Ord(TaskRun.Readiness));
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessStaysWatchingWhileRunningWithoutSignal;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('serve');
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 60000;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk('still starting' + #10);
    TaskRun.Poll;
    AssertEquals('running is never automatically ready', Ord(rsWatching),
      Ord(TaskRun.Readiness));
    AssertTrue('the run keeps running', TaskRun.Running);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessTimeoutDegradesWhileStillRunning;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('serve');
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 1;
  TaskRun := StartRun(Task);
  try
    Sleep(60);
    TaskRun.Poll;
    AssertEquals('the elapsed timeout degrades the run', Ord(rsDegraded),
      Ord(TaskRun.Readiness));
    AssertEquals('the note names the timeout', 'timeout',
      TaskRun.ReadinessNote);
    AssertTrue('the process keeps running after the timeout',
      TaskRun.Running);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessRuledExitWithoutSignalDegrades;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('serve');
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 60000;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertEquals('the ruled exit without a signal degrades', Ord(rsDegraded),
      Ord(TaskRun.Readiness));
    AssertEquals('the note names the early exit', 'exit before ready',
      TaskRun.ReadinessNote);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessRulelessExitStopsWithLegacyText;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  TaskRun := StartRun(Task);
  try
    AssertEquals('the ruleless run starts watching', Ord(rsWatching),
      Ord(TaskRun.Readiness));
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertEquals('the ruleless exit stops', Ord(rsStopped),
      Ord(TaskRun.Readiness));
    AssertEquals('the ruleless run keeps no note', '', TaskRun.ReadinessNote);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessStopBeforeExitStops;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('serve');
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 60000;
  TaskRun := StartRun(Task);
  try
    TaskRun.RequestStop;
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertEquals('a stop-requested run never reads as degraded',
      Ord(rsStopped), Ord(TaskRun.Readiness));
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.DetachReleasesAGrantedRunWithoutAStopRequest;
var
  Granted: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Granted := DemoTask('leaveable');
  Granted.AllowDetached := True;
  TaskRun := StartRun(Granted);
  try
    AssertTrue('the granted run is running', TaskRun.Running);
    TaskRun.Detach;
    AssertFalse('a detached run stops running', TaskRun.Running);
    AssertEquals('a detached run is detached exactly once', 1,
      FProcesses.LastRunner.Detaches);
    AssertEquals('a detached run is never asked to stop', 0,
      FProcesses.LastRunner.StopRequests);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessProviderSignalsMoveOnlyOwnedStates;
var
  StoppingTask, Task: TTyTask;
  StoppingRun, TaskRun: TTyTaskRun;
begin
  Task := DemoTask('serve');
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 60000;
  TaskRun := StartRun(Task);
  try
    TaskRun.SignalReady;
    AssertEquals('the provider event promotes a watching run', Ord(rsReady),
      Ord(TaskRun.Readiness));
    TaskRun.SignalDegraded('port busy');
    AssertEquals('the provider event degrades a ready run', Ord(rsDegraded),
      Ord(TaskRun.Readiness));
    AssertEquals('the note keeps the provider reason', 'port busy',
      TaskRun.ReadinessNote);
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertEquals('a degraded run stops at exit', Ord(rsStopped),
      Ord(TaskRun.Readiness));
    TaskRun.SignalReady;
    AssertEquals('a stopped run ignores a late ready signal', Ord(rsStopped),
      Ord(TaskRun.Readiness));
  finally
    TaskRun.Free;
  end;
  StoppingTask := DemoTask('stop');
  StoppingRun := StartRun(StoppingTask);
  try
    FProcesses.LastRunner.QueueExit(0);
    StoppingRun.Poll;
    StoppingRun.SignalReady;
    AssertEquals('a ruleless stopped run ignores a late ready signal',
      Ord(rsStopped), Ord(StoppingRun.Readiness));
  finally
    StoppingRun.Free;
  end;
end;

procedure TTaskTests.ReadinessWaitAnswersReadyVersusDeadline;
var
  ReadyTask, WaitingTask: TTyTask;
  ReadyRun, WaitingRun: TTyTaskRun;
begin
  ReadyTask := DemoTask('up');
  ReadyRun := StartRun(ReadyTask);
  try
    ReadyRun.SignalReady;
    AssertTrue('the query answers a ready run', ReadyRun.WaitForReady(1000));
  finally
    ReadyRun.Free;
  end;
  WaitingTask := DemoTask('down');
  WaitingRun := StartRun(WaitingTask);
  try
    AssertFalse('the query times out on a watching run',
      WaitingRun.WaitForReady(50));
    AssertEquals('the watching run stays watching', Ord(rsWatching),
      Ord(WaitingRun.Readiness));
  finally
    WaitingRun.Free;
  end;
end;

function TTaskTests.ListenOnLoopback(out APort: Word): LongInt;
var
  Address: TInetSockAddr;
  AddressLength: LongInt;
begin
  Result := fpSocket(AF_INET, SOCK_STREAM, 0);
  if Result < 0 then
    Fail('the loopback listener opens');
  FillByte(Address, SizeOf(Address), 0);
  Address.sin_family := AF_INET;
  Address.sin_port := 0;
  Address.sin_addr := StrToNetAddr('127.0.0.1');
  if fpBind(Result, @Address, SizeOf(Address)) <> 0 then
  begin
    CloseSocket(Result);
    Fail('the loopback listener binds');
  end;
  if fpListen(Result, 1) <> 0 then
  begin
    CloseSocket(Result);
    Fail('the loopback listener listens');
  end;
  AddressLength := SizeOf(Address);
  if fpGetSockName(Result, @Address, @AddressLength) <> 0 then
  begin
    CloseSocket(Result);
    Fail('the loopback listener names its port');
  end;
  APort := NToHS(Address.sin_port);
end;

procedure TTaskTests.ReadinessPortObservationPromotesToReadyWhileRunning;
var
  Listener: LongInt;
  Port: Word;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Listener := ListenOnLoopback(Port);
  try
    Task := DemoTask('serve');
    Task.Readiness.Port := Port;
    TaskRun := StartRun(Task);
    try
      AssertEquals('the run starts watching', Ord(rsWatching),
        Ord(TaskRun.Readiness));
      TaskRun.Poll;
      AssertEquals('the listening port promotes the running run',
        Ord(rsReady), Ord(TaskRun.Readiness));
      AssertTrue('the run keeps running after the promotion',
        TaskRun.Running);
      FProcesses.LastRunner.QueueExit(0);
      TaskRun.Poll;
      AssertEquals('the exited run stops', Ord(rsStopped),
        Ord(TaskRun.Readiness));
    finally
      TaskRun.Free;
    end;
  finally
    CloseSocket(Listener);
  end;
end;

procedure TTaskTests.ReadinessUnlistenedPortKeepsWatchingWithoutADiagnostic;
var
  Listener: LongInt;
  Port: Word;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Listener := ListenOnLoopback(Port);
  CloseSocket(Listener);
  Task := DemoTask('serve');
  Task.Readiness.Port := Port;
  TaskRun := StartRun(Task);
  try
    TaskRun.Poll;
    AssertEquals('an unlistened port never promotes', Ord(rsWatching),
      Ord(TaskRun.Readiness));
    AssertEquals('an unlistened port stages no diagnostic', 0,
      Length(TaskRun.Diagnostics));
    AssertTrue('the run keeps running', TaskRun.Running);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ReadinessPortRoundTripPreservesPort;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Task: TTyTask;
begin
  Task := DemoTask('serve');
  Task.Readiness.Port := 48127;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(Task);
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertTrue('the port task is found',
      Reloaded.TryFind('serve', Loaded));
    AssertEquals('the readiness port survives', 48127,
      Loaded.Readiness.Port);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MissingReadinessPortDefaultsToNone;
var
  ErrorReason: string;
  Loaded: TTyTask;
  Reloaded: TTyTaskStore;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath,
    '{"tasks":[{"name":"nightly","executable":"task-exe"}]}');
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without readinessport still loads: ' + ErrorReason,
      Reloaded.Load(ErrorReason));
    AssertTrue('the reloaded task is found',
      Reloaded.TryFind('nightly', Loaded));
    AssertEquals('a missing readinessport reads as none', 0,
      Loaded.Readiness.Port);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ShellLineTaskRunsThroughTheShell;
var
  ErrorText: string;
  Spec: TProcessSpec;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := Default(TTyTask);
  Task.Name := 'greet';
  Task.ShellLine := 'echo hello-shell';
  Task.WorkingDirectory := FTempDir;
  TaskRun := TTyTaskRun.Create(FProcessesRef, Task);
  try
    AssertTrue('the shell task starts', TaskRun.Start(ErrorText));
    Spec := FProcesses.LastRunner.Spec;
    AssertEquals('a shell line runs through the shell',
      TaskShellExecutable, Spec.Executable);
    AssertEquals('the shell takes a flag and a line', 2,
      Length(Spec.Arguments));
    AssertEquals('the shell line arrives verbatim', 'echo hello-shell',
      Spec.Arguments[1]);
    AssertEquals('the working directory applies', FTempDir,
      Spec.WorkingDirectory);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.ToolCarriesEnvironmentIntoTheTask;
var
  Task: TTyTask;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  SetLength(Tool.Environment, 2);
  Tool.Environment[0].Name := 'PATH';
  Tool.Environment[0].Value := 'C:\bin';
  Tool.Environment[1].Name := 'PLAIN';
  Tool.Environment[1].Value := '';
  Task := ToolAsTask(Tool);
  AssertEquals('both environment pairs ride the task', 2,
    Length(Task.Environment));
  AssertEquals('the pair keeps its name', 'PATH', Task.Environment[0].Name);
  AssertEquals('the pair keeps its value', 'C:\bin',
    Task.Environment[0].Value);
  AssertEquals('the valueless pair keeps its name', 'PLAIN',
    Task.Environment[1].Name);
end;

procedure TTaskTests.DetachedRunDisclaimsOwnership;
var
  Attached: TTyExternalTool;
  ErrorText: string;
  Tool: TTyExternalTool;
  ToolRun: TTyToolRun;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'viewer';
  Tool.Executable := 'viewer-exe';
  Tool.Detached := True;
  ToolRun := TTyToolRun.Create(FProcessesRef, Tool);
  try
    AssertFalse('a detached tool offers no Stop button', ToolRun.CanStop);
    AssertTrue('the detached run disclaims ownership; ' +
      ToolRun.Disclaimer, Pos('detached', ToolRun.Disclaimer) > 0);
    AssertTrue('the disclaimer names the missing Stop; ' +
      ToolRun.Disclaimer, Pos('no Stop', ToolRun.Disclaimer) > 0);
    AssertEquals('constructing a tool run spawns nothing', 0,
      FProcesses.CreatedCount);
    AssertTrue('the explicit run action starts',
      ToolRun.Start(ErrorText));
    FProcesses.LastRunner.QueueChunk('detached-output' + #10);
    ToolRun.Poll;
    AssertEquals('detached output is no longer owned', '',
      string(ToolRun.Transcript));
    AssertEquals('detached hits raise no diagnostics', 0,
      Length(ToolRun.Diagnostics));
    AssertFalse('a detached Stop is refused', ToolRun.RequestStop);
  finally
    ToolRun.Free;
  end;
  Attached := Default(TTyExternalTool);
  Attached.Name := 'linter';
  Attached.Executable := 'viewer-exe';
  Attached.Detached := False;
  ToolRun := TTyToolRun.Create(FProcessesRef, Attached);
  try
    AssertTrue('an attached tool offers Stop', ToolRun.CanStop);
    AssertEquals('an attached tool carries no disclaimer', '',
      ToolRun.Disclaimer);
  finally
    ToolRun.Free;
  end;
end;

procedure TTaskTests.ExternalToolsRoundTripPreservesEveryField;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Executable := 'greet-exe';
  SetLength(Tool.Arguments, 2);
  Tool.Arguments[0] := '--format';
  Tool.Arguments[1] := 'plain';
  Tool.WorkingDirectory := FTempDir;
  SetLength(Tool.Environment, 2);
  Tool.Environment[0].Name := 'PATH';
  Tool.Environment[0].Value := 'C:\bin';
  Tool.Environment[0].Secret := False;
  Tool.Environment[1].Name := 'A';
  Tool.Environment[1].Value := 'B=C';
  Tool.Environment[1].Secret := False;
  Tool.Detached := True;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
    AssertEquals('the arguments survive', 2, Length(Landed.Arguments));
    AssertEquals('the first argument survives', '--format',
      Landed.Arguments[0]);
    AssertEquals('the second argument survives', 'plain',
      Landed.Arguments[1]);
    AssertEquals('the working directory survives', FTempDir,
      Landed.WorkingDirectory);
    AssertEquals('the environment survives', 2,
      Length(Landed.Environment));
    AssertEquals('the environment name survives', 'PATH',
      Landed.Environment[0].Name);
    AssertEquals('the environment value survives', 'C:\bin',
      Landed.Environment[0].Value);
    AssertEquals('a value keeps its own equals sign', 'B=C',
      Landed.Environment[1].Value);
    AssertTrue('the detached flag survives', Landed.Detached);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolTitleRoundTripPreservesTitle;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the title survives', 'Greet the workspace',
      Landed.Title);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutTitleKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","executable":"plain-exe","arguments":[],' +
    '"workingDirectory":"","environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the title key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing title loads empty', '', Landed.Title);
    AssertEquals('the name still loads', 'plain', Landed.Name);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolIconRoundTripPreservesIcon;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the icon survives', 'star',
      Landed.Icon);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutIconKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","executable":"plain-exe",' +
    '"arguments":[],"workingDirectory":"","environment":[],' +
    '"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the icon key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing icon loads empty', '', Landed.Icon);
    AssertEquals('the title still loads', 'Plain title', Landed.Title);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolOriginRoundTripPreservesOrigin;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Origin := ttoImported;
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the origin survives', Ord(ttoImported),
      Ord(Landed.Origin));
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutOriginKeyLoadsUser;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","icon":"star",' +
    '"executable":"plain-exe","arguments":[],"workingDirectory":"",' +
    '"environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the origin key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing origin loads user', Ord(ttoUser),
      Ord(Landed.Origin));
    AssertEquals('the title still loads', 'Plain title', Landed.Title);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.UnknownToolOriginRefusesNamingIt;
var
  Document: string;
  ErrorReason: string;
  Stored: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","origin":"wizard","executable":"plain-exe",' +
    '"arguments":[],"workingDirectory":"","environment":[],' +
    '"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    AssertFalse('an unknown tool origin must not load',
      Stored.Load(ErrorReason));
    AssertTrue('the refusal names the origin: ' + ErrorReason,
      Pos('origin', ErrorReason) > 0);
    AssertEquals('nothing lands from the refusal', 0,
      Stored.ExternalToolCount);
  finally
    Stored.Free;
  end;
end;

procedure TTaskTests.ExternalToolContextRoundTripPreservesContext;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Origin := ttoImported;
  Tool.ContextExpression := 'pascal-source';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the context survives', 'pascal-source',
      Landed.ContextExpression);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutContextKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","icon":"star",' +
    '"origin":"imported","executable":"plain-exe","arguments":[],' +
    '"workingDirectory":"","environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the context key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing context loads empty', '',
      Landed.ContextExpression);
    AssertEquals('the title still loads', 'Plain title', Landed.Title);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolInputRoundTripPreservesPolicy;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Origin := ttoImported;
  Tool.ContextExpression := 'pascal-source';
  Tool.InputPolicy := 'active-file';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the input policy survives', 'active-file',
      Landed.InputPolicy);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutInputKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","icon":"star",' +
    '"origin":"imported","contextExpression":"pascal-source",' +
    '"executable":"plain-exe","arguments":[],' +
    '"workingDirectory":"","environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the input key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing input policy loads empty', '',
      Landed.InputPolicy);
    AssertEquals('the context still loads', 'pascal-source',
      Landed.ContextExpression);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolOutputRoundTripPreservesPolicy;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Origin := ttoImported;
  Tool.ContextExpression := 'pascal-source';
  Tool.InputPolicy := 'active-file';
  Tool.OutputPolicy := 'display';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the output policy survives', 'display',
      Landed.OutputPolicy);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutOutputKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","icon":"star",' +
    '"origin":"imported","contextExpression":"pascal-source",' +
    '"inputPolicy":"active-file",' +
    '"executable":"plain-exe","arguments":[],' +
    '"workingDirectory":"","environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the output key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing output policy loads empty', '',
      Landed.OutputPolicy);
    AssertEquals('the input policy still loads', 'active-file',
      Landed.InputPolicy);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolPresentationRoundTripPreservesPolicy;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Origin := ttoImported;
  Tool.ContextExpression := 'pascal-source';
  Tool.InputPolicy := 'active-file';
  Tool.OutputPolicy := 'display';
  Tool.PresentationPolicy := 'reveal-always';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the presentation policy survives', 'reveal-always',
      Landed.PresentationPolicy);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutPresentationKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","icon":"star",' +
    '"origin":"imported","contextExpression":"pascal-source",' +
    '"inputPolicy":"active-file","outputPolicy":"display",' +
    '"executable":"plain-exe","arguments":[],' +
    '"workingDirectory":"","environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the presentation key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing presentation policy loads empty', '',
      Landed.PresentationPolicy);
    AssertEquals('the output policy still loads', 'display',
      Landed.OutputPolicy);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolPlacementRoundTripPreservesPlacement;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Origin := ttoImported;
  Tool.ContextExpression := 'pascal-source';
  Tool.InputPolicy := 'active-file';
  Tool.OutputPolicy := 'display';
  Tool.PresentationPolicy := 'reveal-always';
  Tool.Placement := 'menu-tools';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the placement survives', 'menu-tools',
      Landed.Placement);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutPlacementKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","icon":"star",' +
    '"origin":"imported","contextExpression":"pascal-source",' +
    '"inputPolicy":"active-file","outputPolicy":"display",' +
    '"presentationPolicy":"reveal-always",' +
    '"executable":"plain-exe","arguments":[],' +
    '"workingDirectory":"","environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the placement key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing placement loads empty', '',
      Landed.Placement);
    AssertEquals('the presentation policy still loads', 'reveal-always',
      Landed.PresentationPolicy);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.ExternalToolTrustRoundTripPreservesRequirement;
var
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'greet';
  Tool.Title := 'Greet the workspace';
  Tool.Icon := 'star';
  Tool.Origin := ttoImported;
  Tool.ContextExpression := 'pascal-source';
  Tool.InputPolicy := 'active-file';
  Tool.OutputPolicy := 'display';
  Tool.PresentationPolicy := 'reveal-always';
  Tool.Placement := 'menu-tools';
  Tool.TrustRequirement := 'prompt-once';
  Tool.Executable := 'greet-exe';
  Tool.WorkingDirectory := FTempDir;
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.AddExternalTool(Tool);
    AssertTrue('the sidecar must save: ' + ErrorReason,
      Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('the sidecar must load', Reloaded.Load(ErrorReason));
    AssertEquals('one tool survives the round trip', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('the name survives', 'greet', Landed.Name);
    AssertEquals('the trust requirement survives', 'prompt-once',
      Landed.TrustRequirement);
    AssertEquals('the executable survives', 'greet-exe',
      Landed.Executable);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutTrustKeyLoadsEmpty;
var
  Document: string;
  ErrorReason: string;
  Landed: TTyExternalTool;
  Reloaded: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"externalTools":[' +
    '{"name":"plain","title":"Plain title","icon":"star",' +
    '"origin":"imported","contextExpression":"pascal-source",' +
    '"inputPolicy":"active-file","outputPolicy":"display",' +
    '"presentationPolicy":"reveal-always",' +
    '"placement":"menu-tools",' +
    '"executable":"plain-exe","arguments":[],' +
    '"workingDirectory":"","environment":[],"detached":false}]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the trust key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tool still loads', 1,
      Reloaded.ExternalToolCount);
    Landed := Reloaded.ExternalTools[0];
    AssertEquals('a missing trust requirement loads empty', '',
      Landed.TrustRequirement);
    AssertEquals('the placement still loads', 'menu-tools',
      Landed.Placement);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.SidecarWithoutToolsKeyLoadsEmpty;
var
  ErrorReason: string;
  Reloaded: TTyTaskStore;
  Stored: TTyTaskStore;
begin
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    Stored.Add(DemoTask('build'));
    AssertTrue('the sidecar must save', Stored.Save(ErrorReason));
  finally
    Stored.Free;
  end;
  Reloaded := TTyTaskStore.Create(SidecarPath);
  try
    AssertTrue('a sidecar without the tools key still loads',
      Reloaded.Load(ErrorReason));
    AssertEquals('the tasks still load', 1, Reloaded.Count);
    AssertEquals('the tool list loads empty', 0,
      Reloaded.ExternalToolCount);
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.MalformedToolEntryRefusesWithZeroTools;
var
  Document: string;
  ErrorReason: string;
  Stored: TTyTaskStore;
begin
  Document := '{"schema":1,"tasks":[],"buildHooks":{},' +
    '"launchHooks":{},"externalTools":[42]}';
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(SidecarPath)));
  WriteTestFile(SidecarPath, Document);
  Stored := TTyTaskStore.Create(SidecarPath);
  try
    AssertFalse('a malformed tool entry must not load',
      Stored.Load(ErrorReason));
    AssertTrue('the refusal names the cause: ' + ErrorReason,
      Pos('external tool', ErrorReason) > 0);
    AssertEquals('nothing lands from the refusal', 0,
      Stored.ExternalToolCount);
  finally
    Stored.Free;
  end;
end;

procedure TTaskTests.TaskDiagnosticLineStagesFileLineColumn;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk('tool.pas:9:2: build failed' + #10);
    FProcesses.LastRunner.QueueChunk('' + #10);
    FProcesses.LastRunner.QueueExit(1);
    TaskRun.Poll;
    AssertEquals('one parsed line becomes one diagnostic', 1,
      Length(TaskRun.Diagnostics));
    AssertEquals('the diagnostic parses the file', 'tool.pas',
      TaskRun.Diagnostics[0].FileName);
    AssertEquals('the diagnostic parses the line', 9,
      TaskRun.Diagnostics[0].Line);
    AssertEquals('the diagnostic parses the column', 2,
      TaskRun.Diagnostics[0].Column);
    AssertTrue('the transcript keeps the staged line',
      Pos('tool.pas:9:2: build failed', string(TaskRun.Transcript)) > 0);
  finally
    TaskRun.Free;
  end;
end;

procedure TTaskTests.TaskPlainLineStagesNothingWhileRecording;
var
  Task: TTyTask;
  TaskRun: TTyTaskRun;
begin
  Task := DemoTask('build');
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  TaskRun := StartRun(Task);
  try
    FProcesses.LastRunner.QueueChunk('just a calm note' + #10);
    FProcesses.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertEquals('a plain line stages nothing', 0,
      Length(TaskRun.Diagnostics));
    AssertTrue('the run still records the line',
      Pos('just a calm note', string(TaskRun.Transcript)) > 0);
  finally
    TaskRun.Free;
  end;
end;

function TTaskTests.CrashLedgerPath: string;
begin
  Result := TaskCrashLedgerPath(SidecarPath);
end;

procedure TTaskTests.CrashLedgerNoteUpsertsOneEntryPerPlan;
var
  Entries: TTyTaskCrashEntries;
  Ledger: TTyTaskCrashLedger;
begin
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    Ledger.NoteRunning('morning', 1001);
    Ledger.NoteRunning('nightly', 1002);
    Ledger.NoteRunning('morning', 1003);
    AssertTrue('two plans load unclean', Ledger.LoadUnclean(Entries));
    AssertEquals('one entry survives per plan', 2, Length(Entries));
    AssertEquals('the first plan keeps first-seen order', 'morning',
      Entries[0].Name);
    AssertEquals('a re-noted plan keeps its latest pid', 1003,
      LongInt(Entries[0].ProcessId));
    AssertEquals('the second plan follows', 'nightly', Entries[1].Name);
  finally
    Ledger.Free;
  end;
end;

procedure TTaskTests.CrashLedgerSettleDropsThePlanKey;
var
  Entries: TTyTaskCrashEntries;
  Ledger: TTyTaskCrashLedger;
begin
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    Ledger.NoteRunning('morning', 1001);
    Ledger.NoteRunning('nightly', 1002);
    Ledger.NoteSettled('morning');
    AssertTrue('one plan still loads unclean',
      Ledger.LoadUnclean(Entries));
    AssertEquals('the settled plan is gone', 1, Length(Entries));
    AssertEquals('the running plan remains', 'nightly', Entries[0].Name);
    Ledger.NoteSettled('nightly');
    AssertFalse('a fully settled ledger loads clean',
      Ledger.LoadUnclean(Entries));
    AssertEquals('no entry survives a full settle', 0, Length(Entries));
  finally
    Ledger.Free;
  end;
end;

procedure TTaskTests.CrashLedgerUncleanSurvivesAReload;
var
  Entries: TTyTaskCrashEntries;
  Ledger: TTyTaskCrashLedger;
  Reloaded: TTyTaskCrashLedger;
begin
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    Ledger.NoteRunning('morning', 1001);
  finally
    Ledger.Free;
  end;
  Reloaded := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    AssertTrue('an unclean ledger survives a reload',
      Reloaded.LoadUnclean(Entries));
    AssertEquals('one entry survives the reload', 1, Length(Entries));
    AssertEquals('the plan name survives', 'morning', Entries[0].Name);
    AssertEquals('the pid survives', 1001,
      LongInt(Entries[0].ProcessId));
    Reloaded.Clear;
    AssertFalse('a cleared ledger loads clean',
      Reloaded.LoadUnclean(Entries));
  finally
    Reloaded.Free;
  end;
end;

procedure TTaskTests.CrashLedgerMissingLoadsEmpty;
var
  Entries: TTyTaskCrashEntries;
  Ledger: TTyTaskCrashLedger;
begin
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    AssertFalse('a missing ledger loads clean',
      Ledger.LoadUnclean(Entries));
    AssertEquals('no entry loads from thin air', 0, Length(Entries));
  finally
    Ledger.Free;
  end;
end;

procedure TTaskTests.CrashLedgerMalformedLoadsEmpty;
var
  Entries: TTyTaskCrashEntries;
  Ledger: TTyTaskCrashLedger;
  Raw: TextFile;
begin
  AssertTrue('the ledger directory is made',
    ForceDirectories(ExtractFileDir(CrashLedgerPath)));
  AssignFile(Raw, CrashLedgerPath);
  Rewrite(Raw);
  try
    WriteLn(Raw, '{this is no ledger}');
  finally
    CloseFile(Raw);
  end;
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    AssertFalse('a malformed ledger loads clean',
      Ledger.LoadUnclean(Entries));
    AssertEquals('no entry loads from garbage', 0, Length(Entries));
  finally
    Ledger.Free;
  end;
end;

initialization
  RegisterTest(TTaskTests);

end.
