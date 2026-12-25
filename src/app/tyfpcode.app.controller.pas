unit tyfpcode.app.controller;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.build.diagnostics, tyfpcode.build.directfpc,
  tyfpcode.build.lazbuild, tyfpcode.build.platforms,
  tyfpcode.core.buildcontext,
  tyfpcode.core.document, tyfpcode.core.encodings, tyfpcode.core.documentstore,
  tyfpcode.core.find, tyfpcode.core.linemarks,
  tyfpcode.core.launchprofile, tyfpcode.core.package,
  tyfpcode.core.packagehealth,
  tyfpcode.core.process, tyfpcode.core.project, tyfpcode.core.projectgroup,
  tyfpcode.core.settings,
  tyfpcode.core.workspaceedit, tyfpcode.core.workspacegraph,
  tyfpcode.core.backgroundsearch, tyfpcode.core.workspacesearch,
  tyfpcode.lazarus.lpkprovider, tyfpcode.lazarus.lpioptions,
  tyfpcode.core.setaside, tyfpcode.debug.breakpointdetail,
  tyfpcode.debug.callstack, tyfpcode.debug.client,
  tyfpcode.debug.payload,
  tyfpcode.app.debugvalues,
  tyfpcode.term.session, tyfpcode.term.store, tyfpcode.term.task,
  tyfpcode.term.commandtask, tyfpcode.term.history, tyfpcode.term.variables,
  tyfpcode.term.tools, tyfpcode.term.crashledger,
  tyfpcode.vcs.gitprovider, tyfpcode.vcs.merge, tyfpcode.vcs.registry,
  tyfpcode.vcs.snapshot,
  tyfpcode.lang.client, tyfpcode.lang.context, tyfpcode.lang.contextbuilder,
  tyfpcode.lang.protocol, tyfpcode.lang.rename, tyfpcode.lang.symbolindex,
  tyfpcode.lang.tryblocks,
  tyfpcode.core.toolchain, tyfpcode.core.toolchainregistry,
  tyfpcode.run.deploy, tyfpcode.run.local,
  tyfpcode.create.builtin, tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.doc.client, tyfpcode.doc.explorer, tyfpcode.doc.fpdoc,
  tyfpcode.doc.help, tyfpcode.doc.protocol, tyfpcode.doc.sources,
  tyfpcode.doc.symbolid,
  tyfpcode.core.textsurface, tyfpcode.build.outputsurface,
  tyfpcode.build.outputchannels,
  tyfpcode.multiview.registry, tyfpcode.multiview.undo,
  tyfpcode.multiview.adapter, tyfpcode.multiview.reconcile,
  tyfpcode.app.externalchange, tyfpcode.app.projectoptions,
  tyfpcode.app.groupfiles, tyfpcode.app.packagefiles,
  tyfpcode.app.projectunits;

const
  ProjectLookEveryMs = 1000;
  OutputPaceMs = QWord(250);
  LanguageSettleMs = QWord(250);
  StepAnswerMs = QWord(500);
  LibraryRestMs = QWord(3000);
  SymbolLookEveryMs = QWord(1000);
  UnitCacheFileName = 'units.cache';
  OutlineRecalled = Int64(-1);
  ProblemsBuildPaceMs = QWord(1000);
  ControllerShutdownMarginMs = QWord(500);
  ControllerShutdownDeadlineMs = ProcessStopRequestDeadlineMs +
    ProcessStopForcedDeadlineMs + ControllerShutdownMarginMs;
  AppMessageBuildNeedsDocument =
    'Open a Pascal source file before building.';
  AppMessageBuildWhileBusy =
    'An operation is already running; wait for it to finish.';
  AppMessageOpenWhileBusy =
    'An operation is already running; wait for it to finish.';
  AppMessageRunWhileBusy =
    'An operation is already running; wait for it to finish.';
  AppMessageMoveInside =
    'The line continues a statement that begins above it.';
  AppMessageMoveChanged =
    'The file has been changed since the program was built. ' +
    'Restart Debugging builds it again.';
  AppMessageRunNeedsBuild =
    'Build the current source successfully before running it.';
  AppMessageRunNeedsStartupBuild = 'Startup project: ';
  AppMessageGroupTargetMissing = 'The group lists a file that does not exist: ';
  AppMessagePackageNotLoaded = 'The package is not loaded: ';
  AppMessageProjectNotLoaded = 'This project is not loaded: ';
  AppMessageRunStaleArtifact =
    'The source has changed since the last successful build; build it again ' +
    'before running it.';
  AppMessageRunArtifactMissing =
    'The compiled program is no longer where the build left it: ';
  AppMessageProfileProjectUnresolved =
    'The launch profile names a project that is not open: ';
  AppMessageProfileExecutableMissing =
    'The launch profile names an executable that was not found: ';
  AppMessageExtToolFileMissing =
    'The external-tool document was not found: ';
  AppMessageExtToolFileUnreadable =
    'The external-tool document could not be read: ';
  AppMessageStopDeadlineExceeded =
    'The program did not exit after TyFPCode asked it to stop, so TyFPCode ' +
    'has stopped watching it; it may still be running.';
  AppMessageUnboundToolchain = 'no explicit binding';
  AppMessageReadOnlyEncoding =
    'This file uses an encoding TyFPCode cannot write, so it is open ' +
    'read-only.';
  AppMessageReopenLosesFormat =
    'Reopening %s drops the changes you have not saved. Reopen it?';
  AppMessageMixedLineEndings =
    'This file mixes line endings, so saving it would change lines you did ' +
    'not edit.';
  AppMessageSaveNeedsDocument =
    'Open a Pascal source file before saving.';

resourcestring
  AppMessageSaveAsOpenFormat =
    '%s is open in another tab. Close it before you save over it.';
  AppMessageSaveAsNameFormat =
    'A unit cannot be called "%s". Use letters, digits and underscores, ' +
    'with a letter first.';
  AppMessageSaveAsFormFormat = '%s exists already. Replace it?';
  AppMessageExternalNeedsDocument =
    'Open a file before reloading or merging it.';
  AppMessageReloadFailed = 'The file could not be reloaded: ';
  AppMessageMergeUnreadable = 'The file on disk could not be read: ';
  AppMessageMergeOverlaps =
    'Your edits overlap the changes on disk, so they cannot be merged: line ';
  AppMessageMergeFailed = 'The merge could not be saved: ';
  AppMessageRenameInvalidName =
    'The replacement is not a valid Pascal identifier';
  AppMessageDeployNoProject = 'Open a project to deploy its build.';
  AppMessageDeployNoBuild =
    'The startup project has no recorded build. Build it, then deploy.';
  AppMessageDeployOverwritesBuild =
    'The destination would overwrite the build output: ';
  AppOutputDeployPrefix = 'Deploy: ';
  AppMessageRunWhileDebugging =
    'A program is being debugged; stop debugging before running.';
  AppMessageDebugAlreadyRunning = 'A program is already being debugged.';
  AppOutputDebugStartFormat = 'Debugging %s';
  AppOutputDebugExitedFormat = 'The debugged program exited with code %d.';
  AppOutputSetAsideFormat =
    'The running %s was moved to %s so the build can replace it.';
  AppOutputSetAsideRestoredFormat =
    'The build left no new %s, so the running one was put back.';

const
  AppMessageToolchainMissing =
    'No usable FPC compiler was found: ';
  AppMessageUnitDirectoryFailed =
    'The compiler unit output directory could not be created: ';
  AppMessageBuildHookUnknown =
    'The build hook names a task that is not declared: ';
  AppMessageBuildHookFailed =
    'The build hook failed, so the build did not run: ';
  AppMessagePostBuildHookFailed =
    'The post-build hook failed: ';
  AppMessageLaunchHookUnknown =
    'The launch hook names a task that is not declared: ';
  AppMessageLaunchHookFailed =
    'The launch hook failed, so the program did not run: ';
  AppMessagePostRunHookFailed =
    'The post-run hook failed: ';
  AppMessageDeployHookUnknown =
    'The deploy hook names a task that is not declared: ';
  AppMessageDeployHookFailed =
    'The deploy hook failed, so nothing was deployed: ';
  AppMessagePostDeployHookFailed =
    'The post-deploy hook failed: ';
  AppMessageDeployWhileBusy =
    'A deploy is already running.';
  AppMessageCommandBuildRefused =
    'The build.project command refused the build.';
  CommandBuildProjectId = 'build.project';
  AppMessageTaskPlanFailed =
    'The task plan failed: ';
  AppMessageTaskPlanCouldNotStart =
    'The task plan could not start: ';
  AppMessageTaskPlanCancelled =
    'The task plan was cancelled: ';
  AppMessageTaskNoRecordedRun =
    'The task has no recorded run: ';
  AppMessageTaskRerunDrifted =
    'The task definition changed since the recorded run: ';
  AppMessageTaskPlanBusy =
    'A task plan is already running: ';
  AppMessageTaskAutoRunRefused =
    'The task has no auto-run grant: ';
  AppMessageTaskParallelUnsupported =
    'The task declares parallelism the runner cannot host: ';
  AppMessageTaskCrashFound =
    'TyFPCode found tasks that may still run after a crash ' +
    '(verified alive but no longer controlled): ';
  AppMessageTaskInputCancelled =
    'The task input was cancelled: ';
  AppMessageTaskInputInvalid =
    'The task input is invalid: ';
  AppMessageTaskRunDeclined =
    'The task run was declined: ';
  AppMessageOpenFailed =
    'The file could not be opened: ';
  AppMessageSaveFailed =
    'The file could not be saved: ';
  AppMessageLazBuildMissing =
    'This project needs lazbuild, and no lazbuild was found beside the ' +
    'bound FPC compiler.';
  AppMessageProjectNeedsUnits =
    'This project declares no files to build.';
  AppMessageUnresolvedPackage =
    'The project needs a package that is not open: ';
  ToolchainNotYetKnownText = 'The toolchain is not known yet';
  AppMessageLanguageNeedsProject =
    'Open a Lazarus project before using Pascal navigation.';
  AppMessageRunToFailedFormat =
    'The program will not stop at the cursor: %s';
  AppMessageLanguageUnavailable =
    'Pascal analysis is unavailable: ';
  AppStatusProjectPrefix = 'Project: ';
  AppStatusNothingBuilt = 'not built yet';

resourcestring
  AppMessageForeignProgramFormat =
    '%s is built for %s and cannot run on this machine. Build it and copy ' +
    'it there, or choose a platform of this machine.';
  AppMessageBuiltProgramMissingFormat =
    'The build succeeded, but there is no program at %s.';
  AppMessageLibraryNotLaunchedFormat =
    '%s is a library. A program that uses it can be run, the library cannot.';

type
  TTyDebuggedText = record
    Path: string;
    Text: UnicodeString;
    IsBuilt: Boolean;
  end;

  TAppOperationState = (aosIdle, aosBuilding, aosRunning, aosStopping);

  TTyLaunchKind = (tlkNone, tlkRun, tlkDebug);

  TTyRecordedBuild = record
    ProjectPath: string;
    Artifact: string;
    Choice: string;
    Sources: string;
  end;

  TTyPendingOutput = record
    Text: UTF8String;
    IsStdErr: Boolean;
  end;

  TTyBreakpointLines = array of Integer;

  TTyOpenReason = (orUser, orNavigation);
  TTyStatusItem = (siBranch, siProblems, siOperations, siBuildContext,
    siLaunch, siToolchain, siCaret, siEncoding, siLineEnding, siLanguage,
    siVersion, siNotifications);

  TTyBuildHookPhase = (bhpNone, bhpPreBuild, bhpPostBuild, bhpPreLaunch,
    bhpPostRun, bhpPreDeploy, bhpPostDeploy);

  TTyPendingDocLookup = record
    Correlation: Int64;
    Session: TTyHelpSession;
    Symbol: TTySymbolId;
  end;

  TTyUnsavedChoice = (tucSave, tucDiscard, tucCancel);

  TTyOnSaveStamp = record
    Name: string;
    Tick: QWord;
  end;

  TTyViewGraph = record
    Document: TTyDocument;
    Views: TTyDocumentViews;
    Undo: TTyDocumentUndo;
    Adapter: TTyMultiViewAdapter;
    ViewIds: array of Integer;
  end;

  ITyAppDialogs = interface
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
  end;

  ITyToolchainSource = interface
    function BindToolchain(const AToolchainId: string): Boolean;
    function BoundToolchainId: string;
    function GetWorkspaceId: string;
    function Known: TFpcToolchain;
    function Locate: TFpcToolchain;
    function LocateLazBuild: string;
    procedure SetWorkspaceId(const AValue: string);
    property WorkspaceId: string read GetWorkspaceId write SetWorkspaceId;
  end;

  TFpcToolchainSource = class(TInterfacedObject, ITyToolchainSource)
  private
    FCached: TFpcToolchain;
    FRegistry: TTyToolchainRegistry;
    FResolved: Boolean;
    FSettings: TTyUserSettings;
    FWorkspaceId: string;
  public
    constructor Create; overload;
    constructor Create(ARegistry: TTyToolchainRegistry;
      ASettings: TTyUserSettings); overload;
    function BindToolchain(const AToolchainId: string): Boolean;
    function BoundToolchainId: string;
    function GetWorkspaceId: string;
    function Known: TFpcToolchain;
    function Locate: TFpcToolchain;
    function LocateLazBuild: string;
    procedure SetWorkspaceId(const AValue: string);
    property WorkspaceId: string read GetWorkspaceId write SetWorkspaceId;
  end;

  TTyRememberedOutline = record
    Path: string;
    AnalysisKey: string;
    Text: UnicodeString;
    Items: TTyLangItems;
  end;

  TTyAskedLanguage = record
    Asked: Boolean;
    Answered: Boolean;
    Correlation: Int64;
    Path: string;
    Version: QWord;
    Answer: TTyLangResponse;
  end;

  TTyBeforeSaveEvent = procedure(ADocument: TTyDocument;
    AByItself: Boolean) of object;

  TAppController = class
  private
    FLastOpenReason: TTyOpenReason;
    FFocusRevision: QWord;
    FJumps: QWord;
    FActiveConfiguration: string;
    FActiveProfileName: string;
    FActiveTarget: TTyBuildTarget;
    FArtifactPath: string;
    FArtifactPublished: Boolean;
    FArtifactRegistry: TTyArtifactRegistry;
    FBuildSucceeded: Boolean;
    FBuiltVersion: QWord;
    FCatalog: TTyTemplateCatalog;
    FDocChain: TTyDocChain;
    FDocClient: TTyDocClient;
    FDocRestartsSeen: Integer;
    FExplorer: TTyApiExplorer;
    FFlow: TTyCreationFlow;
    FFpdocBuilds: array of TTyFpdocBuild;
    FFpdocDocs: array of TTyFpdocDocument;
    FHelpSessions: array of TTyHelpSession;
    FOpener: ITyCreatedDocumentOpener;
    FCreatedDesign: string;
    FCreatedProject: string;
    FCreationFolder: string;
    FCreatingItem: Boolean;
    FProjectLookedAt: QWord;
    FProjectRevision: Integer;
    FSaveCount: Integer;
    FProjectStamp: string;
    FProjectUnits: TTyProjectUnits;
    FGroupFiles: TTyGroupFiles;
    FOutsideOperation: string;
    FPackageFiles: TTyPackageFiles;
    FPackageToBuild: TTyPackage;
    FTexts: ITyProjectTexts;
    FPendingDocLookups: array of TTyPendingDocLookup;
    FDeployProviders: array of IDeployProvider;
    FDeployTarget: TTyDeployTarget;
    FDialogs: ITyAppDialogs;
    FEditorView: TTyEditorView;
    FExitObserved: Boolean;
    FPendingOutput: array of TTyPendingOutput;
    FRelaunchArguments: array of string;
    FRelaunchAvailable: Boolean;
    FRunningExecutable: string;
    FSetAside: TTySetAside;
    FDebug: TTyDebugClient;
    FBookmarks: TTyLineMarks;
    FBreakpoints: TTyLineMarks;
    FDebugExceptions: TTyDebugExceptions;
    FDebugRunToSeen: Integer;
    FDebugSetSeen: Integer;
    FDebugSteppedAt: QWord;
    FDebugValues: TTyDebugValues;
    FRunToFile: string;
    FRunToLine: Integer;
    FWatches: TStringArray;
    FWatchRevision: Integer;
    FCodings: TStringList;
    FCallStack: TTyCallStack;
    FDebugFrame: Integer;
    FDebugFrameWaits: Boolean;
    FDebugThreadWaits: Int64;
    FMoveLines: TStringArray;
    FDebuggedFile: string;
    FDebuggedTexts: array of TTyDebuggedText;
    FMoveIsElsewhere: Boolean;
    FMoveRefusal: string;
    FMoveSeen: Integer;
    FMoveValuesSeen: Integer;
    FDebugsATest: Boolean;
    FRestartWanted: Boolean;
    FDebugOutputPath: string;
    FDebugOutputRead: Int64;
    FDebugReported: Boolean;
    FDebugSeenChanges: Integer;
    FDebugSeenEpoch: Int64;
    FDebugSessions: Integer;
    FOutputFlushedAt: QWord;
    FExternalTools: array of TTyExternalTool;
    FGraph: TTyWorkspaceGraph;
    FHealth: TTyPackageHealth;
    FHealthFindings: TTyPackageHealthFindings;
    FLastExitCode: Integer;
    FLanguage: TTyLanguageClient;
    FReplaced: TTyWorkspaceEditTransaction;
    FSearch: TTyBackgroundSearch;
    FLanguageReason: string;
    FLastStopOutcome: TProcessStopOutcome;
    FMergeSessions: array of TTyMergeSession;
    FOperationState: TAppOperationState;
    FAsked: array[TTyLangRequestKind] of TTyAskedLanguage;
    FOutline: TTyLangItems;
    FOutlineForPath: string;
    FOutlineCorrelation: Int64;
    FOutlineForVersion: QWord;
    FOutlineRevision: QWord;
    FAskedOutline: TTyRememberedOutline;
    FRememberedOutlines: array of TTyRememberedOutline;
    FOutputChannels: TTyOutputChannels;
    FPendingRename: TTyWorkspaceEdit;
    FPendingRenameName: UnicodeString;
    FPendingRenameReason: string;
    FPendingRenameRevision: QWord;
    FPendingRenameValid: Boolean;
    FRenameCorrelation: Int64;
    FRenameRequestPending: Boolean;
    FPrimaryConfigPath: string;
    FBuildsBeforeLaunch: Boolean;
    FOnBeforeSave: TTyBeforeSaveEvent;
    FProcesses: ITyProcessFactory;
    FProductVersion: string;
    FProject: TTyProject;
    FDependencies: TStringList;
    FPackageLinks: TTyPackageLinks;
    FPackageLinksKey: string;
    FRepositories: TTyRepositoryRegistry;
    FRepositoryAhead: Integer;
    FRepositoryBehind: Integer;
    FRepositoryBranch: string;
    FRunner: ITyProcessRunner;
    FWorkerPath: string;
    FStoppingFrom: TAppOperationState;
    FStore: TTyDocumentStore;
    FViewGraphs: array of TTyViewGraph;
    FReconciler: TTyReconciler;
    FWatcher: TTyExternalChangeWatcher;
    FStartupProjectPath: string;
    FGroupProblemPaths: array of string;
    FGroupProblemReasons: array of string;
    FBuilds: array of TTyRecordedBuild;
    FBuildIntent: TBuildIntent;
    FBuildingProjectPath: string;
    FBuildAllQueue: array of string;
    FBuildAllNext: Integer;
    FBuildAllInFlight: Boolean;
    FAnalysisKey: string;
    FAnalysisContext: TTyAnalysisContext;
    FSymbols: TTySymbolIndex;
    FSymbolsKey: string;
    FSymbolsLookedAt: QWord;
    FUnitsDueAt: QWord;
    FBuildingConfiguration: string;
    FBuildingChoice: string;
    FBuildingSources: string;
    FCompilerFolders: TStringArray;
    FCompilers: TStringArray;
    FLaunchAfterBuild: TTyLaunchKind;
    FLaunched: TTyLaunchKind;
    FPlatforms: TTyPlatforms;
    FPlatformsFor: string;
    FBuildStepsStarted: QWord;
    FTaskDiagnostics: TTyTaskDiagnosticArray;
    FTaskGraph: TTyTaskGraph;
    FTaskChannels: array of TTyOutputChannel;
    FTaskRouted: array of Integer;
    FTaskRuns: array of TTyTaskRun;
    FTaskStore: TTyTaskStore;
    FTasksError: string;
    FCommands: TTyCommandTaskProvider;
    FTaskRunSequence: Integer;
    FPendingPlan: TTyTaskArray;
    FPendingPlanAt: Integer;
    FPendingPlanRun: TTyTaskRun;
    FPendingPlanName: string;
    FPendingPlanParallel: Boolean;
    FPendingPlanShows: Boolean;
    FPlanStarted: array of Integer;
    FPlanRecordedAt: array of Integer;
    FPendingPlanStopped: Boolean;
    FPendingPlanFailed: Boolean;
    FPendingPlanFailName: string;
    FPendingPlanFailCode: Integer;
    FPendingPlanFailReady: string;
    FPendingPlanSkipped: string;
    FLastPlan: TTyTaskArray;
    FLastPlanName: string;
    FPendingRestart: string;
    FInputValues: TTyTaskInputValueArray;
    FTrustedTasks: TTyTaskNameArray;
    FSuggestedTasks: TTyTaskArray;
    FTargets: TTyExecutionTargetArray;
    FOnSaveStamps: array of TTyOnSaveStamp;
    FHistory: TTyTaskHistory;
    FTaskRecorded: array of Boolean;
    FHookPhase: TTyBuildHookPhase;
    FHookRun: TTyTaskRun;
    FPendingBuildPlan: TBuildPlan;
    FPendingPostHook: string;
    FPendingRunPlan: TRunPlan;
    FPendingPostRun: string;
    FPendingDeployArtifact: TTyArtifact;
    FPendingDeployTarget: TTyDeployTarget;
    FPendingPostDeploy: string;
    FLastDeployOperation: TTyDeployOperation;
    FLastDeploySucceeded: Boolean;
    FLastDeployError: string;
    FHookStartReason: string;
    FTerminals: array of TTyTerminalSession;
    FToolchains: ITyToolchainSource;
    FTypedDocument: TTyDocument;
    FTypedTick: QWord;
    FTypedVersion: QWord;
    FToolchainSettled: Boolean;
    FToolchainVersion: string;
    FTaskWorkspaceRoot: string;
    function ApproveDiscardingChanges: Boolean;
    function FindViewGraph(ADocument: TTyDocument;
      out AIndex: Integer): Boolean;
    function RequireViewGraph(ADocument: TTyDocument): Integer;
    procedure JoinCreatedUnit(const ARelPath, AUnitName: string);
    procedure JoinCreatedPackage(const AName: string);
    procedure NoteProjectChanged;
    procedure FollowSavedForm(const AFormPath: string);
    function ProjectOfUnit(const APath: string): TTyProject;
    function PackageOfUnit(const APackage, AUnit: string): string;
    function PackagesFrom(const APackage: string): TStringList;
    function SourceOfUnit(APackages: TStrings; const AUnit: string): string;
    procedure NavigateEditorTo(ALine, AColumn: Integer);
    procedure DropViewGraph(ADocument: TTyDocument);
    function KeepIsCurrent(ADocument: TTyDocument): Boolean;
    procedure FreeViewGraphs;
    procedure HandleEditorCommit(const AText: UnicodeString);
    procedure NoteGroupProblem(const APath, AReason: string);
    function RecordedArtifact(const AProjectPath: string): string;
    procedure RecordArtifact(const AProjectPath, AArtifact: string);
    function BuildChoiceOf(AProject: TTyProject): string;
    function BuildModeOf(AProject: TTyProject): string;
    function LaunchIsFresh(AProject: TTyProject): Boolean;
    function LaunchPlan(const AArtifact, ARoot: string): TRunPlan;
    function MayLaunch(const AArtifact, ARoot: string;
      out APlan: TRunPlan): Boolean;
    procedure GoToCompilerPlace(ALine, AByteColumn: Integer);
    function MayBecome(ADocument: TTyDocument;
      const APath: string): Boolean;
    function StampOf(AProject: TTyProject): string;
    function WriteDocument(ADocument: TTyDocument; AByItself: Boolean;
      out AReason: string): Boolean;
    procedure PollProjectFile;
    function StartLaunch(AKind: TTyLaunchKind): Boolean;
    procedure ContinueLaunch;
    function ModifiedUnitCountOf(AProject: TTyProject): Integer;
    function RunTargetPath: string;
    procedure ContinueBuildAll;
    function AnalysisProject: TTyProject;
    function GroupOf(const APath: string; out ATarget: Integer): Integer;
    procedure LoadGroupTargets(AGroup: TTyProjectGroup;
      out AFirst: TTyProject);
    procedure RereadGroup(AIndex: Integer);
    procedure Unload(const APath: string);
    procedure ClearGroupProblem(const APath: string);
    procedure ReleaseActiveProject;
    procedure LoadDefaultPackages(AProject: TTyProject);
    function PackageLinks: TTyPackageLinks;
    function ResolveAnalysisPackage(const AName,
      ADefaultPath: string): TTyPackage;
    function ActivateProject(const APath: string;
      ALoadMainUnit: Boolean): Boolean;
    function GroupListsPackage(const AName: string): Boolean;
    function GetArtifactAvailable: Boolean;
    function GetDocument: TTyDocument;
    function GetFpdocBuildCount: Integer;
    function GetFpdocDocumentCount: Integer;
    function GetHelpSessionCount: Integer;
    function GetMergeSessionCount: Integer;
    function GetMergeSession(AIndex: Integer): TTyMergeSession;
    function DocWorkerPath: string;
    function ChainHasSource(const ASourceId: string): Boolean;
    procedure EnsureChainSource(const ASource: TTyDocSource);
    procedure PollDocClient;
    procedure PollFpdocBuilds;
    function FindPendingDocLookup(ACorrelation: Int64;
      out AIndex: Integer): Boolean;
    function FindHelpSessionIndex(ASession: TTyHelpSession): Integer;
    function GetStatusText: string;
    function ToolchainStatusText: string;
    function GetTaskRun(AIndex: Integer): TTyTaskRun;
    function GetTaskRunCount: Integer;
    function LoadTaskSidecar(const APath: string;
      out AError: string): Boolean;
    procedure ClearTaskDeclarations;
    function GetDeclaredTaskCount: Integer;
    function GetDeclaredTask(AIndex: Integer): TTyTask;
    function GetExecutionTargetCount: Integer;
    function GetSuggestedTaskCount: Integer;
    function GetHistoryCount: Integer;
    function GetHistoryEntry(AIndex: Integer): TTyTaskHistoryEntry;
    function GetBuildHooks: TTyBuildHooks;
    function GetLaunchHooks: TTyLaunchHooks;
    function GetDeployHooks: TTyDeployHooks;
    function GetDeployRunning: Boolean;
    function GetDebugHooks: TTyDebugHooks;
    function GetTaskStatusText: string;
    procedure CheckDeployHook;
    procedure StartPostDeployHook;
    function RunDeployPipeline(const AArtifact: TTyArtifact;
      const ATarget: TTyDeployTarget; out AOperation: TTyDeployOperation;
      out AError: string): Boolean;
    function RunPendingDeployPipeline(out AError: string): Boolean;
    function GetTerminal(AIndex: Integer): TTyTerminalSession;
    function GetTerminalCount: Integer;
    function FindTerminalIndex(const AId: string): Integer;
    function FindExecutionTargetIndex(const AId: string): Integer;
    function TargetMappedDiagnosticPath(const ATask: TTyTask;
      const APath: string): string;
    function TargetMappedLaunchPath(const ATask: TTyTask;
      const APath: string): string;
    function TargetDefaultDirectory(const ATask: TTyTask): string;
    function TargetMergedTask(const ATask: TTyTask): TTyTask;
    function FindSuggestedIndex(const AName: string): Integer;
    function InterruptedOperation: TAppOperationState;
    function LoadDocument(const APath: string): Boolean;
    function LoadDocumentForNavigation(const APath: string): Boolean;
    function LanguageScope: string;
    function ModifiedProjectUnitCount: Integer;
    function PlanProjectBuild(out APlan: TBuildPlan): Boolean;
    function ResolveProfileProject(const AProfile: TTyLaunchProfile;
      AGraph: TTyWorkspaceGraph): string;
    function ResolveToolchain(out AToolchain: TFpcToolchain): Boolean;
    function SaveAffectedInputs: Boolean;
    function PlanPackageBuild(out APlan: TBuildPlan): Boolean;
    procedure RereadPackage(const APath: string);
    function TaskIsRunning: Boolean;
    function TerminalIsRunning: Boolean;
    function ToolchainBanner(const AToolchain: TFpcToolchain): string;
    function StartRunner(const ASpec: TProcessSpec;
      AChannel: TTyOutputChannel): Boolean;
    function OperationChannel: TTyOutputChannel;
    procedure WriteCommandLine(AChannel: TTyOutputChannel;
      const AText: string);
    procedure WriteQuietLine(AChannel: TTyOutputChannel;
      const AText: string);
    procedure AbandonOperation;
    procedure CheckBuildHook;
    procedure CheckLaunchHook;
    procedure CompleteOperation;
    procedure StartPostBuildHook;
    procedure StartPostRunHook;
    procedure NoteHookStart(AReport: Boolean; const AReason: string);
    procedure NoteDeployProblem(const AReason: string);
    function StartHookRun(const ATaskName, AUnknownMessage: string;
      out ARun: TTyTaskRun; AReport: Boolean = True;
      AChannel: TTyOutputChannel = tocBuild): Boolean;
    procedure AbandonTaskPlan;
    function CrashLedgerPath: string;
    procedure NoteCrashPlan(const APlanName: string; AProcessId: DWord);
    procedure ForgetCrashPlan(const APlanName: string);
    function FailureCauseSuffix(const ANode: TTyTask; AReady: Boolean;
      const ANote: string): string;
    function FrozenPlanMatches(const AName: string;
      const APlan: TTyTaskArray): Boolean;
    function StartResolvedPlan(const AName: string;
      const Plan: TTyTaskArray; AShows: Boolean; out AError: string): Boolean;
    function StartNamedPlan(const AName: string; AShows: Boolean;
      out AError: string): Boolean;
    function FirstLineTakesTheView(AIndex: Integer): Boolean;
    procedure ClearPendingRestart;
    procedure AdvanceTaskPlan;
    procedure AdvanceParallelPlan;
    function ExitedParallelRun: TTyTaskRun;
    function ContinueTaskPlan(out AError: string): Boolean;
    function ContinueParallelPlan(out AError: string): Boolean;
    function PlanAllowsParallel(const Plan: TTyTaskArray): Boolean;
    function PlanDependsOn(const Plan: TTyTaskArray; AIndex: Integer;
      const AName: string): Boolean;
    function PlanNodeStarted(AIndex: Integer): Boolean;
    function PlanNodeRecorded(AIndex: Integer): Boolean;
    function PlanNodeReady(AIndex: Integer): Boolean;
    function ParallelLeavesSettled: Boolean;
    function ParallelUnstartedNames: string;
    procedure RefreshParallelRunPointer;
    function LatchedFailureText: string;
    function FindPendingPlanIndex(const AName: string): Integer;
    function PendingPlanWillRun(const AName: string): Boolean;
    function PendingPlanDependsOn(AIndex: Integer;
      const AName: string): Boolean;
    function PlanNodeRunsAfterFailure(AIndex: Integer;
      const AFailName: string): Boolean;
    procedure ReportPlanRefusal(const AMessage: string);
    function CollectPlanInputs(const APlan: TTyTaskArray;
      out AError: string): Boolean;
    function ConfirmPlanTrust(const APlan: TTyTaskArray;
      out AError: string): Boolean;
    function OnSaveDebounced(const ATask: TTyTask): Boolean;
    function OnSaveOverdue(const ATask: TTyTask): Boolean;
    procedure StopOverdueOnSavePlan;
    function QueuePendingRestart(const AName: string): Boolean;
    function RequestPendingPlanStop: Boolean;
    procedure StartPendingRestart(const AName: string);
    procedure NoteOnSaveRun(const AName: string);
    procedure MarkTaskRunRecorded(ARun: TTyTaskRun);
    function PendingPlanNames: TTyTaskNameArray;
    procedure RecordCompletedTaskRuns;
    procedure RecordPlanNode(ARun: TTyTaskRun; const ANodeName: string;
      AExitCode: Integer; AOutcome: TTyTaskOutcome);
    procedure SyncCommandDeps;
    function TryRestartRunningPlan(out AError: string): Boolean;
    function VariableContext: TTyVariableContext;
    procedure CollectProvenancePairs(const AResolved: TTyResolvedValue;
      var AProvenance: string);
    function PreviewResolvedTask(const ATask: TTyTask;
      out APreview: TTyTaskPreview; out AError: string): Boolean;
    function HandleBuildProjectCommand(const ACommandId, AParentOpId: string;
      out AError: string): Boolean;
    procedure FeedExplorerFromOutline(const AOutline: TTyLangItems);
    procedure ForgetOutlines;
    procedure RememberOutline(const AItems: TTyLangItems);
    function RecallOutline: Boolean;
    procedure ForgetArtifact;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure FlushPendingOutput;
    function StartCompilerRunner(const APlan: TBuildPlan): Boolean;
    function ResolveLaunchTarget(out AArtifact, ARoot: string): Boolean;
    function DebugAdapterPath: string;
    procedure ApplyKeptCoding(ADocument: TTyDocument);
    procedure FollowMarks;
    procedure FollowSymbols;
    procedure AskForUnits;
    procedure SendBreakpoints(const AFileName: string);
    function FirstFrameWithSource: Integer;
    procedure ShowDebugFramePlace;
    function MoveLineAt(AIndex: Integer): UnicodeString;
    procedure ReadMoveLines;
    procedure KeepDebuggedTexts(const AExecutable: string);
    function HasChangedSinceBuilt(const AFileName: string): Boolean;
    procedure EnsureDebugClient;
    function LaunchDebugger(const APlan: TRunPlan): Boolean;
    function MayDebug: Boolean;
    procedure PollDebugging;
    procedure ReadDebugOutput;
    function GetDebugging: Boolean;
    function GetDebugState: TTyDebugClientState;
    function GetDebugStop: TTyDebugStop;
    function GetDebugStopEpoch: Int64;
    function GetDebugThread: Int64;
    function GetDebugFrames: TTyDebugFrames;
    function GetDebugReason: string;
    function GetDebugChanges: Integer;
    procedure RestoreSetAsideArtifact;
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure NoteOutlineResponse(const AResponse: TTyLangResponse);
    procedure NoteAnswer(AKind: TTyLangRequestKind;
      const AResponse: TTyLangResponse);
    procedure NoteRenameResponse(const AResponse: TTyLangResponse);
    procedure PollTaskRuns;
    procedure PollTerminals;
    procedure RebuildAnalysisContext;
    function AnalysisKey: string;
    function LoneAnalysisPath: string;
    procedure ReleaseRunner;
    procedure RouteTaskDiagnostics;
    procedure StopActiveOperation;
    procedure RefreshOutlineIfStale;
    procedure SynchroniseMirrors;
    function TypingHasSettled: Boolean;
  public
    constructor Create(AEditorView: TTyEditorView;
      AOutputChannels: TTyOutputChannels; const ADialogs: ITyAppDialogs;
      const AToolchains: ITyToolchainSource;
      const AProcesses: ITyProcessFactory;
      const AProductVersion, APrimaryConfigPath, AWorkerPath: string);
    destructor Destroy; override;
    function ActivateDocument(AIndex: Integer): Boolean;
    function Build: Boolean;
    function CanBuild: Boolean;
    function CanOpen: Boolean;
    function CanRun: Boolean;
    function CanSave: Boolean;
    function CanStop: Boolean;
    function CloseDocument(AIndex: Integer): Boolean;
    function ConfirmClose: Boolean;
    function SplitActiveView: Integer;
    function ActiveViewCount: Integer;
    function ActiveViewId(AIndex: Integer): Integer;
    function ActiveAdapterForPoll: TTyMultiViewAdapter;
    function CloseActiveView(const AViewId: Integer): Boolean;
    procedure CommitActiveViewEdit(const AViewId: Integer;
      const AText: UnicodeString);
    procedure RefreshActiveEditor;
    function ActiveViewText(const AViewId: Integer): UnicodeString;
    function ActiveUndoHistoryCount: Integer;
    function CanUndoActiveView: Boolean;
    function CanRedoActiveView: Boolean;
    procedure UndoActiveView;
    procedure RedoActiveView;
    function DocumentOfPath(const APath: string): TTyDocument;
    function OpenBehind(const APath: string): Boolean;
    procedure CommitDocumentEdit(ADocument: TTyDocument;
      const AText: UnicodeString);
    function CanUndoDocument(ADocument: TTyDocument): Boolean;
    function CanRedoDocument(ADocument: TTyDocument): Boolean;
    procedure UndoDocument(ADocument: TTyDocument);
    procedure RedoDocument(ADocument: TTyDocument);
    function SaveDocument(ADocument: TTyDocument): Boolean;
    function SaveModule: Boolean;
    function OtherHalf(const APath: string): TTyDocument;
    function DesignFolders(const AFormPath: string): TStringArray;
    function FramesFor(const AUnitPath: string): TTyProjectForms;
    procedure NeedPackage(const AUnitPath, AName, AComponentUnit: string);
    function UnitOfType(const AType, AComponentUnit,
      APackage: string): string;
    function AddToProject(const APath: string): Boolean;
    function RemoveFromProject(const APath: string): Boolean;
    function KnownPackages: TStringArray;
    function PackageNameOf(const AKnown: string): string;
    function FindLoadedProject(const APath: string): TTyProject;
    function NewProjectOptions: TTyProjectOptions;
    function RereadProject(AProject: TTyProject): Boolean;
    function FindLoadedPackage(const APath: string): TTyPackage;
    function NewPackageOptions(const APath: string): TTyLpiOptions;
    function SavePackageOptions(const APath: string;
      AOptions: TTyLpiOptions; out AReason: string): Boolean;
    function AddToPackage(const APackage, APath: string): Boolean;
    function RemoveFromPackage(const APackage, APath: string): Boolean;
    function DescribePackageFile(const APackage,
      APath: string): TTyLpkFile;
    function BuildPackage(const APath: string;
      AIntent: TBuildIntent): Boolean;
    function SaveAll: Boolean;
    function TakeCreatedProject: string;
    function TakeCreatedDesign: string;
    property ProjectRevision: Integer read FProjectRevision;
    property SaveCount: Integer read FSaveCount;
    procedure UsePrimaryConfig(const APath: string);
    procedure RenewAnalysisContext;
    property BuildsBeforeLaunch: Boolean read FBuildsBeforeLaunch
      write FBuildsBeforeLaunch;
    property PrimaryConfigPath: string read FPrimaryConfigPath;
    property OnBeforeSave: TTyBeforeSaveEvent read FOnBeforeSave
      write FOnBeforeSave;
    function LazarusFolder: string;
    function LocatedLazBuild: string;
    function ActiveNeedsReconciliation: Boolean;
    function ReconcileActiveDocument(const ABaseBytes: RawByteString;
      const ARemoteBytes: RawByteString): TTyReconcileResult;
    procedure CommitActiveReconciliation(const AResult: TTyReconcileResult);
    function CancelActiveReconciliation: TTyReconcileResult;
    function ActiveExternalChange: TTyExternalChange;
    function ReloadActiveDocument(out AError: string): Boolean;
    procedure KeepActiveDocument;
    function MergeActiveExternalChange(out AError: string): Boolean;
    function ExternalChangeReadCountForTest: Integer;
    function LanguageAvailable(out AReason: string): Boolean;
    function GoToDefinition(ALine, AColumn: Integer): Boolean;
    function AskLanguage(AKind: TTyLangRequestKind; ALine,
      AColumn: Integer; const APrefix: string;
      const AScope: string = ''): Boolean;
    procedure WantUnits;
    function TakeAnswer(AKind: TTyLangRequestKind;
      out AResponse: TTyLangResponse): Boolean;
    function AnswerIsComing(AKind: TTyLangRequestKind): Boolean;
    procedure ForgetAnswer(AKind: TTyLangRequestKind);
    function RequestJump(ALine, AColumn: Integer): Boolean;
    function RequestOutline: Boolean;
    procedure SetOutlineForTest(const APath: string; AVersion: QWord;
      const AItems: TTyLangItems);
    procedure HandleLanguageResponse(Sender: TObject;
      AKind: TTyLangRequestKind; const AResponse: TTyLangResponse);
    function RequestReferences(ALine, AColumn: Integer): Boolean;
    function RequestRename(ALine, AColumn: Integer;
      const ANewName: UnicodeString): Boolean;
    function CommitRename(out AReason: string): Boolean;
    function AwaitsAnswer: Boolean;
    function PollLanguageAnswer: Boolean;
    function DebugAnswersDue: Boolean;
    function PollDebugAnswers: Boolean;
    function BreakpointHits(const AFileName: string;
      ALine: Integer): Integer;
    function SearchPending: Boolean;
    function TakeSearchReport(out AReport: TTyWorkspaceSearchReport): Boolean;
    function ReplaceHits(const AReport: TTyWorkspaceSearchReport;
      const AChosen: array of Integer; out AFiles: Integer;
      out AReason: string): Boolean;
    function CanUndoReplace: Boolean;
    function UndoReplace(out ALeft: TStringArray;
      out AReason: string): Boolean;
    procedure StartSearch(const AWish: TTySearchWish); overload;
    procedure StartSearch(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions); overload;
    function NavigateDiagnostic(ARow: Integer): Boolean;
    function NavigateDiagnosticRecord(
      const ADiagnostic: TCompilerDiagnostic): Boolean;
    function NavigateTaskDiagnostic(const ATaskName: string;
      ADiagnosticIndex: Integer): Boolean;
    function NavigateTo(ALine, AColumn: Integer): Boolean;
    function NavigateToLocation(const APath: string;
      ALine, AColumn: Integer): Boolean;
    function OpenFile: Boolean; overload;
    function OpenFile(const APath: string): Boolean; overload;
    function OpenProject(const APath: string): Boolean;
    function RestoreProject(const APath: string): Boolean;
    function OpenGroup(const APath: string): Boolean;
    function GroupTargetProblem(const APath: string): string;
    function GroupPath: string;
    function IsGroupTarget(const APath: string): Boolean;
    function IsIdle: Boolean;
    function HasProjects: Boolean;
    function IsOpenHere(const APath: string): Boolean;
    function CanReadProject(const APath: string): Boolean;
    procedure LeaveWorkspace;
    function HasActiveOperations: Boolean;
    function ActiveOperationNames: string;
    property OutsideOperation: string read FOutsideOperation
      write FOutsideOperation;
    function MayLeaveProject(const APath: string): Boolean;
    function NewGroup(const APath: string): Boolean;
    procedure CloseGroup;
    function AddToGroup(const APath: string): Boolean;
    function RemoveFromGroup(const APath: string): Boolean;
    function MoveInGroup(const APath: string; AUp: Boolean): Boolean;
    function MayMoveInGroup(const APath: string; AUp: Boolean): Boolean;
    function SetActiveProject(const APath: string): Boolean;
    function BuildProject(const AProjectPath: string;
      AIntent: TBuildIntent): Boolean;
    function BuildAll: Boolean;
    function BreakpointDetail(const AFileName: string;
      ALine: Integer): TTyBreakpointDetail;
    procedure SetBreakpointDetail(const AFileName: string; ALine: Integer;
      const ADetail: TTyBreakpointDetail);
    procedure RemoveBreakpoint(const AFileName: string; ALine: Integer);
    procedure RemoveAllBreakpoints;
    function WatchList: TStringArray;
    procedure SetWatchList(const AExpressions: array of string);
    procedure AddWatch(const AExpression: string);
    procedure ChangeWatch(AIndex: Integer; const AExpression: string);
    function RunToCursor(const AFileName: string; ALine: Integer): Boolean;
    procedure ForgetRunToCursor;
    procedure ChangeValue(const AExpression, AValue: string);
    procedure SetDebugExceptions(const AExceptions: TTyDebugExceptions);
    property WatchRevision: Integer read FWatchRevision;
    function ToggleBreakpoint(const AFileName: string;
      ALine: Integer): Boolean;
    function BreakpointLines(const AFileName: string): TTyBreakpointLines;
    function BreakpointsOf(const AFileName: string): TTyDebugBreakpointLines;
    function ToggleBookmark(ALine: Integer;
      ANumber: Integer = LineMarkFree): Boolean;
    function TryBookmarkStep(ALine: Integer; AForward: Boolean;
      out APlace: TTyPlacedMark): Boolean;
    function ReopenWith(const ACoding: TTyTextCoding): Boolean;
    function SaveWith(const ACoding: TTyTextCoding): Boolean;
    procedure ChangeLineEnding(AEnding: TTyLineEnding);
    function KeptCodings: TStringArray;
    procedure KeepCodings(const ACodings: array of string);
    property AnalysisContext: TTyAnalysisContext read FAnalysisContext;
    property Symbols: TTySymbolIndex read FSymbols;
    property Bookmarks: TTyLineMarks read FBookmarks;
    property Breakpoints: TTyLineMarks read FBreakpoints;
    function BreakpointStateAt(const AFileName: string;
      ALine: Integer): TTyDebugBreakpointState;
    function StartDebugging: Boolean;
    function RestartDebugging: Boolean;
    function TakeRestart: Boolean;
    property DebugsATest: Boolean read FDebugsATest;
    property DebugSessions: Integer read FDebugSessions;
    function ProgramIsFresh(const AProjectPath: string): Boolean;
    function TryProgramSpec(const AProjectPath: string;
      out ASpec: TProcessSpec; out AReason: string): Boolean;
    function DebugProgram(const ASpec: TProcessSpec): Boolean;
    procedure DebugContinue;
    procedure DebugStepOver;
    procedure DebugStepInto;
    procedure DebugStepOut;
    procedure DebugPause;
    procedure StopDebugging;
    procedure SelectDebugFrame(AFrame: Integer; AThread: Int64 = 0);
    procedure SelectDebugThread(AThread: Int64);
    procedure AskDebugThreads;
    procedure AskNextPlaces;
    function MayMoveNextTo(ALine: Integer): Boolean;
    function MoveNextStatement(const AFileName: string; ALine: Integer;
      AThread: Int64): Boolean;
    function TakeMoveRefusal(out AReason: string): Boolean;
    procedure RefreshCallStack;
    function DebugThreadName: string;
    function PeekValue(const AExpression: string): Boolean;
    function TakePeek(const AExpression: string;
      out AValue: TTyDebugVariable): Boolean;
    property Debugging: Boolean read GetDebugging;
    property DebugState: TTyDebugClientState read GetDebugState;
    property DebugStop: TTyDebugStop read GetDebugStop;
    property DebugStopEpoch: Int64 read GetDebugStopEpoch;
    property DebugThread: Int64 read GetDebugThread;
    property DebugFrames: TTyDebugFrames read GetDebugFrames;
    property DebugFrame: Integer read FDebugFrame;
    property CallStack: TTyCallStack read FCallStack;
    property DebugValues: TTyDebugValues read FDebugValues;
    property DebugReason: string read GetDebugReason;
    property DebugChanges: Integer read GetDebugChanges;
    procedure SetRunningExecutable(const APath: string;
      const AArguments: array of string);
    function Relaunch(const AOpenPath: string): Boolean;
    property RelaunchAvailable: Boolean read FRelaunchAvailable;
    function BuildAllRemaining: Integer;
    function BuildContextProject: TTyProject;
    function BuildStepsStarted: QWord;
    function ActiveProjectPath: string;
    function OpenPackage(const APath: string): Boolean;
    function ActiveBuildContext: TTyBuildContext;
    function UnresolvedPackageForProject: string;
    function Run: Boolean;
    function RunProfile(const AProfile: TTyLaunchProfile;
      AGraph: TTyWorkspaceGraph): Boolean;
    function Save: Boolean;
    function SaveAs: Boolean;
    function SaveQuietly(ADocument: TTyDocument;
      out AReason: string): Boolean;
    function ReloadQuietly(out AError: string): Boolean;
    function Stop: Boolean;
    function OpenTerminal(const AId, AWorkingDirectory: string;
      const AProfile: TTyShellProfile; ACols, ARows: Integer;
      AScrollbackLimit: SizeUInt;
      const AProvider: ITyTerminalProvider): Boolean;
    function CloseTerminal(const AId: string): Boolean;
    function FindTerminal(const AId: string): TTyTerminalSession;
    function RunTask(const AName: string; out AError: string): Boolean;
    function RunDefaultTaskInGroup(const AGroup: string;
      out AError: string): Boolean;
    function RunExternalTool(const AName: string;
      out AError: string): Boolean;
    function RerunTask(const AName: string; out AError: string): Boolean;
    function RunDegradedTaskForTest(const AName: string; const AReason: string;
      out AError: string): Boolean;
    function FailureLatchForTest: string;
    function ReportCrashedTaskRuns: Boolean;
    function AutoRunTask(const AName: string; out AError: string): Boolean;
    function RunOnSaveTasks(out AError: string): Boolean;
    function CanAutoRun(const ATask: TTyTask): Boolean;
    function IsTaskTrusted(const ATask: TTyTask): Boolean;
    function CanRunOnOpen(const ATask: TTyTask): Boolean;
    function CanRunOnSave(const ATask: TTyTask): Boolean;
    function PreviewTaskPlan(const AName: string;
      out APreview: TTyTaskPreview; out AError: string): Boolean;
    function LastTaskResultFor(const AName: string;
      out AEntry: TTyTaskHistoryEntry): Boolean;
    function CommitStaged(const ASnapshot: TTyRepositorySnapshot;
      const AMessage: UnicodeString; out AError: string): Boolean;
    function StagePath(const ASnapshot: TTyRepositorySnapshot;
      const APath: UTF8String; out AError: string): Boolean;
    function UnstagePath(const ASnapshot: TTyRepositorySnapshot;
      const APath: UTF8String; out AError: string): Boolean;
    function PullRepository(const ASnapshot: TTyRepositorySnapshot;
      out AError: string): Boolean;
    function ResyncOpenDocuments(AProvider: TTyGitProvider;
      out AError: string): Boolean;
    function EvaluatePackageHealth: TTyPackageHealthFindings;
    function DeployArtifact(const AArtifact: TTyArtifact;
      out AOperation: TTyDeployOperation; out AError: string): Boolean;
    function LastArtifact(const AProjectPath: string;
      out AArtifact: TTyArtifact): Boolean;
    function StartupArtifact(out AArtifact: TTyArtifact;
      out AReason: string): Boolean;
    function CheckDeployDestination(const AArtifact: TTyArtifact;
      const ADestination: string; out AResolved, AReason: string): Boolean;
    procedure RecordArtifactForTest(const AProjectPath, AArtifact: string);
    function BeginMerge(const ASnapshot: TTyRepositorySnapshot;
      const APath, ABase, AOurs, ATheirs: UTF8String;
      out AError: string): Boolean;
    function OpenMerge(const ASnapshot: TTyRepositorySnapshot;
      const APath: UTF8String; out AIndex: Integer;
      out AError: string): Boolean;
    function CloseMergeSession(AIndex: Integer): Boolean;
    function SearchTemplates(const AQuery: string
      ): TTyTemplateManifestArray;
    function SelectTemplate(const ATemplateId: string;
      out AError: string): Boolean;
    function SetTemplateInput(const AName, AValue: string;
      out AError: string): Boolean;
    procedure SuggestNames(const AFolder: string);
    function BuildCreationPlan(out AError: string): TTyGenerationPlan;
    function CommitCreationPlan(const APlan: TTyGenerationPlan;
      const AStagingDir, ATargetDir: string; out AError: string): Boolean;
    function BuildExportPlan(const ASourceDir, AProjectName: string;
      const ALpkPath, ATargetDir: string;
      out AError: string): TTyGenerationPlan;
    function CommitExportPlan(const APlan: TTyGenerationPlan;
      const AStagingDir, ATargetDir: string; out AError: string): Boolean;
    function PreviewExportPlan(const APlan: TTyGenerationPlan): TStringList;
    function StartHelpSession: Integer;
    procedure CloseHelpSession(AIndex: Integer);
    function RegisterHelpContent(AIndex: Integer;
      const ASource: TTyDocSource; const ASymbolName, AContent: string;
      out AError: string): Boolean;
    function OpenHelpSymbol(AIndex: Integer; const ASymbol: TTySymbolId;
      out AError: string): Boolean;
    function ChooseHelpSource(AIndex: Integer; const ASourceId: string;
      out AError: string): Boolean;
    function ResolveHelpSymbol(const ACaretText: string;
      const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
      out ASymbol: TTySymbolId; out AError: string): Boolean;
    function ResolveHelpCandidates(const ACaretText: string;
      const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
      out ACandidates: TTySymbolIds; out AError: string): Boolean;
    function RequestHelpLookup(AIndex: Integer; const ASymbol: TTySymbolId;
      out AError: string): Boolean;
    procedure HandleDocResponse(Sender: TObject; AKind: TTyDocRequestKind;
      const AResponse: TTyDocResponse);
    function ExplainDiagnosticLine(const ARawLine: string;
      out AHelp: TTyDiagnosticHelp; out AError: string): Boolean;
    function HelpSession(AIndex: Integer): TTyHelpSession;
    procedure ExplorerAddPackage(const APackageId, APackageVersion,
      ARoot: string);
    procedure ExplorerAddUnitOutline(const APackageId, AUnitName,
      AUnitPath: string; const AOutline: TTyLangItems);
    function ExplorerSearch(const AQuery: string): TTyApiNodes;
    function ExplorerNodeCount: Integer;
    function ExplorerRevision: Int64;
    function ExplorerNodeAt(AIndex: Integer): TTyApiNode;
    function OpenExplorerMember(const AQualifiedName: string;
      out AError: string): Boolean;
    function OpenFpdocDocument(const APath: string;
      out AError: string): Integer;
    procedure CloseFpdocDocument(AIndex: Integer);
    function FpdocDocument(AIndex: Integer): TTyFpdocDocument;
    function FpdocInsertSkeleton(AIndex: Integer;
      const ASymbol: TTySymbolId; out AError: string): Boolean;
    function StartFpdocBuild(const AExecutable: string;
      const AArguments: array of string; const AWorkingDirectory: string;
      out AError: string): Integer;
    procedure CloseFpdocBuild(AIndex: Integer);
    function FpdocBuild(AIndex: Integer): TTyFpdocBuild;
    procedure AddDeployProvider(const AProvider: IDeployProvider);
    procedure AddExternalTool(const ATool: TTyExternalTool);
    procedure AddTask(const ATask: TTyTask);
    function RegisterExecutionTarget(
      const ATarget: TTyExecutionTarget): Boolean;
    function SuggestDetectedTask(const ATask: TTyTask): Boolean;
    function AcceptSuggestedTask(const AName: string): Boolean;
    function RedefineTask(const ATask: TTyTask): Boolean;
    function TryFindTask(const AName: string;
      out ATask: TTyTask): Boolean;
    function TasksInGroup(const AGroup: string): TTyTaskArray;
    procedure DeclaredTaskGroups(out AGroups: TTyTaskNameArray;
      out ACounts: TTyTaskCountArray);
    procedure RegisterCommandTask(const AId, ATitle: string;
      AHandler: TTyCommandExecute);
    function IsCommandTaskRegistered(const ACommandId: string): Boolean;
    function LastCommandInvocation: TTyCommandInvocation;
    function CommandInvocationCount: Integer;
    procedure BindTaskSidecar(const APath: string);
    function BindWorkspaceTasks(const AWorkspaceRoot: string;
      out AError: string): Boolean;
    function StopTask(const AName: string): Boolean;
    function GetExternalTool(AIndex: Integer): TTyExternalTool;
    function GetExternalToolCount: Integer;
    function ImportExternalTools(const APath: string): Boolean;
    procedure SetBuildHooks(const AHooks: TTyBuildHooks);
    procedure SetLaunchHooks(const AHooks: TTyLaunchHooks);
    procedure SetDeployHooks(const AHooks: TTyDeployHooks);
    procedure SetDebugHooks(const AHooks: TTyDebugHooks);
    procedure SetDialogsForTest(const ADialogs: ITyAppDialogs);
    procedure CloseProject;
    procedure NoteRepositorySnapshot(const ASnapshot: TTyRepositorySnapshot);
    procedure Poll;
    procedure CancelRename;
    procedure SetActiveConfiguration(const AName: string);
    procedure SetActiveTarget(const ATarget: TTyBuildTarget);
    function ActivePlatform: TTyPlatform;
    function Platforms: TTyPlatforms;
    procedure ChoosePlatform(const AName: string);
    procedure SetCompilers(const AFolders, ACompilers: TStringArray);
    function CanLaunch: Boolean;
    function Launch(AKind: TTyLaunchKind): Boolean;
    function LaunchObstacle: string;
    function LaunchPending: Boolean;
    function TakeLaunched: TTyLaunchKind;
    property CompilerFolders: TStringArray read FCompilerFolders
      write FCompilerFolders;
    procedure SetDeployTarget(const ATarget: TTyDeployTarget);
    procedure SetRepositoryStatus(const ABranch: string;
      AAhead, ABehind: Integer);
    procedure SetStartupProject(const APath: string);
    procedure SetActiveProfile(const AName: string);
    property ActiveConfiguration: string read FActiveConfiguration;
    property ActiveProfileName: string read FActiveProfileName;
    property ActiveTarget: TTyBuildTarget read FActiveTarget;
    property Graph: TTyWorkspaceGraph read FGraph;
    property PendingRenameReason: string read FPendingRenameReason;
    property PendingRenameEdit: TTyWorkspaceEdit read FPendingRename;
    property PendingRenameName: UnicodeString read FPendingRenameName;
    property PendingRenameRevision: QWord read FPendingRenameRevision;
    property PendingRenameValid: Boolean read FPendingRenameValid;
    property RenameRequestCorrelation: Int64 read FRenameCorrelation;
    property RenameRequestPending: Boolean read FRenameRequestPending;
    property StartupProjectPath: string read FStartupProjectPath;
    property ArtifactAvailable: Boolean read GetArtifactAvailable;
    property ArtifactPath: string read FArtifactPath;
    property BuiltVersion: QWord read FBuiltVersion;
    property Document: TTyDocument read GetDocument;
    property Documents: TTyDocumentStore read FStore;
    property LastOpenReason: TTyOpenReason read FLastOpenReason;
    property FocusRevision: QWord read FFocusRevision;
    property Jumps: QWord read FJumps;
    property LastBuildSucceeded: Boolean read FBuildSucceeded;
    property LastExitCode: Integer read FLastExitCode;
    property LastStopOutcome: TProcessStopOutcome read FLastStopOutcome;
    property Outline: TTyLangItems read FOutline;
    property OutlineForPath: string read FOutlineForPath;
    property OutlineRevision: QWord read FOutlineRevision;
    property OperationState: TAppOperationState read FOperationState;
    property OutputChannels: TTyOutputChannels read FOutputChannels;
    property Project: TTyProject read FProject;
    property StatusText: string read GetStatusText;
    function StatusItemText(AItem: TTyStatusItem): string;
    procedure ToolchainDiscoveryFinished(AFound: Boolean);
    property ToolchainVersion: string read FToolchainVersion;
    property TerminalCount: Integer read GetTerminalCount;
    property Terminals[AIndex: Integer]: TTyTerminalSession read GetTerminal;
    property TaskRunCount: Integer read GetTaskRunCount;
    property ExecutionTargetCount: Integer read GetExecutionTargetCount;
    property SuggestedTaskCount: Integer read GetSuggestedTaskCount;
    property TaskRuns[AIndex: Integer]: TTyTaskRun read GetTaskRun;
    property DeclaredTaskCount: Integer read GetDeclaredTaskCount;
    property DeclaredTasks[AIndex: Integer]: TTyTask read GetDeclaredTask;
    property TasksError: string read FTasksError;
    property HistoryCount: Integer read GetHistoryCount;
    property HistoryEntry[AIndex: Integer]: TTyTaskHistoryEntry
      read GetHistoryEntry;
    property BuildHooks: TTyBuildHooks read GetBuildHooks;
    property LaunchHooks: TTyLaunchHooks read GetLaunchHooks;
    property DeployHooks: TTyDeployHooks read GetDeployHooks;
    property DebugHooks: TTyDebugHooks read GetDebugHooks;
    property TaskDiagnostics: TTyTaskDiagnosticArray read FTaskDiagnostics;
    property TaskStatusText: string read GetTaskStatusText;
    property LastDeploySucceeded: Boolean read FLastDeploySucceeded;
    property LastDeployError: string read FLastDeployError;
    property DeployRunning: Boolean read GetDeployRunning;
    property LastDeployOperation: TTyDeployOperation read FLastDeployOperation;
    property ExternalToolCount: Integer read GetExternalToolCount;
    property ExternalTools[AIndex: Integer]: TTyExternalTool
      read GetExternalTool;
    property RepositoryRegistry: TTyRepositoryRegistry read FRepositories;
    property HealthFindings: TTyPackageHealthFindings read FHealthFindings;
    property DeployTarget: TTyDeployTarget read FDeployTarget;
    property MergeSessionCount: Integer read GetMergeSessionCount;
    property MergeSessions[AIndex: Integer]: TTyMergeSession
      read GetMergeSession;
    property TemplateCatalog: TTyTemplateCatalog read FCatalog;
    property HelpSessionCount: Integer read GetHelpSessionCount;
    property FpdocDocumentCount: Integer read GetFpdocDocumentCount;
    property FpdocBuildCount: Integer read GetFpdocBuildCount;
  end;

function ProblemsRenderDue(ABuilding: Boolean;
  ALastRender, ANow: QWord): Boolean;

implementation

uses
  tyfpcode.core.paths, tyfpcode.app.editortabs, tyfpcode.app.freshness,
  tyfpcode.app.symbolsources,
  tyfpcode.design.formunit, tyfpcode.design.lfmtext,
  tyfpcode.app.preferences,
  tyfpcode.lazarus.lpgprovider, tyfpcode.lazarus.lpiprovider,
  tyfpcode.term.import,
  tyfpcode.create.lazarusimport;

function ProblemsRenderDue(ABuilding: Boolean;
  ALastRender, ANow: QWord): Boolean;
begin
  Result := not ABuilding or (ALastRender = 0) or
    (ANow - ALastRender >= ProblemsBuildPaceMs);
end;

function SameProjectPath(const ALeft, ARight: string): Boolean;
begin
  if (ALeft = '') or (ARight = '') then
    Exit(False);
  Result := (ALeft = ARight) or
    SameExpandedPath(ExpandedPath(ALeft), ExpandedPath(ARight));
end;

const
  ControllerShutdownPollMs = 10;
  StatusFieldSeparator = '  |  ';
  StatusItemSeparator = ' · ';

resourcestring
  StatusBranchSyncFormat = '%s ↑%d ↓%d';
  StatusLineEndingMixed = 'Mixed';
  StatusLanguagePascal = 'Pascal';
  StatusLanguageForm = 'Lazarus Form';
  StatusLanguageProject = 'Lazarus Project';
  StatusLanguagePlainText = 'Plain Text';

const
  UnitOutputFolderName = 'lib';
  DocLookupPrefix = 'documented in ';

type
  TTyControllerDocumentOpener = class(TInterfacedObject,
    ITyCreatedDocumentOpener)
  private
    FOwner: TAppController;
  public
    constructor Create(AOwner: TAppController);
    procedure OpenDocument(const AFullPath: string);
    procedure OpenDesigner(const AFullPath: string);
  end;

  TTyControllerGraphTarget = class(TInterfacedObject, ITyGraphApplyTarget)
  private
    FOwner: TAppController;
  public
    constructor Create(AOwner: TAppController);
    procedure AddUnit(const ARelPath, AUnitName: string);
    procedure AddDependency(const APackageId, AVersion: string);
  end;

  TTyControllerTexts = class(TInterfacedObject, ITyProjectTexts)
  private
    FOwner: TAppController;
  public
    constructor Create(AOwner: TAppController);
    function Read(const APath: string; out AText: string): Boolean;
    function Write(const APath, AText: string;
      out AReason: string): Boolean;
  end;

constructor TTyControllerDocumentOpener.Create(AOwner: TAppController);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TTyControllerDocumentOpener.OpenDocument(const AFullPath: string);
begin
  if SameText(ExtractFileExt(AFullPath), '.lpi') then
  begin
    if FOwner.OpenProject(AFullPath) then
      FOwner.FCreatedProject := AFullPath;
  end
  else if SameText(ExtractFileExt(AFullPath), '.lpk') then
    FOwner.FCreatedProject := AFullPath
  else
    FOwner.OpenFile(AFullPath);
end;

procedure TTyControllerDocumentOpener.OpenDesigner(const AFullPath: string);
begin
  if FOwner.OpenFile(AFullPath) then
    FOwner.FCreatedDesign := AFullPath;
end;

constructor TTyControllerGraphTarget.Create(AOwner: TAppController);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TTyControllerGraphTarget.AddUnit(const ARelPath,
  AUnitName: string);
begin
  FOwner.JoinCreatedUnit(ARelPath, AUnitName);
end;

procedure TTyControllerGraphTarget.AddDependency(const APackageId,
  AVersion: string);
begin
  FOwner.JoinCreatedPackage(APackageId);
end;

constructor TTyControllerTexts.Create(AOwner: TAppController);
begin
  inherited Create;
  FOwner := AOwner;
end;

function TTyControllerTexts.Read(const APath: string;
  out AText: string): Boolean;
var
  Document: TTyDocument;
begin
  AText := '';
  Document := FOwner.DocumentOfPath(APath);
  if Assigned(Document) then
  begin
    AText := UTF8Encode(Document.Text);
    Exit(True);
  end;
  Result := FileExists(APath);
  if not Result then
    Exit;
  try
    Document := TTyDocument.Load(APath);
    try
      AText := UTF8Encode(Document.Text);
    finally
      Document.Free;
    end;
  except
    on E: Exception do
      Result := False;
  end;
end;

function TTyControllerTexts.Write(const APath, AText: string;
  out AReason: string): Boolean;
var
  Document: TTyDocument;
  WasModified: Boolean;
begin
  AReason := '';
  Result := False;
  Document := FOwner.DocumentOfPath(APath);
  try
    if Assigned(Document) then
    begin
      WasModified := Document.Modified;
      FOwner.CommitDocumentEdit(Document, UTF8Decode(AText));
      if not WasModified then
        Document.Save;
      Exit(True);
    end;
    Document := TTyDocument.Load(APath);
    try
      Document.ReplaceText(UTF8Decode(AText));
      Document.Save;
    finally
      Document.Free;
    end;
    Result := True;
  except
    on E: Exception do
      AReason := E.Message;
  end;
end;

constructor TFpcToolchainSource.Create;
begin
  inherited Create;
end;

constructor TFpcToolchainSource.Create(ARegistry: TTyToolchainRegistry;
  ASettings: TTyUserSettings);
begin
  inherited Create;
  FRegistry := ARegistry;
  FSettings := ASettings;
end;

function TFpcToolchainSource.BindToolchain(
  const AToolchainId: string): Boolean;
begin
  Result := Assigned(FRegistry) and Assigned(FSettings) and
    FRegistry.Contains(AToolchainId);
  if not Result then
    Exit;
  if FWorkspaceId <> '' then
    FSettings.WorkspaceDefaultToolchainId[FWorkspaceId] := AToolchainId
  else
    FSettings.DefaultToolchainId := AToolchainId;
  FSettings.Save;
end;

function TFpcToolchainSource.BoundToolchainId: string;
begin
  Result := '';
  if not Assigned(FSettings) then
    Exit;
  if FWorkspaceId <> '' then
  begin
    Result := FSettings.WorkspaceDefaultToolchainId[FWorkspaceId];
    if Result <> '' then
      Exit;
  end;
  Result := FSettings.DefaultToolchainId;
end;

function TFpcToolchainSource.GetWorkspaceId: string;
begin
  Result := FWorkspaceId;
end;

procedure TFpcToolchainSource.SetWorkspaceId(const AValue: string);
begin
  FWorkspaceId := AValue;
end;

function TFpcToolchainSource.Known: TFpcToolchain;
var
  Identity: TFpcToolchainIdentity;
begin
  if Assigned(FRegistry) then
  begin
    if (BoundToolchainId <> '') and
      FRegistry.TryFind(BoundToolchainId, Identity) and Identity.IsValid then
      Exit(Identity.Compiler);
    if FRegistry.TryFirstValid(Identity) then
      Exit(Identity.Compiler);
  end;
  if FResolved then
    Exit(FCached);
  Result := Default(TFpcToolchain);
  Result.ErrorReason := ToolchainNotYetKnownText;
end;

function TFpcToolchainSource.Locate: TFpcToolchain;
begin
  Result := Known;
  if Result.IsValid then
    Exit;
  Result := TFpcToolchainLocator.Find;
  if Result.IsValid then
  begin
    FCached := Result;
    FResolved := True;
  end;
end;

const
  LazBuildProgram = 'lazbuild'{$IFDEF WINDOWS} + '.exe'{$ENDIF};

function TFpcToolchainSource.LocateLazBuild: string;
var
  Identity: TFpcToolchainIdentity;
  Origin: TTyToolchainOrigin;
begin
  if Assigned(FSettings) then
  begin
    Result := FSettings.Values[PrefLazarusFolder];
    if Result <> '' then
      Result := IncludeTrailingPathDelimiter(Result) + LazBuildProgram;
    if (Result <> '') and FileExists(Result) then
      Exit;
  end;
  if Assigned(FRegistry) then
  begin
    if (BoundToolchainId <> '') and
      FRegistry.TryFind(BoundToolchainId, Identity) and Identity.IsValid and
      (Identity.LazBuildPath <> '') then
      Exit(Identity.LazBuildPath);
    if FRegistry.TryFirstValid(Identity) and
      (Identity.LazBuildPath <> '') then
      Exit(Identity.LazBuildPath);
  end;
  Result := FindLazBuildCandidate(Origin);
  if Result <> '' then
    Result := ExpandFileName(Result);
end;

function IsRootedPath(const APath: string): Boolean;
begin
  Result := (APath <> '') and ((APath[1] = PathDelim) or (APath[1] = '/') or
    (ExtractFileDrive(APath) <> ''));
end;

function OperationName(AState: TAppOperationState): string;
begin
  case AState of
    aosBuilding: Result := 'Building';
    aosRunning: Result := 'Running';
    aosStopping: Result := 'Stopping';
  else
    Result := 'Idle';
  end;
end;

function OperationNoun(AState: TAppOperationState): string;
begin
  case AState of
    aosBuilding: Result := 'Build';
    aosRunning, aosStopping: Result := 'Run';
  else
    Result := 'Operation';
  end;
end;

function CompletionText(AState: TAppOperationState;
  AExitCode: Integer): string;
begin
  Result := OperationNoun(AState) + ' finished with exit code ' +
    IntToStr(AExitCode);
end;

function AbandonmentText(AState: TAppOperationState): string;
begin
  Result := OperationNoun(AState) +
    ' abandoned: no exit was observed within the stop deadline';
end;

constructor TAppController.Create(AEditorView: TTyEditorView;
  AOutputChannels: TTyOutputChannels; const ADialogs: ITyAppDialogs;
  const AToolchains: ITyToolchainSource; const AProcesses: ITyProcessFactory;
  const AProductVersion, APrimaryConfigPath, AWorkerPath: string);
begin
  inherited Create;
  if not Assigned(AEditorView) then
    raise EArgumentNilException.Create('Editor view must be assigned');
  if not Assigned(AOutputChannels) then
    raise EArgumentNilException.Create('Output channels must be assigned');
  if not Assigned(ADialogs) then
    raise EArgumentNilException.Create('Dialogs must be assigned');
  if not Assigned(AToolchains) then
    raise EArgumentNilException.Create('Toolchain source must be assigned');
  if not Assigned(AProcesses) then
    raise EArgumentNilException.Create('Process factory must be assigned');
  FEditorView := AEditorView;
  FEditorView.SetOnCommit(@HandleEditorCommit);
  FOutputChannels := AOutputChannels;
  FDialogs := ADialogs;
  FToolchains := AToolchains;
  FProcesses := AProcesses;
  FPrimaryConfigPath := APrimaryConfigPath;
  FBuildsBeforeLaunch := True;
  FWorkerPath := AWorkerPath;
  FLanguage := TTyLanguageClient.Create(AProcesses, AWorkerPath);
  FSearch := TTyBackgroundSearch.Create;
  FSymbols := TTySymbolIndex.Create(TyFPCodeUserDataDirectory +
    UnitCacheFileName);
  FDebugValues := TTyDebugValues.Create(FSymbols);
  FCallStack := TTyCallStack.Create;
  FBookmarks := TTyLineMarks.Create;
  FBreakpoints := TTyLineMarks.Create;
  FDebugExceptions.Stop := True;
  FCodings := TStringList.Create;
  FDependencies := TStringList.Create;
  FDependencies.OwnsObjects := True;
  FLanguage.OnResponse := @HandleLanguageResponse;
  FProductVersion := AProductVersion;
  FOperationState := aosIdle;
  FStore := TTyDocumentStore.Create;
  FStore.OnOpened := @ApplyKeptCoding;
  FReconciler := TTyReconciler.Create;
  FWatcher := TTyExternalChangeWatcher.Create;
  FGraph := TTyWorkspaceGraph.Create;
  FTaskGraph := TTyTaskGraph.Create;
  FTaskStore := TTyTaskStore.Create('');
  SetLength(FTargets, 1);
  FTargets[0].Id := LocalExecutionTargetId;
  FTargets[0].Title := LocalExecutionTargetTitle;
  FTargets[0].SupportsPty := False;
  FTargets[0].SupportsShell := True;
  FCommands := TTyCommandTaskProvider.Create;
  FCommands.RegisterCommand(CommandBuildProjectId, 'Build Project',
    @HandleBuildProjectCommand);
  FHistory := TTyTaskHistory.Create;
  FRepositories := TTyRepositoryRegistry.Create('');
  FHealth := TTyPackageHealth.Create;
  FArtifactRegistry := TTyArtifactRegistry.Create;
  AddDeployProvider(TTyLocalDeployProvider.Create);
  FDeployTarget := Default(TTyDeployTarget);
  FActiveTarget := Default(TTyBuildTarget);
  FCatalog := TTyTemplateCatalog.Create;
  RegisterBuiltinTemplates(FCatalog);
  FOpener := TTyControllerDocumentOpener.Create(Self);
  FTexts := TTyControllerTexts.Create(Self);
  FProjectUnits := TTyProjectUnits.Create(FTexts);
  FGroupFiles := TTyGroupFiles.Create(FTexts);
  FPackageFiles := TTyPackageFiles.Create(FTexts);
  FFlow := TTyCreationFlow.Create(FCatalog,
    TTyControllerGraphTarget.Create(Self), FOpener);
  FDocChain := TTyDocChain.Create;
  FDocClient := TTyDocClient.Create(AProcesses, DocWorkerPath);
  FDocClient.OnResponse := @HandleDocResponse;
  FDocRestartsSeen := FDocClient.Restarts;
  FExplorer := TTyApiExplorer.Create;
end;

destructor TAppController.Destroy;
var
  Backing: TTyDocument;
  Index: Integer;
begin
  StopActiveOperation;
  FreeAndNil(FReplaced);
  FreeAndNil(FSearch);
  FreeAndNil(FDebugValues);
  FreeAndNil(FCallStack);
  FreeAndNil(FSymbols);
  FreeAndNil(FBookmarks);
  FreeAndNil(FBreakpoints);
  FreeAndNil(FCodings);
  FreeAndNil(FDebug);
  FreeAndNil(FDependencies);
  FreeAndNil(FPackageLinks);
  for Index := 0 to High(FTerminals) do
    FTerminals[Index].Free;
  SetLength(FTerminals, 0);
  for Index := 0 to High(FTaskRuns) do
    FTaskRuns[Index].Free;
  SetLength(FTaskRuns, 0);
  SetLength(FTaskRouted, 0);
  SetLength(FTaskChannels, 0);
  SetLength(FTaskDiagnostics, 0);
  for Index := 0 to High(FMergeSessions) do
    FMergeSessions[Index].Free;
  SetLength(FMergeSessions, 0);
  for Index := 0 to High(FHelpSessions) do
    FHelpSessions[Index].Free;
  SetLength(FHelpSessions, 0);
  SetLength(FPendingDocLookups, 0);
  for Index := 0 to High(FFpdocDocs) do
  begin
    Backing := FFpdocDocs[Index].Document;
    FFpdocDocs[Index].Free;
    Backing.Free;
  end;
  SetLength(FFpdocDocs, 0);
  for Index := 0 to High(FFpdocBuilds) do
    FFpdocBuilds[Index].Free;
  SetLength(FFpdocBuilds, 0);
  FreeAndNil(FExplorer);
  FreeAndNil(FDocClient);
  FreeAndNil(FDocChain);
  FreeAndNil(FFlow);
  FreeAndNil(FPackageFiles);
  FreeAndNil(FGroupFiles);
  FreeAndNil(FProjectUnits);
  FTexts := nil;
  FOpener := nil;
  FreeAndNil(FCatalog);
  FreeAndNil(FLanguage);
  if Assigned(FProject) then
    FGraph.ExtractProject(FProject);
  FreeAndNil(FProject);
  FreeAndNil(FGraph);
  FEditorView.Free;
  FEditorView := nil;
  FOutputChannels.Free;
  FOutputChannels := nil;
  FreeAndNil(FHealth);
  FreeAndNil(FArtifactRegistry);
  FreeAndNil(FTaskGraph);
  FreeAndNil(FTaskStore);
  FreeAndNil(FCommands);
  FreeAndNil(FHistory);
  FreeAndNil(FRepositories);
  FreeViewGraphs;
  FreeAndNil(FWatcher);
  FreeAndNil(FReconciler);
  FStore.Free;
  FStore := nil;
  FDialogs := nil;
  FToolchains := nil;
  FProcesses := nil;
  inherited Destroy;
end;

procedure TAppController.ToolchainDiscoveryFinished(AFound: Boolean);
var
  Toolchain: TFpcToolchain;
begin
  FToolchainSettled := True;
  if AFound then
    ResolveToolchain(Toolchain);
end;

function TAppController.ResolveToolchain(
  out AToolchain: TFpcToolchain): Boolean;
begin
  AToolchain := FToolchains.Locate;
  FToolchainSettled := True;
  Result := AToolchain.IsValid;
  if Result then
    FToolchainVersion := AToolchain.Version;
end;

function TAppController.CanOpen: Boolean;
begin
  Result := FOperationState = aosIdle;
end;

function TAppController.CanSave: Boolean;
var
  Half: TTyDocument;
begin
  Result := Assigned(FStore.Active) and FStore.Active.CanSave and
    (FStore.Active.Modified or
    (not FileExists(FStore.Active.Path) and KeepIsCurrent(FStore.Active)));
  if Result or not Assigned(FStore.Active) then
    Exit;
  Half := OtherHalf(FStore.Active.Path);
  Result := Assigned(Half) and Half.CanSave and Half.Modified;
end;

function TAppController.CanBuild: Boolean;
begin
  if FOperationState <> aosIdle then
    Exit(False);
  if Assigned(FProject) then
    Exit(FProject.UnitCount > 0);
  Result := Assigned(FStore.Active) and
    (FStore.Active.Encoding <> teUnsupported) and
    not (FStore.Active.Modified and not FStore.Active.CanSave);
end;

function DerivedFpcSourceDirectory(const ACompilerPath: string): string;
var
  Candidate: string;
begin
  Result := '';
  if ACompilerPath = '' then
    Exit;
  Candidate := ExtractFileDir(ExtractFileDir(ExtractFileDir(ACompilerPath)));
  if Candidate = '' then
    Exit;
  Candidate := IncludeTrailingPathDelimiter(Candidate) + 'source';
  if DirectoryExists(Candidate) then
    Result := Candidate;
end;

function DerivedLazarusDirectory(const ALazBuildPath: string): string;
begin
  Result := '';
  if ALazBuildPath = '' then
    Exit;
  Result := IncludeTrailingPathDelimiter(ExtractFileDir(ALazBuildPath));
  if not DirectoryExists(Result) then
    Result := '';
end;

function TAppController.ActiveBuildContext: TTyBuildContext;
var
  Toolchain: TFpcToolchain;
begin
  Result := Default(TTyBuildContext);
  if Assigned(FProject) then
    Result.ProjectPath := FProject.Path
  else
    Result.ProjectPath := FStartupProjectPath;
  if FActiveConfiguration <> '' then
    Result.ConfigurationName := FActiveConfiguration
  else if Assigned(FProject) then
    Result.ConfigurationName := FProject.DefaultBuildModeName;
  if ((FOperationState = aosBuilding) or (FHookPhase = bhpPreBuild)) and
    (FBuildingProjectPath <> '') then
  begin
    Result.ProjectPath := FBuildingProjectPath;
    Result.ConfigurationName := FBuildingConfiguration;
  end;
  Result.Target := FActiveTarget;
  Result.ToolchainId := FToolchains.BoundToolchainId;
  Result.ProfileName := FActiveProfileName;
  Toolchain := FToolchains.Known;
  if Toolchain.IsValid then
    Result.ToolchainFingerprint := Toolchain.Version
  else
    Result.ToolchainFingerprint := Toolchain.ErrorReason;
end;

function TAppController.UnresolvedPackageForProject: string;
var
  Index: Integer;
begin
  Result := '';
  if not Assigned(FProject) or not Assigned(FGraph) then
    Exit;
  for Index := 0 to FProject.PackageCount - 1 do
    if not Assigned(FGraph.FindPackage(FProject.Packages[Index])) and
      GroupListsPackage(FProject.Packages[Index]) then
      Exit(FProject.Packages[Index]);
end;

procedure TAppController.SetActiveConfiguration(const AName: string);
begin
  if FActiveConfiguration = AName then
    Exit;
  FActiveConfiguration := AName;
  RenewAnalysisContext;
  SynchroniseMirrors;
  FOutlineForPath := '';
  FOutlineForVersion := 0;
  RefreshOutlineIfStale;
end;

procedure TAppController.SetActiveTarget(const ATarget: TTyBuildTarget);
begin
  FActiveTarget := ATarget;
  RenewAnalysisContext;
  SynchroniseMirrors;
  FOutlineForPath := '';
  FOutlineForVersion := 0;
  RefreshOutlineIfStale;
end;

procedure TAppController.ChoosePlatform(const AName: string);
var
  Dash: Integer;
  Target: TTyBuildTarget;
begin
  Target := Default(TTyBuildTarget);
  Dash := Pos('-', AName);
  if Dash > 0 then
  begin
    Target.TargetCpu := Copy(AName, 1, Dash - 1);
    Target.TargetOs := Copy(AName, Dash + 1, MaxInt);
  end;
  SetActiveTarget(Target);
end;

procedure TAppController.SetCompilers(const AFolders,
  ACompilers: TStringArray);
begin
  FCompilerFolders := AFolders;
  FCompilers := ACompilers;
end;

function TAppController.Platforms: TTyPlatforms;
var
  Key: string;
  Toolchain: TFpcToolchain;
begin
  Toolchain := FToolchains.Known;
  Key := Toolchain.Executable + '|' + string.Join('|', FCompilers) + '|' +
    string.Join('|', FCompilerFolders);
  if Key <> FPlatformsFor then
  begin
    FPlatforms := WithOwnPlatform(FindPlatforms(Concat(
      [Toolchain.Executable], FCompilers, CompilersIn(FCompilerFolders))),
      Toolchain.Executable, Toolchain.TargetCpu, Toolchain.TargetOs);
    FPlatformsFor := Key;
  end;
  Result := FPlatforms;
end;

function TAppController.ActivePlatform: TTyPlatform;
var
  Index: Integer;
  Output: TTyProjectOutput;
  Toolchain: TFpcToolchain;
begin
  Toolchain := FToolchains.Known;
  Result.Cpu := Toolchain.TargetCpu;
  Result.Os := Toolchain.TargetOs;
  Result.Compiler := '';
  if Assigned(FProject) then
  begin
    Output := FProject.OutputFor(BuildModeOf(FProject));
    if Output.Cpu <> '' then
      Result.Cpu := Output.Cpu;
    if Output.Os <> '' then
      Result.Os := Output.Os;
  end;
  if FActiveTarget.TargetCpu <> '' then
    Result.Cpu := FActiveTarget.TargetCpu;
  if FActiveTarget.TargetOs <> '' then
    Result.Os := FActiveTarget.TargetOs;
  Index := PlatformIndex(Platforms, Result.Cpu, Result.Os);
  if (Index >= 0) and not SameFileName(FPlatforms[Index].Compiler,
    Toolchain.Executable) then
    Result.Compiler := FPlatforms[Index].Compiler;
end;

procedure TAppController.SetStartupProject(const APath: string);
begin
  FStartupProjectPath := APath;
end;

procedure TAppController.SetActiveProfile(const AName: string);
begin
  FActiveProfileName := AName;
end;

function TAppController.LoneAnalysisPath: string;
begin
  Result := '';
  if Assigned(AnalysisProject) or not Assigned(FStore.Active) then
    Exit;
  if IsPascalSourcePath(FStore.Active.Path) then
    Result := FStore.Active.Path;
end;

function TAppController.AnalysisKey: string;
var
  Owner: TTyProject;
begin
  Owner := AnalysisProject;
  if Assigned(Owner) then
    Exit(Owner.Path);
  Result := LoneAnalysisPath;
  if Result <> '' then
    Result := ExtractFileDir(ExpandFileName(Result));
end;

procedure TAppController.RenewAnalysisContext;
begin
  ForgetOutlines;
  RebuildAnalysisContext;
end;

procedure TAppController.RebuildAnalysisContext;
var
  CrossCompiler, LonePath: string;
  Owner: TTyProject;
  BuildContext: TTyBuildContext;
  Context: TTyAnalysisContext;
  Toolchain: TFpcToolchain;
begin
  if not Assigned(FLanguage) then
    Exit;
  Toolchain := FToolchains.Locate;
  Owner := AnalysisProject;
  LonePath := LoneAnalysisPath;
  FAnalysisKey := AnalysisKey;
  BuildContext := ActiveBuildContext;
  if Assigned(Owner) and (Owner <> FProject) then
  begin
    BuildContext.ProjectPath := Owner.Path;
    BuildContext.ConfigurationName := Owner.DefaultBuildModeName;
  end;
  if LonePath <> '' then
    Context := TTyAnalysisContextBuilder.FromLoneFile(LonePath, Toolchain,
      BuildContext, DerivedFpcSourceDirectory(Toolchain.Executable),
      DerivedLazarusDirectory(FToolchains.LocateLazBuild))
  else
  begin
    Context := TTyAnalysisContextBuilder.FromProjectWithContext(Owner,
      Toolchain, BuildContext, FGraph,
      DerivedFpcSourceDirectory(Toolchain.Executable),
      DerivedLazarusDirectory(FToolchains.LocateLazBuild));
    TTyAnalysisContextBuilder.AddRequiredPackageFolders(Context, Owner,
      @ResolveAnalysisPackage);
  end;
  CrossCompiler := ActivePlatform.Compiler;
  if CrossCompiler <> '' then
    Context.CompilerPath := CrossCompiler;
  FLanguage.SetContext(Context);
  FAnalysisContext := Context;
  FUnitsDueAt := GetTickCount64 + LibraryRestMs;
  if not Context.IsComplete(FLanguageReason) then
    Exit;
  FLanguageReason := '';
end;

function TAppController.LanguageAvailable(out AReason: string): Boolean;
begin
  AReason := '';
  if not Assigned(FProject) and (LoneAnalysisPath = '') then
  begin
    AReason := AppMessageLanguageNeedsProject;
    Exit(False);
  end;
  if FLanguageReason <> '' then
  begin
    AReason := AppMessageLanguageUnavailable + FLanguageReason;
    Exit(False);
  end;
  if FLanguage.StartFailureReason <> '' then
  begin
    AReason := AppMessageLanguageUnavailable + FLanguage.StartFailureReason;
    Exit(False);
  end;
  Result := True;
end;

function TAppController.LanguageScope: string;
var
  Index, Used: Integer;

  procedure Append(const APath: string);
  begin
    if Result = '' then
      Result := APath
    else
      Result := Result + AnalysisContextPathSeparator + APath;
  end;

begin
  Result := '';
  if Assigned(FProject) then
    for Index := 0 to FProject.UnitCount - 1 do
    begin
      if not FProject.Units[Index].FileExists then
        Continue;
      Append(FProject.Units[Index].Path);
    end
  else if LoneAnalysisPath <> '' then
    Append(TTyAnalysisContextBuilder.LoneFileScope(LoneAnalysisPath));
  if Assigned(FGraph) then
    for Index := 0 to FGraph.PackageCount - 1 do
      for Used := 0 to FGraph.Packages[Index].FileCount - 1 do
        Append(FGraph.Packages[Index].Files[Used].Path);
end;

procedure TAppController.RefreshOutlineIfStale;
var
  Reason: string;
begin
  if not Assigned(FStore.Active) then
  begin
    if FOutlineForPath <> '' then
    begin
      FOutlineForPath := '';
      SetLength(FOutline, 0);
      Inc(FOutlineRevision);
    end;
    Exit;
  end;
  if not LanguageAvailable(Reason) then
    Exit;
  if SameFileName(FOutlineForPath, FStore.Active.Path) and
    (FOutlineForVersion = FStore.Active.Version) then
    Exit;
  if SameFileName(FOutlineForPath, FStore.Active.Path) then
    ForgetOutlines
  else if RecallOutline then
    Exit
  else if Length(FOutline) > 0 then
  begin
    SetLength(FOutline, 0);
    Inc(FOutlineRevision);
  end;
  FOutlineForPath := FStore.Active.Path;
  FOutlineForVersion := FStore.Active.Version;
  RequestOutline;
end;

function TAppController.TypingHasSettled: Boolean;
begin
  if FTypedDocument <> FStore.Active then
  begin
    FTypedDocument := FStore.Active;
    FTypedTick := 0;
    if Assigned(FTypedDocument) then
      FTypedVersion := FTypedDocument.Version;
  end
  else if Assigned(FTypedDocument) and
    (FTypedVersion <> FTypedDocument.Version) then
  begin
    FTypedVersion := FTypedDocument.Version;
    FTypedTick := GetTickCount64;
  end;
  Result := (FTypedTick = 0) or
    (GetTickCount64 - FTypedTick >= LanguageSettleMs);
  if Result then
    FTypedTick := 0;
end;

procedure TAppController.SynchroniseMirrors;
var
  Index: Integer;
begin
  if not Assigned(FLanguage) or (FAnalysisKey = '') then
    Exit;
  for Index := 0 to FStore.Count - 1 do
  begin
    if not FLanguage.HasMirror(FStore[Index].Path) then
    begin
      FLanguage.OpenDocument(FStore[Index].Path, FStore[Index].Version,
        FStore[Index].Text);
      Continue;
    end;
    if FLanguage.CurrentVersion(FStore[Index].Path) =
      Int64(FStore[Index].Version) then
      Continue;
    FLanguage.ChangeDocument(FStore[Index].Path, FStore[Index].Version,
      FStore[Index].Text);
  end;
end;

procedure TAppController.HandleLanguageResponse(Sender: TObject;
  AKind: TTyLangRequestKind; const AResponse: TTyLangResponse);
var
  Index: Integer;
begin
  if AKind = lrkRename then
  begin
    NoteRenameResponse(AResponse);
    Exit;
  end;
  if AKind = lrkOutline then
  begin
    NoteOutlineResponse(AResponse);
    Exit;
  end;
  if AKind = lrkUnits then
  begin
    if AResponse.Outcome in [loOk, loEmpty] then
      FSymbols.SetLibrary(LibrarySources(FAnalysisContext,
        AResponse.Items));
    Exit;
  end;
  if AKind in [lrkCompletion, lrkSignature, lrkHover, lrkDiagnostics,
    lrkCompleteCode, lrkAddUnit] then
  begin
    NoteAnswer(AKind, AResponse);
    Exit;
  end;
  case AResponse.Outcome of
    loOk:
      begin
        if Length(AResponse.Items) = 0 then
          Exit;
        case AKind of
          lrkDefinition, lrkJump:
            if AResponse.Items[0].Path <> '' then
              if Assigned(FStore.Active) and
                (SameFileName(AResponse.Items[0].Path, FStore.Active.Path) or
                 LoadDocumentForNavigation(AResponse.Items[0].Path)) then
                NavigateEditorTo(AResponse.Items[0].Line,
                  AResponse.Items[0].Column);
          lrkReferences:
            for Index := 0 to High(AResponse.Items) do
              WriteCommandLine(tocLanguage, Format('%s(%d,%d)',
                [AResponse.Items[Index].Path, AResponse.Items[Index].Line,
                 AResponse.Items[Index].Column]));
        end;
      end;
    loUnknown, loContextIncomplete:
      begin
        if AResponse.Reason <> '' then
          if AKind in [lrkDefinition, lrkJump, lrkReferences] then
            WriteCommandLine(tocLanguage, AResponse.Reason)
          else
            WriteQuietLine(tocLanguage, AResponse.Reason);
      end;
  end;
end;

procedure TAppController.NoteOutlineResponse(
  const AResponse: TTyLangResponse);
begin
  if (FOutlineCorrelation <> 0) and
    (AResponse.Correlation <> FOutlineCorrelation) then
    Exit;
  case AResponse.Outcome of
    loOk, loEmpty:
      begin
        FOutline := Copy(AResponse.Items, 0, Length(AResponse.Items));
        Inc(FOutlineRevision);
        FeedExplorerFromOutline(FOutline);
        RememberOutline(FOutline);
      end;
    loUnknown, loContextIncomplete:
      if AResponse.Reason <> '' then
        WriteQuietLine(tocLanguage, AResponse.Reason);
  end;
end;

procedure TAppController.NoteRenameResponse(
  const AResponse: TTyLangResponse);
var
  Edit: TTyWorkspaceEdit;
  Reason: string;
begin
  if not FRenameRequestPending or
    (AResponse.Correlation <> FRenameCorrelation) then
    Exit;
  FRenameRequestPending := False;
  Inc(FPendingRenameRevision);
  FPendingRenameValid := TTyRenameEditBuilder.BuildEdit(AResponse,
    FPendingRenameName, FStore, Edit, Reason);
  if FPendingRenameValid then
  begin
    FPendingRename := Edit;
    FPendingRenameReason := '';
  end
  else
  begin
    FPendingRename := Default(TTyWorkspaceEdit);
    FPendingRenameReason := Reason;
    if Reason <> '' then
      WriteCommandLine(tocLanguage, Reason);
  end;
end;

function TAppController.GoToDefinition(ALine, AColumn: Integer): Boolean;
var
  Reason: string;
begin
  Result := False;
  if not LanguageAvailable(Reason) then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  Result := FLanguage.RequestAt(lrkDefinition, FStore.Active.Path,
    ALine, AColumn, '', '') > 0;
end;

procedure TAppController.AskForUnits;
var
  Reason: string;
begin
  FUnitsDueAt := 0;
  if LanguageAvailable(Reason) then
    FLanguage.RequestAt(lrkUnits, '', 0, 0, '', '');
end;

procedure TAppController.WantUnits;
begin
  if FUnitsDueAt > 0 then
    AskForUnits;
end;

procedure TAppController.FollowSymbols;
var
  Folder, Key: string;
  Index: Integer;
  Sources: TTyUnitSources;
begin
  FSymbols.BeginDocuments;
  for Index := 0 to FStore.Count - 1 do
    if IsPascalSourcePath(FStore[Index].Path) and
      not SameText(ExtractFileExt(FStore[Index].Path), '.inc') then
      FSymbols.NoteDocument(FStore[Index].Path, FStore[Index].Text);
  FSymbols.EndDocuments;
  if GetTickCount64 >= FSymbolsLookedAt + SymbolLookEveryMs then
  begin
    FSymbolsLookedAt := GetTickCount64;
    Folder := '';
    if LoneAnalysisPath <> '' then
      Folder := ExtractFileDir(ExpandFileName(LoneAnalysisPath));
    Sources := WorkspaceSources(FProject, FGraph, Folder);
    Key := SourcesKey(Sources);
    if Key <> FSymbolsKey then
    begin
      FSymbolsKey := Key;
      FSymbols.SetWorkspace(Sources);
    end;
  end;
  if (FUnitsDueAt > 0) and (GetTickCount64 >= FUnitsDueAt) then
    AskForUnits;
  FSymbols.Poll;
end;

function TAppController.AskLanguage(AKind: TTyLangRequestKind; ALine,
  AColumn: Integer; const APrefix, AScope: string): Boolean;
var
  Reason: string;
begin
  ForgetAnswer(AKind);
  Result := Assigned(FStore.Active) and LanguageAvailable(Reason);
  if not Result then
    Exit;
  SynchroniseMirrors;
  FAsked[AKind].Correlation := FLanguage.RequestAt(AKind,
    FStore.Active.Path, ALine, AColumn, APrefix, AScope);
  Result := FAsked[AKind].Correlation > 0;
  FAsked[AKind].Asked := Result;
  FAsked[AKind].Path := FStore.Active.Path;
  FAsked[AKind].Version := FStore.Active.Version;
end;

function TAppController.TakeAnswer(AKind: TTyLangRequestKind;
  out AResponse: TTyLangResponse): Boolean;
begin
  AResponse := Default(TTyLangResponse);
  Result := FAsked[AKind].Answered;
  if not Result then
    Exit;
  AResponse := FAsked[AKind].Answer;
  ForgetAnswer(AKind);
end;

function TAppController.AnswerIsComing(
  AKind: TTyLangRequestKind): Boolean;
begin
  Result := FAsked[AKind].Asked and (FAsked[AKind].Answered or
    (Assigned(FLanguage) and FLanguage.Awaits(FAsked[AKind].Correlation)));
end;

procedure TAppController.ForgetAnswer(AKind: TTyLangRequestKind);
begin
  FAsked[AKind] := Default(TTyAskedLanguage);
end;

procedure TAppController.NoteAnswer(AKind: TTyLangRequestKind;
  const AResponse: TTyLangResponse);
begin
  if not FAsked[AKind].Asked or not Assigned(FStore.Active) or
    not SameFileName(FStore.Active.Path, FAsked[AKind].Path) or
    ((AResponse.Correlation <> 0) and
    (AResponse.Correlation <> FAsked[AKind].Correlation)) or
    ((AKind <> lrkCompletion) and
    (FStore.Active.Version <> FAsked[AKind].Version)) then
    Exit;
  FAsked[AKind].Answered := True;
  FAsked[AKind].Answer := AResponse;
end;

function TAppController.RequestJump(ALine, AColumn: Integer): Boolean;
var
  Reason: string;
begin
  Result := Assigned(FStore.Active) and LanguageAvailable(Reason);
  if not Result then
    Exit;
  SynchroniseMirrors;
  Result := FLanguage.RequestAt(lrkJump, FStore.Active.Path, ALine,
    AColumn, '', '') > 0;
end;

procedure TAppController.ForgetOutlines;
begin
  SetLength(FRememberedOutlines, 0);
end;

procedure TAppController.RememberOutline(const AItems: TTyLangItems);
var
  Index, Kept: Integer;
begin
  if (FOutlineCorrelation <= 0) or
    not SameFileName(FAskedOutline.Path, FOutlineForPath) then
    Exit;
  Kept := 0;
  for Index := 0 to High(FRememberedOutlines) do
    if not SameFileName(FRememberedOutlines[Index].Path,
      FAskedOutline.Path) and
      (FStore.IndexOfPath(FRememberedOutlines[Index].Path) >= 0) then
    begin
      FRememberedOutlines[Kept] := FRememberedOutlines[Index];
      Inc(Kept);
    end;
  SetLength(FRememberedOutlines, Kept + 1);
  FRememberedOutlines[Kept] := FAskedOutline;
  FRememberedOutlines[Kept].Items := AItems;
end;

function TAppController.RecallOutline: Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 0 to High(FRememberedOutlines) do
    if SameFileName(FRememberedOutlines[Index].Path, FStore.Active.Path) and
      (FRememberedOutlines[Index].AnalysisKey = AnalysisKey) and
      (FRememberedOutlines[Index].Text = FStore.Active.Text) then
    begin
      FOutline := FRememberedOutlines[Index].Items;
      FOutlineForPath := FStore.Active.Path;
      FOutlineForVersion := FStore.Active.Version;
      FOutlineCorrelation := OutlineRecalled;
      Inc(FOutlineRevision);
      Exit(True);
    end;
end;

function TAppController.RequestOutline: Boolean;
var
  Reason: string;
begin
  Result := False;
  if not LanguageAvailable(Reason) then
    Exit;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  FAskedOutline.Path := FStore.Active.Path;
  FAskedOutline.AnalysisKey := AnalysisKey;
  FAskedOutline.Text := FStore.Active.Text;
  FOutlineCorrelation := FLanguage.RequestAt(lrkOutline, FStore.Active.Path,
    0, 0, '', '');
  Result := FOutlineCorrelation > 0;
end;

procedure TAppController.SetOutlineForTest(const APath: string;
  AVersion: QWord; const AItems: TTyLangItems);
begin
  FOutlineForPath := APath;
  FOutlineForVersion := AVersion;
  FOutlineCorrelation := 0;
  FOutline := Copy(AItems, 0, Length(AItems));
  Inc(FOutlineRevision);
end;

procedure TAppController.FeedExplorerFromOutline(
  const AOutline: TTyLangItems);
var
  FedUnitName: string;
begin
  if FOutlineForPath = '' then
    Exit;
  if Length(AOutline) = 0 then
    Exit;
  if not Assigned(FExplorer) then
    Exit;
  FedUnitName := ChangeFileExt(ExtractFileName(FOutlineForPath), '');
  FExplorer.RefreshUnitOutline('workspace', FedUnitName, FOutlineForPath,
    AOutline);
end;

function TAppController.RequestReferences(ALine, AColumn: Integer): Boolean;
var
  Reason: string;
begin
  Result := False;
  if not LanguageAvailable(Reason) then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  Result := FLanguage.RequestAt(lrkReferences, FStore.Active.Path,
    ALine, AColumn, '', LanguageScope) > 0;
end;

function TAppController.RequestRename(ALine, AColumn: Integer;
  const ANewName: UnicodeString): Boolean;
var
  Reason: string;
begin
  Result := False;
  CancelRename;
  if not TTyRenameEditBuilder.ValidNewName(ANewName) then
  begin
    FPendingRenameReason := AppMessageRenameInvalidName;
    Exit;
  end;
  if not LanguageAvailable(Reason) then
  begin
    FPendingRenameReason := Reason;
    Exit;
  end;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  FPendingRenameName := ANewName;
  FRenameCorrelation := FLanguage.RequestRename(FStore.Active.Path, ALine,
    AColumn, ANewName, LanguageScope);
  Result := FRenameCorrelation > 0;
  FRenameRequestPending := Result;
  if not Result then
    FPendingRenameReason := AppMessageLanguageUnavailable + FLanguageReason;
end;

function TAppController.CommitRename(out AReason: string): Boolean;
var
  Transaction: TTyWorkspaceEditTransaction;
begin
  Result := False;
  if not FPendingRenameValid then
  begin
    AReason := FPendingRenameReason;
    if AReason = '' then
      AReason := 'There is no rename preview to commit';
    Exit;
  end;
  Transaction := TTyWorkspaceEditTransaction.Create(FStore);
  try
    Result := Transaction.Commit(FPendingRename, AReason);
  finally
    Transaction.Free;
  end;
  if not Result then
    Exit;
  CancelRename;
  RefreshActiveEditor;
end;

procedure TAppController.CancelRename;
begin
  FPendingRename := Default(TTyWorkspaceEdit);
  FPendingRenameName := '';
  FPendingRenameReason := '';
  FPendingRenameValid := False;
  FRenameRequestPending := False;
end;

function TAppController.ReplaceHits(
  const AReport: TTyWorkspaceSearchReport;
  const AChosen: array of Integer; out AFiles: Integer;
  out AReason: string): Boolean;
var
  Edit: TTyWorkspaceEdit;
  Transaction: TTyWorkspaceEditTransaction;
begin
  Edit := TTyWorkspaceSearch.EditFor(AReport, AChosen);
  AFiles := Length(Edit.Files);
  Transaction := TTyWorkspaceEditTransaction.Create(FStore);
  Result := Transaction.Commit(Edit, AReason);
  if not Result then
  begin
    Transaction.Free;
    Exit;
  end;
  FreeAndNil(FReplaced);
  FReplaced := Transaction;
  RefreshActiveEditor;
end;

function TAppController.CanUndoReplace: Boolean;
begin
  Result := Assigned(FReplaced) and FReplaced.Committed;
end;

function TAppController.UndoReplace(out ALeft: TStringArray;
  out AReason: string): Boolean;
begin
  ALeft := nil;
  AReason := '';
  Result := CanUndoReplace and FReplaced.Undo(ALeft, AReason);
  FreeAndNil(FReplaced);
  RefreshActiveEditor;
end;

procedure TAppController.StartSearch(const AWish: TTySearchWish);
begin
  FSearch.Start(TTyWorkspaceSearch.Request(AWish, FGraph, FStore));
end;

procedure TAppController.StartSearch(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions);
begin
  FSearch.Start(TTyWorkspaceSearch.Request(ANeedle, AOptions, FGraph,
    FStore));
end;

function TAppController.AwaitsAnswer: Boolean;
begin
  Result := FSearch.Pending or DebugAnswersDue or
    (Assigned(FLanguage) and FLanguage.AwaitsAnswer);
end;

function TAppController.DebugAnswersDue: Boolean;
begin
  Result := Assigned(FDebug) and ((FDebug.State = dcsStopped) and
    (FDebugValues.IsWaiting or FDebug.AwaitsStack) or (GetTickCount64 < FDebugSteppedAt +
    StepAnswerMs));
end;

function TAppController.PollDebugAnswers: Boolean;
begin
  Result := DebugAnswersDue;
  if Result then
    PollDebugging;
end;

function TAppController.PollLanguageAnswer: Boolean;
begin
  Result := Assigned(FLanguage) and FLanguage.AwaitsAnswer;
  if not Result then
    Exit;
  FLanguage.Poll;
  Result := not FLanguage.AwaitsAnswer;
end;

function TAppController.SearchPending: Boolean;
begin
  Result := FSearch.Pending;
end;

function TAppController.TakeSearchReport(
  out AReport: TTyWorkspaceSearchReport): Boolean;
begin
  Result := FSearch.TryTake(AReport);
end;

function ProjectReads(AProject: TTyProject; const APath: string): Boolean;
var
  UnitPath: string;
begin
  Result := Assigned(AProject) and ((AProject.IndexOfUnitPath(APath) >= 0) or
    (UnitOfForm(APath, UnitPath) and
    (AProject.IndexOfUnitPath(UnitPath) >= 0)));
end;

function TAppController.ModifiedProjectUnitCount: Integer;
var
  Index: Integer;
begin
  Result := 0;
  if not Assigned(FProject) then
    Exit;
  for Index := 0 to FStore.Count - 1 do
    if FStore[Index].Modified and
      ProjectReads(FProject, FStore[Index].Path) then
      Inc(Result);
end;

function TAppController.CanRun: Boolean;
var
  TargetPath, Artifact: string;
begin
  if FOperationState <> aosIdle then
    Exit(False);
  TargetPath := RunTargetPath;
  if TargetPath <> '' then
  begin
    Artifact := RecordedArtifact(TargetPath);
    Exit((Artifact <> '') and FileExists(Artifact) and
      (ModifiedUnitCountOf(FindLoadedProject(TargetPath)) = 0));
  end;
  if not GetArtifactAvailable then
    Exit(False);
  Result := Assigned(FStore.Active) and
    (FStore.Active.Version = FBuiltVersion);
end;

function TAppController.CanStop: Boolean;
begin
  if Assigned(FRunner) and
    ((FOperationState = aosBuilding) or (FOperationState = aosRunning)) then
    Exit(True);
  if TerminalIsRunning then
    Exit(True);
  Result := TaskIsRunning;
end;

function TAppController.GetArtifactAvailable: Boolean;
begin
  Result := FBuildSucceeded and FArtifactPublished;
end;

function TAppController.OperationChannel: TTyOutputChannel;
begin
  if InterruptedOperation = aosRunning then
    Result := tocRun
  else
    Result := tocBuild;
end;

procedure TAppController.WriteCommandLine(AChannel: TTyOutputChannel;
  const AText: string);
begin
  FOutputChannels.Show(AChannel);
  FOutputChannels.View(AChannel).AppendLine(AText);
end;

procedure TAppController.WriteQuietLine(AChannel: TTyOutputChannel;
  const AText: string);
begin
  FOutputChannels.View(AChannel).AppendLine(AText);
end;

function TAppController.InterruptedOperation: TAppOperationState;
begin
  if FOperationState = aosStopping then
    Result := FStoppingFrom
  else
    Result := FOperationState;
end;

procedure TAppController.ForgetArtifact;
begin
  FArtifactPath := '';
  FArtifactPublished := False;
  FBuildSucceeded := False;
end;

function TAppController.ToolchainBanner(
  const AToolchain: TFpcToolchain): string;
var
  BoundId: string;
begin
  BoundId := FToolchains.BoundToolchainId;
  if BoundId = '' then
    BoundId := AppMessageUnboundToolchain;
  Result := 'Toolchain: ' + BoundId + ' - FPC ' + AToolchain.Version +
    ' - ' + AToolchain.Executable;
end;

function TAppController.ToolchainStatusText: string;
begin
  if FToolchainVersion <> '' then
    Result := 'FPC ' + FToolchainVersion
  else if FToolchainSettled then
    Result := 'FPC not found'
  else
    Result := 'Checking FPC';
end;

function TAppController.StatusItemText(AItem: TTyStatusItem): string;
var
  Extension: string;
begin
  Result := '';
  case AItem of
    siBranch:
      if FRepositoryBranch <> '' then
      begin
        Result := FRepositoryBranch;
        if (FRepositoryAhead > 0) or (FRepositoryBehind > 0) then
          Result := Format(StatusBranchSyncFormat,
            [FRepositoryBranch, FRepositoryAhead, FRepositoryBehind]);
      end;
    siOperations:
      if FOperationState <> aosIdle then
        Result := OperationName(FOperationState);
    siBuildContext:
      if Assigned(FProject) then
      begin
        if FActiveConfiguration <> '' then
          Result := FProject.Title + StatusItemSeparator + FActiveConfiguration
        else
          Result := FProject.Title + StatusItemSeparator +
            FProject.DefaultBuildModeName;
        if FActiveTarget.HasDetails then
          Result := Result + StatusItemSeparator + FActiveTarget.TargetCpu +
            '-' + FActiveTarget.TargetOs;
      end;
    siLaunch:
      if FStartupProjectPath <> '' then
      begin
        Result := ExtractFileName(FStartupProjectPath);
        if FActiveProfileName <> '' then
          Result := Result + StatusItemSeparator + FActiveProfileName;
      end;
    siToolchain:
      Result := ToolchainStatusText;
    siEncoding:
      if Assigned(FStore.Active) then
        Result := CodingTitle(FStore.Active.Coding);
    siLineEnding:
      if Assigned(FStore.Active) then
        case FStore.Active.LineEnding of
          tleLf: Result := 'LF';
          tleCrLf: Result := 'CRLF';
          tleCr: Result := 'CR';
          tleMixed: Result := StatusLineEndingMixed;
        end;
    siLanguage:
      if Assigned(FStore.Active) then
      begin
        Extension := LowerCase(ExtractFileExt(FStore.Active.Path));
        if (Extension = '.pas') or (Extension = '.pp') or
          (Extension = '.lpr') or (Extension = '.inc') or (Extension = '.dpr') then
          Result := StatusLanguagePascal
        else if Extension = '.lfm' then
          Result := StatusLanguageForm
        else if (Extension = '.lpi') or (Extension = '.lpk') or
          (Extension = '.lpg') then
          Result := StatusLanguageProject
        else
          Result := StatusLanguagePlainText;
      end;
    siVersion:
      Result := 'TyFPCode ' + FProductVersion;
    siNotifications:
      Result := '';
  end;
end;

function TAppController.GetStatusText: string;
var
  ConfigurationName, DocumentField, ToolchainField: string;
begin
  if Assigned(FStore.Active) then
  begin
    DocumentField := FStore.Active.Path;
    if FStore.Active.Modified then
      DocumentField := DocumentField + ' *';
  end
  else
    DocumentField := 'No file open';
  ToolchainField := ToolchainStatusText;
  if FToolchains.BoundToolchainId <> '' then
    ToolchainField := ToolchainField + ' (' + FToolchains.BoundToolchainId +
      ')';
  Result := DocumentField + StatusFieldSeparator + ToolchainField +
    StatusFieldSeparator + OperationName(FOperationState) +
    StatusFieldSeparator + 'TyFPCode ' + FProductVersion;
  if FStartupProjectPath <> '' then
    Result := Result + StatusFieldSeparator + 'Startup: ' +
      ExtractFileName(FStartupProjectPath);
  if FActiveTarget.HasDetails then
    Result := Result + StatusFieldSeparator + 'Target: ' +
      FActiveTarget.TargetCpu + '-' + FActiveTarget.TargetOs;
  if FActiveProfileName <> '' then
    Result := Result + StatusFieldSeparator + 'Profile: ' +
      FActiveProfileName;
  if FRepositoryBranch <> '' then
    Result := Result + StatusFieldSeparator + 'Branch: ' +
      FRepositoryBranch + ' ahead ' + IntToStr(FRepositoryAhead) +
      ' behind ' + IntToStr(FRepositoryBehind);
  if GetTaskStatusText <> '' then
    Result := Result + StatusFieldSeparator + 'Task: ' +
      GetTaskStatusText;
  if FDeployTarget.Name <> '' then
    Result := Result + StatusFieldSeparator + 'Deploy: ' +
      FDeployTarget.Name;
  if not Assigned(FProject) then
    Exit;
  if FActiveConfiguration <> '' then
    ConfigurationName := FActiveConfiguration
  else
    ConfigurationName := FProject.DefaultBuildModeName;
  Result := Result + StatusFieldSeparator + AppStatusProjectPrefix +
    FProject.Title + ' [' + ConfigurationName + ']';
  if FBuildSucceeded and (FArtifactPath <> '') then
    Result := Result + StatusFieldSeparator + ExtractFileName(FArtifactPath)
  else
    Result := Result + StatusFieldSeparator + AppStatusNothingBuilt;
end;

function TAppController.ApproveDiscardingChanges: Boolean;
begin
  if not Assigned(FStore.Active) or not FStore.Active.Modified then
    Exit(True);
  case FDialogs.AskUnsavedChanges(FStore.Active.Path) of
    tucSave: Result := Save;
    tucDiscard: Result := True;
  else
    Result := False;
  end;
end;

function TAppController.FindViewGraph(ADocument: TTyDocument;
  out AIndex: Integer): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FViewGraphs) do
    if FViewGraphs[Index].Document = ADocument then
    begin
      AIndex := Index;
      Exit(True);
    end;
  AIndex := -1;
  Result := False;
end;

function TAppController.RequireViewGraph(
  ADocument: TTyDocument): Integer;
var
  ViewGraph: TTyViewGraph;
  InitialId: Integer;
begin
  if not Assigned(ADocument) then
    raise EArgumentNilException.Create('No active document');
  if FindViewGraph(ADocument, Result) then
    Exit;
  ViewGraph.Document := ADocument;
  ViewGraph.Views := TTyDocumentViews.Create(ADocument);
  try
    ViewGraph.Undo := TTyDocumentUndo.Create(ADocument, ViewGraph.Views);
  except
    ViewGraph.Views.Free;
    raise;
  end;
  try
    ViewGraph.Adapter := TTyMultiViewAdapter.Create(ViewGraph.Views);
  except
    ViewGraph.Undo.Free;
    ViewGraph.Views.Free;
    raise;
  end;
  SetLength(ViewGraph.ViewIds, 0);
  InitialId := ViewGraph.Views.AttachView(TyDefaultViewState);
  SetLength(ViewGraph.ViewIds, 1);
  ViewGraph.ViewIds[0] := InitialId;
  SetLength(FViewGraphs, Length(FViewGraphs) + 1);
  FViewGraphs[High(FViewGraphs)] := ViewGraph;
  Result := High(FViewGraphs);
end;

procedure TAppController.DropViewGraph(ADocument: TTyDocument);
var
  Index, Moved: Integer;
begin
  if not FindViewGraph(ADocument, Index) then
    Exit;
  FViewGraphs[Index].Adapter.Free;
  FViewGraphs[Index].Undo.Free;
  FViewGraphs[Index].Views.Free;
  for Moved := Index to High(FViewGraphs) - 1 do
    FViewGraphs[Moved] := FViewGraphs[Moved + 1];
  SetLength(FViewGraphs, Length(FViewGraphs) - 1);
end;

procedure TAppController.FreeViewGraphs;
var
  Index: Integer;
begin
  for Index := 0 to High(FViewGraphs) do
  begin
    FViewGraphs[Index].Adapter.Free;
    FViewGraphs[Index].Undo.Free;
    FViewGraphs[Index].Views.Free;
  end;
  SetLength(FViewGraphs, 0);
end;

procedure TAppController.RefreshActiveEditor;
begin
  if Assigned(FStore.Active) and Assigned(FEditorView) then
    FEditorView.BindDocument(FStore.Active);
end;

procedure TAppController.HandleEditorCommit(const AText: UnicodeString);
begin
  if not Assigned(FStore.Active) then
    Exit;
  CommitActiveViewEdit(
    FViewGraphs[RequireViewGraph(FStore.Active)].ViewIds[0], AText);
end;

function TAppController.ConfirmClose: Boolean;
var
  Index: Integer;
  MergeError: string;
begin
  Result := False;
  if HasActiveOperations and
    not FDialogs.AskShutdownWithActiveOperations(ActiveOperationNames) then
    Exit;
  for Index := 0 to FStore.Count - 1 do
  begin
    if not FStore[Index].Modified then
      Continue;
    FStore.Activate(Index);
    FEditorView.BindDocument(FStore.Active);
    if not ApproveDiscardingChanges then
      Exit;
  end;
  for Index := 0 to High(FMergeSessions) do
  begin
    if not FMergeSessions[Index].ResultModified then
      Continue;
    case FDialogs.AskUnsavedChanges(FMergeSessions[Index].FullPath) of
      tucSave:
        if not FMergeSessions[Index].ResolveAndStage(MergeError) then
        begin
          FDialogs.ReportMessage(MergeError);
          Exit;
        end;
      tucDiscard: ;
    else
      Exit;
    end;
  end;
  Result := True;
end;

function TAppController.ActivateDocument(AIndex: Integer): Boolean;
begin
  Result := FStore.Activate(AIndex);
  if Result then
  begin
    FEditorView.BindDocument(FStore.Active);
    Inc(FFocusRevision);
    if not SameFileName(FOutlineForPath, FStore.Active.Path) then
      RecallOutline;
  end;
end;

function LineOf(const AText: UnicodeString; ALine: Integer): UnicodeString;
var
  Start, Stop: SizeInt;
begin
  Start := 1;
  while (ALine > 1) and (Start > 0) do
  begin
    Start := Pos(UnicodeString(#10), AText, Start);
    if Start = 0 then
      Exit('');
    Inc(Start);
    Dec(ALine);
  end;
  Stop := Pos(UnicodeString(#10), AText, Start);
  if Stop = 0 then
    Stop := Length(AText) + 1;
  Result := Copy(AText, Start, Stop - Start);
end;

procedure TAppController.GoToCompilerPlace(ALine, AByteColumn: Integer);
var
  Before: string;
begin
  Before := Copy(UTF8Encode(LineOf(FStore.Active.Text, ALine)), 1,
    AByteColumn - 1);
  NavigateEditorTo(ALine, AByteColumn - Length(Before) +
    Length(UTF8Decode(Before)));
end;

procedure TAppController.NavigateEditorTo(ALine, AColumn: Integer);
begin
  FEditorView.NavigateTo(ALine, AColumn);
  Inc(FFocusRevision);
  Inc(FJumps);
end;

function TAppController.CloseDocument(AIndex: Integer): Boolean;
var
  Closing: TTyDocument;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= FStore.Count) then
    Exit;
  if FStore[AIndex].Modified then
  begin
    FStore.Activate(AIndex);
    FEditorView.BindDocument(FStore.Active);
    if not ApproveDiscardingChanges then
      Exit;
  end;
  Closing := FStore[AIndex];
  DropViewGraph(Closing);
  FWatcher.Forget(Closing);
  FEditorView.Forget(Closing);
  Result := FStore.Close(AIndex);
  if not Result then
    Exit;
  if Assigned(FStore.Active) then
    FEditorView.BindDocument(FStore.Active)
  else
    FEditorView.Unbind;
  ForgetArtifact;
end;

function TAppController.SplitActiveView: Integer;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  GraphIndex := RequireViewGraph(FStore.Active);
  Result := FViewGraphs[GraphIndex].Views.AttachView(TyDefaultViewState);
  SetLength(FViewGraphs[GraphIndex].ViewIds,
    Length(FViewGraphs[GraphIndex].ViewIds) + 1);
  FViewGraphs[GraphIndex].ViewIds[High(FViewGraphs[GraphIndex].ViewIds)] :=
    Result;
end;

function TAppController.ActiveViewCount: Integer;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    Exit(0);
  if not FindViewGraph(FStore.Active, GraphIndex) then
    Exit(0);
  Result := Length(FViewGraphs[GraphIndex].ViewIds);
end;

function TAppController.ActiveViewId(AIndex: Integer): Integer;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  GraphIndex := RequireViewGraph(FStore.Active);
  if (AIndex < 0) or
    (AIndex >= Length(FViewGraphs[GraphIndex].ViewIds)) then
    raise EArgumentOutOfRangeException.Create('View index out of range');
  Result := FViewGraphs[GraphIndex].ViewIds[AIndex];
end;

function TAppController.ActiveAdapterForPoll: TTyMultiViewAdapter;
var
  GraphIndex: Integer;
begin
  Result := nil;
  if not Assigned(FStore.Active) then
    Exit;
  if not FindViewGraph(FStore.Active, GraphIndex) then
    Exit;
  Result := FViewGraphs[GraphIndex].Adapter;
end;

function TAppController.CloseActiveView(const AViewId: Integer): Boolean;
var
  GraphIndex: Integer;
  Slot, Moved: Integer;
begin
  Result := False;
  if not Assigned(FStore.Active) then
    Exit;
  if not FindViewGraph(FStore.Active, GraphIndex) then
    Exit;
  Slot := -1;
  for Moved := 0 to High(FViewGraphs[GraphIndex].ViewIds) do
    if FViewGraphs[GraphIndex].ViewIds[Moved] = AViewId then
    begin
      Slot := Moved;
      Break;
    end;
  if Slot < 0 then
    Exit;
  FViewGraphs[GraphIndex].Views.DetachView(AViewId);
  for Moved := Slot to High(FViewGraphs[GraphIndex].ViewIds) - 1 do
    FViewGraphs[GraphIndex].ViewIds[Moved] :=
      FViewGraphs[GraphIndex].ViewIds[Moved + 1];
  SetLength(FViewGraphs[GraphIndex].ViewIds,
    Length(FViewGraphs[GraphIndex].ViewIds) - 1);
  Result := True;
end;

procedure TAppController.CommitActiveViewEdit(const AViewId: Integer;
  const AText: UnicodeString);
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  GraphIndex := RequireViewGraph(FStore.Active);
  FViewGraphs[GraphIndex].Undo.CommitEdit(AViewId, AText);
  RefreshActiveEditor;
end;

function TAppController.ActiveViewText(const AViewId: Integer): UnicodeString;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  GraphIndex := RequireViewGraph(FStore.Active);
  Result := FViewGraphs[GraphIndex].Views.SeenText(AViewId);
end;

function TAppController.ActiveUndoHistoryCount: Integer;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    Exit(0);
  if not FindViewGraph(FStore.Active, GraphIndex) then
    Exit(0);
  Result := FViewGraphs[GraphIndex].Undo.HistoryCount;
end;

function TAppController.CanUndoActiveView: Boolean;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    Exit(False);
  if not FindViewGraph(FStore.Active, GraphIndex) then
    Exit(False);
  Result := FViewGraphs[GraphIndex].Undo.CanUndo;
end;

function TAppController.CanRedoActiveView: Boolean;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    Exit(False);
  if not FindViewGraph(FStore.Active, GraphIndex) then
    Exit(False);
  Result := FViewGraphs[GraphIndex].Undo.CanRedo;
end;

procedure TAppController.UndoActiveView;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  GraphIndex := RequireViewGraph(FStore.Active);
  FViewGraphs[GraphIndex].Undo.Undo;
  RefreshActiveEditor;
end;

procedure TAppController.RedoActiveView;
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  GraphIndex := RequireViewGraph(FStore.Active);
  FViewGraphs[GraphIndex].Undo.Redo;
  RefreshActiveEditor;
end;

function TAppController.DocumentOfPath(const APath: string): TTyDocument;
var
  Index: Integer;
begin
  Result := nil;
  Index := FStore.IndexOfPath(APath);
  if Index >= 0 then
    Result := FStore[Index];
end;

function TAppController.OtherHalf(const APath: string): TTyDocument;
var
  Half: string;
begin
  Result := nil;
  if UnitOfForm(APath, Half) or IsUnitWithForm(APath, Half) then
    Result := DocumentOfPath(Half);
end;

function TAppController.OpenBehind(const APath: string): Boolean;
var
  Shown: Integer;
begin
  if FStore.IndexOfPath(APath) >= 0 then
    Exit(True);
  Result := False;
  Shown := FStore.ActiveIndex;
  try
    FStore.Open(APath);
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(AppMessageOpenFailed + APath + ': ' + E.Message);
      Exit;
    end;
  end;
  if Shown >= 0 then
    FStore.Activate(Shown)
  else
    FEditorView.BindDocument(FStore.Active);
  Result := True;
end;

procedure TAppController.CommitDocumentEdit(ADocument: TTyDocument;
  const AText: UnicodeString);
var
  GraphIndex: Integer;
begin
  GraphIndex := RequireViewGraph(ADocument);
  FViewGraphs[GraphIndex].Undo.CommitEdit(FViewGraphs[GraphIndex].ViewIds[0],
    AText);
  if ADocument = FStore.Active then
    RefreshActiveEditor;
end;

function TAppController.CanUndoDocument(ADocument: TTyDocument): Boolean;
var
  GraphIndex: Integer;
begin
  Result := FindViewGraph(ADocument, GraphIndex) and
    FViewGraphs[GraphIndex].Undo.CanUndo;
end;

function TAppController.CanRedoDocument(ADocument: TTyDocument): Boolean;
var
  GraphIndex: Integer;
begin
  Result := FindViewGraph(ADocument, GraphIndex) and
    FViewGraphs[GraphIndex].Undo.CanRedo;
end;

procedure TAppController.UndoDocument(ADocument: TTyDocument);
begin
  FViewGraphs[RequireViewGraph(ADocument)].Undo.Undo;
  if ADocument = FStore.Active then
    RefreshActiveEditor;
end;

procedure TAppController.RedoDocument(ADocument: TTyDocument);
begin
  FViewGraphs[RequireViewGraph(ADocument)].Undo.Redo;
  if ADocument = FStore.Active then
    RefreshActiveEditor;
end;

function TAppController.LocatedLazBuild: string;
begin
  Result := FToolchains.LocateLazBuild;
end;

function TAppController.LazarusFolder: string;
begin
  Result := DerivedLazarusDirectory(FToolchains.LocateLazBuild);
end;

function TAppController.DesignFolders(const AFormPath: string): TStringArray;
var
  Folders: TStringList;
  Index: Integer;
  Home: TTyProject;
  UnitPath: string;

  procedure Take(const AFolder: string);
  begin
    if (AFolder <> '') and DirectoryExists(AFolder) then
      Folders.Add(IncludeTrailingPathDelimiter(ExpandFileName(AFolder)));
  end;

begin
  Folders := TStringList.Create;
  try
    Folders.Duplicates := dupIgnore;
    Folders.CaseSensitive := False;
    Folders.Sorted := True;
    Take(ExtractFilePath(AFormPath));
    Home := nil;
    if UnitOfForm(AFormPath, UnitPath) then
      Home := ProjectOfUnit(UnitPath);
    if not Assigned(Home) then
      Home := FProject;
    if Assigned(Home) then
    begin
      Take(ExtractFilePath(Home.Path));
      for Index := 0 to Home.UnitCount - 1 do
        Take(ExtractFilePath(Home.Units[Index].Path));
      for Index := 0 to Home.UnitPathCount - 1 do
        if Pos('$', Home.UnitPaths[Index]) = 0 then
          if ExtractFileDrive(Home.UnitPaths[Index]) <> '' then
            Take(Home.UnitPaths[Index])
          else
            Take(ExtractFilePath(Home.Path) + Home.UnitPaths[Index]);
    end;
    Result := Folders.ToStringArray;
  finally
    Folders.Free;
  end;
end;

function TAppController.ActiveNeedsReconciliation: Boolean;
begin
  if not Assigned(FStore.Active) then
    Exit(False);
  Result := FReconciler.NeedsReconciliation(FStore.Active);
end;

function TAppController.ReconcileActiveDocument(
  const ABaseBytes: RawByteString;
  const ARemoteBytes: RawByteString): TTyReconcileResult;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  Result := FReconciler.Reconcile(FStore.Active, ABaseBytes, ARemoteBytes);
end;

procedure TAppController.CommitActiveReconciliation(
  const AResult: TTyReconcileResult);
var
  GraphIndex: Integer;
begin
  if not Assigned(FStore.Active) then
    raise EArgumentNilException.Create('No active document');
  if AResult.Status <> rsMerged then
  begin
    FReconciler.Commit(FStore.Active, AResult);
    Exit;
  end;
  GraphIndex := RequireViewGraph(FStore.Active);
  FViewGraphs[GraphIndex].Undo.CommitEdit(
    FViewGraphs[GraphIndex].ViewIds[0], AResult.MergedText);
  FStore.Active.SaveOverwritingExternalChanges;
  FViewGraphs[GraphIndex].Undo.MarkSaved;
  RefreshActiveEditor;
end;

function TAppController.CancelActiveReconciliation: TTyReconcileResult;
begin
  Result := FReconciler.Cancel;
end;

function TAppController.KeepIsCurrent(ADocument: TTyDocument): Boolean;
begin
  Result := FWatcher.KeepIsCurrent(ADocument);
end;

function TAppController.ActiveExternalChange: TTyExternalChange;
begin
  Result := FWatcher.Check(FStore.Active);
end;

function TAppController.ReloadActiveDocument(out AError: string): Boolean;
begin
  Result := ReloadQuietly(AError);
  if not Result then
    FDialogs.ReportMessage(AError);
end;

function TAppController.ReloadQuietly(out AError: string): Boolean;
var
  Subject: TTyDocument;
  GraphIndex, ViewCount, Extra: Integer;
begin
  AError := '';
  Result := False;
  Subject := FStore.Active;
  if not Assigned(Subject) then
  begin
    AError := AppMessageExternalNeedsDocument;
    Exit;
  end;
  ViewCount := 1;
  if FindViewGraph(Subject, GraphIndex) then
    ViewCount := Length(FViewGraphs[GraphIndex].ViewIds);
  try
    Subject.DiscardAndReload;
  except
    on E: Exception do
    begin
      AError := AppMessageReloadFailed + Subject.Path + ': ' + E.Message;
        Exit;
    end;
  end;
  DropViewGraph(Subject);
  RequireViewGraph(Subject);
  for Extra := 2 to ViewCount do
    SplitActiveView;
  FWatcher.ForgetKeep(Subject);
  RefreshActiveEditor;
  Result := True;
end;

procedure TAppController.KeepActiveDocument;
begin
  FWatcher.Keep(FStore.Active);
end;

function TAppController.MergeActiveExternalChange(
  out AError: string): Boolean;
var
  DiskBytes: RawByteString;
  Subject: TTyDocument;
  Outcome: TTyReconcileResult;
begin
  AError := '';
  Result := False;
  Subject := FStore.Active;
  if not Assigned(Subject) then
  begin
    AError := AppMessageExternalNeedsDocument;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not TryReadDiskBytes(Subject.Path, DiskBytes) then
  begin
    AError := AppMessageMergeUnreadable + Subject.Path;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Outcome := FReconciler.Reconcile(Subject, Subject.BaseBytes, DiskBytes);
  if Outcome.Status <> rsMerged then
  begin
    AError := AppMessageMergeOverlaps;
    if Length(Outcome.Hunks) > 0 then
      AError := AError + IntToStr(Outcome.Hunks[0].Line);
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  try
    CommitActiveReconciliation(Outcome);
  except
    on E: Exception do
    begin
      AError := AppMessageMergeFailed + Subject.Path + ': ' + E.Message;
      FDialogs.ReportMessage(AError);
      Exit;
    end;
  end;
  FWatcher.ForgetKeep(Subject);
  Result := True;
end;

function TAppController.ExternalChangeReadCountForTest: Integer;
begin
  Result := FWatcher.ReadCount;
end;

function TAppController.GetDocument: TTyDocument;
begin
  Result := FStore.Active;
end;

function TAppController.FindTerminalIndex(const AId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTerminals) do
    if FTerminals[Index].Id = AId then
      Exit(Index);
  Result := -1;
end;

function TAppController.FindExecutionTargetIndex(const AId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTargets) do
    if SameText(FTargets[Index].Id, AId) then
      Exit(Index);
  Result := -1;
end;

function TAppController.TargetMappedDiagnosticPath(const ATask: TTyTask;
  const APath: string): string;
var
  TargetAt: Integer;
begin
  Result := APath;
  TargetAt := FindExecutionTargetIndex(ATask.TargetId);
  if TargetAt < 0 then
    Exit;
  if FTargets[TargetAt].TargetPrefix = '' then
    Exit;
  if FTargets[TargetAt].LocalPrefix = '' then
    Exit;
  if Copy(APath, 1, Length(FTargets[TargetAt].TargetPrefix)) <>
    FTargets[TargetAt].TargetPrefix then
    Exit;
  Result := FTargets[TargetAt].LocalPrefix +
    Copy(APath, Length(FTargets[TargetAt].TargetPrefix) + 1, MaxInt);
end;

function TAppController.TargetMappedLaunchPath(const ATask: TTyTask;
  const APath: string): string;
var
  TargetAt: Integer;
  TargetId: string;
begin
  Result := APath;
  TargetId := ATask.TargetId;
  if TargetId = '' then
    TargetId := LocalExecutionTargetId;
  TargetAt := FindExecutionTargetIndex(TargetId);
  if TargetAt < 0 then
    Exit;
  if FTargets[TargetAt].TargetPrefix = '' then
    Exit;
  if FTargets[TargetAt].LocalPrefix = '' then
    Exit;
  if Copy(APath, 1, Length(FTargets[TargetAt].LocalPrefix)) <>
    FTargets[TargetAt].LocalPrefix then
    Exit;
  Result := FTargets[TargetAt].TargetPrefix +
    Copy(APath, Length(FTargets[TargetAt].LocalPrefix) + 1, MaxInt);
end;

function TAppController.TargetDefaultDirectory(
  const ATask: TTyTask): string;
var
  TargetAt: Integer;
  TargetId: string;
begin
  Result := '';
  TargetId := ATask.TargetId;
  if TargetId = '' then
    TargetId := LocalExecutionTargetId;
  TargetAt := FindExecutionTargetIndex(TargetId);
  if TargetAt < 0 then
    Exit;
  Result := FTargets[TargetAt].WorkingDirectory;
end;

function TAppController.TargetMergedTask(const ATask: TTyTask): TTyTask;
var
  EntryAt: Integer;
  Shadowed: Boolean;
  TargetAt: Integer;
  TargetId: string;
  TaskAt: Integer;
begin
  Result := ATask;
  TargetId := ATask.TargetId;
  if TargetId = '' then
    TargetId := LocalExecutionTargetId;
  TargetAt := FindExecutionTargetIndex(TargetId);
  if TargetAt < 0 then
    Exit;
  if Length(FTargets[TargetAt].Environment) = 0 then
    Exit;
  Result.Environment := nil;
  for EntryAt := 0 to High(FTargets[TargetAt].Environment) do
  begin
    Shadowed := False;
    for TaskAt := 0 to High(ATask.Environment) do
      if FTargets[TargetAt].Environment[EntryAt].Name =
        ATask.Environment[TaskAt].Name then
      begin
        Shadowed := True;
        Break;
      end;
    if Shadowed then
      Continue;
    SetLength(Result.Environment, Length(Result.Environment) + 1);
    Result.Environment[High(Result.Environment)] :=
      FTargets[TargetAt].Environment[EntryAt];
  end;
  for TaskAt := 0 to High(ATask.Environment) do
  begin
    SetLength(Result.Environment, Length(Result.Environment) + 1);
    Result.Environment[High(Result.Environment)] :=
      ATask.Environment[TaskAt];
  end;
end;

function TAppController.FindSuggestedIndex(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSuggestedTasks) do
    if SameText(FSuggestedTasks[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TAppController.GetTerminalCount: Integer;
begin
  Result := Length(FTerminals);
end;

function TAppController.GetTerminal(AIndex: Integer): TTyTerminalSession;
begin
  Result := FTerminals[AIndex];
end;

function TAppController.FindTerminal(const AId: string): TTyTerminalSession;
var
  Index: Integer;
begin
  Index := FindTerminalIndex(AId);
  if Index >= 0 then
    Exit(FTerminals[Index]);
  Result := nil;
end;

function TAppController.OpenTerminal(const AId, AWorkingDirectory: string;
  const AProfile: TTyShellProfile; ACols, ARows: Integer;
  AScrollbackLimit: SizeUInt;
  const AProvider: ITyTerminalProvider): Boolean;
var
  ErrorText: string;
  Session: TTyTerminalSession;
begin
  Result := False;
  if FindTerminalIndex(AId) >= 0 then
    Exit(True);
  if TTyShellProfiles.IsUnsafeWritable(AProfile.Executable) then
  begin
    FDialogs.ReportMessage(
      'TyFPCode keeps the terminal profile as a suggestion until accepted ' +
      'because its executable lives in a writable location: ' +
      AProfile.Executable);
    Exit;
  end;
  Session := TTyTerminalSession.Create(AId, AWorkingDirectory, AProfile,
    ACols, ARows, AScrollbackLimit, AProvider);
  try
    if not Session.Open(ErrorText) then
    begin
      FDialogs.ReportMessage(ErrorText);
      Session.Free;
      Exit;
    end;
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(E.Message);
      Session.Free;
      Exit;
    end;
  end;
  SetLength(FTerminals, Length(FTerminals) + 1);
  FTerminals[High(FTerminals)] := Session;
  Result := True;
end;

function TAppController.CloseTerminal(const AId: string): Boolean;
var
  Index, Shift: Integer;
begin
  Result := False;
  Index := FindTerminalIndex(AId);
  if Index < 0 then
    Exit;
  FTerminals[Index].Free;
  for Shift := Index to High(FTerminals) - 1 do
    FTerminals[Shift] := FTerminals[Shift + 1];
  SetLength(FTerminals, Length(FTerminals) - 1);
  Result := True;
end;

function TAppController.GetTaskRunCount: Integer;
begin
  Result := Length(FTaskRuns);
end;

function TAppController.GetTaskRun(AIndex: Integer): TTyTaskRun;
begin
  Result := FTaskRuns[AIndex];
end;

function TAppController.GetTaskStatusText: string;
var
  Last: TTyTaskRun;
begin
  Result := '';
  if Length(FTaskRuns) = 0 then
    Exit;
  Last := FTaskRuns[High(FTaskRuns)];
  if Last.Running then
    Result := Last.Task.Name + ' running'
  else if Last.ExitObserved then
    Result := Last.Task.Name + ' exit ' + IntToStr(Last.ExitCode)
  else
    Result := Last.Task.Name + ' idle';
end;

function TAppController.TaskIsRunning: Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running then
      Exit(True);
  Result := False;
end;

function TAppController.TerminalIsRunning: Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FTerminals) do
    if FTerminals[Index].IsRunning then
      Exit(True);
  Result := False;
end;

function TAppController.HasActiveOperations: Boolean;
var
  Index: Integer;
begin
  if Length(FPendingPlan) > 0 then
    Exit(True);
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running then
      Exit(True);
  if TerminalIsRunning then
    Exit(True);
  if Assigned(FRunner) and FRunner.IsRunning then
    Exit(True);
  Result := FOutsideOperation <> '';
end;

function TAppController.ActiveOperationNames: string;
var
  Index: Integer;
begin
  Result := '';
  if Length(FPendingPlan) > 0 then
    Result := Result + FPendingPlanName + ' plan' + LineEnding;
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running then
    begin
      Result := Result + FTaskRuns[Index].Task.Name + ' running';
      if FTaskRuns[Index].Task.ClosePolicy <> '' then
        Result := Result + ' (close ' + FTaskRuns[Index].Task.ClosePolicy +
          ')';
      if FTaskRuns[Index].Task.AllowDetached then
        Result := Result + ' (detached allowed)';
      Result := Result + LineEnding;
    end;
  for Index := 0 to High(FTerminals) do
    if FTerminals[Index].IsRunning then
      Result := Result + FTerminals[Index].Id + ' terminal' + LineEnding;
  if Assigned(FRunner) and FRunner.IsRunning then
    Result := Result + 'build or run operation' + LineEnding;
  Result := Trim(Result + FOutsideOperation);
end;

function TAppController.GetMergeSessionCount: Integer;
begin
  Result := Length(FMergeSessions);
end;

function TAppController.GetMergeSession(
  AIndex: Integer): TTyMergeSession;
begin
  Result := FMergeSessions[AIndex];
end;

function TAppController.GetHelpSessionCount: Integer;
begin
  Result := Length(FHelpSessions);
end;

function TAppController.GetFpdocDocumentCount: Integer;
begin
  Result := Length(FFpdocDocs);
end;

function TAppController.GetFpdocBuildCount: Integer;
begin
  Result := Length(FFpdocBuilds);
end;

function TAppController.DocWorkerPath: string;
begin
  if ExtractFilePath(FWorkerPath) = '' then
    Exit(DocWorkerBinaryName);
  Result := ExtractFilePath(FWorkerPath) + DocWorkerBinaryName;
end;

function TAppController.ChainHasSource(const ASourceId: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to FDocChain.Count - 1 do
    if SameText(FDocChain.Sources[Index].SourceId, ASourceId) then
      Exit(True);
  Result := False;
end;

procedure TAppController.EnsureChainSource(const ASource: TTyDocSource);
begin
  if not Assigned(FDocChain) then
    Exit;
  if ChainHasSource(ASource.SourceId) then
    Exit;
  FDocChain.Register(ASource);
end;

function TAppController.FindPendingDocLookup(ACorrelation: Int64;
  out AIndex: Integer): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FPendingDocLookups) do
    if FPendingDocLookups[Index].Correlation = ACorrelation then
    begin
      AIndex := Index;
      Exit(True);
    end;
  Result := False;
end;

function TAppController.FindHelpSessionIndex(
  ASession: TTyHelpSession): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FHelpSessions) do
    if FHelpSessions[Index] = ASession then
      Exit(Index);
  Result := -1;
end;

procedure TAppController.HandleDocResponse(Sender: TObject;
  AKind: TTyDocRequestKind; const AResponse: TTyDocResponse);
var
  ChainIndex: Integer;
  Content: string;
  DropIndex: Integer;
  Dummy: string;
  Item: TTyDocItem;
  Pending: TTyPendingDocLookup;
  PendingIndex: Integer;
  Session: TTyHelpSession;
  SessionIndex: Integer;
  Source: TTyDocSource;
  SourceId: string;
begin
  if AKind <> drkLookup then
    Exit;
  if not FindPendingDocLookup(AResponse.Correlation, PendingIndex) then
    Exit;
  Pending := FPendingDocLookups[PendingIndex];
  for DropIndex := PendingIndex to High(FPendingDocLookups) - 1 do
    FPendingDocLookups[DropIndex] := FPendingDocLookups[DropIndex + 1];
  SetLength(FPendingDocLookups, Length(FPendingDocLookups) - 1);
  SessionIndex := FindHelpSessionIndex(Pending.Session);
  if SessionIndex < 0 then
    Exit;
  Session := FHelpSessions[SessionIndex];
  for Item in AResponse.Items do
  begin
    if Pos(DocLookupPrefix, Item.Detail) = 1 then
    begin
      SourceId := Copy(Item.Detail, Length(DocLookupPrefix) + 1, MaxInt);
      if SourceId <> '' then
      begin
        Source := Default(TTyDocSource);
        for ChainIndex := 0 to FDocChain.Count - 1 do
          if SameText(FDocChain.Sources[ChainIndex].SourceId, SourceId) then
            Source := FDocChain.Sources[ChainIndex];
        if Source.SourceId = '' then
          Source := NewDocSource(SourceId, Item.Path, '', dtWorkspace,
            dfFpdocXml);
        EnsureChainSource(Source);
        if Item.Detail <> '' then
          Content := Item.Detail
        else
          Content := Item.Text;
        Session.RegisterContent(Source, Item.Text, Content);
      end;
    end;
  end;
  if Session.OpenSymbol(Pending.Symbol, FDocChain, Dummy) then
    Exit;
  if Dummy <> '' then
    WriteCommandLine(tocDocumentation, Dummy);
end;

function TAppController.ExplainDiagnosticLine(const ARawLine: string;
  out AHelp: TTyDiagnosticHelp; out AError: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  Session: TTyHelpSession;
begin
  Result := False;
  AHelp := Default(TTyDiagnosticHelp);
  if not TCompilerDiagnosticParser.TryParse(ARawLine, Diagnostic) then
  begin
    AError := 'The line is not a compiler diagnostic: ' + ARawLine;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Session := TTyHelpSession.Create;
  try
    AHelp := Session.ExplainDiagnostic(Diagnostic, FToolchainVersion);
  finally
    Session.Free;
  end;
  AError := '';
  Result := True;
end;

procedure TAppController.PollDocClient;
begin
  if not Assigned(FDocClient) then
    Exit;
  if FDocClient.Restarts <> FDocRestartsSeen then
  begin
    SetLength(FPendingDocLookups, 0);
    FDocRestartsSeen := FDocClient.Restarts;
  end;
  FDocClient.Poll;
end;

procedure TAppController.PollFpdocBuilds;
var
  Index: Integer;
begin
  for Index := 0 to High(FFpdocBuilds) do
    FFpdocBuilds[Index].Poll;
end;

function TAppController.SearchTemplates(const AQuery: string
  ): TTyTemplateManifestArray;
begin
  Result := nil;
  if Assigned(FFlow) then
    Result := FFlow.SearchTemplates(AQuery);
end;

function TAppController.SelectTemplate(const ATemplateId: string;
  out AError: string): Boolean;
begin
  if not Assigned(FFlow) then
  begin
    AError := 'No template catalog.';
    Exit(False);
  end;
  Result := FFlow.SelectTemplate(ATemplateId, AError);
  if not Result then
    FDialogs.ReportMessage(AError);
end;

function TAppController.SetTemplateInput(const AName, AValue: string;
  out AError: string): Boolean;
begin
  if not Assigned(FFlow) then
  begin
    AError := 'No template selected.';
    Exit(False);
  end;
  Result := FFlow.SetInput(AName, AValue, AError);
  if not Result then
    FDialogs.ReportMessage(AError);
end;

procedure TAppController.SuggestNames(const AFolder: string);
var
  Form: TTyProjectForm;
  Names: TTyBuiltinNames;
begin
  Names := Default(TTyBuiltinNames);
  Names.UnitName := FProjectUnits.FreeName(FProject, AFolder, 'unit');
  Names.FormName := FProjectUnits.FreeName(FProject, AFolder, 'Form');
  Names.FrameName := FProjectUnits.FreeName(FProject, AFolder, 'Frame');
  Names.DialogName := FProjectUnits.FreeName(FProject, AFolder, 'Dialog');
  Names.DataModuleName := FProjectUnits.FreeName(FProject, AFolder,
    'DataModule');
  for Form in FProjectUnits.Forms(FProject) do
  begin
    SetLength(Names.Ancestors, Length(Names.Ancestors) + 1);
    Names.Ancestors[High(Names.Ancestors)] := Form.UnitText + '.' +
      Form.ClassText;
  end;
  SuggestBuiltinNames(FCatalog, Names);
end;

procedure TAppController.JoinCreatedUnit(const ARelPath,
  AUnitName: string);
var
  Reason: string;
begin
  if not FCreatingItem or not Assigned(FProject) then
    Exit;
  if not FProjectUnits.AddUnit(FProject, ExpandFileName(FCreationFolder +
    SetDirSeparators(ARelPath)), AUnitName, Reason) then
    raise EInvalidOperation.Create(Reason);
  NoteProjectChanged;
end;

procedure TAppController.JoinCreatedPackage(const AName: string);
var
  Reason: string;
begin
  if not FCreatingItem or not Assigned(FProject) then
    Exit;
  if not FProjectUnits.AddPackage(FProject, AName, Reason) then
    raise EInvalidOperation.Create(Reason);
  NoteProjectChanged;
end;

function TAppController.AddToProject(const APath: string): Boolean;
var
  Name, Reason: string;
  Source: TTyFormUnit;
begin
  Result := False;
  if not Assigned(FProject) then
    Exit;
  Name := '';
  if Assigned(DocumentOfPath(APath)) then
  begin
    Source := TTyFormUnit.Create(DocumentOfPath(APath).Text);
    try
      Name := Source.UnitTitle;
    finally
      Source.Free;
    end;
  end;
  if Name = '' then
    Name := ChangeFileExt(ExtractFileName(APath), '');
  Result := FProjectUnits.AddUnit(FProject, APath, Name, Reason);
  if Result then
    NoteProjectChanged
  else
    FDialogs.ReportMessage(Reason);
end;

function TAppController.RemoveFromProject(const APath: string): Boolean;
var
  Home: TTyProject;
  Reason: string;
begin
  Home := ProjectOfUnit(APath);
  if not Assigned(Home) then
    Exit(False);
  Result := FProjectUnits.RemoveUnit(Home, APath, Reason);
  if Result then
    NoteProjectChanged
  else
    FDialogs.ReportMessage(Reason);
end;

function TAppController.SaveAll: Boolean;
var
  Index: Integer;
begin
  Result := True;
  for Index := 0 to FStore.Count - 1 do
    if FStore.Documents[Index].Modified and
      not SaveDocument(FStore.Documents[Index]) then
      Exit(False);
end;

function TAppController.KnownPackages: TStringArray;
begin
  Result := PackageLinks.Known;
end;

function TAppController.PackageNameOf(const AKnown: string): string;
var
  Package: TTyPackage;
  Reason: string;
begin
  Result := AKnown;
  if not TTyLpkProvider.TryOpen(PackageLinks.Locate(AKnown), Package,
    Reason) then
    Exit;
  if Package.Name <> '' then
    Result := Package.Name;
  Package.Free;
end;

function TAppController.NewProjectOptions: TTyProjectOptions;
begin
  Result := nil;
  if Assigned(FProject) then
    Result := TTyProjectOptions.Create(FTexts, FProject);
end;

function TAppController.RereadProject(AProject: TTyProject): Boolean;
var
  Index: Integer;
  Now_: TTyProject;
  Reason: string;
begin
  Result := TTyLpiProvider.TryOpen(AProject.Path, Now_, Reason);
  if not Result then
    Exit;
  try
    if AProject.OriginalBytes = Now_.OriginalBytes then
      Exit;
    AProject.Assume(Now_);
  finally
    Now_.Free;
  end;
  LoadDefaultPackages(AProject);
  if (AProject = FProject) and (FActiveConfiguration <> '') then
  begin
    Index := AProject.BuildModeCount - 1;
    while (Index >= 0) and not SameText(AProject.BuildModes[Index].Name,
      FActiveConfiguration) do
      Dec(Index);
    if Index < 0 then
      FActiveConfiguration := '';
  end;
  NoteProjectChanged;
end;

function TAppController.NewPackageOptions(
  const APath: string): TTyLpiOptions;
begin
  Result := FPackageFiles.Options(APath);
end;

function TAppController.SavePackageOptions(const APath: string;
  AOptions: TTyLpiOptions; out AReason: string): Boolean;
begin
  Result := FPackageFiles.Save(APath, AOptions, AReason);
  if Result then
    RereadPackage(APath);
end;

function TAppController.DescribePackageFile(const APackage,
  APath: string): TTyLpkFile;
begin
  Result := FPackageFiles.Describe(APackage, APath);
end;

function TAppController.AddToPackage(const APackage,
  APath: string): Boolean;
var
  Reason: string;
begin
  Result := FPackageFiles.Add(APackage, APath, Reason);
  if Result then
    RereadPackage(APackage)
  else
    FDialogs.ReportMessage(Reason);
end;

function TAppController.RemoveFromPackage(const APackage,
  APath: string): Boolean;
var
  Reason: string;
begin
  Result := FPackageFiles.Remove(APackage, APath, Reason);
  if Result then
    RereadPackage(APackage)
  else
    FDialogs.ReportMessage(Reason);
end;

procedure TAppController.RereadPackage(const APath: string);
var
  Before, Now_: TTyPackage;
  Reason: string;
begin
  Before := FindLoadedPackage(APath);
  if not Assigned(Before) then
    Exit;
  if not TTyLpkProvider.TryOpen(APath, Now_, Reason) then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  FGraph.PutPackage(Before, Now_);
  NoteProjectChanged;
end;

function TAppController.StampOf(AProject: TTyProject): string;
var
  Found: TSearchRec;
begin
  Result := '';
  if not Assigned(AProject) or
    (FindFirst(AProject.Path, faAnyFile, Found) <> 0) then
    Exit;
  Result := Format('%s|%d|%d', [AProject.Path, Found.Time, Found.Size]);
  FindClose(Found);
end;

procedure TAppController.PollProjectFile;
var
  Stamp: string;
begin
  if not Assigned(FProject) or
    (GetTickCount64 < FProjectLookedAt + ProjectLookEveryMs) then
    Exit;
  FProjectLookedAt := GetTickCount64;
  Stamp := StampOf(FProject);
  if (Stamp = '') or (Stamp = FProjectStamp) then
    Exit;
  FProjectStamp := Stamp;
  RereadProject(FProject);
end;

procedure TAppController.NoteProjectChanged;
begin
  FProjectStamp := StampOf(FProject);
  Inc(FProjectRevision);
  RenewAnalysisContext;
end;

function TAppController.TakeCreatedProject: string;
begin
  Result := FCreatedProject;
  FCreatedProject := '';
end;

function TAppController.TakeCreatedDesign: string;
begin
  Result := FCreatedDesign;
  FCreatedDesign := '';
end;

function TAppController.ProjectOfUnit(const APath: string): TTyProject;
var
  Index: Integer;
begin
  if Assigned(FProject) and (FProject.IndexOfUnitPath(APath) >= 0) then
    Exit(FProject);
  for Index := 0 to FGraph.ProjectCount - 1 do
    if FGraph.Projects[Index].IndexOfUnitPath(APath) >= 0 then
      Exit(FGraph.Projects[Index]);
  Result := nil;
end;

function TAppController.PackagesFrom(const APackage: string): TStringList;
var
  Index, Next: Integer;
  Package: TTyPackage;
begin
  Result := TStringList.Create;
  Result.CaseSensitive := False;
  Result.Add(APackage);
  Next := 0;
  while Next < Result.Count do
  begin
    Package := ResolveAnalysisPackage(Result[Next], '');
    if Assigned(Package) then
      for Index := 0 to Package.RequiredCount - 1 do
        if Result.IndexOf(Package.Required[Index]) < 0 then
          Result.Add(Package.Required[Index]);
    Inc(Next);
  end;
end;

function TAppController.SourceOfUnit(APackages: TStrings;
  const AUnit: string): string;
var
  Index: Integer;
  Name: string;
  Package: TTyPackage;
begin
  for Name in APackages do
  begin
    Package := ResolveAnalysisPackage(Name, '');
    if not Assigned(Package) then
      Continue;
    for Index := 0 to Package.FileCount - 1 do
      if Package.Files[Index].FileExists and
        (SameText(Package.Files[Index].UnitName, AUnit) or
        SameText(ChangeFileExt(ExtractFileName(Package.Files[Index].Path),
        ''), AUnit)) then
        Exit(Package.Files[Index].Path);
  end;
  Result := '';
end;

function DeclaresType(const AText, AType: string): Boolean;
var
  Place, Stop: SizeInt;
  Lowered, Sought: string;
begin
  Lowered := LowerCase(AText);
  Sought := LowerCase(AType);
  Place := Pos(Sought, Lowered);
  while Place > 0 do
  begin
    Stop := Place + Length(Sought);
    if (Place = 1) or not (Lowered[Place - 1] in ['a'..'z', '0'..'9', '_',
      '.']) then
    begin
      while (Stop <= Length(Lowered)) and (Lowered[Stop] in [' ', #9]) do
        Inc(Stop);
      if (Stop <= Length(Lowered)) and (Lowered[Stop] = '=') then
        Exit(True);
    end;
    Place := Pos(Sought, Lowered, Place + 1);
  end;
  Result := False;
end;

function TAppController.UnitOfType(const AType, AComponentUnit,
  APackage: string): string;
const
  Steps = 2;
var
  Fresh, Level, Seen, Packages: TStringList;
  Name, Path, Text, Used: string;
  Source: TTyFormUnit;
  Step: Integer;
begin
  Result := '';
  if AComponentUnit = '' then
    Exit;
  Packages := PackagesFrom(APackage);
  Seen := TStringList.Create;
  Level := TStringList.Create;
  Fresh := TStringList.Create;
  try
    Seen.CaseSensitive := False;
    Level.Add(AComponentUnit);
    for Step := 0 to Steps do
    begin
      Fresh.Clear;
      for Name in Level do
      begin
        if Seen.IndexOf(Name) >= 0 then
          Continue;
        Seen.Add(Name);
        Path := SourceOfUnit(Packages, Name);
        if (Path = '') or not FTexts.Read(Path, Text) then
          Continue;
        if DeclaresType(Text, AType) then
          Exit(Name);
        Source := TTyFormUnit.Create(UTF8Decode(Text));
        try
          for Used in Source.UsedUnits do
            Fresh.Add(Used);
        finally
          Source.Free;
        end;
      end;
      Level.Assign(Fresh);
    end;
  finally
    Fresh.Free;
    Level.Free;
    Seen.Free;
    Packages.Free;
  end;
end;

function TAppController.PackageOfUnit(const APackage,
  AUnit: string): string;
var
  Name: string;
  Only, Packages: TStringList;
begin
  Packages := PackagesFrom(APackage);
  Only := TStringList.Create;
  try
    for Name in Packages do
    begin
      Only.Clear;
      Only.Add(Name);
      if SourceOfUnit(Only, AUnit) <> '' then
        Exit(ResolveAnalysisPackage(Name, '').Name);
    end;
  finally
    Only.Free;
    Packages.Free;
  end;
  Result := APackage;
end;

procedure TAppController.NeedPackage(const AUnitPath, AName,
  AComponentUnit: string);
var
  Home: TTyProject;
  Known: Integer;
  Reason: string;
begin
  Home := ProjectOfUnit(AUnitPath);
  if not Assigned(Home) then
    Exit;
  Known := Home.PackageCount;
  if not FProjectUnits.AddPackage(Home, PackageOfUnit(AName,
    AComponentUnit), Reason) then
    FDialogs.ReportMessage(Reason)
  else if Home.PackageCount <> Known then
    NoteProjectChanged;
end;

function TAppController.FramesFor(const AUnitPath: string): TTyProjectForms;
var
  Form: TTyProjectForm;
  Home: TTyProject;
begin
  Result := nil;
  Home := ProjectOfUnit(AUnitPath);
  for Form in FProjectUnits.Forms(Home) do
    if (Form.BaseClass = FrameBase) and
      not SameText(Form.UnitPath, AUnitPath) then
      Result := Concat(Result, [Form]);
end;

procedure TAppController.FollowSavedForm(const AFormPath: string);
var
  ClassText, Known, Name, Reason, UnitPath: string;
  Home: TTyProject;
begin
  if not UnitOfForm(AFormPath, UnitPath) then
    Exit;
  Home := ProjectOfUnit(UnitPath);
  if not Assigned(Home) then
    Exit;
  Known := Home.Units[Home.IndexOfUnitPath(UnitPath)].ComponentName;
  if (Known = '') or not LfmRoot(UTF8Encode(
    DocumentOfPath(AFormPath).Text), Name, ClassText) or
    SameText(Known, Name) then
    Exit;
  if FProjectUnits.RenameForm(Home, UnitPath, Known, Name, Reason) then
    NoteProjectChanged
  else
    FDialogs.ReportMessage(Reason);
end;

function TAppController.BuildCreationPlan(
  out AError: string): TTyGenerationPlan;
begin
  Result := nil;
  if not Assigned(FFlow) then
  begin
    AError := 'No template selected.';
    Exit;
  end;
  Result := FFlow.BuildPlan(AError);
end;

function TAppController.CommitCreationPlan(
  const APlan: TTyGenerationPlan;
  const AStagingDir, ATargetDir: string; out AError: string): Boolean;
var
  FlowResult: TTyCreationResult;
  Template: TTyTemplateManifest;
begin
  Result := False;
  if (APlan = nil) or not Assigned(FFlow) then
  begin
    AError := 'No generation plan.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Template := FCatalog.FindById(APlan.TemplateId);
  FCreationFolder := IncludeTrailingPathDelimiter(ATargetDir);
  FCreatingItem := Assigned(Template) and (Template.AssetKind = takItem);
  try
    try
      FlowResult := FFlow.CommitPlan(APlan, AStagingDir, ATargetDir, FStore);
    except
      on E: Exception do
      begin
        AError := E.Message;
        FDialogs.ReportMessage(AError);
        Exit;
      end;
    end;
  finally
    FCreatingItem := False;
  end;
  Result := FlowResult.Success;
  AError := FlowResult.Error;
  if not Result then
    FDialogs.ReportMessage(AError);
end;

function TAppController.BuildExportPlan(const ASourceDir, AProjectName: string;
  const ALpkPath, ATargetDir: string;
  out AError: string): TTyGenerationPlan;
var
  Plan: TTyGenerationPlan;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  Result := nil;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    try
      if not Provider.TryBuildExportPlan(ASourceDir, AProjectName,
        ALpkPath, ATargetDir, Plan, AError) then
        Exit;
    except
      on E: Exception do
      begin
        AError := E.Message;
        Exit;
      end;
    end;
    Result := Plan;
  finally
    Provider.Free;
  end;
end;

function TAppController.CommitExportPlan(const APlan: TTyGenerationPlan;
  const AStagingDir, ATargetDir: string; out AError: string): Boolean;
var
  CommitResult: TTyCommitResult;
  Provider: TLazarusTemplateCompatibilityProvider;
begin
  Result := False;
  Provider := TLazarusTemplateCompatibilityProvider.Create;
  try
    try
      CommitResult := Provider.CommitExport(APlan, AStagingDir,
        ATargetDir, FStore);
    except
      on E: Exception do
      begin
        AError := E.Message;
        FDialogs.ReportMessage(AError);
        Exit;
      end;
    end;
    Result := CommitResult.Success;
    AError := CommitResult.Error;
    if not Result then
      FDialogs.ReportMessage(AError);
  finally
    Provider.Free;
  end;
end;

function TAppController.PreviewExportPlan(
  const APlan: TTyGenerationPlan): TStringList;
begin
  if APlan = nil then
    Exit(TStringList.Create);
  Result := APlan.Preview;
end;

function TAppController.StartHelpSession: Integer;
var
  Session: TTyHelpSession;
begin
  Session := TTyHelpSession.Create;
  SetLength(FHelpSessions, Length(FHelpSessions) + 1);
  FHelpSessions[High(FHelpSessions)] := Session;
  Result := High(FHelpSessions);
end;

procedure TAppController.CloseHelpSession(AIndex: Integer);
var
  Index, Shift: Integer;
begin
  if (AIndex < 0) or (AIndex >= Length(FHelpSessions)) then
    Exit;
  for Index := High(FPendingDocLookups) downto 0 do
    if FPendingDocLookups[Index].Session = FHelpSessions[AIndex] then
    begin
      for Shift := Index to High(FPendingDocLookups) - 1 do
        FPendingDocLookups[Shift] := FPendingDocLookups[Shift + 1];
      SetLength(FPendingDocLookups, Length(FPendingDocLookups) - 1);
    end;
  FHelpSessions[AIndex].Free;
  for Shift := AIndex to High(FHelpSessions) - 1 do
    FHelpSessions[Shift] := FHelpSessions[Shift + 1];
  SetLength(FHelpSessions, Length(FHelpSessions) - 1);
end;

function TAppController.HelpSession(AIndex: Integer): TTyHelpSession;
begin
  if (AIndex < 0) or (AIndex >= Length(FHelpSessions)) then
    Exit(nil);
  Result := FHelpSessions[AIndex];
end;

function TAppController.RegisterHelpContent(AIndex: Integer;
  const ASource: TTyDocSource; const ASymbolName, AContent: string;
  out AError: string): Boolean;
begin
  if (AIndex < 0) or (AIndex >= Length(FHelpSessions)) then
  begin
    AError := 'There is no help session.';
    Exit(False);
  end;
  EnsureChainSource(ASource);
  FHelpSessions[AIndex].RegisterContent(ASource, ASymbolName, AContent);
  AError := '';
  Result := True;
end;

function TAppController.OpenHelpSymbol(AIndex: Integer;
  const ASymbol: TTySymbolId; out AError: string): Boolean;
begin
  if (AIndex < 0) or (AIndex >= Length(FHelpSessions)) then
  begin
    AError := 'There is no help session.';
    Exit(False);
  end;
  Result := FHelpSessions[AIndex].OpenSymbol(ASymbol, FDocChain, AError);
end;

function TAppController.ChooseHelpSource(AIndex: Integer;
  const ASourceId: string; out AError: string): Boolean;
begin
  if (AIndex < 0) or (AIndex >= Length(FHelpSessions)) then
  begin
    AError := 'There is no help session.';
    Exit(False);
  end;
  Result := FHelpSessions[AIndex].ChooseSource(ASourceId, AError);
end;

function TAppController.ResolveHelpSymbol(const ACaretText: string;
  const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
  out ASymbol: TTySymbolId; out AError: string): Boolean;
var
  Context: TTyAnalysisContext;
  Resolver: TTySymbolResolver;
begin
  Context := Default(TTyAnalysisContext);
  Resolver := TTySymbolResolver.Create(ActiveBuildContext, Context, '', '');
  try
    Result := Resolver.Resolve(ACaretText, ADefinition, AOutline, ASymbol,
      AError);
  finally
    Resolver.Free;
  end;
end;

function TAppController.ResolveHelpCandidates(const ACaretText: string;
  const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
  out ACandidates: TTySymbolIds; out AError: string): Boolean;
var
  Context: TTyAnalysisContext;
  Resolver: TTySymbolResolver;
begin
  Context := Default(TTyAnalysisContext);
  Resolver := TTySymbolResolver.Create(ActiveBuildContext, Context, '', '');
  try
    Result := Resolver.CandidatesFor(ACaretText, ADefinition, AOutline,
      ACandidates, AError);
  finally
    Resolver.Free;
  end;
end;

function TAppController.RequestHelpLookup(AIndex: Integer;
  const ASymbol: TTySymbolId; out AError: string): Boolean;
var
  Correlation: Int64;
  Query: TTyHelpQuery;
  Wanted: string;
begin
  if (AIndex < 0) or (AIndex >= Length(FHelpSessions)) then
  begin
    AError := 'There is no help session.';
    Exit(False);
  end;
  if not Assigned(FDocClient) then
  begin
    AError := 'The documentation worker is not running.';
    Exit(False);
  end;
  Query := TTyHelpQuery.Create;
  try
    Wanted := Query.WantedVersionFor(ASymbol);
  finally
    Query.Free;
  end;
  Correlation := FDocClient.Lookup(ASymbol.QualifiedPascalName, Wanted);
  if Correlation = 0 then
  begin
    AError := 'The documentation worker is not running.';
    Exit(False);
  end;
  SetLength(FPendingDocLookups, Length(FPendingDocLookups) + 1);
  FPendingDocLookups[High(FPendingDocLookups)].Correlation := Correlation;
  FPendingDocLookups[High(FPendingDocLookups)].Session :=
    FHelpSessions[AIndex];
  FPendingDocLookups[High(FPendingDocLookups)].Symbol := ASymbol;
  AError := '';
  Result := True;
end;

procedure TAppController.ExplorerAddPackage(const APackageId,
  APackageVersion, ARoot: string);
begin
  if Assigned(FExplorer) then
    FExplorer.AddPackage(APackageId, APackageVersion, ARoot);
end;

procedure TAppController.ExplorerAddUnitOutline(const APackageId, AUnitName,
  AUnitPath: string; const AOutline: TTyLangItems);
begin
  if Assigned(FExplorer) then
    FExplorer.AddUnitOutline(APackageId, AUnitName, AUnitPath, AOutline);
end;

function TAppController.ExplorerSearch(const AQuery: string): TTyApiNodes;
begin
  Result := nil;
  if Assigned(FExplorer) then
    Result := FExplorer.Search(AQuery);
end;

function TAppController.ExplorerNodeCount: Integer;
begin
  Result := 0;
  if Assigned(FExplorer) then
    Result := FExplorer.NodeCount;
end;

function TAppController.ExplorerRevision: Int64;
begin
  Result := 0;
  if Assigned(FExplorer) then
    Result := FExplorer.Revision;
end;

function TAppController.ExplorerNodeAt(AIndex: Integer): TTyApiNode;
begin
  Result := Default(TTyApiNode);
  if Assigned(FExplorer) then
    Result := FExplorer.NodeAt(AIndex);
end;

function TAppController.OpenExplorerMember(const AQualifiedName: string;
  out AError: string): Boolean;
var
  Node: TTyApiNode;
  Path: string;
begin
  if not Assigned(FExplorer) then
  begin
    AError := 'There is no API explorer.';
    Exit(False);
  end;
  if not FExplorer.FindNode(AQualifiedName, Node) then
  begin
    AError := 'There is no API member "' + AQualifiedName + '".';
    Exit(False);
  end;
  Path := Node.DeclarationPath;
  if Path = '' then
    Path := Node.UnitPath;
  if Path = '' then
  begin
    AError := 'There is no API member "' + AQualifiedName + '".';
    Exit(False);
  end;
  if not LoadDocumentForNavigation(Path) then
  begin
    AError := AppMessageOpenFailed + Path;
    Exit(False);
  end;
  NavigateEditorTo(Node.DeclarationLine, Node.DeclarationColumn);
  AError := '';
  Result := True;
end;

function TAppController.OpenFpdocDocument(const APath: string;
  out AError: string): Integer;
var
  Backing: TTyDocument;
  Fpdoc: TTyFpdocDocument;
begin
  Result := -1;
  try
    Backing := TTyDocument.Load(APath);
  except
    on E: Exception do
    begin
      AError := AppMessageOpenFailed + APath + ': ' + E.Message;
      Exit;
    end;
  end;
  Fpdoc := TTyFpdocDocument.Create(Backing);
  SetLength(FFpdocDocs, Length(FFpdocDocs) + 1);
  FFpdocDocs[High(FFpdocDocs)] := Fpdoc;
  Result := High(FFpdocDocs);
  AError := '';
end;

procedure TAppController.CloseFpdocDocument(AIndex: Integer);
var
  Backing: TTyDocument;
  Shift: Integer;
begin
  if (AIndex < 0) or (AIndex >= Length(FFpdocDocs)) then
    Exit;
  Backing := FFpdocDocs[AIndex].Document;
  FFpdocDocs[AIndex].Free;
  Backing.Free;
  for Shift := AIndex to High(FFpdocDocs) - 1 do
    FFpdocDocs[Shift] := FFpdocDocs[Shift + 1];
  SetLength(FFpdocDocs, Length(FFpdocDocs) - 1);
end;

function TAppController.FpdocDocument(AIndex: Integer): TTyFpdocDocument;
begin
  if (AIndex < 0) or (AIndex >= Length(FFpdocDocs)) then
    Exit(nil);
  Result := FFpdocDocs[AIndex];
end;

function TAppController.FpdocInsertSkeleton(AIndex: Integer;
  const ASymbol: TTySymbolId; out AError: string): Boolean;
begin
  if (AIndex < 0) or (AIndex >= Length(FFpdocDocs)) then
  begin
    AError := 'There is no FPDoc document.';
    Exit(False);
  end;
  Result := FFpdocDocs[AIndex].InsertSkeleton(ASymbol, AError);
end;

function TAppController.StartFpdocBuild(const AExecutable: string;
  const AArguments: array of string; const AWorkingDirectory: string;
  out AError: string): Integer;
var
  FreshBuild: TTyFpdocBuild;
begin
  Result := -1;
  if not Assigned(FProcesses) then
  begin
    AError := 'No process factory.';
    Exit;
  end;
  FreshBuild := TTyFpdocBuild.Create(FProcesses);
  if not FreshBuild.Start(AExecutable, AArguments, AWorkingDirectory,
    AError) then
  begin
    FreshBuild.Free;
    Exit;
  end;
  SetLength(FFpdocBuilds, Length(FFpdocBuilds) + 1);
  FFpdocBuilds[High(FFpdocBuilds)] := FreshBuild;
  Result := High(FFpdocBuilds);
end;

procedure TAppController.CloseFpdocBuild(AIndex: Integer);
var
  Shift: Integer;
begin
  if (AIndex < 0) or (AIndex >= Length(FFpdocBuilds)) then
    Exit;
  FFpdocBuilds[AIndex].Free;
  for Shift := AIndex to High(FFpdocBuilds) - 1 do
    FFpdocBuilds[Shift] := FFpdocBuilds[Shift + 1];
  SetLength(FFpdocBuilds, Length(FFpdocBuilds) - 1);
end;

function TAppController.FpdocBuild(AIndex: Integer): TTyFpdocBuild;
begin
  if (AIndex < 0) or (AIndex >= Length(FFpdocBuilds)) then
    Exit(nil);
  Result := FFpdocBuilds[AIndex];
end;

function TAppController.CloseMergeSession(AIndex: Integer): Boolean;
var
  Shift: Integer;
begin
  if (AIndex < 0) or (AIndex >= Length(FMergeSessions)) then
    Exit(False);
  FMergeSessions[AIndex].Free;
  for Shift := AIndex to High(FMergeSessions) - 1 do
    FMergeSessions[Shift] := FMergeSessions[Shift + 1];
  SetLength(FMergeSessions, Length(FMergeSessions) - 1);
  Result := True;
end;

procedure TAppController.AddTask(const ATask: TTyTask);
begin
  FTaskGraph.Add(ATask);
  FTaskStore.Add(ATask);
end;

function TAppController.RegisterExecutionTarget(
  const ATarget: TTyExecutionTarget): Boolean;
begin
  Result := False;
  if Trim(ATarget.Id) = '' then
    Exit;
  if FindExecutionTargetIndex(ATarget.Id) >= 0 then
    Exit;
  SetLength(FTargets, Length(FTargets) + 1);
  FTargets[High(FTargets)] := ATarget;
  Result := True;
end;

function TAppController.GetExecutionTargetCount: Integer;
begin
  Result := Length(FTargets);
end;

function TAppController.SuggestDetectedTask(const ATask: TTyTask): Boolean;
begin
  Result := False;
  if Trim(ATask.Name) = '' then
    Exit;
  if FTaskGraph.Find(ATask.Name) >= 0 then
    Exit;
  if FindSuggestedIndex(ATask.Name) >= 0 then
    Exit;
  SetLength(FSuggestedTasks, Length(FSuggestedTasks) + 1);
  FSuggestedTasks[High(FSuggestedTasks)] := ATask;
  Result := True;
end;

function TAppController.AcceptSuggestedTask(const AName: string): Boolean;
var
  Index, Shift: Integer;
  Staged: TTyTask;
begin
  Result := False;
  Index := FindSuggestedIndex(AName);
  if Index < 0 then
    Exit;
  Staged := FSuggestedTasks[Index];
  for Shift := Index to High(FSuggestedTasks) - 1 do
    FSuggestedTasks[Shift] := FSuggestedTasks[Shift + 1];
  SetLength(FSuggestedTasks, Length(FSuggestedTasks) - 1);
  AddTask(Staged);
  Result := True;
end;

function TAppController.GetSuggestedTaskCount: Integer;
begin
  Result := Length(FSuggestedTasks);
end;

function TAppController.RedefineTask(const ATask: TTyTask): Boolean;
var
  Current, Next: TTyTask;
  Kept, Remembered: Integer;
begin
  Result := False;
  if not FTaskGraph.TryFind(ATask.Name, Current) then
    Exit;
  Next := ATask;
  if TaskCommandChanged(Current, ATask) then
  begin
    Next.AutoRun := False;
    Kept := 0;
    for Remembered := 0 to High(FTrustedTasks) do
      if not SameText(FTrustedTasks[Remembered], ATask.Name) then
      begin
        FTrustedTasks[Kept] := FTrustedTasks[Remembered];
        Inc(Kept);
      end;
    SetLength(FTrustedTasks, Kept);
  end;
  FTaskGraph.Redefine(Next);
  FTaskStore.Redefine(Next);
  Result := True;
end;

function TAppController.TryFindTask(const AName: string;
  out ATask: TTyTask): Boolean;
begin
  Result := FTaskGraph.TryFind(AName, ATask);
end;

function TAppController.TasksInGroup(const AGroup: string): TTyTaskArray;
var
  Index: Integer;
  Wanted: string;
begin
  SetLength(Result, 0);
  Wanted := Trim(AGroup);
  if Wanted = '' then
    Exit;
  for Index := 0 to FTaskGraph.Count - 1 do
    if SameText(FTaskGraph.Tasks[Index].Group, Wanted) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := FTaskGraph.Tasks[Index];
    end;
end;

procedure TAppController.DeclaredTaskGroups(out AGroups: TTyTaskNameArray;
  out ACounts: TTyTaskCountArray);
var
  FoundAt: Integer;
  GroupIndex, Index: Integer;
begin
  SetLength(AGroups, 0);
  SetLength(ACounts, 0);
  for Index := 0 to FTaskGraph.Count - 1 do
  begin
    if FTaskGraph.Tasks[Index].Group = '' then
      Continue;
    FoundAt := -1;
    for GroupIndex := 0 to High(AGroups) do
      if SameText(AGroups[GroupIndex], FTaskGraph.Tasks[Index].Group) then
      begin
        FoundAt := GroupIndex;
        Break;
      end;
    if FoundAt < 0 then
    begin
      SetLength(AGroups, Length(AGroups) + 1);
      AGroups[High(AGroups)] := FTaskGraph.Tasks[Index].Group;
      SetLength(ACounts, Length(ACounts) + 1);
      ACounts[High(ACounts)] := 1;
    end
    else
      ACounts[FoundAt] := ACounts[FoundAt] + 1;
  end;
end;

procedure TAppController.SetBuildHooks(const AHooks: TTyBuildHooks);
begin
  FTaskStore.BuildHooks := AHooks;
end;

procedure TAppController.RegisterCommandTask(const AId, ATitle: string;
  AHandler: TTyCommandExecute);
begin
  FCommands.RegisterCommand(AId, ATitle, AHandler);
end;

function TAppController.IsCommandTaskRegistered(
  const ACommandId: string): Boolean;
begin
  Result := FCommands.IsRegistered(ACommandId);
end;

function TAppController.LastCommandInvocation: TTyCommandInvocation;
begin
  Result := Default(TTyCommandInvocation);
  if FCommands.InvocationCount = 0 then
    Exit;
  Result := FCommands.Invocations[FCommands.InvocationCount - 1];
end;

function TAppController.CommandInvocationCount: Integer;
begin
  Result := FCommands.InvocationCount;
end;

procedure TAppController.SyncCommandDeps;
var
  Hooks: TTyBuildHooks;
begin
  Hooks := FTaskStore.BuildHooks;
  if Hooks.PreBuildTask = '' then
    FCommands.SetCommandDeps(CommandBuildProjectId, [])
  else
    FCommands.SetCommandDeps(CommandBuildProjectId, [Hooks.PreBuildTask]);
end;

function TAppController.HandleBuildProjectCommand(const ACommandId,
  AParentOpId: string; out AError: string): Boolean;
begin
  if Build then
  begin
    AError := '';
    Result := True;
    Exit;
  end;
  AError := AppMessageCommandBuildRefused;
  Result := False;
end;

procedure TAppController.SetLaunchHooks(const AHooks: TTyLaunchHooks);
begin
  FTaskStore.LaunchHooks := AHooks;
end;

procedure TAppController.SetDeployHooks(const AHooks: TTyDeployHooks);
begin
  FTaskStore.DeployHooks := AHooks;
end;

procedure TAppController.SetDebugHooks(const AHooks: TTyDebugHooks);
begin
  FTaskStore.DebugHooks := AHooks;
end;

procedure TAppController.SetDialogsForTest(const ADialogs: ITyAppDialogs);
begin
  FDialogs := ADialogs;
end;

procedure TAppController.NoteHookStart(AReport: Boolean;
  const AReason: string);
begin
  FHookStartReason := AReason;
  if AReport then
    FDialogs.ReportMessage(AReason);
end;

procedure TAppController.NoteDeployProblem(const AReason: string);
begin
  FLastDeployError := AReason;
  WriteCommandLine(tocBuild, AppOutputDeployPrefix + AReason);
end;

function TAppController.StartHookRun(const ATaskName, AUnknownMessage: string;
  out ARun: TTyTaskRun; AReport: Boolean;
  AChannel: TTyOutputChannel): Boolean;
var
  ErrorText: string;
  Plan: TTyTaskArray;
  Resolved: TTyTask;
begin
  Result := False;
  ARun := nil;
  FHookStartReason := '';
  if FTaskGraph.Find(ATaskName) < 0 then
  begin
    ErrorText := AUnknownMessage + ATaskName;
    NoteHookStart(AReport, ErrorText);
    Exit;
  end;
  SyncCommandDeps;
  if not FTaskGraph.ResolveRunPlanWithCommands(ATaskName,
    @FCommands.ResolveDeps, Plan, ErrorText) then
  begin
    NoteHookStart(AReport, ErrorText);
    Exit;
  end;
  if Length(Plan) = 0 then
  begin
    ErrorText := AUnknownMessage + ATaskName;
    NoteHookStart(AReport, ErrorText);
    Exit;
  end;
  if not FTaskStore.TaskWithSecrets(ATaskName, Resolved) then
    Resolved := Plan[High(Plan)];
  ARun := TTyTaskRun.Create(FProcesses, Resolved);
  if not ARun.Start(ErrorText) then
  begin
    ARun.Free;
    ARun := nil;
    NoteHookStart(AReport, ErrorText);
    Exit;
  end;
  SetLength(FTaskRuns, Length(FTaskRuns) + 1);
  FTaskRuns[High(FTaskRuns)] := ARun;
  SetLength(FTaskRouted, Length(FTaskRouted) + 1);
  FTaskRouted[High(FTaskRouted)] := 0;
  SetLength(FTaskChannels, Length(FTaskChannels) + 1);
  FTaskChannels[High(FTaskChannels)] := AChannel;
  SetLength(FTaskRecorded, Length(FTaskRecorded) + 1);
  FTaskRecorded[High(FTaskRecorded)] := False;
  FOutputChannels.View(tocBuild).DiagnosticsEnabled := True;
  Result := True;
end;

procedure TAppController.CheckBuildHook;
var
  ErrorText: string;
begin
  if not (FHookPhase in [bhpPreBuild, bhpPostBuild]) then
    Exit;
  if not Assigned(FHookRun) then
    Exit;
  if FHookPhase = bhpPreBuild then
  begin
    if FHookRun.WaitsForReady then
    begin
      if FHookRun.Readiness = rsReady then
      begin
        FHookPhase := bhpNone;
        FHookRun := nil;
        if not StartCompilerRunner(FPendingBuildPlan) then
          Exit;
        FOperationState := aosBuilding;
      end
      else if (FHookRun.Readiness = rsDegraded) or
        (FHookRun.Readiness = rsStopped) then
      begin
        ErrorText := AppMessageBuildHookFailed + FHookRun.Task.Name +
          ' (ready ' + FHookRun.ReadinessNote + ')';
        FDialogs.ReportMessage(ErrorText);
        FHookPhase := bhpNone;
        FHookRun := nil;
      end;
      Exit;
    end;
    if not FHookRun.ExitObserved then
      Exit;
    if FHookRun.ExitCode = 0 then
    begin
      FHookPhase := bhpNone;
      FHookRun := nil;
      if not StartCompilerRunner(FPendingBuildPlan) then
        Exit;
      FOperationState := aosBuilding;
    end
    else
    begin
      ErrorText := AppMessageBuildHookFailed + FHookRun.Task.Name +
        ' (exit ' + IntToStr(FHookRun.ExitCode) + ')';
      FDialogs.ReportMessage(ErrorText);
      FHookPhase := bhpNone;
      FHookRun := nil;
    end;
  end
  else
  begin
    if FHookRun.ExitCode <> 0 then
    begin
      ErrorText := AppMessagePostBuildHookFailed + FHookRun.Task.Name +
        ' (exit ' + IntToStr(FHookRun.ExitCode) + ')';
      FDialogs.ReportMessage(ErrorText);
    end;
    FHookPhase := bhpNone;
    FHookRun := nil;
  end;
end;

procedure TAppController.StartPostBuildHook;
var
  HookRun: TTyTaskRun;
begin
  if FPendingPostHook = '' then
    Exit;
  WriteQuietLine(tocBuild, 'Post-build hook: ' + FPendingPostHook);
  if not StartHookRun(FPendingPostHook, AppMessageBuildHookUnknown,
    HookRun) then
    Exit;
  FHookPhase := bhpPostBuild;
  FHookRun := HookRun;
end;

procedure TAppController.CheckLaunchHook;
var
  ErrorText: string;
begin
  if not (FHookPhase in [bhpPreLaunch, bhpPostRun]) then
    Exit;
  if not Assigned(FHookRun) then
    Exit;
  if FHookPhase = bhpPreLaunch then
  begin
    if FHookRun.WaitsForReady then
    begin
      if FHookRun.Readiness = rsReady then
      begin
        WriteQuietLine(tocRun, FPendingRunPlan.DisplayCommand);
        FHookPhase := bhpNone;
        FHookRun := nil;
        if not StartRunner(FPendingRunPlan.ProcessSpec, tocRun) then
          Exit;
        FOperationState := aosRunning;
      end
      else if (FHookRun.Readiness = rsDegraded) or
        (FHookRun.Readiness = rsStopped) then
      begin
        ErrorText := AppMessageLaunchHookFailed + FHookRun.Task.Name +
          ' (ready ' + FHookRun.ReadinessNote + ')';
        FDialogs.ReportMessage(ErrorText);
        FHookPhase := bhpNone;
        FHookRun := nil;
      end;
      Exit;
    end;
    if not FHookRun.ExitObserved then
      Exit;
    if FHookRun.ExitCode = 0 then
    begin
      WriteQuietLine(tocRun, FPendingRunPlan.DisplayCommand);
      FHookPhase := bhpNone;
      FHookRun := nil;
      if not StartRunner(FPendingRunPlan.ProcessSpec, tocRun) then
        Exit;
      FOperationState := aosRunning;
    end
    else
    begin
      ErrorText := AppMessageLaunchHookFailed + FHookRun.Task.Name +
        ' (exit ' + IntToStr(FHookRun.ExitCode) + ')';
      FDialogs.ReportMessage(ErrorText);
      FHookPhase := bhpNone;
      FHookRun := nil;
    end;
  end
  else
  begin
    if FHookRun.ExitCode <> 0 then
    begin
      ErrorText := AppMessagePostRunHookFailed + FHookRun.Task.Name +
        ' (exit ' + IntToStr(FHookRun.ExitCode) + ')';
      FDialogs.ReportMessage(ErrorText);
    end;
    FHookPhase := bhpNone;
    FHookRun := nil;
  end;
end;

procedure TAppController.StartPostRunHook;
var
  HookRun: TTyTaskRun;
begin
  if FPendingPostRun = '' then
    Exit;
  WriteQuietLine(tocRun, 'Post-run hook: ' + FPendingPostRun);
  if not StartHookRun(FPendingPostRun, AppMessageLaunchHookUnknown,
    HookRun, True, tocRun) then
    Exit;
  FHookPhase := bhpPostRun;
  FHookRun := HookRun;
end;

procedure TAppController.AddExternalTool(const ATool: TTyExternalTool);
begin
  SetLength(FExternalTools, Length(FExternalTools) + 1);
  FExternalTools[High(FExternalTools)] := ATool;
end;

function TAppController.LoadTaskSidecar(const APath: string;
  out AError: string): Boolean;
var
  Fresh: TTyTaskStore;
  Index: Integer;
begin
  Result := False;
  Fresh := TTyTaskStore.Create(APath);
  try
    if not Fresh.Load(AError) then
      Exit;
    FreeAndNil(FTaskStore);
    FTaskStore := Fresh;
    Fresh := nil;
    FTaskWorkspaceRoot := ExtractFileDir(APath);
    FTaskGraph.Clear;
    for Index := 0 to FTaskStore.Count - 1 do
      FTaskGraph.Add(FTaskStore[Index]);
    SetLength(FExternalTools, 0);
    for Index := 0 to FTaskStore.ExternalToolCount - 1 do
      AddExternalTool(FTaskStore.ExternalTools[Index]);
    Result := True;
  finally
    Fresh.Free;
  end;
end;

procedure TAppController.BindTaskSidecar(const APath: string);
var
  ErrorText: string;
begin
  if not LoadTaskSidecar(APath, ErrorText) then
  begin
    FDialogs.ReportMessage(ErrorText);
    Exit;
  end;
  ReportCrashedTaskRuns;
end;

procedure TAppController.ClearTaskDeclarations;
begin
  FreeAndNil(FTaskStore);
  FTaskStore := TTyTaskStore.Create('');
  FTaskGraph.Clear;
  SetLength(FExternalTools, 0);
end;

function TAppController.BindWorkspaceTasks(const AWorkspaceRoot: string;
  out AError: string): Boolean;
var
  Declared: Boolean;
  Path: string;
begin
  AError := '';
  Path := TaskSidecarPath(AWorkspaceRoot);
  Declared := FileExists(Path);
  Result := True;
  if Declared then
    Result := LoadTaskSidecar(Path, AError);
  if not (Declared and Result) then
    ClearTaskDeclarations;
  FTaskWorkspaceRoot := ExcludeTrailingPathDelimiter(AWorkspaceRoot);
  FTasksError := AError;
end;

function TAppController.StopTask(const AName: string): Boolean;
var
  Index: Integer;
  WholePlan: Boolean;
begin
  Result := False;
  WholePlan := PendingPlanWillRun(AName);
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running and
      (SameText(FTaskRuns[Index].Task.Name, AName) or (WholePlan and
      (FindPendingPlanIndex(FTaskRuns[Index].Task.Name) >= 0))) then
    begin
      FTaskRuns[Index].RequestStop;
      Result := True;
    end;
  if Result and (Length(FPendingPlan) > 0) and
    (FindPendingPlanIndex(AName) >= 0) then
  begin
    FPendingPlanStopped := True;
    ClearPendingRestart;
  end;
end;

function TAppController.GetDeclaredTaskCount: Integer;
begin
  Result := FTaskGraph.Count;
end;

function TAppController.GetDeclaredTask(AIndex: Integer): TTyTask;
begin
  Result := FTaskGraph.Tasks[AIndex];
end;

procedure TAppController.CheckDeployHook;
var
  ErrorText: string;
begin
  if not (FHookPhase in [bhpPreDeploy, bhpPostDeploy]) then
    Exit;
  if not Assigned(FHookRun) then
    Exit;
  if FHookPhase = bhpPreDeploy then
  begin
    if FHookRun.WaitsForReady then
    begin
      if FHookRun.Readiness = rsReady then
      begin
        FHookPhase := bhpNone;
        FHookRun := nil;
        if not RunPendingDeployPipeline(ErrorText) then
        begin
          NoteDeployProblem(ErrorText);
          Exit;
        end;
        StartPostDeployHook;
      end
      else if (FHookRun.Readiness = rsDegraded) or
        (FHookRun.Readiness = rsStopped) then
      begin
        ErrorText := AppMessageDeployHookFailed + FHookRun.Task.Name +
          ' (ready ' + FHookRun.ReadinessNote + ')';
        NoteDeployProblem(ErrorText);
        FLastDeploySucceeded := False;
        FHookPhase := bhpNone;
        FHookRun := nil;
      end;
      Exit;
    end;
    if not FHookRun.ExitObserved then
      Exit;
    if FHookRun.ExitCode = 0 then
    begin
      FHookPhase := bhpNone;
      FHookRun := nil;
      if not RunPendingDeployPipeline(ErrorText) then
      begin
        NoteDeployProblem(ErrorText);
        Exit;
      end;
      StartPostDeployHook;
    end
    else
    begin
      ErrorText := AppMessageDeployHookFailed + FHookRun.Task.Name +
        ' (exit ' + IntToStr(FHookRun.ExitCode) + ')';
      NoteDeployProblem(ErrorText);
      FLastDeploySucceeded := False;
      FHookPhase := bhpNone;
      FHookRun := nil;
    end;
  end
  else
  begin
    FLastDeploySucceeded := True;
    if FHookRun.ExitCode <> 0 then
    begin
      ErrorText := AppMessagePostDeployHookFailed + FHookRun.Task.Name +
        ' (exit ' + IntToStr(FHookRun.ExitCode) + ')';
      NoteDeployProblem(ErrorText);
    end;
    FHookPhase := bhpNone;
    FHookRun := nil;
  end;
end;

procedure TAppController.StartPostDeployHook;
var
  HookRun: TTyTaskRun;
begin
  if FPendingPostDeploy = '' then
    Exit;
  WriteQuietLine(tocBuild, 'Post-deploy hook: ' + FPendingPostDeploy);
  if not StartHookRun(FPendingPostDeploy, AppMessageDeployHookUnknown,
    HookRun, False) then
  begin
    FLastDeploySucceeded := True;
    NoteDeployProblem(FHookStartReason);
    Exit;
  end;
  FHookPhase := bhpPostDeploy;
  FHookRun := HookRun;
end;

function TAppController.GetExternalTool(AIndex: Integer): TTyExternalTool;
begin
  Result := FExternalTools[AIndex];
end;

function TAppController.GetExternalToolCount: Integer;
begin
  Result := Length(FExternalTools);
end;

function TAppController.ImportExternalTools(const APath: string): Boolean;
var
  BreakAt: Integer;
  Entry: TTyTaskEnvironment;
  ErrorText: string;
  FileText: string;
  Imported: TTyImportedTool;
  Index, Scanner: Integer;
  Landed: array of TTyExternalTool;
  Report: TTyImportReport;
  Stream: TFileStream;
  Tool: TTyExternalTool;
begin
  Result := False;
  if not FileExists(APath) then
  begin
    FDialogs.ReportMessage(AppMessageExtToolFileMissing + APath);
    Exit;
  end;
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      SetLength(FileText, Stream.Size);
      if Stream.Size > 0 then
        Stream.ReadBuffer(FileText[1], Stream.Size);
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(AppMessageExtToolFileUnreadable + APath + ': ' +
        E.Message);
      Exit;
    end;
  end;
  if not TryImportExtTools(FileText, Report, ErrorText) then
  begin
    FDialogs.ReportMessage(ErrorText);
    Exit;
  end;
  if Length(Report.ReviewItems) > 0 then
  begin
    for Index := 0 to High(Report.ReviewItems) do
      FDialogs.ReportMessage(Report.ReviewItems[Index]);
    Exit;
  end;
  SetLength(Landed, Length(Report.Tools));
  for Index := 0 to High(Report.Tools) do
  begin
    Imported := Report.Tools[Index];
    Tool := Default(TTyExternalTool);
    Tool.Name := Imported.Tool.Name;
    Tool.Title := Imported.Tool.Title;
    Tool.Executable := Imported.Tool.Executable;
    Tool.Arguments := Imported.Tool.Arguments;
    Tool.WorkingDirectory := Imported.Tool.WorkingDirectory;
    Tool.Detached := Imported.Tool.Detached;
    SetLength(Tool.Environment, Length(Imported.Environment));
    for Scanner := 0 to High(Imported.Environment) do
    begin
      BreakAt := Pos('=', Imported.Environment[Scanner]);
      if BreakAt = 0 then
      begin
        Entry.Name := Imported.Environment[Scanner];
        Entry.Value := '';
      end
      else
      begin
        Entry.Name := Copy(Imported.Environment[Scanner], 1, BreakAt - 1);
        Entry.Value := Copy(Imported.Environment[Scanner], BreakAt + 1,
          MaxInt);
      end;
      Entry.Secret := False;
      Tool.Environment[Scanner] := Entry;
    end;
    Landed[Index] := Tool;
    for Scanner := 0 to High(Imported.Scanners) do
      FDialogs.ReportMessage('Tool "' + Imported.Tool.Name + '": scanner "' +
        Imported.Scanners[Scanner] + '" needs manual matcher wiring');
  end;
  if FTaskStore.Path <> '' then
  begin
    for Index := 0 to High(Landed) do
      FTaskStore.AddExternalTool(Landed[Index]);
    if not FTaskStore.Save(ErrorText) then
    begin
      FDialogs.ReportMessage(ErrorText);
      Exit;
    end;
  end;
  for Index := 0 to High(Landed) do
    AddExternalTool(Landed[Index]);
  for Index := 0 to High(Report.ReviewItems) do
    FDialogs.ReportMessage(Report.ReviewItems[Index]);
  Result := True;
end;

function TAppController.FrozenPlanMatches(const AName: string;
  const APlan: TTyTaskArray): Boolean;
var
  DepAt: Integer;
  EnvAt: Integer;
  InputAt: Integer;
  NodeAt: Integer;
  OptionAt: Integer;
begin
  Result := False;
  if not SameText(FLastPlanName, AName) then
    Exit;
  if Length(FLastPlan) <> Length(APlan) then
    Exit;
  for NodeAt := 0 to High(APlan) do
  begin
    if not SameText(FLastPlan[NodeAt].Name, APlan[NodeAt].Name) then
      Exit;
    if TaskCommandChanged(FLastPlan[NodeAt], APlan[NodeAt]) then
      Exit;
    if FLastPlan[NodeAt].TargetId <> APlan[NodeAt].TargetId then
      Exit;
    if FLastPlan[NodeAt].RequiresPty <> APlan[NodeAt].RequiresPty then
      Exit;
    if FLastPlan[NodeAt].AlwaysRun <> APlan[NodeAt].AlwaysRun then
      Exit;
    if FLastPlan[NodeAt].ContinueIndependent <>
      APlan[NodeAt].ContinueIndependent then
      Exit;
    if Length(FLastPlan[NodeAt].DependsOn) <>
      Length(APlan[NodeAt].DependsOn) then
      Exit;
    for DepAt := 0 to High(APlan[NodeAt].DependsOn) do
      if not SameText(FLastPlan[NodeAt].DependsOn[DepAt],
        APlan[NodeAt].DependsOn[DepAt]) then
        Exit;
    if Length(FLastPlan[NodeAt].Environment) <>
      Length(APlan[NodeAt].Environment) then
      Exit;
    for EnvAt := 0 to High(APlan[NodeAt].Environment) do
    begin
      if FLastPlan[NodeAt].Environment[EnvAt].Name <>
        APlan[NodeAt].Environment[EnvAt].Name then
        Exit;
      if FLastPlan[NodeAt].Environment[EnvAt].Value <>
        APlan[NodeAt].Environment[EnvAt].Value then
        Exit;
      if FLastPlan[NodeAt].Environment[EnvAt].Secret <>
        APlan[NodeAt].Environment[EnvAt].Secret then
        Exit;
    end;
    if Length(FLastPlan[NodeAt].Inputs) <>
      Length(APlan[NodeAt].Inputs) then
      Exit;
    for InputAt := 0 to High(APlan[NodeAt].Inputs) do
    begin
      if FLastPlan[NodeAt].Inputs[InputAt].Name <>
        APlan[NodeAt].Inputs[InputAt].Name then
        Exit;
      if FLastPlan[NodeAt].Inputs[InputAt].Prompt <>
        APlan[NodeAt].Inputs[InputAt].Prompt then
        Exit;
      if FLastPlan[NodeAt].Inputs[InputAt].DefaultValue <>
        APlan[NodeAt].Inputs[InputAt].DefaultValue then
        Exit;
      if FLastPlan[NodeAt].Inputs[InputAt].Required <>
        APlan[NodeAt].Inputs[InputAt].Required then
        Exit;
      if FLastPlan[NodeAt].Inputs[InputAt].Kind <>
        APlan[NodeAt].Inputs[InputAt].Kind then
        Exit;
      if Length(FLastPlan[NodeAt].Inputs[InputAt].Options) <>
        Length(APlan[NodeAt].Inputs[InputAt].Options) then
        Exit;
      for OptionAt := 0 to High(APlan[NodeAt].Inputs[InputAt].Options) do
        if FLastPlan[NodeAt].Inputs[InputAt].Options[OptionAt] <>
          APlan[NodeAt].Inputs[InputAt].Options[OptionAt] then
          Exit;
    end;
  end;
  Result := True;
end;

function TAppController.StartResolvedPlan(const AName: string;
  const Plan: TTyTaskArray; AShows: Boolean; out AError: string): Boolean;
var
  NodeAt: Integer;
  NodeTarget: string;
  TargetAt: Integer;
begin
  Result := False;
  for NodeAt := 0 to High(Plan) do
  begin
    NodeTarget := Plan[NodeAt].TargetId;
    if NodeTarget = '' then
      NodeTarget := LocalExecutionTargetId;
    TargetAt := FindExecutionTargetIndex(NodeTarget);
    if TargetAt < 0 then
    begin
      AError := 'The task ' + Plan[NodeAt].Name +
        ' names an unknown execution target: ' + Plan[NodeAt].TargetId +
        '.';
      FDialogs.ReportMessage(AError);
      Exit;
    end;
    if Plan[NodeAt].RequiresPty and not FTargets[TargetAt].SupportsPty then
    begin
      AError := 'The task ' + Plan[NodeAt].Name +
        ' requires a PTY but the execution target ' + NodeTarget +
        ' has no PTY provider.';
      FDialogs.ReportMessage(AError);
      Exit;
    end;
    if (Plan[NodeAt].ShellLine <> '') and not FTargets[TargetAt].SupportsShell then
    begin
      AError := 'The task ' + Plan[NodeAt].Name +
        ' requires a shell but the execution target ' + NodeTarget +
        ' has no shell profiles.';
      FDialogs.ReportMessage(AError);
      Exit;
    end;
  end;
  if not CollectPlanInputs(Plan, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not ConfirmPlanTrust(Plan, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  FPendingPlan := Plan;
  FPendingPlanAt := 0;
  FPendingPlanRun := nil;
  FPendingPlanName := AName;
  FPendingPlanParallel := PlanAllowsParallel(Plan);
  FPendingPlanShows := AShows;
  FPendingPlanStopped := False;
  FPendingPlanFailed := False;
  FPendingPlanFailName := '';
  FPendingPlanFailCode := 0;
  FPendingPlanFailReady := '';
  FPendingPlanSkipped := '';
  SetLength(FPlanStarted, 0);
  SetLength(FPlanRecordedAt, 0);
  FLastPlan := Plan;
  FLastPlanName := AName;
  ClearPendingRestart;
  Result := ContinueTaskPlan(AError);
end;

function TAppController.RunTask(const AName: string;
  out AError: string): Boolean;
begin
  Result := StartNamedPlan(AName, True, AError);
end;

function TAppController.StartNamedPlan(const AName: string; AShows: Boolean;
  out AError: string): Boolean;
var
  Plan: TTyTaskArray;
begin
  Result := False;
  if FindSuggestedIndex(AName) >= 0 then
  begin
    AError := 'TyFPCode keeps the task as a suggestion until accepted: ' +
      AName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if Length(FPendingPlan) > 0 then
  begin
    AError := AppMessageTaskPlanBusy + FPendingPlanName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  SyncCommandDeps;
  if not FTaskGraph.ResolveRunPlanWithCommands(AName,
    @FCommands.ResolveDeps, Plan, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if Length(Plan) = 0 then
  begin
    AError := TaskUnknownPrefix + AName;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Result := StartResolvedPlan(AName, Plan, AShows, AError);
end;

function TAppController.RunDefaultTaskInGroup(const AGroup: string;
  out AError: string): Boolean;
var
  DefaultTask: TTyTask;
  Plan: TTyTaskArray;
begin
  Result := False;
  if Length(FPendingPlan) > 0 then
  begin
    AError := AppMessageTaskPlanBusy + FPendingPlanName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  SyncCommandDeps;
  if not FTaskGraph.DefaultTaskInGroup(AGroup, DefaultTask, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not FTaskGraph.ResolveRunPlanWithCommands(DefaultTask.Name,
    @FCommands.ResolveDeps, Plan, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if Length(Plan) = 0 then
  begin
    AError := TaskUnknownPrefix + DefaultTask.Name;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Result := StartResolvedPlan(DefaultTask.Name, Plan, True, AError);
end;

function TAppController.RunExternalTool(const AName: string;
  out AError: string): Boolean;
var
  FoundAt: Integer;
  Index: Integer;
  Plan: TTyTaskArray;
begin
  Result := False;
  FoundAt := -1;
  for Index := 0 to High(FExternalTools) do
    if SameText(FExternalTools[Index].Name, AName) then
    begin
      FoundAt := Index;
      Break;
    end;
  if FoundAt < 0 then
  begin
    AError := ToolUnknownPrefix + AName;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if FExternalTools[FoundAt].Detached then
  begin
    AError := ToolDetachedDisclaimerText;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if Length(FPendingPlan) > 0 then
  begin
    AError := AppMessageTaskPlanBusy + FPendingPlanName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  SetLength(Plan, 1);
  Plan[0] := ToolAsTask(FExternalTools[FoundAt]);
  Result := StartResolvedPlan(AName, Plan, True, AError);
end;

procedure TAppController.AbandonTaskPlan;
begin
  ForgetCrashPlan(FPendingPlanName);
  SetLength(FPendingPlan, 0);
  FPendingPlanAt := 0;
  FPendingPlanRun := nil;
  FPendingPlanName := '';
  FPendingPlanParallel := False;
  FPendingPlanShows := False;
  FPendingPlanStopped := False;
  FPendingPlanFailed := False;
  FPendingPlanFailName := '';
  FPendingPlanFailCode := 0;
  FPendingPlanFailReady := '';
  FPendingPlanSkipped := '';
  SetLength(FPlanStarted, 0);
  SetLength(FPlanRecordedAt, 0);
end;

function TAppController.CrashLedgerPath: string;
begin
  Result := '';
  if FTaskStore.Path = '' then
    Exit;
  Result := TaskCrashLedgerPath(FTaskStore.Path);
end;

procedure TAppController.NoteCrashPlan(const APlanName: string;
  AProcessId: DWord);
var
  Ledger: TTyTaskCrashLedger;
begin
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    Ledger.NoteRunning(APlanName, AProcessId);
  finally
    Ledger.Free;
  end;
end;

procedure TAppController.ForgetCrashPlan(const APlanName: string);
var
  Ledger: TTyTaskCrashLedger;
begin
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    Ledger.NoteSettled(APlanName);
  finally
    Ledger.Free;
  end;
end;

function TAppController.ReportCrashedTaskRuns: Boolean;
var
  Entries: TTyTaskCrashEntries;
  Index: Integer;
  Ledger: TTyTaskCrashLedger;
  Live: string;
begin
  Result := False;
  Ledger := TTyTaskCrashLedger.Create(CrashLedgerPath);
  try
    if not Ledger.LoadUnclean(Entries) then
      Exit;
    Live := '';
    for Index := 0 to High(Entries) do
      if CheckProcessAlive(Entries[Index].ProcessId) then
      begin
        if Live <> '' then
          Live := Live + ', ';
        Live := Live + Entries[Index].Name + ' (pid ' +
          IntToStr(Entries[Index].ProcessId) + ')';
      end;
    Ledger.Clear;
    if Live = '' then
      Exit;
    FDialogs.ReportMessage(AppMessageTaskCrashFound + Live + '.');
    Result := True;
  finally
    Ledger.Free;
  end;
end;

function TAppController.LatchedFailureText: string;
begin
  Result := AppMessageTaskPlanFailed + FPendingPlanFailName +
    ' (exit ' + IntToStr(FPendingPlanFailCode) + ')';
  if FPendingPlanFailReady <> '' then
    Result := Result + ' (ready ' + FPendingPlanFailReady + ')';
  if FPendingPlanSkipped <> '' then
    Result := Result + '; skipped: ' + FPendingPlanSkipped;
end;

function TAppController.FailureCauseSuffix(
  const ANode: TTyTask; AReady: Boolean; const ANote: string): string;
begin
  Result := '';
  if ANode.Name = '' then
    Exit;
  if not AReady then
    Exit;
  if ANote = '' then
    Exit;
  Result := ' (ready ' + ANote + ')';
end;

function TAppController.FailureLatchForTest: string;
begin
  Result := FPendingPlanFailReady;
end;

procedure TAppController.ReportPlanRefusal(const AMessage: string);
begin
  FDialogs.ReportMessage(AMessage);
  if FPendingPlanFailed then
    FDialogs.ReportMessage(LatchedFailureText);
end;

procedure TAppController.ClearPendingRestart;
begin
  FPendingRestart := '';
end;

function TAppController.FindPendingPlanIndex(const AName: string): Integer;
var
  Index: Integer;
begin
  Result := -1;
  for Index := 0 to High(FPendingPlan) do
    if SameText(FPendingPlan[Index].Name, AName) then
    begin
      Result := Index;
      Exit;
    end;
end;

function TAppController.PendingPlanWillRun(const AName: string): Boolean;
var
  At: Integer;
begin
  At := FindPendingPlanIndex(AName);
  if At < 0 then
    Exit(False);
  if FPendingPlanParallel then
    Exit(not PlanNodeStarted(At));
  Result := At > FPendingPlanAt;
end;

function TAppController.PendingPlanDependsOn(AIndex: Integer;
  const AName: string): Boolean;
var
  DepAt: Integer;
  DepIndex: Integer;
begin
  Result := False;
  for DepIndex := 0 to High(FPendingPlan[AIndex].DependsOn) do
  begin
    if SameText(FPendingPlan[AIndex].DependsOn[DepIndex], AName) then
      Exit(True);
    DepAt := FindPendingPlanIndex(FPendingPlan[AIndex].DependsOn[DepIndex]);
    if (DepAt >= 0) and (DepAt <> AIndex) and
      PendingPlanDependsOn(DepAt, AName) then
      Exit(True);
  end;
end;

function TAppController.PlanNodeRunsAfterFailure(AIndex: Integer;
  const AFailName: string): Boolean;
begin
  if FPendingPlan[AIndex].AlwaysRun then
    Exit(True);
  if not FPendingPlan[AIndex].ContinueIndependent then
    Exit(False);
  Result := not PendingPlanDependsOn(AIndex, AFailName);
end;

function TAppController.PlanDependsOn(const Plan: TTyTaskArray;
  AIndex: Integer; const AName: string): Boolean;
var
  DepAt: Integer;
  DepIndex: Integer;
  Scan: Integer;
begin
  Result := False;
  for DepIndex := 0 to High(Plan[AIndex].DependsOn) do
  begin
    if SameText(Plan[AIndex].DependsOn[DepIndex], AName) then
      Exit(True);
    DepAt := -1;
    for Scan := 0 to High(Plan) do
      if SameText(Plan[Scan].Name, Plan[AIndex].DependsOn[DepIndex]) then
      begin
        DepAt := Scan;
        Break;
      end;
    if (DepAt >= 0) and (DepAt <> AIndex) and
      PlanDependsOn(Plan, DepAt, AName) then
      Exit(True);
  end;
end;

function TAppController.PlanAllowsParallel(
  const Plan: TTyTaskArray): Boolean;
var
  First: Integer;
  Second: Integer;
begin
  Result := False;
  if Length(Plan) < 3 then
    Exit;
  for First := 0 to High(Plan) do
  begin
    if Plan[First].Command <> '' then
      Exit;
    if Plan[First].AlwaysRun then
      Exit;
    if Plan[First].ContinueIndependent then
      Exit;
  end;
  for First := 0 to High(Plan) - 1 do
    for Second := First + 1 to High(Plan) do
      if not PlanDependsOn(Plan, First, Plan[Second].Name) and
        not PlanDependsOn(Plan, Second, Plan[First].Name) then
        Exit(True);
end;

function TAppController.PlanNodeStarted(AIndex: Integer): Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 0 to High(FPlanStarted) do
    if FPlanStarted[Index] = AIndex then
      Exit(True);
end;

function TAppController.PlanNodeRecorded(AIndex: Integer): Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 0 to High(FPlanRecordedAt) do
    if FPlanRecordedAt[Index] = AIndex then
      Exit(True);
end;

function TAppController.PlanNodeReady(AIndex: Integer): Boolean;
var
  DepAt: Integer;
  DepIndex: Integer;
begin
  Result := False;
  if PlanNodeStarted(AIndex) then
    Exit;
  for DepIndex := 0 to High(FPendingPlan[AIndex].DependsOn) do
  begin
    DepAt := FindPendingPlanIndex(
      FPendingPlan[AIndex].DependsOn[DepIndex]);
    if DepAt < 0 then
      Exit;
    if not PlanNodeRecorded(DepAt) then
      Exit;
  end;
  Result := True;
end;

function TAppController.ParallelLeavesSettled: Boolean;
var
  Index: Integer;
begin
  Result := True;
  for Index := 0 to High(FPlanStarted) do
    if not PlanNodeRecorded(FPlanStarted[Index]) then
      Exit(False);
end;

function TAppController.ParallelUnstartedNames: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(FPendingPlan) do
    if not PlanNodeStarted(Index) then
    begin
      if Result <> '' then
        Result := Result + ', ';
      Result := Result + FPendingPlan[Index].Name;
    end;
end;

procedure TAppController.RefreshParallelRunPointer;
var
  Index: Integer;
begin
  FPendingPlanRun := nil;
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running and
      (FindPendingPlanIndex(FTaskRuns[Index].Task.Name) >= 0) then
    begin
      FPendingPlanRun := FTaskRuns[Index];
      Exit;
    end;
end;

function TAppController.ContinueParallelPlan(
  out AError: string): Boolean;
var
  APreview: TTyTaskPreview;
  At: Integer;
  Node: TTyTask;
  ParentId: string;
  TaskRun: TTyTaskRun;
begin
  Result := True;
  AError := '';
  if FPendingPlanFailed then
    Exit;
  for At := 0 to High(FPendingPlan) do
  begin
    if not PlanNodeReady(At) then
      Continue;
    Node := FPendingPlan[At];
    if Node.Command <> '' then
    begin
      AError := AppMessageTaskPlanCouldNotStart + Node.Name;
      ReportPlanRefusal(AError);
      FHistory.RecordRun(Node.Name, PendingPlanNames, -1, ttoRefused,
        0, 0);
      AbandonTaskPlan;
      Exit(False);
    end;
    if not FTaskStore.TaskWithSecrets(Node.Name, Node) then
      Node := FPendingPlan[At];
    if not PreviewResolvedTask(Node, APreview, AError) then
    begin
      if At > 0 then
        AError := AppMessageTaskPlanCouldNotStart + Node.Name + ' - ' +
          AError;
      ReportPlanRefusal(AError);
      FHistory.RecordRun(Node.Name, PendingPlanNames, -1, ttoRefused,
        0, 0);
      AbandonTaskPlan;
      Exit(False);
    end;
    Node := APreview.Resolved;
    TaskRun := TTyTaskRun.Create(FProcesses, Node);
    if not TaskRun.Start(AError) then
    begin
      TaskRun.Free;
      if At > 0 then
        AError := AppMessageTaskPlanCouldNotStart + Node.Name + ' - ' +
          AError;
      ReportPlanRefusal(AError);
      FHistory.RecordRun(Node.Name, PendingPlanNames, -1, ttoRefused,
        0, 0);
      AbandonTaskPlan;
      Exit(False);
    end;
    SetLength(FTaskRuns, Length(FTaskRuns) + 1);
    FTaskRuns[High(FTaskRuns)] := TaskRun;
    SetLength(FTaskRouted, Length(FTaskRouted) + 1);
    FTaskRouted[High(FTaskRouted)] := 0;
    SetLength(FTaskChannels, Length(FTaskChannels) + 1);
    FTaskChannels[High(FTaskChannels)] := tocBuild;
    SetLength(FTaskRecorded, Length(FTaskRecorded) + 1);
    FTaskRecorded[High(FTaskRecorded)] := False;
    SetLength(FPlanStarted, Length(FPlanStarted) + 1);
    FPlanStarted[High(FPlanStarted)] := At;
    FOutputChannels.View(tocBuild).DiagnosticsEnabled := True;
    FPendingPlanRun := TaskRun;
    NoteCrashPlan(FPendingPlanName, TaskRun.OwnedProcessId);
  end;
end;

function TAppController.ExitedParallelRun: TTyTaskRun;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].ExitObserved and not FTaskRecorded[Index] and
      (FindPendingPlanIndex(FTaskRuns[Index].Task.Name) >= 0) then
      Exit(FTaskRuns[Index]);
end;

procedure TAppController.AdvanceParallelPlan;
var
  At: Integer;
  Dummy: string;
  Exited: TTyTaskRun;
  Index: Integer;
  Skipped: string;
begin
  Exited := ExitedParallelRun;
  if not Assigned(Exited) then
    Exit;
  FPendingPlanRun := Exited;
  if FPendingPlanStopped then
  begin
    RecordPlanNode(Exited, Exited.Task.Name, Exited.ExitCode,
      ttoCancelled);
    if ParallelLeavesSettled then
    begin
      if FPendingRestart <> '' then
      begin
        Dummy := FPendingRestart;
        AbandonTaskPlan;
        ClearPendingRestart;
        if not StartNamedPlan(Dummy, False, Skipped) then
          Exit;
        NoteOnSaveRun(Dummy);
        Exit;
      end;
      FDialogs.ReportMessage(AppMessageTaskPlanCancelled +
        FPendingPlanName + '.');
      AbandonTaskPlan;
      Exit;
    end;
    RefreshParallelRunPointer;
    Exit;
  end;
  if Exited.StopRequested then
  begin
    RecordPlanNode(Exited, Exited.Task.Name, Exited.ExitCode,
      ttoCancelled);
    if ParallelLeavesSettled then
      AbandonTaskPlan
    else
      RefreshParallelRunPointer;
    Exit;
  end;
  if Exited.ExitCode <> 0 then
  begin
    if FPendingPlanFailed then
    begin
      RecordPlanNode(Exited, Exited.Task.Name, Exited.ExitCode,
        ttoFailed);
      if ParallelLeavesSettled then
        AbandonTaskPlan
      else
        RefreshParallelRunPointer;
      Exit;
    end;
    FPendingPlanFailed := True;
    FPendingPlanFailName := Exited.Task.Name;
    FPendingPlanFailCode := Exited.ExitCode;
    if Exited.Readiness = rsDegraded then
      FPendingPlanFailReady := Exited.ReadinessNote;
    Skipped := ParallelUnstartedNames;
    FPendingPlanSkipped := Skipped;
    Dummy := AppMessageTaskPlanFailed + Exited.Task.Name +
      ' (exit ' + IntToStr(Exited.ExitCode) + ')' +
      FailureCauseSuffix(Exited.Task,
        Exited.Readiness = rsDegraded, Exited.ReadinessNote);
    if Skipped <> '' then
      Dummy := Dummy + '; skipped: ' + Skipped;
    FDialogs.ReportMessage(Dummy);
    RecordPlanNode(Exited, Exited.Task.Name, Exited.ExitCode,
      ttoFailed);
    for Index := 0 to High(FTaskRuns) do
      if FTaskRuns[Index].Running and
        (FindPendingPlanIndex(FTaskRuns[Index].Task.Name) >= 0) then
        FTaskRuns[Index].RequestStop;
    if ParallelLeavesSettled then
      AbandonTaskPlan
    else
      RefreshParallelRunPointer;
    Exit;
  end;
  RecordPlanNode(Exited, Exited.Task.Name, Exited.ExitCode,
    ttoCompleted);
  if FPendingPlanFailed then
  begin
    if ParallelLeavesSettled then
      AbandonTaskPlan
    else
      RefreshParallelRunPointer;
    Exit;
  end;
  At := FindPendingPlanIndex(Exited.Task.Name);
  if At = High(FPendingPlan) then
  begin
    if FPendingRestart <> '' then
    begin
      Dummy := FPendingRestart;
      AbandonTaskPlan;
      ClearPendingRestart;
      if not StartNamedPlan(Dummy, False, Skipped) then
        Exit;
      NoteOnSaveRun(Dummy);
      Exit;
    end;
    AbandonTaskPlan;
    Exit;
  end;
  ContinueParallelPlan(Dummy);
end;

function TAppController.ContinueTaskPlan(out AError: string): Boolean;
var
  APreview: TTyTaskPreview;
  Node: TTyTask;
  ParentId: string;
  TaskRun: TTyTaskRun;
begin
  Result := True;
  AError := '';
  if FPendingPlanParallel then
    Exit(ContinueParallelPlan(AError));
  while FPendingPlanAt <= High(FPendingPlan) do
  begin
    Node := FPendingPlan[FPendingPlanAt];
    if Node.Command <> '' then
    begin
      Inc(FTaskRunSequence);
      ParentId := 'taskrun-' + IntToStr(FTaskRunSequence);
      if not FCommands.Execute(Node.Command, ParentId, AError) then
      begin
        ReportPlanRefusal(AError);
        FHistory.RecordRun(Node.Name, PendingPlanNames, -1, ttoRefused,
          0, 0);
        AbandonTaskPlan;
        Exit(False);
      end;
      Inc(FPendingPlanAt);
      Continue;
    end;
    if not FTaskStore.TaskWithSecrets(Node.Name, Node) then
      Node := FPendingPlan[FPendingPlanAt];
    if not PreviewResolvedTask(Node, APreview, AError) then
    begin
      if FPendingPlanAt > 0 then
        AError := AppMessageTaskPlanCouldNotStart + Node.Name + ' - ' +
          AError;
      ReportPlanRefusal(AError);
      FHistory.RecordRun(Node.Name, PendingPlanNames, -1, ttoRefused,
        0, 0);
      AbandonTaskPlan;
      Exit(False);
    end;
    Node := APreview.Resolved;
    TaskRun := TTyTaskRun.Create(FProcesses, Node);
    if not TaskRun.Start(AError) then
    begin
      TaskRun.Free;
      if FPendingPlanAt > 0 then
        AError := AppMessageTaskPlanCouldNotStart + Node.Name + ' - ' +
          AError;
      ReportPlanRefusal(AError);
      FHistory.RecordRun(Node.Name, PendingPlanNames, -1, ttoRefused,
        0, 0);
      AbandonTaskPlan;
      Exit(False);
    end;
    SetLength(FTaskRuns, Length(FTaskRuns) + 1);
    FTaskRuns[High(FTaskRuns)] := TaskRun;
    SetLength(FTaskRouted, Length(FTaskRouted) + 1);
    FTaskRouted[High(FTaskRouted)] := 0;
    SetLength(FTaskChannels, Length(FTaskChannels) + 1);
    FTaskChannels[High(FTaskChannels)] := tocBuild;
    SetLength(FTaskRecorded, Length(FTaskRecorded) + 1);
    FTaskRecorded[High(FTaskRecorded)] := False;
    FOutputChannels.View(tocBuild).DiagnosticsEnabled := True;
    FPendingPlanRun := TaskRun;
    NoteCrashPlan(FPendingPlanName, TaskRun.OwnedProcessId);
    Exit;
  end;
  AbandonTaskPlan;
end;

procedure TAppController.AdvanceTaskPlan;
var
  CleanupAt: Integer;
  Dummy: string;
  Index: Integer;
  Skipped: string;
begin
  if Length(FPendingPlan) = 0 then
    Exit;
  if FPendingPlanParallel then
  begin
    while FPendingPlanParallel and Assigned(ExitedParallelRun) do
      AdvanceParallelPlan;
    Exit;
  end;
  if not Assigned(FPendingPlanRun) then
    Exit;
  if not FPendingPlanRun.ExitObserved then
    Exit;
  if FPendingPlanStopped then
  begin
    FDialogs.ReportMessage(AppMessageTaskPlanCancelled + FPendingPlanName +
      '.');
    RecordPlanNode(FPendingPlanRun, FPendingPlanRun.Task.Name,
      FPendingPlanRun.ExitCode, ttoCancelled);
    if FPendingRestart <> '' then
    begin
      Dummy := FPendingRestart;
      AbandonTaskPlan;
      ClearPendingRestart;
      if not StartNamedPlan(Dummy, False, Skipped) then
        Exit;
      NoteOnSaveRun(Dummy);
      Exit;
    end;
    AbandonTaskPlan;
    Exit;
  end;
  if FPendingPlanRun.ExitCode <> 0 then
  begin
    if FPendingPlanFailed then
    begin
      RecordPlanNode(FPendingPlanRun, FPendingPlanRun.Task.Name,
        FPendingPlanRun.ExitCode, ttoFailed);
      for Index := FPendingPlanAt + 1 to High(FPendingPlan) do
      begin
        if FPendingPlanSkipped <> '' then
          FPendingPlanSkipped := FPendingPlanSkipped + ', ';
        FPendingPlanSkipped := FPendingPlanSkipped +
          FPendingPlan[Index].Name;
      end;
      FDialogs.ReportMessage(LatchedFailureText);
      AbandonTaskPlan;
      Exit;
    end;
    CleanupAt := -1;
    for Index := FPendingPlanAt + 1 to High(FPendingPlan) do
      if PlanNodeRunsAfterFailure(Index, FPendingPlanRun.Task.Name) then
      begin
        CleanupAt := Index;
        Break;
      end;
    if CleanupAt >= 0 then
    begin
      FPendingPlanFailed := True;
      FPendingPlanFailName := FPendingPlanRun.Task.Name;
      FPendingPlanFailCode := FPendingPlanRun.ExitCode;
      if FPendingPlanRun.Readiness = rsDegraded then
        FPendingPlanFailReady := FPendingPlanRun.ReadinessNote;
      Skipped := '';
      for Index := FPendingPlanAt + 1 to CleanupAt - 1 do
      begin
        if Skipped <> '' then
          Skipped := Skipped + ', ';
        Skipped := Skipped + FPendingPlan[Index].Name;
      end;
      FPendingPlanSkipped := Skipped;
      RecordPlanNode(FPendingPlanRun, FPendingPlanRun.Task.Name,
        FPendingPlanRun.ExitCode, ttoFailed);
      FPendingPlanAt := CleanupAt;
      FPendingPlanRun := nil;
      ContinueTaskPlan(Dummy);
      Exit;
    end;
    Skipped := '';
    for Index := FPendingPlanAt + 1 to High(FPendingPlan) do
    begin
      if Skipped <> '' then
        Skipped := Skipped + ', ';
      Skipped := Skipped + FPendingPlan[Index].Name;
    end;
    Dummy := AppMessageTaskPlanFailed + FPendingPlanRun.Task.Name +
      ' (exit ' + IntToStr(FPendingPlanRun.ExitCode) + ')' +
      FailureCauseSuffix(FPendingPlanRun.Task,
        FPendingPlanRun.Readiness = rsDegraded,
        FPendingPlanRun.ReadinessNote);
    if Skipped <> '' then
      Dummy := Dummy + '; skipped: ' + Skipped;
    FDialogs.ReportMessage(Dummy);
    RecordPlanNode(FPendingPlanRun, FPendingPlanRun.Task.Name,
      FPendingPlanRun.ExitCode, ttoFailed);
    AbandonTaskPlan;
    Exit;
  end;
  RecordPlanNode(FPendingPlanRun, FPendingPlanRun.Task.Name,
    FPendingPlanRun.ExitCode, ttoCompleted);
  if FPendingRestart <> '' then
  begin
    Dummy := FPendingRestart;
    AbandonTaskPlan;
    ClearPendingRestart;
    if not StartNamedPlan(Dummy, False, Skipped) then
      Exit;
    NoteOnSaveRun(Dummy);
    Exit;
  end;
  Inc(FPendingPlanAt);
  FPendingPlanRun := nil;
  if FPendingPlanFailed then
  begin
    while (FPendingPlanAt <= High(FPendingPlan)) and
      not PlanNodeRunsAfterFailure(FPendingPlanAt, FPendingPlanFailName) do
    begin
      if FPendingPlanSkipped <> '' then
        FPendingPlanSkipped := FPendingPlanSkipped + ', ';
      FPendingPlanSkipped := FPendingPlanSkipped +
        FPendingPlan[FPendingPlanAt].Name;
      Inc(FPendingPlanAt);
    end;
    if FPendingPlanAt > High(FPendingPlan) then
    begin
      FDialogs.ReportMessage(LatchedFailureText);
      AbandonTaskPlan;
      Exit;
    end;
  end;
  ContinueTaskPlan(Dummy);
end;

procedure TAppController.MarkTaskRunRecorded(ARun: TTyTaskRun);
var
  Index: Integer;
begin
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index] = ARun then
    begin
      FTaskRecorded[Index] := True;
      Exit;
    end;
end;

function TAppController.PendingPlanNames: TTyTaskNameArray;
var
  Index: Integer;
begin
  SetLength(Result, Length(FPendingPlan));
  for Index := 0 to High(FPendingPlan) do
    Result[Index] := FPendingPlan[Index].Name;
end;

procedure TAppController.RecordPlanNode(ARun: TTyTaskRun;
  const ANodeName: string; AExitCode: Integer; AOutcome: TTyTaskOutcome);
var
  At: Integer;
begin
  if Assigned(ARun) then
    FHistory.RecordRun(ANodeName, PendingPlanNames, AExitCode, AOutcome,
      ARun.StartedAt, ARun.FinishedAt)
  else
    FHistory.RecordRun(ANodeName, PendingPlanNames, AExitCode, AOutcome,
      0, 0);
  MarkTaskRunRecorded(ARun);
  At := FindPendingPlanIndex(ANodeName);
  if At >= 0 then
  begin
    SetLength(FPlanRecordedAt, Length(FPlanRecordedAt) + 1);
    FPlanRecordedAt[High(FPlanRecordedAt)] := At;
  end;
end;

procedure TAppController.RecordCompletedTaskRuns;
var
  Index: Integer;
  Outcome: TTyTaskOutcome;
begin
  for Index := 0 to High(FTaskRuns) do
  begin
    if not FTaskRuns[Index].ExitObserved or FTaskRecorded[Index] then
      Continue;
    if FTaskRuns[Index].StopRequested then
      Outcome := ttoCancelled
    else if FTaskRuns[Index].ExitCode = 0 then
      Outcome := ttoCompleted
    else
      Outcome := ttoFailed;
    FHistory.RecordRun(FTaskRuns[Index].Task.Name,
      [FTaskRuns[Index].Task.Name], FTaskRuns[Index].ExitCode, Outcome,
      FTaskRuns[Index].StartedAt, FTaskRuns[Index].FinishedAt);
    FTaskRecorded[Index] := True;
  end;
end;

function TAppController.GetHistoryCount: Integer;
begin
  Result := FHistory.Count;
end;

function TAppController.GetHistoryEntry(AIndex: Integer): TTyTaskHistoryEntry;
begin
  Result := FHistory.Entries[AIndex];
end;

function TAppController.GetBuildHooks: TTyBuildHooks;
begin
  Result := FTaskStore.BuildHooks;
end;

function TAppController.GetLaunchHooks: TTyLaunchHooks;
begin
  Result := FTaskStore.LaunchHooks;
end;

function TAppController.GetDeployHooks: TTyDeployHooks;
begin
  Result := FTaskStore.DeployHooks;
end;

function TAppController.GetDeployRunning: Boolean;
begin
  Result := FHookPhase in [bhpPreDeploy, bhpPostDeploy];
end;

function TAppController.LastArtifact(const AProjectPath: string;
  out AArtifact: TTyArtifact): Boolean;
var
  Built: string;
  Outputs: array of string;
begin
  AArtifact := Default(TTyArtifact);
  Result := False;
  Built := RecordedArtifact(AProjectPath);
  if (Built = '') or not FileExists(Built) then
    Exit;
  Outputs := [Built];
  AArtifact := NewArtifact(ExtractFileName(Built), akExecutable,
    AProjectPath, '', '', Built, Outputs);
  Result := True;
end;

function TAppController.StartupArtifact(out AArtifact: TTyArtifact;
  out AReason: string): Boolean;
var
  ProjectPath: string;
begin
  AReason := '';
  ProjectPath := RunTargetPath;
  if ProjectPath = '' then
  begin
    AArtifact := Default(TTyArtifact);
    AReason := AppMessageDeployNoProject;
    Exit(False);
  end;
  Result := LastArtifact(ProjectPath, AArtifact);
  if not Result then
    AReason := AppMessageDeployNoBuild;
end;

function TAppController.CheckDeployDestination(const AArtifact: TTyArtifact;
  const ADestination: string; out AResolved, AReason: string): Boolean;
var
  Absolute: Boolean;
  Deployed, Primary, SourceDirectory: string;
begin
  Result := False;
  AReason := '';
  Absolute := (ADestination <> '') and
    ((ExtractFileDrive(ADestination) <> '') or
    (ADestination[1] in ['/', '\']));
  if Absolute or (AArtifact.ProjectPath = '') then
    AResolved := ExpandFileName(ADestination)
  else
    AResolved := ExpandFileName(ExtractFilePath(
      ExpandFileName(AArtifact.ProjectPath)) + ADestination);
  AResolved := ExcludeTrailingPathDelimiter(AResolved);
  Primary := ExcludeTrailingPathDelimiter(AArtifact.PrimaryOutput);
  if Primary = '' then
    Exit(True);
  Deployed := IncludeTrailingPathDelimiter(AResolved) +
    ExtractFileName(Primary);
  SourceDirectory := IncludeTrailingPathDelimiter(ExpandFileName(Primary));
  if SameProjectPath(Deployed, Primary) or
    (DirectoryExists(Primary) and not FileExists(Primary) and
    (Pos(LowerCase(SourceDirectory),
    LowerCase(IncludeTrailingPathDelimiter(AResolved))) = 1)) then
  begin
    AReason := AppMessageDeployOverwritesBuild + AArtifact.PrimaryOutput;
    Exit;
  end;
  Result := True;
end;

procedure TAppController.RecordArtifactForTest(const AProjectPath,
  AArtifact: string);
begin
  RecordArtifact(AProjectPath, AArtifact);
end;

function TAppController.GetDebugHooks: TTyDebugHooks;
begin
  Result := FTaskStore.DebugHooks;
end;

function TAppController.LastTaskResultFor(const AName: string;
  out AEntry: TTyTaskHistoryEntry): Boolean;
begin
  Result := FHistory.LastResultFor(AName, AEntry);
end;

function TAppController.RerunTask(const AName: string;
  out AError: string): Boolean;
var
  Entry: TTyTaskHistoryEntry;
  Fresh: TTyTaskArray;
begin
  Result := False;
  if Length(FPendingPlan) > 0 then
  begin
    AError := AppMessageTaskPlanBusy + FPendingPlanName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not FHistory.LastResultFor(AName, Entry) then
  begin
    AError := AppMessageTaskNoRecordedRun + AName;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  SyncCommandDeps;
  if not FTaskGraph.ResolveRunPlanWithCommands(AName,
    @FCommands.ResolveDeps, Fresh, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not FrozenPlanMatches(AName, Fresh) then
  begin
    AError := AppMessageTaskRerunDrifted + AName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Result := StartResolvedPlan(AName, FLastPlan, True, AError);
end;

function TAppController.RunDegradedTaskForTest(const AName: string;
  const AReason: string; out AError: string): Boolean;
var
  Plan: TTyTaskArray;
begin
  Result := False;
  if Length(FPendingPlan) > 0 then
  begin
    AError := AppMessageTaskPlanBusy + FPendingPlanName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  SyncCommandDeps;
  if not FTaskGraph.ResolveRunPlanWithCommands(AName,
    @FCommands.ResolveDeps, Plan, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if Length(Plan) = 0 then
  begin
    AError := TaskUnknownPrefix + AName;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  FPendingPlan := Plan;
  FPendingPlanAt := 0;
  FPendingPlanRun := nil;
  FPendingPlanName := AName;
  FPendingPlanParallel := False;
  FPendingPlanStopped := False;
  FPendingPlanFailed := True;
  FPendingPlanFailName := Plan[High(Plan)].Name;
  FPendingPlanFailCode := 0;
  FPendingPlanFailReady := AReason;
  FPendingPlanSkipped := '';
  SetLength(FPlanStarted, 0);
  SetLength(FPlanRecordedAt, 0);
  FLastPlan := Plan;
  FLastPlanName := AName;
  ClearPendingRestart;
  AError := '';
  if AReason = '' then
  begin
    AError := AppMessageTaskRunDeclined + AName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  ReportPlanRefusal(AppMessageTaskPlanFailed + FPendingPlanFailName +
    ' (exit ' + IntToStr(FPendingPlanFailCode) + ')' +
    ' (ready ' + AReason + ')');
  Result := True;
end;

function TAppController.AutoRunTask(const AName: string;
  out AError: string): Boolean;
var
  Task: TTyTask;
begin
  Result := False;
  if Length(FPendingPlan) > 0 then
  begin
    AError := AppMessageTaskPlanBusy + FPendingPlanName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not TryFindTask(AName, Task) then
  begin
    AError := TaskUnknownPrefix + AName;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not CanAutoRun(Task) then
  begin
    AError := AppMessageTaskAutoRunRefused + AName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Result := StartNamedPlan(AName, False, AError);
end;

function TAppController.RunOnSaveTasks(out AError: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if Length(FPendingPlan) > 0 then
  begin
    if TryRestartRunningPlan(AError) then
    begin
      Result := True;
      AError := '';
      Exit;
    end;
    AError := AppMessageTaskPlanBusy + FPendingPlanName + '.';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Result := True;
  AError := '';
  for Index := 0 to FTaskGraph.Count - 1 do
    if FTaskGraph[Index].OnSave then
    begin
      if FTaskGraph[Index].OnSaveBehavior.MaxParallel > 1 then
      begin
        AError := AppMessageTaskParallelUnsupported +
          FTaskGraph[Index].Name + '.';
        FDialogs.ReportMessage(AError);
        Exit(False);
      end;
      if OnSaveDebounced(FTaskGraph[Index]) then
        Continue;
      if not StartNamedPlan(FTaskGraph[Index].Name, False, AError) then
        Exit(False);
      NoteOnSaveRun(FTaskGraph[Index].Name);
    end;
end;

function TAppController.CanAutoRun(const ATask: TTyTask): Boolean;
begin
  Result := ATask.AutoRun;
end;

function TAppController.IsTaskTrusted(const ATask: TTyTask): Boolean;
var
  Remembered: Integer;
begin
  if ATask.Origin = ttoUser then
    Exit(True);
  if ATask.AutoRun then
    Exit(True);
  for Remembered := 0 to High(FTrustedTasks) do
    if SameText(FTrustedTasks[Remembered], ATask.Name) then
      Exit(True);
  Result := False;
end;

function TAppController.TryRestartRunningPlan(out AError: string): Boolean;
var
  Index: Integer;
  Running: TTyTask;
begin
  Result := False;
  if not TryFindTask(FPendingPlanName, Running) then
    Exit;
  if not Running.OnSave then
    Exit;
  if Running.OnSaveBehavior.Reentry = torQueue then
  begin
    if not QueuePendingRestart(FPendingPlanName) then
      Exit;
    AError := '';
    Result := True;
    Exit;
  end;
  if Running.OnSaveBehavior.Reentry <> torRestart then
    Exit;
  if not Running.OnSaveBehavior.CancelRunning then
    Exit;
  if not QueuePendingRestart(FPendingPlanName) then
    Exit;
  RequestPendingPlanStop;
  AError := '';
  Result := True;
end;

function TAppController.RequestPendingPlanStop: Boolean;
var
  Index: Integer;
  Needed: Boolean;
begin
  Result := False;
  if Length(FPendingPlan) = 0 then
    Exit;
  Needed := False;
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running then
    begin
      FTaskRuns[Index].RequestStop;
      Needed := True;
    end;
  if Needed then
    FPendingPlanStopped := True;
  Result := Needed;
end;

procedure TAppController.StartPendingRestart(const AName: string);
begin
  QueuePendingRestart(AName);
end;

function TAppController.QueuePendingRestart(const AName: string): Boolean;
begin
  FPendingRestart := AName;
  Result := True;
end;

function TAppController.OnSaveDebounced(const ATask: TTyTask): Boolean;
var
  At: Integer;
begin
  Result := False;
  if ATask.OnSaveBehavior.DebounceMs = 0 then
    Exit;
  for At := 0 to High(FOnSaveStamps) do
    if SameText(FOnSaveStamps[At].Name, ATask.Name) then
      Exit(GetTickCount64 - FOnSaveStamps[At].Tick <
        ATask.OnSaveBehavior.DebounceMs);
end;

procedure TAppController.NoteOnSaveRun(const AName: string);
var
  At: Integer;
begin
  for At := 0 to High(FOnSaveStamps) do
    if SameText(FOnSaveStamps[At].Name, AName) then
    begin
      FOnSaveStamps[At].Tick := GetTickCount64;
      Exit;
    end;
  At := Length(FOnSaveStamps);
  SetLength(FOnSaveStamps, At + 1);
  FOnSaveStamps[At].Name := AName;
  FOnSaveStamps[At].Tick := GetTickCount64;
end;

function TAppController.OnSaveOverdue(const ATask: TTyTask): Boolean;
var
  At: Integer;
begin
  Result := False;
  if not ATask.OnSave then
    Exit;
  if ATask.OnSaveBehavior.MaxDurationMs = 0 then
    Exit;
  for At := 0 to High(FOnSaveStamps) do
    if SameText(FOnSaveStamps[At].Name, ATask.Name) then
      Exit(GetTickCount64 - FOnSaveStamps[At].Tick >=
        ATask.OnSaveBehavior.MaxDurationMs);
end;

procedure TAppController.StopOverdueOnSavePlan;
var
  Running: TTyTask;
begin
  if Length(FPendingPlan) = 0 then
    Exit;
  if not Assigned(FPendingPlanRun) then
    Exit;
  if not FPendingPlanRun.Running then
    Exit;
  if not TryFindTask(FPendingPlanName, Running) then
    Exit;
  if not OnSaveOverdue(Running) then
    Exit;
  RequestPendingPlanStop;
end;

function TAppController.CanRunOnOpen(const ATask: TTyTask): Boolean;
begin
  Result := False;
end;

function TAppController.CanRunOnSave(const ATask: TTyTask): Boolean;
begin
  Result := False;
end;

function TAppController.VariableContext: TTyVariableContext;
var
  Toolchain: TFpcToolchain;
begin
  Result := Default(TTyVariableContext);
  if FTaskWorkspaceRoot <> '' then
    Result.WorkspaceFolder := FTaskWorkspaceRoot
  else if FTaskStore.Path <> '' then
    Result.WorkspaceFolder := ExtractFileDir(
      ExcludeTrailingPathDelimiter(ExtractFileDir(FTaskStore.Path)));
  if Assigned(FStore.Active) then
    Result.ActiveFile := FStore.Active.Path;
  Result.InputValues := FInputValues;
  Result.Configuration := FActiveConfiguration;
  if FActiveTarget.HasDetails then
    Result.TargetText := FActiveTarget.TargetCpu + '-' +
      FActiveTarget.TargetOs
  else
    Result.TargetText := '';
  Result.BuildArtifact := FArtifactPath;
  if Assigned(FEditorView) then
    Result.SelectionText := string(UTF8Encode(FEditorView.SelectedText))
  else
    Result.SelectionText := '';
  Toolchain := FToolchains.Locate;
  if Toolchain.IsValid then
    Result.ToolchainFPC := Toolchain.Executable
  else
    Result.ToolchainFPC := '';
end;

function TAppController.CollectPlanInputs(const APlan: TTyTaskArray;
  out AError: string): Boolean;
var
  Answer: string;
  BreakAt: Integer;
  Declared: TTyTaskInput;
  InputAt: Integer;
  Known: Integer;
  LastValue: string;
  Member: string;
  NodeAt: Integer;
  OptionAt: Integer;
  Prompted: TTyTaskNameArray;
  Remembered: Integer;
  Rest: string;
begin
  Result := False;
  for NodeAt := 0 to High(APlan) do
    for InputAt := 0 to High(APlan[NodeAt].Inputs) do
    begin
      Declared := APlan[NodeAt].Inputs[InputAt];
      Known := -1;
      for Remembered := 0 to High(Prompted) do
        if SameText(Prompted[Remembered], Declared.Name) then
        begin
          Known := Remembered;
          Break;
        end;
      if Known >= 0 then
        Continue;
      SetLength(Prompted, Length(Prompted) + 1);
      Prompted[High(Prompted)] := Declared.Name;
      Remembered := -1;
      for Known := 0 to High(FInputValues) do
        if SameText(FInputValues[Known].Name, Declared.Name) then
        begin
          Remembered := Known;
          Break;
        end;
      if Remembered >= 0 then
        Continue;
      LastValue := Declared.DefaultValue;
      if not FDialogs.AskTaskInput(Declared, LastValue, Answer) then
      begin
        AError := AppMessageTaskInputCancelled + Declared.Name;
        Exit;
      end;
      if Declared.Required and (Answer = '') then
      begin
        AError := AppMessageTaskInputInvalid + Declared.Name + ' ()';
        Exit;
      end;
      if Declared.Kind = tikSingleChoice then
      begin
        Known := -1;
        for OptionAt := 0 to High(Declared.Options) do
          if SameText(Declared.Options[OptionAt], Answer) then
          begin
            Known := OptionAt;
            Break;
          end;
        if Known < 0 then
        begin
          AError := AppMessageTaskInputInvalid + Declared.Name + ' (' +
            Answer + ')';
          Exit;
        end;
      end;
      if (Declared.Kind = tikMultipleChoice) and (Answer <> '') then
      begin
        Rest := Answer + ',';
        while Rest <> '' do
        begin
          BreakAt := Pos(',', Rest);
          Member := Copy(Rest, 1, BreakAt - 1);
          Delete(Rest, 1, BreakAt);
          Known := -1;
          for OptionAt := 0 to High(Declared.Options) do
            if SameText(Declared.Options[OptionAt], Member) then
            begin
              Known := OptionAt;
              Break;
            end;
          if Known < 0 then
          begin
            AError := AppMessageTaskInputInvalid + Declared.Name + ' (' +
              Answer + ')';
            Exit;
          end;
        end;
      end;
      SetLength(FInputValues, Length(FInputValues) + 1);
      FInputValues[High(FInputValues)].Name := Declared.Name;
      FInputValues[High(FInputValues)].Value := Answer;
      FInputValues[High(FInputValues)].Sensitive :=
        Declared.Kind = tikPassword;
    end;
  AError := '';
  Result := True;
end;

function TAppController.ConfirmPlanTrust(const APlan: TTyTaskArray;
  out AError: string): Boolean;
var
  Allowed: Boolean;
  Known: Integer;
  Remembered: Integer;
  NodeAt: Integer;
  Subject: TTyTask;
  TargetText: string;
begin
  Result := False;
  for NodeAt := 0 to High(APlan) do
  begin
    Subject := APlan[NodeAt];
    if Subject.Origin = ttoUser then
      Continue;
    Known := -1;
    for Remembered := 0 to High(FTrustedTasks) do
      if SameText(FTrustedTasks[Remembered], Subject.Name) then
      begin
        Known := Remembered;
        Break;
      end;
    if Known >= 0 then
      Continue;
    if VariableContext.TargetText <> '' then
      TargetText := VariableContext.TargetText
    else
      TargetText := 'local';
    if not FDialogs.AskTaskTrust(Subject, TargetText, Allowed) then
    begin
      AError := AppMessageTaskInputCancelled + Subject.Name;
      Exit;
    end;
    if not Allowed then
    begin
      AError := AppMessageTaskRunDeclined + Subject.Name + '.';
      Exit;
    end;
    SetLength(FTrustedTasks, Length(FTrustedTasks) + 1);
    FTrustedTasks[High(FTrustedTasks)] := Subject.Name;
  end;
  AError := '';
  Result := True;
end;

procedure TAppController.CollectProvenancePairs(
  const AResolved: TTyResolvedValue; var AProvenance: string);
var
  Index: Integer;
begin
  for Index := 0 to High(AResolved.ProvenanceTrail) do
  begin
    if AProvenance <> '' then
      AProvenance := AProvenance + ', ';
    AProvenance := AProvenance + AResolved.ProvenanceTrail[Index];
  end;
end;

function TAppController.PreviewResolvedTask(const ATask: TTyTask;
  out APreview: TTyTaskPreview; out AError: string): Boolean;
var
  Context: TTyVariableContext;
  Expanded: TTyTask;
  Hidden: string;
  Index: Integer;
  Provenance: string;
  Resolved: TTyResolvedValue;
  SecretEntry: TTyTaskEnvironment;
begin
  Result := False;
  Context := VariableContext;
  Expanded := TargetMergedTask(ATask);
  Provenance := '';
  if not ResolveTaskText(ATask.Executable, Context, Resolved, AError) then
    Exit;
  Expanded.Executable := TargetMappedLaunchPath(ATask, Resolved.Value);
  APreview.Executable := Resolved.PreviewText;
  CollectProvenancePairs(Resolved, Provenance);
  if not ResolveTaskText(ATask.WorkingDirectory, Context, Resolved,
    AError) then
    Exit;
  if Resolved.Value = '' then
    Resolved.Value := TargetDefaultDirectory(ATask);
  Expanded.WorkingDirectory := TargetMappedLaunchPath(ATask, Resolved.Value);
  APreview.WorkingDirectory := Resolved.Value;
  CollectProvenancePairs(Resolved, Provenance);
  SetLength(APreview.Arguments, Length(ATask.Arguments));
  for Index := 0 to High(ATask.Arguments) do
  begin
    if not ResolveTaskText(ATask.Arguments[Index], Context, Resolved,
      AError) then
      Exit;
    Expanded.Arguments[Index] := TargetMappedLaunchPath(ATask, Resolved.Value);
    APreview.Arguments[Index] := Resolved.PreviewText;
    CollectProvenancePairs(Resolved, Provenance);
  end;
  Hidden := '';
  for Index := 0 to High(Expanded.Environment) do
  begin
    SecretEntry := Expanded.Environment[Index];
    if SecretEntry.Secret then
    begin
      if not ResolveSecretText(SecretEntry.Name, SecretEntry.Value,
        Resolved, AError) then
        Exit;
      Expanded.Environment[Index].Value := Resolved.Value;
      if Hidden <> '' then
        Hidden := Hidden + ', ';
      Hidden := Hidden + SecretEntry.Name;
    end
    else if not ResolveTaskText(SecretEntry.Value, Context, Resolved,
      AError) then
      Exit
    else
      Expanded.Environment[Index].Value := Resolved.Value;
    if not SecretEntry.Secret then
      CollectProvenancePairs(Resolved, Provenance);
  end;
  for Index := 0 to High(Context.InputValues) do
    if Context.InputValues[Index].Sensitive then
    begin
      if Hidden <> '' then
        Hidden := Hidden + ', ';
      Hidden := Hidden + Context.InputValues[Index].Name;
    end;
  APreview.TaskName := ATask.Name;
  APreview.ArgumentsText := '';
  for Index := 0 to High(APreview.Arguments) do
  begin
    if Index > 0 then
      APreview.ArgumentsText := APreview.ArgumentsText + ' ';
    APreview.ArgumentsText := APreview.ArgumentsText +
      APreview.Arguments[Index];
  end;
  APreview.HiddenSecrets := Hidden;
  APreview.Provenance := Provenance;
  APreview.Resolved := Expanded;
  AError := '';
  Result := True;
end;

function TAppController.PreviewTaskPlan(const AName: string;
  out APreview: TTyTaskPreview; out AError: string): Boolean;
var
  Plan: TTyTaskArray;
  Resolved: TTyTask;
begin
  Result := False;
  SyncCommandDeps;
  if not FTaskGraph.ResolveRunPlanWithCommands(AName,
    @FCommands.ResolveDeps, Plan, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if Length(Plan) = 0 then
  begin
    AError := TaskUnknownPrefix + AName;
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not FTaskStore.TaskWithSecrets(AName, Resolved) then
    Resolved := Plan[High(Plan)];
  if not CollectPlanInputs(Plan, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not PreviewResolvedTask(Resolved, APreview, AError) then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Result := True;
end;

procedure TAppController.PollTaskRuns;
var
  Index: Integer;
begin
  for Index := 0 to High(FTaskRuns) do
    FTaskRuns[Index].Poll;
  RouteTaskDiagnostics;
  StopOverdueOnSavePlan;
  AdvanceTaskPlan;
  RecordCompletedTaskRuns;
  CheckBuildHook;
  CheckLaunchHook;
  CheckDeployHook;
end;

procedure TAppController.RouteTaskDiagnostics;
var
  Fresh: TTyTaskDiagnosticArray;
  Index, Routed: Integer;
begin
  for Index := 0 to High(FTaskRuns) do
  begin
    Fresh := FTaskRuns[Index].Diagnostics;
    Routed := FTaskRouted[Index];
    while Routed < Length(Fresh) do
    begin
      if (Routed = 0) and FirstLineTakesTheView(Index) then
        WriteCommandLine(FTaskChannels[Index], Fresh[Routed].RawLine)
      else
        WriteQuietLine(FTaskChannels[Index], Fresh[Routed].RawLine);
      SetLength(FTaskDiagnostics, Length(FTaskDiagnostics) + 1);
      FTaskDiagnostics[High(FTaskDiagnostics)] := Fresh[Routed];
      Inc(Routed);
    end;
    FTaskRouted[Index] := Routed;
  end;
end;

function TAppController.FirstLineTakesTheView(AIndex: Integer): Boolean;
begin
  Result := FPendingPlanShows and
    (FindPendingPlanIndex(FTaskRuns[AIndex].Task.Name) >= 0);
  if Result then
    FPendingPlanShows := False;
end;

procedure TAppController.PollTerminals;
var
  Index: Integer;
begin
  for Index := 0 to High(FTerminals) do
    FTerminals[Index].Poll;
end;

procedure TAppController.SetRepositoryStatus(const ABranch: string;
  AAhead, ABehind: Integer);
begin
  FRepositoryBranch := ABranch;
  FRepositoryAhead := AAhead;
  FRepositoryBehind := ABehind;
end;

procedure TAppController.NoteRepositorySnapshot(
  const ASnapshot: TTyRepositorySnapshot);
begin
  if not Assigned(ASnapshot) then
    Exit;
  FRepositoryBranch := string(ASnapshot.Branch);
  FRepositoryAhead := ASnapshot.Ahead;
  FRepositoryBehind := ASnapshot.Behind;
end;

function TAppController.CommitStaged(
  const ASnapshot: TTyRepositorySnapshot; const AMessage: UnicodeString;
  out AError: string): Boolean;
var
  Provider: TTyGitProvider;
begin
  Result := False;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Provider := TTyGitProvider.Create(ASnapshot.Root,
    ASnapshot.GitExecutable, FStore);
  try
    Result := Provider.Commit(ASnapshot, AMessage, AError);
    if not Result then
      FDialogs.ReportMessage(AError);
  finally
    Provider.Free;
  end;
end;

function TAppController.StagePath(const ASnapshot: TTyRepositorySnapshot;
  const APath: UTF8String; out AError: string): Boolean;
var
  Provider: TTyGitProvider;
begin
  Result := False;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Provider := TTyGitProvider.Create(ASnapshot.Root,
    ASnapshot.GitExecutable, FStore);
  try
    Result := Provider.Stage(ASnapshot, StageFileSelection(APath), AError);
    if not Result then
      FDialogs.ReportMessage(AError);
  finally
    Provider.Free;
  end;
end;

function TAppController.UnstagePath(const ASnapshot: TTyRepositorySnapshot;
  const APath: UTF8String; out AError: string): Boolean;
var
  Provider: TTyGitProvider;
begin
  Result := False;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Provider := TTyGitProvider.Create(ASnapshot.Root,
    ASnapshot.GitExecutable, FStore);
  try
    Result := Provider.Unstage(ASnapshot, StageFileSelection(APath), AError);
    if not Result then
      FDialogs.ReportMessage(AError);
  finally
    Provider.Free;
  end;
end;

function TAppController.PullRepository(
  const ASnapshot: TTyRepositorySnapshot; out AError: string): Boolean;
var
  Provider: TTyGitProvider;
begin
  Result := False;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Provider := TTyGitProvider.Create(ASnapshot.Root,
    ASnapshot.GitExecutable, FStore);
  try
    Result := Provider.Pull(ASnapshot, AError);
    if not Result then
      FDialogs.ReportMessage(AError);
  finally
    Provider.Free;
  end;
end;

function TAppController.ResyncOpenDocuments(AProvider: TTyGitProvider;
  out AError: string): Boolean;
begin
  if not Assigned(AProvider) then
  begin
    AError := 'no repository provider was supplied';
    FDialogs.ReportMessage(AError);
    Exit(False);
  end;
  Result := AProvider.SyncOpenDocuments(AError);
  if not Result then
    FDialogs.ReportMessage(AError);
end;

function TAppController.EvaluatePackageHealth: TTyPackageHealthFindings;
begin
  Result := FHealth.Evaluate(FGraph, ActiveBuildContext);
  FHealthFindings := Result;
end;

procedure TAppController.AddDeployProvider(
  const AProvider: IDeployProvider);
begin
  SetLength(FDeployProviders, Length(FDeployProviders) + 1);
  FDeployProviders[High(FDeployProviders)] := AProvider;
end;

procedure TAppController.SetDeployTarget(const ATarget: TTyDeployTarget);
begin
  FDeployTarget := ATarget;
  if FDeployTarget.Environment = '' then
    FDeployTarget.Environment := 'local';
end;

function TAppController.DeployArtifact(const AArtifact: TTyArtifact;
  out AOperation: TTyDeployOperation; out AError: string): Boolean;
var
  Hooks: TTyDeployHooks;
  HookRun: TTyTaskRun;
begin
  Result := False;
  AOperation := Default(TTyDeployOperation);
  if FHookPhase <> bhpNone then
  begin
    AError := AppMessageDeployWhileBusy;
    NoteDeployProblem(AError);
    Exit;
  end;
  FLastDeploySucceeded := False;
  FLastDeployError := '';
  Hooks := FTaskStore.DeployHooks;
  if Hooks.PreDeployTask <> '' then
  begin
    if not StartHookRun(Hooks.PreDeployTask, AppMessageDeployHookUnknown,
      HookRun, False) then
    begin
      AError := FHookStartReason;
      NoteDeployProblem(AError);
      Exit;
    end;
    WriteCommandLine(tocBuild, 'Pre-deploy hook: ' + Hooks.PreDeployTask);
    FPendingDeployArtifact := AArtifact;
    FPendingDeployTarget := FDeployTarget;
    FPendingPostDeploy := Hooks.PostDeployTask;
    FHookPhase := bhpPreDeploy;
    FHookRun := HookRun;
    Result := True;
    Exit;
  end;
  if not RunDeployPipeline(AArtifact, FDeployTarget, AOperation, AError) then
  begin
    NoteDeployProblem(AError);
    Exit;
  end;
  FLastDeployOperation := AOperation;
  FLastDeploySucceeded := False;
  FPendingDeployArtifact := Default(TTyArtifact);
  FPendingDeployTarget := Default(TTyDeployTarget);
  FPendingPostDeploy := Hooks.PostDeployTask;
  if FPendingPostDeploy <> '' then
  begin
    AError := '';
    Result := True;
    StartPostDeployHook;
    Exit;
  end;
  FLastDeploySucceeded := True;
  AError := '';
  Result := True;
end;

function TAppController.RunDeployPipeline(const AArtifact: TTyArtifact;
  const ATarget: TTyDeployTarget; out AOperation: TTyDeployOperation;
  out AError: string): Boolean;
var
  Index: Integer;
  Provider: IDeployProvider;
begin
  Result := False;
  AOperation := Default(TTyDeployOperation);
  Provider := nil;
  for Index := 0 to High(FDeployProviders) do
    if Assigned(FDeployProviders[Index]) and
      FDeployProviders[Index].CanDeploy(AArtifact, ATarget) then
    begin
      Provider := FDeployProviders[Index];
      Break;
    end;
  if Provider = nil then
  begin
    AError := DeployNotRunnablePrefix + AArtifact.Id;
    Exit;
  end;
  if not Provider.Deploy(AArtifact, ATarget, AOperation, AError) then
    Exit;
  AOperation.ProviderName := Provider.ProviderName;
  AError := '';
  Result := True;
end;

function TAppController.RunPendingDeployPipeline(
  out AError: string): Boolean;
var
  Operation: TTyDeployOperation;
begin
  Result := RunDeployPipeline(FPendingDeployArtifact, FPendingDeployTarget,
    Operation, AError);
  if not Result then
  begin
    FLastDeploySucceeded := False;
    Exit;
  end;
  FLastDeployOperation := Operation;
  FLastDeploySucceeded := True;
  FLastDeployError := '';
end;

function TAppController.BeginMerge(
  const ASnapshot: TTyRepositorySnapshot;
  const APath, ABase, AOurs, ATheirs: UTF8String;
  out AError: string): Boolean;
var
  Provider: TTyGitProvider;
  Session: TTyMergeSession;
begin
  Result := False;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Provider := TTyGitProvider.Create(ASnapshot.Root,
    ASnapshot.GitExecutable, FStore);
  Session := TTyMergeSession.Create(Provider, FStore, ASnapshot, APath,
    ABase, AOurs, ATheirs);
  SetLength(FMergeSessions, Length(FMergeSessions) + 1);
  FMergeSessions[High(FMergeSessions)] := Session;
  AError := '';
  Result := True;
end;

function TAppController.OpenMerge(const ASnapshot: TTyRepositorySnapshot;
  const APath: UTF8String; out AIndex: Integer;
  out AError: string): Boolean;
var
  Base, Ours, Theirs: UTF8String;
  Found: Boolean;
  Provider: TTyGitProvider;
begin
  Result := False;
  AIndex := -1;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied';
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  Provider := TTyGitProvider.Create(ASnapshot.Root,
    ASnapshot.GitExecutable, FStore);
  try
    Found := Provider.ConflictInputs(ASnapshot, APath, Base, Ours, Theirs,
      AError);
  finally
    Provider.Free;
  end;
  if not Found then
  begin
    FDialogs.ReportMessage(AError);
    Exit;
  end;
  if not BeginMerge(ASnapshot, APath, Base, Ours, Theirs, AError) then
    Exit;
  AIndex := High(FMergeSessions);
  FMergeSessions[AIndex].StartFromConflictedFile;
  Result := True;
end;

function TAppController.LoadDocumentForNavigation(const APath: string): Boolean;
begin
  Result := LoadDocument(APath);
  if Result then
    FLastOpenReason := orNavigation;
end;

function TAppController.LoadDocument(const APath: string): Boolean;
begin
  Result := False;
  FLastOpenReason := orUser;
  try
    FStore.Open(APath);
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(AppMessageOpenFailed + APath + ': ' + E.Message);
      Exit;
    end;
  end;
  FEditorView.BindDocument(FStore.Active);
  Inc(FFocusRevision);
  RequireViewGraph(FStore.Active);
  if not Assigned(FProject) then
  begin
    ForgetArtifact;
    FBuiltVersion := 0;
    FLastExitCode := 0;
    FLastStopOutcome := psoNone;
    FOutputChannels.View(tocBuild).DiagnosticsEnabled := False;
    FOutputChannels.View(tocBuild).Clear;
  end;
  if FStore.Active.Encoding = teUnsupported then
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding)
  else if FStore.Active.LineEnding = tleMixed then
    FDialogs.ReportMessage(AppMessageMixedLineEndings);
  Result := True;
end;

function TAppController.OpenFile: Boolean;
var
  Path: string;
begin
  Result := False;
  if not CanOpen then
  begin
    FDialogs.ReportMessage(AppMessageOpenWhileBusy);
    Exit;
  end;
  if not FDialogs.AskOpenPath(Path) then
    Exit;
  Result := LoadDocument(Path);
end;

function TAppController.OpenFile(const APath: string): Boolean;
begin
  Result := False;
  if not CanOpen then
  begin
    FDialogs.ReportMessage(AppMessageOpenWhileBusy);
    Exit;
  end;
  Result := LoadDocument(APath);
end;

function TAppController.Save: Boolean;
begin
  if not Assigned(FStore.Active) then
  begin
    FDialogs.ReportMessage(AppMessageSaveNeedsDocument);
    Exit(False);
  end;
  Result := SaveDocument(FStore.Active);
end;

function TAppController.SaveModule: Boolean;
var
  Half: TTyDocument;
begin
  Half := nil;
  if Assigned(FStore.Active) then
    Half := OtherHalf(FStore.Active.Path);
  if not Assigned(Half) or not Half.Modified then
    Exit(Save);
  Result := not FStore.Active.Modified or SaveDocument(FStore.Active);
  if Result then
    Result := SaveDocument(Half);
end;

procedure TAppController.UsePrimaryConfig(const APath: string);
begin
  if APath = FPrimaryConfigPath then
    Exit;
  FPrimaryConfigPath := APath;
  RenewAnalysisContext;
end;

function TAppController.SaveDocument(ADocument: TTyDocument): Boolean;
var
  Reason: string;
begin
  Result := WriteDocument(ADocument, False, Reason);
  if not Result then
    FDialogs.ReportMessage(Reason);
end;

function TAppController.SaveQuietly(ADocument: TTyDocument;
  out AReason: string): Boolean;
begin
  Result := WriteDocument(ADocument, True, AReason);
end;

function TAppController.WriteDocument(ADocument: TTyDocument;
  AByItself: Boolean; out AReason: string): Boolean;
var
  GraphIndex: Integer;
begin
  Result := False;
  AReason := '';
  if ADocument.Encoding = teUnsupported then
    AReason := AppMessageReadOnlyEncoding
  else if not ADocument.CanSave then
    AReason := AppMessageMixedLineEndings;
  if AReason <> '' then
    Exit;
  if Assigned(FOnBeforeSave) then
    FOnBeforeSave(ADocument, AByItself);
  try
    if KeepIsCurrent(ADocument) then
      ADocument.SaveRecreatingMissingFile
    else
      ADocument.Save;
  except
    on E: Exception do
    begin
      AReason := AppMessageSaveFailed + ADocument.Path + ': ' + E.Message;
      Exit;
    end;
  end;
  if FindViewGraph(ADocument, GraphIndex) then
    FViewGraphs[GraphIndex].Undo.NoteSaved;
  if SameText(ExtractFileExt(ADocument.Path), '.lfm') then
    FollowSavedForm(ADocument.Path);
  Inc(FSaveCount);
  Result := True;
end;

function CopyBytes(const AFrom, ATo: string): Boolean;
var
  Bytes: TBytesStream;
begin
  Bytes := TBytesStream.Create;
  try
    Bytes.LoadFromFile(AFrom);
    Bytes.SaveToFile(ATo);
    Result := True;
  finally
    Bytes.Free;
  end;
end;

function RenamedUnit(const AText: UnicodeString; const AName: string;
  out ARenamed: UnicodeString): Boolean;
var
  Source: TTyFormUnit;
begin
  ARenamed := AText;
  Source := TTyFormUnit.Create(AText);
  try
    Result := (Source.UnitHeading <> '') and
      not SameText(Source.UnitHeading, AName) and
      Source.SetUnitHeading(AName);
    if Result then
      ARenamed := Source.Text;
  finally
    Source.Free;
  end;
end;

function TAppController.MayBecome(ADocument: TTyDocument;
  const APath: string): Boolean;
var
  Name: string;
  Renamed: UnicodeString;
begin
  Name := ChangeFileExt(ExtractFileName(APath), '');
  Result := False;
  if FStore.IndexOfPath(APath) >= 0 then
    FDialogs.ReportMessage(Format(AppMessageSaveAsOpenFormat, [APath]))
  else if IsPascalSourcePath(APath) and not IsValidIdent(Name, True) and
    RenamedUnit(ADocument.Text, Name, Renamed) then
    FDialogs.ReportMessage(Format(AppMessageSaveAsNameFormat, [Name]))
  else
    Result := True;
end;

function TAppController.SaveAs: Boolean;
var
  Form, Subject: TTyDocument;
  FormPath, NewForm, Path: string;
  Kept, Renamed: UnicodeString;
begin
  Result := False;
  Subject := FStore.Active;
  if not Assigned(Subject) then
  begin
    FDialogs.ReportMessage(AppMessageSaveNeedsDocument);
    Exit;
  end;
  if UnitOfForm(Subject.Path, Path) and Assigned(DocumentOfPath(Path)) then
    Subject := DocumentOfPath(Path);
  if Subject.Encoding = teUnsupported then
  begin
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding);
    Exit;
  end;
  if not Subject.CanSave then
  begin
    FDialogs.ReportMessage(AppMessageMixedLineEndings);
    Exit;
  end;
  if not FDialogs.AskSavePath(Subject.Path, Path) then
    Exit;
  Path := ExpandFileName(Path);
  if ExtractFileExt(Path) = '' then
    Path := Path + ExtractFileExt(Subject.Path);
  if SameFileName(Path, Subject.Path) then
    Exit(SaveModule);
  if not IsUnitWithForm(Subject.Path, FormPath) then
    FormPath := '';
  NewForm := ChangeFileExt(Path, ExtractFileExt(FormPath));
  if not MayBecome(Subject, Path) or ((FormPath <> '') and
    not MayBecome(Subject, NewForm)) then
    Exit;
  if (FormPath <> '') and FileExists(NewForm) and
    not FDialogs.AskConfirmation(Format(AppMessageSaveAsFormFormat,
    [NewForm])) then
    Exit;
  Form := DocumentOfPath(FormPath);
  Kept := Subject.Text;
  if IsPascalSourcePath(Path) and RenamedUnit(Kept,
    ChangeFileExt(ExtractFileName(Path), ''), Renamed) then
    CommitDocumentEdit(Subject, Renamed);
  if Assigned(FOnBeforeSave) then
    FOnBeforeSave(Subject, False);
  try
    Subject.SaveAs(Path);
    if Assigned(Form) then
      Form.SaveAs(NewForm)
    else if FormPath <> '' then
      CopyBytes(FormPath, NewForm);
  except
    on E: Exception do
    begin
      if not SameFileName(Subject.Path, Path) then
        CommitDocumentEdit(Subject, Kept);
      FDialogs.ReportMessage(AppMessageSaveFailed + Path + ': ' + E.Message);
      Exit;
    end;
  end;
  ForgetArtifact;
  FBuiltVersion := 0;
  Result := True;
end;

function PackageReads(APackage: TTyPackage; const APath: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to APackage.FileCount - 1 do
    if SameFileName(APackage.Files[Index].Path, APath) or
      SameFileName(ChangeFileExt(APackage.Files[Index].Path, '.lfm'),
      APath) then
      Exit(True);
  Result := False;
end;

function TAppController.SaveAffectedInputs: Boolean;
var
  Half: TTyDocument;
  Index: Integer;
begin
  Result := True;
  if Assigned(FPackageToBuild) then
  begin
    for Index := 0 to FStore.Count - 1 do
      if FStore[Index].Modified and
        PackageReads(FPackageToBuild, FStore[Index].Path) and
        not SaveDocument(FStore[Index]) then
        Exit(False);
    Exit;
  end;
  if not Assigned(FProject) then
  begin
    if not Assigned(FStore.Active) then
      Exit;
    if FStore.Active.Modified then
      Result := Save;
    Half := OtherHalf(FStore.Active.Path);
    if Result and Assigned(Half) and Half.Modified then
      Result := SaveDocument(Half);
    Exit;
  end;
  for Index := 0 to FStore.Count - 1 do
    if FStore[Index].Modified and
      ProjectReads(FProject, FStore[Index].Path) and
      not SaveDocument(FStore[Index]) then
      Exit(False);
end;

function TAppController.PlanProjectBuild(out APlan: TBuildPlan): Boolean;
var
  BuildMode, MissingPackage: string;
  LazBuildPath: string;
  Platform: TTyPlatform;
begin
  Result := False;
  if FProject.UnitCount = 0 then
  begin
    FDialogs.ReportMessage(AppMessageProjectNeedsUnits);
    Exit;
  end;
  MissingPackage := UnresolvedPackageForProject;
  if MissingPackage <> '' then
  begin
    FDialogs.ReportMessage(AppMessageUnresolvedPackage + MissingPackage +
      ' requested by ' + FProject.Path +
      '; open the providing package to resolve it');
    Exit;
  end;
  LazBuildPath := FToolchains.LocateLazBuild;
  if LazBuildPath = '' then
  begin
    FDialogs.ReportMessage(AppMessageLazBuildMissing);
    Exit;
  end;
  BuildMode := BuildModeOf(FProject);
  Platform := ActivePlatform;
  APlan := TLazBuildPlanner.PlanOn(LazBuildPath, FProject, BuildMode,
    FPrimaryConfigPath, FBuildIntent, Platform, FActiveTarget.HasDetails or
    (Platform.Compiler <> ''));
  FBuildingConfiguration := BuildMode;
  FBuildingChoice := BuildChoiceOf(FProject);
  FBuildingSources := SourcesMark(FProject, FGraph);
  Result := True;
end;

function TAppController.PlanPackageBuild(out APlan: TBuildPlan): Boolean;
var
  LazBuildPath: string;
  Platform: TTyPlatform;
begin
  LazBuildPath := FToolchains.LocateLazBuild;
  Result := LazBuildPath <> '';
  if not Result then
  begin
    FDialogs.ReportMessage(AppMessageLazBuildMissing);
    Exit;
  end;
  Platform := ActivePlatform;
  APlan := TLazBuildPlanner.PlanPackage(LazBuildPath, FPackageToBuild.Path,
    FPrimaryConfigPath, FBuildIntent, Platform, FActiveTarget.HasDetails or
    (Platform.Compiler <> ''));
end;

function TAppController.BuildPackage(const APath: string;
  AIntent: TBuildIntent): Boolean;
begin
  FPackageToBuild := FindLoadedPackage(APath);
  Result := Assigned(FPackageToBuild);
  if not Result then
  begin
    FDialogs.ReportMessage(AppMessagePackageNotLoaded + APath);
    Exit;
  end;
  FBuildIntent := AIntent;
  try
    Result := Build;
  finally
    FPackageToBuild := nil;
    FBuildIntent := biBuild;
  end;
end;

function TAppController.Build: Boolean;
var
  HookRun: TTyTaskRun;
  Hooks: TTyBuildHooks;
  Plan: TBuildPlan;
  SourceDirectory, UnitDirectory: string;
  Toolchain: TFpcToolchain;
begin
  Result := False;
  if not Assigned(FProject) and not Assigned(FStore.Active) and
    not Assigned(FPackageToBuild) then
  begin
    FDialogs.ReportMessage(AppMessageBuildNeedsDocument);
    Exit;
  end;
  if (FOperationState <> aosIdle) or (FHookPhase <> bhpNone) then
  begin
    FDialogs.ReportMessage(AppMessageBuildWhileBusy);
    Exit;
  end;
  if Assigned(FStore.Active) and (FStore.Active.Encoding = teUnsupported) and
    not Assigned(FProject) and not Assigned(FPackageToBuild) then
  begin
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding);
    Exit;
  end;
  if not SaveAffectedInputs then
    Exit;
  if not ResolveToolchain(Toolchain) then
  begin
    FDialogs.ReportMessage(AppMessageToolchainMissing + Toolchain.ErrorReason);
    Exit;
  end;

  if Assigned(FPackageToBuild) then
  begin
    if not PlanPackageBuild(Plan) then
      Exit;
  end
  else if Assigned(FProject) then
  begin
    if not PlanProjectBuild(Plan) then
      Exit;
  end
  else
  begin
    SourceDirectory := ExtractFileDir(FStore.Active.Path);
    UnitDirectory := IncludeTrailingPathDelimiter(SourceDirectory) +
      UnitOutputFolderName + PathDelim + Toolchain.TargetCpu + '-' +
      Toolchain.TargetOs;
    Plan := TDirectFpcBuildPlanner.Plan(Toolchain.Executable,
      FStore.Active.Path, SourceDirectory, UnitDirectory, biRebuild);
  end;

  if (Plan.UnitOutputPath <> '') and
    not ForceDirectories(Plan.UnitOutputPath) then
  begin
    FDialogs.ReportMessage(AppMessageUnitDirectoryFailed +
      Plan.UnitOutputPath);
    Exit;
  end;

  ForgetArtifact;
  if Assigned(FStore.Active) then
    FBuiltVersion := FStore.Active.Version
  else
    FBuiltVersion := 0;
  FLastExitCode := 0;
  FLastStopOutcome := psoNone;
  FExitObserved := False;
  FOutputChannels.View(tocBuild).Clear;
  FOutputChannels.View(tocBuild).DiagnosticsEnabled := True;

  FArtifactPath := Plan.ArtifactPath;
  if Assigned(FProject) and not Assigned(FPackageToBuild) then
    FBuildingProjectPath := FProject.Path
  else
    FBuildingProjectPath := '';
  WriteCommandLine(tocBuild, ToolchainBanner(Toolchain));

  Hooks := FTaskStore.BuildHooks;
  FPendingPostHook := Hooks.PostBuildTask;
  if Hooks.PreBuildTask <> '' then
  begin
    if not StartHookRun(Hooks.PreBuildTask, AppMessageBuildHookUnknown,
      HookRun) then
      Exit;
    WriteQuietLine(tocBuild, 'Pre-build hook: ' + Hooks.PreBuildTask);
    FPendingBuildPlan := Plan;
    FHookPhase := bhpPreBuild;
    FHookRun := HookRun;
    Result := True;
    Exit;
  end;
  if not StartCompilerRunner(Plan) then
    Exit;
  FOperationState := aosBuilding;
  Result := True;
end;

function TAppController.OpenProject(const APath: string): Boolean;
begin
  Result := ActivateProject(APath, True);
end;

function TAppController.RestoreProject(const APath: string): Boolean;
begin
  Result := ActivateProject(APath, False);
end;

function TAppController.ActivateProject(const APath: string;
  ALoadMainUnit: Boolean): Boolean;
var
  ErrorReason: string;
  MainPath: string;
  Opened: TTyProject;
begin
  Opened := FindLoadedProject(APath);
  if Assigned(Opened) then
  begin
    FProject := Opened;
    FActiveConfiguration := '';
  end
  else
  begin
    Result := TTyLpiProvider.TryOpen(APath, Opened, ErrorReason);
    if not Result then
    begin
      FDialogs.ReportMessage(ErrorReason);
      Exit;
    end;
    ReleaseActiveProject;
    FProject := Opened;
    FGraph.AddProject(Opened);
  end;
  LoadDefaultPackages(FProject);
  FProjectStamp := StampOf(FProject);
  Result := True;
  FStartupProjectPath := FProject.Path;
  MainPath := FProject.MainUnitPath;
  if ALoadMainUnit and (MainPath <> '') and FileExists(MainPath) then
    LoadDocument(MainPath);
  ForgetArtifact;
  RenewAnalysisContext;
  SynchroniseMirrors;
end;

function TAppController.OpenGroup(const APath: string): Boolean;
var
  ErrorReason: string;
  Group: TTyProjectGroup;
  First: TTyProject;
begin
  Result := TTyLpgProvider.TryOpen(APath, Group, ErrorReason);
  if not Result then
  begin
    FDialogs.ReportMessage(ErrorReason);
    Exit;
  end;
  if (FGraph.GroupCount = 1) and SameProjectPath(GroupPath, Group.Path) then
    FGraph.PutGroup(0, Group)
  else
  begin
    CloseGroup;
    FGraph.AddGroup(Group);
  end;
  LoadGroupTargets(Group, First);
  if Assigned(First) then
  begin
    if FProject <> First then
      ReleaseActiveProject;
    FProject := First;
    FActiveConfiguration := '';
    FStartupProjectPath := First.Path;
    ForgetArtifact;
    RenewAnalysisContext;
    SynchroniseMirrors;
  end
  else if (FStartupProjectPath = '') and (Group.TargetCount > 0) then
    FStartupProjectPath := Group.Targets[0].Path;
  Result := True;
end;

procedure TAppController.LoadGroupTargets(AGroup: TTyProjectGroup;
  out AFirst: TTyProject);
var
  ErrorReason, TargetPath: string;
  Index: Integer;
  Loaded: TTyProject;
  Package: TTyPackage;
begin
  AFirst := nil;
  for Index := 0 to AGroup.TargetCount - 1 do
  begin
    TargetPath := AGroup.Targets[Index].Path;
    Loaded := FindLoadedProject(TargetPath);
    if Assigned(Loaded) then
    begin
      if not Assigned(AFirst) then
        AFirst := Loaded;
      Continue;
    end;
    if Assigned(FindLoadedPackage(TargetPath)) then
      Continue;
    ClearGroupProblem(TargetPath);
    if not FileExists(TargetPath) then
    begin
      NoteGroupProblem(TargetPath, AppMessageGroupTargetMissing + TargetPath);
      Continue;
    end;
    if SameText(ExtractFileExt(TargetPath), '.lpk') then
    begin
      if TTyLpkProvider.TryOpen(TargetPath, Package, ErrorReason) then
        FGraph.AddPackage(Package)
      else
        NoteGroupProblem(TargetPath, ErrorReason);
    end
    else if TTyLpiProvider.TryOpen(TargetPath, Loaded, ErrorReason) then
    begin
      FGraph.AddProject(Loaded);
      LoadDefaultPackages(Loaded);
      if not Assigned(AFirst) then
        AFirst := Loaded;
    end
    else
      NoteGroupProblem(TargetPath, ErrorReason);
  end;
end;

function TAppController.IsIdle: Boolean;
begin
  Result := (FOperationState = aosIdle) and (FHookPhase = bhpNone);
end;

function TAppController.MayLeaveProject(const APath: string): Boolean;
var
  Home: TTyProject;
begin
  Home := ProjectOfUnit(APath);
  Result := Assigned(Home) and not SameFileName(Home.MainUnitPath, APath);
end;

function TAppController.GroupPath: string;
begin
  Result := '';
  if FGraph.GroupCount > 0 then
    Result := FGraph.Groups[0].Path;
end;

function TAppController.GroupOf(const APath: string;
  out ATarget: Integer): Integer;
var
  Index: Integer;
begin
  ATarget := -1;
  for Result := 0 to FGraph.GroupCount - 1 do
    for Index := 0 to FGraph.Groups[Result].TargetCount - 1 do
      if SameProjectPath(FGraph.Groups[Result].Targets[Index].Path,
        APath) then
      begin
        ATarget := Index;
        Exit;
      end;
  Result := -1;
end;

procedure TAppController.RereadGroup(AIndex: Integer);
var
  First: TTyProject;
  Group: TTyProjectGroup;
  Reason: string;
begin
  if TTyLpgProvider.TryOpen(FGraph.Groups[AIndex].Path, Group, Reason) then
  begin
    FGraph.PutGroup(AIndex, Group);
    LoadGroupTargets(Group, First);
    if not Assigned(FProject) and Assigned(First) then
    begin
      FStartupProjectPath := First.Path;
      SetActiveProject(First.Path);
    end;
  end
  else
    FDialogs.ReportMessage(Reason);
end;

procedure TAppController.Unload(const APath: string);
var
  Index, Needed: Integer;
  Loaded: TTyProject;
  Package: TTyPackage;
begin
  Loaded := FindLoadedProject(APath);
  if Assigned(Loaded) and (Loaded <> FProject) then
  begin
    if SameProjectPath(FStartupProjectPath, APath) then
      FStartupProjectPath := ActiveProjectPath;
    FGraph.ExtractProject(Loaded);
    Loaded.Free;
  end;
  Package := FindLoadedPackage(APath);
  if not Assigned(Package) then
    Exit;
  for Index := 0 to FGraph.ProjectCount - 1 do
    for Needed := 0 to FGraph.Projects[Index].PackageCount - 1 do
      if SameText(FGraph.Projects[Index].Packages[Needed],
        Package.Name) then
        Exit;
  FGraph.ExtractPackage(Package);
  Package.Free;
end;

function TAppController.HasProjects: Boolean;
begin
  Result := Assigned(FProject) or (FGraph.GroupCount > 0);
end;

function TAppController.IsOpenHere(const APath: string): Boolean;
begin
  Result := Assigned(FindLoadedProject(APath)) or IsGroupTarget(APath) or
    ((FGraph.GroupCount > 0) and SameProjectPath(GroupPath, APath));
end;

function TAppController.CanReadProject(const APath: string): Boolean;
var
  Group: TTyProjectGroup;
  Opened: TTyProject;
  Reason: string;
begin
  if SameText(ExtractFileExt(APath), '.lpg') then
  begin
    Result := TTyLpgProvider.TryOpen(APath, Group, Reason);
    if Result then
      Group.Free;
    Exit;
  end;
  Result := TTyLpiProvider.TryOpen(APath, Opened, Reason);
  if Result then
    Opened.Free;
end;

procedure TAppController.LeaveWorkspace;
var
  Package: TTyPackage;
begin
  StopDebugging;
  StopActiveOperation;
  CloseGroup;
  if Assigned(FProject) then
    CloseProject;
  while FGraph.PackageCount > 0 do
  begin
    Package := FGraph.Packages[0];
    FGraph.ExtractPackage(Package);
    Package.Free;
  end;
  FBookmarks.RemoveAll('');
  RemoveAllBreakpoints;
  SetWatchList([]);
  KeepCodings([]);
  ClearTaskDeclarations;
  FTaskWorkspaceRoot := '';
  FTasksError := '';
end;

procedure TAppController.CloseGroup;
var
  Index: Integer;
  Paths: TStringArray;
  Path: string;
begin
  Paths := nil;
  while FGraph.GroupCount > 0 do
  begin
    for Index := 0 to FGraph.Groups[0].TargetCount - 1 do
      Paths := Concat(Paths, [FGraph.Groups[0].Targets[Index].Path]);
    FGraph.PutGroup(0, nil);
  end;
  for Path in Paths do
  begin
    ClearGroupProblem(Path);
    if not Assigned(FindLoadedPackage(Path)) then
      Unload(Path);
  end;
  for Path in Paths do
    Unload(Path);
end;

function TAppController.NewGroup(const APath: string): Boolean;
var
  Active, Reason: string;
begin
  Active := ActiveProjectPath;
  Result := FGroupFiles.Make(APath, Reason);
  if not Result then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  CloseGroup;
  Result := OpenGroup(APath) and ((Active = '') or AddToGroup(Active));
end;

function TAppController.AddToGroup(const APath: string): Boolean;
var
  Index: Integer;
  Modes: TStringArray;
  Opened: TTyProject;
  Package: TTyPackage;
  Reason: string;
begin
  Result := False;
  if (FGraph.GroupCount = 0) or IsGroupTarget(APath) then
    Exit;
  Modes := nil;
  Reason := '';
  if SameText(ExtractFileExt(APath), '.lpk') then
  begin
    if TTyLpkProvider.TryOpen(APath, Package, Reason) then
      Package.Free;
  end
  else if IsGroupMember(APath) and
    TTyLpiProvider.TryOpen(APath, Opened, Reason) then
  begin
    SetLength(Modes, Opened.BuildModeCount);
    for Index := 0 to High(Modes) do
      Modes[Index] := Opened.BuildModes[Index].Name;
    Opened.Free;
  end;
  if (Reason <> '') or
    not FGroupFiles.Add(FGraph.Groups[0].Path, APath, Modes, Reason) then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  RereadGroup(0);
  Result := IsGroupTarget(APath);
end;

function TAppController.RemoveFromGroup(const APath: string): Boolean;
var
  Group, Index, Target: Integer;
  Other: string;
  Reason: string;
begin
  Group := GroupOf(APath, Target);
  Result := Group >= 0;
  if not Result then
    Exit;
  Result := FGroupFiles.Remove(FGraph.Groups[Group].Path, APath, Reason);
  if not Result then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  if SameProjectPath(ActiveProjectPath, APath) then
    for Index := FGraph.Groups[Group].TargetCount - 1 downto 0 do
    begin
      Other := FGraph.Groups[Group].Targets[Index].Path;
      if (Index = Target) or not Assigned(FindLoadedProject(Other)) then
        Continue;
      SetActiveProject(Other);
      Break;
    end;
  RereadGroup(Group);
  ClearGroupProblem(APath);
  Unload(APath);
end;

function TAppController.MayMoveInGroup(const APath: string;
  AUp: Boolean): Boolean;
var
  Group, Target: Integer;
begin
  Group := GroupOf(APath, Target);
  Result := (Group >= 0) and ((AUp and (Target > 0)) or
    (not AUp and (Target < FGraph.Groups[Group].TargetCount - 1)));
end;

function TAppController.MoveInGroup(const APath: string;
  AUp: Boolean): Boolean;
var
  Group, Target: Integer;
  Reason: string;
begin
  Result := MayMoveInGroup(APath, AUp);
  if not Result then
    Exit;
  Group := GroupOf(APath, Target);
  Result := FGroupFiles.Move(FGraph.Groups[Group].Path, APath, AUp, Reason);
  if Result then
    RereadGroup(Group)
  else if Reason <> '' then
    FDialogs.ReportMessage(Reason);
end;

procedure TAppController.NoteGroupProblem(const APath, AReason: string);
begin
  SetLength(FGroupProblemPaths, Length(FGroupProblemPaths) + 1);
  SetLength(FGroupProblemReasons, Length(FGroupProblemReasons) + 1);
  FGroupProblemPaths[High(FGroupProblemPaths)] := APath;
  FGroupProblemReasons[High(FGroupProblemReasons)] := AReason;
end;

function TAppController.GroupTargetProblem(const APath: string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := High(FGroupProblemPaths) downto 0 do
    if SameProjectPath(FGroupProblemPaths[Index], APath) then
      Exit(FGroupProblemReasons[Index]);
end;

function TAppController.FindLoadedProject(const APath: string): TTyProject;
var
  Index: Integer;
begin
  Result := nil;
  if Assigned(FProject) and SameProjectPath(FProject.Path, APath) then
    Exit(FProject);
  for Index := 0 to FGraph.ProjectCount - 1 do
    if SameProjectPath(FGraph.Projects[Index].Path, APath) then
      Exit(FGraph.Projects[Index]);
end;

function TAppController.RecordedArtifact(const AProjectPath: string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(FBuilds) do
    if SameProjectPath(FBuilds[Index].ProjectPath, AProjectPath) then
      Exit(FBuilds[Index].Artifact);
end;

function TAppController.BuildModeOf(AProject: TTyProject): string;
begin
  Result := FActiveConfiguration;
  if (AProject <> FProject) or (Result = '') then
    Result := AProject.DefaultBuildModeName;
end;

function TAppController.BuildChoiceOf(AProject: TTyProject): string;
begin
  Result := BuildModeOf(AProject) + '|' + ActivePlatform.Name;
end;

function TAppController.LaunchIsFresh(AProject: TTyProject): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if ModifiedUnitCountOf(AProject) > 0 then
    Exit;
  for Index := 0 to High(FBuilds) do
    if SameProjectPath(FBuilds[Index].ProjectPath, AProject.Path) then
      Exit((FBuilds[Index].Artifact <> '') and
        FileExists(FBuilds[Index].Artifact) and
        (FBuilds[Index].Choice = BuildChoiceOf(AProject)) and
        (FBuilds[Index].Sources = SourcesMark(AProject, FGraph)));
end;

function TAppController.CanLaunch: Boolean;
begin
  Result := (FHookPhase = bhpNone) and (CanBuild or CanRun);
end;

function TAppController.LaunchObstacle: string;
var
  Platform: TTyPlatform;
  Target: TTyProject;
begin
  Result := '';
  Target := FindLoadedProject(RunTargetPath);
  if not Assigned(Target) then
    Exit;
  Platform := ActivePlatform;
  if Target.OutputFor(BuildModeOf(Target)).IsLibrary then
    Result := Format(AppMessageLibraryNotLaunchedFormat,
      [ExtractFileName(Target.Path)])
  else if (Platform.Os <> '') and not RunsHere(Platform.Cpu,
    Platform.Os) then
    Result := Format(AppMessageForeignProgramFormat,
      [ExtractFileName(Target.Path), Platform.Caption]);
end;

function TAppController.Launch(AKind: TTyLaunchKind): Boolean;
var
  Obstacle: string;
  Target: TTyProject;
begin
  Result := False;
  FLaunchAfterBuild := tlkNone;
  Target := FindLoadedProject(RunTargetPath);
  if (FOperationState <> aosIdle) or (FHookPhase <> bhpNone) or
    Debugging or (not Assigned(Target) and CanRun) then
    Exit(StartLaunch(AKind));
  if Assigned(Target) then
  begin
    Obstacle := LaunchObstacle;
    if Obstacle <> '' then
    begin
      FDialogs.ReportMessage(Obstacle);
      Exit;
    end;
    if LaunchIsFresh(Target) or (not FBuildsBeforeLaunch and
      (RecordedArtifact(Target.Path) <> '')) then
      Exit(StartLaunch(AKind));
    Result := BuildProject(Target.Path, biBuild);
  end
  else
    Result := Build;
  if Result then
    FLaunchAfterBuild := AKind;
end;

function TAppController.StartLaunch(AKind: TTyLaunchKind): Boolean;
begin
  if AKind = tlkDebug then
    Result := StartDebugging
  else
    Result := Run;
  if Result then
    FLaunched := AKind;
end;

function TAppController.LaunchPending: Boolean;
begin
  Result := FLaunchAfterBuild <> tlkNone;
end;

function TAppController.TakeLaunched: TTyLaunchKind;
begin
  Result := FLaunched;
  FLaunched := tlkNone;
end;

procedure TAppController.ContinueLaunch;
var
  Kind: TTyLaunchKind;
begin
  if (FLaunchAfterBuild = tlkNone) or (FOperationState <> aosIdle) or
    (FHookPhase <> bhpNone) then
    Exit;
  Kind := FLaunchAfterBuild;
  FLaunchAfterBuild := tlkNone;
  if not FBuildSucceeded or (FLastStopOutcome <> psoNone) then
    Exit;
  if (FArtifactPath <> '') and not FArtifactPublished then
    FDialogs.ReportMessage(Format(AppMessageBuiltProgramMissingFormat,
      [FArtifactPath]))
  else
    StartLaunch(Kind);
end;

procedure TAppController.RecordArtifact(const AProjectPath, AArtifact: string);
var
  Index: Integer;
begin
  Index := High(FBuilds);
  while (Index >= 0) and not SameProjectPath(FBuilds[Index].ProjectPath,
    AProjectPath) do
    Dec(Index);
  if Index < 0 then
  begin
    SetLength(FBuilds, Length(FBuilds) + 1);
    Index := High(FBuilds);
    FBuilds[Index].ProjectPath := AProjectPath;
  end;
  FBuilds[Index].Artifact := AArtifact;
  FBuilds[Index].Choice := FBuildingChoice;
  FBuilds[Index].Sources := FBuildingSources;
end;

function TAppController.ModifiedUnitCountOf(AProject: TTyProject): Integer;
var
  Index: Integer;
begin
  Result := 0;
  if not Assigned(AProject) then
    Exit;
  for Index := 0 to FStore.Count - 1 do
    if FStore[Index].Modified and
      ProjectReads(AProject, FStore[Index].Path) then
      Inc(Result);
end;

function TAppController.RunTargetPath: string;
begin
  Result := FStartupProjectPath;
  if (Result = '') and Assigned(FProject) then
    Result := FProject.Path;
end;

function TAppController.SetActiveProject(const APath: string): Boolean;
var
  Target: TTyProject;
begin
  Target := FindLoadedProject(APath);
  Result := Assigned(Target);
  if not Result or (Target = FProject) then
    Exit;
  FProject := Target;
  FActiveConfiguration := '';
  RenewAnalysisContext;
  SynchroniseMirrors;
end;

function TAppController.BuildProject(const AProjectPath: string;
  AIntent: TBuildIntent): Boolean;
var
  Target, Saved: TTyProject;
  SavedConfiguration: string;
begin
  Result := False;
  Target := FindLoadedProject(AProjectPath);
  if not Assigned(Target) then
  begin
    FDialogs.ReportMessage(AppMessageProjectNotLoaded + AProjectPath);
    Exit;
  end;
  Saved := FProject;
  SavedConfiguration := FActiveConfiguration;
  FProject := Target;
  if Target <> Saved then
    FActiveConfiguration := '';
  FBuildIntent := AIntent;
  try
    Result := Build;
  finally
    FProject := Saved;
    FActiveConfiguration := SavedConfiguration;
    FBuildIntent := biBuild;
  end;
end;

procedure TAppController.SetRunningExecutable(const APath: string;
  const AArguments: array of string);
var
  Index: Integer;
begin
  FRunningExecutable := APath;
  SetLength(FRelaunchArguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    FRelaunchArguments[Index] := AArguments[Index];
end;

function TAppController.Relaunch(const AOpenPath: string): Boolean;
var
  Index: Integer;
  Launcher: ITyProcessRunner;
  Spec: TProcessSpec;
begin
  Result := False;
  if not FRelaunchAvailable or (FRunningExecutable = '') then
    Exit;
  Spec := Default(TProcessSpec);
  Spec.Executable := FRunningExecutable;
  SetLength(Spec.Arguments, Length(FRelaunchArguments));
  for Index := 0 to High(FRelaunchArguments) do
    Spec.Arguments[Index] := FRelaunchArguments[Index];
  if AOpenPath <> '' then
  begin
    SetLength(Spec.Arguments, Length(Spec.Arguments) + 1);
    Spec.Arguments[High(Spec.Arguments)] := AOpenPath;
  end;
  Spec.WorkingDirectory := GetCurrentDir;
  Launcher := FProcesses.CreateRunner;
  try
    Launcher.Start(Spec);
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(E.Message);
      Exit;
    end;
  end;
  Launcher.Detach;
  Result := True;
end;

function TAppController.DebugAdapterPath: string;
begin
  Result := ExtractFilePath(FWorkerPath) + 'tyfpcode-debugadapter.exe';
end;

procedure TAppController.SendBreakpoints(const AFileName: string);
begin
  if Assigned(FDebug) then
    FDebug.SetBreakpoints(AFileName, BreakpointsOf(AFileName));
end;

function TAppController.BreakpointsOf(
  const AFileName: string): TTyDebugBreakpointLines;
var
  Detail: TTyBreakpointDetail;
  Mark: TTyLineMark;
begin
  Result := nil;
  for Mark in FBreakpoints.MarksOf(AFileName) do
  begin
    Detail := ReadBreakpointDetail(Mark.Note);
    if not Detail.Enabled then
      Continue;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)].Line := Mark.Line;
    Result[High(Result)].Condition := Detail.Condition;
    Result[High(Result)].PassCount := Detail.PassCount;
  end;
end;

function TAppController.BreakpointDetail(const AFileName: string;
  ALine: Integer): TTyBreakpointDetail;
begin
  Result := ReadBreakpointDetail(FBreakpoints.NoteOf(AFileName, ALine));
end;

procedure TAppController.SetBreakpointDetail(const AFileName: string;
  ALine: Integer; const ADetail: TTyBreakpointDetail);
begin
  if not FBreakpoints.HasMark(AFileName, ALine) then
    FBreakpoints.Put(AFileName, ALine);
  FBreakpoints.SetNote(AFileName, ALine, WriteBreakpointDetail(ADetail));
  SendBreakpoints(AFileName);
end;

procedure TAppController.RemoveBreakpoint(const AFileName: string;
  ALine: Integer);
begin
  if FBreakpoints.Remove(AFileName, ALine) then
    SendBreakpoints(AFileName);
end;

procedure TAppController.RemoveAllBreakpoints;
var
  Place: TTyPlacedMark;
  Places: TTyPlacedMarks;
begin
  Places := FBreakpoints.All;
  FBreakpoints.RemoveAll;
  for Place in Places do
    SendBreakpoints(Place.Path);
end;

function TAppController.WatchList: TStringArray;
begin
  Result := Copy(FWatches);
end;

procedure TAppController.SetWatchList(const AExpressions: array of string);
var
  Expression: string;
begin
  FWatches := nil;
  for Expression in AExpressions do
    if Trim(Expression) <> '' then
      Insert(Trim(Expression), FWatches, Length(FWatches));
  Inc(FWatchRevision);
  FDebugValues.Watched.ShowExpressions(FWatches, True);
end;

procedure TAppController.AddWatch(const AExpression: string);
var
  Known: string;
begin
  if Trim(AExpression) = '' then
    Exit;
  for Known in FWatches do
    if SameText(Known, Trim(AExpression)) then
      Exit;
  ChangeWatch(Length(FWatches), AExpression);
end;

procedure TAppController.ChangeWatch(AIndex: Integer;
  const AExpression: string);
begin
  if (AIndex < 0) or (AIndex > Length(FWatches)) then
    Exit;
  if Trim(AExpression) = '' then
  begin
    if AIndex < Length(FWatches) then
      Delete(FWatches, AIndex, 1);
  end
  else if AIndex = Length(FWatches) then
    Insert(Trim(AExpression), FWatches, AIndex)
  else
    FWatches[AIndex] := Trim(AExpression);
  Inc(FWatchRevision);
  FDebugValues.Watched.ShowExpressions(FWatches, True);
end;

procedure TAppController.EnsureDebugClient;
begin
  if Assigned(FDebug) then
    Exit;
  FDebug := TTyDebugClient.Create(FProcesses, DebugAdapterPath);
  FDebugValues.Follow(FDebug);
  FDebug.SetExceptions(FDebugExceptions);
end;

function TAppController.RunToCursor(const AFileName: string;
  ALine: Integer): Boolean;
begin
  Result := not Debugging or (DebugState = dcsStopped);
  if not Result then
    Exit;
  if Debugging then
    FDebug.RunTo(AFileName, ALine)
  else
  begin
    FRunToFile := AFileName;
    FRunToLine := ALine;
  end;
end;

procedure TAppController.ForgetRunToCursor;
begin
  FRunToFile := '';
end;

procedure TAppController.ChangeValue(const AExpression, AValue: string);
begin
  if Assigned(FDebug) then
    FDebug.SetValue(AExpression, AValue, FDebugFrame);
end;

procedure TAppController.SetDebugExceptions(
  const AExceptions: TTyDebugExceptions);
begin
  FDebugExceptions := AExceptions;
  if Assigned(FDebug) then
    FDebug.SetExceptions(AExceptions);
end;

function TAppController.ToggleBreakpoint(const AFileName: string;
  ALine: Integer): Boolean;
begin
  FollowMarks;
  Result := FBreakpoints.Toggle(AFileName, ALine);
  FollowMarks;
  SendBreakpoints(AFileName);
end;

function TAppController.BreakpointLines(
  const AFileName: string): TTyBreakpointLines;
var
  Mark: TTyLineMark;
begin
  Result := nil;
  for Mark in FBreakpoints.MarksOf(AFileName) do
    Insert(Mark.Line, Result, Length(Result));
end;

procedure TAppController.FollowMarks;
var
  Index: Integer;
begin
  for Index := 0 to FStore.Count - 1 do
  begin
    FBookmarks.Follow(FStore[Index].Path, FStore[Index].Text);
    FBreakpoints.Follow(FStore[Index].Path, FStore[Index].Text);
  end;
end;

function TAppController.ToggleBookmark(ALine, ANumber: Integer): Boolean;
begin
  Result := False;
  if not Assigned(FStore.Active) then
    Exit;
  FollowMarks;
  Result := FBookmarks.Toggle(FStore.Active.Path, ALine, ANumber);
  FollowMarks;
end;

function TAppController.TryBookmarkStep(ALine: Integer; AForward: Boolean;
  out APlace: TTyPlacedMark): Boolean;
var
  Path: string;
begin
  Path := '';
  if Assigned(FStore.Active) then
    Path := FStore.Active.Path;
  FollowMarks;
  Result := FBookmarks.Step(Path, ALine, AForward, APlace);
end;

procedure TAppController.ApplyKeptCoding(ADocument: TTyDocument);
var
  Coding: TTyTextCoding;
  Reason: string;
begin
  if TryCodingFromId(FCodings.Values[ADocument.Path], Coding) and
    not (Coding = ADocument.Coding) then
    ADocument.ReadAs(Coding, Reason);
end;

function TAppController.KeptCodings: TStringArray;
begin
  Result := FCodings.ToStringArray;
end;

procedure TAppController.KeepCodings(const ACodings: array of string);
var
  Coding: string;
  Index: Integer;
begin
  FCodings.Clear;
  for Coding in ACodings do
    FCodings.Add(Coding);
  for Index := 0 to FStore.Count - 1 do
    if not FStore[Index].Modified then
      ApplyKeptCoding(FStore[Index]);
end;

function TAppController.ReopenWith(const ACoding: TTyTextCoding): Boolean;
var
  Reason: string;
  Subject: TTyDocument;
begin
  Result := False;
  Subject := FStore.Active;
  if not Assigned(Subject) then
    Exit;
  if Subject.Modified and
    not FDialogs.AskConfirmation(Format(AppMessageReopenLosesFormat,
    [ExtractFileName(Subject.Path)])) then
    Exit;
  Result := Subject.ReadAs(ACoding, Reason);
  if not Result then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  FCodings.Values[Subject.Path] := CodingId(ACoding);
  RefreshActiveEditor;
end;

function TAppController.SaveWith(const ACoding: TTyTextCoding): Boolean;
var
  Kept: TTyTextCoding;
  Subject: TTyDocument;
  Version: QWord;
  WasChosen: Boolean;
begin
  Result := False;
  Subject := FStore.Active;
  if not Assigned(Subject) then
    Exit;
  if Subject.Encoding = teUnsupported then
  begin
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding);
    Exit;
  end;
  Kept := Subject.Coding;
  WasChosen := Subject.CodingChosen;
  Version := Subject.Version;
  Subject.WriteAs(ACoding);
  Result := not Subject.Modified or SaveDocument(Subject);
  if Result then
    FCodings.Values[Subject.Path] := CodingId(ACoding)
  else
    Subject.TakeBackCoding(Kept, WasChosen, Version);
end;

procedure TAppController.ChangeLineEnding(AEnding: TTyLineEnding);
begin
  if not Assigned(FStore.Active) then
    Exit;
  if FStore.Active.Encoding = teUnsupported then
  begin
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding);
    Exit;
  end;
  FStore.Active.SetLineEnding(AEnding);
  RefreshActiveEditor;
end;

function TAppController.BreakpointStateAt(const AFileName: string;
  ALine: Integer): TTyDebugBreakpointState;
begin
  if Assigned(FDebug) and FDebug.Active then
    Result := FDebug.BreakpointState(AFileName, ALine)
  else
    Result := dbsPending;
end;

function TAppController.ProgramIsFresh(const AProjectPath: string): Boolean;
var
  Target: TTyProject;
begin
  Target := FindLoadedProject(AProjectPath);
  Result := Assigned(Target) and LaunchIsFresh(Target);
end;

function TAppController.TryProgramSpec(const AProjectPath: string;
  out ASpec: TProcessSpec; out AReason: string): Boolean;
var
  Plan: TRunPlan;
  Target: TTyProject;
begin
  ASpec := Default(TProcessSpec);
  AReason := '';
  Target := FindLoadedProject(AProjectPath);
  if not Assigned(Target) or (RecordedArtifact(AProjectPath) = '') then
  begin
    AReason := AppMessageRunNeedsBuild;
    Exit(False);
  end;
  Plan := TLocalRunPlanner.PlanProject(RecordedArtifact(AProjectPath),
    Target.Path, Target.Run);
  ASpec := Plan.ProcessSpec;
  ASpec.Arguments := nil;
  AReason := Plan.Problem;
  Result := AReason = '';
end;

function TAppController.DebugProgram(const ASpec: TProcessSpec): Boolean;
var
  Plan: TRunPlan;
begin
  Result := MayDebug;
  if not Result then
    Exit;
  Plan := Default(TRunPlan);
  Plan.ProcessSpec := ASpec;
  Plan.DisplayCommand := FormatProcessCommand(ASpec);
  ForgetRunToCursor;
  FDebugsATest := True;
  Result := LaunchDebugger(Plan);
end;

function TAppController.MayDebug: Boolean;
begin
  Result := False;
  if Debugging then
    FDialogs.ReportMessage(AppMessageDebugAlreadyRunning)
  else if (FOperationState <> aosIdle) or (FHookPhase <> bhpNone) then
    FDialogs.ReportMessage(AppMessageRunWhileBusy)
  else
    Result := True;
end;

function TAppController.StartDebugging: Boolean;
var
  Artifact, RunRoot: string;
  Plan: TRunPlan;
begin
  Result := MayDebug and ResolveLaunchTarget(Artifact, RunRoot) and
    MayLaunch(Artifact, RunRoot, Plan);
  if not Result then
    Exit;
  FDebugsATest := False;
  Result := LaunchDebugger(Plan);
end;

function TAppController.RestartDebugging: Boolean;
begin
  Result := Debugging;
  if not Result then
    Exit;
  StopDebugging;
  FRestartWanted := True;
end;

function TAppController.TakeRestart: Boolean;
begin
  Result := FRestartWanted and not Debugging and not FDebug.IsSettling and
    (FOperationState = aosIdle) and (FHookPhase = bhpNone);
  if Result then
    FRestartWanted := False;
end;

function TAppController.LaunchDebugger(const APlan: TRunPlan): Boolean;
var
  Index: Integer;
  Place: TTyPlacedMark;
  Request: TTyDebugLaunch;
begin
  FRestartWanted := False;
  KeepDebuggedTexts(APlan.ProcessSpec.Executable);
  Inc(FDebugSessions);
  FDebugOutputPath := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    Format('tyfpcode-debug-%d-%d.txt', [GetProcessID, FDebugSessions]);
  if FileExists(FDebugOutputPath) then
    SysUtils.DeleteFile(FDebugOutputPath);
  FDebugOutputRead := 0;
  Request := Default(TTyDebugLaunch);
  Request.ExecutablePath := APlan.ProcessSpec.Executable;
  Request.Arguments := Copy(APlan.ProcessSpec.Arguments);
  Request.WorkingDirectory := APlan.ProcessSpec.WorkingDirectory;
  SetLength(Request.Environment, Length(APlan.ProcessSpec.Environment));
  for Index := 0 to High(Request.Environment) do
    Request.Environment[Index] := APlan.ProcessSpec.Environment[Index].
      Name + '=' + APlan.ProcessSpec.Environment[Index].Value;
  Request.OutputPath := FDebugOutputPath;
  EnsureDebugClient;
  FollowMarks;
  for Place in FBreakpoints.All do
    SendBreakpoints(Place.Path);
  FOutputChannels.View(tocRun).Clear;
  WriteCommandLine(tocRun, Format(AppOutputDebugStartFormat,
    [APlan.DisplayCommand]));
  FDebugFrame := 0;
  FDebugSeenEpoch := 0;
  FDebugReported := False;
  if FRunToFile <> '' then
    FDebug.RunTo(FRunToFile, FRunToLine);
  FRunToFile := '';
  Result := FDebug.Launch(Request);
  if not Result then
    FDialogs.ReportMessage(FDebug.Reason);
end;

procedure TAppController.DebugContinue;
begin
  if Assigned(FDebug) then
    FDebug.Continue_;
end;

procedure TAppController.DebugStepOver;
begin
  FDebugSteppedAt := GetTickCount64;
  if Assigned(FDebug) then
    FDebug.StepOver;
end;

procedure TAppController.DebugStepInto;
begin
  FDebugSteppedAt := GetTickCount64;
  if Assigned(FDebug) then
    FDebug.StepInto;
end;

procedure TAppController.DebugStepOut;
begin
  FDebugSteppedAt := GetTickCount64;
  if Assigned(FDebug) then
    FDebug.StepOut;
end;

procedure TAppController.DebugPause;
begin
  if Assigned(FDebug) then
    FDebug.Pause;
end;

procedure TAppController.StopDebugging;
begin
  FRestartWanted := False;
  if Assigned(FDebug) then
    FDebug.Terminate;
end;

function TAppController.FirstFrameWithSource: Integer;
begin
  for Result := 0 to High(FDebug.Frames) do
    if (FDebug.Frames[Result].FileName <> '') and
      FileExists(FDebug.Frames[Result].FileName) then
      Exit;
  Result := 0;
end;

procedure TAppController.SelectDebugFrame(AFrame: Integer;
  AThread: Int64);
begin
  if not Assigned(FDebug) or (FDebug.State <> dcsStopped) then
    Exit;
  FDebugThreadWaits := 0;
  if AThread <> 0 then
    FDebug.Thread := AThread;
  FDebugFrame := AFrame;
  FDebugValues.ShowFrame(AFrame);
  FDebugValues.Poll;
  RefreshCallStack;
end;

procedure TAppController.SelectDebugThread(AThread: Int64);
var
  Frames: TTyDebugFrames;
begin
  if not Assigned(FDebug) or (FDebug.State <> dcsStopped) then
    Exit;
  FDebugThreadWaits := 0;
  if FDebug.FramesOf(AThread, Frames) then
  begin
    FDebug.Thread := AThread;
    SelectDebugFrame(FirstFrameWithSource, AThread);
    ShowDebugFramePlace;
    Exit;
  end;
  FDebugThreadWaits := AThread;
  FDebug.AskStack(AThread);
end;

procedure TAppController.ShowDebugFramePlace;
var
  Frames: TTyDebugFrames;
begin
  Frames := FDebug.Frames;
  if (FDebugFrame > High(Frames)) or (Frames[FDebugFrame].Line < 1) or
    not FileExists(Frames[FDebugFrame].FileName) then
    Exit;
  if not Assigned(FStore.Active) or not SameFileName(FStore.Active.Path,
    Frames[FDebugFrame].FileName) then
    OpenFile(Frames[FDebugFrame].FileName);
  if Assigned(FStore.Active) and SameFileName(FStore.Active.Path,
    Frames[FDebugFrame].FileName) then
    NavigateTo(Frames[FDebugFrame].Line, 1);
end;

procedure TAppController.AskDebugThreads;
begin
  if Assigned(FDebug) then
    FDebug.AskThreads;
end;

function TAppController.MoveLineAt(AIndex: Integer): UnicodeString;
begin
  Result := UTF8Decode(FMoveLines[AIndex]);
end;

procedure TAppController.ReadMoveLines;
begin
  FMoveLines := nil;
  if Assigned(FStore.Active) then
    FMoveLines := StringReplace(string(FStore.Active.Text), #13, '',
      [rfReplaceAll]).Split([#10]);
end;

procedure TAppController.AskNextPlaces;
begin
  if not Assigned(FDebug) then
    Exit;
  FDebug.AskPlaces;
  ReadMoveLines;
  FMoveIsElsewhere := Assigned(FStore.Active) and
    HasChangedSinceBuilt(FStore.Active.Path);
end;

function TAppController.MayMoveNextTo(ALine: Integer): Boolean;
var
  Line: Integer;
begin
  Result := Assigned(FDebug) and (FDebug.State = dcsStopped);
  if not Result or FMoveIsElsewhere or
    (FDebug.PlacesEpoch <> FDebug.StopEpoch) then
    Exit;
  Result := False;
  for Line in FDebug.Places.Lines do
    Result := Result or (Line = ALine);
  if not Result then
    Exit;
  Result := BeginsStatement(@MoveLineAt, Length(FMoveLines), ALine - 1);
  if Result and FDebug.Places.IsNarrow then
    Result := SameTryBlock(@MoveLineAt, Length(FMoveLines),
      FDebug.Stop.Line - 1, ALine - 1)
  else if Result then
    Result := SameHandler(@MoveLineAt, Length(FMoveLines),
      FDebug.Stop.Line - 1, ALine - 1);
end;

function TAppController.MoveNextStatement(const AFileName: string;
  ALine: Integer; AThread: Int64): Boolean;
var
  Frames: TTyDebugFrames;
  From: Integer;
  FromFile: string;
  IsHere: Boolean;
  Move_: TTyDebugMove;
begin
  Result := Assigned(FDebug) and (FDebug.State = dcsStopped);
  if not Result then
    Exit;
  if AThread = 0 then
    AThread := FDebug.Thread;
  From := 0;
  FromFile := '';
  if AThread = FDebug.Stop.ThreadId then
  begin
    From := FDebug.Stop.Line;
    FromFile := FDebug.Stop.FileName;
  end
  else if FDebug.FramesOf(AThread, Frames) and (Length(Frames) > 0) then
  begin
    From := Frames[0].Line;
    FromFile := Frames[0].FileName;
  end;
  IsHere := SameFileName(FromFile, AFileName);
  Result := (ALine > 0) and not (IsHere and (ALine = From));
  if not Result then
    Exit;
  if HasChangedSinceBuilt(AFileName) then
  begin
    FMoveRefusal := AppMessageMoveChanged;
    Exit;
  end;
  ReadMoveLines;
  if not BeginsStatement(@MoveLineAt, Length(FMoveLines), ALine - 1) then
  begin
    FMoveRefusal := AppMessageMoveInside;
    Exit;
  end;
  Move_ := Default(TTyDebugMove);
  Move_.FileName := AFileName;
  Move_.Line := ALine;
  Move_.CrossesTry := IsHere and not SameTryBlock(@MoveLineAt,
    Length(FMoveLines), From - 1, ALine - 1);
  Move_.CrossesHandler := IsHere and not SameHandler(@MoveLineAt,
    Length(FMoveLines), From - 1, ALine - 1);
  FDebug.MoveTo(Move_, AThread);
end;

procedure TAppController.KeepDebuggedTexts(const AExecutable: string);
var
  Shown: TTyDocument;
  Index: Integer;
begin
  FDebuggedFile := AExecutable;
  SetLength(FDebuggedTexts, FStore.Count);
  for Index := 0 to High(FDebuggedTexts) do
  begin
    Shown := FStore.Documents[Index];
    FDebuggedTexts[Index].Path := Shown.Path;
    FDebuggedTexts[Index].Text := Shown.Text;
    FDebuggedTexts[Index].IsBuilt := not Shown.Modified and
      (FileAge(Shown.Path) <= FileAge(AExecutable));
  end;
end;

function TAppController.HasChangedSinceBuilt(
  const AFileName: string): Boolean;
var
  Index: Integer;
  Kept: TTyDebuggedText;
begin
  Result := FileAge(AFileName) > FileAge(FDebuggedFile);
  for Index := 0 to FStore.Count - 1 do
    if SameFileName(FStore.Documents[Index].Path, AFileName) then
    begin
      Result := Result or FStore.Documents[Index].Modified;
      for Kept in FDebuggedTexts do
        if SameFileName(Kept.Path, AFileName) then
          Exit(not Kept.IsBuilt or
            (Kept.Text <> FStore.Documents[Index].Text));
    end;
end;

function TAppController.TakeMoveRefusal(out AReason: string): Boolean;
begin
  AReason := FMoveRefusal;
  FMoveRefusal := '';
  if AReason <> '' then
    Exit(True);
  Result := Assigned(FDebug) and (FDebug.MoveCount <> FMoveSeen);
  if not Result then
    Exit;
  FMoveSeen := FDebug.MoveCount;
  AReason := FDebug.MoveError;
  Result := AReason <> '';
end;

procedure TAppController.RefreshCallStack;
var
  Thread: Int64;
begin
  if not Assigned(FDebug) then
    Exit;
  case FDebug.State of
    dcsStopped:
      begin
        FCallStack.Build(FDebug.Threads, FDebug.Stop.ThreadId,
          FDebug.Thread, FDebugFrame, @FDebug.FramesOf);
        for Thread in FCallStack.Wanted do
          FDebug.AskStack(Thread);
      end;
    dcsStarting, dcsRunning:
      ;
  else
    FCallStack.Clear;
  end;
end;

function TAppController.DebugThreadName: string;
begin
  Result := '';
  if Assigned(FDebug) and (FDebug.State = dcsStopped) and
    (FDebug.Thread <> FDebug.Stop.ThreadId) then
    Result := FCallStack.NameOfThread(FDebug.Thread);
end;

function TAppController.BreakpointHits(const AFileName: string;
  ALine: Integer): Integer;
begin
  Result := 0;
  if Assigned(FDebug) then
    Result := FDebug.BreakpointHits(AFileName, ALine);
end;

function TAppController.PeekValue(const AExpression: string): Boolean;
begin
  Result := Assigned(FDebug) and (FDebug.State = dcsStopped);
  if Result then
    FDebug.Peek(AExpression, FDebugFrame);
end;

function TAppController.TakePeek(const AExpression: string;
  out AValue: TTyDebugVariable): Boolean;
begin
  AValue := Default(TTyDebugVariable);
  Result := Assigned(FDebug) and (FDebug.State = dcsStopped) and
    (AExpression <> '') and (FDebug.PeekedExpression = AExpression);
  if Result then
    AValue := FDebug.Peeked;
end;

function TAppController.GetDebugging: Boolean;
begin
  Result := Assigned(FDebug) and FDebug.Active;
end;

function TAppController.GetDebugState: TTyDebugClientState;
begin
  if Assigned(FDebug) then
    Result := FDebug.State
  else
    Result := dcsIdle;
end;

function TAppController.GetDebugThread: Int64;
begin
  Result := 0;
  if Assigned(FDebug) then
    Result := FDebug.Thread;
end;

function TAppController.GetDebugStopEpoch: Int64;
begin
  Result := 0;
  if DebugState = dcsStopped then
    Result := FDebug.StopEpoch;
end;

function TAppController.GetDebugStop: TTyDebugStop;
begin
  if Assigned(FDebug) then
    Result := FDebug.Stop
  else
    Result := Default(TTyDebugStop);
end;

function TAppController.GetDebugFrames: TTyDebugFrames;
begin
  if Assigned(FDebug) then
    Result := FDebug.Frames
  else
    Result := nil;
end;

function TAppController.GetDebugReason: string;
begin
  if Assigned(FDebug) then
    Result := FDebug.Reason
  else
    Result := '';
end;

function TAppController.GetDebugChanges: Integer;
begin
  if Assigned(FDebug) then
    Result := FDebug.Changes
  else
    Result := 0;
end;

procedure TAppController.ReadDebugOutput;
var
  Bytes: Int64;
  Chunk: UTF8String;
  Stream: TFileStream;
begin
  if (FDebugOutputPath = '') or not FileExists(FDebugOutputPath) then
    Exit;
  try
    Stream := TFileStream.Create(FDebugOutputPath,
      fmOpenRead or fmShareDenyNone);
  except
    Exit;
  end;
  try
    Bytes := Stream.Size - FDebugOutputRead;
    if Bytes <= 0 then
      Exit;
    if Bytes > ProcessReadLimitPerPollBytes then
      Bytes := ProcessReadLimitPerPollBytes;
    SetLength(Chunk, Bytes);
    Stream.Position := FDebugOutputRead;
    Bytes := Stream.Read(Chunk[1], Bytes);
    SetLength(Chunk, Bytes);
    Inc(FDebugOutputRead, Bytes);
  finally
    Stream.Free;
  end;
  if Chunk <> '' then
    FOutputChannels.View(tocRun).AppendText(Chunk, tooStandardOutput);
end;

procedure TAppController.PollDebugging;
var
  Frames: TTyDebugFrames;
  StoppedAt: TTyDebugStop;
begin
  if not Assigned(FDebug) then
    Exit;
  FDebug.Poll;
  FDebugValues.Poll;
  ReadDebugOutput;
  if FDebug.Changes = FDebugSeenChanges then
    Exit;
  FDebugSeenChanges := FDebug.Changes;
  RefreshCallStack;
  if FDebug.RunToFailures <> FDebugRunToSeen then
  begin
    FDebugRunToSeen := FDebug.RunToFailures;
    FDialogs.ReportMessage(Format(AppMessageRunToFailedFormat,
      [FDebug.RunToError]));
  end;
  case FDebug.State of
    dcsStopped:
      if FDebug.StopEpoch <> FDebugSeenEpoch then
      begin
        FDebugSeenEpoch := FDebug.StopEpoch;
        FDebugFrame := 0;
        StoppedAt := FDebug.Stop;
        if (StoppedAt.FileName <> '') and FileExists(StoppedAt.FileName) then
        begin
          if not Assigned(FStore.Active) or
            not SameFileName(FStore.Active.Path, StoppedAt.FileName) then
            OpenFile(StoppedAt.FileName);
          if Assigned(FStore.Active) and
            SameFileName(FStore.Active.Path, StoppedAt.FileName) then
            NavigateTo(StoppedAt.Line, 1);
        end;
        FDebugThreadWaits := 0;
        FDebug.RequestStack;
        FDebugFrameWaits := StoppedAt.Reason in [dsrException, dsrPause];
        if FDebugFrameWaits then
          Exit;
        FDebugValues.ShowFrame(0);
        FDebugValues.Poll;
      end
      else if FDebugFrameWaits then
      begin
        FDebugFrameWaits := Length(FDebug.Frames) = 0;
        if FDebugFrameWaits then
          Exit;
        SelectDebugFrame(FirstFrameWithSource);
        if FDebug.Stop.Reason = dsrPause then
          ShowDebugFramePlace;
      end
      else if (FDebugThreadWaits <> 0) and FDebug.FramesOf(
        FDebugThreadWaits, Frames) then
        SelectDebugThread(FDebugThreadWaits)
      else if FDebug.MoveCount <> FMoveValuesSeen then
      begin
        FMoveValuesSeen := FDebug.MoveCount;
        if FDebug.MoveError <> '' then
          FDebugValues.Refresh(False);
      end
      else if FDebug.SetCount <> FDebugSetSeen then
      begin
        FDebugSetSeen := FDebug.SetCount;
        if FDebug.SetError <> '' then
          FDialogs.ReportMessage(FDebug.SetError);
        FDebugValues.Refresh(False);
      end;
    dcsExited:
      if not FDebugReported then
      begin
        FDebugReported := True;
        ReadDebugOutput;
        FOutputChannels.View(tocRun).Flush;
        WriteQuietLine(tocRun, Format(AppOutputDebugExitedFormat,
          [FDebug.ExitCode]));
      end;
    dcsFailed:
      if not FDebugReported then
      begin
        FDebugReported := True;
        FDialogs.ReportMessage(FDebug.Reason);
      end;
  end;
end;

function TAppController.StartCompilerRunner(const APlan: TBuildPlan): Boolean;
begin
  FSetAside := Default(TTySetAside);
  if FArtifactPath <> '' then
  begin
    RemoveSetAsideCopies(FArtifactPath);
    FSetAside := SetAsideArtifact(FArtifactPath);
    if FSetAside.Path <> '' then
      WriteQuietLine(tocBuild, Format(AppOutputSetAsideFormat,
        [ExtractFileName(FArtifactPath), FSetAside.Path]))
    else if FSetAside.Failed then
      WriteQuietLine(tocBuild, FSetAside.Reason);
  end;
  WriteQuietLine(tocBuild, APlan.DisplayCommand);
  Result := StartRunner(APlan.ProcessSpec, tocBuild);
  if not Result then
    RestoreSetAsideArtifact;
end;

procedure TAppController.RestoreSetAsideArtifact;
begin
  if (FSetAside.Path <> '') and RestoreSetAside(FArtifactPath, FSetAside) then
    WriteQuietLine(tocBuild, Format(AppOutputSetAsideRestoredFormat,
      [ExtractFileName(FArtifactPath)]));
  FSetAside := Default(TTySetAside);
end;

function TAppController.BuildAll: Boolean;
var
  Group, Target: Integer;
  Path: string;
begin
  FBuildAllQueue := nil;
  FBuildAllNext := 0;
  FBuildAllInFlight := False;
  for Group := 0 to FGraph.GroupCount - 1 do
    for Target := 0 to FGraph.Groups[Group].TargetCount - 1 do
    begin
      Path := FGraph.Groups[Group].Targets[Target].Path;
      if Assigned(FindLoadedProject(Path)) then
      begin
        SetLength(FBuildAllQueue, Length(FBuildAllQueue) + 1);
        FBuildAllQueue[High(FBuildAllQueue)] := Path;
      end;
    end;
  if (Length(FBuildAllQueue) = 0) and Assigned(FProject) then
  begin
    SetLength(FBuildAllQueue, 1);
    FBuildAllQueue[0] := FProject.Path;
  end;
  Result := Length(FBuildAllQueue) > 0;
  if Result then
  begin
    ContinueBuildAll;
    Result := FBuildAllInFlight;
  end;
end;

procedure TAppController.ContinueBuildAll;
var
  Path: string;
begin
  FBuildAllInFlight := False;
  if FBuildAllNext >= Length(FBuildAllQueue) then
  begin
    FBuildAllQueue := nil;
    FBuildAllNext := 0;
    Exit;
  end;
  Path := FBuildAllQueue[FBuildAllNext];
  Inc(FBuildAllNext);
  if BuildProject(Path, biBuild) then
  begin
    FBuildAllInFlight := True;
    Inc(FBuildStepsStarted);
  end
  else
  begin
    FBuildAllQueue := nil;
    FBuildAllNext := 0;
  end;
end;

function TAppController.GroupListsPackage(const AName: string): Boolean;
var
  Group, Target: Integer;
  Path: string;
begin
  Result := False;
  for Group := 0 to FGraph.GroupCount - 1 do
    for Target := 0 to FGraph.Groups[Group].TargetCount - 1 do
    begin
      Path := FGraph.Groups[Group].Targets[Target].Path;
      if SameText(ExtractFileExt(Path), '.lpk') and
        SameText(ChangeFileExt(ExtractFileName(Path), ''), AName) then
        Exit(True);
    end;
end;

function TAppController.IsGroupTarget(const APath: string): Boolean;
var
  Target: Integer;
begin
  Result := GroupOf(APath, Target) >= 0;
end;

procedure TAppController.ClearGroupProblem(const APath: string);
var
  Index, Kept: Integer;
begin
  Kept := 0;
  for Index := 0 to High(FGroupProblemPaths) do
    if not SameProjectPath(FGroupProblemPaths[Index], APath) then
    begin
      FGroupProblemPaths[Kept] := FGroupProblemPaths[Index];
      FGroupProblemReasons[Kept] := FGroupProblemReasons[Index];
      Inc(Kept);
    end;
  SetLength(FGroupProblemPaths, Kept);
  SetLength(FGroupProblemReasons, Kept);
end;

function TAppController.FindLoadedPackage(const APath: string): TTyPackage;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to FGraph.PackageCount - 1 do
    if SameProjectPath(FGraph.Packages[Index].Path, APath) then
      Exit(FGraph.Packages[Index]);
end;

procedure TAppController.LoadDefaultPackages(AProject: TTyProject);
var
  Defaults: TStringList;
  ErrorReason: string;
  Index, Next: Integer;
  Loaded: TTyPackage;
  Names: TStringList;
begin
  if not Assigned(AProject) then
    Exit;
  Names := TStringList.Create;
  Defaults := TStringList.Create;
  try
    for Index := 0 to AProject.PackageCount - 1 do
    begin
      Names.Add(AProject.Packages[Index]);
      Defaults.Add(AProject.PackageDefaultPaths[Index]);
    end;
    Next := 0;
    while Next < Names.Count do
    begin
      if (Defaults[Next] <> '') and FileExists(Defaults[Next]) and
        not Assigned(FGraph.FindPackage(Names[Next])) and
        TTyLpkProvider.TryOpen(Defaults[Next], Loaded, ErrorReason) then
      begin
        FGraph.AddPackage(Loaded);
        for Index := 0 to Loaded.RequiredCount - 1 do
        begin
          Names.Add(Loaded.Required[Index]);
          Defaults.Add(Loaded.RequiredDefaultPaths[Index]);
        end;
      end;
      Inc(Next);
    end;
  finally
    Defaults.Free;
    Names.Free;
  end;
end;

function TAppController.PackageLinks: TTyPackageLinks;
var
  ConfigDirectory, Key, LazarusDirectory: string;
begin
  LazarusDirectory := DerivedLazarusDirectory(FToolchains.LocateLazBuild);
  ConfigDirectory := FPrimaryConfigPath;
  if ConfigDirectory = '' then
    ConfigDirectory := DefaultLazarusConfigDirectory;
  Key := LazarusDirectory + '|' + ConfigDirectory;
  if not Assigned(FPackageLinks) or (Key <> FPackageLinksKey) then
  begin
    FreeAndNil(FPackageLinks);
    FDependencies.Clear;
    FPackageLinks := TTyPackageLinks.Create(LazarusDirectory,
      ConfigDirectory);
    FPackageLinksKey := Key;
  end;
  Result := FPackageLinks;
end;

function TAppController.ResolveAnalysisPackage(const AName,
  ADefaultPath: string): TTyPackage;
var
  ErrorReason, Path: string;
  Found: Integer;
  Links: TTyPackageLinks;
begin
  Result := FGraph.FindPackage(AName);
  if Assigned(Result) then
    Exit;
  Links := PackageLinks;
  Found := FDependencies.IndexOf(AName);
  if Found >= 0 then
    Exit(TTyPackage(FDependencies.Objects[Found]));
  Path := ADefaultPath;
  if (Path = '') or not FileExists(Path) then
    Path := Links.Locate(AName);
  if (Path = '') or
    not TTyLpkProvider.TryOpen(Path, Result, ErrorReason) then
    Result := nil;
  FDependencies.AddObject(AName, Result);
end;

procedure TAppController.ReleaseActiveProject;
begin
  if not Assigned(FProject) then
    Exit;
  if IsGroupTarget(FProject.Path) then
  begin
    FProject := nil;
    Exit;
  end;
  FGraph.ExtractProject(FProject);
  FreeAndNil(FProject);
end;

function TAppController.BuildStepsStarted: QWord;
begin
  Result := FBuildStepsStarted;
end;

function TAppController.BuildContextProject: TTyProject;
begin
  Result := FindLoadedProject(ActiveBuildContext.ProjectPath);
  if not Assigned(Result) then
    Result := FProject;
end;

function TAppController.AnalysisProject: TTyProject;
var
  Index: Integer;
begin
  Result := FProject;
  if not Assigned(FStore.Active) then
    Exit;
  if Assigned(FProject) and
    (FProject.IndexOfUnitPath(FStore.Active.Path) >= 0) then
    Exit;
  for Index := 0 to FGraph.ProjectCount - 1 do
    if FGraph.Projects[Index].IndexOfUnitPath(FStore.Active.Path) >= 0 then
      Exit(FGraph.Projects[Index]);
end;

function TAppController.BuildAllRemaining: Integer;
begin
  Result := Length(FBuildAllQueue) - FBuildAllNext;
  if FBuildAllInFlight then
    Inc(Result);
end;

function TAppController.ActiveProjectPath: string;
begin
  Result := '';
  if Assigned(FProject) then
    Result := FProject.Path;
end;

function TAppController.OpenPackage(const APath: string): Boolean;
var
  ErrorReason: string;
  Package: TTyPackage;
begin
  if Assigned(FindLoadedPackage(APath)) then
    Exit(True);
  Result := TTyLpkProvider.TryOpen(APath, Package, ErrorReason);
  if not Result then
  begin
    FDialogs.ReportMessage(ErrorReason);
    Exit;
  end;
  FGraph.AddPackage(Package);
  Result := True;
end;

procedure TAppController.CloseProject;
begin
  if Assigned(FProject) and SameProjectPath(FProject.Path,
    FStartupProjectPath) then
    FStartupProjectPath := '';
  FLaunchAfterBuild := tlkNone;
  if Assigned(FProject) then
    FGraph.ExtractProject(FProject);
  FreeAndNil(FProject);
  ForgetArtifact;
  SetLength(FOutline, 0);
  Inc(FOutlineRevision);
  FOutlineForPath := '';
  FOutlineForVersion := 0;
  RenewAnalysisContext;
end;

function TAppController.StartRunner(const ASpec: TProcessSpec;
  AChannel: TTyOutputChannel): Boolean;
begin
  Result := False;
  FPendingOutput := nil;
  FOutputFlushedAt := 0;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(ASpec);
  except
    on E: Exception do
    begin
      ReleaseRunner;
      WriteQuietLine(AChannel, E.Message);
      FDialogs.ReportMessage(E.Message);
      Exit;
    end;
  end;
  Result := True;
end;

function TAppController.ResolveLaunchTarget(out AArtifact,
  ARoot: string): Boolean;
var
  Artifact, RunRoot, TargetPath: string;
  Target: TTyProject;
begin
  Result := False;
  AArtifact := '';
  ARoot := '';
  TargetPath := RunTargetPath;
  if TargetPath <> '' then
  begin
    Artifact := RecordedArtifact(TargetPath);
    Target := FindLoadedProject(TargetPath);
    if Artifact = '' then
    begin
      FDialogs.ReportMessage(AppMessageRunNeedsBuild + ' ' +
        AppMessageRunNeedsStartupBuild + ExtractFileName(TargetPath));
      Exit;
    end;
    if ModifiedUnitCountOf(Target) > 0 then
    begin
      FDialogs.ReportMessage(AppMessageRunStaleArtifact);
      Exit;
    end;
    if not FileExists(Artifact) then
    begin
      RecordArtifact(TargetPath, '');
      FDialogs.ReportMessage(AppMessageRunArtifactMissing + Artifact);
      Exit;
    end;
    if Assigned(Target) then
      RunRoot := Target.Root
    else
      RunRoot := ExtractFileDir(TargetPath);
  end
  else
  begin
    if not GetArtifactAvailable or not Assigned(FStore.Active) then
    begin
      FDialogs.ReportMessage(AppMessageRunNeedsBuild);
      Exit;
    end;
    if FStore.Active.Version <> FBuiltVersion then
    begin
      FDialogs.ReportMessage(AppMessageRunStaleArtifact);
      Exit;
    end;
    if not FileExists(FArtifactPath) then
    begin
      FArtifactPublished := False;
      FDialogs.ReportMessage(AppMessageRunArtifactMissing + FArtifactPath);
      Exit;
    end;
    Artifact := FArtifactPath;
    RunRoot := ExtractFileDir(FStore.Active.Path);
  end;
  AArtifact := Artifact;
  ARoot := RunRoot;
  Result := True;
end;

function TAppController.LaunchPlan(const AArtifact,
  ARoot: string): TRunPlan;
var
  Target: TTyProject;
begin
  Target := nil;
  if RunTargetPath <> '' then
    Target := FindLoadedProject(RunTargetPath);
  if Assigned(Target) then
    Result := TLocalRunPlanner.PlanProject(AArtifact, Target.Path,
      Target.Run)
  else
    Result := TLocalRunPlanner.Plan(AArtifact, ARoot);
end;

function TAppController.MayLaunch(const AArtifact, ARoot: string;
  out APlan: TRunPlan): Boolean;
begin
  APlan := LaunchPlan(AArtifact, ARoot);
  Result := APlan.Problem = '';
  if not Result then
    FDialogs.ReportMessage(APlan.Problem);
end;

function TAppController.Run: Boolean;
var
  HookRun: TTyTaskRun;
  Hooks: TTyLaunchHooks;
  Plan: TRunPlan;
  Artifact, RunRoot: string;
begin
  Result := False;
  if (FOperationState <> aosIdle) or (FHookPhase <> bhpNone) then
  begin
    FDialogs.ReportMessage(AppMessageRunWhileBusy);
    Exit;
  end;
  if Debugging then
  begin
    FDialogs.ReportMessage(AppMessageRunWhileDebugging);
    Exit;
  end;
  if not ResolveLaunchTarget(Artifact, RunRoot) or
    not MayLaunch(Artifact, RunRoot, Plan) then
    Exit;

  FLastExitCode := 0;
  FLastStopOutcome := psoNone;
  FExitObserved := False;
  FOutputChannels.View(tocRun).Clear;

  Hooks := FTaskStore.LaunchHooks;
  FPendingPostRun := Hooks.PostRunTask;
  if Hooks.PreLaunchTask <> '' then
  begin
    if not StartHookRun(Hooks.PreLaunchTask, AppMessageLaunchHookUnknown,
      HookRun, True, tocRun) then
      Exit;
    WriteCommandLine(tocRun, 'Pre-launch hook: ' + Hooks.PreLaunchTask);
    FPendingRunPlan := Plan;
    FHookPhase := bhpPreLaunch;
    FHookRun := HookRun;
    Result := True;
    Exit;
  end;
  WriteCommandLine(tocRun, Plan.DisplayCommand);

  if not StartRunner(Plan.ProcessSpec, tocRun) then
    Exit;
  FOperationState := aosRunning;
  Result := True;
end;

function TAppController.ResolveProfileProject(
  const AProfile: TTyLaunchProfile; AGraph: TTyWorkspaceGraph): string;
var
  Index: Integer;
begin
  if Assigned(AGraph) then
    for Index := 0 to AGraph.ProjectCount - 1 do
      if SameFileName(AGraph.Projects[Index].Path, AProfile.ProjectPath) then
        Exit(AGraph.Projects[Index].Root);
  if Assigned(FProject) and
    SameFileName(FProject.Path, AProfile.ProjectPath) then
    Exit(FProject.Root);
  if FileExists(AProfile.ProjectPath) then
    Exit(ExcludeTrailingPathDelimiter(
      ExtractFileDir(AProfile.ProjectPath)));
  Result := '';
end;

function TAppController.RunProfile(const AProfile: TTyLaunchProfile;
  AGraph: TTyWorkspaceGraph): Boolean;
var
  Candidate, ProjectDir, WorkDir: string;
  Plan: TRunPlan;
begin
  Result := False;
  if (FOperationState <> aosIdle) or (FHookPhase <> bhpNone) then
  begin
    FDialogs.ReportMessage(AppMessageRunWhileBusy);
    Exit;
  end;
  ProjectDir := ResolveProfileProject(AProfile, AGraph);
  if ProjectDir = '' then
  begin
    FDialogs.ReportMessage(AppMessageProfileProjectUnresolved +
      AProfile.ProjectPath);
    Exit;
  end;
  if AProfile.WorkingDirectory <> '' then
    WorkDir := ExpandFileName(AProfile.WorkingDirectory)
  else
    WorkDir := ProjectDir;
  Candidate := AProfile.Executable;
  if (ExtractFileDrive(Candidate) = '') and
    ((Candidate = '') or (Candidate[1] <> PathDelim)) then
    Candidate := IncludeTrailingPathDelimiter(WorkDir) + Candidate;
  Candidate := ExpandFileName(Candidate);
  if not FileExists(Candidate) then
  begin
    FDialogs.ReportMessage(AppMessageProfileExecutableMissing + Candidate);
    Exit;
  end;

  FLastExitCode := 0;
  FLastStopOutcome := psoNone;
  FExitObserved := False;
  FOutputChannels.View(tocRun).Clear;

  Plan := TLocalRunPlanner.PlanCommand(Candidate, AProfile.Arguments,
    WorkDir);
  WriteCommandLine(tocRun, Plan.DisplayCommand);

  if not StartRunner(Plan.ProcessSpec, tocRun) then
    Exit;
  FOperationState := aosRunning;
  Result := True;
end;

function TAppController.Stop: Boolean;
var
  Index: Integer;
  Needed: Boolean;
begin
  Result := False;
  if not CanStop then
    Exit;
  Needed := False;
  if Assigned(FRunner) and ((FOperationState = aosBuilding) or
    (FOperationState = aosRunning)) then
  begin
    FStoppingFrom := FOperationState;
    FOperationState := aosStopping;
    FRunner.RequestStop;
    Needed := True;
  end;
  for Index := 0 to High(FTerminals) do
    if FTerminals[Index].IsRunning then
    begin
      FTerminals[Index].Close;
      Needed := True;
    end;
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running then
    begin
      FTaskRuns[Index].RequestStop;
      Needed := True;
    end;
  if Needed and (Length(FPendingPlan) > 0) then
  begin
    FPendingPlanStopped := True;
    ClearPendingRestart;
  end;
  Result := Needed;
end;

procedure TAppController.HandleChunk(Sender: TObject; const AText: UTF8String;
  AIsStdErr: Boolean);
var
  Last: Integer;
begin
  if AText = ProcessTruncationMarker then
    Exit;
  Last := High(FPendingOutput);
  if (Last >= 0) and (FPendingOutput[Last].IsStdErr = AIsStdErr) then
    FPendingOutput[Last].Text := FPendingOutput[Last].Text + AText
  else
  begin
    SetLength(FPendingOutput, Last + 2);
    FPendingOutput[Last + 1].Text := AText;
    FPendingOutput[Last + 1].IsStdErr := AIsStdErr;
  end;
  if GetTickCount64 - FOutputFlushedAt >= OutputPaceMs then
    FlushPendingOutput;
end;

procedure TAppController.FlushPendingOutput;
var
  Index: Integer;
begin
  FOutputFlushedAt := GetTickCount64;
  for Index := 0 to High(FPendingOutput) do
    if FPendingOutput[Index].IsStdErr then
      FOutputChannels.View(OperationChannel).AppendText(
        FPendingOutput[Index].Text, tooStandardError)
    else
      FOutputChannels.View(OperationChannel).AppendText(
        FPendingOutput[Index].Text, tooStandardOutput);
  FPendingOutput := nil;
end;

procedure TAppController.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExitObserved := True;
  FLastExitCode := AExitCode;
end;

procedure TAppController.CompleteOperation;
var
  FinishedBuild: Boolean;
  FinishedRun: Boolean;
begin
  FExitObserved := False;
  if Assigned(FRunner) then
    FLastStopOutcome := FRunner.StopOutcome;
  FlushPendingOutput;
  FOutputChannels.View(OperationChannel).Flush;
  FinishedBuild := InterruptedOperation = aosBuilding;
  FinishedRun := InterruptedOperation = aosRunning;
  if FinishedBuild then
  begin
    FBuildSucceeded := FLastExitCode = 0;
    RestoreSetAsideArtifact;
    FArtifactPublished := (FArtifactPath <> '') and FileExists(FArtifactPath);
    if FBuildSucceeded and FArtifactPublished and
      (FRunningExecutable <> '') and
      SameFileName(ExpandFileName(FArtifactPath),
      ExpandFileName(FRunningExecutable)) then
      FRelaunchAvailable := True;
    if FBuildingProjectPath <> '' then
    begin
      if FBuildSucceeded and FArtifactPublished then
        RecordArtifact(FBuildingProjectPath, FArtifactPath)
      else
        RecordArtifact(FBuildingProjectPath, '');
    end;
  end;
  WriteQuietLine(OperationChannel,
    CompletionText(InterruptedOperation, FLastExitCode));
  FOperationState := aosIdle;
  ReleaseRunner;
  if FinishedBuild then
    StartPostBuildHook
  else if FinishedRun then
    StartPostRunHook;
end;

procedure TAppController.AbandonOperation;
begin
  FExitObserved := False;
  FLastStopOutcome := psoDeadlineExceeded;
  FlushPendingOutput;
  FOutputChannels.View(OperationChannel).Flush;
  if InterruptedOperation = aosBuilding then
    RestoreSetAsideArtifact;
  WriteQuietLine(OperationChannel, AbandonmentText(InterruptedOperation));
  FOperationState := aosIdle;
  ReleaseRunner;
  FDialogs.ReportMessage(AppMessageStopDeadlineExceeded);
end;

procedure TAppController.ReleaseRunner;
begin
  if not Assigned(FRunner) then
    Exit;
  FlushPendingOutput;
  FRunner.SetOnChunk(nil);
  FRunner.SetOnExit(nil);
  FRunner := nil;
end;

procedure TAppController.StopActiveOperation;
var
  Deadline: QWord;
  Index: Integer;
begin
  for Index := 0 to High(FTerminals) do
    if FTerminals[Index].IsRunning then
      FTerminals[Index].Close;
  for Index := 0 to High(FTaskRuns) do
    if FTaskRuns[Index].Running then
      if FTaskRuns[Index].Task.AllowDetached then
        FTaskRuns[Index].Detach
      else
        FTaskRuns[Index].RequestStop;
  if not Assigned(FRunner) then
    Exit;
  if FRunner.IsRunning then
  begin
    if FOperationState <> aosStopping then
      FRunner.RequestStop;
    Deadline := GetTickCount64 + ControllerShutdownDeadlineMs;
    while FRunner.IsRunning and
      (FRunner.StopOutcome <> psoDeadlineExceeded) and
      (GetTickCount64 < Deadline) do
    begin
      FRunner.Poll;
      Sleep(ControllerShutdownPollMs);
    end;
  end;
  FOperationState := aosIdle;
  ReleaseRunner;
end;

procedure TAppController.Poll;
var
  Key: string;
begin
  if Assigned(FLanguage) then
  begin
    Key := AnalysisKey;
    if (Key <> '') and not SameProjectPath(Key, FAnalysisKey) then
      RebuildAnalysisContext;
    if TypingHasSettled then
    begin
      SynchroniseMirrors;
      RefreshOutlineIfStale;
    end;
    FLanguage.Poll;
  end;
  FollowMarks;
  FollowSymbols;
  PollDebugging;
  PollDocClient;
  PollFpdocBuilds;
  PollTerminals;
  PollTaskRuns;
  if FBuildAllInFlight and (FOperationState = aosIdle) and
    (FHookPhase = bhpNone) then
  begin
    if FBuildSucceeded then
      ContinueBuildAll
    else
    begin
      FBuildAllInFlight := False;
      FBuildAllQueue := nil;
      FBuildAllNext := 0;
    end;
  end;
  PollProjectFile;
  ContinueLaunch;
  if not Assigned(FRunner) then
    Exit;
  FRunner.Poll;
  if (Length(FPendingOutput) > 0) and
    (GetTickCount64 - FOutputFlushedAt >= OutputPaceMs) then
    FlushPendingOutput;
  if FExitObserved then
    CompleteOperation
  else if (FOperationState = aosStopping) and
    (FRunner.StopOutcome = psoDeadlineExceeded) then
    AbandonOperation;
end;

function TAppController.NavigateTo(ALine, AColumn: Integer): Boolean;
begin
  Result := Assigned(FStore.Active);
  if Result then
    NavigateEditorTo(ALine, AColumn);
end;

function TextLineCount(const AText: UnicodeString): Integer;
var
  Index: Integer;
begin
  Result := 1;
  Index := 1;
  while Index <= Length(AText) do
  begin
    if AText[Index] = #13 then
    begin
      Inc(Result);
      if (Index < Length(AText)) and (AText[Index + 1] = #10) then
        Inc(Index);
    end
    else if AText[Index] = #10 then
      Inc(Result);
    Inc(Index);
  end;
end;

function TAppController.NavigateToLocation(const APath: string;
  ALine, AColumn: Integer): Boolean;
var
  Line, LastLine: Integer;
begin
  Result := False;
  if APath = '' then
    Exit;
  if not (Assigned(FStore.Active) and SameFileName(FStore.Active.Path, APath)) then
    if not LoadDocumentForNavigation(APath) then
      Exit;
  if not Assigned(FStore.Active) then
    Exit;
  LastLine := TextLineCount(FStore.Active.Text);
  Line := ALine;
  if Line > LastLine then
    Line := LastLine;
  if Line < 1 then
    Line := 1;
  NavigateEditorTo(Line, AColumn);
  Result := True;
end;

function TAppController.NavigateDiagnostic(ARow: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  DiagnosticPath: string;
begin
  Result := False;
  if not Assigned(FStore.Active) and not Assigned(FProject) then
    Exit;
  if not FOutputChannels.View(FOutputChannels.Shown).TryDiagnosticAt(ARow,
    Diagnostic) then
    Exit;
  DiagnosticPath := Diagnostic.FileName;
  if DiagnosticPath = '' then
    Exit;
  if not IsRootedPath(DiagnosticPath) then
  begin
    if Assigned(FProject) then
      DiagnosticPath := IncludeTrailingPathDelimiter(FProject.Root) +
        DiagnosticPath
    else
      DiagnosticPath := IncludeTrailingPathDelimiter(
        ExtractFileDir(FStore.Active.Path)) + DiagnosticPath;
  end;
  DiagnosticPath := ExpandFileName(DiagnosticPath);
  if not Assigned(FStore.Active) or
    not SameFileName(DiagnosticPath, FStore.Active.Path) then
  begin
    if not FileExists(DiagnosticPath) then
      Exit;
    try
      FStore.Open(DiagnosticPath);
    except
      on E: Exception do
      begin
        FDialogs.ReportMessage(AppMessageOpenFailed + DiagnosticPath +
          ': ' + E.Message);
        Exit;
      end;
    end;
    FLastOpenReason := orNavigation;
    if not ActivateDocument(FStore.IndexOfPath(DiagnosticPath)) then
      Exit;
  end;
  GoToCompilerPlace(Diagnostic.Line, Diagnostic.Column);
  Result := True;
end;

function TAppController.NavigateDiagnosticRecord(
  const ADiagnostic: TCompilerDiagnostic): Boolean;
var
  DiagnosticPath: string;
begin
  Result := False;
  if not Assigned(FStore.Active) and not Assigned(FProject) then
    Exit;
  DiagnosticPath := ADiagnostic.FileName;
  if DiagnosticPath = '' then
    Exit;
  if not IsRootedPath(DiagnosticPath) then
  begin
    if Assigned(FProject) then
      DiagnosticPath := IncludeTrailingPathDelimiter(FProject.Root) +
        DiagnosticPath
    else
      DiagnosticPath := IncludeTrailingPathDelimiter(
        ExtractFileDir(FStore.Active.Path)) + DiagnosticPath;
  end;
  DiagnosticPath := ExpandFileName(DiagnosticPath);
  if not Assigned(FStore.Active) or
    not SameFileName(DiagnosticPath, FStore.Active.Path) then
  begin
    if not FileExists(DiagnosticPath) then
      Exit;
    try
      FStore.Open(DiagnosticPath);
    except
      on E: Exception do
      begin
        FDialogs.ReportMessage(AppMessageOpenFailed + DiagnosticPath +
          ': ' + E.Message);
        Exit;
      end;
    end;
    FLastOpenReason := orNavigation;
    if not ActivateDocument(FStore.IndexOfPath(DiagnosticPath)) then
      Exit;
  end;
  GoToCompilerPlace(ADiagnostic.Line, ADiagnostic.Column);
  Result := True;
end;

function TAppController.NavigateTaskDiagnostic(const ATaskName: string;
  ADiagnosticIndex: Integer): Boolean;
var
  Diagnostic: TTyTaskDiagnostic;
  DiagnosticPath: string;
  FoundAt, Index: Integer;
begin
  Result := False;
  FoundAt := -1;
  for Index := High(FTaskRuns) downto 0 do
    if SameText(FTaskRuns[Index].Task.Name, ATaskName) then
    begin
      FoundAt := Index;
      Break;
    end;
  if FoundAt < 0 then
  begin
    FDialogs.ReportMessage(AppMessageTaskNoRecordedRun + ATaskName);
    Exit;
  end;
  if (ADiagnosticIndex < 0) or
    (ADiagnosticIndex >= Length(FTaskRuns[FoundAt].Diagnostics)) then
    Exit;
  Diagnostic := FTaskRuns[FoundAt].Diagnostics[ADiagnosticIndex];
  DiagnosticPath :=
    TargetMappedDiagnosticPath(FTaskRuns[FoundAt].Task, Diagnostic.FileName);
  if DiagnosticPath = '' then
    Exit;
  if not Assigned(FStore.Active) and not Assigned(FProject) then
    Exit;
  if not IsRootedPath(DiagnosticPath) then
  begin
    if Assigned(FProject) then
      DiagnosticPath := IncludeTrailingPathDelimiter(FProject.Root) +
        DiagnosticPath
    else
      DiagnosticPath := IncludeTrailingPathDelimiter(
        ExtractFileDir(FStore.Active.Path)) + DiagnosticPath;
  end;
  DiagnosticPath := ExpandFileName(DiagnosticPath);
  if not Assigned(FStore.Active) or
    not SameFileName(DiagnosticPath, FStore.Active.Path) then
  begin
    if not FileExists(DiagnosticPath) then
      Exit;
    try
      FStore.Open(DiagnosticPath);
    except
      on E: Exception do
      begin
        FDialogs.ReportMessage(AppMessageOpenFailed + DiagnosticPath +
          ': ' + E.Message);
        Exit;
      end;
    end;
    FLastOpenReason := orNavigation;
    if not ActivateDocument(FStore.IndexOfPath(DiagnosticPath)) then
      Exit;
  end;
  GoToCompilerPlace(Diagnostic.Line, Diagnostic.Column);
  Result := True;
end;

end.
