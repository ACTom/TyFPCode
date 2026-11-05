unit tyfpcode.ui.tasksview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.term.task,
  tyfpcode.term.tools, tyfpcode.term.history, tyfpcode.term.variables;

const
  TasksHeadingFormat = 'Tasks - %d runs (%d active)';
  TasksHeadingEmpty = 'Tasks - no task has run.';
  TasksStateRunning = 'running';
  TasksStateIdle = 'idle';
  TasksStateReady = 'ready';
  TasksStateDegraded = 'degraded';
  TasksExitFormat = 'exit %d';
  TasksExitDegradedFormat = 'exit %d degraded';
  TasksRowFormat = '%s [%s] (%s) - %s, last %s, %s';
  TasksTrustTrusted = 'trusted';
  TasksTrustUntrusted = 'untrusted';
  TasksDepsNone = 'no dependencies';
  TasksDepsFormat = 'depends on %s';
  TasksLastNone = 'no last result';
  TasksLastExitFormat = 'last exit %d';
  TasksLastCancelled = 'last cancelled';
  TasksLastRefused = 'last refused';
  TasksHistoryHeadingFormat = 'History - %d recorded runs';
  TasksHistoryHeadingEmpty = 'History - no recorded runs.';
  TasksHistoryRowFormat = '%s - %s, exit %d, %s';
  TasksHistoryPlanFormat = 'plan %s';
  TasksHistoryPlanNone = 'plan none';
  TasksHistoryCompleted = 'completed';
  TasksHistoryFailed = 'failed';
  TasksHistoryCancelled = 'cancelled';
  TasksHistoryRefused = 'refused';
  TasksOutputHeadingFormat = 'Output - %s (%d lines)';
  TasksOutputEmptyFormat = 'Output - %s has no output lines.';
  TasksTrustHeadingFormat = 'Trust - %s is %s.';
  TasksTrustUserOrigin = 'user origin never prompts';
  TasksTrustAutoGrant = 'auto-run grant trusts';
  TasksTrustAllowedShared = 'allowed shared task';
  TasksTrustPromptShared = 'shared task still prompts';
  TasksPreviewHeadingFormat = 'Preview - %s.';
  TasksPreviewExecutableFormat = 'executable %s';
  TasksPreviewArgumentsFormat = 'arguments %s';
  TasksPreviewArgumentsNone = 'arguments none';
  TasksPreviewDirectoryFormat = 'directory %s';
  TasksPreviewSecretsFormat = 'secrets %s';
  TasksPreviewSecretsNone = 'secrets none';
  TasksPreviewEnvironmentFormat = 'environment %s';
  TasksPreviewEnvironmentNone = 'environment none';
  TasksPreviewTargetFormat = 'target %s';
  TasksPreviewTargetNone = 'target none';
  TasksPreviewProvenanceFormat = 'provenance %s';
  TasksPreviewProvenanceNone = 'provenance none';
  TasksPreviewValuesFormat = 'values exe=%s dir=%s args=%s env=%s';
  TasksPreviewValuesNone = 'none';
  TasksPreviewValuesHidden = '<hidden>';
  TasksDefinitionHeadingFormat = 'Definition - %s.';
  TasksDefinitionExecutableFormat = 'declared executable %s';
  TasksDefinitionShellFormat = 'declared shell %s';
  TasksDefinitionCommandFormat = 'declared command %s';
  TasksDefinitionArgumentsFormat = 'declared arguments %s';
  TasksDefinitionArgumentsNone = 'declared arguments none';
  TasksDefinitionDirectoryFormat = 'declared directory %s';
  TasksDefinitionMatchersFormat = 'declared matchers %s';
  TasksDefinitionMatchersNone = 'declared matchers none';
  TasksDefinitionReadinessFormat = 'declared readiness %s';
  TasksDefinitionReadinessNone = 'declared readiness none';
  TasksDefinitionInputsFormat = 'declared inputs %s';
  TasksDefinitionInputsNone = 'declared inputs none';
  TasksDefinitionTerminalPty = 'declared terminal pty';
  TasksDefinitionTerminalPipe = 'declared terminal pipe';
  TasksDefinitionAutoRunGranted = 'declared auto-run granted';
  TasksDefinitionAutoRunNone = 'declared auto-run none';
  TasksDefinitionOnOpenRequested = 'declared on-open requested';
  TasksDefinitionOnOpenNone = 'declared on-open none';
  TasksDefinitionOnSaveRequested = 'declared on-save requested';
  TasksDefinitionOnSaveNone = 'declared on-save none';
  TasksDefinitionOnSaveDebounceFormat = 'declared on-save debounce %s';
  TasksDefinitionOnSaveDebounceNone = 'declared on-save debounce none';
  TasksDefinitionOnSaveReentrySkip = 'declared on-save reentry skip';
  TasksDefinitionOnSaveReentryQueue = 'declared on-save reentry queue';
  TasksDefinitionOnSaveReentryRestart = 'declared on-save reentry restart';
  TasksDefinitionOnSaveConcurrencyFormat = 'declared on-save max-parallel %d';
  TasksDefinitionOnSaveDurationFormat = 'declared on-save max-duration %s';
  TasksDefinitionOnSaveDurationNone = 'declared on-save max-duration none';
  TasksDefinitionOnSaveCancelRunning = 'declared on-save cancel-running';
  TasksDefinitionOnSaveKeepRunning = 'declared on-save keep-running';
  TasksDefinitionEnvironmentFormat = 'declared environment %s';
  TasksDefinitionEnvironmentNone = 'declared environment none';
  TasksDefinitionTargetFormat = 'declared target %s';
  TasksDefinitionTargetNone = 'declared target none';
  TasksDefinitionDependsFormat = 'declared depends %s';
  TasksDefinitionDependsNone = 'declared depends none';
  TasksDefinitionProvenanceFormat = 'declared provenance %s';
  TasksDefinitionDescriptionFormat = 'declared description %s';
  TasksDefinitionDescriptionNone = 'declared description none';
  TasksDefinitionContextFormat = 'declared context %s';
  TasksDefinitionContextNone = 'declared context none';
  TasksDefinitionTypeProcess = 'declared type process';
  TasksDefinitionTypeShell = 'declared type shell';
  TasksDefinitionTypeContributed = 'declared type contributed';
  TasksDefinitionDependencyOrderFormat = 'declared dependency-order %s';
  TasksDefinitionDependencyOrderNone = 'declared dependency-order none';
  TasksDefinitionPresentationFormat = 'declared presentation %s';
  TasksDefinitionPresentationNone = 'declared presentation none';
  TasksDefinitionCancellationFormat = 'declared cancellation %s';
  TasksDefinitionCancellationNone = 'declared cancellation none';
  TasksDefinitionRestartFormat = 'declared restart %s';
  TasksDefinitionRestartNone = 'declared restart none';
  TasksDefinitionResourcesFormat = 'declared resources %s';
  TasksDefinitionResourcesNone = 'declared resources none';
  TasksDefinitionGroupFormat = 'declared group %s';
  TasksDefinitionGroupNone = 'declared group none';
  TasksDefinitionDefaultGroupFormat = 'declared default in group %s';
  TasksDefinitionDefaultGroupNone = 'declared no default role';
  TasksDefinitionBackgroundBackground = 'declared background background';
  TasksDefinitionBackgroundForeground = 'declared background foreground';
  TasksDefinitionLabelFormat = 'declared label %s';
  TasksDefinitionLabelNone = 'declared label none';
  TasksDefinitionIdFormat = 'declared id %s';
  TasksDefinitionIdNone = 'declared id none';
  TasksDefinitionCloseFormat = 'declared close %s';
  TasksDefinitionCloseNone = 'declared close none';
  TasksDefinitionDetachedAllowed = 'declared detached allowed';
  TasksDefinitionDetachedOwned = 'declared detached owned';
  TasksHooksHeading = 'Hooks - declared domain hooks.';
  TasksHooksBuildPreFormat = 'declared build pre-hook %s';
  TasksHooksBuildPreNone = 'declared build pre-hook none';
  TasksHooksBuildPostFormat = 'declared build post-hook %s';
  TasksHooksBuildPostNone = 'declared build post-hook none';
  TasksHooksLaunchPreFormat = 'declared launch pre-hook %s';
  TasksHooksLaunchPreNone = 'declared launch pre-hook none';
  TasksHooksLaunchPostFormat = 'declared launch post-hook %s';
  TasksHooksLaunchPostNone = 'declared launch post-hook none';
  TasksHooksDeployPreFormat = 'declared deploy pre-hook %s';
  TasksHooksDeployPreNone = 'declared deploy pre-hook none';
  TasksHooksDeployPostFormat = 'declared deploy post-hook %s';
  TasksHooksDeployPostNone = 'declared deploy post-hook none';
  TasksHooksDebugPostFormat = 'declared debug post-hook %s';
  TasksHooksDebugPostNone = 'declared debug post-hook none';
  TasksToolsHeading = 'Tools - declared external tools.';
  TasksToolsToolFormat = 'declared external-tool %s';
  TasksToolsTitleSuffixFormat = ' title %s';
  TasksToolsIconSuffixFormat = ' icon %s';
  TasksToolsOriginSuffixFormat = ' origin %s';
  TasksToolsContextSuffixFormat = ' context %s';
  TasksToolsInputSuffixFormat = ' input %s';
  TasksToolsOutputSuffixFormat = ' output %s';
  TasksToolsPresentationSuffixFormat = ' presentation %s';
  TasksToolsPlacementSuffixFormat = ' placement %s';
  TasksToolsTrustSuffixFormat = ' trust %s';
  TasksToolsNone = 'declared external-tool none';
  TasksGroupHeadingFormat = 'Group - %s (%d tasks)';
  TasksGroupEmptyFormat = 'Group - %s has no tasks.';
  TasksGroupMemberDefaultSuffix = ' (default)';
  TasksGroupsHeadingFormat = 'Groups - %d declared groups.';
  TasksGroupsRowFormat = '%s (%d tasks)';
  TasksGroupsEmpty = 'Groups - no declared groups.';

