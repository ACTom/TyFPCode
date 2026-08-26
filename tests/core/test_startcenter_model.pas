unit test_startcenter_model;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.controller, tyfpcode.app.startcenter, tyfpcode.core.capability,
  tyfpcode.core.discovery, tyfpcode.core.process, tyfpcode.core.settings,
  tyfpcode.core.toolchain, tyfpcode.core.toolchainregistry,
  tyfpcode.ui.startcenterview,
  test_discovery, test_startcenter_view, test_support;

type
  TStartCenterModelTests = class(TTestCase)
  private
    FFactory: TScriptedProcessFactory;
    FFactoryRef: ITyProcessFactory;
    FModel: TTyStartCenterModel;
    FRegistry: TTyToolchainRegistry;
    FRoot: string;
    FSettings: TTyUserSettings;
    FSource: ITyToolchainSource;
    function BuildHealth: TTyCapabilityHealth;
    function CompleteDiscovery(const AFpcCandidate,
      ALazBuildCandidate: string): TTyCapabilityHealth;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EditPascalIsReadyBeforeDiscoveryEvenStarts;
    procedure BuildNeedsConfigurationWhileDiscoveryRuns;
    procedure BuildIsReadyWhenTheCompilerProbeSucceeds;
    procedure BuildIsMissingWhenNoCompilerCandidateExists;
    procedure BuildNeedsConfigurationWhenTheCompilerProbeFails;
    procedure BuildIsIncompatibleBelowTheSupportedMinimum;
    procedure BuildIsUnsupportedOnAForeignTarget;
    procedure BuildIsDegradedWhenTheBoundToolchainIsGone;
    procedure RunInheritsTheBuildHealthAndExplainsWhy;
    procedure AnAbsentLazBuildLeavesBuildReady;
    procedure ACompletedDiscoveryRegistersExactlyOneIdentity;
    procedure ACompletedDiscoveryBindsNothingByItself;
    procedure AFailedDiscoveryRegistersNothing;
    procedure BindDefaultToolchainRefusesAnUnknownId;
    procedure RenderNamesEveryEntryCapabilityAndToolchain;
    procedure TheNewEntriesRenderNoDeadPlaceholders;
    procedure TheNewEntriesCarryTheCountsTheWorkbenchSets;
  end;

implementation

const
  ProbedFpcVersion = '3.2.2';
  ProbedLazBuildVersion = '4.4';
  FpcCandidatePath = 'C:\toolchains\fpc\fpc.exe';
  LazBuildCandidatePath = 'C:\toolchains\lazarus\lazbuild.exe';
  ModelDrivePolls = 16;

procedure TStartCenterModelTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-startcenter-');
  FFactory := TScriptedProcessFactory.Create;
  FFactoryRef := FFactory;
  FFactory.Respond(DiscoveryFpcVersionSwitch, ProbedFpcVersion);
  FFactory.Respond(DiscoveryFpcTargetCpuSwitch, HostTargetCpu);
  FFactory.Respond(DiscoveryFpcTargetOsSwitch, HostTargetOs);
  FFactory.Respond(DiscoveryLazBuildVersionSwitch, ProbedLazBuildVersion);
  FRegistry := TTyToolchainRegistry.Create;
  FSettings := TTyUserSettings.Create(FRoot);
  FSettings.Load;
  FSource := TFpcToolchainSource.Create(FRegistry, FSettings);
  FModel := TTyStartCenterModel.Create(
    TTyToolchainDiscovery.Create(FFactoryRef), FRegistry, FSource);
end;

procedure TStartCenterModelTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FModel.Free;
  FModel := nil;
  FSource := nil;
  FSettings.Free;
  FSettings := nil;
  FRegistry.Free;
  FRegistry := nil;
  FFactoryRef := nil;
  FFactory := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the start center temp directory is removed: ' + FailedPath,
    Removed);
end;

function TStartCenterModelTests.BuildHealth: TTyCapabilityHealth;
begin
  Result := FModel.CapabilityReportFor(tciBuild).Health;
end;

function TStartCenterModelTests.CompleteDiscovery(const AFpcCandidate,
  ALazBuildCandidate: string): TTyCapabilityHealth;
var
  I: Integer;
