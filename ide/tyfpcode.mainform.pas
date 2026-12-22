unit tyfpcode.mainform;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, ExtCtrls, StdCtrls, Graphics, Menus, LCLType,
  tyControls.Notification, tyControls.Alert, tyControls.ValueListEditor,
  tyfpcode.ui.designcanvas, tyfpcode.design.scene,
  tyControls.Form, tyControls.Panel, tyControls.Button, tyControls.GlyphButtons,
  tyControls.Menu, tyControls.Edit, tyControls.ComboBox, tyControls.ListBox,
  tyControls.Splitter, tyControls.StatusBar, tyControls.Memo,
  tyControls.ActivityIndicator, tyControls.Types,
  tyControls.ToolWindows, tyControls.ToolWindows.Manager, tyControls.TreeView,
  tyControls.Icons.Lucide, tyControls.PageControl, tyControls.TabSheet,
  ATSynEdit, ATSynEdit_Carets, ATSynEdit_Bookmarks, ATStringProc,
  tyfpcode.app.controller, tyfpcode.lang.protocol, tyfpcode.app.recovery,
  tyfpcode.app.startcenter, tyfpcode.app.commandcenter,
  tyfpcode.app.operations, tyfpcode.app.notifications,
  tyfpcode.app.keybindings, tyfpcode.app.presentation,
  tyfpcode.create.manifest, tyfpcode.doc.explorer, tyfpcode.doc.help,
  tyfpcode.core.buildcontext, tyfpcode.core.find, tyfpcode.core.journal,
  tyfpcode.core.launchprofile, tyfpcode.core.session,
  tyfpcode.core.settings, tyfpcode.core.toolchainregistry,
  tyfpcode.core.workspace, tyfpcode.core.workspacesearch,
  tyfpcode.core.process, tyfpcode.core.backgroundstart,
  tyfpcode.core.documentstore, tyfpcode.core.workspaceedit,
  tyfpcode.core.document,
  tyfpcode.ops.shutdown,
  tyfpcode.design.client, tyfpcode.design.protocol,
  tyfpcode.design.session, tyfpcode.design.transaction,
  tyfpcode.design.history, tyfpcode.design.selection,
  tyfpcode.design.catalog, tyfpcode.design.events,
  tyfpcode.design.structure,
  tyfpcode.term.session,
  tyfpcode.term.tabs,
  tyfpcode.term.tools,
  tyfpcode.vcs.merge, tyfpcode.vcs.snapshot,
  tyfpcode.vcs.backgroundrefresh,
  tyfpcode.multiview.registry,
  tyfpcode.multiview.adapter,
  tyfpcode.ui.apiexplorerview, tyfpcode.ui.apiexplorerframe, tyfpcode.ui.theme,
  tyfpcode.ui.highlight, tyfpcode.app.editortabs, tyControls.TabSet,
  tyControls.TabStrip,
  tyfpcode.ui.welcomeframe, tyfpcode.app.welcomepage, tyfpcode.core.capability,
  tyControls.Segmented, tyControls.Breadcrumb,
  tyfpcode.app.breadcrumb,
  tyControls.ListView, tyfpcode.core.listsurface,
  tyfpcode.ui.listsurface, tyfpcode.ui.completionview,
  tyControls.Popover, tyfpcode.app.quickpick, tyfpcode.ui.quickpickframe,
  tyfpcode.ui.mergeframe, tyfpcode.ui.outlineview, tyfpcode.ui.outlineframe, tyfpcode.ui.explorerframe,
  tyfpcode.ui.explorersectionsframe, tyfpcode.ui.searchframe,
  tyfpcode.ui.debugframe, tyfpcode.debug.client, tyfpcode.debug.payload,
  tyfpcode.ui.problemsframe, tyfpcode.ui.problemsview, tyfpcode.core.treesurface,
  tyfpcode.ui.sourcecontrolframe, tyfpcode.ui.projectsframe, tyfpcode.core.project,
  tyfpcode.ui.projectview,
  tyfpcode.ui.renameframe, tyfpcode.ui.refactorpreview,
  tyfpcode.ui.refactorpreviewframe, tyfpcode.ui.searchview,
  tyfpcode.ui.sourcecontrolview, tyfpcode.ui.coveredpaint, tyfpcode.ui.tasksview,
  tyfpcode.ui.warmwindows,
  tyfpcode.ui.tasksframe,
  tyfpcode.ui.newitemflow, tyfpcode.ui.exportflow, tyfpcode.ui.deployflow,
  tyfpcode.create.snippet, tyfpcode.ui.snippetkeys,
  tyfpcode.ui.designerview, tyfpcode.ui.designinspector,
  tyfpcode.ui.testview, tyfpcode.ui.diagview,
  tyfpcode.ui.extview, tyfpcode.ui.extsdkview, tyfpcode.ui.opsview, tyfpcode.ui.layout,
  tyfpcode.build.outputsurface, tyfpcode.build.outputchannels,
  tyfpcode.ui.outputview, tyfpcode.ui.problems, tyfpcode.ui.quickfix,
  tyfpcode.build.diagnostics,
  tyfpcode.ui.splitview, tyfpcode.ui.changebarframe,
  tyfpcode.app.externalchange,
  tyfpcode.core.startcentersurface, tyfpcode.ui.startcenterview, tyfpcode.ui.terminalkeys,
  tyfpcode.ui.operations,
  tyfpcode.ui.notificationsframe, tyfpcode.ui.tabbody,
  tyfpcode.ui.keybindings, tyControls.Painter, BGRABitmap,
  tyfpcode.test.debuglink;

type
  TTyShippedCommands = array[0..27] of string;

  TTyDocumentTabState = record
    Modified: Boolean;
    Preview: Boolean;
    Hint: string;
    TextColor: TTyColor;
  end;

  TTyDocumentTabStates = array of TTyDocumentTabState;

  TTyRenameStep = (rsNone, rsApply, rsPreview, rsCancel);

  TTyChangeStep = (cbsNone, cbsMerge, cbsReload, cbsKeep);

  TTyDesignerPendingCommit = record
    Correlation: Int64;
    LabelText: string;
    BaseVersion: Int64;
    BeforeText: string;
    Component: string;
  end;

  TMainForm = class(TTyForm)
    AppTitleBar: TTyTitleBar;
    CommandCenterButton: TTyButton;
    ToggleSideBarButton: TTySpeedButton;
    TogglePanelButton: TTySpeedButton;
    ToggleRightBarButton: TTySpeedButton;
    Surface: TTyFormSurface;
    procedure CommandCenterButtonClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure ToggleSideBarButtonClick(Sender: TObject);
    procedure TogglePanelButtonClick(Sender: TObject);
    procedure ToggleRightBarButtonClick(Sender: TObject);
  private
    FCodeHost: TTyPanel;
    FDocumentTabs: TTyTabSet;
    FDocumentTabsBusy: Boolean;
    FDocumentTabStates: TTyDocumentTabStates;
    FChangedOnDisk: TStringList;
    FEditorTabs: TTyEditorTabs;
    FDocumentTabMenu: TTyPopupMenu;
    FManageMenu: TTyPopupMenu;
    FStripClickPending: Boolean;
    FContextTab: Integer;
    FTerminalPages: TTyPageControl;
    FTerminalPagesBusy: Boolean;
    FFindBar: TTyPanel;
    FFindColumn: Integer;
    FFindEdit: TTyEdit;
    FFindLine: Integer;
    FFindNeedle: string;
    FFindNextButton: TTyButton;
    FFindPath: string;
    FFinder: TTyFinder;
    FJournal: TTyJournal;
    FRecoveryModel: TTyRecoveryModel;
    FRecoveryNotificationId: string;
    FRecoveryPending: Boolean;
    FRecoveryReveal: Boolean;
    FRecoveryWelcomeRequested: Boolean;
    FSession: TTySession;
    FWorkspace: TTyWorkspace;
    FCodeEditor: TATSynEdit;
    FSecondEditor: TATSynEdit;
    FThirdEditor: TATSynEdit;
    FPaintedEditorSizes: array[0..2] of TPoint;
    FSecondHost: ITySplitHostSurface;
    FThirdHost: ITySplitHostSurface;
    FSplitKey: string;
    FOutputMemo: TTyMemo;
    FOutputView: TTyOutputView;
    FOutputChannels: TTyOutputChannels;
    FOutputChannelCombo: TTyComboBox;
    FSyncingOutputChannel: Boolean;
    FProblems: TTyProblemsProjection;
    FQuickFixes: TTyProblemQuickFixRegistry;
    FProblemsFilter: TCompilerDiagnosticSeverities;
    FProblemsProjectOnly: Boolean;
    FProblemsBuildContextOnly: Boolean;
    FProblemsProducerOnly: Boolean;
    FProblemsProducerName: string;
    FProblemsLifecycleOnly: Boolean;
    FProblemsLifecycleName: string;
    FProblemsFrame: TTyProblemsFrame;
    FMultilineAccumulator: TBoundedMultilineMatcher;
    FMultilinePattern: string;
    FMultilineBound: Integer;
    FProblemsBuiltRows: Integer;
    FProblemsSignature: string;
    FProblemsRenderedAt: QWord;
    FRelaunchOffered: Boolean;
    FRelaunchRequested: Boolean;
    FRelaunching: Boolean;
    FOutputSplitter: TTySplitter;
    FProjectsFrame: TTyProjectsFrame;
    FProjectSplitter: TTySplitter;
    FProjectView: TTyProjectView;
    FRenameAwaiting: TTyRenameStep;
    FRenameClosing: Boolean;
    FRenameColumn: Integer;
    FRenameFrame: TTyRenameFrame;
    FRenameLine: Integer;
    FRenameOldName: string;
    FRenamePopover: TTyReadyPopover;
    FRenameTextPath: string;
    FRenameText: UnicodeString;
    FRenameWanted: TTyRenameStep;
    FChangeBar: TTyChangeBarFrame;
    FChangeShown: TTyExternalChange;
    FChangeShownModified: Boolean;
    FChangeWanted: TTyChangeStep;
    FRefactorPreviewDropWanted: Boolean;
    FRefactorPreviewFrame: TTyRefactorPreviewFrame;
    FRefactorPreviewWin: TTyToolWindow;
    FSearchFrame: TTySearchFrame;
    FSearchView: TTySearchView;
    FSearchedNeedle: UnicodeString;
    FSearchNoticeAt: QWord;
    FOutlineFrame: TTyOutlineFrame;
    FFilesFrame: TTyExplorerFrame;
    FFilesFolder: string;
    FSeenBuildSteps: QWord;
    FOutlineView: TTyOutlineView;
    FOutlineKey: string;
    FCompletionDismiss: Boolean;
    FCompletionActivated: Boolean;
    FCompletionItems: TTyLangItems;
    FCompletionLine: Integer;
    FCompletionList: TTyListView;
    FCompletionPrefix: string;
    FCompletionStart: Integer;
    FCompletionSurface: TTyListViewSurface;
    FCompletionSurfaceRef: ITyListSurface;
    FCompletionView: TTyCompletionView;
    FSnippetCatalog: TTySnippetCatalog;
    FSnippetKeys: TTySnippetKeyAdapter;
    FTerminalSession: TTyTerminalSession;
    FTerminalTranscript: UTF8String;
    FTerminalWasOpen: Boolean;
    FTerminalBehindConPty: Boolean;
    FToolchainAnnounced: Boolean;
    FTerminalTabs: TTyTerminalTabList;
    FTerminalNewButton: TTySpeedButton;
    FTerminalCloseButton: TTySpeedButton;
    FTerminalRenameEdit: TTyEdit;
    FTerminalRenameButton: TTySpeedButton;
    FTasksFrame: TTyTasksFrame;
    FTasksView: TTyTasksView;
    FTasksKey: string;
    FTaskPick: string;
    FSourceControlFrame: TTySourceControlFrame;
    FSourceControlView: TTySourceControlView;
    FSourceSnapshot: TTyRepositorySnapshot;
    FSourceKey: string;
    FSourceRefresh: TTyBackgroundRefresh;
    FMergeFrame: TTyMergeFrame;
    FNewItemFrame: TTyNewItemFlowFrame;
    FExportFrame: TTyExportFlowFrame;
    FMergeClosePath: string;
    FDeployFrame: TTyDeployFlowFrame;
    FExplorerFrame: TTyApiExplorerFrame;
    FExplorerView: TTyApiExplorerView;
    FExplorerRevision: Int64;
    FLayout: TTyLayoutModel;
    FDialogs: ITyAppDialogs;
    FStatusBar: TTyStatusBar;
    FStatusProblems: string;
    FStatusActivity: string;
    FStatusPanelItems: array of TTyStatusItem;
    FStatusIndicator: TTyActivityIndicator;
    FStatusLeftCount: Integer;
    FPollTimer: TTimer;
    FController: TAppController;
    FRegistry: TTyToolchainRegistry;
    FSettings: TTyUserSettings;
    FWelcomeFrame: TTyWelcomeFrame;
    FTabBodies: TTyTabBodies;
    FModuleBar: TTyPanel;
    FEditorToolbar: TTyPanel;
    FCodeBreadcrumb: TTyBreadcrumb;
    FSplitEditorButton: TTySpeedButton;
    FCrumbChain: TTyLangItems;
    FCrumbKey: string;
    FModuleSwitch: TTySegmented;
    FSyncedDocumentPath: string;
    FSyncedFocusRevision: QWord;
    FStartCenterModel: TTyStartCenterModel;
    FStartCenterRevision: QWord;
    FWelcomeRecent: array of string;
    FWelcomeKey: string;
    FStartCenterView: TTyStartCenterView;
    FDesignHost: TTyPanel;
    FDesignCanvas: TTyDesignCanvasFrame;
    FDesignInspectorGrid: TTyValueListEditor;
    FDesignActions: TTyPanel;
    FDesignRestartButton: TTyButton;
    FDesignPreviousButton: TTyButton;
    FDesignSafeButton: TTyButton;
    FDesignEventButton: TTyButton;
    FDesignRenameButton: TTyButton;
    FDesignMemo: TTyMemo;
    FDesignView: TTyDesignerView;
    FTestView: TTyTestView;
    FDiagView: TTyDiagView;
    FExtView: TTyExtView;
    FExtSdkView: TTyExtSdkView;
    FOpsView: TTyOpsView;
    FShutdownReport: string;
    FTestDebugLink: TTyTestDebugLink;
    FDesignerSession: TTyDesignerSession;
    FDesignerClient: TTyDesignerClient;
    FDesignerProcesses: ITyProcessFactory;
    FDesignerBaseProfileKey: string;
    FDesignerLoadStarted: QWord;
    FAnswerTimer: TTimer;
    FPollWanted: Boolean;
    FDesignAnswerTimer: TTimer;
    FShownTab: string;
    FDesignerSessionId: string;
    FDesignerHostPath: string;
    FDesignerPasPath: string;
    FDesignerLfmPath: string;
    FDesignerSettledPath: string;
    FDesignerSettledStamp: TTyDiskStamp;
    FDesignerSettledText: string;
    FDesignerFormName: string;
    FDesignerLfmVersion: Int64;
    FDesignerOpenId: Int64;
    FDesignerRestartsSeen: Integer;
    FDesignerKey: string;
    FDesignerLfmStore: TTyDocumentStore;
    FSafeActiveKey: string;
    FSafeMinimalKey: string;
    FSafeFailingClass: string;
    FSafeFailingPackage: string;
    FSafeLoadDetail: string;
    FSafeLogPath: string;
    FDesignerTransaction: TTyDesignerTransaction;
    FDesignerHistory: TTyDesignerHistory;
    FDesignerSelection: TTyDesignerSelectionModel;
    FDesignerCatalog: TTyDesignerCatalog;
    FDesignerInspector: TTyDesignerInspectorView;
    FDesignerStructure: TTyDesignerStructure;
    FDesignerEvents: TTyDesignerEventList;
    FDesignerHasEvents: Boolean;
    FDesignerPending: array of TTyDesignerPendingCommit;
    FToolchains: ITyToolchainSource;
    FCenterRegistry: TTyCommandRegistry;
    FCenterEngine: TTyCommandCenter;
    FCenterItems: TTyCenterItems;
    FQuickPick: TTyReadyPopover;
    FQuickPickFrame: TTyQuickPickFrame;
    FQuickPickList: TTyQuickPickList;
    FQuickPickItems: TTyPickItems;
    FQuickPickInvokeWanted: Boolean;
    FQuickPickCloseWanted: Boolean;
    FQuickPickOpenedFrom: TWinControl;
    FOperations: TTyOperationCenter;
    FNotifications: TTyNotificationCenter;
    FNotificationProducer: TTyNotificationProducer;
    FOpenOperationId: string;
    FOpenOperationKind: TAppOperationState;
    FNotificationsFrame: TTyNotificationsFrame;
    FNotificationsPopover: TTyReadyPopover;
    FWarmer: TTyWindowWarmer;
    FLayoutUnsaved: Boolean;
    FLayoutRefused: Boolean;
    FLayoutWriteAt: QWord;
    FNotificationsOpenedFrom: TWinControl;
    FNotificationsShown: TTyNotifications;
    FToasts: TTyToastCenter;
    FToastCards: TList;
    FClosedToasts: TList;
    FKeybindings: TTyKeybindingRegistry;
    FLeftBar: TTyToolWindowBar;
    FRightBar: TTyToolWindowBar;
    FEditorHost: TTyPanel;
    FBottomBar: TTyToolWindowBar;
    FBottomBarBusy: Boolean;
    FToolWindowsLoading: Boolean;
    FToolMgr: TTyToolWindowManager;
    FToolImages: TTyLucideImageList;
    FProjectWin: TTyToolWindow;
    FExplorerSections: TTyExplorerSectionsFrame;
    FDefaultSectionLayout: string;
    FFilesWin: TTyToolWindow;
    FSearchWin: TTyToolWindow;
    FOutputWin: TTyToolWindow;
    FProblemsWin: TTyToolWindow;
    FTerminalWin: TTyToolWindow;
    FTasksWin: TTyToolWindow;
    FSourceControlWin: TTyToolWindow;
    FDebugWin: TTyToolWindow;
    FDefinitionLink: Boolean;
    FDefinitionLinkLength: Integer;
    FDefinitionLinkLine: Integer;
    FDefinitionLinkStart: Integer;
    FDebugFrame: TTyRunDebugFrame;
    FDebugMarks: string;
    FDebugViewChanges: Integer;
    FDebugViewState: TTyDebugClientState;
    FTerminalControl: TControl;
    FTerminalLastLinkReport: string;
    FTerminalLastLinkOpen: string;
    FTerminalLastLinkLocation: string;
    FMenuBar: TTyMenuBar;
    FThemeDarkItem: TMenuItem;
    FHighlighters: array[0..2] of TTyLexerHighlighter;
    FHighlightedPath: string;
    FThemeLightItem: TMenuItem;
    FMainMenu: TMainMenu;
    function NewMenuLeaf(const ACaption: string;
      AHandler: TNotifyEvent): TMenuItem;
    procedure BuildWorkbenchMenu;
    procedure AssignMenuActions;
    function BottomWindowForPage(const APageId: string): TTyToolWindow;
    function PageIdForBottomWindow(AWindow: TTyCustomToolWindow): string;
    procedure SelectBottomPage(const APageId: string);
    procedure ApplyLayout;
    procedure ToggleBar(ABar: TTyToolWindowBar);
    procedure StoreLayout;
    procedure WriteLayout;
    procedure NoteUserInput(Sender: TObject; Msg: Cardinal);
    procedure RestoreExplorerSections;
    procedure HandleExplorerSectionsChanged(Sender: TObject);
    procedure HandleToolWindowMoved(Sender: TObject; AWindow: TTyCustomToolWindow;
      ASourceBar: TTyCustomToolWindowBar; AOldIndex: Integer);
    procedure HandleBottomBarChange(Sender: TObject);
    procedure HandleLeftBarCollapseChange(Sender: TObject);
    procedure HandleRightBarCollapseChange(Sender: TObject);
    function GetTerminalOpen: Boolean;
    function GetDesignerDesignRevision: Int64;
    function GetDesignerFrameGeneration: Int64;
    function GetDesignerLastValidLfm: string;
    procedure HandleBindToolchainClick(Sender: TObject);
    procedure HandleStartCenterClick(Sender: TObject);
    procedure HandleApiExplorerClick(Sender: TObject);
    procedure OpenApiExplorer;
    procedure HandleNewItemClick(Sender: TObject);
    procedure HandleExportFlowClick(Sender: TObject);
    procedure OpenNewItem(const ATemplateId: string);
    procedure OpenExportFlow;
    procedure HandleDeployFlowClick(Sender: TObject);
    procedure OpenDeployFlow;
    function FlowStagingRoot: string;
    function FlowDefaultFolder: string;
    procedure CloseFinishedFlow(const AId: string; AFinished: Boolean);
    procedure RefreshFlows;
    procedure HandleSettingsClick(Sender: TObject);
    procedure OpenSettingsFile;
    procedure RefreshStartCenter;
    procedure RefreshWelcomePage;
    procedure ShowStartCenter(AVisible: Boolean);
    procedure HandleWelcomeTemplateClick(Sender: TObject);
    procedure HandleWelcomeOpenRecent(Sender: TObject; const APath: string);
    procedure HandleBuildClick(Sender: TObject);
    procedure AdoptWorkspaceFor(const APath: string);
    procedure NoteSessionProjectMissing(const APath: string);
    procedure RestoreSessionProject;
    procedure SaveSession;
    procedure AnnounceDiscoveredToolchain;
    procedure AfterDocumentOpened(const APath: string);
    procedure AfterProjectOpened(const APath: string);
    procedure AfterGroupOpened(const APath: string);
    procedure AfterPackageOpened(const APath: string);
    procedure RefreshProjectExplorer;
    procedure RefreshOutline;
    procedure RefreshFilesFolder;
    procedure HandleFilesOpen(Sender: TObject; const APath: string);
    procedure HandleFilesRefreshClick(Sender: TObject);
    procedure RevealSideWindow(AWindow: TTyToolWindow; AFocus: TWinControl);
    function SideWindowFocus(AWindow: TTyCustomToolWindow): TWinControl;
    procedure HandleLeftBarMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleLeftBarKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure RunPendingStripClick;
    procedure FocusActivityBar;
    procedure HandleOutlineActivate(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleProjectNodeOpen(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleProjectsActivate(Sender: TObject);
    procedure HandleProjectsStartup(Sender: TObject);
    procedure HandleProjectsCompile(Sender: TObject);
    procedure HandleProjectsBuild(Sender: TObject);
    procedure HandleProjectsOpen(Sender: TObject);
    procedure HandleProjectsBuildAll(Sender: TObject);
    procedure HandleProjectsCollapseAll(Sender: TObject);
    procedure NoteBuildStarted;
    function ProjectFacts: TTyProjectGroupFacts;
    function GraphProject(const APath: string): TTyProject;
    procedure OpenProjectNodePath(AKind: TTyProjectNodeKind;
      const APath: string);
    procedure HandleCompletionKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleEditorResize(Sender: TObject);
    procedure HandleCodeEditorKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure CommitCompletion;
    procedure RunPendingCompletion;
    procedure ShowCompletion(const AItems: TTyLangItems);
    procedure HideCompletion;
    procedure RequestCompletion;
    procedure HandleCompleteClick(Sender: TObject);
    procedure HandleCompletionActivate(ARow: TTyListRowId);
    procedure HandleCompletionEditorExit(Sender: TObject);
    procedure HandleCodeCaretChange(Sender: TObject);
    procedure UpdateCompletionAtCaret;
    function CompletionOpen: Boolean;
    procedure HandleDefinitionClick(Sender: TObject);
    procedure HandleReferencesClick(Sender: TObject);
    procedure HandleSearchClick(Sender: TObject);
    procedure RefreshSearch;
    procedure HandleSearchActivate(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure RevealSearch;
    procedure HandleRenameClick(Sender: TObject);
    procedure HandleRenameApplyRequest(Sender: TObject);
    procedure HandleRenamePreviewRequest(Sender: TObject);
    procedure HandleRenameCancelRequest(Sender: TObject);
    procedure HandleRenameShow(Sender: TObject);
    procedure HandleRenameHide(Sender: TObject);
    procedure RunPendingRename;
    procedure HandleChangeMergeRequest(Sender: TObject);
    procedure HandleChangeReloadRequest(Sender: TObject);
    procedure HandleChangeKeepRequest(Sender: TObject);
    function ChangeBarOffers(AStep: TTyChangeStep): Boolean;
    procedure SetChangeCommandEnabled(const AId: string; AStep: TTyChangeStep;
      const AReason: string);
    procedure RequestChangeStep(AStep: TTyChangeStep);
    procedure RunPendingChange;
    procedure RefreshChangeBar;
    procedure NoteRenameAnswer;
    procedure CloseRenameBox;
    procedure OpenRefactorPreview;
    procedure DiscardRefactorPreview;
    procedure FreeRefactorPreview;
    procedure HandleApplyRenameClick(Sender: TObject);
    procedure HandleDiscardRenameClick(Sender: TObject);
    procedure HandleRefactorPreviewActivate(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    function TryRenameTextOf(const APath: string;
      out AText: UnicodeString): Boolean;
    function RenameLineOf(const APath: string; AOffset: Integer): Integer;
    procedure HandleStatusPanelClick(Sender: TObject; APanel: TTyStatusPanel);
    procedure HandleStatusIndicatorMouseUp(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ClickStatusItem(AItem: TTyStatusItem);
    procedure PositionStatusIndicator;
    function PanelOfItem(AItem: TTyStatusItem): Integer;
    function ItemOfPanel(APanel: Integer; out AItem: TTyStatusItem): Boolean;
    procedure HandleStatusBarDrawPanel(AStatusBar: TTyCustomStatusBar;
      APanel: TTyStatusPanel; APainter: TTyPainter; const ARect: TRect);
    function BellIconName: string;
    function LoadedProjectPaths(AIncludeStartup: Boolean): TStringArray;
    function LaunchProfileNames: TStringArray;
    function ToolchainIds: TStringArray;
    function BuildModeNames: TStringArray;
    procedure ApplyPickedContext(const AId: string);
    procedure RunActiveProfile;
    procedure HandleDocumentTabChange(Sender: TObject);
    procedure HandleDocumentTabMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleTabMenuClose(Sender: TObject);
    procedure HandleTabMenuCloseOthers(Sender: TObject);
    procedure HandleTabMenuCloseRight(Sender: TObject);
    procedure HandleTabMenuCloseSaved(Sender: TObject);
    procedure HandleTabMenuCopyPath(Sender: TObject);
    procedure SyncEditorTabs;
    function TabModified(AIndex: Integer): Boolean;
    function TabChangedOnDisk(AIndex: Integer): Boolean;
    function DocumentTabStates: TTyDocumentTabStates;
    procedure NoteChangeOnDisk(const APath: string; AChanged: Boolean);
    procedure HandleDocumentTabState(Sender: TObject; AIndex: Integer;
      var AState: TTyTabState);
    procedure ShowActiveTabBody;
    procedure ShowTabBody(const ATab: TTyEditorTab);
    procedure HideCodeBody;
    procedure BuildTabBodies;
    function ActiveTabShowsCode: Boolean;
    procedure HandleModuleSwitchChange(Sender: TObject);
    procedure HandleDesignCanvasSelect(Sender: TObject; const AName: string);
    procedure ShowDesignInspector(
      const ASnapshot: TTyDesignerInspectorSnapshot);
    function DesignerPayloadText(
      const AResponse: TTyDesignerResponse): string;
    procedure ShowDesignerCanvasState;
    procedure HandleCrumbClick(Sender: TObject; AIndex: Integer);
    procedure HandleSplitEditorClick(Sender: TObject);
    procedure RefreshBreadcrumb;
    procedure ShowModuleView(AView: TTyModuleView);
    function CloseTabList(const AIndices: TTyIntegerArray): Boolean;
    procedure HandleDocumentPageChanging(Sender: TObject;
      ANewIndex: Integer; var AllowChange: Boolean);
    procedure HandleDocumentPageClose(Sender: TObject; AIndex: Integer;
      var AllowClose: Boolean);
    procedure HandleDocumentPageReorder(Sender: TObject; AFromIndex,
      AToIndex: Integer);
    procedure HandleTerminalPageChanging(Sender: TObject;
      ANewIndex: Integer; var AllowChange: Boolean);
    procedure HandleTerminalPageClose(Sender: TObject; AIndex: Integer;
      var AllowClose: Boolean);
    procedure HandleTerminalPageReorder(Sender: TObject; AFromIndex,
      AToIndex: Integer);
    procedure HandleWelcomeDiscardRecovery(Sender: TObject; AIndex: Integer);
    procedure HandleWelcomeRecover(Sender: TObject; AIndex: Integer);
    function RecoveryRowOfLink(ALinkIndex: Integer): Integer;
    function RecoveryRowsPending: Integer;
    procedure HandleFindClick(Sender: TObject);
    procedure HandleFindNextClick(Sender: TObject);
    procedure RefreshRecentFiles;
    procedure RefreshRecovery;
    procedure HandleOpenClick(Sender: TObject);
    procedure HandleOutputActivate(Sender: TObject);
    procedure HandleOutputChannelChange(Sender: TObject);
    procedure HandleOutputShownChange(Sender: TObject);
    procedure NoteWorkbenchOutput(const ALine: string);
    procedure ShowLanguageReason(const AReason: string);
    procedure ActivateProblemsRow(ARow: Integer);
    procedure HandleProblemsNodeActivate(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleProblemsExpand(ANode: TTyTreeNodeId; AExpanded: Boolean);
    procedure HandleProblemsFilterChange(Sender: TObject);
    function ProblemsFilterNow: TTyProblemsFilter;
    function ProblemsScopeActive: Boolean;
    function ProblemsBuildContextActive: Boolean;
    function ProblemsProducerActive: Boolean;
    function ProblemsLifecycleActive: Boolean;
    procedure CollectProblemsProjectUnits(AList: TStrings);
    procedure CollectProblemsBuildContext(out AProjectPath,
      AConfigurationName: string);
    procedure CollectProblemsFullContext(out AProjectPath,
      AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string);
    function TryProblemsRangeEndForTest(ARow: Integer;
      out AEndLine, AEndColumn: Integer): Boolean;
    function TryProblemsRelatedCountScoped(ARow: Integer;
      out ARelatedCount: Integer): Boolean;
    function TryProblemsRelatedLocationScoped(ARow, ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TryProblemsTagCountScoped(ARow: Integer;
      out ATagCount: Integer): Boolean;
    function TryProblemsHasTagScoped(ARow: Integer; const ATag: string;
      out AHasTag: Boolean): Boolean;
    function TryProblemsFixCountScoped(ARow: Integer;
      out AFixCount: Integer): Boolean;
    function TryProblemsHasFixScoped(ARow: Integer; const AFix: string;
      out AHasFix: Boolean): Boolean;
    function TryProblemsLiveSessionScoped(ARow: Integer;
      out ALiveSession: string): Boolean;
    function TryProblemsQuickFixRow(ARow: Integer; const AFix: string;
      out AStableIdentity: string): Boolean;
    procedure RefreshProblems;
    procedure HandlePollTimer(Sender: TObject);
    procedure HandleRunClick(Sender: TObject);
    procedure HandleSaveClick(Sender: TObject);
    procedure HandleStopClick(Sender: TObject);
    procedure HandleDebugStartClick(Sender: TObject);
    procedure HandleDebugPauseClick(Sender: TObject);
    procedure HandleDebugStepOverClick(Sender: TObject);
    procedure HandleDebugStepIntoClick(Sender: TObject);
    procedure HandleDebugStepOutClick(Sender: TObject);
    procedure HandleDebugStopClick(Sender: TObject);
    procedure HandleDebugFrameSelect(Sender: TObject; ACol, ARow: Integer);
    procedure HandleDebugExpressionKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleCodeGutterClick(Sender: TObject; ABand: Integer;
      ALineNum: Integer; var AHandled: Boolean);
    procedure HandleCodeEditorMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure HandleCodeEditorMouseLeave(Sender: TObject);
    procedure HandleCodeEditorKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleCodeClickBefore(Sender: TObject; AX, AY: Integer;
      var AHandled: Boolean);
    procedure ShowDefinitionLink(X, Y: Integer);
    procedure HideDefinitionLink;
    procedure HandleDrawDebugMark(Sender: TObject; C: TCanvas;
      ALineIndex: Integer; const ARect: TRect; ABookmarkKind: Word;
      var AHandled: Boolean);
    procedure HandleDebugMarkColor(Sender: TObject; ABookmarkKind: Integer;
      var AColor: TColor);
    procedure ToggleBreakpointAtCaret;
    procedure EvaluateDebugExpression;
    procedure RefreshDebug;
    procedure RefreshDebugMarks;
    procedure ApplyDebugMarks(AEditor: TATSynEdit; const ALines: array of Integer;
      ACurrentLine: Integer);
    function DebugStateText: string;
    function DispatchBoundKey(AKey: Word; AShift: TShiftState): Boolean;
    procedure HandleTerminalClick(Sender: TObject);
    procedure HandleTerminalNewTabClick(Sender: TObject);
    procedure HandleTerminalTabClick(Sender: TObject);
    procedure HandleTerminalCloseTabClick(Sender: TObject);
    procedure HandleTerminalRenameClick(Sender: TObject);
    function TerminalInheritDirectory: string;
    procedure RefreshTerminalTabStrip;
    procedure SyncActiveTerminal;
    procedure HandleMoveWindowLeftClick(Sender: TObject);
    procedure HandleMoveWindowRightClick(Sender: TObject);
    procedure HandleResetLayoutClick(Sender: TObject);
    procedure HandleThemeDarkClick(Sender: TObject);
    procedure HandleThemeLightClick(Sender: TObject);
    procedure ApplyEditorThemes;
    procedure ShowActiveThemeInMenu;
    procedure ShowRightBarToggle;
    procedure RefreshHighlighters;
    procedure DropHighlighters;
    procedure RefreshCommandCenterCaption;
    procedure RefreshStatusItems;
    procedure MoveActiveBottomWindow(ADelta: Integer);
    procedure HandleTerminalShortcutQuery(Sender: TObject; AKey: Word;
      AShift: TShiftState; var APassToApplication: Boolean);
    procedure HandleTerminalControlData(Sender: TObject;
      const AData: RawByteString);
    procedure HandleTerminalControlResize(Sender: TObject; ACols,
      ARows: Integer);
    procedure HandleTerminalControlLinkActivate(Sender: TObject;
      const AUri: string; AFromOsc8: Boolean);
    procedure PushTerminalOutput(const AData: RawByteString);
    procedure RefreshTerminal;
    procedure HandleTasksRunClick(Sender: TObject);
    procedure HandleTasksRerunClick(Sender: TObject);
    procedure HandleTasksOutputClick(Sender: TObject);
    procedure HandleTasksConfigureClick(Sender: TObject);
    procedure HandleTasksNavigateClick(Sender: TObject);
    procedure HandleTasksTrustClick(Sender: TObject);
    procedure HandleTasksPreviewClick(Sender: TObject);
    procedure HandleTasksHistoryClick(Sender: TObject);
    procedure HandleTasksHooksClick(Sender: TObject);
    procedure HandleTasksToolsClick(Sender: TObject);
    procedure HandleTasksGroupClick(Sender: TObject);
    procedure HandleTasksGroupsClick(Sender: TObject);
    procedure HandleTasksReloadClick(Sender: TObject);
    procedure HandleTasksRunTool(const AName: string);
    procedure HandleTasksStopClick(Sender: TObject);
    procedure HandleTaskSelect(Sender: TObject);
    procedure PickTask(const AName: string);
    procedure RefreshTasks;
    procedure RefreshSourceControl;
    function CurrentSourceSnapshot: TTyRepositorySnapshot;
    procedure RequestSourceRefresh;
    procedure HandleSourceControlOpen(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleSourceControlStage(Sender: TObject);
    procedure HandleSourceControlUnstage(Sender: TObject);
    procedure HandleSourceControlCommit(Sender: TObject);
    procedure HandleSourceControlOpenMerge(Sender: TObject);
    procedure HandleMergeAccept(Sender: TObject);
    function TryAcceptMerge(ASession: TTyMergeSession): Boolean;
    procedure OpenMergeTab(const ARelativePath: string);
    function MergeSessionForTab(const ATab: TTyEditorTab): TTyMergeSession;
    function MergeSessionIndexOf(ASession: TTyMergeSession): Integer;
    procedure EndMergeTab(AIndex: Integer);
    procedure CloseAcceptedMergeTab;
    procedure RefreshMerge;
    procedure RefreshExplorer;
    procedure UpdateSourceRefresh;
    function TasksRevisionKey: string;
    function SourceRevisionKey(ASnapshot: TTyRepositorySnapshot): string;
    procedure RefreshCommandState;
    procedure RefreshSplitViews;
    procedure ShowSplitEditor(AEditor: TATSynEdit; AShown: Boolean);
    function SplitRevisionKey: string;
    function DesignerRevisionKey: string;
    function DesignerWanted: Boolean;
    function ResolvedDesignerHostPath: string;
    procedure EnsureDesignerClient;
    procedure EnsureDesignerObjects;
    procedure FreeDesigner;
    procedure RenderDesigner;
    procedure RefreshDesigner;
    procedure WarmDesigner;
    procedure PollDesigner;
    procedure HandleDesignerRequest(Sender: TObject);
    procedure HandleAnswerTimer(Sender: TObject);
    procedure HandleActionWanted(Sender: TObject);
    procedure ExpectAnswer;
    procedure PollSoon;
    procedure HandleDesignAnswerTimer(Sender: TObject);
    procedure ShowPreparingWhenSlow;
    procedure HandleDesignerResponse(Sender: TObject;
      AVerb: TTyDesignerVerb; const AResponse: TTyDesignerResponse);
    procedure RememberDesignerPending(ACorrelation: Int64;
      const ALabel: string; ABaseVersion: Int64; const ABeforeText,
      AComponent: string);
    function TakeDesignerPending(ACorrelation: Int64; out ALabel: string;
      out ABaseVersion: Int64; out ABeforeText, AComponent: string): Boolean;
    procedure DropDesignerPending(ACorrelation: Int64);
    function DesignerCurrentLfmText: string;
    function DesignerCurrentPasText: string;
    function TryEnterDesignerUnresolved(const ACurrentText: string): Boolean;
    procedure SyncDesignerAfterCommit(const ALabel, AAfterText,
      AComponent: string; ABaseVersion: Int64; ADesignRevision,
      AFrameGeneration, ACorrelation: Int64);
    procedure DetectExternalDesignerLfm;
    procedure SweepStaleDesignerPending;
    procedure HandleDesignRestartClick(Sender: TObject);
    procedure HandleDesignPreviousClick(Sender: TObject);
    procedure HandleDesignSafeClick(Sender: TObject);
    procedure HandleDesignEventClick(Sender: TObject);
    procedure HandleDesignRenameClick(Sender: TObject);
    procedure HandleSecondSplitChanged(Sender: TObject);
    procedure HandleThirdSplitChanged(Sender: TObject);
    procedure BindSplitHost(ASurface: ITySplitHostSurface);
    procedure ReleaseSplitHosts;
    procedure RegisterCenterCommands;
    procedure SyncCenterEnablement;
    procedure QueryCenter(const AQuery: string);
    procedure RenderOperations;
    procedure RenderQuickPick;
    function QuickPickSourceItems(AList: TTyQuickPickList): TTyPickItems;
    procedure InvokeQuickPickSelection;
    procedure RunCenterCommand(const AId: string);
    procedure RunCenterItem(const AChosen: TTyCenterItem);
    procedure RunPendingQuickPick;
    function QuickPickOpener(AList: TTyQuickPickList): TControl;
    procedure HandleQuickPickQueryChange(Sender: TObject);
    procedure HandleQuickPickInvokeRequest(Sender: TObject);
    procedure HandleQuickPickCloseRequest(Sender: TObject);
    procedure HandleQuickPickShow(Sender: TObject);
    procedure HandleQuickPickHide(Sender: TObject);
    procedure RememberOpenedFrom(var AOpenedFrom: TWinControl);
    procedure ReturnFocusAfterPopover(var AOpenedFrom: TWinControl);
    procedure RenderNotifications;
    procedure HandleNotificationsRowActivate(ARow: TTyListRowId);
    procedure HandleNotificationsClear(Sender: TObject);
    procedure HandleNotificationsShow(Sender: TObject);
    procedure HandleNotificationsHide(Sender: TObject);
    function OperationContextText: string;
    procedure ShowToast(const ATitle, AContext: string;
      AType: TTyNotificationType);
    procedure ShowRelaunchToast;
    procedure HandleRelaunchToastClick(Sender: TObject);
    procedure RelaunchNow;
    function GetToastCard(AIndex: Integer): tyControls.Notification.TTyNotification;
    procedure RevealFailedBuildShelf;
    procedure RegisterKeybindingDefaults;
    procedure ShippedCommandIds(out ACommandIds: TTyShippedCommands);
    procedure HandleToastClosed(Sender: TObject);
    procedure HandleToastHostArea(Sender: TObject; var AArea: TRect);
    procedure RefreshToasts;
    function PopoverShowing: Boolean;
  protected
    function CreateTerminalProvider: ITyTerminalProvider; virtual;
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure AutoAdjustLayout(AMode: TLayoutAdjustmentPolicy;
      const AFromPPI, AToPPI, AOldFormWidth,
      ANewFormWidth: Integer); override;
    procedure OpenCommandCenter;
    procedure CloseCommandCenter;
    procedure SelectTheme(ATheme: TTyProductTheme);
    procedure ToggleSideBar;
    procedure TogglePanel;
    procedure ToggleRightBar;
    procedure FilterCommandCenter(const AQuery: string);
    function RelaunchOpenPath: string;
    procedure ClickGutterForTest(ALine: Integer);
    procedure EvaluateDebugExpressionForTest;
    property DebugFrame: TTyRunDebugFrame read FDebugFrame;
    procedure OpenOperations;
    function CompletionRowsForTest: TStringArray;
    function CompletionSelectedForTest: Integer;
    procedure OpenQuickPick(AList: TTyQuickPickList);
    procedure CloseQuickPick;
    function QuickPickShowing: Boolean;
    procedure StartRename;
    function RenameBoxShowing: Boolean;
    function QuickPickTitlesForTest: TStringArray;
    function QuickPickDetailsForTest: TStringArray;
    function QuickPickSelectedForTest: Integer;
    function QuickPickListForTest: TTyQuickPickList;
    procedure ClickStatusItemForTest(AItem: TTyStatusItem);
    procedure InvokeQuickPickItemForTest(const AId: string);
    procedure StartOperationForTest(const AKind, ATitle, AContext: string);
    property Operations: TTyOperationCenter read FOperations;
    procedure OpenNotifications;
    procedure CloseNotifications;
    procedure ToggleNotifications;
    function NotificationsShowing: Boolean;
    function NotificationTitlesForTest: TStringArray;
    function NotificationDetailsForTest: TStringArray;
    function NotificationIconsForTest: TStringArray;
    function BellIconForTest: string;
    procedure PostNotificationForTest(AKind: TTyNotificationKind;
      const ATitle, ADetail, ASource: string);
    property Notifications: TTyNotificationCenter read FNotifications;
    property Toasts: TTyToastCenter read FToasts;
    function ToastCardCount: Integer;
    property ToastCards[AIndex: Integer]: tyControls.Notification.TTyNotification
      read GetToastCard;
    function ShelfPageForTest: string;
    function ShelfCollapsedForTest: Boolean;
    procedure StageShelfForTest(const APageId: string; ACollapsed: Boolean);
    procedure ResetToolWindowLayout;
    procedure RevealOutline;
    procedure RevealFolders;
    procedure OpenTerminalForTest;
    procedure MoveActiveBottomWindowForTest(ADelta: Integer);
    procedure ToggleStartCenterForTest;
    procedure ToggleFindForTest;
    function VisibleEditorCountForTest: Integer;
    procedure SelectBottomPageForTest(const APageId: string);
    procedure SelectTaskForTest(const AName: string);
    function TaskMenuItemForTest(const AName: string): TMenuItem;
    procedure RunToolForTest(const AName: string);
    function TasksDetailsTextForTest: string;
    function TaskRowsForTest: TStringArray;
    procedure WriteTerminalOutputForTest(const AData: RawByteString);
    function TerminalControlTextForTest: string;
    procedure FollowTerminalLink(const AUri: string);
    function TerminalLastLinkReportForTest: string;
    function OpenExternalUrl(const AUrl: string): Boolean; virtual;
    function TerminalLastLinkOpenForTest: string;
    function TerminalLastLinkLocationForTest: string;
    function TerminalSessionLabelForTest: string;
    function TerminalTabCountForTest: Integer;
    function TerminalActiveTabForTest: Integer;
    procedure RenameTerminalTabForTest(AIndex: Integer; const ATitle: string);
    procedure SetTerminalTabColorForTest(AIndex: Integer;
      const AColor: string);
    procedure SetTerminalTabIconForTest(AIndex: Integer;
      const AIcon: string);
    procedure OpenTerminalTabInForTest(const ADir: string);
    procedure SetTerminalRenameTextForTest(const AText: string);
    function StatusTextForTest: string;
    function StatusItemText(AItem: TTyStatusItem): string;
    procedure StageOutputLineForTest(const ALine: string);
    function OutputTextForTest: string;
    procedure StageOutputLineWithProducerForTest(const ALine,
      AProducer: string);
    procedure StageOutputLineWithLifecycleForTest(const ALine,
      ALifetime: string);
    procedure StageOutputLineWithOperationForTest(const ALine,
      AOperationId: string);
    procedure StageOutputLineWithRelatedForTest(const ALine: string;
      const ARelated: array of TTyRelatedLocation);
    procedure StageOutputLineWithTagsForTest(const ALine: string;
      const ATags: array of string);
    procedure StageOutputLineWithFixesForTest(const ALine: string;
      const AFixes: array of string);
    procedure StageOutputLineWithLiveSessionForTest(const ALine,
      ALiveSession: string);
    procedure StageGenericLineForTest(const APattern, ALine: string);
    procedure DrainMultilineCompletedForTest;
    procedure StageMultilineLineForTest(const AStartPattern, ALine: string;
      AMaxLines: Integer);
    function FlushMultilineForTest: Boolean;
    procedure ActivateProblemsRowForTest(ARow: Integer);
    function ProblemsGroupingsForTest: Integer;
    function ProblemsBatchIdentityForTest(ARow: Integer): Integer;
    function ProblemsStableIdentityForTest(ARow: Integer): string;
    function ProblemsCodeForTest(ARow: Integer): string;
    function ProblemsOperationForTest(ARow: Integer): string;
    function ProblemsLiveSessionForTest(ARow: Integer): string;
    function ProblemsEndLineForTest(ARow: Integer): Integer;
    function ProblemsEndColumnForTest(ARow: Integer): Integer;
    function ProblemsRelatedCountForTest(ARow: Integer): Integer;
    function ProblemsRelatedLocationForTest(ARow,
      ARelatedIndex: Integer): TTyRelatedLocation;
    function ProblemsTagCountForTest(ARow: Integer): Integer;
    function ProblemsHasTagForTest(ARow: Integer;
      const ATag: string): Boolean;
    function ProblemsFixCountForTest(ARow: Integer): Integer;
    function ProblemsHasFixForTest(ARow: Integer;
      const AFix: string): Boolean;
    procedure BindProblemsFixEditForTest(ARow: Integer; const AFix: string;
      const AEdit: TTyWorkspaceEdit);
    function TryPreviewProblemsFixForTest(ARow: Integer; const AFix: string;
      out AEdit: TTyWorkspaceEdit): Boolean;
    function ApplyProblemsFixForTest(ARow: Integer; const AFix: string;
      out AReason: string): Boolean;
    function RetireProblemsOperationForTest(
      const AOperationId: string): Integer;
    function RetireProblemsOwnerGenerationForTest(const ARoot: string;
      AGeneration: Integer): Integer;
    procedure SetProblemsTargetMappingForTest(const ATargetPrefix,
      ALocalPrefix: string);
    procedure ClearProblemsTargetMappingForTest;
    function RestageProblemsOperationForTest(
      const AOperationId: string; const ALines: array of string): Integer;
    procedure ClearOutputForTest;
    procedure SetDialogsForTest(const ADialogs: ITyAppDialogs);
    procedure SelectProblemsFilterForTest(AIndex: Integer);
    procedure SelectProblemsScopeForTest(AIndex: Integer);
    procedure SelectProblemsContextForTest(AIndex: Integer);
    procedure SelectProblemsProducerForTest(AIndex: Integer);
    procedure SelectProblemsLifecycleForTest(AIndex: Integer);
    procedure PointTabMenuAtForTest(AIndex: Integer);
    function StageBuildOperationForTest(const AContext: string): string;
    function StageRunOperationForTest(const AContext: string): string;
    procedure NoteControllerTransition(APrevious, ACurrent: TAppOperationState;
      ABuildSucceeded: Boolean; AExitCode: Integer; AStopped: Boolean);
    procedure OpenKeybindings;
    procedure RegisterKeybindingForTest(const ACommandId, AChord, AWhen,
      APlatform: string; APriority: Integer; const ASource: string);
    property Keybindings: TTyKeybindingRegistry read FKeybindings;
    procedure NoteSourceSnapshot(const ASnapshot: TTyRepositorySnapshot);
    function OpenDocument: Boolean; overload;
    function OpenDocument(const APath: string): Boolean; overload;
    procedure OpenFromCommandLine(const APath: string);
    procedure Poll;
    procedure RefreshDocumentStrip;
    function CloseTab(AIndex: Integer): Boolean;
    procedure CloseActiveTab;
    procedure CloseOtherTabs(AIndex: Integer);
    procedure CloseTabsToTheRight(AIndex: Integer);
    procedure CloseSavedTabs;
    procedure ActivateTab(AIndex: Integer);
    property EditorTabs: TTyEditorTabs read FEditorTabs;
    property WelcomeFrame: TTyWelcomeFrame read FWelcomeFrame;
    procedure InstallDesignerTestHost(
      const AFactory: ITyProcessFactory;
      const AHostPath, ASessionId, AProfileKey: string);
    function DesignerOpenActiveDocument: Boolean;
    function DesignerRestart: Boolean;
    function DesignerUsePreviousProfile: Boolean;
    function DesignerEnterSafeMode: Boolean;
    function DesignerHasDesign: Boolean;
    function DesignerStateName: string;
    function DesignerCanMutate: Boolean;
    function DesignerCreateComponent(const AClassName, AComponent,
      AParent: string): Int64;
    function DesignerDeleteComponent(const AComponent: string): Int64;
    function DesignerResizeComponent(const AComponent: string; AWidth,
      AHeight: Integer): Int64;
    function DesignerMoveComponent(const AComponent: string; ADeltaX,
      ADeltaY: Integer): Int64;
    function DesignerSetProperty(const AComponent, APropertyName,
      APropertyValue: string): Int64;
    function DesignerRequestInspector(const AComponent: string): Int64;
    function DesignerRequestEvents(const AComponent: string): Int64;
    function DesignerCreateEvent(const AComponent,
      AEventName: string): Int64;
    function DesignerAssignEvent(const AComponent, AEventName,
      AHandlerName: string): Int64;
    function DesignerClearEvent(const AComponent,
      AEventName: string): Int64;
    function DesignerRenameComponent(const AComponent,
      ANewName: string): Int64;
    function DesignerStructureText(const AFilter: string): string;
    function DesignerApplyResolvingGeneration(const AMissingClass,
      ANewProfileKey: string; ALfmVersion: Int64): Boolean;
    function DesignerShowSafeDiagnostics(const AActiveKey, AMinimalKey,
      AFailingClass, AFailingPackage, ALoadDetail, ALogPath: string): Boolean;
    function DesignerSafeDiagnostics: string;
    function DesignerUndo: Boolean;
    function DesignerRedo: Boolean;
    function DesignerInspectorText: string;
    function DesignerHistoryCanUndo: Boolean;
    function DesignerHistoryCanRedo: Boolean;
    function DesignerSelectedPrimary: string;
    procedure StageDesignerSceneForTest(const ARootName, ARootClass,
      AScenePayload: string);
    function TestNoteRun(const ASuite, AResult: string): Boolean;
    function TestApplyFilter(const AFilter: string): Boolean;
    function TestNoteSourceChanged(const ASuite, ATest: string): Boolean;
    function DiagRenderSummary(const AFunctions, AHotPath: string;
      ADroppedEvents: Int64; const ALossReason: string): Boolean;
    function DiagRenderLeak(const AStack, ASourceSpan: string; ABytes: Int64;
      ADroppedEvents: Int64; const ALossReason: string): Boolean;
    function DiagNoteProgramOutput(const AText: string): Boolean;
    function DiagNoteCollectorLog(const AText: string): Boolean;
    function DiagNoteAnalysisLog(const AText: string): Boolean;
    function DiagCollectorLogText(AIndex: Integer): string;
    function DiagCollectorLogCount: Integer;
    function ExtRenderList(const AExtensionId, APhase: string): Boolean;
    function ExtRenderRemote(const AViewText, ACommandText: string;
      AExpectedGen, AActualGen: Int64): Boolean;
    function ExtRenderUnavailable(const AReason: string): Boolean;
    function SdkRenderScaffold(const AExtensionId: string;
      const APaths: array of string): Boolean;
    function SdkRenderBindings(const AUnitText: string): Boolean;
    function SdkRenderDevRoots(const ADevRoot, AExtensions, AState,
      ALogs, ATraces: string): Boolean;
    function SdkRenderTrace(const ADirection, ASession, ALine: string;
      AGeneration: Int64): Boolean;
    function SdkRenderContract(const AReport: string;
      APassed: Boolean): Boolean;
    function OpsRenderActivation(const AKind: string; AOldGen,
      ANewGen: Int64; ARolledBack: Boolean): Boolean;
    function OpsRenderBinding(const AWorkspace,
      AToolchainId: string): Boolean;
    function OpsRenderRouting(const AWorkspace, AOwner: string): Boolean;
    function OpsRenderCli(const ACommand, Human, Json: string): Boolean;
    function OpsRenderBundle(const ABundle: string): Boolean;
    function OpsRenderIntent(const AOperands, AGoto: string): Boolean;
    function OpsRenderStages(const AReport: string): Boolean;
    function OpsRenderShutdown(const AReport: string): Boolean;
    function OpsRenderLocale(const AId, AText: string): Boolean;
    function OpsRenderGates(const AReport: string): Boolean;
    function OpsRenderBudgets(const AReport: string): Boolean;
    function OpsRenderLicense(const AConclusion: string): Boolean;
    function TestDebugLink(const ATest, ASession: string): Boolean;
    function TestDebugLinkedTest: string;
    property DesignerClient: TTyDesignerClient read FDesignerClient;
    property DesignerView: TTyDesignerView read FDesignView;
    property DesignerInspector: TTyDesignerInspectorView
      read FDesignerInspector;
    property DesignerDesignRevision: Int64 read GetDesignerDesignRevision;
    property DesignerFrameGeneration: Int64 read GetDesignerFrameGeneration;
    property DesignerLfmVersion: Int64 read FDesignerLfmVersion;
    property DesignerLastValidLfm: string read GetDesignerLastValidLfm;
    property Controller: TAppController read FController;
    property OutputChannelCombo: TTyComboBox read FOutputChannelCombo;
    property Settings: TTyUserSettings read FSettings;
    property TerminalOpen: Boolean read GetTerminalOpen;
    property Workspace: TTyWorkspace read FWorkspace;
  end;

var
  MainForm: TMainForm;

const
  DebugMarkBreakpoint = 1;
  DebugMarkCurrent = 2;
  DebugMarkTag = 7301;
  DefinitionLinkTag = 7302;

resourcestring
  SplitEditorLimitHint = 'Split Editor: three views are the most an editor shows';
  DebugWindowCaption = 'Run and Debug';
  CommandTitleDebugStart = 'Start Debugging';
  CommandTitleDebugPause = 'Pause';
  CommandTitleDebugStepOver = 'Step Over';
  CommandTitleDebugStepInto = 'Step Into';
  CommandTitleDebugStepOut = 'Step Out';
  CommandTitleDebugStop = 'Stop Debugging';
  CommandTitleToggleBreakpoint = 'Toggle Breakpoint';
  CommandTitleShowDebug = 'Show Run and Debug';
  CommandTitleKeybindings = 'Keyboard Shortcuts';
  CommandDebugNeedsAStop = 'Available while a debugged program is stopped.';
  CommandDebugNeedsARun = 'Available while a debugged program runs.';
  CommandDebugNeedsASession = 'Available while a program is debugged.';
  CommandToggleBreakpointNeedsDocument = 'Open a file to set a breakpoint in.';
  DebugStateIdle = 'Not debugging.';
  DebugStateStarting = 'Starting the program...';
  DebugStateRunning = 'Running.';
  DebugStateStoppedFormat = 'Stopped (%s) at %s:%d';
  DebugStateExitedFormat = 'The program exited with code %d.';
  DebugStateFailedFormat = 'Debugging failed: %s';
  CommandTitleRelaunch = 'Relaunch TyFPCode';
  CommandRelaunchUnavailable =
    'Available once a build has replaced this TyFPCode''s own executable.';
  ReloadFromDiskUnavailable =
    'Available while the active file has newer text on disk.';
  KeepMineUnavailable = 'Available while the active file has changed on disk.';
  MergeFromDiskUnavailable =
    'Available while a change on disk does not overlap your edits.';
  TerminalClosedSuffix =
    ' is not open. Use the Terminal action to start a session.';

implementation

uses
  Dialogs, LCLIntf, LazUTF8, Clipbrd, tyControls.Terminal, tyControls.Terminal.Buffer, tyfpcode.core.lexer,
  tyfpcode.core.discovery, tyfpcode.core.packagehealth, tyfpcode.core.workspacegraph,
  tyfpcode.build.directfpc,
  tyfpcode.core.toolchain,
  tyfpcode.core.version,
  tyfpcode.create.plan,
  tyfpcode.run.deploy, tyfpcode.term.task, tyfpcode.term.history,
  tyfpcode.term.variables, tyfpcode.term.links,
  tyfpcode.core.textsurface, tyfpcode.ui.editorview, tyfpcode.core.setaside,
  ATSynEdit_LineParts, ATSynEdit_Markers;

{$R *.lfm}

{$IFDEF WINDOWS}
type
  TTerminalOsVersionInfo = record
    dwOSVersionInfoSize: LongWord;
    dwMajorVersion: LongWord;
    dwMinorVersion: LongWord;
    dwBuildNumber: LongWord;
    dwPlatformId: LongWord;
    szCSDVersion: array[0..127] of WideChar;
  end;

function RtlGetVersion(var AInfo: TTerminalOsVersionInfo): LongInt; stdcall;
  external 'ntdll.dll' name 'RtlGetVersion';

function WindowsBuildNumber: Integer;
var
  Info: TTerminalOsVersionInfo;
begin
  Info := Default(TTerminalOsVersionInfo);
  Info.dwOSVersionInfoSize := SizeOf(Info);
  if RtlGetVersion(Info) <> 0 then
    Exit(0);
  Result := Integer(Info.dwBuildNumber);
end;
{$ELSE}
function WindowsBuildNumber: Integer;
begin
  Result := 0;
end;
{$ENDIF}

const
  CompletionListWidth = 360;
  CompletionListHeight = 200;
  CompletionCaretGap = 18;
  CompletionPageRows = 8;

  LayoutWriteDelayMs = 1000;

  RecoveryNotificationSource = 'recovery';
  SessionNotificationSource = 'session';
  LayoutNotificationSource = 'layout';

resourcestring
  StatusCaretFormat = 'Ln %d, Col %d';
  CommandTitleRunProfile = 'Run Active Profile';
  CommandTitleBuildContext = 'Change Build Context...';
  CommandTitleLaunch = 'Change Startup Project or Profile...';
  CommandTitleToolchain = 'Change Toolchain...';
  CommandTitleOperations = 'Show Running Operations';
  CommandTitleNotifications = 'Show Notifications';
  CommandTitleOutline = 'Outline';
  CommandTitleActivityBar = 'Focus Activity Bar';
  RunProfileNeedsWorkspace =
    'Open a project or file before running a launch profile.';
  RunProfileNeedsProfile =
    'Choose a launch profile before running one.';
  RunProfileUnknown = 'No launch profile names %s in %s';
  StatusItemEllipsis = '…';
  TabMenuCloseCaption = 'Close';
  ModuleViewCodeCaption = 'Code';
  SplitEditorHint = 'Split Editor';
  ToastBuildCancelled = 'Build cancelled';
  ToastBuildSucceeded = 'Build succeeded';
  ToastRunCancelled = 'Run cancelled';
  ToastRunFinished = 'Run finished';
  FilesWindowCaption = 'Explorer';
  ProjectsWindowCaption = 'Projects';
  ProjectsBuildAllHint = 'Build All';
  ProjectsCollapseAllHint = 'Collapse All';
  ManageCommandCaption = 'Manage';
  ManageCommandCenterCaption = 'Command Center';
  ManageSettingsCaption = 'Settings';
  HelpWelcomeCaption = 'Welcome';
  RecoveryNotificationTitle = 'Unsaved work can be recovered';
  RecoveryNotificationDetailFormat = '%d files from an earlier session';
  LayoutNotSavedTitle = 'The layout is not saved';
  SessionProjectMissingTitle = 'A project was not reopened';
  SessionProjectMissingDetailFormat =
    '%s was not found where the last session left it.';
  RecoveryDiscardQuestionFormat =
    'Discard the unsaved work for %s? The journal is its only copy, and ' +
    'it cannot be recovered afterwards.';
  TextTabNoBody = 'No body is registered for the text tab "%s".';
  FlowTabNoBody = 'No body is registered for the flow tab "%s".';
  FileNewItemCaption = 'New Item...';
  FileExportLazarusCaption = 'Export as Lazarus Template...';
  CommandTitleNewItem = 'New Item';
  CommandTitleDeploy = 'Deploy';
  ToastRelaunchTitle = 'TyFPCode was rebuilt';
  ToastRelaunchMessage = 'Click here to relaunch it with the new build.';
  CommandTitleReloadFromDisk = 'Reload from Disk';
  CommandTitleDiscardAndReloadFromDisk = 'Discard and Reload from Disk';
  CommandTitleKeepMine = 'Keep Mine';
  CommandTitleMergeFromDisk = 'Merge Changes from Disk';
  RunDeployCaption = 'Deploy...';
  FileSettingsCaption = 'Settings';
  SettingsSaveFailed = 'The settings file could not be written: %s';
  SettingsOpenFailed = 'The settings file could not be opened: %s';
  ModuleViewLfmCaption = 'LFM';
  ModuleViewDesignCaption = 'Design';
  DesignCanvasPreparingFormat = 'Preparing the design of %s...';
  TabMenuCloseOthersCaption = 'Close Others';
  TabMenuCloseRightCaption = 'Close to the Right';
  TabMenuCloseSavedCaption = 'Close Saved';
  TabMenuCopyPathCaption = 'Copy Path';
  CommandCenterCaptionFormat = 'Search %s';
  CommandTitleRenameSymbol = 'Rename Symbol';
  RefactorPreviewCaption = 'Refactor Preview';
  ApplyRenameCaption = 'Apply';
  DiscardRenameCaption = 'Discard';
  CommandCenterCaptionEmpty = 'Search';

function CommandLineSwitches: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 1 to ParamCount do
    if Copy(ParamStr(Index), 1, 1) = '-' then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := ParamStr(Index);
    end;
end;

function StripStatusSeparator(const AText: string): string;
begin
  Result := AText;
  while Pos(PresentationStatusSeparator, Result) = 1 do
    Delete(Result, 1, Length(PresentationStatusSeparator));
  Result := StringReplace(Result, PresentationStatusSeparator, ', ',
    [rfReplaceAll]);
end;

function DesignerWorkbenchMissingClass(const ALfmText: string;
  out AClassName: string): Boolean;
var
  Colon: Integer;
  Cut: Integer;
  FoundClass: string;
  FoundName: string;
  Line: string;
  Rest: string;
begin
  Result := False;
  AClassName := '';
  Rest := ALfmText;
  repeat
    Cut := Pos(#10, Rest);
    if Cut = 0 then
    begin
      Line := Rest;
      Rest := '';
    end
    else
    begin
      Line := Copy(Rest, 1, Cut - 1);
      Delete(Rest, 1, Cut);
    end;
    Line := Trim(Line);
    if (Copy(LowerCase(Line), 1, 7) = 'object ') then
      Delete(Line, 1, 7)
    else if (Copy(LowerCase(Line), 1, 10) = 'inherited ') then
      Delete(Line, 1, 10)
    else
      Continue;
    Colon := Pos(':', Line);
    if Colon <= 0 then
      Continue;
    FoundName := Trim(Copy(Line, 1, Colon - 1));
    FoundClass := Trim(Copy(Line, Colon + 1, MaxInt));
    if Pos(' ', FoundClass) > 0 then
      FoundClass := Copy(FoundClass, 1, Pos(' ', FoundClass) - 1);
    if (FoundName = '') or (FoundClass = '') then
      Continue;
    if (FoundClass = 'TTyForm') or (FoundClass = 'TATButton') then
      Continue;
    AClassName := FoundClass;
    Exit(True);
  until Rest = '';
end;

function DesignerReasonMissingClass(const AReason: string): string;
const
  Marker = 'missing component class "';
var
  Start: Integer;
begin
  Result := '';
  Start := Pos(Marker, AReason);
  if Start = 0 then
    Exit;
  Result := Copy(AReason, Start + Length(Marker), MaxInt);
  if Pos('"', Result) = 0 then
    Exit('');
  Result := Copy(Result, 1, Pos('"', Result) - 1);
end;

const
  PascalSourceFilter =
    'Pascal source and Lazarus projects (*.lpr;*.pas;*.pp;*.lpi;*.lpg;*.lpk)' +
    '|*.lpr;*.pas;*.pp;*.lpi;*.lpg;*.lpk|All files (*.*)|*.*';
  ProjectFileExtension = '.lpi';
  CenterWorkspaceFileLimit = 100;
  GroupFileExtension = '.lpg';
  PackageFileExtension = '.lpk';
  DesignerBaseProfileKey =
    'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|' +
    'lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|' +
    'opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';
  MainFormCommandLineMissingFormat =
    'The file named on the command line was not found: %s';
  AnswerIntervalMs = 10;
  DesignAnswerIntervalMs = 10;
  DesignPreparingAfterMs = 400;
  PollIntervalMs = 50;
  SearchNoticeAfterMs = 300;

type
  TWorkbenchDialogs = class(TInterfacedObject, ITyAppDialogs)
  private
    FOwner: TCustomForm;
  public
    constructor Create(AOwner: TCustomForm);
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

constructor TWorkbenchDialogs.Create(AOwner: TCustomForm);
begin
  inherited Create;
  FOwner := AOwner;
end;

function TWorkbenchDialogs.AskOpenPath(out APath: string): Boolean;
var
  Dialog: TOpenDialog;
begin
  APath := '';
  Dialog := TOpenDialog.Create(FOwner);
  try
    Dialog.Title := 'Open Pascal source';
    Dialog.Filter := PascalSourceFilter;
    Dialog.Options := Dialog.Options + [ofFileMustExist, ofPathMustExist];
    Result := Dialog.Execute;
    if Result then
      APath := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

function TWorkbenchDialogs.AskSavePath(const ASuggestedPath: string;
  out APath: string): Boolean;
var
  Dialog: TSaveDialog;
begin
  APath := '';
  Dialog := TSaveDialog.Create(FOwner);
  try
    Dialog.Title := 'Save Pascal source as';
    Dialog.Filter := PascalSourceFilter;
    Dialog.Options := Dialog.Options + [ofOverwritePrompt, ofPathMustExist];
    Dialog.InitialDir := ExtractFileDir(ASuggestedPath);
    Dialog.FileName := ExtractFileName(ASuggestedPath);
    Result := Dialog.Execute;
    if Result then
      APath := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

function TWorkbenchDialogs.AskUnsavedChanges(
  const APath: string): TTyUnsavedChoice;
begin
  case MessageDlg('TyFPCode',
    'Save the changes to ' + APath + ' before continuing?', mtConfirmation,
    [mbYes, mbNo, mbCancel], 0) of
    mrYes: Result := tucSave;
    mrNo: Result := tucDiscard;
  else
    Result := tucCancel;
  end;
end;

function TWorkbenchDialogs.AskTaskInput(const AInput: TTyTaskInput;
  const ALastValue: string; out AValue: string): Boolean;
begin
  AValue := '';
  Result := False;
end;

function TWorkbenchDialogs.AskTaskTrust(const ATask: TTyTask;
  const ATargetText: string; out AAllowed: Boolean): Boolean;
var
  CommandText: string;
  ScopeText: string;
  ShellText: string;
begin
  if ATask.ShellLine <> '' then
  begin
    ShellText := ' through an interactive shell';
    CommandText := ATask.ShellLine;
  end
  else
  begin
    ShellText := ' with no shell';
    CommandText := ATask.Executable;
  end;
  if ATask.WorkingDirectory <> '' then
    ScopeText := LineEnding + 'in ' + ATask.WorkingDirectory
  else
    ScopeText := '';
  AAllowed := MessageDlg('TyFPCode',
    'Run the shared task "' + ATask.Name + '" from ' +
    TaskOriginName(ATask.Origin) + ' on ' + ATargetText + ShellText +
    '?' + LineEnding + CommandText + ScopeText, mtConfirmation,
    [mbYes, mbNo], 0) = mrYes;
  Result := True;
end;

procedure TWorkbenchDialogs.ReportMessage(const AMessage: string);
begin
  MessageDlg('TyFPCode', AMessage, mtInformation, [mbOK], 0);
end;

function TWorkbenchDialogs.AskShutdownWithActiveOperations(
  const AOperations: string): Boolean;
begin
  Result := MessageDlg('TyFPCode',
    'The following operations are still active:' + LineEnding +
    AOperations + LineEnding + 'Close TyFPCode anyway?', mtConfirmation,
    [mbYes, mbNo], 0) = mrYes;
end;

function TWorkbenchDialogs.AskConfirmation(const AQuestion: string): Boolean;
begin
  Result := MessageDlg('TyFPCode', AQuestion, mtConfirmation,
    [mbYes, mbNo], 0) = mrYes;
end;

function WorkerPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'tyfpcode-langworker.exe';
end;

function ShortProductVersion: string;
var
  Space: Integer;
begin
  Result := TyFPCodeFullVersion;
  Space := Pos(' ', Result);
  if Space > 1 then
    Result := Copy(Result, 1, Space - 1);
end;

function ReadDesignerFileBytes(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

destructor TMainForm.Destroy;
var
  Index: Integer;
begin
  if Assigned(FPollTimer) then
    FPollTimer.Enabled := False;
  if Assigned(FDesignAnswerTimer) then
    FDesignAnswerTimer.Enabled := False;
  if Assigned(FAnswerTimer) then
    FAnswerTimer.Enabled := False;
  Application.RemoveOnUserInputHandler(@NoteUserInput);
  FreeAndNil(FWarmer);
  if Assigned(FQuickPick) then
  begin
    FQuickPick.OnHide := nil;
    FQuickPick.Hide;
  end;
  if Assigned(FRenamePopover) then
  begin
    FRenamePopover.OnHide := nil;
    FRenamePopover.Hide;
  end;
  if Assigned(FNotificationsPopover) then
  begin
    FNotificationsPopover.OnHide := nil;
    FNotificationsPopover.Hide;
  end;
  FTabBodies.Free;
  FTabBodies := nil;
  DropHighlighters;
  SaveSession;
  WriteLayout;
  if Assigned(FJournal) and Assigned(FController) then
    for Index := 0 to FController.Documents.Count - 1 do
      if FController.Documents[Index].Modified then
        FJournal.Discard(FController.Documents[Index]);
  if Assigned(FMergeFrame) then
    FMergeFrame.Unbind;
  FController.Free;
  FController := nil;
  FOutputView := nil;
  FOutputChannels := nil;
  FProblems.Free;
  FProblems := nil;
  FMultilineAccumulator.Free;
  FMultilineAccumulator := nil;
  FQuickFixes.Free;
  FDialogs := nil;
  FLayout.Free;
  FLayout := nil;
  FStartCenterModel.Free;
  FStartCenterModel := nil;
  FStartCenterView.Free;
  FStartCenterView := nil;
  FProjectView := nil;
  FSearchView := nil;
  FCompletionView.Free;
  FCompletionView := nil;
  FCompletionSurfaceRef := nil;
  FCompletionSurface := nil;
  FOutlineView := nil;
  FSnippetKeys.Free;
  FSnippetKeys := nil;
  FSnippetCatalog.Free;
  FSnippetCatalog := nil;
  FExplorerView := nil;
  FTasksView := nil;
  FSourceControlView := nil;
  FSourceRefresh.Free;
  FSourceRefresh := nil;
  FreeDesigner;
  FTestView.Free;
  FTestView := nil;
  FDiagView.Free;
  FDiagView := nil;
  FExtView.Free;
  FExtView := nil;
  FExtSdkView.Free;
  FExtSdkView := nil;
  FOpsView.Free;
  FOpsView := nil;
  FTestDebugLink.Free;
  FTestDebugLink := nil;
  FDesignView.Free;
  FDesignView := nil;
  FOperations.Free;
  FOperations := nil;
  FNotificationProducer.Free;
  FNotificationProducer := nil;
  FToastCards.Free;
  FToastCards := nil;
  FClosedToasts.Free;
  FClosedToasts := nil;
  FToasts.Free;
  FToasts := nil;
  FNotifications.Free;
  FNotifications := nil;
  FKeybindings.Free;
  FKeybindings := nil;
  FCenterEngine.Free;
  FCenterEngine := nil;
  FCenterRegistry.Free;
  FCenterRegistry := nil;
  ReleaseSplitHosts;
  FTerminalTabs.Free;
  FTerminalTabs := nil;
  FTerminalSession := nil;
  FRecoveryModel.Free;
  FRecoveryModel := nil;
  FJournal.Free;
  FJournal := nil;
  FSession.Free;
  FSession := nil;
  FFinder.Free;
  FFinder := nil;
  FToolchains := nil;
  FSettings.Free;
  FSettings := nil;
  FRegistry.Free;
  FRegistry := nil;
  FWorkspace.Free;
  FWorkspace := nil;
  inherited Destroy;
  FreeAndNil(FEditorTabs);
  FreeAndNil(FChangedOnDisk);
end;

function TMainForm.NewMenuLeaf(const ACaption: string;
  AHandler: TNotifyEvent): TMenuItem;
begin
  Result := TMenuItem.Create(FMainMenu);
  Result.Caption := ACaption;
  Result.OnClick := AHandler;
end;

procedure TMainForm.BuildWorkbenchMenu;
var
  FileTop: TMenuItem;
  EditTop: TMenuItem;
  BuildTop: TMenuItem;
  RunTop: TMenuItem;
  ViewTop: TMenuItem;
  ThemeTop: TMenuItem;
  TerminalTop: TMenuItem;
  HelpTop: TMenuItem;
begin
  FMainMenu := TMainMenu.Create(Self);
  FMainMenu.Name := 'MainMenu';
  FileTop := TMenuItem.Create(FMainMenu);
  FileTop.Caption := '&File';
  FileTop.Add(NewMenuLeaf(FileNewItemCaption, @HandleNewItemClick));
  FileTop.Add(NewMenuLeaf('Open', @HandleOpenClick));
  FileTop.Add(NewMenuLeaf('Save', @HandleSaveClick));
  FileTop.Add(NewMenuLeaf(FileExportLazarusCaption,
    @HandleExportFlowClick));
  FileTop.Add(NewMenuLeaf(FileSettingsCaption, @HandleSettingsClick));
  FMainMenu.Items.Add(FileTop);
  EditTop := TMenuItem.Create(FMainMenu);
  EditTop.Caption := '&Edit';
  EditTop.Add(NewMenuLeaf('Find', @HandleFindClick));
  EditTop.Add(NewMenuLeaf('Complete', @HandleCompleteClick));
  EditTop.Add(NewMenuLeaf('Definition', @HandleDefinitionClick));
  EditTop.Add(NewMenuLeaf('References', @HandleReferencesClick));
  EditTop.Add(NewMenuLeaf(CommandTitleRenameSymbol, @HandleRenameClick));
  FMainMenu.Items.Add(EditTop);
  BuildTop := TMenuItem.Create(FMainMenu);
  BuildTop.Caption := '&Build';
  BuildTop.Add(NewMenuLeaf('Build', @HandleBuildClick));
  FMainMenu.Items.Add(BuildTop);
  RunTop := TMenuItem.Create(FMainMenu);
  RunTop.Caption := '&Run';
  RunTop.Add(NewMenuLeaf('Run', @HandleRunClick));
  RunTop.Add(NewMenuLeaf('Stop', @HandleStopClick));
  RunTop.Add(NewMenuLeaf(RunDeployCaption, @HandleDeployFlowClick));
  FMainMenu.Items.Add(RunTop);
  ViewTop := TMenuItem.Create(FMainMenu);
  ViewTop.Caption := '&View';
  ViewTop.Add(NewMenuLeaf('Bind Toolchain', @HandleBindToolchainClick));
  ViewTop.Add(NewMenuLeaf('Move Left', @HandleMoveWindowLeftClick));
  ViewTop.Add(NewMenuLeaf('Move Right', @HandleMoveWindowRightClick));
  ViewTop.Add(NewMenuLeaf('Reset Layout', @HandleResetLayoutClick));
  ThemeTop := TMenuItem.Create(FMainMenu);
  ThemeTop.Caption := 'Theme';
  FThemeDarkItem := NewMenuLeaf('Dark', @HandleThemeDarkClick);
  FThemeDarkItem.RadioItem := True;
  FThemeDarkItem.GroupIndex := 1;
  ThemeTop.Add(FThemeDarkItem);
  FThemeLightItem := NewMenuLeaf('Light', @HandleThemeLightClick);
  FThemeLightItem.RadioItem := True;
  FThemeLightItem.GroupIndex := 1;
  ThemeTop.Add(FThemeLightItem);
  ViewTop.Add(ThemeTop);
  ViewTop.Add(NewMenuLeaf('Command Center', @CommandCenterButtonClick));
  ViewTop.Add(NewMenuLeaf(ApiExplorerTabTitle, @HandleApiExplorerClick));
  ShowActiveThemeInMenu;
  FMainMenu.Items.Add(ViewTop);
  TerminalTop := TMenuItem.Create(FMainMenu);
  TerminalTop.Caption := '&Terminal';
  TerminalTop.Add(NewMenuLeaf('Terminal', @HandleTerminalClick));
  FMainMenu.Items.Add(TerminalTop);
  HelpTop := TMenuItem.Create(FMainMenu);
  HelpTop.Caption := '&Help';
  HelpTop.Add(NewMenuLeaf(HelpWelcomeCaption, @HandleStartCenterClick));
  FMainMenu.Items.Add(HelpTop);
  ToggleSideBarButton.IconFont := TyLucideFont;
  TogglePanelButton.IconFont := TyLucideFont;
  ToggleRightBarButton.IconFont := TyLucideFont;
  FMenuBar := TTyMenuBar.Create(Self);
  FMenuBar.Name := 'MenuBar';
  FMenuBar.Menu := FMainMenu;
  FMenuBar.Parent := AppTitleBar;
  FMenuBar.Align := alLeft;
  FMenuBar.AutoSizeWidth := True;
  MenuBar := FMenuBar;
  {$IFNDEF DARWIN}
  Menu := nil;
  {$ENDIF}
end;

procedure TMainForm.AssignMenuActions;
begin
end;

procedure TMainForm.StoreLayout;
begin
  if not Assigned(FLayout) or not Assigned(FSettings) then
    Exit;
  FSettings.LayoutBottomPage := FLayout.ActivePage;
  FSettings.LayoutBottomCollapsed := FLayout.BottomCollapsed;
  FSettings.LayoutLeftCollapsed := FLayout.LeftCollapsed;
  FSettings.LayoutRightCollapsed := FLayout.RightCollapsed;
  if Assigned(FToolMgr) and not Assigned(FRefactorPreviewWin) then
    FSettings.ToolWindowLayout := FToolMgr.SaveLayoutToString;
  if Assigned(FExplorerSections) then
    FSettings.ExplorerSections :=
      FExplorerSections.Sections.SaveLayoutToString;
  FLayoutUnsaved := True;
  FLayoutWriteAt := GetTickCount64 + LayoutWriteDelayMs;
end;

procedure TMainForm.WriteLayout;
begin
  if not FLayoutUnsaved then
    Exit;
  try
    FSettings.Save;
    FLayoutUnsaved := False;
    FLayoutRefused := False;
  except
    on E: Exception do
    begin
      FLayoutWriteAt := GetTickCount64 + LayoutWriteDelayMs;
      if not FLayoutRefused and not (csDestroying in ComponentState) then
      begin
        FNotifications.Notify(ntBackgroundOutcome, LayoutNotSavedTitle,
          Format(SettingsSaveFailed, [E.Message]), LayoutNotificationSource);
        RenderNotifications;
      end;
      FLayoutRefused := True;
    end;
  end;
end;

procedure TMainForm.NoteUserInput(Sender: TObject; Msg: Cardinal);
begin
  if Assigned(FWarmer) then
    FWarmer.NoteInput(GetTickCount64);
end;

procedure TMainForm.AutoAdjustLayout(AMode: TLayoutAdjustmentPolicy;
  const AFromPPI, AToPPI, AOldFormWidth, ANewFormWidth: Integer);
begin
  if Assigned(FQuickPick) then
    FQuickPick.ReturnContent;
  if Assigned(FRenamePopover) then
    FRenamePopover.ReturnContent;
  if Assigned(FNotificationsPopover) then
    FNotificationsPopover.ReturnContent;
  inherited AutoAdjustLayout(AMode, AFromPPI, AToPPI, AOldFormWidth,
    ANewFormWidth);
end;

procedure TMainForm.RestoreExplorerSections;
begin
  if not Assigned(FExplorerSections) then
    Exit;
  FDefaultSectionLayout := FExplorerSections.Sections.SaveLayoutToString;
  if Assigned(FSettings) and (FSettings.ExplorerSections <> '') then
    FExplorerSections.Sections.LoadLayoutFromString(
      FSettings.ExplorerSections);
  FExplorerSections.Sections.OnLayoutChanged := @HandleExplorerSectionsChanged;
end;

procedure TMainForm.HandleExplorerSectionsChanged(Sender: TObject);
begin
  StoreLayout;
end;

procedure TMainForm.HandleToolWindowMoved(Sender: TObject; AWindow: TTyCustomToolWindow;
  ASourceBar: TTyCustomToolWindowBar; AOldIndex: Integer);
begin
  StoreLayout;
  ShowRightBarToggle;
end;

procedure TMainForm.DropHighlighters;
var
  Index: Integer;
  Editors: array[0..2] of TATSynEdit;
begin
  Editors[0] := FCodeEditor;
  Editors[1] := FSecondEditor;
  Editors[2] := FThirdEditor;
  for Index := 0 to 2 do
  begin
    if Assigned(Editors[Index]) then
      Editors[Index].AdapterForHilite := nil;
    FreeAndNil(FHighlighters[Index]);
  end;
  FHighlightedPath := '';
end;

procedure TMainForm.RefreshHighlighters;
var
  Index: Integer;
  Path: string;
  Lexer: TTyLineLexer;
  Editors: array[0..2] of TATSynEdit;
begin
  Path := '';
  if Assigned(FController) and Assigned(FController.Document) then
    Path := FController.Document.Path;
  if SameFileName(Path, FHighlightedPath) then
    Exit;
  DropHighlighters;
  FHighlightedPath := Path;
  Lexer := LineLexerForFile(Path);
  if (Path = '') or not Assigned(Lexer) then
    Exit;
  Editors[0] := FCodeEditor;
  Editors[1] := FSecondEditor;
  Editors[2] := FThirdEditor;
  for Index := 0 to 2 do
  begin
    FHighlighters[Index] := TTyLexerHighlighter.Create(nil, Lexer);
    Editors[Index].AdapterForHilite := FHighlighters[Index];
    Editors[Index].Invalidate;
  end;
end;

procedure TMainForm.ShowRightBarToggle;
begin
  if Assigned(FRightBar) then
    ToggleRightBarButton.Visible := FRightBar.WindowCount > 0;
end;

procedure TMainForm.RefreshCommandCenterCaption;
var
  Wanted: string;
begin
  Wanted := CommandCenterCaptionEmpty;
  if Assigned(FWorkspace) and (FWorkspace.Root <> '') then
    Wanted := Format(CommandCenterCaptionFormat,
      [ExtractFileName(ExcludeTrailingPathDelimiter(FWorkspace.Root))]);
  if CommandCenterButton.Caption <> Wanted then
    CommandCenterButton.Caption := Wanted;
end;

procedure TMainForm.CommandCenterButtonClick(Sender: TObject);
begin
  if QuickPickShowing then
    CloseQuickPick
  else
    OpenCommandCenter;
end;

procedure TMainForm.ToggleSideBarButtonClick(Sender: TObject);
begin
  ToggleSideBar;
end;

procedure TMainForm.TogglePanelButtonClick(Sender: TObject);
begin
  TogglePanel;
end;

procedure TMainForm.ToggleRightBarButtonClick(Sender: TObject);
begin
  ToggleRightBar;
end;

procedure TMainForm.ToggleBar(ABar: TTyToolWindowBar);
begin
  DisableAutoSizing;
  try
    ABar.Collapsed := not ABar.Collapsed;
  finally
    EnableAutoSizing;
  end;
end;

procedure TMainForm.ToggleSideBar;
begin
  ToggleBar(FLeftBar);
end;

procedure TMainForm.TogglePanel;
begin
  ToggleBar(FBottomBar);
end;

procedure TMainForm.ToggleRightBar;
begin
  ToggleBar(FRightBar);
end;

procedure TMainForm.ApplyLayout;
var
  BottomHidden: Boolean;
begin
  if not Assigned(FLayout) then
    Exit;
  BottomHidden := FLayout.BottomCollapsed;
  FOutputSplitter.Visible := not BottomHidden;
  FProjectSplitter.Visible := not FLayout.LeftCollapsed;
  if Assigned(FCodeHost) then
    FCodeHost.Align := alClient;
  if Assigned(FRefactorPreviewWin) and
    (FBottomBar.ActiveWindow = FRefactorPreviewWin) then
    Exit;
  FBottomBarBusy := True;
  try
  if Assigned(FBottomBar) and Assigned(FOutputWin) then
    if (FLayout.ActivePage = LayoutPageOutput) and not BottomHidden then
      FBottomBar.ActiveWindow := FOutputWin;
  if Assigned(FBottomBar) and Assigned(FProblemsWin) then
    if (FLayout.ActivePage = LayoutPageProblems) and not BottomHidden then
      FBottomBar.ActiveWindow := FProblemsWin;
  if Assigned(FBottomBar) and Assigned(FTerminalWin) then
    if (FLayout.ActivePage = LayoutPageTerminal) and not BottomHidden then
      FBottomBar.ActiveWindow := FTerminalWin;
  if Assigned(FBottomBar) and Assigned(FTasksWin) then
    if (FLayout.ActivePage = LayoutPageTasks) and not BottomHidden then
      FBottomBar.ActiveWindow := FTasksWin;
  finally
    FBottomBarBusy := False;
  end;
end;

function TMainForm.BottomWindowForPage(
  const APageId: string): TTyToolWindow;
begin
  if APageId = LayoutPageProblems then
    Exit(FProblemsWin);
  if APageId = LayoutPageTerminal then
    Exit(FTerminalWin);
  if APageId = LayoutPageTasks then
    Exit(FTasksWin);
  Result := FOutputWin;
end;

procedure TMainForm.SelectBottomPage(const APageId: string);
begin
  if not Assigned(FLayout) then
    Exit;
  if TTyLayoutModel.IsKnownPage(APageId) then
    FLayout.SelectPage(APageId)
  else
    FLayout.SelectPage(LayoutPageOutput);
  if FLayout.BottomCollapsed then
    FLayout.ToggleBottom;
  if Assigned(FBottomBar) and Assigned(BottomWindowForPage(APageId)) then
    FBottomBar.ActiveWindow := BottomWindowForPage(APageId);
  ApplyLayout;
  StoreLayout;
end;

function TMainForm.PageIdForBottomWindow(
  AWindow: TTyCustomToolWindow): string;
begin
  if AWindow = FProblemsWin then
    Exit(LayoutPageProblems);
  if AWindow = FTerminalWin then
    Exit(LayoutPageTerminal);
  if AWindow = FTasksWin then
    Exit(LayoutPageTasks);
  Result := LayoutPageOutput;
end;

procedure TMainForm.HandleBottomBarChange(Sender: TObject);
begin
  if FBottomBarBusy then
    Exit;
  if FToolWindowsLoading then
    Exit;
  if not Assigned(FLayout) then
    Exit;
  if not Assigned(FBottomBar) then
    Exit;
  if Assigned(FRefactorPreviewWin) and
    (FBottomBar.ActiveWindow = FRefactorPreviewWin) then
    Exit;
  FLayout.SelectPage(PageIdForBottomWindow(FBottomBar.ActiveWindow));
  StoreLayout;
end;

procedure TMainForm.HandleLeftBarCollapseChange(Sender: TObject);
begin
  if FToolWindowsLoading then
    Exit;
  if not Assigned(FLayout) then
    Exit;
  if not Assigned(FLeftBar) then
    Exit;
  FLayout.SetLeftCollapsed(FLeftBar.Collapsed);
  ApplyLayout;
  StoreLayout;
end;

procedure TMainForm.HandleRightBarCollapseChange(Sender: TObject);
begin
  if FToolWindowsLoading then
    Exit;
  if not Assigned(FLayout) then
    Exit;
  if not Assigned(FRightBar) then
    Exit;
  FLayout.SetRightCollapsed(FRightBar.Collapsed);
  ApplyLayout;
  StoreLayout;
end;

procedure TMainForm.FormCreate(Sender: TObject);
var
  ActionsHost: TTyCustomToolWindowActions;
  ProjectsBuildAllButton: TTySpeedButton;
  ProjectsCollapseButton: TTySpeedButton;
  EditorView: TTyEditorView;
  OutputChannel: TTyOutputChannel;
  TerminalIndex: Integer;
  TerminalProfile: TTyShellProfile;
  TerminalProfiles: TTyShellProfileArray;
  Placeholder: TTyPanel;
  TerminalProvider: ITyTerminalProvider;
  TerminalPty: TTyTerminalWindowsPty;
  ManageCommand: TTyToolWindowCommand;
  MouseActions: TATEditorMouseActions;
begin
  BuildWorkbenchMenu;
  AssignMenuActions;

  FStatusBar := TTyStatusBar.Create(Self);
  FStatusBar.Name := 'StatusBarControl';
  FStatusBar.Caption := '';
  FStatusBar.Parent := Surface;
  FStatusBar.Top := Surface.ClientHeight - FStatusBar.Height;
  FStatusBar.Align := alBottom;
  FStatusBar.SimplePanel := False;
  FStatusBar.SizeGrip := False;
  FStatusBar.Height := Scale96ToForm(22);
  FStatusBar.OnPanelClick := @HandleStatusPanelClick;
  FStatusBar.OnDrawPanel := @HandleStatusBarDrawPanel;
  FStatusIndicator := TTyActivityIndicator.Create(Self);
  FStatusIndicator.Name := 'StatusIndicator';
  FStatusIndicator.Parent := FStatusBar;
  FStatusIndicator.Thickness := 2;
  FStatusIndicator.Active := False;
  FStatusIndicator.Visible := False;
  FStatusIndicator.SetBounds(0, 0, Scale96ToForm(14), Scale96ToForm(14));
  FStatusIndicator.OnMouseUp := @HandleStatusIndicatorMouseUp;


  FOutputMemo := TTyMemo.Create(Self);
  FOutputMemo.Name := 'OutputMemo';
  FOutputMemo.Parent := Surface;
  FOutputMemo.Align := alClient;
  FOutputMemo.Font.Name := 'Consolas';
  FOutputMemo.Font.Size := 10;
  FOutputMemo.ReadOnly := True;
  FOutputMemo.WordWrap := False;
  FOutputMemo.ScrollBars := ssAutoBoth;
  FOutputMemo.OnDblClick := @HandleOutputActivate;

  FProblemsFrame := TTyProblemsFrame.Create(Self);
  FProblemsFrame.Name := 'ProblemsFrame';
  FProblemsFrame.Parent := Surface;
  FProblemsFrame.Align := alClient;
  FProblemsFrame.ProblemsTree.OnNodeDblClick := @HandleProblemsNodeActivate;
  FProblemsFrame.Surface.OnNodeExpandChanged := @HandleProblemsExpand;
  FProblemsFrame.OnFilterChange := @HandleProblemsFilterChange;

  FOutputSplitter := TTySplitter.Create(Self);
  FOutputSplitter.Name := 'OutputSplitter';
  FOutputSplitter.Caption := '';
  FOutputSplitter.Parent := Surface;
  FOutputSplitter.Height := 5;
  FOutputSplitter.Top := FStatusBar.Top - FOutputSplitter.Height;
  FOutputSplitter.Align := alBottom;
  FOutputSplitter.MinSize := 120;


  FTasksFrame := TTyTasksFrame.Create(Self);
  FTasksFrame.Name := 'TasksFrame';
  FTasksFrame.Parent := Surface;
  FTasksFrame.Align := alClient;


  FDebugFrame := TTyRunDebugFrame.Create(Self);
  FDebugFrame.Name := 'DebugFrame';
  FDebugFrame.Parent := Surface;
  FDebugFrame.Align := alClient;
  FDebugFrame.StartButton.OnClick := @HandleDebugStartClick;
  FDebugFrame.PauseButton.OnClick := @HandleDebugPauseClick;
  FDebugFrame.StepOverButton.OnClick := @HandleDebugStepOverClick;
  FDebugFrame.StepIntoButton.OnClick := @HandleDebugStepIntoClick;
  FDebugFrame.StepOutButton.OnClick := @HandleDebugStepOutClick;
  FDebugFrame.DebugStopButton.OnClick := @HandleDebugStopClick;
  FDebugFrame.StackGrid.OnClickCell := @HandleDebugFrameSelect;
  FDebugFrame.ExpressionCombo.OnKeyDown := @HandleDebugExpressionKey;
  FSourceControlFrame := TTySourceControlFrame.Create(Self);
  FSourceControlFrame.Name := 'SourceControlFrame';
  FSourceControlFrame.Parent := Surface;
  FSourceControlFrame.Align := alClient;
  FSourceControlFrame.ChangesTree.OnNodeDblClick := @HandleSourceControlOpen;
  FSourceControlFrame.StageItem.OnClick := @HandleSourceControlStage;
  FSourceControlFrame.UnstageItem.OnClick := @HandleSourceControlUnstage;
  FSourceControlFrame.CommitButton.OnClick := @HandleSourceControlCommit;
  FSourceControlFrame.OpenMergeItem.OnClick := @HandleSourceControlOpenMerge;


  FProjectsFrame := TTyProjectsFrame.Create(Self);
  FProjectsFrame.Name := 'ProjectsFrame';
  FProjectsFrame.Parent := Surface;
  FProjectsFrame.Align := alClient;
  FProjectsFrame.ProjectsTree.OnNodeDblClick := @HandleProjectNodeOpen;
  FProjectsFrame.ActivateItem.OnClick := @HandleProjectsActivate;
  FProjectsFrame.StartupItem.OnClick := @HandleProjectsStartup;
  FProjectsFrame.CompileItem.OnClick := @HandleProjectsCompile;
  FProjectsFrame.BuildItem.OnClick := @HandleProjectsBuild;
  FProjectsFrame.OpenItem.OnClick := @HandleProjectsOpen;

  FOutlineFrame := TTyOutlineFrame.Create(Self);
  FOutlineFrame.Name := 'OutlineFrame';
  FOutlineFrame.Parent := Surface;
  FOutlineFrame.Align := alClient;
  FOutlineFrame.OutlineTree.OnNodeDblClick := @HandleOutlineActivate;

  FFilesFrame := TTyExplorerFrame.Create(Self);
  FFilesFrame.Name := 'FilesFrame';
  FFilesFrame.Parent := Surface;
  FFilesFrame.Align := alClient;
  FFilesFrame.OnOpenFile := @HandleFilesOpen;

  FProjectSplitter := TTySplitter.Create(Self);
  FProjectSplitter.Name := 'ProjectSplitter';
  FProjectSplitter.Caption := '';
  FProjectSplitter.Parent := Surface;
  FProjectSplitter.Align := alLeft;
  FProjectSplitter.MinSize := 120;


  FSearchFrame := TTySearchFrame.Create(Self);
  FSearchFrame.Name := 'SearchFrame';
  FSearchFrame.Parent := Surface;
  FSearchFrame.Align := alClient;
  FSearchFrame.ResultsTree.OnNodeDblClick := @HandleSearchActivate;


  FDesignHost := TTyPanel.Create(Self);
  FDesignHost.Name := 'DesignHost';
  FDesignHost.StyleClass := 'square';
  FDesignHost.Caption := '';
  FDesignHost.Parent := Surface;
  FDesignHost.Align := alRight;
  FDesignHost.Width := 380;
  FDesignHost.Visible := False;


  FDesignActions := TTyPanel.Create(Self);
  FDesignActions.Name := 'DesignActions';
  FDesignActions.StyleClass := 'square';
  FDesignActions.Caption := '';
  FDesignActions.Parent := FDesignHost;
  FDesignActions.Height := 36;
  FDesignActions.Align := alTop;
  FDesignActions.Visible := False;

  FDesignRestartButton := TTyButton.Create(Self);
  FDesignRestartButton.Name := 'DesignRestartButton';
  FDesignRestartButton.Caption := 'Restart';
  FDesignRestartButton.Parent := FDesignActions;
  FDesignRestartButton.SetBounds(8, 5, 84, 26);

  FDesignPreviousButton := TTyButton.Create(Self);
  FDesignPreviousButton.Name := 'DesignPreviousButton';
  FDesignPreviousButton.Caption := 'Previous Profile';
  FDesignPreviousButton.Parent := FDesignActions;
  FDesignPreviousButton.SetBounds(100, 5, 120, 26);

  FDesignSafeButton := TTyButton.Create(Self);
  FDesignSafeButton.Name := 'DesignSafeButton';
  FDesignSafeButton.Caption := 'Safe Mode';
  FDesignSafeButton.Parent := FDesignActions;
  FDesignSafeButton.SetBounds(228, 5, 96, 26);

  FDesignEventButton := TTyButton.Create(Self);
  FDesignEventButton.Name := 'DesignEventButton';
  FDesignEventButton.Caption := 'Create Event';
  FDesignEventButton.Parent := FDesignActions;
  FDesignEventButton.SetBounds(332, 5, 104, 26);

  FDesignRenameButton := TTyButton.Create(Self);
  FDesignRenameButton.Name := 'DesignRenameButton';
  FDesignRenameButton.Caption := 'Rename';
  FDesignRenameButton.Parent := FDesignActions;
  FDesignRenameButton.SetBounds(444, 5, 84, 26);

  FDesignMemo := TTyMemo.Create(Self);
  FDesignMemo.Name := 'DesignMemo';
  FDesignMemo.Parent := FDesignHost;
  FDesignMemo.Align := alTop;
  FDesignMemo.Height := Scale96ToForm(112);
  FDesignMemo.Font.Name := 'Consolas';
  FDesignMemo.Font.Size := 10;
  FDesignMemo.ReadOnly := True;
  FDesignMemo.WordWrap := False;
  FDesignMemo.ScrollBars := ssAutoBoth;

  FDesignView := TTyDesignerView.Create(FDesignMemo);
  FDesignView.RenderEmpty;

  FDesignInspectorGrid := TTyValueListEditor.Create(Self);
  FDesignInspectorGrid.Name := 'DesignInspectorGrid';
  FDesignInspectorGrid.Parent := FDesignHost;
  FDesignInspectorGrid.Align := alClient;
  FDesignInspectorGrid.ReadOnly := True;
  FTestView := TTyTestView.Create(FOutputMemo);
  FDiagView := TTyDiagView.Create(FOutputMemo);
  FExtView := TTyExtView.Create(FOutputMemo);
  FExtSdkView := TTyExtSdkView.Create(FOutputMemo);
  FOpsView := TTyOpsView.Create(FOutputMemo);
  FTestDebugLink := TTyTestDebugLink.Create;

  FCodeHost := TTyPanel.Create(Self);
  FCodeHost.Name := 'CodeHost';
  FCodeHost.StyleClass := 'plain';
  FCodeHost.Parent := Surface;
  FCodeHost.Align := alClient;


  FEditorTabs := TTyEditorTabs.Create;
  FChangedOnDisk := TStringList.Create;
  FChangedOnDisk.CaseSensitive := False;
  FChangedOnDisk.Sorted := True;
  FChangedOnDisk.Duplicates := dupIgnore;
  FContextTab := -1;
  FDocumentTabs := TTyTabSet.Create(Self);
  FDocumentTabs.Name := 'DocumentTabs';
  FDocumentTabs.Parent := FCodeHost;
  FDocumentTabs.Align := alTop;
  FDocumentTabs.TabHeight := 35;
  FDocumentTabs.Height := Scale96ToForm(35);
  FDocumentTabs.Top := 0;
  FDocumentTabs.TabsClosable := True;
  FDocumentTabs.AnimationsEnabled := False;
  FDocumentTabs.ShowHint := True;
  FDocumentTabs.OnGetTabState := @HandleDocumentTabState;
  FDocumentTabs.OnTabClose := @HandleDocumentPageClose;
  FDocumentTabs.OnChange := @HandleDocumentTabChange;
  FDocumentTabs.OnReorder := @HandleDocumentPageReorder;
  FDocumentTabs.OnMouseUp := @HandleDocumentTabMouseUp;
  FDocumentTabs.Visible := False;
  FEditorToolbar := TTyPanel.Create(Self);
  FEditorToolbar.Name := 'EditorToolbar';
  FEditorToolbar.StyleClass := 'square';
  FEditorToolbar.Caption := '';
  FEditorToolbar.Parent := FCodeHost;
  FEditorToolbar.Align := alTop;
  FEditorToolbar.Top := FDocumentTabs.Top + FDocumentTabs.Height;
  FEditorToolbar.Height := Scale96ToForm(24);
  FEditorToolbar.Visible := False;
  FSplitEditorButton := TTySpeedButton.Create(Self);
  FSplitEditorButton.Name := 'SplitEditorButton';
  FSplitEditorButton.Caption := '';
  FSplitEditorButton.Parent := FEditorToolbar;
  FSplitEditorButton.Align := alRight;
  FSplitEditorButton.Width := Scale96ToForm(28);
  FSplitEditorButton.StyleClass := 'ghost';
  FSplitEditorButton.IconFont := TyLucideFont;
  FSplitEditorButton.GlyphName := 'columns-2';
  FSplitEditorButton.ShowCaption := False;
  FSplitEditorButton.Hint := SplitEditorHint;
  FSplitEditorButton.ShowHint := True;
  FSplitEditorButton.OnClick := @HandleSplitEditorClick;
  FCodeBreadcrumb := TTyBreadcrumb.Create(Self);
  FCodeBreadcrumb.Name := 'CodeBreadcrumb';
  FCodeBreadcrumb.Parent := FEditorToolbar;
  FCodeBreadcrumb.Align := alClient;
  FCodeBreadcrumb.BorderSpacing.Left := Scale96ToForm(8);
  FCodeBreadcrumb.OnCrumbClick := @HandleCrumbClick;
  FDocumentTabMenu := TTyPopupMenu.Create(Self);
  FDocumentTabMenu.Name := 'DocumentTabMenu';
  FDocumentTabMenu.Items.Add(NewMenuLeaf(TabMenuCloseCaption, @HandleTabMenuClose));
  FDocumentTabMenu.Items.Add(NewMenuLeaf(TabMenuCloseOthersCaption, @HandleTabMenuCloseOthers));
  FDocumentTabMenu.Items.Add(NewMenuLeaf(TabMenuCloseRightCaption, @HandleTabMenuCloseRight));
  FDocumentTabMenu.Items.Add(NewMenuLeaf(TabMenuCloseSavedCaption, @HandleTabMenuCloseSaved));
  FDocumentTabMenu.Items.Add(NewMenuLeaf(TabMenuCopyPathCaption, @HandleTabMenuCopyPath));

  FCodeEditor := TATSynEdit.Create(Self);
  FCodeEditor.Name := 'CodeEditor';
  FCodeEditor.Parent := FCodeHost;
  FCodeEditor.Align := alClient;
  FCodeEditor.Font.Name := 'Consolas';
  FCodeEditor.Font.Size := 10;
  FCodeEditor.OptRulerVisible := False;
  FCodeEditor.OptUnprintedVisible := False;
  FCodeEditor.OptShowFontLigatures := False;
  FCodeEditor.OptWrapMode := TATEditorWrapMode.ModeOff;
  InstallEditorScrollbars(FCodeEditor);
  FCodeEditor.OnResize := @HandleEditorResize;

  FSecondEditor := TATSynEdit.Create(Self);
  FSecondEditor.Name := 'SecondEditor';
  FSecondEditor.Parent := FCodeHost;
  FSecondEditor.Align := alRight;
  FSecondEditor.Width := 360;
  FSecondEditor.Font.Name := 'Consolas';
  FSecondEditor.Font.Size := 10;
  FSecondEditor.OptRulerVisible := False;
  FSecondEditor.OptUnprintedVisible := False;
  FSecondEditor.OptShowFontLigatures := False;
  FSecondEditor.OptWrapMode := TATEditorWrapMode.ModeOff;
  InstallEditorScrollbars(FSecondEditor);
  FSecondEditor.OnResize := @HandleEditorResize;
  FSecondEditor.Visible := False;

  FThirdEditor := TATSynEdit.Create(Self);
  FThirdEditor.Name := 'ThirdEditor';
  FThirdEditor.Parent := FCodeHost;
  FThirdEditor.Align := alRight;
  FThirdEditor.Width := 360;
  FThirdEditor.Font.Name := 'Consolas';
  FThirdEditor.Font.Size := 10;
  FThirdEditor.OptRulerVisible := False;
  FThirdEditor.OptUnprintedVisible := False;
  FThirdEditor.OptShowFontLigatures := False;
  FThirdEditor.OptWrapMode := TATEditorWrapMode.ModeOff;
  InstallEditorScrollbars(FThirdEditor);
  FThirdEditor.OnResize := @HandleEditorResize;
  FThirdEditor.Visible := False;
  FCodeEditor.OnKeyDown := @HandleCodeEditorKey;
  FSecondEditor.OnKeyDown := @HandleCodeEditorKey;
  FThirdEditor.OnKeyDown := @HandleCodeEditorKey;
  FCodeEditor.OnClickGutter := @HandleCodeGutterClick;
  FSecondEditor.OnClickGutter := @HandleCodeGutterClick;
  FThirdEditor.OnClickGutter := @HandleCodeGutterClick;
  FCodeEditor.OnDrawBookmarkIcon := @HandleDrawDebugMark;
  FSecondEditor.OnDrawBookmarkIcon := @HandleDrawDebugMark;
  FThirdEditor.OnDrawBookmarkIcon := @HandleDrawDebugMark;
  FCodeEditor.OnCalcBookmarkColor := @HandleDebugMarkColor;
  FSecondEditor.OnCalcBookmarkColor := @HandleDebugMarkColor;
  FThirdEditor.OnCalcBookmarkColor := @HandleDebugMarkColor;
  InitEditorMouseActions(MouseActions, True);
  FCodeEditor.MouseActions := MouseActions;
  FCodeEditor.OnMouseMove := @HandleCodeEditorMouseMove;
  FCodeEditor.OnMouseLeave := @HandleCodeEditorMouseLeave;
  FCodeEditor.OnKeyUp := @HandleCodeEditorKeyUp;
  FCodeEditor.OnClickBefore := @HandleCodeClickBefore;
  ApplyEditorThemes;
  FSnippetCatalog := TTySnippetCatalog.Create;
  SeedDefaultSnippets(FSnippetCatalog);
  FSnippetKeys := TTySnippetKeyAdapter.Create(FSnippetCatalog);

  FChangeBar := TTyChangeBarFrame.Create(Self);
  FChangeBar.Name := 'ChangeBar';
  FChangeBar.Visible := False;
  FChangeBar.Parent := FCodeHost;
  FChangeBar.Align := alTop;
  FChangeBar.Top := FEditorToolbar.Top + FEditorToolbar.Height;
  FChangeBar.OnMergeRequest := @HandleChangeMergeRequest;
  FChangeBar.OnReloadRequest := @HandleChangeReloadRequest;
  FChangeBar.OnKeepRequest := @HandleChangeKeepRequest;
  FModuleBar := TTyPanel.Create(Self);
  FModuleBar.Name := 'ModuleBar';
  FModuleBar.StyleClass := 'square';
  FModuleBar.Caption := '';
  FModuleBar.Parent := FCodeHost;
  FModuleBar.Align := alBottom;
  FModuleBar.Height := Scale96ToForm(30);
  FModuleBar.Visible := False;
  FDesignCanvas := TTyDesignCanvasFrame.Create(Self);
  FDesignCanvas.Name := 'DesignCanvas';
  FDesignCanvas.Parent := FCodeHost;
  FDesignCanvas.Align := alClient;
  FDesignCanvas.Visible := False;
  FDesignCanvas.OnSelect := @HandleDesignCanvasSelect;

  FModuleSwitch := TTySegmented.Create(Self);
  FModuleSwitch.Name := 'ModuleSwitch';
  FModuleSwitch.Parent := FModuleBar;
  FModuleSwitch.Align := alLeft;
  FModuleSwitch.Width := Scale96ToForm(192);
  FModuleSwitch.BorderSpacing.Around := Scale96ToForm(3);
  FModuleSwitch.Items.Add(ModuleViewCodeCaption);
  FModuleSwitch.Items.Add(ModuleViewDesignCaption);
  FModuleSwitch.Items.Add(ModuleViewLfmCaption);
  FModuleSwitch.ItemIndex := 0;
  FModuleSwitch.OnChange := @HandleModuleSwitchChange;
  FModuleSwitch.Visible := False;
  FWelcomeFrame := TTyWelcomeFrame.Create(Self);
  FWelcomeFrame.Name := 'WelcomeFrame';
  FWelcomeFrame.Parent := FCodeHost;
  FWelcomeFrame.Align := alClient;
  FWelcomeFrame.Visible := False;
  FWelcomeFrame.OnActionWanted := @HandleActionWanted;
  FWelcomeFrame.OnOpenFile := @HandleOpenClick;
  FWelcomeFrame.OnNewFromTemplate := @HandleWelcomeTemplateClick;
  FWelcomeFrame.OnOpenRecent := @HandleWelcomeOpenRecent;
  FWelcomeFrame.OnRecover := @HandleWelcomeRecover;
  FWelcomeFrame.OnDiscardRecovery := @HandleWelcomeDiscardRecovery;
  FExplorerFrame := TTyApiExplorerFrame.Create(Self);
  FExplorerFrame.Name := 'ApiExplorerFrame';
  FExplorerFrame.Parent := FCodeHost;
  FExplorerFrame.Align := alClient;
  FExplorerFrame.Visible := False;
  FMergeFrame := TTyMergeFrame.Create(Self);
  FMergeFrame.Name := 'MergeFrame';
  FMergeFrame.Parent := FCodeHost;
  FMergeFrame.Align := alClient;
  FMergeFrame.Visible := False;
  FMergeFrame.OnAccept := @HandleMergeAccept;
  FNewItemFrame := TTyNewItemFlowFrame.Create(Self);
  FNewItemFrame.Name := 'NewItemFlowFrame';
  FNewItemFrame.Parent := FCodeHost;
  FNewItemFrame.Align := alClient;
  FNewItemFrame.Visible := False;
  FExportFrame := TTyExportFlowFrame.Create(Self);
  FExportFrame.Name := 'ExportFlowFrame';
  FExportFrame.Parent := FCodeHost;
  FExportFrame.Align := alClient;
  FExportFrame.Visible := False;
  FDeployFrame := TTyDeployFlowFrame.Create(Self);
  FDeployFrame.Name := 'DeployFlowFrame';
  FDeployFrame.Parent := FCodeHost;
  FDeployFrame.Align := alClient;
  FDeployFrame.Visible := False;
  BuildTabBodies;

  FFindBar := TTyPanel.Create(Self);
  FFindBar.Name := 'FindBar';
  FFindBar.StyleClass := 'square';
  FFindBar.Caption := '';
  FFindBar.Parent := FCodeHost;
  FFindBar.Height := 28;
  FFindBar.Top := 26;
  FFindBar.Align := alTop;
  FFindBar.Visible := False;

  FFindEdit := TTyEdit.Create(Self);
  FFindEdit.Name := 'FindEdit';
  FFindEdit.Text := '';
  FFindEdit.Parent := FFindBar;
  FFindEdit.SetBounds(8, 4, 260, 24);

  FFindNextButton := TTyButton.Create(Self);
  FFindNextButton.Name := 'FindNextButton';
  FFindNextButton.Caption := 'Next';
  FFindNextButton.Parent := FFindBar;
  FFindNextButton.SetBounds(276, 3, 84, 26);

  FRegistry := TTyToolchainRegistry.Create;
  FSettings := TTyUserSettings.Create(TyFPCodeUserDataDirectory);
  FSettings.Load;
  FLayout := TTyLayoutModel.Create;
  FLayout.SelectPage(FSettings.LayoutBottomPage);
  if FSettings.LayoutBottomCollapsed then
    FLayout.ToggleBottom;
  FLayout.SetLeftCollapsed(FSettings.LayoutLeftCollapsed);
  FLayout.SetRightCollapsed(FSettings.LayoutRightCollapsed);
  ApplyLayout;

  FWorkspace := TTyWorkspace.Create;
  FFinder := TTyFinder.Create;
  FRecoveryModel := TTyRecoveryModel.Create;

  EditorView := MakeEditorView(FCodeEditor);
  FOutputChannels := TTyOutputChannels.Create(
    MakeOutputSurface(FOutputMemo));
  FOutputView := FOutputChannels.View(tocBuild);
  FProblems := TTyProblemsProjection.Create;
  FQuickFixes := TTyProblemQuickFixRegistry.Create;
  FProblemsFilter := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  FProblemsProjectOnly := False;
  FProblemsBuildContextOnly := False;
  FProblemsProducerOnly := False;
  FProblemsProducerName := 'FPC';
  FProblemsLifecycleOnly := False;
  FProblemsLifecycleName := 'Build';
  FProblemsBuiltRows := 0;
  FToolchains := TFpcToolchainSource.Create(FRegistry, FSettings);
  FDialogs := TWorkbenchDialogs.Create(Self);
  FController := TAppController.Create(EditorView, FOutputChannels,
    FDialogs, FToolchains,
    TProcessSessionFactory.Create, ShortProductVersion, '', WorkerPath);
  FController.SetRunningExecutable(ParamStr(0), CommandLineSwitches);
  RemoveSetAsideCopies(ParamStr(0));

  FProjectView := FProjectsFrame.View;
  FSearchView := FSearchFrame.View;
  FCompletionList := TTyListView.Create(Self);
  FCompletionList.Name := 'CompletionList';
  FCompletionList.Parent := FCodeHost;
  FCompletionList.Align := alNone;
  FCompletionList.SetBounds(0, 0, CompletionListWidth, CompletionListHeight);
  FCompletionList.TabStop := False;
  FCompletionList.Visible := False;
  FCompletionSurface := TTyListViewSurface.Create(FCompletionList);
  FCompletionSurfaceRef := FCompletionSurface;
  FCompletionView := TTyCompletionView.Create(FCompletionSurfaceRef);

  FQuickPickFrame := TTyQuickPickFrame.Create(Self);
  FQuickPickFrame.Name := 'QuickPickFrame';
  FQuickPickFrame.Visible := False;
  FQuickPickFrame.Parent := Surface;
  FQuickPickFrame.OnQueryChange := @HandleQuickPickQueryChange;
  FQuickPickFrame.OnInvokeRequest := @HandleQuickPickInvokeRequest;
  FQuickPickFrame.OnCloseRequest := @HandleQuickPickCloseRequest;
  FQuickPick := TTyReadyPopover.Create(Self);
  FQuickPick.Name := 'QuickPickPopover';
  FQuickPick.ShowArrow := False;
  FQuickPick.AnimationsEnabled := False;
  FQuickPick.CloseOnEscape := True;
  FQuickPick.CloseOnClickOutside := True;
  FQuickPick.Content := FQuickPickFrame;
  FQuickPick.OnShow := @HandleQuickPickShow;
  FQuickPick.OnHide := @HandleQuickPickHide;
  FRenameFrame := TTyRenameFrame.Create(Self);
  FRenameFrame.Name := 'RenameFrame';
  FRenameFrame.Visible := False;
  FRenameFrame.Parent := Surface;
  FRenameFrame.OnApplyRequest := @HandleRenameApplyRequest;
  FRenameFrame.OnPreviewRequest := @HandleRenamePreviewRequest;
  FRenameFrame.OnCancelRequest := @HandleRenameCancelRequest;
  FRenamePopover := TTyReadyPopover.Create(Self);
  FRenamePopover.Name := 'RenamePopover';
  FRenamePopover.CloseOnEscape := False;
  FRenamePopover.ShowArrow := True;
  FRenamePopover.Placement := ppBottomLeft;
  FRenamePopover.AnimationsEnabled := False;
  FRenamePopover.Content := FRenameFrame;
  FRenamePopover.OnShow := @HandleRenameShow;
  FRenamePopover.OnHide := @HandleRenameHide;

  FCenterRegistry := TTyCommandRegistry.Create;
  FCenterEngine := TTyCommandCenter.Create(FCenterRegistry);
  RegisterCenterCommands;

  FOperations := TTyOperationCenter.Create;

  FNotifications := TTyNotificationCenter.Create;
  FNotificationsFrame := TTyNotificationsFrame.Create(Self);
  FNotificationsFrame.Name := 'NotificationsFrame';
  FNotificationsFrame.Visible := False;
  FNotificationsFrame.Parent := Surface;
  FNotificationsFrame.OnRowActivate := @HandleNotificationsRowActivate;
  FNotificationsFrame.OnClearRequest := @HandleNotificationsClear;
  FNotificationsPopover := TTyReadyPopover.Create(Self);
  FNotificationsPopover.Name := 'NotificationsPopover';
  FNotificationsPopover.ShowArrow := True;
  FNotificationsPopover.Placement := ppTopRight;
  FNotificationsPopover.AnimationsEnabled := False;
  FNotificationsPopover.CloseOnEscape := True;
  FNotificationsPopover.CloseOnClickOutside := True;
  FNotificationsPopover.Content := FNotificationsFrame;
  FNotificationsPopover.OnShow := @HandleNotificationsShow;
  FNotificationsPopover.OnHide := @HandleNotificationsHide;
  FNotificationProducer := TTyNotificationProducer.Create(FNotifications);
  FOpenOperationId := '';
  FOpenOperationKind := aosIdle;

  FToasts := TTyToastCenter.Create;
  FToastCards := TList.Create;
  FClosedToasts := TList.Create;

  FKeybindings := TTyKeybindingRegistry.Create;
  RegisterKeybindingDefaults;

  KeyPreview := True;
  OnKeyDown := @HandleCompletionKey;
  FCompletionSurface.OnRowActivate := @HandleCompletionActivate;
  FCodeEditor.OnExit := @HandleCompletionEditorExit;
  FCodeEditor.OnChangeCaretPos := @HandleCodeCaretChange;

  FOutlineView := FOutlineFrame.View;
  TerminalProfiles := TTyShellProfiles.Detect;
  TerminalIndex := TTyShellProfiles.FindByName(TerminalProfiles,
    TerminalProfileCmd);
  if TerminalIndex < 0 then
    TerminalIndex := 0;
  TerminalProfile := TerminalProfiles[TerminalIndex];
  FTerminalTabs := TTyTerminalTabList.Create;
  TerminalProvider := CreateTerminalProvider;
  FTerminalBehindConPty :=
    Pos(TerminalConPtyProviderKind, TerminalProvider.ProviderKind) > 0;
  FTerminalSession := FTerminalTabs.AddSession(TerminalProfile,
    TerminalDefaultCols, TerminalDefaultRows, 0, TerminalProvider);
  FTerminalWasOpen := False;
  FTerminalTranscript := '';
  FTasksView := FTasksFrame.View;
  FTasksKey := '';
  RefreshTasks;
  FSourceControlView := FSourceControlFrame.View;
  FSourceControlView.Render(nil);
  FSourceKey := SourceRevisionKey(nil);
  FExplorerView := FExplorerFrame.View;
  FExplorerRevision := FController.ExplorerRevision;
  FSplitKey := SplitRevisionKey;
  RefreshProjectExplorer;
  RefreshOutline;
  FStartCenterView := TTyStartCenterView.Create(
    MakeWelcomeHealthSurface(FWelcomeFrame, StartCenterHeadingTitle));
  FStartCenterModel := TTyStartCenterModel.Create(
    TTyToolchainDiscovery.Create(TProcessSessionFactory.Create), FRegistry,
    FToolchains);
  FStartCenterModel.StartDiscovery;
  FStartCenterRevision := High(QWord);
  ShowStartCenter(True);
  RefreshStartCenter;
  RefreshRecentFiles;

  FTasksFrame.RunButton.OnClick := @HandleTasksRunClick;
  FTasksFrame.StopButton.OnClick := @HandleTasksStopClick;
  FTasksFrame.RunItem.OnClick := @HandleTasksRunClick;
  FTasksFrame.RerunItem.OnClick := @HandleTasksRerunClick;
  FTasksFrame.StopItem.OnClick := @HandleTasksStopClick;
  FTasksFrame.TrustItem.OnClick := @HandleTasksTrustClick;
  FTasksFrame.PreviewItem.OnClick := @HandleTasksPreviewClick;
  FTasksFrame.DefinitionItem.OnClick := @HandleTasksConfigureClick;
  FTasksFrame.HistoryItem.OnClick := @HandleTasksHistoryClick;
  FTasksFrame.OutputItem.OnClick := @HandleTasksOutputClick;
  FTasksFrame.NavigateItem.OnClick := @HandleTasksNavigateClick;
  FTasksFrame.GroupItem.OnClick := @HandleTasksGroupClick;
  FTasksFrame.HooksItem.OnClick := @HandleTasksHooksClick;
  FTasksFrame.ToolsItem.OnClick := @HandleTasksToolsClick;
  FTasksFrame.GroupsItem.OnClick := @HandleTasksGroupsClick;
  FTasksFrame.ReloadItem.OnClick := @HandleTasksReloadClick;
  FTasksFrame.OnRunTool := @HandleTasksRunTool;
  FTasksFrame.OnTaskSelect := @HandleTaskSelect;
  FFindNextButton.OnClick := @HandleFindNextClick;
  FSearchFrame.OnSearch := @HandleSearchClick;
  FDesignRestartButton.OnClick := @HandleDesignRestartClick;
  FDesignPreviousButton.OnClick := @HandleDesignPreviousClick;
  FDesignSafeButton.OnClick := @HandleDesignSafeClick;
  FDesignEventButton.OnClick := @HandleDesignEventClick;
  FDesignRenameButton.OnClick := @HandleDesignRenameClick;
  RefreshRecentFiles;
  RefreshRecovery;

  FPollTimer := TTimer.Create(Self);
  FPollTimer.Name := 'PollTimer';
  FPollTimer.Interval := PollIntervalMs;
  FPollTimer.OnTimer := @HandlePollTimer;
  FPollTimer.Enabled := True;
  FAnswerTimer := TTimer.Create(Self);
  FAnswerTimer.Name := 'AnswerTimer';
  FAnswerTimer.Enabled := False;
  FAnswerTimer.Interval := AnswerIntervalMs;
  FAnswerTimer.OnTimer := @HandleAnswerTimer;
  FDesignAnswerTimer := TTimer.Create(Self);
  FDesignAnswerTimer.Name := 'DesignAnswerTimer';
  FDesignAnswerTimer.Enabled := False;
  FDesignAnswerTimer.Interval := DesignAnswerIntervalMs;
  FDesignAnswerTimer.OnTimer := @HandleDesignAnswerTimer;

  FToolMgr := TTyToolWindowManager.Create(Self);
  FToolMgr.Name := 'ToolMgr';
  FToolMgr.OnWindowMoved := @HandleToolWindowMoved;
  FToolWindowsLoading := True;
  FToolImages := TTyLucideImageList.Create(Self);
  FToolImages.Name := 'ToolImages';
  FToolImages.MultiResolution := False;
  FToolImages.Names.BeginUpdate;
  try
    FToolImages.Names.Add('folder');
    FToolImages.Names.Add('files');
    FToolImages.Names.Add('search');
    FToolImages.Names.Add('bug');
    FToolImages.Names.Add('square-pen');
    FToolImages.Names.Add('scroll-text');
    FToolImages.Names.Add('triangle-alert');
    FToolImages.Names.Add('square-terminal');
    FToolImages.Names.Add('list-checks');
    FToolImages.Names.Add('git-branch');
    FToolImages.Names.Add('settings');
  finally
    FToolImages.Names.EndUpdate;
  end;
  FToolMgr.Images := FToolImages;
  FLeftBar := TTyToolWindowBar.Create(Self);
  FLeftBar.Name := 'LeftBar';
  FLeftBar.Caption := '';
  FLeftBar.Parent := Surface;
  FLeftBar.Placement := twpLeft;
  FLeftBar.Align := alLeft;
  FLeftBar.ExpandedSize := 240;
  FLeftBar.ActiveIndex := 0;
  FLeftBar.Manager := FToolMgr;
  FLeftBar.OnCollapse := @HandleLeftBarCollapseChange;
  FLeftBar.OnExpand := @HandleLeftBarCollapseChange;
  FLeftBar.TabStop := True;
  FLeftBar.OnMouseUp := @HandleLeftBarMouseUp;
  FLeftBar.OnKeyDown := @HandleLeftBarKeyDown;
  FManageMenu := TTyPopupMenu.Create(Self);
  FManageMenu.Name := 'ManageMenu';
  FManageMenu.Items.Add(NewMenuLeaf(ManageCommandCenterCaption,
    @CommandCenterButtonClick));
  FManageMenu.Items.Add(NewMenuLeaf(ManageSettingsCaption,
    @HandleSettingsClick));
  ManageCommand := FLeftBar.Commands.Add;
  ManageCommand.ImageName := 'settings';
  ManageCommand.Caption := ManageCommandCaption;
  ManageCommand.Hint := ManageCommandCaption;
  ManageCommand.DropDownMenu := FManageMenu;
  FRightBar := TTyToolWindowBar.Create(Self);
  FRightBar.Name := 'RightBar';
  FRightBar.Caption := '';
  FRightBar.Parent := Surface;
  FRightBar.Placement := twpRight;
  FRightBar.Align := alRight;
  FRightBar.ExpandedSize := 280;
  FRightBar.ActiveIndex := 0;
  FRightBar.Manager := FToolMgr;
  FRightBar.OnCollapse := @HandleRightBarCollapseChange;
  FRightBar.OnExpand := @HandleRightBarCollapseChange;
  FEditorHost := TTyPanel.Create(Self);
  FEditorHost.Name := 'EditorHost';
  FEditorHost.StyleClass := 'plain';
  FEditorHost.Caption := '';
  FEditorHost.Parent := Surface;
  FEditorHost.Align := alClient;
  FCodeHost.Parent := FEditorHost;
  FCodeHost.Align := alClient;
  FBottomBar := TTyToolWindowBar.Create(Self);
  FBottomBar.Name := 'BottomBar';
  FBottomBar.Caption := '';
  FBottomBar.Parent := FEditorHost;
  FBottomBar.Placement := twpBottom;
  FBottomBar.Align := alBottom;
  FBottomBar.ExpandedSize := 200;
  FBottomBar.ActiveIndex := 0;
  FBottomBar.Manager := FToolMgr;
  FBottomBar.OnChange := @HandleBottomBarChange;
  FFilesWin := TTyToolWindow.Create(Self);
  FFilesWin.Name := 'FilesWin';
  FFilesWin.Caption := FilesWindowCaption;
  FFilesWin.ImageName := 'files';
  FFilesWin.Parent := FLeftBar;
  FExplorerSections := TTyExplorerSectionsFrame.Create(Self);
  FExplorerSections.Name := 'ExplorerSections';
  FExplorerSections.Parent := FFilesWin;
  FExplorerSections.Align := alClient;
  FExplorerSections.ExplorerRefreshButton.OnClick := @HandleFilesRefreshClick;
  FFilesFrame.Parent := FExplorerSections.FoldersSection;
  FFilesFrame.Align := alClient;
  FOutlineFrame.Parent := FExplorerSections.OutlineSection;
  FOutlineFrame.Align := alClient;
  FProjectWin := TTyToolWindow.Create(Self);
  FProjectWin.Name := 'ProjectWin';
  FProjectWin.Caption := ProjectsWindowCaption;
  FProjectWin.ImageName := 'folder';
  FProjectWin.Parent := FLeftBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FProjectWin;
  Placeholder.Align := alClient;
  FSearchWin := TTyToolWindow.Create(Self);
  FSearchWin.Name := 'SearchWin';
  FSearchWin.Caption := 'Search';
  FSearchWin.ImageName := 'search';
  FSearchWin.Parent := FLeftBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FSearchWin;
  Placeholder.Align := alClient;
  FSourceControlWin := TTyToolWindow.Create(Self);
  FSourceControlWin.Name := 'SourceControlWin';
  FSourceControlWin.Caption := 'Source Control';
  FSourceControlWin.ImageName := 'git-branch';
  FSourceControlWin.Parent := FLeftBar;
  FSourceControlFrame.Parent := FSourceControlWin;
  FSourceControlFrame.Align := alClient;
  FDebugWin := TTyToolWindow.Create(Self);
  FDebugWin.Name := 'DebugWin';
  FDebugWin.Caption := DebugWindowCaption;
  FDebugWin.ImageName := 'bug';
  FDebugWin.Parent := FLeftBar;
  FDebugFrame.Parent := FDebugWin;
  FDebugFrame.Align := alClient;
  FOutputWin := TTyToolWindow.Create(Self);
  FOutputWin.Name := 'OutputWin';
  FOutputWin.Caption := 'Output';
  FOutputWin.ImageName := 'scroll-text';
  FOutputWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FOutputWin;
  Placeholder.Align := alClient;
  FProblemsWin := TTyToolWindow.Create(Self);
  FProblemsWin.Name := 'ProblemsWin';
  FProblemsWin.Caption := 'Problems';
  FProblemsWin.ImageName := 'triangle-alert';
  FProblemsWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FProblemsWin;
  Placeholder.Align := alClient;
  FTerminalWin := TTyToolWindow.Create(Self);
  FTerminalWin.Name := 'TerminalWin';
  FTerminalWin.Caption := 'Terminal';
  FTerminalWin.ImageName := 'square-terminal';
  FTerminalWin.Parent := FBottomBar;
  ActionsHost := FTerminalWin.EnsureActions;
  FTerminalPages := TTyPageControl.Create(Self);
  FTerminalPages.Name := 'TerminalPages';
  FTerminalPages.Parent := FTerminalWin;
  FTerminalPages.Align := alTop;
  FTerminalPages.Height := 24;
  FTerminalPages.TabHeight := 22;
  FTerminalPages.TabsClosable := True;
  FTerminalPages.OnTabClose := @HandleTerminalPageClose;
  FTerminalPages.OnChanging := @HandleTerminalPageChanging;
  FTerminalPages.OnReorder := @HandleTerminalPageReorder;
  FTerminalNewButton := TTySpeedButton.Create(Self);
  FTerminalNewButton.Name := 'TerminalNewTabButton';
  FTerminalNewButton.Caption := '';
  FTerminalNewButton.Parent := ActionsHost;
  FTerminalNewButton.Width := 24;
  FTerminalNewButton.Height := 22;
  FTerminalNewButton.StyleClass := 'ghost';
  FTerminalNewButton.IconFont := TyLucideFont;
  FTerminalNewButton.GlyphName := 'plus';
  FTerminalNewButton.ShowCaption := False;
  FTerminalNewButton.Hint := 'New terminal';
  FTerminalNewButton.ShowHint := True;
  FTerminalNewButton.AutoSize := False;
  FTerminalNewButton.Constraints.MinWidth := 24;
  FTerminalNewButton.Constraints.MinHeight := 22;
  FTerminalNewButton.OnClick := @HandleTerminalNewTabClick;
  FTerminalCloseButton := TTySpeedButton.Create(Self);
  FTerminalCloseButton.Name := 'TerminalCloseTabButton';
  FTerminalCloseButton.Caption := '';
  FTerminalCloseButton.Parent := ActionsHost;
  FTerminalCloseButton.Width := 24;
  FTerminalCloseButton.Height := 22;
  FTerminalCloseButton.StyleClass := 'ghost';
  FTerminalCloseButton.IconFont := TyLucideFont;
  FTerminalCloseButton.GlyphName := 'x';
  FTerminalCloseButton.ShowCaption := False;
  FTerminalCloseButton.Hint := 'Close terminal';
  FTerminalCloseButton.ShowHint := True;
  FTerminalCloseButton.AutoSize := False;
  FTerminalCloseButton.Constraints.MinWidth := 24;
  FTerminalCloseButton.Constraints.MinHeight := 22;
  FTerminalCloseButton.OnClick := @HandleTerminalCloseTabClick;
  FTerminalRenameEdit := TTyEdit.Create(Self);
  FTerminalRenameEdit.Name := 'TerminalRenameEdit';
  FTerminalRenameEdit.Text := '';
  FTerminalRenameEdit.Parent := ActionsHost;
  FTerminalRenameEdit.Width := 120;
  FTerminalRenameEdit.Height := 22;
  FTerminalRenameButton := TTySpeedButton.Create(Self);
  FTerminalRenameButton.Name := 'TerminalRenameButton';
  FTerminalRenameButton.Caption := '';
  FTerminalRenameButton.Parent := ActionsHost;
  FTerminalRenameButton.Width := 24;
  FTerminalRenameButton.Height := 22;
  FTerminalRenameButton.StyleClass := 'ghost';
  FTerminalRenameButton.IconFont := TyLucideFont;
  FTerminalRenameButton.GlyphName := 'square-pen';
  FTerminalRenameButton.ShowCaption := False;
  FTerminalRenameButton.Hint := 'Rename terminal';
  FTerminalRenameButton.ShowHint := True;
  FTerminalRenameButton.AutoSize := False;
  FTerminalRenameButton.Constraints.MinWidth := 24;
  FTerminalRenameButton.Constraints.MinHeight := 22;
  FTerminalRenameButton.OnClick := @HandleTerminalRenameClick;
  RefreshTerminalTabStrip;
  FTasksWin := TTyToolWindow.Create(Self);
  FTasksWin.Name := 'TasksWin';
  FTasksWin.Caption := 'Tasks';
  FTasksWin.ImageName := 'list-checks';
  FTasksWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FTasksWin;
  Placeholder.Align := alClient;
  FTerminalControl := tyControls.Terminal.TTyTerminalView.Create(Self);
  FTerminalControl.Name := 'TerminalControl';
  FTerminalControl.Parent := FTerminalWin;
  FTerminalControl.Align := alClient;
  (FTerminalControl as tyControls.Terminal.TTyTerminalView).OnData :=
    @HandleTerminalControlData;
  (FTerminalControl as tyControls.Terminal.TTyTerminalView).OnGridResize :=
    @HandleTerminalControlResize;
  (FTerminalControl as tyControls.Terminal.TTyTerminalView).OnLinkActivate :=
    @HandleTerminalControlLinkActivate;
  (FTerminalControl as tyControls.Terminal.TTyTerminalView).OnShortcutQuery :=
    @HandleTerminalShortcutQuery;
  (FTerminalControl as tyControls.Terminal.TTyTerminalView).ColorSource :=
    tsrcTheme;
  if FTerminalBehindConPty then
  begin
    TerminalPty.Backend := twpConPty;
    TerminalPty.BuildNumber := WindowsBuildNumber;
    (FTerminalControl as tyControls.Terminal.TTyTerminalView).Core.WindowsPty :=
      TerminalPty;
  end;
  PushTerminalOutput(RawByteString('Terminal (' +
    FTerminalSession.SessionLabel + ')' + TerminalClosedSuffix + #13#10));
  while FSearchWin.ControlCount > 0 do
    FSearchWin.Controls[0].Free;
  FSearchFrame.Parent := FSearchWin;
  FSearchFrame.Align := alClient;
  while FProjectWin.ControlCount > 0 do
    FProjectWin.Controls[0].Free;
  FProjectsFrame.Parent := FProjectWin;
  FProjectsFrame.Align := alClient;
  ActionsHost := FProjectWin.EnsureActions;
  ProjectsBuildAllButton := TTySpeedButton.Create(Self);
  ProjectsBuildAllButton.Name := 'ProjectsBuildAllButton';
  ProjectsBuildAllButton.Caption := '';
  ProjectsBuildAllButton.Parent := ActionsHost;
  ProjectsBuildAllButton.Width := 24;
  ProjectsBuildAllButton.Height := 22;
  ProjectsBuildAllButton.StyleClass := 'ghost';
  ProjectsBuildAllButton.IconFont := TyLucideFont;
  ProjectsBuildAllButton.GlyphName := 'hammer';
  ProjectsBuildAllButton.ShowCaption := False;
  ProjectsBuildAllButton.Hint := ProjectsBuildAllHint;
  ProjectsBuildAllButton.ShowHint := True;
  ProjectsBuildAllButton.AutoSize := False;
  ProjectsBuildAllButton.Constraints.MinWidth := 24;
  ProjectsBuildAllButton.Constraints.MinHeight := 22;
  ProjectsBuildAllButton.OnClick := @HandleProjectsBuildAll;
  ProjectsCollapseButton := TTySpeedButton.Create(Self);
  ProjectsCollapseButton.Name := 'ProjectsCollapseAllButton';
  ProjectsCollapseButton.Caption := '';
  ProjectsCollapseButton.Parent := ActionsHost;
  ProjectsCollapseButton.Width := 24;
  ProjectsCollapseButton.Height := 22;
  ProjectsCollapseButton.StyleClass := 'ghost';
  ProjectsCollapseButton.IconFont := TyLucideFont;
  ProjectsCollapseButton.GlyphName := 'chevrons-down-up';
  ProjectsCollapseButton.ShowCaption := False;
  ProjectsCollapseButton.Hint := ProjectsCollapseAllHint;
  ProjectsCollapseButton.ShowHint := True;
  ProjectsCollapseButton.AutoSize := False;
  ProjectsCollapseButton.Constraints.MinWidth := 24;
  ProjectsCollapseButton.Constraints.MinHeight := 22;
  ProjectsCollapseButton.OnClick := @HandleProjectsCollapseAll;
  while FOutputWin.ControlCount > 0 do
    FOutputWin.Controls[0].Free;
  FOutputMemo.Parent := FOutputWin;
  FOutputMemo.Align := alClient;
  FOutputMemo.BringToFront;
  FOutputChannelCombo := TTyComboBox.Create(Self);
  FOutputChannelCombo.Name := 'OutputChannelCombo';
  FOutputChannelCombo.Parent := FOutputWin.EnsureActions;
  FOutputChannelCombo.Width := Scale96ToForm(130);
  for OutputChannel := Low(TTyOutputChannel) to High(TTyOutputChannel) do
    FOutputChannelCombo.Items.Add(OutputChannelCaption(OutputChannel));
  FOutputChannelCombo.ItemIndex := Ord(FOutputChannels.Shown);
  FOutputChannelCombo.OnChange := @HandleOutputChannelChange;
  FOutputChannels.OnShownChange := @HandleOutputShownChange;
  while FProblemsWin.ControlCount > 0 do
    FProblemsWin.Controls[0].Free;
  FProblemsFrame.Parent := FProblemsWin;
  FProblemsFrame.Align := alClient;
  FProblemsFrame.FilterBar.Parent := FProblemsWin.EnsureActions;
  FProblemsFrame.FilterBar.Align := alNone;
  FProblemsFrame.FilterBar.Width := 220;
  FProblemsFrame.FilterBar.Height := 22;
  while FTasksWin.ControlCount > 0 do
    FTasksWin.Controls[0].Free;
  FTasksFrame.Parent := FTasksWin;
  FTasksFrame.Align := alClient;
  FTasksFrame.ActionsBar.Parent := FTasksWin.EnsureActions;
  FTasksFrame.ActionsBar.Align := alNone;
  FTasksFrame.ActionsBar.Width := Scale96ToForm(130);
  FTasksFrame.ActionsBar.Height := Scale96ToForm(22);
  ApplyLayout;
  if Assigned(FToolMgr) then
    FToolMgr.CaptureDefaultLayout;
  if Assigned(FToolMgr) and Assigned(FSettings) and (FSettings.ToolWindowLayout <> '') then
  begin
    FToolMgr.LoadLayoutFromString(FSettings.ToolWindowLayout);
    if Pos('|leftActive=OutlineWin|', FSettings.ToolWindowLayout) > 0 then
      FLeftBar.ActiveWindow := FFilesWin;
  end;
  RestoreExplorerSections;
  ApplyLayout;
  ShowRightBarToggle;
  FToolWindowsLoading := False;
  SkipCoveredPaintsIn(Self);
  FWarmer := TTyWindowWarmer.Create(Self);
  FWarmer.AddPopover(FQuickPick);
  FWarmer.AddPopover(FNotificationsPopover);
  FWarmer.AddPopover(FRenamePopover);
  Application.AddOnUserInputHandler(@NoteUserInput);

  RefreshCommandState;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  Coordinator: TTyOpsShutdown;
  SnapshotsFirst, OwnershipReleased: Boolean;
begin
  if FRelaunching then
  begin
    CanClose := True;
    Exit;
  end;
  Coordinator := TTyOpsShutdown.Create;
  try
    Coordinator.TryClose(FController.Documents.ModifiedCount > 0, False,
      SnapshotsFirst, OwnershipReleased, FShutdownReport);
  finally
    Coordinator.Free;
  end;
  FMergeFrame.Refresh;
  CanClose := FController.ConfirmClose;
end;

procedure TMainForm.RefreshCommandState;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Errors: Integer;
  Units: TStringList;
  Warnings: Integer;
begin
  RefreshCommandCenterCaption;
  RefreshHighlighters;
  RefreshBreadcrumb;
  if Assigned(FProblemsFrame) then
  begin
    FProblemsFrame.ProjectCheck.Enabled := Assigned(FController) and
      Assigned(FController.Project);
    if not FProblemsFrame.ProjectCheck.Enabled then
    begin
      FProblemsProjectOnly := False;
      if FProblemsFrame.ProjectCheck.Checked then
        FProblemsFrame.ChooseOption(FProblemsFrame.ProjectCheck, False);
    end;
  end;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    BuildProducer := FProblemsProducerName;
    BuildLifetime := FProblemsLifecycleName;
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        FProblems.ProblemTotalsInLifecycle([cdsHint, cdsNote, cdsWarning,
          cdsError, cdsFatal], Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, Errors, Warnings);
      finally
        Units.Free;
      end;
    end
    else
    begin
      FProblems.ProblemTotalsInLifecycle([cdsHint, cdsNote, cdsWarning,
        cdsError, cdsFatal], nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, Errors, Warnings);
    end;
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    BuildProducer := FProblemsProducerName;
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        FProblems.ProblemTotalsInProducer([cdsHint, cdsNote, cdsWarning,
          cdsError, cdsFatal], Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          Errors, Warnings);
      finally
        Units.Free;
      end;
    end
    else
    begin
      FProblems.ProblemTotalsInProducer([cdsHint, cdsNote, cdsWarning,
        cdsError, cdsFatal], nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        Errors, Warnings);
    end;
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        FProblems.ProblemTotalsInFullContext([cdsHint, cdsNote, cdsWarning,
          cdsError, cdsFatal], Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, Errors, Warnings);
      finally
        Units.Free;
      end;
    end
    else
    begin
      FProblems.ProblemTotalsInFullContext([cdsHint, cdsNote, cdsWarning,
        cdsError, cdsFatal], nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, Errors, Warnings);
    end;
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      FProblems.ProblemTotals([cdsHint, cdsNote, cdsWarning, cdsError,
        cdsFatal], Units, Errors, Warnings);
    finally
      Units.Free;
    end;
  end
  else
  begin
    Errors := FProblems.FilteredCount([cdsError, cdsFatal]);
    Warnings := FProblems.FilteredCount([cdsWarning]);
  end;
  FStatusProblems := StripStatusSeparator(ProblemsStatusText(Errors, Warnings));
  FStatusActivity := StripStatusSeparator(StatusProjectionText(
    FOperations.ActiveCount));
  RefreshStatusItems;
  SyncCenterEnablement;
end;

procedure TMainForm.RegisterCenterCommands;
begin
  FCenterRegistry.RegisterCommand('workbench.open', 'Open', 'File');
  FCenterRegistry.RegisterCommand('workbench.save', 'Save', 'File');
  FCenterRegistry.RegisterCommand('workbench.build', 'Build', 'Build');
  FCenterRegistry.RegisterCommand('workbench.run', 'Run', 'Build');
  FCenterRegistry.RegisterCommand('workbench.stop', 'Stop', 'Build');
  FCenterRegistry.RegisterCommand('workbench.startcenter', 'Start Center',
    'Workbench');
  FCenterRegistry.RegisterCommand('workbench.bindtoolchain',
    'Bind Toolchain', 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.find', 'Find', 'Edit');
  FCenterRegistry.RegisterCommand('workbench.complete', 'Complete', 'Edit');
  FCenterRegistry.RegisterCommand('workbench.definition', 'Definition',
    'Edit');
  FCenterRegistry.RegisterCommand('workbench.references', 'References',
    'Edit');
  FCenterRegistry.RegisterCommand('workbench.rename',
    CommandTitleRenameSymbol, 'Edit');
  FCenterRegistry.RegisterCommand('workbench.terminal', 'Terminal', 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.outline', CommandTitleOutline,
    'Workbench');
  FCenterRegistry.RegisterCommand('workbench.activitybar',
    CommandTitleActivityBar, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.runprofile',
    CommandTitleRunProfile, 'Build');
  FCenterRegistry.RegisterCommand('workbench.buildcontext',
    CommandTitleBuildContext, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.launch',
    CommandTitleLaunch, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.toolchain',
    CommandTitleToolchain, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.operations',
    CommandTitleOperations, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.notifications',
    CommandTitleNotifications, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.newitem',
    CommandTitleNewItem, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.deploy',
    CommandTitleDeploy, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.relaunch',
    CommandTitleRelaunch, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.debug.start',
    CommandTitleDebugStart, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.debug.pause',
    CommandTitleDebugPause, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.debug.stepover',
    CommandTitleDebugStepOver, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.debug.stepinto',
    CommandTitleDebugStepInto, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.debug.stepout',
    CommandTitleDebugStepOut, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.debug.stop',
    CommandTitleDebugStop, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.debug.togglebreakpoint',
    CommandTitleToggleBreakpoint, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.debug.view',
    CommandTitleShowDebug, 'Debug');
  FCenterRegistry.RegisterCommand('workbench.keybindings',
    CommandTitleKeybindings, 'Workbench');
  FCenterRegistry.RegisterCommand('workbench.reloadfromdisk',
    CommandTitleReloadFromDisk, 'File');
  FCenterRegistry.RegisterCommand('workbench.keepmine',
    CommandTitleKeepMine, 'File');
  FCenterRegistry.RegisterCommand('workbench.mergefromdisk',
    CommandTitleMergeFromDisk, 'File');
end;

procedure TMainForm.SyncCenterEnablement;
begin
  if not Assigned(FCenterRegistry) then
    Exit;
  if not Assigned(FController) then
    Exit;
  if not Assigned(FStartCenterModel) then
    Exit;
  if FController.CanOpen then
    FCenterRegistry.SetEnabled('workbench.open', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.open', False,
      AppMessageOpenWhileBusy);
  if FController.CanSave then
    FCenterRegistry.SetEnabled('workbench.save', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.save', False,
      AppMessageSaveNeedsDocument);
  if FController.CanBuild then
    FCenterRegistry.SetEnabled('workbench.build', True, '')
  else if Assigned(FController.Document) then
    FCenterRegistry.SetEnabled('workbench.build', False,
      AppMessageBuildWhileBusy)
  else
    FCenterRegistry.SetEnabled('workbench.build', False,
      AppMessageBuildNeedsDocument);
  if FController.Debugging then
    FCenterRegistry.SetEnabled('workbench.debug.stop', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.debug.stop', False,
      CommandDebugNeedsASession);
  if FController.DebugState = dcsRunning then
    FCenterRegistry.SetEnabled('workbench.debug.pause', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.debug.pause', False,
      CommandDebugNeedsARun);
  if FController.DebugState = dcsStopped then
  begin
    FCenterRegistry.SetEnabled('workbench.debug.stepover', True, '');
    FCenterRegistry.SetEnabled('workbench.debug.stepinto', True, '');
    FCenterRegistry.SetEnabled('workbench.debug.stepout', True, '');
  end
  else
  begin
    FCenterRegistry.SetEnabled('workbench.debug.stepover', False,
      CommandDebugNeedsAStop);
    FCenterRegistry.SetEnabled('workbench.debug.stepinto', False,
      CommandDebugNeedsAStop);
    FCenterRegistry.SetEnabled('workbench.debug.stepout', False,
      CommandDebugNeedsAStop);
  end;
  if Assigned(FController.Document) then
    FCenterRegistry.SetEnabled('workbench.debug.togglebreakpoint', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.debug.togglebreakpoint', False,
      CommandToggleBreakpointNeedsDocument);
  if FController.RelaunchAvailable then
    FCenterRegistry.SetEnabled('workbench.relaunch', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.relaunch', False,
      CommandRelaunchUnavailable);
  if FController.CanRun then
    FCenterRegistry.SetEnabled('workbench.run', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.run', False,
      AppMessageRunNeedsBuild);
  if FController.CanStop then
    FCenterRegistry.SetEnabled('workbench.stop', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.stop', False,
      'Nothing to stop now.');
  FCenterRegistry.SetEnabled('workbench.startcenter', True, '');
  if FStartCenterModel.Registry.Count = 0 then
    FCenterRegistry.SetEnabled('workbench.bindtoolchain', False,
      StartCenterDetailNoToolchain)
  else if FStartCenterModel.Registry[0].Id <>
    FStartCenterModel.BoundToolchainId then
    FCenterRegistry.SetEnabled('workbench.bindtoolchain', True, '')
  else
    FCenterRegistry.SetEnabled('workbench.bindtoolchain', False,
      'The first Toolchain is already bound.');
  FCenterRegistry.SetEnabled('workbench.find', True, '');
  FCenterRegistry.SetEnabled('workbench.complete', True, '');
  FCenterRegistry.SetEnabled('workbench.definition', True, '');
  FCenterRegistry.SetEnabled('workbench.references', True, '');
  FCenterRegistry.SetEnabled('workbench.rename', True, '');
  FCenterRegistry.SetEnabled('workbench.terminal', True, '');
  FCenterRegistry.SetEnabled('workbench.outline', True, '');
  FCenterRegistry.SetEnabled('workbench.activitybar', True, '');
  FCenterRegistry.SetEnabled('workbench.runprofile', True, '');
  FCenterRegistry.SetEnabled('workbench.buildcontext', True, '');
  FCenterRegistry.SetEnabled('workbench.launch', True, '');
  FCenterRegistry.SetEnabled('workbench.toolchain', True, '');
  FCenterRegistry.SetEnabled('workbench.operations', True, '');
  FCenterRegistry.SetEnabled('workbench.notifications', True, '');
  FCenterRegistry.SetEnabled('workbench.newitem', True, '');
  FCenterRegistry.SetEnabled('workbench.deploy', True, '');
  SetChangeCommandEnabled('workbench.reloadfromdisk', cbsReload,
    ReloadFromDiskUnavailable);
  if ChangeBarOffers(cbsReload) and FChangeShownModified then
    FCenterRegistry.SetTitle('workbench.reloadfromdisk',
      CommandTitleDiscardAndReloadFromDisk)
  else
    FCenterRegistry.SetTitle('workbench.reloadfromdisk',
      CommandTitleReloadFromDisk);
  SetChangeCommandEnabled('workbench.keepmine', cbsKeep, KeepMineUnavailable);
  SetChangeCommandEnabled('workbench.mergefromdisk', cbsMerge,
    MergeFromDiskUnavailable);
end;

procedure TMainForm.QueryCenter(const AQuery: string);
var
  ApiEntries: TTyCenterCatalogEntries;
  ApiNodes: TTyApiNodes;
  CatalogTemplates: TTyCenterCatalogEntries;
  DesignerComponents: TTyCenterDesignerEntries;
  DesignerForms: TTyCenterDesignerEntries;
  DesignerNode: TTyDesignerStructureNode;
  DesignerNames: TStringList;
  Docs: array of string;
  LayoutPages: TTyCenterLayoutEntries;
  TestEntry: TTyTestExplorerEntry;
  TestMark: Integer;
  TestName: string;
  TestRuns: TTyCenterTestEntries;
  GraphPackages: TTyCenterFiles;
  GraphProjects: TTyCenterFiles;
  I: Integer;
  Outline: TTyLangItems;
  Recent: TStringList;
  Recents: array of string;
  ProjectFiles: array of string;
  ProjectUnit: Integer;
  ProjectRoot: string;
  SettingEntries: TTyCenterSettingEntries;
  Symbols: TTyCenterSymbols;
  WorkspaceFiles: array of string;
  WorkspaceNode: TTyApiNode;
  WorkspaceSymbols: TTyCenterWorkspaceEntries;
  Found: TSearchRec;
begin
  SetLength(Docs, FController.Documents.Count);
  for I := 0 to FController.Documents.Count - 1 do
    Docs[I] := FController.Documents[I].Path;
  Recent := FSettings.RecentFiles;
  try
    SetLength(Recents, Recent.Count);
    for I := 0 to Recent.Count - 1 do
      Recents[I] := Recent[I];
  finally
    Recent.Free;
  end;
  SetLength(ProjectFiles, 0);
  if Assigned(FController.Project) then
    for ProjectUnit := 0 to FController.Project.UnitCount - 1 do
    begin
      SetLength(ProjectFiles, Length(ProjectFiles) + 1);
      ProjectFiles[High(ProjectFiles)] :=
        FController.Project.Units[ProjectUnit].Path;
    end;
  SetLength(WorkspaceFiles, 0);
  if FWorkspace.IsOpen then
  begin
    ProjectRoot := IncludeTrailingPathDelimiter(FWorkspace.Root);
    if FindFirst(ProjectRoot + '*', faAnyFile, Found) = 0 then
    try
      repeat
        if (Found.Name = '.') or (Found.Name = '..') then
          Continue;
        if (Found.Attr and faDirectory) <> 0 then
          Continue;
        if Length(WorkspaceFiles) >= CenterWorkspaceFileLimit then
          Break;
        SetLength(WorkspaceFiles, Length(WorkspaceFiles) + 1);
        WorkspaceFiles[High(WorkspaceFiles)] := ProjectRoot + Found.Name;
      until FindNext(Found) <> 0;
    finally
      FindClose(Found);
    end;
  end;
  Outline := FController.Outline;
  SetLength(Symbols, Length(Outline));
  for I := 0 to High(Outline) do
  begin
    Symbols[I].Name := Outline[I].Text;
    Symbols[I].Path := Outline[I].Path;
    Symbols[I].Line := Outline[I].Line;
    Symbols[I].Column := Outline[I].Column;
  end;
  SetLength(GraphProjects, FController.Graph.ProjectCount);
  for I := 0 to FController.Graph.ProjectCount - 1 do
  begin
    GraphProjects[I].Name :=
      ExtractFileName(FController.Graph.Projects[I].Path);
    GraphProjects[I].Path := FController.Graph.Projects[I].Path;
  end;
  SetLength(GraphPackages, FController.Graph.PackageCount);
  for I := 0 to FController.Graph.PackageCount - 1 do
  begin
    GraphPackages[I].Name :=
      ExtractFileName(FController.Graph.Packages[I].Path);
    GraphPackages[I].Path := FController.Graph.Packages[I].Path;
  end;
  SetLength(CatalogTemplates, FController.TemplateCatalog.Count);
  for I := 0 to FController.TemplateCatalog.Count - 1 do
  begin
    CatalogTemplates[I].Name :=
      FController.TemplateCatalog.Manifests[I].DisplayName;
    CatalogTemplates[I].Identity :=
      FController.TemplateCatalog.Manifests[I].TemplateId;
  end;
  ApiNodes := nil;
  SetLength(ApiNodes, FController.ExplorerNodeCount);
  for I := 0 to FController.ExplorerNodeCount - 1 do
    ApiNodes[I] := FController.ExplorerNodeAt(I);
  SetLength(ApiEntries, Length(ApiNodes));
  for I := 0 to High(ApiNodes) do
  begin
    ApiEntries[I].Name := ApiNodes[I].QualifiedName;
    ApiEntries[I].Identity := ApiNodes[I].QualifiedName;
  end;
  SetLength(DesignerForms, 0);
  SetLength(DesignerComponents, 0);
  if Assigned(FDesignerStructure) then
  begin
    DesignerNames := FDesignerStructure.SearchByText('');
    try
      for I := 0 to DesignerNames.Count - 1 do
      begin
        if not FDesignerStructure.FindByName(DesignerNames[I],
          DesignerNode) then
          Continue;
        if DesignerNode.ParentName = '' then
        begin
          SetLength(DesignerForms, Length(DesignerForms) + 1);
          DesignerForms[High(DesignerForms)].Name := DesignerNode.Name;
          DesignerForms[High(DesignerForms)].ClassName :=
            DesignerNode.ClassName;
          DesignerForms[High(DesignerForms)].Identity := DesignerNode.Name;
        end
        else
        begin
          SetLength(DesignerComponents, Length(DesignerComponents) + 1);
          DesignerComponents[High(DesignerComponents)].Name :=
            DesignerNode.Name;
          DesignerComponents[High(DesignerComponents)].ClassName :=
            DesignerNode.ClassName;
          DesignerComponents[High(DesignerComponents)].Identity :=
            DesignerNode.Name;
        end;
      end;
    finally
      DesignerNames.Free;
    end;
  end;
  SetLength(LayoutPages, 5);
  LayoutPages[0].Caption := 'Output';
  LayoutPages[0].PageId := LayoutPageOutput;
  LayoutPages[1].Caption := 'Problems';
  LayoutPages[1].PageId := LayoutPageProblems;
  LayoutPages[2].Caption := 'Terminal';
  LayoutPages[2].PageId := LayoutPageTerminal;
  LayoutPages[3].Caption := 'Tasks';
  LayoutPages[3].PageId := LayoutPageTasks;
  LayoutPages[4].Caption := 'Explorer';
  LayoutPages[4].PageId := ApiExplorerTabId;
  SetLength(TestRuns, 0);
  if Assigned(FTestView) then
    for I := 0 to FTestView.EntryCount - 1 do
    begin
      TestEntry := FTestView.EntryAt(I);
      TestName := TestEntry.TestName;
      TestMark := Pos('=', TestName);
      if TestMark > 0 then
        TestName := Copy(TestName, 1, TestMark - 1);
      SetLength(TestRuns, Length(TestRuns) + 1);
      TestRuns[High(TestRuns)].Name := TestName;
      TestRuns[High(TestRuns)].State := TestEntry.State;
      TestRuns[High(TestRuns)].Identity :=
        TestEntry.SuiteName + '|' + TestEntry.TestName;
    end;
  SetLength(SettingEntries, 5);
  SettingEntries[0].Name := UserSettingsDefaultToolchainKey;
  SettingEntries[0].Group := 'toolchain';
  SettingEntries[0].Identity := 'setting:' + UserSettingsDefaultToolchainKey;
  SettingEntries[1].Name := UserSettingsLayoutBottomPageKey;
  SettingEntries[1].Group := 'layout';
  SettingEntries[1].Identity := 'setting:' + UserSettingsLayoutBottomPageKey;
  SettingEntries[2].Name := UserSettingsLayoutBottomCollapsedKey;
  SettingEntries[2].Group := 'layout';
  SettingEntries[2].Identity :=
    'setting:' + UserSettingsLayoutBottomCollapsedKey;
  SettingEntries[3].Name := UserSettingsLayoutLeftCollapsedKey;
  SettingEntries[3].Group := 'layout';
  SettingEntries[3].Identity :=
    'setting:' + UserSettingsLayoutLeftCollapsedKey;
  SettingEntries[4].Name := UserSettingsLayoutRightCollapsedKey;
  SettingEntries[4].Group := 'layout';
  SettingEntries[4].Identity :=
    'setting:' + UserSettingsLayoutRightCollapsedKey;
  SetLength(WorkspaceSymbols, 0);
  for I := 0 to FController.ExplorerNodeCount - 1 do
  begin
    WorkspaceNode := FController.ExplorerNodeAt(I);
    if (WorkspaceNode.Kind <> akType) and
      (WorkspaceNode.Kind <> akMember) then
      Continue;
    if WorkspaceNode.QualifiedName = '' then
      Continue;
    SetLength(WorkspaceSymbols, Length(WorkspaceSymbols) + 1);
    WorkspaceSymbols[High(WorkspaceSymbols)].QualifiedName :=
      WorkspaceNode.QualifiedName;
    WorkspaceSymbols[High(WorkspaceSymbols)].UnitName :=
      WorkspaceNode.UnitName;
    WorkspaceSymbols[High(WorkspaceSymbols)].Path :=
      WorkspaceNode.DeclarationPath;
    if WorkspaceSymbols[High(WorkspaceSymbols)].Path = '' then
      WorkspaceSymbols[High(WorkspaceSymbols)].Path :=
        WorkspaceNode.UnitPath;
    WorkspaceSymbols[High(WorkspaceSymbols)].Line :=
      WorkspaceNode.DeclarationLine;
    WorkspaceSymbols[High(WorkspaceSymbols)].Column :=
      WorkspaceNode.DeclarationColumn;
    WorkspaceSymbols[High(WorkspaceSymbols)].Identity :=
      WorkspaceNode.QualifiedName;
  end;
  FCenterItems := FCenterEngine.Query(AQuery, Docs, Recents, ProjectFiles,
    WorkspaceFiles, Symbols, GraphProjects, GraphPackages, CatalogTemplates,
    ApiEntries, DesignerForms, DesignerComponents, LayoutPages, TestRuns,
    [], SettingEntries, WorkspaceSymbols);
end;

procedure TMainForm.OpenCommandCenter;
begin
  OpenQuickPick(qplCommands);
end;

procedure TMainForm.CloseCommandCenter;
begin
  CloseQuickPick;
end;

function TMainForm.QuickPickSourceItems(
  AList: TTyQuickPickList): TTyPickItems;
var
  CommandIds: TTyShippedCommands;
begin
  Result := nil;
  case AList of
    qplQuickOpen:
      begin
        QueryCenter('');
        Result := QuickOpenPickItems(FCenterItems);
      end;
    qplBuildContext:
      Result := BuildContextPickItems(LoadedProjectPaths(False),
        FController.ActiveProjectPath, BuildModeNames,
        FController.ActiveConfiguration, FController.ActiveTarget, '');
    qplLaunch:
      Result := LaunchPickItems(LoadedProjectPaths(True),
        FController.StartupProjectPath, LaunchProfileNames,
        FController.ActiveProfileName);
    qplToolchain:
      Result := ToolchainPickItems(ToolchainIds,
        FController.ActiveBuildContext.ToolchainId);
    qplOperations:
      Result := OperationPickItems(FOperations);
    qplKeybindings:
      begin
        ShippedCommandIds(CommandIds);
        Result := KeybindingPickItems(FKeybindings, CommandIds);
      end;
  end;
end;

procedure TMainForm.OpenQuickPick(AList: TTyQuickPickList);
var
  Anchor: TPoint;
begin
  FQuickPickInvokeWanted := False;
  FQuickPickCloseWanted := False;
  if not QuickPickShowing then
    RememberOpenedFrom(FQuickPickOpenedFrom);
  FQuickPickList := AList;
  FQuickPickFrame.Prepare(AList);
  FQuickPickItems := QuickPickSourceItems(AList);
  RenderQuickPick;
  Anchor := CommandCenterButton.ClientToScreen(Point(0, 0));
  FQuickPick.Target := QuickPickOpener(AList);
  FQuickPick.Prepare;
  FQuickPick.ShowAt(Rect(Anchor.X, Anchor.Y,
    Anchor.X + CommandCenterButton.Width,
    Anchor.Y + CommandCenterButton.Height));
end;

procedure TMainForm.CloseQuickPick;
begin
  FQuickPickInvokeWanted := False;
  FQuickPickCloseWanted := False;
  FQuickPick.Hide;
end;

function TMainForm.QuickPickShowing: Boolean;
begin
  Result := Assigned(FQuickPick) and FQuickPick.Showing;
end;

procedure TMainForm.RenderQuickPick;
begin
  if FQuickPickList = qplCommands then
  begin
    SyncCenterEnablement;
    QueryCenter(FQuickPickFrame.QueryEdit.Text);
    FQuickPickFrame.View.Render(CenterPickItems(FCenterItems));
  end
  else
  begin
    if FQuickPickList = qplBuildContext then
      FQuickPickItems := BuildContextPickItems(LoadedProjectPaths(False),
        FController.ActiveProjectPath, BuildModeNames,
        FController.ActiveConfiguration, FController.ActiveTarget,
        Trim(FQuickPickFrame.QueryEdit.Text));
    FQuickPickFrame.View.Render(FilterPickItems(FQuickPickItems,
      Trim(FQuickPickFrame.QueryEdit.Text)));
  end;
end;

procedure TMainForm.HandleQuickPickQueryChange(Sender: TObject);
begin
  RenderQuickPick;
end;

procedure TMainForm.HandleQuickPickInvokeRequest(Sender: TObject);
begin
  FQuickPickInvokeWanted := True;
  PollSoon;
end;

procedure TMainForm.HandleQuickPickCloseRequest(Sender: TObject);
begin
  FQuickPickCloseWanted := True;
  PollSoon;
end;

procedure TMainForm.HandleQuickPickShow(Sender: TObject);
begin
  if FQuickPickFrame.QueryEdit.CanSetFocus then
    FQuickPickFrame.QueryEdit.SetFocus;
end;

procedure TMainForm.HandleQuickPickHide(Sender: TObject);
begin
  FQuickPickInvokeWanted := False;
  FQuickPickCloseWanted := False;
  ReturnFocusAfterPopover(FQuickPickOpenedFrom);
end;

procedure TMainForm.RememberOpenedFrom(var AOpenedFrom: TWinControl);
begin
  AOpenedFrom := ActiveControl;
  if Assigned(AOpenedFrom) then
    AOpenedFrom.FreeNotification(Self);
end;

procedure TMainForm.ReturnFocusAfterPopover(var AOpenedFrom: TWinControl);
var
  Target: TWinControl;
begin
  Target := AOpenedFrom;
  AOpenedFrom := nil;
  if Assigned(ActiveControl) and (ActiveControl <> Target) and
    (ActiveControl <> CommandCenterButton) and
    (ActiveControl <> FLeftBar) then
    Exit;
  if not Assigned(Target) or (Target = CommandCenterButton) or
    not ContainsControl(Target) or not Target.CanFocus then
    Target := FCodeEditor;
  if Target.CanFocus then
    ActiveControl := Target;
end;

procedure TMainForm.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then
    Exit;
  if AComponent = FQuickPickOpenedFrom then
    FQuickPickOpenedFrom := nil;
  if AComponent = FNotificationsOpenedFrom then
    FNotificationsOpenedFrom := nil;
end;

procedure TMainForm.RunPendingQuickPick;
begin
  if FQuickPickCloseWanted then
    CloseQuickPick
  else if FQuickPickInvokeWanted then
  begin
    FQuickPickInvokeWanted := False;
    InvokeQuickPickSelection;
  end;
end;

procedure TMainForm.InvokeQuickPickSelection;
var
  Center: TTyCenterItem;
  Chosen: TTyPickItem;
begin
  if not QuickPickShowing then
    Exit;
  if not FQuickPickFrame.View.TrySelected(Chosen) then
    Exit;
  if not Chosen.Enabled then
    Exit;
  case FQuickPickList of
    qplCommands, qplQuickOpen:
      begin
        if (Chosen.Tag < 0) or (Chosen.Tag > High(FCenterItems)) then
          Exit;
        Center := FCenterItems[Chosen.Tag];
        CloseQuickPick;
        RunCenterItem(Center);
      end;
    qplOperations:
      begin
        CloseQuickPick;
        FOperations.RequestCancel(Chosen.Id);
      end;
    qplBuildContext, qplLaunch, qplToolchain:
      begin
        CloseQuickPick;
        ApplyPickedContext(Chosen.Id);
      end;
  else
    CloseQuickPick;
  end;
end;

function TMainForm.QuickPickTitlesForTest: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  if not QuickPickShowing then
    Exit;
  SetLength(Result, FQuickPickFrame.ResultsList.Items.Count);
  for Index := 0 to FQuickPickFrame.ResultsList.Items.Count - 1 do
    Result[Index] := FQuickPickFrame.ResultsList.Items[Index].Caption;
end;

function TMainForm.QuickPickDetailsForTest: TStringArray;
var
  Index: Integer;
  Item: TTyListItem;
begin
  Result := nil;
  if not QuickPickShowing then
    Exit;
  SetLength(Result, FQuickPickFrame.ResultsList.Items.Count);
  for Index := 0 to FQuickPickFrame.ResultsList.Items.Count - 1 do
  begin
    Item := FQuickPickFrame.ResultsList.Items[Index];
    Result[Index] := '';
    if Item.SubItems.Count > 0 then
      Result[Index] := Item.SubItems[0];
  end;
end;

function TMainForm.QuickPickSelectedForTest: Integer;
begin
  Result := FQuickPickFrame.Surface.SelectedRow;
end;

function TMainForm.QuickPickListForTest: TTyQuickPickList;
begin
  Result := FQuickPickList;
end;

procedure TMainForm.ClickStatusItemForTest(AItem: TTyStatusItem);
begin
  ClickStatusItem(AItem);
end;

procedure TMainForm.InvokeQuickPickItemForTest(const AId: string);
begin
  if not QuickPickShowing then
    raise Exception.Create('The quick pick is not showing.');
  if not FQuickPickFrame.View.TrySelectId(AId) then
    raise Exception.CreateFmt('No quick pick item has the id %s.', [AId]);
  InvokeQuickPickSelection;
end;

procedure TMainForm.HandleToastClosed(Sender: TObject);
begin
  if FClosedToasts.IndexOf(Sender) < 0 then
    FClosedToasts.Add(Sender);
end;

procedure TMainForm.HandleToastHostArea(Sender: TObject; var AArea: TRect);
var
  StatusTop: Integer;
begin
  if not Assigned(FStatusBar) or not FStatusBar.IsVisible then
    Exit;
  StatusTop := FStatusBar.ClientToScreen(Classes.Point(0, 0)).Y;
  if StatusTop < AArea.Bottom then
    AArea.Bottom := StatusTop;
end;

procedure TMainForm.RefreshToasts;
var
  Index: Integer;
  Card: TObject;
begin
  FToasts.ClearExpired(GetTickCount64);
  for Index := 0 to FClosedToasts.Count - 1 do
  begin
    Card := TObject(FClosedToasts[Index]);
    FToastCards.Remove(Card);
    Card.Free;
  end;
  FClosedToasts.Clear;
end;

function TMainForm.PopoverShowing: Boolean;
begin
  Result := QuickPickShowing or RenameBoxShowing or NotificationsShowing;
end;

function TMainForm.ToastCardCount: Integer;
begin
  Result := FToastCards.Count;
end;

function TMainForm.GetToastCard(AIndex: Integer): tyControls.Notification.TTyNotification;
begin
  Result := tyControls.Notification.TTyNotification(FToastCards[AIndex]);
end;

procedure TMainForm.FilterCommandCenter(const AQuery: string);
var
  Opened: Boolean;
begin
  Opened := not QuickPickShowing or (FQuickPickList <> qplCommands);
  if Opened then
    OpenQuickPick(qplCommands);
  if FQuickPickFrame.QueryEdit.Text <> AQuery then
    FQuickPickFrame.QueryEdit.Text := AQuery
  else if not Opened then
    RenderQuickPick;
end;

procedure TMainForm.RenderOperations;
var
  Chosen: TTyPickItem;
  HadChoice: Boolean;
begin
  if not QuickPickShowing or (FQuickPickList <> qplOperations) then
    Exit;
  HadChoice := FQuickPickFrame.View.TrySelected(Chosen);
  FQuickPickItems := OperationPickItems(FOperations);
  RenderQuickPick;
  if HadChoice then
    FQuickPickFrame.View.TrySelectId(Chosen.Id);
end;

procedure TMainForm.OpenOperations;
begin
  OpenQuickPick(qplOperations);
end;

procedure TMainForm.StartOperationForTest(const AKind, ATitle,
  AContext: string);
begin
  FOperations.StartOperation(AKind, ATitle, AContext);
end;

procedure TMainForm.RenderNotifications;
begin
  FNotificationsShown := FNotifications.ListNotifications;
  FNotificationsFrame.Render(FNotifications);
end;

procedure TMainForm.OpenNotifications;
var
  Cell: TRect;
  Origin: TPoint;
begin
  if NotificationsShowing then
    Exit;
  RememberOpenedFrom(FNotificationsOpenedFrom);
  if PanelOfItem(siNotifications) < 0 then
    RefreshStatusItems;
  RenderNotifications;
  Cell := FStatusBar.PanelRect(PanelOfItem(siNotifications));
  Origin := FStatusBar.ClientToScreen(Point(0, 0));
  FNotificationsPopover.Target := FStatusBar;
  FNotificationsPopover.Prepare;
  FNotificationsPopover.ShowAt(Rect(Origin.X + Cell.Left, Origin.Y,
    Origin.X + Cell.Right, Origin.Y + FStatusBar.Height));
end;

procedure TMainForm.CloseNotifications;
begin
  FNotificationsPopover.Hide;
end;

procedure TMainForm.ToggleNotifications;
begin
  if NotificationsShowing then
    CloseNotifications
  else
    OpenNotifications;
end;

function TMainForm.NotificationsShowing: Boolean;
begin
  Result := Assigned(FNotificationsPopover) and FNotificationsPopover.Showing;
end;

function TMainForm.NotificationTitlesForTest: TStringArray;
var
  Index: Integer;
begin
  SetLength(Result, FNotificationsFrame.NotificationsList.Items.Count);
  for Index := 0 to High(Result) do
    Result[Index] := FNotificationsFrame.NotificationsList.TitleOf(Index);
end;

function TMainForm.NotificationDetailsForTest: TStringArray;
var
  Index: Integer;
begin
  SetLength(Result, FNotificationsFrame.NotificationsList.Items.Count);
  for Index := 0 to High(Result) do
    Result[Index] := FNotificationsFrame.NotificationsList.SubtitleOf(Index);
end;

function TMainForm.NotificationIconsForTest: TStringArray;
var
  Index: Integer;
begin
  SetLength(Result, FNotificationsFrame.NotificationsList.Items.Count);
  for Index := 0 to High(Result) do
    Result[Index] := FNotificationsFrame.Surface.IconNameOf(Index);
end;

function TMainForm.BellIconForTest: string;
begin
  Result := BellIconName;
end;

procedure TMainForm.HandleNotificationsShow(Sender: TObject);
begin
  if FNotificationsFrame.NotificationsList.CanSetFocus then
    FNotificationsFrame.NotificationsList.SetFocus;
end;

procedure TMainForm.HandleNotificationsHide(Sender: TObject);
begin
  ReturnFocusAfterPopover(FNotificationsOpenedFrom);
end;

procedure TMainForm.HandleNotificationsRowActivate(ARow: TTyListRowId);
begin
  if (ARow < 0) or (ARow > High(FNotificationsShown)) then
    Exit;
  FNotifications.Acknowledge(FNotificationsShown[ARow].Id);
  if FNotificationsShown[ARow].Source = RecoveryNotificationSource then
    FRecoveryWelcomeRequested := True;
  RenderNotifications;
  RefreshCommandState;
end;

procedure TMainForm.HandleNotificationsClear(Sender: TObject);
var
  Index: Integer;
  Listed: TTyNotifications;
begin
  Listed := FNotifications.ListNotifications;
  for Index := 0 to High(Listed) do
    if not Listed[Index].Acknowledged then
      FNotifications.Acknowledge(Listed[Index].Id);
  RenderNotifications;
  RefreshCommandState;
end;

procedure TMainForm.PostNotificationForTest(AKind: TTyNotificationKind;
  const ATitle, ADetail, ASource: string);
begin
  FNotifications.Notify(AKind, ATitle, ADetail, ASource);
end;

function TMainForm.OperationContextText: string;
begin
  Result := '';
  if Assigned(FController.BuildContextProject) then
    Result := FController.BuildContextProject.Path
  else if Assigned(FController.Document) then
    Result := FController.Document.Path;
end;

function TMainForm.StageBuildOperationForTest(const AContext: string): string;
begin
  if (FOpenOperationKind = aosBuilding) and (FOpenOperationId <> '') then
    FProblems.RetireOperation(FOpenOperationId);
  FOpenOperationKind := aosBuilding;
  FOpenOperationId := FOperations.StartOperation('build', 'Build', AContext);
  Result := FOpenOperationId;
end;

function TMainForm.ShelfPageForTest: string;
begin
  Result := '';
  if Assigned(FLayout) then
    Result := FLayout.ActivePage;
end;

function TMainForm.ShelfCollapsedForTest: Boolean;
begin
  Result := True;
  if Assigned(FLayout) then
    Result := FLayout.BottomCollapsed;
end;

procedure TMainForm.StageShelfForTest(const APageId: string;
  ACollapsed: Boolean);
begin
  if not Assigned(FLayout) then
    Exit;
  FLayout.SelectPage(APageId);
  if FLayout.BottomCollapsed <> ACollapsed then
    FLayout.ToggleBottom;
  ApplyLayout;
  StoreLayout;
end;

procedure TMainForm.ResetToolWindowLayout;
begin
  if Assigned(FToolMgr) then
    FToolMgr.ResetLayout;
  if Assigned(FExplorerSections) then
  begin
    FExplorerSections.Sections.OnLayoutChanged := nil;
    try
      FExplorerSections.Sections.LoadLayoutFromString(FDefaultSectionLayout);
    finally
      FExplorerSections.Sections.OnLayoutChanged :=
        @HandleExplorerSectionsChanged;
    end;
  end;
  StoreLayout;
end;

procedure TMainForm.RevealOutline;
begin
  if not Assigned(FExplorerSections) then
    Exit;
  FExplorerSections.OutlineSection.Collapsed := False;
  RevealSideWindow(FFilesWin, FOutlineFrame.OutlineTree);
end;

procedure TMainForm.RevealFolders;
begin
  if not Assigned(FExplorerSections) then
    Exit;
  FExplorerSections.FoldersSection.Collapsed := False;
  RevealSideWindow(FFilesWin, SideWindowFocus(FFilesWin));
end;

procedure TMainForm.WriteTerminalOutputForTest(const AData: RawByteString);
begin
  PushTerminalOutput(AData);
end;

function TMainForm.TerminalControlTextForTest: string;
var
  I: Integer;
  View: tyControls.Terminal.TTyTerminalView;
begin
  Result := '';
  if not Assigned(FTerminalControl) then
    Exit;
  View := FTerminalControl as tyControls.Terminal.TTyTerminalView;
  for I := 0 to View.Core.Buffer.Length - 1 do
  begin
    if I > 0 then
      Result := Result + #10;
    Result := Result + View.Core.Buffer.TranslateBufferLineToString(I, True);
  end;
end;

function TMainForm.TerminalSessionLabelForTest: string;
begin
  if not Assigned(FTerminalSession) then
    Exit('');
  Result := FTerminalSession.SessionLabel;
end;

function TMainForm.TerminalTabCountForTest: Integer;
begin
  if not Assigned(FTerminalTabs) then
    Exit(0);
  Result := FTerminalTabs.Count;
end;

function TMainForm.TerminalActiveTabForTest: Integer;
begin
  if not Assigned(FTerminalTabs) then
    Exit(-1);
  Result := FTerminalTabs.ActiveIndex;
end;

procedure TMainForm.RenameTerminalTabForTest(AIndex: Integer;
  const ATitle: string);
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  FTerminalTabs.RenameTab(AIndex, ATitle);
  RefreshTerminalTabStrip;
end;

procedure TMainForm.SetTerminalTabColorForTest(AIndex: Integer;
  const AColor: string);
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  FTerminalTabs.SetTabColor(AIndex, AColor);
  RefreshTerminalTabStrip;
end;

procedure TMainForm.SetTerminalTabIconForTest(AIndex: Integer;
  const AIcon: string);
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  FTerminalTabs.SetTabIcon(AIndex, AIcon);
  RefreshTerminalTabStrip;
end;

procedure TMainForm.OpenTerminalTabInForTest(const ADir: string);
var
  TerminalIndex: Integer;
  TerminalProfile: TTyShellProfile;
  TerminalProfiles: TTyShellProfileArray;
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  TerminalProfiles := TTyShellProfiles.Detect;
  TerminalIndex := TTyShellProfiles.FindByName(TerminalProfiles,
    TerminalProfileCmd);
  if TerminalIndex < 0 then
    TerminalIndex := 0;
  TerminalProfile := TerminalProfiles[TerminalIndex];
  FTerminalSession := FTerminalTabs.AddSession(TerminalProfile,
    TerminalDefaultCols, TerminalDefaultRows, 0,
    CreateTerminalProvider, ADir);
  RefreshTerminalTabStrip;
end;

procedure TMainForm.SetTerminalRenameTextForTest(const AText: string);
begin
  if not Assigned(FTerminalRenameEdit) then
    Exit;
  FTerminalRenameEdit.Text := AText;
end;

function TMainForm.CreateTerminalProvider: ITyTerminalProvider;
begin
  Result := TTyConPtyProvider.Create;
end;

function TMainForm.StatusTextForTest: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to FStatusBar.Panels.Count - 1 do
    if FStatusBar.Panels[Index].Text <> '' then
    begin
      if Result <> '' then
        Result := Result + PresentationStatusSeparator;
      Result := Result + FStatusBar.Panels[Index].Text;
    end;
end;

function TMainForm.StatusItemText(AItem: TTyStatusItem): string;
begin
  case AItem of
    siProblems:
      Result := FStatusProblems;
    siOperations:
      begin
        Result := FController.StatusItemText(siOperations);
        if (Result <> '') and (FStatusActivity <> '') then
          Result := Result + ', ' + FStatusActivity
        else if FStatusActivity <> '' then
          Result := FStatusActivity;
      end;
    siNotifications:
      begin
        Result := '';
        if FNotifications.ActiveCount > 0 then
          Result := IntToStr(FNotifications.ActiveCount);
      end;
    siCaret:
      begin
        Result := '';
        if (FController.StatusItemText(siLanguage) <> '') and
          (FCodeEditor.Carets.Count > 0) then
          Result := Format(StatusCaretFormat, [FCodeEditor.Carets[0].PosY + 1,
            FCodeEditor.Carets[0].PosX + 1]);
      end;
  else
    Result := FController.StatusItemText(AItem);
  end;
end;

procedure TMainForm.RefreshStatusItems;
const
  LeftItems: array[0..5] of TTyStatusItem = (siBranch, siProblems,
    siOperations, siBuildContext, siLaunch, siToolchain);
  RightItems: array[0..5] of TTyStatusItem = (siCaret, siEncoding,
    siLineEnding, siLanguage, siVersion, siNotifications);
  StatusBellIconWidth = 30;
  StatusItemPadding = 18;
  StatusIndicatorRoom = 22;
  StatusItemCharWidth = 7;
  StatusItemMaxWidth = 280;
  StatusItemMinWidth = 48;
  StatusBarEdges = 24;
var
  Texts: TStringList;
  Items: array of TTyStatusItem;
  Widths: array of Integer;

  procedure Take(AItem: TTyStatusItem);
  var
    Value: string;
  begin
    Value := StatusItemText(AItem);
    if (Value = '') and (AItem <> siNotifications) then
      Exit;
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)] := AItem;
    Texts.Add(Value);
  end;

  function NaturalWidth(const AText: string): Integer;
  begin
    Result := UTF8Length(AText) * StatusItemCharWidth + StatusItemPadding;
  end;

  function ItemWidth(AItem: TTyStatusItem; const AText: string): Integer;
  begin
    if AItem = siNotifications then
      Result := UTF8Length(AText) * StatusItemCharWidth + StatusBellIconWidth
    else if (AItem = siOperations) and (FOperations.ActiveCount > 0) then
      Result := NaturalWidth(AText) + StatusIndicatorRoom
    else
      Result := NaturalWidth(AText);
  end;

  function Fitted(const AText: string; AWidth: Integer): string;
  var
    Room: Integer;
  begin
    Result := AText;
    if NaturalWidth(AText) <= AWidth then
      Exit;
    Room := (AWidth - StatusItemPadding) div StatusItemCharWidth - 1;
    if Room < 1 then
      Room := 1;
    Result := UTF8Copy(AText, 1, Room) + StatusItemEllipsis;
  end;

var
  Item: TTyStatusItem;
  LeftCount, Index, Budget, LeftTotal, Cap: Integer;
  Panel: TTyStatusPanel;
  Shown: string;
  Same: Boolean;
begin
  Texts := TStringList.Create;
  try
    Items := nil;
    for Item in LeftItems do
      Take(Item);
    LeftCount := Length(Items);
    for Item in RightItems do
      Take(Item);
    SetLength(Widths, Length(Items));
    Budget := ScaleFormTo96(ClientWidth) - StatusBarEdges;
    for Index := 0 to High(Items) do
    begin
      Widths[Index] := ItemWidth(Items[Index], Texts[Index]);
      if Widths[Index] > StatusItemMaxWidth then
        Widths[Index] := StatusItemMaxWidth;
      if Index >= LeftCount then
        Dec(Budget, Widths[Index]);
    end;
    Cap := StatusItemMaxWidth;
    repeat
      LeftTotal := 0;
      for Index := 0 to LeftCount - 1 do
      begin
        if Widths[Index] > Cap then
          Widths[Index] := Cap;
        Inc(LeftTotal, Widths[Index]);
      end;
      Dec(Cap, 8);
    until (LeftTotal <= Budget) or (Cap < StatusItemMinWidth);
    Same := (Length(Items) = Length(FStatusPanelItems)) and
      (FStatusBar.Panels.Count = Length(Items) + 1);
    if Same then
      for Index := 0 to High(Items) do
        Same := Same and (Items[Index] = FStatusPanelItems[Index]);
    if not Same then
    begin
      FStatusBar.Panels.Clear;
      for Index := 0 to Length(Items) do
        FStatusBar.Panels.Add;
      FStatusPanelItems := Copy(Items);
    end;
    for Index := 0 to High(Items) do
    begin
      if Index < LeftCount then
        Panel := FStatusBar.Panels[Index]
      else
        Panel := FStatusBar.Panels[Index + 1];
      if Items[Index] = siNotifications then
      begin
        Shown := Texts[Index];
        Panel.Style := psOwnerDraw;
      end
      else if (Items[Index] = siOperations) and
        (FOperations.ActiveCount > 0) then
        Shown := Fitted(Texts[Index], Widths[Index] - StatusIndicatorRoom)
      else
        Shown := Fitted(Texts[Index], Widths[Index]);
      if Panel.Text <> Shown then
        Panel.Text := Shown;
      if Panel.Width <> Widths[Index] then
        Panel.Width := Widths[Index];
    end;
    Panel := FStatusBar.Panels[LeftCount];
    Panel.Text := '';
    Panel.Width := 0;
    FStatusLeftCount := LeftCount;
    PositionStatusIndicator;
  finally
    Texts.Free;
  end;
end;

function StatusItemOpensList(AItem: TTyStatusItem;
  out AList: TTyQuickPickList): Boolean;
begin
  Result := True;
  case AItem of
    siBuildContext:
      AList := qplBuildContext;
    siLaunch:
      AList := qplLaunch;
    siToolchain:
      AList := qplToolchain;
    siOperations:
      AList := qplOperations;
  else
    Result := False;
  end;
end;

function TMainForm.QuickPickOpener(AList: TTyQuickPickList): TControl;
var
  Item: TTyStatusItem;
  Opens: TTyQuickPickList;
begin
  for Item := Low(TTyStatusItem) to High(TTyStatusItem) do
    if StatusItemOpensList(Item, Opens) and (Opens = AList) then
      Exit(FStatusBar);
  Result := CommandCenterButton;
end;

procedure TMainForm.HandleStatusPanelClick(Sender: TObject;
  APanel: TTyStatusPanel);
var
  Item: TTyStatusItem;
begin
  if ItemOfPanel(APanel.Index, Item) then
    ClickStatusItem(Item);
end;

procedure TMainForm.HandleStatusIndicatorMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and
    FStatusIndicator.ClientRect.Contains(Point(X, Y)) then
    ClickStatusItem(siOperations);
end;

procedure TMainForm.ClickStatusItem(AItem: TTyStatusItem);
var
  Opens: TTyQuickPickList;
begin
  if StatusItemOpensList(AItem, Opens) then
  begin
    if QuickPickShowing and (FQuickPickList = Opens) then
      CloseQuickPick
    else
      OpenQuickPick(Opens);
    Exit;
  end;
  case AItem of
    siProblems:
      SelectBottomPage(LayoutPageProblems);
    siBranch:
      RevealSideWindow(FSourceControlWin,
        SideWindowFocus(FSourceControlWin));
    siNotifications:
      ToggleNotifications;
  end;
end;

function TMainForm.PanelOfItem(AItem: TTyStatusItem): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FStatusPanelItems) do
    if FStatusPanelItems[Index] = AItem then
    begin
      if Index < FStatusLeftCount then
        Result := Index
      else
        Result := Index + 1;
      Exit;
    end;
  Result := -1;
end;

function TMainForm.ItemOfPanel(APanel: Integer;
  out AItem: TTyStatusItem): Boolean;
begin
  AItem := siBranch;
  Result := False;
  if (APanel < 0) or (APanel = FStatusLeftCount) then
    Exit;
  if APanel > FStatusLeftCount then
    Dec(APanel);
  if APanel >= Length(FStatusPanelItems) then
    Exit;
  AItem := FStatusPanelItems[APanel];
  Result := True;
end;

function TMainForm.BellIconName: string;
begin
  if FNotifications.ActiveCount > 0 then
    Result := 'bell-dot'
  else
    Result := 'bell';
end;

procedure TMainForm.HandleStatusBarDrawPanel(AStatusBar: TTyCustomStatusBar;
  APanel: TTyStatusPanel; APainter: TTyPainter; const ARect: TRect);
var
  Glyph: TBGRABitmap;
  IconRect: TRect;
  Ink: TTyColor;
  Side, TextLeft: Integer;
begin
  if APanel.Index <> PanelOfItem(siNotifications) then
    Exit;
  Ink := FStatusBar.PanelTextStyle.TextColor;
  Side := APainter.Scale(14);
  IconRect := Rect(ARect.Left + APainter.Scale(6),
    ARect.Top + ((ARect.Bottom - ARect.Top) - Side) div 2,
    ARect.Left + APainter.Scale(6) + Side,
    ARect.Top + ((ARect.Bottom - ARect.Top) - Side) div 2 + Side);
  Glyph := TyLucideFont.RenderGlyph(BellIconName, APainter.Dev(Side), Ink);
  try
    APainter.DrawGlyphBitmap(IconRect, Glyph);
  finally
    Glyph.Free;
  end;
  TextLeft := IconRect.Right + APainter.Scale(4);
  if APanel.Text <> '' then
    FStatusBar.DrawPanelText(APainter,
      Rect(TextLeft, ARect.Top, ARect.Right, ARect.Bottom), APanel.Text);
end;

procedure TMainForm.PositionStatusIndicator;
var
  Index: Integer;
begin
  if not Assigned(FStatusIndicator) then
    Exit;
  Index := PanelOfItem(siOperations);
  if (Index < 0) or (FOperations.ActiveCount = 0) then
  begin
    FStatusIndicator.Active := False;
    FStatusIndicator.Visible := False;
    Exit;
  end;
  if FStatusBar.Panels[Index].Control <> FStatusIndicator then
    FStatusBar.Panels[Index].Control := FStatusIndicator;
  FStatusIndicator.Visible := True;
  FStatusIndicator.Active := True;
end;

function TMainForm.LoadedProjectPaths(AIncludeStartup: Boolean): TStringArray;
var
  GroupIndex, Index: Integer;

  procedure Add(const APath: string);
  var
    Known: Integer;
  begin
    if APath = '' then
      Exit;
    for Known := 0 to High(Result) do
      if Result[Known] = APath then
        Exit;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := APath;
  end;

begin
  Result := nil;
  for GroupIndex := 0 to FController.Graph.GroupCount - 1 do
    for Index := 0 to FController.Graph.Groups[GroupIndex].TargetCount - 1 do
      Add(FController.Graph.Groups[GroupIndex].Targets[Index].Path);
  if Assigned(FController.Project) then
    Add(FController.Project.Path);
  if AIncludeStartup then
    Add(FController.StartupProjectPath);
end;

function TMainForm.LaunchProfileNames: TStringArray;
var
  Index: Integer;
  Reason: string;
  Store: TTyLaunchProfileStore;
begin
  Result := nil;
  if not FWorkspace.IsOpen then
    Exit;
  Store := TTyLaunchProfileStore.Create(
    LaunchProfileSidecarPath(FWorkspace.Root));
  try
    if Store.Load(Reason) then
    begin
      SetLength(Result, Store.Count);
      for Index := 0 to Store.Count - 1 do
        Result[Index] := Store.Profiles[Index].Name;
    end;
  finally
    Store.Free;
  end;
end;

function TMainForm.ToolchainIds: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  if not Assigned(FStartCenterModel) then
    Exit;
  SetLength(Result, FStartCenterModel.Registry.Count);
  for Index := 0 to High(Result) do
    Result[Index] := FStartCenterModel.Registry[Index].Id;
end;

function TMainForm.BuildModeNames: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  if not Assigned(FController.Project) then
    Exit;
  SetLength(Result, FController.Project.BuildModeCount);
  for Index := 0 to High(Result) do
    Result[Index] := FController.Project.BuildModes[Index].Name;
end;

procedure TMainForm.ApplyPickedContext(const AId: string);
var
  Rest: string;
  Target: TTyBuildTarget;
  Dash: Integer;

  function Takes(const APrefix: string): Boolean;
  begin
    Result := Copy(AId, 1, Length(APrefix)) = APrefix;
    if Result then
      Rest := Copy(AId, Length(APrefix) + 1, Length(AId));
  end;

begin
  if Takes('project:') then
    FController.SetActiveProject(Rest)
  else if Takes('mode:') then
    FController.SetActiveConfiguration(Rest)
  else if Takes('target:') then
  begin
    Target := Default(TTyBuildTarget);
    Dash := Pos('-', Rest);
    if Dash > 0 then
    begin
      Target.TargetCpu := Copy(Rest, 1, Dash - 1);
      Target.TargetOs := Copy(Rest, Dash + 1, Length(Rest));
    end;
    FController.SetActiveTarget(Target);
  end
  else if Takes('startup:') then
    FController.SetStartupProject(Rest)
  else if Takes('profile:') then
    FController.SetActiveProfile(Rest)
  else if Takes('toolchain:') then
  begin
    if Assigned(FStartCenterModel) then
      FStartCenterModel.BindDefaultToolchain(Rest);
  end;
  RefreshCommandState;
end;

procedure TMainForm.RunActiveProfile;
var
  Profile: TTyLaunchProfile;
  ProfileName, Reason: string;
  Store: TTyLaunchProfileStore;
begin
  if not FWorkspace.IsOpen then
  begin
    FDialogs.ReportMessage(RunProfileNeedsWorkspace);
    Exit;
  end;
  ProfileName := FController.ActiveProfileName;
  if ProfileName = '' then
  begin
    FDialogs.ReportMessage(RunProfileNeedsProfile);
    Exit;
  end;
  Store := TTyLaunchProfileStore.Create(
    LaunchProfileSidecarPath(FWorkspace.Root));
  try
    if not Store.Load(Reason) then
    begin
      FDialogs.ReportMessage(Reason);
      Exit;
    end;
    if not Store.TryFind(ProfileName, Profile) then
    begin
      FDialogs.ReportMessage(Format(RunProfileUnknown,
        [ProfileName, Store.Path]));
      Exit;
    end;
    FController.RunProfile(Profile, FController.Graph);
  finally
    Store.Free;
  end;
  RefreshCommandState;
end;

function TMainForm.StageRunOperationForTest(const AContext: string): string;
begin
  FOpenOperationKind := aosRunning;
  FOpenOperationId := FOperations.StartOperation('run', 'Run', AContext);
  Result := FOpenOperationId;
end;

procedure TMainForm.ShowToast(const ATitle, AContext: string;
  AType: TTyNotificationType);
var
  Card: tyControls.Notification.TTyNotification;
begin
  FToasts.PostToast(ATitle + ': ' + AContext, GetTickCount64);
  Card := tyControls.Notification.TTyNotification.Create(Self);
  Card.Title := ATitle;
  Card.Message := AContext;
  Card.NotificationType := AType;
  Card.Position := npBottomRight;
  Card.HostForm := Self;
  Card.OnGetHostArea := @HandleToastHostArea;
  Card.OnClose := @HandleToastClosed;
  FToastCards.Add(Card);
  if Visible then
    Card.Show;
end;

procedure TMainForm.ShowRelaunchToast;
var
  Card: tyControls.Notification.TTyNotification;
begin
  FRelaunchOffered := True;
  Card := tyControls.Notification.TTyNotification.Create(Self);
  Card.Title := ToastRelaunchTitle;
  Card.Message := ToastRelaunchMessage;
  Card.NotificationType := atInfo;
  Card.Duration := 0;
  Card.Position := npBottomRight;
  Card.HostForm := Self;
  Card.OnGetHostArea := @HandleToastHostArea;
  Card.OnClose := @HandleToastClosed;
  Card.OnClick := @HandleRelaunchToastClick;
  FToastCards.Add(Card);
  if Visible then
    Card.Show;
end;

procedure TMainForm.HandleRelaunchToastClick(Sender: TObject);
begin
  FRelaunchRequested := True;
end;

function TMainForm.RelaunchOpenPath: string;
begin
  Result := '';
  if Assigned(FController.Document) and (FController.Document.Path <> '') then
    Result := FController.Document.Path
  else if FController.Graph.GroupCount > 0 then
    Result := FController.Graph.Groups[0].Path
  else if FController.ActiveProjectPath <> '' then
    Result := FController.ActiveProjectPath;
end;

procedure TMainForm.RelaunchNow;
begin
  if not FController.RelaunchAvailable then
    Exit;
  if not FController.ConfirmClose then
    Exit;
  SaveSession;
  WriteLayout;
  if not FController.Relaunch(RelaunchOpenPath) then
    Exit;
  FRelaunching := True;
  Close;
end;

procedure TMainForm.RevealFailedBuildShelf;
begin
  if not Assigned(FLayout) then
    Exit;
  if ShelfRevealForTransition(True) = False then
    Exit;
  if Assigned(FProblems) and (FProblems.Count > 0) then
    FLayout.SelectPage(LayoutPageProblems)
  else
    FLayout.SelectPage(LayoutPageOutput);
  if FLayout.BottomCollapsed then
    FLayout.ToggleBottom;
  ApplyLayout;
end;

procedure TMainForm.NoteControllerTransition(APrevious,
  ACurrent: TAppOperationState; ABuildSucceeded: Boolean; AExitCode: Integer;
  AStopped: Boolean);
var
  Detail: string;
  Started: TTyOperation;
begin
  if FOpenOperationId = '' then
    Exit;
  if ACurrent <> aosIdle then
    Exit;
  if (APrevious <> aosBuilding) and (APrevious <> aosRunning) and
    (APrevious <> aosStopping) then
    Exit;
  if FOperations.TryFind(FOpenOperationId, Started) = False then
  begin
    FOpenOperationId := '';
    FOpenOperationKind := aosIdle;
    Exit;
  end;
  Detail := 'exit code ' + IntToStr(AExitCode);
  if FOpenOperationKind = aosBuilding then
  begin
    if AStopped then
    begin
      FOperations.FinishOperation(FOpenOperationId, opsCancelled, Detail);
      ShowToast(ToastBuildCancelled, Started.Context, atWarning);
    end
    else if ABuildSucceeded then
    begin
      FOperations.FinishOperation(FOpenOperationId, opsSucceeded, Detail);
      ShowToast(ToastBuildSucceeded, Started.Context, atSuccess);
      if FController.RelaunchAvailable and not FRelaunchOffered then
        ShowRelaunchToast;
    end
    else
    begin
      FOperations.FinishOperation(FOpenOperationId, opsFailed, Detail);
      FNotificationProducer.NoteBuildFinished(Started.Context, False, Detail);
      RenderNotifications;
      RevealFailedBuildShelf;
    end;
  end
  else if AStopped then
  begin
    FOperations.FinishOperation(FOpenOperationId, opsCancelled, Detail);
    ShowToast(ToastRunCancelled, Started.Context, atWarning);
  end
  else if AExitCode <> 0 then
  begin
    FOperations.FinishOperation(FOpenOperationId, opsFailed, Detail);
    FNotificationProducer.NoteRunFinished(Started.Context, AExitCode, False,
      Detail);
    RenderNotifications;
  end
  else
  begin
    FOperations.FinishOperation(FOpenOperationId, opsSucceeded, Detail);
    ShowToast(ToastRunFinished, Started.Context, atInfo);
  end;
  FOpenOperationId := '';
  FOpenOperationKind := aosIdle;
  RenderOperations;
  RefreshCommandState;
end;

procedure TMainForm.RegisterKeybindingDefaults;
begin
  FKeybindings.RegisterBinding('workbench.open', 'Ctrl+O', 'editor', '',
    0, 'default');
  FKeybindings.RegisterBinding('workbench.save', 'Ctrl+S', 'editor', '',
    0, 'default');
  FKeybindings.RegisterBinding('workbench.build', 'Ctrl+F9', '', '', 0,
    'default');
  FKeybindings.RegisterBinding('workbench.run', 'F9', '', '', 0, 'default');
  FKeybindings.RegisterBinding('workbench.stop', 'Ctrl+F2', '', '', 0,
    'default');
  FKeybindings.RegisterBinding('workbench.find', 'Ctrl+F', 'editor', '',
    0, 'default');
  FKeybindings.RegisterBinding('workbench.complete', 'Ctrl+Space',
    'editor', '', 0, 'default');
  FKeybindings.RegisterBinding('workbench.rename', 'F2', 'editor', '', 0,
    'default');
  FKeybindings.RegisterBinding('workbench.debug.start', 'Shift+F9', '', '', 0,
    'default');
  FKeybindings.RegisterBinding('workbench.debug.stepover', 'F8', '', '', 0,
    'default');
  FKeybindings.RegisterBinding('workbench.debug.stepinto', 'F7', '', '', 0,
    'default');
  FKeybindings.RegisterBinding('workbench.debug.stepout', 'Shift+F8', '', '',
    0, 'default');
  FKeybindings.RegisterBinding('workbench.debug.togglebreakpoint', 'F5',
    'editor', '', 0, 'default');
end;

procedure TMainForm.ShippedCommandIds(out ACommandIds: TTyShippedCommands);
begin
  ACommandIds[0] := 'workbench.open';
  ACommandIds[1] := 'workbench.save';
  ACommandIds[2] := 'workbench.build';
  ACommandIds[3] := 'workbench.run';
  ACommandIds[4] := 'workbench.stop';
  ACommandIds[5] := 'workbench.startcenter';
  ACommandIds[6] := 'workbench.bindtoolchain';
  ACommandIds[7] := 'workbench.find';
  ACommandIds[8] := 'workbench.complete';
  ACommandIds[9] := 'workbench.definition';
  ACommandIds[10] := 'workbench.references';
  ACommandIds[11] := 'workbench.terminal';
  ACommandIds[12] := 'workbench.runprofile';
  ACommandIds[13] := 'workbench.buildcontext';
  ACommandIds[14] := 'workbench.launch';
  ACommandIds[15] := 'workbench.toolchain';
  ACommandIds[16] := 'workbench.operations';
  ACommandIds[17] := 'workbench.rename';
  ACommandIds[18] := 'workbench.notifications';
  ACommandIds[19] := 'workbench.newitem';
  ACommandIds[20] := 'workbench.deploy';
  ACommandIds[21] := 'workbench.debug.start';
  ACommandIds[22] := 'workbench.debug.pause';
  ACommandIds[23] := 'workbench.debug.stepover';
  ACommandIds[24] := 'workbench.debug.stepinto';
  ACommandIds[25] := 'workbench.debug.stepout';
  ACommandIds[26] := 'workbench.debug.stop';
  ACommandIds[27] := 'workbench.debug.togglebreakpoint';
end;

procedure TMainForm.OpenKeybindings;
begin
  OpenQuickPick(qplKeybindings);
end;

procedure TMainForm.RegisterKeybindingForTest(const ACommandId, AChord,
  AWhen, APlatform: string; APriority: Integer; const ASource: string);
begin
  FKeybindings.RegisterBinding(ACommandId, AChord, AWhen, APlatform,
    APriority, ASource);
end;

procedure TMainForm.RunCenterCommand(const AId: string);
begin
  if AId = 'workbench.open' then
    HandleOpenClick(Self)
  else if AId = 'workbench.save' then
    HandleSaveClick(Self)
  else if AId = 'workbench.build' then
    HandleBuildClick(Self)
  else if AId = 'workbench.relaunch' then
    FRelaunchRequested := True
  else if AId = 'workbench.debug.start' then
    HandleDebugStartClick(Self)
  else if AId = 'workbench.debug.pause' then
    HandleDebugPauseClick(Self)
  else if AId = 'workbench.debug.stepover' then
    HandleDebugStepOverClick(Self)
  else if AId = 'workbench.debug.stepinto' then
    HandleDebugStepIntoClick(Self)
  else if AId = 'workbench.debug.stepout' then
    HandleDebugStepOutClick(Self)
  else if AId = 'workbench.debug.stop' then
    HandleDebugStopClick(Self)
  else if AId = 'workbench.debug.togglebreakpoint' then
    ToggleBreakpointAtCaret
  else if AId = 'workbench.debug.view' then
    RevealSideWindow(FDebugWin, SideWindowFocus(FDebugWin))
  else if AId = 'workbench.run' then
    HandleRunClick(Self)
  else if AId = 'workbench.stop' then
    HandleStopClick(Self)
  else if AId = 'workbench.startcenter' then
    HandleStartCenterClick(Self)
  else if AId = 'workbench.bindtoolchain' then
    HandleBindToolchainClick(Self)
  else if AId = 'workbench.find' then
    HandleFindClick(Self)
  else if AId = 'workbench.complete' then
    HandleCompleteClick(Self)
  else if AId = 'workbench.definition' then
    HandleDefinitionClick(Self)
  else if AId = 'workbench.references' then
    HandleReferencesClick(Self)
  else if AId = 'workbench.terminal' then
    HandleTerminalClick(Self)
  else if AId = 'workbench.outline' then
    RevealOutline
  else if AId = 'workbench.activitybar' then
    FocusActivityBar
  else if AId = 'workbench.runprofile' then
    RunActiveProfile
  else if AId = 'workbench.buildcontext' then
    OpenQuickPick(qplBuildContext)
  else if AId = 'workbench.launch' then
    OpenQuickPick(qplLaunch)
  else if AId = 'workbench.toolchain' then
    OpenQuickPick(qplToolchain)
  else if AId = 'workbench.operations' then
    OpenOperations
  else if AId = 'workbench.keybindings' then
    OpenKeybindings
  else if AId = 'workbench.rename' then
    StartRename
  else if AId = 'workbench.notifications' then
    ToggleNotifications
  else if AId = 'workbench.newitem' then
    OpenNewItem('')
  else if AId = 'workbench.deploy' then
    OpenDeployFlow
  else if AId = 'workbench.reloadfromdisk' then
    RequestChangeStep(cbsReload)
  else if AId = 'workbench.keepmine' then
    RequestChangeStep(cbsKeep)
  else if AId = 'workbench.mergefromdisk' then
    RequestChangeStep(cbsMerge);
end;

procedure TMainForm.RunCenterItem(const AChosen: TTyCenterItem);
var
  DesignerNode: TTyDesignerStructureNode;
  ExplorerError: string;
begin
  case AChosen.Kind of
    cikCommand:
      RunCenterCommand(AChosen.Id);
    cikDocumentSymbol:
      begin
        OpenDocument(AChosen.Id);
        FController.NavigateTo(AChosen.Line, AChosen.Column);
      end;
    cikTemplate:
      OpenNewItem(AChosen.Id);
    cikApiMember:
      FController.OpenExplorerMember(AChosen.Id, ExplorerError);
    cikWorkspaceSymbol:
      FController.OpenExplorerMember(AChosen.Title, ExplorerError);
    cikForm, cikComponent:
      if Assigned(FDesignerSelection) and Assigned(FDesignerStructure) and
        FDesignerStructure.FindByName(AChosen.Id, DesignerNode) then
        FDesignerSelection.SetSingle(AChosen.Id, 'center');
    cikLayout:
      if AChosen.Id = ApiExplorerTabId then
        OpenApiExplorer
      else
        SelectBottomPage(AChosen.Id);
    cikTest:
      SelectBottomPage(LayoutPageOutput);
    cikSetting:
      OpenSettingsFile;
  else
    OpenDocument(AChosen.Id);
  end;
end;

function TMainForm.OpenDocument: Boolean;
var
  Path: string;
begin
  Result := False;
  if not FController.CanOpen then
  begin
    FDialogs.ReportMessage(AppMessageOpenWhileBusy);
    Exit;
  end;
  if not FDialogs.AskOpenPath(Path) then
    Exit;
  Result := OpenDocument(Path);
end;

function TMainForm.OpenDocument(const APath: string): Boolean;
begin
  if SameText(ExtractFileExt(APath), GroupFileExtension) then
  begin
    Result := FController.OpenGroup(APath);
    if Result then
      AfterGroupOpened(APath);
    RefreshProjectExplorer;
    RefreshCommandState;
    Exit;
  end;
  if SameText(ExtractFileExt(APath), PackageFileExtension) then
  begin
    Result := FController.OpenPackage(APath);
    if Result then
      AfterPackageOpened(APath);
    RefreshProjectExplorer;
    RefreshCommandState;
    Exit;
  end;
  if SameText(ExtractFileExt(APath), ProjectFileExtension) then
  begin
    Result := FController.OpenProject(APath);
    if Result then
      AfterProjectOpened(APath);
    RefreshProjectExplorer;
    RefreshOutline;
    RefreshDocumentStrip;
    RefreshCommandState;
    Exit;
  end;
  Result := FController.OpenFile(APath);
  if Result then
  begin
    AfterDocumentOpened(APath);
    if (FEditorTabs.IndexOfPath(APath) >= 0) and
      FEditorTabs[FEditorTabs.IndexOfPath(APath)].Preview then
      FEditorTabs.Promote(FEditorTabs.IndexOfPath(APath));
  end;
  RefreshDocumentStrip;
  RefreshCommandState;
end;

function TMainForm.GetTerminalOpen: Boolean;
begin
  Result := Assigned(FTerminalSession) and FTerminalSession.IsOpen;
end;

procedure TMainForm.OpenFromCommandLine(const APath: string);
begin
  if not FileExists(APath) then
  begin
    NoteWorkbenchOutput(Format(MainFormCommandLineMissingFormat, [APath]));
    Exit;
  end;
  OpenDocument(ExpandFileName(APath));
end;

procedure TMainForm.RefreshProjectExplorer;
var
  Findings: TTyPackageHealthFindings;
  Generations: TTyDesignerGenerationRows;
begin
  if Assigned(FProjectView) then
  begin
    Findings := FController.EvaluatePackageHealth;
    SetLength(Generations, 0);
    FProjectView.Render(ProjectFacts, FController.Graph, Findings,
      Generations);
  end;
end;

function IsIdentifierPart(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z')) or
    ((AChar >= '0') and (AChar <= '9')) or (AChar = '_');
end;

function IdentifierPrefixAt(AEditor: TATSynEdit): string;
var
  Line: UnicodeString;
  Caret, Scan: Integer;
begin
  Result := '';
  if AEditor.Carets.Count = 0 then
    Exit;
  if (AEditor.Carets[0].PosY < 0) or
    (AEditor.Carets[0].PosY >= AEditor.Strings.Count) then
    Exit;
  Line := AEditor.Strings.Lines[AEditor.Carets[0].PosY];
  Caret := AEditor.Carets[0].PosX;
  if Caret > Length(Line) then
    Caret := Length(Line);
  Scan := Caret;
  while (Scan >= 1) and (Scan <= Length(Line)) and
    IsIdentifierPart(Line[Scan]) do
    Dec(Scan);
  if Caret > Scan then
    Result := string(Copy(Line, Scan + 1, Caret - Scan));
end;

function IdentifierSpanAt(AEditor: TATSynEdit;
  out AStart, AFinish: Integer): Boolean;
var
  Caret: Integer;
  Line: UnicodeString;
begin
  Result := False;
  AStart := 0;
  AFinish := 0;
  if AEditor.Carets.Count = 0 then
    Exit;
  if (AEditor.Carets[0].PosY < 0) or
    (AEditor.Carets[0].PosY >= AEditor.Strings.Count) then
    Exit;
  Line := AEditor.Strings.Lines[AEditor.Carets[0].PosY];
  Caret := AEditor.Carets[0].PosX;
  if Caret > Length(Line) then
    Caret := Length(Line);
  if Caret < 0 then
    Caret := 0;
  AStart := Caret;
  while (AStart > 0) and IsIdentifierPart(Line[AStart]) do
    Dec(AStart);
  AFinish := Caret;
  while (AFinish < Length(Line)) and IsIdentifierPart(Line[AFinish + 1]) do
    Inc(AFinish);
  Result := (AFinish > AStart) and
    not ((Line[AStart + 1] >= '0') and (Line[AStart + 1] <= '9'));
end;

procedure OffsetLineColumn(const AText: UnicodeString; AOffset: Integer;
  out ALine, AColumn: Integer);
var
  Index, LineStart: Integer;
begin
  ALine := 1;
  LineStart := 0;
  for Index := 1 to AOffset - 1 do
  begin
    if Index > Length(AText) then
      Break;
    if AText[Index] = #10 then
    begin
      Inc(ALine);
      LineStart := Index;
    end;
  end;
  AColumn := AOffset - LineStart;
end;

procedure TMainForm.HandleCompletionActivate(ARow: TTyListRowId);
begin
  FCompletionSurface.SelectRow(ARow);
  FCompletionActivated := True;
  PollSoon;
end;

procedure TMainForm.RunPendingCompletion;
begin
  FCompletionActivated := False;
  FCompletionDismiss := False;
  CommitCompletion;
end;

procedure TMainForm.HandleCompletionEditorExit(Sender: TObject);
begin
  FCompletionDismiss := True;
  PollSoon;
end;

function TMainForm.CompletionOpen: Boolean;
begin
  Result := Assigned(FCompletionList) and FCompletionList.Visible;
end;

procedure TMainForm.HandleCodeCaretChange(Sender: TObject);
begin
  if not Assigned(FController) then
    Exit;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.NoteCaretLine(FCodeEditor.Carets[0].PosY + 1);
  if CompletionOpen then
    UpdateCompletionAtCaret;
end;

procedure TMainForm.UpdateCompletionAtCaret;
var
  Prefix: string;
begin
  Prefix := IdentifierPrefixAt(FCodeEditor);
  if (FCodeEditor.Carets.Count = 0) or
    (FCodeEditor.Carets[0].PosY + 1 <> FCompletionLine) or
    (FCodeEditor.Carets[0].PosX - Length(Prefix) <> FCompletionStart) then
  begin
    HideCompletion;
    Exit;
  end;
  FCompletionPrefix := Prefix;
  if FCompletionView.Render(FCompletionItems, Prefix) = 0 then
    HideCompletion;
end;

function TMainForm.CompletionRowsForTest: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  if not CompletionOpen then
    Exit;
  SetLength(Result, FCompletionList.Items.Count);
  for Index := 0 to FCompletionList.Items.Count - 1 do
    Result[Index] := FCompletionList.Items[Index].Caption;
end;

function TMainForm.CompletionSelectedForTest: Integer;
begin
  Result := FCompletionSurface.SelectedRow;
end;

procedure TMainForm.HandleCompleteClick(Sender: TObject);
begin
  RequestCompletion;
end;

procedure TMainForm.HandleDefinitionClick(Sender: TObject);
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    ShowLanguageReason(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.GoToDefinition(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1);
  ExpectAnswer;
end;

procedure TMainForm.HandleReferencesClick(Sender: TObject);
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    ShowLanguageReason(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.RequestReferences(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1);
  ExpectAnswer;
end;

procedure TMainForm.HandleSearchClick(Sender: TObject);
begin
  FSearchedNeedle := UnicodeString(FSearchFrame.QueryEdit.Text);
  FSearchNoticeAt := GetTickCount64 + SearchNoticeAfterMs;
  FController.StartSearch(FSearchedNeedle, FSearchFrame.Options);
  ExpectAnswer;
end;

procedure TMainForm.RefreshSearch;
var
  Report: TTyWorkspaceSearchReport;
begin
  if FController.TakeSearchReport(Report) then
    FSearchView.Render(Report, FSearchedNeedle)
  else if FController.SearchPending and (FSearchNoticeAt > 0) and
    (GetTickCount64 >= FSearchNoticeAt) then
  begin
    FSearchNoticeAt := 0;
    FSearchView.RenderSearching(FSearchedNeedle);
  end;
end;

procedure TMainForm.HandleSearchActivate(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Path: string;
  Line, Column: Integer;
begin
  if not FSearchFrame.TryHitAt(Node, Path, Line, Column) then
    Exit;
  if not FController.NavigateToLocation(Path, Line, Column) then
    Exit;
  RefreshDocumentStrip;
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.RevealSearch;
var
  Selected: string;
begin
  Selected := '';
  if FCodeEditor.Visible and (FCodeEditor.Carets.Count > 0) then
    Selected := UTF8Encode(FCodeEditor.TextSelected);
  if (Selected <> '') and (Pos(#10, Selected) = 0) and
    (Pos(#13, Selected) = 0) then
    FSearchFrame.QueryEdit.Text := Selected;
  RevealSideWindow(FSearchWin, SideWindowFocus(FSearchWin));
  FSearchFrame.QueryEdit.SelectAll;
end;

procedure TMainForm.HandleRenameClick(Sender: TObject);
begin
  StartRename;
end;

function TMainForm.RenameBoxShowing: Boolean;
begin
  Result := Assigned(FRenamePopover) and FRenamePopover.Showing;
end;

procedure TMainForm.StartRename;
var
  Finish, Row, Start: Integer;
  First, Last: TATPoint;
  Anchor: TPoint;
begin
  if RenameBoxShowing then
    Exit;
  if not Assigned(FController.Document) or not FCodeEditor.Visible then
    Exit;
  if not IdentifierSpanAt(FCodeEditor, Start, Finish) then
    Exit;
  Row := FCodeEditor.Carets[0].PosY;
  DiscardRefactorPreview;
  FRenameWanted := rsNone;
  FRenameAwaiting := rsNone;
  FRenameOldName := string(Copy(FCodeEditor.Strings.Lines[Row], Start + 1,
    Finish - Start));
  FRenameLine := Row + 1;
  FRenameColumn := Start + 1;
  FRenameFrame.Prepare(FRenameOldName);
  First := FCodeEditor.CaretPosToClientPos(Point(Start, Row));
  Last := FCodeEditor.CaretPosToClientPos(Point(Finish, Row));
  if (First.Y < 0) or (Last.Y < 0) then
  begin
    First := Default(TATPoint);
    Last := Default(TATPoint);
  end;
  Anchor := FCodeEditor.ClientToScreen(Point(Integer(First.X),
    Integer(First.Y)));
  FRenamePopover.Prepare;
  FRenamePopover.ShowAt(Rect(Anchor.X, Anchor.Y,
    Anchor.X + Integer(Last.X - First.X),
    Anchor.Y + FCodeEditor.TextCharSize.Y));
end;

procedure TMainForm.HandleRenameApplyRequest(Sender: TObject);
begin
  FRenameWanted := rsApply;
  PollSoon;
end;

procedure TMainForm.HandleRenamePreviewRequest(Sender: TObject);
begin
  FRenameWanted := rsPreview;
  PollSoon;
end;

procedure TMainForm.HandleRenameCancelRequest(Sender: TObject);
begin
  FRenameWanted := rsCancel;
  PollSoon;
end;

procedure TMainForm.HandleRenameShow(Sender: TObject);
begin
  if FRenameFrame.NameEdit.CanSetFocus then
    FRenameFrame.NameEdit.SetFocus;
  FRenameFrame.NameEdit.SelectAll;
end;

procedure TMainForm.HandleRenameHide(Sender: TObject);
begin
  FRenameWanted := rsNone;
  FRenameAwaiting := rsNone;
  if not FRenameClosing then
    FController.CancelRename;
  if FCodeEditor.CanFocus then
    ActiveControl := FCodeEditor;
end;

procedure TMainForm.CloseRenameBox;
begin
  FRenameWanted := rsNone;
  FRenameClosing := True;
  try
    FRenamePopover.Hide;
  finally
    FRenameClosing := False;
  end;
end;

procedure TMainForm.HandleChangeMergeRequest(Sender: TObject);
begin
  FChangeWanted := cbsMerge;
end;

procedure TMainForm.HandleChangeReloadRequest(Sender: TObject);
begin
  FChangeWanted := cbsReload;
end;

procedure TMainForm.HandleChangeKeepRequest(Sender: TObject);
begin
  FChangeWanted := cbsKeep;
end;

function TMainForm.ChangeBarOffers(AStep: TTyChangeStep): Boolean;
begin
  Result := Assigned(FChangeBar) and FChangeBar.Visible;
  if not Result then
    Exit;
  case AStep of
    cbsMerge:
      Result := FChangeBar.MergeAction.Visible;
    cbsReload:
      Result := FChangeBar.ReloadAction.Visible;
    cbsKeep:
      Result := FChangeBar.KeepAction.Visible;
  else
    Result := False;
  end;
end;

procedure TMainForm.SetChangeCommandEnabled(const AId: string;
  AStep: TTyChangeStep; const AReason: string);
begin
  if ChangeBarOffers(AStep) then
    FCenterRegistry.SetEnabled(AId, True, '')
  else
    FCenterRegistry.SetEnabled(AId, False, AReason);
end;

procedure TMainForm.RequestChangeStep(AStep: TTyChangeStep);
begin
  if not ChangeBarOffers(AStep) then
    Exit;
  FChangeWanted := AStep;
  PollSoon;
end;

procedure TMainForm.RunPendingChange;
var
  ErrorText: string;
  Step: TTyChangeStep;
begin
  Step := FChangeWanted;
  FChangeWanted := cbsNone;
  case Step of
    cbsMerge:
      FController.MergeActiveExternalChange(ErrorText);
    cbsReload:
      FController.ReloadActiveDocument(ErrorText);
    cbsKeep:
      FController.KeepActiveDocument;
  else
    Exit;
  end;
  RefreshChangeBar;
end;

procedure TMainForm.RefreshChangeBar;
var
  Change: TTyExternalChange;
  Modified: Boolean;
begin
  if not Assigned(FChangeBar) then
    Exit;
  Change := NoExternalChange;
  if Assigned(FController.Document) and (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind in [etkCode, etkModule]) then
  begin
    Change := FController.ActiveExternalChange;
    NoteChangeOnDisk(FController.Document.Path, Change.Kind <> eckNone);
  end;
  if Change.Kind = eckNone then
  begin
    if FChangeBar.Visible then
    begin
      if FChangeBar.ContainsControl(ActiveControl) and
        FCodeEditor.CanSetFocus then
        FCodeEditor.SetFocus;
      FChangeBar.Visible := False;
    end;
    FChangeShown := Change;
    Exit;
  end;
  Modified := FController.Document.Modified;
  if not FChangeBar.Visible or (Change.Kind <> FChangeShown.Kind) or
    (Change.Path <> FChangeShown.Path) or
    (Change.ConflictLine <> FChangeShown.ConflictLine) or
    (Modified <> FChangeShownModified) then
  begin
    FChangeBar.ShowChange(Change, Modified);
    FChangeShown := Change;
    FChangeShownModified := Modified;
  end;
  if not FChangeBar.Visible then
    FChangeBar.Visible := True;
end;

procedure TMainForm.RunPendingRename;
var
  NewName: string;
  Step: TTyRenameStep;
begin
  if FRefactorPreviewDropWanted then
  begin
    FRefactorPreviewDropWanted := False;
    FreeRefactorPreview;
  end;
  Step := FRenameWanted;
  FRenameWanted := rsNone;
  if (Step = rsNone) or not RenameBoxShowing then
    Exit;
  NewName := Trim(FRenameFrame.NameEdit.Text);
  if (Step = rsCancel) or (NewName = FRenameOldName) then
  begin
    CloseRenameBox;
    FController.CancelRename;
    Exit;
  end;
  if not FController.RequestRename(FRenameLine, FRenameColumn,
    UnicodeString(NewName)) then
  begin
    FRenameAwaiting := rsNone;
    FRenameFrame.ShowReason(FController.PendingRenameReason);
    Exit;
  end;
  FRenameAwaiting := Step;
  FRenameFrame.ShowFinding;
  ExpectAnswer;
end;

procedure TMainForm.NoteRenameAnswer;
var
  Reason: string;
  Step: TTyRenameStep;
begin
  if (FRenameAwaiting = rsNone) or FController.RenameRequestPending then
    Exit;
  Step := FRenameAwaiting;
  FRenameAwaiting := rsNone;
  if not FController.PendingRenameValid then
  begin
    FRenameFrame.ShowReason(FController.PendingRenameReason);
    Exit;
  end;
  if Step = rsPreview then
  begin
    CloseRenameBox;
    OpenRefactorPreview;
    Exit;
  end;
  if not FController.CommitRename(Reason) then
  begin
    FRenameFrame.ShowReason(Reason);
    Exit;
  end;
  CloseRenameBox;
  RefreshDocumentStrip;
end;

procedure TMainForm.OpenRefactorPreview;
var
  ActionsHost: TWinControl;

  procedure AddAction(const AName, ACaption, AGlyph: string;
    AHandler: TNotifyEvent);
  var
    Button: TTySpeedButton;
  begin
    Button := TTySpeedButton.Create(FRefactorPreviewWin);
    Button.Name := AName;
    Button.Caption := ACaption;
    Button.Parent := ActionsHost;
    Button.Width := 76;
    Button.Height := 22;
    Button.StyleClass := 'ghost';
    Button.IconFont := TyLucideFont;
    Button.GlyphName := AGlyph;
    Button.AutoSize := False;
    Button.Constraints.MinHeight := 22;
    Button.OnClick := AHandler;
  end;

begin
  FRefactorPreviewDropWanted := False;
  if not Assigned(FRefactorPreviewWin) then
  begin
    FRefactorPreviewWin := TTyToolWindow.Create(Self);
    FRefactorPreviewWin.Name := 'RefactorPreviewWin';
    FRefactorPreviewWin.Caption := RefactorPreviewCaption;
    FRefactorPreviewWin.ImageName := 'square-pen';
    FRefactorPreviewWin.Parent := FBottomBar;
    ActionsHost := FRefactorPreviewWin.EnsureActions;
    AddAction('ApplyRenameButton', ApplyRenameCaption, 'check',
      @HandleApplyRenameClick);
    AddAction('DiscardRenameButton', DiscardRenameCaption, 'x',
      @HandleDiscardRenameClick);
    FRefactorPreviewFrame := TTyRefactorPreviewFrame.Create(
      FRefactorPreviewWin);
    FRefactorPreviewFrame.Name := 'RefactorPreviewFrame';
    FRefactorPreviewFrame.Parent := FRefactorPreviewWin;
    FRefactorPreviewFrame.Align := alClient;
    FRefactorPreviewFrame.RefactorPreviewTree.OnNodeDblClick :=
      @HandleRefactorPreviewActivate;
  end;
  FRenameTextPath := '';
  FRefactorPreviewFrame.View.Render(FController.PendingRenameEdit,
    FController.PendingRenameName, @RenameLineOf);
  FBottomBar.ActiveWindow := FRefactorPreviewWin;
  FBottomBar.Collapsed := False;
end;

procedure TMainForm.DiscardRefactorPreview;
begin
  if not Assigned(FRefactorPreviewWin) then
    Exit;
  FController.CancelRename;
  FRefactorPreviewDropWanted := True;
end;

procedure TMainForm.FreeRefactorPreview;
var
  Window: TTyToolWindow;
begin
  if not Assigned(FRefactorPreviewWin) then
    Exit;
  FRefactorPreviewFrame := nil;
  FRenameTextPath := '';
  Window := FRefactorPreviewWin;
  FRefactorPreviewWin := nil;
  FBottomBarBusy := True;
  try
    Window.Actions.Free;
    Window.Free;
  finally
    FBottomBarBusy := False;
  end;
  ApplyLayout;
  StoreLayout;
end;

procedure TMainForm.HandleApplyRenameClick(Sender: TObject);
var
  Reason: string;
begin
  FRefactorPreviewDropWanted := True;
  if FController.CommitRename(Reason) then
  begin
    RefreshDocumentStrip;
    Exit;
  end;
  FController.CancelRename;
  FDialogs.ReportMessage(Reason);
end;

procedure TMainForm.HandleDiscardRenameClick(Sender: TObject);
begin
  FRefactorPreviewDropWanted := True;
  FController.CancelRename;
end;

procedure TMainForm.HandleRefactorPreviewActivate(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Column, Line, Offset: Integer;
  Path: string;
  SourceText: UnicodeString;
begin
  if not Assigned(FRefactorPreviewFrame) then
    Exit;
  if not FRefactorPreviewFrame.TryLocationAt(Node, Path, Offset) then
    Exit;
  if not TryRenameTextOf(Path, SourceText) then
    Exit;
  OffsetLineColumn(SourceText, Offset, Line, Column);
  if not FController.NavigateToLocation(Path, Line, Column) then
    Exit;
  RefreshDocumentStrip;
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

function TMainForm.TryRenameTextOf(const APath: string;
  out AText: UnicodeString): Boolean;
var
  Document: TTyDocument;
  Stored: Integer;
begin
  AText := '';
  Result := True;
  Stored := FController.Documents.IndexOfPath(APath);
  if Stored >= 0 then
  begin
    AText := FController.Documents[Stored].Text;
    Exit;
  end;
  if (FRenameTextPath <> '') and SameFileName(FRenameTextPath, APath) then
  begin
    AText := FRenameText;
    Exit;
  end;
  Result := False;
  if not FileExists(APath) then
    Exit;
  try
    Document := TTyDocument.Load(APath);
  except
    on E: Exception do
      Exit;
  end;
  try
    if Document.Encoding = teUnsupported then
      Exit;
    AText := Document.Text;
  finally
    Document.Free;
  end;
  FRenameTextPath := APath;
  FRenameText := AText;
  Result := True;
end;

function TMainForm.RenameLineOf(const APath: string;
  AOffset: Integer): Integer;
var
  Column: Integer;
  SourceText: UnicodeString;
begin
  Result := 0;
  if TryRenameTextOf(APath, SourceText) then
    OffsetLineColumn(SourceText, AOffset, Result, Column);
end;

procedure TMainForm.HideCompletion;
begin
  if not Assigned(FCompletionList) then
    Exit;
  FCompletionList.Visible := False;
  FCompletionPrefix := '';
  FCompletionItems := nil;
  FCompletionDismiss := False;
  FController.CancelCompletion;
end;

procedure TMainForm.ShowCompletion(const AItems: TTyLangItems);
var
  Anchor: TATPoint;
  CaretTop, ListTop: Integer;
  Prefix: string;
begin
  if not Assigned(FCompletionList) then
    Exit;
  if FCodeEditor.Carets.Count = 0 then
  begin
    HideCompletion;
    Exit;
  end;
  Prefix := IdentifierPrefixAt(FCodeEditor);
  if (FCodeEditor.Carets[0].PosY + 1 <> FCompletionLine) or
    (FCodeEditor.Carets[0].PosX - Length(Prefix) <> FCompletionStart) then
  begin
    HideCompletion;
    Exit;
  end;
  FCompletionItems := Copy(AItems, 0, Length(AItems));
  FCompletionPrefix := Prefix;
  if FCompletionView.Render(FCompletionItems, Prefix) = 0 then
  begin
    HideCompletion;
    Exit;
  end;
  Anchor := FCodeEditor.CaretPosToClientPos(
    Point(FCodeEditor.Carets[0].PosX, FCodeEditor.Carets[0].PosY));
  FCompletionList.Left := FCodeEditor.Left + Anchor.X;
  if FCompletionList.Left + FCompletionList.Width > FCodeHost.ClientWidth then
    FCompletionList.Left := FCodeHost.ClientWidth - FCompletionList.Width;
  if FCompletionList.Left < 0 then
    FCompletionList.Left := 0;
  CaretTop := FCodeEditor.Top + Anchor.Y;
  ListTop := CaretTop + CompletionCaretGap;
  if ListTop + FCompletionList.Height > FCodeHost.ClientHeight then
    ListTop := CaretTop - FCompletionList.Height;
  if ListTop + FCompletionList.Height > FCodeHost.ClientHeight then
    ListTop := FCodeHost.ClientHeight - FCompletionList.Height;
  if ListTop < 0 then
    ListTop := 0;
  FCompletionList.Top := ListTop;
  FCompletionList.Visible := True;
  FCompletionList.BringToFront;
end;

procedure TMainForm.CommitCompletion;
var
  Chosen, Prefix: string;
begin
  if not CompletionOpen then
    Exit;
  if not FCompletionView.TrySelectedText(Chosen) then
    Exit;
  Prefix := FCompletionPrefix;
  HideCompletion;
  if Length(Chosen) > Length(Prefix) then
    FCodeEditor.TextInsertAtCarets(
      UnicodeString(Copy(Chosen, Length(Prefix) + 1, Length(Chosen))),
      False, False, False);
end;

procedure TMainForm.RequestCompletion;
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    ShowLanguageReason(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FCompletionPrefix := IdentifierPrefixAt(FCodeEditor);
  FCompletionLine := FCodeEditor.Carets[0].PosY + 1;
  FCompletionStart := FCodeEditor.Carets[0].PosX - Length(FCompletionPrefix);
  FController.RequestCompletion(FCompletionLine,
    FCodeEditor.Carets[0].PosX + 1, FCompletionPrefix);
  ExpectAnswer;
end;

procedure TMainForm.HandleCompletionKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Assigned(FTerminalControl) and (ActiveControl = FTerminalControl) and
    not TerminalPassesShortcut(Key, Shift) then
    Exit;
  if (Key = VK_ESCAPE) and (Shift = []) and QuickPickShowing then
  begin
    Key := 0;
    CloseQuickPick;
    Exit;
  end;
  if (Key = VK_B) and (Shift = [ssCtrl]) then
  begin
    Key := 0;
    ToggleSideBar;
    Exit;
  end;
  if (Key = VK_B) and (Shift = [ssCtrl, ssAlt]) then
  begin
    Key := 0;
    ToggleRightBar;
    Exit;
  end;
  if (Key = VK_J) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    TogglePanel;
    Exit;
  end;
  if (Key = VK_F) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    RevealSearch;
    Exit;
  end;
  if (Key = VK_G) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    RevealSideWindow(FSourceControlWin,
      SideWindowFocus(FSourceControlWin));
    Exit;
  end;
  if (Key = VK_E) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    RevealFolders;
    Exit;
  end;
  if (Key = VK_P) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    OpenQuickPick(qplCommands);
    Exit;
  end;
  if (Key = VK_P) and (Shift = [ssCtrl]) then
  begin
    Key := 0;
    OpenQuickPick(qplQuickOpen);
    Exit;
  end;
  if (Key = VK_F12) and (Shift = []) and (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkModule) then
  begin
    Key := 0;
    if FEditorTabs[FEditorTabs.Active].View = mvDesign then
      ShowModuleView(mvCode)
    else
      ShowModuleView(mvDesign);
    Exit;
  end;
  if (Key = VK_F4) and (Shift = [ssCtrl]) then
  begin
    Key := 0;
    CloseActiveTab;
    Exit;
  end;
  if (Key = VK_TAB) and ((Shift = [ssCtrl]) or (Shift = [ssCtrl, ssShift])) and
    (FEditorTabs.Count > 0) then
  begin
    Key := 0;
    if Shift = [ssCtrl] then
      ActivateTab((FEditorTabs.Active + 1) mod FEditorTabs.Count)
    else
      ActivateTab((FEditorTabs.Active + FEditorTabs.Count - 1) mod
        FEditorTabs.Count);
    Exit;
  end;
  if (ssCtrl in Shift) and ((Key = VK_SPACE) or (Key = VK_J)) and
    (ActiveControl = FCodeEditor) then
  begin
    Key := 0;
    RequestCompletion;
    Exit;
  end;
  if (Key = VK_F2) and (Shift = []) and (ActiveControl = FCodeEditor) then
  begin
    Key := 0;
    StartRename;
    Exit;
  end;
  if DispatchBoundKey(Key, Shift) then
  begin
    Key := 0;
    Exit;
  end;
  if (Key = VK_ESCAPE) and (Shift = []) and not CompletionOpen then
    FController.CancelCompletion;
  if not CompletionOpen then
    Exit;
  case Key of
    VK_ESCAPE:
      begin
        Key := 0;
        HideCompletion;
      end;
    VK_UP:
      begin
        Key := 0;
        FCompletionSurface.MoveSelection(-1);
      end;
    VK_DOWN:
      begin
        Key := 0;
        FCompletionSurface.MoveSelection(1);
      end;
    VK_PRIOR:
      begin
        Key := 0;
        FCompletionSurface.MoveSelection(-CompletionPageRows);
      end;
    VK_NEXT:
      begin
        Key := 0;
        FCompletionSurface.MoveSelection(CompletionPageRows);
      end;
    VK_RETURN, VK_TAB:
      begin
        Key := 0;
        CommitCompletion;
      end;
  end;
end;

procedure TMainForm.HandleEditorResize(Sender: TObject);
var
  Slot: Integer;
  View: TATSynEdit;
begin
  View := Sender as TATSynEdit;
  Slot := 0;
  if View = FSecondEditor then
    Slot := 1
  else if View = FThirdEditor then
    Slot := 2;
  if (View.Width <= FPaintedEditorSizes[Slot].X) and
    (View.Height <= FPaintedEditorSizes[Slot].Y) then
    Exit;
  FPaintedEditorSizes[Slot] := Point(View.Width, View.Height);
  View.DoDeallocateHeavyBitmap;
end;

procedure TMainForm.HandleCodeEditorKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  CaretIndex: Integer;
  Doc: TTyDocument;
  Editor: TATSynEdit;
  ErrorText: string;
  Offsets: array of Integer;
begin
  if Assigned(FSnippetKeys) then
    if FSnippetKeys.RouteEditorKey(Key, Shift, ErrorText) then
      Exit;
  if (Key = VK_TAB) and (Shift = []) and Assigned(FSnippetKeys) and
    (Sender is TATSynEdit) then
  begin
    Editor := TATSynEdit(Sender);
    if Editor.Carets.Count < 1 then
      Exit;
    Doc := FController.Document;
    if not Assigned(Doc) then
      Exit;
    SetLength(Offsets, Editor.Carets.Count);
    for CaretIndex := 0 to Editor.Carets.Count - 1 do
      Offsets[CaretIndex] := SnippetOffsetFromLineColumn(Doc.Text,
        Editor.Carets[CaretIndex].PosY + 1,
        Editor.Carets[CaretIndex].PosX + 1);
    if FSnippetKeys.ExpandTriggerWordAtCarets(Doc, Offsets, ErrorText) then
    begin
      FController.RefreshActiveEditor;
      Key := 0;
    end;
  end;
end;

procedure TMainForm.RefreshOutline;
var
  Reason, Key: string;
  Available: Boolean;
begin
  if not Assigned(FOutlineView) then
    Exit;
  Available := FController.LanguageAvailable(Reason);
  Key := IntToStr(FController.OutlineRevision) + '|' +
    BoolToStr(Available, True) + '|' + Reason;
  if Key = FOutlineKey then
    Exit;
  FOutlineKey := Key;
  if Available then
    FOutlineView.Render(FController.Outline)
  else
    FOutlineView.RenderUnavailable(Reason);
end;

procedure TMainForm.RefreshFilesFolder;
begin
  if not Assigned(FFilesFrame) or not Assigned(FWorkspace) then
    Exit;
  if FWorkspace.Root = FFilesFolder then
    Exit;
  FFilesFolder := FWorkspace.Root;
  FFilesFrame.ShowFolder(FFilesFolder);
end;

procedure TMainForm.HandleFilesOpen(Sender: TObject; const APath: string);
begin
  OpenDocument(APath);
end;

procedure TMainForm.HandleFilesRefreshClick(Sender: TObject);
begin
  FFilesFrame.RefreshFolder;
end;

procedure TMainForm.RevealSideWindow(AWindow: TTyToolWindow;
  AFocus: TWinControl);
var
  Bar: TTyToolWindowBar;
begin
  if not Assigned(AWindow) then
    Exit;
  if AWindow.Parent is TTyToolWindowBar then
  begin
    Bar := TTyToolWindowBar(AWindow.Parent);
    Bar.ActiveWindow := AWindow;
    Bar.Collapsed := False;
  end;
  if Assigned(AFocus) and AFocus.CanSetFocus then
    AFocus.SetFocus;
end;

function TMainForm.SideWindowFocus(
  AWindow: TTyCustomToolWindow): TWinControl;
begin
  Result := nil;
  if AWindow = FFilesWin then
  begin
    if not FExplorerSections.FoldersSection.Collapsed and
      FFilesFrame.FilesTree.Visible then
      Result := FFilesFrame.FilesTree
    else if FExplorerSections.FoldersSection.Collapsed and
      not FExplorerSections.OutlineSection.Collapsed then
      Result := FOutlineFrame.OutlineTree
    else
      Result := FExplorerSections.FoldersSection;
  end
  else if AWindow = FSearchWin then
    Result := FSearchFrame.QueryEdit
  else if AWindow = FSourceControlWin then
    Result := FSourceControlFrame.MessageMemo
  else if AWindow = FDebugWin then
    Result := FDebugFrame.VariablesEditor
  else if AWindow = FProjectWin then
    Result := FProjectsFrame.ProjectsTree;
end;

procedure TMainForm.HandleLeftBarMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and Assigned(FLeftBar.WindowAtPos(X, Y)) then
  begin
    FStripClickPending := True;
    PollSoon;
  end;
end;

procedure TMainForm.HandleLeftBarKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  FStripClickPending := False;
end;

procedure TMainForm.RunPendingStripClick;
var
  Target: TWinControl;
begin
  if not FStripClickPending then
    Exit;
  if PopoverShowing or Assigned(ActivePopupMenu) then
    Exit;
  FStripClickPending := False;
  if FLeftBar.Collapsed or not Assigned(FLeftBar.ActiveWindow) then
    Target := FCodeEditor
  else
    Target := SideWindowFocus(FLeftBar.ActiveWindow);
  if Assigned(Target) and Target.CanSetFocus then
    Target.SetFocus;
end;

procedure TMainForm.FocusActivityBar;
begin
  if FLeftBar.CanSetFocus then
    FLeftBar.SetFocus;
end;

procedure TMainForm.HandleOutlineActivate(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Item: TTyLangItem;
  Column: Integer;
begin
  if not Assigned(FOutlineFrame) then
    Exit;
  if not FOutlineFrame.TryItemAt(Node, Item) or (Item.Line <= 0) then
    Exit;
  Column := Item.Column;
  if Column < 1 then
    Column := 1;
  FController.NavigateTo(Item.Line, Column);
end;

function TMainForm.ProjectFacts: TTyProjectGroupFacts;
var
  Graph: TTyWorkspaceGraph;
  Group, Target, Count: Integer;
  Listed: Boolean;
begin
  Result := Default(TTyProjectGroupFacts);
  Graph := FController.Graph;
  if Graph.GroupCount > 0 then
  begin
    Result.GroupPath := Graph.Groups[0].Path;
    Count := 0;
    for Group := 0 to Graph.GroupCount - 1 do
      for Target := 0 to Graph.Groups[Group].TargetCount - 1 do
      begin
        SetLength(Result.Targets, Count + 1);
        Result.Targets[Count].Path := Graph.Groups[Group].Targets[Target].Path;
        Result.Targets[Count].Problem :=
          FController.GroupTargetProblem(Result.Targets[Count].Path);
        Inc(Count);
      end;
  end
  else if Assigned(FController.Project) then
  begin
    SetLength(Result.Targets, 1);
    Result.Targets[0].Path := FController.Project.Path;
    Result.Targets[0].Problem := '';
  end;
  if Assigned(FController.Project) and (Graph.GroupCount > 0) then
  begin
    Listed := False;
    for Target := 0 to High(Result.Targets) do
      Listed := Listed or SameFileName(Result.Targets[Target].Path,
        FController.Project.Path);
    if not Listed then
    begin
      Count := Length(Result.Targets);
      SetLength(Result.Targets, Count + 1);
      Result.Targets[Count].Path := FController.Project.Path;
      Result.Targets[Count].Problem := '';
    end;
  end;
  Result.ActivePath := FController.ActiveProjectPath;
  Result.StartupPath := FController.StartupProjectPath;
end;

function TMainForm.GraphProject(const APath: string): TTyProject;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to FController.Graph.ProjectCount - 1 do
    if SameFileName(FController.Graph.Projects[Index].Path, APath) then
      Exit(FController.Graph.Projects[Index]);
end;

procedure TMainForm.OpenProjectNodePath(AKind: TTyProjectNodeKind;
  const APath: string);
var
  Project: TTyProject;
begin
  if APath = '' then
    Exit;
  if AKind = pnkProject then
  begin
    Project := GraphProject(APath);
    if Assigned(Project) and (Project.MainUnitPath <> '') and
      FileExists(Project.MainUnitPath) then
      OpenDocument(Project.MainUnitPath);
    Exit;
  end;
  if not FileExists(APath) then
    Exit;
  if AKind in [pnkPackage, pnkRequiredPackage] then
  begin
    if FController.OpenFile(APath) then
      RefreshDocumentStrip;
    RefreshCommandState;
    Exit;
  end;
  OpenDocument(APath);
end;

procedure TMainForm.HandleProjectNodeOpen(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FProjectsFrame.TryNodeAt(Node, Kind, Path) and (Kind = pnkFile) then
    OpenProjectNodePath(Kind, Path);
end;

procedure TMainForm.HandleProjectsActivate(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FProjectsFrame.TrySelected(Kind, Path) and (Kind = pnkProject) and
    FController.SetActiveProject(Path) then
  begin
    RefreshProjectExplorer;
    RefreshCommandState;
  end;
end;

procedure TMainForm.HandleProjectsStartup(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if not FProjectsFrame.TrySelected(Kind, Path) or (Kind <> pnkProject) then
    Exit;
  FController.SetStartupProject(Path);
  RefreshProjectExplorer;
  RefreshCommandState;
end;

procedure TMainForm.NoteBuildStarted;
begin
  if (FOpenOperationKind = aosBuilding) and (FOpenOperationId <> '') then
    FProblems.RetireOperation(FOpenOperationId);
  FOpenOperationKind := aosBuilding;
  FOpenOperationId := FOperations.StartOperation('build', 'Build',
    OperationContextText);
  RenderOperations;
end;

procedure TMainForm.HandleProjectsCompile(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FProjectsFrame.TrySelected(Kind, Path) and (Kind = pnkProject) and
    FController.BuildProject(Path, biBuild) then
    NoteBuildStarted;
  RefreshCommandState;
end;

procedure TMainForm.HandleProjectsBuild(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FProjectsFrame.TrySelected(Kind, Path) and (Kind = pnkProject) and
    FController.BuildProject(Path, biRebuild) then
    NoteBuildStarted;
  RefreshCommandState;
end;

procedure TMainForm.HandleProjectsOpen(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FProjectsFrame.TrySelected(Kind, Path) then
    OpenProjectNodePath(Kind, Path);
end;

procedure TMainForm.HandleProjectsBuildAll(Sender: TObject);
begin
  if FController.BuildAll then
  begin
    FSeenBuildSteps := FController.BuildStepsStarted;
    NoteBuildStarted;
  end;
  RefreshCommandState;
end;

procedure TMainForm.HandleProjectsCollapseAll(Sender: TObject);
begin
  FProjectsFrame.ProjectsTree.FullCollapse;
end;

procedure TMainForm.AfterProjectOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
  SaveSession;
  FSettings.NoteRecentFile(ExpandFileName(APath));
  FSettings.Save;
  RefreshRecentFiles;
  ShowStartCenter(False);
end;

procedure TMainForm.AfterGroupOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
  SaveSession;
  FSettings.NoteRecentFile(ExpandFileName(APath));
  FSettings.Save;
  RefreshRecentFiles;
  ShowStartCenter(False);
end;

procedure TMainForm.AfterPackageOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
  FSettings.NoteRecentFile(ExpandFileName(APath));
  FSettings.Save;
  RefreshRecentFiles;
  ShowStartCenter(False);
end;

procedure TMainForm.AfterDocumentOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
  FSettings.NoteRecentFile(ExpandFileName(APath));
  FSettings.Save;
  RefreshRecentFiles;
  SaveSession;
  ShowStartCenter(False);
end;

procedure TMainForm.SyncEditorTabs;
var
  Index, TabIndex: Integer;
  Tab: TTyEditorTab;
  Path: string;
  AsPreview: Boolean;
  Displaced: TStringList;
begin
  for TabIndex := 0 to FEditorTabs.Count - 1 do
    if FEditorTabs[TabIndex].Preview and TabModified(TabIndex) then
      FEditorTabs.Promote(TabIndex);
  Displaced := TStringList.Create;
  try
    for Index := 0 to FController.Documents.Count - 1 do
    begin
      Path := FController.Documents[Index].Path;
      if FEditorTabs.IndexOfPath(Path) >= 0 then
        Continue;
      AsPreview := (Index = FController.Documents.ActiveIndex) and
        (FController.LastOpenReason = orNavigation);
      if AsPreview then
        for TabIndex := 0 to FEditorTabs.Count - 1 do
          if FEditorTabs[TabIndex].Preview then
          begin
            Displaced.Add(FEditorTabs[TabIndex].Path);
            if FEditorTabs[TabIndex].FormPath <> '' then
              Displaced.Add(FEditorTabs[TabIndex].FormPath);
          end;
      FEditorTabs.OpenFile(Path, AsPreview);
      if FEditorTabs.IndexOfKind(etkWelcome) >= 0 then
        FEditorTabs.Close(FEditorTabs.IndexOfKind(etkWelcome));
    end;
    for Index := 0 to Displaced.Count - 1 do
      if (FEditorTabs.IndexOfPath(Displaced[Index]) < 0) and
        (FController.Documents.IndexOfPath(Displaced[Index]) >= 0) then
        FController.CloseDocument(
          FController.Documents.IndexOfPath(Displaced[Index]));
  finally
    Displaced.Free;
  end;
  for TabIndex := FEditorTabs.Count - 1 downto 0 do
  begin
    Tab := FEditorTabs[TabIndex];
    if Tab.Kind in [etkWelcome, etkText, etkMerge, etkFlow] then
      Continue;
    if (FController.Documents.IndexOfPath(Tab.Path) < 0) and
      ((Tab.FormPath = '') or
      (FController.Documents.IndexOfPath(Tab.FormPath) < 0)) then
      FEditorTabs.Close(TabIndex);
  end;
  if Assigned(FController.Document) and
    (not SameFileName(FController.Document.Path, FSyncedDocumentPath) or
    (FController.FocusRevision <> FSyncedFocusRevision)) then
  begin
    FSyncedDocumentPath := FController.Document.Path;
    FSyncedFocusRevision := FController.FocusRevision;
    TabIndex := FEditorTabs.IndexOfPath(FController.Document.Path);
    if TabIndex >= 0 then
    begin
      if FEditorTabs.Active <> TabIndex then
        FEditorTabs.Active := TabIndex;
      if FEditorTabs[TabIndex].Kind = etkModule then
      begin
        if SameFileName(FController.Document.Path, FEditorTabs[TabIndex].FormPath) then
          FEditorTabs.SetView(TabIndex, mvLfm)
        else if FEditorTabs[TabIndex].View = mvLfm then
          FEditorTabs.SetView(TabIndex, mvCode);
      end;
    end;
  end;
end;

function TMainForm.TabModified(AIndex: Integer): Boolean;
var
  MergeSession: TTyMergeSession;
  Tab: TTyEditorTab;
  DocumentIndex: Integer;
begin
  Result := False;
  Tab := FEditorTabs[AIndex];
  if Tab.Kind = etkMerge then
  begin
    MergeSession := MergeSessionForTab(Tab);
    if Assigned(MergeSession) and (FMergeFrame.Session = MergeSession) then
      FMergeFrame.Refresh;
    Exit(Assigned(MergeSession) and MergeSession.ResultModified);
  end;
  if Tab.Kind in [etkText, etkWelcome, etkFlow] then
    Exit(False);
  DocumentIndex := FController.Documents.IndexOfPath(Tab.Path);
  if (DocumentIndex >= 0) and FController.Documents[DocumentIndex].Modified then
    Exit(True);
  if Tab.FormPath <> '' then
  begin
    DocumentIndex := FController.Documents.IndexOfPath(Tab.FormPath);
    Result := (DocumentIndex >= 0) and FController.Documents[DocumentIndex].Modified;
  end;
end;

function TMainForm.TabChangedOnDisk(AIndex: Integer): Boolean;
var
  Tab: TTyEditorTab;
begin
  Tab := FEditorTabs[AIndex];
  Result := (Tab.Kind in [etkCode, etkModule]) and
    ((FChangedOnDisk.IndexOf(Tab.Path) >= 0) or
    ((Tab.FormPath <> '') and (FChangedOnDisk.IndexOf(Tab.FormPath) >= 0)));
end;

procedure TMainForm.NoteChangeOnDisk(const APath: string; AChanged: Boolean);
var
  Index: Integer;
begin
  Index := FChangedOnDisk.IndexOf(APath);
  if AChanged and (Index < 0) then
    FChangedOnDisk.Add(APath)
  else if not AChanged and (Index >= 0) then
    FChangedOnDisk.Delete(Index);
end;

function TMainForm.DocumentTabStates: TTyDocumentTabStates;
var
  Index: Integer;
  WarningInk: TTyColor;
  Warning: TColor;
begin
  for Index := FChangedOnDisk.Count - 1 downto 0 do
    if FEditorTabs.IndexOfPath(FChangedOnDisk[Index]) < 0 then
      FChangedOnDisk.Delete(Index);
  WarningInk := 0;
  if FChangedOnDisk.Count > 0 then
  begin
    Warning := ThemeTokenColor('--warning');
    WarningInk := TyRGB(Red(Warning), Green(Warning), Blue(Warning));
  end;
  Result := nil;
  SetLength(Result, FEditorTabs.Count);
  for Index := 0 to FEditorTabs.Count - 1 do
  begin
    Result[Index] := Default(TTyDocumentTabState);
    Result[Index].Modified := TabModified(Index);
    Result[Index].Preview := FEditorTabs[Index].Preview;
    Result[Index].Hint := FEditorTabs.FilePath(Index);
    if TabChangedOnDisk(Index) then
      Result[Index].TextColor := WarningInk;
  end;
end;

function PutDocumentTabState(const AOwned: TTyDocumentTabState;
  var AState: TTyTabState): Boolean;
begin
  Result := (AState.Modified <> AOwned.Modified) or
    (AState.Preview <> AOwned.Preview) or (AState.Hint <> AOwned.Hint) or
    (AState.TextColor <> AOwned.TextColor);
  AState.Modified := AOwned.Modified;
  AState.Preview := AOwned.Preview;
  AState.Hint := AOwned.Hint;
  AState.TextColor := AOwned.TextColor;
end;

function SameDocumentTabStates(const AOld,
  ANew: TTyDocumentTabStates): Boolean;
var
  Index: Integer;
  State: TTyTabState;
begin
  Result := Length(AOld) = Length(ANew);
  if Result then
    for Index := 0 to High(ANew) do
    begin
      State := Default(TTyTabState);
      PutDocumentTabState(AOld[Index], State);
      if PutDocumentTabState(ANew[Index], State) then
        Exit(False);
    end;
end;

procedure TMainForm.HandleDocumentTabState(Sender: TObject; AIndex: Integer;
  var AState: TTyTabState);
begin
  if (AIndex >= 0) and (AIndex <= High(FDocumentTabStates)) then
    PutDocumentTabState(FDocumentTabStates[AIndex], AState);
end;

procedure TMainForm.RefreshDocumentStrip;
var
  Captions: TStringList;
  Index: Integer;
  States: TTyDocumentTabStates;
  StatesChanged: Boolean;
begin
  if not Assigned(FDocumentTabs) or not Assigned(FController) then
    Exit;
  SyncEditorTabs;
  if (FEditorTabs.Count = 0) or FRecoveryReveal then
  begin
    FRecoveryReveal := False;
    FEditorTabs.OpenWelcome;
  end;
  Captions := TStringList.Create;
  FDocumentTabsBusy := True;
  try
    for Index := 0 to FEditorTabs.Count - 1 do
      Captions.Add(FEditorTabs.Caption(Index));
    States := DocumentTabStates;
    StatesChanged := not SameDocumentTabStates(FDocumentTabStates, States);
    FDocumentTabStates := States;
    if FDocumentTabs.Tabs.Text <> Captions.Text then
      FDocumentTabs.Tabs.Assign(Captions)
    else if StatesChanged then
      FDocumentTabs.InvalidateTabStates;
    if FDocumentTabs.TabIndex <> FEditorTabs.Active then
      FDocumentTabs.TabIndex := FEditorTabs.Active;
    if FDocumentTabs.Visible <> (FEditorTabs.Count > 0) then
      FDocumentTabs.Visible := FEditorTabs.Count > 0;
  finally
    FDocumentTabsBusy := False;
    Captions.Free;
  end;
  ShowActiveTabBody;
end;

procedure TMainForm.RefreshBreadcrumb;
var
  Path, Key, Folder: string;
  Line: Integer;
  Crumbs: TStringList;
  Item: TTyLangItem;
begin
  if not Assigned(FCodeBreadcrumb) then
    Exit;
  Path := '';
  Line := 0;
  if Assigned(FController.Document) then
  begin
    Path := FController.Document.Path;
    if FCodeEditor.Carets.Count > 0 then
      Line := FCodeEditor.Carets[0].PosY + 1;
  end;
  Key := Path + '|' + IntToStr(Line) + '|' + FController.OutlineForPath + '|' +
    IntToStr(Length(FController.Outline));
  if Key = FCrumbKey then
    Exit;
  FCrumbKey := Key;
  FCrumbChain := nil;
  if (Path <> '') and SameFileName(Path, FController.OutlineForPath) then
    FCrumbChain := BreadcrumbAt(FController.Outline, Line);
  Crumbs := TStringList.Create;
  try
    if Path <> '' then
    begin
      Folder := ExtractFileName(ExcludeTrailingPathDelimiter(ExtractFileDir(Path)));
      Crumbs.Add(Folder);
      Crumbs.Add(ExtractFileName(Path));
      for Item in FCrumbChain do
        Crumbs.Add(Item.Text);
    end;
    if FCodeBreadcrumb.Items.Text <> Crumbs.Text then
      FCodeBreadcrumb.Items.Assign(Crumbs);
  finally
    Crumbs.Free;
  end;
end;

procedure TMainForm.HandleCrumbClick(Sender: TObject; AIndex: Integer);
begin
  if (AIndex < 2) or (AIndex - 2 > High(FCrumbChain)) then
    Exit;
  FController.NavigateTo(FCrumbChain[AIndex - 2].Line,
    FCrumbChain[AIndex - 2].Column);
  RefreshCommandState;
end;

procedure TMainForm.HandleSplitEditorClick(Sender: TObject);
begin
  if not Assigned(FController.Document) then
    Exit;
  if FController.ActiveViewCount >= 3 then
    Exit;
  FController.SplitActiveView;
  RefreshSplitViews;
  RefreshCommandState;
end;

function ModuleViewAt(AIndex: Integer): TTyModuleView;
begin
  case AIndex of
    1: Result := mvDesign;
    2: Result := mvLfm;
  else
    Result := mvCode;
  end;
end;

function ModuleSwitchIndex(AView: TTyModuleView): Integer;
begin
  case AView of
    mvDesign: Result := 1;
    mvLfm: Result := 2;
  else
    Result := 0;
  end;
end;

procedure TMainForm.HandleModuleSwitchChange(Sender: TObject);
begin
  if FDocumentTabsBusy then
    Exit;
  ShowModuleView(ModuleViewAt(FModuleSwitch.ItemIndex));
end;

procedure TMainForm.ShowModuleView(AView: TTyModuleView);
var
  Index: Integer;
  Path: string;
begin
  Index := FEditorTabs.Active;
  if (Index < 0) or (FEditorTabs[Index].Kind <> etkModule) then
    Exit;
  if AView = mvLfm then
    Path := FEditorTabs[Index].FormPath
  else
    Path := FEditorTabs[Index].Path;
  if (FController.Documents.IndexOfPath(Path) < 0) and
    not FController.OpenFile(Path) then
  begin
    RefreshDocumentStrip;
    Exit;
  end;
  FController.ActivateDocument(FController.Documents.IndexOfPath(Path));
  FEditorTabs.SetView(Index, AView);
  if (AView = mvDesign) and (not Assigned(FDesignerSession) or
    not SameFileName(FDesignerLfmPath, FEditorTabs[Index].FormPath) or
    (FDesignerSession.State = dssClosed)) then
    DesignerOpenActiveDocument;
  RefreshDocumentStrip;
  RefreshCommandState;
end;

function TMainForm.ActiveTabShowsCode: Boolean;
begin
  Result := not Assigned(FEditorTabs) or (FEditorTabs.Active < 0) or
    (FEditorTabs[FEditorTabs.Active].Kind in [etkCode, etkModule]);
end;

type
  TMainFormWelcomeBody = class(TInterfacedObject, ITyTabBody)
  private
    FForm: TMainForm;
  public
    constructor Create(AForm: TMainForm);
    procedure ShowTab(const ATab: TTyEditorTab);
    procedure HideBody;
  end;

  TMainFormCodeBody = class(TInterfacedObject, ITyTabBody)
  private
    FForm: TMainForm;
  public
    constructor Create(AForm: TMainForm);
    procedure ShowTab(const ATab: TTyEditorTab); virtual;
    procedure HideBody; virtual;
  end;

  TMainFormModuleBody = class(TMainFormCodeBody)
  public
    procedure ShowTab(const ATab: TTyEditorTab); override;
    procedure HideBody; override;
  end;

  TMainFormMergeBody = class(TInterfacedObject, ITyTabBody)
  private
    FForm: TMainForm;
  public
    constructor Create(AForm: TMainForm);
    procedure ShowTab(const ATab: TTyEditorTab);
    procedure HideBody;
  end;

  TMainFormTextBody = class(TInterfacedObject, ITyTabBody)
  private
    FFrames: TStringList;
    FForm: TMainForm;
    FNoBodyFormat: string;
    FShown: TControl;
  public
    constructor Create(AForm: TMainForm; const ANoBodyFormat: string);
    destructor Destroy; override;
    procedure AddFrame(const AId: string; AFrame: TControl);
    procedure ShowTab(const ATab: TTyEditorTab);
    procedure HideBody;
  end;

constructor TMainFormWelcomeBody.Create(AForm: TMainForm);
begin
  inherited Create;
  FForm := AForm;
end;

procedure TMainFormWelcomeBody.ShowTab(const ATab: TTyEditorTab);
begin
  if not FForm.FWelcomeFrame.Visible then
  begin
    FForm.FWelcomeFrame.Visible := True;
    FForm.FWelcomeFrame.BringToFront;
  end;
  FForm.HideCodeBody;
end;

procedure TMainFormWelcomeBody.HideBody;
begin
  FForm.FWelcomeFrame.Visible := False;
end;

constructor TMainFormCodeBody.Create(AForm: TMainForm);
begin
  inherited Create;
  FForm := AForm;
end;

procedure TMainFormCodeBody.ShowTab(const ATab: TTyEditorTab);
begin
  if not FForm.FCodeEditor.Visible then
    FForm.FCodeEditor.Visible := True;
  if not FForm.FEditorToolbar.Visible then
    FForm.FEditorToolbar.Visible := True;
end;

procedure TMainFormCodeBody.HideBody;
begin
  if FForm.FEditorToolbar.Visible then
    FForm.FEditorToolbar.Visible := False;
end;

procedure TMainFormModuleBody.ShowTab(const ATab: TTyEditorTab);
begin
  if ATab.View <> mvDesign then
    inherited ShowTab(ATab);
  if not FForm.FModuleBar.Visible then
  begin
    FForm.FModuleBar.Visible := True;
    FForm.FModuleSwitch.Visible := True;
  end;
  if FForm.FModuleSwitch.ItemIndex <> ModuleSwitchIndex(ATab.View) then
  begin
    FForm.FDocumentTabsBusy := True;
    try
      FForm.FModuleSwitch.ItemIndex := ModuleSwitchIndex(ATab.View);
    finally
      FForm.FDocumentTabsBusy := False;
    end;
  end;
  if ATab.View = mvDesign then
  begin
    if not FForm.FEditorToolbar.Visible then
      FForm.FEditorToolbar.Visible := True;
    if FForm.FCodeEditor.Visible then
      FForm.FCodeEditor.Visible := False;
    if not FForm.FDesignCanvas.Visible then
    begin
      FForm.FDesignCanvas.Visible := True;
      FForm.FDesignCanvas.BringToFront;
    end;
  end
  else if FForm.FDesignCanvas.Visible then
    FForm.FDesignCanvas.Visible := False;
end;

procedure TMainFormModuleBody.HideBody;
begin
  FForm.FModuleBar.Visible := False;
  FForm.FModuleSwitch.Visible := False;
  FForm.FDesignCanvas.Visible := False;
  inherited HideBody;
end;

constructor TMainFormMergeBody.Create(AForm: TMainForm);
begin
  inherited Create;
  FForm := AForm;
end;

procedure TMainFormMergeBody.ShowTab(const ATab: TTyEditorTab);
begin
  FForm.FMergeFrame.Bind(FForm.MergeSessionForTab(ATab));
  if not FForm.FMergeFrame.Visible then
  begin
    FForm.FMergeFrame.Visible := True;
    FForm.FMergeFrame.BringToFront;
  end;
  FForm.HideCodeBody;
end;

procedure TMainFormMergeBody.HideBody;
begin
  FForm.FMergeFrame.Refresh;
  FForm.FMergeFrame.Visible := False;
end;

constructor TMainFormTextBody.Create(AForm: TMainForm;
  const ANoBodyFormat: string);
begin
  inherited Create;
  FForm := AForm;
  FNoBodyFormat := ANoBodyFormat;
  FFrames := TStringList.Create;
  FFrames.CaseSensitive := True;
end;

destructor TMainFormTextBody.Destroy;
begin
  FFrames.Free;
  inherited Destroy;
end;

procedure TMainFormTextBody.AddFrame(const AId: string; AFrame: TControl);
begin
  FFrames.AddObject(AId, AFrame);
end;

procedure TMainFormTextBody.ShowTab(const ATab: TTyEditorTab);
var
  Slot: Integer;
  Frame: TControl;
begin
  Slot := FFrames.IndexOf(ATab.Id);
  if Slot < 0 then
    raise ETyTabBodyError.CreateFmt(FNoBodyFormat, [ATab.Id]);
  Frame := TControl(FFrames.Objects[Slot]);
  if Assigned(FShown) and (FShown <> Frame) then
    FShown.Visible := False;
  FShown := Frame;
  if not Frame.Visible then
  begin
    Frame.Visible := True;
    Frame.BringToFront;
  end;
  FForm.HideCodeBody;
end;

procedure TMainFormTextBody.HideBody;
begin
  if Assigned(FShown) then
    FShown.Visible := False;
  FShown := nil;
end;

procedure TMainForm.HideCodeBody;
begin
  if FCodeEditor.Visible then
    FCodeEditor.Visible := False;
  if FEditorToolbar.Visible then
    FEditorToolbar.Visible := False;
  FSecondEditor.Visible := False;
  FThirdEditor.Visible := False;
end;

procedure TMainForm.BuildTabBodies;
var
  FlowBody, TextBody: TMainFormTextBody;
begin
  FTabBodies := TTyTabBodies.Create;
  TextBody := TMainFormTextBody.Create(Self, TextTabNoBody);
  TextBody.AddFrame(ApiExplorerTabId, FExplorerFrame);
  FlowBody := TMainFormTextBody.Create(Self, FlowTabNoBody);
  FlowBody.AddFrame(NewItemTabId, FNewItemFrame);
  FlowBody.AddFrame(ExportFlowTabId, FExportFrame);
  FlowBody.AddFrame(DeployFlowTabId, FDeployFrame);
  FTabBodies.Register(etkWelcome, TMainFormWelcomeBody.Create(Self));
  FTabBodies.Register(etkCode, TMainFormCodeBody.Create(Self));
  FTabBodies.Register(etkModule, TMainFormModuleBody.Create(Self));
  FTabBodies.Register(etkText, TextBody);
  FTabBodies.Register(etkMerge, TMainFormMergeBody.Create(Self));
  FTabBodies.Register(etkFlow, FlowBody);
end;

procedure TMainForm.ShowTabBody(const ATab: TTyEditorTab);
var
  Shown: string;
begin
  Shown := IntToStr(Ord(ATab.Kind)) + ' ' + IntToStr(Ord(ATab.View)) + ' ' +
    ATab.Path;
  if Shown = FShownTab then
  begin
    FTabBodies.Show(ATab);
    Exit;
  end;
  FShownTab := Shown;
  DisableAutoSizing;
  try
    FTabBodies.Show(ATab);
    FDesignHost.Visible := DesignerWanted;
  finally
    EnableAutoSizing;
  end;
end;

procedure TMainForm.ShowActiveTabBody;
var
  SplitAtLimit: Boolean;
begin
  if not Assigned(FTabBodies) then
    Exit;
  if FEditorTabs.Active >= 0 then
    ShowTabBody(FEditorTabs[FEditorTabs.Active])
  else
  begin
    FTabBodies.HideAll;
    FCodeEditor.Visible := True;
  end;
  SplitAtLimit := Assigned(FController.Document) and
    (FController.ActiveViewCount >= 3);
  if FSplitEditorButton.Enabled = SplitAtLimit then
  begin
    FSplitEditorButton.Enabled := not SplitAtLimit;
    if SplitAtLimit then
      FSplitEditorButton.Hint := SplitEditorLimitHint
    else
      FSplitEditorButton.Hint := SplitEditorHint;
  end;
end;

procedure TMainForm.ActivateTab(AIndex: Integer);
var
  Path: string;
begin
  if (AIndex < 0) or (AIndex >= FEditorTabs.Count) then
    Exit;
  FEditorTabs.Active := AIndex;
  Path := FEditorTabs.ShownPath(AIndex);
  if (Path <> '') and (FController.Documents.IndexOfPath(Path) >= 0) then
    FController.ActivateDocument(FController.Documents.IndexOfPath(Path));
  RefreshDebugMarks;
  RefreshDocumentStrip;
  RefreshCommandState;
end;

function TMainForm.CloseTab(AIndex: Integer): Boolean;
var
  Tab: TTyEditorTab;
  DocumentIndex: Integer;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= FEditorTabs.Count) then
    Exit;
  Tab := FEditorTabs[AIndex];
  if Tab.Kind = etkMerge then
  begin
    if TabModified(AIndex) then
      case FDialogs.AskUnsavedChanges(MergeSessionForTab(Tab).FullPath) of
        tucSave:
          if not TryAcceptMerge(MergeSessionForTab(Tab)) then
          begin
            RefreshDocumentStrip;
            Exit;
          end;
        tucDiscard: ;
      else
        RefreshDocumentStrip;
        Exit;
      end;
    EndMergeTab(AIndex);
    RefreshDocumentStrip;
    RefreshCommandState;
    Exit(True);
  end;
  if Tab.FormPath <> '' then
  begin
    DocumentIndex := FController.Documents.IndexOfPath(Tab.FormPath);
    if (DocumentIndex >= 0) and not FController.CloseDocument(DocumentIndex) then
    begin
      RefreshDocumentStrip;
      Exit;
    end;
  end;
  if Tab.Path <> '' then
  begin
    DocumentIndex := FController.Documents.IndexOfPath(Tab.Path);
    if (DocumentIndex >= 0) and not FController.CloseDocument(DocumentIndex) then
    begin
      RefreshDocumentStrip;
      Exit;
    end;
  end;
  if (AIndex < FEditorTabs.Count) and (FEditorTabs[AIndex].Kind = Tab.Kind) and
    SameFileName(FEditorTabs[AIndex].Path, Tab.Path) then
    FEditorTabs.Close(AIndex);
  RefreshDocumentStrip;
  RefreshCommandState;
  Result := True;
end;

function TMainForm.CloseTabList(const AIndices: TTyIntegerArray): Boolean;
var
  Index: Integer;
begin
  Result := True;
  for Index in AIndices do
    if not CloseTab(Index) then
      Exit(False);
end;

procedure TMainForm.CloseActiveTab;
begin
  CloseTab(FEditorTabs.Active);
end;

procedure TMainForm.CloseOtherTabs(AIndex: Integer);
begin
  CloseTabList(FEditorTabs.CloseOthers(AIndex));
end;

procedure TMainForm.CloseTabsToTheRight(AIndex: Integer);
begin
  CloseTabList(FEditorTabs.CloseToTheRight(AIndex));
end;

procedure TMainForm.CloseSavedTabs;
var
  Saved: TTyIntegerArray;
  Index: Integer;
begin
  Saved := nil;
  for Index := FEditorTabs.Count - 1 downto 0 do
    if (FEditorTabs[Index].Kind <> etkWelcome) and not TabModified(Index) then
    begin
      SetLength(Saved, Length(Saved) + 1);
      Saved[High(Saved)] := Index;
    end;
  CloseTabList(Saved);
end;

procedure TMainForm.HandleDocumentTabChange(Sender: TObject);
begin
  if FDocumentTabsBusy then
    Exit;
  ActivateTab(FDocumentTabs.TabIndex);
end;

procedure TMainForm.HandleDocumentTabMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Point: TPoint;
begin
  if Button <> mbRight then
    Exit;
  FContextTab := FDocumentTabs.IndexOfTabAt(X, Y);
  if FContextTab < 0 then
    Exit;
  Point := FDocumentTabs.ClientToScreen(Classes.Point(X, Y));
  FDocumentTabMenu.PopUp(Point.X, Point.Y);
end;

procedure TMainForm.HandleTabMenuClose(Sender: TObject);
begin
  CloseTab(FContextTab);
end;

procedure TMainForm.HandleTabMenuCloseOthers(Sender: TObject);
begin
  if FContextTab >= 0 then
    CloseOtherTabs(FContextTab);
end;

procedure TMainForm.HandleTabMenuCloseRight(Sender: TObject);
begin
  if FContextTab >= 0 then
    CloseTabsToTheRight(FContextTab);
end;

procedure TMainForm.HandleTabMenuCloseSaved(Sender: TObject);
begin
  CloseSavedTabs;
end;

procedure TMainForm.PointTabMenuAtForTest(AIndex: Integer);
begin
  FContextTab := AIndex;
end;

procedure TMainForm.HandleTabMenuCopyPath(Sender: TObject);
var
  Path: string;
begin
  if (FContextTab < 0) or (FContextTab >= FEditorTabs.Count) then
    Exit;
  Path := FEditorTabs.FilePath(FContextTab);
  if Path <> '' then
    Clipboard.AsText := Path;
end;

procedure TMainForm.AnnounceDiscoveredToolchain;
var
  Identity: TFpcToolchainIdentity;
begin
  if FToolchainAnnounced or (FStartCenterModel.Phase <> tdpComplete) then
    Exit;
  FToolchainAnnounced := True;
  FController.ToolchainDiscoveryFinished(FRegistry.TryFirstValid(Identity));
end;

procedure TMainForm.AdoptWorkspaceFor(const APath: string);
var
  Dropped: TStringList;
  TasksReason: string;
  OpenedPath: string;
begin
  if FWorkspace.IsOpen then
    Exit;
  if not FWorkspace.OpenForFile(APath) then
    Exit;
  FToolchains.WorkspaceId := FWorkspace.Id;
  FSession := TTySession.Create(FWorkspace.StateDirectory);
  FSession.Load;
  FJournal := TTyJournal.Create(FWorkspace.StateDirectory);
  OpenedPath := '';
  if Assigned(FController.Document) then
    OpenedPath := FController.Document.Path;
  RestoreSessionProject;
  Dropped := TStringList.Create;
  try
    FSession.Restore(FController.Documents, Dropped);
  finally
    Dropped.Free;
  end;
  if (OpenedPath <> '') and (FController.Documents.IndexOfPath(OpenedPath) >= 0) then
    FController.ActivateDocument(FController.Documents.IndexOfPath(OpenedPath))
  else
    FController.ActivateDocument(FController.Documents.ActiveIndex);
  RefreshRecovery;
  FController.BindWorkspaceTasks(FWorkspace.Root, TasksReason);
end;

procedure TMainForm.RestoreSessionProject;
var
  Index: Integer;
  Path: string;
  Restored: Boolean;
begin
  if (FController.ActiveProjectPath <> '') or
    (FController.Graph.GroupCount > 0) then
    Exit;
  Restored := False;
  for Index := 0 to FSession.GroupCount - 1 do
  begin
    Path := FSession.Groups[Index];
    if FileExists(Path) then
      Restored := FController.OpenGroup(Path) or Restored
    else
      NoteSessionProjectMissing(Path);
  end;
  Path := FSession.ProjectPath;
  if Path <> '' then
    if FileExists(Path) then
      Restored := FController.RestoreProject(Path) or Restored
    else
      NoteSessionProjectMissing(Path);
  if Restored then
  begin
    RefreshProjectExplorer;
    RefreshOutline;
  end;
end;

procedure TMainForm.NoteSessionProjectMissing(const APath: string);
begin
  FNotifications.Notify(ntBackgroundOutcome, SessionProjectMissingTitle,
    Format(SessionProjectMissingDetailFormat, [APath]),
    SessionNotificationSource);
  RenderNotifications;
end;

procedure TMainForm.SaveSession;
var
  Groups: TStringList;
  Index: Integer;
begin
  if not Assigned(FSession) or not Assigned(FController) then
    Exit;
  FSession.Capture(FController.Documents);
  Groups := TStringList.Create;
  try
    for Index := 0 to FController.Graph.GroupCount - 1 do
      Groups.Add(FController.Graph.Groups[Index].Path);
    FSession.CaptureProject(FController.ActiveProjectPath, Groups);
  finally
    Groups.Free;
  end;
  FSession.Save;
end;

procedure TMainForm.RefreshRecentFiles;
var
  Recent: TStringList;
  Index: Integer;
begin
  Recent := FSettings.RecentFiles;
  try
    if Recent.Count = 0 then
      FStartCenterModel.SetRecentFiles(0, '')
    else
      FStartCenterModel.SetRecentFiles(Recent.Count,
        ExtractFileName(Recent[0]));
    SetLength(FWelcomeRecent, Recent.Count);
    for Index := 0 to Recent.Count - 1 do
      FWelcomeRecent[Index] := Recent[Index];
  finally
    Recent.Free;
  end;
  RefreshWelcomePage;
end;

procedure TMainForm.RefreshRecovery;
var
  Pending: Integer;
begin
  if not FWorkspace.IsOpen then
    Exit;
  FRecoveryModel.Scan(FWorkspace.StateDirectory, FWorkspace.Id);
  Pending := RecoveryRowsPending;
  FStartCenterModel.SetRecoveryCount(Pending);
  if (Pending > 0) and (FRecoveryNotificationId = '') then
  begin
    FRecoveryNotificationId := FNotifications.Notify(ntDataLossRisk,
      RecoveryNotificationTitle, Format(RecoveryNotificationDetailFormat,
      [Pending]), RecoveryNotificationSource);
    FRecoveryReveal := True;
    RenderNotifications;
  end
  else if (Pending = 0) and (FRecoveryNotificationId <> '') then
  begin
    FNotifications.Acknowledge(FRecoveryNotificationId);
    FRecoveryNotificationId := '';
    RenderNotifications;
  end;
  RefreshWelcomePage;
end;

function TMainForm.RecoveryRowsPending: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FRecoveryModel.RowCount - 1 do
    if FRecoveryModel[I].NeedsAction then
      Inc(Result);
end;

function TMainForm.RecoveryRowOfLink(ALinkIndex: Integer): Integer;
var
  Seen: Integer;
begin
  Seen := 0;
  for Result := 0 to FRecoveryModel.RowCount - 1 do
    if FRecoveryModel[Result].NeedsAction then
    begin
      if Seen = ALinkIndex then
        Exit;
      Inc(Seen);
    end;
  Result := -1;
end;

procedure TMainForm.HandleWelcomeRecover(Sender: TObject; AIndex: Integer);
var
  Path: string;
  Row, TabIndex: Integer;
begin
  Row := RecoveryRowOfLink(AIndex);
  if Row < 0 then
    Exit;
  Path := FRecoveryModel[Row].DocumentPath;
  if not FRecoveryModel.Recover(Row, FController.Documents) then
    Exit;
  FController.ActivateDocument(FController.Documents.ActiveIndex);
  RefreshDocumentStrip;
  if RecoveryRowsPending > 0 then
    FRecoveryReveal := True
  else
  begin
    TabIndex := FEditorTabs.IndexOfPath(Path);
    if TabIndex >= 0 then
      ActivateTab(TabIndex);
  end;
  RefreshCommandState;
  FRecoveryPending := True;
end;

procedure TMainForm.HandleWelcomeDiscardRecovery(Sender: TObject;
  AIndex: Integer);
var
  Row: Integer;
begin
  Row := RecoveryRowOfLink(AIndex);
  if Row < 0 then
    Exit;
  if not FDialogs.AskConfirmation(Format(RecoveryDiscardQuestionFormat,
    [FRecoveryModel[Row].DocumentPath])) then
    Exit;
  if not FRecoveryModel.Discard(Row) then
    Exit;
  FRecoveryPending := True;
end;

procedure TMainForm.HandleFindClick(Sender: TObject);
begin
  FFindBar.Visible := not FFindBar.Visible;
  if FFindBar.Visible and FFindEdit.CanSetFocus then
    FFindEdit.SetFocus;
end;

procedure TMainForm.HandleFindNextClick(Sender: TObject);
var
  Match: TTyFindMatch;
  Needle: string;
begin
  if not Assigned(FController.Document) then
    Exit;
  Needle := FFindEdit.Text;
  if Needle = '' then
    Exit;
  if (Needle <> FFindNeedle) or
    (FController.Document.Path <> FFindPath) then
  begin
    FFindNeedle := Needle;
    FFindPath := FController.Document.Path;
    FFindLine := 1;
    FFindColumn := 1;
  end;
  FFinder.Text := FController.Document.Text;
  if not FFinder.FindNext(UnicodeString(Needle), [], FFindLine, FFindColumn,
    Match) then
    Exit;
  FFindLine := Match.Line;
  FFindColumn := Match.Column + 1;
  FController.NavigateTo(Match.Line, Match.Column);
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.ShowStartCenter(AVisible: Boolean);
begin
  if AVisible then
    ActivateTab(FEditorTabs.OpenWelcome);
end;

procedure TMainForm.HandleWelcomeTemplateClick(Sender: TObject);
begin
  OpenNewItem('');
end;

procedure TMainForm.HandleNewItemClick(Sender: TObject);
begin
  OpenNewItem('');
end;

procedure TMainForm.HandleExportFlowClick(Sender: TObject);
begin
  OpenExportFlow;
end;

function TMainForm.FlowStagingRoot: string;
begin
  if Assigned(FWorkspace) and (FWorkspace.StateDirectory <> '') then
    Result := FWorkspace.StateDirectory
  else
    Result := TyFPCodeUserDataDirectory;
  Result := IncludeTrailingPathDelimiter(Result) + 'staging';
end;

function TMainForm.FlowDefaultFolder: string;
begin
  if Assigned(FController.Project) and (FController.Project.Root <> '') then
    Result := FController.Project.Root
  else if Assigned(FController.Document) then
    Result := ExtractFileDir(FController.Document.Path)
  else
    Result := GetUserDir;
end;

procedure TMainForm.OpenNewItem(const ATemplateId: string);
begin
  FNewItemFrame.Bind(FController, FlowStagingRoot, FlowDefaultFolder);
  if FEditorTabs.IndexOfFlow(NewItemTabId) < 0 then
    FNewItemFrame.Reset(FlowDefaultFolder);
  if ATemplateId <> '' then
    FNewItemFrame.ChooseTemplate(ATemplateId);
  ActivateTab(FEditorTabs.OpenFlow(NewItemTabId, NewItemTabTitle));
end;

procedure TMainForm.OpenExportFlow;
begin
  FExportFrame.Bind(FController);
  if FEditorTabs.IndexOfFlow(ExportFlowTabId) < 0 then
    FExportFrame.Reset;
  ActivateTab(FEditorTabs.OpenFlow(ExportFlowTabId, ExportFlowTabTitle));
end;

procedure TMainForm.HandleDeployFlowClick(Sender: TObject);
begin
  OpenDeployFlow;
end;

procedure TMainForm.OpenDeployFlow;
begin
  FDeployFrame.Bind(FController);
  if FEditorTabs.IndexOfFlow(DeployFlowTabId) < 0 then
    FDeployFrame.Reset;
  ActivateTab(FEditorTabs.OpenFlow(DeployFlowTabId, DeployFlowTabTitle));
end;

procedure TMainForm.CloseFinishedFlow(const AId: string; AFinished: Boolean);
var
  Index: Integer;
begin
  if not AFinished then
    Exit;
  Index := FEditorTabs.IndexOfFlow(AId);
  if Index < 0 then
    Exit;
  FEditorTabs.Close(Index);
  RefreshDocumentStrip;
  RefreshCommandState;
end;

procedure TMainForm.RefreshFlows;
begin
  CloseFinishedFlow(NewItemTabId, FNewItemFrame.Finished);
  CloseFinishedFlow(ExportFlowTabId, FExportFrame.Finished);
  FDeployFrame.Refresh;
  CloseFinishedFlow(DeployFlowTabId, FDeployFrame.Finished);
end;

procedure TMainForm.HandleWelcomeOpenRecent(Sender: TObject;
  const APath: string);
begin
  OpenDocument(APath);
end;

procedure TMainForm.RefreshStartCenter;
begin
  if FStartCenterRevision = FStartCenterModel.Revision then
    Exit;
  FStartCenterRevision := FStartCenterModel.Revision;
  FStartCenterModel.Render(FStartCenterView);
end;

function ThemeTokenHex(const AName: string): string;
var
  Colour: TColor;
begin
  Colour := ThemeTokenColor(AName);
  Result := Format('#%.2X%.2X%.2X', [Red(Colour), Green(Colour), Blue(Colour)]);
end;

procedure TMainForm.RefreshWelcomePage;
var
  Facts: TTyWelcomeFacts;
  Palette: TTyWelcomePalette;
  Capability: TTyCapabilityId;
  Key: string;
  Index: Integer;
begin
  if not Assigned(FWelcomeFrame) or not Assigned(FStartCenterModel) or
    not Assigned(FRecoveryModel) then
    Exit;
  Key := IntToStr(FStartCenterModel.Revision) + '|' +
    ProductThemeName(ActiveProductTheme);
  for Index := 0 to FRecoveryModel.RowCount - 1 do
    if FRecoveryModel[Index].NeedsAction then
      Key := Key + '|R' + FRecoveryModel[Index].DocumentPath + ':' +
        IntToStr(Ord(FRecoveryModel[Index].State)) + ':' +
        IntToStr(FRecoveryModel[Index].LineDelta);
  for Index := 0 to High(FWelcomeRecent) do
    Key := Key + '|' + FWelcomeRecent[Index];
  if Key = FWelcomeKey then
    Exit;
  FWelcomeKey := Key;
  Facts := Default(TTyWelcomeFacts);
  Facts.Version := TyFPCodeVersion;
  Facts.RecentPaths := Copy(FWelcomeRecent, 0, Length(FWelcomeRecent));
  for Index := 0 to FRecoveryModel.RowCount - 1 do
    if FRecoveryModel[Index].NeedsAction then
    begin
      SetLength(Facts.Recoverable, Length(Facts.Recoverable) + 1);
      Facts.Recoverable[High(Facts.Recoverable)].Path :=
        FRecoveryModel[Index].DocumentPath;
      Facts.Recoverable[High(Facts.Recoverable)].Reason :=
        RecoveryStateMessage(FRecoveryModel[Index].State);
      Facts.Recoverable[High(Facts.Recoverable)].Delta :=
        RecoveryDeltaText(FRecoveryModel[Index].LineDelta);
    end;
  for Capability := Low(TTyCapabilityId) to High(TTyCapabilityId) do
    Facts.Capabilities[Capability] :=
      FStartCenterModel.CapabilityReportFor(Capability);
  Facts.ToolchainDetail := FStartCenterModel.EntryDetail(tseToolchainHealth);
  Palette.Muted := ThemeTokenHex('--welcome-muted');
  Palette.Ready := ThemeTokenHex('--welcome-ready');
  Palette.Warning := ThemeTokenHex('--welcome-warning');
  Palette.Error := ThemeTokenHex('--welcome-error');
  FWelcomeFrame.ShowPage(BuildWelcomePage(Facts, Palette), FWelcomeRecent);
end;

procedure TMainForm.HandleSettingsClick(Sender: TObject);
begin
  OpenSettingsFile;
end;

procedure TMainForm.OpenSettingsFile;
begin
  try
    WriteLayout;
    if not FileExists(FSettings.Path) then
      FSettings.Save;
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(Format(SettingsSaveFailed, [E.Message]));
      Exit;
    end;
  end;
  if not OpenDocument(FSettings.Path) then
    FDialogs.ReportMessage(Format(SettingsOpenFailed, [FSettings.Path]));
end;

procedure TMainForm.HandleStartCenterClick(Sender: TObject);
begin
  ShowStartCenter(True);
  RefreshCommandState;
end;

procedure TMainForm.HandleApiExplorerClick(Sender: TObject);
begin
  OpenApiExplorer;
end;

procedure TMainForm.OpenApiExplorer;
begin
  ActivateTab(FEditorTabs.OpenText(ApiExplorerTabId, ApiExplorerTabTitle));
  RefreshCommandState;
end;

procedure TMainForm.HandleBindToolchainClick(Sender: TObject);
begin
  if FStartCenterModel.Registry.Count = 0 then
    Exit;
  FStartCenterModel.BindDefaultToolchain(
    FStartCenterModel.Registry[0].Id);
  RefreshStartCenter;
  RefreshCommandState;
end;

procedure TMainForm.HandleOpenClick(Sender: TObject);
begin
  OpenDocument;
end;

procedure TMainForm.HandleSaveClick(Sender: TObject);
begin
  FController.Save;
  RefreshCommandState;
end;

procedure TMainForm.HandleBuildClick(Sender: TObject);
begin
  if FController.Build then
    NoteBuildStarted;
  RefreshCommandState;
end;

procedure TMainForm.HandleRunClick(Sender: TObject);
begin
  if FController.DebugState = dcsStopped then
  begin
    FController.DebugContinue;
    RefreshCommandState;
    Exit;
  end;
  if FController.Run then
  begin
    FOpenOperationKind := aosRunning;
    FOpenOperationId := FOperations.StartOperation('run', 'Run',
      OperationContextText);
    RenderOperations;
  end;
  RefreshCommandState;
end;

procedure TMainForm.HandleStopClick(Sender: TObject);
begin
  if FController.Debugging then
    FController.StopDebugging
  else
    FController.Stop;
  RefreshCommandState;
end;

procedure TMainForm.HandleDebugStartClick(Sender: TObject);
begin
  if FController.DebugState = dcsStopped then
    FController.DebugContinue
  else if not FController.Debugging then
  begin
    if FController.StartDebugging then
      RevealSideWindow(FDebugWin, SideWindowFocus(FDebugWin));
  end;
  RefreshCommandState;
end;

procedure TMainForm.HandleDebugPauseClick(Sender: TObject);
begin
  FController.DebugPause;
end;

procedure TMainForm.HandleDebugStepOverClick(Sender: TObject);
begin
  FController.DebugStepOver;
end;

procedure TMainForm.HandleDebugStepIntoClick(Sender: TObject);
begin
  FController.DebugStepInto;
end;

procedure TMainForm.HandleDebugStepOutClick(Sender: TObject);
begin
  FController.DebugStepOut;
end;

procedure TMainForm.HandleDebugStopClick(Sender: TObject);
begin
  FController.StopDebugging;
end;

procedure TMainForm.HandleDebugFrameSelect(Sender: TObject; ACol,
  ARow: Integer);
begin
  if ARow <> FController.DebugFrame then
    FController.SelectDebugFrame(ARow);
end;

procedure TMainForm.HandleDebugExpressionKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    EvaluateDebugExpression;
  end;
end;

procedure TMainForm.EvaluateDebugExpression;
var
  Expression: string;
begin
  Expression := Trim(FDebugFrame.ExpressionCombo.Text);
  if Expression = '' then
    Exit;
  FDebugFrame.ExpressionCombo.AddToHistory(Expression);
  FDebugFrame.ShowEvaluation('');
  FController.DebugEvaluate(Expression);
end;

procedure TMainForm.EvaluateDebugExpressionForTest;
begin
  EvaluateDebugExpression;
end;

procedure TMainForm.ToggleBreakpointAtCaret;
begin
  if not Assigned(FController.Document) or (FCodeEditor.Carets.Count = 0) then
    Exit;
  FController.ToggleBreakpoint(FController.Document.Path,
    FCodeEditor.Carets[0].PosY + 1);
  RefreshDebugMarks;
end;

procedure TMainForm.ShowDefinitionLink(X, Y: Integer);
var
  Details: TATEditorPosDetails;
  Highlighter: TTyLexerHighlighter;
  Part: TATLinePart;
  Reason: string;
  Spot: TPoint;
  Token: TTyToken;
begin
  if not (FCodeEditor.AdapterForHilite is TTyLexerHighlighter) or
    not FController.LanguageAvailable(Reason) then
  begin
    HideDefinitionLink;
    Exit;
  end;
  Highlighter := TTyLexerHighlighter(FCodeEditor.AdapterForHilite);
  Spot := FCodeEditor.ClientPosToCaretPos(ATPoint(X, Y), Details);
  if (Spot.Y < 0) or not Highlighter.TryTokenAt(FCodeEditor, Spot.Y,
    Spot.X, Token) or (Token.Kind <> tkIdentifier) then
  begin
    HideDefinitionLink;
    Exit;
  end;
  if FDefinitionLink and (FDefinitionLinkLine = Spot.Y) and
    (FDefinitionLinkStart = Token.Start - 1) then
    Exit;
  HideDefinitionLink;
  InitLinePart(Part);
  Part.ColorFont := Highlighter.ColourOf(tkLink);
  Part.ColorBG := clNone;
  Part.ColorBorder := Part.ColorFont;
  Part.BorderDown := TATLineStyle.Solid;
  FCodeEditor.Attribs.Add(Point(Token.Start - 1, Spot.Y),
    Point(Token.Length, 0), TATMarkerTags.Init(DefinitionLinkTag, 0), @Part);
  FDefinitionLink := True;
  FDefinitionLinkLine := Spot.Y;
  FDefinitionLinkStart := Token.Start - 1;
  FDefinitionLinkLength := Token.Length;
  FCodeEditor.Cursor := crHandPoint;
  FCodeEditor.Invalidate;
end;

procedure TMainForm.HideDefinitionLink;
begin
  if not FDefinitionLink then
    Exit;
  FDefinitionLink := False;
  FCodeEditor.Attribs.DeleteWithTag(DefinitionLinkTag);
  FCodeEditor.Cursor := crIBeam;
  FCodeEditor.Invalidate;
end;

procedure TMainForm.HandleCodeEditorMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
    ShowDefinitionLink(X, Y)
  else
    HideDefinitionLink;
end;

procedure TMainForm.HandleCodeEditorMouseLeave(Sender: TObject);
begin
  HideDefinitionLink;
end;

procedure TMainForm.HandleCodeEditorKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_CONTROL then
    HideDefinitionLink;
end;

procedure TMainForm.HandleCodeClickBefore(Sender: TObject; AX, AY: Integer;
  var AHandled: Boolean);
begin
  if not FDefinitionLink or (AY <> FDefinitionLinkLine) or
    (AX < FDefinitionLinkStart) or
    (AX > FDefinitionLinkStart + FDefinitionLinkLength) then
    Exit;
  HideDefinitionLink;
  FController.GoToDefinition(AY + 1, AX + 1);
  ExpectAnswer;
end;

procedure TMainForm.HandleCodeGutterClick(Sender: TObject; ABand: Integer;
  ALineNum: Integer; var AHandled: Boolean);
begin
  if not Assigned(FController.Document) or (ALineNum < 0) then
    Exit;
  FController.ToggleBreakpoint(FController.Document.Path, ALineNum + 1);
  AHandled := True;
  RefreshDebugMarks;
end;

procedure TMainForm.ClickGutterForTest(ALine: Integer);
var
  Handled: Boolean;
begin
  Handled := False;
  if Assigned(FCodeEditor.OnClickGutter) then
    FCodeEditor.OnClickGutter(FCodeEditor, 0, ALine, Handled);
end;

procedure TMainForm.HandleDrawDebugMark(Sender: TObject; C: TCanvas;
  ALineIndex: Integer; const ARect: TRect; ABookmarkKind: Word;
  var AHandled: Boolean);
var
  Centre, Radius: Integer;
  Arrow: array[0..2] of TPoint;
begin
  if (ABookmarkKind and (DebugMarkBreakpoint or DebugMarkCurrent)) = 0 then
    Exit;
  AHandled := True;
  Radius := (ARect.Bottom - ARect.Top) div 3;
  Centre := (ARect.Top + ARect.Bottom) div 2;
  if (ABookmarkKind and DebugMarkBreakpoint) <> 0 then
  begin
    C.Brush.Color := TColor($3333E5);
    C.Pen.Color := TColor($3333E5);
    C.Ellipse(ARect.Left + 2, Centre - Radius, ARect.Left + 2 + 2 * Radius,
      Centre + Radius);
  end;
  if (ABookmarkKind and DebugMarkCurrent) <> 0 then
  begin
    Arrow[0] := Point(ARect.Left + 2, Centre - Radius);
    Arrow[1] := Point(ARect.Left + 2 + 2 * Radius, Centre);
    Arrow[2] := Point(ARect.Left + 2, Centre + Radius);
    C.Brush.Color := TColor($33CCFF);
    C.Pen.Color := TColor($1A99CC);
    C.Polygon(Arrow);
  end;
end;

procedure TMainForm.HandleDebugMarkColor(Sender: TObject;
  ABookmarkKind: Integer; var AColor: TColor);
begin
  if (ABookmarkKind and DebugMarkCurrent) <> 0 then
  begin
    if ActiveProductTheme = ptDark then
      AColor := TColor($19464C)
    else
      AColor := TColor($BEF7FF);
  end
  else if (ABookmarkKind and DebugMarkBreakpoint) <> 0 then
    AColor := clNone;
end;

procedure TMainForm.ApplyDebugMarks(AEditor: TATSynEdit;
  const ALines: array of Integer; ACurrentLine: Integer);
var
  Index, Kind: Integer;
  Marked, Touched: Boolean;
begin
  if not Assigned(AEditor) then
    Exit;
  Touched := (Length(ALines) > 0) or (ACurrentLine >= 1);
  while AEditor.BookmarkDeleteByTag(DebugMarkTag) do
    Touched := True;
  Marked := False;
  for Index := 0 to High(ALines) do
  begin
    Kind := DebugMarkBreakpoint;
    if ALines[Index] = ACurrentLine then
    begin
      Kind := Kind or DebugMarkCurrent;
      Marked := True;
    end;
    if (ALines[Index] >= 1) and (ALines[Index] <= AEditor.Strings.Count) then
      AEditor.BookmarkSetForLine(ALines[Index] - 1, Kind, '',
        TATBookmarkAutoDelete.ByOption, False, DebugMarkTag);
  end;
  if not Marked and (ACurrentLine >= 1) and
    (ACurrentLine <= AEditor.Strings.Count) then
    AEditor.BookmarkSetForLine(ACurrentLine - 1, DebugMarkCurrent, '',
      TATBookmarkAutoDelete.ByOption, False, DebugMarkTag);
  if Touched then
    AEditor.Update;
end;

procedure TMainForm.RefreshDebugMarks;
var
  CurrentLine, Index: Integer;
  Lines: TTyBreakpointLines;
  Path, Signature: string;
begin
  Path := '';
  if Assigned(FController.Document) then
    Path := FController.Document.Path;
  Lines := FController.BreakpointLines(Path);
  CurrentLine := 0;
  if (FController.DebugState = dcsStopped) and
    SameFileName(FController.DebugStop.FileName, Path) then
    CurrentLine := FController.DebugStop.Line;
  Signature := Path + '|' + IntToStr(CurrentLine) + '|' +
    IntToStr(FCodeEditor.Strings.Count);
  for Index := 0 to High(Lines) do
    Signature := Signature + ',' + IntToStr(Lines[Index]);
  if Signature = FDebugMarks then
    Exit;
  FDebugMarks := Signature;
  ApplyDebugMarks(FCodeEditor, Lines, CurrentLine);
  ApplyDebugMarks(FSecondEditor, Lines, CurrentLine);
  ApplyDebugMarks(FThirdEditor, Lines, CurrentLine);
end;

function TMainForm.DebugStateText: string;
begin
  case FController.DebugState of
    dcsStarting: Result := DebugStateStarting;
    dcsRunning: Result := DebugStateRunning;
    dcsStopped:
      Result := Format(DebugStateStoppedFormat, [
        DebugStopReasonName(FController.DebugStop.Reason),
        ExtractFileName(FController.DebugStop.FileName),
        FController.DebugStop.Line]);
    dcsExited:
      Result := Format(DebugStateExitedFormat, [0]);
    dcsFailed:
      Result := Format(DebugStateFailedFormat, [FController.DebugReason]);
  else
    Result := DebugStateIdle;
  end;
end;

procedure TMainForm.RefreshDebug;
var
  Evaluation: string;
begin
  if not Assigned(FDebugFrame) then
    Exit;
  RefreshDebugMarks;
  if (FController.DebugChanges = FDebugViewChanges) and
    (FController.DebugState = FDebugViewState) then
    Exit;
  FDebugViewChanges := FController.DebugChanges;
  FDebugViewState := FController.DebugState;
  FDebugFrame.ShowState(DebugStateText, FController.Debugging,
    FController.DebugState = dcsRunning, FController.DebugState = dcsStopped);
  FDebugFrame.ShowVariables(FController.DebugVariables);
  FDebugFrame.ShowFrames(FController.DebugFrames, FController.DebugFrame);
  if FController.DebugEvaluationError <> '' then
    Evaluation := FController.DebugEvaluationError
  else
    Evaluation := FController.DebugEvaluation.Value;
  FDebugFrame.ShowEvaluation(Evaluation);
end;

function TMainForm.DispatchBoundKey(AKey: Word;
  AShift: TShiftState): Boolean;
begin
  Result := True;
  if (AKey = VK_F5) and (AShift = []) then
    ToggleBreakpointAtCaret
  else if (AKey = VK_F9) and (AShift = [ssShift]) then
    HandleDebugStartClick(Self)
  else if (AKey = VK_F9) and (AShift = []) then
    HandleRunClick(Self)
  else if (AKey = VK_F9) and (AShift = [ssCtrl]) then
    HandleBuildClick(Self)
  else if (AKey = VK_F2) and (AShift = [ssCtrl]) then
    HandleStopClick(Self)
  else if (AKey = VK_F8) and (AShift = []) then
    HandleDebugStepOverClick(Self)
  else if (AKey = VK_F7) and (AShift = []) then
    HandleDebugStepIntoClick(Self)
  else if (AKey = VK_F8) and (AShift = [ssShift]) then
    HandleDebugStepOutClick(Self)
  else if (AKey = VK_S) and (AShift = [ssCtrl]) then
    HandleSaveClick(Self)
  else if (AKey = VK_O) and (AShift = [ssCtrl]) then
    HandleOpenClick(Self)
  else if (AKey = VK_F) and (AShift = [ssCtrl]) then
    HandleFindClick(Self)
  else
    Result := False;
end;

procedure TMainForm.HandleTerminalClick(Sender: TObject);
var
  ErrorText: string;
  TerminalIndex: Integer;
  TerminalProfile: TTyShellProfile;
  TerminalProfiles: TTyShellProfileArray;
begin
  if not Assigned(FTerminalSession) then
  begin
    TerminalProfiles := TTyShellProfiles.Detect;
    TerminalIndex := TTyShellProfiles.FindByName(TerminalProfiles,
      TerminalProfileCmd);
    if TerminalIndex < 0 then
      TerminalIndex := 0;
    TerminalProfile := TerminalProfiles[TerminalIndex];
    FTerminalSession := FTerminalTabs.AddSession(TerminalProfile,
      TerminalDefaultCols, TerminalDefaultRows, 0,
      CreateTerminalProvider, TerminalInheritDirectory);
    RefreshTerminalTabStrip;
  end;
  if FTerminalSession.IsOpen then
    Exit;
  if not FTerminalSession.Open(True, ErrorText) then
  begin
    NoteWorkbenchOutput(ErrorText);
    PushTerminalOutput(RawByteString(ErrorText + #13#10));
  end;
  RefreshTerminal;
  RefreshCommandState;
end;

procedure TMainForm.SyncActiveTerminal;
begin
  if Assigned(FTerminalTabs) and Assigned(FTerminalTabs.Active) then
    FTerminalSession := FTerminalTabs.Active
  else
    FTerminalSession := nil;
end;

function TMainForm.TerminalInheritDirectory: string;
begin
  Result := '';
  if not Assigned(FTerminalTabs) then
    Exit;
  if not Assigned(FTerminalTabs.Active) then
    Exit;
  if FTerminalTabs.Active.WorkingDirectory = '' then
    Exit;
  Result := FTerminalTabs.Active.WorkingDirectory;
end;

procedure TMainForm.RefreshTerminalTabStrip;
var
  Base: string;
  I: Integer;
  Page: TTyTabSheet;
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  if Assigned(FTerminalPages) then
  begin
    FTerminalPagesBusy := True;
    try
      while FTerminalPages.PageCount < FTerminalTabs.Count do
      begin
        Page := FTerminalPages.AddPage('');
        Page.Name := 'TerminalPage' + IntToStr(FTerminalPages.PageCount - 1);
      end;
      while FTerminalPages.PageCount > FTerminalTabs.Count do
        FTerminalPages.RemovePage(FTerminalPages.PageCount - 1);
      for I := 0 to FTerminalTabs.Count - 1 do
      begin
        Base := FTerminalTabs.TabTitle[I];
        if FTerminalTabs.TabColor[I] <> '' then
          Base := '[' + FTerminalTabs.TabColor[I] + '] ' + Base;
        if FTerminalTabs.TabIcon[I] <> '' then
          Base := '[' + FTerminalTabs.TabIcon[I] + '] ' + Base;
        if FTerminalTabs.IsTabExited(I) then
          Base := Base + ' (exited)';
        FTerminalPages.Pages[I].Caption := Base;
      end;
      if (FTerminalTabs.ActiveIndex >= 0) and
        (FTerminalTabs.ActiveIndex < FTerminalPages.PageCount) then
        FTerminalPages.ActivePageIndex := FTerminalTabs.ActiveIndex;
    finally
      FTerminalPagesBusy := False;
    end;
  end;
  if Assigned(FTerminalNewButton) then
    FTerminalNewButton.Visible := True;
  if Assigned(FTerminalCloseButton) then
    FTerminalCloseButton.Visible := FTerminalTabs.Count > 0;
  if Assigned(FTerminalRenameEdit) then
    FTerminalRenameEdit.Visible := FTerminalTabs.Count > 0;
  if Assigned(FTerminalRenameButton) then
    FTerminalRenameButton.Visible := FTerminalTabs.Count > 0;
end;

procedure TMainForm.HandleTerminalNewTabClick(Sender: TObject);
var
  ErrorText: string;
  TerminalIndex: Integer;
  TerminalProfile: TTyShellProfile;
  TerminalProfiles: TTyShellProfileArray;
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  TerminalProfiles := TTyShellProfiles.Detect;
  TerminalIndex := TTyShellProfiles.FindByName(TerminalProfiles,
    TerminalProfileCmd);
  if TerminalIndex < 0 then
    TerminalIndex := 0;
  TerminalProfile := TerminalProfiles[TerminalIndex];
  FTerminalSession := FTerminalTabs.AddSession(TerminalProfile,
    TerminalDefaultCols, TerminalDefaultRows, 0,
    CreateTerminalProvider, TerminalInheritDirectory);
  RefreshTerminalTabStrip;
  if not FTerminalSession.IsOpen then
    if not FTerminalSession.Open(True, ErrorText) then
    begin
      NoteWorkbenchOutput(ErrorText);
      PushTerminalOutput(RawByteString(ErrorText + #13#10));
    end;
  RefreshTerminal;
  RefreshCommandState;
end;

procedure TMainForm.HandleDocumentPageChanging(Sender: TObject;
  ANewIndex: Integer; var AllowChange: Boolean);
begin
end;

procedure TMainForm.HandleDocumentPageClose(Sender: TObject;
  AIndex: Integer; var AllowClose: Boolean);
begin
  AllowClose := False;
  if FDocumentTabsBusy then
    Exit;
  CloseTab(AIndex);
end;

procedure TMainForm.HandleDocumentPageReorder(Sender: TObject;
  AFromIndex, AToIndex: Integer);
begin
  if FDocumentTabsBusy then
    Exit;
  if (AFromIndex < 0) or (AFromIndex >= FEditorTabs.Count) or
    (AToIndex < 0) or (AToIndex >= FEditorTabs.Count) then
    Exit;
  FEditorTabs.Move(AFromIndex, AToIndex);
  ActivateTab(AToIndex);
end;

procedure TMainForm.HandleTerminalPageChanging(Sender: TObject;
  ANewIndex: Integer; var AllowChange: Boolean);
begin
  if FTerminalPagesBusy then
    Exit;
  if not Assigned(FTerminalTabs) then
    Exit;
  if (ANewIndex < 0) or (ANewIndex >= FTerminalTabs.Count) then
    Exit;
  FTerminalTabs.SwitchTo(ANewIndex);
  SyncActiveTerminal;
  RefreshTerminalTabStrip;
  RefreshTerminal;
end;

procedure TMainForm.HandleTerminalPageClose(Sender: TObject;
  AIndex: Integer; var AllowClose: Boolean);
begin
  if FTerminalPagesBusy then
    Exit;
  if not Assigned(FTerminalTabs) then
    Exit;
  if (AIndex < 0) or (AIndex >= FTerminalTabs.Count) then
    Exit;
  FTerminalTabs.SwitchTo(AIndex);
  FTerminalTabs.CloseActive;
  SyncActiveTerminal;
  RefreshTerminalTabStrip;
  RefreshTerminal;
  RefreshCommandState;
end;

procedure TMainForm.HandleTerminalPageReorder(Sender: TObject;
  AFromIndex, AToIndex: Integer);
var
  NextIndex: Integer;
begin
  if FTerminalPagesBusy then
    Exit;
  if not Assigned(FTerminalTabs) then
    Exit;
  if (AFromIndex < 0) or (AFromIndex >= FTerminalTabs.Count) then
    Exit;
  if (AToIndex < 0) or (AToIndex >= FTerminalTabs.Count) then
    Exit;
  if AFromIndex = AToIndex then
    Exit;
  FTerminalTabs.SwitchTo(AFromIndex);
  NextIndex := FTerminalTabs.ActiveIndex;
  while NextIndex <> AToIndex do
  begin
    if AToIndex > NextIndex then
      FTerminalTabs.MoveActive(1)
    else
      FTerminalTabs.MoveActive(-1);
    if FTerminalTabs.ActiveIndex = NextIndex then
      Break;
    NextIndex := FTerminalTabs.ActiveIndex;
  end;
  SyncActiveTerminal;
  RefreshTerminalTabStrip;
  RefreshTerminal;
end;

procedure TMainForm.OpenTerminalForTest;
begin
  HandleTerminalClick(Self);
end;

procedure TMainForm.MoveActiveBottomWindowForTest(ADelta: Integer);
begin
  MoveActiveBottomWindow(ADelta);
end;

procedure TMainForm.ToggleStartCenterForTest;
begin
  HandleStartCenterClick(Self);
end;

procedure TMainForm.ToggleFindForTest;
begin
  HandleFindClick(Self);
end;

function TMainForm.VisibleEditorCountForTest: Integer;
begin
  Result := 0;
  if Assigned(FCodeEditor) and FCodeEditor.Visible then
    Inc(Result);
  if Assigned(FSecondEditor) and FSecondEditor.Visible then
    Inc(Result);
  if Assigned(FThirdEditor) and FThirdEditor.Visible then
    Inc(Result);
end;

procedure TMainForm.SelectBottomPageForTest(const APageId: string);
begin
  SelectBottomPage(APageId);
end;

procedure TMainForm.HandleTerminalTabClick(Sender: TObject);
var
  TabIndex: Integer;
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  if not (Sender is TTyButton) then
    Exit;
  TabIndex := TTyButton(Sender).Tag;
  if (TabIndex < 0) or (TabIndex >= FTerminalTabs.Count) then
    Exit;
  FTerminalTabs.SwitchTo(TabIndex);
  SyncActiveTerminal;
  RefreshTerminalTabStrip;
  RefreshTerminal;
end;

procedure TMainForm.HandleTerminalCloseTabClick(Sender: TObject);
begin
  if not Assigned(FTerminalTabs) or (FTerminalTabs.Count = 0) then
    Exit;
  FTerminalTabs.CloseActive;
  SyncActiveTerminal;
  RefreshTerminalTabStrip;
  RefreshTerminal;
  RefreshCommandState;
end;

procedure TMainForm.HandleTerminalRenameClick(Sender: TObject);
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  if not Assigned(FTerminalRenameEdit) then
    Exit;
  FTerminalTabs.RenameActive(FTerminalRenameEdit.Text);
  SyncActiveTerminal;
  RefreshTerminalTabStrip;
  RefreshCommandState;
end;

procedure TMainForm.MoveActiveBottomWindow(ADelta: Integer);
var
  NewIndex: Integer;
  W: TTyCustomToolWindow;
begin
  if not Assigned(FBottomBar) then
    Exit;
  if not Assigned(FToolMgr) then
    Exit;
  if FBottomBar.ActiveWindow = nil then
    Exit;
  W := FBottomBar.ActiveWindow;
  NewIndex := FBottomBar.IndexOfWindow(W) + ADelta;
  if (NewIndex < 0) or (NewIndex >= FBottomBar.WindowCount) then
    Exit;
  FToolMgr.MoveWindow(W, FBottomBar, NewIndex);
  StoreLayout;
end;

procedure TMainForm.HandleMoveWindowLeftClick(Sender: TObject);
begin
  MoveActiveBottomWindow(-1);
end;

procedure TMainForm.HandleMoveWindowRightClick(Sender: TObject);
begin
  MoveActiveBottomWindow(1);
end;

procedure TMainForm.HandleThemeDarkClick(Sender: TObject);
begin
  SelectTheme(ptDark);
end;

procedure TMainForm.HandleThemeLightClick(Sender: TObject);
begin
  SelectTheme(ptLight);
end;

procedure TMainForm.ApplyEditorThemes;
var
  Index: Integer;
begin
  for Index := 0 to 2 do
    if Assigned(FHighlighters[Index]) then
      FHighlighters[Index].RefreshColours;
  ApplyEditorTheme(FCodeEditor);
  ApplyEditorTheme(FSecondEditor);
  ApplyEditorTheme(FThirdEditor);
end;

procedure TMainForm.ShowActiveThemeInMenu;
begin
  FThemeDarkItem.Checked := ActiveProductTheme = ptDark;
  FThemeLightItem.Checked := ActiveProductTheme = ptLight;
end;

procedure TMainForm.SelectTheme(ATheme: TTyProductTheme);
begin
  ApplyProductTheme(ATheme);
  ApplyEditorThemes;
  ShowActiveThemeInMenu;
  RefreshWelcomePage;
  if Assigned(FSettings) then
  begin
    FSettings.Theme := ProductThemeName(ATheme);
    FSettings.Save;
  end;
end;

procedure TMainForm.HandleResetLayoutClick(Sender: TObject);
begin
  ResetToolWindowLayout;
end;

procedure TMainForm.HandleTerminalShortcutQuery(Sender: TObject; AKey: Word;
  AShift: TShiftState; var APassToApplication: Boolean);
begin
  APassToApplication := TerminalPassesShortcut(AKey, AShift);
end;

procedure TMainForm.HandleTerminalControlData(Sender: TObject;
  const AData: RawByteString);
begin
  if not Assigned(FTerminalSession) then
    Exit;
  if not FTerminalSession.IsOpen then
    Exit;
  FTerminalSession.WriteInput(UTF8String(AData));
  RefreshTerminal;
end;

procedure TMainForm.HandleTerminalControlResize(Sender: TObject; ACols,
  ARows: Integer);
begin
  if not Assigned(FTerminalSession) then
    Exit;
  FTerminalSession.Resize(ACols, ARows);
end;

procedure TMainForm.HandleTerminalControlLinkActivate(Sender: TObject;
  const AUri: string; AFromOsc8: Boolean);
begin
  FollowTerminalLink(AUri);
end;

procedure TMainForm.FollowTerminalLink(const AUri: string);
var
  Kind: TTyTerminalLinkKind;
  Report: string;
  Target: string;
  FilePath: string;
  Line: Integer;
  Column: Integer;
begin
  Kind := ClassifyTerminalLink(AUri);
  Report := FormatTerminalLinkReport(AUri, Kind);
  FTerminalLastLinkReport := Report;
  NoteWorkbenchOutput(Report);
  if not TryResolveTerminalLinkOpen(AUri, Target, Kind) then
    Exit;
  FTerminalLastLinkOpen := Target;
  case Kind of
    tlkUrl:
      OpenExternalUrl(Target);
    tlkFile:
      if TrySplitTerminalFileLocation(Target, FilePath, Line, Column) then
      begin
        OpenDocument(FilePath);
        FTerminalLastLinkLocation :=
          FilePath + ':' + IntToStr(Line) + ':' + IntToStr(Column);
        FController.NavigateTo(Line, Column);
      end
      else
        OpenDocument(Target);
  end;
end;

function TMainForm.TerminalLastLinkReportForTest: string;
begin
  Result := FTerminalLastLinkReport;
end;

function TMainForm.OpenExternalUrl(const AUrl: string): Boolean;
begin
  Result := LCLIntf.OpenURL(AUrl);
end;

function TMainForm.TerminalLastLinkOpenForTest: string;
begin
  Result := FTerminalLastLinkOpen;
end;

function TMainForm.TerminalLastLinkLocationForTest: string;
begin
  Result := FTerminalLastLinkLocation;
end;

procedure TMainForm.NoteSourceSnapshot(
  const ASnapshot: TTyRepositorySnapshot);
begin
  FSourceSnapshot := ASnapshot;
end;

{$PUSH}{$Q-}{$R-}
function SnapshotPathsDigest(ASnapshot: TTyRepositorySnapshot): string;
var
  Index, Position: Integer;
  Hash: LongWord;
  Entry: UTF8String;
begin
  Hash := 2166136261;
  for Index := 0 to High(ASnapshot.Paths) do
  begin
    Entry := ASnapshot.Paths[Index].Path + ASnapshot.Paths[Index].IndexCode +
      ASnapshot.Paths[Index].WorkTreeCode;
    for Position := 1 to Length(Entry) do
      Hash := (Hash xor Ord(Entry[Position])) * 16777619;
    Hash := (Hash xor 10) * 16777619;
  end;
  Result := IntToStr(Length(ASnapshot.Paths)) + ':' + IntToHex(Hash, 8);
end;
{$POP}

function TMainForm.SourceRevisionKey(
  ASnapshot: TTyRepositorySnapshot): string;
begin
  if not Assigned(ASnapshot) then
    Exit('none');
  Result := string(ASnapshot.Branch) + '|' +
    ASnapshot.IndexGeneration + '|' + ASnapshot.ScanGeneration + '|' +
    IntToStr(ASnapshot.Ahead) + '|' + IntToStr(ASnapshot.Behind) + '|' +
    SnapshotPathsDigest(ASnapshot);
end;

procedure TMainForm.UpdateSourceRefresh;
var
  Root: string;
begin
  Root := '';
  if FWorkspace.IsOpen then
    Root := FWorkspace.Root;
  if Assigned(FSourceRefresh) and
    not SameText(FSourceRefresh.Root, Root) then
    FreeAndNil(FSourceRefresh);
  if Root = '' then
    Exit;
  if not Assigned(FSourceRefresh) then
    FSourceRefresh := TTyBackgroundRefresh.Create(
      TProcessSessionFactory.Create, Root,
      FController.RepositoryRegistry.GitExecutable);
  FSourceRefresh.Poll;
end;

function LatestTaskRun(AController: TAppController;
  const AName: string): TTyTaskRun;
var
  Index: Integer;
begin
  Result := nil;
  for Index := AController.TaskRunCount - 1 downto 0 do
    if SameText(AController.TaskRuns[Index].Task.Name, AName) then
      Exit(AController.TaskRuns[Index]);
end;

procedure TMainForm.PickTask(const AName: string);
var
  Task: TTyTask;
begin
  FTaskPick := AName;
  if (AName <> '') and FController.TryFindTask(AName, Task) then
    FTasksView.RenderDefinition(Task);
end;

procedure TMainForm.HandleTaskSelect(Sender: TObject);
begin
  PickTask(FTasksFrame.SelectedTaskName);
end;

procedure TMainForm.HandleTasksRunClick(Sender: TObject);
var
  ErrorText: string;
begin
  if FTaskPick = '' then
    Exit;
  FController.RunTask(FTaskPick, ErrorText);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksRerunClick(Sender: TObject);
var
  ErrorText: string;
begin
  if FTaskPick = '' then
    Exit;
  FController.RerunTask(FTaskPick, ErrorText);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksHistoryClick(Sender: TObject);
var
  Entries: array of TTyTaskHistoryEntry;
  Index: Integer;
begin
  SetLength(Entries, FController.HistoryCount);
  for Index := 0 to FController.HistoryCount - 1 do
    Entries[Index] := FController.HistoryEntry[Index];
  FTasksView.RenderHistory(Entries);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksHooksClick(Sender: TObject);
begin
  FTasksView.RenderHooks(FController.BuildHooks, FController.LaunchHooks,
    FController.DeployHooks, FController.DebugHooks);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksToolsClick(Sender: TObject);
var
  Index: Integer;
  Tools: TTyExternalToolArray;
begin
  SetLength(Tools, FController.ExternalToolCount);
  for Index := 0 to FController.ExternalToolCount - 1 do
    Tools[Index] := FController.ExternalTools[Index];
  FTasksView.RenderTools(Tools);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksGroupsClick(Sender: TObject);
var
  Counts: TTyTaskCountArray;
  Groups: TTyTaskNameArray;
begin
  FController.DeclaredTaskGroups(Groups, Counts);
  FTasksView.RenderGroups(Groups, Counts);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksGroupClick(Sender: TObject);
var
  Members: TTyTaskArray;
  Task: TTyTask;
begin
  if FTaskPick = '' then
    Exit;
  if not FController.TryFindTask(FTaskPick, Task) then
  begin
    FDialogs.ReportMessage(TaskUnknownPrefix + FTaskPick);
    Exit;
  end;
  Members := FController.TasksInGroup(Task.Group);
  if Length(Members) = 0 then
  begin
    FDialogs.ReportMessage(TaskGroupUnknownPrefix + Task.Group);
    Exit;
  end;
  FTasksView.RenderGroup(Task.Group, Members);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksReloadClick(Sender: TObject);
var
  ErrorText: string;
begin
  if not FWorkspace.IsOpen then
    Exit;
  FController.BindWorkspaceTasks(FWorkspace.Root, ErrorText);
  FTasksKey := '';
  PickTask(FTaskPick);
end;

procedure TMainForm.HandleTasksRunTool(const AName: string);
var
  ErrorText: string;
begin
  if AName = '' then
    Exit;
  FController.RunExternalTool(AName, ErrorText);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksOutputClick(Sender: TObject);
var
  BreakAt: Integer;
  FoundAt: Integer;
  Index: Integer;
  LineText: string;
  Lines: array of string;
  TaskName: string;
  Rest: string;
begin
  TaskName := FTaskPick;
  if TaskName = '' then
    Exit;
  FoundAt := -1;
  for Index := FController.TaskRunCount - 1 downto 0 do
    if SameText(FController.TaskRuns[Index].Task.Name, TaskName) then
    begin
      FoundAt := Index;
      Break;
    end;
  if FoundAt < 0 then
  begin
    FDialogs.ReportMessage('The task has no recorded run: ' + TaskName);
    Exit;
  end;
  SetLength(Lines, 0);
  Rest := string(FController.TaskRuns[FoundAt].Transcript);
  repeat
    BreakAt := Pos(#10, Rest);
    if BreakAt = 0 then
      Break;
    LineText := Copy(Rest, 1, BreakAt - 1);
    Delete(Rest, 1, BreakAt);
    if (LineText <> '') and (LineText[Length(LineText)] = #13) then
      Delete(LineText, Length(LineText), 1);
    SetLength(Lines, Length(Lines) + 1);
    Lines[High(Lines)] := LineText;
  until False;
  if Rest <> '' then
  begin
    SetLength(Lines, Length(Lines) + 1);
    Lines[High(Lines)] := Rest;
  end;
  FTasksView.RenderOutput(TaskName, Lines);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksNavigateClick(Sender: TObject);
begin
  if FTaskPick = '' then
    Exit;
  FController.NavigateTaskDiagnostic(FTaskPick, 0);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksConfigureClick(Sender: TObject);
var
  Task: TTyTask;
begin
  if FTaskPick = '' then
    Exit;
  if not FController.TryFindTask(FTaskPick, Task) then
  begin
    FDialogs.ReportMessage(TaskUnknownPrefix + FTaskPick);
    Exit;
  end;
  FTasksView.RenderDefinition(Task);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksTrustClick(Sender: TObject);
var
  Task: TTyTask;
begin
  if FTaskPick = '' then
    Exit;
  if not FController.TryFindTask(FTaskPick, Task) then
  begin
    FDialogs.ReportMessage(TaskUnknownPrefix + FTaskPick);
    Exit;
  end;
  FTasksView.RenderTrust(Task, FController.IsTaskTrusted(Task));
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksPreviewClick(Sender: TObject);
var
  ErrorText: string;
  Preview: TTyTaskPreview;
begin
  if FTaskPick = '' then
    Exit;
  if not FController.PreviewTaskPlan(FTaskPick, Preview, ErrorText) then
    Exit;
  FTasksView.RenderPreview(Preview);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksStopClick(Sender: TObject);
begin
  if FTaskPick = '' then
    Exit;
  FController.StopTask(FTaskPick);
  RefreshCommandState;
end;

procedure TMainForm.SetDialogsForTest(const ADialogs: ITyAppDialogs);
begin
  FDialogs := ADialogs;
  FController.SetDialogsForTest(ADialogs);
end;

procedure TMainForm.SelectTaskForTest(const AName: string);
begin
  FTasksKey := '';
  RefreshTasks;
  if AName = '' then
    FTasksFrame.ClearSelection
  else
    FTasksFrame.SelectTask(AName);
  PickTask(AName);
end;

function TMainForm.TaskMenuItemForTest(const AName: string): TMenuItem;
begin
  Result := FTasksFrame.FindComponent(AName) as TMenuItem;
end;

procedure TMainForm.RunToolForTest(const AName: string);
begin
  HandleTasksRunTool(AName);
end;

function TMainForm.TasksDetailsTextForTest: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to FTasksView.RowCount - 1 do
    Result := Result + FTasksView[Index] + LineEnding;
end;

function TMainForm.TaskRowsForTest: TStringArray;
var
  Index, Column: Integer;
  Item: TTyListItem;
begin
  Result := nil;
  SetLength(Result, FTasksFrame.TasksList.Items.Count);
  for Index := 0 to High(Result) do
  begin
    Item := FTasksFrame.TasksList.Items[Index];
    Result[Index] := Item.Caption;
    for Column := 0 to Item.SubItems.Count - 1 do
      Result[Index] := Result[Index] + #9 + Item.SubItems[Column];
  end;
end;

procedure TMainForm.RefreshTasks;
var
  Gone: TTyTask;
  Index: Integer;
  Key: string;
  Pick: string;
  Rows: array of TTyTaskRow;
  ToolNames: array of string;
begin
  if not Assigned(FTasksView) then
    Exit;
  Key := TasksRevisionKey;
  if Key = FTasksKey then
    Exit;
  FTasksKey := Key;
  SetLength(Rows, FController.DeclaredTaskCount);
  for Index := 0 to High(Rows) do
  begin
    Rows[Index] := Default(TTyTaskRow);
    Rows[Index].Task := FController.DeclaredTasks[Index];
    Rows[Index].Run := LatestTaskRun(FController, Rows[Index].Task.Name);
    Rows[Index].Trusted := FController.IsTaskTrusted(Rows[Index].Task);
    Rows[Index].LastFound := FController.LastTaskResultFor(
      Rows[Index].Task.Name, Rows[Index].Last);
  end;
  Pick := FTaskPick;
  FTasksView.RenderTasks(Rows);
  FTasksFrame.SelectTask(Pick);
  if (Pick <> '') and not FController.TryFindTask(Pick, Gone) then
  begin
    FTaskPick := '';
    FTasksView.ClearDetails;
  end;
  FTasksFrame.ShowTasks(Length(Rows) > 0, FController.TasksError);
  SetLength(ToolNames, FController.ExternalToolCount);
  for Index := 0 to High(ToolNames) do
    ToolNames[Index] := FController.ExternalTools[Index].Name;
  FTasksFrame.SetTools(ToolNames);
end;

function TMainForm.TasksRevisionKey: string;
var
  Entry: TTyTaskHistoryEntry;
  Found: Boolean;
  Index: Integer;
  Run: TTyTaskRun;
  Task: TTyTask;
begin
  Result := IntToStr(FController.DeclaredTaskCount) + '|' +
    FController.TasksError;
  for Index := 0 to FController.ExternalToolCount - 1 do
    Result := Result + ',' + FController.ExternalTools[Index].Name;
  for Index := 0 to FController.DeclaredTaskCount - 1 do
  begin
    Task := FController.DeclaredTasks[Index];
    Run := LatestTaskRun(FController, Task.Name);
    Entry := Default(TTyTaskHistoryEntry);
    Found := FController.LastTaskResultFor(Task.Name, Entry);
    Result := Result + '|' + Task.Name + '/' + TaskOriginName(Task.Origin) +
      '/' + Task.Group;
    if Assigned(Run) then
      Result := Result + ':' + BoolToStr(Run.Running, True) + ':' +
        BoolToStr(Run.ExitObserved, True) + ':' + IntToStr(Run.ExitCode) +
        ':' + IntToStr(Ord(Run.Readiness))
    else
      Result := Result + ':-';
    Result := Result + ':' + BoolToStr(FController.IsTaskTrusted(Task), True) +
      ':' + BoolToStr(Found, True) + ':' + IntToStr(Entry.ExitCode) + ':' +
      IntToStr(Ord(Entry.Outcome));
  end;
end;

function TMainForm.CurrentSourceSnapshot: TTyRepositorySnapshot;
begin
  if Assigned(FSourceSnapshot) then
    Result := FSourceSnapshot
  else if Assigned(FSourceRefresh) then
    Result := FSourceRefresh.Snapshot
  else
    Result := nil;
end;

procedure TMainForm.RequestSourceRefresh;
begin
  if Assigned(FSourceRefresh) then
    FSourceRefresh.Request;
end;

procedure TMainForm.HandleSourceControlOpen(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Path: string;
  Staged: Boolean;
  Snapshot: TTyRepositorySnapshot;
begin
  Snapshot := CurrentSourceSnapshot;
  if not Assigned(Snapshot) or
    not FSourceControlFrame.TryPathAt(Node, Path, Staged) then
    Exit;
  if FSourceControlFrame.IsConflictAt(Node) then
  begin
    OpenMergeTab(Path);
    Exit;
  end;
  Path := IncludeTrailingPathDelimiter(Snapshot.Root) +
    StringReplace(Path, '/', PathDelim, [rfReplaceAll]);
  if FileExists(Path) then
    OpenDocument(Path);
end;

procedure TMainForm.HandleSourceControlOpenMerge(Sender: TObject);
var
  Path: string;
  Staged: Boolean;
begin
  if FSourceControlFrame.TrySelected(Path, Staged) and
    FSourceControlFrame.IsSelectedConflict then
    OpenMergeTab(Path);
end;

procedure TMainForm.HandleSourceControlStage(Sender: TObject);
var
  Path, ErrorText: string;
  Staged: Boolean;
begin
  if not FSourceControlFrame.TrySelected(Path, Staged) or Staged then
    Exit;
  if FController.StagePath(CurrentSourceSnapshot, UTF8String(Path),
    ErrorText) then
    RequestSourceRefresh;
end;

procedure TMainForm.HandleSourceControlUnstage(Sender: TObject);
var
  Path, ErrorText: string;
  Staged: Boolean;
begin
  if not FSourceControlFrame.TrySelected(Path, Staged) or not Staged then
    Exit;
  if FController.UnstagePath(CurrentSourceSnapshot, UTF8String(Path),
    ErrorText) then
    RequestSourceRefresh;
end;

procedure TMainForm.HandleSourceControlCommit(Sender: TObject);
var
  ErrorText: string;
begin
  if Trim(FSourceControlFrame.MessageMemo.Text) = '' then
    Exit;
  if FController.CommitStaged(CurrentSourceSnapshot,
    UnicodeString(FSourceControlFrame.MessageMemo.Text), ErrorText) then
  begin
    FSourceControlFrame.MessageMemo.Clear;
    RequestSourceRefresh;
  end;
end;

procedure TMainForm.RefreshSourceControl;
var
  Key: string;
  Snapshot: TTyRepositorySnapshot;
begin
  if not Assigned(FSourceControlView) then
    Exit;
  if not Assigned(FSourceSnapshot) then
    UpdateSourceRefresh;
  Snapshot := CurrentSourceSnapshot;
  Key := SourceRevisionKey(Snapshot);
  if Key = FSourceKey then
    Exit;
  FSourceKey := Key;
  FSourceControlView.Render(Snapshot);
end;

function TMainForm.MergeSessionForTab(
  const ATab: TTyEditorTab): TTyMergeSession;
var
  Index: Integer;
begin
  for Index := 0 to FController.MergeSessionCount - 1 do
    if SameFileName(FController.MergeSessions[Index].FullPath, ATab.Path) then
      Exit(FController.MergeSessions[Index]);
  Result := nil;
end;

function TMainForm.MergeSessionIndexOf(ASession: TTyMergeSession): Integer;
var
  Index: Integer;
begin
  for Index := 0 to FController.MergeSessionCount - 1 do
    if FController.MergeSessions[Index] = ASession then
      Exit(Index);
  Result := -1;
end;

procedure TMainForm.EndMergeTab(AIndex: Integer);
var
  Session: TTyMergeSession;
begin
  Session := MergeSessionForTab(FEditorTabs[AIndex]);
  if Assigned(Session) then
  begin
    if FMergeFrame.Session = Session then
      FMergeFrame.Unbind;
    FController.CloseMergeSession(MergeSessionIndexOf(Session));
  end;
  FEditorTabs.Close(AIndex);
end;

procedure TMainForm.OpenMergeTab(const ARelativePath: string);
var
  Full: string;
  Index, SessionIndex: Integer;
  ErrorText: string;
  Snapshot: TTyRepositorySnapshot;
begin
  Snapshot := CurrentSourceSnapshot;
  if not Assigned(Snapshot) then
    Exit;
  Full := IncludeTrailingPathDelimiter(Snapshot.Root) +
    StringReplace(ARelativePath, '/', PathDelim, [rfReplaceAll]);
  Index := FEditorTabs.IndexOfMerge(Full);
  if Index < 0 then
  begin
    if not FController.OpenMerge(Snapshot, UTF8String(ARelativePath),
      SessionIndex, ErrorText) then
      Exit;
    Index := FEditorTabs.OpenMerge(Full);
  end;
  ActivateTab(Index);
end;

procedure TMainForm.HandleMergeAccept(Sender: TObject);
var
  Session: TTyMergeSession;
begin
  Session := FMergeFrame.Session;
  if not Assigned(Session) then
    Exit;
  if TryAcceptMerge(Session) then
  begin
    FMergeFrame.Accepted;
    FMergeClosePath := Session.FullPath;
  end;
end;

function TMainForm.TryAcceptMerge(ASession: TTyMergeSession): Boolean;
var
  ErrorText: string;
begin
  if FMergeFrame.Session = ASession then
    FMergeFrame.Refresh;
  Result := ASession.ResolveAndStage(ErrorText);
  if Result then
    RequestSourceRefresh
  else
    FDialogs.ReportMessage(ErrorText);
end;

procedure TMainForm.CloseAcceptedMergeTab;
var
  Index: Integer;
begin
  if FMergeClosePath = '' then
    Exit;
  Index := FEditorTabs.IndexOfMerge(FMergeClosePath);
  FMergeClosePath := '';
  if Index < 0 then
    Exit;
  EndMergeTab(Index);
  RefreshDocumentStrip;
  RefreshCommandState;
end;

procedure TMainForm.RefreshMerge;
begin
  CloseAcceptedMergeTab;
  if (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkMerge) then
    FMergeFrame.Refresh;
end;

procedure TMainForm.RefreshExplorer;
var
  I: Integer;
  Listed: TTyApiNodes;
begin
  if not Assigned(FExplorerView) or not FExplorerFrame.Visible then
    Exit;
  if FController.ExplorerRevision = FExplorerRevision then
    Exit;
  FExplorerRevision := FController.ExplorerRevision;
  SetLength(Listed, FController.ExplorerNodeCount);
  for I := 0 to FController.ExplorerNodeCount - 1 do
    Listed[I] := FController.ExplorerNodeAt(I);
  FExplorerView.RenderNodes(Listed);
end;

procedure TMainForm.PushTerminalOutput(const AData: RawByteString);
begin
  if AData = '' then
    Exit;
  if not Assigned(FTerminalControl) then
    Exit;
  (FTerminalControl as tyControls.Terminal.TTyTerminalView).WriteSync(AData);
end;

procedure TMainForm.RefreshTerminal;
var
  EntryOpen: Boolean;
  ExitCode: Integer;
  Transcript: UTF8String;
begin
  if not Assigned(FTerminalControl) then
    Exit;
  EntryOpen := Assigned(FTerminalSession) and FTerminalSession.IsOpen;
  if Assigned(FTerminalTabs) then
    FTerminalTabs.PollAll;
  RefreshTerminalTabStrip;
  if not Assigned(FTerminalSession) then
  begin
    if FTerminalTranscript <> '' then
    begin
      (FTerminalControl as tyControls.Terminal.TTyTerminalView).Reset;
      FTerminalTranscript := '';
      FTerminalWasOpen := False;
    end;
    Exit;
  end;
  Transcript := FTerminalSession.Transcript;
  if (Transcript <> FTerminalTranscript) or
    (FTerminalSession.IsOpen <> FTerminalWasOpen) or
    (EntryOpen and not FTerminalSession.IsOpen) then
  begin
    if Copy(Transcript, 1, Length(FTerminalTranscript)) = FTerminalTranscript then
      PushTerminalOutput(RawByteString(Copy(Transcript,
        Length(FTerminalTranscript) + 1, MaxInt)))
    else
    begin
      (FTerminalControl as tyControls.Terminal.TTyTerminalView).Reset;
      PushTerminalOutput(RawByteString(Transcript));
    end;
    if (FTerminalWasOpen or EntryOpen) and not FTerminalSession.IsOpen then
    begin
      if FTerminalSession.TryGetExitCode(ExitCode) then
        PushTerminalOutput(RawByteString(#13#10 + 'Terminal (' +
          FTerminalSession.SessionLabel + ') closed (exit ' +
          IntToStr(ExitCode) + ').' + #13#10))
      else
        PushTerminalOutput(RawByteString(#13#10 + 'Terminal (' +
          FTerminalSession.SessionLabel + ') closed.' + #13#10));
    end;
    FTerminalTranscript := Transcript;
    FTerminalWasOpen := FTerminalSession.IsOpen;
  end;
end;

procedure TMainForm.HandleOutputChannelChange(Sender: TObject);
begin
  if FSyncingOutputChannel or not Assigned(FOutputChannels) then
    Exit;
  if FOutputChannelCombo.ItemIndex < 0 then
    Exit;
  FOutputChannels.Show(TTyOutputChannel(FOutputChannelCombo.ItemIndex));
end;

procedure TMainForm.HandleOutputShownChange(Sender: TObject);
begin
  if not Assigned(FOutputChannelCombo) then
    Exit;
  FSyncingOutputChannel := True;
  try
    FOutputChannelCombo.ItemIndex := Ord(FOutputChannels.Shown);
  finally
    FSyncingOutputChannel := False;
  end;
end;

procedure TMainForm.NoteWorkbenchOutput(const ALine: string);
begin
  if Assigned(FOutputChannels) then
    FOutputChannels.View(tocWorkbench).AppendLine(ALine);
end;

procedure TMainForm.ShowLanguageReason(const AReason: string);
begin
  FOutputChannels.Show(tocLanguage);
  FOutputChannels.View(tocLanguage).AppendLine(AReason);
end;

procedure TMainForm.HandleOutputActivate(Sender: TObject);
begin
  if FController.NavigateDiagnostic(FOutputMemo.CaretLine) and
    FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.HandleProblemsNodeActivate(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  ActivateProblemsRow(FProblemsFrame.RowAt(Node));
end;

procedure TMainForm.HandleProblemsExpand(ANode: TTyTreeNodeId;
  AExpanded: Boolean);
var
  GroupFile: string;
begin
  GroupFile := FProblemsFrame.View.GroupFileForNode(ANode);
  if (GroupFile = '') or not Assigned(FProblems) then
    Exit;
  if FProblems.IsGroupCollapsed(GroupFile) = AExpanded then
    FProblems.ToggleGroupCollapsed(GroupFile);
  FProblemsSignature := '';
end;

procedure TMainForm.ActivateProblemsRow(ARow: Integer);
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Row: Integer;
  Units: TStringList;
begin
  if not Assigned(FProblems) or (ARow < 0) then
    Exit;
  Row := ARow;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoLineInLifecycle(Row, FProblemsFilter,
          Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, IsHeader, Diagnostic, OutputRow) then
          Exit;
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoLineInLifecycle(Row, FProblemsFilter,
      nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
      BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      BuildLifetime, IsHeader, Diagnostic, OutputRow) then
      Exit;
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoLineInProducer(Row, FProblemsFilter,
          Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          IsHeader, Diagnostic, OutputRow) then
          Exit;
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoLineInProducer(Row, FProblemsFilter,
      nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
      BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      IsHeader, Diagnostic, OutputRow) then
      Exit;
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoLineInFullContext(Row, FProblemsFilter,
          Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, IsHeader,
          Diagnostic, OutputRow) then
          Exit;
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoLineInFullContext(Row, FProblemsFilter,
      nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
      BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, IsHeader, Diagnostic,
      OutputRow) then
      Exit;
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      if not FProblems.TryMemoLineInProject(Row, FProblemsFilter, Units,
        IsHeader, Diagnostic, OutputRow) then
        Exit;
    finally
      Units.Free;
    end;
  end
  else if not FProblems.TryMemoLine(Row, FProblemsFilter, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
  begin
    if ProblemsLifecycleActive then
    begin
      CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName);
      if ProblemsScopeActive then
      begin
        Units := TStringList.Create;
        try
          CollectProblemsProjectUnits(Units);
          FProblems.ToggleMemoHeaderInLifecycle(Row, FProblemsFilter,
            Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
            BuildTargetOs, BuildWidgetSet, BuildSubTarget,
            BuildToolchainFingerprint, BuildProfileName, BuildProducer,
            BuildLifetime);
        finally
          Units.Free;
        end;
      end
      else
        FProblems.ToggleMemoHeaderInLifecycle(Row, FProblemsFilter,
          nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime);
    end
    else if ProblemsProducerActive then
    begin
      CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName);
      if ProblemsScopeActive then
      begin
        Units := TStringList.Create;
        try
          CollectProblemsProjectUnits(Units);
          FProblems.ToggleMemoHeaderInProducer(Row, FProblemsFilter,
            Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
            BuildTargetOs, BuildWidgetSet, BuildSubTarget,
            BuildToolchainFingerprint, BuildProfileName, BuildProducer);
        finally
          Units.Free;
        end;
      end
      else
        FProblems.ToggleMemoHeaderInProducer(Row, FProblemsFilter,
          nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer);
    end
    else if ProblemsBuildContextActive then
    begin
      CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName);
      if ProblemsScopeActive then
      begin
        Units := TStringList.Create;
        try
          CollectProblemsProjectUnits(Units);
          FProblems.ToggleMemoHeaderInFullContext(Row, FProblemsFilter,
            Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
            BuildTargetOs, BuildWidgetSet, BuildSubTarget,
            BuildToolchainFingerprint, BuildProfileName);
        finally
          Units.Free;
        end;
      end
      else
        FProblems.ToggleMemoHeaderInFullContext(Row, FProblemsFilter,
          nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName);
    end
    else if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        FProblems.ToggleMemoHeaderInProject(Row, FProblemsFilter, Units);
      finally
        Units.Free;
      end;
    end
    else
      FProblems.ToggleMemoHeader(Row, FProblemsFilter);
    FProblemsSignature := '';
    Exit;
  end;
  if FController.NavigateDiagnosticRecord(Diagnostic) and
    FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

function TMainForm.ProblemsScopeActive: Boolean;
begin
  Result := FProblemsProjectOnly and Assigned(FController) and
    Assigned(FController.Project);
end;

function TMainForm.ProblemsBuildContextActive: Boolean;
begin
  Result := FProblemsBuildContextOnly;
end;

function TMainForm.ProblemsProducerActive: Boolean;
begin
  Result := FProblemsProducerOnly;
end;

function TMainForm.ProblemsLifecycleActive: Boolean;
begin
  Result := FProblemsLifecycleOnly;
end;

procedure TMainForm.CollectProblemsBuildContext(out AProjectPath,
  AConfigurationName: string);
begin
  AProjectPath := '';
  AConfigurationName := '';
  if not Assigned(FController) then
    Exit;
  AProjectPath := FController.ActiveBuildContext.ProjectPath;
  AConfigurationName := FController.ActiveBuildContext.ConfigurationName;
end;

procedure TMainForm.CollectProblemsFullContext(out AProjectPath,
  AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string);
var
  Current: TTyBuildContext;
begin
  AProjectPath := '';
  AConfigurationName := '';
  ATargetCpu := '';
  ATargetOs := '';
  AWidgetSet := '';
  ASubTarget := '';
  AToolchainFingerprint := '';
  AProfileName := '';
  if not Assigned(FController) then
    Exit;
  Current := FController.ActiveBuildContext;
  AProjectPath := Current.ProjectPath;
  AConfigurationName := Current.ConfigurationName;
  ATargetCpu := Current.Target.TargetCpu;
  ATargetOs := Current.Target.TargetOs;
  AWidgetSet := Current.Target.WidgetSet;
  ASubTarget := Current.Target.SubTarget;
  AToolchainFingerprint := Current.ToolchainFingerprint;
  AProfileName := Current.ProfileName;
end;

procedure TMainForm.CollectProblemsProjectUnits(AList: TStrings);
var
  Index: Integer;
  Project: TTyProject;
begin
  AList.Clear;
  if not Assigned(FController) then
    Exit;
  Project := FController.BuildContextProject;
  if not Assigned(Project) then
    Exit;
  for Index := 0 to Project.UnitCount - 1 do
    AList.Add(Project.Units[Index].Path);
end;

function TMainForm.ProblemsFilterNow: TTyProblemsFilter;
begin
  Result := Default(TTyProblemsFilter);
  Result.Severities := FProblemsFilter;
  Result.ProjectOnly := ProblemsScopeActive;
  Result.BuildContextOnly := FProblemsBuildContextOnly;
  Result.ProducerOnly := FProblemsProducerOnly;
  Result.LifecycleOnly := FProblemsLifecycleOnly;
  Result.ProducerName := FProblemsProducerName;
  Result.LifecycleName := FProblemsLifecycleName;
  if Assigned(FProblemsFrame) then
    Result.Text := FProblemsFrame.FilterEdit.Text;
end;

procedure TMainForm.HandleProblemsFilterChange(Sender: TObject);
var
  Chosen: TTyProblemsFilter;
begin
  if not Assigned(FProblemsFrame) then
    Exit;
  Chosen := FProblemsFrame.Filter;
  FProblemsFilter := Chosen.Severities;
  FProblemsProjectOnly := Chosen.ProjectOnly;
  FProblemsBuildContextOnly := Chosen.BuildContextOnly;
  FProblemsProducerOnly := Chosen.ProducerOnly;
  FProblemsProducerName := Chosen.ProducerName;
  FProblemsLifecycleOnly := Chosen.LifecycleOnly;
  FProblemsLifecycleName := Chosen.LifecycleName;
  RefreshProblems;
  RefreshCommandState;
end;

function SeverityKey(const ASeverities: TCompilerDiagnosticSeverities): string;
var
  Severity: TCompilerDiagnosticSeverity;
begin
  Result := '';
  for Severity := Low(TCompilerDiagnosticSeverity) to
    High(TCompilerDiagnosticSeverity) do
    if Severity in ASeverities then
      Result := Result + IntToStr(Ord(Severity));
end;

procedure TMainForm.RefreshProblems;
var
  Context: TTyProblemsContext;
  Filter: TTyProblemsFilter;
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Cleared: Boolean;
  Diagnostic: TCompilerDiagnostic;
  Index: Integer;
  Signature: string;
  StagingOperation: string;
  Units: TStringList;
begin
  if not Assigned(FOutputView) or not Assigned(FProblems) or
    not Assigned(FProblemsFrame) then
    Exit;
  Cleared := FOutputView.RowCount < FProblemsBuiltRows;
  if Cleared then
    FProblemsBuiltRows := FOutputView.RowCount;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  StagingOperation := '';
  if (FOpenOperationKind = aosBuilding) and (FOpenOperationId <> '') then
    StagingOperation := FOpenOperationId;
  for Index := FProblemsBuiltRows to FOutputView.RowCount - 1 do
  begin
    if FOutputView.TryDiagnosticAt(Index, Diagnostic) then
      if StagingOperation <> '' then
        FProblems.Add(Diagnostic, Index, BuildProducer, BuildLifetime,
          BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, StagingOperation)
      else
        FProblems.Add(Diagnostic, Index, BuildProducer, BuildLifetime,
          BuildProjectPath, BuildConfiguration, BuildTargetCpu,
          BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName);
  end;
  FProblemsBuiltRows := FOutputView.RowCount;
  Units := TStringList.Create;
  try
    CollectProblemsProjectUnits(Units);
    Context := Default(TTyProblemsContext);
    Context.ProjectUnits := Units;
    Context.ProjectPath := BuildProjectPath;
    Context.ConfigurationName := BuildConfiguration;
    Context.TargetCpu := BuildTargetCpu;
    Context.TargetOs := BuildTargetOs;
    Context.WidgetSet := BuildWidgetSet;
    Context.SubTarget := BuildSubTarget;
    Context.ToolchainFingerprint := BuildToolchainFingerprint;
    Context.ProfileName := BuildProfileName;
    Filter := ProblemsFilterNow;
    Signature := IntToStr(FProblems.Revision) + '|' +
      SeverityKey(Filter.Severities) + '|' +
      BoolToStr(Filter.ProjectOnly, True) +
      BoolToStr(Filter.BuildContextOnly, True) +
      BoolToStr(Filter.ProducerOnly, True) +
      BoolToStr(Filter.LifecycleOnly, True) + '|' + Filter.Text + '|' +
      BuildProjectPath + '|' + BuildConfiguration + '|' + BuildTargetCpu +
      '|' + BuildTargetOs + '|' + BuildWidgetSet + '|' + BuildSubTarget +
      '|' + BuildToolchainFingerprint + '|' + BuildProfileName + '|' +
      Units.Text;
    if (not Cleared) and (FProblemsSignature = Signature) then
      Exit;
    if (not Cleared) and not ProblemsRenderDue(
      FController.OperationState = aosBuilding, FProblemsRenderedAt,
      GetTickCount64) then
      Exit;
    FProblemsSignature := Signature;
    FProblemsRenderedAt := GetTickCount64;
    FProblemsFrame.View.Render(FProblems, Filter, Context);
  finally
    Units.Free;
  end;
end;

function TMainForm.OutputTextForTest: string;
begin
  Result := FOutputMemo.Lines.Text;
end;

procedure TMainForm.StageOutputLineForTest(const ALine: string);
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  FOutputView.AppendLine(ALine);
  RefreshProblems;
end;

procedure TMainForm.StageOutputLineWithProducerForTest(const ALine,
  AProducer: string);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Row: Integer;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  Row := FOutputView.RowCount;
  FOutputView.AppendLine(ALine);
  if not FOutputView.TryDiagnosticAt(Row, Diagnostic) then
  begin
    RefreshProblems;
    Exit;
  end;
  Diagnostic.Producer := AProducer;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, Row, AProducer, 'Build', BuildProjectPath,
    BuildConfiguration, BuildTargetCpu, BuildTargetOs, BuildWidgetSet,
    BuildSubTarget, BuildToolchainFingerprint, BuildProfileName);
  FProblemsBuiltRows := FOutputView.RowCount;
  RefreshProblems;
end;

procedure TMainForm.StageOutputLineWithLifecycleForTest(const ALine,
  ALifetime: string);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Row: Integer;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  Row := FOutputView.RowCount;
  FOutputView.AppendLine(ALine);
  if not FOutputView.TryDiagnosticAt(Row, Diagnostic) then
  begin
    RefreshProblems;
    Exit;
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, Row, Diagnostic.Producer, ALifetime,
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName);
  FProblemsBuiltRows := FOutputView.RowCount;
  RefreshProblems;
end;

procedure TMainForm.StageOutputLineWithOperationForTest(const ALine,
  AOperationId: string);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Row: Integer;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  Row := FOutputView.RowCount;
  FOutputView.AppendLine(ALine);
  if not FOutputView.TryDiagnosticAt(Row, Diagnostic) then
  begin
    RefreshProblems;
    Exit;
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, Row, Diagnostic.Producer, 'Build',
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName, AOperationId);
  FProblemsBuiltRows := FOutputView.RowCount;
  RefreshProblems;
end;

procedure TMainForm.StageOutputLineWithRelatedForTest(const ALine: string;
  const ARelated: array of TTyRelatedLocation);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Row: Integer;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  Row := FOutputView.RowCount;
  FOutputView.AppendLine(ALine);
  if not FOutputView.TryDiagnosticAt(Row, Diagnostic) then
  begin
    RefreshProblems;
    Exit;
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, Row, Diagnostic.Producer, 'Build',
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName, '', ARelated);
  FProblemsBuiltRows := FOutputView.RowCount;
  RefreshProblems;
end;

procedure TMainForm.StageOutputLineWithTagsForTest(const ALine: string;
  const ATags: array of string);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Row: Integer;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  Row := FOutputView.RowCount;
  FOutputView.AppendLine(ALine);
  if not FOutputView.TryDiagnosticAt(Row, Diagnostic) then
  begin
    RefreshProblems;
    Exit;
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, Row, Diagnostic.Producer, 'Build',
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName, '', [], ATags);
  FProblemsBuiltRows := FOutputView.RowCount;
  RefreshProblems;
end;

procedure TMainForm.StageOutputLineWithFixesForTest(const ALine: string;
  const AFixes: array of string);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Row: Integer;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  Row := FOutputView.RowCount;
  FOutputView.AppendLine(ALine);
  if not FOutputView.TryDiagnosticAt(Row, Diagnostic) then
  begin
    RefreshProblems;
    Exit;
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, Row, Diagnostic.Producer, 'Build',
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName, '', [], [], AFixes);
  FProblemsBuiltRows := FOutputView.RowCount;
  RefreshProblems;
end;

procedure TMainForm.StageOutputLineWithLiveSessionForTest(const ALine,
  ALiveSession: string);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Row: Integer;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  Row := FOutputView.RowCount;
  FOutputView.AppendLine(ALine);
  if not FOutputView.TryDiagnosticAt(Row, Diagnostic) then
  begin
    RefreshProblems;
    Exit;
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, Row, Diagnostic.Producer, 'Build',
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName, '', [], [], [], ALiveSession);
  FProblemsBuiltRows := FOutputView.RowCount;
  RefreshProblems;
end;

procedure TMainForm.StageGenericLineForTest(const APattern, ALine: string);
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
  Matcher: TGenericProblemMatcher;
begin
  if not Assigned(FProblems) then
    Exit;
  Matcher := TGenericProblemMatcher.Create(APattern);
  try
    if not Matcher.TryMatch(ALine, Diagnostic) then
    begin
      RefreshProblems;
      Exit;
    end;
  finally
    Matcher.Free;
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, 0, Diagnostic.Producer, 'Build',
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName);
  RefreshProblems;
end;

procedure TMainForm.DrainMultilineCompletedForTest;
var
  BuildConfiguration: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Diagnostic: TCompilerDiagnostic;
begin
  if not Assigned(FMultilineAccumulator) then
    Exit;
  if not FMultilineAccumulator.TryTakeCompleted(Diagnostic) then
    Exit;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblems.Add(Diagnostic, 0, Diagnostic.Producer, 'Build',
    BuildProjectPath, BuildConfiguration, BuildTargetCpu, BuildTargetOs,
    BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
    BuildProfileName);
  RefreshProblems;
end;

procedure TMainForm.StageMultilineLineForTest(const AStartPattern,
  ALine: string; AMaxLines: Integer);
begin
  if not Assigned(FProblems) then
    Exit;
  if not Assigned(FMultilineAccumulator) or
    (FMultilinePattern <> AStartPattern) or
    (FMultilineBound <> AMaxLines) then
  begin
    FMultilineAccumulator.Free;
    FMultilineAccumulator := nil;
    FMultilinePattern := AStartPattern;
    FMultilineBound := AMaxLines;
    FMultilineAccumulator := TBoundedMultilineMatcher.Create(
      AStartPattern, AMaxLines);
  end;
  if not FMultilineAccumulator.FeedLine(ALine) then
    RefreshProblems;
  DrainMultilineCompletedForTest;
end;

function TMainForm.FlushMultilineForTest: Boolean;
begin
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  if not Assigned(FMultilineAccumulator) then
    Exit;
  Result := FMultilineAccumulator.Flush;
  DrainMultilineCompletedForTest;
end;

function TMainForm.ProblemsGroupingsForTest: Integer;
begin
  Result := FProblems.Groupings;
end;

procedure TMainForm.ActivateProblemsRowForTest(ARow: Integer);
begin
  FProblemsFrame.Surface.SelectNode(FProblemsFrame.View.NodeForRow(ARow));
  ActivateProblemsRow(FProblemsFrame.View.RowForNode(
    FProblemsFrame.Surface.SelectedNode));
  RefreshProblems;
end;

function TMainForm.ProblemsBatchIdentityForTest(ARow: Integer): Integer;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  Result := 0;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoBatchIdentityInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, Result) then
          Result := 0;
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoBatchIdentityInLifecycle(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      BuildLifetime, Result) then
      Result := 0;
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoBatchIdentityInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          Result) then
          Result := 0;
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoBatchIdentityInProducer(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      Result) then
      Result := 0;
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoBatchIdentityInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, Result) then
          Result := 0;
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoBatchIdentityInFullContext(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, Result) then
      Result := 0;
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      if not FProblems.TryMemoBatchIdentityInProject(ARow, FProblemsFilter,
        Units, Result) then
        Result := 0;
    finally
      Units.Free;
    end;
  end
  else if not FProblems.TryMemoBatchIdentity(ARow, FProblemsFilter,
    Result) then
    Result := 0;
end;

function TMainForm.ProblemsStableIdentityForTest(ARow: Integer): string;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  Result := '';
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoStableIdentityInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoStableIdentityInLifecycle(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      BuildLifetime, Result) then
      Result := '';
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoStableIdentityInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoStableIdentityInProducer(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      Result) then
      Result := '';
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoStableIdentityInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoStableIdentityInFullContext(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, Result) then
      Result := '';
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      if not FProblems.TryMemoStableIdentityInProject(ARow, FProblemsFilter,
        Units, Result) then
        Result := '';
    finally
      Units.Free;
    end;
  end
  else if not FProblems.TryMemoStableIdentity(ARow, FProblemsFilter,
    Result) then
    Result := '';
end;

function TMainForm.ProblemsCodeForTest(ARow: Integer): string;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  Result := '';
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoCodeInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoCodeInLifecycle(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      BuildLifetime, Result) then
      Result := '';
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoCodeInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoCodeInProducer(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      Result) then
      Result := '';
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoCodeInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoCodeInFullContext(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, Result) then
      Result := '';
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      if not FProblems.TryMemoCodeInProject(ARow, FProblemsFilter,
        Units, Result) then
        Result := '';
    finally
      Units.Free;
    end;
  end
  else if not FProblems.TryMemoCode(ARow, FProblemsFilter,
    Result) then
    Result := '';
end;

function TMainForm.ProblemsOperationForTest(ARow: Integer): string;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  Result := '';
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoOperationInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoOperationInLifecycle(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      BuildLifetime, Result) then
      Result := '';
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoOperationInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoOperationInProducer(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, BuildProducer,
      Result) then
      Result := '';
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        if not FProblems.TryMemoOperationInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, Result) then
          Result := '';
      finally
        Units.Free;
      end;
    end
    else if not FProblems.TryMemoOperationInFullContext(ARow,
      FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName, Result) then
      Result := '';
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      if not FProblems.TryMemoOperationInProject(ARow, FProblemsFilter,
        Units, Result) then
        Result := '';
    finally
      Units.Free;
    end;
  end
  else if not FProblems.TryMemoOperation(ARow, FProblemsFilter,
    Result) then
    Result := '';
end;

function TMainForm.TryProblemsLiveSessionScoped(ARow: Integer;
  out ALiveSession: string): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  ALiveSession := '';
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoLiveSessionInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, ALiveSession);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoLiveSessionInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, ALiveSession);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoLiveSessionInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          ALiveSession);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoLiveSessionInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        ALiveSession);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoLiveSessionInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, ALiveSession);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoLiveSessionInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, ALiveSession);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoLiveSessionInProject(ARow, FProblemsFilter,
        Units, ALiveSession);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoLiveSession(ARow, FProblemsFilter,
      ALiveSession);
end;

function TMainForm.ProblemsLiveSessionForTest(ARow: Integer): string;
var
  Value: string;
begin
  Result := '';
  if TryProblemsLiveSessionScoped(ARow, Value) then
    Result := Value;
end;

function TMainForm.TryProblemsRangeEndForTest(ARow: Integer;
  out AEndLine, AEndColumn: Integer): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  AEndLine := 0;
  AEndColumn := 0;
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRangeEndInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, AEndLine, AEndColumn);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRangeEndInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, AEndLine, AEndColumn);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRangeEndInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          AEndLine, AEndColumn);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRangeEndInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        AEndLine, AEndColumn);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRangeEndInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, AEndLine,
          AEndColumn);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRangeEndInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, AEndLine,
        AEndColumn);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoRangeEndInProject(ARow, FProblemsFilter,
        Units, AEndLine, AEndColumn);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoRangeEnd(ARow, FProblemsFilter,
      AEndLine, AEndColumn);
end;

function TMainForm.ProblemsEndLineForTest(ARow: Integer): Integer;
var
  EndColumn: Integer;
  EndLine: Integer;
begin
  Result := 0;
  if TryProblemsRangeEndForTest(ARow, EndLine, EndColumn) then
    Result := EndLine;
end;

function TMainForm.ProblemsEndColumnForTest(ARow: Integer): Integer;
var
  EndColumn: Integer;
  EndLine: Integer;
begin
  Result := 0;
  if TryProblemsRangeEndForTest(ARow, EndLine, EndColumn) then
    Result := EndColumn;
end;

function TMainForm.TryProblemsRelatedCountScoped(ARow: Integer;
  out ARelatedCount: Integer): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  ARelatedCount := 0;
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRelatedCountInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, ARelatedCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRelatedCountInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, ARelatedCount);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRelatedCountInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          ARelatedCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRelatedCountInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        ARelatedCount);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRelatedCountInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, ARelatedCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRelatedCountInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, ARelatedCount);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoRelatedCountInProject(ARow, FProblemsFilter,
        Units, ARelatedCount);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoRelatedCount(ARow, FProblemsFilter,
      ARelatedCount);
end;

function TMainForm.TryProblemsRelatedLocationScoped(ARow,
  ARelatedIndex: Integer; out ARelated: TTyRelatedLocation): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  ARelated.FileName := '';
  ARelated.Line := 0;
  ARelated.Column := 0;
  ARelated.EndLine := 0;
  ARelated.EndColumn := 0;
  ARelated.MessageText := '';
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRelatedLocationInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, ARelatedIndex, ARelated);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRelatedLocationInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, ARelatedIndex, ARelated);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRelatedLocationInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          ARelatedIndex, ARelated);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRelatedLocationInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        ARelatedIndex, ARelated);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoRelatedLocationInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, ARelatedIndex,
          ARelated);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoRelatedLocationInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, ARelatedIndex,
        ARelated);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoRelatedLocationInProject(ARow,
        FProblemsFilter, Units, ARelatedIndex, ARelated);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoRelatedLocation(ARow, FProblemsFilter,
      ARelatedIndex, ARelated);
end;

function TMainForm.ProblemsRelatedCountForTest(ARow: Integer): Integer;
var
  Count: Integer;
begin
  Result := 0;
  if TryProblemsRelatedCountScoped(ARow, Count) then
    Result := Count;
end;

function TMainForm.ProblemsRelatedLocationForTest(ARow,
  ARelatedIndex: Integer): TTyRelatedLocation;
begin
  Result.FileName := '';
  Result.Line := 0;
  Result.Column := 0;
  Result.EndLine := 0;
  Result.EndColumn := 0;
  Result.MessageText := '';
  TryProblemsRelatedLocationScoped(ARow, ARelatedIndex, Result);
end;

function TMainForm.TryProblemsTagCountScoped(ARow: Integer;
  out ATagCount: Integer): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  ATagCount := 0;
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoTagCountInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, ATagCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoTagCountInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, ATagCount);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoTagCountInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          ATagCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoTagCountInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        ATagCount);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoTagCountInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, ATagCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoTagCountInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, ATagCount);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoTagCountInProject(ARow, FProblemsFilter,
        Units, ATagCount);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoTagCount(ARow, FProblemsFilter,
      ATagCount);
end;

function TMainForm.TryProblemsHasTagScoped(ARow: Integer;
  const ATag: string; out AHasTag: Boolean): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  AHasTag := False;
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoHasTagInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, ATag, AHasTag);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoHasTagInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, ATag, AHasTag);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoHasTagInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          ATag, AHasTag);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoHasTagInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        ATag, AHasTag);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoHasTagInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, ATag, AHasTag);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoHasTagInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, ATag, AHasTag);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoHasTagInProject(ARow, FProblemsFilter,
        Units, ATag, AHasTag);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoHasTag(ARow, FProblemsFilter, ATag,
      AHasTag);
end;

function TMainForm.ProblemsTagCountForTest(ARow: Integer): Integer;
var
  Count: Integer;
begin
  Result := 0;
  if TryProblemsTagCountScoped(ARow, Count) then
    Result := Count;
end;

function TMainForm.ProblemsHasTagForTest(ARow: Integer;
  const ATag: string): Boolean;
var
  HasTag: Boolean;
begin
  Result := False;
  if TryProblemsHasTagScoped(ARow, ATag, HasTag) then
    Result := HasTag;
end;

function TMainForm.TryProblemsFixCountScoped(ARow: Integer;
  out AFixCount: Integer): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  AFixCount := 0;
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoFixCountInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, AFixCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoFixCountInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, AFixCount);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoFixCountInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          AFixCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoFixCountInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        AFixCount);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoFixCountInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, AFixCount);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoFixCountInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, AFixCount);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoFixCountInProject(ARow, FProblemsFilter,
        Units, AFixCount);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoFixCount(ARow, FProblemsFilter,
      AFixCount);
end;

function TMainForm.TryProblemsHasFixScoped(ARow: Integer;
  const AFix: string; out AHasFix: Boolean): Boolean;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  Units: TStringList;
begin
  AHasFix := False;
  Result := False;
  if not Assigned(FProblems) then
    Exit;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  if ProblemsLifecycleActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoHasFixInLifecycle(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          BuildLifetime, AFix, AHasFix);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoHasFixInLifecycle(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        BuildLifetime, AFix, AHasFix);
  end
  else if ProblemsProducerActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoHasFixInProducer(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, BuildProducer,
          AFix, AHasFix);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoHasFixInProducer(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, BuildProducer,
        AFix, AHasFix);
  end
  else if ProblemsBuildContextActive then
  begin
    CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
      BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
      BuildToolchainFingerprint, BuildProfileName);
    if ProblemsScopeActive then
    begin
      Units := TStringList.Create;
      try
        CollectProblemsProjectUnits(Units);
        Result := FProblems.TryMemoHasFixInFullContext(ARow,
          FProblemsFilter, Units, BuildProjectPath, BuildConfiguration,
          BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
          BuildToolchainFingerprint, BuildProfileName, AFix, AHasFix);
      finally
        Units.Free;
      end;
    end
    else
      Result := FProblems.TryMemoHasFixInFullContext(ARow,
        FProblemsFilter, nil, BuildProjectPath, BuildConfiguration,
        BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
        BuildToolchainFingerprint, BuildProfileName, AFix, AHasFix);
  end
  else if ProblemsScopeActive then
  begin
    Units := TStringList.Create;
    try
      CollectProblemsProjectUnits(Units);
      Result := FProblems.TryMemoHasFixInProject(ARow, FProblemsFilter,
        Units, AFix, AHasFix);
    finally
      Units.Free;
    end;
  end
  else
    Result := FProblems.TryMemoHasFix(ARow, FProblemsFilter, AFix,
      AHasFix);
end;

function TMainForm.ProblemsFixCountForTest(ARow: Integer): Integer;
var
  Count: Integer;
begin
  Result := 0;
  if TryProblemsFixCountScoped(ARow, Count) then
    Result := Count;
end;

function TMainForm.ProblemsHasFixForTest(ARow: Integer;
  const AFix: string): Boolean;
var
  HasFix: Boolean;
begin
  Result := False;
  if TryProblemsHasFixScoped(ARow, AFix, HasFix) then
    Result := HasFix;
end;

function TMainForm.TryProblemsQuickFixRow(ARow: Integer; const AFix: string;
  out AStableIdentity: string): Boolean;
var
  HasFix: Boolean;
begin
  Result := False;
  AStableIdentity := '';
  if not Assigned(FProblems) or not Assigned(FQuickFixes) then
    Exit;
  if not TryProblemsHasFixScoped(ARow, AFix, HasFix) then
    Exit;
  if not HasFix then
  begin
    AStableIdentity := '';
    Exit(False);
  end;
  AStableIdentity := ProblemsStableIdentityForTest(ARow);
  if AStableIdentity = '' then
    Exit(False);
  Result := True;
end;

procedure TMainForm.BindProblemsFixEditForTest(ARow: Integer;
  const AFix: string; const AEdit: TTyWorkspaceEdit);
var
  StableIdentity: string;
begin
  if not Assigned(FQuickFixes) then
    Exit;
  StableIdentity := ProblemsStableIdentityForTest(ARow);
  if StableIdentity = '' then
    Exit;
  FQuickFixes.BindFixEdit(StableIdentity, AFix, AEdit);
end;

function TMainForm.TryPreviewProblemsFixForTest(ARow: Integer;
  const AFix: string; out AEdit: TTyWorkspaceEdit): Boolean;
var
  StableIdentity: string;
begin
  Result := False;
  if not Assigned(FQuickFixes) then
    Exit;
  if not TryProblemsQuickFixRow(ARow, AFix, StableIdentity) then
    Exit;
  Result := FQuickFixes.TryPreviewFix(StableIdentity, AFix, AEdit);
end;

function TMainForm.ApplyProblemsFixForTest(ARow: Integer;
  const AFix: string; out AReason: string): Boolean;
var
  StableIdentity: string;
begin
  Result := False;
  AReason := '';
  if not Assigned(FQuickFixes) then
  begin
    AReason := 'The problem owns no quickfix registry';
    Exit(False);
  end;
  if not TryProblemsQuickFixRow(ARow, AFix, StableIdentity) then
  begin
    AReason := 'The problem offers no such fix: ' + AFix;
    Exit(False);
  end;
  if not Assigned(FController) then
  begin
    AReason := 'The problem offers no such fix: ' + AFix;
    Exit(False);
  end;
  Result := FQuickFixes.ApplyFix(StableIdentity, AFix,
    FController.Documents, AReason);
end;

function TMainForm.RetireProblemsOperationForTest(
  const AOperationId: string): Integer;
begin
  Result := 0;
  if not Assigned(FProblems) then
    Exit;
  Result := FProblems.RetireOperation(AOperationId);
  RefreshProblems;
end;

function TMainForm.RetireProblemsOwnerGenerationForTest(const ARoot: string;
  AGeneration: Integer): Integer;
begin
  Result := 0;
  if not Assigned(FProblems) then
    Exit;
  Result := FProblems.RetireOwnerGeneration(ARoot, AGeneration);
  RefreshProblems;
end;

procedure TMainForm.SetProblemsTargetMappingForTest(const ATargetPrefix,
  ALocalPrefix: string);
begin
  if not Assigned(FProblems) then
    Exit;
  FProblems.SetTargetMapping(ATargetPrefix, ALocalPrefix);
  RefreshProblems;
end;

procedure TMainForm.ClearProblemsTargetMappingForTest;
begin
  if not Assigned(FProblems) then
    Exit;
  FProblems.ClearTargetMapping;
  RefreshProblems;
end;

function TMainForm.RestageProblemsOperationForTest(
  const AOperationId: string; const ALines: array of string): Integer;
var
  BuildConfiguration: string;
  BuildLifetime: string;
  BuildProducer: string;
  BuildProfileName: string;
  BuildProjectPath: string;
  BuildSubTarget: string;
  BuildTargetCpu: string;
  BuildTargetOs: string;
  BuildToolchainFingerprint: string;
  BuildWidgetSet: string;
  LineIndex: Integer;
  OutputRows: array of Integer = nil;
begin
  Result := 0;
  if not Assigned(FOutputView) or not Assigned(FProblems) then
    Exit;
  if AOperationId = '' then
    Exit;
  FOutputView.DiagnosticsEnabled := True;
  SetLength(OutputRows, Length(ALines));
  for LineIndex := 0 to High(ALines) do
  begin
    OutputRows[LineIndex] := FOutputView.RowCount;
    FOutputView.AppendLine(ALines[LineIndex]);
  end;
  CollectProblemsFullContext(BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
  Result := FProblems.RestageOperation(AOperationId, ALines, OutputRows,
    BuildProducer, BuildLifetime, BuildProjectPath, BuildConfiguration,
    BuildTargetCpu, BuildTargetOs, BuildWidgetSet, BuildSubTarget,
    BuildToolchainFingerprint, BuildProfileName);
  FProblemsBuiltRows := FProblemsBuiltRows + Length(ALines);
  RefreshProblems;
end;

procedure TMainForm.ClearOutputForTest;
begin
  if not Assigned(FOutputView) then
    Exit;
  FOutputView.Clear;
  RefreshProblems;
end;

procedure TMainForm.SelectProblemsFilterForTest(AIndex: Integer);
begin
  FProblemsFrame.ChooseSeverities(AIndex);
end;

procedure TMainForm.SelectProblemsScopeForTest(AIndex: Integer);
begin
  FProblemsFrame.ChooseOption(FProblemsFrame.ProjectCheck, AIndex = 1);
end;

procedure TMainForm.SelectProblemsContextForTest(AIndex: Integer);
begin
  FProblemsFrame.ChooseOption(FProblemsFrame.ContextCheck, AIndex = 1);
end;

procedure TMainForm.SelectProblemsProducerForTest(AIndex: Integer);
begin
  FProblemsFrame.ChooseOption(FProblemsFrame.ProducerCheck, AIndex = 1);
end;

procedure TMainForm.SelectProblemsLifecycleForTest(AIndex: Integer);
begin
  FProblemsFrame.ChooseOption(FProblemsFrame.LifecycleCheck, AIndex = 1);
end;

function TMainForm.SplitRevisionKey: string;
begin
  if not Assigned(FController.Document) then
    Exit('none');
  Result := FController.Document.Path + '|' +
    IntToStr(QWord(FController.Document.Version)) + '|' +
    IntToStr(FController.ActiveViewCount);
end;

procedure TMainForm.BindSplitHost(ASurface: ITySplitHostSurface);
var
  SecondHost: TTySplitHost;
  ThirdHost: TTySplitHost;
begin
  if not Assigned(FController.Document) then
    Exit;
  if (FController.ActiveViewCount >= 2) and not Assigned(FSecondHost) then
  begin
    SecondHost := TTySplitHost.Create(FSecondEditor,
      FController.ActiveViewId(1));
    SecondHost.SetOnChange(@HandleSecondSplitChanged);
    FSecondHost := SecondHost;
  end;
  if (FController.ActiveViewCount >= 3) and not Assigned(FThirdHost) then
  begin
    ThirdHost := TTySplitHost.Create(FThirdEditor,
      FController.ActiveViewId(2));
    ThirdHost.SetOnChange(@HandleThirdSplitChanged);
    FThirdHost := ThirdHost;
  end;
end;

procedure TMainForm.ReleaseSplitHosts;
begin
  FSecondHost := nil;
  FThirdHost := nil;
end;

procedure TMainForm.HandleSecondSplitChanged(Sender: TObject);
begin
  if not Assigned(FController) then
    Exit;
  if not Assigned(FController.Document) then
    Exit;
  if FController.ActiveViewCount < 2 then
    Exit;
  FSplitKey := '';
  FController.CommitActiveViewEdit(FController.ActiveViewId(1),
    FSecondEditor.Text);
end;

procedure TMainForm.HandleThirdSplitChanged(Sender: TObject);
begin
  if not Assigned(FController) then
    Exit;
  if not Assigned(FController.Document) then
    Exit;
  if FController.ActiveViewCount < 3 then
    Exit;
  FSplitKey := '';
  FController.CommitActiveViewEdit(FController.ActiveViewId(2),
    FThirdEditor.Text);
end;

procedure TMainForm.ShowSplitEditor(AEditor: TATSynEdit; AShown: Boolean);
begin
  if AEditor.Visible <> AShown then
    AEditor.Visible := AShown;
end;

procedure TMainForm.RefreshSplitViews;
var
  FocusedBefore, SecondShown, ThirdShown: Boolean;
  Key: string;
  ViewCount: Integer;
  WantedText: UnicodeString;
begin
  if not Assigned(FSecondEditor) or not Assigned(FThirdEditor) then
    Exit;
  Key := SplitRevisionKey;
  if not Assigned(FController.Document) then
  begin
    ShowSplitEditor(FSecondEditor, False);
    ShowSplitEditor(FThirdEditor, False);
    ReleaseSplitHosts;
    FSplitKey := Key;
    Exit;
  end;
  ViewCount := FController.ActiveViewCount;
  SecondShown := (ViewCount >= 2) and ActiveTabShowsCode;
  ThirdShown := (ViewCount >= 3) and ActiveTabShowsCode;
  if (Key = FSplitKey) and (FSecondEditor.Visible = SecondShown) and
    (FThirdEditor.Visible = ThirdShown) then
    Exit;
  FocusedBefore := ((FSecondEditor.Visible <> SecondShown) or
    (FThirdEditor.Visible <> ThirdShown)) and (FCodeEditor.Focused or
    FSecondEditor.Focused or FThirdEditor.Focused);
  BindSplitHost(FSecondHost);
  WantedText := FController.Document.Text;
  if (ViewCount >= 2) and (FSecondEditor.Text <> WantedText) then
    FSecondHost.SetText(WantedText);
  if (ViewCount >= 3) and (FThirdEditor.Text <> WantedText) then
    FThirdHost.SetText(WantedText);
  ShowSplitEditor(FSecondEditor, SecondShown);
  ShowSplitEditor(FThirdEditor, ThirdShown);
  FSplitKey := Key;
  if FocusedBefore and not (FCodeEditor.Focused or FSecondEditor.Focused or
    FThirdEditor.Focused) and FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.HandlePollTimer(Sender: TObject);
begin
  Poll;
end;

function TMainForm.GetDesignerDesignRevision: Int64;
begin
  Result := 0;
  if Assigned(FDesignerSession) then
    Result := FDesignerSession.DesignRevision;
end;

function TMainForm.GetDesignerFrameGeneration: Int64;
begin
  Result := 0;
  if Assigned(FDesignerSession) then
    Result := FDesignerSession.FrameGeneration;
end;

function TMainForm.GetDesignerLastValidLfm: string;
begin
  Result := '';
  if Assigned(FDesignerSession) then
    Result := FDesignerSession.LastValidLfm;
end;

function TMainForm.DesignerHasDesign: Boolean;
begin
  Result := Assigned(FDesignerSession) and (FDesignerLfmPath <> '');
end;

function TMainForm.DesignerStateName: string;
begin
  if not Assigned(FDesignerSession) then
    Exit('None');
  Result := DesignerSessionStateName(FDesignerSession.State);
end;

function TMainForm.ResolvedDesignerHostPath: string;
begin
  if FDesignerHostPath <> '' then
    Exit(FDesignerHostPath);
  Result := ExtractFilePath(ParamStr(0)) + 'tyfpcode-designerhost.exe';
end;

procedure TMainForm.EnsureDesignerClient;
var
  Factory: ITyProcessFactory;
begin
  if FDesignerSessionId = '' then
    FDesignerSessionId := 'designer-' + IntToStr(GetTickCount64);
  if Assigned(FDesignerClient) then
    Exit;
  if Assigned(FDesignerProcesses) then
    Factory := FDesignerProcesses
  else
  begin
    Factory := TTyBackgroundStartFactory.Create(
      TProcessSessionFactory.Create);
    FDesignerProcesses := Factory;
  end;
  if FDesignerBaseProfileKey = '' then
    FDesignerBaseProfileKey := DesignerBaseProfileKey;
  FDesignerClient := TTyDesignerClient.Create(Factory,
    ResolvedDesignerHostPath, FDesignerSessionId,
    FDesignerBaseProfileKey);
  FDesignerClient.OnRequest := @HandleDesignerRequest;
  FDesignerClient.OnResponse := @HandleDesignerResponse;
end;

procedure TMainForm.EnsureDesignerObjects;
begin
  EnsureDesignerClient;
  if not Assigned(FDesignerSession) then
  begin
    FDesignerSession := TTyDesignerSession.Create(FDesignerSessionId);
    FDesignerSession.Provision;
  end;
  if not Assigned(FDesignerLfmStore) then
    FDesignerLfmStore := TTyDocumentStore.Create;
  if not Assigned(FDesignerTransaction) then
    FDesignerTransaction := TTyDesignerTransaction.Create(FDesignerLfmStore);
  if not Assigned(FDesignerHistory) then
    FDesignerHistory := TTyDesignerHistory.Create;
  if not Assigned(FDesignerSelection) then
    FDesignerSelection := TTyDesignerSelectionModel.Create;
  if not Assigned(FDesignerCatalog) then
    FDesignerCatalog := TTyDesignerCatalog.Create;
  if not Assigned(FDesignerInspector) then
  begin
    FDesignerInspector := TTyDesignerInspectorView.Create;
    FDesignerInspector.RenderEmpty;
  end;
  if not Assigned(FDesignerStructure) then
    FDesignerStructure := TTyDesignerStructure.Create;
  FDesignerHasEvents := False;
end;

procedure TMainForm.FreeDesigner;
begin
  FDesignerClient.Free;
  FDesignerClient := nil;
  FDesignerSession.Free;
  FDesignerSession := nil;
  FDesignerTransaction.Free;
  FDesignerTransaction := nil;
  FDesignerHistory.Free;
  FDesignerHistory := nil;
  FDesignerSelection.Free;
  FDesignerSelection := nil;
  FDesignerCatalog.Free;
  FDesignerCatalog := nil;
  FDesignerInspector.Free;
  FDesignerInspector := nil;
  FDesignerStructure.Free;
  FDesignerStructure := nil;
  FDesignerHasEvents := False;
  FDesignerLfmStore.Free;
  FDesignerLfmStore := nil;
  SetLength(FDesignerPending, 0);
  FDesignerProcesses := nil;
  FSafeActiveKey := '';
  FSafeMinimalKey := '';
  FSafeFailingClass := '';
  FSafeFailingPackage := '';
  FSafeLoadDetail := '';
  FSafeLogPath := '';
  FDesignerPasPath := '';
  FDesignerLfmPath := '';
  FDesignerFormName := '';
  FDesignerLfmVersion := 0;
  FDesignerOpenId := 0;
  FDesignerRestartsSeen := 0;
  FDesignerKey := '';
  if Assigned(FDesignHost) then
    FDesignHost.Visible := False;
end;

procedure TMainForm.InstallDesignerTestHost(
  const AFactory: ITyProcessFactory;
  const AHostPath, ASessionId, AProfileKey: string);
begin
  FreeDesigner;
  FDesignerProcesses := AFactory;
  FDesignerHostPath := AHostPath;
  FDesignerSessionId := ASessionId;
  FDesignerBaseProfileKey := AProfileKey;
end;

function TMainForm.DesignerOpenActiveDocument: Boolean;
var
  LfmBytes: RawByteString;
  LfmPath, LfmText, PasPath: string;
begin
  Result := False;
  if not Assigned(FController.Document) then
    Exit;
  PasPath := FController.Document.Path;
  if not SameText(ExtractFileExt(PasPath), '.pas') then
    Exit;
  LfmPath := ChangeFileExt(PasPath, '.lfm');
  if not FileExists(LfmPath) then
    Exit;
  EnsureDesignerObjects;
  if not SameFileName(FDesignerLfmPath, LfmPath) then
  begin
    FDesignerSession.Provision;
    FDesignCanvas.Clear;
  end;
  if (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkModule) and
    (FEditorTabs[FEditorTabs.Active].View <> mvDesign) then
  begin
    FEditorTabs.SetView(FEditorTabs.Active, mvDesign);
    RefreshDocumentStrip;
  end;
  FDesignerPasPath := PasPath;
  FDesignerLfmPath := LfmPath;
  FDesignerFormName := ChangeFileExt(ExtractFileName(PasPath), '');
  LfmBytes := ReadDesignerFileBytes(LfmPath);
  LfmText := string(LfmBytes);
  if Assigned(FDesignerLfmStore) then
  begin
    FDesignerLfmStore.Clear;
    FDesignerLfmStore.Open(LfmPath);
    if FDesignerLfmStore.Count > 0 then
      FDesignerLfmVersion := Int64(FDesignerLfmStore.Documents[0].Version);
  end;
  SetLength(FDesignerPending, 0);
  if Assigned(FDesignerHistory) then
  begin
    FDesignerHistory.Free;
    FDesignerHistory := TTyDesignerHistory.Create;
  end;
  if Assigned(FDesignerSelection) then
  begin
    FDesignerSelection.Free;
    FDesignerSelection := TTyDesignerSelectionModel.Create;
  end;
  if Assigned(FDesignerInspector) then
    FDesignerInspector.RenderEmpty;
  FDesignerLoadStarted := GetTickCount64;
  FDesignerSession.BeginLoad(FDesignerLfmVersion);
  if not FDesignerSession.ApplyLfm(LfmText, FDesignerLfmVersion) then
  begin
    FDesignerKey := '';
    RefreshDesigner;
    Exit;
  end;
  FDesignerRestartsSeen := FDesignerClient.Restarts;
  FDesignerOpenId := FDesignerClient.OpenForm(LfmPath, FDesignerLfmVersion);
  Result := FDesignerOpenId > 0;
end;

function TMainForm.DesignerRestart: Boolean;
begin
  Result := False;
  if not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  FDesignerSession.Restart;
  FDesignerSession.FinishRestart;
  FDesignerLoadStarted := GetTickCount64;
  FDesignerSession.BeginLoad(FDesignerLfmVersion);
  FDesignerRestartsSeen := FDesignerClient.Restarts;
  FDesignerOpenId := FDesignerClient.OpenForm(FDesignerLfmPath,
    FDesignerLfmVersion);
  Result := FDesignerOpenId > 0;
end;

function TMainForm.DesignerUsePreviousProfile: Boolean;
begin
  Result := False;
  if not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if FDesignerClient.PreviousProfileKey = '' then
    Exit;
  FDesignerSession.Restart;
  FDesignerSession.FinishRestart;
  FDesignerLoadStarted := GetTickCount64;
  FDesignerSession.BeginLoad(FDesignerLfmVersion);
  if not FDesignerClient.RollbackProfile then
    Exit;
  FDesignerRestartsSeen := FDesignerClient.Restarts;
  FDesignerOpenId := FDesignerClient.OpenForm(FDesignerLfmPath,
    FDesignerLfmVersion);
  Result := FDesignerOpenId > 0;
end;

function TMainForm.DesignerEnterSafeMode: Boolean;
begin
  Result := False;
  if not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  FDesignerSession.Restart;
  FDesignerSession.FinishRestart;
  FDesignerLoadStarted := GetTickCount64;
  FDesignerSession.BeginLoad(FDesignerLfmVersion);
  if FDesignerClient.ActiveProfileKey <> FDesignerBaseProfileKey then
    if not FDesignerClient.SwitchProfile(FDesignerBaseProfileKey) then
      Exit;
  FDesignerRestartsSeen := FDesignerClient.Restarts;
  FDesignerOpenId := FDesignerClient.OpenForm(FDesignerLfmPath,
    FDesignerLfmVersion);
  Result := FDesignerOpenId > 0;
end;

procedure TMainForm.HandleDesignerResponse(Sender: TObject;
  AVerb: TTyDesignerVerb; const AResponse: TTyDesignerResponse);
var
  Frame: TTyDesignFrame;
  Scene: TTyDesignScene;
  ActionText: string;
  EventList: TTyDesignerEventList;
  EventReason: string;
  MissingClass: string;
  Reason: string;
  Snapshot: TTyDesignerInspectorSnapshot;
  SnapshotReason: string;
begin
  if not Assigned(FDesignerSession) then
    Exit;
  case AVerb of
    dsvOpen:
      if AResponse.Outcome = dvoOk then
      begin
        FDesignerSession.ResolveMissing(FDesignerSession.LfmVersion);
        FDesignerSession.FinishLoad(AResponse.DesignRevision,
          AResponse.FrameGeneration, AResponse.Payload);
        FDesignerClient.RequestFrame;
        FDesignerClient.RequestScene;
      end
      else if AResponse.Outcome = dvoStale then
        FDesignerSession.Degrade(AResponse.Reason)
      else if Pos('missing component class', AResponse.Reason) > 0 then
      begin
        MissingClass := '';
        DesignerWorkbenchMissingClass(AResponse.Payload, MissingClass);
        if MissingClass = '' then
          MissingClass := DesignerReasonMissingClass(AResponse.Reason);
        FDesignerSession.NoteMissing(MissingClass, AResponse.Reason);
        ActionText := '';
        if Assigned(FDesignerCatalog) then
          ActionText := FDesignerCatalog.ActionForClass(MissingClass);
        if Assigned(FDesignView) then
          FDesignView.RenderUnresolved(AResponse.Reason, ActionText,
            FDesignerLfmVersion);
      end
      else
        FDesignerSession.Degrade(AResponse.Reason);
    dsvFrame, dsvScene:
      if AResponse.Outcome = dvoOk then
      begin
        if AVerb = dsvFrame then
        begin
          if not DecodeDesignFrame(DesignerPayloadText(AResponse), Frame,
            Reason) or not FDesignCanvas.ShowPicture(Frame, Reason) then
            FDesignCanvas.ShowState(Reason, atWarning);
        end
        else if DecodeDesignScene(DesignerPayloadText(AResponse), Scene,
          Reason) then
          FDesignCanvas.ShowScene(Scene);
        if (AVerb = dsvScene) and Assigned(FDesignerStructure) then
          FDesignerStructure.BuildFromScene(FDesignerFormName,
            'TTyForm', AResponse.Payload);
        FDesignerSession.TryAcceptFrame(AResponse.DesignRevision,
          AResponse.FrameGeneration, AResponse.Payload, Reason);
      end
      else if AResponse.Outcome = dvoStale then
        FDesignerSession.Degrade(AResponse.Reason);
    dsvCreate, dsvDelete, dsvResize, dsvMove, dsvSetProp, dsvPrepare,
    dsvGesture, dsvRename, dsvAssignEvent:
      if AResponse.Outcome = dvoOk then
        SyncDesignerAfterCommit('', AResponse.Payload, '',
          FDesignerLfmVersion, AResponse.DesignRevision,
          AResponse.FrameGeneration, AResponse.Correlation)
      else if AResponse.Outcome = dvoStale then
      begin
        DropDesignerPending(AResponse.Correlation);
        FDesignerSession.Degrade(AResponse.Reason);
      end
      else
      begin
        DropDesignerPending(AResponse.Correlation);
        FDesignerSession.Degrade(AResponse.Reason);
      end;
    dsvSelect:
      if AResponse.Outcome = dvoOk then
        FDesignerClient.RequestInspector(FDesignCanvas.Selected)
      else
        FDesignCanvas.Select('');
    dsvInspector:
      if AResponse.Outcome = dvoOk then
      begin
        if DecodeDesignerInspectorSnapshot(AResponse.Payload, Snapshot,
          SnapshotReason) then
        begin
          if Assigned(FDesignerInspector) then
            FDesignerInspector.RenderSnapshot(Snapshot);
          ShowDesignInspector(Snapshot);
        end;
      end
      else if AResponse.Outcome = dvoStale then
        FDesignerSession.Degrade(AResponse.Reason);
    dsvEvents:
      if AResponse.Outcome = dvoOk then
      begin
        if DecodeDesignerEventList(AResponse.Payload, EventList,
          EventReason) then
        begin
          FDesignerEvents := EventList;
          FDesignerHasEvents := True;
          if Assigned(FDesignerInspector) then
            FDesignerInspector.RenderEvents(EventList);
        end;
      end
      else if AResponse.Outcome = dvoStale then
        FDesignerSession.Degrade(AResponse.Reason);
  end;
end;

function TMainForm.DesignerPayloadText(
  const AResponse: TTyDesignerResponse): string;
begin
  Result := AResponse.Payload;
  if AResponse.PayloadIsFile and FileExists(AResponse.Payload) then
    Result := string(ReadDesignerFileBytes(AResponse.Payload));
end;

procedure TMainForm.HandleDesignCanvasSelect(Sender: TObject;
  const AName: string);
begin
  if Assigned(FDesignerClient) then
    FDesignerClient.SelectComponent(AName);
end;

procedure TMainForm.ShowDesignInspector(
  const ASnapshot: TTyDesignerInspectorSnapshot);
var
  Index: Integer;
begin
  FDesignInspectorGrid.BeginUpdate;
  try
    FDesignInspectorGrid.Clear;
    for Index := 0 to High(ASnapshot.Entries) do
      FDesignInspectorGrid.AddRow(ASnapshot.Entries[Index].Path,
        ASnapshot.Entries[Index].CurrentValue);
  finally
    FDesignInspectorGrid.EndUpdate;
  end;
end;

procedure TMainForm.ShowDesignerCanvasState;
begin
  if not Assigned(FDesignerSession) then
    Exit;
  case FDesignerSession.State of
    dssClosed:
      FDesignCanvas.HideState;
    dssProvisioning, dssLoading, dssRestarting:
      ShowPreparingWhenSlow;
    dssReady, dssGesture, dssResynchronizing:
      if not FDesignCanvas.Stale then
        FDesignCanvas.HideState;
    dssDegraded, dssDisconnected, dssFailed:
      begin
        FDesignCanvas.MarkStale;
        FDesignCanvas.ShowState(FDesignerSession.LastReason, atWarning);
      end;
    dssUnresolved:
      FDesignCanvas.ShowState(FDesignerSession.LastReason, atError);
  end;
end;

function TMainForm.DesignerCurrentLfmText: string;
var
  LfmBytes: RawByteString;
begin
  Result := '';
  if FDesignerLfmPath = '' then
    Exit;
  if not FileExists(FDesignerLfmPath) then
    Exit;
  LfmBytes := ReadDesignerFileBytes(FDesignerLfmPath);
  Result := string(LfmBytes);
end;

function TMainForm.DesignerCurrentPasText: string;
var
  PasBytes: RawByteString;
begin
  Result := '';
  if FDesignerPasPath = '' then
    Exit;
  if not FileExists(FDesignerPasPath) then
    Exit;
  PasBytes := ReadDesignerFileBytes(FDesignerPasPath);
  Result := string(PasBytes);
end;

function TMainForm.TryEnterDesignerUnresolved(
  const ACurrentText: string): Boolean;
var
  ActionText: string;
  FoundClass: string;
begin
  Result := False;
  if not DesignerWorkbenchMissingClass(ACurrentText, FoundClass) then
    Exit;
  if Assigned(FDesignerLfmStore) then
  begin
    FDesignerLfmStore.Clear;
    FDesignerLfmStore.Open(FDesignerLfmPath);
    if FDesignerLfmStore.Count > 0 then
      FDesignerLfmVersion :=
        Int64(FDesignerLfmStore.Documents[0].Version);
  end;
  FDesignerSession.NoteMissing(FoundClass,
    'the lfm names a missing component class "' + FoundClass + '".');
  ActionText := '';
  if Assigned(FDesignerCatalog) then
    ActionText := FDesignerCatalog.ActionForClass(FoundClass);
  if Assigned(FDesignView) then
    FDesignView.RenderUnresolved(FDesignerSession.LastReason, ActionText,
      FDesignerLfmVersion);
  if Assigned(FDesignerClient) then
    FDesignerClient.NoteLfmChanged(FDesignerLfmVersion);
  Result := True;
end;

function TMainForm.DesignerCanMutate: Boolean;
begin
  Result := False;
  if not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if not (FDesignerSession.State in [dssReady, dssGesture]) then
    Exit;
  if not DesignerLfmIsValid(DesignerCurrentLfmText) then
    Exit;
  Result := True;
end;

procedure TMainForm.RememberDesignerPending(ACorrelation: Int64;
  const ALabel: string; ABaseVersion: Int64; const ABeforeText,
  AComponent: string);
begin
  if ACorrelation <= 0 then
    Exit;
  SetLength(FDesignerPending, Length(FDesignerPending) + 1);
  FDesignerPending[High(FDesignerPending)].Correlation := ACorrelation;
  FDesignerPending[High(FDesignerPending)].LabelText := ALabel;
  FDesignerPending[High(FDesignerPending)].BaseVersion := ABaseVersion;
  FDesignerPending[High(FDesignerPending)].BeforeText := ABeforeText;
  FDesignerPending[High(FDesignerPending)].Component := AComponent;
end;

function TMainForm.TakeDesignerPending(ACorrelation: Int64;
  out ALabel: string; out ABaseVersion: Int64; out ABeforeText,
  AComponent: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FDesignerPending) do
    if FDesignerPending[Index].Correlation = ACorrelation then
    begin
      ALabel := FDesignerPending[Index].LabelText;
      ABaseVersion := FDesignerPending[Index].BaseVersion;
      ABeforeText := FDesignerPending[Index].BeforeText;
      AComponent := FDesignerPending[Index].Component;
      DropDesignerPending(ACorrelation);
      Exit(True);
    end;
  Result := False;
end;

procedure TMainForm.DropDesignerPending(ACorrelation: Int64);
var
  Index, Found: Integer;
begin
  Found := -1;
  for Index := 0 to High(FDesignerPending) do
    if FDesignerPending[Index].Correlation = ACorrelation then
    begin
      Found := Index;
      Break;
    end;
  if Found < 0 then
    Exit;
  for Index := Found to High(FDesignerPending) - 1 do
    FDesignerPending[Index] := FDesignerPending[Index + 1];
  SetLength(FDesignerPending, Length(FDesignerPending) - 1);
end;

procedure TMainForm.SyncDesignerAfterCommit(const ALabel, AAfterText,
  AComponent: string; ABaseVersion: Int64; ADesignRevision,
  AFrameGeneration, ACorrelation: Int64);
var
  BeforeText: string;
  Component: string;
  CommittedLabel: string;
  CommittedVersion: QWord;
  PendingBase: Int64;
  Reason: string;
  Stored: Integer;
begin
  if not TakeDesignerPending(ACorrelation, CommittedLabel, PendingBase,
    BeforeText, Component) then
  begin
    CommittedLabel := ALabel;
    PendingBase := ABaseVersion;
    BeforeText := DesignerCurrentLfmText;
    Component := AComponent;
  end;
  if CommittedLabel = '' then
    if Component <> '' then
      CommittedLabel := 'Set ' + Component
    else
      CommittedLabel := 'Set design';
  if not Assigned(FDesignerTransaction) or not Assigned(FDesignerLfmStore) then
  begin
    FDesignerSession.Degrade('the designer commit path is missing.');
    Exit;
  end;
  if not FDesignerTransaction.Commit(FDesignerLfmPath, AAfterText,
    PendingBase, CommittedLabel, CommittedVersion, Reason) then
  begin
    FDesignerSession.Degrade(Reason);
    Exit;
  end;
  Stored := FDesignerLfmStore.IndexOfPath(FDesignerLfmPath);
  if Stored >= 0 then
    FDesignerLfmStore.Documents[Stored].Save;
  FDesignerLfmVersion := Int64(CommittedVersion);
  FDesignerSession.ApplyLfm(AAfterText, FDesignerLfmVersion);
  FDesignerSession.BeginGesture;
  FDesignerSession.EndGesture(ADesignRevision, AFrameGeneration);
  if Assigned(FDesignerHistory) then
    FDesignerHistory.PushCommitted(CommittedLabel, BeforeText, AAfterText,
      CommittedVersion);
  if Assigned(FDesignerSelection) and (Component <> '') then
    FDesignerSelection.SetSingle(Component, 'canvas');
  FDesignerClient.NoteLfmChanged(FDesignerLfmVersion);
end;

function TMainForm.DesignerCreateComponent(const AClassName, AComponent,
  AParent: string): Int64;
var
  CatalogReason: string;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  if Assigned(FDesignerCatalog) and
    not FDesignerCatalog.ValidateCreate(AClassName, CatalogReason) then
    Exit;
  Result := FDesignerClient.CreateComponent(AComponent, AClassName,
    AParent, FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Create ' + AComponent,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerDeleteComponent(const AComponent: string): Int64;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  Result := FDesignerClient.DeleteComponent(AComponent,
    FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Delete ' + AComponent,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerResizeComponent(const AComponent: string;
  AWidth, AHeight: Integer): Int64;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  Result := FDesignerClient.ResizeComponent(AComponent, AWidth, AHeight,
    FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Resize ' + AComponent,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerMoveComponent(const AComponent: string;
  ADeltaX, ADeltaY: Integer): Int64;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  Result := FDesignerClient.PrepareMove(AComponent, ADeltaX, ADeltaY,
    FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Move ' + AComponent,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerSetProperty(const AComponent, APropertyName,
  APropertyValue: string): Int64;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  Result := FDesignerClient.PrepareSetProp(AComponent, APropertyName,
    APropertyValue, FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Set ' + AComponent + '.' + APropertyName,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerRequestInspector(
  const AComponent: string): Int64;
begin
  Result := 0;
  if not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if not (FDesignerSession.State in
    [dssReady, dssGesture, dssResynchronizing]) then
    Exit;
  Result := FDesignerClient.RequestInspector(AComponent);
end;

function TMainForm.DesignerRequestEvents(const AComponent: string): Int64;
begin
  Result := 0;
  if not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if not (FDesignerSession.State in
    [dssReady, dssGesture, dssResynchronizing]) then
    Exit;
  Result := FDesignerClient.RequestEvents(AComponent,
    FDesignerLfmVersion);
end;

function TMainForm.DesignerCreateEvent(const AComponent,
  AEventName: string): Int64;
var
  HandlerName: string;
  PasText: string;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  if (AComponent = '') or (AEventName = '') then
    Exit;
  if not Assigned(FDesignerClient) then
    Exit;
  PasText := DesignerCurrentPasText;
  HandlerName := TTyDesignerEventPlanner.ProposeHandlerName(AComponent,
    AEventName, PasText);
  Result := FDesignerClient.AssignEvent(AComponent, AEventName,
    HandlerName, FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Create ' + HandlerName,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerAssignEvent(const AComponent, AEventName,
  AHandlerName: string): Int64;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  if not Assigned(FDesignerClient) then
    Exit;
  Result := FDesignerClient.AssignEvent(AComponent, AEventName,
    AHandlerName, FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Assign ' + AEventName,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerClearEvent(const AComponent,
  AEventName: string): Int64;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  if not Assigned(FDesignerClient) then
    Exit;
  Result := FDesignerClient.ClearEvent(AComponent, AEventName,
    FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Clear ' + AEventName,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerRenameComponent(const AComponent,
  ANewName: string): Int64;
begin
  Result := 0;
  if not DesignerCanMutate then
    Exit;
  if not Assigned(FDesignerClient) then
    Exit;
  Result := FDesignerClient.RenameComponent(AComponent, ANewName,
    FDesignerLfmVersion);
  RememberDesignerPending(Result, 'Rename ' + AComponent,
    FDesignerLfmVersion, DesignerCurrentLfmText, AComponent);
end;

function TMainForm.DesignerStructureText(const AFilter: string): string;
var
  Found: TStringList;
  Index: Integer;
begin
  Result := '';
  if not Assigned(FDesignerStructure) then
    Exit;
  Found := FDesignerStructure.SearchByText(AFilter);
  try
    for Index := 0 to Found.Count - 1 do
    begin
      if Index > 0 then
        Result := Result + #10;
      Result := Result + Found[Index];
    end;
  finally
    Found.Free;
  end;
end;

function TMainForm.DesignerApplyResolvingGeneration(const AMissingClass,
  ANewProfileKey: string; ALfmVersion: Int64): Boolean;
var
  Cancelled: string;
  ResolvedText: string;
begin
  Result := False;
  if not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerSession.State <> dssUnresolved then
    Exit;
  if FDesignerSession.MissingClass <> AMissingClass then
    Exit;
  ResolvedText := DesignerCurrentLfmText;
  if (ANewProfileKey <> FDesignerClient.ActiveProfileKey) and
    not FDesignerClient.SwitchProfile(ANewProfileKey) then
    Exit;
  if not FDesignerSession.ReopenOnGeneration(ANewProfileKey, ALfmVersion,
    Cancelled) then
    Exit;
  FSafeActiveKey := '';
  FSafeMinimalKey := '';
  FSafeFailingClass := '';
  FSafeFailingPackage := '';
  FSafeLoadDetail := '';
  FSafeLogPath := '';
  FDesignerLfmVersion := ALfmVersion;
  FDesignerSession.ResolveMissing(ALfmVersion);
  if (ResolvedText <> '') and
    not FDesignerSession.ApplyLfm(ResolvedText, ALfmVersion) then
    Exit;
  FDesignerOpenId := FDesignerClient.OpenForm(FDesignerLfmPath,
    FDesignerLfmVersion);
  Result := FDesignerOpenId > 0;
end;

function TMainForm.DesignerShowSafeDiagnostics(const AActiveKey,
  AMinimalKey, AFailingClass, AFailingPackage, ALoadDetail,
  ALogPath: string): Boolean;
begin
  Result := False;
  if not Assigned(FDesignView) or not Assigned(FDesignerSession) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  FDesignerSession.NoteMissing(AFailingClass,
    'the active profile "' + AActiveKey + '" failed on class "' +
    AFailingClass + '" package "' + AFailingPackage + '" load "' +
    ALoadDetail + '" log "' + ALogPath + '".');
  FDesignView.RenderSafeMode(AActiveKey, AMinimalKey, AFailingClass,
    AFailingPackage, ALoadDetail, ALogPath, FDesignerLfmVersion);
  FSafeActiveKey := AActiveKey;
  FSafeMinimalKey := AMinimalKey;
  FSafeFailingClass := AFailingClass;
  FSafeFailingPackage := AFailingPackage;
  FSafeLoadDetail := ALoadDetail;
  FSafeLogPath := ALogPath;
  FDesignerKey := DesignerRevisionKey + '|safe:' + AActiveKey + '|' +
    AMinimalKey + '|' + AFailingClass + '|' + ALogPath;
  Result := True;
end;

function TMainForm.DesignerSafeDiagnostics: string;
begin
  Result := DesignerSafeDiagnosticsText(FSafeActiveKey, FSafeMinimalKey,
    FSafeFailingClass, FSafeFailingPackage, FSafeLoadDetail,
    FSafeLogPath, FDesignerLfmVersion);
end;

function TMainForm.TestNoteRun(const ASuite, AResult: string): Boolean;
begin
  Result := False;
  if not Assigned(FTestView) then
    Exit;
  FTestView.NoteResult(ASuite, AResult);
  Result := True;
end;

function TMainForm.TestApplyFilter(const AFilter: string): Boolean;
begin
  Result := False;
  if not Assigned(FTestView) then
    Exit;
  FTestView.ApplyFilter(AFilter);
  Result := True;
end;

function TMainForm.TestNoteSourceChanged(const ASuite,
  ATest: string): Boolean;
begin
  Result := False;
  if not Assigned(FTestView) then
    Exit;
  FTestView.NoteSourceChanged(ASuite, ATest);
  Result := True;
end;

function TMainForm.DiagRenderSummary(const AFunctions, AHotPath: string;
  ADroppedEvents: Int64; const ALossReason: string): Boolean;
begin
  Result := False;
  if not Assigned(FDiagView) then
    Exit;
  FDiagView.RenderSummary(AFunctions, AHotPath, ADroppedEvents,
    ALossReason);
  Result := True;
end;

function TMainForm.DiagRenderLeak(const AStack, ASourceSpan: string;
  ABytes: Int64; ADroppedEvents: Int64;
  const ALossReason: string): Boolean;
begin
  Result := False;
  if not Assigned(FDiagView) then
    Exit;
  FDiagView.RenderLeak(AStack, ASourceSpan, ABytes, ADroppedEvents,
    ALossReason);
  Result := True;
end;

function TMainForm.DiagNoteProgramOutput(const AText: string): Boolean;
begin
  Result := False;
  if not Assigned(FDiagView) then
    Exit;
  FDiagView.AppendProgramOutput(AText);
  Result := True;
end;

function TMainForm.DiagNoteCollectorLog(const AText: string): Boolean;
begin
  Result := False;
  if not Assigned(FDiagView) then
    Exit;
  FDiagView.AppendCollectorLog(AText);
  Result := True;
end;

function TMainForm.DiagNoteAnalysisLog(const AText: string): Boolean;
begin
  Result := False;
  if not Assigned(FDiagView) then
    Exit;
  FDiagView.AppendAnalysisLog(AText);
  Result := True;
end;

function TMainForm.DiagCollectorLogText(AIndex: Integer): string;
begin
  Result := '';
  if not Assigned(FDiagView) then
    Exit;
  Result := FDiagView.CollectorLogText(AIndex);
end;

function TMainForm.DiagCollectorLogCount: Integer;
begin
  Result := 0;
  if not Assigned(FDiagView) then
    Exit;
  Result := FDiagView.CollectorLogCount;
end;

function TMainForm.ExtRenderList(const AExtensionId, APhase: string): Boolean;
begin
  Result := False;
  if not Assigned(FExtView) then
    Exit;
  FExtView.RenderList(AExtensionId, APhase);
  Result := True;
end;

function TMainForm.ExtRenderRemote(const AViewText, ACommandText: string;
  AExpectedGen, AActualGen: Int64): Boolean;
begin
  Result := False;
  if not Assigned(FExtView) then
    Exit;
  FExtView.RenderRemote(AViewText, ACommandText, AExpectedGen,
    AActualGen);
  Result := True;
end;

function TMainForm.ExtRenderUnavailable(const AReason: string): Boolean;
begin
  Result := False;
  if not Assigned(FExtView) then
    Exit;
  FExtView.RenderUnavailable(AReason);
  Result := True;
end;

function TMainForm.SdkRenderScaffold(const AExtensionId: string;
  const APaths: array of string): Boolean;
begin
  Result := False;
  if not Assigned(FExtSdkView) then
    Exit;
  FExtSdkView.RenderScaffold(AExtensionId, APaths);
  Result := True;
end;

function TMainForm.SdkRenderBindings(const AUnitText: string): Boolean;
begin
  Result := False;
  if not Assigned(FExtSdkView) then
    Exit;
  FExtSdkView.RenderBindings(AUnitText);
  Result := True;
end;

function TMainForm.SdkRenderDevRoots(const ADevRoot, AExtensions, AState,
  ALogs, ATraces: string): Boolean;
begin
  Result := False;
  if not Assigned(FExtSdkView) then
    Exit;
  FExtSdkView.RenderDevRoots(ADevRoot, AExtensions, AState, ALogs,
    ATraces);
  Result := True;
end;

function TMainForm.SdkRenderTrace(const ADirection, ASession,
  ALine: string; AGeneration: Int64): Boolean;
begin
  Result := False;
  if not Assigned(FExtSdkView) then
    Exit;
  FExtSdkView.RenderTrace(ADirection, ASession, ALine, AGeneration);
  Result := True;
end;

function TMainForm.SdkRenderContract(const AReport: string;
  APassed: Boolean): Boolean;
begin
  Result := False;
  if not Assigned(FExtSdkView) then
    Exit;
  FExtSdkView.RenderContract(AReport, APassed);
  Result := True;
end;

function TMainForm.OpsRenderActivation(const AKind: string; AOldGen,
  ANewGen: Int64; ARolledBack: Boolean): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderActivation(AKind, AOldGen, ANewGen, ARolledBack);
  Result := True;
end;

function TMainForm.OpsRenderBinding(const AWorkspace,
  AToolchainId: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderBinding(AWorkspace, AToolchainId);
  Result := True;
end;

function TMainForm.OpsRenderRouting(const AWorkspace,
  AOwner: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderRouting(AWorkspace, AOwner);
  Result := True;
end;

function TMainForm.OpsRenderCli(const ACommand, Human,
  Json: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderCli(ACommand, Human, Json);
  Result := True;
end;

function TMainForm.OpsRenderBundle(const ABundle: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderBundle(ABundle);
  Result := True;
end;

function TMainForm.OpsRenderIntent(const AOperands, AGoto: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderIntent(AOperands, AGoto);
  Result := True;
end;

function TMainForm.OpsRenderStages(const AReport: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderStages(AReport);
  Result := True;
end;

function TMainForm.OpsRenderShutdown(const AReport: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderShutdown(AReport);
  Result := True;
end;

function TMainForm.OpsRenderLocale(const AId, AText: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderLocale(AId, AText);
  Result := True;
end;

function TMainForm.OpsRenderGates(const AReport: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderGates(AReport);
  Result := True;
end;

function TMainForm.OpsRenderBudgets(const AReport: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderBudgets(AReport);
  Result := True;
end;

function TMainForm.OpsRenderLicense(const AConclusion: string): Boolean;
begin
  Result := False;
  if not Assigned(FOpsView) then
    Exit;
  FOpsView.RenderLicense(AConclusion);
  Result := True;
end;

function TMainForm.TestDebugLink(const ATest, ASession: string): Boolean;
begin
  Result := False;
  if not Assigned(FTestDebugLink) then
    Exit;
  FTestDebugLink.LinkTest(ATest, ASession);
  Result := True;
end;

function TMainForm.TestDebugLinkedTest: string;
begin
  if not Assigned(FTestDebugLink) then
    Exit('');
  Result := FTestDebugLink.LinkedTest;
end;

function TMainForm.DesignerUndo: Boolean;
var
  HistoryLabel, HistoryText: string;
  HistoryVersion: QWord;
  Reason: string;
  SecondPath, SecondText: string;
  SecondStored: Integer;
  Stored: Integer;
begin
  Result := False;
  if not Assigned(FDesignerHistory) or not Assigned(FDesignerLfmStore) or
    not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if not FDesignerHistory.UndoTwoFiles(HistoryLabel, HistoryText,
    HistoryVersion, SecondPath, SecondText, Reason) then
    Exit;
  Stored := FDesignerLfmStore.IndexOfPath(FDesignerLfmPath);
  if Stored < 0 then
    Exit;
  FDesignerLfmStore.Documents[Stored].ReplaceText(HistoryText);
  FDesignerLfmStore.Documents[Stored].Save;
  if SecondPath <> '' then
  begin
    SecondStored := FDesignerLfmStore.IndexOfPath(SecondPath);
    if SecondStored >= 0 then
    begin
      FDesignerLfmStore.Documents[SecondStored].ReplaceText(SecondText);
      FDesignerLfmStore.Documents[SecondStored].Save;
    end;
  end;
  FDesignerLfmVersion := Int64(FDesignerLfmStore.Documents[Stored].Version);
  FDesignerSession.ApplyLfm(HistoryText, FDesignerLfmVersion);
  FDesignerClient.NoteLfmChanged(FDesignerLfmVersion);
  FDesignerClient.OpenForm(FDesignerLfmPath, FDesignerLfmVersion);
  Result := True;
end;

function TMainForm.DesignerRedo: Boolean;
var
  HistoryLabel, HistoryText: string;
  HistoryVersion: QWord;
  Reason: string;
  SecondPath, SecondText: string;
  SecondStored: Integer;
  Stored: Integer;
begin
  Result := False;
  if not Assigned(FDesignerHistory) or not Assigned(FDesignerLfmStore) or
    not Assigned(FDesignerSession) or not Assigned(FDesignerClient) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if not FDesignerHistory.RedoTwoFiles(HistoryLabel, HistoryText,
    HistoryVersion, SecondPath, SecondText, Reason) then
    Exit;
  Stored := FDesignerLfmStore.IndexOfPath(FDesignerLfmPath);
  if Stored < 0 then
    Exit;
  FDesignerLfmStore.Documents[Stored].ReplaceText(HistoryText);
  FDesignerLfmStore.Documents[Stored].Save;
  if SecondPath <> '' then
  begin
    SecondStored := FDesignerLfmStore.IndexOfPath(SecondPath);
    if SecondStored >= 0 then
    begin
      FDesignerLfmStore.Documents[SecondStored].ReplaceText(SecondText);
      FDesignerLfmStore.Documents[SecondStored].Save;
    end;
  end;
  FDesignerLfmVersion := Int64(FDesignerLfmStore.Documents[Stored].Version);
  FDesignerSession.ApplyLfm(HistoryText, FDesignerLfmVersion);
  FDesignerClient.NoteLfmChanged(FDesignerLfmVersion);
  FDesignerClient.OpenForm(FDesignerLfmPath, FDesignerLfmVersion);
  Result := True;
end;

function TMainForm.DesignerInspectorText: string;
begin
  Result := '';
  if Assigned(FDesignerInspector) then
    Result := FDesignerInspector.InspectorText;
end;

function TMainForm.DesignerHistoryCanUndo: Boolean;
begin
  Result := Assigned(FDesignerHistory) and FDesignerHistory.CanUndo;
end;

function TMainForm.DesignerHistoryCanRedo: Boolean;
begin
  Result := Assigned(FDesignerHistory) and FDesignerHistory.CanRedo;
end;

function TMainForm.DesignerSelectedPrimary: string;
begin
  Result := '';
  if Assigned(FDesignerSelection) then
    Result := FDesignerSelection.Primary;
end;

procedure TMainForm.StageDesignerSceneForTest(const ARootName, ARootClass,
  AScenePayload: string);
begin
  EnsureDesignerObjects;
  FDesignerStructure.BuildFromScene(ARootName, ARootClass, AScenePayload);
end;

procedure TMainForm.DetectExternalDesignerLfm;
var
  CurrentText: string;
  Stamp: TTyDiskStamp;
  Stored: Integer;
begin
  if not Assigned(FDesignerSession) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  Stamp := ReadDiskStamp(FDesignerLfmPath);
  if not Stamp.Exists then
    Exit;
  if (FDesignerSettledPath = FDesignerLfmPath) and
    not DiskStampChanged(FDesignerSettledStamp, Stamp) and
    (FDesignerSettledText = FDesignerSession.LastValidLfm) then
    Exit;
  CurrentText := DesignerCurrentLfmText;
  if CurrentText = FDesignerSession.LastValidLfm then
  begin
    FDesignerSettledPath := FDesignerLfmPath;
    FDesignerSettledStamp := Stamp;
    FDesignerSettledText := FDesignerSession.LastValidLfm;
    Exit;
  end;
  if CurrentText = '' then
    Exit;
  if TryEnterDesignerUnresolved(CurrentText) then
    Exit;
  if not Assigned(FDesignerLfmStore) then
    Exit;
  Stored := FDesignerLfmStore.IndexOfPath(FDesignerLfmPath);
  if Stored < 0 then
  begin
    FDesignerLfmStore.Open(FDesignerLfmPath);
    Stored := FDesignerLfmStore.IndexOfPath(FDesignerLfmPath);
    if Stored < 0 then
      Exit;
    FDesignerLfmVersion := Int64(FDesignerLfmStore.Documents[Stored].Version);
  end
  else if DesignerLfmIsValid(CurrentText) then
  begin
    FDesignerLfmStore.Documents[Stored].ReplaceText(CurrentText);
    FDesignerLfmVersion := Int64(FDesignerLfmStore.Documents[Stored].Version);
  end
  else
  begin
    Inc(FDesignerLfmVersion);
    FDesignerSession.ApplyLfm(CurrentText, FDesignerLfmVersion);
    Exit;
  end;
  if not FDesignerSession.ApplyLfm(CurrentText, FDesignerLfmVersion) then
    Exit;
  if Assigned(FDesignerHistory) then
    FDesignerHistory.ClearOnExternalLfm;
  if Assigned(FDesignerSelection) then
    FDesignerSelection.Rebind([]);
  FDesignerClient.NoteLfmChanged(FDesignerLfmVersion);
end;

procedure TMainForm.SweepStaleDesignerPending;
var
  Index: Integer;
  StaleLabel: string;
begin
  if not Assigned(FDesignerSession) then
    Exit;
  if Length(FDesignerPending) = 0 then
    Exit;
  for Index := High(FDesignerPending) downto 0 do
    if FDesignerPending[Index].BaseVersion <> FDesignerLfmVersion then
    begin
      StaleLabel := FDesignerPending[Index].LabelText;
      DropDesignerPending(FDesignerPending[Index].Correlation);
      FDesignerSession.Degrade('stale LfmDocumentVersion for ' +
        StaleLabel + ' was refused.');
    end;
end;

procedure TMainForm.HandleDesignRestartClick(Sender: TObject);
begin
  DesignerRestart;
end;

procedure TMainForm.HandleDesignPreviousClick(Sender: TObject);
begin
  DesignerUsePreviousProfile;
end;

procedure TMainForm.HandleDesignSafeClick(Sender: TObject);
begin
  DesignerEnterSafeMode;
end;

procedure TMainForm.HandleDesignEventClick(Sender: TObject);
begin
  DesignerCreateEvent(DesignerSelectedPrimary, 'OnClick');
end;

procedure TMainForm.HandleDesignRenameClick(Sender: TObject);
begin
  DesignerRenameComponent(DesignerSelectedPrimary,
    DesignerSelectedPrimary + 'Renamed');
end;

function TMainForm.DesignerWanted: Boolean;
begin
  Result := False;
  if not Assigned(FDesignerSession) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if not Assigned(FController.Document) then
    Exit;
  if (FEditorTabs.Active < 0) or
    (FEditorTabs[FEditorTabs.Active].View <> mvDesign) then
    Exit;
  Result := SameFileName(FController.Document.Path, FDesignerPasPath);
end;

function TMainForm.DesignerRevisionKey: string;
var
  HasPrevious: Boolean;
  MissingClass: string;
begin
  HasPrevious := Assigned(FDesignerClient) and
    (FDesignerClient.PreviousProfileKey <> '');
  MissingClass := '';
  if Assigned(FDesignerSession) then
    MissingClass := FDesignerSession.MissingClass;
  Result := FDesignerFormName + '|' +
    IntToStr(Ord(FDesignerSession.State)) + '|' +
    IntToStr(FDesignerSession.DesignRevision) + '|' +
    IntToStr(FDesignerSession.FrameGeneration) + '|' +
    IntToStr(FDesignerLfmVersion) + '|' +
    IntToStr(FDesignerClient.Restarts) + '|' +
    BoolToStr(HasPrevious, True) + '|' + FDesignerSession.LastReason +
    '|' + MissingClass;
end;

procedure TMainForm.RenderDesigner;
var
  ActionText: string;
  HasPrevious: Boolean;
begin
  if not Assigned(FDesignView) or not Assigned(FDesignerSession) then
    Exit;
  ShowDesignerCanvasState;
  if FSafeLogPath <> '' then
  begin
    FDesignView.RenderSafeMode(FSafeActiveKey, FSafeMinimalKey,
      FSafeFailingClass, FSafeFailingPackage, FSafeLoadDetail,
      FSafeLogPath, FDesignerLfmVersion);
    Exit;
  end;
  case FDesignerSession.State of
    dssClosed:
      FDesignView.RenderEmpty;
    dssProvisioning, dssLoading, dssRestarting:
      FDesignView.RenderLoading(FDesignerFormName);
    dssReady, dssGesture, dssResynchronizing:
      FDesignView.RenderReady(FDesignerFormName,
        FDesignerSession.DesignRevision,
        FDesignerSession.FrameGeneration);
    dssDegraded, dssDisconnected, dssFailed:
      begin
        HasPrevious := Assigned(FDesignerClient) and
          (FDesignerClient.PreviousProfileKey <> '');
        FDesignView.RenderDegraded(FDesignerSession.LastReason,
          FDesignerLfmVersion, HasPrevious);
      end;
    dssUnresolved:
      begin
        ActionText := '';
        if Assigned(FDesignerCatalog) then
          ActionText := FDesignerCatalog.ActionForClass(
            FDesignerSession.MissingClass);
        FDesignView.RenderUnresolved(FDesignerSession.LastReason,
          ActionText, FDesignerLfmVersion);
      end;
  end;
end;

procedure TMainForm.RefreshDesigner;
var
  Key: string;
begin
  if not Assigned(FDesignView) then
    Exit;
  if not DesignerWanted then
  begin
    if Assigned(FDesignHost) and FDesignHost.Visible then
      FDesignHost.Visible := False;
    FDesignerKey := '';
    WarmDesigner;
    if Assigned(FDesignerClient) and not Assigned(FDesignerSession) then
      PollDesigner;
    Exit;
  end;
  if not Assigned(FDesignerClient) then
    Exit;
  PollDesigner;
  DetectExternalDesignerLfm;
  SweepStaleDesignerPending;
  if FDesignerClient.Restarts > FDesignerRestartsSeen then
  begin
    FDesignerRestartsSeen := FDesignerClient.Restarts;
    FDesignerSession.NotifyDisconnected;
  end;
  Key := DesignerRevisionKey;
  if Key <> FDesignerKey then
  begin
    FDesignerKey := Key;
    RenderDesigner;
  end;
  ShowPreparingWhenSlow;
  FDesignHost.Visible := True;
  FDesignActions.Visible := FDesignerSession.State in
    [dssDegraded, dssDisconnected, dssFailed, dssUnresolved];
end;

procedure TMainForm.WarmDesigner;
begin
  if Assigned(FDesignerClient) or (FEditorTabs.Active < 0) or
    (FEditorTabs[FEditorTabs.Active].Kind <> etkModule) or
    not FileExists(ResolvedDesignerHostPath) then
    Exit;
  EnsureDesignerClient;
  FDesignerClient.WarmHost;
end;

procedure TMainForm.PollDesigner;
begin
  try
    FDesignerClient.Poll;
  except
    on E: Exception do
      if Assigned(FDesignerSession) then
        FDesignerSession.Degrade(E.Message);
  end;
end;

procedure TMainForm.HandleDesignerRequest(Sender: TObject);
begin
  FDesignAnswerTimer.Enabled := True;
end;

procedure TMainForm.HandleDesignAnswerTimer(Sender: TObject);
var
  Pending: Integer;
begin
  if not Assigned(FDesignerClient) or not DesignerWanted then
  begin
    FDesignAnswerTimer.Enabled := False;
    Exit;
  end;
  Pending := FDesignerClient.PendingCount;
  PollDesigner;
  if FDesignerClient.PendingCount <> Pending then
    RefreshDesigner;
  FDesignAnswerTimer.Enabled := FDesignerClient.PendingCount > 0;
end;

procedure TMainForm.ExpectAnswer;
begin
  FAnswerTimer.Enabled := True;
end;

procedure TMainForm.PollSoon;
begin
  FPollWanted := True;
  ExpectAnswer;
end;

procedure TMainForm.HandleActionWanted(Sender: TObject);
begin
  PollSoon;
end;

procedure TMainForm.HandleAnswerTimer(Sender: TObject);
begin
  FAnswerTimer.Enabled := False;
  if FController.PollLanguageAnswer or FPollWanted then
  begin
    FPollWanted := False;
    Poll;
    if FRelaunching then
      Exit;
  end
  else
    RefreshSearch;
  if FPollWanted or FController.AwaitsAnswer then
    ExpectAnswer;
end;

procedure TMainForm.ShowPreparingWhenSlow;
begin
  if (FDesignerSession.State in [dssProvisioning, dssLoading,
    dssRestarting]) and not FDesignCanvas.HasPicture and
    (GetTickCount64 >= FDesignerLoadStarted + DesignPreparingAfterMs) then
    FDesignCanvas.ShowPreparing(Format(DesignCanvasPreparingFormat,
      [FDesignerFormName]));
end;

procedure TMainForm.Poll;
var
  PreviousState: TAppOperationState;
begin
  if FRelaunchRequested then
  begin
    FRelaunchRequested := False;
    RelaunchNow;
    if FRelaunching then
      Exit;
  end;
  RunPendingQuickPick;
  RunPendingStripClick;
  PreviousState := FController.OperationState;
  FController.Poll;
  RunPendingRename;
  RunPendingChange;
  if Assigned(FWelcomeFrame) then
    FWelcomeFrame.RunPendingAction;
  FStartCenterModel.Poll;
  AnnounceDiscoveredToolchain;
  ApplyLayout;
  RefreshOutline;
  RefreshSearch;
  RefreshFilesFolder;
  if FController.BuildStepsStarted <> FSeenBuildSteps then
  begin
    FSeenBuildSteps := FController.BuildStepsStarted;
    if FController.OperationState = aosBuilding then
      NoteBuildStarted;
  end;
  RefreshSplitViews;
  RefreshChangeBar;
  RefreshDesigner;
  RefreshTerminal;
  RefreshTasks;
  RefreshSourceControl;
  RefreshMerge;
  RefreshFlows;
  RefreshExplorer;
  NoteRenameAnswer;
  if FCompletionActivated then
    RunPendingCompletion
  else if FCompletionDismiss then
  begin
    FCompletionDismiss := False;
    HideCompletion;
  end
  else if FController.CompletionPending then
    ShowCompletion(FController.TakeCompletion);
  if Assigned(FJournal) and Assigned(FController.Document) then
  begin
    FJournal.NoteDocument(FController.Document);
    FJournal.Flush(GetTickCount64);
  end;
  if FRecoveryPending then
  begin
    FRecoveryPending := False;
    RefreshRecovery;
  end;
  if FRecoveryWelcomeRequested then
  begin
    FRecoveryWelcomeRequested := False;
    CloseNotifications;
    ActivateTab(FEditorTabs.OpenWelcome);
  end;
  RefreshProblems;
  RefreshStartCenter;
  RefreshWelcomePage;
  RefreshToasts;
  RefreshDocumentStrip;
  RefreshDebug;
  RefreshCommandState;
  NoteControllerTransition(PreviousState, FController.OperationState,
    FController.LastBuildSucceeded, FController.LastExitCode,
    FController.LastStopOutcome <> psoNone);
  if FLayoutUnsaved and (GetTickCount64 >= FLayoutWriteAt) then
    WriteLayout;
  if Assigned(FWarmer) then
    FWarmer.Step(GetTickCount64);
end;

end.