type
  ITyTasksSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyTasksView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyTasksSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyTasksSurface);
    procedure Emit(const AText: string);
    function ProvenanceText(const ATask: TTyTask): string;
    function StateText(ARun: TTyTaskRun): string;
    function TrustText(ATrusted: Boolean): string;
    function ActiveCount(const ARuns: array of TTyTaskRun): Integer;
    function LastResultText(AFound: Boolean;
      const AEntry: TTyTaskHistoryEntry): string;
    function DependsText(const ATask: TTyTask): string;
    function DefaultTrusted(const ATask: TTyTask): Boolean;
    function HistoryOutcomeText(AOutcome: TTyTaskOutcome): string;
    function HistoryPlanText(
      const AEntry: TTyTaskHistoryEntry): string;
    function TrustAuthorityText(const ATask: TTyTask;
      ATrusted: Boolean): string;
    function PreviewArgumentsText(
      const APreview: TTyTaskPreview): string;
    function PreviewSecretsText(
      const APreview: TTyTaskPreview): string;
    function PreviewEnvironmentText(
      const APreview: TTyTaskPreview): string;
    function PreviewTargetText(
      const APreview: TTyTaskPreview): string;
    function PreviewProvenanceText(
      const APreview: TTyTaskPreview): string;
    function PreviewValuesText(
      const APreview: TTyTaskPreview): string;
    function DefinitionIdentityText(const ATask: TTyTask): string;
    function DefinitionArgumentsText(const ATask: TTyTask): string;
    function DefinitionMatchersText(const ATask: TTyTask): string;
    function DefinitionReadinessText(const ATask: TTyTask): string;
    function DefinitionInputsText(const ATask: TTyTask): string;
    function DefinitionTerminalText(const ATask: TTyTask): string;
    function DefinitionAutoRunText(const ATask: TTyTask): string;
    function DefinitionOnOpenText(const ATask: TTyTask): string;
    function DefinitionOnSaveText(const ATask: TTyTask): string;
    function DefinitionOnSaveDebounceText(const ATask: TTyTask): string;
    function DefinitionOnSaveReentryText(const ATask: TTyTask): string;
    function DefinitionOnSaveConcurrencyText(const ATask: TTyTask): string;
    function DefinitionOnSaveDurationText(const ATask: TTyTask): string;
    function DefinitionOnSaveCancellationText(const ATask: TTyTask): string;
    function DefinitionEnvironmentText(const ATask: TTyTask): string;
    function DefinitionTargetText(const ATask: TTyTask): string;
    function DefinitionDependsText(const ATask: TTyTask): string;
    function DefinitionProvenanceText(const ATask: TTyTask): string;
    function DefinitionDescriptionText(const ATask: TTyTask): string;
    function DefinitionContextText(const ATask: TTyTask): string;
    function DefinitionTypeText(const ATask: TTyTask): string;
    function DefinitionDependencyOrderText(const ATask: TTyTask): string;
    function DefinitionPresentationText(const ATask: TTyTask): string;
    function DefinitionCancellationText(const ATask: TTyTask): string;
    function DefinitionRestartText(const ATask: TTyTask): string;
    function DefinitionResourcesText(const ATask: TTyTask): string;
    function DefinitionGroupText(const ATask: TTyTask): string;
    function DefinitionDefaultGroupText(const ATask: TTyTask): string;
    function DefinitionBackgroundText(const ATask: TTyTask): string;
    function DefinitionLabelText(const ATask: TTyTask): string;
    function DefinitionIdText(const ATask: TTyTask): string;
    function DefinitionCloseText(const ATask: TTyTask): string;
    function DefinitionDetachedText(const ATask: TTyTask): string;
    function HooksSlotText(const AName, AFormat, ANone: string): string;
    function ToolsRowText(const AName: string): string;
    function ToolsTitleSuffix(const ATool: TTyExternalTool): string;
    function ToolsIconSuffix(const ATool: TTyExternalTool): string;
    function ToolsOriginSuffix(const ATool: TTyExternalTool): string;
    function ToolsContextSuffix(const ATool: TTyExternalTool): string;
    function ToolsInputSuffix(const ATool: TTyExternalTool): string;
    function ToolsOutputSuffix(const ATool: TTyExternalTool): string;
    function ToolsPresentationSuffix(const ATool: TTyExternalTool): string;
    function ToolsPlacementSuffix(const ATool: TTyExternalTool): string;
    function ToolsTrustSuffix(const ATool: TTyExternalTool): string;
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyTasksSurface); overload;
    destructor Destroy; override;
    procedure Render(const ARuns: array of TTyTaskRun); overload;
    procedure Render(const ARuns: array of TTyTaskRun;
      const ATrusted: array of Boolean); overload;
    procedure Render(const ARuns: array of TTyTaskRun;
      const ATrusted: array of Boolean; const ALastFound: array of Boolean;
      const ALast: array of TTyTaskHistoryEntry); overload;
    procedure RenderHistory(
      const AEntries: array of TTyTaskHistoryEntry);
    procedure RenderOutput(const AName: string;
      const ALines: array of string);
    procedure RenderTrust(const ATask: TTyTask; ATrusted: Boolean);
    procedure RenderPreview(const APreview: TTyTaskPreview);
    procedure RenderDefinition(const ATask: TTyTask);
    procedure RenderHooks(const ABuild: TTyBuildHooks;
      const ALaunch: TTyLaunchHooks; const ADeploy: TTyDeployHooks;
      const ADebug: TTyDebugHooks);
    procedure RenderTools(const ATools: TTyExternalToolArray);
    procedure RenderGroup(const AGroup: string;
      const ATasks: array of TTyTask);
    procedure RenderGroups(const AGroups: array of string;
      const ACounts: array of Integer);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoTasksSurface = class(TInterfacedObject, ITyTasksSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoTasksSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoTasksSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoTasksSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoTasksSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoTasksSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyTasksView.Create(AMemo: TTyMemo);
var
  Surface: ITyTasksSurface;
begin
  inherited Create;
  Surface := TTyMemoTasksSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyTasksView.Create(const ASurface: ITyTasksSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyTasksView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyTasksView.AttachSurface(const ASurface: ITyTasksSurface);
begin
  FSurface := ASurface;
end;

function TTyTasksView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyTasksView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 8);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

function TTyTasksView.ProvenanceText(const ATask: TTyTask): string;
begin
  Result := TaskOriginName(ATask.Origin);
  if ATask.Group <> '' then
    Result := Result + '/' + ATask.Group;
end;

function TTyTasksView.StateText(ARun: TTyTaskRun): string;
begin
  if ARun.Running then
  begin
    if ARun.Readiness = rsReady then
      Exit(TasksStateRunning + ' ' + TasksStateReady);
    if ARun.Readiness = rsDegraded then
      Exit(TasksStateRunning + ' ' + TasksStateDegraded);
    Exit(TasksStateRunning);
  end;
  if ARun.ExitObserved then
  begin
    if ARun.Readiness = rsDegraded then
      Exit(Format(TasksExitDegradedFormat, [ARun.ExitCode]));
    Exit(Format(TasksExitFormat, [ARun.ExitCode]));
  end;
  Result := TasksStateIdle;
end;

function TTyTasksView.TrustText(ATrusted: Boolean): string;
begin
  if ATrusted then
    Result := TasksTrustTrusted
  else
    Result := TasksTrustUntrusted;
end;

function TTyTasksView.ActiveCount(const ARuns: array of TTyTaskRun): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(ARuns) do
    if ARuns[Index].Running then
      Inc(Result);
end;

function TTyTasksView.DependsText(const ATask: TTyTask): string;
var
  Index: Integer;
begin
  if Length(ATask.DependsOn) = 0 then
    Exit(TasksDepsNone);
  Result := ATask.DependsOn[0];
  for Index := 1 to High(ATask.DependsOn) do
    Result := Result + ', ' + ATask.DependsOn[Index];
  Result := Format(TasksDepsFormat, [Result]);
end;

function TTyTasksView.DefaultTrusted(const ATask: TTyTask): Boolean;
begin
  if ATask.Origin = ttoUser then
    Exit(True);
  Result := ATask.AutoRun;
end;

function TTyTasksView.LastResultText(AFound: Boolean;
  const AEntry: TTyTaskHistoryEntry): string;
begin
  if not AFound then
    Exit(TasksLastNone);
  if AEntry.Outcome = ttoCancelled then
    Exit(TasksLastCancelled);
  if AEntry.Outcome = ttoRefused then
    Exit(TasksLastRefused);
  Result := Format(TasksLastExitFormat, [AEntry.ExitCode]);
end;

function TTyTasksView.HistoryOutcomeText(AOutcome: TTyTaskOutcome): string;
begin
  if AOutcome = ttoFailed then
    Exit(TasksHistoryFailed);
  if AOutcome = ttoCancelled then
    Exit(TasksHistoryCancelled);
  if AOutcome = ttoRefused then
    Exit(TasksHistoryRefused);
  Result := TasksHistoryCompleted;
end;

function TTyTasksView.HistoryPlanText(
  const AEntry: TTyTaskHistoryEntry): string;
var
  Index: Integer;
  Names: string;
begin
  if Length(AEntry.PlanNames) = 0 then
    Exit(TasksHistoryPlanNone);
  Names := AEntry.PlanNames[0];
  for Index := 1 to High(AEntry.PlanNames) do
    Names := Names + ', ' + AEntry.PlanNames[Index];
  Result := Format(TasksHistoryPlanFormat, [Names]);
end;

function TTyTasksView.TrustAuthorityText(const ATask: TTyTask;
  ATrusted: Boolean): string;
begin
  if ATask.Origin = ttoUser then
    Exit(TasksTrustUserOrigin);
  if ATask.AutoRun then
    Exit(TasksTrustAutoGrant);
  if ATrusted then
    Exit(TasksTrustAllowedShared);
  Result := TasksTrustPromptShared;
end;

function TTyTasksView.PreviewArgumentsText(
  const APreview: TTyTaskPreview): string;
begin
  if APreview.ArgumentsText = '' then
    Exit(TasksPreviewArgumentsNone);
  Result := Format(TasksPreviewArgumentsFormat, [APreview.ArgumentsText]);
end;

function TTyTasksView.PreviewSecretsText(
  const APreview: TTyTaskPreview): string;
begin
  if APreview.HiddenSecrets = '' then
    Exit(TasksPreviewSecretsNone);
  Result := Format(TasksPreviewSecretsFormat, [APreview.HiddenSecrets]);
end;

function TTyTasksView.PreviewEnvironmentText(
  const APreview: TTyTaskPreview): string;
var
  Index: Integer;
  Names: string;
begin
  if Length(APreview.Resolved.Environment) = 0 then
    Exit(TasksPreviewEnvironmentNone);
  Names := APreview.Resolved.Environment[0].Name;
  for Index := 1 to High(APreview.Resolved.Environment) do
    Names := Names + ', ' + APreview.Resolved.Environment[Index].Name;
  Result := Format(TasksPreviewEnvironmentFormat, [Names]);
end;

function TTyTasksView.PreviewTargetText(
  const APreview: TTyTaskPreview): string;
begin
  if APreview.Resolved.TargetId = '' then
    Exit(TasksPreviewTargetNone);
  Result := Format(TasksPreviewTargetFormat,
    [APreview.Resolved.TargetId]);
end;

function TTyTasksView.PreviewProvenanceText(
  const APreview: TTyTaskPreview): string;
begin
  if APreview.Provenance = '' then
    Exit(TasksPreviewProvenanceNone);
  Result := Format(TasksPreviewProvenanceFormat, [APreview.Provenance]);
end;

function TTyTasksView.PreviewValuesText(
  const APreview: TTyTaskPreview): string;
var
  ArgsText: string;
  Entry: string;
  EnvText: string;
  Index: Integer;
begin
  if Length(APreview.Resolved.Arguments) = 0 then
    ArgsText := TasksPreviewValuesNone
  else
  begin
    ArgsText := APreview.Resolved.Arguments[0];
    for Index := 1 to High(APreview.Resolved.Arguments) do
      ArgsText := ArgsText + ' ' + APreview.Resolved.Arguments[Index];
  end;
  EnvText := '';
  for Index := 0 to High(APreview.Resolved.Environment) do
  begin
    if APreview.Resolved.Environment[Index].Secret then
      Entry := APreview.Resolved.Environment[Index].Name + '=' +
        TasksPreviewValuesHidden
    else
      Entry := APreview.Resolved.Environment[Index].Name + '=' +
        APreview.Resolved.Environment[Index].Value;
    if EnvText <> '' then
      EnvText := EnvText + ', ';
    EnvText := EnvText + Entry;
  end;
  if EnvText = '' then
    EnvText := TasksPreviewValuesNone;
  Result := Format(TasksPreviewValuesFormat,
    [APreview.Resolved.Executable, APreview.Resolved.WorkingDirectory,
    ArgsText, EnvText]);
end;

procedure TTyTasksView.Render(const ARuns: array of TTyTaskRun);
var
  Index: Integer;
  Trusted: array of Boolean;
begin
  SetLength(Trusted, Length(ARuns));
  for Index := 0 to High(ARuns) do
    Trusted[Index] := DefaultTrusted(ARuns[Index].Task);
  Render(ARuns, Trusted);
end;

procedure TTyTasksView.Render(const ARuns: array of TTyTaskRun;
  const ATrusted: array of Boolean);
var
  Found: array of Boolean;
  Last: array of TTyTaskHistoryEntry;
begin
  SetLength(Found, Length(ARuns));
  SetLength(Last, Length(ARuns));
  Render(ARuns, ATrusted, Found, Last);
end;

procedure TTyTasksView.Render(const ARuns: array of TTyTaskRun;
  const ATrusted: array of Boolean; const ALastFound: array of Boolean;
  const ALast: array of TTyTaskHistoryEntry);
var
  Entry: TTyTaskHistoryEntry;
  Flag: Boolean;
  Found: Boolean;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(ARuns) = 0 then
    begin
      Emit(TasksHeadingEmpty);
      Exit;
    end;
    Emit(Format(TasksHeadingFormat, [Length(ARuns), ActiveCount(ARuns)]));
    for Index := 0 to High(ARuns) do
    begin
      if Index <= High(ATrusted) then
        Flag := ATrusted[Index]
      else
        Flag := DefaultTrusted(ARuns[Index].Task);
      if Index <= High(ALastFound) then
        Found := ALastFound[Index]
      else
        Found := False;
      if Index <= High(ALast) then
        Entry := ALast[Index]
      else
        Entry := Default(TTyTaskHistoryEntry);
      Emit(Format(TasksRowFormat, [ARuns[Index].Task.Name,
        ProvenanceText(ARuns[Index].Task), TrustText(Flag),
        StateText(ARuns[Index]), LastResultText(Found, Entry),
        DependsText(ARuns[Index].Task)]));
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTasksView.RenderHistory(
  const AEntries: array of TTyTaskHistoryEntry);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(AEntries) = 0 then
    begin
      Emit(TasksHistoryHeadingEmpty);
      Exit;
    end;
    Emit(Format(TasksHistoryHeadingFormat, [Length(AEntries)]));
    for Index := 0 to High(AEntries) do
      Emit(Format(TasksHistoryRowFormat, [AEntries[Index].TaskName,
        HistoryOutcomeText(AEntries[Index].Outcome),
        AEntries[Index].ExitCode, HistoryPlanText(AEntries[Index])]));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTasksView.RenderOutput(const AName: string;
  const ALines: array of string);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(ALines) = 0 then
    begin
      Emit(Format(TasksOutputEmptyFormat, [AName]));
      Exit;
    end;
    Emit(Format(TasksOutputHeadingFormat, [AName, Length(ALines)]));
    for Index := 0 to High(ALines) do
      Emit(ALines[Index]);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTasksView.RenderTrust(const ATask: TTyTask;
  ATrusted: Boolean);
var
  Verdict: string;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Verdict := TrustText(ATrusted);
    Emit(Format(TasksTrustHeadingFormat, [ATask.Name, Verdict]));
    Emit(TrustAuthorityText(ATask, ATrusted));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTasksView.RenderPreview(const APreview: TTyTaskPreview);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(Format(TasksPreviewHeadingFormat, [APreview.TaskName]));
    Emit(Format(TasksPreviewExecutableFormat, [APreview.Executable]));
    Emit(PreviewArgumentsText(APreview));
    Emit(Format(TasksPreviewDirectoryFormat,
      [APreview.WorkingDirectory]));
    Emit(PreviewSecretsText(APreview));
    Emit(PreviewEnvironmentText(APreview));
    Emit(PreviewTargetText(APreview));
    Emit(PreviewProvenanceText(APreview));
    Emit(PreviewValuesText(APreview));
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyTasksView.DefinitionIdentityText(
  const ATask: TTyTask): string;
begin
  if ATask.Executable <> '' then
    Exit(Format(TasksDefinitionExecutableFormat, [ATask.Executable]));
  if ATask.ShellLine <> '' then
    Exit(Format(TasksDefinitionShellFormat, [ATask.ShellLine]));
  Result := Format(TasksDefinitionCommandFormat, [ATask.Command]);
end;

function TTyTasksView.DefinitionArgumentsText(
  const ATask: TTyTask): string;
var
  Index: Integer;
  Joined: string;
begin
  if Length(ATask.Arguments) = 0 then
    Exit(TasksDefinitionArgumentsNone);
  Joined := ATask.Arguments[0];
  for Index := 1 to High(ATask.Arguments) do
    Joined := Joined + ', ' + ATask.Arguments[Index];
  Result := Format(TasksDefinitionArgumentsFormat, [Joined]);
end;

function TTyTasksView.DefinitionMatchersText(
  const ATask: TTyTask): string;
var
  Index: Integer;
  Joined: string;
begin
  if Length(ATask.Matchers) = 0 then
    Exit(TasksDefinitionMatchersNone);
  Joined := ATask.Matchers[0].Name;
  for Index := 1 to High(ATask.Matchers) do
    Joined := Joined + ', ' + ATask.Matchers[Index].Name;
  Result := Format(TasksDefinitionMatchersFormat, [Joined]);
end;

function TTyTasksView.DefinitionReadinessText(
  const ATask: TTyTask): string;
var
  PatternText: string;
  PortText: string;
  TimeoutText: string;
begin
  if (ATask.Readiness.Pattern = '') and
    (ATask.Readiness.TimeoutMs = 0) and
    (ATask.Readiness.Port = 0) then
    Exit(TasksDefinitionReadinessNone);
  if ATask.Readiness.Pattern = '' then
    PatternText := 'none'
  else
    PatternText := ATask.Readiness.Pattern;
  if ATask.Readiness.TimeoutMs = 0 then
    TimeoutText := 'none'
  else
    TimeoutText := IntToStr(ATask.Readiness.TimeoutMs) + ' ms';
  if ATask.Readiness.Port = 0 then
    PortText := 'none'
  else
    PortText := IntToStr(ATask.Readiness.Port);
  Result := Format(TasksDefinitionReadinessFormat,
    ['pattern ' + PatternText + ', timeout ' + TimeoutText +
      ', port ' + PortText]);
end;

function TTyTasksView.DefinitionInputsText(
  const ATask: TTyTask): string;
var
  Index: Integer;
  Joined: string;
begin
  if Length(ATask.Inputs) = 0 then
    Exit(TasksDefinitionInputsNone);
  Joined := ATask.Inputs[0].Name;
  for Index := 1 to High(ATask.Inputs) do
    Joined := Joined + ', ' + ATask.Inputs[Index].Name;
  Result := Format(TasksDefinitionInputsFormat, [Joined]);
end;

function TTyTasksView.DefinitionTerminalText(
  const ATask: TTyTask): string;
begin
  if ATask.RequiresPty then
    Exit(TasksDefinitionTerminalPty);
  Result := TasksDefinitionTerminalPipe;
end;

function TTyTasksView.DefinitionAutoRunText(
  const ATask: TTyTask): string;
begin
  if ATask.AutoRun then
    Exit(TasksDefinitionAutoRunGranted);
  Result := TasksDefinitionAutoRunNone;
end;

function TTyTasksView.DefinitionOnOpenText(
  const ATask: TTyTask): string;
begin
  if ATask.OnOpen then
    Exit(TasksDefinitionOnOpenRequested);
  Result := TasksDefinitionOnOpenNone;
end;

function TTyTasksView.DefinitionOnSaveText(
  const ATask: TTyTask): string;
begin
  if ATask.OnSave then
    Exit(TasksDefinitionOnSaveRequested);
  Result := TasksDefinitionOnSaveNone;
end;

function TTyTasksView.DefinitionOnSaveDebounceText(
  const ATask: TTyTask): string;
begin
  if ATask.OnSaveBehavior.DebounceMs = 0 then
    Exit(TasksDefinitionOnSaveDebounceNone);
  Result := Format(TasksDefinitionOnSaveDebounceFormat,
    [IntToStr(ATask.OnSaveBehavior.DebounceMs) + ' ms']);
end;

function TTyTasksView.DefinitionOnSaveReentryText(
  const ATask: TTyTask): string;
begin
  if ATask.OnSaveBehavior.Reentry = torQueue then
    Exit(TasksDefinitionOnSaveReentryQueue);
  if ATask.OnSaveBehavior.Reentry = torRestart then
    Exit(TasksDefinitionOnSaveReentryRestart);
  Result := TasksDefinitionOnSaveReentrySkip;
end;

function TTyTasksView.DefinitionOnSaveConcurrencyText(
  const ATask: TTyTask): string;
begin
  Result := Format(TasksDefinitionOnSaveConcurrencyFormat,
    [ATask.OnSaveBehavior.MaxParallel]);
end;

function TTyTasksView.DefinitionOnSaveDurationText(
  const ATask: TTyTask): string;
begin
  if ATask.OnSaveBehavior.MaxDurationMs = 0 then
    Exit(TasksDefinitionOnSaveDurationNone);
  Result := Format(TasksDefinitionOnSaveDurationFormat,
    [IntToStr(ATask.OnSaveBehavior.MaxDurationMs) + ' ms']);
end;

function TTyTasksView.DefinitionOnSaveCancellationText(
  const ATask: TTyTask): string;
begin
  if ATask.OnSaveBehavior.CancelRunning then
    Exit(TasksDefinitionOnSaveCancelRunning);
  Result := TasksDefinitionOnSaveKeepRunning;
end;

function TTyTasksView.DefinitionEnvironmentText(
  const ATask: TTyTask): string;
var
  Index: Integer;
  Joined: string;
begin
  if Length(ATask.Environment) = 0 then
    Exit(TasksDefinitionEnvironmentNone);
  Joined := ATask.Environment[0].Name;
  for Index := 1 to High(ATask.Environment) do
    Joined := Joined + ', ' + ATask.Environment[Index].Name;
  Result := Format(TasksDefinitionEnvironmentFormat, [Joined]);
end;

function TTyTasksView.DefinitionTargetText(const ATask: TTyTask): string;
begin
  if ATask.TargetId = '' then
    Exit(TasksDefinitionTargetNone);
  Result := Format(TasksDefinitionTargetFormat, [ATask.TargetId]);
end;

function TTyTasksView.DefinitionDependsText(const ATask: TTyTask): string;
var
  Index: Integer;
  Joined: string;
begin
  if Length(ATask.DependsOn) = 0 then
    Exit(TasksDefinitionDependsNone);
  Joined := ATask.DependsOn[0];
  for Index := 1 to High(ATask.DependsOn) do
    Joined := Joined + ', ' + ATask.DependsOn[Index];
  Result := Format(TasksDefinitionDependsFormat, [Joined]);
end;

function TTyTasksView.DefinitionProvenanceText(
  const ATask: TTyTask): string;
begin
  Result := Format(TasksDefinitionProvenanceFormat,
    [ProvenanceText(ATask)]);
end;

function TTyTasksView.DefinitionDescriptionText(
  const ATask: TTyTask): string;
begin
  if ATask.Description = '' then
    Exit(TasksDefinitionDescriptionNone);
  Result := Format(TasksDefinitionDescriptionFormat,
    [ATask.Description]);
end;

function TTyTasksView.DefinitionContextText(
  const ATask: TTyTask): string;
begin
  if ATask.ContextExpression = '' then
    Exit(TasksDefinitionContextNone);
  Result := Format(TasksDefinitionContextFormat,
    [ATask.ContextExpression]);
end;

function TTyTasksView.DefinitionTypeText(
  const ATask: TTyTask): string;
begin
  if ATask.Executable <> '' then
    Exit(TasksDefinitionTypeProcess);
  if ATask.ShellLine <> '' then
    Exit(TasksDefinitionTypeShell);
  Result := TasksDefinitionTypeContributed;
end;

function TTyTasksView.DefinitionDependencyOrderText(
  const ATask: TTyTask): string;
begin
  if ATask.DependencyOrder = '' then
    Exit(TasksDefinitionDependencyOrderNone);
  Result := Format(TasksDefinitionDependencyOrderFormat,
    [ATask.DependencyOrder]);
end;

function TTyTasksView.DefinitionPresentationText(
  const ATask: TTyTask): string;
begin
  if ATask.PresentationPolicy = '' then
    Exit(TasksDefinitionPresentationNone);
  Result := Format(TasksDefinitionPresentationFormat,
    [ATask.PresentationPolicy]);
end;

function TTyTasksView.DefinitionCancellationText(
  const ATask: TTyTask): string;
begin
  if ATask.CancellationPolicy = '' then
    Exit(TasksDefinitionCancellationNone);
  Result := Format(TasksDefinitionCancellationFormat,
    [ATask.CancellationPolicy]);
end;

function TTyTasksView.DefinitionRestartText(
  const ATask: TTyTask): string;
begin
  if ATask.RestartPolicy = '' then
    Exit(TasksDefinitionRestartNone);
  Result := Format(TasksDefinitionRestartFormat,
    [ATask.RestartPolicy]);
end;

function TTyTasksView.DefinitionResourcesText(
  const ATask: TTyTask): string;
var
  Index: Integer;
  Joined: string;
begin
  if Length(ATask.DeclaredResources) = 0 then
    Exit(TasksDefinitionResourcesNone);
  Joined := ATask.DeclaredResources[0];
  for Index := 1 to High(ATask.DeclaredResources) do
    Joined := Joined + ', ' + ATask.DeclaredResources[Index];
  Result := Format(TasksDefinitionResourcesFormat, [Joined]);
end;

function TTyTasksView.DefinitionGroupText(const ATask: TTyTask): string;
begin
  if ATask.Group = '' then
    Exit(TasksDefinitionGroupNone);
  Result := Format(TasksDefinitionGroupFormat, [ATask.Group]);
end;

function TTyTasksView.DefinitionDefaultGroupText(
  const ATask: TTyTask): string;
begin
  if (not ATask.DefaultInGroup) or (ATask.Group = '') then
    Exit(TasksDefinitionDefaultGroupNone);
  Result := Format(TasksDefinitionDefaultGroupFormat, [ATask.Group]);
end;

function TTyTasksView.DefinitionBackgroundText(
  const ATask: TTyTask): string;
begin
  if ATask.Background then
    Exit(TasksDefinitionBackgroundBackground);
  Result := TasksDefinitionBackgroundForeground;
end;

function TTyTasksView.DefinitionLabelText(const ATask: TTyTask): string;
begin
  if ATask.LabelText = '' then
    Exit(TasksDefinitionLabelNone);
  Result := Format(TasksDefinitionLabelFormat, [ATask.LabelText]);
end;

function TTyTasksView.DefinitionIdText(const ATask: TTyTask): string;
begin
  if ATask.Name = '' then
    Exit(TasksDefinitionIdNone);
  Result := Format(TasksDefinitionIdFormat, [ATask.Name]);
end;

function TTyTasksView.DefinitionCloseText(const ATask: TTyTask): string;
begin
  if ATask.ClosePolicy = '' then
    Exit(TasksDefinitionCloseNone);
  Result := Format(TasksDefinitionCloseFormat, [ATask.ClosePolicy]);
end;

function TTyTasksView.DefinitionDetachedText(const ATask: TTyTask): string;
begin
  if ATask.AllowDetached then
    Exit(TasksDefinitionDetachedAllowed);
  Result := TasksDefinitionDetachedOwned;
end;

function TTyTasksView.HooksSlotText(const AName, AFormat,
  ANone: string): string;
begin
  if AName = '' then
    Exit(ANone);
  Result := Format(AFormat, [AName]);
end;

procedure TTyTasksView.RenderHooks(const ABuild: TTyBuildHooks;
  const ALaunch: TTyLaunchHooks; const ADeploy: TTyDeployHooks;
  const ADebug: TTyDebugHooks);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(TasksHooksHeading);
    Emit(HooksSlotText(ABuild.PreBuildTask, TasksHooksBuildPreFormat,
      TasksHooksBuildPreNone));
    Emit(HooksSlotText(ABuild.PostBuildTask, TasksHooksBuildPostFormat,
      TasksHooksBuildPostNone));
    Emit(HooksSlotText(ALaunch.PreLaunchTask, TasksHooksLaunchPreFormat,
      TasksHooksLaunchPreNone));
    Emit(HooksSlotText(ALaunch.PostRunTask, TasksHooksLaunchPostFormat,
      TasksHooksLaunchPostNone));
    Emit(HooksSlotText(ADeploy.PreDeployTask, TasksHooksDeployPreFormat,
      TasksHooksDeployPreNone));
    Emit(HooksSlotText(ADeploy.PostDeployTask, TasksHooksDeployPostFormat,
      TasksHooksDeployPostNone));
    Emit(HooksSlotText(ADebug.PostDebugTask, TasksHooksDebugPostFormat,
      TasksHooksDebugPostNone));
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyTasksView.ToolsRowText(const AName: string): string;
begin
  if AName = '' then
    Exit(TasksToolsNone);
  Result := Format(TasksToolsToolFormat, [AName]);
end;

function TTyTasksView.ToolsTitleSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.Title = '' then
    Exit('');
  Result := Format(TasksToolsTitleSuffixFormat, [ATool.Title]);
end;

function TTyTasksView.ToolsIconSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.Icon = '' then
    Exit('');
  Result := Format(TasksToolsIconSuffixFormat, [ATool.Icon]);
end;

function TTyTasksView.ToolsOriginSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.Origin = ttoUser then
    Exit('');
  Result := Format(TasksToolsOriginSuffixFormat,
    [TaskOriginName(ATool.Origin)]);
end;

function TTyTasksView.ToolsContextSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.ContextExpression = '' then
    Exit('');
  Result := Format(TasksToolsContextSuffixFormat,
    [ATool.ContextExpression]);
end;

function TTyTasksView.ToolsInputSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.InputPolicy = '' then
    Exit('');
  Result := Format(TasksToolsInputSuffixFormat,
    [ATool.InputPolicy]);
end;

function TTyTasksView.ToolsOutputSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.OutputPolicy = '' then
    Exit('');
  Result := Format(TasksToolsOutputSuffixFormat,
    [ATool.OutputPolicy]);
end;

function TTyTasksView.ToolsPresentationSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.PresentationPolicy = '' then
    Exit('');
  Result := Format(TasksToolsPresentationSuffixFormat,
    [ATool.PresentationPolicy]);
end;

function TTyTasksView.ToolsPlacementSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.Placement = '' then
    Exit('');
  Result := Format(TasksToolsPlacementSuffixFormat,
    [ATool.Placement]);
end;

function TTyTasksView.ToolsTrustSuffix(
  const ATool: TTyExternalTool): string;
begin
  if ATool.TrustRequirement = '' then
    Exit('');
  Result := Format(TasksToolsTrustSuffixFormat,
    [ATool.TrustRequirement]);
end;

procedure TTyTasksView.RenderTools(const ATools: TTyExternalToolArray);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(TasksToolsHeading);
    if Length(ATools) = 0 then
      Emit(TasksToolsNone)
    else
      for Index := 0 to High(ATools) do
        Emit(ToolsRowText(ATools[Index].Name) +
          ToolsTitleSuffix(ATools[Index]) +
          ToolsIconSuffix(ATools[Index]) +
          ToolsOriginSuffix(ATools[Index]) +
          ToolsContextSuffix(ATools[Index]) +
          ToolsInputSuffix(ATools[Index]) +
          ToolsOutputSuffix(ATools[Index]) +
          ToolsPresentationSuffix(ATools[Index]) +
          ToolsPlacementSuffix(ATools[Index]) +
          ToolsTrustSuffix(ATools[Index]));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTasksView.RenderDefinition(const ATask: TTyTask);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(Format(TasksDefinitionHeadingFormat, [ATask.Name]));
    Emit(DefinitionIdentityText(ATask));
    Emit(DefinitionArgumentsText(ATask));
    Emit(Format(TasksDefinitionDirectoryFormat,
      [ATask.WorkingDirectory]));
    Emit(DefinitionMatchersText(ATask));
    Emit(DefinitionReadinessText(ATask));
    Emit(DefinitionInputsText(ATask));
    Emit(DefinitionTerminalText(ATask));
    Emit(DefinitionAutoRunText(ATask));
    Emit(DefinitionOnOpenText(ATask));
    Emit(DefinitionOnSaveText(ATask));
    Emit(DefinitionOnSaveDebounceText(ATask));
    Emit(DefinitionOnSaveReentryText(ATask));
    Emit(DefinitionOnSaveConcurrencyText(ATask));
    Emit(DefinitionOnSaveDurationText(ATask));
    Emit(DefinitionOnSaveCancellationText(ATask));
    Emit(DefinitionEnvironmentText(ATask));
    Emit(DefinitionTargetText(ATask));
    Emit(DefinitionDependsText(ATask));
    Emit(DefinitionProvenanceText(ATask));
    Emit(DefinitionDescriptionText(ATask));
    Emit(DefinitionContextText(ATask));
    Emit(DefinitionTypeText(ATask));
    Emit(DefinitionDependencyOrderText(ATask));
    Emit(DefinitionPresentationText(ATask));
    Emit(DefinitionCancellationText(ATask));
    Emit(DefinitionRestartText(ATask));
    Emit(DefinitionResourcesText(ATask));
    Emit(DefinitionGroupText(ATask));
    Emit(DefinitionDefaultGroupText(ATask));
    Emit(DefinitionBackgroundText(ATask));
    Emit(DefinitionLabelText(ATask));
    Emit(DefinitionIdText(ATask));
    Emit(DefinitionCloseText(ATask));
    Emit(DefinitionDetachedText(ATask));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTasksView.RenderGroup(const AGroup: string;
  const ATasks: array of TTyTask);
var
  Index: Integer;
  RowText: string;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(ATasks) = 0 then
    begin
      Emit(Format(TasksGroupEmptyFormat, [AGroup]));
      Exit;
    end;
    Emit(Format(TasksGroupHeadingFormat, [AGroup, Length(ATasks)]));
    for Index := 0 to High(ATasks) do
    begin
      RowText := ATasks[Index].Name;
      if ATasks[Index].DefaultInGroup then
        RowText := RowText + TasksGroupMemberDefaultSuffix;
      Emit(RowText);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTasksView.RenderGroups(const AGroups: array of string;
  const ACounts: array of Integer);
var
  Count: Integer;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(AGroups) = 0 then
    begin
      Emit(TasksGroupsEmpty);
      Exit;
    end;
    Emit(Format(TasksGroupsHeadingFormat, [Length(AGroups)]));
    for Index := 0 to High(AGroups) do
    begin
      if Index <= High(ACounts) then
        Count := ACounts[Index]
      else
        Count := 0;
      Emit(Format(TasksGroupsRowFormat, [AGroups[Index], Count]));
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

end.
