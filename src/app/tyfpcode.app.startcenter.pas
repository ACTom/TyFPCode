unit tyfpcode.app.startcenter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.controller, tyfpcode.core.capability, tyfpcode.core.discovery,
  tyfpcode.core.toolchain, tyfpcode.core.toolchainregistry,
  tyfpcode.core.startcentersurface;

const
  HostTargetCpu = {$I %FPCTARGETCPU%};
  HostTargetOs = {$I %FPCTARGETOS%};
  StartCenterHeadingTitle = 'TyFPCode Start Center';
  StartCenterHeadingCapabilities = 'Capabilities';
  StartCenterHeadingToolchains = 'Toolchains';
  StartCenterDetailOpenPascalFile =
    'Always available, no Toolchain needed.';
  StartCenterDetailEnterWorkbench =
    'The Start Center is recoverable and never mandatory.';
  StartCenterDetailDiscoveryIdle = 'Discovery has not started.';
  StartCenterDetailDiscoveryRunning = 'Discovering Toolchains.';
  StartCenterDetailRegisteredFormat = '%d Toolchain(s) registered.';
  StartCenterDetailNoToolchain = 'No Toolchain is registered yet.';
  StartCenterDetailIdentityFormat = '%s - FPC %s %s-%s - %s';
  StartCenterDetailBoundMarker = ' - bound';
  StartCenterDetailLazBuildFormat = 'lazbuild %s';
  StartCenterDetailLazBuildMissingFormat = 'lazbuild not found - %s';
  StartCenterDetailNoRecentWorkspaces = 'No Workspace has been opened yet.';
  StartCenterDetailRecentWorkspacesFormat =
    '%d recent file(s), newest %s.';
  StartCenterDetailOpenFolder =
    'Its folder becomes the Workspace.';
  StartCenterDetailNoRecoverySessions = 'No unsaved work was left behind.';
  StartCenterDetailRecoverySessionsFormat =
    '%d Document(s) from an interrupted session.';
  StartCenterDetailCreateFromTemplate =
    'Browse the template catalog and preview a Generation Plan.';
  StartCenterDetailCreateTyControlsProject =
    'Creates a TyControls application from the catalog.';
  StartCenterMessageEditAlwaysAvailable =
    'Editing Pascal never depends on a Toolchain.';
  StartCenterMessageDiscoveryRunning =
    'Toolchain discovery has not finished yet.';
  StartCenterHintDiscoveryRunning =
    'Wait for discovery to finish; this row updates by itself.';
  StartCenterMessageNoCompiler =
    'No Free Pascal compiler was found on PATH or in TYFPCODE_FPC.';
  StartCenterHintInstallCompiler =
    'Install Free Pascal, or set TYFPCODE_FPC to the full path of fpc.exe.';
  StartCenterHintCheckCompilerRuns =
    'Check that the compiler runs from a command prompt and that its ' +
    'configuration is readable.';
  StartCenterMessageIncompatibleFormat =
    'FPC %s is older than the %s minimum TyFPCode supports.';
  StartCenterHintUpgradeCompilerFormat =
    'Bind a Toolchain running FPC %s or newer.';
  StartCenterMessageForeignTargetFormat =
    'The discovered compiler targets %s-%s; TyFPCode builds only for its ' +
    'own host target %s-%s.';
  StartCenterHintForeignTarget =
    'Bind a Toolchain that targets the host; cross-target builds arrive ' +
    'with the Lazarus project line.';
  StartCenterMessageStaleBindingFormat =
    'The bound Toolchain %s is no longer registered; TyFPCode is using %s.';
  StartCenterHintStaleBinding =
    'Bind the discovered Toolchain to make this permanent.';
  StartCenterMessageBuildReadyFormat = 'FPC %s for %s-%s.';
  StartCenterMessageRunReady =
    'Programs built by TyFPCode run locally and can be stopped.';
  StartCenterMessageRunNeedsBuildPrefix =
    'Running needs a working compiler. ';

