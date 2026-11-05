unit test_terminal_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.controller, tyfpcode.core.process, tyfpcode.term.session,
  tyfpcode.term.task, tyfpcode.term.tools, tyfpcode.term.variables, tyfpcode.term.history, tyfpcode.core.textsurface,
  tyfpcode.build.outputsurface, tyfpcode.ui.terminalview, tyfpcode.ui.tasksview,
  test_controller, test_editor_binding, test_support;

type
  TFakeTerminalSurface = class(TInterfacedObject, ITyTerminalSurface)
  private
    FBeginCount: Integer;
    FEndCount: Integer;
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property BeginCount: Integer read FBeginCount;
    property EndCount: Integer read FEndCount;
    property Rows: TStringList read FRows;
  end;

  TFakeViewProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FOutput: UTF8String;
    FRunning: Boolean;
    FStarted: Integer;
  public
    function ProviderKind: string;
    function IsTerminalEmulator: Boolean;
    function SessionLabel: string;
    function IsRunning: Boolean;
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    function TryStart(const AExecutable: string;
      const AArguments: TProcessArguments;
      const AWorkingDirectory: string; ACols, ARows: Integer;
      ARequirePty: Boolean; out AError: string): Boolean;
    procedure Resize(ACols, ARows: Integer);
    procedure WriteInput(const AData: UTF8String);
    function DrainOutput: UTF8String;
    procedure Stop;
    procedure QueueOutput(const AText: UTF8String);
    property Started: Integer read FStarted;
  end;

  TFakeTasksSurface = class(TInterfacedObject, ITyTasksSurface)
  private
    FBeginCount: Integer;
    FEndCount: Integer;
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property BeginCount: Integer read FBeginCount;
    property EndCount: Integer read FEndCount;
    property Rows: TStringList read FRows;
  end;

  TTerminalViewTests = class(TTestCase)
  private
    function NewView(ASurface: TFakeTerminalSurface;
      out AView: TTyTerminalView): ITyTerminalSurface;
    function NewSession(
      const AProvider: ITyTerminalProvider): TTyTerminalSession;
  published
    procedure RenderSplitsNewlineSeparatedTranscriptIntoRows;
    procedure RenderStripsCarriageReturnsFromEveryRow;
    procedure RenderOfAClosedSessionNamesItsLabel;
    procedure RenderEndsWithThePromptPrefix;
    procedure RenderFromARealSessionTranscript;
    procedure RenderCapsRowsAtTheViewLimit;
    procedure RenderBracketsEveryUpdate;
    procedure RowsAreReadableWithoutASurface;
  end;

  TTasksViewTests = class(TTestCase)
  private
    function DemoTask(const AName: string): TTyTask;
    function StartRun(AFactory: ITyProcessFactory;
      const ATask: TTyTask): TTyTaskRun;
  published
    procedure RenderOfNoRunsSaysSo;
    procedure RenderListsARunningRunByName;
    procedure RenderNamesAnExitedRun;
    procedure RenderNamesReadyAndDegradedRuns;
    procedure RenderBracketsEveryUpdate;
    procedure RowsAreReadableWithoutASurface;
    procedure RenderNamesOriginAndGroupInRow;
    procedure RenderNamesTrustedForUserTask;
    procedure RenderNamesUntrustedForSharedTask;
    procedure RenderNamesExplicitTrustedWhenFlagSet;
    procedure RenderNamesBareOriginWhenGroupEmpty;
    procedure RenderKeepsExitTextWithOriginAndGroup;
    procedure RenderNamesLastExitForExitedRun;
    procedure RenderNamesLastExitBesideRunningState;
    procedure RenderNamesNoLastResultWhenHistoryAbsent;
    procedure RenderNamesLastCancelledWhenHistoryCancelled;
    procedure RenderNamesLastRefusedWhenHistoryRefused;
    procedure RenderNamesActiveCountForMixedRuns;
    procedure RenderNamesZeroActiveWhenAllIdle;
    procedure RenderNamesDeclaredDepsInRow;
    procedure RenderNamesNoDependenciesWhenNoneDeclared;
    procedure RenderHistoryOfNoEntriesSaysSo;
    procedure RenderHistoryNamesRecordedCount;
    procedure RenderHistoryRowsNameStructurePlusResult;
    procedure RenderOutputOfNoLinesSaysSo;
    procedure RenderOutputNamesTaskWithLineCount;
    procedure RenderOutputRowsCarryOneLineEach;
    procedure RenderTrustOfUserOriginNamesTrustedAuthority;
    procedure RenderTrustOfAutoGrantNamesTrustedAuthority;
    procedure RenderTrustOfAllowedSharedNamesTrustedAuthority;
    procedure RenderTrustOfPromptingSharedNamesUntrustedAuthority;
    procedure RenderTrustVerdictMirrorsIsTaskTrustedWithZeroSpawns;
    procedure RenderPreviewNamesTaskWithExecutable;
    procedure RenderPreviewRowsCarryArgumentsDirectoryAndSecrets;
    procedure RenderPreviewNamesNoSecretsWhenNothingHides;
    procedure RenderPreviewMirrorsPreviewTaskPlanWithZeroSpawns;
    procedure RenderPreviewRowsNameEnvironmentAndTarget;
    procedure RenderPreviewNamesEmptyEnvironmentAndTarget;
    procedure RenderPreviewEnvironmentAndTargetMirrorPreviewTaskPlan;
    procedure RenderPreviewRowsNameProvenance;
    procedure RenderPreviewNamesNoProvenanceWhenNothingInterpolates;
    procedure RenderPreviewProvenanceMirrorsPreviewTaskPlan;
    procedure RenderPreviewRowsNameResolvedValues;
    procedure RenderPreviewValuesKeepSecretPositions;
    procedure RenderPreviewValuesNameAllValuesWhenNoSecrets;
    procedure RenderPreviewValuesMirrorPreviewTaskPlanWithZeroSpawns;
    procedure RenderDefinitionNamesExecutableTask;
    procedure RenderDefinitionNamesShellTask;
    procedure RenderDefinitionNamesCommandTask;
    procedure RenderDefinitionNamesNoArgumentsWhenEmpty;
    procedure RenderDefinitionMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesMatchersWhenDeclared;
    procedure RenderDefinitionNamesNoMatchersWhenEmpty;
    procedure RenderDefinitionMatchersMirrorTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesReadinessWhenDeclared;
    procedure RenderDefinitionNamesReadinessWithoutTimeout;
    procedure RenderDefinitionNamesReadinessTimeoutWithoutPattern;
    procedure RenderDefinitionNamesReadinessPortWhenDeclared;
    procedure RenderDefinitionNamesNoReadinessWhenEmpty;
    procedure RenderDefinitionReadinessMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesInputsWhenDeclared;
    procedure RenderDefinitionNamesInputsWithoutLeakingDefaults;
    procedure RenderDefinitionNamesInputsWithMixedKinds;
    procedure RenderDefinitionNamesNoInputsWhenEmpty;
    procedure RenderDefinitionInputsMirrorTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesTerminalWhenDemanded;
    procedure RenderDefinitionNamesPipeWhenUndemanded;
    procedure RenderDefinitionTerminalMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesAutoRunWhenGranted;
    procedure RenderDefinitionNamesNoAutoRunWhenUngranted;
    procedure RenderDefinitionAutoRunMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesOnOpenWhenRequested;
    procedure RenderDefinitionNamesNoOnOpenWhenUnrequested;
    procedure RenderDefinitionOnOpenMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesOnSaveWhenRequested;
    procedure RenderDefinitionNamesNoOnSaveWhenUnrequested;
    procedure RenderDefinitionOnSaveMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesOnSaveDebounceNoneWhenZero;
    procedure RenderDefinitionNamesOnSaveDebounceWhenTimed;
    procedure RenderDefinitionNamesOnSaveReentryVariants;
    procedure RenderDefinitionNamesOnSaveConcurrencyWhenDeclared;
    procedure RenderDefinitionNamesOnSaveDurationNoneWhenZero;
    procedure RenderDefinitionNamesOnSaveDurationWhenTimed;
    procedure RenderDefinitionNamesOnSaveCancelWhenSet;
    procedure RenderDefinitionNamesOnSaveKeepWhenUnset;
    procedure RenderDefinitionOnSaveBehaviorMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoEnvironmentWhenEmpty;
    procedure RenderDefinitionNamesEnvironmentWhenDeclared;
    procedure RenderDefinitionEnvironmentWithoutLeakingValues;
    procedure RenderDefinitionEnvironmentMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoTargetWhenEmpty;
    procedure RenderDefinitionNamesTargetWhenDeclared;
    procedure RenderDefinitionTargetNamesUnknownIdVerbatim;
    procedure RenderDefinitionTargetMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoDependsWhenEmpty;
    procedure RenderDefinitionNamesDependsWhenDeclared;
    procedure RenderDefinitionDependsPreservesDeclaredOrder;
    procedure RenderDefinitionDependsMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesProvenanceWhenBare;
    procedure RenderDefinitionNamesProvenanceWithGroupWhenDeclared;
    procedure RenderDefinitionProvenancePreservesGroupVerbatim;
    procedure RenderDefinitionProvenanceMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoDescriptionWhenEmpty;
    procedure RenderDefinitionNamesDescriptionWhenDeclared;
    procedure RenderDefinitionDescriptionMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoContextWhenEmpty;
    procedure RenderDefinitionNamesContextWhenDeclared;
    procedure RenderDefinitionContextMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesProcessTypeWhenExecutable;
    procedure RenderDefinitionNamesShellTypeWhenShellLine;
    procedure RenderDefinitionNamesContributedTypeWhenCommand;
    procedure RenderDefinitionTypeMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoDependencyOrderWhenEmpty;
    procedure RenderDefinitionNamesDependencyOrderWhenDeclared;
    procedure RenderDefinitionDependencyOrderMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoPresentationWhenEmpty;
    procedure RenderDefinitionNamesPresentationWhenDeclared;
    procedure RenderDefinitionPresentationMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoCancellationWhenEmpty;
    procedure RenderDefinitionNamesCancellationWhenDeclared;
    procedure RenderDefinitionCancellationMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoRestartWhenEmpty;
    procedure RenderDefinitionNamesRestartWhenDeclared;
    procedure RenderDefinitionRestartMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoResourcesWhenEmpty;
    procedure RenderDefinitionNamesResourcesWhenDeclared;
    procedure RenderDefinitionResourcesMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoGroupWhenEmpty;
    procedure RenderDefinitionNamesGroupWhenDeclared;
    procedure RenderDefinitionGroupMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoDefaultRoleWhenUnflagged;
    procedure RenderDefinitionNamesDefaultInGroupWhenFlagged;
    procedure RenderDefinitionDefaultRoleMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesForegroundWhenUnset;
    procedure RenderDefinitionNamesBackgroundWhenDeclared;
    procedure RenderDefinitionBackgroundMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoLabelWhenEmpty;
    procedure RenderDefinitionNamesLabelWhenDeclared;
    procedure RenderDefinitionLabelMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoIdWhenEmpty;
    procedure RenderDefinitionNamesIdWhenDeclared;
    procedure RenderDefinitionIdMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesNoCloseWhenEmpty;
    procedure RenderDefinitionNamesCloseWhenDeclared;
    procedure RenderDefinitionCloseMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderDefinitionNamesOwnedWhenUndetached;
    procedure RenderDefinitionNamesAllowedWhenDetached;
    procedure RenderDefinitionDetachedMirrorsTryFindTaskWithZeroSpawns;
    procedure RenderHooksNamesNoneWhenEmpty;
    procedure RenderHooksNamesDeclaredHooksVerbatim;
    procedure RenderHooksKeepsPartialDeclarations;
    procedure RenderHooksMirrorsControllerGettersWithZeroSpawns;
    procedure RenderToolsNamesNoneWhenEmpty;
    procedure RenderToolsNamesDeclaredToolsVerbatim;
    procedure RenderToolsPreservesDeclaredOrder;
    procedure RenderToolsNamesTitleWhenDeclared;
    procedure RenderToolsOmitsTitleWhenEmpty;
    procedure RenderToolsNamesIconWhenDeclared;
    procedure RenderToolsOmitsIconWhenEmpty;
    procedure RenderToolsNamesOriginWhenDeclared;
    procedure RenderToolsOmitsOriginWhenUser;
    procedure RenderToolsNamesContextWhenDeclared;
    procedure RenderToolsOmitsContextWhenEmpty;
    procedure RenderToolsNamesInputWhenDeclared;
    procedure RenderToolsOmitsInputWhenEmpty;
    procedure RenderToolsNamesOutputWhenDeclared;
    procedure RenderToolsOmitsOutputWhenEmpty;
    procedure RenderToolsNamesPresentationWhenDeclared;
    procedure RenderToolsOmitsPresentationWhenEmpty;
    procedure RenderToolsNamesPlacementWhenDeclared;
    procedure RenderToolsOmitsPlacementWhenEmpty;
    procedure RenderToolsNamesTrustWhenDeclared;
    procedure RenderToolsOmitsTrustWhenEmpty;
    procedure RenderToolsMirrorsControllerGettersWithZeroSpawns;
    procedure RenderGroupListsMembersWithDefaultMarked;
    procedure RenderGroupOfNoTasksSaysSo;
    procedure RenderGroupsNamesEachGroupWithCounts;
    procedure RenderGroupsOfNoGroupsSaysSo;
  end;