begin
  FModel.StartDiscovery(AFpcCandidate, ALazBuildCandidate, ttoSearchPath);
  for I := 1 to ModelDrivePolls do
  begin
    if FModel.Phase = tdpComplete then
      Break;
    FModel.Poll;
  end;
  AssertEquals('discovery completes', Ord(tdpComplete), Ord(FModel.Phase));
  Result := BuildHealth;
end;

procedure TStartCenterModelTests.EditPascalIsReadyBeforeDiscoveryEvenStarts;
var
  Report: TTyCapabilityReport;
begin
  Report := FModel.CapabilityReportFor(tciEditPascal);
  AssertEquals('editing is ready before anything is discovered',
    Ord(tchReady), Ord(Report.Health));
  AssertEquals(StartCenterMessageEditAlwaysAvailable, Report.Reason);
  AssertTrue('editing is available', Report.IsAvailable);
  AssertEquals('discovery has not even started', Ord(tdpIdle),
    Ord(FModel.Phase));
end;

procedure TStartCenterModelTests.BuildNeedsConfigurationWhileDiscoveryRuns;
var
  Report: TTyCapabilityReport;
begin
  FFactory.RespondWithoutExiting(DiscoveryFpcVersionSwitch);
  FModel.StartDiscovery(FpcCandidatePath, LazBuildCandidatePath,
    ttoSearchPath);
  FModel.Poll;
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('build is unusable while discovery runs',
    Ord(tchNeedsConfiguration), Ord(Report.Health));
  AssertEquals(StartCenterMessageDiscoveryRunning, Report.Reason);
  AssertEquals(StartCenterHintDiscoveryRunning, Report.RepairHint);
end;

procedure TStartCenterModelTests.BuildIsReadyWhenTheCompilerProbeSucceeds;
var
  Report: TTyCapabilityReport;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('build is ready', Ord(tchReady), Ord(Report.Health));
  AssertEquals(Format(StartCenterMessageBuildReadyFormat,
    [ProbedFpcVersion, HostTargetCpu, HostTargetOs]), Report.Reason);
  AssertEquals('a ready capability needs no repair', '', Report.RepairHint);
end;

procedure TStartCenterModelTests.BuildIsMissingWhenNoCompilerCandidateExists;
var
  Report: TTyCapabilityReport;
begin
  CompleteDiscovery('', LazBuildCandidatePath);
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('build is missing', Ord(tchMissing), Ord(Report.Health));
  AssertEquals(StartCenterMessageNoCompiler, Report.Reason);
  AssertEquals(StartCenterHintInstallCompiler, Report.RepairHint);
end;

procedure TStartCenterModelTests.BuildNeedsConfigurationWhenTheCompilerProbeFails;
var
  Report: TTyCapabilityReport;
begin
  FFactory.Respond(DiscoveryFpcVersionSwitch, '', 3);
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('a present but broken compiler needs configuration',
    Ord(tchNeedsConfiguration), Ord(Report.Health));
  AssertEquals(DiscoveryMessageExitCode + '3', Report.Reason);
  AssertEquals(StartCenterHintCheckCompilerRuns, Report.RepairHint);
end;

procedure TStartCenterModelTests.BuildIsIncompatibleBelowTheSupportedMinimum;
var
  Report: TTyCapabilityReport;
begin
  FFactory.Respond(DiscoveryFpcVersionSwitch, '2.6.4');
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('an old compiler is incompatible', Ord(tchIncompatible),
    Ord(Report.Health));
  AssertEquals(Format(StartCenterMessageIncompatibleFormat,
    ['2.6.4', MinimumFpcVersion]), Report.Reason);
  AssertEquals(Format(StartCenterHintUpgradeCompilerFormat,
    [MinimumFpcVersion]), Report.RepairHint);
end;

procedure TStartCenterModelTests.BuildIsUnsupportedOnAForeignTarget;
var
  Report: TTyCapabilityReport;
begin
  FFactory.Respond(DiscoveryFpcTargetCpuSwitch, 'arm');
  FFactory.Respond(DiscoveryFpcTargetOsSwitch, 'linux');
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('a foreign target is unsupported here',
    Ord(tchUnsupportedOnTarget), Ord(Report.Health));
  AssertEquals(Format(StartCenterMessageForeignTargetFormat,
    ['arm', 'linux', HostTargetCpu, HostTargetOs]), Report.Reason);
  AssertEquals(StartCenterHintForeignTarget, Report.RepairHint);