type
  TTyStartCenterEntry = (tseOpenPascalFile, tseToolchainHealth,
    tseEnterWorkbench, tseRecentWorkspaces, tseOpenFolder,
    tseRecoverySessions, tseCreateFromTemplate,
    tseCreateTyControlsProject);

  TTyStartCenterModel = class
  private
    FDiscovery: TTyToolchainDiscovery;
    FLastPhase: TTyDiscoveryPhase;
    FRecentCount: Integer;
    FRecentNewest: string;
    FRecoveryCount: Integer;
    FRegistry: TTyToolchainRegistry;
    FRevision: QWord;
    FToolchains: ITyToolchainSource;
    function BuildReport: TTyCapabilityReport;
    function GetBoundToolchainId: string;
    function GetLazBuildFailure: string;
    function GetPhase: TTyDiscoveryPhase;
    function ResolveActiveIdentity(out AIdentity: TFpcToolchainIdentity;
      out ABindingStale: Boolean): Boolean;
    function RunReport: TTyCapabilityReport;
    procedure ObservePhase;
  public
    constructor Create(ADiscovery: TTyToolchainDiscovery;
      ARegistry: TTyToolchainRegistry; const AToolchains: ITyToolchainSource);
    destructor Destroy; override;
    function BindDefaultToolchain(const AToolchainId: string): Boolean;
    function CapabilityReportFor(
      ACapability: TTyCapabilityId): TTyCapabilityReport;
    function EntryDetail(AEntry: TTyStartCenterEntry): string;
    procedure Poll;
    procedure Render(AView: TTyStartCenterView);
    procedure SetRecentFiles(ACount: Integer; const ANewest: string);
    procedure SetRecoveryCount(ACount: Integer);
    procedure StartDiscovery; overload;
    procedure StartDiscovery(const AFpcCandidate, ALazBuildCandidate: string;
      AOrigin: TTyToolchainOrigin); overload;
    property BoundToolchainId: string read GetBoundToolchainId;
    property LazBuildFailure: string read GetLazBuildFailure;
    property Phase: TTyDiscoveryPhase read GetPhase;
    property Registry: TTyToolchainRegistry read FRegistry;
    property Revision: QWord read FRevision;
  end;

function StartCenterEntryName(AEntry: TTyStartCenterEntry): string;

implementation

function StartCenterEntryName(AEntry: TTyStartCenterEntry): string;
begin
  case AEntry of
    tseOpenPascalFile: Result := 'Open Pascal File';
    tseToolchainHealth: Result := 'Toolchain Health';
    tseEnterWorkbench: Result := 'Enter the Workbench';
    tseRecentWorkspaces: Result := 'Recent Files';
    tseOpenFolder: Result := 'Open Folder';
    tseCreateFromTemplate: Result := 'Create from Template';
    tseCreateTyControlsProject: Result := 'Create TyControls Project';
  else
    Result := 'Recovery Sessions';
  end;
end;

constructor TTyStartCenterModel.Create(ADiscovery: TTyToolchainDiscovery;
  ARegistry: TTyToolchainRegistry; const AToolchains: ITyToolchainSource);
begin
  inherited Create;
  FDiscovery := ADiscovery;
  FRegistry := ARegistry;
  FToolchains := AToolchains;
  FLastPhase := FDiscovery.Phase;
end;

destructor TTyStartCenterModel.Destroy;
begin
  FDiscovery.Free;
  FToolchains := nil;
  inherited Destroy;
end;

function TTyStartCenterModel.GetBoundToolchainId: string;
begin
  Result := FToolchains.BoundToolchainId;
end;

function TTyStartCenterModel.GetLazBuildFailure: string;
begin
  Result := FDiscovery.State(tdtLazBuild).Failure;
end;

function TTyStartCenterModel.GetPhase: TTyDiscoveryPhase;
begin
  Result := FDiscovery.Phase;
end;

procedure TTyStartCenterModel.ObservePhase;
begin
  if FDiscovery.Phase = FLastPhase then
    Exit;
  FLastPhase := FDiscovery.Phase;
  if (FLastPhase = tdpComplete) and FDiscovery.Identity.IsValid then
    FRegistry.RegisterIdentity(FDiscovery.Identity);
  Inc(FRevision);
end;

procedure TTyStartCenterModel.StartDiscovery;
var
  FpcCandidate, LazBuildCandidate: string;
  FpcOrigin, LazBuildOrigin: TTyToolchainOrigin;