implementation

constructor TFakeTerminalSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeTerminalSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeTerminalSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeTerminalSurface.BeginUpdate;
begin
  Inc(FBeginCount);
end;

procedure TFakeTerminalSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeTerminalSurface.EndUpdate;
begin
  Inc(FEndCount);
end;

function TFakeViewProvider.ProviderKind: string;
begin
  Result := 'fake-view-console';
end;

function TFakeViewProvider.IsTerminalEmulator: Boolean;
begin
  Result := False;
end;

function TFakeViewProvider.SessionLabel: string;
begin
  Result := 'fake view session';
end;

function TFakeViewProvider.IsRunning: Boolean;
begin
  Result := FRunning;
end;

function TFakeViewProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := 0;
  Result := False;
end;

function TFakeViewProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
begin
  if ARequirePty then
  begin
    AError := 'the fake view provider refuses a PTY demand';
    Exit(False);
  end;
  Inc(FStarted);
  FRunning := True;
  AError := '';
  Result := True;
end;

procedure TFakeViewProvider.Resize(ACols, ARows: Integer);
begin
end;

procedure TFakeViewProvider.WriteInput(const AData: UTF8String);
begin
end;

function TFakeViewProvider.DrainOutput: UTF8String;
begin
  Result := FOutput;
  FOutput := '';
end;

procedure TFakeViewProvider.Stop;
begin
  FRunning := False;
end;

procedure TFakeViewProvider.QueueOutput(const AText: UTF8String);
begin
  FOutput := FOutput + AText;
end;

constructor TFakeTasksSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeTasksSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeTasksSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeTasksSurface.BeginUpdate;
begin
  Inc(FBeginCount);
end;

procedure TFakeTasksSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeTasksSurface.EndUpdate;
begin
  Inc(FEndCount);
end;

function TTerminalViewTests.NewView(ASurface: TFakeTerminalSurface;
  out AView: TTyTerminalView): ITyTerminalSurface;
begin
  Result := ASurface;
  AView := TTyTerminalView.Create(Result);
end;

function TTerminalViewTests.NewSession(
  const AProvider: ITyTerminalProvider): TTyTerminalSession;
var
  Profile: TTyShellProfile;
begin
  Profile.Name := 'view';
  Profile.Executable := 'view.exe';
  Profile.AllocatesConsoleWindow := False;
  Result := TTyTerminalSession.Create('view-1', '', Profile, 80, 24, 0,
    AProvider);
end;