end;

procedure TStartCenterModelTests.BuildIsDegradedWhenTheBoundToolchainIsGone;
var
  Replacement: TFpcToolchainIdentity;
  Report: TTyCapabilityReport;
  StaleId: string;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  StaleId := FRegistry[0].Id;
  AssertTrue('the discovered toolchain binds',
    FModel.BindDefaultToolchain(StaleId));
  Replacement := FRegistry[0];
  Replacement.Id := 'fpc-replacement';
  Replacement.Fingerprint := 'schema=1' + #10 + 'version=3.2.4' + #10;
  Replacement.Compiler.Version := '3.2.4';
  FRegistry.Clear;
  FRegistry.RegisterIdentity(Replacement);
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('a stale binding degrades build', Ord(tchDegraded),
    Ord(Report.Health));
  AssertEquals(Format(StartCenterMessageStaleBindingFormat,
    [StaleId, 'fpc-replacement']), Report.Reason);
  AssertEquals(StartCenterHintStaleBinding, Report.RepairHint);
  AssertTrue('a degraded capability is still available',
    Report.IsAvailable);
end;

procedure TStartCenterModelTests.RunInheritsTheBuildHealthAndExplainsWhy;
var
  Report: TTyCapabilityReport;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Report := FModel.CapabilityReportFor(tciRun);
  AssertEquals('run is ready when build is', Ord(tchReady),
    Ord(Report.Health));
  AssertEquals(StartCenterMessageRunReady, Report.Reason);
end;

procedure TStartCenterModelTests.AnAbsentLazBuildLeavesBuildReady;
var
  Report: TTyCapabilityReport;
begin
  CompleteDiscovery(FpcCandidatePath, '');
  Report := FModel.CapabilityReportFor(tciBuild);
  AssertEquals('an unrelated optional tool never blocks build',
    Ord(tchReady), Ord(Report.Health));
  AssertEquals('the absent optional tool is still reported',
    DiscoveryMessageNoCandidate, FModel.LazBuildFailure);
  AssertEquals('one toolchain is still registered', 1, FRegistry.Count);
end;

procedure TStartCenterModelTests.ACompletedDiscoveryRegistersExactlyOneIdentity;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  AssertEquals('a completed discovery registers its identity', 1,
    FRegistry.Count);
  FModel.Poll;
  FModel.Poll;
  AssertEquals('polling after completion registers nothing further', 1,
    FRegistry.Count);
end;

procedure TStartCenterModelTests.ACompletedDiscoveryBindsNothingByItself;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  AssertEquals('discovery never binds implicitly', '',
    FModel.BoundToolchainId);
  AssertEquals('build still resolves through the fallback policy',
    Ord(tchReady), Ord(BuildHealth));
end;

procedure TStartCenterModelTests.AFailedDiscoveryRegistersNothing;
begin
  CompleteDiscovery('', '');
  AssertEquals('a failed discovery corrupts no configuration', 0,
    FRegistry.Count);
  AssertEquals('a failed discovery writes no binding', '',
    FModel.BoundToolchainId);
end;

procedure TStartCenterModelTests.BindDefaultToolchainRefusesAnUnknownId;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  AssertFalse('an unknown id cannot be bound',
    FModel.BindDefaultToolchain('fpc-nothing'));
  AssertEquals('a refused binding writes nothing', '',
    FModel.BoundToolchainId);
end;