begin
  FpcCandidate := FindFpcCandidate(FpcOrigin);
  LazBuildCandidate := FindLazBuildCandidate(LazBuildOrigin);
  StartDiscovery(FpcCandidate, LazBuildCandidate, FpcOrigin);
end;

procedure TTyStartCenterModel.StartDiscovery(const AFpcCandidate,
  ALazBuildCandidate: string; AOrigin: TTyToolchainOrigin);
begin
  FDiscovery.Start(AFpcCandidate, ALazBuildCandidate, AOrigin);
  ObservePhase;
end;

procedure TTyStartCenterModel.Poll;
begin
  FDiscovery.Poll;
  ObservePhase;
end;

function TTyStartCenterModel.BindDefaultToolchain(
  const AToolchainId: string): Boolean;
begin
  Result := FToolchains.BindToolchain(AToolchainId);
  if Result then
    Inc(FRevision);
end;

function TTyStartCenterModel.ResolveActiveIdentity(
  out AIdentity: TFpcToolchainIdentity; out ABindingStale: Boolean): Boolean;
var
  BoundId: string;
begin
  ABindingStale := False;
  BoundId := GetBoundToolchainId;
  if (BoundId <> '') and FRegistry.TryFind(BoundId, AIdentity) and
    AIdentity.IsValid then
    Exit(True);
  Result := FRegistry.TryFirstValid(AIdentity);
  ABindingStale := Result and (BoundId <> '');
end;

function TTyStartCenterModel.BuildReport: TTyCapabilityReport;
var
  BindingStale: Boolean;
  CompilerState: TTyDiscoveryTargetState;
  Identity: TFpcToolchainIdentity;
begin
  if FDiscovery.Phase <> tdpComplete then
    Exit(MakeCapabilityReport(tciBuild, tchNeedsConfiguration,
      StartCenterMessageDiscoveryRunning, StartCenterHintDiscoveryRunning));
  if not ResolveActiveIdentity(Identity, BindingStale) then
  begin
    CompilerState := FDiscovery.State(tdtFpcCompiler);
    if CompilerState.Executable = '' then
      Exit(MakeCapabilityReport(tciBuild, tchMissing,
        StartCenterMessageNoCompiler, StartCenterHintInstallCompiler));
    Exit(MakeCapabilityReport(tciBuild, tchNeedsConfiguration,
      CompilerState.Failure, StartCenterHintCheckCompilerRuns));
  end;
  if CompareFpcVersions(Identity.Compiler.Version, MinimumFpcVersion) < 0 then
    Exit(MakeCapabilityReport(tciBuild, tchIncompatible,
      Format(StartCenterMessageIncompatibleFormat,
      [Identity.Compiler.Version, MinimumFpcVersion]),
      Format(StartCenterHintUpgradeCompilerFormat, [MinimumFpcVersion])));
  if not (SameText(Identity.Compiler.TargetCpu, HostTargetCpu) and
    SameText(Identity.Compiler.TargetOs, HostTargetOs)) then
    Exit(MakeCapabilityReport(tciBuild, tchUnsupportedOnTarget,
      Format(StartCenterMessageForeignTargetFormat,
      [Identity.Compiler.TargetCpu, Identity.Compiler.TargetOs,
      HostTargetCpu, HostTargetOs]), StartCenterHintForeignTarget));
  if BindingStale then
    Exit(MakeCapabilityReport(tciBuild, tchDegraded,
      Format(StartCenterMessageStaleBindingFormat,
      [GetBoundToolchainId, Identity.Id]), StartCenterHintStaleBinding));
  Result := MakeCapabilityReport(tciBuild, tchReady,
    Format(StartCenterMessageBuildReadyFormat, [Identity.Compiler.Version,
    Identity.Compiler.TargetCpu, Identity.Compiler.TargetOs]), '');
end;

function TTyStartCenterModel.RunReport: TTyCapabilityReport;
var
  Build: TTyCapabilityReport;
begin
  Build := BuildReport;
  if Build.Health = tchReady then
    Exit(MakeCapabilityReport(tciRun, tchReady, StartCenterMessageRunReady,
      ''));
  Result := MakeCapabilityReport(tciRun, Build.Health,
    StartCenterMessageRunNeedsBuildPrefix + Build.Reason, Build.RepairHint);