procedure TTerminalViewTests.RenderSplitsNewlineSeparatedTranscriptIntoRows;
var
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  View: TTyTerminalView;
begin
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    View.Render('first' + #10 + 'second' + #10 + 'third', True, 'view');
    AssertEquals('three transcript lines plus the prompt', 4,
      Surface.Rows.Count);
    AssertEquals('the first line is kept', 'first', Surface.Rows[0]);
    AssertEquals('the second line is kept', 'second', Surface.Rows[1]);
    AssertEquals('the third line is kept', 'third', Surface.Rows[2]);
  finally
    View.Free;
  end;
end;

procedure TTerminalViewTests.RenderStripsCarriageReturnsFromEveryRow;
var
  Index: Integer;
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  View: TTyTerminalView;
begin
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    View.Render('first' + #13 + #10 + 'second' + #13 + #10, True, 'view');
    AssertEquals('two lines plus the prompt', 3, Surface.Rows.Count);
    AssertEquals('the carriage return is stripped', 'first',
      Surface.Rows[0]);
    AssertEquals('the second carriage return is stripped', 'second',
      Surface.Rows[1]);
    for Index := 0 to Surface.Rows.Count - 1 do
      AssertEquals('no row keeps a carriage return', 0,
        Pos(#13, Surface.Rows[Index]));
  finally
    View.Free;
  end;
end;

procedure TTerminalViewTests.RenderOfAClosedSessionNamesItsLabel;
var
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  View: TTyTerminalView;
begin
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    View.Render('', False, 'term-9');
    AssertEquals('a closed session renders exactly one row', 1,
      Surface.Rows.Count);
    AssertTrue('the closed row names the session',
      Pos('term-9', Surface.Rows[0]) > 0);
    AssertTrue('the closed row carries the closed suffix',
      Pos(TerminalViewClosedSuffix, Surface.Rows[0]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTerminalViewTests.RenderEndsWithThePromptPrefix;
var
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  View: TTyTerminalView;
begin
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    View.Render('output' + #10, True, 'view');
    AssertEquals('an open session ends with the prompt',
      TerminalViewPromptPrefix, Surface.Rows[Surface.Rows.Count - 1]);
    View.Render('', True, 'view');
    AssertEquals('an empty transcript still ends with the prompt',
      TerminalViewPromptPrefix, Surface.Rows[Surface.Rows.Count - 1]);
  finally
    View.Free;
  end;
end;

procedure TTerminalViewTests.RenderFromARealSessionTranscript;
var
  ErrorText: string;
  Provider: TFakeViewProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  View: TTyTerminalView;
begin
  Provider := TFakeViewProvider.Create;
  ProviderRef := Provider;
  Provider.QueueOutput('hello-view' + #10 + 'second-row' + #10);
  Session := NewSession(Provider);
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    AssertTrue('the real session opens', Session.Open(ErrorText));
    Session.Poll;
    View.Render(Session.Transcript, Session.IsOpen,
      Session.SessionLabel);
    AssertTrue('the polled transcript reaches the rows',
      Surface.Rows.IndexOf('hello-view') >= 0);
    AssertTrue('every drained line reaches the rows',
      Surface.Rows.IndexOf('second-row') >= 0);
    AssertEquals('the real transcript ends with the prompt',
      TerminalViewPromptPrefix, Surface.Rows[Surface.Rows.Count - 1]);
  finally
    View.Free;
    Session.Free;
  end;
end;

procedure TTerminalViewTests.RenderCapsRowsAtTheViewLimit;
var
  Index: Integer;
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  Transcript: UTF8String;
  View: TTyTerminalView;
begin
  Transcript := '';
  for Index := 1 to TerminalViewMaxRows + 50 do
    Transcript := Transcript + UTF8String('line-' + IntToStr(Index)) + #10;
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    View.Render(Transcript, True, 'view');
    AssertEquals('the view keeps only its row limit',
      TerminalViewMaxRows, Surface.Rows.Count);
    AssertEquals('the surviving window is the transcript tail',
      'line-52', Surface.Rows[0]);
    AssertEquals('the prompt survives the cap',
      TerminalViewPromptPrefix, Surface.Rows[Surface.Rows.Count - 1]);
  finally
    View.Free;
  end;
end;

procedure TTerminalViewTests.RenderBracketsEveryUpdate;
var
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  View: TTyTerminalView;
begin
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    View.Render('one' + #10, True, 'view');
    View.Render('', False, 'view');
    AssertEquals('every render begins an update', 2, Surface.BeginCount);
    AssertEquals('every render ends its update', 2, Surface.EndCount);
  finally
    View.Free;
  end;
end;

procedure TTerminalViewTests.RowsAreReadableWithoutASurface;
var
  Surface: TFakeTerminalSurface;
  SurfaceRef: ITyTerminalSurface;
  View: TTyTerminalView;
begin
  Surface := TFakeTerminalSurface.Create;
  SurfaceRef := NewView(Surface, View);
  try
    View.Render('first' + #10 + 'second' + #10, True, 'view');
    AssertEquals('the view keeps what it rendered', Surface.Rows.Count,
      View.RowCount);
    AssertEquals('row zero matches the surface', Surface.Rows[0], View[0]);
  finally
    View.Free;
  end;
end;

function TTasksViewTests.DemoTask(const AName: string): TTyTask;
begin
  Result := Default(TTyTask);
  Result.Name := AName;
  Result.Executable := 'task-exe';
  SetLength(Result.Arguments, 1);
  Result.Arguments[0] := '--check';
end;

function TTasksViewTests.StartRun(AFactory: ITyProcessFactory;
  const ATask: TTyTask): TTyTaskRun;
var
  ErrorText: string;
begin
  Result := TTyTaskRun.Create(AFactory, ATask);
  if not Result.Start(ErrorText) then
  begin
    Result.Free;
    Fail('the task run starts through the fake factory: ' + ErrorText);
  end;
end;

procedure TTasksViewTests.RenderOfNoRunsSaysSo;
var
  NoRuns: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(NoRuns, 0);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.Render(NoRuns);
    AssertEquals('exactly one row explains the empty state', 1,
      Surface.Rows.Count);
    AssertEquals('the empty state names itself', TasksHeadingEmpty,
      Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderListsARunningRunByName;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  TaskRun: TTyTaskRun;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    AssertTrue('the fake run is running', TaskRun.Running);
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertEquals('the heading counts the runs',
      Format(TasksHeadingFormat, [1, 1]), Surface.Rows[0]);
    AssertTrue('the running run is listed by name',
      Pos('demo', Surface.Rows[1]) > 0);
    AssertTrue('the running state is shown',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesAnExitedRun;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  TaskRun: TTyTaskRun;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Factory.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertTrue('the exit is observed', TaskRun.ExitObserved);
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the exited run keeps its name',
      Pos('demo', Surface.Rows[1]) > 0);
    AssertTrue('the exit code is shown',
      Pos(Format(TasksExitFormat, [0]), Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesReadyAndDegradedRuns;
var
  DegradedFactory, ReadyFactory, WatchingFactory: TFakeProcessFactory;
  DegradedFactoryRef, ReadyFactoryRef, WatchingFactoryRef: ITyProcessFactory;
  DegradedRun, ReadyRun, WatchingRun: TTyTaskRun;
  ReadyTask, RuledTask, WatchingTask: TTyTask;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  ReadyFactory := TFakeProcessFactory.Create;
  ReadyFactoryRef := ReadyFactory;
  WatchingFactory := TFakeProcessFactory.Create;
  WatchingFactoryRef := WatchingFactory;
  DegradedFactory := TFakeProcessFactory.Create;
  DegradedFactoryRef := DegradedFactory;
  ReadyTask := DemoTask('up');
  ReadyTask.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  ReadyRun := StartRun(ReadyFactoryRef, ReadyTask);
  WatchingTask := DemoTask('starting');
  WatchingRun := StartRun(WatchingFactoryRef, WatchingTask);
  RuledTask := DemoTask('late');
  RuledTask.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  RuledTask.Readiness.TimeoutMs := 60000;
  DegradedRun := StartRun(DegradedFactoryRef, RuledTask);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    ReadyFactory.LastRunner.QueueChunk('server:8080: listening on' + #10);
    ReadyFactory.LastRunner.QueueChunk('' + #10);
    ReadyRun.Poll;
    AssertEquals('the ready line plus blank promote the run', Ord(rsReady),
      Ord(ReadyRun.Readiness));
    DegradedRun.SignalDegraded('port busy');
    SetLength(Runs, 3);
    Runs[0] := ReadyRun;
    Runs[1] := WatchingRun;
    Runs[2] := DegradedRun;
    View.Render(Runs);
    AssertTrue('the ready run names its readiness',
      Pos('ready', Surface.Rows[1]) > 0);
    AssertTrue('the ready run stays a running run',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
    AssertTrue('the watching run keeps the legacy text',
      Pos(TasksStateRunning, Surface.Rows[2]) > 0);
    AssertEquals('the watching run names no readiness', 0,
      Pos('ready', Surface.Rows[2]) + Pos('degraded', Surface.Rows[2]));
    AssertTrue('the degraded run names its state',
      Pos('degraded', Surface.Rows[3]) > 0);
  finally
    View.Free;
    DegradedRun.Free;
    WatchingRun.Free;
    ReadyRun.Free;
    DegradedFactoryRef := nil;
    DegradedFactory := nil;
    WatchingFactoryRef := nil;
    WatchingFactory := nil;
    ReadyFactoryRef := nil;
    ReadyFactory := nil;
  end;
end;

procedure TTasksViewTests.RenderBracketsEveryUpdate;
var
  NoRuns: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(NoRuns, 0);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.Render(NoRuns);
    View.Render(NoRuns);
    AssertEquals('every render begins an update', 2, Surface.BeginCount);
    AssertEquals('every render ends its update', 2, Surface.EndCount);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RowsAreReadableWithoutASurface;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  TaskRun: TTyTaskRun;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertEquals('the view keeps what it rendered', Surface.Rows.Count,
      View.RowCount);
    AssertEquals('row zero matches the surface', Surface.Rows[0], View[0]);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesOriginAndGroupInRow;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  Task := DemoTask('demo');
  Task.Origin := ttoImported;
  Task.Group := 'build';
  TaskRun := StartRun(FactoryRef, Task);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the row names the origin and group',
      Pos('[imported/build]', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the name',
      Pos('demo', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesBareOriginWhenGroupEmpty;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  Task := DemoTask('demo');
  Task.Origin := ttoWorkspace;
  TaskRun := StartRun(FactoryRef, Task);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the row names the bare origin',
      Pos('[workspace]', Surface.Rows[1]) > 0);
    AssertEquals('an empty group adds no slash', 0,
      Pos('workspace/', Surface.Rows[1]));
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderKeepsExitTextWithOriginAndGroup;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  Task := DemoTask('demo');
  Task.Origin := ttoExtension;
  Task.Group := 'test';
  TaskRun := StartRun(FactoryRef, Task);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Factory.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertTrue('the exit is observed', TaskRun.ExitObserved);
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the exited row keeps the exit code',
      Pos(Format(TasksExitFormat, [0]), Surface.Rows[1]) > 0);
    AssertTrue('the exited row names the origin and group',
      Pos('[extension/test]', Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesTrustedForUserTask;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the user row names trusted',
      Pos('(trusted)', Surface.Rows[1]) > 0);
    AssertTrue('the user row keeps the name',
      Pos('demo', Surface.Rows[1]) > 0);
    AssertTrue('the user row keeps the state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesUntrustedForSharedTask;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  Task := DemoTask('demo');
  Task.Origin := ttoWorkspace;
  TaskRun := StartRun(FactoryRef, Task);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the shared row names untrusted',
      Pos('(untrusted)', Surface.Rows[1]) > 0);
    AssertTrue('the shared row keeps the origin',
      Pos('[workspace]', Surface.Rows[1]) > 0);
    AssertTrue('the shared row keeps the state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesExplicitTrustedWhenFlagSet;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  TaskRun: TTyTaskRun;
  Trusted: array of Boolean;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  Task := DemoTask('demo');
  Task.Origin := ttoWorkspace;
  TaskRun := StartRun(FactoryRef, Task);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    SetLength(Trusted, 1);
    Trusted[0] := True;
    View.Render(Runs, Trusted);
    AssertTrue('the allowed shared row names trusted',
      Pos('(trusted)', Surface.Rows[1]) > 0);
    AssertTrue('the allowed row keeps the origin',
      Pos('[workspace]', Surface.Rows[1]) > 0);
    AssertTrue('the allowed row keeps the state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesLastExitForExitedRun;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Found: array of Boolean;
  Last: array of TTyTaskHistoryEntry;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  Trusted: array of Boolean;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Factory.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertTrue('the exit is observed', TaskRun.ExitObserved);
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    SetLength(Trusted, 1);
    Trusted[0] := True;
    SetLength(Found, 1);
    Found[0] := True;
    SetLength(Last, 1);
    Last[0] := Default(TTyTaskHistoryEntry);
    Last[0].TaskName := 'demo';
    Last[0].ExitCode := 0;
    Last[0].Outcome := ttoCompleted;
    View.Render(Runs, Trusted, Found, Last);
    AssertTrue('the exited row names its last exit',
      Pos('last exit 0', Surface.Rows[1]) > 0);
    AssertTrue('the last-result row keeps the name',
      Pos('demo', Surface.Rows[1]) > 0);
    AssertTrue('the last-result row keeps the trust',
      Pos('(trusted)', Surface.Rows[1]) > 0);
    AssertTrue('the last-result row keeps the state',
      Pos(Format(TasksExitFormat, [0]), Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesLastExitBesideRunningState;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Found: array of Boolean;
  Last: array of TTyTaskHistoryEntry;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  Trusted: array of Boolean;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    SetLength(Trusted, 1);
    Trusted[0] := True;
    SetLength(Found, 1);
    Found[0] := True;
    SetLength(Last, 1);
    Last[0] := Default(TTyTaskHistoryEntry);
    Last[0].TaskName := 'demo';
    Last[0].ExitCode := 1;
    Last[0].Outcome := ttoFailed;
    View.Render(Runs, Trusted, Found, Last);
    AssertTrue('the running row names its last exit',
      Pos('last exit 1', Surface.Rows[1]) > 0);
    AssertTrue('the running row keeps the running state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
    AssertTrue('the running row keeps the trust',
      Pos('(trusted)', Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesNoLastResultWhenHistoryAbsent;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Found: array of Boolean;
  Last: array of TTyTaskHistoryEntry;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  Trusted: array of Boolean;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    SetLength(Trusted, 1);
    Trusted[0] := True;
    SetLength(Found, 1);
    Found[0] := False;
    SetLength(Last, 1);
    Last[0] := Default(TTyTaskHistoryEntry);
    View.Render(Runs, Trusted, Found, Last);
    AssertTrue('the row without history names no last result',
      Pos('no last result', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the name',
      Pos('demo', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the running state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesLastCancelledWhenHistoryCancelled;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Found: array of Boolean;
  Last: array of TTyTaskHistoryEntry;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  Trusted: array of Boolean;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    SetLength(Trusted, 1);
    Trusted[0] := True;
    SetLength(Found, 1);
    Found[0] := True;
    SetLength(Last, 1);
    Last[0] := Default(TTyTaskHistoryEntry);
    Last[0].TaskName := 'demo';
    Last[0].ExitCode := -1;
    Last[0].Outcome := ttoCancelled;
    View.Render(Runs, Trusted, Found, Last);
    AssertTrue('the cancelled row names its last result',
      Pos('last cancelled', Surface.Rows[1]) > 0);
    AssertTrue('the cancelled row keeps the running state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesLastRefusedWhenHistoryRefused;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Found: array of Boolean;
  Last: array of TTyTaskHistoryEntry;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  Trusted: array of Boolean;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    SetLength(Trusted, 1);
    Trusted[0] := True;
    SetLength(Found, 1);
    Found[0] := True;
    SetLength(Last, 1);
    Last[0] := Default(TTyTaskHistoryEntry);
    Last[0].TaskName := 'demo';
    Last[0].ExitCode := -1;
    Last[0].Outcome := ttoRefused;
    View.Render(Runs, Trusted, Found, Last);
    AssertTrue('the refused row names its last result',
      Pos('last refused', Surface.Rows[1]) > 0);
    AssertTrue('the refused row keeps the running state',
      Pos(TasksStateRunning, Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesActiveCountForMixedRuns;
var
  IdleFactory, FirstFactory, SecondFactory: TFakeProcessFactory;
  IdleFactoryRef, FirstFactoryRef, SecondFactoryRef: ITyProcessFactory;
  IdleRun, FirstRun, SecondRun: TTyTaskRun;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  FirstFactory := TFakeProcessFactory.Create;
  FirstFactoryRef := FirstFactory;
  SecondFactory := TFakeProcessFactory.Create;
  SecondFactoryRef := SecondFactory;
  IdleFactory := TFakeProcessFactory.Create;
  IdleFactoryRef := IdleFactory;
  FirstRun := StartRun(FirstFactoryRef, DemoTask('first'));
  SecondRun := StartRun(SecondFactoryRef, DemoTask('second'));
  IdleRun := StartRun(IdleFactoryRef, DemoTask('idle'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    IdleFactory.LastRunner.QueueExit(0);
    IdleRun.Poll;
    AssertTrue('the idle run stopped running', not IdleRun.Running);
    SetLength(Runs, 3);
    Runs[0] := FirstRun;
    Runs[1] := SecondRun;
    Runs[2] := IdleRun;
    View.Render(Runs);
    AssertTrue('the heading names the active count',
      Pos('(2 active)', Surface.Rows[0]) > 0);
    AssertTrue('the heading keeps the total count',
      Pos('3 runs', Surface.Rows[0]) > 0);
    AssertTrue('the idle row keeps its state',
      Pos(Format(TasksExitFormat, [0]), Surface.Rows[3]) > 0);
  finally
    View.Free;
    IdleRun.Free;
    SecondRun.Free;
    FirstRun.Free;
    IdleFactoryRef := nil;
    IdleFactory := nil;
    SecondFactoryRef := nil;
    SecondFactory := nil;
    FirstFactoryRef := nil;
    FirstFactory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesZeroActiveWhenAllIdle;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('demo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Factory.LastRunner.QueueExit(0);
    TaskRun.Poll;
    AssertTrue('the run stopped running', not TaskRun.Running);
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the heading names zero active',
      Pos('(0 active)', Surface.Rows[0]) > 0);
    AssertTrue('the row keeps its exit text',
      Pos(Format(TasksExitFormat, [0]), Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesDeclaredDepsInRow;
var
  DepTask: TTyTask;
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  DepTask := DemoTask('chained');
  SetLength(DepTask.DependsOn, 2);
  DepTask.DependsOn[0] := 'alpha';
  DepTask.DependsOn[1] := 'beta';
  TaskRun := StartRun(FactoryRef, DepTask);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Factory.LastRunner.QueueExit(0);
    TaskRun.Poll;
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the row names its declared dependencies',
      Pos('depends on alpha, beta', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps its exit text',
      Pos(Format(TasksExitFormat, [0]), Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderNamesNoDependenciesWhenNoneDeclared;
var
  Factory: TFakeProcessFactory;
  FactoryRef: ITyProcessFactory;
  Runs: array of TTyTaskRun;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  TaskRun: TTyTaskRun;
  View: TTyTasksView;
begin
  Factory := TFakeProcessFactory.Create;
  FactoryRef := Factory;
  TaskRun := StartRun(FactoryRef, DemoTask('solo'));
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Factory.LastRunner.QueueExit(0);
    TaskRun.Poll;
    SetLength(Runs, 1);
    Runs[0] := TaskRun;
    View.Render(Runs);
    AssertTrue('the row names the empty edge list',
      Pos('no dependencies', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps its exit text',
      Pos(Format(TasksExitFormat, [0]), Surface.Rows[1]) > 0);
  finally
    View.Free;
    TaskRun.Free;
    FactoryRef := nil;
    Factory := nil;
  end;
end;

procedure TTasksViewTests.RenderHistoryOfNoEntriesSaysSo;
var
  Entries: array of TTyTaskHistoryEntry;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Entries, 0);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderHistory(Entries);
    AssertEquals('exactly one row explains the empty history', 1,
      Surface.Rows.Count);
    AssertEquals('the empty history names itself', TasksHistoryHeadingEmpty,
      Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderHistoryNamesRecordedCount;
var
  Entries: array of TTyTaskHistoryEntry;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Entries, 2);
  Entries[0] := Default(TTyTaskHistoryEntry);
  Entries[0].TaskName := 'alpha';
  Entries[0].Outcome := ttoCompleted;
  Entries[1] := Default(TTyTaskHistoryEntry);
  Entries[1].TaskName := 'beta';
  Entries[1].Outcome := ttoFailed;
  Entries[1].ExitCode := 3;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderHistory(Entries);
    AssertEquals('the heading counts the recorded entries',
      Format(TasksHistoryHeadingFormat, [2]), Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderHistoryRowsNameStructurePlusResult;
var
  Entries: array of TTyTaskHistoryEntry;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Entries, 4);
  Entries[0] := Default(TTyTaskHistoryEntry);
  Entries[0].TaskName := 'chain';
  SetLength(Entries[0].PlanNames, 2);
  Entries[0].PlanNames[0] := 'first';
  Entries[0].PlanNames[1] := 'second';
  Entries[0].ExitCode := 0;
  Entries[0].Outcome := ttoCompleted;
  Entries[1] := Default(TTyTaskHistoryEntry);
  Entries[1].TaskName := 'broken';
  SetLength(Entries[1].PlanNames, 1);
  Entries[1].PlanNames[0] := 'only';
  Entries[1].ExitCode := 3;
  Entries[1].Outcome := ttoFailed;
  Entries[2] := Default(TTyTaskHistoryEntry);
  Entries[2].TaskName := 'stopped';
  Entries[2].ExitCode := -1;
  Entries[2].Outcome := ttoCancelled;
  Entries[3] := Default(TTyTaskHistoryEntry);
  Entries[3].TaskName := 'denied';
  Entries[3].ExitCode := -1;
  Entries[3].Outcome := ttoRefused;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderHistory(Entries);
    AssertEquals('one heading plus one row per entry', 5,
      Surface.Rows.Count);
    AssertTrue('the completed row names its plan structure',
      Pos('plan first, second', Surface.Rows[1]) > 0);
    AssertTrue('the completed row names its result',
      Pos('exit 0', Surface.Rows[1]) > 0);
    AssertTrue('the failed row names its exit',
      Pos('exit 3', Surface.Rows[2]) > 0);
    AssertTrue('the cancelled row names its outcome',
      Pos('cancelled', Surface.Rows[3]) > 0);
    AssertTrue('the refused row names its outcome',
      Pos('refused', Surface.Rows[4]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderOutputOfNoLinesSaysSo;
var
  Lines: array of string;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Lines, 0);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderOutput('demo', Lines);
    AssertEquals('exactly one row explains the empty output', 1,
      Surface.Rows.Count);
    AssertEquals('the empty output names itself',
      Format(TasksOutputEmptyFormat, ['demo']), Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderOutputNamesTaskWithLineCount;
var
  Lines: array of string;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Lines, 2);
  Lines[0] := 'first line';
  Lines[1] := 'second line';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderOutput('demo', Lines);
    AssertEquals('the heading names the task with the line count',
      Format(TasksOutputHeadingFormat, ['demo', 2]), Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderOutputRowsCarryOneLineEach;
var
  Lines: array of string;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Lines, 2);
  Lines[0] := 'first line';
  Lines[1] := 'second line';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderOutput('demo', Lines);
    AssertEquals('one heading plus one row per line', 3,
      Surface.Rows.Count);
    AssertEquals('the first row carries the first line', 'first line',
      Surface.Rows[1]);
    AssertEquals('the second row carries the second line', 'second line',
      Surface.Rows[2]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderTrustOfUserOriginNamesTrustedAuthority;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := DemoTask('demo');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTrust(Task, True);
    AssertEquals('one heading plus one authority row', 2,
      Surface.Rows.Count);
    AssertEquals('the trust heading names the task with its verdict',
      Format(TasksTrustHeadingFormat, ['demo', TasksTrustTrusted]),
      Surface.Rows[0]);
    AssertEquals('the user row names its authority', TasksTrustUserOrigin,
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderTrustOfAutoGrantNamesTrustedAuthority;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := DemoTask('demo');
  Task.Origin := ttoWorkspace;
  Task.AutoRun := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTrust(Task, True);
    AssertEquals('one heading plus one authority row', 2,
      Surface.Rows.Count);
    AssertEquals('the trust heading names the task with its verdict',
      Format(TasksTrustHeadingFormat, ['demo', TasksTrustTrusted]),
      Surface.Rows[0]);
    AssertEquals('the auto-run row names its authority', TasksTrustAutoGrant,
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderTrustOfAllowedSharedNamesTrustedAuthority;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := DemoTask('demo');
  Task.Origin := ttoWorkspace;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTrust(Task, True);
    AssertEquals('one heading plus one authority row', 2,
      Surface.Rows.Count);
    AssertEquals('the trust heading names the task with its verdict',
      Format(TasksTrustHeadingFormat, ['demo', TasksTrustTrusted]),
      Surface.Rows[0]);
    AssertEquals('the allowed row names its authority',
      TasksTrustAllowedShared, Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderTrustOfPromptingSharedNamesUntrustedAuthority;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := DemoTask('demo');
  Task.Origin := ttoWorkspace;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTrust(Task, False);
    AssertEquals('one heading plus one authority row', 2,
      Surface.Rows.Count);
    AssertEquals('the trust heading names the task with its verdict',
      Format(TasksTrustHeadingFormat, ['demo', TasksTrustUntrusted]),
      Surface.Rows[0]);
    AssertEquals('the prompting row names its authority',
      TasksTrustPromptShared, Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderTrustVerdictMirrorsIsTaskTrustedWithZeroSpawns;
var
  Allowed: TTyTask;
  Auto: TTyTask;
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  ErrorText: string;
  FailedPath: string;
  Other: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Removed: Boolean;
  Root: string;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  User: TTyTask;
  View: TTyTasksView;
begin
  Root := CreateTestDirectory('tyfpcode-trust-review-');
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    User := DemoTask('mine');
    Auto := DemoTask('auto');
    Auto.Origin := ttoWorkspace;
    Auto.AutoRun := True;
    Allowed := DemoTask('shared');
    Allowed.Origin := ttoWorkspace;
    Allowed.WorkingDirectory := Root;
    Other := DemoTask('other');
    Other.Origin := ttoWorkspace;
    AssertFalse('a shared task starts untrusted',
      Controller.IsTaskTrusted(Allowed));
    Controller.AddTask(Allowed);
    Dialogs.AllowTaskTrust('shared');
    AssertTrue('the allowed first run starts: ' + ErrorText,
      Controller.RunTask('shared', ErrorText));
    AssertEquals('the allowed run spawns once', 1, Processes.CreatedCount);
    AssertTrue('a user task is trusted without prompting',
      Controller.IsTaskTrusted(User));
    AssertTrue('an auto-run grant is trusted',
      Controller.IsTaskTrusted(Auto));
    AssertTrue('an allowed shared task is trusted',
      Controller.IsTaskTrusted(Allowed));
    AssertFalse('a never-allowed shared task still prompts',
      Controller.IsTaskTrusted(Other));
    View.RenderTrust(User, Controller.IsTaskTrusted(User));
    AssertEquals('the user verdict reaches the heading',
      Format(TasksTrustHeadingFormat, ['mine', TasksTrustTrusted]),
      Surface.Rows[0]);
    AssertEquals('the user authority reaches the rows',
      TasksTrustUserOrigin, Surface.Rows[1]);
    View.RenderTrust(Auto, Controller.IsTaskTrusted(Auto));
    AssertEquals('the auto-run verdict reaches the heading',
      Format(TasksTrustHeadingFormat, ['auto', TasksTrustTrusted]),
      Surface.Rows[0]);
    AssertEquals('the auto-run authority reaches the rows',
      TasksTrustAutoGrant, Surface.Rows[1]);
    View.RenderTrust(Allowed, Controller.IsTaskTrusted(Allowed));
    AssertEquals('the allowed verdict reaches the heading',
      Format(TasksTrustHeadingFormat, ['shared', TasksTrustTrusted]),
      Surface.Rows[0]);
    AssertEquals('the allowed authority reaches the rows',
      TasksTrustAllowedShared, Surface.Rows[1]);
    View.RenderTrust(Other, Controller.IsTaskTrusted(Other));
    AssertEquals('the prompting verdict reaches the heading',
      Format(TasksTrustHeadingFormat, ['other', TasksTrustUntrusted]),
      Surface.Rows[0]);
    AssertEquals('the prompting authority reaches the rows',
      TasksTrustPromptShared, Surface.Rows[1]);
    AssertEquals('the trust queries spawn nothing extra', 1,
      Processes.CreatedCount);
    Processes.LastRunner.QueueExit(0);
    Controller.Poll;
  finally
    View.Free;
    Controller.Free;
    Removed := RemoveTestTree(Root,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
    AssertTrue('the trust review test tree is removed: ' + FailedPath,
      Removed);
  end;
end;

procedure TTasksViewTests.RenderPreviewNamesTaskWithExecutable;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := '';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('the preview heading names the task',
      Format(TasksPreviewHeadingFormat, ['demo']), Surface.Rows[0]);
    AssertEquals('the preview names the effective executable',
      Format(TasksPreviewExecutableFormat, ['task-exe']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewRowsCarryArgumentsDirectoryAndSecrets;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 2);
  Preview.Arguments[0] := '--check';
  Preview.Arguments[1] := '--fast';
  Preview.ArgumentsText := '--check --fast';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := 'TOKEN';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('the preview keeps the argument boundaries',
      Format(TasksPreviewArgumentsFormat, ['--check --fast']),
      Surface.Rows[2]);
    AssertEquals('the preview names the directory',
      Format(TasksPreviewDirectoryFormat, ['C:\work']),
      Surface.Rows[3]);
    AssertEquals('the preview names the hidden secret positions',
      Format(TasksPreviewSecretsFormat, ['TOKEN']), Surface.Rows[4]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewNamesNoSecretsWhenNothingHides;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := '';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('an empty argument list stays visible',
      TasksPreviewArgumentsNone, Surface.Rows[2]);
    AssertEquals('an empty secret list stays visible',
      TasksPreviewSecretsNone, Surface.Rows[4]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewMirrorsPreviewTaskPlanWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  ErrorText: string;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Preview: TTyTaskPreview;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('plan');
    Task.WorkingDirectory := 'C:\work';
    Controller.AddTask(Task);
    AssertTrue('the preview resolves: ' + ErrorText,
      Controller.PreviewTaskPlan('plan', Preview, ErrorText));
    View.RenderPreview(Preview);
    AssertEquals('the resolved task reaches the heading',
      Format(TasksPreviewHeadingFormat, ['plan']), Surface.Rows[0]);
    AssertEquals('the resolved executable reaches the rows',
      Format(TasksPreviewExecutableFormat, ['task-exe']),
      Surface.Rows[1]);
    AssertEquals('the resolved arguments reach the rows',
      Format(TasksPreviewArgumentsFormat, ['--check']),
      Surface.Rows[2]);
    AssertEquals('the resolved directory reaches the rows',
      Format(TasksPreviewDirectoryFormat, ['C:\work']),
      Surface.Rows[3]);
    AssertEquals('the preview spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a preview reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewRowsNameEnvironmentAndTarget;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := 'TOKEN';
  SetLength(Preview.Resolved.Environment, 2);
  Preview.Resolved.Environment[0].Name := 'EXTRA-PATH';
  Preview.Resolved.Environment[0].Value := 'C:\extra';
  Preview.Resolved.Environment[0].Secret := False;
  Preview.Resolved.Environment[1].Name := 'TOKEN';
  Preview.Resolved.Environment[1].Value := 'hidden-value';
  Preview.Resolved.Environment[1].Secret := True;
  Preview.Resolved.TargetId := 'local-test';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('the preview names the environment overrides',
      Format(TasksPreviewEnvironmentFormat, ['EXTRA-PATH, TOKEN']),
      Surface.Rows[5]);
    AssertEquals('the preview names the execution target',
      Format(TasksPreviewTargetFormat, ['local-test']),
      Surface.Rows[6]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewNamesEmptyEnvironmentAndTarget;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := '';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('an empty environment list stays visible',
      TasksPreviewEnvironmentNone, Surface.Rows[5]);
    AssertEquals('an empty target stays visible',
      TasksPreviewTargetNone, Surface.Rows[6]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewEnvironmentAndTargetMirrorPreviewTaskPlan;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  ErrorText: string;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Preview: TTyTaskPreview;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('env-plan');
    Task.WorkingDirectory := 'C:\work';
    SetLength(Task.Environment, 1);
    Task.Environment[0].Name := 'PLAN-ENV';
    Task.Environment[0].Value := 'plan-value';
    Task.Environment[0].Secret := False;
    Task.TargetId := 'plan-target';
    Controller.AddTask(Task);
    AssertTrue('the preview resolves: ' + ErrorText,
      Controller.PreviewTaskPlan('env-plan', Preview, ErrorText));
    View.RenderPreview(Preview);
    AssertEquals('the resolved environment reaches the rows',
      Format(TasksPreviewEnvironmentFormat, ['PLAN-ENV']),
      Surface.Rows[5]);
    AssertEquals('the resolved target reaches the rows',
      Format(TasksPreviewTargetFormat, ['plan-target']),
      Surface.Rows[6]);
    AssertEquals('a preview with overrides spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a preview with overrides reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewRowsNameProvenance;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := '';
  Preview.Provenance :=
    '${workspaceFolder}=' + VariableOriginName(tvoWorkspace) +
    ', ${target}=' + VariableOriginName(tvoTarget);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('the preview names the variable provenance',
      Format(TasksPreviewProvenanceFormat, [Preview.Provenance]),
      Surface.Rows[7]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewNamesNoProvenanceWhenNothingInterpolates;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := '';
  Preview.Provenance := '';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('a literal preview names no provenance',
      TasksPreviewProvenanceNone, Surface.Rows[7]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewProvenanceMirrorsPreviewTaskPlan;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  ErrorText: string;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Preview: TTyTaskPreview;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('probe-plan');
    Task.Executable := '${workspaceFolder}\tool\run.exe';
    Task.WorkingDirectory := 'C:\work';
    Controller.AddTask(Task);
    AssertTrue('the preview resolves: ' + ErrorText,
      Controller.PreviewTaskPlan('probe-plan', Preview, ErrorText));
    View.RenderPreview(Preview);
    AssertEquals('the resolved provenance reaches the rows',
      Format(TasksPreviewProvenanceFormat, [Preview.Provenance]),
      Surface.Rows[7]);
    AssertTrue('the resolved provenance names the workspace token: ' +
      Preview.Provenance,
      Pos('${workspaceFolder}=' +
        VariableOriginName(tvoWorkspace), Preview.Provenance) > 0);
    AssertEquals('a provenance preview spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a provenance preview reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewRowsNameResolvedValues;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := '';
  Preview.Resolved.Executable := 'C:\tools\run.exe';
  Preview.Resolved.WorkingDirectory := 'C:\resolved-work';
  SetLength(Preview.Resolved.Arguments, 2);
  Preview.Resolved.Arguments[0] := '--check';
  Preview.Resolved.Arguments[1] := '--fast';
  SetLength(Preview.Resolved.Environment, 2);
  Preview.Resolved.Environment[0].Name := 'EXTRA-PATH';
  Preview.Resolved.Environment[0].Value := 'C:\extra';
  Preview.Resolved.Environment[0].Secret := False;
  Preview.Resolved.Environment[1].Name := 'PLAIN-TOKEN';
  Preview.Resolved.Environment[1].Value := 'plain-value';
  Preview.Resolved.Environment[1].Secret := False;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('the preview names the resolved values',
      Format(TasksPreviewValuesFormat, ['C:\tools\run.exe',
        'C:\resolved-work', '--check --fast',
        'EXTRA-PATH=C:\extra, PLAIN-TOKEN=plain-value']),
      Surface.Rows[8]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewValuesKeepSecretPositions;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := 'TOKEN';
  Preview.Resolved.Executable := 'C:\tools\run.exe';
  Preview.Resolved.WorkingDirectory := 'C:\resolved-work';
  SetLength(Preview.Resolved.Arguments, 1);
  Preview.Resolved.Arguments[0] := '--check';
  SetLength(Preview.Resolved.Environment, 2);
  Preview.Resolved.Environment[0].Name := 'EXTRA-PATH';
  Preview.Resolved.Environment[0].Value := 'C:\extra';
  Preview.Resolved.Environment[0].Secret := False;
  Preview.Resolved.Environment[1].Name := 'TOKEN';
  Preview.Resolved.Environment[1].Value := 'hidden-value';
  Preview.Resolved.Environment[1].Secret := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('a secret value stays positional in the values row',
      Format(TasksPreviewValuesFormat, ['C:\tools\run.exe',
        'C:\resolved-work', '--check',
        'EXTRA-PATH=C:\extra, TOKEN=' + TasksPreviewValuesHidden]),
      Surface.Rows[8]);
    AssertTrue('the hidden value never renders in the values row',
      Pos('hidden-value', Surface.Rows[8]) = 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewValuesNameAllValuesWhenNoSecrets;
var
  Preview: TTyTaskPreview;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Preview := Default(TTyTaskPreview);
  Preview.TaskName := 'demo';
  Preview.Executable := 'task-exe';
  SetLength(Preview.Arguments, 0);
  Preview.ArgumentsText := '';
  Preview.WorkingDirectory := 'C:\work';
  Preview.HiddenSecrets := '';
  Preview.Resolved.Executable := 'C:\tools\run.exe';
  Preview.Resolved.WorkingDirectory := 'C:\resolved-work';
  SetLength(Preview.Resolved.Arguments, 0);
  SetLength(Preview.Resolved.Environment, 1);
  Preview.Resolved.Environment[0].Name := 'PLAN-ENV';
  Preview.Resolved.Environment[0].Value := 'plan-value';
  Preview.Resolved.Environment[0].Secret := False;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('a secret-free preview names every value verbatim',
      Format(TasksPreviewValuesFormat, ['C:\tools\run.exe',
        'C:\resolved-work', TasksPreviewValuesNone,
        'PLAN-ENV=plan-value']),
      Surface.Rows[8]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderPreviewValuesMirrorPreviewTaskPlanWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  ErrorText: string;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Preview: TTyTaskPreview;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('values-plan');
    Task.WorkingDirectory := 'C:\work';
    SetLength(Task.Environment, 1);
    Task.Environment[0].Name := 'PLAN-ENV';
    Task.Environment[0].Value := 'plan-value';
    Task.Environment[0].Secret := False;
    Controller.AddTask(Task);
    AssertTrue('the preview resolves: ' + ErrorText,
      Controller.PreviewTaskPlan('values-plan', Preview, ErrorText));
    View.RenderPreview(Preview);
    AssertEquals('one heading plus eight preview rows', 9,
      Surface.Rows.Count);
    AssertEquals('the resolved values reach the rows',
      Format(TasksPreviewValuesFormat, [Preview.Resolved.Executable,
        Preview.Resolved.WorkingDirectory, '--check',
        'PLAN-ENV=plan-value']),
      Surface.Rows[8]);
    AssertEquals('a values preview spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a values preview reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesExecutableTask;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := DemoTask('demo');
  Task.WorkingDirectory := 'C:\work';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the definition heading names the task',
      Format(TasksDefinitionHeadingFormat, ['demo']),
      Surface.Rows[0]);
    AssertEquals('the identity row names the declared executable',
      Format(TasksDefinitionExecutableFormat, ['task-exe']),
      Surface.Rows[1]);
    AssertEquals('the arguments row names the declared arguments',
      Format(TasksDefinitionArgumentsFormat, ['--check']),
      Surface.Rows[2]);
    AssertEquals('the directory row names the declared directory',
      Format(TasksDefinitionDirectoryFormat, ['C:\work']),
      Surface.Rows[3]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesShellTask;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'greet';
  Task.ShellLine := 'echo hello-shell';
  Task.WorkingDirectory := 'C:\work';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the identity row names the declared shell line',
      Format(TasksDefinitionShellFormat, ['echo hello-shell']),
      Surface.Rows[1]);
    AssertEquals('a shell task with no arguments names none',
      TasksDefinitionArgumentsNone, Surface.Rows[2]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesCommandTask;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'with-command';
  Task.Command := 'build.project';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the identity row names the declared command',
      Format(TasksDefinitionCommandFormat, ['build.project']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoArgumentsWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('an argument-free task names none',
      TasksDefinitionArgumentsNone, Surface.Rows[2]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared');
    Task.WorkingDirectory := 'C:\work';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared executable reaches the rows',
      Format(TasksDefinitionExecutableFormat, ['task-exe']),
      Surface.Rows[1]);
    AssertEquals('a definition review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a definition review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesMatchersWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'with-matchers';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Matchers, 2);
  Task.Matchers[0].Name := 'fpc-error';
  Task.Matchers[0].Pattern := 'Error: ';
  Task.Matchers[1].Name := 'generic';
  Task.Matchers[1].Pattern := 'FAILED';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the matchers row names both in declared order',
      Format(TasksDefinitionMatchersFormat, ['fpc-error, generic']),
      Surface.Rows[4]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoMatchersWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-matchers';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a matcher-free task names none',
      TasksDefinitionMatchersNone, Surface.Rows[4]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionMatchersMirrorTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-matchers');
    Task.WorkingDirectory := 'C:\work';
    SetLength(Task.Matchers, 2);
    Task.Matchers[0].Name := 'fpc-error';
    Task.Matchers[0].Pattern := 'Error: ';
    Task.Matchers[1].Name := 'generic';
    Task.Matchers[1].Pattern := 'FAILED';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-matchers', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared matchers reach the rows',
      Format(TasksDefinitionMatchersFormat, ['fpc-error, generic']),
      Surface.Rows[4]);
    AssertEquals('a matchers review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a matchers review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesReadinessWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'with-readiness';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Readiness.Pattern := 'ready';
  Task.Readiness.TimeoutMs := 5000;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the readiness row names both slots',
      Format(TasksDefinitionReadinessFormat,
        ['pattern ready, timeout 5000 ms, port none']),
      Surface.Rows[5]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesReadinessWithoutTimeout;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'pattern-only';
  Task.Executable := 'task-exe';
  Task.Readiness.Pattern := 'ready';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a pattern without a timeout names no timeout',
      Format(TasksDefinitionReadinessFormat,
        ['pattern ready, timeout none, port none']),
      Surface.Rows[5]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesReadinessTimeoutWithoutPattern;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'timeout-only';
  Task.Executable := 'task-exe';
  Task.Readiness.TimeoutMs := 5000;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a timeout without a pattern names no pattern',
      Format(TasksDefinitionReadinessFormat,
        ['pattern none, timeout 5000 ms, port none']),
      Surface.Rows[5]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesReadinessPortWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'port-only';
  Task.Executable := 'task-exe';
  Task.Readiness.Port := 48127;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a port without pattern or timeout names both as none',
      Format(TasksDefinitionReadinessFormat,
        ['pattern none, timeout none, port 48127']),
      Surface.Rows[5]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoReadinessWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-readiness';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a rule-free task names none',
      TasksDefinitionReadinessNone, Surface.Rows[5]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionReadinessMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-readiness');
    Task.WorkingDirectory := 'C:\work';
    Task.Readiness.Pattern := 'ready';
    Task.Readiness.TimeoutMs := 5000;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-readiness', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared rule reaches the rows',
      Format(TasksDefinitionReadinessFormat,
        ['pattern ready, timeout 5000 ms, port none']),
      Surface.Rows[5]);
    AssertEquals('a readiness review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a readiness review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesInputsWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'with-inputs';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Inputs, 2);
  Task.Inputs[0].Name := 'target';
  Task.Inputs[1].Name := 'mode';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the inputs row names both in declared order',
      Format(TasksDefinitionInputsFormat, ['target, mode']),
      Surface.Rows[6]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesInputsWithoutLeakingDefaults;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'secret-input';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'token';
  Task.Inputs[0].Prompt := 'MAGIC-PROMPT-ZZZ';
  Task.Inputs[0].DefaultValue := 'MAGIC-DEFAULT-ZZZ';
  Task.Inputs[0].Required := True;
  Task.Inputs[0].Kind := tikPassword;
  SetLength(Task.Inputs[0].Options, 1);
  Task.Inputs[0].Options[0] := 'MAGIC-OPTION-ZZZ';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a password input with a default still renders only its name',
      Format(TasksDefinitionInputsFormat, ['token']),
      Surface.Rows[6]);
    AssertTrue('the inputs row carries no prompt text',
      Pos('MAGIC-PROMPT-ZZZ', Surface.Rows[6]) = 0);
    AssertTrue('the inputs row carries no default text',
      Pos('MAGIC-DEFAULT-ZZZ', Surface.Rows[6]) = 0);
    AssertTrue('the inputs row carries no option text',
      Pos('MAGIC-OPTION-ZZZ', Surface.Rows[6]) = 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesInputsWithMixedKinds;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'mixed-inputs';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Inputs, 4);
  Task.Inputs[0].Name := 'target';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[1].Name := 'token';
  Task.Inputs[1].Kind := tikPassword;
  Task.Inputs[2].Name := 'mode';
  Task.Inputs[2].Kind := tikSingleChoice;
  Task.Inputs[3].Name := 'flags';
  Task.Inputs[3].Kind := tikMultipleChoice;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the inputs row names every kind in declared order',
      Format(TasksDefinitionInputsFormat, ['target, token, mode, flags']),
      Surface.Rows[6]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoInputsWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-inputs';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('an input-free task names none',
      TasksDefinitionInputsNone, Surface.Rows[6]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionInputsMirrorTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-inputs');
    Task.WorkingDirectory := 'C:\work';
    SetLength(Task.Inputs, 2);
    Task.Inputs[0].Name := 'target';
    Task.Inputs[0].Prompt := 'MAGIC-PROMPT-ZZZ';
    Task.Inputs[1].Name := 'mode';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-inputs', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared inputs reach the rows',
      Format(TasksDefinitionInputsFormat, ['target, mode']),
      Surface.Rows[6]);
    AssertEquals('an inputs review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('an inputs review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesTerminalWhenDemanded;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'pty-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.RequiresPty := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a PTY-demanding task names pty',
      TasksDefinitionTerminalPty, Surface.Rows[7]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesPipeWhenUndemanded;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'pipe-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without the demand names pipe',
      TasksDefinitionTerminalPipe, Surface.Rows[7]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionTerminalMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-terminal');
    Task.WorkingDirectory := 'C:\work';
    Task.RequiresPty := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-terminal', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared demand reaches the rows',
      TasksDefinitionTerminalPty, Surface.Rows[7]);
    AssertEquals('a terminal review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a terminal review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesAutoRunWhenGranted;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'autorun-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.AutoRun := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a granted task names the auto-run grant',
      TasksDefinitionAutoRunGranted, Surface.Rows[8]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoAutoRunWhenUngranted;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'manual-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.AutoRun := False;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without the grant names no auto-run',
      TasksDefinitionAutoRunNone, Surface.Rows[8]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionAutoRunMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-autorun');
    Task.WorkingDirectory := 'C:\work';
    Task.AutoRun := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-autorun', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared grant reaches the rows',
      TasksDefinitionAutoRunGranted, Surface.Rows[8]);
    AssertEquals('an auto-run review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('an auto-run review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnOpenWhenRequested;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'onopen-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnOpen := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a requested task names the on-open request',
      TasksDefinitionOnOpenRequested, Surface.Rows[9]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoOnOpenWhenUnrequested;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'manual-open-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnOpen := False;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without the request names no on-open',
      TasksDefinitionOnOpenNone, Surface.Rows[9]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionOnOpenMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-onopen');
    Task.WorkingDirectory := 'C:\work';
    Task.OnOpen := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-onopen', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared request reaches the rows',
      TasksDefinitionOnOpenRequested, Surface.Rows[9]);
    AssertEquals('an on-open review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('an on-open review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveWhenRequested;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'onsave-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSave := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a requested task names the on-save request',
      TasksDefinitionOnSaveRequested, Surface.Rows[10]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoOnSaveWhenUnrequested;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'manual-save-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSave := False;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without the request names no on-save',
      TasksDefinitionOnSaveNone, Surface.Rows[10]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionOnSaveMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-onsave');
    Task.WorkingDirectory := 'C:\work';
    Task.OnSave := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-onsave', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared request reaches the rows',
      TasksDefinitionOnSaveRequested, Surface.Rows[10]);
    AssertEquals('an on-save review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('an on-save review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveDebounceNoneWhenZero;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'debounce-none-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.DebounceMs := 0;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a zero debounce names no debounce',
      TasksDefinitionOnSaveDebounceNone, Surface.Rows[11]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveDebounceWhenTimed;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'debounce-timed-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.DebounceMs := 500;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a timed debounce names its delay',
      Format(TasksDefinitionOnSaveDebounceFormat, ['500 ms']),
      Surface.Rows[11]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveReentryVariants;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'reentry-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task.OnSaveBehavior.Reentry := torSkip;
    View.RenderDefinition(Task);
    AssertEquals('skip reentry names itself',
      TasksDefinitionOnSaveReentrySkip, Surface.Rows[12]);
    Task.OnSaveBehavior.Reentry := torQueue;
    View.RenderDefinition(Task);
    AssertEquals('queue reentry names itself',
      TasksDefinitionOnSaveReentryQueue, Surface.Rows[12]);
    Task.OnSaveBehavior.Reentry := torRestart;
    View.RenderDefinition(Task);
    AssertEquals('restart reentry names itself',
      TasksDefinitionOnSaveReentryRestart, Surface.Rows[12]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveConcurrencyWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'concurrency-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.MaxParallel := 3;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('the concurrency names its limit',
      Format(TasksDefinitionOnSaveConcurrencyFormat, [3]),
      Surface.Rows[13]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveDurationNoneWhenZero;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'duration-none-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.MaxDurationMs := 0;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a zero duration names no limit',
      TasksDefinitionOnSaveDurationNone, Surface.Rows[14]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveDurationWhenTimed;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'duration-timed-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.MaxDurationMs := 2000;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a timed duration names its limit',
      Format(TasksDefinitionOnSaveDurationFormat, ['2000 ms']),
      Surface.Rows[14]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveCancelWhenSet;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'cancel-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.CancelRunning := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('cancelling names itself',
      TasksDefinitionOnSaveCancelRunning, Surface.Rows[15]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOnSaveKeepWhenUnset;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'keep-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.OnSaveBehavior.CancelRunning := False;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('keeping names itself',
      TasksDefinitionOnSaveKeepRunning, Surface.Rows[15]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionOnSaveBehaviorMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-behavior');
    Task.WorkingDirectory := 'C:\work';
    Task.OnSaveBehavior.DebounceMs := 500;
    Task.OnSaveBehavior.Reentry := torQueue;
    Task.OnSaveBehavior.MaxParallel := 3;
    Task.OnSaveBehavior.MaxDurationMs := 2000;
    Task.OnSaveBehavior.CancelRunning := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-behavior', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared debounce reaches the rows',
      Format(TasksDefinitionOnSaveDebounceFormat, ['500 ms']),
      Surface.Rows[11]);
    AssertEquals('the declared reentry reaches the rows',
      TasksDefinitionOnSaveReentryQueue, Surface.Rows[12]);
    AssertEquals('the declared concurrency reaches the rows',
      Format(TasksDefinitionOnSaveConcurrencyFormat, [3]),
      Surface.Rows[13]);
    AssertEquals('the declared duration reaches the rows',
      Format(TasksDefinitionOnSaveDurationFormat, ['2000 ms']),
      Surface.Rows[14]);
    AssertEquals('the declared cancellation reaches the rows',
      TasksDefinitionOnSaveCancelRunning, Surface.Rows[15]);
    AssertEquals('a behavior review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a behavior review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoEnvironmentWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-environment';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('an environment-free task names none',
      TasksDefinitionEnvironmentNone, Surface.Rows[16]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesEnvironmentWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'env-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Environment, 2);
  Task.Environment[0].Name := 'PATH';
  Task.Environment[0].Value := 'C:\bin';
  Task.Environment[1].Name := 'TOKEN';
  Task.Environment[1].Value := 'plain';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with environment names its names',
      Format(TasksDefinitionEnvironmentFormat, ['PATH, TOKEN']),
      Surface.Rows[16]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionEnvironmentWithoutLeakingValues;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'secret-environment';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.Environment, 2);
  Task.Environment[0].Name := 'MODE';
  Task.Environment[0].Value := 'MAGIC-VALUE-ZZZ';
  Task.Environment[1].Name := 'TOKEN';
  Task.Environment[1].Value := 'MAGIC-SECRET-ZZZ';
  Task.Environment[1].Secret := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('an environment row names only names',
      Format(TasksDefinitionEnvironmentFormat, ['MODE, TOKEN']),
      Surface.Rows[16]);
    AssertTrue('the environment row carries no value text',
      Pos('MAGIC-VALUE-ZZZ', Surface.Rows[16]) = 0);
    AssertTrue('the environment row carries no secret text',
      Pos('MAGIC-SECRET-ZZZ', Surface.Rows[16]) = 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionEnvironmentMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-environment');
    Task.WorkingDirectory := 'C:\work';
    SetLength(Task.Environment, 2);
    Task.Environment[0].Name := 'PATH';
    Task.Environment[0].Value := 'C:\bin';
    Task.Environment[1].Name := 'TOKEN';
    Task.Environment[1].Value := 'MAGIC-SECRET-ZZZ';
    Task.Environment[1].Secret := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-environment', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared environment reaches the rows',
      Format(TasksDefinitionEnvironmentFormat, ['PATH, TOKEN']),
      Surface.Rows[16]);
    AssertTrue('the mirrored row carries no secret text',
      Pos('MAGIC-SECRET-ZZZ', Surface.Rows[16]) = 0);
    AssertEquals('an environment review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('an environment review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoTargetWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-target';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a target-free task names none',
      TasksDefinitionTargetNone, Surface.Rows[17]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesTargetWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'target-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.TargetId := 'lab';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with a target names its id',
      Format(TasksDefinitionTargetFormat, ['lab']),
      Surface.Rows[17]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionTargetNamesUnknownIdVerbatim;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'unknown-target';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.TargetId := 'ghost-target';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('an unknown target still names verbatim',
      Format(TasksDefinitionTargetFormat, ['ghost-target']),
      Surface.Rows[17]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionTargetMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-target');
    Task.WorkingDirectory := 'C:\work';
    Task.TargetId := 'lab';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-target', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared target reaches the rows',
      Format(TasksDefinitionTargetFormat, ['lab']),
      Surface.Rows[17]);
    AssertEquals('a target review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a target review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoDependsWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-depends';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a depends-free task names none',
      TasksDefinitionDependsNone, Surface.Rows[18]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesDependsWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'depends-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'build';
  Task.DependsOn[1] := 'lint';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with depends names its names',
      Format(TasksDefinitionDependsFormat, ['build, lint']),
      Surface.Rows[18]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionDependsPreservesDeclaredOrder;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'ordered-depends';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  SetLength(Task.DependsOn, 3);
  Task.DependsOn[0] := 'zeta';
  Task.DependsOn[1] := 'alpha';
  Task.DependsOn[2] := 'middle';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('depends keep declared order verbatim',
      Format(TasksDefinitionDependsFormat, ['zeta, alpha, middle']),
      Surface.Rows[18]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionDependsMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-depends');
    Task.WorkingDirectory := 'C:\work';
    SetLength(Task.DependsOn, 2);
    Task.DependsOn[0] := 'ghost-one';
    Task.DependsOn[1] := 'ghost-two';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-depends', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared depends reach the rows',
      Format(TasksDefinitionDependsFormat, ['ghost-one, ghost-two']),
      Surface.Rows[18]);
    AssertEquals('a depends review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a depends review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesProvenanceWhenBare;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-provenance';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a bare task names its origin',
      Format(TasksDefinitionProvenanceFormat, ['user']),
      Surface.Rows[19]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesProvenanceWithGroupWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'grouped-provenance';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Origin := ttoWorkspace;
  Task.Group := 'team';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a grouped task names its origin and group',
      Format(TasksDefinitionProvenanceFormat, ['workspace/team']),
      Surface.Rows[19]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionProvenancePreservesGroupVerbatim;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'verbatim-provenance';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Origin := ttoExtension;
  Task.Group := 'My-Team_01';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('provenance keeps the group verbatim',
      Format(TasksDefinitionProvenanceFormat, ['extension/My-Team_01']),
      Surface.Rows[19]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionProvenanceMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-provenance');
    Task.WorkingDirectory := 'C:\work';
    Task.Origin := ttoWorkspace;
    Task.Group := 'ghost-group';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-provenance', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared provenance reaches the rows',
      Format(TasksDefinitionProvenanceFormat, ['workspace/ghost-group']),
      Surface.Rows[19]);
    AssertEquals('a provenance review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a provenance review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoDescriptionWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-description';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a description-free task names none',
      TasksDefinitionDescriptionNone, Surface.Rows[20]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesDescriptionWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'described-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.Description := 'Rebuild the index before lunch.';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with a description names it verbatim',
      Format(TasksDefinitionDescriptionFormat,
        ['Rebuild the index before lunch.']),
      Surface.Rows[20]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionDescriptionMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-description');
    Task.WorkingDirectory := 'C:\work';
    Task.Description := 'Ship the ghost build.';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-description', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared description reaches the rows',
      Format(TasksDefinitionDescriptionFormat,
        ['Ship the ghost build.']),
      Surface.Rows[20]);
    AssertEquals('a description review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a description review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoContextWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'bare-context';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a context-free task names none',
      TasksDefinitionContextNone, Surface.Rows[21]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesContextWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'context-task';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := 'C:\work';
  Task.ContextExpression := 'workspaceHasFolder';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with a context names it verbatim',
      Format(TasksDefinitionContextFormat,
        ['workspaceHasFolder']),
      Surface.Rows[21]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionContextMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-context');
    Task.WorkingDirectory := 'C:\work';
    Task.ContextExpression := 'ghostHasFolder';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-context', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared context reaches the rows',
      Format(TasksDefinitionContextFormat,
        ['ghostHasFolder']),
      Surface.Rows[21]);
    AssertEquals('a context review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a context review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesProcessTypeWhenExecutable;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'process-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('an executable task names the process type',
      TasksDefinitionTypeProcess, Surface.Rows[22]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesShellTypeWhenShellLine;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'shell-task';
  Task.ShellLine := 'echo hi';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a shell task names the shell type',
      TasksDefinitionTypeShell, Surface.Rows[22]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesContributedTypeWhenCommand;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'contributed-task';
  Task.Command := 'ghost-command';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a command task names the contributed type',
      TasksDefinitionTypeContributed, Surface.Rows[22]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionTypeMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-type');
    Task.Executable := '';
    Task.ShellLine := 'ghost-shell';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-type', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared type reaches the rows',
      TasksDefinitionTypeShell,
      Surface.Rows[22]);
    AssertEquals('a type review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a type review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoDependencyOrderWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'order-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without an order names none',
      TasksDefinitionDependencyOrderNone, Surface.Rows[23]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesDependencyOrderWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'order-task';
  Task.Executable := 'task-exe';
  Task.DependencyOrder := 'sequential';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with an order names it verbatim',
      Format(TasksDefinitionDependencyOrderFormat,
        ['sequential']),
      Surface.Rows[23]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionDependencyOrderMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-order');
    Task.DependencyOrder := 'ghost-sequence';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-order', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared order reaches the rows',
      Format(TasksDefinitionDependencyOrderFormat,
        ['ghost-sequence']),
      Surface.Rows[23]);
    AssertEquals('an order review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('an order review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoPresentationWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'presentation-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without a policy names none',
      TasksDefinitionPresentationNone, Surface.Rows[24]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesPresentationWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'presentation-task';
  Task.Executable := 'task-exe';
  Task.PresentationPolicy := 'reveal-never';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with a policy names it verbatim',
      Format(TasksDefinitionPresentationFormat,
        ['reveal-never']),
      Surface.Rows[24]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionPresentationMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-presentation');
    Task.PresentationPolicy := 'ghost-reveal';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-presentation', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared policy reaches the rows',
      Format(TasksDefinitionPresentationFormat,
        ['ghost-reveal']),
      Surface.Rows[24]);
    AssertEquals('a policy review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a policy review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoCancellationWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'cancellation-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without a policy names none',
      TasksDefinitionCancellationNone, Surface.Rows[25]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesCancellationWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'cancellation-task';
  Task.Executable := 'task-exe';
  Task.CancellationPolicy := 'terminate-tree';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with a policy names it verbatim',
      Format(TasksDefinitionCancellationFormat,
        ['terminate-tree']),
      Surface.Rows[25]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionCancellationMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-cancellation');
    Task.CancellationPolicy := 'ghost-terminate';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-cancellation', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared policy reaches the rows',
      Format(TasksDefinitionCancellationFormat,
        ['ghost-terminate']),
      Surface.Rows[25]);
    AssertEquals('a policy review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a policy review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoRestartWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'restart-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without a policy names none',
      TasksDefinitionRestartNone, Surface.Rows[26]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesRestartWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'restart-task';
  Task.Executable := 'task-exe';
  Task.RestartPolicy := 'retry-once';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with a policy names it verbatim',
      Format(TasksDefinitionRestartFormat,
        ['retry-once']),
      Surface.Rows[26]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionRestartMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-restart');
    Task.RestartPolicy := 'ghost-retry';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-restart', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared policy reaches the rows',
      Format(TasksDefinitionRestartFormat,
        ['ghost-retry']),
      Surface.Rows[26]);
    AssertEquals('a policy review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a policy review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoResourcesWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'resources-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without resources names none',
      TasksDefinitionResourcesNone, Surface.Rows[27]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesResourcesWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'resources-task';
  Task.Executable := 'task-exe';
  SetLength(Task.DeclaredResources, 2);
  Task.DeclaredResources[0] := 'port:8080';
  Task.DeclaredResources[1] := 'gpu:0';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with resources names them verbatim',
      Format(TasksDefinitionResourcesFormat,
        ['port:8080, gpu:0']),
      Surface.Rows[27]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionResourcesMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-resources');
    SetLength(Task.DeclaredResources, 1);
    Task.DeclaredResources[0] := 'ghost-port';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-resources', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared resources reach the rows',
      Format(TasksDefinitionResourcesFormat,
        ['ghost-port']),
      Surface.Rows[27]);
    AssertEquals('a resources review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a resources review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoGroupWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'group-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without group names none',
      TasksDefinitionGroupNone, Surface.Rows[28]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesGroupWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'group-task';
  Task.Executable := 'task-exe';
  Task.Group := 'build';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with group names it verbatim',
      Format(TasksDefinitionGroupFormat, ['build']),
      Surface.Rows[28]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionGroupMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-group');
    Task.Group := 'ghost-group';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-group', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared group reaches the rows',
      Format(TasksDefinitionGroupFormat, ['ghost-group']),
      Surface.Rows[28]);
    AssertEquals('a group review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a group review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoDefaultRoleWhenUnflagged;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'group-task';
  Task.Executable := 'task-exe';
  Task.Group := 'build';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('an unflagged task names no default role',
      TasksDefinitionDefaultGroupNone, Surface.Rows[29]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesDefaultInGroupWhenFlagged;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'group-task';
  Task.Executable := 'task-exe';
  Task.Group := 'build';
  Task.DefaultInGroup := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('a flagged task names its default role verbatim',
      Format(TasksDefinitionDefaultGroupFormat, ['build']),
      Surface.Rows[29]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionDefaultRoleMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-default');
    Task.Group := 'ghost-group';
    Task.DefaultInGroup := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-default', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared default role reaches the rows',
      Format(TasksDefinitionDefaultGroupFormat, ['ghost-group']),
      Surface.Rows[29]);
    AssertEquals('a default-role review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a default-role review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesForegroundWhenUnset;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'background-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without background names foreground',
      TasksDefinitionBackgroundForeground, Surface.Rows[30]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesBackgroundWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'background-task';
  Task.Executable := 'task-exe';
  Task.Background := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a background task names it verbatim',
      TasksDefinitionBackgroundBackground, Surface.Rows[30]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionBackgroundMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-background');
    Task.Background := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-background', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared background reaches the rows',
      TasksDefinitionBackgroundBackground, Surface.Rows[30]);
    AssertEquals('a background review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a background review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoLabelWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'label-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without label names none',
      TasksDefinitionLabelNone, Surface.Rows[31]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesLabelWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'label-task';
  Task.Executable := 'task-exe';
  Task.LabelText := 'Build all';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a labelled task names it verbatim',
      Format(TasksDefinitionLabelFormat, ['Build all']), Surface.Rows[31]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionLabelMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-label');
    Task.LabelText := 'Build all';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-label', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared label reaches the rows',
      Format(TasksDefinitionLabelFormat, ['Build all']), Surface.Rows[31]);
    AssertEquals('a label review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a label review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoIdWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without id names none',
      TasksDefinitionIdNone, Surface.Rows[32]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesIdWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'id-task';
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a named task names its id verbatim',
      Format(TasksDefinitionIdFormat, ['id-task']), Surface.Rows[32]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionIdMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-id');
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-id', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared id reaches the rows',
      Format(TasksDefinitionIdFormat, ['declared-id']), Surface.Rows[32]);
    AssertEquals('an id review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('an id review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesNoCloseWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without a policy names none',
      TasksDefinitionCloseNone, Surface.Rows[33]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesCloseWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'close-task';
  Task.Executable := 'task-exe';
  Task.ClosePolicy := 'terminate-tree';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with a policy names it verbatim',
      Format(TasksDefinitionCloseFormat,
        ['terminate-tree']),
      Surface.Rows[33]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionCloseMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-close');
    Task.ClosePolicy := 'ghost-terminate';
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-close', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared policy reaches the rows',
      Format(TasksDefinitionCloseFormat,
        ['ghost-terminate']),
      Surface.Rows[33]);
    AssertEquals('a policy review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a policy review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesOwnedWhenUndetached;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Executable := 'task-exe';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task without the grant names owned',
      TasksDefinitionDetachedOwned, Surface.Rows[34]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionNamesAllowedWhenDetached;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  View: TTyTasksView;
begin
  Task := Default(TTyTask);
  Task.Name := 'detached-task';
  Task.Executable := 'task-exe';
  Task.AllowDetached := True;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderDefinition(Task);
    AssertEquals('one heading plus thirty-four declaration rows', 35,
      Surface.Rows.Count);
    AssertEquals('a task with the grant names allowed',
      TasksDefinitionDetachedAllowed, Surface.Rows[34]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderDefinitionDetachedMirrorsTryFindTaskWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Found: TTyTask;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Task: TTyTask;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Task := DemoTask('declared-detached');
    Task.AllowDetached := True;
    Controller.AddTask(Task);
    AssertTrue('the declared task is found',
      Controller.TryFindTask('declared-detached', Found));
    View.RenderDefinition(Found);
    AssertEquals('the declared grant reaches the rows',
      TasksDefinitionDetachedAllowed, Surface.Rows[34]);
    AssertEquals('a grant review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a grant review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderHooksNamesNoneWhenEmpty;
var
  Build: TTyBuildHooks;
  Debug: TTyDebugHooks;
  Deploy: TTyDeployHooks;
  Launch: TTyLaunchHooks;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Build := Default(TTyBuildHooks);
  Launch := Default(TTyLaunchHooks);
  Deploy := Default(TTyDeployHooks);
  Debug := Default(TTyDebugHooks);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderHooks(Build, Launch, Deploy, Debug);
    AssertEquals('one heading plus seven hook rows', 8,
      Surface.Rows.Count);
    AssertEquals('the hooks heading names itself',
      TasksHooksHeading, Surface.Rows[0]);
    AssertEquals('an empty pre-build hook names none',
      TasksHooksBuildPreNone, Surface.Rows[1]);
    AssertEquals('an empty post-build hook names none',
      TasksHooksBuildPostNone, Surface.Rows[2]);
    AssertEquals('an empty pre-launch hook names none',
      TasksHooksLaunchPreNone, Surface.Rows[3]);
    AssertEquals('an empty post-run hook names none',
      TasksHooksLaunchPostNone, Surface.Rows[4]);
    AssertEquals('an empty pre-deploy hook names none',
      TasksHooksDeployPreNone, Surface.Rows[5]);
    AssertEquals('an empty post-deploy hook names none',
      TasksHooksDeployPostNone, Surface.Rows[6]);
    AssertEquals('an empty post-debug hook names none',
      TasksHooksDebugPostNone, Surface.Rows[7]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderHooksNamesDeclaredHooksVerbatim;
var
  Build: TTyBuildHooks;
  Debug: TTyDebugHooks;
  Deploy: TTyDeployHooks;
  Launch: TTyLaunchHooks;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Build := Default(TTyBuildHooks);
  Launch := Default(TTyLaunchHooks);
  Deploy := Default(TTyDeployHooks);
  Debug := Default(TTyDebugHooks);
  Build.PreBuildTask := 'build-prep';
  Build.PostBuildTask := 'build-close';
  Launch.PreLaunchTask := 'launch-prep';
  Launch.PostRunTask := 'run-close';
  Deploy.PreDeployTask := 'deploy-prep';
  Deploy.PostDeployTask := 'deploy-close';
  Debug.PostDebugTask := 'debug-close';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderHooks(Build, Launch, Deploy, Debug);
    AssertEquals('one heading plus seven hook rows', 8,
      Surface.Rows.Count);
    AssertEquals('a declared pre-build hook names its task',
      Format(TasksHooksBuildPreFormat, ['build-prep']),
      Surface.Rows[1]);
    AssertEquals('a declared post-build hook names its task',
      Format(TasksHooksBuildPostFormat, ['build-close']),
      Surface.Rows[2]);
    AssertEquals('a declared pre-launch hook names its task',
      Format(TasksHooksLaunchPreFormat, ['launch-prep']),
      Surface.Rows[3]);
    AssertEquals('a declared post-run hook names its task',
      Format(TasksHooksLaunchPostFormat, ['run-close']),
      Surface.Rows[4]);
    AssertEquals('a declared pre-deploy hook names its task',
      Format(TasksHooksDeployPreFormat, ['deploy-prep']),
      Surface.Rows[5]);
    AssertEquals('a declared post-deploy hook names its task',
      Format(TasksHooksDeployPostFormat, ['deploy-close']),
      Surface.Rows[6]);
    AssertEquals('a declared post-debug hook names its task',
      Format(TasksHooksDebugPostFormat, ['debug-close']),
      Surface.Rows[7]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderHooksKeepsPartialDeclarations;
var
  Build: TTyBuildHooks;
  Debug: TTyDebugHooks;
  Deploy: TTyDeployHooks;
  Launch: TTyLaunchHooks;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  Build := Default(TTyBuildHooks);
  Launch := Default(TTyLaunchHooks);
  Deploy := Default(TTyDeployHooks);
  Debug := Default(TTyDebugHooks);
  Build.PreBuildTask := 'only-pre';
  Deploy.PostDeployTask := 'Only-Post_01';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderHooks(Build, Launch, Deploy, Debug);
    AssertEquals('one heading plus seven hook rows', 8,
      Surface.Rows.Count);
    AssertEquals('a declared hook names its task verbatim',
      Format(TasksHooksBuildPreFormat, ['only-pre']),
      Surface.Rows[1]);
    AssertEquals('an empty hook keeps its none row',
      TasksHooksBuildPostNone, Surface.Rows[2]);
    AssertEquals('a declared hook keeps its case verbatim',
      Format(TasksHooksDeployPostFormat, ['Only-Post_01']),
      Surface.Rows[6]);
    AssertEquals('an empty debug hook keeps its none row',
      TasksHooksDebugPostNone, Surface.Rows[7]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderHooksMirrorsControllerGettersWithZeroSpawns;
var
  Build: TTyBuildHooks;
  Controller: TAppController;
  Debug: TTyDebugHooks;
  Deploy: TTyDeployHooks;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Launch: TTyLaunchHooks;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Build := Default(TTyBuildHooks);
    Launch := Default(TTyLaunchHooks);
    Deploy := Default(TTyDeployHooks);
    Debug := Default(TTyDebugHooks);
    Build.PreBuildTask := 'ghost-pre';
    Deploy.PostDeployTask := 'ghost-post';
    Debug.PostDebugTask := 'ghost-debug';
    Controller.SetBuildHooks(Build);
    Controller.SetLaunchHooks(Launch);
    Controller.SetDeployHooks(Deploy);
    Controller.SetDebugHooks(Debug);
    View.RenderHooks(Controller.BuildHooks, Controller.LaunchHooks,
      Controller.DeployHooks, Controller.DebugHooks);
    AssertEquals('the declared hooks reach the rows',
      Format(TasksHooksBuildPreFormat, ['ghost-pre']),
      Surface.Rows[1]);
    AssertEquals('the declared hooks reach the rows',
      Format(TasksHooksDeployPostFormat, ['ghost-post']),
      Surface.Rows[6]);
    AssertEquals('the declared debug hook reaches the rows',
      Format(TasksHooksDebugPostFormat, ['ghost-debug']),
      Surface.Rows[7]);
    AssertEquals('a hooks review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a hooks review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesNoneWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 0);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one none row', 2,
      Surface.Rows.Count);
    AssertEquals('the tools heading names itself',
      TasksToolsHeading, Surface.Rows[0]);
    AssertEquals('an empty tool list names none',
      TasksToolsNone, Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesDeclaredToolsVerbatim;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 2);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[1] := Default(TTyExternalTool);
  Tools[1].Name := 'tool-deploy';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus two tool rows', 3,
      Surface.Rows.Count);
    AssertEquals('a declared tool names itself',
      Format(TasksToolsToolFormat, ['tool-lint']),
      Surface.Rows[1]);
    AssertEquals('a declared tool names itself',
      Format(TasksToolsToolFormat, ['tool-deploy']),
      Surface.Rows[2]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsPreservesDeclaredOrder;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 3);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'zeta';
  Tools[1] := Default(TTyExternalTool);
  Tools[1].Name := 'alpha';
  Tools[2] := Default(TTyExternalTool);
  Tools[2].Name := 'Mid_01';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus three tool rows', 4,
      Surface.Rows.Count);
    AssertEquals('the first tool keeps its place',
      Format(TasksToolsToolFormat, ['zeta']),
      Surface.Rows[1]);
    AssertEquals('the second tool keeps its place',
      Format(TasksToolsToolFormat, ['alpha']),
      Surface.Rows[2]);
    AssertEquals('a declared tool keeps its case verbatim',
      Format(TasksToolsToolFormat, ['Mid_01']),
      Surface.Rows[3]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesTitleWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared title reaches the row; ' + Surface.Rows[1],
      Pos('Lint the workspace', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsTitleWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('an untitled row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesIconWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Icon := 'star';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared icon reaches the row; ' + Surface.Rows[1],
      Pos('star', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsIconWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('an iconless row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesOriginWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Origin := ttoImported;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared origin reaches the row; ' + Surface.Rows[1],
      Pos('imported', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsOriginWhenUser;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Tools[0].Icon := 'star';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('a user row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']) +
      Format(TasksToolsIconSuffixFormat, ['star']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesContextWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].ContextExpression := 'pascal-source';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared context reaches the row; ' + Surface.Rows[1],
      Pos('pascal-source', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsContextWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Tools[0].Icon := 'star';
  Tools[0].Origin := ttoImported;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('a contextless row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']) +
      Format(TasksToolsIconSuffixFormat, ['star']) +
      Format(TasksToolsOriginSuffixFormat, ['imported']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesInputWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].InputPolicy := 'active-file';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared input policy reaches the row; ' + Surface.Rows[1],
      Pos('active-file', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsInputWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Tools[0].Icon := 'star';
  Tools[0].Origin := ttoImported;
  Tools[0].ContextExpression := 'pascal-source';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('an inputless row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']) +
      Format(TasksToolsIconSuffixFormat, ['star']) +
      Format(TasksToolsOriginSuffixFormat, ['imported']) +
      Format(TasksToolsContextSuffixFormat, ['pascal-source']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesOutputWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].OutputPolicy := 'display';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared output policy reaches the row; ' + Surface.Rows[1],
      Pos('display', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsOutputWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Tools[0].Icon := 'star';
  Tools[0].Origin := ttoImported;
  Tools[0].ContextExpression := 'pascal-source';
  Tools[0].InputPolicy := 'active-file';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('an outputless row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']) +
      Format(TasksToolsIconSuffixFormat, ['star']) +
      Format(TasksToolsOriginSuffixFormat, ['imported']) +
      Format(TasksToolsContextSuffixFormat, ['pascal-source']) +
      Format(TasksToolsInputSuffixFormat, ['active-file']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesPresentationWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].PresentationPolicy := 'reveal-always';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared presentation policy reaches the row; ' + Surface.Rows[1],
      Pos('reveal-always', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsPresentationWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Tools[0].Icon := 'star';
  Tools[0].Origin := ttoImported;
  Tools[0].ContextExpression := 'pascal-source';
  Tools[0].InputPolicy := 'active-file';
  Tools[0].OutputPolicy := 'display';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('a presentationless row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']) +
      Format(TasksToolsIconSuffixFormat, ['star']) +
      Format(TasksToolsOriginSuffixFormat, ['imported']) +
      Format(TasksToolsContextSuffixFormat, ['pascal-source']) +
      Format(TasksToolsInputSuffixFormat, ['active-file']) +
      Format(TasksToolsOutputSuffixFormat, ['display']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesPlacementWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Placement := 'menu-tools';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared placement reaches the row; ' + Surface.Rows[1],
      Pos('menu-tools', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsPlacementWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Tools[0].Icon := 'star';
  Tools[0].Origin := ttoImported;
  Tools[0].ContextExpression := 'pascal-source';
  Tools[0].InputPolicy := 'active-file';
  Tools[0].OutputPolicy := 'display';
  Tools[0].PresentationPolicy := 'reveal-always';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('a placementless row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']) +
      Format(TasksToolsIconSuffixFormat, ['star']) +
      Format(TasksToolsOriginSuffixFormat, ['imported']) +
      Format(TasksToolsContextSuffixFormat, ['pascal-source']) +
      Format(TasksToolsInputSuffixFormat, ['active-file']) +
      Format(TasksToolsOutputSuffixFormat, ['display']) +
      Format(TasksToolsPresentationSuffixFormat, ['reveal-always']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsNamesTrustWhenDeclared;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].TrustRequirement := 'prompt-once';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertTrue('a declared trust requirement reaches the row; ' + Surface.Rows[1],
      Pos('prompt-once', Surface.Rows[1]) > 0);
    AssertTrue('the row keeps the stable name; ' + Surface.Rows[1],
      Pos('tool-lint', Surface.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsOmitsTrustWhenEmpty;
var
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  SetLength(Tools, 1);
  Tools[0] := Default(TTyExternalTool);
  Tools[0].Name := 'tool-lint';
  Tools[0].Title := 'Lint the workspace';
  Tools[0].Icon := 'star';
  Tools[0].Origin := ttoImported;
  Tools[0].ContextExpression := 'pascal-source';
  Tools[0].InputPolicy := 'active-file';
  Tools[0].OutputPolicy := 'display';
  Tools[0].PresentationPolicy := 'reveal-always';
  Tools[0].Placement := 'menu-tools';
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderTools(Tools);
    AssertEquals('one heading plus one tool row', 2,
      Surface.Rows.Count);
    AssertEquals('a trustless row stays byte-identical',
      Format(TasksToolsToolFormat, ['tool-lint']) +
      Format(TasksToolsTitleSuffixFormat, ['Lint the workspace']) +
      Format(TasksToolsIconSuffixFormat, ['star']) +
      Format(TasksToolsOriginSuffixFormat, ['imported']) +
      Format(TasksToolsContextSuffixFormat, ['pascal-source']) +
      Format(TasksToolsInputSuffixFormat, ['active-file']) +
      Format(TasksToolsOutputSuffixFormat, ['display']) +
      Format(TasksToolsPresentationSuffixFormat, ['reveal-always']) +
      Format(TasksToolsPlacementSuffixFormat, ['menu-tools']),
      Surface.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderToolsMirrorsControllerGettersWithZeroSpawns;
var
  Controller: TAppController;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Index: Integer;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputView: TTyOutputView;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  Tool: TTyExternalTool;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
  Tools: TTyExternalToolArray;
  View: TTyTasksView;
begin
  EditorSurface := TFakeTextSurface.Create;
  EditorSurfaceRef := EditorSurface;
  OutputSurface := TFakeOutputSurface.Create;
  OutputSurfaceRef := OutputSurface;
  Dialogs := TFakeAppDialogs.Create;
  DialogsRef := Dialogs;
  Toolchains := TFakeToolchainSource.Create;
  ToolchainsRef := Toolchains;
  Processes := TFakeProcessFactory.Create;
  ProcessesRef := Processes;
  EditorView := TTyEditorView.Create(EditorSurfaceRef);
  OutputView := TTyOutputView.Create(OutputSurfaceRef);
  Controller := TAppController.Create(EditorView, OutputView, DialogsRef,
    ToolchainsRef, ProcessesRef, '0.1.0.99', 'C:\fake\lazarus-config',
    'C:\fake\tyfpcode-langworker.exe');
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    Tool := Default(TTyExternalTool);
    Tool.Name := 'ghost-tool';
    Tool.Executable := 'ghost-exe';
    Controller.AddExternalTool(Tool);
    SetLength(Tools, Controller.ExternalToolCount);
    for Index := 0 to Controller.ExternalToolCount - 1 do
      Tools[Index] := Controller.ExternalTools[Index];
    View.RenderTools(Tools);
    AssertEquals('the declared tool reaches the row',
      Format(TasksToolsToolFormat, ['ghost-tool']),
      Surface.Rows[1]);
    AssertEquals('a tools review names no executable', 0,
      Pos('ghost-exe', Surface.Rows[1]));
    AssertEquals('a tools review spawns nothing', 0,
      Processes.CreatedCount);
    AssertEquals('a tools review reports nothing', 0,
      Dialogs.Messages.Count);
  finally
    View.Free;
    Controller.Free;
  end;
end;

procedure TTasksViewTests.RenderGroupListsMembersWithDefaultMarked;
var
  First, Second: TTyTask;
  Members: array of TTyTask;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  First := DemoTask('compile');
  First.Group := 'build';
  First.DefaultInGroup := True;
  Second := DemoTask('link');
  Second.Group := 'build';
  SetLength(Members, 2);
  Members[0] := First;
  Members[1] := Second;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderGroup('build', Members);
    AssertEquals('a heading plus one row per member', 3,
      Surface.Rows.Count);
    AssertEquals('the heading names the group with its count',
      Format(TasksGroupHeadingFormat, ['build', 2]), Surface.Rows[0]);
    AssertEquals('the default member is marked',
      'compile' + TasksGroupMemberDefaultSuffix, Surface.Rows[1]);
    AssertEquals('a plain member keeps its bare name', 'link',
      Surface.Rows[2]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderGroupOfNoTasksSaysSo;
var
  Members: array of TTyTask;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Members, 0);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderGroup('empty-group', Members);
    AssertEquals('exactly one row explains the empty group', 1,
      Surface.Rows.Count);
    AssertEquals('the empty group names itself',
      Format(TasksGroupEmptyFormat, ['empty-group']), Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderGroupsNamesEachGroupWithCounts;
var
  Counts: array of Integer;
  Groups: array of string;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Groups, 2);
  Groups[0] := 'build';
  Groups[1] := 'test';
  SetLength(Counts, 2);
  Counts[0] := 2;
  Counts[1] := 1;
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderGroups(Groups, Counts);
    AssertEquals('a heading plus one row per group', 3,
      Surface.Rows.Count);
    AssertEquals('the heading names the declared count',
      Format(TasksGroupsHeadingFormat, [2]), Surface.Rows[0]);
    AssertEquals('the first group names its count',
      Format(TasksGroupsRowFormat, ['build', 2]), Surface.Rows[1]);
    AssertEquals('the second group names its count',
      Format(TasksGroupsRowFormat, ['test', 1]), Surface.Rows[2]);
  finally
    View.Free;
  end;
end;

procedure TTasksViewTests.RenderGroupsOfNoGroupsSaysSo;
var
  Counts: array of Integer;
  Groups: array of string;
  Surface: TFakeTasksSurface;
  SurfaceRef: ITyTasksSurface;
  View: TTyTasksView;
begin
  SetLength(Groups, 0);
  SetLength(Counts, 0);
  Surface := TFakeTasksSurface.Create;
  SurfaceRef := Surface;
  View := TTyTasksView.Create(SurfaceRef);
  try
    View.RenderGroups(Groups, Counts);
    AssertEquals('exactly one row explains the missing groups', 1,
      Surface.Rows.Count);
    AssertEquals('the empty state names itself', TasksGroupsEmpty,
      Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

initialization
  RegisterTest(TTerminalViewTests);
  RegisterTest(TTasksViewTests);

end.