procedure TStartCenterModelTests.RenderNamesEveryEntryCapabilityAndToolchain;
var
  Surface: TFakeStartCenterSurface;
  SurfaceRef: ITyStartCenterSurface;
  View: TTyStartCenterView;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Surface := TFakeStartCenterSurface.Create;
  SurfaceRef := Surface;
  View := TTyStartCenterView.Create(SurfaceRef);
  try
    FModel.Render(View);
    AssertEquals('TyFPCode Start Center', View[0]);
    AssertEquals('  ' + StartCenterEntryName(tseOpenPascalFile) + ' - ' +
      StartCenterDetailOpenPascalFile, View[1]);
    AssertEquals('  ' + StartCenterEntryName(tseToolchainHealth) + ' - ' +
      Format(StartCenterDetailRegisteredFormat, [1]), View[2]);
    AssertEquals('  ' + StartCenterEntryName(tseEnterWorkbench) + ' - ' +
      StartCenterDetailEnterWorkbench, View[3]);
    AssertEquals('  ' + StartCenterEntryName(tseRecentWorkspaces) + ' - ' +
      StartCenterDetailNoRecentWorkspaces, View[4]);
    AssertEquals('  ' + StartCenterEntryName(tseOpenFolder) + ' - ' +
      StartCenterDetailOpenFolder, View[5]);
    AssertEquals('  ' + StartCenterEntryName(tseRecoverySessions) + ' - ' +
      StartCenterDetailNoRecoverySessions, View[6]);
    AssertEquals(StartCenterHeadingCapabilities, View[7]);
    AssertEquals('  Edit Pascal: Ready - ' +
      StartCenterMessageEditAlwaysAvailable, View[8]);
    AssertEquals('  Build: Ready - ' +
      Format(StartCenterMessageBuildReadyFormat,
      [ProbedFpcVersion, HostTargetCpu, HostTargetOs]), View[9]);
    AssertEquals('  Run: Ready - ' + StartCenterMessageRunReady, View[10]);
    AssertEquals(StartCenterHeadingToolchains, View[11]);
    AssertEquals('  ' + Format(StartCenterDetailIdentityFormat,
      [FRegistry[0].Id, ProbedFpcVersion, HostTargetCpu, HostTargetOs,
      ToolchainOriginName(ttoSearchPath)]), View[12]);
    AssertEquals('  ' + Format(StartCenterDetailLazBuildFormat,
      [ProbedLazBuildVersion]), View[13]);
    AssertEquals('the render is exactly fourteen rows', 14, View.RowCount);
    AssertEquals('no dead placeholder entry is rendered', 0,
      Pos('Recent Workspaces', Surface.Rows.Text));
    AssertEquals('no dead placeholder entry is rendered', 0,
      Pos('Clone Repository', Surface.Rows.Text));
  finally
    View.Free;
  end;
end;

procedure TStartCenterModelTests.TheNewEntriesRenderNoDeadPlaceholders;
var
  Surface: TFakeStartCenterSurface;
  SurfaceRef: ITyStartCenterSurface;
  View: TTyStartCenterView;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Surface := TFakeStartCenterSurface.Create;
  SurfaceRef := Surface;
  View := TTyStartCenterView.Create(SurfaceRef);
  try
    FModel.Render(View);
    AssertEquals('no clone repository entry', 0,
      Pos('Clone Repository', Surface.Rows.Text));
    AssertEquals('no package health entry', 0,
      Pos('Package Health', Surface.Rows.Text));
    AssertEquals('no lazarus project entry', 0,
      Pos('Open Lazarus Project', Surface.Rows.Text));
  finally
    View.Free;
  end;
end;

procedure TStartCenterModelTests.TheNewEntriesCarryTheCountsTheWorkbenchSets;
var
  Before: QWord;
  Surface: TFakeStartCenterSurface;
  SurfaceRef: ITyStartCenterSurface;
  View: TTyStartCenterView;
begin
  CompleteDiscovery(FpcCandidatePath, LazBuildCandidatePath);
  Before := FModel.Revision;
  FModel.SetRecentFiles(3, 'greeting.lpr');
  FModel.SetRecoveryCount(2);
  AssertTrue('setting the counts moves the revision',
    FModel.Revision > Before);
  Surface := TFakeStartCenterSurface.Create;
  SurfaceRef := Surface;
  View := TTyStartCenterView.Create(SurfaceRef);
  try
    FModel.Render(View);
    AssertEquals('  ' + StartCenterEntryName(tseRecentWorkspaces) + ' - ' +
      Format(StartCenterDetailRecentWorkspacesFormat, [3, 'greeting.lpr']),
      View[4]);
    AssertEquals('  ' + StartCenterEntryName(tseRecoverySessions) + ' - ' +
      Format(StartCenterDetailRecoverySessionsFormat, [2]), View[6]);
  finally
    View.Free;
  end;
end;


initialization
  RegisterTest(TStartCenterModelTests);

end.