end;

function TTyStartCenterModel.CapabilityReportFor(
  ACapability: TTyCapabilityId): TTyCapabilityReport;
begin
  case ACapability of
    tciEditPascal: Result := MakeCapabilityReport(tciEditPascal, tchReady,
      StartCenterMessageEditAlwaysAvailable, '');
    tciBuild: Result := BuildReport;
  else
    Result := RunReport;
  end;
end;

function TTyStartCenterModel.EntryDetail(
  AEntry: TTyStartCenterEntry): string;
begin
  case AEntry of
    tseOpenPascalFile: Result := StartCenterDetailOpenPascalFile;
    tseToolchainHealth:
      case FDiscovery.Phase of
        tdpIdle: Result := StartCenterDetailDiscoveryIdle;
        tdpRunning: Result := StartCenterDetailDiscoveryRunning;
      else
        Result := Format(StartCenterDetailRegisteredFormat,
          [FRegistry.Count]);
      end;
    tseEnterWorkbench: Result := StartCenterDetailEnterWorkbench;
    tseRecentWorkspaces:
      if FRecentCount = 0 then
        Result := StartCenterDetailNoRecentWorkspaces
      else
        Result := Format(StartCenterDetailRecentWorkspacesFormat,
          [FRecentCount, FRecentNewest]);
    tseOpenFolder: Result := StartCenterDetailOpenFolder;
    tseCreateFromTemplate: Result := StartCenterDetailCreateFromTemplate;
    tseCreateTyControlsProject: Result :=
      StartCenterDetailCreateTyControlsProject;
  else
    if FRecoveryCount = 0 then
      Result := StartCenterDetailNoRecoverySessions
    else
      Result := Format(StartCenterDetailRecoverySessionsFormat,
        [FRecoveryCount]);
  end;
end;

procedure TTyStartCenterModel.SetRecentFiles(ACount: Integer;
  const ANewest: string);
begin
  FRecentCount := ACount;
  FRecentNewest := ANewest;
  Inc(FRevision);
end;

procedure TTyStartCenterModel.SetRecoveryCount(ACount: Integer);
begin
  FRecoveryCount := ACount;
  Inc(FRevision);
end;

procedure TTyStartCenterModel.Render(AView: TTyStartCenterView);
var
  Entry: TTyStartCenterEntry;
  I: Integer;
  Identity: TFpcToolchainIdentity;
  LazBuildState: TTyDiscoveryTargetState;
  Row: string;
begin
  AView.BeginRefresh;
  AView.AppendHeading(StartCenterHeadingTitle);
  for Entry := Low(TTyStartCenterEntry) to High(TTyStartCenterEntry) do
    AView.AppendDetail(StartCenterEntryName(Entry) + ' - ' +
      EntryDetail(Entry));
  AView.AppendHeading(StartCenterHeadingCapabilities);
  AView.AppendCapability(CapabilityReportFor(tciEditPascal));
  AView.AppendCapability(CapabilityReportFor(tciBuild));
  AView.AppendCapability(CapabilityReportFor(tciRun));
  AView.AppendHeading(StartCenterHeadingToolchains);
  if FRegistry.Count = 0 then
    AView.AppendDetail(StartCenterDetailNoToolchain)
  else
    for I := 0 to FRegistry.Count - 1 do
    begin
      Identity := FRegistry[I];
      Row := Format(StartCenterDetailIdentityFormat, [Identity.Id,
        Identity.Compiler.Version, Identity.Compiler.TargetCpu,
        Identity.Compiler.TargetOs, ToolchainOriginName(Identity.Origin)]);
      if Identity.Id = GetBoundToolchainId then
        Row := Row + StartCenterDetailBoundMarker;
      AView.AppendDetail(Row);
    end;
  LazBuildState := FDiscovery.State(tdtLazBuild);
  if LazBuildState.Version <> '' then
    AView.AppendDetail(Format(StartCenterDetailLazBuildFormat,
      [LazBuildState.Version]))
  else
    AView.AppendDetail(Format(StartCenterDetailLazBuildMissingFormat,
      [LazBuildState.Failure]));
  AView.EndRefresh;
end;

end.
