unit test_controller;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, fpcunit, testregistry,
  tyfpcode.app.controller, tyfpcode.core.setaside, tyfpcode.debug.protocol,
  tyfpcode.debug.payload, tyfpcode.debug.client, tyfpcode.app.externalchange,
  tyfpcode.lazarus.lpioptions,
  tyfpcode.lazarus.lpkbook,
  tyfpcode.app.startcenter, tyfpcode.build.diagnostics, tyfpcode.build.directfpc,
  tyfpcode.core.buildcontext, tyfpcode.core.options,
  tyfpcode.app.projectoptions, tyfpcode.lazarus.lpibook,
  tyfpcode.core.document, tyfpcode.core.process, tyfpcode.core.toolchain,
  tyfpcode.core.launchprofile, tyfpcode.core.workspacegraph,
  tyfpcode.core.workspacesearch,
  tyfpcode.core.package, tyfpcode.core.packagehealth,
  tyfpcode.create.builtin, tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.doc.explorer, tyfpcode.doc.fpdoc, tyfpcode.doc.help,
  tyfpcode.doc.sources, tyfpcode.doc.symbolid, tyfpcode.doc.protocol,
  tyfpcode.lang.protocol,
  tyfpcode.run.deploy,
  tyfpcode.multiview.reconcile,
  tyfpcode.term.session, tyfpcode.term.task,
  tyfpcode.term.commandtask, tyfpcode.term.history, tyfpcode.term.variables,
  tyfpcode.term.tools, tyfpcode.term.crashledger,
  tyfpcode.vcs.snapshot, tyfpcode.vcs.registry, tyfpcode.vcs.gitprovider,
  tyfpcode.core.textsurface, tyfpcode.build.outputsurface,
  tyfpcode.build.outputchannels,
  test_editor_binding, test_support;

type
  TFakeOutputSurface = class(TInterfacedObject, ITyOutputSurface)
  private
    FRows: TStringList;
    FScrolledToEnd: Boolean;
    FScrollCount: Integer;
    FUpdateDepth: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    function IsScrolledToEnd: Boolean;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    procedure RemoveRows(AIndex, ACount: Integer);
    procedure ReplaceRow(AIndex: Integer; const AText: string);
    procedure ScrollToEnd;
    procedure SetScrolledToEnd(AValue: Boolean);
    property Rows: TStringList read FRows;
    property ScrollCount: Integer read FScrollCount;
    property UpdateDepth: Integer read FUpdateDepth;
  end;

  TFakeAppDialogs = class(TInterfacedObject, ITyAppDialogs)
  private
    FInputAnswers: TStringList;
    FInputLedger: TStringList;
    FInputPrompts: Integer;
    FInputRefused: Boolean;
    FMessages: TStringList;
    FOpenAccepted: Boolean;
    FOpenPath: string;
    FOpenPrompts: Integer;
    FSaveAccepted: Boolean;
    FSavePath: string;
    FSavePrompts: Integer;
    FSuggestedSavePath: string;
    FTrustAnswers: TStringList;
    FTrustLedger: TStringList;
    FTrustPrompts: Integer;
    FShutdownAllowed: Boolean;
    FShutdownOperations: string;
    FShutdownPrompts: Integer;
    FConfirmAnswer: Boolean;
    FConfirmPrompts: Integer;
    FConfirmQuestion: string;
    FUnsavedChoice: TTyUnsavedChoice;
    FUnsavedPath: string;
    FUnsavedPrompts: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    function AskOpenPath(out APath: string): Boolean;
    function AskSavePath(const ASuggestedPath: string;
      out APath: string): Boolean;
    function AskUnsavedChanges(const APath: string): TTyUnsavedChoice;
    function AskTaskInput(const AInput: TTyTaskInput;
      const ALastValue: string; out AValue: string): Boolean;
    function AskTaskTrust(const ATask: TTyTask; const ATargetText: string;
      out AAllowed: Boolean): Boolean;
    function AskShutdownWithActiveOperations(
      const AOperations: string): Boolean;
    function AskConfirmation(const AQuestion: string): Boolean;
    procedure ReportMessage(const AMessage: string);
    procedure AcceptOpenPath(const APath: string);
    procedure AcceptSavePath(const APath: string);
    procedure AnswerTaskInput(const AName, AValue: string);
    procedure AllowTaskTrust(const AName: string);
    procedure DenyTaskTrust(const AName: string);
    procedure CancelTaskTrust(const AName: string);
    procedure AllowShutdown;
    procedure DeclineShutdown;
    procedure RefuseTaskInputs;
    property InputLedger: TStringList read FInputLedger;
    property InputPrompts: Integer read FInputPrompts;
    property Messages: TStringList read FMessages;
    property OpenPrompts: Integer read FOpenPrompts;
    property SavePrompts: Integer read FSavePrompts;
    property SuggestedSavePath: string read FSuggestedSavePath;
    property TrustLedger: TStringList read FTrustLedger;
    property TrustPrompts: Integer read FTrustPrompts;
    property ShutdownOperations: string read FShutdownOperations;
    property ShutdownPrompts: Integer read FShutdownPrompts;
    property ConfirmAnswer: Boolean read FConfirmAnswer write FConfirmAnswer;
    property ConfirmPrompts: Integer read FConfirmPrompts;
    property ConfirmQuestion: string read FConfirmQuestion;
    property UnsavedChoice: TTyUnsavedChoice read FUnsavedChoice
      write FUnsavedChoice;
    property UnsavedPath: string read FUnsavedPath;
    property UnsavedPrompts: Integer read FUnsavedPrompts;
  end;

  TFakeToolchainSource = class(TInterfacedObject, ITyToolchainSource)
  private
    FBindAccepted: Boolean;
    FBoundToolchainId: string;
    FCallCount: Integer;
    FLazBuildPath: string;
    FToolchain: TFpcToolchain;
    FWorkspaceId: string;
  public
    constructor Create;
    function BindToolchain(const AToolchainId: string): Boolean;
    function BoundToolchainId: string;
    function GetWorkspaceId: string;
    function Known: TFpcToolchain;
    function Locate: TFpcToolchain;
    function LocateLazBuild: string;
    procedure SetWorkspaceId(const AValue: string);
    procedure MakeInvalid(const AReason: string);
    procedure MakeValid(const AExecutable, AVersion: string);
    procedure RefuseBindings;
    property CallCount: Integer read FCallCount;
    property LazBuildPath: string read FLazBuildPath write FLazBuildPath;
  end;

  TFakeProcessRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FChunks: TStringList;
    FExitCode: Integer;
    FExitObserved: Boolean;
    FExitQueued: Boolean;
    FIgnoresStop: Boolean;
    FOnChunk: TProcessChunkEvent;
    FOnExit: TProcessExitEvent;
    FPollsBeforeDeadline: Integer;
    FPollsSinceStop: Integer;
    FSourceTextAtStart: string;
    FSpec: TProcessSpec;
    FStartFailure: string;
    FStartCount: Integer;
    FStopRequests: Integer;
    FDetaches: Integer;
    FWritten: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    function IsRunning: Boolean;
    function OwnedProcessId: DWord;
    function StopOutcome: TProcessStopOutcome;
    procedure Detach;
    procedure Poll;
    procedure RequestStop;
    procedure SetOnChunk(AOnChunk: TProcessChunkEvent);
    procedure SetOnExit(AOnExit: TProcessExitEvent);
    procedure Start(const ASpec: TProcessSpec);
    procedure WriteLine(const AText: string);
    procedure ExceedTheStopDeadlineAfter(APolls: Integer);
    procedure FailNextStart(const AMessage: string);
    procedure IgnoreStopRequests;
    procedure QueueChunk(const AText: UTF8String);
    procedure QueueExit(AExitCode: Integer);
    property SourceTextAtStart: string read FSourceTextAtStart;
    property Spec: TProcessSpec read FSpec;
    property StartCount: Integer read FStartCount;
    property StopRequests: Integer read FStopRequests;
    property Detaches: Integer read FDetaches;
    property Written: TStringList read FWritten;
  end;

  TFakeProcessFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FCreatedCount: Integer;
    FLastRunner: TFakeProcessRunner;
    FLastRunnerRef: ITyProcessRunner;
    FRunners: array of ITyProcessRunner;
    FStartFailure: string;
  public
    destructor Destroy; override;
    function CreateRunner: ITyProcessRunner;
    function RunnerAt(AIndex: Integer): TFakeProcessRunner;
    procedure FailEveryStart(const AMessage: string);
    property CreatedCount: Integer read FCreatedCount;
    property LastRunner: TFakeProcessRunner read FLastRunner;
  end;

  TFakeTerminalProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FCols: Integer;
    FIsRunning: Boolean;
    FOutput: UTF8String;
    FRows: Integer;
    FStarted: Boolean;
    FStopCalls: Integer;
    FWorkingDirectory: string;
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
    property Started: Boolean read FStarted;
    property StopCalls: Integer read FStopCalls;
  end;

  TControllerTests = class(TTestCase)
  private
    FController: TAppController;
    FCommandParentSeen: string;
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
    function ArtifactPathFor(const AName: string): string;
    function BuildAndFinish(AExitCode: Integer): Boolean;
    function CopyCorpusProject: string;
    function WriteGroupProject(const AFolder, ATitle: string;
      const ARequires: string = ''): string;
    function WriteGroup: string;
    function GroupMemberPath(const AFile: string;
      const AFolder: string = ''): string;
    function CrossFolder: string;
    function LazBuildRunCount: Integer;
    procedure LaunchOnce;
    function LastLazBuildArguments: string;
    procedure FinishLastBuild(AExitCode: Integer);
    function DemoEffectCommand(const ACommandId, AParentOpId: string;
      out AError: string): Boolean;
    function RefusingEffectCommand(const ACommandId, AParentOpId: string;
      out AError: string): Boolean;
    function DeployHookArtifact(out ATarget: TTyDeployTarget;
      out ADeployedFile: string): TTyArtifact;
    function OpenBuiltHello: Boolean;
    function DiagnosticLine(const APath: string; ALine, AColumn: Integer;
      const AMessage: string): string;
    function DriveRenameAnswer(const ATargetFile: string): Boolean;
    function LastRequestCorrelation: Int64;
    function ReadSource(const AName: string): string;
    function LastRunnerBesideTheWorker: TFakeProcessRunner;
    function DebugAdapterRunner: TFakeProcessRunner;
    function DebugRequest(AIndex: Integer): TTyDebugRequest;
    procedure FeedDebug(AEvent: TTyDebugEvent; const APayload: string;
      AEpoch: Int64; ACorrelation: Int64 = 0);
    procedure BuildHelloForDebugging;
    function ProcessesBesideTheWorker: Integer;
    function WriteProjectWithOwnPackages: string;
    function SourcePath(const AName: string): string;
    function WriteSource(const AName: string;
      const ABytes: RawByteString): string;
    procedure DrainController;
    function BuildChannelHolds(const AText: string): Boolean;
    function AddFailingTask(const AName: string;
      const ADependsOn: array of string; AOnSave: Boolean): TTyTask;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure DirtyCloseCancelledByTheUserChangesNothing;
    procedure DirtyCloseApprovedWithSaveWritesTheFileFirst;
    procedure DirtyCloseApprovedWithDiscardLeavesTheFileUnchanged;
    procedure OpeningASecondFileLeavesTheFirstOpenAndUnprompted;
    procedure OpenDiscardsTheDiagnosticsOfTheFileItReplaces;
    procedure UnsupportedEncodingOpensReadOnlyWithAnExplanation;
    procedure MixedLineEndingsAreExplainedWhenTheFileOpens;
    procedure SaveRefusesAFileSomeoneElseChangedAndSaysSo;
    procedure BuildRefusesAnUnsupportedEncoding;
    procedure BuildRefusesContentThatCannotBeSaved;
    procedure BuildRefusesWithoutAToolchain;
    procedure BuildThatCannotStartUnwindsToIdle;
    procedure RefusalsWithoutADocumentNameTheirReason;
    procedure FailedWritesNameTheFileAndTheDirectory;
    procedure BuildSavesDirtyContentBeforePlanning;
    procedure BuildIsRefusedWhileAnotherBuildRuns;
    procedure BuildRecordsTheDocumentVersionItCompiled;
    procedure BuildPublishesTheExactCommandAndKeepsRawOutput;
    procedure ABuildWritesToTheBuildChannelAndShowsIt;
    procedure ARunLeavesTheBuildChannelsRows;
    procedure AReferencesAnswerShowsTheLanguageChannel;
    procedure NavigateDiagnosticReadsTheShownChannel;
    procedure BuildClearsTheOutputAndDiagnosticsOfThePreviousBuild;
    procedure DiagnosticActivationNavigatesOnlyTheActiveSource;
    procedure OpeningAProjectExposesIt;
    procedure OpeningAProjectOpensItsMainUnit;
    procedure OpeningAProjectLoadsThePackagesItSaysWhereToFind;
    procedure APackagesFoldersReachTheWorker;
    procedure RestoringAProjectMakesItActiveAndOpensNoDocument;
    procedure OpeningAProjectWithNoMainUnitOnDiskOpensNoDocument;
    procedure OpeningAMalformedProjectReportsAndLeavesNone;
    procedure BuildWithAProjectSavesEveryModifiedProjectUnit;
    procedure BuildDoesNotSaveAFileOutsideTheProject;
    procedure BuildDoesNotStartWhenARequiredSaveFails;
    procedure BuildWithoutAProjectStillUsesTheDirectPlanner;
    procedure BuildWithAProjectUsesLazBuild;
    procedure BuildWithAProjectRefusesWithoutLazBuild;
    procedure LanguageIsUnavailableWithoutAProject;
    procedure OpeningAProjectStartsTheLanguageWorker;
    procedure NoLanguageRequestIsIssuedForAFileThatIsNotPascal;
    procedure ALonePascalFileIsAnalysedFromItsOwnFolder;
    procedure GoToDefinitionInALoneFileAsksTheWorker;
    procedure ReferencesInALoneFileSearchTheUnitsBesideIt;
    procedure ALoneFileInAnotherFolderMovesTheAnalysisThere;
    procedure ATabThatIsNotPascalKeepsTheWorkerRunning;
    procedure OpeningADocumentMirrorsItToTheWorker;
    procedure TypingReachesTheWorkerOnceItSettles;
    procedure ACompletionTakesTheTypedTextAtOnce;
    procedure EditingADocumentSendsAVersionedChange;
    procedure ClosingAProjectLeavesItsMainUnitAnalysedAlone;
    procedure AWorkerThatCannotStartLeavesAnalysisUnavailable;
    procedure RunIsOfferedForABuiltProjectWithMainUnitOpen;
    procedure RunIsRefusedWhileAProjectUnitIsModified;
    procedure AChosenPlatformIsBuilt;
    procedure TheAnalysisAsksTheCompilerOfThePlatform;
    procedure LaunchingBuildsWhatWasNeverBuilt;
    procedure AProgramWithoutANameIsFoundAndRun;
    procedure ABuildThatLeavesNoProgramSaysWhereItLooked;
    procedure TheModeNamesItsPlatform;
    procedure LaunchingRunsWhatIsUpToDate;
    procedure LaunchingBuildsAgainWhenASourceChanged;
    procedure LaunchingBuildsAgainForAnotherMode;
    procedure RunParametersOfTheProjectAreUsed;
    procedure OptionsAreSavedAndReadAgain;
    procedure AProjectChangedOutsideIsReadAgain;
    procedure AFailedOrStoppedBuildLaunchesNothing;
    procedure AProgramForAnotherSystemIsNotLaunched;
    procedure StatusNamesTheProjectAndItsBuildMode;
    procedure StatusNamesWhatRunWouldLaunch;
    procedure StatusWithoutAProjectIsUnchanged;
    procedure AGroupLoadsItsProjectsAndPackages;
    procedure AMissingTargetKeepsItsReason;
    procedure ActivatingDoesNotChangeTheStartup;
    procedure BuildActsOnTheActiveProject;
    procedure RunLaunchesTheStartupProjectsBuild;
    procedure RunWithoutAStartupBuildSaysSo;
    procedure BuildProjectLeavesTheActiveOne;
    procedure BuildAllRunsInGroupOrderAndStopsAtAFailure;
    procedure BuildAllBuildsEveryProject;
    procedure TheStatusNamesActiveAndStartup;
    procedure ALoneProjectIsActiveAndStartup;
    procedure AnalysisFollowsTheProjectThatOwnsTheDocument;
    procedure ABuildOfAnotherProjectCarriesItsContext;
    procedure BuildAllCountsTheStepsItStarts;
    procedure OpeningAGroupMemberActivatesIt;
    procedure ReopeningAGroupAddsNothing;
    procedure OpeningAnotherGroupClosesTheFirst;
    procedure ANewGroupHoldsTheOpenProject;
    procedure AProjectIsAddedToTheGroupFile;
    procedure WhatIsNoProjectIsNotAdded;
    procedure RemovingTheActiveProjectActivatesAnother;
    procedure ARemovedPackageStaysWhereItIsNeeded;
    procedure MovingATargetChangesTheOrderOfBuildAll;
    procedure AFileIsAddedToAPackageForWhatItIs;
    procedure AFileIsTakenOutOfAPackage;
    procedure PackageOptionsAreSavedAndReadAgain;
    procedure APackageIsCompiledByLazbuild;
    procedure AReopenedGroupRetriesAMissingTarget;
    procedure OpeningAPackageTwiceAddsItOnce;
    procedure AGroupProjectThatNeedsLclStillBuilds;
    procedure ConstructingTheControllerProbesNoCompiler;
    procedure StatusSaysCheckingUntilDiscoveryFinishes;
    procedure TheToolchainItemSaysCheckingUntilDiscoveryFinishes;
    procedure ADefinitionJumpOpensForNavigation;
    procedure AnAnswerForAnOlderVersionIsDropped;
    procedure AnAnswerNobodyWaitsForIsDropped;
    procedure AnAnswerForTheCurrentTextIsKept;
    procedure AnOpenFromTheDialogAfterAJumpIsTheUsers;
    procedure ClosingAProjectRemovesItFromTheStatus;
    procedure StatusNamesTheDefaultModeNotTheFirstOne;
    procedure DiagnosticInAnotherOpenDocumentActivatesIt;
    procedure DiagnosticInAnUnopenedUnitOpensIt;
    procedure DiagnosticNavigationKeepsTheProblemsList;
    procedure StoredRecordNavigatesAfterTheOutputRowsAreCleared;
    procedure StoredRelativeRecordResolvesAgainstTheProjectRoot;
    procedure TheColumnOfTheCompilerCountsBytes;
    procedure StoredRecordWithAnEmptyFileNameRefuses;
    procedure StoredRecordForAMissingFileRefusesWithoutOpening;
    procedure PollFeedsOutputBeforeItTransitionsOnExit;
    procedure ArtifactPublishesOnlyOnExitZeroWithAnExistingFile;
    procedure SaveAsWritesTheChosenPathAndFollowsIt;
    procedure SaveAsCancelledByTheUserWritesNothing;
    procedure SaveAsTakesTheFormAlong;
    procedure SaveAsFromTheFormTakesTheUnitAlong;
    procedure SaveAsAsksBeforeItReplacesAForm;
    procedure SaveAsRefusesAFileThatIsOpen;
    procedure SaveAsRefusesANameNoUnitCanHave;
    procedure AClosedProjectIsNotRun;
    procedure AQuietSaveSaysNothing;
    procedure SaveAsOverExistingTargetInvalidatesTheArtifact;
    procedure CloseIsRefusedWhenTheUserCancels;
    procedure ClosingIsRefusedAtTheFirstDocumentTheUserCancels;
    procedure ClosingOneDocumentLeavesTheOthersOpen;
    procedure ClosingAsksAboutEveryModifiedDocument;
    procedure ClosingSkipsCleanDocumentsAndStillAsksAboutLaterOnes;
    procedure ActivePlanDeclinedCancelsTheCloseUntouched;
    procedure ActivePlanAllowedProceedsThroughTheClose;
    procedure RunningTerminalDeclinedCancelsTheCloseUntouched;
    procedure RunningTerminalAllowedProceedsThroughTheClose;
    procedure IdleCloseAfterTerminalStopAsksNoShutdown;
    procedure RunningBuildDeclinedCancelsTheCloseUntouched;
    procedure RunningBuildAllowedProceedsThroughTheClose;
    procedure IdleCloseAfterBuildFinishAsksNoShutdown;
    procedure RunningTaskDeclinedCancelsTheCloseUntouched;
    procedure RunningTaskAllowedProceedsThroughTheClose;
    procedure IdleCloseAfterTaskFinishAsksNoShutdown;
    procedure IdleCloseAsksAboutNothingButDocuments;
    procedure ShutdownNamesDetachedGrantOnRunningTask;
    procedure ShutdownNamesPlainLineForOwnedRunningTask;
    procedure ShutdownNamesClosePolicyOnRunningTask;
    procedure ShutdownNamesComposedPolicyAndGrantOnRunningTask;
    procedure ShutdownSettleDetachesGrantedRunningTask;
    procedure ShutdownSettleStopsOwnedRunningTask;
    procedure OutputViewJoinsALineSplitAcrossTwoChunks;
    procedure OutputViewKeepsACarriageReturnPairSplitAcrossTwoChunks;
    procedure OutputViewKeepsHalfLinesOfTwoStreamsApart;
    procedure OutputViewFollowsTheEndOnlyForAReaderWhoIsThere;
    procedure OutputViewBoundsItsOwnRetentionWithItsOwnMarker;
    procedure SessionTruncationMarkerIsNeverRenderedAsOutput;
    procedure StatusReportsPathDirtyToolchainOperationAndProductVersion;
    procedure RunIsUnavailableUntilABuildSucceeds;
    procedure RunRefusesAnArtifactThatNoLongerExists;
    procedure RunRefusesAnArtifactOlderThanTheOpenDocument;
    procedure RunLaunchesTheArtifactFromTheSourceDirectory;
    procedure RunNeverReadsItsOwnOutputAsCompilerDiagnostics;
    procedure RunLeavesTheArtifactOfTheBuildThatPublishedIt;
    procedure BuildAndRunAndOpenAreRefusedWhileAProgramRuns;
    procedure StopIsRequestedOnceAndHoldsUntilTheExitIsObserved;
    procedure StopReportsTheExceededDeadlineAndReleasesTheRunner;
    procedure StopUnwindsABuildWhoseCompilerWillNotFinish;
    procedure StopAbandonsACompilerThatOutlastsTheDeadline;
    procedure ShutdownStopsAnUnfinishedBuild;
    procedure ShutdownOutlastsEscalationWithoutHoldingTheWindow;
    procedure StatusNamesTheBoundToolchainWhenOneIsBound;
    procedure BuildOutputNamesTheResolvedToolchain;
    procedure OpenGroupListsItsTargetsInTheGraph;
    procedure OpenPackageListsItsFilesInTheGraph;
    procedure OpenMalformedGroupReportsAndAddsNothing;
    procedure SwitchingConfigurationRestartsTheWorkerWithNewArguments;
    procedure UnresolvedPackageRefusesBuildWhileEditingStaysUsable;
    procedure StatusNamesStartupConfigurationTargetAndProfile;
    procedure ActiveContextPrefersOpenProjectOverStartupPath;
    procedure ActiveContextPrefersActiveConfigurationOverDefault;
    procedure ActiveContextCarriesProfileName;
    procedure OpenFileKeepsTargetAndProfile;
    procedure ProfileChangeKeepsArtifactIdentity;
    procedure ASearchFindsAcrossProjectAndPackage;
    procedure RenameResponseBuildsAPreviewThatCommits;
    procedure RenameCancelClearsThePreview;
    procedure AnAnswerAfterCancelIsDropped;
    procedure ACommitAgainstAnEditedDocumentRefusesWithItsReason;
    procedure PollStaysInsideTheTickBudget;
    procedure ChunksInsideOnePaceReachTheOutputTogether;
    procedure ABuildMovesTheRunningArtifactAsideAndKeepsTheNewOne;
    procedure AFailedBuildPutsTheRunningArtifactBack;
    procedure RebuildingTheRunningExecutableOffersARelaunch;
    procedure ToggleBreakpointAddsAndRemovesALine;
    procedure DebuggingNeedsABuiltProgram;
    procedure DebuggingLaunchesTheBuiltProgramWithItsBreakpoints;
    procedure ABreakpointOfTheOldProjectIsNotSentForTheNew;
    procedure AStopOpensTheFileAtItsLineAndAsksForTheStackAndLocals;
    procedure TheDebuggedProgramsOutputReachesTheRunChannel;
    procedure StoppingDebuggingTerminatesTheAdapter;
    procedure RunWaitsWhileAProgramIsDebugged;
    procedure ADebugAdapterThatDiesIsReported;
    procedure ProblemsRenderAtMostOnceASecondWhileBuilding;
    procedure TerminalOpenRoutesWorkingDirectoryScrollbackAndRunning;
    procedure TerminalStopCoversOpenSessionThroughEscalation;
    procedure TerminalFocusLeavesRunTargetUnchanged;
    procedure UnsafeTerminalProfileRefusesWithZeroTerminals;
    procedure SafeTerminalProfileOpensAfterUnsafeRefusal;
    procedure TaskRunToCompletionRoutesTranscriptAndExit;
    procedure UnknownExecutionTargetRefusesNamingTarget;
    procedure MixedExecutionTargetsRefuseWithZeroSpawns;
    procedure RegisteredExecutionTargetRunsNormally;
    procedure InteractiveTaskOnPtylessTargetRefusesNamingBoth;
    procedure InteractiveTaskOnPtyTargetRunsNormally;
    procedure ShellTaskOnShellLessTargetRefusesNamingBoth;
    procedure ShellTaskOnShellTargetRunsNormally;
    procedure ExecutableTaskOnShellLessTargetRunsNormally;
    procedure DetectedTaskStaysASuggestionUntilAccepted;
    procedure AcceptedDetectedTaskRunsNormally;
    procedure TaskLaunchCarriesResolvedEnvironment;
    procedure TaskTargetEnvironmentSuppliesDefaultValue;
    procedure TaskEnvironmentOverridesTargetSuppliedValue;
    procedure TaskEmptyTargetEnvironmentLaunchesUnchanged;
    procedure TaskLaunchDirectoryMapsThroughTargetPrefixPair;
    procedure TaskLaunchDirectoryWithEmptyMappingLaunchesUnchanged;
    procedure TaskLaunchDirectoryOutsideMappingPassesThrough;
    procedure TaskEmptyDirectoryFallsBackToTargetDefault;
    procedure TaskDeclaredDirectoryOverridesTargetDefault;
    procedure TaskEmptyTargetDefaultLaunchesEmpty;
    procedure TaskAbsoluteExecutableMapsThroughTargetPrefixPair;
    procedure TaskBareExecutableNameLaunchesUnchanged;
    procedure TaskAbsoluteExecutableWithEmptyMappingLaunchesUnchanged;
    procedure TaskMappedArgumentLaunchesWithTargetPathWhilePreviewKeepsLocal;
    procedure TaskBareArgumentLaunchesUnchanged;
    procedure TaskAbsoluteArgumentWithEmptyMappingLaunchesUnchanged;
    procedure TaskFpcLineExtractsPositionToProblems;
    procedure TaskGenericLineStaysUnpositioned;
    procedure TaskMultilineRoutesParsedRowToOutputSurface;
    procedure TaskDiagnosticNavigatesStagedFileLineWithZeroSpawns;
    procedure TaskDiagnosticSecondIndexNavigatesSecondFile;
    procedure TaskDiagnosticWithoutPositionRefusesWithZeroSpawns;
    procedure TaskDiagnosticUnknownTaskRefusesWithZeroSpawns;
    procedure TaskDiagnosticOutOfRangeRefusesWithZeroSpawns;
    procedure TaskDiagnosticMappedPrefixNavigatesLocalFileWithZeroSpawns;
    procedure TaskDiagnosticEmptyMappingNavigatesUnchangedWithZeroSpawns;
    procedure TaskDiagnosticUnmappedPrefixOpensNothingWithZeroSpawns;
    procedure PreBuildHookRunsBeforeTheCompilerStarts;
    procedure PreBuildHookFailureRefusesTheBuild;
    procedure UnknownPreBuildHookRefusesWithZeroRunners;
    procedure BackgroundPreBuildHookReleasesOnReadyLineWithZeroExits;
    procedure BackgroundPreBuildHookWithoutLineStartsNothing;
    procedure DegradedBackgroundPreBuildHookRefusesTheBuild;
    procedure PreHookDiagnosticRoutesToTheSharedOutput;
    procedure PostBuildHookRunsAfterCompletion;
    procedure PostBuildHookFailureReportedButResultStands;
    procedure PreLaunchHookRunsBeforeTheLauncherStarts;
    procedure PreLaunchHookFailureRefusesTheRun;
    procedure UnknownPreLaunchHookRefusesWithZeroRunners;
    procedure BackgroundPreLaunchHookReleasesOnReadyLineWithZeroExits;
    procedure PreLaunchDiagnosticRoutesToTheSharedOutput;
    procedure PostRunHookRunsAfterCompletion;
    procedure PostRunHookFailureReportedButResultStands;
    procedure RunProfileRefusedBusyWhileHookPending;
    procedure ImportedToolsLandInTheListWithEnvironmentCarried;
    procedure ImportedToolKeepsItsTitleOnLanding;
    procedure ImportScannerAndMacroReviewsReachTheDialogs;
    procedure ReviewedImportLeavesPriorToolsUntouched;
    procedure CleanImportAfterReviewRefusalLands;
    procedure MalformedImportRefusesWithZeroTools;
    procedure MissingImportFileRefusesNamingThePath;
    procedure ImportedToolsPersistAcrossABoundSidecar;
    procedure DeployPreHookSuccessDeploysTheFile;
    procedure DeployPreHookFailureRefusesWithNothingDeployed;
    procedure BackgroundPreDeployHookReleasesOnReadyLineWithZeroExits;
    procedure UnknownPreDeployHookRefusesWithZeroRunners;
    procedure PostDeployHookFailureIsNotedButResultStands;
    procedure CommandTaskRunsRegisteredCommandWithAncestry;
    procedure BuildProjectCommandRunsTheRealBuild;
    procedure CommandCycleThroughPreBuildHookRefusesWithZeroSpawns;
    procedure UnknownCommandTaskRefusesNamingTheCommand;
    procedure PlanExecutesDependenciesFirstInOrder;
    procedure PlanFailFastNamesNodeSkipsTheRest;
    procedure FailingPlanRunsItsAlwaysRunCleanup;
    procedure FailingPlanSkipsNormalNodesButRunsCleanup;
    procedure GreenPlanWithCleanupReportsNothing;
    procedure FailingPlanRunsItsIndependentBranch;
    procedure FailingPlanSkipsFlaggedDependents;
    procedure GreenPlanWithIndependentReportsNothing;
    procedure PlanStopAbandonsLaterNodesAsCancelled;
    procedure PlanLaterLaunchFailureNamesTheNode;
    procedure PlanCommandFailureFailsThePlanNamingTheNode;
    procedure PlanExecutesCommandNodeInlineAtItsPosition;
    procedure OverlappingRunTaskRefusesNamingTheRunningPlan;
    procedure OverlappingRefusalMatchesTheRerunShape;
    procedure ResourceConflictRefusesBeforeFirstSpawn;
    procedure UnsupportedTaskRefusesBeforeFirstSpawn;
    procedure WorkspaceRootStoredAtBindTimeIsExact;
    procedure UnboundWorkspaceFolderExpandsEmpty;
    procedure RebindingMovesTheWorkspaceRoot;
    procedure TheWorkspaceTasksFileIsBound;
    procedure ABrokenTasksFileKeepsItsReasonWithoutADialog;
    procedure NoTasksFileMeansNoTasks;
    procedure StopTaskStopsOnlyThatRun;
    procedure StopTaskOnAWaitingRootStopsItsPlan;
    procedure StopTaskOnAWaitingStepStopsItsSequence;
    procedure AnOnSaveRunLeavesTheShownChannelAlone;
    procedure AUserPlanShowsBuildOnceAtItsFirstLine;
    procedure AHookLineLeavesTheShownChannelAlone;
    procedure PlanCompletionRecordsPerNodeLastResults;
    procedure FailedPlanRecordsFailedOutcomeSkippingTheRest;
    procedure StoppedPlanRecordsCancelledOutcome;
    procedure SecretNeverReachesHistory;
    procedure RefusedNodeRecordsRefusedWithZeroTimes;
    procedure RerunRefusesWithoutRecordedRun;
    procedure RerunRefusesWhilePlanActive;
    procedure RerunReexecutesResolvedPlan;
    procedure RerunRefusesWhenDefinitionDrifted;
    procedure RerunRefusesWhenDependencyEdgesDrifted;
    procedure RunDefaultTaskInGroupExecutesSingleDefault;
    procedure RunDefaultTaskInGroupRefusesEmptyNamingGroup;
    procedure RunDefaultTaskInGroupRefusesConflictNamingBoth;
    procedure GroupMembersListInDeclarationOrder;
    procedure UnknownGroupListsNothing;
    procedure DeclaredGroupsListFirstSeenSkippingEmpties;
    procedure AttachedUserToolRunsWithHistoryAndZeroDialogs;
    procedure AttachedSharedToolPromptsTrustBeforeSpawning;
    procedure UnknownToolRefusesNamingItWithZeroSpawns;
    procedure ToolRunWhilePlanActiveRefusesNamingPlan;
    procedure DetachedToolRefusesWithDisclaimerAndZeroSpawns;
    procedure CrashLedgerSeededWithLivePidReportsByNameAndClears;
    procedure CrashLedgerAllDeadPrunesSilently;
    procedure CrashLedgerMissingBindsSilently;
    procedure CrashPlanStartNotesAndPlanEndForgets;
    procedure TimedOutNodeSummaryNamesTheReadinessCause;
    procedure LatchSkipsAnEmptyReadinessCause;
    procedure LatchedCleanupTailKeepsTheReadinessCause;
    procedure PlainFailureSummaryCarriesNoReadinessCause;
    procedure DisjointPairSpawnsTogetherWithZeroExits;
    procedure ParallelPairCompletesWithTwoHistoryEntries;
    procedure ParallelPairExitingOnOneTickJoins;
    procedure FailingSiblingStopsTheOtherAndSummarizes;
    procedure EdgedChainStaysSequential;
    procedure ForkBranchesSpawnTogetherAfterRoot;
    procedure ForkFailingBranchStopsSiblingAndSummarizes;
    procedure PreBuildHookSuccessLandsInHistory;
    procedure PreviewResolvesEffectiveSpecSilently;
    procedure PreviewRefusesUnknownTokenNamingIt;
    procedure RunTaskRefusesUnknownTokenNamingIt;
    procedure RunTaskExecutesExpandedSpec;
    procedure PreviewHidesSecretValues;
    procedure PreviewCollectsInputsOnceSilently;
    procedure InputCancellationRefusesNamingIt;
    procedure RunExecutesWithCollectedValue;
    procedure SecondRunReusesRememberedValue;
    procedure ChoiceViolationRefusesNamingBoth;
    procedure PreviewHidesPasswordValues;
    procedure MultiChoiceAnswerExecutesCommaJoined;
    procedure MultiChoiceOffListMemberRefusesNamingBoth;
    procedure MultiChoiceSpacedMemberRefuses;
    procedure OptionalMultiChoiceEmptyResolvesEmpty;
    procedure PreviewResolvesBuildContextSilently;
    procedure RunTaskExecutesBuildContextExpansion;
    procedure PreviewShowsEmptyConfigurationVisibly;
    procedure PreviewResolvesLiveSelectionSilently;
    procedure RunTaskExecutesSelectionUtf8Exact;
    procedure PreviewShowsEmptySelectionVisibly;
    procedure SharedTaskFirstRunPromptsBeforeSpawning;
    procedure SharedShellTaskFirstRunNamesTheInteractiveShell;
    procedure SharedExecutableTaskFirstRunNamesNoShell;
    procedure SharedShellTaskFirstRunNamesFilesystemScope;
    procedure SharedExecutableTaskFirstRunNamesFilesystemScope;
    procedure SharedTaskDeniedFirstRunRefusesWithZeroSpawns;
    procedure SharedTaskCancelledFirstRunRefusesWithZeroSpawns;
    procedure CancelledTrustPromptsAgainOnRetry;
    procedure CancelledTrustLeavesNothingTrusted;
    procedure SharedTaskSecondRunPromptsNothing;
    procedure RedefinedExecutableForgetsTrustUntilReprompted;
    procedure RedefinedGroupKeepsTrust;
    procedure UserTaskNeverPromptsForTrust;
    procedure GrantedSidecarLoadSpawnsNothing;
    procedure AutoRunGateDeniesByDefaultAndAllowsWhenGranted;
    procedure RedefinedShellLineClearsGrantUntilRegranted;
    procedure RedefinedGroupKeepsGrant;
    procedure DeclaredOnOpenLoadSpawnsNothingAndGateDenies;
    procedure DeclaredOnOpenStillStartsThroughManualRun;
    procedure DeclaredOnSaveLoadSpawnsNothingAndGateDenies;
    procedure DeclaredOnSaveStillStartsThroughManualRun;
    procedure GrantedTaskAutoRunsThroughTheEntry;
    procedure UngrantedTaskAutoRunRefusesWithZeroSpawns;
    procedure RedefinedGrantClearedRequiresRegrant;
    procedure AutoRunWhilePlanActiveRefusesNamingRunningPlan;
    procedure DeclaredOnSaveTaskRunsThroughTheEntry;
    procedure SidecarDeclaredOnSaveBindsSilentlyThenRuns;
    procedure UndeclaredTaskNeverRunsThroughOnSaveEntry;
    procedure OnSaveEntryWhilePlanActiveRefusesNamingRunningPlan;
    procedure DebouncedOnSaveTaskRunsFirstTimeThroughEntry;
    procedure DebouncedOnSaveTaskSkipsSecondEntryWithinWindow;
    procedure UndebouncedOnSaveTaskRunsEveryEntry;
    procedure ExpiredDebounceRunsAgainThroughEntry;
    procedure RestartDeclaredTaskRestartsThroughEntry;
    procedure QueuedReentryKeepsBusyRefusalNamingPlan;
    procedure StopWithRestartPendingSettlesWithoutRerun;
    procedure ManualRunWithoutOnSaveNeverRestarts;
    procedure CancelPermittedRestartRestartsThroughEntry;
    procedure RestartWithoutCancelKeepsBusyRefusalNamingPlan;
    procedure QueuedTaskQueuesSecondEntrySilently;
    procedure CompletedPlanFiresQueuedRerun;
    procedure SecondQueuedSaveReplacesTheFirst;
    procedure SkipReentryKeepsBusyRefusalNamingPlan;
    procedure MaxDurationStopsOverdueRunOnPollTick;
    procedure MaxDurationLetsTimelyRunContinue;
    procedure ZeroMaxDurationNeverStops;
    procedure ManualRunIgnoresMaxDuration;
    procedure MaxParallelAboveOneRefusesNamingTask;
    procedure MaxParallelOneRunsThroughEntry;
    procedure MaxParallelRefusalStopsSweepNamingLaterTask;
    procedure ManualRunIgnoresMaxParallel;
    procedure TrustedQueryMirrorsRunPath;
    procedure LastResultQueryMirrorsRunHistory;
    procedure CommitRefusesDirtyDocumentNamingPath;
    procedure CommitIgnoresUnrelatedDirtyDocument;
    procedure BeginMergeRoutesSessionAndRefusesNilSnapshot;
    procedure OpenMergeReadsTheThreeSides;
    procedure ConfirmCloseAsksAboutAModifiedMergeResult;
    procedure TaskWithoutEnvironmentLaunchesEmptySpecForInheritance;
    procedure PullPreflightReloadsCleanDocument;
    procedure ReloadAdvancesVersionSoMirrorsResync;
    procedure ResyncStopsAtFirstDirtyLeavingLaterClean;
    procedure AnEnvironmentNoProviderServesIsNotRunnable;
    procedure TheLocalProviderIsRegistered;
    procedure LastArtifactFollowsTheProjectsBuild;
    procedure DeployRunningFollowsThePreHook;
    procedure AFailedPreHookKeepsItsReason;
    procedure AFailedDeployKeepsItsReason;
    procedure DeployCopiesWithoutLaunchingTheCopy;
    procedure ADeployWhileBusyIsRefusedQuietly;
    procedure StartupArtifactSaysWhyItHasNone;
    procedure TheDeployTargetDefaultsToLocal;
    procedure ARelativeDestinationResolvesAgainstTheProject;
    procedure ADestinationThatWouldOverwriteTheBuildIsRefused;
    procedure APipelineFailureAfterThePreHookIsQuiet;
    procedure APostHookFailureIsKeptBesideTheSuccess;
    procedure StatusNamesBranchAheadBehindTaskAndDeploy;
    procedure HealthFindingsRoutedAsData;
    procedure TemplateBrowseToCommitThroughController;
    procedure ExportBuildAndCommitThroughController;
    procedure ExportBuildMissingSourceRefusesNamingPath;
    procedure ExportCommitNilPlanRefusesWritesNothing;
    procedure ExportPreviewThroughController;
    procedure ExportPreviewNilPlanPreviewsEmptyWritesNothing;
    procedure F1UniqueOpensDirectlyThroughController;
    procedure F1AmbiguousShowsChoiceThenChooseThroughController;
    procedure F1EmptyFallsBackThroughController;
    procedure CaretResolveRoutesToSymbolThroughController;
    procedure ExplorerOpenToMemberThroughController;
    procedure OutlineResponseFeedsExplorerUnderTheFileUnit;
    procedure OutlineResponseWithMovedLinesReplacesWithoutDuplicating;
    procedure OutlineResponseWithNoRequestedPathFeedsNothing;
    procedure AnEmptyOutlineAnswerClearsTheOutline;
    procedure SwitchingDocumentsDropsTheOtherFilesOutline;
    procedure ReturningToAFileShowsItsOutlineAtOnce;
    procedure AFileChangedSinceIsOutlinedAgain;
    procedure AnOutlineAnswerToAnEarlierRequestIsIgnored;
    procedure FpdocSkeletonThroughController;
    procedure WorkerLookupReplyLandsAsViewableContent;
    procedure WorkerLookupWithoutPrefixedItemsFallsBackVisibly;
    procedure WorkerLookupAmbiguousRoutesChoiceVisibly;
    procedure NonLookupKindDropsWithoutOpening;
    procedure DiagnosticLineExplainsThroughController;
    procedure FpdocBuildPassesArgumentsAndWorkDir;
    procedure FpdocBuildRunsOnProcessSeamAlongsideTasks;
    procedure HelpSessionHasOwnedShutdown;
    procedure FpdocDocumentHasOwnedShutdown;
    procedure FpdocBuildHasOwnedShutdown;
    procedure MergeSessionHasOwnedShutdown;
    procedure StartCenterCreateEntriesNameCatalogRoute;
    procedure ATypeIsFoundInTheUnitsOfItsPackage;
    procedure SplitActiveViewKeepsOneDocumentWithThreeViews;
    procedure ActiveViewEditConvergesOneVersionWithOneUndoEntry;
    procedure CloseActiveViewKeepsDocumentAlive;
    procedure FirstEditorTypingAppendsOneUndoEntry;
    procedure RefreshActiveEditorPushesDocumentText;
    procedure SaveAfterFirstEditorTypingKeepsHistoryAndClearsModified;
    procedure DirtyExternalChangeRoutesToReconcilerWithoutPrompt;
    procedure ACleanDocumentChangedOnDiskIsChanged;
    procedure NonOverlappingEditsAreMergeable;
    procedure OverlappingEditsConflictAtTheirLine;
    procedure ADeletedFileIsDeleted;
    procedure KeepHidesTheChangeUntilTheFileChangesAgain;
    procedure MergeAppliesBothSidesAndSaves;
    procedure AnUnchangedStampIsNotAChange;
    procedure KeepMineLetsTheNextSaveOverwrite;
    procedure ASaveWithoutKeepMineStillRefuses;
    procedure ReloadLoadsTheDiskTextIntoACleanDocument;
    procedure DiscardAndReloadDropsMyEdits;
    procedure TheDiskIsReadOnlyWhenTheStampChanges;
    procedure AMergeOverAConflictIsRefusedWithItsLine;
    procedure AReopenedDocumentDoesNotInheritAStaleChange;
    procedure KeepOnOneFileSurvivesVisitingAnother;
    procedure AKeepOnAnotherFileLeavesMineAlone;
    procedure KeepMineOnADeletedCleanFileWritesItBack;
    procedure KeepMineOnADeletedEditedFileWritesItBack;
    procedure ARecreatedFileMovesTheChangeOffDeleted;
    procedure ExternalChangeRefusalsSayWhy;
    procedure AMergeSavedUnderAnUnchangedStampLeavesNothingToAsk;
    procedure AProductSaveUnderAnUnchangedStampIsNotAChange;
  end;

implementation

function SetFileTime(AHandle: THandle; ACreated, AAccessed,
  AWritten: PInt64): LongBool; stdcall; external 'kernel32' name 'SetFileTime';

procedure RestoreWriteTime(const APath: string; AWritten: Int64);
var
  Handle: THandle;
begin
  Handle := FileOpen(APath, fmOpenReadWrite or fmShareDenyNone);
  if Handle = THandle(-1) then
    raise Exception.Create('cannot open to restore the write time: ' + APath);
  try
    if not SetFileTime(Handle, nil, nil, @AWritten) then
      raise Exception.Create('cannot restore the write time: ' + APath);
  finally
    FileClose(Handle);
  end;
end;

type
  ETyFakeProcessError = class(Exception);

const
  FakeCompilerPath = 'C:\fake\fpc.exe';
  FakeCompilerVersion = '3.2.2';
  FakeLazBuildPath = 'C:\fake\lazbuild.exe';
  ProductVersionForTests = '0.1.0.99';
  PrimaryConfigPathForTests = 'C:\fake\lazarus-config';
  FakeWorkerPathForTests = 'C:\fake\tyfpcode-langworker.exe';

constructor TFakeOutputSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
  FScrolledToEnd := True;
end;

function TFakeOutputSurface.IsScrolledToEnd: Boolean;
begin
  Result := FScrolledToEnd;
end;

procedure TFakeOutputSurface.SetScrolledToEnd(AValue: Boolean);
begin
  FScrolledToEnd := AValue;
end;

destructor TFakeOutputSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeOutputSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeOutputSurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
end;

procedure TFakeOutputSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeOutputSurface.EndUpdate;
begin
  Dec(FUpdateDepth);
end;

procedure TFakeOutputSurface.RemoveRows(AIndex, ACount: Integer);
var
  I: Integer;
begin
  for I := 1 to ACount do
    FRows.Delete(AIndex);
end;

procedure TFakeOutputSurface.ReplaceRow(AIndex: Integer; const AText: string);
begin
  FRows[AIndex] := AText;
end;

procedure TFakeOutputSurface.ScrollToEnd;
begin
  Inc(FScrollCount);
end;

constructor TFakeAppDialogs.Create;
begin
  inherited Create;
  FInputAnswers := TStringList.Create;
  FInputLedger := TStringList.Create;
  FMessages := TStringList.Create;
  FTrustAnswers := TStringList.Create;
  FTrustLedger := TStringList.Create;
  FShutdownAllowed := True;
  FUnsavedChoice := tucCancel;
end;

destructor TFakeAppDialogs.Destroy;
begin
  FInputAnswers.Free;
  FInputLedger.Free;
  FMessages.Free;
  FTrustAnswers.Free;
  FTrustLedger.Free;
  inherited Destroy;
end;

procedure TFakeAppDialogs.AcceptOpenPath(const APath: string);
begin
  FOpenAccepted := True;
  FOpenPath := APath;
end;

procedure TFakeAppDialogs.AcceptSavePath(const APath: string);
begin
  FSaveAccepted := True;
  FSavePath := APath;
end;

function TFakeAppDialogs.AskOpenPath(out APath: string): Boolean;
begin
  Inc(FOpenPrompts);
  APath := FOpenPath;
  Result := FOpenAccepted;
end;

function TFakeAppDialogs.AskSavePath(const ASuggestedPath: string;
  out APath: string): Boolean;
begin
  Inc(FSavePrompts);
  FSuggestedSavePath := ASuggestedPath;
  APath := FSavePath;
  Result := FSaveAccepted;
end;

function TFakeAppDialogs.AskUnsavedChanges(
  const APath: string): TTyUnsavedChoice;
begin
  Inc(FUnsavedPrompts);
  FUnsavedPath := APath;
  Result := FUnsavedChoice;
end;

function TFakeAppDialogs.AskTaskInput(const AInput: TTyTaskInput;
  const ALastValue: string; out AValue: string): Boolean;
begin
  Inc(FInputPrompts);
  FInputLedger.Add(AInput.Name + '=' + ALastValue);
  if FInputRefused then
  begin
    AValue := '';
    Exit(False);
  end;
  AValue := FInputAnswers.Values[AInput.Name];
  Result := True;
end;

function TFakeAppDialogs.AskTaskTrust(const ATask: TTyTask;
  const ATargetText: string; out AAllowed: Boolean): Boolean;
var
  CommandText: string;
  ShellText: string;
begin
  Inc(FTrustPrompts);
  if ATask.ShellLine <> '' then
  begin
    ShellText := 'interactive-shell';
    CommandText := ATask.ShellLine;
  end
  else
  begin
    ShellText := 'no-shell';
    CommandText := ATask.Executable;
  end;
  FTrustLedger.Add(ATask.Name + '|' + CommandText + '|' +
    TaskOriginName(ATask.Origin) + '|' + ATargetText + '|' + ShellText +
    '|' + ATask.WorkingDirectory);
  AAllowed := FTrustAnswers.Values[ATask.Name] <> 'deny';
  if FTrustAnswers.Values[ATask.Name] = 'cancel' then
    Exit(False);
  Result := True;
end;

procedure TFakeAppDialogs.AllowTaskTrust(const AName: string);
begin
  FTrustAnswers.Values[AName] := 'allow';
end;

function TFakeAppDialogs.AskShutdownWithActiveOperations(
  const AOperations: string): Boolean;
begin
  Inc(FShutdownPrompts);
  FShutdownOperations := AOperations;
  Result := FShutdownAllowed;
end;

function TFakeAppDialogs.AskConfirmation(const AQuestion: string): Boolean;
begin
  Inc(FConfirmPrompts);
  FConfirmQuestion := AQuestion;
  Result := FConfirmAnswer;
end;

procedure TFakeAppDialogs.AllowShutdown;
begin
  FShutdownAllowed := True;
end;

procedure TFakeAppDialogs.DeclineShutdown;
begin
  FShutdownAllowed := False;
end;

procedure TFakeAppDialogs.DenyTaskTrust(const AName: string);
begin
  FTrustAnswers.Values[AName] := 'deny';
end;

procedure TFakeAppDialogs.CancelTaskTrust(const AName: string);
begin
  FTrustAnswers.Values[AName] := 'cancel';
end;

procedure TFakeAppDialogs.AnswerTaskInput(const AName, AValue: string);
begin
  FInputAnswers.Values[AName] := AValue;
end;

procedure TFakeAppDialogs.RefuseTaskInputs;
begin
  FInputRefused := True;
end;

procedure TFakeAppDialogs.ReportMessage(const AMessage: string);
begin
  FMessages.Add(AMessage);
end;

constructor TFakeToolchainSource.Create;
begin
  inherited Create;
  FBindAccepted := True;
  FLazBuildPath := FakeLazBuildPath;
  MakeValid(FakeCompilerPath, FakeCompilerVersion);
end;

function TFakeToolchainSource.LocateLazBuild: string;
begin
  Result := FLazBuildPath;
end;

function TFakeToolchainSource.BindToolchain(
  const AToolchainId: string): Boolean;
begin
  Result := FBindAccepted;
  if Result then
    FBoundToolchainId := AToolchainId;
end;

function TFakeToolchainSource.BoundToolchainId: string;
begin
  Result := FBoundToolchainId;
end;

procedure TFakeToolchainSource.RefuseBindings;
begin
  FBindAccepted := False;
end;

function TFakeToolchainSource.GetWorkspaceId: string;
begin
  Result := FWorkspaceId;
end;

procedure TFakeToolchainSource.SetWorkspaceId(const AValue: string);
begin
  FWorkspaceId := AValue;
end;

function TFakeToolchainSource.Known: TFpcToolchain;
begin
  Result := FToolchain;
end;

function TFakeToolchainSource.Locate: TFpcToolchain;
begin
  Inc(FCallCount);
  Result := FToolchain;
end;

procedure TFakeToolchainSource.MakeInvalid(const AReason: string);
begin
  FToolchain.Executable := '';
  FToolchain.Version := '';
  FToolchain.TargetCpu := '';
  FToolchain.TargetOs := '';
  FToolchain.ErrorReason := AReason;
end;

procedure TFakeToolchainSource.MakeValid(const AExecutable, AVersion: string);
begin
  FToolchain.Executable := AExecutable;
  FToolchain.Version := AVersion;
  FToolchain.TargetCpu := 'x86_64';
  FToolchain.TargetOs := 'win64';
  FToolchain.ErrorReason := '';
end;

function ReadTextFile(const APath: string): string;
var
  Stream: TFileStream;
begin
  Result := '';
  if not FileExists(APath) then
    Exit;
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Length(Result) > 0 then
      Stream.ReadBuffer(Result[1], Length(Result));
  finally
    Stream.Free;
  end;
end;

constructor TFakeProcessRunner.Create;
begin
  inherited Create;
  FChunks := TStringList.Create;
  FWritten := TStringList.Create;
end;

destructor TFakeProcessRunner.Destroy;
begin
  FChunks.Free;
  FWritten.Free;
  inherited Destroy;
end;

procedure TFakeProcessRunner.WriteLine(const AText: string);
begin
  FWritten.Add(AText);
end;

function TFakeProcessRunner.IsRunning: Boolean;
begin
  Result := (FStartCount > 0) and not FExitObserved;
end;

function TFakeProcessRunner.OwnedProcessId: DWord;
begin
  Result := 0;
end;

function TFakeProcessRunner.StopOutcome: TProcessStopOutcome;
begin
  if FStopRequests = 0 then
    Result := psoNone
  else if FExitObserved then
    Result := psoStopped
  else if FIgnoresStop and (FPollsSinceStop >= FPollsBeforeDeadline) then
    Result := psoDeadlineExceeded
  else
    Result := psoPending;
end;

procedure TFakeProcessRunner.Detach;
begin
  Inc(FDetaches);
  FExitObserved := True;
end;

procedure TFakeProcessRunner.Poll;
var
  I: Integer;
  Pending: TStringList;
begin
  Inc(FPollsSinceStop);
  if FChunks.Count > 0 then
  begin
    Pending := TStringList.Create;
    try
      Pending.Assign(FChunks);
      FChunks.Clear;
      for I := 0 to Pending.Count - 1 do
        if Assigned(FOnChunk) then
          FOnChunk(Self, UTF8String(Pending[I]), False);
    finally
      Pending.Free;
    end;
  end;
  if FExitQueued and not FExitObserved then
  begin
    FExitObserved := True;
    if Assigned(FOnExit) then
      FOnExit(Self, FExitCode);
  end;
end;

procedure TFakeProcessRunner.QueueChunk(const AText: UTF8String);
begin
  FChunks.Add(string(AText));
end;

procedure TFakeProcessRunner.QueueExit(AExitCode: Integer);
begin
  FExitCode := AExitCode;
  FExitQueued := True;
end;

procedure TFakeProcessRunner.RequestStop;
begin
  Inc(FStopRequests);
  FPollsSinceStop := 0;
  if FIgnoresStop or FExitQueued then
    Exit;
  FExitCode := ProcessTerminationExitCode;
  FExitQueued := True;
end;

procedure TFakeProcessRunner.IgnoreStopRequests;
begin
  FIgnoresStop := True;
  FPollsBeforeDeadline := MaxInt;
end;

procedure TFakeProcessRunner.ExceedTheStopDeadlineAfter(APolls: Integer);
begin
  FIgnoresStop := True;
  FPollsBeforeDeadline := APolls;
end;

procedure TFakeProcessRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FOnChunk := AOnChunk;
end;

procedure TFakeProcessRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FOnExit := AOnExit;
end;

procedure TFakeProcessRunner.FailNextStart(const AMessage: string);
begin
  FStartFailure := AMessage;
end;

procedure TFakeProcessRunner.Start(const ASpec: TProcessSpec);
begin
  Inc(FStartCount);
  FSpec := ASpec;
  if Length(ASpec.Arguments) > 0 then
    FSourceTextAtStart :=
      ReadTextFile(ASpec.Arguments[High(ASpec.Arguments)]);
  if FStartFailure <> '' then
    raise ETyFakeProcessError.Create(FStartFailure);
end;

destructor TFakeProcessFactory.Destroy;
begin
  FLastRunner := nil;
  FLastRunnerRef := nil;
  inherited Destroy;
end;

procedure TFakeProcessFactory.FailEveryStart(const AMessage: string);
begin
  FStartFailure := AMessage;
end;

function TFakeProcessFactory.CreateRunner: ITyProcessRunner;
begin
  Inc(FCreatedCount);
  FLastRunner := TFakeProcessRunner.Create;
  if FStartFailure <> '' then
    FLastRunner.FailNextStart(FStartFailure);
  FLastRunnerRef := FLastRunner;
  SetLength(FRunners, Length(FRunners) + 1);
  FRunners[High(FRunners)] := FLastRunnerRef;
  Result := FLastRunnerRef;
end;

function TFakeProcessFactory.RunnerAt(AIndex: Integer): TFakeProcessRunner;
begin
  Result := nil;
  if (AIndex < 0) or (AIndex > High(FRunners)) then
    Exit;
  Result := FRunners[AIndex] as TFakeProcessRunner;
end;

procedure WriteBytes(const APath: string; const ABytes: RawByteString);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(ABytes) > 0 then
      Stream.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    Stream.Free;
  end;
end;

procedure TControllerTests.SetUp;
var
  EditorView: TTyEditorView;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('ty fpcode controller ');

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
    FToolchainsRef, FProcessesRef, ProductVersionForTests,
    PrimaryConfigPathForTests, FakeWorkerPathForTests);
end;

procedure TControllerTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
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
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the controller test tree is removed; a surviving entry means ' +
    'a live child still owns it: ' + FailedPath, Removed);
end;

function TControllerTests.ArtifactPathFor(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) +
    ChangeFileExt(AName, '.exe');
end;

function TControllerTests.LastRunnerBesideTheWorker: TFakeProcessRunner;
var
  Index: Integer;
begin
  for Index := FProcesses.CreatedCount - 1 downto 0 do
    if not SameFileName(FProcesses.RunnerAt(Index).Spec.Executable,
      FakeWorkerPathForTests) then
      Exit(FProcesses.RunnerAt(Index));
  Result := nil;
end;

function TControllerTests.DebugAdapterRunner: TFakeProcessRunner;
var
  Index: Integer;
begin
  for Index := FProcesses.CreatedCount - 1 downto 0 do
    if SameText(ExtractFileName(FProcesses.RunnerAt(Index).Spec.Executable),
      'tyfpcode-debugadapter.exe') then
      Exit(FProcesses.RunnerAt(Index));
  Result := nil;
end;

function TControllerTests.DebugRequest(AIndex: Integer): TTyDebugRequest;
var
  Reason: string;
begin
  AssertTrue('the debug adapter runs', Assigned(DebugAdapterRunner));
  AssertTrue('request ' + IntToStr(AIndex) + ' was written',
    AIndex < DebugAdapterRunner.Written.Count);
  AssertTrue('and decodes', TTyDebugProtocol.DecodeRequest(
    DebugAdapterRunner.Written[AIndex], Result, Reason));
end;

procedure TControllerTests.FeedDebug(AEvent: TTyDebugEvent;
  const APayload: string; AEpoch: Int64; ACorrelation: Int64);
var
  Response: TTyDebugResponse;
begin
  Response := Default(TTyDebugResponse);
  Response.Outcome := dbgOk;
  Response.Event := AEvent;
  Response.Correlation := ACorrelation;
  Response.StopEpoch := AEpoch;
  Response.Payload := APayload;
  DebugAdapterRunner.QueueChunk(UTF8String(
    TTyDebugProtocol.EncodeResponse(Response) + #10));
  FController.Poll;
end;

procedure TControllerTests.BuildHelloForDebugging;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'  WriteLn(1);'#10 +
    '  WriteLn(2);'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  LastRunnerBesideTheWorker.QueueExit(0);
  DrainController;
  AssertTrue('the build succeeded', FController.LastBuildSucceeded);
end;

function TControllerTests.ProcessesBesideTheWorker: Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to FProcesses.CreatedCount - 1 do
    if not SameFileName(FProcesses.RunnerAt(Index).Spec.Executable,
      FakeWorkerPathForTests) then
      Inc(Result);
end;

function TControllerTests.SourcePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + AName;
end;

function TControllerTests.WriteSource(const AName: string;
  const ABytes: RawByteString): string;
begin
  Result := SourcePath(AName);
  WriteBytes(Result, ABytes);
end;

function TControllerTests.ReadSource(const AName: string): string;
begin
  Result := ReadTextFile(SourcePath(AName));
end;

function TControllerTests.DiagnosticLine(const APath: string;
  ALine, AColumn: Integer; const AMessage: string): string;
begin
  Result := APath + '(' + IntToStr(ALine) + ',' + IntToStr(AColumn) +
    ') Error: ' + AMessage;
end;

function TControllerTests.LastRequestCorrelation: Int64;
var
  Digits: string;
  Index: Integer;
  Line: string;
begin
  Result := 0;
  if not Assigned(FProcesses.LastRunner) then
    Exit;
  if FProcesses.LastRunner.Written.Count = 0 then
    Exit;
  Line := FProcesses.LastRunner.Written[
    FProcesses.LastRunner.Written.Count - 1];
  Index := Pos('"id" : ', Line);
  if Index = 0 then
    Exit;
  Index := Index + Length('"id" : ');
  Digits := '';
  while (Index <= Length(Line)) and (Line[Index] in ['0'..'9']) do
  begin
    Digits := Digits + Line[Index];
    Inc(Index);
  end;
  Result := StrToInt64Def(Digits, 0);
end;

function TControllerTests.DriveRenameAnswer(
  const ATargetFile: string): Boolean;
var
  Response: TTyLangResponse;
begin
  FillChar(Response, SizeOf(Response), 0);
  Response.Reason := '';
  Response.Items := nil;
  Response.Outcome := loOk;
  Response.Correlation := LastRequestCorrelation;
  Response.SearchedCount := 1;
  Response.AddItem('OldName', '', ATargetFile, 1, 7, 0);
  Response.Items[0].Length := 7;
  FProcesses.LastRunner.QueueChunk(UTF8String(Response.Encode + #10));
  FController.Poll;
  Result := FController.PendingRenameValid;
end;

procedure TControllerTests.DrainController;
var
  Guard: Integer;
begin
  Guard := 0;
  while (FController.OperationState <> aosIdle) and (Guard < 100) do
  begin
    FController.Poll;
    Inc(Guard);
  end;
end;

function TControllerTests.BuildAndFinish(AExitCode: Integer): Boolean;
begin
  Result := FController.Build;
  if not Result then
    Exit;
  FProcesses.LastRunner.QueueExit(AExitCode);
  DrainController;
end;

function TControllerTests.OpenBuiltHello: Boolean;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  Result := FController.OpenFile(SourcePath('hello.lpr'));
  if not Result then
    Exit;
  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  Result := BuildAndFinish(0);
end;

procedure TControllerTests.DirtyCloseCancelledByTheUserChangesNothing;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertTrue('the edit marks the document dirty',
    FController.Document.Modified);

  FDialogs.UnsavedChoice := tucCancel;

  AssertFalse('a cancelled prompt refuses the close',
    FController.CloseDocument(0));
  AssertEquals('the user is asked exactly once', 1, FDialogs.UnsavedPrompts);
  AssertEquals('the prompt names the file at risk', SourcePath('first.pas'),
    FDialogs.UnsavedPath);
  AssertEquals('the document is still open', 1, FController.Documents.Count);
  AssertEquals('and it is still the same one', SourcePath('first.pas'),
    FController.Document.Path);
  AssertTrue('the unsaved edit survives', FController.Document.Modified);
  AssertEquals('the file on disk is untouched', 'unit first;',
    ReadSource('first.pas'));
end;

procedure TControllerTests.DirtyCloseApprovedWithSaveWritesTheFileFirst;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  FDialogs.UnsavedChoice := tucSave;

  AssertTrue('an approved close proceeds', FController.CloseDocument(0));
  AssertEquals('the file is written before the document goes',
    'unit edited;', ReadSource('first.pas'));
  AssertEquals('nothing remains open', 0, FController.Documents.Count);
  AssertNull('and no document is active', FController.Document);
end;

procedure TControllerTests.DirtyCloseApprovedWithDiscardLeavesTheFileUnchanged;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  FDialogs.UnsavedChoice := tucDiscard;

  AssertTrue('a discarded close proceeds', FController.CloseDocument(0));
  AssertEquals('the abandoned edit is never written', 'unit first;',
    ReadSource('first.pas'));
  AssertEquals('nothing remains open', 0, FController.Documents.Count);
end;

procedure TControllerTests.OpeningASecondFileLeavesTheFirstOpenAndUnprompted;
var
  OtherPath: string;
begin
  WriteSource('first.pas', 'unit first;');
  OtherPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('open the first file',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertTrue('the edit marks the document dirty',
    FController.Document.Modified);

  AssertTrue('the second file opens', FController.OpenFile(OtherPath));
  AssertEquals('both documents are open', 2, FController.Documents.Count);
  AssertEquals('opening never questions the document it does not replace', 0,
    FDialogs.UnsavedPrompts);
  AssertEquals('the second document is active', OtherPath,
    FController.Document.Path);
  AssertTrue('the first keeps its unsaved edit',
    FController.Documents[0].Modified);
  AssertEquals('and nothing was written to it', 'unit first;',
    ReadSource('first.pas'));
end;

procedure TControllerTests.OpenDiscardsTheDiagnosticsOfTheFileItReplaces;
var
  OtherDirectory, OtherFile: string;
begin
  WriteSource('broken.lpr', 'program broken;'#10'begin'#10'end.');
  AssertTrue('open the first source',
    FController.OpenFile(SourcePath('broken.lpr')));
  AssertTrue('the build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    'broken.lpr(3,3) Error: Identifier not found'#13#10));
  FProcesses.LastRunner.QueueExit(1);
  DrainController;
  AssertTrue('the diagnostic of the first file navigates',
    FController.NavigateDiagnostic(2));

  OtherDirectory := IncludeTrailingPathDelimiter(FTempDir) + 'elsewhere';
  AssertTrue('create the second directory', ForceDirectories(OtherDirectory));
  OtherFile := IncludeTrailingPathDelimiter(OtherDirectory) + 'broken.lpr';
  WriteBytes(OtherFile, 'program broken;'#10'begin'#10'end.');

  AssertTrue('open a same-named source in another directory',
    FController.OpenFile(OtherFile));

  AssertEquals('opening a file empties the output view', 0,
    FOutputSurface.Rows.Count);
  AssertFalse('no diagnostic of the replaced file survives the open',
    FController.NavigateDiagnostic(1));
end;

procedure TControllerTests.UnsupportedEncodingOpensReadOnlyWithAnExplanation;
var
  UnsupportedBytes: RawByteString;
begin
  UnsupportedBytes := '';
  SetLength(UnsupportedBytes, 1);
  UnsupportedBytes[1] := AnsiChar($81);
  WriteSource('binary.pas', UnsupportedBytes);

  AssertTrue('an unsupported file still opens',
    FController.OpenFile(SourcePath('binary.pas')));
  AssertTrue('the surface is read-only', FEditorSurface.ReadOnly);
  AssertEquals('the user is told exactly once', 1, FDialogs.Messages.Count);
  AssertTrue('the explanation names the encoding: ' + FDialogs.Messages[0],
    Pos('encoding', FDialogs.Messages[0]) > 0);
  AssertFalse('an unsupported document cannot be saved', FController.CanSave);
end;

procedure TControllerTests.MixedLineEndingsAreExplainedWhenTheFileOpens;
begin
  WriteSource('mixed.pas', 'unit mixed;'#10'interface'#13#10'implementation');

  AssertTrue('a mixed file still opens',
    FController.OpenFile(SourcePath('mixed.pas')));

  AssertEquals('the user is told when the file opens, not when it closes', 1,
    FDialogs.Messages.Count);
  AssertEquals('the explanation names the line endings',
    AppMessageMixedLineEndings, FDialogs.Messages[0]);
  FEditorSurface.SimulateUserEdit(UnicodeString('unit mixed;'#10'edited'));
  AssertFalse('Save is greyed out for the reason already given',
    FController.CanSave);
  AssertFalse('Build is greyed out for the reason already given',
    FController.CanBuild);
end;

procedure TControllerTests.BuildRefusesAnUnsupportedEncoding;
var
  UnsupportedBytes: RawByteString;
begin
  UnsupportedBytes := '';
  SetLength(UnsupportedBytes, 1);
  UnsupportedBytes[1] := AnsiChar($81);
  WriteSource('binary.pas', UnsupportedBytes);
  AssertTrue('open the unsupported file',
    FController.OpenFile(SourcePath('binary.pas')));
  FDialogs.Messages.Clear;

  AssertFalse('an unsupported document is not built', FController.Build);
  AssertFalse('Build stays unavailable', FController.CanBuild);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);
  AssertEquals('the refusal names the unsupported encoding',
    AppMessageReadOnlyEncoding, FDialogs.Messages[0]);
  AssertEquals('idle after a refused build', Ord(aosIdle),
    Ord(FController.OperationState));
end;

procedure TControllerTests.BuildRefusesContentThatCannotBeSaved;
begin
  WriteSource('mixed.pas', 'unit mixed;'#10'interface'#13#10'implementation');
  AssertTrue('open the mixed file',
    FController.OpenFile(SourcePath('mixed.pas')));
  AssertEquals('the open already explained the line endings', 1,
    FDialogs.Messages.Count);
  FEditorSurface.SimulateUserEdit(
    UnicodeString('unit mixed;'#10'edited'#13#10'end.'));
  AssertTrue('the document is dirty', FController.Document.Modified);
  AssertFalse('mixed line endings block saving', FController.Document.CanSave);
  FDialogs.Messages.Clear;

  AssertFalse('Build is unavailable for content that cannot be saved',
    FController.CanBuild);
  AssertFalse('unsaved content that cannot be saved is not built',
    FController.Build);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);
  AssertEquals('the refusal names the line endings, not a failed write',
    AppMessageMixedLineEndings, FDialogs.Messages[0]);
  AssertEquals('the file on disk is untouched',
    'unit mixed;'#10'interface'#13#10'implementation', ReadSource('mixed.pas'));
end;

procedure TControllerTests.BuildRefusesWithoutAToolchain;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FToolchains.MakeInvalid('fpc.exe not found on PATH');
  FDialogs.Messages.Clear;

  AssertFalse('a build without a compiler is refused', FController.Build);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);
  AssertTrue('the refusal carries the locator reason: ' + FDialogs.Messages[0],
    Pos('fpc.exe not found on PATH', FDialogs.Messages[0]) > 0);
end;

procedure TControllerTests.BuildThatCannotStartUnwindsToIdle;
var
  RowsAfterFailure: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FProcesses.FailEveryStart('Could not start process C:\fake\fpc.exe');
  FDialogs.Messages.Clear;

  AssertFalse('a build that cannot start refuses', FController.Build);

  AssertEquals('the state machine unwinds to idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('Build is offered again', FController.CanBuild);
  AssertEquals('the failure is reported once', 1, FDialogs.Messages.Count);
  AssertEquals('the report carries the start failure',
    'Could not start process C:\fake\fpc.exe', FDialogs.Messages[0]);
  AssertEquals('the failure is also written into the output view',
    'Could not start process C:\fake\fpc.exe',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);

  RowsAfterFailure := FOutputSurface.Rows.Count;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the abandoned runner no longer reaches the controller',
    RowsAfterFailure, FOutputSurface.Rows.Count);
  AssertFalse('an abandoned runner cannot publish an artifact',
    FController.ArtifactAvailable);

  FProcesses.FailEveryStart('');
  AssertTrue('a later build still starts', FController.Build);
  AssertEquals('the abandoned runner was released, not reused', 2,
    ProcessesBesideTheWorker);
end;

procedure TControllerTests.RefusalsWithoutADocumentNameTheirReason;
var
  Path: string;
begin
  AssertFalse('an empty workbench builds nothing', FController.Build);
  AssertEquals('the build refusal names the missing document',
    AppMessageBuildNeedsDocument, FDialogs.Messages[0]);

  AssertFalse('an empty workbench saves nothing', FController.Save);
  AssertEquals('the save refusal names the missing document',
    AppMessageSaveNeedsDocument, FDialogs.Messages[1]);

  AssertFalse('an empty workbench has nothing to save as',
    FController.SaveAs);
  AssertEquals('the save-as refusal names the missing document',
    AppMessageSaveNeedsDocument, FDialogs.Messages[2]);

  Path := SourcePath('absent.lpr');
  AssertFalse('a missing file does not open', FController.OpenFile(Path));
  AssertEquals('the open failure names the file it could not read', 0,
    Pos(AppMessageOpenFailed + Path, FDialogs.Messages[3]) - 1);

  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  FDialogs.Messages.Clear;
  AssertFalse('a second open is refused while the build runs',
    FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('the open refusal names the running operation',
    AppMessageOpenWhileBusy, FDialogs.Messages[0]);
end;

procedure TControllerTests.FailedWritesNameTheFileAndTheDirectory;
var
  BlockingFile: string;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FEditorSurface.SimulateUserEdit(UnicodeString('program hello;'#10'end.'));
  AssertEquals('make the source read-only', 0,
    FileSetAttr(SourcePath('hello.lpr'), faReadOnly));
  FDialogs.Messages.Clear;

  AssertFalse('a write that the file system refuses is reported',
    FController.Save);
  AssertEquals('the save failure names the file it could not write', 1,
    Pos(AppMessageSaveFailed + SourcePath('hello.lpr'),
    FDialogs.Messages[0]));
  AssertEquals('make the source writable again', 0,
    FileSetAttr(SourcePath('hello.lpr'), 0));

  AssertTrue('the pending edit still saves once the file allows it',
    FController.Save);
  BlockingFile := IncludeTrailingPathDelimiter(FTempDir) + 'lib';
  WriteBytes(BlockingFile, 'not a directory');
  FDialogs.Messages.Clear;

  AssertFalse('a unit output directory that cannot exist refuses the build',
    FController.Build);
  AssertEquals('no process is created', 0, FProcesses.CreatedCount);
  AssertEquals('the refusal names the directory it could not create', 1,
    Pos(AppMessageUnitDirectoryFailed, FDialogs.Messages[0]));
end;

procedure TControllerTests.BuildSavesDirtyContentBeforePlanning;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  WriteLn;'#10'end.'));

  AssertTrue('a savable dirty document builds', FController.Build);
  AssertEquals('exactly one process is created', 1, FProcesses.CreatedCount);
  AssertEquals('the compiler sees the saved text, not the loaded text',
    'program hello;'#10'begin'#10'  WriteLn;'#10'end.',
    FProcesses.LastRunner.SourceTextAtStart);
  AssertFalse('the document is clean once the build starts',
    FController.Document.Modified);
  AssertEquals('the controller is building', Ord(aosBuilding),
    Ord(FController.OperationState));
end;

procedure TControllerTests.BuildIsRefusedWhileAnotherBuildRuns;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the first build starts', FController.Build);
  FDialogs.Messages.Clear;

  AssertFalse('a concurrent build is refused', FController.Build);
  AssertFalse('Build is unavailable while building', FController.CanBuild);
  AssertEquals('only one process ever exists', 1, FProcesses.CreatedCount);
  AssertEquals('the refusal is explained once', 1, FDialogs.Messages.Count);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('the controller returns to idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('Build is available again', FController.CanBuild);
end;

procedure TControllerTests.BuildRecordsTheDocumentVersionItCompiled;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('an unbuilt document has no recorded build version', 0,
    Int64(FController.BuiltVersion));

  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  WriteLn;'#10'end.'));
  AssertTrue('the build starts', FController.Build);
  AssertEquals('the build records the version it saved and compiled',
    Int64(FController.Document.Version), Int64(FController.BuiltVersion));

  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  Halt(2);'#10'end.'));
  AssertTrue('an edit during the build moves the document ahead',
    FController.Document.Version > FController.BuiltVersion);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;

  AssertTrue('the finished build still reports success',
    FController.ArtifactAvailable or (FController.LastExitCode = 0));
  AssertTrue('the recorded version stays behind the edited document',
    FController.Document.Version > FController.BuiltVersion);

  FDialogs.UnsavedChoice := tucDiscard;
  AssertTrue('opening another file forgets the recorded version',
    FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('a freshly opened document has no recorded build version', 0,
    Int64(FController.BuiltVersion));
end;

procedure TControllerTests.BuildPublishesTheExactCommandAndKeepsRawOutput;
var
  CommandRow: string;
  I: Integer;
  Noise: string;
  SeenNoise: Boolean;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);

  CommandRow := FOutputSurface.Rows[1];
  AssertTrue('the first row names the compiler: ' + CommandRow,
    Pos(FakeCompilerPath, CommandRow) > 0);
  AssertTrue('the first row names the source: ' + CommandRow,
    Pos(SourcePath('hello.lpr'), CommandRow) > 0);
  AssertTrue('the first row requests a rebuild: ' + CommandRow,
    Pos('-B', CommandRow) > 0);

  Noise := 'Free Pascal Compiler version 3.2.2 [2021/05/16] for x86_64';
  FProcesses.LastRunner.QueueChunk(UTF8String(Noise + #13#10 +
    'Compiling hello.lpr'#13#10));
  FController.Poll;

  SeenNoise := False;
  for I := 0 to FOutputSurface.Rows.Count - 1 do
    if FOutputSurface.Rows[I] = Noise then
      SeenNoise := True;
  AssertTrue('non-diagnostic output is retained verbatim', SeenNoise);
  AssertEquals('a carriage return never becomes its own row',
    'Compiling hello.lpr',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.ABuildWritesToTheBuildChannelAndShowsIt;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  FController.OutputChannels.Show(tocLanguage);

  AssertTrue('the build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String('Compiling hello.lpr'#13#10));
  FProcesses.LastRunner.QueueExit(0);
  DrainController;

  AssertEquals('the build shows its channel', Ord(tocBuild),
    Ord(FController.OutputChannels.Shown));
  AssertTrue('the build rows are in the build channel',
    FController.OutputChannels.View(tocBuild).RowCount >= 3);
  AssertEquals('the build output reached the surface',
    FController.OutputChannels.View(tocBuild).RowCount,
    FOutputSurface.Rows.Count);
  AssertEquals('the run channel stays empty', 0,
    FController.OutputChannels.View(tocRun).RowCount);
  AssertEquals('the language channel stays empty', 0,
    FController.OutputChannels.View(tocLanguage).RowCount);
end;

procedure TControllerTests.ARunLeavesTheBuildChannelsRows;
var
  BuildRows: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  AssertTrue('the build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    DiagnosticLine(SourcePath('hello.lpr'), 3, 5, 'Identifier not found') +
    #13#10));
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  BuildRows := FController.OutputChannels.View(tocBuild).RowCount;
  AssertTrue('the build wrote rows', BuildRows >= 3);

  AssertTrue('the run starts', FController.Run);
  FProcesses.LastRunner.QueueChunk(UTF8String('printed by the program'#13#10));
  FController.Poll;

  AssertEquals('the run shows its channel', Ord(tocRun),
    Ord(FController.OutputChannels.Shown));
  AssertEquals('the build rows survive the run', BuildRows,
    FController.OutputChannels.View(tocBuild).RowCount);
  AssertEquals('the run rows are the run channel''s', 2,
    FController.OutputChannels.View(tocRun).RowCount);
  AssertEquals('the program line is in the run channel',
    'printed by the program',
    FController.OutputChannels.View(tocRun).RowText(1));
end;

procedure TControllerTests.AReferencesAnswerShowsTheLanguageChannel;
var
  Response: TTyLangResponse;
begin
  AssertTrue('the unit opens', FController.OpenFile(
    WriteSource('here.pas', 'unit here;'#10'end.'#10)));
  FOutputView.AppendLine('a build row');
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('', '', 'C:\there.pas', 3, 4, 0);

  FController.HandleLanguageResponse(nil, lrkReferences, Response);

  AssertEquals('the answer shows the language channel', Ord(tocLanguage),
    Ord(FController.OutputChannels.Shown));
  AssertEquals('the reference is a language row', 'C:\there.pas(3,4)',
    FController.OutputChannels.View(tocLanguage).RowText(0));
  AssertEquals('the surface shows the reference', 1,
    FOutputSurface.Rows.Count);
  AssertEquals('the build channel keeps its row', 1,
    FOutputView.RowCount);
end;

procedure TControllerTests.NavigateDiagnosticReadsTheShownChannel;
var
  Path: string;
begin
  Path := WriteSource('here.pas', 'unit here;'#10'end.'#10);
  AssertTrue('the unit opens', FController.OpenFile(Path));
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(Path, 1, 6, 'something wrong'));
  FController.OutputChannels.View(tocRun).AppendLine('program output');
  AssertTrue('the build row navigates while build is shown',
    FController.NavigateDiagnostic(0));

  FController.OutputChannels.Show(tocRun);

  AssertFalse('row 0 of the run channel never navigates',
    FController.NavigateDiagnostic(0));
  FController.OutputChannels.Show(tocBuild);
  AssertTrue('the build row navigates again',
    FController.NavigateDiagnostic(0));
end;

procedure TControllerTests.BuildClearsTheOutputAndDiagnosticsOfThePreviousBuild;
var
  StaleRow: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the first build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    DiagnosticLine(SourcePath('hello.lpr'), 3, 5, 'Identifier not found') +
    #13#10 + 'Compiling hello.lpr'#13#10));
  FProcesses.LastRunner.QueueExit(1);
  DrainController;
  StaleRow := 2;
  AssertTrue('the first build leaves a navigable diagnostic behind',
    FController.NavigateDiagnostic(StaleRow));
  AssertTrue('the first build leaves output behind',
    FOutputSurface.Rows.Count > 1);

  AssertTrue('the second build starts', FController.Build);

  AssertEquals('a new build starts from an empty output view', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('no row of the previous build survives', -1,
    FOutputSurface.Rows.IndexOf('Compiling hello.lpr'));
  AssertTrue('the new command row is the published command',
    Pos(FakeCompilerPath, FOutputSurface.Rows[1]) > 0);
  AssertFalse('no diagnostic of the previous build survives',
    FController.NavigateDiagnostic(StaleRow));
end;

procedure TControllerTests.DiagnosticActivationNavigatesOnlyTheActiveSource;
var
  ForeignRow, MatchingRow, PlainRow: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);

  FProcesses.LastRunner.QueueChunk(UTF8String(
    DiagnosticLine(SourcePath('hello.lpr'), 3, 5, 'Identifier not found') +
    #13#10 +
    DiagnosticLine(SourcePath('other.lpr'), 9, 2, 'Identifier not found') +
    #13#10 + 'Compiling hello.lpr'#13#10));
  FController.Poll;

  MatchingRow := FOutputSurface.Rows.Count - 3;
  ForeignRow := FOutputSurface.Rows.Count - 2;
  PlainRow := FOutputSurface.Rows.Count - 1;

  AssertTrue('a diagnostic in the open source navigates',
    FController.NavigateDiagnostic(MatchingRow));
  AssertEquals('the caret lands on the diagnostic line', 2,
    FEditorSurface.CaretLine);
  AssertEquals('the caret lands on the diagnostic column', 4,
    FEditorSurface.CaretColumn);

  FDialogs.Messages.Clear;
  AssertFalse('a diagnostic in a file that is not on disk never navigates',
    FController.NavigateDiagnostic(ForeignRow));
  AssertEquals('the caret is unmoved by an unreachable diagnostic', 2,
    FEditorSurface.CaretLine);
  AssertEquals('no document is opened for a file that is not on disk', 1,
    FController.Documents.Count);
  AssertEquals('an unreachable diagnostic reports nothing at all', 0,
    FDialogs.Messages.Count);
  AssertFalse('clicking it again still reports nothing',
    FController.NavigateDiagnostic(ForeignRow));
  AssertEquals('so a list of them cannot cascade dialogs', 0,
    FDialogs.Messages.Count);
  AssertFalse('a plain output row is not a diagnostic',
    FController.NavigateDiagnostic(PlainRow));
  AssertFalse('a row outside the output is not a diagnostic',
    FController.NavigateDiagnostic(FOutputSurface.Rows.Count + 5));
end;

function TControllerTests.CopyCorpusProject: string;
begin
  Result := SourcePath('build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Result);
  CopyTestFile(LpiFixturePath('build_modes.lpr'),
    SourcePath('build_modes.lpr'));
  CopyTestFile(LpiFixturePath('helper.pas'), SourcePath('helper.pas'));
end;

procedure TControllerTests.OpeningAProjectExposesIt;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the project is exposed', Assigned(FController.Project));
  AssertEquals('the project carries its title', 'build modes',
    FController.Project.Title);
  AssertEquals('the project declares two units', 2,
    FController.Project.UnitCount);
end;

procedure TControllerTests.OpeningAProjectOpensItsMainUnit;
var
  MainPath: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  MainPath := FController.Project.MainUnitPath;
  AssertTrue('the project names a main unit', MainPath <> '');
  AssertTrue('the main unit is open', Assigned(FController.Document));
  AssertTrue('the open document is the main unit',
    SameFileName(FController.Document.Path, MainPath));
end;

function TControllerTests.WriteProjectWithOwnPackages: string;
begin
  ForceDirectories(SourcePath('app'));
  ForceDirectories(SourcePath('packages'));
  ForceDirectories(SourcePath('core'));
  WriteSource('app' + PathDelim + 'app.lpr', 'program app;'#10'begin'#10'end.'#10);
  WriteSource('core' + PathDelim + 'coreunit.pas', 'unit coreunit;'#10'end.'#10);
  WriteSource('packages' + PathDelim + 'own_core.lpk',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><Package Version="5"><Name Value="own_core"/>' +
    '<CompilerOptions><SearchPaths><OtherUnitFiles Value="..\core"/>' +
    '</SearchPaths></CompilerOptions>' +
    '<Files Count="1"><Item1><Filename Value="..\core\coreunit.pas"/>' +
    '<UnitName Value="coreunit"/></Item1></Files></Package></CONFIG>'#10);
  WriteSource('packages' + PathDelim + 'own_ui.lpk',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><Package Version="5"><Name Value="own_ui"/>' +
    '<RequiredPkgs Count="1"><Item1><PackageName Value="own_core"/>' +
    '<DefaultFilename Value="own_core.lpk"/></Item1></RequiredPkgs>' +
    '</Package></CONFIG>'#10);
  Result := WriteSource('app' + PathDelim + 'app.lpi',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/><BuildModes Count="1">' +
    '<Item1 Name="Default" Default="True"/></BuildModes>' +
    '<RequiredPackages Count="2">' +
    '<Item1><PackageName Value="own_ui"/>' +
    '<DefaultFilename Value="..\packages\own_ui.lpk"/></Item1>' +
    '<Item2><PackageName Value="LCL"/></Item2></RequiredPackages>' +
    '<Units Count="1"><Unit0><Filename Value="app.lpr"/>' +
    '<IsPartOfProject Value="True"/></Unit0></Units>' +
    '</ProjectOptions></CONFIG>'#10);
end;

procedure TControllerTests.OpeningAProjectLoadsThePackagesItSaysWhereToFind;
begin
  AssertTrue('the project opens',
    FController.OpenProject(WriteProjectWithOwnPackages));
  AssertTrue('the package it names with a default file is loaded',
    Assigned(FController.Graph.FindPackage('own_ui')));
  AssertTrue('and the one that package names in turn',
    Assigned(FController.Graph.FindPackage('own_core')));
  AssertEquals('a package named without a file is not invented', 2,
    FController.Graph.PackageCount);
end;

procedure TControllerTests.RestoringAProjectMakesItActiveAndOpensNoDocument;
var
  ProjectPath: string;
begin
  ProjectPath := CopyCorpusProject;
  AssertTrue('the corpus project is restored',
    FController.RestoreProject(ProjectPath));
  AssertEquals('it is the active project', ExpandFileName(ProjectPath),
    FController.ActiveProjectPath);
  AssertTrue('its main unit is on disk',
    FileExists(FController.Project.MainUnitPath));
  AssertEquals('yet restoring it opens no document; the session does that',
    0, FController.Documents.Count);
end;

procedure TControllerTests.OpeningAProjectWithNoMainUnitOnDiskOpensNoDocument;
var
  ProjectPath: string;
begin
  ProjectPath := SourcePath('build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpi'), ProjectPath);
  CopyTestFile(LpiFixturePath('helper.pas'), SourcePath('helper.pas'));
  AssertTrue('a project whose main unit is absent still opens',
    FController.OpenProject(ProjectPath));
  AssertTrue('the project is exposed', Assigned(FController.Project));
  AssertEquals('but a main unit that is not on disk opens no document', 0,
    FController.Documents.Count);
end;

procedure TControllerTests.OpeningAMalformedProjectReportsAndLeavesNone;
var
  Path: string;
begin
  Path := WriteSource('broken.lpi', '<CONFIG>'#13#10);
  FDialogs.Messages.Clear;
  AssertFalse('a malformed project must not open',
    FController.OpenProject(Path));
  AssertFalse('no project is left behind', Assigned(FController.Project));
  AssertEquals('exactly one message is reported', 1,
    FDialogs.Messages.Count);
  AssertTrue('the failure names the file',
    Pos('broken.lpi', FDialogs.Messages[0]) > 0);
end;

procedure TControllerTests.BuildWithAProjectSavesEveryModifiedProjectUnit;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the first unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertTrue('the second unit must open',
    FController.OpenFile(FController.Project.Units[1].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  AssertEquals('both units are modified', 2,
    FController.Documents.ModifiedCount);
  FToolchains.MakeInvalid('no compiler for this case');
  FController.Build;
  AssertEquals('both units were saved before the refusal', 0,
    FController.Documents.ModifiedCount);
end;

procedure TControllerTests.BuildDoesNotSaveAFileOutsideTheProject;
var
  StrangerPath: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  StrangerPath := WriteSource('stranger.pas',
    'unit stranger;'#13#10'end.'#13#10);
  AssertTrue('the stranger must open', FController.OpenFile(StrangerPath));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  AssertEquals('two documents are modified', 2,
    FController.Documents.ModifiedCount);
  FToolchains.MakeInvalid('no compiler for this case');
  FController.Build;
  AssertEquals('only the project unit was saved', 1,
    FController.Documents.ModifiedCount);
  AssertTrue('the file outside the project is still unsaved',
    FController.Documents[
      FController.Documents.IndexOfPath(StrangerPath)].Modified);
end;

procedure TControllerTests.BuildDoesNotStartWhenARequiredSaveFails;
var
  FirstPath: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FirstPath := FController.Project.Units[0].Path;
  AssertTrue('the first unit must open', FController.OpenFile(FirstPath));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));

  AssertEquals('make the project unit unwritable', 0,
    FileSetAttr(FirstPath, faReadOnly));
  try
    AssertFalse('a build must not start when a required save fails',
      FController.Build);
    AssertEquals('the controller stays idle', Ord(aosIdle),
      Ord(FController.OperationState));
  finally
    AssertEquals('make the project unit writable again', 0,
      FileSetAttr(FirstPath, 0));
  end;
end;

procedure TControllerTests.BuildWithoutAProjectStillUsesTheDirectPlanner;
var
  Path: string;
begin
  Path := WriteSource('solo.lpr',
    'program solo;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('solo.lpr must open', FController.OpenFile(Path));
  AssertFalse('no project is open', Assigned(FController.Project));
  AssertTrue('the build starts', FController.Build);
  AssertTrue('the direct compiler was invoked',
    Pos('fpc', LowerCase(FProcesses.LastRunner.Spec.Executable)) > 0);
end;

procedure TControllerTests.BuildWithAProjectUsesLazBuild;
var
  Arguments: TProcessArguments;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the build starts', FController.Build);
  AssertTrue('lazbuild was invoked',
    Pos('lazbuild', LowerCase(FProcesses.LastRunner.Spec.Executable)) > 0);
  Arguments := FProcesses.LastRunner.Spec.Arguments;
  AssertTrue('the project file was passed',
    Pos('build_modes.lpi', Arguments[High(Arguments)]) > 0);
  AssertTrue('the primary config path was passed',
    Pos(PrimaryConfigPathForTests, Arguments[0]) > 0);
end;

procedure TControllerTests.BuildWithAProjectRefusesWithoutLazBuild;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FToolchains.LazBuildPath := '';
  FDialogs.Messages.Clear;
  AssertFalse('a project build without lazbuild must be refused',
    FController.Build);
  AssertTrue('the refusal names lazbuild',
    Pos('lazbuild', LowerCase(FDialogs.Messages.Text)) > 0);
end;

function LanguageWrites(AFactory: TFakeProcessFactory;
  const AKind: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  if not Assigned(AFactory.LastRunner) then
    Exit;
  for Index := 0 to AFactory.LastRunner.Written.Count - 1 do
    if Pos('"kind" : "' + AKind + '"',
      AFactory.LastRunner.Written[Index]) > 0 then
      Inc(Result);
end;

procedure TControllerTests.LanguageIsUnavailableWithoutAProject;
var
  Reason: string;
begin
  AssertFalse('no project means no Pascal analysis',
    FController.LanguageAvailable(Reason));
  AssertEquals('and the reason says so', AppMessageLanguageNeedsProject,
    Reason);
end;

procedure TControllerTests.OpeningAProjectStartsTheLanguageWorker;
var
  Reason: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project makes Pascal analysis available',
    FController.LanguageAvailable(Reason));
  AssertEquals('and there is nothing to explain', '', Reason);
end;

function LanguageArgument(AFactory: TFakeProcessFactory;
  const AName: string; out AValue: string): Boolean;
var
  Index: Integer;
  Prefix: string;
begin
  AValue := '';
  Result := False;
  if not Assigned(AFactory.LastRunner) then
    Exit;
  Prefix := '--' + AName + '=';
  for Index := 0 to High(AFactory.LastRunner.Spec.Arguments) do
    if Pos(Prefix, AFactory.LastRunner.Spec.Arguments[Index]) = 1 then
    begin
      AValue := Copy(AFactory.LastRunner.Spec.Arguments[Index],
        Length(Prefix) + 1, MaxInt);
      Exit(True);
    end;
end;

procedure TControllerTests.APackagesFoldersReachTheWorker;
var
  UnitPaths: string;
begin
  AssertTrue('the project opens',
    FController.OpenProject(WriteProjectWithOwnPackages));
  FController.Poll;
  AssertTrue('the worker was started',
    LanguageArgument(FProcesses, 'unit-paths', UnitPaths));
  AssertTrue('and searches the folder of a package the project needs: ' +
    UnitPaths, Pos(LowerCase(ExcludeTrailingPathDelimiter(
    SourcePath('core'))), LowerCase(UnitPaths)) > 0);
end;

procedure TControllerTests.NoLanguageRequestIsIssuedForAFileThatIsNotPascal;
var
  Path: string;
begin
  Path := WriteSource('notes.txt', 'notes'#13#10);
  AssertTrue('notes.txt must open', FController.OpenFile(Path));
  FController.Poll;
  FDialogs.Messages.Clear;
  AssertFalse('go to definition is refused in a text file without a project',
    FController.GoToDefinition(1, 1));
  AssertTrue('and it says why',
    Pos(AppMessageLanguageNeedsProject, FDialogs.Messages.Text) > 0);
  AssertEquals('no worker was started for it', 0,
    LanguageWrites(FProcesses, 'open'));
end;

procedure TControllerTests.ALonePascalFileIsAnalysedFromItsOwnFolder;
var
  Path, Project, Reason, Root: string;
begin
  Path := WriteSource('solo.pas', 'unit solo;'#13#10'end.'#13#10);
  AssertTrue('solo.pas must open', FController.OpenFile(Path));
  FController.Poll;
  AssertTrue('a lone Pascal file is analysed: ' + Reason,
    FController.LanguageAvailable(Reason));
  AssertTrue('the worker was started',
    LanguageArgument(FProcesses, 'root', Root));
  AssertEquals('in the file''s own folder',
    ExtractFileDir(ExpandFileName(Path)), Root);
  LanguageArgument(FProcesses, 'project', Project);
  AssertEquals('with no project named', '', Project);
  AssertTrue('and the file reaches it as a mirror',
    LanguageWrites(FProcesses, 'open') > 0);
end;

procedure TControllerTests.GoToDefinitionInALoneFileAsksTheWorker;
var
  Path: string;
begin
  Path := WriteSource('solo.pas', 'unit solo;'#13#10'end.'#13#10);
  AssertTrue('solo.pas must open', FController.OpenFile(Path));
  FController.Poll;
  FDialogs.Messages.Clear;
  AssertTrue('go to definition is sent', FController.GoToDefinition(1, 6));
  AssertEquals('one definition request reached the worker', 1,
    LanguageWrites(FProcesses, 'definition'));
  AssertEquals('and nothing was refused', '', Trim(FDialogs.Messages.Text));
end;

procedure TControllerTests.ReferencesInALoneFileSearchTheUnitsBesideIt;
var
  Index: Integer;
  Path, Request: string;
begin
  Path := WriteSource('solo.pas', 'unit solo;'#13#10'end.'#13#10);
  WriteSource('other.pas', 'unit other;'#13#10'end.'#13#10);
  WriteSource('notes.txt', 'notes'#13#10);
  AssertTrue('solo.pas must open', FController.OpenFile(Path));
  FController.Poll;
  AssertTrue('find references is sent',
    FController.RequestReferences(1, 6));
  Request := '';
  for Index := 0 to FProcesses.LastRunner.Written.Count - 1 do
    if Pos('"kind" : "references"',
      FProcesses.LastRunner.Written[Index]) > 0 then
      Request := FProcesses.LastRunner.Written[Index];
  AssertTrue('the request searches the unit beside it: ' + Request,
    Pos('other.pas', Request) > 0);
  AssertTrue('and the file itself', Pos('solo.pas', Request) > 0);
  AssertEquals('but not a text file', 0, Pos('notes.txt', Request));
end;

procedure TControllerTests.ALoneFileInAnotherFolderMovesTheAnalysisThere;
var
  FirstPath, Root, SecondPath: string;
begin
  FirstPath := WriteSource('solo.pas', 'unit solo;'#13#10'end.'#13#10);
  ForceDirectories(SourcePath('elsewhere'));
  SecondPath := WriteSource('elsewhere' + PathDelim + 'far.pas',
    'unit far;'#13#10'end.'#13#10);
  AssertTrue('the first file opens', FController.OpenFile(FirstPath));
  FController.Poll;
  AssertTrue('the second file opens', FController.OpenFile(SecondPath));
  FController.Poll;
  AssertTrue('a worker is running', LanguageArgument(FProcesses, 'root', Root));
  AssertEquals('and it analyses the second file''s folder',
    ExtractFileDir(ExpandFileName(SecondPath)), Root);
end;

procedure TControllerTests.ATabThatIsNotPascalKeepsTheWorkerRunning;
var
  Created: Integer;
  NotesPath, Path, Reason: string;
begin
  Path := WriteSource('solo.pas', 'unit solo;'#13#10'end.'#13#10);
  NotesPath := WriteSource('notes.txt', 'notes'#13#10);
  AssertTrue('solo.pas must open', FController.OpenFile(Path));
  FController.Poll;
  AssertTrue('it is analysed', FController.LanguageAvailable(Reason));
  Created := FProcesses.CreatedCount;
  AssertTrue('notes.txt opens', FController.OpenFile(NotesPath));
  FController.Poll;
  AssertTrue('switching back to the unit', FController.ActivateDocument(0));
  FController.Poll;
  AssertTrue('it is still analysed', FController.LanguageAvailable(Reason));
  AssertEquals('by the same worker, not a restarted one', Created,
    FProcesses.CreatedCount);
  AssertTrue('which was never asked to stop',
    FProcesses.LastRunner.StopRequests = 0);
end;

procedure TControllerTests.OpeningADocumentMirrorsItToTheWorker;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.Poll;
  AssertTrue('the document reaches the worker as a mirror',
    LanguageWrites(FProcesses, 'open') +
    LanguageWrites(FProcesses, 'change') > 0);
end;

procedure TControllerTests.EditingADocumentSendsAVersionedChange;
var
  Before: Integer;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.Poll;
  Before := LanguageWrites(FProcesses, 'change');

  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  FController.Poll;
  Sleep(LanguageSettleMs + 50);
  FController.Poll;
  AssertTrue('an edit sends a fresh mirror',
    LanguageWrites(FProcesses, 'change') > Before);
end;

procedure TControllerTests.ClosingAProjectLeavesItsMainUnitAnalysedAlone;
var
  Created: Integer;
  Project, Reason: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.Poll;
  AssertTrue('analysis is available', FController.LanguageAvailable(Reason));
  AssertTrue('the worker names the project',
    LanguageArgument(FProcesses, 'project', Project) and (Project <> ''));
  Created := FProcesses.CreatedCount;
  FController.CloseProject;
  AssertEquals('the outline is cleared', 0, Length(FController.Outline));
  FController.Poll;
  AssertTrue('the main unit left open is still analysed: ' + Reason,
    FController.LanguageAvailable(Reason));
  AssertEquals('a new worker is started for it', Created + 1,
    FProcesses.CreatedCount);
  AssertEquals('and asked for its outline', 1,
    LanguageWrites(FProcesses, 'outline'));
  LanguageArgument(FProcesses, 'project', Project);
  AssertEquals('by a worker for a lone file, with no project named', '',
    Project);
end;

procedure TControllerTests.AWorkerThatCannotStartLeavesAnalysisUnavailable;
var
  Reason: string;
begin
  FProcesses.FailEveryStart('Could not start process');
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.Poll;
  AssertFalse('a worker that cannot start leaves analysis unavailable',
    FController.LanguageAvailable(Reason));
  AssertTrue('and the reason names the failure',
    Pos('Could not start process', Reason) > 0);
end;

procedure TControllerTests.RunIsOfferedForABuiltProjectWithMainUnitOpen;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertFalse('Run is refused before a build', FController.CanRun);
  AssertTrue('the build starts', FController.Build);
  ForceDirectories(ExtractFileDir(FController.ArtifactPath));
  WriteBytes(FController.ArtifactPath, 'a compiled artifact');
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('the main unit stays open', 1, FController.Documents.Count);
  AssertTrue('a built project is runnable with its main unit open',
    FController.CanRun);
end;

procedure TControllerTests.RunIsRefusedWhileAProjectUnitIsModified;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the build starts', FController.Build);
  ForceDirectories(ExtractFileDir(FController.ArtifactPath));
  WriteBytes(FController.ArtifactPath, 'a compiled artifact');
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertTrue('a built project is runnable', FController.CanRun);

  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  AssertFalse('a modified project unit makes the artifact stale',
    FController.CanRun);
  FDialogs.Messages.Clear;
  AssertFalse('Run says so rather than launching a stale binary',
    FController.Run);
  AssertTrue('the refusal names staleness',
    Pos(AppMessageRunStaleArtifact, FDialogs.Messages.Text) > 0);
end;

function TControllerTests.CrossFolder: string;
var
  Name: string;
begin
  Result := SourcePath('fpcupdeluxe');
  ForceDirectories(Result + '\fpc\bin\i386-win32');
  for Name in TStringArray.Create('fpc', 'ppc386', 'ppcrossa64') do
    WriteBytes(Result + '\fpc\bin\i386-win32\' + Name + '.exe', '');
  for Name in TStringArray.Create('i386-win32', 'aarch64-linux') do
  begin
    ForceDirectories(Result + '\fpc\units\' + Name + '\rtl');
    WriteBytes(Result + '\fpc\units\' + Name + '\rtl\system.ppu', '');
  end;
end;

procedure TControllerTests.AChosenPlatformIsBuilt;
var
  Index: Integer;
  Names: string;
begin
  FController.CompilerFolders := [CrossFolder];
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  Names := '';
  for Index := 0 to High(FController.Platforms) do
    Names := Names + ' ' + FController.Platforms[Index].Name;
  AssertEquals('the toolchain and what the other compiler adds',
    ' i386-win32 x86_64-win64 aarch64-linux', Names);
  AssertEquals('at first the toolchain decides', 'x86_64-win64',
    FController.ActivePlatform.Name);
  FController.ChoosePlatform('aarch64-linux');
  AssertEquals('aarch64-linux', FController.ActivePlatform.Name);
  AssertTrue('the build starts', FController.Build);
  AssertTrue('for that platform: ' + LastLazBuildArguments, Pos(
    '--os=linux --cpu=aarch64 --compiler=' + SourcePath('fpcupdeluxe') +
    '\fpc\bin\i386-win32\fpc.exe ', LastLazBuildArguments) > 0);
  AssertEquals('its program has no ending', '',
    ExtractFileExt(FController.ArtifactPath));
  FinishLastBuild(0);
  FController.ChoosePlatform('x86_64-win64');
  AssertTrue(FController.Build);
  AssertEquals('the usual compiler is not named', 0, Pos('--compiler',
    LastLazBuildArguments));
  FinishLastBuild(0);
  FController.ChoosePlatform('');
  AssertTrue(FController.Build);
  AssertEquals('without a choice nothing is', 0, Pos('--os',
    LastLazBuildArguments));
end;

procedure TControllerTests.TheAnalysisAsksTheCompilerOfThePlatform;
var
  Value: string;
begin
  FController.CompilerFolders := [CrossFolder];
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.Poll;
  AssertTrue(LanguageArgument(FProcesses, 'compiler', Value));
  AssertEquals('the usual one at first', FakeCompilerPath, Value);
  FController.ChoosePlatform('aarch64-linux');
  FController.Poll;
  AssertTrue(LanguageArgument(FProcesses, 'compiler', Value));
  AssertEquals('then the one that has the units of the platform',
    SourcePath('fpcupdeluxe') + '\fpc\bin\i386-win32\fpc.exe', Value);
  AssertTrue(LanguageArgument(FProcesses, 'os', Value));
  AssertEquals('linux', Value);
end;

procedure TControllerTests.LaunchingBuildsWhatWasNeverBuilt;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('Run is offered before a build', FController.CanLaunch);
  AssertTrue('and starts one', FController.Launch(tlkRun));
  AssertEquals('building', Ord(aosBuilding), Ord(FController.OperationState));
  AssertEquals('nothing runs yet', Ord(tlkNone),
    Ord(FController.TakeLaunched));
  FinishLastBuild(0);
  AssertEquals('the build ends first', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('with the program still to come', FController.LaunchPending);
  FController.Poll;
  AssertEquals('then the program runs', Ord(aosRunning),
    Ord(FController.OperationState));
  AssertEquals('the one that was built', FController.ArtifactPath,
    FProcesses.LastRunner.Spec.Executable);
  AssertEquals('and the window is told once', Ord(tlkRun),
    Ord(FController.TakeLaunched));
  AssertEquals(Ord(tlkNone), Ord(FController.TakeLaunched));
end;

procedure TControllerTests.LaunchOnce;
begin
  AssertTrue('the program is launched', FController.Launch(tlkRun));
  if FController.OperationState = aosBuilding then
  begin
    FinishLastBuild(0);
    FController.Poll;
  end;
  AssertEquals('it runs', Ord(aosRunning), Ord(FController.OperationState));
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('and ends', Ord(aosIdle), Ord(FController.OperationState));
end;

procedure TControllerTests.AProgramWithoutANameIsFoundAndRun;
var
  Built: string;
begin
  WriteSource('admin.lpr', 'program admin;'#10'begin'#10'end.'#10);
  AssertTrue('a project that names no program opens', FController.OpenProject(
    WriteSource('admin.lpi', '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/>' +
    '<BuildModes><Item Name="Default" Default="True"/></BuildModes>' +
    '<Units><Unit><Filename Value="admin.lpr"/></Unit></Units>' +
    '</ProjectOptions><CompilerOptions><SearchPaths><UnitOutputDirectory ' +
    'Value="lib/$(TargetCPU)-$(TargetOS)"/></SearchPaths>' +
    '</CompilerOptions></CONFIG>'#10)));
  Built := SourcePath('lib\x86_64-win64\admin.exe');
  AssertTrue('Run builds it', FController.Launch(tlkRun));
  ForceDirectories(ExtractFileDir(Built));
  WriteBytes(Built, 'where Lazarus puts it');
  FDialogs.Messages.Clear;
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  FController.Poll;
  AssertEquals('nobody is told to build it first', '',
    FDialogs.Messages.Text);
  AssertEquals('it runs', Ord(aosRunning), Ord(FController.OperationState));
  AssertEquals(Built, FProcesses.LastRunner.Spec.Executable);
end;

procedure TControllerTests.ABuildThatLeavesNoProgramSaysWhereItLooked;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue(FController.Launch(tlkRun));
  FDialogs.Messages.Clear;
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  FController.Poll;
  AssertEquals('nothing runs', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertEquals('and the place is named, not another build asked for',
    Format(AppMessageBuiltProgramMissingFormat,
    [SourcePath('bin\debug\build_modes.exe')]),
    Trim(FDialogs.Messages.Text));
end;

procedure TControllerTests.TheModeNamesItsPlatform;
begin
  WriteSource('tool.lpr', 'program tool;'#10'begin'#10'end.'#10);
  AssertTrue('the project opens', FController.OpenProject(
    WriteSource('tool.lpi', '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/><BuildModes>' +
    '<Item Name="Here" Default="True"/><Item Name="There">' +
    '<CompilerOptions><CodeGeneration><TargetCPU Value="aarch64"/>' +
    '<TargetOS Value="linux"/></CodeGeneration></CompilerOptions></Item>' +
    '<Item Name="Shared"><CompilerOptions><Linking><Options>' +
    '<ExecutableType Value="Library"/></Options></Linking>' +
    '</CompilerOptions></Item></BuildModes>' +
    '<Units><Unit><Filename Value="tool.lpr"/></Unit></Units>' +
    '</ProjectOptions><CompilerOptions/></CONFIG>'#10)));
  AssertEquals('x86_64-win64', FController.ActivePlatform.Name);
  AssertEquals('the program can run', '', FController.LaunchObstacle);
  FController.SetActiveConfiguration('There');
  AssertEquals('aarch64-linux', FController.ActivePlatform.Name);
  AssertTrue('and that program is not run here',
    Pos('Linux ARM64', FController.LaunchObstacle) > 0);
  FController.SetActiveConfiguration('Shared');
  AssertTrue('a library of one mode is not run either',
    Pos('library', FController.LaunchObstacle) > 0);
end;

procedure TControllerTests.LaunchingRunsWhatIsUpToDate;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  LaunchOnce;
  AssertEquals('built once', 1, LazBuildRunCount);
  LaunchOnce;
  AssertEquals('and not again', 1, LazBuildRunCount);
end;

procedure TControllerTests.LaunchingBuildsAgainWhenASourceChanged;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  LaunchOnce;
  WriteBytes(SourcePath('helper.pas'), 'unit helper;'#10'interface'#10 +
    'implementation'#10'{changed by somebody else}'#10'end.'#10);
  LaunchOnce;
  AssertEquals('a changed unit is built', 2, LazBuildRunCount);
  WriteBytes(SourcePath('unlisted.inc'), 'new');
  LaunchOnce;
  AssertEquals('so is a file the project does not list', 3,
    LazBuildRunCount);
  AssertTrue(FController.OpenFile(SourcePath('helper.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit helper; {typed}'));
  LaunchOnce;
  AssertEquals('and what is typed is saved and built', 4, LazBuildRunCount);
  AssertFalse('saved', FController.Document.Modified);
end;

procedure TControllerTests.LaunchingBuildsAgainForAnotherMode;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  LaunchOnce;
  FController.SetActiveConfiguration('Release');
  LaunchOnce;
  AssertEquals('Release is another program', 2, LazBuildRunCount);
  AssertTrue('and is the one that runs: ' +
    FProcesses.LastRunner.Spec.Executable, Pos('release',
    FProcesses.LastRunner.Spec.Executable) > 0);
end;

function RunVariable(const ASpec: TProcessSpec; const AName: string):
  string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(ASpec.Environment) do
    if ASpec.Environment[Index].Name = AName then
      Result := ASpec.Environment[Index].Value;
end;

procedure TControllerTests.RunParametersOfTheProjectAreUsed;
var
  Options: TTyProjectOptions;
  Reason: string;
  Spec: TProcessSpec;
  Store: ITyOptionStore;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  LaunchOnce;
  AssertEquals('none at first', 0,
    Length(FProcesses.LastRunner.Spec.Arguments));
  Options := FController.NewProjectOptions;
  Store := Options;
  AssertTrue(Options.SetValue(OptParameters,
    '--fast "two words" $(ProjPath)', Reason));
  AssertTrue(Options.SetValue(OptWorkingFolder, 'data', Reason));
  AssertTrue(Options.SetValue(OptEnvironment, 'MODE=a=b'#10'LANG=de',
    Reason));
  AssertTrue(Reason, Options.Save(Reason));
  AssertTrue(FController.RereadProject(FController.Project));
  AssertTrue(ForceDirectories(SourcePath('data')));
  LaunchOnce;
  AssertEquals('they do not make the program out of date', 1,
    LazBuildRunCount);
  Spec := FProcesses.LastRunner.Spec;
  AssertEquals(3, Length(Spec.Arguments));
  AssertEquals('--fast', Spec.Arguments[0]);
  AssertEquals('two words', Spec.Arguments[1]);
  AssertEquals(IncludeTrailingPathDelimiter(SourcePath('')),
    Spec.Arguments[2]);
  AssertEquals(SourcePath('data'), Spec.WorkingDirectory);
  AssertEquals('a=b', RunVariable(Spec, 'MODE'));
  AssertEquals('de', RunVariable(Spec, 'LANG'));
  Store := nil;
end;

procedure TControllerTests.OptionsAreSavedAndReadAgain;
var
  Before: Integer;
  Options: TTyProjectOptions;
  Reason: string;
  Store: ITyOptionStore;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  LaunchOnce;
  FController.SetActiveConfiguration('Release');
  Before := FController.ProjectRevision;
  Options := FController.NewProjectOptions;
  Store := Options;
  AssertTrue(Options.SetValue(OptTitle, 'Renamed', Reason));
  AssertTrue(Options.Lpi.RenameMode('Release', 'Shipped', Reason));
  AssertTrue(Reason, Options.Save(Reason));
  AssertTrue(FController.RereadProject(FController.Project));
  AssertEquals('Renamed', FController.Project.Title);
  AssertEquals('a mode that is gone is not the active one', '',
    FController.ActiveConfiguration);
  AssertTrue('the window hears of it',
    FController.ProjectRevision > Before);
  LaunchOnce;
  AssertEquals('the program is built again', 2, LazBuildRunCount);
  Store := nil;
end;

procedure TControllerTests.AProjectChangedOutsideIsReadAgain;
var
  Path, Text: string;
begin
  Path := CopyCorpusProject;
  AssertTrue('the corpus project must open', FController.OpenProject(Path));
  FController.Poll;
  Text := ReadTestFile(Path);
  AssertTrue('it has a title to change', Pos('<Title Value="', Text) > 0);
  Insert('Outside ', Text, Pos('<Title Value="', Text) +
    Length('<Title Value="'));
  WriteBytes(Path, Text);
  Sleep(1100);
  FController.Poll;
  AssertEquals('Outside ', Copy(FController.Project.Title, 1, 8));
end;

procedure TControllerTests.AFailedOrStoppedBuildLaunchesNothing;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue(FController.Launch(tlkRun));
  FDialogs.Messages.Clear;
  FinishLastBuild(1);
  FController.Poll;
  AssertEquals('a failed build launches nothing', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertEquals('and the output says why, not a message', '',
    FDialogs.Messages.Text);
  AssertTrue(FController.Launch(tlkRun));
  FController.Stop;
  DrainController;
  FController.Poll;
  AssertEquals('nor does a stopped one', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('a build of its own', FController.Build);
  FinishLastBuild(0);
  FController.Poll;
  AssertEquals('launches nothing either', Ord(aosIdle),
    Ord(FController.OperationState));
end;

procedure TControllerTests.AProgramForAnotherSystemIsNotLaunched;
begin
  FController.CompilerFolders := [CrossFolder];
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.ChoosePlatform('aarch64-linux');
  FDialogs.Messages.Clear;
  AssertFalse('it cannot run here', FController.Launch(tlkRun));
  AssertTrue('and that is said: ' + FDialogs.Messages.Text,
    Pos('Linux ARM64', FDialogs.Messages.Text) > 0);
  AssertEquals('nothing is built for nothing', 0, LazBuildRunCount);
  FController.ChoosePlatform('i386-win32');
  AssertTrue('a 32-bit program runs on Windows', FController.Launch(tlkRun));
end;

procedure TControllerTests.StatusNamesTheProjectAndItsBuildMode;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the status names the project',
    Pos('build modes', FController.StatusText) > 0);
  AssertTrue('the status names the build mode that will be used',
    Pos('[Debug]', FController.StatusText) > 0);
end;

procedure TControllerTests.StatusNamesWhatRunWouldLaunch;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('before a build the status says nothing is built',
    Pos(AppStatusNothingBuilt, FController.StatusText) > 0);
end;

procedure TControllerTests.StatusWithoutAProjectIsUnchanged;
var
  Path: string;
begin
  Path := WriteSource('solo.lpr',
    'program solo;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('solo.lpr must open', FController.OpenFile(Path));
  AssertEquals('no project field appears without a project', 0,
    Pos(AppStatusProjectPrefix, FController.StatusText));
end;

procedure TControllerTests.ClosingAProjectRemovesItFromTheStatus;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.CloseProject;
  AssertFalse('no project is open', Assigned(FController.Project));
  AssertEquals('the project field is gone', 0,
    Pos(AppStatusProjectPrefix, FController.StatusText));
end;

procedure TControllerTests.StatusNamesTheDefaultModeNotTheFirstOne;
var
  Path: string;
begin
  Path := WriteSource('secondary.lpi',
    '<?xml version="1.0" encoding="UTF-8"?>'#13#10 +
    '<CONFIG>'#13#10 +
    '  <ProjectOptions>'#13#10 +
    '    <General><Title Value="secondary"/></General>'#13#10 +
    '    <BuildModes Count="2">'#13#10 +
    '      <Item1 Name="Debug"/>'#13#10 +
    '      <Item2 Name="Release" Default="True"/>'#13#10 +
    '    </BuildModes>'#13#10 +
    '  </ProjectOptions>'#13#10 +
    '</CONFIG>'#13#10);
  AssertTrue('the secondary-default project must open',
    FController.OpenProject(Path));
  AssertTrue('the status names Release, the declared default',
    Pos('[Release]', FController.StatusText) > 0);
end;

procedure TControllerTests.DiagnosticInAnotherOpenDocumentActivatesIt;
var
  FirstPath: string;
  SecondPath: string;
begin
  FirstPath := WriteSource('first.pas',
    'unit first;'#13#10'end.'#13#10);
  SecondPath := WriteSource('second.pas',
    'unit second;'#13#10'begin'#13#10'end.'#13#10);

  AssertTrue('first.pas must open', FController.OpenFile(FirstPath));
  AssertTrue('second.pas must open', FController.OpenFile(SecondPath));
  AssertTrue('second.pas must be active',
    SameFileName(SecondPath, FController.Document.Path));

  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(FirstPath, 1, 6, 'something wrong'));

  AssertTrue('the diagnostic must navigate',
    FController.NavigateDiagnostic(0));
  AssertTrue('the named document becomes active',
    SameFileName(FirstPath, FController.Document.Path));
end;

procedure TControllerTests.DiagnosticInAnUnopenedUnitOpensIt;
var
  ActivePath: string;
  OtherPath: string;
begin
  ActivePath := WriteSource('active.pas',
    'unit active;'#13#10'end.'#13#10);
  OtherPath := WriteSource('other.pas',
    'unit other;'#13#10'begin'#13#10'end.'#13#10);

  AssertTrue('active.pas must open', FController.OpenFile(ActivePath));
  AssertEquals('exactly one document is open', 1,
    FController.Documents.Count);

  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(OtherPath, 2, 1, 'something wrong'));

  AssertTrue('the diagnostic must navigate',
    FController.NavigateDiagnostic(0));
  AssertEquals('the unopened unit is now open', 2,
    FController.Documents.Count);
  AssertTrue('the unopened unit is active',
    SameFileName(OtherPath, FController.Document.Path));
  AssertTrue('and was opened by navigation',
    FController.LastOpenReason = orNavigation);
end;

procedure TControllerTests.DiagnosticNavigationKeepsTheProblemsList;
var
  ActivePath: string;
  OtherPath: string;
  RowsBefore: Integer;
begin
  ActivePath := WriteSource('active.pas',
    'unit active;'#13#10'end.'#13#10);
  OtherPath := WriteSource('other.pas',
    'unit other;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('active.pas must open', FController.OpenFile(ActivePath));

  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(OtherPath, 2, 1, 'first'));
  FOutputView.AppendLine(DiagnosticLine(OtherPath, 3, 1, 'second'));
  RowsBefore := FOutputView.RowCount;

  AssertTrue('the first diagnostic navigates',
    FController.NavigateDiagnostic(0));
  AssertEquals('navigating must not clear the problems list', RowsBefore,
    FOutputView.RowCount);
  AssertTrue('the second diagnostic still navigates',
    FController.NavigateDiagnostic(1));
  AssertEquals('the unit is opened once, not twice', 2,
    FController.Documents.Count);
end;

procedure TControllerTests.StoredRecordNavigatesAfterTheOutputRowsAreCleared;
var
  ActivePath: string;
  OtherPath: string;
  Stored: TCompilerDiagnostic;
begin
  ActivePath := WriteSource('active.pas',
    'unit active;'#13#10'end.'#13#10);
  OtherPath := WriteSource('other.pas',
    'unit other;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('active.pas must open', FController.OpenFile(ActivePath));

  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(OtherPath, 2, 3, 'something wrong'));
  AssertTrue('the diagnostic row must exist',
    FOutputView.TryDiagnosticAt(0, Stored));

  FOutputView.Clear;

  AssertFalse('the cleared row no longer navigates',
    FController.NavigateDiagnostic(0));
  AssertTrue('the stored record still navigates',
    FController.NavigateDiagnosticRecord(Stored));
  AssertEquals('the unopened unit is now open', 2,
    FController.Documents.Count);
  AssertTrue('the unopened unit is active',
    SameFileName(OtherPath, FController.Document.Path));
  AssertEquals('the editor view follows the opened unit',
    UnicodeString('unit other;'#13#10'begin'#13#10'end.'#13#10),
    FEditorSurface.Text);
  AssertEquals('the caret lands on the diagnostic line', 1,
    FEditorSurface.CaretLine);
  AssertEquals('the caret lands on the diagnostic column', 2,
    FEditorSurface.CaretColumn);
end;

procedure TControllerTests.TheColumnOfTheCompilerCountsBytes;
var
  Stored: TCompilerDiagnostic;
begin
  AssertTrue(FController.OpenFile(WriteSource('wide.pas',
    'S := '''#$E5#$90#$8D#$E5#$AD#$97'''; Oops;'#10)));
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(DiagnosticLine(SourcePath('wide.pas'), 1, 16,
    'Identifier not found "Oops"'));
  AssertTrue(FOutputView.TryDiagnosticAt(0, Stored));
  AssertTrue(FController.NavigateDiagnosticRecord(Stored));
  AssertEquals('the caret is before the name', 11,
    FEditorSurface.CaretColumn);
  AssertTrue(FController.NavigateDiagnostic(0));
  AssertEquals('from the output too', 11, FEditorSurface.CaretColumn);
end;

procedure TControllerTests.StoredRelativeRecordResolvesAgainstTheProjectRoot;
var
  ActivePath: string;
  Stored: TCompilerDiagnostic;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  ActivePath := SourcePath('nested' + PathDelim + 'active.pas');
  ForceDirectories(ExtractFileDir(ActivePath));
  WriteBytes(ActivePath, 'unit active;'#13#10'end.'#13#10);
  AssertTrue('the nested unit must open', FController.OpenFile(ActivePath));

  Stored.FileName := 'helper.pas';
  Stored.Line := 1;
  Stored.Column := 1;

  AssertTrue('the relative record resolves against the project root',
    FController.NavigateDiagnosticRecord(Stored));
  AssertTrue('the project unit is active',
    SameFileName(SourcePath('helper.pas'), FController.Document.Path));
end;

procedure TControllerTests.StoredRecordWithAnEmptyFileNameRefuses;
var
  Stored: TCompilerDiagnostic;
begin
  WriteSource('active.pas', 'unit active;'#13#10'end.'#13#10);
  AssertTrue('active.pas must open',
    FController.OpenFile(SourcePath('active.pas')));

  Stored.FileName := '';
  Stored.Line := 1;
  Stored.Column := 1;

  AssertFalse('a stored record without a file never navigates',
    FController.NavigateDiagnosticRecord(Stored));
  AssertEquals('nothing else is opened', 1, FController.Documents.Count);
end;

procedure TControllerTests.StoredRecordForAMissingFileRefusesWithoutOpening;
var
  Stored: TCompilerDiagnostic;
begin
  WriteSource('active.pas', 'unit active;'#13#10'end.'#13#10);
  AssertTrue('active.pas must open',
    FController.OpenFile(SourcePath('active.pas')));

  Stored.FileName := SourcePath('missing.pas');
  Stored.Line := 2;
  Stored.Column := 1;

  FDialogs.Messages.Clear;
  AssertFalse('a stored record for a missing file never navigates',
    FController.NavigateDiagnosticRecord(Stored));
  AssertEquals('no document is opened for a missing file', 1,
    FController.Documents.Count);
  AssertEquals('a missing file reports nothing at all', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.PollFeedsOutputBeforeItTransitionsOnExit;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    'Compiling hello.lpr'#13#10'aborted without a final newline'));
  FProcesses.LastRunner.QueueExit(3);

  FController.Poll;

  AssertEquals('one poll observes the exit', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertEquals('the observed exit code is kept', 3, FController.LastExitCode);
  AssertEquals('the terminated line reached the view', 'Compiling hello.lpr',
    FOutputSurface.Rows[2]);
  AssertEquals('the unterminated tail is flushed by the transition',
    'aborted without a final newline', FOutputSurface.Rows[3]);
  AssertEquals('the completion line is written after every output row',
    'Build finished with exit code 3',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the view holds the command, the output and the completion', 5,
    FOutputSurface.Rows.Count);
end;

procedure TControllerTests.ArtifactPublishesOnlyOnExitZeroWithAnExistingFile;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));

  AssertTrue('the first build starts', BuildAndFinish(0));
  AssertFalse('exit zero without a file publishes nothing',
    FController.ArtifactAvailable);

  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  AssertTrue('the second build starts', BuildAndFinish(1));
  AssertFalse('a nonzero exit publishes nothing even with a file',
    FController.ArtifactAvailable);

  AssertTrue('the third build starts', BuildAndFinish(0));
  AssertTrue('exit zero with an existing file publishes the artifact',
    FController.ArtifactAvailable);
  AssertEquals('the published artifact is the planned one',
    ArtifactPathFor('hello.lpr'), FController.ArtifactPath);
end;

procedure TControllerTests.SaveAsWritesTheChosenPathAndFollowsIt;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit renamed;'));
  FDialogs.AcceptSavePath(SourcePath('second.pas'));

  AssertTrue('Save As proceeds', FController.SaveAs);
  AssertEquals('the user is asked for a path exactly once', 1,
    FDialogs.SavePrompts);
  AssertEquals('the dialog is offered the current path',
    SourcePath('first.pas'), FDialogs.SuggestedSavePath);
  AssertEquals('the chosen path receives the edited text under its name',
    'unit second;', ReadSource('second.pas'));
  AssertEquals('the original file keeps the text it was opened with',
    'unit first;', ReadSource('first.pas'));
  AssertEquals('the document follows the chosen path',
    SourcePath('second.pas'), FController.Document.Path);
  AssertFalse('the document is clean after Save As',
    FController.Document.Modified);
end;

procedure TControllerTests.SaveAsCancelledByTheUserWritesNothing;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit renamed;'));
  FDialogs.Messages.Clear;

  AssertFalse('a cancelled Save As refuses', FController.SaveAs);
  AssertEquals('the user is still asked exactly once', 1,
    FDialogs.SavePrompts);
  AssertEquals('a cancelled Save As is not an error to explain', 0,
    FDialogs.Messages.Count);
  AssertFalse('a cancelled Save As writes no new file',
    FileExists(SourcePath('second.pas')));
  AssertEquals('the original file is untouched', 'unit first;',
    ReadSource('first.pas'));
  AssertEquals('the document keeps its path', SourcePath('first.pas'),
    FController.Document.Path);
  AssertTrue('the unsaved edit survives', FController.Document.Modified);
end;

procedure TControllerTests.SaveAsTakesTheFormAlong;
const
  FormText = 'object Form1: TForm1'#10'end'#10;
begin
  WriteSource('first.pas', 'unit first;'#10'{$R *.lfm}'#10'end.');
  WriteSource('first.lfm', FormText);
  AssertTrue(FController.OpenFile(SourcePath('first.pas')));
  FDialogs.AcceptSavePath(SourcePath('second.pas'));
  AssertTrue(FController.SaveAs);
  AssertEquals('the unit has its new name',
    'unit second;'#10'{$R *.lfm}'#10'end.', ReadSource('second.pas'));
  AssertEquals('a form that is not open is copied', FormText,
    ReadSource('second.lfm'));

  AssertTrue(FController.OpenFile(SourcePath('second.lfm')));
  AssertTrue(FController.OpenFile(SourcePath('second.pas')));
  FDialogs.AcceptSavePath(SourcePath('third.pas'));
  AssertTrue(FController.SaveAs);
  AssertEquals('one that is open goes along', FormText,
    ReadSource('third.lfm'));
  AssertTrue('and stays open under its new name',
    FController.Documents.IndexOfPath(SourcePath('third.lfm')) >= 0);
  AssertEquals('nothing is left of the old one', -1,
    FController.Documents.IndexOfPath(SourcePath('second.lfm')));
end;

procedure TControllerTests.SaveAsFromTheFormTakesTheUnitAlong;
begin
  WriteSource('first.pas', 'unit first;'#10'{$R *.lfm}'#10'end.');
  WriteSource('first.lfm', 'object Form1: TForm1'#10'end'#10);
  AssertTrue(FController.OpenFile(SourcePath('first.pas')));
  AssertTrue(FController.OpenFile(SourcePath('first.lfm')));
  FDialogs.AcceptSavePath(SourcePath('second'));
  AssertTrue(FController.SaveAs);
  AssertEquals('the unit is asked for', SourcePath('first.pas'),
    FDialogs.SuggestedSavePath);
  AssertTrue('a missing extension is added',
    FileExists(SourcePath('second.pas')));
  AssertTrue(FileExists(SourcePath('second.lfm')));
  AssertEquals('the form stays the shown half', SourcePath('second.lfm'),
    FController.Document.Path);
end;

procedure TControllerTests.SaveAsAsksBeforeItReplacesAForm;
begin
  WriteSource('first.pas', 'unit first;'#10'{$R *.lfm}'#10'end.');
  WriteSource('first.lfm', 'object Form1: TForm1'#10'end'#10);
  WriteSource('second.lfm', 'object Other: TOther'#10'end'#10);
  AssertTrue(FController.OpenFile(SourcePath('first.pas')));
  FDialogs.AcceptSavePath(SourcePath('second.pas'));
  FDialogs.ConfirmAnswer := False;
  AssertFalse(FController.SaveAs);
  AssertTrue('the form is named: ' + FDialogs.ConfirmQuestion,
    Pos('second.lfm', FDialogs.ConfirmQuestion) > 0);
  AssertFalse('nothing is written', FileExists(SourcePath('second.pas')));
  AssertEquals('object Other: TOther'#10'end'#10, ReadSource('second.lfm'));
end;

procedure TControllerTests.SaveAsRefusesAFileThatIsOpen;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue(FController.OpenFile(SourcePath('second.pas')));
  AssertTrue(FController.OpenFile(SourcePath('first.pas')));
  FDialogs.AcceptSavePath(SourcePath('second.pas'));
  FDialogs.Messages.Clear;
  AssertFalse('one file cannot be open twice', FController.SaveAs);
  AssertEquals('the reason is told', 1, FDialogs.Messages.Count);
  AssertTrue(FDialogs.Messages.Text,
    Pos('second.pas', FDialogs.Messages.Text) > 0);
  AssertEquals('unit second;', ReadSource('second.pas'));
end;

procedure TControllerTests.SaveAsRefusesANameNoUnitCanHave;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('notes.txt', 'words');
  AssertTrue(FController.OpenFile(SourcePath('first.pas')));
  FDialogs.AcceptSavePath(SourcePath('my unit.pas'));
  FDialogs.Messages.Clear;
  AssertFalse(FController.SaveAs);
  AssertEquals(1, FDialogs.Messages.Count);
  AssertFalse(FileExists(SourcePath('my unit.pas')));
  AssertTrue(FController.OpenFile(SourcePath('notes.txt')));
  FDialogs.AcceptSavePath(SourcePath('my notes.txt'));
  AssertTrue('other files may have any name', FController.SaveAs);
end;

procedure TControllerTests.AClosedProjectIsNotRun;
var
  Path: string;
begin
  Path := CopyCorpusProject;
  AssertTrue(FController.OpenProject(Path));
  FController.SetStartupProject(Path);
  FController.CloseProject;
  AssertEquals('nothing is left to run', '',
    FController.StartupProjectPath);
  AssertTrue(FController.OpenProject(Path));
  FController.SetStartupProject('D:\elsewhere\other.lpi');
  FController.CloseProject;
  AssertEquals('another one stays', 'D:\elsewhere\other.lpi',
    FController.StartupProjectPath);
end;

procedure TControllerTests.AQuietSaveSaysNothing;
var
  Reason: string;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue(FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit('unit first; // edited');
  WriteSource('first.pas', 'unit first; // by someone else');
  FDialogs.Messages.Clear;
  AssertFalse(FController.SaveQuietly(FController.Document, Reason));
  AssertTrue('the reason is given back: ' + Reason,
    Pos('changed on disk', Reason) > 0);
  AssertEquals('and nobody is asked', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.SaveAsOverExistingTargetInvalidatesTheArtifact;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  WriteBytes(ArtifactPathFor('first.pas'), 'stand-in artifact');
  AssertTrue('the build starts', BuildAndFinish(0));
  AssertTrue('the build publishes an artifact',
    FController.ArtifactAvailable);

  FDialogs.AcceptSavePath(SourcePath('second.pas'));
  AssertTrue('Save As over an existing target proceeds', FController.SaveAs);

  AssertEquals('the existing target is overwritten', 'unit second;',
    ReadSource('second.pas'));
  AssertFalse('the artifact of the old path is no longer offered',
    FController.ArtifactAvailable);
  AssertEquals('the artifact path is forgotten', '',
    FController.ArtifactPath);
end;

procedure TControllerTests.CloseIsRefusedWhenTheUserCancels;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  AssertTrue('a clean document closes without a prompt',
    FController.ConfirmClose);
  AssertEquals('a clean document is never questioned', 0,
    FDialogs.UnsavedPrompts);

  FEditorSurface.SimulateUserEdit(UnicodeString('unit edited;'));
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('a cancelled prompt refuses the close', FController.ConfirmClose);
  AssertEquals('the file on disk is untouched', 'unit first;',
    ReadSource('first.pas'));
  AssertTrue('the edit survives a cancelled close',
    FController.Document.Modified);

  FDialogs.UnsavedChoice := tucSave;
  AssertTrue('an approved close proceeds', FController.ConfirmClose);
  AssertEquals('the approved close writes the file', 'unit edited;',
    ReadSource('first.pas'));
end;

procedure TControllerTests.ClosingIsRefusedAtTheFirstDocumentTheUserCancels;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit first edited;'));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit second edited;'));
  AssertEquals('both documents are modified', 2,
    FController.Documents.ModifiedCount);
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('a cancelled close refuses', FController.ConfirmClose);
  AssertEquals('nothing was closed', 2, FController.Documents.Count);
  AssertEquals('the user was asked exactly once', 1,
    FDialogs.UnsavedPrompts);
end;

procedure TControllerTests.ClosingOneDocumentLeavesTheOthersOpen;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  AssertTrue('the clean active document closes',
    FController.CloseDocument(1));
  AssertEquals('one document remains', 1, FController.Documents.Count);
  AssertEquals('and it is the first', SourcePath('first.pas'),
    FController.Document.Path);
  AssertEquals('the editor view follows the new active document',
    UnicodeString('unit first;'), FEditorSurface.Text);
end;

procedure TControllerTests.ClosingAsksAboutEveryModifiedDocument;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit first edited;'));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit second edited;'));
  FDialogs.UnsavedChoice := tucDiscard;
  AssertTrue('discarding both allows the close', FController.ConfirmClose);
  AssertEquals('the user was asked once per modified document', 2,
    FDialogs.UnsavedPrompts);
  AssertEquals('discarding wrote neither file', 'unit first;',
    ReadSource('first.pas'));
  AssertEquals('nor the second', 'unit second;', ReadSource('second.pas'));
end;

procedure TControllerTests.ClosingSkipsCleanDocumentsAndStillAsksAboutLaterOnes;
begin
  WriteSource('first.pas', 'unit first;');
  WriteSource('second.pas', 'unit second;');
  AssertTrue('the first document opens',
    FController.OpenFile(SourcePath('first.pas')));
  AssertTrue('the second document opens',
    FController.OpenFile(SourcePath('second.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit second edited;'));
  AssertEquals('only the second is modified', 1,
    FController.Documents.ModifiedCount);
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('a clean document does not end the questioning',
    FController.ConfirmClose);
  AssertEquals('the modified document behind it was still asked about', 1,
    FDialogs.UnsavedPrompts);
  AssertEquals('and the prompt named it', SourcePath('second.pas'),
    FDialogs.UnsavedPath);
end;

procedure TControllerTests.ActivePlanDeclinedCancelsTheCloseUntouched;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('deploy', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question named the plan',
    Pos('deploy', FDialogs.ShutdownOperations) > 0);
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ActivePlanAllowedProceedsThroughTheClose;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('deploy', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.AllowShutdown;
  AssertTrue('an allowed shutdown proceeds through the close',
    FController.ConfirmClose);
  AssertEquals('the allowed shutdown asked once', 1,
    FDialogs.ShutdownPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.RunningTerminalDeclinedCancelsTheCloseUntouched;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
begin
  Profile := TTyShellProfiles.AutomationProfile('C:\fake\cmd.exe');
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertTrue('the terminal opens',
    FController.OpenTerminal('term-1', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question names the running terminal',
    Pos('term-1 terminal', FDialogs.ShutdownOperations) > 0);
  AssertEquals('the declined shutdown asked once', 1,
    FDialogs.ShutdownPrompts);
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
end;

procedure TControllerTests.RunningTerminalAllowedProceedsThroughTheClose;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
begin
  Profile := TTyShellProfiles.AutomationProfile('C:\fake\cmd.exe');
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertTrue('the terminal opens',
    FController.OpenTerminal('term-1', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  FDialogs.AllowShutdown;
  AssertTrue('an allowed shutdown proceeds through the close',
    FController.ConfirmClose);
  AssertEquals('the allowed shutdown asked once', 1,
    FDialogs.ShutdownPrompts);
end;

procedure TControllerTests.IdleCloseAfterTerminalStopAsksNoShutdown;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
begin
  Profile := TTyShellProfiles.AutomationProfile('C:\fake\cmd.exe');
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertTrue('the terminal opens',
    FController.OpenTerminal('term-1', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  AssertTrue('stop is offered for the open terminal', FController.CanStop);
  AssertTrue('the stop is accepted', FController.Stop);
  AssertTrue('a stopped terminal leaves an idle close',
    FController.ConfirmClose);
  AssertEquals('an idle close asks no shutdown question', 0,
    FDialogs.ShutdownPrompts);
end;

procedure TControllerTests.RunningBuildDeclinedCancelsTheCloseUntouched;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question names the running build',
    Pos('build or run operation', FDialogs.ShutdownOperations) > 0);
  AssertEquals('the declined shutdown asked once', 1,
    FDialogs.ShutdownPrompts);
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
end;

procedure TControllerTests.RunningBuildAllowedProceedsThroughTheClose;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  FDialogs.AllowShutdown;
  AssertTrue('an allowed shutdown proceeds through the close',
    FController.ConfirmClose);
  AssertEquals('the allowed shutdown asked once', 1,
    FDialogs.ShutdownPrompts);
end;

procedure TControllerTests.IdleCloseAfterBuildFinishAsksNoShutdown;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build finishes', BuildAndFinish(0));
  AssertTrue('a finished build leaves an idle close',
    FController.ConfirmClose);
  AssertEquals('an idle close asks no shutdown question', 0,
    FDialogs.ShutdownPrompts);
end;

procedure TControllerTests.RunningTaskDeclinedCancelsTheCloseUntouched;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'closetask';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the task starts: ' + ErrorText,
    FController.RunTask('closetask', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question names the running task',
    Pos('closetask running', FDialogs.ShutdownOperations) > 0);
  AssertEquals('the declined shutdown asked once', 1,
    FDialogs.ShutdownPrompts);
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.RunningTaskAllowedProceedsThroughTheClose;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'closetask';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the task starts: ' + ErrorText,
    FController.RunTask('closetask', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.AllowShutdown;
  AssertTrue('an allowed shutdown proceeds through the close',
    FController.ConfirmClose);
  AssertEquals('the allowed shutdown asked once', 1,
    FDialogs.ShutdownPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.IdleCloseAfterTaskFinishAsksNoShutdown;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'closetask';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the task starts: ' + ErrorText,
    FController.RunTask('closetask', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('a finished task leaves an idle close',
    FController.ConfirmClose);
  AssertEquals('an idle close asks no shutdown question', 0,
    FDialogs.ShutdownPrompts);
end;

procedure TControllerTests.IdleCloseAsksAboutNothingButDocuments;
begin
  WriteSource('first.pas', 'unit first;');
  AssertTrue('open the file', FController.OpenFile(SourcePath('first.pas')));
  AssertTrue('a clean idle document closes without a prompt',
    FController.ConfirmClose);
  AssertEquals('an idle close asks no shutdown question', 0,
    FDialogs.ShutdownPrompts);
end;

procedure TControllerTests.ShutdownNamesDetachedGrantOnRunningTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'leaveable';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AllowDetached := True;
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('leaveable', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question names the running task',
    Pos('leaveable running', FDialogs.ShutdownOperations) > 0);
  AssertTrue('the shutdown question names the detached grant',
    Pos('detached allowed', FDialogs.ShutdownOperations) > 0);
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ShutdownNamesPlainLineForOwnedRunningTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ownedrun';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ownedrun', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question names the running task',
    Pos('ownedrun running', FDialogs.ShutdownOperations) > 0);
  AssertEquals('an owned run names no detached grant', 0,
    Pos('detached', FDialogs.ShutdownOperations));
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ShutdownNamesClosePolicyOnRunningTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'closerun';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.ClosePolicy := 'terminate-tree';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('closerun', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question names the running task',
    Pos('closerun running', FDialogs.ShutdownOperations) > 0);
  AssertTrue('the shutdown question names the close policy',
    Pos('close terminate-tree', FDialogs.ShutdownOperations) > 0);
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ShutdownNamesComposedPolicyAndGrantOnRunningTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'bothrun';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.ClosePolicy := 'terminate-tree';
  Task.AllowDetached := True;
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('bothrun', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  FDialogs.DeclineShutdown;
  AssertFalse('a declined shutdown cancels the close',
    FController.ConfirmClose);
  AssertTrue('the shutdown question names the composed line',
    Pos('bothrun running (close terminate-tree) (detached allowed)',
      FDialogs.ShutdownOperations) > 0);
  AssertEquals('a cancelled shutdown asks no document', 0,
    FDialogs.UnsavedPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ShutdownSettleDetachesGrantedRunningTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'leaveable';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AllowDetached := True;
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('leaveable', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the granted run is running',
    FProcesses.LastRunner.IsRunning);
  FController.Free;
  FController := nil;
  AssertEquals('a granted run is detached exactly once', 1,
    FProcesses.LastRunner.Detaches);
  AssertEquals('a granted run is never asked to stop', 0,
    FProcesses.LastRunner.StopRequests);
end;

procedure TControllerTests.ShutdownSettleStopsOwnedRunningTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ownedrun';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ownedrun', ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the owned run is running',
    FProcesses.LastRunner.IsRunning);
  FController.Free;
  FController := nil;
  AssertEquals('an owned run is asked to stop exactly once', 1,
    FProcesses.LastRunner.StopRequests);
  AssertEquals('an owned run is never detached', 0,
    FProcesses.LastRunner.Detaches);
end;

procedure TControllerTests.OutputViewJoinsALineSplitAcrossTwoChunks;
begin
  FOutputView.AppendText(UTF8String('Compiling hel'), tooStandardOutput);
  AssertEquals('an unterminated fragment is not yet a row', 0,
    FOutputSurface.Rows.Count);

  FOutputView.AppendText(
    UTF8String('lo.lpr'#13#10'Linking hello.exe'#13#10), tooStandardOutput);

  AssertEquals('the two fragments become one row and no more', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('the fragments are joined in order', 'Compiling hello.lpr',
    FOutputSurface.Rows[0]);
  AssertEquals('the following whole line is its own row',
    'Linking hello.exe', FOutputSurface.Rows[1]);
end;

procedure TControllerTests.
  OutputViewKeepsACarriageReturnPairSplitAcrossTwoChunks;
begin
  FOutputView.AppendText(UTF8String('first'#13), tooStandardOutput);
  AssertEquals('a carriage return ends the row on its own', 1,
    FOutputSurface.Rows.Count);

  FOutputView.AppendText(UTF8String(#10'second'#13#10), tooStandardOutput);

  AssertEquals('the line feed that opens the next chunk starts no row', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('the row closed by the carriage return is intact', 'first',
    FOutputSurface.Rows[0]);
  AssertEquals('the next row carries no leading remnant', 'second',
    FOutputSurface.Rows[1]);
end;

procedure TControllerTests.OutputViewKeepsHalfLinesOfTwoStreamsApart;
begin
  FOutputView.AppendText(UTF8String('out hal'), tooStandardOutput);
  FOutputView.AppendText(UTF8String('err hal'), tooStandardError);
  AssertEquals('neither half line is a row yet', 0,
    FOutputSurface.Rows.Count);

  FOutputView.AppendText(UTF8String('f one'#13#10), tooStandardOutput);
  FOutputView.AppendText(UTF8String('f two'#13#10), tooStandardError);
  FOutputView.Flush;

  AssertEquals('each stream closes exactly one row', 2,
    FOutputSurface.Rows.Count);
  AssertEquals('the standard output halves join each other', 'out half one',
    FOutputSurface.Rows[0]);
  AssertEquals('the standard error halves join each other', 'err half two',
    FOutputSurface.Rows[1]);
end;

procedure TControllerTests.OutputViewFollowsTheEndOnlyForAReaderWhoIsThere;
begin
  FOutputSurface.SetScrolledToEnd(True);
  FOutputView.AppendLine('first');
  AssertEquals('a reader already at the end is carried along', 1,
    FOutputSurface.ScrollCount);

  FOutputSurface.SetScrolledToEnd(False);
  FOutputView.AppendText(UTF8String('second'#13#10), tooStandardOutput);

  AssertEquals('a reader who scrolled up is left where they are', 1,
    FOutputSurface.ScrollCount);
  AssertEquals('the row still arrives while they read', 2,
    FOutputSurface.Rows.Count);

  FOutputSurface.SetScrolledToEnd(True);
  FOutputView.AppendText(UTF8String('third'#13#10), tooStandardOutput);
  AssertEquals('returning to the end resumes following', 2,
    FOutputSurface.ScrollCount);
end;

procedure TControllerTests.OutputViewBoundsItsOwnRetentionWithItsOwnMarker;
var
  I: Integer;
begin
  FOutputView.RowLimit := 8;
  for I := 1 to 40 do
    FOutputView.AppendLine('row ' + IntToStr(I));

  AssertTrue('the view never exceeds its own bound',
    FOutputView.RowCount <= 8);
  AssertEquals('the view and the surface agree on every row',
    FOutputView.RowCount, FOutputSurface.Rows.Count);
  AssertTrue('the view records that it discarded rows', FOutputView.Truncated);
  AssertEquals('the marker leads the retained rows',
    OutputViewTruncationMarker, FOutputSurface.Rows[0]);
  AssertEquals('the newest row is retained', 'row 40',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the oldest row is gone', -1,
    FOutputSurface.Rows.IndexOf('row 1'));
end;

procedure TControllerTests.SessionTruncationMarkerIsNeverRenderedAsOutput;
var
  I: Integer;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);

  FProcesses.LastRunner.QueueChunk(ProcessTruncationMarker);
  FProcesses.LastRunner.QueueChunk(UTF8String('Compiling hello.lpr'#13#10));
  FController.Poll;

  for I := 0 to FOutputSurface.Rows.Count - 1 do
    AssertEquals('the session marker never claims a loss the view did not have',
      0, Pos('discarded the oldest output to stay', FOutputSurface.Rows[I]));
  AssertEquals('the surviving chunk is still rendered', 'Compiling hello.lpr',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.
  StatusReportsPathDirtyToolchainOperationAndProductVersion;
var
  Status: string;
begin
  FController.ToolchainDiscoveryFinished(True);
  Status := FController.StatusText;
  AssertTrue('an empty workbench names the product version: ' + Status,
    Pos(ProductVersionForTests, Status) > 0);
  AssertTrue('an empty workbench names the compiler version: ' + Status,
    Pos(FakeCompilerVersion, Status) > 0);

  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Status := FController.StatusText;
  AssertTrue('the status names the open path: ' + Status,
    Pos(SourcePath('hello.lpr'), Status) > 0);
  AssertEquals('a clean document carries no dirty marker', 0,
    Pos('*', Status));

  FEditorSurface.SimulateUserEdit(UnicodeString('program hello;'#10'end.'));
  Status := FController.StatusText;
  AssertTrue('a dirty document is marked: ' + Status, Pos('*', Status) > 0);

  AssertTrue('the build starts', FController.Build);
  Status := FController.StatusText;
  AssertTrue('the status names the running operation: ' + Status,
    Pos('Building', Status) > 0);
end;

procedure TControllerTests.RunIsUnavailableUntilABuildSucceeds;
begin
  AssertFalse('an empty workbench cannot run', FController.CanRun);
  AssertFalse('an empty workbench refuses to run', FController.Run);
  AssertEquals('the refusal names the missing build',
    AppMessageRunNeedsBuild, FDialogs.Messages[0]);

  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertFalse('an unbuilt document cannot run', FController.CanRun);

  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  AssertTrue('a failing build starts', BuildAndFinish(1));
  AssertFalse('a failed build leaves Run unavailable', FController.CanRun);
  FDialogs.Messages.Clear;
  AssertFalse('a failed build refuses to run', FController.Run);
  AssertEquals('no process is created for a refused run', 1,
    ProcessesBesideTheWorker);
  AssertEquals('the refusal names the missing build',
    AppMessageRunNeedsBuild, FDialogs.Messages[0]);

  AssertTrue('a succeeding build starts', BuildAndFinish(0));
  AssertTrue('a successful build offers Run', FController.CanRun);
end;

procedure TControllerTests.RunRefusesAnArtifactThatNoLongerExists;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the build offers Run', FController.CanRun);
  AssertTrue('remove the artifact behind the controller',
    SysUtils.DeleteFile(ArtifactPathFor('hello.lpr')));
  FDialogs.Messages.Clear;

  AssertFalse('a vanished artifact is not run', FController.Run);

  AssertEquals('no process is created', 1, ProcessesBesideTheWorker);
  AssertEquals('the state machine stays idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertEquals('the refusal names the artifact it could not find', 1,
    Pos(AppMessageRunArtifactMissing + ArtifactPathFor('hello.lpr'),
    FDialogs.Messages[0]));
  AssertFalse('Run is withdrawn once the artifact is known to be gone',
    FController.CanRun);
end;

procedure TControllerTests.RunRefusesAnArtifactOlderThanTheOpenDocument;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  FEditorSurface.SimulateUserEdit(
    UnicodeString('program hello;'#10'begin'#10'  WriteLn;'#10'end.'));
  AssertTrue('the edit moves the document past the build',
    FController.Document.Version > FController.BuiltVersion);
  FDialogs.Messages.Clear;

  AssertFalse('a stale artifact is not offered', FController.CanRun);
  AssertFalse('a stale artifact is not run', FController.Run);

  AssertEquals('no process is created', 1, ProcessesBesideTheWorker);
  AssertEquals('the refusal names the stale artifact',
    AppMessageRunStaleArtifact, FDialogs.Messages[0]);
  AssertTrue('the artifact itself is still on disk',
    FileExists(ArtifactPathFor('hello.lpr')));

  AssertTrue('building the edit again starts', BuildAndFinish(0));
  AssertTrue('a rebuilt document runs again', FController.CanRun);
end;

procedure TControllerTests.RunLaunchesTheArtifactFromTheSourceDirectory;
var
  Spec: TProcessSpec;
begin
  AssertTrue('build the hello source', OpenBuiltHello);

  AssertTrue('the run starts', FController.Run);

  AssertEquals('the run creates a second process', 2,
    ProcessesBesideTheWorker);
  Spec := FProcesses.LastRunner.Spec;
  AssertEquals('the run launches the compiled artifact',
    ArtifactPathFor('hello.lpr'), Spec.Executable);
  AssertEquals('the run passes no arguments of its own', 0,
    Length(Spec.Arguments));
  AssertEquals('the program runs beside its own source', FTempDir,
    Spec.WorkingDirectory);
  AssertEquals('the controller is running', Ord(aosRunning),
    Ord(FController.OperationState));
  AssertTrue('the published command names the artifact: ' +
    FOutputSurface.Rows[0],
    Pos(ArtifactPathFor('hello.lpr'), FOutputSurface.Rows[0]) > 0);
  AssertEquals('the run starts from an output view of its own', 1,
    FOutputSurface.Rows.Count);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('the completion names the run, not the build',
    'Run finished with exit code 0',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.RunNeverReadsItsOwnOutputAsCompilerDiagnostics;
var
  I, ProgramRow: Integer;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  FProcesses.LastRunner.QueueChunk(UTF8String(
    DiagnosticLine(SourcePath('hello.lpr'), 2, 1, 'printed by the program') +
    #13#10));
  FController.Poll;

  ProgramRow := FOutputSurface.Rows.Count - 1;
  AssertEquals('the program line is rendered verbatim',
    DiagnosticLine(SourcePath('hello.lpr'), 2, 1, 'printed by the program'),
    FOutputSurface.Rows[ProgramRow]);
  for I := 0 to FOutputSurface.Rows.Count - 1 do
    AssertFalse('no row a program printed is a navigable diagnostic: row ' +
      IntToStr(I), FController.NavigateDiagnostic(I));
end;

procedure TControllerTests.RunLeavesTheArtifactOfTheBuildThatPublishedIt;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the first run starts', FController.Run);
  FProcesses.LastRunner.QueueExit(0);
  DrainController;

  AssertTrue('a program exiting zero republishes nothing it did not build',
    FController.ArtifactAvailable);
  AssertEquals('the artifact is still the one the build named',
    ArtifactPathFor('hello.lpr'), FController.ArtifactPath);
  AssertTrue('Run is offered again after a successful run',
    FController.CanRun);

  AssertTrue('the second run starts', FController.Run);
  FProcesses.LastRunner.QueueExit(3);
  DrainController;

  AssertEquals('the program exit code is kept', 3, FController.LastExitCode);
  AssertTrue('a program exiting nonzero never withdraws a good artifact',
    FController.ArtifactAvailable);
  AssertTrue('Run is offered again after a failing run', FController.CanRun);
  AssertTrue('Build is offered again after a failing run',
    FController.CanBuild);
end;

procedure TControllerTests.BuildAndRunAndOpenAreRefusedWhileAProgramRuns;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  FDialogs.Messages.Clear;

  AssertFalse('Build is unavailable while a program runs',
    FController.CanBuild);
  AssertFalse('a build is refused while a program runs', FController.Build);
  AssertEquals('the build refusal names the running operation',
    AppMessageBuildWhileBusy, FDialogs.Messages[0]);

  AssertFalse('Run is unavailable while a program runs', FController.CanRun);
  AssertFalse('a second run is refused', FController.Run);
  AssertEquals('the run refusal names the running operation',
    AppMessageRunWhileBusy, FDialogs.Messages[1]);

  AssertFalse('Open is unavailable while a program runs',
    FController.CanOpen);
  AssertFalse('an open is refused while a program runs',
    FController.OpenFile(SourcePath('hello.lpr')));
  AssertEquals('the open refusal names the running operation',
    AppMessageOpenWhileBusy, FDialogs.Messages[2]);

  AssertEquals('only the build and the run ever existed', 2,
    ProcessesBesideTheWorker);

  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertTrue('Build is available again once the program exits',
    FController.CanBuild);
end;

procedure TControllerTests.StopIsRequestedOnceAndHoldsUntilTheExitIsObserved;
var
  Runner: TFakeProcessRunner;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  Runner := FProcesses.LastRunner;
  Runner.IgnoreStopRequests;

  AssertTrue('Stop is offered while a program runs', FController.CanStop);
  AssertTrue('the stop is accepted', FController.Stop);

  AssertEquals('the controller enters the stopping state', Ord(aosStopping),
    Ord(FController.OperationState));
  AssertEquals('the child is asked to stop exactly once', 1,
    Runner.StopRequests);
  AssertFalse('a second Stop is not offered', FController.CanStop);
  AssertFalse('a second Stop is refused', FController.Stop);
  AssertEquals('a refused second Stop never reaches the child', 1,
    Runner.StopRequests);

  FController.Poll;
  FController.Poll;
  AssertEquals('the controller stays non-idle until the exit is observed',
    Ord(aosStopping), Ord(FController.OperationState));
  AssertFalse('Build stays unavailable until the exit is observed',
    FController.CanBuild);
  AssertEquals('an unobserved exit is never claimed', Ord(psoNone),
    Ord(FController.LastStopOutcome));

  Runner.QueueExit(ProcessTerminationExitCode);
  DrainController;

  AssertEquals('the observed exit returns the controller to idle',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the observed stop is recorded', Ord(psoStopped),
    Ord(FController.LastStopOutcome));
  AssertEquals('the completion names the run and its exit code',
    'Run finished with exit code ' + IntToStr(ProcessTerminationExitCode),
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
end;

procedure TControllerTests.StopReportsTheExceededDeadlineAndReleasesTheRunner;
var
  Runner: TFakeProcessRunner;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  AssertTrue('the run starts', FController.Run);
  Runner := FProcesses.LastRunner;
  Runner.QueueChunk(UTF8String('TYFPCODE_RUN 000001'#13#10));
  Runner.ExceedTheStopDeadlineAfter(2);
  FController.Poll;
  AssertTrue('the stop is accepted', FController.Stop);
  FDialogs.Messages.Clear;

  FController.Poll;
  AssertEquals('a pending stop is not yet a deadline', Ord(aosStopping),
    Ord(FController.OperationState));

  FController.Poll;
  FController.Poll;

  AssertEquals('an exceeded deadline releases the state machine',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the exceeded deadline is recorded',
    Ord(psoDeadlineExceeded), Ord(FController.LastStopOutcome));
  AssertEquals('the user is told the program was abandoned', 1,
    FDialogs.Messages.Count);
  AssertEquals('the report names the exceeded stop deadline',
    AppMessageStopDeadlineExceeded, FDialogs.Messages[0]);
  AssertEquals('the output records the abandonment rather than an exit code',
    'Run abandoned: no exit was observed within the stop deadline',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the output the program did produce is kept',
    'TYFPCODE_RUN 000001', FOutputSurface.Rows[1]);
  AssertEquals('the abandoned child is never asked to stop again', 1,
    Runner.StopRequests);

  Runner.QueueChunk(UTF8String('TYFPCODE_RUN 000002'#13#10));
  Runner.QueueExit(7);
  FController.Poll;

  AssertEquals('an abandoned child can no longer write into the view', 3,
    FOutputSurface.Rows.Count);
  AssertEquals('no ghost completion follows the abandonment',
    'Run abandoned: no exit was observed within the stop deadline',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('an abandoned child can no longer report an exit code', 0,
    FController.LastExitCode);

  AssertTrue('the workbench is usable again', FController.CanBuild);
  AssertTrue('the second run starts', FController.Run);
  AssertEquals('the abandoned runner is replaced, never reused', 3,
    ProcessesBesideTheWorker);
end;

procedure TControllerTests.StopUnwindsABuildWhoseCompilerWillNotFinish;
var
  Runner: TFakeProcessRunner;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  Runner := FProcesses.LastRunner;
  Runner.IgnoreStopRequests;

  AssertTrue('Stop is offered while a compiler runs', FController.CanStop);
  AssertTrue('the stop is accepted', FController.Stop);
  AssertEquals('the compiler is asked to stop exactly once', 1,
    Runner.StopRequests);

  Runner.QueueExit(ProcessTerminationExitCode);
  DrainController;

  AssertEquals('a stopped build returns the controller to idle',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the completion names the build it interrupted',
    'Build finished with exit code ' + IntToStr(ProcessTerminationExitCode),
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertFalse('an interrupted build publishes no artifact',
    FController.ArtifactAvailable);
  AssertTrue('Open is offered again after a stopped build',
    FController.CanOpen);
  AssertTrue('Build is offered again after a stopped build',
    FController.CanBuild);
end;

procedure TControllerTests.StopAbandonsACompilerThatOutlastsTheDeadline;
var
  Runner: TFakeProcessRunner;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  WriteBytes(ArtifactPathFor('hello.lpr'), 'stand-in artifact');
  AssertTrue('the build starts', FController.Build);
  Runner := FProcesses.LastRunner;
  Runner.ExceedTheStopDeadlineAfter(2);
  AssertTrue('the stop is accepted', FController.Stop);
  FDialogs.Messages.Clear;

  FController.Poll;
  AssertEquals('a pending stop is not yet a deadline', Ord(aosStopping),
    Ord(FController.OperationState));

  FController.Poll;

  AssertEquals('an exceeded deadline releases the state machine',
    Ord(aosIdle), Ord(FController.OperationState));
  AssertEquals('the output names the build it abandoned, not a run',
    'Build abandoned: no exit was observed within the stop deadline',
    FOutputSurface.Rows[FOutputSurface.Rows.Count - 1]);
  AssertEquals('the exceeded deadline is recorded',
    Ord(psoDeadlineExceeded), Ord(FController.LastStopOutcome));
  AssertEquals('the user is told the compiler was abandoned once', 1,
    FDialogs.Messages.Count);
  AssertEquals('the report names the exceeded stop deadline',
    AppMessageStopDeadlineExceeded, FDialogs.Messages[0]);
  AssertFalse('an abandoned build publishes no artifact even with a file',
    FController.ArtifactAvailable);
  AssertFalse('an abandoned build leaves nothing to run',
    FController.CanRun);
  AssertTrue('Open is offered again after an abandoned build',
    FController.CanOpen);
  AssertTrue('the workbench is usable again', FController.CanBuild);
end;

procedure TControllerTests.ShutdownStopsAnUnfinishedBuild;
var
  Runner: TFakeProcessRunner;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  Runner := FProcesses.LastRunner;
  AssertTrue('the build is still running', Runner.IsRunning);

  FController.Free;
  FController := nil;

  AssertEquals('shutdown asks the owned process to stop exactly once', 1,
    Runner.StopRequests);
  AssertFalse('shutdown waits for the process to leave the running state',
    Runner.IsRunning);
end;

procedure TControllerTests.ShutdownOutlastsEscalationWithoutHoldingTheWindow;
begin
  AssertTrue('the backstop outlasts the escalation it guards',
    ControllerShutdownDeadlineMs > ProcessStopRequestDeadlineMs +
    ProcessStopForcedDeadlineMs);
  AssertTrue('the backstop adds no more than a second to that escalation, ' +
    'so closing never holds the window past the Not Responding threshold ' +
    'on our own account',
    ControllerShutdownDeadlineMs <= ProcessStopRequestDeadlineMs +
    ProcessStopForcedDeadlineMs + 1000);
end;

procedure TControllerTests.StatusNamesTheBoundToolchainWhenOneIsBound;
var
  Status: string;
begin
  FToolchains.MakeValid('C:\toolchains\fpc\fpc.exe', '3.2.2');
  FController.ToolchainDiscoveryFinished(True);
  Status := FController.StatusText;
  AssertEquals('an unbound status names no toolchain id', 0,
    Pos('fpc-aaaa', Status));
  AssertTrue('binding succeeds', FToolchains.BindToolchain('fpc-aaaa'));
  Status := FController.StatusText;
  AssertTrue('the resolved binding is visible in the status surface: ' +
    Status, Pos('fpc-aaaa', Status) > 0);
  AssertTrue('the status still names the compiler version: ' + Status,
    Pos('FPC 3.2.2', Status) > 0);
end;

procedure TControllerTests.ConstructingTheControllerProbesNoCompiler;
begin
  AssertEquals('building the window must not wait on a compiler', 0,
    FToolchains.CallCount);
end;

procedure TControllerTests.StatusSaysCheckingUntilDiscoveryFinishes;
begin
  AssertTrue('an unfinished search is not reported as a missing compiler: ' +
    FController.StatusText, Pos('Checking FPC', FController.StatusText) > 0);
  FController.ToolchainDiscoveryFinished(False);
  AssertTrue('a finished search with nothing found says so: ' +
    FController.StatusText, Pos('FPC not found', FController.StatusText) > 0);
  FToolchains.MakeValid(FakeCompilerPath, '3.2.2');
  FController.ToolchainDiscoveryFinished(True);
  AssertTrue('a finished search names the compiler: ' +
    FController.StatusText, Pos('FPC 3.2.2', FController.StatusText) > 0);
end;

procedure TControllerTests.TheToolchainItemSaysCheckingUntilDiscoveryFinishes;
begin
  AssertEquals('an unfinished search is reported as checking', 'Checking FPC',
    FController.StatusItemText(siToolchain));
  FController.ToolchainDiscoveryFinished(False);
  AssertEquals('a finished search with nothing found says so', 'FPC not found',
    FController.StatusItemText(siToolchain));
  FToolchains.MakeValid(FakeCompilerPath, '3.2.2');
  FController.ToolchainDiscoveryFinished(True);
  AssertEquals('a finished search names the compiler', 'FPC 3.2.2',
    FController.StatusItemText(siToolchain));
  AssertEquals('with no project there is no build context', '',
    FController.StatusItemText(siBuildContext));
end;

procedure TControllerTests.AnAnswerForTheCurrentTextIsKept;
var
  Response, Taken: TTyLangResponse;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the unit opens',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.AskLanguage(lrkSignature, 2, 1, 'e');
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('end', '', '', 0, 0, 0);
  FController.HandleLanguageResponse(nil, lrkSignature, Response);
  AssertTrue('the answer is there', FController.TakeAnswer(lrkSignature,
    Taken));
  AssertEquals('and whole', 1, Length(Taken.Items));
  AssertFalse('it is taken once', FController.TakeAnswer(lrkSignature,
    Taken));
end;

procedure TControllerTests.AnAnswerForAnOlderVersionIsDropped;
var
  Response, Taken: TTyLangResponse;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the unit opens',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.AskLanguage(lrkSignature, 2, 1, 'e');
  FController.AskLanguage(lrkCompletion, 2, 1, 'e');
  FController.Document.ReplaceText(UnicodeString('unit here;'#10'end;'#10));
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('end', '', '', 0, 0, 0);
  FController.HandleLanguageResponse(nil, lrkSignature, Response);
  AssertFalse('the edit made the answer stale',
    FController.TakeAnswer(lrkSignature, Taken));
  FController.HandleLanguageResponse(nil, lrkCompletion, Response);
  AssertTrue('the names stay the same while a word is typed on',
    FController.TakeAnswer(lrkCompletion, Taken));
end;

procedure TControllerTests.AnAnswerNobodyWaitsForIsDropped;
var
  Response, Taken: TTyLangResponse;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the unit opens',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.AskLanguage(lrkCompletion, 2, 1, 'e');
  FController.ForgetAnswer(lrkCompletion);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('end', '', '', 0, 0, 0);
  FController.HandleLanguageResponse(nil, lrkCompletion, Response);
  AssertFalse('nobody waits for it any more',
    FController.TakeAnswer(lrkCompletion, Taken));
end;

procedure TControllerTests.ADefinitionJumpOpensForNavigation;
var
  Here, There: string;
  Response: TTyLangResponse;
begin
  Here := WriteSource('here.pas', 'unit here;'#13#10'end.'#13#10);
  There := WriteSource('there.pas', 'unit there;'#13#10'end.'#13#10);
  AssertTrue('here opens', FController.OpenFile(Here));
  AssertTrue('a file the user opens is opened by the user',
    FController.LastOpenReason = orUser);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('There', '', There, 1, 1, 0);
  FController.HandleLanguageResponse(nil, lrkDefinition, Response);
  AssertTrue('the jump opened there', SameFileName(There,
    FController.Document.Path));
  AssertTrue('and says it was navigation', FController.LastOpenReason = orNavigation);
  AssertTrue('here opens again', FController.OpenFile(Here));
  AssertTrue('which is the user again', FController.LastOpenReason = orUser);
end;

procedure TControllerTests.AnOpenFromTheDialogAfterAJumpIsTheUsers;
var
  Here, There, Other: string;
  Response: TTyLangResponse;
begin
  Here := WriteSource('here.pas', 'unit here;'#13#10'end.'#13#10);
  There := WriteSource('there.pas', 'unit there;'#13#10'end.'#13#10);
  Other := WriteSource('other.pas', 'unit other;'#13#10'end.'#13#10);
  AssertTrue('here opens', FController.OpenFile(Here));
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('There', '', There, 1, 1, 0);
  FController.HandleLanguageResponse(nil, lrkDefinition, Response);
  AssertTrue('the jump was navigation', FController.LastOpenReason = orNavigation);
  FDialogs.AcceptOpenPath(Other);
  AssertTrue('other opens from the dialog', FController.OpenFile);
  AssertTrue('which the user asked for', FController.LastOpenReason = orUser);
end;

procedure TControllerTests.BuildOutputNamesTheResolvedToolchain;
var
  StagedPath: string;
begin
  FToolchains.MakeValid('C:\toolchains\fpc\fpc.exe', '3.2.2');
  FToolchains.BindToolchain('fpc-aaaa');
  StagedPath := WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('the fixture opens', FController.OpenFile(StagedPath));
  AssertTrue('the build starts', FController.Build);
  AssertTrue('the build surface names the resolved binding: ' +
    FOutputSurface.Rows.Text,
    Pos('Toolchain: fpc-aaaa', FOutputSurface.Rows.Text) > 0);
end;

procedure TControllerTests.SaveRefusesAFileSomeoneElseChangedAndSaysSo;
begin
  WriteSource('contested.pas', 'unit contested;'#13#10);
  AssertTrue('the file opens',
    FController.OpenFile(SourcePath('contested.pas')));
  FEditorSurface.SimulateUserEdit(UnicodeString('unit contested;'#13#10'edited'#13#10));
  FController.Poll;
  WriteSource('contested.pas', 'someone else wrote this'#13#10);

  AssertFalse('Save must refuse', FController.Save);
  AssertEquals('the user is told exactly once', 1, FDialogs.Messages.Count);
  AssertTrue('the explanation names the disk: ' + FDialogs.Messages[0],
    Pos('changed on disk', FDialogs.Messages[0]) > 0);
  AssertEquals('and the other write survives untouched',
    'someone else wrote this'#13#10,
    string(ReadTestFile(SourcePath('contested.pas'))));
  AssertTrue('the edit is still in hand', FController.Document.Modified);
end;

function TControllerTests.WriteGroupProject(const AFolder,
  ATitle: string; const ARequires: string): string;
var
  Requires: string;
begin
  ForceDirectories(SourcePath(AFolder));
  Result := SourcePath(AFolder + PathDelim + AFolder + '.lpi');
  Requires := '';
  if ARequires <> '' then
    Requires := '<RequiredPackages Count="1"><Item1><PackageName Value="' +
      ARequires + '"/></Item1></RequiredPackages>';
  WriteBytes(Result, '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/><General><Title Value="' +
    ATitle + '"/></General>' + Requires +
    '<BuildModes Count="1"><Item1 Name="Default" ' +
    'Default="True"/></BuildModes><Units Count="1"><Unit0><Filename Value="' +
    AFolder + '.lpr"/><IsPartOfProject Value="True"/></Unit0></Units>' +
    '</ProjectOptions><CompilerOptions><Version Value="11"/><Target>' +
    '<Filename Value="bin/' + AFolder + '"/></Target></CompilerOptions>' +
    '</CONFIG>'#10);
  WriteBytes(SourcePath(AFolder + PathDelim + AFolder + '.lpr'),
    'program ' + AFolder + ';'#10'begin'#10'end.'#10);
end;

function TControllerTests.WriteGroup: string;
begin
  WriteGroupProject('app', 'app title');
  WriteGroupProject('tool', 'tool title');
  ForceDirectories(SourcePath('lib'));
  CopyTestFile(LpkFixturePath('minimal.lpk'),
    SourcePath('lib' + PathDelim + 'minimal.lpk'));
  CopyTestFile(LpkFixturePath('unitone.pas'),
    SourcePath('lib' + PathDelim + 'unitone.pas'));
  WriteBytes(SourcePath('broken.lpi'), 'this is not xml');
  Result := WriteSource('work.lpg', '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectGroup FileVersion="2"><Targets>' +
    '<Target FileName="app' + PathDelim + 'app.lpi"/>' +
    '<Target FileName="lib' + PathDelim + 'minimal.lpk"/>' +
    '<Target FileName="tool' + PathDelim + 'tool.lpi"/>' +
    '<Target FileName="gone.lpi"/>' +
    '<Target FileName="broken.lpi"/>' +
    '</Targets></ProjectGroup></CONFIG>'#10);
  AssertTrue('the group opens', FController.OpenGroup(Result));
end;

function TControllerTests.GroupMemberPath(const AFile, AFolder: string): string;
var
  Folder: string;
begin
  Folder := AFolder;
  if Folder = '' then
    Folder := ChangeFileExt(AFile, '');
  Result := SourcePath(Folder + PathDelim + AFile);
end;

function TControllerTests.LazBuildRunCount: Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to FProcesses.CreatedCount - 1 do
    if Pos('lazbuild', LowerCase(FProcesses.RunnerAt(Index).Spec.Executable)) > 0 then
      Inc(Result);
end;

function TControllerTests.LastLazBuildArguments: string;
var
  Index, Argument: Integer;
begin
  Result := '';
  for Index := FProcesses.CreatedCount - 1 downto 0 do
    if Pos('lazbuild', LowerCase(FProcesses.RunnerAt(Index).Spec.Executable)) > 0 then
    begin
      for Argument := 0 to High(FProcesses.RunnerAt(Index).Spec.Arguments) do
        Result := Result + FProcesses.RunnerAt(Index).Spec.Arguments[Argument] + ' ';
      Exit;
    end;
end;

procedure TControllerTests.FinishLastBuild(AExitCode: Integer);
begin
  if AExitCode = 0 then
  begin
    ForceDirectories(ExtractFileDir(FController.ArtifactPath));
    WriteBytes(FController.ArtifactPath, 'a compiled artifact');
  end;
  FProcesses.LastRunner.QueueExit(AExitCode);
  DrainController;
end;

procedure TControllerTests.AGroupLoadsItsProjectsAndPackages;
begin
  WriteGroup;
  AssertEquals('both projects load', 2, FController.Graph.ProjectCount);
  AssertEquals('the package loads', 1, FController.Graph.PackageCount);
  AssertTrue('the first project is active',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    FController.ActiveProjectPath));
  AssertTrue('and is the project', FController.Project.Title = 'app title');
  AssertTrue('and is the startup project',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    FController.StartupProjectPath));
end;

procedure TControllerTests.AMissingTargetKeepsItsReason;
begin
  WriteGroup;
  AssertTrue('a missing target says why: ' +
    FController.GroupTargetProblem(SourcePath('gone.lpi')),
    Pos('gone.lpi', FController.GroupTargetProblem(SourcePath('gone.lpi'))) > 0);
  AssertTrue('a target that does not parse says why',
    FController.GroupTargetProblem(SourcePath('broken.lpi')) <> '');
  AssertEquals('a target that loaded has no problem', '',
    FController.GroupTargetProblem(SourcePath('app' + PathDelim + 'app.lpi')));
  AssertEquals('the rest of the group still loads', 2,
    FController.Graph.ProjectCount);
end;

procedure TControllerTests.ActivatingDoesNotChangeTheStartup;
var
  Tool: string;
begin
  WriteGroup;
  Tool := SourcePath('tool' + PathDelim + 'tool.lpi');
  AssertTrue('a loaded project activates', FController.SetActiveProject(Tool));
  AssertTrue('it is the active project',
    SameFileName(Tool, FController.ActiveProjectPath));
  AssertEquals('and the project', 'tool title', FController.Project.Title);
  AssertTrue('the startup project stays',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    FController.StartupProjectPath));
  AssertFalse('a project that is not loaded does not activate',
    FController.SetActiveProject(SourcePath('gone.lpi')));
  AssertTrue('and the active one stays',
    SameFileName(Tool, FController.ActiveProjectPath));
end;

procedure TControllerTests.BuildActsOnTheActiveProject;
begin
  WriteGroup;
  FController.SetActiveProject(SourcePath('tool' + PathDelim + 'tool.lpi'));
  AssertTrue('the build starts', FController.Build);
  AssertTrue('lazbuild builds the active project: ' + LastLazBuildArguments,
    Pos('tool.lpi', LastLazBuildArguments) > 0);
end;

procedure TControllerTests.RunLaunchesTheStartupProjectsBuild;
var
  AppArtifact: string;
begin
  WriteGroup;
  AssertTrue('the startup project builds',
    FController.BuildProject(SourcePath('app' + PathDelim + 'app.lpi'), biBuild));
  AppArtifact := FController.ArtifactPath;
  FinishLastBuild(0);
  FController.SetActiveProject(SourcePath('tool' + PathDelim + 'tool.lpi'));
  AssertTrue('the active project builds', FController.Build);
  FinishLastBuild(0);
  AssertTrue('the active project''s build is the last one',
    Pos('tool', FController.ArtifactPath) > 0);
  AssertTrue('Run is offered', FController.CanRun);
  AssertTrue('Run starts', FController.Run);
  AssertTrue('Run launches the startup project''s artifact: ' +
    FProcesses.LastRunner.Spec.Executable,
    SameFileName(AppArtifact, FProcesses.LastRunner.Spec.Executable));
  AssertTrue('from the startup project''s folder',
    SameFileName(ExcludeTrailingPathDelimiter(SourcePath('app')),
    ExcludeTrailingPathDelimiter(FProcesses.LastRunner.Spec.WorkingDirectory)));
end;

procedure TControllerTests.RunWithoutAStartupBuildSaysSo;
begin
  WriteGroup;
  FController.SetActiveProject(SourcePath('tool' + PathDelim + 'tool.lpi'));
  AssertTrue('the active project builds', FController.Build);
  FinishLastBuild(0);
  AssertFalse('Run is not offered', FController.CanRun);
  FDialogs.Messages.Clear;
  AssertFalse('Run refuses', FController.Run);
  AssertTrue('it says a build is needed',
    Pos(AppMessageRunNeedsBuild, FDialogs.Messages.Text) > 0);
  AssertTrue('naming the startup project: ' + FDialogs.Messages.Text,
    Pos('app.lpi', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.BuildProjectLeavesTheActiveOne;
begin
  WriteGroup;
  AssertTrue('another project builds', FController.BuildProject(
    SourcePath('tool' + PathDelim + 'tool.lpi'), biRebuild));
  AssertTrue('it is the one built: ' + LastLazBuildArguments,
    Pos('tool.lpi', LastLazBuildArguments) > 0);
  AssertTrue('as a full build', Pos('-B ', LastLazBuildArguments) > 0);
  AssertTrue('the active project stays',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    FController.ActiveProjectPath));
  FinishLastBuild(0);
  AssertTrue('a compile leaves out -B', FController.BuildProject(
    SourcePath('app' + PathDelim + 'app.lpi'), biBuild));
  AssertEquals('no -B', 0, Pos('-B ', LastLazBuildArguments));
  FinishLastBuild(0);
  FDialogs.Messages.Clear;
  AssertFalse('a project that is not loaded does not build',
    FController.BuildProject(SourcePath('gone.lpi'), biBuild));
  AssertTrue('and says so', Pos('gone.lpi', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.BuildAllRunsInGroupOrderAndStopsAtAFailure;
begin
  WriteGroup;
  AssertTrue('Build All starts', FController.BuildAll);
  AssertTrue('the first project builds first: ' + LastLazBuildArguments,
    Pos('app.lpi', LastLazBuildArguments) > 0);
  AssertEquals('two builds remain, the running one included', 2,
    FController.BuildAllRemaining);
  FinishLastBuild(1);
  FController.Poll;
  AssertEquals('a failure stops Build All', 1, LazBuildRunCount);
  AssertEquals('nothing remains', 0, FController.BuildAllRemaining);
end;

procedure TControllerTests.BuildAllBuildsEveryProject;
begin
  WriteGroup;
  AssertTrue('Build All starts', FController.BuildAll);
  FinishLastBuild(0);
  FController.Poll;
  AssertEquals('the second project builds next', 2, LazBuildRunCount);
  AssertTrue('it is the tool: ' + LastLazBuildArguments,
    Pos('tool.lpi', LastLazBuildArguments) > 0);
  AssertEquals('one build remains', 1, FController.BuildAllRemaining);
  FinishLastBuild(0);
  FController.Poll;
  AssertEquals('then Build All is done', 0, FController.BuildAllRemaining);
  AssertEquals('after two builds', 2, LazBuildRunCount);
  AssertTrue('the active project never changed',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    FController.ActiveProjectPath));
end;

procedure TControllerTests.TheStatusNamesActiveAndStartup;
begin
  WriteGroup;
  FController.SetActiveProject(SourcePath('tool' + PathDelim + 'tool.lpi'));
  AssertTrue('the build context names the active project: ' +
    FController.StatusItemText(siBuildContext),
    Pos('tool title', FController.StatusItemText(siBuildContext)) > 0);
  AssertTrue('the launch names the startup project: ' +
    FController.StatusItemText(siLaunch),
    Pos('app.lpi', FController.StatusItemText(siLaunch)) > 0);
end;

procedure TControllerTests.ALoneProjectIsActiveAndStartup;
var
  First, Second: string;
begin
  First := WriteGroupProject('app', 'app title');
  Second := WriteGroupProject('tool', 'tool title');
  AssertTrue('the first opens', FController.OpenProject(First));
  AssertTrue('the second opens', FController.OpenProject(Second));
  AssertTrue('the last one opened is active',
    SameFileName(Second, FController.ActiveProjectPath));
  AssertTrue('and startup', SameFileName(Second, FController.StartupProjectPath));
end;

procedure TControllerTests.AGroupProjectThatNeedsLclStillBuilds;
var
  Group: string;
begin
  WriteGroupProject('gui', 'gui title', 'LCL');
  Group := WriteSource('gui.lpg', '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectGroup FileVersion="2"><Targets>' +
    '<Target FileName="gui' + PathDelim + 'gui.lpi"/>' +
    '<Target FileName="lib' + PathDelim + 'minimal.lpk"/>' +
    '</Targets></ProjectGroup></CONFIG>'#10);
  ForceDirectories(SourcePath('lib'));
  CopyTestFile(LpkFixturePath('minimal.lpk'),
    SourcePath('lib' + PathDelim + 'minimal.lpk'));
  AssertTrue('the group opens', FController.OpenGroup(Group));
  FDialogs.Messages.Clear;
  AssertTrue('a project that needs an installed package builds: ' +
    FDialogs.Messages.Text, FController.Build);
  AssertTrue('through lazbuild', Pos('gui.lpi', LastLazBuildArguments) > 0);
end;

procedure TControllerTests.OpeningAGroupMemberActivatesIt;
var
  Tool: string;
begin
  WriteGroup;
  Tool := SourcePath('tool' + PathDelim + 'tool.lpi');
  AssertTrue('a member opens', FController.OpenProject(Tool));
  AssertTrue('it becomes active', SameFileName(Tool, FController.ActiveProjectPath));
  AssertTrue('and startup', SameFileName(Tool, FController.StartupProjectPath));
  AssertEquals('no project is loaded twice or lost', 2,
    FController.Graph.ProjectCount);
  AssertEquals('the first member still loads', '',
    FController.GroupTargetProblem(SourcePath('app' + PathDelim + 'app.lpi')));
  AssertTrue('and can still be activated',
    FController.SetActiveProject(SourcePath('app' + PathDelim + 'app.lpi')));
end;

procedure TControllerTests.ReopeningAGroupAddsNothing;
var
  Group: string;
begin
  Group := WriteGroup;
  AssertTrue('the group opens again', FController.OpenGroup(Group));
  AssertEquals('one group', 1, FController.Graph.GroupCount);
  AssertEquals('two projects', 2, FController.Graph.ProjectCount);
  AssertEquals('one package', 1, FController.Graph.PackageCount);
end;

procedure TControllerTests.OpeningAnotherGroupClosesTheFirst;
var
  Other: string;
begin
  WriteGroup;
  WriteGroupProject('third', 'third title', '');
  Other := WriteSource('other.lpg', '<CONFIG><ProjectGroup ' +
    'FileVersion="2"><Targets><Target FileName="third/third.lpi"/>' +
    '</Targets></ProjectGroup></CONFIG>'#10);
  AssertTrue(FController.OpenGroup(Other));
  AssertEquals('one group', 1, FController.Graph.GroupCount);
  AssertEquals('the new one', Other, FController.GroupPath);
  AssertEquals('with its project alone', 1, FController.Graph.ProjectCount);
  AssertEquals('and no package of the other', 0,
    FController.Graph.PackageCount);
  AssertEquals('no complaint of the first is left', '',
    FController.GroupTargetProblem(SourcePath('gone.lpi')));
end;

procedure TControllerTests.ANewGroupHoldsTheOpenProject;
var
  Group: string;
begin
  WriteGroupProject('app', 'app title', '');
  AssertTrue(FController.OpenProject(GroupMemberPath('app.lpi')));
  AssertEquals('there is no group', '', FController.GroupPath);
  Group := SourcePath('fresh.lpg');
  AssertTrue(FController.NewGroup(Group));
  AssertEquals(Group, FController.GroupPath);
  AssertTrue('the project is in it', Pos('<Target FileName="app/app.lpi">',
    ReadTestFile(Group)) > 0);
  AssertTrue('and stays active', SameFileName(GroupMemberPath('app.lpi'),
    FController.ActiveProjectPath));
  AssertEquals('it is loaded once', 1, FController.Graph.ProjectCount);
end;

procedure TControllerTests.AProjectIsAddedToTheGroupFile;
var
  Active, Group: string;
begin
  Group := WriteGroup;
  Active := FController.ActiveProjectPath;
  WriteGroupProject('third', 'third title', '');
  AssertTrue(FController.AddToGroup(GroupMemberPath('third.lpi')));
  AssertTrue('the file lists it', Pos('third.lpi"',
    ReadTestFile(Group)) > 0);
  AssertEquals('it is loaded', 3, FController.Graph.ProjectCount);
  AssertEquals('the active one stays', Active,
    FController.ActiveProjectPath);
  AssertFalse('a second time does nothing',
    FController.AddToGroup(GroupMemberPath('third.lpi')));
end;

procedure TControllerTests.WhatIsNoProjectIsNotAdded;
var
  Before, Group: string;
begin
  Group := WriteGroup;
  Before := ReadTestFile(Group);
  WriteSource('unit1.pas', 'unit unit1; interface implementation end.');
  AssertFalse(FController.AddToGroup(SourcePath('unit1.pas')));
  AssertTrue(FDialogs.Messages.Text, Pos('unit1.pas',
    FDialogs.Messages.Text) > 0);
  WriteBytes(SourcePath('bad.lpi'), 'this is not xml');
  FDialogs.Messages.Clear;
  AssertFalse(FController.AddToGroup(SourcePath('bad.lpi')));
  AssertTrue('the reason is told', FDialogs.Messages.Count > 0);
  AssertEquals('the file stays', Before, ReadTestFile(Group));
end;

procedure TControllerTests.RemovingTheActiveProjectActivatesAnother;
var
  Group: string;
begin
  Group := WriteGroup;
  AssertTrue(FController.RemoveFromGroup(GroupMemberPath('app.lpi')));
  AssertTrue('the file no longer lists it', Pos('app.lpi',
    ReadTestFile(Group)) = 0);
  AssertTrue('the other project is active', SameFileName(
    GroupMemberPath('tool.lpi'), FController.ActiveProjectPath));
  AssertTrue('and started', SameFileName(GroupMemberPath('tool.lpi'),
    FController.StartupProjectPath));
  AssertEquals('it is unloaded', 1, FController.Graph.ProjectCount);
  AssertTrue('a missing one can go too',
    FController.RemoveFromGroup(SourcePath('gone.lpi')));
  AssertEquals('with its complaint', '',
    FController.GroupTargetProblem(SourcePath('gone.lpi')));
end;

procedure TControllerTests.ARemovedPackageStaysWhereItIsNeeded;
begin
  WriteGroup;
  AssertTrue(FController.RemoveFromGroup(GroupMemberPath('minimal.lpk', 'lib')));
  AssertEquals('nobody needs it', 0, FController.Graph.PackageCount);
end;

procedure TControllerTests.MovingATargetChangesTheOrderOfBuildAll;
var
  First, Second: string;
begin
  WriteGroup;
  First := GroupMemberPath('app.lpi');
  Second := GroupMemberPath('tool.lpi');
  AssertFalse('the first cannot go up', FController.MayMoveInGroup(First,
    True));
  AssertFalse(FController.MoveInGroup(First, True));
  AssertTrue(FController.MoveInGroup(Second, True));
  AssertTrue(FController.MoveInGroup(Second, True));
  AssertTrue('it is first', SameFileName(Second,
    FController.Graph.Groups[0].Targets[0].Path));
  AssertEquals('nothing is loaded twice', 2, FController.Graph.ProjectCount);
  AssertTrue('the build starts', FController.BuildAll);
  AssertTrue('with it: ' + LastLazBuildArguments, Pos('tool.lpi',
    LastLazBuildArguments) > 0);
end;

procedure TControllerTests.AFileIsAddedToAPackageForWhatItIs;
var
  Described: TTyLpkFile;
  Package, Text: string;
begin
  WriteGroup;
  Package := GroupMemberPath('minimal.lpk', 'lib');
  ForceDirectories(SourcePath('lib' + PathDelim + 'more'));
  WriteSource('lib' + PathDelim + 'more' + PathDelim + 'extra.pas',
    'unit Extra;'#10'interface'#10'procedure Register;'#10 +
    'implementation'#10'procedure Register;'#10'begin'#10'end;'#10 +
    'end.'#10);
  WriteSource('lib' + PathDelim + 'part.pas', '{$ifdef a} const b = 1;');
  WriteSource('lib' + PathDelim + 'read.txt', 'text');
  WriteBytes(SourcePath('lib' + PathDelim + 'data.bin'), 'a'#0'b');
  AssertTrue(FController.AddToPackage(Package, SourcePath('lib' +
    PathDelim + 'more' + PathDelim + 'extra.pas')));
  Text := ReadTestFile(Package);
  AssertTrue('its path: ' + Text, Pos('<Filename Value="more/extra.pas"/>',
    Text) > 0);
  AssertTrue('its name', Pos('<UnitName Value="Extra"/>', Text) > 0);
  AssertTrue('that it registers', Pos('<HasRegisterProc Value="True"/>',
    Text) > 0);
  AssertTrue('the tree knows it', FController.Graph.Packages[0].Files[
    FController.Graph.Packages[0].FileCount - 1].Registers);
  Described := FController.DescribePackageFile(Package, SourcePath('lib' +
    PathDelim + 'part.pas'));
  AssertEquals('a piece of source', FileKindInclude, Described.Kind);
  AssertEquals(FileKindText, FController.DescribePackageFile(Package,
    SourcePath('lib' + PathDelim + 'read.txt')).Kind);
  AssertEquals(FileKindBinary, FController.DescribePackageFile(Package,
    SourcePath('lib' + PathDelim + 'data.bin')).Kind);
end;

procedure TControllerTests.AFileIsTakenOutOfAPackage;
var
  Before, Package: string;
begin
  WriteGroup;
  Package := GroupMemberPath('minimal.lpk', 'lib');
  Before := ReadTestFile(Package);
  WriteSource('lib' + PathDelim + 'read.txt', 'text');
  AssertTrue(FController.AddToPackage(Package, SourcePath('lib' +
    PathDelim + 'read.txt')));
  AssertTrue(FController.RemoveFromPackage(Package, SourcePath('lib' +
    PathDelim + 'read.txt')));
  AssertEquals('the package is as before', Before, ReadTestFile(Package));
  FDialogs.Messages.Clear;
  AssertFalse('what is not there', FController.RemoveFromPackage(Package,
    SourcePath('lib' + PathDelim + 'read.txt')));
  AssertTrue(FDialogs.Messages.Text, Pos('read.txt',
    FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.PackageOptionsAreSavedAndReadAgain;
var
  Options: TTyLpiOptions;
  Package, Reason: string;
begin
  WriteGroup;
  Package := GroupMemberPath('minimal.lpk', 'lib');
  Options := FController.NewPackageOptions(Package);
  try
    Options.Put(PkgKind, 'DesignTime');
    Options.Put(OptUnitFolders, 'more');
    AssertTrue(FController.SavePackageOptions(Package, Options, Reason));
  finally
    Options.Free;
  end;
  AssertTrue('it is written', Pos('DesignTime', ReadTestFile(Package)) > 0);
  AssertEquals('and read', 'DesignTime',
    FController.Graph.Packages[0].PackageKind);
  AssertEquals('with its folder', 1,
    FController.Graph.Packages[0].UnitPathCount);
end;

procedure TControllerTests.APackageIsCompiledByLazbuild;
var
  Active, Package: string;
begin
  WriteGroup;
  Active := FController.ActiveProjectPath;
  Package := GroupMemberPath('minimal.lpk', 'lib');
  AssertTrue(FDialogs.Messages.Text, FController.BuildPackage(Package,
    biRebuild));
  AssertTrue(LastLazBuildArguments, Pos('-B', LastLazBuildArguments) > 0);
  AssertTrue(Pos('minimal.lpk', LastLazBuildArguments) > 0);
  AssertTrue('without a build mode', Pos('--bm', LastLazBuildArguments) =
    0);
  AssertEquals('the active project stays', Active,
    FController.ActiveProjectPath);
  AssertFalse('an unknown one is refused', FController.BuildPackage(
    SourcePath('gone.lpk'), biBuild));
end;

procedure TControllerTests.AReopenedGroupRetriesAMissingTarget;
var
  Group: string;
begin
  Group := WriteGroup;
  AssertTrue('the target is missing at first',
    FController.GroupTargetProblem(SourcePath('gone.lpi')) <> '');
  WriteBytes(SourcePath('gone.lpi'), '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><General><Title Value="back"/></General>' +
    '</ProjectOptions></CONFIG>'#10);
  AssertTrue('the group opens again', FController.OpenGroup(Group));
  AssertEquals('the target that came back has no problem', '',
    FController.GroupTargetProblem(SourcePath('gone.lpi')));
  AssertEquals('and loads', 3, FController.Graph.ProjectCount);
end;

procedure TControllerTests.OpeningAPackageTwiceAddsItOnce;
begin
  AssertTrue('the package opens',
    FController.OpenPackage(LpkFixturePath('minimal.lpk')));
  AssertTrue('and opens again',
    FController.OpenPackage(LpkFixturePath('minimal.lpk')));
  AssertEquals('the graph holds it once', 1, FController.Graph.PackageCount);
end;

procedure TControllerTests.BuildAllCountsTheStepsItStarts;
var
  Before: QWord;
begin
  WriteGroup;
  Before := FController.BuildStepsStarted;
  AssertTrue('Build All starts', FController.BuildAll);
  AssertEquals('its first step counts', Before + 1,
    FController.BuildStepsStarted);
  FinishLastBuild(0);
  FController.Poll;
  AssertEquals('so does the second, started on the poll tick', Before + 2,
    FController.BuildStepsStarted);
end;

procedure TControllerTests.ABuildOfAnotherProjectCarriesItsContext;
var
  Tool: string;
begin
  WriteGroup;
  Tool := SourcePath('tool' + PathDelim + 'tool.lpi');
  AssertTrue('the tool builds', FController.BuildProject(Tool, biBuild));
  AssertTrue('while it builds, the build context is the tool''s: ' +
    FController.ActiveBuildContext.ProjectPath,
    SameFileName(Tool, FController.ActiveBuildContext.ProjectPath));
  FinishLastBuild(0);
  AssertTrue('afterwards it is the active project''s again',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    FController.ActiveBuildContext.ProjectPath));
end;

procedure TControllerTests.AnalysisFollowsTheProjectThatOwnsTheDocument;
var
  Index: Integer;
  SeenTool: Boolean;
begin
  WriteGroup;
  AssertTrue('a unit of the tool opens',
    FController.OpenFile(SourcePath('tool' + PathDelim + 'tool.lpr')));
  FController.Poll;
  FController.Poll;
  SeenTool := False;
  for Index := 0 to High(FProcesses.LastRunner.Spec.Arguments) do
    if Pos('--project=', FProcesses.LastRunner.Spec.Arguments[Index]) = 1 then
      SeenTool := Pos('tool.lpi', FProcesses.LastRunner.Spec.Arguments[Index]) > 0;
  AssertTrue('the worker analyses the tool, which owns the unit, though the app is active',
    SeenTool);
  AssertTrue('the app stays active',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    FController.ActiveProjectPath));
end;

procedure TControllerTests.OpenGroupListsItsTargetsInTheGraph;
begin
  AssertTrue('the group fixture must open',
    FController.OpenGroup(LpgFixturePath('group_two.lpg')));
  AssertEquals('the graph holds the group', 1, FController.Graph.GroupCount);
  AssertEquals('the group lists two targets', 2,
    FController.Graph.Groups[0].TargetCount);
  AssertTrue('the startup project follows the first target',
    Pos('alpha.lpi', FController.StartupProjectPath) > 0);
end;

procedure TControllerTests.OpenPackageListsItsFilesInTheGraph;
begin
  AssertTrue('the package fixture must open',
    FController.OpenPackage(LpkFixturePath('minimal.lpk')));
  AssertEquals('the graph holds the package', 1,
    FController.Graph.PackageCount);
  AssertEquals('the package keeps its name', 'TestPkg',
    FController.Graph.Packages[0].Name);
  AssertTrue('and its files are listed',
    FController.Graph.Packages[0].FileCount > 0);
end;

procedure TControllerTests.OpenMalformedGroupReportsAndAddsNothing;
var
  BrokenPath: string;
begin
  BrokenPath := WriteSource('broken.lpg', 'this is not xml');
  AssertFalse('a malformed group must be refused',
    FController.OpenGroup(BrokenPath));
  AssertTrue('the refusal names the reason',
    FDialogs.Messages.Count > 0);
  AssertEquals('nothing enters the graph', 0,
    FController.Graph.GroupCount);
end;

procedure TControllerTests.SwitchingConfigurationRestartsTheWorkerWithNewArguments;
var
  Index: Integer;
  SeenRelease: Boolean;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.Poll;
  AssertEquals('one worker serves the default mode', 1,
    FProcesses.CreatedCount);
  FController.SetActiveConfiguration('Release');
  FController.Poll;
  AssertEquals('switching configuration restarts the hot worker', 2,
    FProcesses.CreatedCount);
  SeenRelease := False;
  for Index := 0 to High(FProcesses.LastRunner.Spec.Arguments) do
    if FProcesses.LastRunner.Spec.Arguments[Index] =
      '--build-mode=Release' then
      SeenRelease := True;
  AssertTrue('the restarted worker analyses the Release mode',
    SeenRelease);
end;

procedure TControllerTests.UnresolvedPackageRefusesBuildWhileEditingStaysUsable;
var
  ProjectPath, UnitPath: string;
begin
  UnitPath := WriteSource('plain.pas', 'unit plain;'#13#10'end.'#13#10);
  ProjectPath := SourcePath('needs_missing.lpi');
  WriteBytes(ProjectPath,
    '<?xml version="1.0" encoding="UTF-8"?>'#13#10 +
    '<CONFIG>'#13#10 +
    '  <ProjectOptions>'#13#10 +
    '    <General><Title Value="needs missing"/></General>'#13#10 +
    '    <RequiredPackages Count="1">'#13#10 +
    '      <Item1><PackageName Value="MissingPkg"/></Item1>'#13#10 +
    '    </RequiredPackages>'#13#10 +
    '    <Units Count="1">'#13#10 +
    '      <Unit0><Filename Value="plain.pas"/><IsPartOfProject Value="True"/></Unit0>'#13#10 +
    '    </Units>'#13#10 +
    '  </ProjectOptions>'#13#10 +
    '</CONFIG>'#13#10);
  WriteSource('needs.lpg', '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectGroup FileVersion="2"><Targets>' +
    '<Target FileName="needs_missing.lpi"/>' +
    '<Target FileName="MissingPkg.lpk"/>' +
    '</Targets></ProjectGroup></CONFIG>'#10);
  AssertTrue('the group naming the package must open',
    FController.OpenGroup(SourcePath('needs.lpg')));
  AssertTrue('its unit must open', FController.OpenFile(UnitPath));
  FEditorSurface.SimulateUserEdit(
    UnicodeString('unit plain;'#13#10'end.'#13#10'// edited'#13#10));
  FDialogs.Messages.Clear;
  AssertFalse('a build naming an unopened package is refused',
    FController.Build);
  AssertTrue('the refusal names the missing package: ' +
    FDialogs.Messages.Text,
    Pos('MissingPkg', FDialogs.Messages.Text) > 0);
  AssertTrue('the refusal carries repair text: ' + FDialogs.Messages.Text,
    Pos('open the providing package', FDialogs.Messages.Text) > 0);
  AssertTrue('the doomed build still saves first, so no edit is lost',
    Pos('// edited', ReadSource('plain.pas')) > 0);
  AssertEquals('the document stays open', 1, FController.Documents.Count);
  AssertTrue('editing stays usable', FController.CanBuild);
end;

procedure TControllerTests.StatusNamesStartupConfigurationTargetAndProfile;
var
  Target: TTyBuildTarget;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.SetStartupProject(FController.Project.Path);
  FController.SetActiveConfiguration('Release');
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := 'x86_64';
  Target.TargetOs := 'win64';
  FController.SetActiveTarget(Target);
  FController.SetActiveProfile('debug-run');
  AssertTrue('the status names the startup project',
    Pos('build_modes.lpi', FController.StatusText) > 0);
  AssertTrue('the status names the active configuration',
    Pos('[Release]', FController.StatusText) > 0);
  AssertTrue('the status names the target',
    Pos('x86_64-win64', FController.StatusText) > 0);
  AssertTrue('the status names the profile',
    Pos('debug-run', FController.StatusText) > 0);
end;

procedure TControllerTests.ActiveContextPrefersOpenProjectOverStartupPath;
var
  Context: TTyBuildContext;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.SetStartupProject(SourcePath('other.lpi'));
  Context := FController.ActiveBuildContext;
  AssertEquals('the open project wins over startup',
    FController.Project.Path, Context.ProjectPath);
end;

procedure TControllerTests.ActiveContextPrefersActiveConfigurationOverDefault;
var
  Context: TTyBuildContext;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.SetActiveConfiguration('Release');
  Context := FController.ActiveBuildContext;
  AssertEquals('the active configuration wins', 'Release',
    Context.ConfigurationName);
end;

procedure TControllerTests.ActiveContextCarriesProfileName;
var
  Context: TTyBuildContext;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  FController.SetActiveProfile('debug-run');
  Context := FController.ActiveBuildContext;
  AssertEquals('the profile rides the context', 'debug-run',
    Context.ProfileName);
end;

procedure TControllerTests.OpenFileKeepsTargetAndProfile;
var
  StrangerPath: string;
  Target: TTyBuildTarget;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := 'x86_64';
  Target.TargetOs := 'win64';
  FController.SetActiveTarget(Target);
  FController.SetActiveProfile('debug-run');
  StrangerPath := WriteSource('stranger.pas',
    'unit stranger;'#13#10'end.'#13#10);
  AssertTrue('the stranger must open', FController.OpenFile(StrangerPath));
  AssertEquals('the target survives a document switch', 'x86_64',
    FController.ActiveBuildContext.Target.TargetCpu);
  AssertEquals('the profile survives a document switch', 'debug-run',
    FController.ActiveBuildContext.ProfileName);
end;

procedure TControllerTests.ProfileChangeKeepsArtifactIdentity;
var
  Before, After: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  Before := FController.ActiveBuildContext.Identity;
  FController.SetActiveProfile('debug-run');
  After := FController.ActiveBuildContext.Identity;
  AssertEquals('a profile switch never re-identifies', Before, After);
end;

procedure TControllerTests.ASearchFindsAcrossProjectAndPackage;

  function SearchedFor(const ANeedle: UnicodeString):
    TTyWorkspaceSearchReport;
  var
    Deadline: QWord;
  begin
    FController.StartSearch(ANeedle, []);
    AssertTrue('the search is on its way', FController.SearchPending);
    Deadline := GetTickCount64 + 60000;
    while not FController.TakeSearchReport(Result) do
    begin
      AssertTrue('the search answers', GetTickCount64 < Deadline);
      Sleep(1);
    end;
  end;

var
  FoundPackage, FoundProject: Boolean;
  Index: Integer;
  Report: TTyWorkspaceSearchReport;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a workspace package must open',
    FController.OpenPackage(LpkFixturePath('minimal.lpk')));
  Report := SearchedFor('HelperValue');
  FoundProject := False;
  for Index := 0 to High(Report.Results) do
    if Pos('helper.pas', Report.Results[Index].Path) > 0 then
      FoundProject := True;
  AssertTrue('a project unit match is found', FoundProject);
  Report := SearchedFor('UnitOne');
  FoundPackage := False;
  for Index := 0 to High(Report.Results) do
    if Pos('unitone.pas', LowerCase(Report.Results[Index].Path)) > 0 then
      FoundPackage := True;
  AssertTrue('a package file match is found', FoundPackage);
end;

procedure TControllerTests.RenameResponseBuildsAPreviewThatCommits;
var
  Reason: string;
  TargetPath: string;
begin
  TargetPath := WriteSource('renametarget.pas', 'const OldName = 1;'#10);
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the target must open', FController.OpenFile(TargetPath));
  FController.Poll;
  AssertTrue('the rename request reaches the worker',
    FController.RequestRename(1, 7, UnicodeString('NewName')));
  AssertTrue('the worker answer builds a preview',
    DriveRenameAnswer(TargetPath));
  AssertEquals('the preview lists one file', 1,
    Length(FController.PendingRenameEdit.Files));
  AssertTrue('the previewed edit commits', FController.CommitRename(Reason));
  AssertEquals('the open file is renamed',
    UnicodeString('const NewName = 1;'#10), FController.Document.Text);
  AssertFalse('the preview clears after commit',
    FController.PendingRenameValid);
end;

procedure TControllerTests.RenameCancelClearsThePreview;
var
  TargetPath: string;
begin
  TargetPath := WriteSource('renametarget.pas', 'const OldName = 1;'#10);
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the target must open', FController.OpenFile(TargetPath));
  FController.Poll;
  AssertTrue('the rename request reaches the worker',
    FController.RequestRename(1, 7, UnicodeString('NewName')));
  AssertTrue('the worker answer builds a preview',
    DriveRenameAnswer(TargetPath));
  FController.CancelRename;
  AssertFalse('the preview clears on cancel',
    FController.PendingRenameValid);
  AssertEquals('the file is untouched by a cancelled preview',
    'const OldName = 1;'#10, ReadSource('renametarget.pas'));
end;

procedure TControllerTests.AnAnswerAfterCancelIsDropped;
var
  Revision: QWord;
  TargetPath: string;
begin
  TargetPath := WriteSource('renametarget.pas', 'const OldName = 1;'#10);
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the target must open', FController.OpenFile(TargetPath));
  FController.Poll;
  AssertTrue('the rename request reaches the worker',
    FController.RequestRename(1, 7, UnicodeString('NewName')));
  AssertTrue('the request waits for its answer',
    FController.RenameRequestPending);
  Revision := FController.PendingRenameRevision;
  FController.CancelRename;
  AssertFalse('cancel ends the wait', FController.RenameRequestPending);
  AssertFalse('an answer to a cancelled request builds no preview',
    DriveRenameAnswer(TargetPath));
  AssertEquals('so nothing is shown', Revision,
    FController.PendingRenameRevision);
  AssertEquals('and no reason either', '', FController.PendingRenameReason);
  AssertEquals('and nothing is applied',
    UnicodeString('const OldName = 1;'#10), FController.Document.Text);
end;

procedure TControllerTests.ACommitAgainstAnEditedDocumentRefusesWithItsReason;
var
  Reason: string;
  TargetPath: string;
begin
  TargetPath := WriteSource('renametarget.pas', 'const OldName = 1;'#10);
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('the target must open', FController.OpenFile(TargetPath));
  FController.Poll;
  AssertTrue('the rename request reaches the worker',
    FController.RequestRename(1, 7, UnicodeString('NewName')));
  AssertTrue('the worker answer builds a preview',
    DriveRenameAnswer(TargetPath));
  FEditorSurface.SimulateUserEdit(UnicodeString('const OldName = 2;'#10));
  AssertFalse('a commit after the document changed refuses',
    FController.CommitRename(Reason));
  AssertEquals('with the reason the edit gives',
    'The file changed since the edit was computed: ' + TargetPath, Reason);
  AssertEquals('and nothing is applied',
    UnicodeString('const OldName = 2;'#10), FController.Document.Text);
  AssertEquals('the file on disk is untouched',
    'const OldName = 1;'#10, ReadSource('renametarget.pas'));
end;

procedure TControllerTests.ChunksInsideOnePaceReachTheOutputTogether;
var
  Rows: Integer;
  Runner: TFakeProcessRunner;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertTrue('the build starts', FController.Build);
  Runner := LastRunnerBesideTheWorker;
  Runner.QueueChunk(UTF8String('first line'#13#10));
  FController.Poll;
  AssertTrue('the first chunk of an operation shows at once',
    BuildChannelHolds('first line'));
  Rows := FController.OutputChannels.View(tocBuild).RowCount;
  Runner.QueueChunk(UTF8String('second line'#13#10));
  FController.Poll;
  AssertEquals('a chunk inside the pace waits for it', Rows,
    FController.OutputChannels.View(tocBuild).RowCount);
  Sleep(OutputPaceMs + 50);
  FController.Poll;
  AssertTrue('once the pace has passed it shows',
    BuildChannelHolds('second line'));
  Runner.QueueChunk(UTF8String('last line'#13#10));
  Runner.QueueExit(0);
  DrainController;
  Rows := FController.OutputChannels.View(tocBuild).RowCount;
  AssertEquals('what waits when the operation ends shows before its end',
    'last line', FController.OutputChannels.View(tocBuild).RowText(Rows - 2));
  AssertEquals('and the surface holds every row',
    FController.OutputChannels.View(tocBuild).RowCount,
    FOutputSurface.Rows.Count);
end;

procedure TControllerTests.ABuildMovesTheRunningArtifactAsideAndKeepsTheNewOne;
var
  Artifact: string;
  Running: TProcess;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Artifact := ArtifactPathFor('hello.lpr');
  Running := StartRunningCopyOfTheTests(Artifact);
  try
    AssertTrue('the old build runs', Running.Running);
    AssertTrue('the build starts', FController.Build);
    AssertTrue('the running artifact was moved aside',
      FileExists(Artifact + SetAsideSuffix));
    AssertFalse('so the linker finds its name free', FileExists(Artifact));
    AssertTrue('the build output says so', BuildChannelHolds(
      Format(AppOutputSetAsideFormat, [ExtractFileName(Artifact),
      Artifact + SetAsideSuffix])));
    WriteBytes(Artifact, 'the new build');
    LastRunnerBesideTheWorker.QueueExit(0);
    DrainController;
    AssertTrue('the build succeeded', FController.LastBuildSucceeded);
    AssertEquals('the new artifact stays', 'the new build',
      string(ReadTestFile(Artifact)));
    AssertTrue('the old build keeps running from beside it', Running.Running);
  finally
    StopRunningCopy(Running);
  end;
  AssertTrue('the next build starts', FController.Build);
  AssertFalse('and clears away the copy nothing runs any more',
    FileExists(Artifact + SetAsideSuffix));
  LastRunnerBesideTheWorker.QueueExit(0);
  DrainController;
end;

procedure TControllerTests.AFailedBuildPutsTheRunningArtifactBack;
var
  Artifact: string;
  Running: TProcess;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Artifact := ArtifactPathFor('hello.lpr');
  Running := StartRunningCopyOfTheTests(Artifact);
  try
    AssertTrue('the build starts', FController.Build);
    AssertFalse('the running artifact is out of the way', FileExists(Artifact));
    LastRunnerBesideTheWorker.QueueExit(1);
    DrainController;
    AssertFalse('the build failed', FController.LastBuildSucceeded);
    AssertTrue('the running artifact is back at its name',
      FileExists(Artifact));
    AssertFalse('and no longer aside', FileExists(Artifact + SetAsideSuffix));
    AssertTrue('the build output says so', BuildChannelHolds(
      Format(AppOutputSetAsideRestoredFormat, [ExtractFileName(Artifact)])));
  finally
    StopRunningCopy(Running);
  end;
end;

procedure TControllerTests.RebuildingTheRunningExecutableOffersARelaunch;
var
  Artifact: string;
  Relauncher: TFakeProcessRunner;
  Spec: TProcessSpec;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Artifact := ArtifactPathFor('hello.lpr');
  FController.SetRunningExecutable(Artifact + '.elsewhere.exe', []);
  AssertTrue('a build starts', FController.Build);
  WriteBytes(Artifact, 'a build of something else');
  LastRunnerBesideTheWorker.QueueExit(0);
  DrainController;
  AssertFalse('building another program offers no relaunch',
    FController.RelaunchAvailable);
  FController.SetRunningExecutable(Artifact, ['--lang=zh_CN']);
  AssertTrue('a failing build starts', FController.Build);
  LastRunnerBesideTheWorker.QueueExit(1);
  DrainController;
  AssertFalse('a failed build offers no relaunch',
    FController.RelaunchAvailable);
  AssertTrue('a build of the running executable starts', FController.Build);
  WriteBytes(Artifact, 'the new build of itself');
  LastRunnerBesideTheWorker.QueueExit(0);
  DrainController;
  AssertTrue('rebuilding the running executable offers a relaunch',
    FController.RelaunchAvailable);
  AssertTrue('the relaunch starts',
    FController.Relaunch(SourcePath('hello.lpr')));
  Relauncher := LastRunnerBesideTheWorker;
  Spec := Relauncher.Spec;
  AssertEquals('it starts the executable that was rebuilt', Artifact,
    Spec.Executable);
  AssertEquals('with the switches the window was started with and a file',
    2, Length(Spec.Arguments));
  AssertEquals('the same switch', '--lang=zh_CN', Spec.Arguments[0]);
  AssertEquals('and last the file that brings its workspace back',
    SourcePath('hello.lpr'), Spec.Arguments[1]);
  AssertEquals('and lets it go so it outlives this window', 1,
    Relauncher.Detaches);
end;

procedure TControllerTests.ToggleBreakpointAddsAndRemovesALine;
begin
  AssertTrue('a first toggle sets a breakpoint',
    FController.ToggleBreakpoint('D:\work\app.lpr', 4));
  FController.ToggleBreakpoint('D:\work\app.lpr', 9);
  AssertEquals('both lines are kept', 2,
    Length(FController.BreakpointLines('D:\WORK\app.lpr')));
  AssertFalse('a second toggle clears it',
    FController.ToggleBreakpoint('D:\work\app.lpr', 4));
  AssertEquals('one line is left', 1,
    Length(FController.BreakpointLines('D:\work\app.lpr')));
  AssertEquals('it is the other line', 9,
    FController.BreakpointLines('D:\work\app.lpr')[0]);
  AssertEquals('another file has none', 0,
    Length(FController.BreakpointLines('D:\work\other.pas')));
end;

procedure TControllerTests.DebuggingNeedsABuiltProgram;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AssertFalse('debugging is refused before a build',
    FController.StartDebugging);
  AssertTrue('and says why: ' + FDialogs.Messages.Text,
    Pos(AppMessageRunNeedsBuild, FDialogs.Messages.Text) > 0);
  AssertFalse('no adapter starts', Assigned(DebugAdapterRunner));
end;

procedure TControllerTests.DebuggingLaunchesTheBuiltProgramWithItsBreakpoints;
var
  Breakpoints: TTyDebugBreakpointSet;
  Launch: TTyDebugLaunch;
  Reason: string;
begin
  BuildHelloForDebugging;
  FController.ToggleBreakpoint(SourcePath('hello.lpr'), 3);
  AssertTrue('debugging starts', FController.StartDebugging);
  AssertTrue('the adapter beside the workers runs',
    SameFileName(DebugAdapterRunner.Spec.Executable,
    ExtractFilePath(FakeWorkerPathForTests) + 'tyfpcode-debugadapter.exe'));
  AssertTrue('the breakpoints go first', DebugRequest(0).Verb =
    dbgBreakpoints);
  AssertTrue('for the source', DecodeDebugBreakpointSet(DebugRequest(0).Payload,
    Breakpoints, Reason) and SameFileName(Breakpoints.FileName,
    SourcePath('hello.lpr')) and (Breakpoints.Lines[0].Line = 3));
  AssertTrue('then what stops', DebugRequest(1).Verb = dbgExceptions);
  AssertTrue('then the launch', DebugRequest(2).Verb = dbgLaunch);
  AssertTrue('of the built program', DecodeDebugLaunch(DebugRequest(2).Payload,
    Launch, Reason) and SameFileName(Launch.ExecutablePath,
    ArtifactPathFor('hello.lpr')));
  AssertTrue('with a file for its output', Launch.OutputPath <> '');
  AssertTrue('the controller is debugging', FController.Debugging);
end;

procedure TControllerTests.ABreakpointOfTheOldProjectIsNotSentForTheNew;
var
  Breakpoints: TTyDebugBreakpointSet;
  Index: Integer;
  Reason: string;
begin
  BuildHelloForDebugging;
  FController.ToggleBreakpoint(SourcePath('hello.lpr'), 3);
  AssertTrue('debugging starts', FController.StartDebugging);
  AssertTrue('with the breakpoint', DebugRequest(0).Verb = dbgBreakpoints);
  FeedDebug(dbeNone, '', 0, DebugRequest(DebugAdapterRunner.Written.Count -
    1).Correlation);
  FController.LeaveWorkspace;
  DebugAdapterRunner.QueueExit(0);
  FController.Poll;
  AssertFalse('it ends with its project', FController.Debugging);
  BuildHelloForDebugging;
  AssertTrue('debugging starts again', FController.StartDebugging);
  for Index := 0 to DebugAdapterRunner.Written.Count - 1 do
    if DebugRequest(Index).Verb = dbgBreakpoints then
    begin
      AssertTrue(DecodeDebugBreakpointSet(DebugRequest(Index).Payload,
        Breakpoints, Reason));
      AssertEquals('no line of the old one', 0, Length(Breakpoints.Lines));
    end;
end;

procedure TControllerTests.AStopOpensTheFileAtItsLineAndAsksForTheStackAndLocals;
var
  Stop: TTyDebugStop;
  Written: Integer;
begin
  BuildHelloForDebugging;
  AssertTrue('debugging starts', FController.StartDebugging);
  FeedDebug(dbeNone, '', 0, DebugRequest(DebugAdapterRunner.Written.Count -
    1).Correlation);
  Written := DebugAdapterRunner.Written.Count;
  Stop := Default(TTyDebugStop);
  Stop.Reason := dsrBreakpoint;
  Stop.FileName := SourcePath('hello.lpr');
  Stop.Line := 4;
  FController.DebugValues.Locals.IsShown := True;
  FeedDebug(dbeStopped, EncodeDebugStop(Stop), 1);
  AssertTrue('the session stops', FController.DebugState = dcsStopped);
  AssertTrue('the file is the document', SameFileName(
    FController.Document.Path, SourcePath('hello.lpr')));
  AssertEquals('at the line the program stopped on', 3,
    FEditorSurface.CaretLine);
  AssertTrue('the stack is asked for', DebugRequest(Written).Verb = dbgStack);
  AssertTrue('and the locals of the top frame',
    (DebugRequest(Written + 1).Verb = dbgVariables) and
    (DebugRequest(Written + 1).FrameId = 0));
end;

procedure TControllerTests.TheDebuggedProgramsOutputReachesTheRunChannel;
var
  Launch: TTyDebugLaunch;
  Reason: string;
begin
  BuildHelloForDebugging;
  AssertTrue('debugging starts', FController.StartDebugging);
  AssertTrue('the launch names an output file', DecodeDebugLaunch(
    DebugRequest(DebugAdapterRunner.Written.Count - 1).Payload, Launch,
    Reason));
  WriteBytes(Launch.OutputPath, 'printed under the debugger'#13#10);
  FController.Poll;
  AssertTrue('what the program printed is in the run channel',
    FController.OutputChannels.View(tocRun).RowText(
    FController.OutputChannels.View(tocRun).RowCount - 1) =
    'printed under the debugger');
  SysUtils.DeleteFile(Launch.OutputPath);
end;

procedure TControllerTests.StoppingDebuggingTerminatesTheAdapter;
begin
  BuildHelloForDebugging;
  AssertTrue('debugging starts', FController.StartDebugging);
  FeedDebug(dbeNone, '', 0, DebugRequest(DebugAdapterRunner.Written.Count -
    1).Correlation);
  FController.StopDebugging;
  AssertTrue('a terminate is sent', DebugRequest(
    DebugAdapterRunner.Written.Count - 1).Verb = dbgTerminate);
  DebugAdapterRunner.QueueExit(0);
  FController.Poll;
  AssertFalse('the controller is no longer debugging', FController.Debugging);
end;

procedure TControllerTests.RunWaitsWhileAProgramIsDebugged;
begin
  BuildHelloForDebugging;
  AssertTrue('debugging starts', FController.StartDebugging);
  FDialogs.Messages.Clear;
  AssertFalse('a run is refused while debugging', FController.Run);
  AssertTrue('and says why: ' + FDialogs.Messages.Text,
    Pos(AppMessageRunWhileDebugging, FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.ADebugAdapterThatDiesIsReported;
begin
  BuildHelloForDebugging;
  AssertTrue('debugging starts', FController.StartDebugging);
  FeedDebug(dbeNone, '', 0, DebugRequest(DebugAdapterRunner.Written.Count -
    1).Correlation);
  FDialogs.Messages.Clear;
  DebugAdapterRunner.QueueExit(3);
  FController.Poll;
  AssertTrue('the session fails', FController.DebugState = dcsFailed);
  AssertTrue('and the user is told: ' + FDialogs.Messages.Text,
    Pos('debug adapter stopped unexpectedly', FDialogs.Messages.Text) > 0);
  FController.Poll;
  AssertEquals('once', 1, FDialogs.Messages.Count);
end;

procedure TControllerTests.ProblemsRenderAtMostOnceASecondWhileBuilding;
begin
  AssertTrue('the first render is due', ProblemsRenderDue(True, 0, 5));
  AssertFalse('a render inside a second of the last waits while building',
    ProblemsRenderDue(True, 10000, 10000 + ProblemsBuildPaceMs - 1));
  AssertTrue('a second after the last it is due',
    ProblemsRenderDue(True, 10000, 10000 + ProblemsBuildPaceMs));
  AssertTrue('when nothing builds a render is always due',
    ProblemsRenderDue(False, 10000, 10001));
end;

procedure TControllerTests.PollStaysInsideTheTickBudget;
var
  Elapsed: QWord;
  Guard: Integer;
  StartedAt: QWord;
begin
  StartedAt := GetTickCount64;
  for Guard := 1 to 100 do
    FController.Poll;
  Elapsed := GetTickCount64 - StartedAt;
  AssertTrue('one hundred idle polls stay far inside the tick budget: ' +
    IntToStr(Elapsed) + 'ms', Elapsed < 5000);
end;

function TFakeTerminalProvider.ProviderKind: string;
begin
  Result := TerminalPipeProviderKind;
end;

function TFakeTerminalProvider.IsTerminalEmulator: Boolean;
begin
  Result := False;
end;

function TFakeTerminalProvider.SessionLabel: string;
begin
  Result := TerminalPipeSessionLabel;
end;

function TFakeTerminalProvider.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TFakeTerminalProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := 0;
  Result := False;
end;

function TFakeTerminalProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments;
  const AWorkingDirectory: string; ACols, ARows: Integer;
  ARequirePty: Boolean; out AError: string): Boolean;
begin
  if ARequirePty then
  begin
    AError := TerminalPtyRefusedText;
    Exit(False);
  end;
  FWorkingDirectory := AWorkingDirectory;
  FCols := ACols;
  FRows := ARows;
  FStarted := True;
  FIsRunning := True;
  FOutput := '';
  AError := '';
  Result := True;
end;

procedure TFakeTerminalProvider.Resize(ACols, ARows: Integer);
begin
  if ACols >= 1 then
    FCols := ACols;
  if ARows >= 1 then
    FRows := ARows;
end;

procedure TFakeTerminalProvider.WriteInput(const AData: UTF8String);
begin
end;

function TFakeTerminalProvider.DrainOutput: UTF8String;
begin
  Result := FOutput;
  FOutput := '';
end;

procedure TFakeTerminalProvider.Stop;
begin
  Inc(FStopCalls);
  FIsRunning := False;
end;

procedure TFakeTerminalProvider.QueueOutput(const AText: UTF8String);
begin
  FOutput := FOutput + AText;
end;

procedure TControllerTests.TerminalOpenRoutesWorkingDirectoryScrollbackAndRunning;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Profile := TTyShellProfiles.AutomationProfile('C:\fake\cmd.exe');
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertTrue('the terminal opens',
    FController.OpenTerminal('term-1', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  AssertEquals('one terminal is owned', 1, FController.TerminalCount);
  Session := FController.FindTerminal('term-1');
  AssertTrue('the session is found', Assigned(Session));
  AssertEquals('the working directory routes', FTempDir,
    Session.WorkingDirectory);
  AssertEquals('the scrollback limit routes', Int64(4096),
    Int64(Session.ScrollbackLimit));
  AssertTrue('the session reports running', Session.IsRunning);
end;

procedure TControllerTests.TerminalStopCoversOpenSessionThroughEscalation;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source',
    FController.OpenFile(SourcePath('hello.lpr')));
  Profile := TTyShellProfiles.AutomationProfile('C:\fake\cmd.exe');
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertTrue('the terminal opens',
    FController.OpenTerminal('term-1', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  AssertTrue('stop is offered for the open terminal', FController.CanStop);
  AssertTrue('the stop is accepted', FController.Stop);
  AssertEquals('the provider is asked to stop exactly once', 1,
    Provider.StopCalls);
  AssertFalse('the session no longer reports running',
    FController.FindTerminal('term-1').IsRunning);
  AssertEquals('the editor content survives the terminal stop',
    'program hello;'#10'begin'#10'end.',
    string(FController.Document.Text));
end;

procedure TControllerTests.TerminalFocusLeavesRunTargetUnchanged;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Target: TTyBuildTarget;
begin
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := 'x86_64';
  Target.TargetOs := 'win64';
  FController.SetActiveTarget(Target);
  FController.SetActiveProfile('debug-run');
  Profile := TTyShellProfiles.AutomationProfile('C:\fake\cmd.exe');
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertTrue('the terminal opens',
    FController.OpenTerminal('term-1', FTempDir, Profile, 80, 24, 0,
      ProviderRef));
  AssertEquals('the active profile survives terminal focus', 'debug-run',
    FController.ActiveProfileName);
  AssertEquals('the active target survives terminal focus', 'x86_64',
    FController.ActiveTarget.TargetCpu);
  AssertTrue('the status still names the profile',
    Pos('debug-run', FController.StatusText) > 0);
end;

procedure TControllerTests.UnsafeTerminalProfileRefusesWithZeroTerminals;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  UnsafeExecutable: string;
begin
  UnsafeExecutable := IncludeTrailingPathDelimiter(GetTempDir) +
    'tyfpcode-unsafe-cmd.exe';
  Profile := TTyShellProfiles.AutomationProfile(UnsafeExecutable);
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertFalse('an unsafe profile stays a suggestion until accepted',
    FController.OpenTerminal('term-unsafe', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  AssertEquals('zero terminals are owned', 0, FController.TerminalCount);
  AssertFalse('nothing spawns', Provider.Started);
  AssertTrue('the refusal names the executable: ' + FDialogs.Messages.Text,
    Pos(UnsafeExecutable, FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.SafeTerminalProfileOpensAfterUnsafeRefusal;
var
  Profile: TTyShellProfile;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  UnsafeExecutable: string;
begin
  UnsafeExecutable := IncludeTrailingPathDelimiter(GetTempDir) +
    'tyfpcode-unsafe-cmd.exe';
  Profile := TTyShellProfiles.AutomationProfile(UnsafeExecutable);
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertFalse('an unsafe profile stays a suggestion until accepted',
    FController.OpenTerminal('term-unsafe', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  Profile := TTyShellProfiles.AutomationProfile('C:\fake\cmd.exe');
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  AssertTrue('a safe profile opens normally',
    FController.OpenTerminal('term-1', FTempDir, Profile, 80, 24, 4096,
      ProviderRef));
  AssertEquals('one terminal is owned', 1, FController.TerminalCount);
end;

procedure TControllerTests.DetectedTaskStaysASuggestionUntilAccepted;
var
  ErrorText: string;
  Found: TTyTask;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'detected-build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  AssertTrue('a detected task stages as a suggestion',
    FController.SuggestDetectedTask(Task));
  AssertEquals('one suggestion is shelved', 1,
    FController.SuggestedTaskCount);
  AssertFalse('the suggestion is not runnable yet',
    FController.TryFindTask('detected-build', Found));
  AssertFalse('a suggested task stays a suggestion until accepted',
    FController.RunTask('detected-build', ErrorText));
  AssertTrue('the refusal names the task: ' + ErrorText,
    Pos('detected-build', ErrorText) > 0);
  AssertEquals('nothing spawns for a suggestion', 0,
    FProcesses.CreatedCount);
  AssertTrue('the refusal names the task: ' + FDialogs.Messages.Text,
    Pos('detected-build', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.AcceptedDetectedTaskRunsNormally;
var
  ErrorText: string;
  Found: TTyTask;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'detected-build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  AssertTrue('a detected task stages as a suggestion',
    FController.SuggestDetectedTask(Task));
  AssertTrue('accepting the suggestion lands it',
    FController.AcceptSuggestedTask('detected-build'));
  AssertEquals('no suggestion remains', 0,
    FController.SuggestedTaskCount);
  AssertTrue('the accepted task is runnable',
    FController.TryFindTask('detected-build', Found));
  AssertTrue('the accepted run starts',
    FController.RunTask('detected-build', ErrorText));
  AssertEquals('the accepted run spawns once', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.UnknownExecutionTargetRefusesNamingTarget;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'remote-x';
  FController.AddTask(Task);
  AssertFalse('a task naming an unregistered target stays put',
    FController.RunTask('build', ErrorText));
  AssertTrue('the refusal names the target: ' + ErrorText,
    Pos('remote-x', ErrorText) > 0);
  AssertEquals('nothing spawns for an unknown target', 0,
    FProcesses.CreatedCount);
  AssertTrue('the refusal names the target: ' + FDialogs.Messages.Text,
    Pos('remote-x', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.MixedExecutionTargetsRefuseWithZeroSpawns;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target.Id := 'lab';
  Target.Title := 'Lab machine';
  AssertTrue('the first target registers',
    FController.RegisterExecutionTarget(Target));
  Target.Id := 'remote';
  Target.Title := 'Remote machine';
  AssertTrue('the second target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'beta';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'remote';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'lab';
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'beta';
  FController.AddTask(Task);
  AssertFalse('a mixed-target plan stays put',
    FController.RunTask('alpha', ErrorText));
  AssertTrue('the refusal names the first target: ' + ErrorText,
    Pos('lab', ErrorText) > 0);
  AssertTrue('the refusal names the second target: ' + ErrorText,
    Pos('remote', ErrorText) > 0);
  AssertEquals('nothing spawns for mixed targets', 0,
    FProcesses.CreatedCount);
  AssertTrue('the refusal reaches the dialog: ' + FDialogs.Messages.Text,
    Pos('lab', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.RegisteredExecutionTargetRunsNormally;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target.Id := 'lab';
  Target.Title := 'Lab machine';
  AssertTrue('the target registers',
    FController.RegisterExecutionTarget(Target));
  AssertFalse('duplicate target ids are refused',
    FController.RegisterExecutionTarget(Target));
  AssertEquals('one target beyond local is owned', 2,
    FController.ExecutionTargetCount);
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'lab';
  FController.AddTask(Task);
  AssertTrue('the targeted run starts',
    FController.RunTask('build', ErrorText));
  AssertEquals('the targeted run spawns once', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.InteractiveTaskOnPtylessTargetRefusesNamingBoth;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'interact';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.RequiresPty := True;
  FController.AddTask(Task);
  AssertFalse('an interactive task on a PTY-less target stays put',
    FController.RunTask('interact', ErrorText));
  AssertTrue('the refusal names the task: ' + ErrorText,
    Pos('interact', ErrorText) > 0);
  AssertTrue('the refusal names the PTY cause: ' + ErrorText,
    Pos('PTY', ErrorText) > 0);
  AssertEquals('nothing spawns without a PTY provider', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.InteractiveTaskOnPtyTargetRunsNormally;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target.Id := 'pty-lab';
  Target.Title := 'PTY lab';
  Target.SupportsPty := True;
  AssertTrue('the PTY target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'interact';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'pty-lab';
  Task.RequiresPty := True;
  FController.AddTask(Task);
  AssertTrue('the interactive run starts',
    FController.RunTask('interact', ErrorText));
  AssertEquals('the interactive run spawns once', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.ShellTaskOnShellLessTargetRefusesNamingBoth;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target.Id := 'bare-lab';
  Target.Title := 'Bare lab';
  Target.SupportsShell := False;
  AssertTrue('the bare target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'shelljob';
  Task.ShellLine := 'echo hello-shell';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'bare-lab';
  FController.AddTask(Task);
  AssertFalse('a shell task on a shell-less target stays put',
    FController.RunTask('shelljob', ErrorText));
  AssertTrue('the refusal names the task: ' + ErrorText,
    Pos('shelljob', ErrorText) > 0);
  AssertTrue('the refusal names the shell cause: ' + ErrorText,
    Pos('shell', LowerCase(ErrorText)) > 0);
  AssertEquals('nothing spawns without shell profiles', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.ShellTaskOnShellTargetRunsNormally;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target.Id := 'shell-lab';
  Target.Title := 'Shell lab';
  Target.SupportsShell := True;
  AssertTrue('the shell target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'shelljob';
  Task.ShellLine := 'echo hello-shell';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'shell-lab';
  FController.AddTask(Task);
  AssertTrue('the shell run starts',
    FController.RunTask('shelljob', ErrorText));
  AssertEquals('the shell run spawns once', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.ExecutableTaskOnShellLessTargetRunsNormally;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target.Id := 'bare-lab';
  Target.Title := 'Bare lab';
  Target.SupportsShell := False;
  AssertTrue('the bare target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'bare-lab';
  FController.AddTask(Task);
  AssertTrue('the executable run starts',
    FController.RunTask('build', ErrorText));
  AssertEquals('the executable run spawns once', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.TaskRunToCompletionRoutesTranscriptAndExit;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--check';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('hello-task-line' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('one run is ledgered', 1, FController.TaskRunCount);
  AssertTrue('the run observes its exit',
    FController.TaskRuns[0].ExitObserved);
  AssertEquals('the exit code arrives', 0,
    FController.TaskRuns[0].ExitCode);
  AssertTrue('the transcript routes',
    Pos('hello-task-line', string(FController.TaskRuns[0].Transcript)) > 0);
end;

procedure TControllerTests.TaskLaunchCarriesResolvedEnvironment;
var
  ErrorText: string;
  Index: Integer;
  Seen: Boolean;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'BUILD_MODE';
  Task.Environment[0].Value := 'Debug';
  Task.Environment[0].Secret := False;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  Seen := False;
  for Index := 0 to High(FProcesses.LastRunner.Spec.Environment) do
    if (FProcesses.LastRunner.Spec.Environment[Index].Name = 'BUILD_MODE') and
      (FProcesses.LastRunner.Spec.Environment[Index].Value = 'Debug') then
      Seen := True;
  AssertTrue('the launched spec carries the resolved environment', Seen);
end;

procedure TControllerTests.TaskTargetEnvironmentSuppliesDefaultValue;
var
  ErrorText: string;
  Index: Integer;
  Seen: Boolean;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'env-lab';
  Target.Title := 'Env lab';
  SetLength(Target.Environment, 1);
  Target.Environment[0].Name := 'TARGET_DEFAULT';
  Target.Environment[0].Value := 'from-target';
  Target.Environment[0].Secret := False;
  AssertTrue('the env target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'env-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  Seen := False;
  for Index := 0 to High(FProcesses.LastRunner.Spec.Environment) do
    if (FProcesses.LastRunner.Spec.Environment[Index].Name =
      'TARGET_DEFAULT') and
      (FProcesses.LastRunner.Spec.Environment[Index].Value =
      'from-target') then
      Seen := True;
  AssertTrue('the launched spec carries the target default', Seen);
end;

procedure TControllerTests.TaskEnvironmentOverridesTargetSuppliedValue;
var
  ErrorText: string;
  HitCount: Integer;
  Index: Integer;
  Seen: Boolean;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'env-lab';
  Target.Title := 'Env lab';
  SetLength(Target.Environment, 1);
  Target.Environment[0].Name := 'SHARED_MODE';
  Target.Environment[0].Value := 'from-target';
  Target.Environment[0].Secret := False;
  AssertTrue('the env target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'env-lab';
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'SHARED_MODE';
  Task.Environment[0].Value := 'from-task';
  Task.Environment[0].Secret := False;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  Seen := False;
  HitCount := 0;
  for Index := 0 to High(FProcesses.LastRunner.Spec.Environment) do
    if FProcesses.LastRunner.Spec.Environment[Index].Name =
      'SHARED_MODE' then
    begin
      Inc(HitCount);
      Seen := FProcesses.LastRunner.Spec.Environment[Index].Value =
        'from-task';
    end;
  AssertEquals('the shared name launches once', 1, HitCount);
  AssertTrue('the task value wins over the target default', Seen);
end;

procedure TControllerTests.TaskEmptyTargetEnvironmentLaunchesUnchanged;
var
  ErrorText: string;
  Index: Integer;
  Seen: Boolean;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'env-lab';
  Target.Title := 'Env lab';
  AssertTrue('the env target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'env-lab';
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'OWN_MODE';
  Task.Environment[0].Value := 'kept';
  Task.Environment[0].Secret := False;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  Seen := False;
  for Index := 0 to High(FProcesses.LastRunner.Spec.Environment) do
    if (FProcesses.LastRunner.Spec.Environment[Index].Name =
      'OWN_MODE') and
      (FProcesses.LastRunner.Spec.Environment[Index].Value = 'kept') then
      Seen := True;
  AssertTrue('the launched spec keeps the task value', Seen);
end;

procedure TControllerTests.TaskLaunchDirectoryMapsThroughTargetPrefixPair;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'path-lab';
  Target.Title := 'Path lab';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir);
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := IncludeTrailingPathDelimiter(FTempDir);
  Task.TargetId := 'path-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the launch directory folds to the target path',
    '/target/build/', FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TControllerTests.TaskLaunchDirectoryWithEmptyMappingLaunchesUnchanged;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'path-lab';
  Target.Title := 'Path lab';
  AssertTrue('the unmapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'path-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the empty mapping launches unchanged', FTempDir,
    FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TControllerTests.TaskLaunchDirectoryOutsideMappingPassesThrough;
var
  ErrorText: string;
  OutsideDir: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'path-lab';
  Target.Title := 'Path lab';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir) + 'inside' +
    PathDelim;
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  OutsideDir := IncludeTrailingPathDelimiter(FTempDir) + 'elsewhere';
  Task.WorkingDirectory := OutsideDir;
  Task.TargetId := 'path-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the outside directory passes through', OutsideDir,
    FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TControllerTests.TaskEmptyDirectoryFallsBackToTargetDefault;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'dir-lab';
  Target.Title := 'Dir lab';
  Target.WorkingDirectory := FTempDir;
  AssertTrue('the dir target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '';
  Task.TargetId := 'dir-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the empty directory falls back to the target default',
    FTempDir, FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TControllerTests.TaskDeclaredDirectoryOverridesTargetDefault;
var
  DeclaredDir: string;
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'dir-lab';
  Target.Title := 'Dir lab';
  Target.WorkingDirectory := FTempDir;
  AssertTrue('the dir target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  DeclaredDir := IncludeTrailingPathDelimiter(FTempDir) + 'declared';
  Task.WorkingDirectory := DeclaredDir;
  Task.TargetId := 'dir-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the declared directory wins over the target default',
    DeclaredDir, FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TControllerTests.TaskEmptyTargetDefaultLaunchesEmpty;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'dir-lab';
  Target.Title := 'Dir lab';
  AssertTrue('the dir target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '';
  Task.TargetId := 'dir-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the empty default launches empty', '',
    FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TControllerTests.TaskAbsoluteExecutableMapsThroughTargetPrefixPair;
var
  ErrorText: string;
  LocalExe: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'exe-lab';
  Target.Title := 'Exe lab';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir);
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  LocalExe := IncludeTrailingPathDelimiter(FTempDir) + 'tool.exe';
  Task.Executable := LocalExe;
  Task.WorkingDirectory := '';
  Task.TargetId := 'exe-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the executable folds to the target path',
    '/target/build/tool.exe', FProcesses.LastRunner.Spec.Executable);
end;

procedure TControllerTests.TaskBareExecutableNameLaunchesUnchanged;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'exe-lab';
  Target.Title := 'Exe lab';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir);
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '';
  Task.TargetId := 'exe-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the bare name launches unchanged', 'task-exe',
    FProcesses.LastRunner.Spec.Executable);
end;

procedure TControllerTests.TaskAbsoluteExecutableWithEmptyMappingLaunchesUnchanged;
var
  ErrorText: string;
  LocalExe: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'exe-lab';
  Target.Title := 'Exe lab';
  AssertTrue('the unmapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  LocalExe := IncludeTrailingPathDelimiter(FTempDir) + 'tool.exe';
  Task.Executable := LocalExe;
  Task.WorkingDirectory := '';
  Task.TargetId := 'exe-lab';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the empty mapping launches the absolute path unchanged',
    LocalExe, FProcesses.LastRunner.Spec.Executable);
end;

procedure TControllerTests.TaskMappedArgumentLaunchesWithTargetPathWhilePreviewKeepsLocal;
var
  ErrorText: string;
  LocalArg: string;
  Preview: TTyTaskPreview;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'arg-lab';
  Target.Title := 'Arg lab';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir);
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '';
  Task.TargetId := 'arg-lab';
  LocalArg := IncludeTrailingPathDelimiter(FTempDir) + 'input.dat';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := LocalArg;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the argument folds to the target path',
    '/target/build/input.dat', FProcesses.LastRunner.Spec.Arguments[0]);
  AssertTrue('the preview resolves',
    FController.PreviewTaskPlan('deploy', Preview, ErrorText));
  AssertEquals('the preview values carry the mapped argument',
    '/target/build/input.dat', Preview.Resolved.Arguments[0]);
end;

procedure TControllerTests.TaskBareArgumentLaunchesUnchanged;
var
  ErrorText: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'arg-lab';
  Target.Title := 'Arg lab';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir);
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '';
  Task.TargetId := 'arg-lab';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--pick=fast';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the bare argument launches unchanged', '--pick=fast',
    FProcesses.LastRunner.Spec.Arguments[0]);
end;

procedure TControllerTests.TaskAbsoluteArgumentWithEmptyMappingLaunchesUnchanged;
var
  ErrorText: string;
  LocalArg: string;
  Target: TTyExecutionTarget;
  Task: TTyTask;
begin
  Target := Default(TTyExecutionTarget);
  Target.Id := 'arg-lab';
  Target.Title := 'Arg lab';
  AssertTrue('the unmapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '';
  Task.TargetId := 'arg-lab';
  LocalArg := IncludeTrailingPathDelimiter(FTempDir) + 'input.dat';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := LocalArg;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  AssertEquals('the empty mapping launches the absolute argument unchanged',
    LocalArg, FProcesses.LastRunner.Spec.Arguments[0]);
end;

procedure TControllerTests.TaskFpcLineExtractsPositionToProblems;
var
  ErrorText: string;
  Task: TTyTask;
  TargetPath: string;
begin
  TargetPath := WriteSource('unit1.pas', 'unit unit1;'#10'end.'#10);
  AssertTrue('the unit opens', FController.OpenFile(TargetPath));
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'fpc-error';
  Task.Matchers[0].Pattern := 'Error: ';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk(TargetPath + '(10,5) Error: broke' + #10);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('one matcher hit becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  AssertTrue('the problems view carries the raw line',
    FOutputSurface.Rows.IndexOf(TargetPath + '(10,5) Error: broke') >= 0);
  AssertTrue('the fpc line navigates to its position',
    FController.NavigateDiagnostic(FOutputSurface.Rows.Count - 1));
  AssertEquals('the caret lands on the extracted line', 9,
    FEditorSurface.CaretLine);
end;

procedure TControllerTests.TaskGenericLineStaysUnpositioned;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'generic';
  Task.Matchers[0].Pattern := 'FAILED';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('something FAILED without location' +
    #10);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('one hit becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  AssertEquals('the generic hit carries no file', '',
    FController.TaskDiagnostics[0].FileName);
  AssertEquals('and no line', 0, FController.TaskDiagnostics[0].Line);
end;

procedure TControllerTests.TaskMultilineRoutesParsedRowToOutputSurface;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('tool.pas:9:2: build failed' + #10);
  FProcesses.LastRunner.QueueChunk('first cause' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('one sequence becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  AssertEquals('the routed diagnostic parses the file', 'tool.pas',
    FController.TaskDiagnostics[0].FileName);
  AssertEquals('the routed diagnostic parses the line', 9,
    FController.TaskDiagnostics[0].Line);
  AssertTrue('the start line reaches the output surface',
    FOutputSurface.Rows.IndexOf('tool.pas:9:2: build failed') >= 0);
end;

procedure TControllerTests.TaskDiagnosticNavigatesStagedFileLineWithZeroSpawns;
var
  ErrorText: string;
  SpawnsBefore: Integer;
  TargetPath: string;
  Task: TTyTask;
begin
  TargetPath := WriteSource('tool.pas',
    'unit tool;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the unit opens', FController.OpenFile(TargetPath));
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('tool.pas:9:2: build failed' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('one sequence becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  SpawnsBefore := FProcesses.CreatedCount;
  AssertTrue('the staged diagnostic navigates',
    FController.NavigateTaskDiagnostic('build', 0));
  AssertEquals('navigation spawns nothing', SpawnsBefore,
    FProcesses.CreatedCount);
  AssertEquals('navigation reports no refusal', 0,
    FDialogs.Messages.Count);
  AssertEquals('the caret lands on the staged line', 8,
    FEditorSurface.CaretLine);
  AssertEquals('the caret lands on the staged column', 1,
    FEditorSurface.CaretColumn);
end;

procedure TControllerTests.TaskDiagnosticSecondIndexNavigatesSecondFile;
var
  ErrorText: string;
  OtherPath, ToolPath: string;
  SpawnsBefore: Integer;
  Task: TTyTask;
begin
  ToolPath := WriteSource('tool.pas',
    'unit tool;'#10'interface'#10'implementation'#10'end.'#10);
  OtherPath := WriteSource('other.pas',
    'unit other;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the first unit opens', FController.OpenFile(ToolPath));
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('tool.pas:9:2: first failed' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueChunk('other.pas:5:3: second failed' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('two sequences become two diagnostics', 2,
    Length(FController.TaskDiagnostics));
  SpawnsBefore := FProcesses.CreatedCount;
  AssertTrue('the second diagnostic navigates',
    FController.NavigateTaskDiagnostic('build', 1));
  AssertEquals('navigation spawns nothing', SpawnsBefore,
    FProcesses.CreatedCount);
  AssertTrue('navigation opens the second file',
    SameFileName(OtherPath, FController.Documents.Active.Path));
  AssertEquals('the caret lands on the second line', 4,
    FEditorSurface.CaretLine);
  AssertEquals('the caret lands on the second column', 2,
    FEditorSurface.CaretColumn);
end;

procedure TControllerTests.TaskDiagnosticWithoutPositionRefusesWithZeroSpawns;
var
  ErrorText: string;
  SpawnsBefore: Integer;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'generic';
  Task.Matchers[0].Pattern := 'FAILED';
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('something FAILED without location' +
    #10);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('one hit becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  SpawnsBefore := FProcesses.CreatedCount;
  AssertFalse('a diagnostic without a position refuses',
    FController.NavigateTaskDiagnostic('build', 0));
  AssertEquals('the refusal spawns nothing', SpawnsBefore,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.TaskDiagnosticUnknownTaskRefusesWithZeroSpawns;
begin
  AssertFalse('navigation without a recorded run refuses',
    FController.NavigateTaskDiagnostic('ghost-task', 0));
  AssertTrue('the refusal names the missing record: ' +
    FDialogs.Messages.Text,
    Pos('The task has no recorded run: ghost-task',
      FDialogs.Messages.Text) > 0);
  AssertEquals('the refusal spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.TaskDiagnosticOutOfRangeRefusesWithZeroSpawns;
var
  ErrorText: string;
  SpawnsBefore: Integer;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('tool.pas:9:2: build failed' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('one sequence becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  SpawnsBefore := FProcesses.CreatedCount;
  AssertFalse('a past-the-end index refuses',
    FController.NavigateTaskDiagnostic('build', 4));
  AssertFalse('a negative index refuses',
    FController.NavigateTaskDiagnostic('build', -1));
  AssertEquals('the refusals spawn nothing', SpawnsBefore,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.TaskDiagnosticMappedPrefixNavigatesLocalFileWithZeroSpawns;
var
  ErrorText: string;
  SpawnsBefore: Integer;
  Target: TTyExecutionTarget;
  Task: TTyTask;
  ToolPath: string;
begin
  ToolPath := WriteSource('tool.pas',
    'unit tool;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the unit opens', FController.OpenFile(ToolPath));
  Target := Default(TTyExecutionTarget);
  Target.Id := 'remote';
  Target.Title := 'Remote machine';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir);
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'remote';
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('/target/build/tool.pas:9:2: remote failed' +
    #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('one sequence becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  SpawnsBefore := FProcesses.CreatedCount;
  AssertTrue('the mapped diagnostic navigates',
    FController.NavigateTaskDiagnostic('build', 0));
  AssertEquals('navigation spawns nothing', SpawnsBefore,
    FProcesses.CreatedCount);
  AssertEquals('navigation reports no refusal', 0,
    FDialogs.Messages.Count);
  AssertTrue('navigation opens the local file',
    SameFileName(ToolPath, FController.Documents.Active.Path));
end;

procedure TControllerTests.TaskDiagnosticEmptyMappingNavigatesUnchangedWithZeroSpawns;
var
  ErrorText: string;
  SpawnsBefore: Integer;
  Target: TTyExecutionTarget;
  Task: TTyTask;
  ToolPath: string;
begin
  ToolPath := WriteSource('tool.pas',
    'unit tool;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the unit opens', FController.OpenFile(ToolPath));
  Target := Default(TTyExecutionTarget);
  Target.Id := 'remote';
  Target.Title := 'Remote machine';
  AssertTrue('the unmapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'remote';
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('tool.pas:9:2: local failed' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('one sequence becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  SpawnsBefore := FProcesses.CreatedCount;
  AssertTrue('the unmapped diagnostic navigates',
    FController.NavigateTaskDiagnostic('build', 0));
  AssertEquals('navigation spawns nothing', SpawnsBefore,
    FProcesses.CreatedCount);
  AssertEquals('navigation reports no refusal', 0,
    FDialogs.Messages.Count);
  AssertTrue('navigation opens the staged file',
    SameFileName(ToolPath, FController.Documents.Active.Path));
end;

procedure TControllerTests.TaskDiagnosticUnmappedPrefixOpensNothingWithZeroSpawns;
var
  ErrorText: string;
  SpawnsBefore: Integer;
  Target: TTyExecutionTarget;
  Task: TTyTask;
  ToolPath: string;
begin
  ToolPath := WriteSource('tool.pas',
    'unit tool;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the unit opens', FController.OpenFile(ToolPath));
  Target := Default(TTyExecutionTarget);
  Target.Id := 'remote';
  Target.Title := 'Remote machine';
  Target.TargetPrefix := '/target/build/';
  Target.LocalPrefix := IncludeTrailingPathDelimiter(FTempDir);
  AssertTrue('the mapped target registers',
    FController.RegisterExecutionTarget(Target));
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.TargetId := 'remote';
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'multi';
  Task.Matchers[0].Pattern := '(.+):(\d+):(\d+):\s+(.*)';
  Task.Matchers[0].MaxLines := 8;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  FProcesses.LastRunner.QueueChunk('/elsewhere/tool.pas:9:2: stray failed' +
    #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('one sequence becomes one diagnostic', 1,
    Length(FController.TaskDiagnostics));
  SpawnsBefore := FProcesses.CreatedCount;
  AssertFalse('a diagnostic outside the mapping opens nothing',
    FController.NavigateTaskDiagnostic('build', 0));
  AssertEquals('the refusal spawns nothing', SpawnsBefore,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.PreBuildHookRunsBeforeTheCompilerStarts;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'prep';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'prep';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts its pre-hook', FController.Build);
  AssertEquals('only the hook runner exists', 1, ProcessesBesideTheWorker);
  AssertEquals('the build waits for the hook', Ord(aosIdle),
    Ord(FController.OperationState));
  FController.Poll;
  AssertEquals('a running hook starts no compiler', 1,
    ProcessesBesideTheWorker);
  LastRunnerBesideTheWorker.QueueExit(0);
  FController.Poll;
  AssertEquals('hook success starts the compiler', 2,
    ProcessesBesideTheWorker);
  AssertEquals('the build is building', Ord(aosBuilding),
    Ord(FController.OperationState));
end;

procedure TControllerTests.PreBuildHookFailureRefusesTheBuild;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'prep';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'prep';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts its pre-hook', FController.Build);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('a failed hook starts no compiler', 1,
    ProcessesBesideTheWorker);
  AssertEquals('the operation returns to idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertFalse('the failed hook fails the build',
    FController.LastBuildSucceeded);
  AssertTrue('the refusal names the hook',
    Pos('prep', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.UnknownPreBuildHookRefusesWithZeroRunners;
var
  Hooks: TTyBuildHooks;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'missing';
  FController.SetBuildHooks(Hooks);
  AssertFalse('an unknown hook refuses the build', FController.Build);
  AssertEquals('no runner is created', 0, FProcesses.CreatedCount);
  AssertTrue('the refusal names the missing task',
    Pos('missing', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.BackgroundPreBuildHookReleasesOnReadyLineWithZeroExits;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'serve';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts its background pre-hook', FController.Build);
  FProcesses.LastRunner.QueueChunk('server:8080: listening on' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FController.Poll;
  AssertEquals('the ready line starts the compiler with zero exits', 2,
    ProcessesBesideTheWorker);
  AssertEquals('the build is building', Ord(aosBuilding),
    Ord(FController.OperationState));
end;

procedure TControllerTests.BackgroundPreBuildHookWithoutLineStartsNothing;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'serve';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts its background pre-hook', FController.Build);
  FProcesses.LastRunner.QueueChunk('still starting' + #10);
  FController.Poll;
  AssertEquals('a watching hook starts no compiler', 1,
    ProcessesBesideTheWorker);
  AssertEquals('the build still waits for the hook', Ord(aosIdle),
    Ord(FController.OperationState));
end;

procedure TControllerTests.DegradedBackgroundPreBuildHookRefusesTheBuild;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  Task.Readiness.TimeoutMs := 1;
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'serve';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts its background pre-hook', FController.Build);
  Sleep(60);
  FController.Poll;
  AssertEquals('a degraded hook starts no compiler', 1,
    ProcessesBesideTheWorker);
  AssertEquals('the operation returns to idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('the refusal names the hook',
    Pos('serve', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.PreHookDiagnosticRoutesToTheSharedOutput;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'prep';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'fpc-error';
  Task.Matchers[0].Pattern := 'Error: ';
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'prep';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts its pre-hook', FController.Build);
  FProcesses.LastRunner.QueueChunk('gen.pas(1,2) Error: boom' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the hook diagnostic reaches the shared output',
    FOutputSurface.Rows.IndexOf('gen.pas(1,2) Error: boom') >= 0);
  AssertEquals('hook success starts the compiler', 2,
    ProcessesBesideTheWorker);
end;

procedure TControllerTests.PostBuildHookRunsAfterCompletion;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'notify';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PostBuildTask := 'notify';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts', FController.Build);
  AssertEquals('only the compiler runs yet', 1, ProcessesBesideTheWorker);
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertTrue('the build succeeded', FController.LastBuildSucceeded);
  AssertEquals('the post hook starts after completion', 2,
    ProcessesBesideTheWorker);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('a clean post hook stays silent',
    Pos('notify', FDialogs.Messages.Text) = 0);
end;

procedure TControllerTests.PostBuildHookFailureReportedButResultStands;
var
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'notify';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PostBuildTask := 'notify';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts', FController.Build);
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertTrue('the build succeeded', FController.LastBuildSucceeded);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertTrue('the post failure names the hook',
    Pos('notify', FDialogs.Messages.Text) > 0);
  AssertTrue('the recorded build result stands',
    FController.LastBuildSucceeded);
end;

procedure TControllerTests.PreLaunchHookRunsBeforeTheLauncherStarts;
var
  Hooks: TTyLaunchHooks;
  Task: TTyTask;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  Task := Default(TTyTask);
  Task.Name := 'warm';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyLaunchHooks);
  Hooks.PreLaunchTask := 'warm';
  FController.SetLaunchHooks(Hooks);
  AssertTrue('the run starts its pre-launch hook', FController.Run);
  AssertEquals('only the hook runner exists', 2, ProcessesBesideTheWorker);
  AssertEquals('the run waits for the hook', Ord(aosIdle),
    Ord(FController.OperationState));
  FController.Poll;
  AssertEquals('a running hook starts no launcher', 2,
    ProcessesBesideTheWorker);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('hook success starts the launcher', 3,
    ProcessesBesideTheWorker);
  AssertEquals('the program is running', Ord(aosRunning),
    Ord(FController.OperationState));
end;

procedure TControllerTests.PreLaunchHookFailureRefusesTheRun;
var
  Hooks: TTyLaunchHooks;
  Task: TTyTask;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  Task := Default(TTyTask);
  Task.Name := 'warm';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyLaunchHooks);
  Hooks.PreLaunchTask := 'warm';
  FController.SetLaunchHooks(Hooks);
  AssertTrue('the run starts its pre-launch hook', FController.Run);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('a failed hook starts no launcher', 2,
    ProcessesBesideTheWorker);
  AssertEquals('the operation returns to idle', Ord(aosIdle),
    Ord(FController.OperationState));
  AssertTrue('the refusal names the hook',
    Pos('warm', FDialogs.Messages.Text) > 0);
  AssertTrue('the run is offered again after a refused hook',
    FController.CanRun);
end;

procedure TControllerTests.UnknownPreLaunchHookRefusesWithZeroRunners;
var
  Hooks: TTyLaunchHooks;
  RunnersBefore: Integer;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  RunnersBefore := FProcesses.CreatedCount;
  Hooks := Default(TTyLaunchHooks);
  Hooks.PreLaunchTask := 'missing';
  FController.SetLaunchHooks(Hooks);
  AssertFalse('an unknown hook refuses the run', FController.Run);
  AssertEquals('no runner is created', RunnersBefore,
    FProcesses.CreatedCount);
  AssertTrue('the refusal names the missing task',
    Pos('missing', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.BackgroundPreLaunchHookReleasesOnReadyLineWithZeroExits;
var
  Hooks: TTyLaunchHooks;
  Task: TTyTask;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  FController.AddTask(Task);
  Hooks := Default(TTyLaunchHooks);
  Hooks.PreLaunchTask := 'serve';
  FController.SetLaunchHooks(Hooks);
  AssertTrue('the run starts its background pre-launch hook', FController.Run);
  FProcesses.LastRunner.QueueChunk('server:8080: listening on' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FController.Poll;
  AssertEquals('the ready line starts the launcher with zero exits', 3,
    ProcessesBesideTheWorker);
  AssertEquals('the program is running', Ord(aosRunning),
    Ord(FController.OperationState));
end;

procedure TControllerTests.PreLaunchDiagnosticRoutesToTheSharedOutput;
var
  Hooks: TTyLaunchHooks;
  Task: TTyTask;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  Task := Default(TTyTask);
  Task.Name := 'warm';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Matchers, 1);
  Task.Matchers[0].Name := 'fpc-error';
  Task.Matchers[0].Pattern := 'Error: ';
  FController.AddTask(Task);
  Hooks := Default(TTyLaunchHooks);
  Hooks.PreLaunchTask := 'warm';
  FController.SetLaunchHooks(Hooks);
  AssertTrue('the run starts its pre-launch hook', FController.Run);
  FProcesses.LastRunner.QueueChunk('dev.pas(1,2) Error: boom' + #10);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the hook diagnostic reaches the shared output',
    FOutputSurface.Rows.IndexOf('dev.pas(1,2) Error: boom') >= 0);
  AssertEquals('hook success starts the launcher', 3,
    ProcessesBesideTheWorker);
end;

procedure TControllerTests.PostRunHookRunsAfterCompletion;
var
  Hooks: TTyLaunchHooks;
  Task: TTyTask;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  Task := Default(TTyTask);
  Task.Name := 'notify';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyLaunchHooks);
  Hooks.PostRunTask := 'notify';
  FController.SetLaunchHooks(Hooks);
  AssertTrue('the run starts', FController.Run);
  AssertEquals('only the launcher runs yet', 2, ProcessesBesideTheWorker);
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('the program exit code arrives', 0, FController.LastExitCode);
  AssertEquals('the post hook starts after completion', 3,
    ProcessesBesideTheWorker);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('a clean post hook stays silent',
    Pos('notify', FDialogs.Messages.Text) = 0);
end;

procedure TControllerTests.PostRunHookFailureReportedButResultStands;
var
  Hooks: TTyLaunchHooks;
  Task: TTyTask;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  Task := Default(TTyTask);
  Task.Name := 'notify';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyLaunchHooks);
  Hooks.PostRunTask := 'notify';
  FController.SetLaunchHooks(Hooks);
  AssertTrue('the run starts', FController.Run);
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
  AssertEquals('the program exit code arrives', 0, FController.LastExitCode);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertTrue('the post failure names the hook',
    Pos('notify', FDialogs.Messages.Text) > 0);
  AssertEquals('the recorded run result stands', 0, FController.LastExitCode);
end;

procedure TControllerTests.RunProfileRefusedBusyWhileHookPending;
var
  Hooks: TTyLaunchHooks;
  Profile: TTyLaunchProfile;
  Task: TTyTask;
begin
  AssertTrue('build the hello source', OpenBuiltHello);
  Task := Default(TTyTask);
  Task.Name := 'warm';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyLaunchHooks);
  Hooks.PreLaunchTask := 'warm';
  FController.SetLaunchHooks(Hooks);
  AssertTrue('the run starts its pre-launch hook', FController.Run);
  Profile := Default(TTyLaunchProfile);
  AssertFalse('a profile launch beside a pending hook refuses',
    FController.RunProfile(Profile, nil));
  AssertEquals('no profile runner is created', 2, ProcessesBesideTheWorker);
end;

procedure TControllerTests.ImportedToolsLandInTheListWithEnvironmentCarried;
var
  Document: string;
  Path: string;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="2"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="greet"/></Title>' + LineEnding +
    '    <Filename><Value Value="cmd.exe"/></Filename>' + LineEnding +
    '    <CmdLineParams><Value Value="/c hello"/></CmdLineParams>' + LineEnding +
    '    <WorkingDirectory><Value Value="C:\work"/></WorkingDirectory>' + LineEnding +
    '    <EnvironmentOverrides><Item Value="PATH=C:\bin"/><Item Value="A=B=C"/></EnvironmentOverrides>' + LineEnding +
    '    <ShowConsole><Value Value="True"/></ShowConsole>' + LineEnding +
    '    <HideWindow><Value Value="True"/></HideWindow>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '  <Tool2>' + LineEnding +
    '    <Title><Value Value="bare"/></Title>' + LineEnding +
    '    <Filename><Value Value="bare.exe"/></Filename>' + LineEnding +
    '  </Tool2>' + LineEnding +
    '</CONFIG>' + LineEnding;
  Path := WriteSource('exttools.xml', Document);
  AssertTrue('the compatible document imports',
    FController.ImportExternalTools(Path));
  AssertEquals('both tools land in the list', 2,
    FController.ExternalToolCount);
  AssertEquals('the first keeps its name', 'greet',
    FController.ExternalTools[0].Name);
  AssertEquals('the command maps to the executable', 'cmd.exe',
    FController.ExternalTools[0].Executable);
  AssertEquals('the parameters split', 2,
    Length(FController.ExternalTools[0].Arguments));
  AssertEquals('the working directory maps', 'C:\work',
    FController.ExternalTools[0].WorkingDirectory);
  AssertFalse('a console tool stays owned', FController.ExternalTools[0].Detached);
  AssertEquals('both environment pairs are carried', 2,
    Length(FController.ExternalTools[0].Environment));
  AssertEquals('the pair names its variable', 'PATH',
    FController.ExternalTools[0].Environment[0].Name);
  AssertEquals('the pair keeps its value', 'C:\bin',
    FController.ExternalTools[0].Environment[0].Value);
  AssertEquals('a value keeps its own equals sign', 'B=C',
    FController.ExternalTools[0].Environment[1].Value);
  AssertEquals('the sparse tool keeps its name', 'bare',
    FController.ExternalTools[1].Name);
  AssertEquals('a clean import reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.ImportedToolKeepsItsTitleOnLanding;
var
  Document: string;
  Path: string;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="greet"/></Title>' + LineEnding +
    '    <Filename><Value Value="cmd.exe"/></Filename>' + LineEnding +
    '    <ShowConsole><Value Value="True"/></ShowConsole>' + LineEnding +
    '    <HideWindow><Value Value="True"/></HideWindow>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '</CONFIG>' + LineEnding;
  Path := WriteSource('titled.xml', Document);
  AssertTrue('the titled document imports',
    FController.ImportExternalTools(Path));
  AssertEquals('the titled tool lands', 1,
    FController.ExternalToolCount);
  AssertEquals('the landed tool keeps its name', 'greet',
    FController.ExternalTools[0].Name);
  AssertEquals('the landed tool keeps its title', 'greet',
    FController.ExternalTools[0].Title);
  AssertEquals('a clean import reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.ImportScannerAndMacroReviewsReachTheDialogs;
var
  Document: string;
  Path: string;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="scanned"/></Title>' + LineEnding +
    '    <Filename><Value Value="build.exe"/></Filename>' + LineEnding +
    '    <CmdLineParams><Value Value="--out $(ProjPath)"/></CmdLineParams>' + LineEnding +
    '    <Scanners><Item Value="FPC"/><Item Value="SomethingNew"/></Scanners>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '</CONFIG>' + LineEnding;
  Path := WriteSource('reviewed.xml', Document);
  AssertFalse('a reviewed document stays a suggestion until accepted',
    FController.ImportExternalTools(Path));
  AssertEquals('nothing lands from the refusal', 0,
    FController.ExternalToolCount);
  AssertTrue('the unknown scanner is reported: ' + FDialogs.Messages.Text,
    Pos('SomethingNew', FDialogs.Messages.Text) > 0);
  AssertTrue('the macro reference is reported: ' + FDialogs.Messages.Text,
    Pos('$(ProjPath)', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.ReviewedImportLeavesPriorToolsUntouched;
var
  CleanDocument: string;
  CleanPath: string;
  ReviewedDocument: string;
  ReviewedPath: string;
begin
  CleanDocument := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="kept"/></Title>' + LineEnding +
    '    <Filename><Value Value="kept.exe"/></Filename>' + LineEnding +
    '    <ShowConsole><Value Value="True"/></ShowConsole>' + LineEnding +
    '    <HideWindow><Value Value="True"/></HideWindow>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '</CONFIG>' + LineEnding;
  CleanPath := WriteSource('kept.xml', CleanDocument);
  AssertTrue('the clean document imports',
    FController.ImportExternalTools(CleanPath));
  AssertEquals('the clean tool lands', 1, FController.ExternalToolCount);
  ReviewedDocument := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="scanned"/></Title>' + LineEnding +
    '    <Filename><Value Value="build.exe"/></Filename>' + LineEnding +
    '    <Scanners><Item Value="SomethingNew"/></Scanners>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '</CONFIG>' + LineEnding;
  ReviewedPath := WriteSource('reviewed.xml', ReviewedDocument);
  AssertFalse('a reviewed document stays a suggestion until accepted',
    FController.ImportExternalTools(ReviewedPath));
  AssertEquals('the refused import adds nothing', 1,
    FController.ExternalToolCount);
  AssertEquals('the prior tool keeps its name', 'kept',
    FController.ExternalTools[0].Name);
  AssertTrue('the unknown scanner is reported: ' + FDialogs.Messages.Text,
    Pos('SomethingNew', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.CleanImportAfterReviewRefusalLands;
var
  CleanDocument: string;
  CleanPath: string;
  ReviewedDocument: string;
  ReviewedPath: string;
begin
  ReviewedDocument := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="scanned"/></Title>' + LineEnding +
    '    <Filename><Value Value="build.exe"/></Filename>' + LineEnding +
    '    <Scanners><Item Value="SomethingNew"/></Scanners>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '</CONFIG>' + LineEnding;
  ReviewedPath := WriteSource('reviewed.xml', ReviewedDocument);
  AssertFalse('a reviewed document stays a suggestion until accepted',
    FController.ImportExternalTools(ReviewedPath));
  AssertEquals('nothing lands from the refusal', 0,
    FController.ExternalToolCount);
  CleanDocument := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="scanned"/></Title>' + LineEnding +
    '    <Filename><Value Value="build.exe"/></Filename>' + LineEnding +
    '    <Scanners><Item Value="FPC"/></Scanners>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '</CONFIG>' + LineEnding;
  CleanPath := WriteSource('cleaned.xml', CleanDocument);
  AssertTrue('the cleaned document imports after review',
    FController.ImportExternalTools(CleanPath));
  AssertEquals('the accepted tool lands', 1,
    FController.ExternalToolCount);
  AssertEquals('the accepted tool keeps its name', 'scanned',
    FController.ExternalTools[0].Name);
end;

procedure TControllerTests.MalformedImportRefusesWithZeroTools;
var
  Path: string;
begin
  Path := WriteSource('broken.xml', 'not xml at all <');
  AssertFalse('a malformed document must not import',
    FController.ImportExternalTools(Path));
  AssertEquals('nothing lands from the refusal', 0,
    FController.ExternalToolCount);
  AssertTrue('the refusal is reported', FDialogs.Messages.Count > 0);
end;

procedure TControllerTests.MissingImportFileRefusesNamingThePath;
begin
  AssertFalse('a missing file must not import',
    FController.ImportExternalTools(SourcePath('absent.xml')));
  AssertEquals('nothing lands from the refusal', 0,
    FController.ExternalToolCount);
  AssertTrue('the refusal names the path: ' + FDialogs.Messages.Text,
    Pos(SourcePath('absent.xml'), FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.ImportedToolsPersistAcrossABoundSidecar;
var
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Document: string;
  EditorSurface: TFakeTextSurface;
  EditorSurfaceRef: ITyTextSurface;
  EditorView: TTyEditorView;
  Next: TAppController;
  OutputSurface: TFakeOutputSurface;
  OutputSurfaceRef: ITyOutputSurface;
  OutputChannels: TTyOutputChannels;
  Path: string;
  Processes: TFakeProcessFactory;
  ProcessesRef: ITyProcessFactory;
  Sidecar: string;
  Toolchains: TFakeToolchainSource;
  ToolchainsRef: ITyToolchainSource;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  FController.BindTaskSidecar(Sidecar);
  AssertEquals('a first run starts with no tools', 0,
    FController.ExternalToolCount);
  AssertEquals('a missing sidecar binds silently', 0,
    FDialogs.Messages.Count);
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="2"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="greet"/></Title>' + LineEnding +
    '    <Filename><Value Value="greet.exe"/></Filename>' + LineEnding +
    '    <CmdLineParams><Value Value="--format plain"/></CmdLineParams>' + LineEnding +
    '    <WorkingDirectory><Value Value="C:\work"/></WorkingDirectory>' + LineEnding +
    '    <EnvironmentOverrides><Item Value="PATH=C:\bin"/><Item Value="A=B=C"/></EnvironmentOverrides>' + LineEnding +
    '    <ShowConsole><Value Value="False"/></ShowConsole>' + LineEnding +
    '    <HideWindow><Value Value="True"/></HideWindow>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '  <Tool2>' + LineEnding +
    '    <Title><Value Value="bare"/></Title>' + LineEnding +
    '    <Filename><Value Value="bare.exe"/></Filename>' + LineEnding +
    '    <ShowConsole><Value Value="True"/></ShowConsole>' + LineEnding +
    '    <HideWindow><Value Value="True"/></HideWindow>' + LineEnding +
    '  </Tool2>' + LineEnding +
    '</CONFIG>' + LineEnding;
  Path := WriteSource('exttools.xml', Document);
  AssertTrue('the bound import succeeds',
    FController.ImportExternalTools(Path));
  AssertEquals('both tools land in the list', 2,
    FController.ExternalToolCount);
  AssertTrue('the bound import stays silent', FDialogs.Messages.Count = 0);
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
  OutputChannels := TTyOutputChannels.Create(OutputSurfaceRef);
  Next := TAppController.Create(EditorView, OutputChannels, DialogsRef,
    ToolchainsRef, ProcessesRef, ProductVersionForTests,
    PrimaryConfigPathForTests, FakeWorkerPathForTests);
  try
    Next.BindTaskSidecar(Sidecar);
    AssertEquals('the reopen restores both tools', 2,
      Next.ExternalToolCount);
    AssertEquals('the name survives the reopen', 'greet',
      Next.ExternalTools[0].Name);
    AssertEquals('the executable survives the reopen', 'greet.exe',
      Next.ExternalTools[0].Executable);
    AssertEquals('the arguments survive the reopen', 2,
      Length(Next.ExternalTools[0].Arguments));
    AssertEquals('the working directory survives the reopen', 'C:\work',
      Next.ExternalTools[0].WorkingDirectory);
    AssertEquals('the environment survives the reopen', 2,
      Length(Next.ExternalTools[0].Environment));
    AssertEquals('the pair names its variable', 'PATH',
      Next.ExternalTools[0].Environment[0].Name);
    AssertEquals('the pair keeps its value', 'C:\bin',
      Next.ExternalTools[0].Environment[0].Value);
    AssertEquals('a value keeps its own equals sign', 'B=C',
      Next.ExternalTools[0].Environment[1].Value);
    AssertTrue('the detached flag survives the reopen',
      Next.ExternalTools[0].Detached);
    AssertEquals('the sparse tool survives the reopen', 'bare',
      Next.ExternalTools[1].Name);
    AssertFalse('an owned tool stays owned after the reopen',
      Next.ExternalTools[1].Detached);
    AssertEquals('the reopen reports nothing', 0, Dialogs.Messages.Count);
  finally
    Next.Free;
  end;
end;

function TControllerTests.DeployHookArtifact(out ATarget: TTyDeployTarget;
  out ADeployedFile: string): TTyArtifact;
var
  Destination: string;
  Outputs: array of string;
  SourceFile: string;
begin
  SourceFile := SourcePath('built-app.exe');
  WriteBytes(SourceFile, 'fake artifact bytes');
  Destination := IncludeTrailingPathDelimiter(FTempDir) + 'deploy-target';
  AssertTrue('the hook target directory is made: ' + Destination,
    ForceDirectories(Destination));
  ADeployedFile := IncludeTrailingPathDelimiter(Destination) + 'built-app.exe';
  SetLength(Outputs, 1);
  Outputs[0] := SourceFile;
  Result := NewArtifact('artifact-1', akExecutable, '', '', 'win64',
    SourceFile, Outputs);
  ATarget := Default(TTyDeployTarget);
  ATarget.Name := 'local-copy';
  ATarget.Environment := 'local';
  ATarget.DestinationDirectory := Destination;
  ATarget.Platform := 'win64';
end;

procedure TControllerTests.DeployPreHookSuccessDeploysTheFile;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Provider: IDeployProvider;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'stage';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'stage';
  FController.SetDeployHooks(Hooks);
  Provider := TTyLocalDeployProvider.Create;
  FController.AddDeployProvider(Provider);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy starts its pre-hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertEquals('only the hook runner exists', 1, FProcesses.CreatedCount);
  AssertFalse('the pipeline waits for the hook',
    FileExists(DeployedFile));
  AssertFalse('a second deploy while pending refuses',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertEquals('the refused deploy spawns nothing', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('hook success lands the deployed file: ' + DeployedFile,
    FileExists(DeployedFile));
  AssertTrue('the deploy succeeds', FController.LastDeploySucceeded);
  AssertEquals('the operation names the artifact', 'artifact-1',
    FController.LastDeployOperation.ArtifactId);
end;

procedure TControllerTests.DeployPreHookFailureRefusesWithNothingDeployed;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Provider: IDeployProvider;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'stage';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'stage';
  FController.SetDeployHooks(Hooks);
  Provider := TTyLocalDeployProvider.Create;
  FController.AddDeployProvider(Provider);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy starts its pre-hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertEquals('a failed hook deploys nothing', 1,
    FProcesses.CreatedCount);
  AssertFalse('no file lands from the refusal',
    FileExists(DeployedFile));
  AssertFalse('the failed hook fails the deploy',
    FController.LastDeploySucceeded);
  AssertTrue('the reason names the hook: ' + FController.LastDeployError,
    Pos('stage', FController.LastDeployError) > 0);
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  FOutputView.Flush;
  AssertTrue('the output keeps a trace: ' + FOutputSurface.Rows.Text,
    Pos('Deploy: ' + FController.LastDeployError, FOutputSurface.Rows.Text) > 0);
end;

procedure TControllerTests.BackgroundPreDeployHookReleasesOnReadyLineWithZeroExits;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Provider: IDeployProvider;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  Task.Readiness.Pattern := '([^:]+):(\d+):\s+(.*)';
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'serve';
  FController.SetDeployHooks(Hooks);
  Provider := TTyLocalDeployProvider.Create;
  FController.AddDeployProvider(Provider);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy starts its background pre-hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  FProcesses.LastRunner.QueueChunk('server:8080: listening on' + #10);
  FProcesses.LastRunner.QueueChunk('' + #10);
  FController.Poll;
  AssertTrue('the ready line lands the deployed file: ' + DeployedFile,
    FileExists(DeployedFile));
  AssertTrue('the deploy succeeds', FController.LastDeploySucceeded);
end;

procedure TControllerTests.UnknownPreDeployHookRefusesWithZeroRunners;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Provider: IDeployProvider;
  Target: TTyDeployTarget;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'missing';
  FController.SetDeployHooks(Hooks);
  Provider := TTyLocalDeployProvider.Create;
  FController.AddDeployProvider(Provider);
  FController.SetDeployTarget(Target);
  AssertFalse('an unknown pre hook refuses',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertEquals('no runner is created', 0, FProcesses.CreatedCount);
  AssertTrue('the refusal names the hook: ' + ErrorText,
    Pos('missing', ErrorText) > 0);
  AssertEquals('the reason is kept', ErrorText, FController.LastDeployError);
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  FOutputView.Flush;
  AssertTrue('the output keeps a trace: ' + FOutputSurface.Rows.Text,
    Pos('Deploy: ' + ErrorText, FOutputSurface.Rows.Text) > 0);
end;

procedure TControllerTests.PostDeployHookFailureIsNotedButResultStands;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Provider: IDeployProvider;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'announce';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PostDeployTask := 'announce';
  FController.SetDeployHooks(Hooks);
  Provider := TTyLocalDeployProvider.Create;
  FController.AddDeployProvider(Provider);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy runs its pipeline before the post hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertEquals('only the post hook starts a process', 1,
    FProcesses.CreatedCount);
  AssertEquals('the post hook runs after the copy', 'task-exe',
    FProcesses.LastRunner.Spec.Executable);
  AssertTrue('the pipeline already landed the file: ' + DeployedFile,
    FileExists(DeployedFile));
  AssertTrue('the deploy waits for the post hook',
    not FController.LastDeploySucceeded);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertTrue('the failed post hook keeps the result',
    FController.LastDeploySucceeded);
  AssertTrue('the deployed file still stands: ' + DeployedFile,
    FileExists(DeployedFile));
  AssertTrue('the failure is noted: ' + FController.LastDeployError,
    Pos('announce', FController.LastDeployError) > 0);
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  FOutputView.Flush;
  AssertTrue('the output keeps a trace: ' + FOutputSurface.Rows.Text,
    Pos('Deploy: ' + FController.LastDeployError, FOutputSurface.Rows.Text) > 0);
end;

function TControllerTests.DemoEffectCommand(const ACommandId,
  AParentOpId: string; out AError: string): Boolean;
begin
  AError := '';
  FCommandParentSeen := AParentOpId;
  WriteSource('effect.txt', 'effect-ran:' + AParentOpId);
  Result := True;
end;

function TControllerTests.RefusingEffectCommand(const ACommandId,
  AParentOpId: string; out AError: string): Boolean;
begin
  AError := 'the demo effect refused.';
  Result := False;
end;

procedure TControllerTests.CommandTaskRunsRegisteredCommandWithAncestry;
var
  ErrorText: string;
  FirstParent: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'announce-effect';
  Task.Executable := '';
  Task.Command := 'demo.effect';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FController.RegisterCommandTask('demo.effect', 'Demo effect',
    @DemoEffectCommand);
  AssertTrue('a command task executes its command',
    FController.RunTask('announce-effect', ErrorText));
  AssertEquals('no process spawns for a command task', 0,
    FProcesses.CreatedCount);
  AssertEquals('the command ran with a real effect',
    'effect-ran:' + FCommandParentSeen, ReadSource('effect.txt'));
  AssertTrue('the invocation carries ancestry',
    FCommandParentSeen <> '');
  AssertEquals('the ledger records the command', 'demo.effect',
    FController.LastCommandInvocation.CommandId);
  AssertEquals('the ledger records the ancestry', FCommandParentSeen,
    FController.LastCommandInvocation.ParentId);
  FirstParent := FCommandParentSeen;
  AssertTrue('a second run executes again',
    FController.RunTask('announce-effect', ErrorText));
  AssertTrue('each run mints fresh ancestry',
    (FCommandParentSeen <> '') and (FCommandParentSeen <> FirstParent));
end;

procedure TControllerTests.BuildProjectCommandRunsTheRealBuild;
var
  ErrorText: string;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'ship-it';
  Task.Executable := '';
  Task.Command := 'build.project';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the build.project command is registered by default',
    FController.IsCommandTaskRegistered('build.project'));
  AssertTrue('a command task runs the real build',
    FController.RunTask('ship-it', ErrorText));
  AssertEquals('the real build spawns its compiler', 1,
    FProcesses.CreatedCount);
  AssertEquals('the build is building', Ord(aosBuilding),
    Ord(FController.OperationState));
end;

procedure TControllerTests.CommandCycleThroughPreBuildHookRefusesWithZeroSpawns;
var
  ErrorText: string;
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'A';
  Task.Executable := '';
  Task.Command := 'build.project';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'A';
  FController.SetBuildHooks(Hooks);
  AssertFalse('a hook-closed command loop must not run',
    FController.RunTask('A', ErrorText));
  AssertTrue('the refusal names the cycle; ' + ErrorText,
    Pos('cycle', ErrorText) > 0);
  AssertTrue('the refusal names the looping task; ' + ErrorText,
    Pos('A', ErrorText) > 0);
  AssertEquals('nothing spawns for a command cycle', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.UnknownCommandTaskRefusesNamingTheCommand;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'stray';
  Task.Executable := '';
  Task.Command := 'missing.cmd';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertFalse('an unregistered command must not run',
    FController.RunTask('stray', ErrorText));
  AssertTrue('the refusal names the command; ' + ErrorText,
    Pos('missing.cmd', ErrorText) > 0);
  AssertEquals('nothing spawns for an unknown command', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.PlanExecutesDependenciesFirstInOrder;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  AssertEquals('only the first node spawns', 1, FProcesses.CreatedCount);
  AssertEquals('the dependency runs first', 'compile-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the second node spawns next', 2, FProcesses.CreatedCount);
  AssertEquals('the middle runs second', 'middle-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the target spawns last', 3, FProcesses.CreatedCount);
  AssertEquals('the target runs last', 'ship-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the plan runs three nodes', 3, FController.TaskRunCount);
  AssertEquals('nothing further spawns', 3, FProcesses.CreatedCount);
  AssertEquals('a green plan reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.PlanFailFastNamesNodeSkipsTheRest;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the middle spawns', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertEquals('nothing spawns after the failure', 2,
    FProcesses.CreatedCount);
  AssertEquals('only two nodes ran', 2, FController.TaskRunCount);
  AssertTrue('the summary names the node: ' + FDialogs.Messages.Text,
    Pos('middle', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the exit: ' + FDialogs.Messages.Text,
    Pos('3', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped target: ' +
    FDialogs.Messages.Text,
    Pos('ship', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.FailingPlanRunsItsAlwaysRunCleanup;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'notify';
  Task.Executable := 'notify-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AlwaysRun := True;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('notify', ErrorText));
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertEquals('the cleanup spawns next', 2, FProcesses.CreatedCount);
  AssertEquals('the cleanup runs second', 'notify-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('nothing spawns after the cleanup', 2,
    FProcesses.CreatedCount);
  AssertEquals('both nodes ran', 2, FController.TaskRunCount);
  AssertTrue('the summary still names the failed node: ' +
    FDialogs.Messages.Text,
    Pos('compile', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary still names the exit: ' + FDialogs.Messages.Text,
    Pos('3', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.FailingPlanSkipsNormalNodesButRunsCleanup;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'notify';
  Task.Executable := 'notify-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AlwaysRun := True;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('notify', ErrorText));
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertEquals('the cleanup spawns while the middle never does', 2,
    FProcesses.CreatedCount);
  AssertEquals('the cleanup runs second', 'notify-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('only two nodes ran', 2, FController.TaskRunCount);
  AssertTrue('the summary names the failed node: ' + FDialogs.Messages.Text,
    Pos('compile', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped middle: ' +
    FDialogs.Messages.Text,
    Pos('middle', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.GreenPlanWithCleanupReportsNothing;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'notify';
  Task.Executable := 'notify-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AlwaysRun := True;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('notify', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the cleanup spawns next', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the plan runs two nodes', 2, FController.TaskRunCount);
  AssertEquals('a green plan reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.FailingPlanRunsItsIndependentBranch;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'side';
  Task.Executable := 'side-exe';
  Task.WorkingDirectory := FTempDir;
  Task.ContinueIndependent := True;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'middle';
  Task.DependsOn[1] := 'side';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertEquals('the branch spawns while the dependent never does', 2,
    FProcesses.CreatedCount);
  AssertEquals('the branch runs second', 'side-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('only two nodes ran', 2, FController.TaskRunCount);
  AssertTrue('the summary names the failed node: ' + FDialogs.Messages.Text,
    Pos('compile', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the exit: ' + FDialogs.Messages.Text,
    Pos('3', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped dependent: ' +
    FDialogs.Messages.Text,
    Pos('middle', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped entry: ' +
    FDialogs.Messages.Text,
    Pos('ship', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.FailingPlanSkipsFlaggedDependents;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  Task.ContinueIndependent := True;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertEquals('no branch spawns after the failure', 1,
    FProcesses.CreatedCount);
  AssertEquals('only the failed node ran', 1, FController.TaskRunCount);
  AssertTrue('the summary names the failed node: ' + FDialogs.Messages.Text,
    Pos('compile', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the exit: ' + FDialogs.Messages.Text,
    Pos('3', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped dependent: ' +
    FDialogs.Messages.Text,
    Pos('middle', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped entry: ' +
    FDialogs.Messages.Text,
    Pos('ship', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.GreenPlanWithIndependentReportsNothing;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'side';
  Task.Executable := 'side-exe';
  Task.WorkingDirectory := FTempDir;
  Task.ContinueIndependent := True;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('side', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the branch spawns next', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the plan runs two nodes', 2, FController.TaskRunCount);
  AssertEquals('a green plan reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.PlanStopAbandonsLaterNodesAsCancelled;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the middle runs', 2, FProcesses.CreatedCount);
  AssertTrue('the running plan stops', FController.Stop);
  FController.Poll;
  AssertEquals('nothing spawns after the stop', 2,
    FProcesses.CreatedCount);
  AssertTrue('the summary names the cancellation: ' +
    FDialogs.Messages.Text,
    Pos('cancelled', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the plan: ' + FDialogs.Messages.Text,
    Pos('ship', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.PlanLaterLaunchFailureNamesTheNode;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the middle spawns', 2, FProcesses.CreatedCount);
  FProcesses.FailEveryStart('the launcher is gone');
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the earlier nodes stand', 2, FController.TaskRunCount);
  AssertTrue('the refusal names the node: ' + FDialogs.Messages.Text,
    Pos('ship', FDialogs.Messages.Text) > 0);
  AssertTrue('the refusal names the launch failure: ' +
    FDialogs.Messages.Text,
    Pos('the launcher is gone', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.PlanCommandFailureFailsThePlanNamingTheNode;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'announce';
  Task.Executable := '';
  Task.Command := 'demo.effect';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'announce';
  FController.AddTask(Task);
  FController.RegisterCommandTask('demo.effect', 'Demo effect',
    @RefusingEffectCommand);
  AssertFalse('a refused command node fails the plan',
    FController.RunTask('ship', ErrorText));
  AssertTrue('the refusal names the cause; ' + ErrorText,
    Pos('the demo effect refused.', ErrorText) > 0);
  AssertEquals('the target never spawns', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.PlanExecutesCommandNodeInlineAtItsPosition;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'announce';
  Task.Executable := '';
  Task.Command := 'demo.effect';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'announce';
  FController.AddTask(Task);
  FController.RegisterCommandTask('demo.effect', 'Demo effect',
    @DemoEffectCommand);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  AssertTrue('the command node executes inline',
    FileExists(SourcePath('effect.txt')));
  AssertEquals('only the process target spawns', 1,
    FProcesses.CreatedCount);
  AssertEquals('the target runs after its command dep', 'ship-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('a command node is no task run', 1, FController.TaskRunCount);
  AssertEquals('nothing further spawns', 1, FProcesses.CreatedCount);
  AssertEquals('a green mixed plan reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.OverlappingRunTaskRefusesNamingTheRunningPlan;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'other';
  Task.Executable := 'other-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'mode';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[0].Prompt := 'Other mode';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  AssertTrue('the first plan starts', FController.RunTask('ship',
    ErrorText));
  AssertEquals('the first node spawns', 1, FProcesses.CreatedCount);
  AssertFalse('an overlapping plan refuses',
    FController.RunTask('other', ErrorText));
  AssertTrue('the refusal names the running plan; ' + ErrorText,
    Pos('ship', ErrorText) > 0);
  AssertEquals('the overlap spawns nothing', 1, FProcesses.CreatedCount);
  AssertEquals('the overlap prompts nothing', 0, FDialogs.InputPrompts);
  AssertTrue('the refusal is reported',
    Pos('ship', FDialogs.Messages.Text) > 0);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the first plan still completes', 2,
    FProcesses.CreatedCount);
  AssertEquals('a completed first plan reports nothing more', 1,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.OverlappingRefusalMatchesTheRerunShape;
var
  OverlapError: string;
  RerunError: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', OverlapError));
  AssertFalse('an overlapping plan refuses',
    FController.RunTask('compile', OverlapError));
  AssertFalse('a rerun during the same plan refuses',
    FController.RerunTask('compile', RerunError));
  AssertEquals('the overlap reuses the rerun shape', RerunError,
    OverlapError);
  AssertEquals('the shared shape names the plan',
    'A task plan is already running: ship.', OverlapError);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ResourceConflictRefusesBeforeFirstSpawn;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DeclaredResources, 1);
  Task.DeclaredResources[0] := 'port:8080';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  SetLength(Task.DeclaredResources, 1);
  Task.DeclaredResources[0] := 'port:8080';
  FController.AddTask(Task);
  AssertFalse('a conflicting plan refuses',
    FController.RunTask('ship', ErrorText));
  AssertTrue('the refusal names the resource; ' + ErrorText,
    Pos('port:8080', ErrorText) > 0);
  AssertTrue('the refusal names the first task; ' + ErrorText,
    Pos('compile', ErrorText) > 0);
  AssertTrue('the refusal names the second task; ' + ErrorText,
    Pos('ship', ErrorText) > 0);
  AssertEquals('the conflict spawns nothing', 0, FProcesses.CreatedCount);
  AssertTrue('the refusal is reported',
    Pos('port:8080', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.UnsupportedTaskRefusesBeforeFirstSpawn;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ghost';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertFalse('an unsupported plan refuses',
    FController.RunTask('ghost', ErrorText));
  AssertTrue('the refusal names the task; ' + ErrorText,
    Pos('ghost', ErrorText) > 0);
  AssertTrue('the refusal names the cause; ' + ErrorText,
    Pos('unsupported', ErrorText) > 0);
  AssertEquals('the unsupported plan spawns nothing', 0,
    FProcesses.CreatedCount);
  AssertTrue('the refusal is reported',
    Pos('ghost', FDialogs.Messages.Text) > 0);
end;

procedure TControllerTests.WorkspaceRootStoredAtBindTimeIsExact;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Sidecar: string;
  Task: TTyTask;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  FController.BindTaskSidecar(Sidecar);
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '${workspaceFolder}';
  FController.AddTask(Task);
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('ctx', Preview, ErrorText));
  AssertEquals('the stored root is the sidecar directory',
    IncludeTrailingPathDelimiter(FTempDir) + '.tyfpcode',
    Preview.WorkingDirectory);
  AssertEquals('the preview spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.UnboundWorkspaceFolderExpandsEmpty;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '[${workspaceFolder}]';
  FController.AddTask(Task);
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('ctx', Preview, ErrorText));
  AssertEquals('no bound sidecar means no folder', '[]',
    Preview.WorkingDirectory);
end;

procedure TControllerTests.RebindingMovesTheWorkspaceRoot;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  FController.BindTaskSidecar(
    SourcePath('.tyfpcode' + PathDelim + 'tasks.json'));
  FController.BindTaskSidecar(SourcePath('other' + PathDelim + 'deep' +
    PathDelim + 'tasks.json'));
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '${workspaceFolder}';
  FController.AddTask(Task);
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('ctx', Preview, ErrorText));
  AssertEquals('the root follows the latest bind',
    IncludeTrailingPathDelimiter(FTempDir) + 'other' + PathDelim + 'deep',
    Preview.WorkingDirectory);
end;

procedure TControllerTests.PlanCompletionRecordsPerNodeLastResults;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('one entry per node', 3, FController.HistoryCount);
  AssertTrue('the dependency result is found',
    FController.LastTaskResultFor('compile', Entry));
  AssertEquals('the dependency exit is kept', 0, Entry.ExitCode);
  AssertEquals('the dependency outcome is kept', Ord(ttoCompleted),
    Ord(Entry.Outcome));
  AssertEquals('the entry carries the plan', 3, Length(Entry.PlanNames));
  AssertEquals('the plan runs dependencies first', 'compile',
    Entry.PlanNames[0]);
  AssertTrue('the entry carries a start time', Entry.StartedAt > 0);
  AssertTrue('the entry carries ordered times',
    Entry.FinishedAt >= Entry.StartedAt);
  AssertTrue('the target result is found',
    FController.LastTaskResultFor('ship', Entry));
  AssertEquals('a green plan reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.FailedPlanRecordsFailedOutcomeSkippingTheRest;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertEquals('only executed nodes record', 2, FController.HistoryCount);
  AssertTrue('the failed result is found',
    FController.LastTaskResultFor('middle', Entry));
  AssertEquals('the failed exit is kept', 3, Entry.ExitCode);
  AssertEquals('the failed outcome is kept', Ord(ttoFailed),
    Ord(Entry.Outcome));
  AssertFalse('a skipped node records nothing',
    FController.LastTaskResultFor('ship', Entry));
end;

procedure TControllerTests.StoppedPlanRecordsCancelledOutcome;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the running plan stops', FController.Stop);
  FController.Poll;
  AssertTrue('the stopped result is found',
    FController.LastTaskResultFor('middle', Entry));
  AssertEquals('the stopped outcome is kept', Ord(ttoCancelled),
    Ord(Entry.Outcome));
  AssertFalse('a cancelled-behind node records nothing',
    FController.LastTaskResultFor('ship', Entry));
end;

procedure TControllerTests.SecretNeverReachesHistory;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Seen: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'DEPLOY_TOKEN';
  Task.Environment[0].Value := 'token-secret-77';
  Task.Environment[0].Secret := True;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('deploy', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('one entry lands', 1, FController.HistoryCount);
  Entry := FController.HistoryEntry[0];
  Seen := Entry.TaskName + Entry.PlanNames[0] + IntToStr(Entry.ExitCode);
  AssertTrue('the secret value reaches no recorded field',
    Pos('token-secret-77', Seen) = 0);
end;

procedure TControllerTests.RefusedNodeRecordsRefusedWithZeroTimes;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FProcesses.FailEveryStart('the launcher is gone');
  AssertFalse('a refused start fails the run',
    FController.RunTask('build', ErrorText));
  FProcesses.FailEveryStart('');
  AssertEquals('the refusal records', 1, FController.HistoryCount);
  AssertTrue('the refused result is found',
    FController.LastTaskResultFor('build', Entry));
  AssertEquals('the refused outcome is kept', Ord(ttoRefused),
    Ord(Entry.Outcome));
  AssertEquals('a refused node never started', 0, Entry.StartedAt);
  AssertEquals('a refused node never finished', 0, Entry.FinishedAt);
end;

procedure TControllerTests.RerunRefusesWithoutRecordedRun;
var
  ErrorText: string;
begin
  AssertFalse('a rerun without a record refuses',
    FController.RerunTask('never', ErrorText));
  AssertTrue('the refusal names the task; ' + ErrorText,
    Pos('never', ErrorText) > 0);
  AssertEquals('nothing spawns for an unrecorded rerun', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RerunRefusesWhilePlanActive;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  AssertFalse('a rerun during an active plan refuses',
    FController.RerunTask('compile', ErrorText));
  AssertTrue('the refusal names the active plan; ' + ErrorText,
    Pos('ship', ErrorText) > 0);
  AssertEquals('the active plan keeps its single spawn', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.RerunReexecutesResolvedPlan;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the recorded plan reruns',
    FController.RerunTask('ship', ErrorText));
  AssertEquals('the rerun spawns its first node', 4,
    FProcesses.CreatedCount);
  AssertEquals('the rerun starts dependencies first', 'compile-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('both executions record', 6, FController.HistoryCount);
  AssertEquals('a green rerun reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.RerunRefusesWhenDefinitionDrifted;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'changed-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  AssertTrue('the redefine lands', FController.RedefineTask(Task));
  AssertFalse('the drifted rerun refuses',
    FController.RerunTask('ship', ErrorText));
  AssertTrue('the refusal names the drifted plan: ' + ErrorText,
    Pos('ship', ErrorText) > 0);
  AssertEquals('the drifted rerun spawns nothing', 3,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RerunRefusesWhenDependencyEdgesDrifted;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts', FController.RunTask('ship', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  AssertTrue('the redefine lands', FController.RedefineTask(Task));
  AssertFalse('the edge-drifted rerun refuses',
    FController.RerunTask('ship', ErrorText));
  AssertTrue('the refusal names the drifted plan: ' + ErrorText,
    Pos('ship', ErrorText) > 0);
  AssertEquals('the edge-drifted rerun spawns nothing', 3,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RunDefaultTaskInGroupExecutesSingleDefault;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  Task.DefaultInGroup := True;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'other';
  Task.Executable := 'other-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  FController.AddTask(Task);
  AssertTrue('the group default starts',
    FController.RunDefaultTaskInGroup('build', ErrorText));
  AssertEquals('the default plan spawns its node', 1,
    FProcesses.CreatedCount);
  AssertEquals('the default node runs first', 'compile-exe',
    FProcesses.LastRunner.Spec.Executable);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('a green group default reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.RunDefaultTaskInGroupRefusesEmptyNamingGroup;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'other';
  Task.Executable := 'other-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'other-group';
  FController.AddTask(Task);
  AssertFalse('a group without a default refuses',
    FController.RunDefaultTaskInGroup('build', ErrorText));
  AssertTrue('the refusal names the group: ' + ErrorText,
    Pos('build', ErrorText) > 0);
  AssertEquals('the empty group spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RunDefaultTaskInGroupRefusesConflictNamingBoth;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'alpha-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  Task.DefaultInGroup := True;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'beta';
  Task.Executable := 'beta-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  Task.DefaultInGroup := True;
  FController.AddTask(Task);
  AssertFalse('a twice-claimed group refuses',
    FController.RunDefaultTaskInGroup('build', ErrorText));
  AssertTrue('the refusal names the group: ' + ErrorText,
    Pos('build', ErrorText) > 0);
  AssertTrue('the refusal names the first claimant: ' + ErrorText,
    Pos('alpha', ErrorText) > 0);
  AssertTrue('the refusal names the second claimant: ' + ErrorText,
    Pos('beta', ErrorText) > 0);
  AssertEquals('the conflict spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.GroupMembersListInDeclarationOrder;
var
  Members: TTyTaskArray;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'link';
  Task.Executable := 'link-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  Task.DefaultInGroup := True;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'spec';
  Task.Executable := 'spec-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'test';
  FController.AddTask(Task);
  Members := FController.TasksInGroup('build');
  AssertEquals('the named group lists its two members', 2,
    Length(Members));
  AssertEquals('members keep declaration order', 'compile',
    Members[0].Name);
  AssertEquals('members keep declaration order', 'link',
    Members[1].Name);
  AssertTrue('the default flag survives the query',
    Members[1].DefaultInGroup);
  AssertEquals('a group query spawns nothing', 0,
    FProcesses.CreatedCount);
  AssertEquals('a group query reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.UnknownGroupListsNothing;
var
  Members: TTyTaskArray;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'plain';
  Task.Executable := 'plain-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Members := FController.TasksInGroup('ghost-group');
  AssertEquals('an unknown group lists nothing', 0, Length(Members));
  Members := FController.TasksInGroup('');
  AssertEquals('an empty group name lists nothing', 0, Length(Members));
  AssertEquals('an unknown group query spawns nothing', 0,
    FProcesses.CreatedCount);
  AssertEquals('an unknown group query reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.DeclaredGroupsListFirstSeenSkippingEmpties;
var
  Counts: TTyTaskCountArray;
  Groups: TTyTaskNameArray;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'plain';
  Task.Executable := 'plain-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'link';
  Task.Executable := 'link-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'build';
  Task.DefaultInGroup := True;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'spec';
  Task.Executable := 'spec-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Group := 'test';
  FController.AddTask(Task);
  FController.DeclaredTaskGroups(Groups, Counts);
  AssertEquals('two declared groups skip the empty one', 2,
    Length(Groups));
  AssertEquals('groups keep first-seen order', 'build', Groups[0]);
  AssertEquals('groups keep first-seen order', 'test', Groups[1]);
  AssertEquals('two groups carry two counts', 2, Length(Counts));
  AssertEquals('the build group counts its members', 2, Counts[0]);
  AssertEquals('the test group counts its members', 1, Counts[1]);
  AssertEquals('a groups query spawns nothing', 0,
    FProcesses.CreatedCount);
  AssertEquals('a groups query reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.AttachedUserToolRunsWithHistoryAndZeroDialogs;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'linter';
  Tool.Origin := ttoUser;
  Tool.Executable := 'linter-exe';
  Tool.WorkingDirectory := FTempDir;
  FController.AddExternalTool(Tool);
  AssertTrue('the attached tool starts: ' + ErrorText,
    FController.RunExternalTool('linter', ErrorText));
  AssertEquals('the tool run spawns', 1, FProcesses.CreatedCount);
  AssertEquals('a user tool prompts nothing', 0, FDialogs.TrustPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the tool run lands history',
    FController.LastTaskResultFor('linter', Entry));
  AssertEquals('the tool exit is kept', 0, Entry.ExitCode);
  AssertEquals('a tool run reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.AttachedSharedToolPromptsTrustBeforeSpawning;
var
  ErrorText: string;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'shared-linter';
  Tool.Origin := ttoWorkspace;
  Tool.Executable := 'linter-exe';
  Tool.WorkingDirectory := FTempDir;
  FController.AddExternalTool(Tool);
  FDialogs.AllowTaskTrust('shared-linter');
  AssertTrue('the trusted tool starts: ' + ErrorText,
    FController.RunExternalTool('shared-linter', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  AssertTrue('the prompt names the executable',
    Pos('linter-exe', FDialogs.TrustLedger.Text) > 0);
  AssertEquals('the allowed tool spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.UnknownToolRefusesNamingItWithZeroSpawns;
var
  ErrorText: string;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'linter';
  Tool.Executable := 'linter-exe';
  Tool.WorkingDirectory := FTempDir;
  FController.AddExternalTool(Tool);
  AssertFalse('an unknown tool refuses',
    FController.RunExternalTool('ghost-tool', ErrorText));
  AssertTrue('the refusal names the tool: ' + ErrorText,
    Pos('ghost-tool', ErrorText) > 0);
  AssertEquals('an unknown tool spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.ToolRunWhilePlanActiveRefusesNamingPlan;
var
  ErrorText: string;
  Task: TTyTask;
  Tool: TTyExternalTool;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Tool := Default(TTyExternalTool);
  Tool.Name := 'linter';
  Tool.Executable := 'linter-exe';
  Tool.WorkingDirectory := FTempDir;
  FController.AddExternalTool(Tool);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  AssertFalse('a tool beside an active plan must not start',
    FController.RunExternalTool('linter', ErrorText));
  AssertTrue('the refusal names the running plan: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing more', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.DetachedToolRefusesWithDisclaimerAndZeroSpawns;
var
  ErrorText: string;
  Tool: TTyExternalTool;
begin
  Tool := Default(TTyExternalTool);
  Tool.Name := 'viewer';
  Tool.Executable := 'viewer-exe';
  Tool.WorkingDirectory := FTempDir;
  Tool.Detached := True;
  FController.AddExternalTool(Tool);
  AssertFalse('a detached tool refuses',
    FController.RunExternalTool('viewer', ErrorText));
  AssertTrue('the refusal carries the disclaimer: ' + ErrorText,
    Pos('detached', ErrorText) > 0);
  AssertEquals('a detached tool spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.CrashLedgerSeededWithLivePidReportsByNameAndClears;
var
  Entries: TTyTaskCrashEntries;
  Ledger: TTyTaskCrashLedger;
  LedgerPath: string;
  Sidecar: string;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[]}');
  LedgerPath := TaskCrashLedgerPath(Sidecar);
  Ledger := TTyTaskCrashLedger.Create(LedgerPath);
  try
    Ledger.NoteRunning('survivor', GetProcessID);
  finally
    Ledger.Free;
  end;
  FController.BindTaskSidecar(Sidecar);
  AssertTrue('the seeded ledger reports its survivor: ' +
    FDialogs.Messages.Text,
    Pos('survivor', FDialogs.Messages.Text) > 0);
  AssertTrue('the report names the crash: ' + FDialogs.Messages.Text,
    Pos('crash', FDialogs.Messages.Text) > 0);
  Ledger := TTyTaskCrashLedger.Create(LedgerPath);
  try
    AssertFalse('the reported ledger loads clean',
      Ledger.LoadUnclean(Entries));
  finally
    Ledger.Free;
  end;
  AssertEquals('a reported ledger binds no plan', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.CrashLedgerAllDeadPrunesSilently;
var
  Entries: TTyTaskCrashEntries;
  Ledger: TTyTaskCrashLedger;
  LedgerPath: string;
  Sidecar: string;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[]}');
  LedgerPath := TaskCrashLedgerPath(Sidecar);
  Ledger := TTyTaskCrashLedger.Create(LedgerPath);
  try
    Ledger.NoteRunning('ghost', 1);
  finally
    Ledger.Free;
  end;
  FController.BindTaskSidecar(Sidecar);
  AssertEquals('a fully dead ledger reports nothing', 0,
    FDialogs.Messages.Count);
  Ledger := TTyTaskCrashLedger.Create(LedgerPath);
  try
    AssertFalse('a pruned ledger loads clean',
      Ledger.LoadUnclean(Entries));
  finally
    Ledger.Free;
  end;
end;

procedure TControllerTests.CrashLedgerMissingBindsSilently;
var
  Sidecar: string;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[]}');
  FController.BindTaskSidecar(Sidecar);
  AssertEquals('a missing ledger reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.CrashPlanStartNotesAndPlanEndForgets;
var
  Entries: TTyTaskCrashEntries;
  ErrorText: string;
  Ledger: TTyTaskCrashLedger;
  LedgerPath: string;
  Sidecar: string;
  Task: TTyTask;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[]}');
  FController.BindTaskSidecar(Sidecar);
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  LedgerPath := TaskCrashLedgerPath(Sidecar);
  Ledger := TTyTaskCrashLedger.Create(LedgerPath);
  try
    AssertTrue('a started plan notes its pid',
      Ledger.LoadUnclean(Entries));
    AssertEquals('one plan is noted', 1, Length(Entries));
    AssertEquals('the noted plan keeps its name', 'morning',
      Entries[0].Name);
  finally
    Ledger.Free;
  end;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  Ledger := TTyTaskCrashLedger.Create(LedgerPath);
  try
    AssertFalse('a finished plan forgets its pid',
      Ledger.LoadUnclean(Entries));
  finally
    Ledger.Free;
  end;
end;

procedure TControllerTests.TimedOutNodeSummaryNamesTheReadinessCause;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'serve-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  Task.Readiness.Pattern := 'ready on ([0-9]+)';
  Task.Readiness.TimeoutMs := 100;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'serve';
  FController.AddTask(Task);
  AssertTrue('the degraded plan latches: ' + ErrorText,
    FController.RunDegradedTaskForTest('serve', 'timeout', ErrorText));
  AssertTrue('the summary names the degraded node: ' +
    FDialogs.Messages.Text,
    Pos('serve', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the readout: ' +
    FDialogs.Messages.Text,
    Pos('exit 0', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the readiness cause: ' +
    FDialogs.Messages.Text,
    Pos('(ready timeout)', FDialogs.Messages.Text) > 0);
  AssertEquals('a latched plan spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.LatchedCleanupTailKeepsTheReadinessCause;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'serve-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  Task.Readiness.Pattern := 'ready on ([0-9]+)';
  Task.Readiness.TimeoutMs := 100;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'cleanup';
  Task.Executable := 'notify-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AlwaysRun := True;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'serve';
  FController.AddTask(Task);
  AssertTrue('the degraded plan latches: ' + ErrorText,
    FController.RunDegradedTaskForTest('cleanup', 'timeout', ErrorText));
  AssertTrue('the tail still names the latched fail name: ' +
    FDialogs.Messages.Text,
    Pos('cleanup', FDialogs.Messages.Text) > 0);
  AssertTrue('the tail keeps the readiness cause: ' +
    FDialogs.Messages.Text,
    Pos('(ready timeout)', FDialogs.Messages.Text) > 0);
  AssertEquals('a latched plan spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.LatchSkipsAnEmptyReadinessCause;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'serve';
  Task.Executable := 'serve-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Background := True;
  FController.AddTask(Task);
  AssertFalse('an empty cause latches nothing',
    FController.RunDegradedTaskForTest('serve', '', ErrorText));
  AssertTrue('the empty cause names the plan: ' + ErrorText,
    Pos('serve', ErrorText) > 0);
  AssertEquals('an empty cause starts no latch', '',
    FController.FailureLatchForTest);
end;

procedure TControllerTests.PlainFailureSummaryCarriesNoReadinessCause;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('middle', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the middle spawns', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertTrue('the summary names the degraded node: ' +
    FDialogs.Messages.Text,
    Pos('middle', FDialogs.Messages.Text) > 0);
  AssertEquals('a plain failure names no readiness cause', 0,
    Pos('ready', FDialogs.Messages.Text));
end;

procedure TControllerTests.DisjointPairSpawnsTogetherWithZeroExits;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'alpha-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'beta';
  Task.Executable := 'beta-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'alpha';
  Task.DependsOn[1] := 'beta';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  FController.Poll;
  AssertEquals('both disjoint siblings spawn together', 2,
    FProcesses.CreatedCount);
  AssertEquals('the first sibling keeps plan order', 'alpha-exe',
    FProcesses.RunnerAt(0).Spec.Executable);
  AssertEquals('the second sibling keeps plan order', 'beta-exe',
    FProcesses.RunnerAt(1).Spec.Executable);
end;

procedure TControllerTests.ParallelPairCompletesWithTwoHistoryEntries;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'alpha-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'beta';
  Task.Executable := 'beta-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'alpha';
  Task.DependsOn[1] := 'beta';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  FController.Poll;
  FProcesses.RunnerAt(0).QueueExit(0);
  FController.Poll;
  AssertEquals('the dependent waits for both siblings', 2,
    FProcesses.CreatedCount);
  FProcesses.RunnerAt(1).QueueExit(0);
  FController.Poll;
  AssertEquals('the dependent spawns after the join', 3,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('all three nodes ran', 3, FController.TaskRunCount);
  AssertTrue('the first sibling lands history',
    FController.LastTaskResultFor('alpha', Entry));
  AssertEquals('the first sibling exit is kept', 0, Entry.ExitCode);
  AssertTrue('the second sibling lands history',
    FController.LastTaskResultFor('beta', Entry));
  AssertEquals('the second sibling exit is kept', 0, Entry.ExitCode);
  AssertTrue('the dependent lands history',
    FController.LastTaskResultFor('ship', Entry));
end;

procedure TControllerTests.ParallelPairExitingOnOneTickJoins;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'alpha-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'beta';
  Task.Executable := 'beta-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'alpha';
  Task.DependsOn[1] := 'beta';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  AssertEquals('both siblings spawn together', 2, FProcesses.CreatedCount);
  FProcesses.RunnerAt(0).QueueExit(0);
  FProcesses.RunnerAt(1).QueueExit(0);
  FController.Poll;
  FController.Poll;
  AssertEquals('siblings exiting on one tick still join', 3,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the dependent lands history',
    FController.LastTaskResultFor('ship', Entry));
  AssertTrue('the plan is over: ' + ErrorText,
    FController.RunTask('alpha', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.FailingSiblingStopsTheOtherAndSummarizes;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'alpha';
  Task.Executable := 'alpha-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'beta';
  Task.Executable := 'beta-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'alpha';
  Task.DependsOn[1] := 'beta';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  FController.Poll;
  FProcesses.RunnerAt(0).QueueExit(3);
  FController.Poll;
  AssertEquals('the failing sibling stops the other', 1,
    FProcesses.RunnerAt(1).StopRequests);
  AssertTrue('the summary names the failed node: ' +
    FDialogs.Messages.Text,
    Pos('alpha', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the exit: ' + FDialogs.Messages.Text,
    Pos('3', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped target: ' +
    FDialogs.Messages.Text,
    Pos('ship', FDialogs.Messages.Text) > 0);
  FProcesses.RunnerAt(1).QueueExit(0);
  FController.Poll;
  AssertTrue('the stopped sibling lands history',
    FController.LastTaskResultFor('beta', Entry));
  AssertEquals('the stopped sibling records cancelled',
    Ord(ttoCancelled), Ord(Entry.Outcome));
end;

procedure TControllerTests.EdgedChainStaysSequential;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'compile-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'middle';
  Task.Executable := 'middle-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'middle';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  FController.Poll;
  AssertEquals('only the head spawns first', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the middle spawns second', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the ship spawns last', 3, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('all three nodes ran', 3, FController.TaskRunCount);
end;

procedure TControllerTests.ForkBranchesSpawnTogetherAfterRoot;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'base';
  Task.Executable := 'base-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'left';
  Task.Executable := 'left-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'base';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'right';
  Task.Executable := 'right-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'base';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'left';
  Task.DependsOn[1] := 'right';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  FController.Poll;
  AssertEquals('only the root spawns first', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('both branches spawn together', 3,
    FProcesses.CreatedCount);
  AssertEquals('the first branch keeps plan order', 'left-exe',
    FProcesses.RunnerAt(1).Spec.Executable);
  AssertEquals('the second branch keeps plan order', 'right-exe',
    FProcesses.RunnerAt(2).Spec.Executable);
  FProcesses.RunnerAt(1).QueueExit(0);
  FController.Poll;
  AssertEquals('the join waits for both branches', 3,
    FProcesses.CreatedCount);
  FProcesses.RunnerAt(2).QueueExit(0);
  FController.Poll;
  AssertEquals('the join spawns after both branches', 4,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('all four nodes ran', 4, FController.TaskRunCount);
  AssertTrue('the root lands history',
    FController.LastTaskResultFor('base', Entry));
  AssertEquals('the root exit is kept', 0, Entry.ExitCode);
  AssertTrue('the first branch lands history',
    FController.LastTaskResultFor('left', Entry));
  AssertEquals('the first branch exit is kept', 0, Entry.ExitCode);
  AssertTrue('the second branch lands history',
    FController.LastTaskResultFor('right', Entry));
  AssertEquals('the second branch exit is kept', 0, Entry.ExitCode);
  AssertTrue('the join lands history',
    FController.LastTaskResultFor('ship', Entry));
end;

procedure TControllerTests.ForkFailingBranchStopsSiblingAndSummarizes;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'base';
  Task.Executable := 'base-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'left';
  Task.Executable := 'left-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'base';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'right';
  Task.Executable := 'right-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'base';
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'ship-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'left';
  Task.DependsOn[1] := 'right';
  FController.AddTask(Task);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('both branches spawn together', 3,
    FProcesses.CreatedCount);
  FProcesses.RunnerAt(1).QueueExit(5);
  FController.Poll;
  AssertEquals('the failing branch stops the other', 1,
    FProcesses.RunnerAt(2).StopRequests);
  AssertTrue('the summary names the failed branch: ' +
    FDialogs.Messages.Text,
    Pos('left', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the exit: ' + FDialogs.Messages.Text,
    Pos('5', FDialogs.Messages.Text) > 0);
  AssertTrue('the summary names the skipped join: ' +
    FDialogs.Messages.Text,
    Pos('ship', FDialogs.Messages.Text) > 0);
  FProcesses.RunnerAt(2).QueueExit(0);
  FController.Poll;
  AssertEquals('the join never spawns', 3, FProcesses.CreatedCount);
  AssertTrue('the stopped sibling lands history',
    FController.LastTaskResultFor('right', Entry));
  AssertEquals('the stopped sibling records cancelled',
    Ord(ttoCancelled), Ord(Entry.Outcome));
end;

procedure TControllerTests.PreBuildHookSuccessLandsInHistory;
var
  Entry: TTyTaskHistoryEntry;
  Hooks: TTyBuildHooks;
  Task: TTyTask;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  Task := Default(TTyTask);
  Task.Name := 'prep';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'prep';
  FController.SetBuildHooks(Hooks);
  AssertTrue('the build starts its pre-hook', FController.Build);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('hook success starts the compiler', 2,
    ProcessesBesideTheWorker);
  AssertTrue('the hook result is found',
    FController.LastTaskResultFor('prep', Entry));
  AssertEquals('the hook exit is kept', 0, Entry.ExitCode);
  AssertEquals('the hook outcome is kept', Ord(ttoCompleted),
    Ord(Entry.Outcome));
end;

procedure TControllerTests.PreviewResolvesEffectiveSpecSilently;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '${workspaceFolder}';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--dir=${workspaceFolder}';
  FController.AddTask(Task);
  AssertTrue('the preview resolves', FController.PreviewTaskPlan('build',
    Preview, ErrorText));
  AssertTrue('the preview names the task', Preview.TaskName = 'build');
  AssertTrue('the directory expands: ' + Preview.WorkingDirectory,
    Pos('${workspaceFolder}', Preview.WorkingDirectory) = 0);
  AssertTrue('the argument expands: ' + Preview.Arguments[0],
    Pos('${workspaceFolder}', Preview.Arguments[0]) = 0);
  AssertEquals('the preview spawns nothing', 0, FProcesses.CreatedCount);
  AssertEquals('a preview reports nothing', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.PreviewRefusesUnknownTokenNamingIt;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '${workspacFolder}';
  FController.AddTask(Task);
  AssertFalse('the preview refuses',
    FController.PreviewTaskPlan('build', Preview, ErrorText));
  AssertTrue('the refusal names the token; ' + ErrorText,
    Pos('${workspacFolder}', ErrorText) > 0);
  AssertEquals('a refused preview spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RunTaskRefusesUnknownTokenNamingIt;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '${workspacFolder}';
  FController.AddTask(Task);
  AssertFalse('the expanded run refuses',
    FController.RunTask('build', ErrorText));
  AssertTrue('the refusal names the token; ' + ErrorText,
    Pos('${workspacFolder}', ErrorText) > 0);
  AssertEquals('a refused expansion spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RunTaskExecutesExpandedSpec;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := '${workspaceFolder}';
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--dir=${workspaceFolder}';
  FController.AddTask(Task);
  AssertTrue('the expanded run starts',
    FController.RunTask('build', ErrorText));
  AssertEquals('the expanded executable runs', 'task-exe',
    FProcesses.LastRunner.Spec.Executable);
  AssertTrue('the spawned directory expands: ' +
    FProcesses.LastRunner.Spec.WorkingDirectory,
    Pos('${workspaceFolder}',
      FProcesses.LastRunner.Spec.WorkingDirectory) = 0);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('a green expanded run reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.PreviewHidesSecretValues;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Seen: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Environment, 1);
  Task.Environment[0].Name := 'DEPLOY_TOKEN';
  Task.Environment[0].Value := 'token-secret-77';
  Task.Environment[0].Secret := True;
  FController.AddTask(Task);
  AssertTrue('the preview resolves', FController.PreviewTaskPlan('deploy',
    Preview, ErrorText));
  Seen := Preview.Executable + Preview.WorkingDirectory +
    Preview.ArgumentsText;
  AssertTrue('the secret value reaches no preview string',
    Pos('token-secret-77', Seen) = 0);
  AssertTrue('the hidden position stays visible',
    Pos('DEPLOY_TOKEN', Preview.HiddenSecrets) > 0);
end;

procedure TControllerTests.PreviewCollectsInputsOnceSilently;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'compile';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'mode';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[0].Prompt := 'Build mode';
  Task.Inputs[0].DefaultValue := 'fast';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  Task := Default(TTyTask);
  Task.Name := 'ship';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--mode=${input:mode}';
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'mode';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[0].Prompt := 'Build mode';
  Task.Inputs[0].Required := True;
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('mode', 'fast');
  AssertTrue('the preview collects', FController.PreviewTaskPlan('ship',
    Preview, ErrorText));
  AssertEquals('one shared input prompts once', 1, FDialogs.InputPrompts);
  AssertTrue('the collected value lands: ' + Preview.ArgumentsText,
    Pos('fast', Preview.ArgumentsText) > 0);
  AssertEquals('the preview spawns nothing', 0, FProcesses.CreatedCount);
  AssertEquals('a collecting preview reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.InputCancellationRefusesNamingIt;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'mode';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[0].Prompt := 'Deploy mode';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.RefuseTaskInputs;
  AssertFalse('a cancelled collection refuses',
    FController.RunTask('deploy', ErrorText));
  AssertTrue('the refusal names the input; ' + ErrorText,
    Pos('mode', ErrorText) > 0);
  AssertEquals('a cancelled collection spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.RunExecutesWithCollectedValue;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--mode=${input:mode}';
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'mode';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[0].Prompt := 'Deploy mode';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('mode', 'fast');
  AssertTrue('the collected run starts',
    FController.RunTask('deploy', ErrorText));
  AssertEquals('the collected value executes', '--mode=fast',
    FProcesses.LastRunner.Spec.Arguments[0]);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('a green collected run reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.SecondRunReusesRememberedValue;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--mode=${input:mode}';
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'mode';
  Task.Inputs[0].Kind := tikText;
  Task.Inputs[0].Prompt := 'Deploy mode';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('mode', 'fast');
  AssertTrue('the first run starts',
    FController.RunTask('deploy', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FDialogs.AnswerTaskInput('mode', 'slow');
  AssertTrue('the second run starts',
    FController.RunTask('deploy', ErrorText));
  AssertEquals('the remembered value skips the prompt', 1,
    FDialogs.InputPrompts);
  AssertEquals('the remembered value executes', '--mode=fast',
    FProcesses.LastRunner.Spec.Arguments[0]);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ChoiceViolationRefusesNamingBoth;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'target';
  Task.Inputs[0].Kind := tikSingleChoice;
  Task.Inputs[0].Prompt := 'Deploy target';
  SetLength(Task.Inputs[0].Options, 2);
  Task.Inputs[0].Options[0] := 'staging';
  Task.Inputs[0].Options[1] := 'production';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('target', 'moon');
  AssertFalse('an off-list choice refuses',
    FController.RunTask('deploy', ErrorText));
  AssertTrue('the refusal names the input; ' + ErrorText,
    Pos('target', ErrorText) > 0);
  AssertTrue('the refusal names the value; ' + ErrorText,
    Pos('moon', ErrorText) > 0);
  AssertEquals('an invalid choice spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.PreviewHidesPasswordValues;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Seen: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--token=${input:token}';
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'token';
  Task.Inputs[0].Kind := tikPassword;
  Task.Inputs[0].Prompt := 'Deploy token';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('token', 'token-secret-77');
  AssertTrue('the preview resolves', FController.PreviewTaskPlan('deploy',
    Preview, ErrorText));
  Seen := Preview.Executable + Preview.WorkingDirectory +
    Preview.ArgumentsText;
  AssertTrue('the password value reaches no preview string',
    Pos('token-secret-77', Seen) = 0);
  AssertTrue('the hidden position stays visible',
    Pos('${input:token}', Seen) > 0);
  AssertTrue('the hidden input is listed',
    Pos('token', Preview.HiddenSecrets) > 0);
end;

procedure TControllerTests.MultiChoiceAnswerExecutesCommaJoined;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--suites=${input:suites}';
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'suites';
  Task.Inputs[0].Kind := tikMultipleChoice;
  Task.Inputs[0].Prompt := 'Suites to run';
  SetLength(Task.Inputs[0].Options, 3);
  Task.Inputs[0].Options[0] := 'fast';
  Task.Inputs[0].Options[1] := 'slow';
  Task.Inputs[0].Options[2] := 'flaky';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('suites', 'fast,flaky');
  AssertTrue('the multi-member run starts',
    FController.RunTask('deploy', ErrorText));
  AssertEquals('the listed members execute joined', '--suites=fast,flaky',
    FProcesses.LastRunner.Spec.Arguments[0]);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('a green multi run reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.MultiChoiceOffListMemberRefusesNamingBoth;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'suites';
  Task.Inputs[0].Kind := tikMultipleChoice;
  Task.Inputs[0].Prompt := 'Suites to run';
  SetLength(Task.Inputs[0].Options, 2);
  Task.Inputs[0].Options[0] := 'fast';
  Task.Inputs[0].Options[1] := 'slow';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('suites', 'fast,moon');
  AssertFalse('an off-list member refuses',
    FController.RunTask('deploy', ErrorText));
  AssertTrue('the refusal names the input; ' + ErrorText,
    Pos('suites', ErrorText) > 0);
  AssertTrue('the refusal names the value; ' + ErrorText,
    Pos('fast,moon', ErrorText) > 0);
  AssertEquals('an invalid multi answer spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.MultiChoiceSpacedMemberRefuses;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'suites';
  Task.Inputs[0].Kind := tikMultipleChoice;
  Task.Inputs[0].Prompt := 'Suites to run';
  SetLength(Task.Inputs[0].Options, 2);
  Task.Inputs[0].Options[0] := 'fast';
  Task.Inputs[0].Options[1] := 'slow';
  Task.Inputs[0].Required := True;
  FController.AddTask(Task);
  FDialogs.AnswerTaskInput('suites', 'fast, slow');
  AssertFalse('a spaced member refuses without trimming',
    FController.RunTask('deploy', ErrorText));
  AssertTrue('the refusal names the input; ' + ErrorText,
    Pos('suites', ErrorText) > 0);
  AssertEquals('a spaced member spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.OptionalMultiChoiceEmptyResolvesEmpty;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'deploy';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--suites=${input:suites}!';
  SetLength(Task.Inputs, 1);
  Task.Inputs[0].Name := 'suites';
  Task.Inputs[0].Kind := tikMultipleChoice;
  Task.Inputs[0].Prompt := 'Suites to run';
  SetLength(Task.Inputs[0].Options, 2);
  Task.Inputs[0].Options[0] := 'fast';
  Task.Inputs[0].Options[1] := 'slow';
  Task.Inputs[0].Required := False;
  FController.AddTask(Task);
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('deploy', Preview, ErrorText));
  AssertEquals('an unanswered optional multi stays empty', '--suites=!',
    Preview.Arguments[0]);
end;

procedure TControllerTests.PreviewResolvesBuildContextSilently;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  SpawnedBefore: Integer;
  Target: TTyBuildTarget;
  Task: TTyTask;
begin
  AssertTrue('the source opens', OpenBuiltHello);
  FController.SetActiveConfiguration('Release');
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := 'x86_64';
  Target.TargetOs := 'win64';
  FController.SetActiveTarget(Target);
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 4);
  Task.Arguments[0] := '--config=${configuration}';
  Task.Arguments[1] := '--target=${target}';
  Task.Arguments[2] := '--artifact=${buildArtifact}';
  Task.Arguments[3] := '--fpc=${toolchain:FPC}';
  FController.AddTask(Task);
  FDialogs.Messages.Clear;
  SpawnedBefore := FProcesses.CreatedCount;
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('ctx', Preview, ErrorText));
  AssertEquals('the configuration lands', '--config=Release',
    Preview.Arguments[0]);
  AssertEquals('the target lands', '--target=x86_64-win64',
    Preview.Arguments[1]);
  AssertEquals('the artifact lands',
    '--artifact=' + FController.ArtifactPath, Preview.Arguments[2]);
  AssertEquals('the toolchain lands', '--fpc=' + FakeCompilerPath,
    Preview.Arguments[3]);
  AssertEquals('the preview spawns nothing', SpawnedBefore,
    FProcesses.CreatedCount);
  AssertEquals('a resolving preview reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.RunTaskExecutesBuildContextExpansion;
var
  ErrorText: string;
  Target: TTyBuildTarget;
  Task: TTyTask;
begin
  AssertTrue('the source opens', OpenBuiltHello);
  FController.SetActiveConfiguration('Release');
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := 'x86_64';
  Target.TargetOs := 'win64';
  FController.SetActiveTarget(Target);
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 2);
  Task.Arguments[0] := '--config=${configuration}';
  Task.Arguments[1] := '--target=${target}';
  FController.AddTask(Task);
  FDialogs.Messages.Clear;
  AssertTrue('the expanded run starts: ' + ErrorText,
    FController.RunTask('ctx', ErrorText));
  AssertEquals('the configuration executes', '--config=Release',
    FProcesses.LastRunner.Spec.Arguments[0]);
  AssertEquals('the target executes', '--target=x86_64-win64',
    FProcesses.LastRunner.Spec.Arguments[1]);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('a green expanded run reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.PreviewShowsEmptyConfigurationVisibly;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--config=${configuration}!';
  FController.AddTask(Task);
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('ctx', Preview, ErrorText));
  AssertEquals('the empty configuration stays visible', '--config=!',
    Preview.Arguments[0]);
  AssertEquals('the preview spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.PreviewResolvesLiveSelectionSilently;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  SpawnedBefore: Integer;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--at=${selection}';
  FController.AddTask(Task);
  FEditorSurface.SetSelectedText(UnicodeString('DbGrid1.DataSource'));
  FDialogs.Messages.Clear;
  SpawnedBefore := FProcesses.CreatedCount;
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('ctx', Preview, ErrorText));
  AssertEquals('the live selection lands', '--at=DbGrid1.DataSource',
    Preview.Arguments[0]);
  AssertEquals('the preview spawns nothing', SpawnedBefore,
    FProcesses.CreatedCount);
  AssertEquals('a resolving preview reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.RunTaskExecutesSelectionUtf8Exact;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--at=${selection}';
  FController.AddTask(Task);
  FEditorSurface.SetSelectedText(UnicodeString('DbGrid-') +
    WideChar($4E2D) + WideChar($6587));
  AssertTrue('the expanded run starts: ' + ErrorText,
    FController.RunTask('ctx', ErrorText));
  AssertEquals('the selection executes utf8 exact',
    '--at=DbGrid-' + #$E4#$B8#$AD#$E6#$96#$87,
    FProcesses.LastRunner.Spec.Arguments[0]);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('a green selected run reports nothing', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.PreviewShowsEmptySelectionVisibly;
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'ctx';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  SetLength(Task.Arguments, 1);
  Task.Arguments[0] := '--at=${selection}!';
  FController.AddTask(Task);
  AssertTrue('the preview resolves: ' + ErrorText,
    FController.PreviewTaskPlan('ctx', Preview, ErrorText));
  AssertEquals('the empty selection stays visible', '--at=!',
    Preview.Arguments[0]);
  AssertEquals('the preview spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.SharedTaskFirstRunPromptsBeforeSpawning;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoWorkspace;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the trusted first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  AssertTrue('the prompt names the executable',
    Pos('task-exe', FDialogs.TrustLedger.Text) > 0);
  AssertTrue('the prompt names the origin',
    Pos('workspace', FDialogs.TrustLedger.Text) > 0);
  AssertEquals('the allowed run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SharedShellTaskFirstRunNamesTheInteractiveShell;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoWorkspace;
  Task.ShellLine := 'echo hello-shell';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the trusted first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  AssertTrue('the prompt names the origin',
    Pos('workspace', FDialogs.TrustLedger.Text) > 0);
  AssertTrue('the prompt names the target',
    Pos('local', FDialogs.TrustLedger.Text) > 0);
  AssertTrue('the prompt names the interactive shell',
    Pos('interactive-shell', FDialogs.TrustLedger.Text) > 0);
  AssertTrue('the prompt names the resolved command',
    Pos('echo hello-shell', FDialogs.TrustLedger.Text) > 0);
  AssertEquals('the allowed run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SharedExecutableTaskFirstRunNamesNoShell;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoWorkspace;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the trusted first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  AssertTrue('the prompt names the executable',
    Pos('task-exe', FDialogs.TrustLedger.Text) > 0);
  AssertTrue('the prompt names the origin',
    Pos('workspace', FDialogs.TrustLedger.Text) > 0);
  AssertTrue('the prompt names no shell',
    Pos('no-shell', FDialogs.TrustLedger.Text) > 0);
  AssertTrue('the prompt never claims a shell',
    Pos('interactive-shell', FDialogs.TrustLedger.Text) = 0);
  AssertEquals('the allowed run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SharedShellTaskFirstRunNamesFilesystemScope;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoWorkspace;
  Task.ShellLine := 'echo hello-shell';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the trusted first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  AssertTrue('the prompt names the filesystem scope',
    Pos(FTempDir, FDialogs.TrustLedger.Text) > 0);
  AssertEquals('the allowed run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SharedExecutableTaskFirstRunNamesFilesystemScope;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoWorkspace;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the trusted first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  AssertTrue('the prompt names the filesystem scope',
    Pos(FTempDir, FDialogs.TrustLedger.Text) > 0);
  AssertEquals('the allowed run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SharedTaskDeniedFirstRunRefusesWithZeroSpawns;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoImported;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.DenyTaskTrust('shared');
  AssertFalse('the denied first run refuses',
    FController.RunTask('shared', ErrorText));
  AssertTrue('the refusal names the task; ' + ErrorText,
    Pos('shared', ErrorText) > 0);
  AssertEquals('a denied run spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.SharedTaskCancelledFirstRunRefusesWithZeroSpawns;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoImported;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.CancelTaskTrust('shared');
  AssertFalse('the cancelled first run refuses',
    FController.RunTask('shared', ErrorText));
  AssertTrue('the cancellation names the task; ' + ErrorText,
    Pos('shared', ErrorText) > 0);
  AssertTrue('the cancellation reports input cancelled; ' + ErrorText,
    Pos('cancelled', LowerCase(ErrorText)) > 0);
  AssertEquals('a cancelled run spawns nothing', 0, FProcesses.CreatedCount);
  AssertEquals('the cancelled run prompts once', 1, FDialogs.TrustPrompts);
end;

procedure TControllerTests.CancelledTrustPromptsAgainOnRetry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoImported;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.CancelTaskTrust('shared');
  AssertFalse('the cancelled first run refuses',
    FController.RunTask('shared', ErrorText));
  AssertFalse('the cancelled retry still refuses',
    FController.RunTask('shared', ErrorText));
  AssertEquals('cancel prompts again on retry', 2, FDialogs.TrustPrompts);
  AssertEquals('cancelled retries spawn nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.CancelledTrustLeavesNothingTrusted;
var
  ErrorText: string;
  Shared: TTyTask;
  User: TTyTask;
begin
  Shared := Default(TTyTask);
  Shared.Name := 'shared';
  Shared.Origin := ttoImported;
  Shared.Executable := 'task-exe';
  Shared.WorkingDirectory := FTempDir;
  User := Default(TTyTask);
  User.Name := 'mine';
  User.Origin := ttoUser;
  User.Executable := 'mine-exe';
  User.WorkingDirectory := FTempDir;
  FController.AddTask(Shared);
  FController.AddTask(User);
  FDialogs.CancelTaskTrust('shared');
  AssertFalse('the cancelled run refuses',
    FController.RunTask('shared', ErrorText));
  AssertFalse('cancel leaves shared untrusted',
    FController.IsTaskTrusted(Shared));
  AssertTrue('user task stays trusted',
    FController.IsTaskTrusted(User));
end;

procedure TControllerTests.SharedTaskSecondRunPromptsNothing;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoExtension;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the second run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('trust prompts once across both runs', 1,
    FDialogs.TrustPrompts);
  AssertEquals('both runs spawn', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.RedefinedExecutableForgetsTrustUntilReprompted;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoWorkspace;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  Task.Executable := 'other-exe';
  AssertTrue('the redefine lands', FController.RedefineTask(Task));
  AssertTrue('the redefined run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the material change prompts again', 2,
    FDialogs.TrustPrompts);
  AssertTrue('the re-prompt names the new executable',
    Pos('other-exe', FDialogs.TrustLedger.Text) > 0);
  AssertEquals('both runs spawn', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.RedefinedGroupKeepsTrust;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'shared';
  Task.Origin := ttoWorkspace;
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the first run prompts once', 1, FDialogs.TrustPrompts);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  Task.Group := 'build';
  AssertTrue('the redefine lands', FController.RedefineTask(Task));
  AssertTrue('the relabeled run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertEquals('the label change prompts nothing', 1,
    FDialogs.TrustPrompts);
  AssertEquals('both runs spawn', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.UserTaskNeverPromptsForTrust;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'mine';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the user run starts: ' + ErrorText,
    FController.RunTask('mine', ErrorText));
  AssertEquals('a user task prompts nothing', 0, FDialogs.TrustPrompts);
  AssertEquals('the user run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.GrantedSidecarLoadSpawnsNothing;
var
  Sidecar: string;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[{"name":"nightly","executable":"task-exe",' +
    '"autoRun":true}]}');
  FController.BindTaskSidecar(Sidecar);
  AssertEquals('binding a granted sidecar spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.AutoRunGateDeniesByDefaultAndAllowsWhenGranted;
var
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'nightly';
  AssertFalse('an ungranted task cannot auto-run',
    FController.CanAutoRun(Task));
  Task.AutoRun := True;
  AssertTrue('a granted task can auto-run',
    FController.CanAutoRun(Task));
  AssertEquals('the gate spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.RedefinedShellLineClearsGrantUntilRegranted;
var
  Found: TTyTask;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'nightly';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AutoRun := True;
  FController.AddTask(Task);
  Task.ShellLine := 'format --write';
  AssertTrue('the redefine lands', FController.RedefineTask(Task));
  AssertTrue('the redefined task is found',
    FController.TryFindTask('nightly', Found));
  AssertFalse('the shell change clears the grant', Found.AutoRun);
  AssertFalse('the stale grant cannot auto-run',
    FController.CanAutoRun(Found));
  AssertEquals('the guard spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.RedefinedGroupKeepsGrant;
var
  Found: TTyTask;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'nightly';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AutoRun := True;
  FController.AddTask(Task);
  Task.Group := 'build';
  AssertTrue('the redefine lands', FController.RedefineTask(Task));
  AssertTrue('the redefined task is found',
    FController.TryFindTask('nightly', Found));
  AssertTrue('the group change keeps the grant', Found.AutoRun);
  AssertTrue('the kept grant still auto-runs',
    FController.CanAutoRun(Found));
  AssertEquals('the guard spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.DeclaredOnOpenLoadSpawnsNothingAndGateDenies;
var
  Sidecar: string;
  Task: TTyTask;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[{"name":"morning","executable":"task-exe",' +
    '"runOnOpen":true,"autoRun":true}]}');
  FController.BindTaskSidecar(Sidecar);
  AssertEquals('binding a declaring sidecar spawns nothing', 0,
    FProcesses.CreatedCount);
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.OnOpen := True;
  Task.AutoRun := True;
  AssertFalse('the open gate denies a declared task',
    FController.CanRunOnOpen(Task));
  Task.OnOpen := False;
  Task.AutoRun := False;
  AssertFalse('the open gate denies an undeclared task',
    FController.CanRunOnOpen(Task));
  AssertEquals('the gate spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.DeclaredOnOpenStillStartsThroughManualRun;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnOpen := True;
  FController.AddTask(Task);
  AssertFalse('the open gate denies the declared task',
    FController.CanRunOnOpen(Task));
  AssertTrue('the declared task still starts manually: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.DeclaredOnSaveLoadSpawnsNothingAndGateDenies;
var
  Sidecar: string;
  Task: TTyTask;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[{"name":"morning","executable":"task-exe",' +
    '"runOnSave":true,"autoRun":true,"runOnOpen":true}]}');
  FController.BindTaskSidecar(Sidecar);
  AssertEquals('binding a declaring sidecar spawns nothing', 0,
    FProcesses.CreatedCount);
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.OnSave := True;
  Task.AutoRun := True;
  Task.OnOpen := True;
  AssertFalse('the save gate denies a declared task',
    FController.CanRunOnSave(Task));
  Task.OnSave := False;
  Task.AutoRun := False;
  Task.OnOpen := False;
  AssertFalse('the save gate denies an undeclared task',
    FController.CanRunOnSave(Task));
  AssertEquals('the gate spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.DeclaredOnSaveStillStartsThroughManualRun;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  FController.AddTask(Task);
  AssertFalse('the save gate denies the declared task',
    FController.CanRunOnSave(Task));
  AssertTrue('the declared task still starts manually: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.GrantedTaskAutoRunsThroughTheEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'nightly';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AutoRun := True;
  FController.AddTask(Task);
  AssertTrue('the granted task auto-runs: ' + ErrorText,
    FController.AutoRunTask('nightly', ErrorText));
  AssertEquals('the auto-run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.UngrantedTaskAutoRunRefusesWithZeroSpawns;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'nightly';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertFalse('an ungranted task must not auto-run',
    FController.AutoRunTask('nightly', ErrorText));
  AssertTrue('the refusal names the task: ' + ErrorText,
    Pos('nightly', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.RedefinedGrantClearedRequiresRegrant;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'nightly';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.AutoRun := True;
  FController.AddTask(Task);
  Task.ShellLine := 'format --write';
  AssertTrue('the redefine lands', FController.RedefineTask(Task));
  AssertFalse('a cleared grant must not auto-run',
    FController.AutoRunTask('nightly', ErrorText));
  AssertTrue('the refusal names the task: ' + ErrorText,
    Pos('nightly', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.AutoRunWhilePlanActiveRefusesNamingRunningPlan;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task.Name := 'nightly';
  Task.AutoRun := True;
  FController.AddTask(Task);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  AssertFalse('an entry beside an active plan must not start',
    FController.AutoRunTask('nightly', ErrorText));
  AssertTrue('the refusal names the running plan: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing more', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.DeclaredOnSaveTaskRunsThroughTheEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  FController.AddTask(Task);
  AssertFalse('the save gate still denies the declared task',
    FController.CanRunOnSave(Task));
  AssertTrue('the declared task runs through the entry: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the entry spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SidecarDeclaredOnSaveBindsSilentlyThenRuns;
var
  ErrorText: string;
  Sidecar: string;
begin
  Sidecar := SourcePath('.tyfpcode' + PathDelim + 'tasks.json');
  AssertTrue('the sidecar directory is made',
    ForceDirectories(ExtractFileDir(Sidecar)));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[{"name":"morning","executable":"task-exe",' +
    '"runOnSave":true}]}');
  FController.BindTaskSidecar(Sidecar);
  AssertEquals('binding a declaring sidecar spawns nothing', 0,
    FProcesses.CreatedCount);
  AssertTrue('the bound declaration runs through the entry: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the entry spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.UndeclaredTaskNeverRunsThroughOnSaveEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'nightly';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the entry with no declared task succeeds: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the entry spawns nothing', 0, FProcesses.CreatedCount);
end;

procedure TControllerTests.OnSaveEntryWhilePlanActiveRefusesNamingRunningPlan;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task.Name := 'nightly';
  Task.OnSave := True;
  FController.AddTask(Task);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  AssertFalse('an entry beside an active plan must not start',
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the refusal names the running plan: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing more', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.DebouncedOnSaveTaskRunsFirstTimeThroughEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.DebounceMs := 60000;
  FController.AddTask(Task);
  AssertTrue('the windowed task runs the first time: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.DebouncedOnSaveTaskSkipsSecondEntryWithinWindow;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.DebounceMs := 60000;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the second entry inside the window succeeds: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the debounced entry spawns nothing more', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.UndebouncedOnSaveTaskRunsEveryEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the second entry runs without a window: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the unwindowed entry spawns again', 2,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ExpiredDebounceRunsAgainThroughEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.DebounceMs := 50;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  Sleep(150);
  AssertTrue('the entry after the window runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the expired window spawns again', 2,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.RestartDeclaredTaskRestartsThroughEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torRestart;
  Task.OnSaveBehavior.CancelRunning := True;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the second entry restarts: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the restart starts nothing yet', 1,
    FProcesses.CreatedCount);
  FController.Poll;
  AssertEquals('the restart runs again on the poll tick', 2,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.QueuedReentryKeepsBusyRefusalNamingPlan;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Task.Name := 'nightly';
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torQueue;
  FController.AddTask(Task);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  AssertFalse('a queued entry beside an active plan must not start',
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the refusal names the running plan: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing more', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.StopWithRestartPendingSettlesWithoutRerun;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torRestart;
  Task.OnSaveBehavior.CancelRunning := True;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the second entry restarts: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the user stop settles', FController.Stop);
  FController.Poll;
  AssertEquals('the user stop reruns nothing', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.ManualRunWithoutOnSaveNeverRestarts;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSaveBehavior.Reentry := torRestart;
  FController.AddTask(Task);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  AssertFalse('an entry beside a manual plan must not restart it',
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the refusal names the running plan: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing more', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.CancelPermittedRestartRestartsThroughEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'dawn';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torRestart;
  Task.OnSaveBehavior.CancelRunning := True;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the permitted second entry restarts: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the restart starts nothing yet', 1,
    FProcesses.CreatedCount);
  FController.Poll;
  AssertEquals('the permitted restart runs again on the poll tick', 2,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.RestartWithoutCancelKeepsBusyRefusalNamingPlan;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torRestart;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertFalse('an entry without cancel permission must not restart',
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the refusal names the running plan: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing more', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.QueuedTaskQueuesSecondEntrySilently;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torQueue;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the second entry queues silently: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the queued entry spawns nothing yet', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the queued rerun starts on the poll tick', 2,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.CompletedPlanFiresQueuedRerun;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torQueue;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the second entry queues silently: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the green finish fires the queued rerun', 2,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SecondQueuedSaveReplacesTheFirst;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.Reentry := torQueue;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertTrue('the second entry queues: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the third entry replaces the queue: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the replaced queue spawns nothing yet', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the replaced queue fires exactly one rerun', 2,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.SkipReentryKeepsBusyRefusalNamingPlan;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  FController.AddTask(Task);
  AssertTrue('the first entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the first entry spawns', 1, FProcesses.CreatedCount);
  AssertFalse('a skip entry beside an active plan must not start',
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the refusal names the running plan: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing more', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.MaxDurationStopsOverdueRunOnPollTick;
var
  ErrorText: string;
  Runner: TFakeProcessRunner;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.MaxDurationMs := 50;
  FController.AddTask(Task);
  AssertTrue('the entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the entry spawns', 1, FProcesses.CreatedCount);
  Runner := FProcesses.LastRunner;
  FDialogs.Messages.Clear;
  Sleep(150);
  FController.Poll;
  AssertEquals('the overdue run is stopped with zero user action', 1,
    Runner.StopRequests);
  FController.Poll;
  AssertEquals('the stopped run spawns no rerun', 1,
    FProcesses.CreatedCount);
  AssertEquals('the stop settles as cancelled', 1,
    FDialogs.Messages.Count);
  AssertEquals('the cancellation names the plan',
    AppMessageTaskPlanCancelled + 'morning' + '.',
    FDialogs.Messages[0]);
  AssertTrue('the freed slot runs again: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the new entry spawns', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.MaxDurationLetsTimelyRunContinue;
var
  ErrorText: string;
  Runner: TFakeProcessRunner;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.MaxDurationMs := 60000;
  FController.AddTask(Task);
  AssertTrue('the entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the entry spawns', 1, FProcesses.CreatedCount);
  Runner := FProcesses.LastRunner;
  FController.Poll;
  AssertEquals('the timely run is never stopped', 0,
    Runner.StopRequests);
  Runner.QueueExit(0);
  FController.Poll;
  AssertTrue('the finished slot runs again: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the new entry spawns', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ZeroMaxDurationNeverStops;
var
  ErrorText: string;
  Runner: TFakeProcessRunner;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  FController.AddTask(Task);
  AssertTrue('the entry runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the entry spawns', 1, FProcesses.CreatedCount);
  Runner := FProcesses.LastRunner;
  Sleep(150);
  FController.Poll;
  AssertEquals('a zero cap never stops', 0, Runner.StopRequests);
  Runner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ManualRunIgnoresMaxDuration;
var
  ErrorText: string;
  Runner: TFakeProcessRunner;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.MaxDurationMs := 50;
  FController.AddTask(Task);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  Runner := FProcesses.LastRunner;
  Sleep(150);
  FController.Poll;
  AssertEquals('a manual run is never watched', 0, Runner.StopRequests);
  Runner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.MaxParallelAboveOneRefusesNamingTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.MaxParallel := 2;
  FController.AddTask(Task);
  AssertFalse('a cap the runner cannot host must not start',
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the refusal names the task: ' + ErrorText,
    Pos('morning', ErrorText) > 0);
  AssertTrue('the refusal names the parallelism: ' + ErrorText,
    Pos('parallelism', ErrorText) > 0);
  AssertEquals('the refusal spawns nothing', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.MaxParallelOneRunsThroughEntry;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.MaxParallel := 1;
  FController.AddTask(Task);
  AssertTrue('a cap of one runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  AssertEquals('the capped entry spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.MaxParallelRefusalStopsSweepNamingLaterTask;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  FController.AddTask(Task);
  Task.Name := 'nightly';
  Task.OnSaveBehavior.MaxParallel := 3;
  FController.AddTask(Task);
  AssertFalse('a later capped task stops the sweep',
    FController.RunOnSaveTasks(ErrorText));
  AssertTrue('the refusal names the later task: ' + ErrorText,
    Pos('nightly', ErrorText) > 0);
  AssertEquals('the started task keeps its spawn', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.ManualRunIgnoresMaxParallel;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'morning';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.OnSave := True;
  Task.OnSaveBehavior.MaxParallel := 3;
  FController.AddTask(Task);
  AssertTrue('the manual run starts: ' + ErrorText,
    FController.RunTask('morning', ErrorText));
  AssertEquals('the manual run spawns', 1, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.TrustedQueryMirrorsRunPath;
var
  ErrorText: string;
  Granted: TTyTask;
  Shared: TTyTask;
  User: TTyTask;
begin
  User := Default(TTyTask);
  User.Name := 'mine';
  User.Origin := ttoUser;
  AssertTrue('a user task is trusted without prompting',
    FController.IsTaskTrusted(User));
  Shared := Default(TTyTask);
  Shared.Name := 'shared';
  Shared.Origin := ttoWorkspace;
  Shared.Executable := 'task-exe';
  Shared.WorkingDirectory := FTempDir;
  AssertFalse('a shared task starts untrusted',
    FController.IsTaskTrusted(Shared));
  Granted := Shared;
  Granted.AutoRun := True;
  AssertTrue('an auto-run grant is trusted',
    FController.IsTaskTrusted(Granted));
  FController.AddTask(Shared);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the allowed first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  AssertTrue('an allowed shared task is trusted',
    FController.IsTaskTrusted(Shared));
  AssertEquals('the trust query spawns nothing extra', 1,
    FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.LastResultQueryMirrorsRunHistory;
var
  Entry: TTyTaskHistoryEntry;
  ErrorText: string;
  Shared: TTyTask;
begin
  Shared := Default(TTyTask);
  Shared.Name := 'shared';
  Shared.Origin := ttoWorkspace;
  Shared.Executable := 'task-exe';
  Shared.WorkingDirectory := FTempDir;
  AssertFalse('no last result before the first run',
    FController.LastTaskResultFor('shared', Entry));
  FController.AddTask(Shared);
  FDialogs.AllowTaskTrust('shared');
  AssertTrue('the allowed first run starts: ' + ErrorText,
    FController.RunTask('shared', ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the finished run leaves a last result',
    FController.LastTaskResultFor('shared', Entry));
  AssertEquals('the last result names the exit code', 0, Entry.ExitCode);
  AssertFalse('an unknown name still has no last result',
    FController.LastTaskResultFor('never', Entry));
  AssertEquals('the last-result query spawns nothing extra', 1,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.CommitRefusesDirtyDocumentNamingPath;
var
  ErrorText: string;
  GitExe: string;
  Paths: TTyPathStateArray;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  FEditorSurface.SimulateUserEdit(UnicodeString('baseline dirty'));
  GitExe := FileSearch(GitDefaultExecutable,
    GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the staged commit check',
    GitExe <> '');
  SetLength(Paths, 1);
  Paths[0].Path := 'notes.txt';
  Paths[0].OriginalPath := '';
  Paths[0].IndexCode := 'M';
  Paths[0].WorkTreeCode := ' ';
  Paths[0].Staged := True;
  Paths[0].Unstaged := False;
  Paths[0].Untracked := False;
  Paths[0].Ignored := False;
  Snapshot := TTyRepositorySnapshot.Create(FTempDir, GitExe, 'head-oid',
    'main', False, 'index-1', 'scan-1', Paths, nil, nil, 0, 0, '', nil,
    Now);
  try
    AssertFalse('a commit with a dirty staged document refuses',
      FController.CommitStaged(Snapshot, 'commit the index', ErrorText));
    AssertTrue('the refusal names the dirty path: ' + ErrorText,
      Pos(SourcePath('notes.txt'), ErrorText) > 0);
    AssertTrue('the refusal keeps the index-only text: ' + ErrorText,
      Pos('the document has unsaved changes: ', ErrorText) = 1);
    AssertTrue('the refusal is reported',
      Pos(SourcePath('notes.txt'), FDialogs.Messages.Text) > 0);
  finally
    Snapshot.Free;
  end;
end;

procedure TControllerTests.CommitIgnoresUnrelatedDirtyDocument;
var
  ErrorText: string;
  GitExe: string;
  Paths: TTyPathStateArray;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteSource('staged.txt', 'staged baseline');
  WriteSource('other.txt', 'other baseline');
  AssertTrue('the staged file opens',
    FController.OpenFile(SourcePath('staged.txt')));
  AssertTrue('the unrelated file opens',
    FController.OpenFile(SourcePath('other.txt')));
  FEditorSurface.SimulateUserEdit(UnicodeString('other dirty'));
  GitExe := FileSearch(GitDefaultExecutable,
    GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the staged commit check',
    GitExe <> '');
  SetLength(Paths, 1);
  Paths[0].Path := 'staged.txt';
  Paths[0].OriginalPath := '';
  Paths[0].IndexCode := 'M';
  Paths[0].WorkTreeCode := ' ';
  Paths[0].Staged := True;
  Paths[0].Unstaged := False;
  Paths[0].Untracked := False;
  Paths[0].Ignored := False;
  Snapshot := TTyRepositorySnapshot.Create(FTempDir, GitExe, 'head-oid',
    'main', False, 'index-1', 'scan-1', Paths, nil, nil, 0, 0, '', nil,
    Now);
  try
    AssertFalse('an unrelated dirty document does not block the commit',
      FController.CommitStaged(Snapshot, 'commit the index', ErrorText));
    AssertEquals('the refusal is not the dirty-document text', 0,
      Pos('the document has unsaved changes: ', ErrorText));
    AssertEquals('the unrelated dirty path is not named', 0,
      Pos(SourcePath('other.txt'), ErrorText));
  finally
    Snapshot.Free;
  end;
end;

procedure TControllerTests.BeginMergeRoutesSessionAndRefusesNilSnapshot;
var
  ErrorText: string;
  Snapshot: TTyRepositorySnapshot;
begin
  AssertFalse('a merge without a snapshot refuses',
    FController.BeginMerge(nil, 'notes.txt', 'base', 'ours', 'theirs',
      ErrorText));
  AssertTrue('the refusal names the missing snapshot: ' + ErrorText,
    Pos('no repository snapshot', ErrorText) > 0);
  AssertEquals('no session is owned after refusal', 0,
    FController.MergeSessionCount);
  Snapshot := TTyRepositorySnapshot.Create(FTempDir, '', 'head-oid',
    'main', False, 'index-1', 'scan-1', nil, nil, nil, 0, 0, '', nil,
    Now);
  try
    AssertTrue('the merge session begins',
      FController.BeginMerge(Snapshot, 'notes.txt', 'base', 'ours',
        'theirs', ErrorText));
    AssertEquals('one session is owned', 1,
      FController.MergeSessionCount);
    AssertTrue('the session routes the path',
      FController.MergeSessions[0].Path = 'notes.txt');
    AssertFalse('the fresh session carries no result',
      FController.MergeSessions[0].HasResult);
  finally
    Snapshot.Free;
  end;
end;

procedure TControllerTests.ConfirmCloseAsksAboutAModifiedMergeResult;
var
  ErrorText, Root: string;
  GitExe: string;
  Index: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  GitExe := FileSearch(GitDefaultExecutable,
    GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the merge check', GitExe <> '');
  Root := IncludeTrailingPathDelimiter(FTempDir) + 'conflict';
  BuildTestConflictRepo(Root, ['merge.txt'], 'one'#10'base'#10'three'#10,
    'one'#10'ours'#10'three'#10, 'one'#10'theirs'#10'three'#10);
  Repository := TTyGitRepository.Create(Root, GitExe);
  try
    Snapshot := Repository.Refresh(ErrorText);
    AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
    AssertTrue('the merge opens: ' + ErrorText,
      FController.OpenMerge(Snapshot, 'merge.txt', Index, ErrorText));
    AssertFalse('an untouched result is not modified',
      FController.MergeSessions[Index].ResultModified);
    AssertTrue('an untouched result closes without asking',
      FController.ConfirmClose);
    AssertEquals('nothing was asked', 0, FDialogs.UnsavedPrompts);
    FController.MergeSessions[Index].UpdateResult('one'#10'mine'#10);
    AssertTrue('an edited result is modified',
      FController.MergeSessions[Index].ResultModified);
    FDialogs.UnsavedChoice := tucCancel;
    AssertFalse('cancel keeps the workbench open',
      FController.ConfirmClose);
    AssertEquals('it asked', 1, FDialogs.UnsavedPrompts);
    AssertEquals('about the conflicted file',
      FController.MergeSessions[Index].FullPath, FDialogs.UnsavedPath);
    FDialogs.UnsavedChoice := tucDiscard;
    AssertTrue('discard lets it close', FController.ConfirmClose);
    FController.MergeSessions[Index].UpdateResult(
      '<<<<<<< ours'#10'one'#10);
    FDialogs.UnsavedChoice := tucSave;
    AssertFalse('a refused save keeps it open', FController.ConfirmClose);
    AssertTrue('the refusal is reported: ' + FDialogs.Messages.Text,
      Pos('conflict markers', FDialogs.Messages.Text) > 0);
  finally
    Repository.Free;
  end;
end;

procedure TControllerTests.OpenMergeReadsTheThreeSides;
var
  ErrorText, Root: string;
  GitExe: string;
  Index: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  GitExe := FileSearch(GitDefaultExecutable,
    GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the merge check', GitExe <> '');
  Root := IncludeTrailingPathDelimiter(FTempDir) + 'conflict';
  BuildTestConflictRepo(Root, ['merge.txt'], 'one'#10'base'#10'three'#10,
    'one'#10'ours'#10'three'#10, 'one'#10'theirs'#10'three'#10);
  Repository := TTyGitRepository.Create(Root, GitExe);
  try
    Snapshot := Repository.Refresh(ErrorText);
    AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
    AssertFalse('a path without a conflict refuses',
      FController.OpenMerge(Snapshot, 'absent.txt', Index, ErrorText));
    AssertEquals('a refusal opens no session', 0,
      FController.MergeSessionCount);
    AssertEquals('a refusal has no index', -1, Index);
    AssertTrue('the merge opens: ' + ErrorText,
      FController.OpenMerge(Snapshot, 'merge.txt', Index, ErrorText));
    AssertEquals('one session is owned', 1, FController.MergeSessionCount);
    AssertEquals('the index names it', 0, Index);
    AssertEquals('base side', 'one'#10'base'#10'three'#10,
      string(FController.MergeSessions[Index].Base));
    AssertEquals('ours side', 'one'#10'ours'#10'three'#10,
      string(FController.MergeSessions[Index].Ours));
    AssertEquals('theirs side', 'one'#10'theirs'#10'three'#10,
      string(FController.MergeSessions[Index].Theirs));
    AssertEquals('the session names the path', 'merge.txt',
      string(FController.MergeSessions[Index].Path));
  finally
    Repository.Free;
  end;
end;

procedure TControllerTests.TaskWithoutEnvironmentLaunchesEmptySpecForInheritance;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'plain';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('plain', ErrorText));
  AssertEquals('an empty environment stays empty so the child inherits',
    0, Length(FProcesses.LastRunner.Spec.Environment));
end;

procedure TControllerTests.PullPreflightReloadsCleanDocument;
var
  Document: TTyDocument;
  ErrorText: string;
  Provider: TTyGitProvider;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  Document := FController.Document;
  WriteSource('notes.txt', 'pulled bytes');
  AssertTrue('the clean document sees the external write',
    Document.ExternallyChanged);
  Provider := TTyGitProvider.Create(FTempDir, '', FController.Documents);
  try
    AssertTrue('the preflight reloads the clean document',
      FController.ResyncOpenDocuments(Provider, ErrorText));
  finally
    Provider.Free;
  end;
  AssertFalse('the reloaded document stays clean', Document.Modified);
  AssertFalse('the reloaded document tracks disk',
    Document.ExternallyChanged);
  AssertEquals('the pulled bytes reach memory', 'pulled bytes',
    string(Document.Text));
end;

procedure TControllerTests.TypingReachesTheWorkerOnceItSettles;
var
  Changes, Outlines, Typed: Integer;
  Path: string;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  Path := FController.Project.Units[0].Path;
  AssertTrue('a project unit must open', FController.OpenFile(Path));
  FController.Poll;
  Changes := LanguageWrites(FProcesses, 'change');
  Outlines := LanguageWrites(FProcesses, 'outline');
  for Typed := 1 to 3 do
  begin
    FController.Document.ReplaceText(FController.Document.Text + '/');
    FController.Poll;
  end;
  AssertEquals('typing sends the whole text on no keystroke', Changes,
    LanguageWrites(FProcesses, 'change'));
  AssertEquals('and asks for no outline', Outlines,
    LanguageWrites(FProcesses, 'outline'));
  Sleep(LanguageSettleMs + 50);
  FController.Poll;
  FController.Poll;
  AssertEquals('the settled text is sent once', Changes + 1,
    LanguageWrites(FProcesses, 'change'));
  AssertEquals('with one outline', Outlines + 1,
    LanguageWrites(FProcesses, 'outline'));
end;

procedure TControllerTests.ACompletionTakesTheTypedTextAtOnce;
var
  Changes: Integer;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  AssertTrue('a project unit must open',
    FController.OpenFile(FController.Project.Units[0].Path));
  FController.Poll;
  Changes := LanguageWrites(FProcesses, 'change');
  FController.Document.ReplaceText(FController.Document.Text + '/');
  FController.Poll;
  AssertTrue('the completion is asked for',
    FController.AskLanguage(lrkCompletion, 1, 1, ''));
  AssertEquals('against the text just typed', Changes + 1,
    LanguageWrites(FProcesses, 'change'));
end;

procedure TControllerTests.ReloadAdvancesVersionSoMirrorsResync;
var
  After: QWord;
  Before: QWord;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  Before := FController.Document.Version;
  WriteSource('notes.txt', 'external update');
  AssertTrue('the clean document sees the external write',
    FController.Document.ExternallyChanged);
  FController.Document.Reload;
  After := FController.Document.Version;
  AssertTrue('reload advances the version so mirrors resync', After > Before);
  AssertFalse('the reloaded document stays clean',
    FController.Document.Modified);
  AssertEquals('the reloaded text arrives', 'external update',
    string(FController.Document.Text));
end;

procedure TControllerTests.ResyncStopsAtFirstDirtyLeavingLaterClean;
var
  ErrorText: string;
  First: TTyDocument;
  Provider: TTyGitProvider;
  Second: TTyDocument;
begin
  WriteSource('first.txt', 'first baseline');
  WriteSource('second.txt', 'second baseline');
  AssertTrue('the first file opens',
    FController.OpenFile(SourcePath('first.txt')));
  FEditorSurface.SimulateUserEdit(UnicodeString('first dirty'));
  AssertTrue('the second file opens',
    FController.OpenFile(SourcePath('second.txt')));
  First := FController.Documents[FController.Documents.IndexOfPath(
    SourcePath('first.txt'))];
  Second := FController.Documents[FController.Documents.IndexOfPath(
    SourcePath('second.txt'))];
  WriteSource('first.txt', 'first pulled');
  WriteSource('second.txt', 'second pulled');
  AssertTrue('the dirty document sees the external write',
    First.ExternallyChanged);
  AssertTrue('the clean document sees the external write',
    Second.ExternallyChanged);
  Provider := TTyGitProvider.Create(FTempDir, '', FController.Documents);
  try
    AssertFalse('the resync stops at the first dirty document',
      FController.ResyncOpenDocuments(Provider, ErrorText));
  finally
    Provider.Free;
  end;
  AssertTrue('the refusal enters the externally-changed path: ' + ErrorText,
    Pos('changed on disk', ErrorText) > 0);
  AssertTrue('the dirty memory copy survives',
    Pos('first dirty', string(First.Text)) > 0);
  AssertTrue('the later clean document is left for the next operation',
    Second.ExternallyChanged);
  AssertEquals('the later clean text is not yet reloaded', 'second baseline',
    string(Second.Text));
end;

procedure TControllerTests.AnEnvironmentNoProviderServesIsNotRunnable;
var
  Artifact: TTyArtifact;
  ErrorText: string;
  Operation: TTyDeployOperation;
  Outputs: array of string;
  SourceFile: string;
  Target: TTyDeployTarget;
begin
  SourceFile := WriteSource('app.exe', 'fake artifact bytes');
  SetLength(Outputs, 1);
  Outputs[0] := SourceFile;
  Artifact := NewArtifact('artifact-1', akExecutable, '', '', 'win64',
    SourceFile, Outputs);
  Target := Default(TTyDeployTarget);
  Target.Name := 'remote-run';
  Target.Environment := 'remote';
  Target.DestinationDirectory := IncludeTrailingPathDelimiter(FTempDir) +
    'deploy';
  Target.Platform := 'win64';
  FController.SetDeployTarget(Target);
  AssertFalse('a deploy to an environment no provider serves refuses',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertTrue('the report names the artifact: ' + ErrorText,
    Pos('artifact-1', ErrorText) > 0);
  AssertTrue('the report carries the not-runnable prefix: ' + ErrorText,
    Pos(DeployNotRunnablePrefix, ErrorText) = 1);
  AssertEquals('no process spawns for an unrunnable artifact', 0,
    FProcesses.CreatedCount);
end;

procedure TControllerTests.TheLocalProviderIsRegistered;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  FController.SetDeployTarget(Target);
  AssertTrue('a new controller deploys to a local folder: ' + ErrorText,
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertTrue('the file lands: ' + DeployedFile, FileExists(DeployedFile));
  AssertTrue('the deploy succeeds', FController.LastDeploySucceeded);
  AssertEquals('no reason is kept', '', FController.LastDeployError);
end;

procedure TControllerTests.LastArtifactFollowsTheProjectsBuild;
var
  Artifact: TTyArtifact;
  AppPath, ToolPath: string;
begin
  WriteGroup;
  AppPath := SourcePath('app' + PathDelim + 'app.lpi');
  ToolPath := SourcePath('tool' + PathDelim + 'tool.lpi');
  AssertFalse('nothing is built yet',
    FController.LastArtifact(AppPath, Artifact));
  AssertTrue('the app builds',
    FController.BuildProject(AppPath, biBuild));
  FinishLastBuild(0);
  AssertTrue('the app has a recorded build',
    FController.LastArtifact(AppPath, Artifact));
  AssertTrue('the primary output is the built file: ' + Artifact.PrimaryOutput,
    SameFileName(FController.ArtifactPath, Artifact.PrimaryOutput));
  AssertTrue('the artifact names its project',
    SameFileName(AppPath, Artifact.ProjectPath));
  AssertEquals('the output list holds the primary output', 1,
    Length(Artifact.OutputPaths));
  AssertFalse('another project has none',
    FController.LastArtifact(ToolPath, Artifact));
  AssertTrue('the tool builds',
    FController.BuildProject(ToolPath, biBuild));
  FinishLastBuild(1);
  AssertFalse('a failed build records none',
    FController.LastArtifact(ToolPath, Artifact));
  AssertTrue('the app''s build stands',
    FController.LastArtifact(AppPath, Artifact));
  AssertTrue('the app builds again',
    FController.BuildProject(AppPath, biBuild));
  FinishLastBuild(1);
  AssertFalse('a failed rebuild clears the record',
    FController.LastArtifact(AppPath, Artifact));
  AssertTrue('the app builds once more',
    FController.BuildProject(AppPath, biBuild));
  FinishLastBuild(0);
  SysUtils.DeleteFile(FController.ArtifactPath);
  AssertFalse('a deleted file is no build',
    FController.LastArtifact(AppPath, Artifact));
end;

procedure TControllerTests.DeployRunningFollowsThePreHook;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'stage';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'stage';
  FController.SetDeployHooks(Hooks);
  FController.SetDeployTarget(Target);
  AssertFalse('nothing runs before a deploy', FController.DeployRunning);
  AssertTrue('the deploy starts its pre-hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertTrue('the deploy is running while the hook runs',
    FController.DeployRunning);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertFalse('the deploy has finished', FController.DeployRunning);
  AssertTrue('and succeeded', FController.LastDeploySucceeded);
end;

procedure TControllerTests.AFailedPreHookKeepsItsReason;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'stage';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'stage';
  FController.SetDeployHooks(Hooks);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy starts its pre-hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  FProcesses.LastRunner.QueueExit(3);
  FController.Poll;
  AssertFalse('the deploy has finished', FController.DeployRunning);
  AssertFalse('and failed', FController.LastDeploySucceeded);
  AssertTrue('the reason names the hook: ' + FController.LastDeployError,
    Pos('stage', FController.LastDeployError) > 0);
  AssertTrue('the reason names the exit code: ' + FController.LastDeployError,
    Pos('3', FController.LastDeployError) > 0);
end;

procedure TControllerTests.AFailedDeployKeepsItsReason;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Target.DestinationDirectory := '';
  FController.SetDeployTarget(Target);
  AssertFalse('a deploy without a destination refuses',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertEquals('the reason is kept', ErrorText, FController.LastDeployError);
  AssertTrue('the reason is not empty', ErrorText <> '');
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  FOutputView.Flush;
  AssertTrue('the output keeps a trace: ' + FOutputSurface.Rows.Text,
    Pos('Deploy: ' + ErrorText, FOutputSurface.Rows.Text) > 0);
  Artifact := DeployHookArtifact(Target, DeployedFile);
  FController.SetDeployTarget(Target);
  AssertTrue('the next deploy succeeds',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertEquals('a success clears the reason', '',
    FController.LastDeployError);
end;

procedure TControllerTests.DeployCopiesWithoutLaunchingTheCopy;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy succeeds: ' + ErrorText,
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertTrue('the file lands: ' + DeployedFile, FileExists(DeployedFile));
  AssertEquals('nothing is launched', 0, FProcesses.CreatedCount);
  AssertEquals('the operation names the provider', LocalDeployProviderName,
    Operation.ProviderName);
  AssertEquals('and the artifact', 'artifact-1', Operation.ArtifactId);
  AssertEquals('and the deployed location', DeployedFile,
    Operation.DeployedLocation);
  AssertEquals('the controller keeps the provider name',
    LocalDeployProviderName, FController.LastDeployOperation.ProviderName);
end;

procedure TControllerTests.ADeployWhileBusyIsRefusedQuietly;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'stage';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'stage';
  FController.SetDeployHooks(Hooks);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy starts its pre-hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertFalse('a second deploy refuses',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertEquals('with the busy reason', AppMessageDeployWhileBusy, ErrorText);
  AssertEquals('which is kept', AppMessageDeployWhileBusy,
    FController.LastDeployError);
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  FOutputView.Flush;
  AssertTrue('the output keeps a trace: ' + FOutputSurface.Rows.Text,
    Pos('Deploy: ' + AppMessageDeployWhileBusy, FOutputSurface.Rows.Text) > 0);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the first deploy still succeeds', FController.LastDeploySucceeded);
  AssertEquals('and its success clears the busy reason', '',
    FController.LastDeployError);
end;

procedure TControllerTests.StartupArtifactSaysWhyItHasNone;
var
  Artifact: TTyArtifact;
  Reason: string;
begin
  AssertFalse('no project, no artifact',
    FController.StartupArtifact(Artifact, Reason));
  AssertEquals('the reason asks for a project', AppMessageDeployNoProject,
    Reason);
  WriteGroup;
  AssertFalse('an unbuilt startup project has none',
    FController.StartupArtifact(Artifact, Reason));
  AssertEquals('the reason says there is no build', AppMessageDeployNoBuild,
    Reason);
  AssertTrue('another project builds', FController.BuildProject(
    SourcePath('tool' + PathDelim + 'tool.lpi'), biBuild));
  FinishLastBuild(0);
  AssertFalse('a build of another project does not count',
    FController.StartupArtifact(Artifact, Reason));
  AssertTrue('the startup project builds', FController.BuildProject(
    SourcePath('app' + PathDelim + 'app.lpi'), biBuild));
  FinishLastBuild(0);
  AssertTrue('its build is found',
    FController.StartupArtifact(Artifact, Reason));
  AssertEquals('with no reason', '', Reason);
  AssertTrue('the artifact is the startup project''s',
    SameFileName(SourcePath('app' + PathDelim + 'app.lpi'),
    Artifact.ProjectPath));
  AssertTrue('and its built file: ' + Artifact.PrimaryOutput,
    SameFileName(FController.ArtifactPath, Artifact.PrimaryOutput));
end;

procedure TControllerTests.TheDeployTargetDefaultsToLocal;
var
  Target: TTyDeployTarget;
begin
  Target := Default(TTyDeployTarget);
  Target.Name := 'lab';
  FController.SetDeployTarget(Target);
  AssertEquals('an unset environment is local', 'local',
    FController.DeployTarget.Environment);
  AssertEquals('the name is kept', 'lab', FController.DeployTarget.Name);
  Target.Environment := 'remote';
  FController.SetDeployTarget(Target);
  AssertEquals('a declared environment is kept', 'remote',
    FController.DeployTarget.Environment);
end;

procedure TControllerTests.ARelativeDestinationResolvesAgainstTheProject;
var
  Artifact: TTyArtifact;
  Reason, Resolved: string;
begin
  WriteGroup;
  AssertTrue('the startup project builds', FController.BuildProject(
    SourcePath('app' + PathDelim + 'app.lpi'), biBuild));
  FinishLastBuild(0);
  AssertTrue('its build is found',
    FController.StartupArtifact(Artifact, Reason));
  AssertTrue('a relative destination is accepted: ' + Reason,
    FController.CheckDeployDestination(Artifact, 'out', Resolved, Reason));
  AssertTrue('it lands under the project folder: ' + Resolved,
    SameFileName(SourcePath('app' + PathDelim + 'out'), Resolved));
  AssertTrue('an absolute destination stays as it is: ' + Reason,
    FController.CheckDeployDestination(Artifact, SourcePath('elsewhere'),
    Resolved, Reason));
  AssertTrue('and is returned: ' + Resolved,
    SameFileName(SourcePath('elsewhere'), Resolved));
end;

procedure TControllerTests.ADestinationThatWouldOverwriteTheBuildIsRefused;
var
  Artifact: TTyArtifact;
  Inside: TTyArtifact;
  Reason, Resolved: string;
begin
  WriteGroup;
  AssertTrue('the startup project builds', FController.BuildProject(
    SourcePath('app' + PathDelim + 'app.lpi'), biBuild));
  FinishLastBuild(0);
  AssertTrue('its build is found',
    FController.StartupArtifact(Artifact, Reason));
  AssertFalse('the build folder is refused',
    FController.CheckDeployDestination(Artifact,
    ExtractFileDir(Artifact.PrimaryOutput), Resolved, Reason));
  AssertTrue('the reason names the file: ' + Reason,
    Pos(AppMessageDeployOverwritesBuild + Artifact.PrimaryOutput, Reason) = 1);
  AssertFalse('the same folder as a relative path is refused too',
    FController.CheckDeployDestination(Artifact, 'bin', Resolved, Reason));
  AssertFalse('with a trailing separator as well',
    FController.CheckDeployDestination(Artifact,
    IncludeTrailingPathDelimiter(ExtractFileDir(Artifact.PrimaryOutput)),
    Resolved, Reason));
  AssertEquals('the build is untouched', 'a compiled artifact',
    string(ReadTestFile(Artifact.PrimaryOutput)));
  Inside := NewArtifact('tree', akDeployableDirectory, '', '', '',
    SourcePath('tree'), [SourcePath('tree')]);
  ForceDirectories(SourcePath('tree'));
  AssertFalse('a destination inside a directory artifact is refused',
    FController.CheckDeployDestination(Inside,
    SourcePath('tree' + PathDelim + 'copy'), Resolved, Reason));
  AssertTrue('another folder is fine: ' + Reason,
    FController.CheckDeployDestination(Artifact, SourcePath('out'),
    Resolved, Reason));
end;

procedure TControllerTests.APipelineFailureAfterThePreHookIsQuiet;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Target.DestinationDirectory := '';
  Task := Default(TTyTask);
  Task.Name := 'stage';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PreDeployTask := 'stage';
  FController.SetDeployHooks(Hooks);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy starts its pre-hook',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertFalse('the deploy has failed', FController.LastDeploySucceeded);
  AssertTrue('the reason says why: ' + FController.LastDeployError,
    Pos(DeployDestinationMissingPrefix, FController.LastDeployError) = 1);
  AssertEquals('no dialog pops', 0, FDialogs.Messages.Count);
  FOutputView.Flush;
  AssertTrue('the output keeps a trace: ' + FOutputSurface.Rows.Text,
    Pos('Deploy: ' + FController.LastDeployError, FOutputSurface.Rows.Text) > 0);
end;

procedure TControllerTests.APostHookFailureIsKeptBesideTheSuccess;
var
  Artifact: TTyArtifact;
  DeployedFile: string;
  ErrorText: string;
  Hooks: TTyDeployHooks;
  Operation: TTyDeployOperation;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  Artifact := DeployHookArtifact(Target, DeployedFile);
  Task := Default(TTyTask);
  Task.Name := 'announce';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  Hooks := Default(TTyDeployHooks);
  Hooks.PostDeployTask := 'announce';
  FController.SetDeployHooks(Hooks);
  FController.SetDeployTarget(Target);
  AssertTrue('the deploy runs its pipeline',
    FController.DeployArtifact(Artifact, Operation, ErrorText));
  AssertTrue('the post hook keeps the deploy running',
    FController.DeployRunning);
  AssertEquals('no note yet', '', FController.LastDeployError);
  FProcesses.LastRunner.QueueExit(1);
  FController.Poll;
  AssertFalse('the deploy has finished', FController.DeployRunning);
  AssertTrue('the result stands', FController.LastDeploySucceeded);
  AssertTrue('the failed hook is noted: ' + FController.LastDeployError,
    Pos('announce', FController.LastDeployError) > 0);
end;

procedure TControllerTests.StatusNamesBranchAheadBehindTaskAndDeploy;
var
  ErrorText: string;
  Status: string;
  Target: TTyDeployTarget;
  Task: TTyTask;
begin
  FController.SetRepositoryStatus('main', 1, 2);
  Task := Default(TTyTask);
  Task.Name := 'build';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the task starts', FController.RunTask('build', ErrorText));
  Target := Default(TTyDeployTarget);
  Target.Name := 'local-copy';
  Target.Environment := 'local';
  Target.DestinationDirectory := IncludeTrailingPathDelimiter(FTempDir) +
    'deploy';
  Target.Platform := '';
  FController.SetDeployTarget(Target);
  Status := FController.StatusText;
  AssertTrue('the status names the branch: ' + Status,
    Pos('main', Status) > 0);
  AssertTrue('the status names ahead: ' + Status, Pos('1', Status) > 0);
  AssertTrue('the status names behind: ' + Status, Pos('2', Status) > 0);
  AssertTrue('the status names the task: ' + Status,
    Pos('build', Status) > 0);
  AssertTrue('the status names the deploy target: ' + Status,
    Pos('local-copy', Status) > 0);
end;

procedure TControllerTests.HealthFindingsRoutedAsData;
var
  Findings: TTyPackageHealthFindings;
  Package: TTyPackage;
begin
  Package := TTyPackage.Create(IncludeTrailingPathDelimiter(FTempDir) +
    'missing.lpk', FTempDir, '');
  Package.SetName('MissingPkg');
  Package.AddFile(IncludeTrailingPathDelimiter(FTempDir) + 'gone.pas',
    'GoneUnit', False);
  FController.Graph.AddPackage(Package);
  Findings := FController.EvaluatePackageHealth;
  AssertTrue('the missing source is reported', Length(Findings) > 0);
  AssertEquals('the routed findings are stored', Length(Findings),
    Length(FController.HealthFindings));
  AssertTrue('the finding names the package: ' + Findings[0].Detail,
    Pos('MissingPkg', Findings[0].Detail) > 0);
end;

procedure TControllerTests.TemplateBrowseToCommitThroughController;
var
  Error: string;
  Found: TTyTemplateManifestArray;
  Plan: TTyGenerationPlan;
  StagingDir, TargetDir: string;
begin
  Found := FController.SearchTemplates('console');
  AssertTrue('the catalog browse finds the console template',
    Length(Found) > 0);
  AssertTrue('the console template selects by stable id',
    FController.SelectTemplate(BuiltinConsoleId, Error));
  AssertTrue('the project name accepts',
    FController.SetTemplateInput('ProjectName', 'MyConsole', Error));
  Plan := FController.BuildCreationPlan(Error);
  AssertTrue('the creation plan builds: ' + Error, Plan <> nil);
  try
    AssertTrue('the console plan is resolved', Plan.IsResolved);
    AssertTrue('the console plan carries its program', Plan.FileCount >= 3);
    StagingDir := IncludeTrailingPathDelimiter(FTempDir) + 'staging';
    TargetDir := IncludeTrailingPathDelimiter(FTempDir) + 'created';
    AssertTrue('the creation plan commits: ' + Error,
      FController.CommitCreationPlan(Plan, StagingDir, TargetDir, Error));
    AssertTrue('the program lands on disk',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'MyConsole.lpr'));
    AssertTrue('the post action opens the program',
      FController.Documents.IndexOfPath(
      IncludeTrailingPathDelimiter(TargetDir) + 'MyConsole.lpr') >= 0);
  finally
    Plan.Free;
  end;
end;

procedure TControllerTests.ExportBuildAndCommitThroughController;
var
  Binary: RawByteString;
  Error: string;
  Plan: TTyGenerationPlan;
  SourceDir, StagingDir, TargetDir: string;
begin
  SourceDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-src';
  StagingDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-staging';
  TargetDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-target';
  AssertTrue('create the export source', ForceDirectories(SourceDir));
  WriteBytes(IncludeTrailingPathDelimiter(SourceDir) + 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  WriteBytes(IncludeTrailingPathDelimiter(SourceDir) + 'unit.pas',
    'unit unit;'#10'interface'#10'implementation'#10'end.'#10);
  Binary := 'BLOB' + #0 + 'example-tail';
  WriteBytes(IncludeTrailingPathDelimiter(SourceDir) + 'icon.bmp', Binary);
  Plan := FController.BuildExportPlan(SourceDir, 'example', '', TargetDir,
    Error);
  AssertTrue('the export plan builds: ' + Error, Plan <> nil);
  try
    AssertTrue('the export plan is resolved', Plan.IsResolved);
    AssertTrue('the export plan commits: ' + Error,
      FController.CommitExportPlan(Plan, StagingDir, TargetDir, Error));
    AssertTrue('the renamed program lands',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) +
      '__ProjName__.lpr'));
    AssertTrue('no raw project name survives the landed program',
      Pos('example', ReadTextFile(
      IncludeTrailingPathDelimiter(TargetDir) +
      '__ProjName__.lpr')) = 0);
    AssertTrue('the unit lands',
      FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'unit.pas'));
    AssertEquals('the binary lands byte-identical', string(Binary),
      ReadTextFile(IncludeTrailingPathDelimiter(TargetDir) + 'icon.bmp'));
  finally
    Plan.Free;
  end;
end;

procedure TControllerTests.ExportBuildMissingSourceRefusesNamingPath;
var
  Error: string;
  Missing: string;
  Plan: TTyGenerationPlan;
  TargetDir: string;
begin
  Missing := IncludeTrailingPathDelimiter(FTempDir) + 'export-missing';
  TargetDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-target';
  Plan := FController.BuildExportPlan(Missing, 'example', '', TargetDir,
    Error);
  AssertTrue('a missing export source builds no plan', Plan = nil);
  AssertTrue('the refusal names the missing rule: ' + Error,
    Pos('missing', LowerCase(Error)) > 0);
end;

procedure TControllerTests.ExportCommitNilPlanRefusesWritesNothing;
var
  Error: string;
  StagingDir, TargetDir: string;
begin
  StagingDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-staging';
  TargetDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-target';
  AssertFalse('a missing export plan fails the commit',
    FController.CommitExportPlan(nil, StagingDir, TargetDir, Error));
  AssertTrue('the refusal names the resolved plan rule: ' + Error,
    Pos('resolved plan', LowerCase(Error)) > 0);
  AssertFalse('a refused export commit stages nothing',
    DirectoryExists(StagingDir));
  AssertFalse('a refused export commit writes nothing',
    DirectoryExists(TargetDir));
end;

procedure TControllerTests.ExportPreviewThroughController;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Preview: TStringList;
  SourceDir, TargetDir: string;
begin
  SourceDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-src';
  TargetDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-target';
  AssertTrue('create the export source', ForceDirectories(SourceDir));
  WriteBytes(IncludeTrailingPathDelimiter(SourceDir) + 'example.lpr',
    'program example;'#10'begin'#10'end.'#10);
  Plan := FController.BuildExportPlan(SourceDir, 'example', '', TargetDir,
    Error);
  AssertTrue('the export plan builds: ' + Error, Plan <> nil);
  try
    Preview := FController.PreviewExportPlan(Plan);
    try
      AssertTrue('the preview names the export template',
        Pos('lazarus-export', Preview.Text) > 0);
      AssertTrue('the preview names the renamed program',
        Pos('__ProjName__.lpr', Preview.Text) > 0);
    finally
      Preview.Free;
    end;
    AssertFalse('previewing writes nothing to the target',
      DirectoryExists(TargetDir));
  finally
    Plan.Free;
  end;
end;

procedure TControllerTests.ExportPreviewNilPlanPreviewsEmptyWritesNothing;
var
  Preview: TStringList;
  StagingDir, TargetDir: string;
begin
  StagingDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-staging';
  TargetDir := IncludeTrailingPathDelimiter(FTempDir) + 'export-target';
  Preview := FController.PreviewExportPlan(nil);
  try
    AssertEquals('a missing export plan previews empty', 0, Preview.Count);
  finally
    Preview.Free;
  end;
  AssertFalse('a missing export preview stages nothing',
    DirectoryExists(StagingDir));
  AssertFalse('a missing export preview writes nothing',
    DirectoryExists(TargetDir));
end;

procedure TControllerTests.F1UniqueOpensDirectlyThroughController;
var
  Error: string;
  Session: Integer;
  Source: TTyDocSource;
  Symbol: TTySymbolId;
begin
  Source := NewDocSource('src-workspace', 'D:\work\refs\docs', '1.0.0',
    dtWorkspace, dfFpdocXml);
  Session := FController.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  AssertTrue('content registers for the workspace source',
    FController.RegisterHelpContent(Session, Source, Symbol.QualifiedPascalName,
    '<element name="TRefsTarget.Wanted"><short>Does it.</short></element>',
    Error));
  AssertTrue('a unique documented source opens',
    FController.OpenHelpSymbol(Session, Symbol, Error));
  AssertTrue('the viewer holds an open document',
    FController.HelpSession(Session).HasActive);
  AssertFalse('a direct open raises no choice',
    FController.HelpSession(Session).HasChoice);
  AssertEquals('the workspace source opens', 'src-workspace',
    FController.HelpSession(Session).Active.Source.SourceId);
end;

procedure TControllerTests.F1AmbiguousShowsChoiceThenChooseThroughController;
var
  Cached: TTyDocSource;
  Error: string;
  Session: Integer;
  Symbol: TTySymbolId;
  Workspace: TTyDocSource;
begin
  Workspace := NewDocSource('src-workspace', 'D:\work\refs\docs', '1.0.0',
    dtWorkspace, dfFpdocXml);
  Cached := NewDocSource('src-rtl-cached', 'C:\lazarus\docs\chm\rtl.chm',
    '3.2.2', dtCachedOfficial, dfChm);
  Session := FController.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  AssertTrue('workspace content registers',
    FController.RegisterHelpContent(Session, Workspace, Symbol.QualifiedPascalName,
    'workspace docs', Error));
  AssertTrue('cached content registers',
    FController.RegisterHelpContent(Session, Cached, Symbol.QualifiedPascalName,
    'cached docs', Error));
  AssertFalse('two documented sources refuse the direct open',
    FController.OpenHelpSymbol(Session, Symbol, Error));
  AssertTrue('ambiguity raises a qualified choice',
    FController.HelpSession(Session).HasChoice);
  AssertTrue('the choice names the symbol: ' +
    FController.HelpSession(Session).ChoiceText,
    Pos('TRefsTarget.Wanted',
    FController.HelpSession(Session).ChoiceText) > 0);
  AssertTrue('choosing the workspace source opens',
    FController.ChooseHelpSource(Session, 'src-workspace', Error));
  AssertTrue('the viewer opens after the choice',
    FController.HelpSession(Session).HasActive);
  AssertEquals('the chosen source opens', 'src-workspace',
    FController.HelpSession(Session).Active.Source.SourceId);
end;

procedure TControllerTests.F1EmptyFallsBackThroughController;
var
  Error: string;
  Session: Integer;
  Symbol: TTySymbolId;
begin
  Session := FController.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  AssertFalse('an undocumented symbol opens nothing directly',
    FController.OpenHelpSymbol(Session, Symbol, Error));
  AssertFalse('no viewer opens without documentation',
    FController.HelpSession(Session).HasActive);
  AssertTrue('the fallbacks stay ordered',
    FController.HelpSession(Session).Fallbacks <> []);
  AssertTrue('the declaration fallback is offered',
    hfDeclaration in FController.HelpSession(Session).Fallbacks);
end;

procedure TControllerTests.CaretResolveRoutesToSymbolThroughController;
var
  Candidates: TTySymbolIds;
  Definition: TTyLangResponse;
  Error: string;
  Outline: TTyLangItems;
  Symbol: TTySymbolId;
begin
  Definition := Default(TTyLangResponse);
  Definition.Outcome := loOk;
  Definition.AddItem('TRefsTarget.Wanted',
    'public procedure Wanted(AValue: Integer)',
    SourcePath('refs_target.pas'), 10, 14, 1);
  Outline := Definition.Items;
  AssertTrue('a single definition resolves the caret',
    FController.ResolveHelpSymbol('Wanted', Definition, Outline, Symbol,
    Error));
  AssertEquals('the resolved name follows the definition', 'TRefsTarget.Wanted',
    Symbol.QualifiedPascalName);
  AssertTrue('candidates route for the same caret',
    FController.ResolveHelpCandidates('Wanted', Definition, Outline,
    Candidates, Error));
  AssertEquals('one candidate resolves', 1, Length(Candidates));
  Definition.AddItem('TOtherScope.Wanted',
    'public procedure Wanted(AValue: Integer)',
    SourcePath('other_unit.pas'), 5, 8, 0);
  AssertFalse('two definitions need a qualified choice',
    FController.ResolveHelpSymbol('Wanted', Definition, Outline, Symbol,
    Error));
  AssertTrue('the choice names the caret: ' + Error,
    Pos('Wanted', Error) > 0);
  AssertFalse('an empty caret resolves nothing',
    FController.ResolveHelpSymbol('', Definition, Outline, Symbol, Error));
end;

procedure TControllerTests.ExplorerOpenToMemberThroughController;
var
  Error: string;
  Found: TTyApiNodes;
  MemberPath: string;
  Outline: TTyLangItems;
  Response: TTyLangResponse;
begin
  MemberPath := WriteSource('refs_target.pas',
    'unit refs_target;'#10'interface'#10'implementation'#10'end.'#10);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TRefsTarget', 'Type(TObject)', MemberPath, 4, 5, 0);
  Response.AddItem('TRefsTarget.Wanted',
    'public procedure Wanted(AValue: Integer)', MemberPath, 10, 14, 1);
  Outline := Response.Items;
  FController.ExplorerAddPackage('pkg-refs', '1.0.0', FTempDir);
  FController.ExplorerAddUnitOutline('pkg-refs', 'refs_target', MemberPath,
    Outline);
  Found := FController.ExplorerSearch('Wanted');
  AssertTrue('search finds the member across units', Length(Found) > 0);
  AssertTrue('the member opens to its declaration',
    FController.OpenExplorerMember('TRefsTarget.Wanted', Error));
  AssertEquals('the declaration file becomes active', MemberPath,
    FController.Document.Path);
  AssertEquals('the caret lands on the declaration line', 9,
    FEditorSurface.CaretLine);
  AssertEquals('the caret lands on the declaration column', 13,
    FEditorSurface.CaretColumn);
end;

procedure TControllerTests.OutlineResponseFeedsExplorerUnderTheFileUnit;
var
  Found: TTyApiNodes;
  MemberPath: string;
  Response: TTyLangResponse;
begin
  MemberPath := WriteSource('feed_target.pas',
    'unit feed_target;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the feed target opens', FController.OpenFile(MemberPath));
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TFeedTarget', 'Type(TObject)', MemberPath, 4, 5, 0);
  Response.AddItem('TFeedTarget.Wanted',
    'public procedure Wanted', MemberPath, 10, 14, 1);
  FController.SetOutlineForTest(MemberPath, FController.Document.Version,
    nil);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  AssertEquals('the outline response lands', 2,
    Length(FController.Outline));
  Found := FController.ExplorerSearch('Wanted');
  AssertEquals('the outline response feeds one member', 1, Length(Found));
  AssertEquals('TFeedTarget.Wanted', Found[0].QualifiedName);
end;

procedure TControllerTests.OutlineResponseWithMovedLinesReplacesWithoutDuplicating;
var
  Found: TTyApiNodes;
  MemberPath: string;
  Response: TTyLangResponse;
begin
  MemberPath := WriteSource('feed_target.pas',
    'unit feed_target;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the feed target opens', FController.OpenFile(MemberPath));
  FController.SetOutlineForTest(MemberPath, FController.Document.Version,
    nil);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TFeedTarget', 'Type(TObject)', MemberPath, 4, 5, 0);
  Response.AddItem('TFeedTarget.Wanted',
    'public procedure Wanted', MemberPath, 10, 14, 1);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TFeedTarget', 'Type(TObject)', MemberPath, 14, 5, 0);
  Response.AddItem('TFeedTarget.Wanted',
    'public procedure Wanted', MemberPath, 20, 14, 1);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  Found := FController.ExplorerSearch('Wanted');
  AssertEquals('a moved member answers once', 1, Length(Found));
  AssertEquals('the moved member carries the new line', 20,
    Found[0].DeclarationLine);
end;

procedure TControllerTests.OutlineResponseWithNoRequestedPathFeedsNothing;
var
  Found: TTyApiNodes;
  MemberPath: string;
  Response: TTyLangResponse;
begin
  MemberPath := WriteSource('feed_target.pas',
    'unit feed_target;'#10'interface'#10'implementation'#10'end.'#10);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TFeedTarget', 'Type(TObject)', MemberPath, 4, 5, 0);
  Response.AddItem('TFeedTarget.Wanted',
    'public procedure Wanted', MemberPath, 10, 14, 1);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  Found := FController.ExplorerSearch('Wanted');
  AssertEquals('a pathless response feeds nothing', 0, Length(Found));
end;

function LastOutlineCorrelation(AFactory: TFakeProcessFactory): Int64;
var
  Index: Integer;
  Reason: string;
  Request: TTyLangRequest;
begin
  Result := 0;
  if not Assigned(AFactory.LastRunner) then
    Exit;
  for Index := AFactory.LastRunner.Written.Count - 1 downto 0 do
    if DecodeRequest(AFactory.LastRunner.Written[Index], Request, Reason) and
      (Request.Kind = lrkOutline) then
      Exit(Request.Correlation);
end;

procedure TControllerTests.AnEmptyOutlineAnswerClearsTheOutline;
var
  Before: QWord;
  MemberPath: string;
  Response: TTyLangResponse;
begin
  MemberPath := WriteSource('empty_target.pas',
    'unit empty_target;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue('the target opens', FController.OpenFile(MemberPath));
  Response := Default(TTyLangResponse);
  Response.AddItem('TGone', 'Type(TObject)', MemberPath, 4, 5, 0);
  FController.SetOutlineForTest(MemberPath, FController.Document.Version,
    Response.Items);
  Before := FController.OutlineRevision;
  Response := Default(TTyLangResponse);
  Response.Outcome := loEmpty;
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  AssertEquals('an empty answer leaves no symbols', 0,
    Length(FController.Outline));
  AssertTrue('and the views hear of it',
    FController.OutlineRevision > Before);
end;

procedure TControllerTests.SwitchingDocumentsDropsTheOtherFilesOutline;
var
  Before: QWord;
  First, Second: string;
  Response: TTyLangResponse;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  First := FController.Project.Units[0].Path;
  AssertTrue('a project unit must open', FController.OpenFile(First));
  FController.Poll;
  Response := Default(TTyLangResponse);
  Response.AddItem('TFirst', 'Type(TObject)', First, 4, 5, 0);
  FController.SetOutlineForTest(First, FController.Document.Version,
    Response.Items);
  Before := FController.OutlineRevision;
  Second := WriteSource('other_program.lpr',
    'program other_program;'#10'begin'#10'end.'#10);
  AssertTrue('another file opens', FController.OpenFile(Second));
  FController.Poll;
  AssertEquals('the other file''s symbols go before any answer comes', 0,
    Length(FController.Outline));
  AssertEquals('the outline belongs to the active file', Second,
    FController.OutlineForPath);
  AssertTrue('and the views hear of it',
    FController.OutlineRevision > Before);
end;

procedure TControllerTests.ReturningToAFileShowsItsOutlineAtOnce;
var
  Asked, AskedSecond: Int64;
  First, Second: string;
  Response: TTyLangResponse;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  First := FController.Project.Units[0].Path;
  AssertTrue('a project unit must open', FController.OpenFile(First));
  FController.Poll;
  Asked := LastOutlineCorrelation(FProcesses);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.Correlation := Asked;
  Response.AddItem('TFirst', 'Type(TObject)', First, 4, 5, 0);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  Second := WriteSource('other_program.lpr',
    'program other_program;'#10'begin'#10'end.'#10);
  AssertTrue('another file opens', FController.OpenFile(Second));
  FController.Poll;
  AskedSecond := LastOutlineCorrelation(FProcesses);
  AssertTrue('the other file is asked about', AskedSecond > Asked);
  AssertTrue('the first file comes back',
    FController.ActivateDocument(FController.Documents.IndexOfPath(First)));
  AssertEquals('with the outline it had', 1, Length(FController.Outline));
  AssertEquals('its own', First, FController.OutlineForPath);
  FController.Poll;
  AssertEquals('and nothing is asked again', AskedSecond,
    LastOutlineCorrelation(FProcesses));
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.Correlation := AskedSecond;
  Response.AddItem('OtherOne', 'procedure', Second, 1, 1, 0);
  Response.AddItem('OtherTwo', 'procedure', Second, 2, 1, 0);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  AssertEquals('a late answer about the other file is not shown', 1,
    Length(FController.Outline));
end;

procedure TControllerTests.AFileChangedSinceIsOutlinedAgain;
var
  Asked: Int64;
  First: string;
  Response: TTyLangResponse;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  First := FController.Project.Units[0].Path;
  AssertTrue('a project unit must open', FController.OpenFile(First));
  FController.Poll;
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.Correlation := LastOutlineCorrelation(FProcesses);
  Response.AddItem('TFirst', 'Type(TObject)', First, 4, 5, 0);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  AssertTrue('the file closes', FController.CloseDocument(
    FController.Documents.IndexOfPath(First)));
  FController.Poll;
  Asked := LastOutlineCorrelation(FProcesses);
  WriteTestFile(First, 'unit replaced;'#10'interface'#10 +
    'implementation'#10'end.'#10);
  AssertTrue('and opens with other text', FController.OpenFile(First));
  FController.Poll;
  AssertEquals('the old outline does not come back', 0,
    Length(FController.Outline));
  AssertTrue('the new text is asked about',
    LastOutlineCorrelation(FProcesses) > Asked);
end;

procedure TControllerTests.AnOutlineAnswerToAnEarlierRequestIsIgnored;
var
  Asked: Int64;
  Path: string;
  Response: TTyLangResponse;
begin
  AssertTrue('the corpus project must open',
    FController.OpenProject(CopyCorpusProject));
  Path := FController.Project.Units[0].Path;
  AssertTrue('a project unit must open', FController.OpenFile(Path));
  FController.Poll;
  Asked := LastOutlineCorrelation(FProcesses);
  AssertTrue('an outline was asked for', Asked > 0);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.Correlation := Asked + 1000;
  Response.AddItem('TLate', 'Type(TObject)', Path, 4, 5, 0);
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  AssertEquals('an answer to another request is not shown', 0,
    Length(FController.Outline));
  Response.Correlation := Asked;
  FController.HandleLanguageResponse(nil, lrkOutline, Response);
  AssertEquals('the answer to this request is', 1,
    Length(FController.Outline));
end;

procedure TControllerTests.FpdocSkeletonThroughController;
var
  DocIndex: Integer;
  Error: string;
  Node: TTyFpdocNode;
  Symbol: TTySymbolId;
  XmlPath: string;
begin
  XmlPath := WriteSource('refs_target.xml',
    '<?xml version="1.0" encoding="utf-8"?>'#10 +
    '<package name="pkg-refs">'#10 +
    '  <module name="refs_target">'#10 +
    '    <element name="TRefsTarget">'#10 +
    '      <short>The target type.</short>'#10 +
    '      <descr>Holds it.</descr>'#10 +
    '    </element>'#10 +
    '  </module>'#10 +
    '</package>'#10);
  DocIndex := FController.OpenFpdocDocument(XmlPath, Error);
  AssertTrue('the fpdoc document opens: ' + Error, DocIndex >= 0);
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  FController.FpdocDocument(DocIndex).RegisterSymbol(Symbol);
  AssertTrue('the skeleton inserts: ' + Error,
    FController.FpdocInsertSkeleton(DocIndex, Symbol, Error));
  AssertTrue('the node maps after the versioned edit',
    FController.FpdocDocument(DocIndex).FindNode('TRefsTarget.Wanted',
    Node));
end;

procedure TControllerTests.WorkerLookupReplyLandsAsViewableContent;
var
  Correlation: Int64;
  Error: string;
  Reply: TTyDocResponse;
  Session: Integer;
  Symbol: TTySymbolId;
begin
  Session := FController.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  AssertTrue('the lookup issues without blocking',
    FController.RequestHelpLookup(Session, Symbol, Error));
  AssertFalse('no viewer opens before the worker answers',
    FController.HelpSession(Session).HasActive);
  Correlation := LastRequestCorrelation;
  AssertTrue('the lookup carries a correlation', Correlation > 0);
  Reply := Default(TTyDocResponse);
  Reply.Outcome := doOk;
  Reply.Correlation := Correlation;
  Reply.Generation := 0;
  Reply.AddItem(Symbol.QualifiedPascalName, 'documented in src-workspace',
    '', 0, 0, 0);
  FProcesses.LastRunner.QueueChunk(UTF8String(Reply.Encode + #10));
  FController.Poll;
  AssertTrue('the worker reply lands as viewable content',
    FController.HelpSession(Session).HasActive);
  AssertEquals('the reply source opens', 'src-workspace',
    FController.HelpSession(Session).Active.Source.SourceId);
end;

procedure TControllerTests.WorkerLookupWithoutPrefixedItemsFallsBackVisibly;
var
  Correlation: Int64;
  Error: string;
  Reply: TTyDocResponse;
  Session: Integer;
  Symbol: TTySymbolId;
begin
  Session := FController.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  AssertTrue('the lookup issues without blocking',
    FController.RequestHelpLookup(Session, Symbol, Error));
  Correlation := LastRequestCorrelation;
  AssertTrue('the lookup carries a correlation', Correlation > 0);
  Reply := Default(TTyDocResponse);
  Reply.Outcome := doOk;
  Reply.Correlation := Correlation;
  Reply.Generation := 0;
  Reply.AddItem(Symbol.QualifiedPascalName,
    'free text without a source prefix', '', 0, 0, 0);
  FProcesses.LastRunner.QueueChunk(UTF8String(Reply.Encode + #10));
  FController.Poll;
  AssertFalse('a prefix-free reply opens no viewer',
    FController.HelpSession(Session).HasActive);
  AssertTrue('the reply lands on the fallback chain',
    FController.HelpSession(Session).Fallbacks <> []);
  AssertTrue('the fallback is visible on the output: ' +
    FOutputSurface.Rows.Text,
    Pos('fallback offers', FOutputSurface.Rows.Text) > 0);
end;

procedure TControllerTests.WorkerLookupAmbiguousRoutesChoiceVisibly;
var
  Correlation: Int64;
  Error: string;
  Reply: TTyDocResponse;
  Session: Integer;
  Symbol: TTySymbolId;
begin
  Session := FController.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  AssertTrue('the lookup issues without blocking',
    FController.RequestHelpLookup(Session, Symbol, Error));
  Correlation := LastRequestCorrelation;
  AssertTrue('the lookup carries a correlation', Correlation > 0);
  Reply := Default(TTyDocResponse);
  Reply.Outcome := doOk;
  Reply.Correlation := Correlation;
  Reply.Generation := 0;
  Reply.AddItem(Symbol.QualifiedPascalName, 'documented in src-workspace',
    '', 0, 0, 0);
  Reply.AddItem(Symbol.QualifiedPascalName, 'documented in src-rtl-cached',
    '', 0, 0, 0);
  FProcesses.LastRunner.QueueChunk(UTF8String(Reply.Encode + #10));
  FController.Poll;
  AssertFalse('two sources open no viewer directly',
    FController.HelpSession(Session).HasActive);
  AssertTrue('ambiguity raises a qualified choice',
    FController.HelpSession(Session).HasChoice);
  AssertTrue('the choice is visible on the output: ' +
    FOutputSurface.Rows.Text,
    Pos('needs a qualified choice', FOutputSurface.Rows.Text) > 0);
end;

procedure TControllerTests.NonLookupKindDropsWithoutOpening;
var
  Correlation: Int64;
  Error: string;
  Reply: TTyDocResponse;
  Session: Integer;
  Symbol: TTySymbolId;
begin
  Session := FController.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TRefsTarget.Wanted';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'refs_target';
  Symbol.PackageId := 'pkg-refs';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  AssertTrue('the lookup issues without blocking',
    FController.RequestHelpLookup(Session, Symbol, Error));
  Correlation := LastRequestCorrelation;
  AssertTrue('the lookup carries a correlation', Correlation > 0);
  Reply := Default(TTyDocResponse);
  Reply.Outcome := doOk;
  Reply.Correlation := Correlation;
  Reply.Generation := 0;
  Reply.AddItem(Symbol.QualifiedPascalName, 'documented in src-workspace',
    '', 0, 0, 0);
  FController.HandleDocResponse(nil, drkSearch, Reply);
  AssertFalse('a mismatched kind opens nothing',
    FController.HelpSession(Session).HasActive);
  FController.HandleDocResponse(nil, drkLookup, Reply);
  AssertTrue('the matching kind still opens after the drop',
    FController.HelpSession(Session).HasActive);
  AssertEquals('the reply source opens', 'src-workspace',
    FController.HelpSession(Session).Active.Source.SourceId);
end;

procedure TControllerTests.DiagnosticLineExplainsThroughController;
var
  Error: string;
  Help: TTyDiagnosticHelp;
begin
  FController.ToolchainDiscoveryFinished(True);
  AssertTrue('a stable-code diagnostic explains',
    FController.ExplainDiagnosticLine(
    'refs_target.pas(10,14) Error: (E2003) Undeclared identifier "Foo"',
    Help, Error));
  AssertEquals('the error stays empty on success', '', Error);
  AssertTrue('stable-code help is offered', Help.HasHelp);
  AssertEquals('the stable code carries the basis', Ord(dbStableCode),
    Ord(Help.Basis));
  AssertTrue('the basis names the code: ' + Help.BasisDetail,
    Pos('E2003', Help.BasisDetail) > 0);
  AssertTrue('the basis names the toolchain: ' + Help.BasisDetail,
    Pos('3.2.2', Help.BasisDetail) > 0);
  AssertEquals('the original text is preserved byte-identical',
    'refs_target.pas(10,14) Error: (E2003) Undeclared identifier "Foo"',
    Help.OriginalText);
  AssertFalse('a non-diagnostic line explains nothing',
    FController.ExplainDiagnosticLine('just some output', Help, Error));
  AssertTrue('the refusal names the line: ' + Error,
    Pos('not a compiler diagnostic', Error) > 0);
end;

procedure TControllerTests.FpdocBuildPassesArgumentsAndWorkDir;
var
  BuildIndex: Integer;
  Error: string;
begin
  BuildIndex := FController.StartFpdocBuild('C:\fake\fpdoc.exe',
    ['--package=pkg-refs', '--output=refs.xhtml'], FTempDir, Error);
  AssertTrue('the fpdoc build starts: ' + Error, BuildIndex >= 0);
  AssertEquals('two arguments reach the tool', 2,
    Length(FProcesses.LastRunner.Spec.Arguments));
  AssertEquals('the first argument passes through', '--package=pkg-refs',
    FProcesses.LastRunner.Spec.Arguments[0]);
  AssertEquals('the second argument passes through', '--output=refs.xhtml',
    FProcesses.LastRunner.Spec.Arguments[1]);
  AssertEquals('the working directory passes through', FTempDir,
    FProcesses.LastRunner.Spec.WorkingDirectory);
end;

procedure TControllerTests.FpdocBuildRunsOnProcessSeamAlongsideTasks;
var
  BuildIndex: Integer;
  BuildRunner: TFakeProcessRunner;
  Error: string;
  Task: TTyTask;
  TaskRunner: TFakeProcessRunner;
begin
  BuildIndex := FController.StartFpdocBuild('C:\fake\fpdoc.exe', [], '',
    Error);
  AssertTrue('the fpdoc build starts: ' + Error, BuildIndex >= 0);
  FController.FpdocBuild(BuildIndex).RegisterNode('TRefsTarget.Wanted');
  BuildRunner := FProcesses.LastRunner;
  Task := Default(TTyTask);
  Task.Name := 'docs';
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  FController.AddTask(Task);
  AssertTrue('the task starts beside the build',
    FController.RunTask('docs', Error));
  TaskRunner := FProcesses.LastRunner;
  AssertTrue('two runners serve two seams', BuildRunner <> TaskRunner);
  BuildRunner.QueueChunk(
    'refs_target.pas(10,14) Error: element "TRefsTarget.Wanted" has no description' +
    #10);
  BuildRunner.QueueExit(1);
  TaskRunner.QueueChunk('hello-task-line' + #10);
  TaskRunner.QueueExit(0);
  FController.Poll;
  AssertTrue('the build observes its exit',
    FController.FpdocBuild(BuildIndex).ExitObserved);
  AssertEquals('the build failure names the node', 1,
    Length(FController.FpdocBuild(BuildIndex).Failures));
  AssertEquals('the failing node travels with the failure', 'TRefsTarget.Wanted',
    FController.FpdocBuild(BuildIndex).Failures[0].NodeName);
  AssertTrue('the task observes its exit beside the build',
    FController.TaskRuns[FController.TaskRunCount - 1].ExitObserved);
end;

procedure TControllerTests.HelpSessionHasOwnedShutdown;
var
  Session: Integer;
begin
  AssertEquals('no help session is owned at start', 0,
    FController.HelpSessionCount);
  Session := FController.StartHelpSession;
  AssertEquals('one help session is owned', 1, FController.HelpSessionCount);
  FController.CloseHelpSession(Session);
  AssertEquals('the owned shutdown leaves no session', 0,
    FController.HelpSessionCount);
end;

procedure TControllerTests.FpdocDocumentHasOwnedShutdown;
var
  DocIndex: Integer;
  Error: string;
  XmlPath: string;
begin
  XmlPath := WriteSource('owned.xml',
    '<?xml version="1.0" encoding="utf-8"?>'#10 +
    '<package name="pkg-refs">'#10 +
    '  <module name="refs_target">'#10 +
    '  </module>'#10 +
    '</package>'#10);
  DocIndex := FController.OpenFpdocDocument(XmlPath, Error);
  AssertTrue('the fpdoc document opens: ' + Error, DocIndex >= 0);
  AssertEquals('one fpdoc document is owned', 1,
    FController.FpdocDocumentCount);
  FController.CloseFpdocDocument(DocIndex);
  AssertEquals('the owned shutdown leaves no document', 0,
    FController.FpdocDocumentCount);
end;

procedure TControllerTests.FpdocBuildHasOwnedShutdown;
var
  BuildIndex: Integer;
  Error: string;
begin
  BuildIndex := FController.StartFpdocBuild('C:\fake\fpdoc.exe', [], '',
    Error);
  AssertTrue('the fpdoc build starts: ' + Error, BuildIndex >= 0);
  AssertEquals('one fpdoc build is owned', 1, FController.FpdocBuildCount);
  FController.CloseFpdocBuild(BuildIndex);
  AssertEquals('the owned shutdown leaves no build', 0,
    FController.FpdocBuildCount);
end;

procedure TControllerTests.MergeSessionHasOwnedShutdown;
var
  Error: string;
  Snapshot: TTyRepositorySnapshot;
begin
  Snapshot := TTyRepositorySnapshot.Create(FTempDir, '', 'head-oid',
    'main', False, 'index-1', 'scan-1', nil, nil, nil, 0, 0, '', nil,
    Now);
  try
    AssertTrue('the merge session begins',
      FController.BeginMerge(Snapshot, 'notes.txt', 'base', 'ours',
      'theirs', Error));
    AssertEquals('one merge session is owned', 1,
      FController.MergeSessionCount);
    AssertTrue('the owned shutdown closes it',
      FController.CloseMergeSession(0));
    AssertEquals('no merge session is orphaned', 0,
      FController.MergeSessionCount);
  finally
    Snapshot.Free;
  end;
end;

procedure TControllerTests.ATypeIsFoundInTheUnitsOfItsPackage;
begin
  WriteSource('gauges.lpk', '<CONFIG><Package Version="5">' +
    '<Name Value="gauges"/><Files><Item><Filename Value="gauge.pas"/>' +
    '<UnitName Value="gauge"/></Item><Item>' +
    '<Filename Value="gaugetypes.pas"/><UnitName Value="gaugetypes"/>' +
    '</Item></Files></Package></CONFIG>');
  WriteSource('gauge.pas', 'unit gauge;'#10'interface'#10 +
    'uses Classes, gaugetypes;'#10'type'#10 +
    '  TGaugeEvent = procedure(ALevel: gaugetypes.TLevel) of object;'#10 +
    'implementation'#10'end.'#10);
  WriteSource('gaugetypes.pas', 'unit gaugetypes;'#10'interface'#10 +
    'type'#10'  TLevel = type Integer;'#10'implementation'#10'end.'#10);
  AssertTrue('the package opens',
    FController.OpenPackage(SourcePath('gauges.lpk')));
  AssertEquals('in the unit itself', 'gauge',
    FController.UnitOfType('TGaugeEvent', 'gauge', 'gauges'));
  AssertEquals('in a unit it uses', 'gaugetypes',
    FController.UnitOfType('TLevel', 'gauge', 'gauges'));
  AssertEquals('or nowhere', '',
    FController.UnitOfType('TNowhere', 'gauge', 'gauges'));
  AssertEquals('without a unit there is nothing to search', '',
    FController.UnitOfType('TLevel', '', 'gauges'));
end;

procedure TControllerTests.StartCenterCreateEntriesNameCatalogRoute;
var
  Route: TTyTemplateManifest;
begin
  AssertEquals('the template entry names its action', 'Create from Template',
    StartCenterEntryName(tseCreateFromTemplate));
  AssertEquals('the first-run entry names its action',
    'Create TyControls Project',
    StartCenterEntryName(tseCreateTyControlsProject));
  Route := FController.TemplateCatalog.FindById(
    BuiltinVisualApplicationId);
  AssertTrue('the first-run route exists in the catalog',
    Assigned(Route));
  AssertTrue('the visual route is live with a Designer Host',
    Route.IsAvailable);
  AssertTrue('no visual refusal remains',
    Route.UnavailableReason = '');
end;

procedure TControllerTests.SplitActiveViewKeepsOneDocumentWithThreeViews;
var
  FirstId, SecondId, ThirdId: Integer;
begin
  WriteSource('multi.pas', 'program multi;'#10'begin'#10'end.'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('multi.pas')));
  AssertEquals('one document is open', 1, FController.Documents.Count);
  AssertEquals('opening shows one view', 1, FController.ActiveViewCount);
  FirstId := FController.ActiveViewId(0);
  SecondId := FController.SplitActiveView;
  ThirdId := FController.SplitActiveView;
  AssertEquals('two splits yield three views', 3, FController.ActiveViewCount);
  AssertTrue('view ids are distinct',
    (FirstId <> SecondId) and (SecondId <> ThirdId) and
    (FirstId <> ThirdId));
  AssertEquals('splits address views never documents', 1,
    FController.Documents.Count);
end;

procedure TControllerTests.ActiveViewEditConvergesOneVersionWithOneUndoEntry;
var
  BaseVersion: QWord;
  FirstId, SecondId, ThirdId: Integer;
  NewText: UnicodeString;
begin
  WriteSource('multi.pas', 'program multi;'#10'begin'#10'end.'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('multi.pas')));
  FController.SplitActiveView;
  FController.SplitActiveView;
  AssertEquals('three views are open', 3, FController.ActiveViewCount);
  FirstId := FController.ActiveViewId(0);
  SecondId := FController.ActiveViewId(1);
  ThirdId := FController.ActiveViewId(2);
  BaseVersion := FController.Document.Version;
  NewText := UnicodeString('program multi;'#10'begin'#10'writeln(1);'#10'end.'#10);
  FController.CommitActiveViewEdit(FirstId, NewText);
  AssertEquals('one platform edit bumps the version exactly once',
    BaseVersion + 1, FController.Document.Version);
  AssertEquals('one platform edit appends one undo entry', 2,
    FController.ActiveUndoHistoryCount);
  AssertTrue('the document converges', FController.Document.Text = NewText);
  AssertTrue('the first view converges',
    FController.ActiveViewText(FirstId) = NewText);
  AssertTrue('the second view converges',
    FController.ActiveViewText(SecondId) = NewText);
  AssertTrue('the third view converges',
    FController.ActiveViewText(ThirdId) = NewText);
  AssertTrue('undo is offered', FController.CanUndoActiveView);
  AssertFalse('redo is not offered', FController.CanRedoActiveView);
end;

procedure TControllerTests.CloseActiveViewKeepsDocumentAlive;
var
  BaseVersion: QWord;
  FirstId, SurvivorId: Integer;
  NextText: UnicodeString;
begin
  WriteSource('multi.pas', 'program multi;'#10'begin'#10'end.'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('multi.pas')));
  FController.SplitActiveView;
  FController.SplitActiveView;
  AssertEquals('three views are open', 3, FController.ActiveViewCount);
  FirstId := FController.ActiveViewId(0);
  AssertTrue('view close succeeds', FController.CloseActiveView(FirstId));
  AssertEquals('two views remain', 2, FController.ActiveViewCount);
  AssertEquals('the document stays open', 1, FController.Documents.Count);
  AssertNotNull('the document outlives its closed view', FController.Document);
  SurvivorId := FController.ActiveViewId(0);
  BaseVersion := FController.Document.Version;
  NextText := UnicodeString('program multi;'#10'begin'#10'writeln(2);'#10'end.'#10);
  FController.CommitActiveViewEdit(SurvivorId, NextText);
  AssertEquals('the surviving view still commits exactly once',
    BaseVersion + 1, FController.Document.Version);
  AssertTrue('the surviving view sees its own commit',
    FController.ActiveViewText(SurvivorId) = NextText);
end;

procedure TControllerTests.FirstEditorTypingAppendsOneUndoEntry;
var
  BaseVersion: QWord;
  TypedText: UnicodeString;
begin
  WriteSource('typed.pas', 'program typed;'#10'begin'#10'end.'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('typed.pas')));
  AssertEquals('opening shows one undo entry', 1,
    FController.ActiveUndoHistoryCount);
  BaseVersion := FController.Document.Version;
  TypedText := UnicodeString('program typed;'#10'begin'#10'writeln(1);'#10'end.'#10);
  FEditorSurface.SimulateUserEdit(TypedText);
  AssertEquals('one first-editor edit bumps the version exactly once',
    BaseVersion + 1, FController.Document.Version);
  AssertEquals('one first-editor edit appends one undo entry', 2,
    FController.ActiveUndoHistoryCount);
  AssertTrue('the document converges', FController.Document.Text = TypedText);
  AssertTrue('undo is offered', FController.CanUndoActiveView);
end;

procedure TControllerTests.RefreshActiveEditorPushesDocumentText;
var
  BaseHistory: Integer;
  BehindText: UnicodeString;
begin
  WriteSource('typed.pas', 'program typed;'#10'begin'#10'end.'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('typed.pas')));
  BaseHistory := FController.ActiveUndoHistoryCount;
  BehindText := UnicodeString('program typed;'#10'begin'#10'writeln(1);'#10'end.'#10);
  FController.Document.ReplaceText(BehindText);
  AssertTrue('the surface lags behind the document',
    FEditorSurface.Text <> BehindText);
  FController.RefreshActiveEditor;
  AssertTrue('the refresh pushes the document text',
    FEditorSurface.Text = BehindText);
  AssertEquals('the refresh records no undo entry', BaseHistory,
    FController.ActiveUndoHistoryCount);
end;

procedure TControllerTests.SaveAfterFirstEditorTypingKeepsHistoryAndClearsModified;
var
  HistoryAfterTyping: Integer;
  TypedText: UnicodeString;
begin
  WriteSource('typed.pas', 'program typed;'#10'begin'#10'end.'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('typed.pas')));
  TypedText := UnicodeString('program typed;'#10'begin'#10'writeln(1);'#10'end.'#10);
  FEditorSurface.SimulateUserEdit(TypedText);
  HistoryAfterTyping := FController.ActiveUndoHistoryCount;
  AssertEquals('typing appends one undo entry', 2, HistoryAfterTyping);
  AssertTrue('typing marks the document modified',
    FController.Document.Modified);
  AssertTrue('the typed document saves', FController.Save);
  AssertEquals('saving keeps the undo history', HistoryAfterTyping,
    FController.ActiveUndoHistoryCount);
  AssertFalse('saving clears the modified flag',
    FController.Document.Modified);
  AssertTrue('undo is still offered after save',
    FController.CanUndoActiveView);
end;

procedure TControllerTests.DirtyExternalChangeRoutesToReconcilerWithoutPrompt;
var
  BaseBytes, RemoteBytes: RawByteString;
  ExpectedText: UnicodeString;
  LocalText: UnicodeString;
  Outcome: TTyReconcileResult;
  PromptsBefore: Integer;
  ViewId: Integer;
begin
  BaseBytes := 'one'#10'two'#10'three'#10'four'#10'five'#10;
  LocalText := UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10);
  RemoteBytes := 'one'#10'two'#10'three'#10'FOUR'#10'five'#10;
  ExpectedText := UnicodeString('one'#10'TWO'#10'three'#10'FOUR'#10'five'#10);
  WriteSource('merge.txt', BaseBytes);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('merge.txt')));
  ViewId := FController.ActiveViewId(0);
  FController.CommitActiveViewEdit(ViewId, LocalText);
  WriteSource('merge.txt', RemoteBytes);
  AssertTrue('the dirty document sees the external write',
    FController.Document.ExternallyChanged);
  AssertTrue('the dirty external change needs reconciliation',
    FController.ActiveNeedsReconciliation);
  PromptsBefore := FDialogs.UnsavedPrompts;
  Outcome := FController.ReconcileActiveDocument(BaseBytes, RemoteBytes);
  AssertEquals('disjoint edits merge', Ord(rsMerged), Ord(Outcome.Status));
  AssertTrue('the merge plants no markers',
    Pos('<<<<<<<', string(Outcome.MergedText)) = 0);
  FController.CommitActiveReconciliation(Outcome);
  AssertTrue('commit converges the text',
    FController.Document.Text = ExpectedText);
  AssertFalse('commit clears the modified flag', FController.Document.Modified);
  AssertFalse('commit rebaselines the disk',
    FController.Document.ExternallyChanged);
  AssertTrue('commit converges the disk',
    ReadTestFile(SourcePath('merge.txt')) = RawByteString(ExpectedText));
  AssertEquals('reconciliation asks no destructive prompt', PromptsBefore,
    FDialogs.UnsavedPrompts);
end;

procedure TControllerTests.ACleanDocumentChangedOnDiskIsChanged;
var
  Change: TTyExternalChange;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  AssertEquals('an untouched file is no change', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
  WriteSource('notes.txt', 'pulled bytes');
  Change := FController.ActiveExternalChange;
  AssertEquals('a clean document whose bytes differ is changed',
    Ord(eckChanged), Ord(Change.Kind));
  AssertEquals('the change names its file', SourcePath('notes.txt'),
    Change.Path);
  AssertEquals('only a conflict has a line', 0, Change.ConflictLine);
end;

procedure TControllerTests.NonOverlappingEditsAreMergeable;
begin
  WriteSource('merge.txt', 'one'#10'two'#10'three'#10'four'#10'five'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('merge.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  WriteSource('merge.txt', 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  AssertEquals('edits on different lines can merge', Ord(eckMergeable),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.OverlappingEditsConflictAtTheirLine;
var
  Change: TTyExternalChange;
begin
  WriteSource('clash.txt', 'one'#10'two'#10'three'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('clash.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10));
  WriteSource('clash.txt', 'one'#10'DEUX!'#10'three'#10);
  Change := FController.ActiveExternalChange;
  AssertEquals('edits on one line conflict', Ord(eckConflict),
    Ord(Change.Kind));
  AssertEquals('the conflict names the first clashing line', 2,
    Change.ConflictLine);
end;

procedure TControllerTests.ADeletedFileIsDeleted;
begin
  WriteSource('gone.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('gone.txt')));
  AssertTrue('the file is removed', DeleteFile(SourcePath('gone.txt')));
  AssertEquals('a clean document whose file is gone is deleted',
    Ord(eckDeleted), Ord(FController.ActiveExternalChange.Kind));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('edited'));
  AssertEquals('an edited document whose file is gone is deleted too',
    Ord(eckDeleted), Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.KeepHidesTheChangeUntilTheFileChangesAgain;
begin
  WriteSource('keep.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('keep.txt')));
  WriteSource('keep.txt', 'first change');
  AssertEquals('the change shows', Ord(eckChanged),
    Ord(FController.ActiveExternalChange.Kind));
  FController.KeepActiveDocument;
  AssertEquals('keeping hides it', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
  AssertEquals('it stays hidden on the next look', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
  WriteSource('keep.txt', 'a second and longer change');
  AssertEquals('another write shows it again', Ord(eckChanged),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.MergeAppliesBothSidesAndSaves;
var
  ErrorText: string;
begin
  WriteSource('merge.txt', 'one'#10'two'#10'three'#10'four'#10'five'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('merge.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  WriteSource('merge.txt', 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  AssertEquals('the edits merge', Ord(eckMergeable),
    Ord(FController.ActiveExternalChange.Kind));
  AssertTrue('the merge is accepted',
    FController.MergeActiveExternalChange(ErrorText));
  AssertEquals('there is no error', '', ErrorText);
  AssertTrue('both sides are in the text',
    FController.Document.Text =
      UnicodeString('one'#10'TWO'#10'three'#10'FOUR'#10'five'#10));
  AssertFalse('the merge saved', FController.Document.Modified);
  AssertTrue('both sides are on disk',
    ReadTestFile(SourcePath('merge.txt')) =
      'one'#10'TWO'#10'three'#10'FOUR'#10'five'#10);
  AssertEquals('nothing is left to ask', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.AnUnchangedStampIsNotAChange;
var
  Old, Fresh: TTyDiskStamp;
begin
  Old.Exists := True;
  Old.Size := 10;
  Old.Modified := 1000;
  Fresh := Old;
  AssertFalse('the same stamp is no change', DiskStampChanged(Old, Fresh));
  Fresh.Size := 11;
  AssertTrue('another size is a change', DiskStampChanged(Old, Fresh));
  Fresh := Old;
  Fresh.Modified := 1001;
  AssertTrue('another time is a change', DiskStampChanged(Old, Fresh));
  Fresh := Old;
  Fresh.Exists := False;
  AssertTrue('a vanished file is a change', DiskStampChanged(Old, Fresh));
  AssertFalse('two missing files are the same',
    DiskStampChanged(Fresh, Fresh));
end;

procedure TControllerTests.KeepMineLetsTheNextSaveOverwrite;
begin
  WriteSource('mine.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('mine.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('my edit'));
  WriteSource('mine.txt', 'their longer edit');
  AssertEquals('the change shows', Ord(eckConflict),
    Ord(FController.ActiveExternalChange.Kind));
  FController.KeepActiveDocument;
  AssertTrue('the save goes through', FController.Save);
  AssertTrue('my text is on disk',
    ReadTestFile(SourcePath('mine.txt')) = 'my edit');
  AssertEquals('nothing is left to ask', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.ASaveWithoutKeepMineStillRefuses;
begin
  WriteSource('mine.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('mine.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('my edit'));
  WriteSource('mine.txt', 'their longer edit');
  AssertFalse('the save is refused', FController.Save);
  AssertTrue('their text is still on disk',
    ReadTestFile(SourcePath('mine.txt')) = 'their longer edit');
  FController.KeepActiveDocument;
  WriteSource('mine.txt', 'and an even longer edit of theirs');
  AssertFalse('a file that changed again refuses the save', FController.Save);
end;

procedure TControllerTests.ReloadLoadsTheDiskTextIntoACleanDocument;
var
  ErrorText: string;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  WriteSource('notes.txt', 'pulled bytes');
  AssertTrue('the reload works',
    FController.ReloadActiveDocument(ErrorText));
  AssertEquals('there is no error', '', ErrorText);
  AssertEquals('the disk text is loaded', 'pulled bytes',
    string(FController.Document.Text));
  AssertFalse('the document is clean', FController.Document.Modified);
  AssertEquals('nothing is left to ask', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.DiscardAndReloadDropsMyEdits;
var
  ErrorText: string;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('my edit'));
  WriteSource('notes.txt', 'pulled bytes');
  AssertTrue('the reload works',
    FController.ReloadActiveDocument(ErrorText));
  AssertEquals('the disk text replaces my edit', 'pulled bytes',
    string(FController.Document.Text));
  AssertFalse('the document is clean', FController.Document.Modified);
  AssertEquals('the undo history starts again', 1,
    FController.ActiveUndoHistoryCount);
  AssertEquals('nothing is left to ask', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.TheDiskIsReadOnlyWhenTheStampChanges;
var
  Reads: Integer;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  FController.ActiveExternalChange;
  Reads := FController.ExternalChangeReadCountForTest;
  FController.ActiveExternalChange;
  FController.ActiveExternalChange;
  AssertEquals('an idle file is not read again', Reads,
    FController.ExternalChangeReadCountForTest);
  WriteSource('notes.txt', 'pulled bytes');
  FController.ActiveExternalChange;
  AssertEquals('a changed stamp reads the file once', Reads + 1,
    FController.ExternalChangeReadCountForTest);
  FController.ActiveExternalChange;
  AssertEquals('and not again', Reads + 1,
    FController.ExternalChangeReadCountForTest);
end;

procedure TControllerTests.AMergeOverAConflictIsRefusedWithItsLine;
var
  ErrorText: string;
begin
  WriteSource('clash.txt', 'one'#10'two'#10'three'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('clash.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10));
  WriteSource('clash.txt', 'one'#10'DEUX!'#10'three'#10);
  AssertFalse('a conflict does not merge',
    FController.MergeActiveExternalChange(ErrorText));
  AssertTrue('the refusal names the line', Pos('line 2', ErrorText) > 0);
  AssertTrue('their text is still on disk',
    ReadTestFile(SourcePath('clash.txt')) = 'one'#10'DEUX!'#10'three'#10);
end;

procedure TControllerTests.AReopenedDocumentDoesNotInheritAStaleChange;
begin
  WriteSource('notes.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('notes.txt')));
  WriteSource('notes.txt', 'pulled bytes');
  AssertEquals('the change shows', Ord(eckChanged),
    Ord(FController.ActiveExternalChange.Kind));
  AssertTrue('the document closes', FController.CloseDocument(0));
  AssertTrue('the file opens again',
    FController.OpenFile(SourcePath('notes.txt')));
  AssertEquals('a freshly loaded document has no change', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.KeepOnOneFileSurvivesVisitingAnother;
begin
  WriteSource('a.txt', 'baseline a');
  WriteSource('b.txt', 'baseline b');
  AssertTrue('a opens', FController.OpenFile(SourcePath('a.txt')));
  WriteSource('a.txt', 'a changed on disk');
  AssertEquals('a shows its change', Ord(eckChanged),
    Ord(FController.ActiveExternalChange.Kind));
  FController.KeepActiveDocument;
  AssertTrue('b opens', FController.OpenFile(SourcePath('b.txt')));
  WriteSource('b.txt', 'b changed on disk');
  AssertEquals('b shows its change', Ord(eckChanged),
    Ord(FController.ActiveExternalChange.Kind));
  AssertTrue('a is active again', FController.ActivateDocument(
    FController.Documents.IndexOfPath(SourcePath('a.txt'))));
  AssertEquals('a stays kept', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
  WriteSource('a.txt', 'a changed on disk once more');
  AssertEquals('a changing again shows it', Ord(eckChanged),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.AKeepOnAnotherFileLeavesMineAlone;
begin
  WriteSource('a.txt', 'baseline a');
  WriteSource('b.txt', 'baseline b');
  AssertTrue('a opens', FController.OpenFile(SourcePath('a.txt')));
  WriteSource('a.txt', 'a changed on disk');
  FController.ActiveExternalChange;
  FController.KeepActiveDocument;
  AssertTrue('b opens', FController.OpenFile(SourcePath('b.txt')));
  WriteSource('b.txt', 'b changed on disk');
  FController.ActiveExternalChange;
  FController.KeepActiveDocument;
  AssertEquals('b is kept', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
  AssertTrue('a is active again', FController.ActivateDocument(
    FController.Documents.IndexOfPath(SourcePath('a.txt'))));
  AssertEquals('a is still kept', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
  AssertTrue('b is active again', FController.ActivateDocument(
    FController.Documents.IndexOfPath(SourcePath('b.txt'))));
  AssertEquals('and so is b', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.KeepMineOnADeletedCleanFileWritesItBack;
begin
  WriteSource('gone.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('gone.txt')));
  AssertTrue('the file is removed', DeleteFile(SourcePath('gone.txt')));
  AssertEquals('it is deleted', Ord(eckDeleted),
    Ord(FController.ActiveExternalChange.Kind));
  FController.KeepActiveDocument;
  AssertTrue('a save is offered', FController.CanSave);
  AssertTrue('the save goes through', FController.Save);
  AssertTrue('the file is back',
    FileExists(SourcePath('gone.txt')));
  AssertTrue('with the buffer text',
    ReadTestFile(SourcePath('gone.txt')) = 'baseline');
  AssertEquals('nothing is left to ask', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.KeepMineOnADeletedEditedFileWritesItBack;
begin
  WriteSource('gone.txt', 'baseline');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('gone.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('my edit'));
  AssertTrue('the file is removed', DeleteFile(SourcePath('gone.txt')));
  AssertEquals('it is deleted', Ord(eckDeleted),
    Ord(FController.ActiveExternalChange.Kind));
  FController.KeepActiveDocument;
  AssertTrue('the save goes through', FController.Save);
  AssertTrue('the file is back with my text',
    ReadTestFile(SourcePath('gone.txt')) = 'my edit');
  AssertEquals('nothing is left to ask', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.ARecreatedFileMovesTheChangeOffDeleted;
begin
  WriteSource('clean.txt', 'one'#10'two'#10);
  WriteSource('edited.txt', 'one'#10'two'#10);
  AssertTrue('clean opens', FController.OpenFile(SourcePath('clean.txt')));
  AssertTrue('the file is removed', DeleteFile(SourcePath('clean.txt')));
  AssertEquals('clean is deleted', Ord(eckDeleted),
    Ord(FController.ActiveExternalChange.Kind));
  WriteSource('clean.txt', 'one'#10'two'#10'three'#10);
  AssertEquals('clean is changed once the file is back', Ord(eckChanged),
    Ord(FController.ActiveExternalChange.Kind));
  AssertTrue('edited opens', FController.OpenFile(SourcePath('edited.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('ONE'#10'two'#10));
  AssertTrue('the file is removed', DeleteFile(SourcePath('edited.txt')));
  AssertEquals('edited is deleted', Ord(eckDeleted),
    Ord(FController.ActiveExternalChange.Kind));
  WriteSource('edited.txt', 'one'#10'two'#10'three'#10);
  AssertEquals('edited is mergeable once the file is back',
    Ord(eckMergeable), Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.ExternalChangeRefusalsSayWhy;
var
  ErrorText, Path: string;
begin
  AssertFalse('a reload needs a document',
    FController.ReloadActiveDocument(ErrorText));
  AssertEquals('and says so', 'Open a file before reloading or merging it.',
    ErrorText);
  AssertFalse('a merge needs a document',
    FController.MergeActiveExternalChange(ErrorText));
  AssertEquals('and says so', 'Open a file before reloading or merging it.',
    ErrorText);
  Path := WriteSource('clash.txt', 'one'#10'two'#10'three'#10);
  AssertTrue('the file opens', FController.OpenFile(Path));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10));
  WriteSource('clash.txt', 'one'#10'DEUX!'#10'three'#10);
  AssertFalse('a conflict does not merge',
    FController.MergeActiveExternalChange(ErrorText));
  AssertEquals('and names its line',
    'Your edits overlap the changes on disk, so they cannot be merged: ' +
    'line 2', ErrorText);
  WriteSource('clash.txt', 'one'#10'two'#10'THREE'#10);
  AssertEquals('the file can be held read-only', 0,
    FileSetAttr(Path, faReadOnly));
  try
    AssertFalse('a merge that cannot be saved is refused',
      FController.MergeActiveExternalChange(ErrorText));
  finally
    FileSetAttr(Path, 0);
  end;
  AssertEquals('and names the file',
    'The merge could not be saved: ' + Path + ': ',
    Copy(ErrorText, 1, Length('The merge could not be saved: ' + Path + ': ')));
  AssertTrue('the file is removed', DeleteFile(Path));
  AssertFalse('a merge of a missing file is refused',
    FController.MergeActiveExternalChange(ErrorText));
  AssertEquals('and names the file', 'The file on disk could not be read: ' +
    Path, ErrorText);
  AssertFalse('a reload of a missing file is refused',
    FController.ReloadActiveDocument(ErrorText));
  AssertEquals('and names the file', 'The file could not be reloaded: ' +
    Path + ': ', Copy(ErrorText, 1,
    Length('The file could not be reloaded: ' + Path + ': ')));
end;

procedure TControllerTests.AMergeSavedUnderAnUnchangedStampLeavesNothingToAsk;
var
  ErrorText: string;
  Seen: TTyDiskStamp;
begin
  WriteSource('merge.txt', 'one'#10'two'#10'three'#10'four'#10'five'#10);
  AssertTrue('the file opens', FController.OpenFile(SourcePath('merge.txt')));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  WriteSource('merge.txt', 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  AssertEquals('the edits merge', Ord(eckMergeable),
    Ord(FController.ActiveExternalChange.Kind));
  Seen := ReadDiskStamp(SourcePath('merge.txt'));
  AssertTrue('the merge is accepted',
    FController.MergeActiveExternalChange(ErrorText));
  RestoreWriteTime(SourcePath('merge.txt'), Seen.Modified);
  AssertFalse('the stamp is the one the watcher saw',
    DiskStampChanged(Seen, ReadDiskStamp(SourcePath('merge.txt'))));
  AssertEquals('nothing is left to ask', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;

procedure TControllerTests.AProductSaveUnderAnUnchangedStampIsNotAChange;
var
  Seen: TTyDiskStamp;
begin
  WriteSource('same.txt', 'aaaa');
  AssertTrue('the file opens', FController.OpenFile(SourcePath('same.txt')));
  AssertEquals('an untouched file is no change', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
  Seen := ReadDiskStamp(SourcePath('same.txt'));
  FController.CommitActiveViewEdit(FController.ActiveViewId(0),
    UnicodeString('bbbb'));
  AssertTrue('the save goes through', FController.Save);
  RestoreWriteTime(SourcePath('same.txt'), Seen.Modified);
  AssertFalse('the stamp is the one the watcher saw',
    DiskStampChanged(Seen, ReadDiskStamp(SourcePath('same.txt'))));
  AssertEquals('our own save is no change', Ord(eckNone),
    Ord(FController.ActiveExternalChange.Kind));
end;
procedure TControllerTests.TheWorkspaceTasksFileIsBound;
var
  ErrorText: string;
begin
  AssertTrue('the sidecar directory is made',
    ForceDirectories(SourcePath('.tyfpcode')));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json',
    '{"tasks":[{"name":"hello","executable":"task-exe"}]}');
  AssertTrue('the workspace tasks bind',
    FController.BindWorkspaceTasks(FTempDir, ErrorText));
  AssertEquals('a clean bind keeps no reason', '', ErrorText);
  AssertEquals('the controller keeps no reason', '', FController.TasksError);
  AssertEquals('the declared task is listed', 1,
    FController.DeclaredTaskCount);
  AssertEquals('the declared task is the file''s', 'hello',
    FController.DeclaredTasks[0].Name);
  AssertEquals('binding spawns nothing', 0, FProcesses.CreatedCount);
  AssertEquals('binding shows no dialog', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.ABrokenTasksFileKeepsItsReasonWithoutADialog;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'left-over';
  Task.Executable := 'task-exe';
  FController.AddTask(Task);
  AssertTrue('the sidecar directory is made',
    ForceDirectories(SourcePath('.tyfpcode')));
  WriteSource('.tyfpcode' + PathDelim + 'tasks.json', '{"tasks": [');
  AssertFalse('a broken file does not bind',
    FController.BindWorkspaceTasks(FTempDir, ErrorText));
  AssertTrue('the reason is returned', ErrorText <> '');
  AssertEquals('the controller keeps the same reason', ErrorText,
    FController.TasksError);
  AssertEquals('an earlier workspace''s tasks are gone', 0,
    FController.DeclaredTaskCount);
  AssertEquals('the recording dialogs saw no message', 0,
    FDialogs.Messages.Count);
end;

procedure TControllerTests.NoTasksFileMeansNoTasks;
var
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Name := 'left-over';
  Task.Executable := 'task-exe';
  FController.AddTask(Task);
  AssertTrue('a workspace with no file binds',
    FController.BindWorkspaceTasks(FTempDir, ErrorText));
  AssertEquals('no reason is kept', '', ErrorText);
  AssertEquals('the controller keeps no reason', '', FController.TasksError);
  AssertEquals('an earlier workspace''s tasks are gone', 0,
    FController.DeclaredTaskCount);
  AssertEquals('no dialog is shown', 0, FDialogs.Messages.Count);
end;

procedure TControllerTests.StopTaskStopsOnlyThatRun;
var
  Alpha, Beta: TFakeProcessRunner;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Name := 'alpha';
  Task.Arguments := ['--alpha'];
  FController.AddTask(Task);
  Task.Name := 'beta';
  Task.Arguments := ['--beta'];
  FController.AddTask(Task);
  Task.Name := 'both';
  Task.Arguments := ['--both'];
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'alpha';
  Task.DependsOn[1] := 'beta';
  FController.AddTask(Task);
  AssertTrue('the parallel plan starts: ' + ErrorText,
    FController.RunTask('both', ErrorText));
  AssertEquals('both leaves run at once', 2, FProcesses.CreatedCount);
  Alpha := FProcesses.RunnerAt(0);
  Beta := FProcesses.RunnerAt(1);
  AssertEquals('the first run is alpha', '--alpha', Alpha.Spec.Arguments[0]);
  AssertEquals('the second run is beta', '--beta', Beta.Spec.Arguments[0]);
  AssertTrue('alpha is stopped', FController.StopTask('alpha'));
  AssertEquals('alpha was asked to stop', 1, Alpha.StopRequests);
  AssertEquals('beta was not asked to stop', 0, Beta.StopRequests);
  AssertFalse('a name with no run stops nothing',
    FController.StopTask('ghost'));
  Alpha.QueueExit(ProcessTerminationExitCode);
  Beta.QueueExit(0);
  FController.Poll;
  FController.Poll;
end;

procedure TControllerTests.StopTaskOnAWaitingRootStopsItsPlan;
var
  Alpha, Beta: TFakeProcessRunner;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Name := 'alpha';
  Task.Arguments := ['--alpha'];
  FController.AddTask(Task);
  Task.Name := 'beta';
  Task.Arguments := ['--beta'];
  FController.AddTask(Task);
  Task.Name := 'both';
  Task.Arguments := ['--both'];
  SetLength(Task.DependsOn, 2);
  Task.DependsOn[0] := 'alpha';
  Task.DependsOn[1] := 'beta';
  FController.AddTask(Task);
  AssertTrue('the parallel plan starts: ' + ErrorText,
    FController.RunTask('both', ErrorText));
  AssertEquals('both leaves run at once', 2, FProcesses.CreatedCount);
  Alpha := FProcesses.RunnerAt(0);
  Beta := FProcesses.RunnerAt(1);
  FDialogs.Messages.Clear;
  AssertTrue('stopping the waiting root stops its plan',
    FController.StopTask('both'));
  AssertEquals('alpha was asked to stop', 1, Alpha.StopRequests);
  AssertEquals('beta was asked to stop', 1, Beta.StopRequests);
  Alpha.QueueExit(ProcessTerminationExitCode);
  Beta.QueueExit(ProcessTerminationExitCode);
  FController.Poll;
  FController.Poll;
  FController.Poll;
  AssertEquals('both never started', 2, FProcesses.CreatedCount);
  AssertEquals('the stop settles as one message', 1, FDialogs.Messages.Count);
  AssertEquals('the plan settles as cancelled',
    AppMessageTaskPlanCancelled + 'both' + '.', FDialogs.Messages[0]);
  AssertFalse('a task outside any plan still stops nothing',
    FController.StopTask('alpha'));
end;
procedure TControllerTests.StopTaskOnAWaitingStepStopsItsSequence;
var
  Compile: TFakeProcessRunner;
  ErrorText: string;
  Task: TTyTask;
begin
  Task := Default(TTyTask);
  Task.Executable := 'task-exe';
  Task.WorkingDirectory := FTempDir;
  Task.Name := 'compile';
  Task.Arguments := ['--compile'];
  FController.AddTask(Task);
  Task.Name := 'ship';
  Task.Arguments := ['--ship'];
  SetLength(Task.DependsOn, 1);
  Task.DependsOn[0] := 'compile';
  FController.AddTask(Task);
  AssertTrue('the sequence starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  AssertEquals('only its first step runs', 1, FProcesses.CreatedCount);
  Compile := FProcesses.RunnerAt(0);
  FDialogs.Messages.Clear;
  AssertTrue('stopping the waiting step stops its sequence',
    FController.StopTask('ship'));
  AssertEquals('compile was asked to stop', 1, Compile.StopRequests);
  FController.Poll;
  FController.Poll;
  AssertEquals('ship never started', 1, FProcesses.CreatedCount);
  AssertEquals('the sequence settles as cancelled',
    AppMessageTaskPlanCancelled + 'ship' + '.', FDialogs.Messages[0]);
end;
function TControllerTests.BuildChannelHolds(const AText: string): Boolean;
var
  Index: Integer;
  View: TTyOutputView;
begin
  Result := False;
  View := FController.OutputChannels.View(tocBuild);
  for Index := 0 to View.RowCount - 1 do
    if View.RowText(Index) = AText then
      Exit(True);
end;

function TControllerTests.AddFailingTask(const AName: string;
  const ADependsOn: array of string; AOnSave: Boolean): TTyTask;
var
  Index: Integer;
begin
  Result := Default(TTyTask);
  Result.Name := AName;
  Result.Executable := 'task-exe';
  Result.WorkingDirectory := FTempDir;
  Result.OnSave := AOnSave;
  SetLength(Result.Matchers, 1);
  Result.Matchers[0].Name := 'generic';
  Result.Matchers[0].Pattern := 'FAILED';
  SetLength(Result.DependsOn, Length(ADependsOn));
  for Index := 0 to High(ADependsOn) do
    Result.DependsOn[Index] := ADependsOn[Index];
  FController.AddTask(Result);
end;

procedure TControllerTests.AnOnSaveRunLeavesTheShownChannelAlone;
var
  ErrorText: string;
begin
  AddFailingTask('lint', [], True);
  FController.OutputChannels.Show(tocRun);
  AssertTrue('the on-save task runs: ' + ErrorText,
    FController.RunOnSaveTasks(ErrorText));
  FProcesses.LastRunner.QueueChunk('lint FAILED here' + #10);
  FController.Poll;
  AssertTrue('the on-save line is in Build',
    BuildChannelHolds('lint FAILED here'));
  AssertEquals('an on-save run does not take the view', Ord(tocRun),
    Ord(FController.OutputChannels.Shown));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;

procedure TControllerTests.AUserPlanShowsBuildOnceAtItsFirstLine;
var
  ErrorText: string;
begin
  AddFailingTask('compile', [], False);
  AddFailingTask('ship', ['compile'], False);
  FController.OutputChannels.Show(tocRun);
  AssertTrue('the plan starts: ' + ErrorText,
    FController.RunTask('ship', ErrorText));
  AssertEquals('only its first step runs', 1, FProcesses.CreatedCount);
  FController.Poll;
  AssertEquals('a plan with no line yet leaves the view', Ord(tocRun),
    Ord(FController.OutputChannels.Shown));
  FProcesses.LastRunner.QueueChunk('compile FAILED once' + #10);
  FController.Poll;
  AssertEquals('the plan shows Build at its first line', Ord(tocBuild),
    Ord(FController.OutputChannels.Shown));
  FController.OutputChannels.Show(tocRun);
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  AssertEquals('the next step starts', 2, FProcesses.CreatedCount);
  FProcesses.LastRunner.QueueChunk('ship FAILED once' + #10);
  FController.Poll;
  AssertTrue('the next step''s line is in Build',
    BuildChannelHolds('ship FAILED once'));
  AssertEquals('the next step does not take the view', Ord(tocRun),
    Ord(FController.OutputChannels.Shown));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
end;
procedure TControllerTests.AHookLineLeavesTheShownChannelAlone;
var
  Hooks: TTyBuildHooks;
begin
  WriteSource('hello.lpr', 'program hello;'#10'begin'#10'end.');
  AssertTrue('open the source', FController.OpenFile(SourcePath('hello.lpr')));
  AddFailingTask('prep', [], False);
  Hooks := Default(TTyBuildHooks);
  Hooks.PreBuildTask := 'prep';
  FController.SetBuildHooks(Hooks);
  FController.OutputChannels.Show(tocRun);
  AssertTrue('the build starts its pre-hook', FController.Build);
  AssertEquals('the build shows Build at its first line', Ord(tocBuild),
    Ord(FController.OutputChannels.Shown));
  FController.OutputChannels.Show(tocRun);
  FProcesses.LastRunner.QueueChunk('prep FAILED once' + #10);
  FController.Poll;
  AssertTrue('the hook''s line is in Build',
    BuildChannelHolds('prep FAILED once'));
  AssertEquals('the hook''s line does not take the view again', Ord(tocRun),
    Ord(FController.OutputChannels.Shown));
  FProcesses.LastRunner.QueueExit(0);
  FController.Poll;
  FProcesses.LastRunner.QueueExit(0);
  DrainController;
end;

initialization
  RegisterTest(TControllerTests);

end.
