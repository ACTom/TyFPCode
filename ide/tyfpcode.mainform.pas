unit tyfpcode.mainform;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, Controls, ExtCtrls, StdCtrls, Graphics, Menus, LCLType,
  tyControls.Notification, tyControls.Alert,
  tyControls.Form, tyControls.Panel, tyControls.Button, tyControls.GlyphButtons,
  tyControls.Menu, tyControls.Edit, tyControls.ComboBox, tyControls.ListBox,
  tyControls.Splitter, tyControls.StatusBar, tyControls.Memo,
  tyControls.ToolWindows, tyControls.ToolWindows.Manager, tyControls.TreeView,
  tyControls.Icons.Lucide, tyControls.PageControl, tyControls.TabSheet,
  ATSynEdit, ATSynEdit_Carets, ATStringProc,
  tyfpcode.app.controller, tyfpcode.lang.protocol, tyfpcode.app.recovery,
  tyfpcode.app.startcenter, tyfpcode.app.commandcenter,
  tyfpcode.app.operations, tyfpcode.app.notifications,
  tyfpcode.app.keybindings, tyfpcode.app.presentation,
  tyfpcode.create.manifest, tyfpcode.doc.explorer, tyfpcode.doc.help,
  tyfpcode.core.buildcontext, tyfpcode.core.find, tyfpcode.core.journal,
  tyfpcode.core.launchprofile, tyfpcode.core.session,
  tyfpcode.core.settings, tyfpcode.core.toolchainregistry,
  tyfpcode.core.workspace, tyfpcode.core.workspacesearch,
  tyfpcode.core.process,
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
  tyfpcode.vcs.snapshotrefresh,
  tyfpcode.multiview.registry, tyfpcode.multiview.reconcile,
  tyfpcode.multiview.adapter,
  tyfpcode.ui.apiexplorerview, tyfpcode.ui.fpdocview, tyfpcode.ui.theme,
  tyfpcode.ui.highlight, tyfpcode.app.editortabs, tyControls.TabSet,
  tyfpcode.ui.welcomeframe, tyfpcode.app.welcomepage, tyfpcode.core.capability,
  tyControls.Segmented, tyControls.Breadcrumb,
  tyfpcode.app.breadcrumb,
  tyfpcode.ui.helpview,
  tyfpcode.ui.mergeview, tyfpcode.ui.outlineview, tyfpcode.ui.outlineframe, tyfpcode.ui.explorerframe, tyfpcode.ui.searchframe,
  tyfpcode.ui.sourcecontrolframe,
  tyfpcode.ui.projectview,
  tyfpcode.ui.recoveryview,
  tyfpcode.ui.renameview, tyfpcode.ui.searchview,
  tyfpcode.ui.sourcecontrolview, tyfpcode.ui.tasksview,
  tyfpcode.ui.templateview,
  tyfpcode.create.snippet, tyfpcode.ui.snippetkeys,
  tyfpcode.ui.designerview, tyfpcode.ui.designinspector,
  tyfpcode.ui.debugview, tyfpcode.ui.testview, tyfpcode.ui.diagview,
  tyfpcode.ui.extview, tyfpcode.ui.extsdkview, tyfpcode.ui.opsview, tyfpcode.ui.layout,
  tyfpcode.build.outputsurface, tyfpcode.ui.outputview, tyfpcode.ui.problems, tyfpcode.ui.quickfix,
  tyfpcode.build.diagnostics,
  tyfpcode.ui.splitview, tyfpcode.ui.reconcileview,
  tyfpcode.core.startcentersurface, tyfpcode.ui.startcenterview, tyfpcode.ui.terminalview,
  tyfpcode.ui.commandcenter, tyfpcode.ui.operations,
  tyfpcode.ui.notifications, tyfpcode.ui.keybindings,
  tyfpcode.test.debuglink;

type
  TTyShippedCommands = array[0..11] of string;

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
    FEditorTabs: TTyEditorTabs;
    FDocumentTabMenu: TTyPopupMenu;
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
    FDiscardRecoveryButton: TTyButton;
    FDismissRecoveryButton: TTyButton;
    FRecoverButton: TTyButton;
    FRecoveryActions: TTyPanel;
    FRecoveryDismissed: Boolean;
    FRecoveryHost: TTyPanel;
    FRecoveryMemo: TTyMemo;
    FRecoveryModel: TTyRecoveryModel;
    FRecoveryPending: Boolean;
    FRecoveryView: TTyRecoveryView;
    FSession: TTySession;
    FWorkspace: TTyWorkspace;
    FCodeEditor: TATSynEdit;
    FSecondEditor: TATSynEdit;
    FThirdEditor: TATSynEdit;
    FSecondHost: ITySplitHostSurface;
    FThirdHost: ITySplitHostSurface;
    FSecondCaption: string;
    FThirdCaption: string;
    FSplitKey: string;
    FSplitViewsLive: Boolean;
    FReconcileHost: TTyPanel;
    FReconcileMemo: TTyMemo;
    FReconcileView: TTyReconcileView;
    FReconcileKey: string;
    FOutputMemo: TTyMemo;
    FOutputView: TTyOutputView;
    FProblems: TTyProblemsProjection;
    FQuickFixes: TTyProblemQuickFixRegistry;
    FProblemsFilter: TCompilerDiagnosticSeverities;
    FProblemsFilterCombo: TTyComboBox;
    FProblemsProjectOnly: Boolean;
    FProblemsScopeCombo: TTyComboBox;
    FProblemsBuildContextOnly: Boolean;
    FProblemsContextCombo: TTyComboBox;
    FProblemsProducerOnly: Boolean;
    FProblemsProducerName: string;
    FProblemsProducerCombo: TTyComboBox;
    FProblemsLifecycleOnly: Boolean;
    FProblemsLifecycleName: string;
    FProblemsLifecycleCombo: TTyComboBox;
    FProblemsHeader: TTyPanel;
    FProblemsMemo: TTyMemo;
    FMultilineAccumulator: TBoundedMultilineMatcher;
    FMultilinePattern: string;
    FMultilineBound: Integer;
    FProblemsBuiltRows: Integer;
    FProblemsMemoSignature: string;
    FOutputSplitter: TTySplitter;
    FProjectMemo: TTyMemo;
    FProjectSplitter: TTySplitter;
    FProjectView: TTyProjectView;
    FWorkspaceBar: TTyPanel;
    FConfigCombo: TTyComboBox;
    FStartupCombo: TTyComboBox;
    FToolchainCombo: TTyComboBox;
    FProfileCombo: TTyComboBox;
    FProfileEdit: TTyEdit;
    FRunProfileButton: TTyButton;
    FTargetCpuEdit: TTyEdit;
    FTargetOsEdit: TTyEdit;
    FTargetButton: TTyButton;
    FRefreshingWorkspace: Boolean;
    FRenameActions: TTyPanel;
    FRenameBar: TTyPanel;
    FRenameButton: TTyButton;
    FRenameCancelButton: TTyButton;
    FRenameCommitButton: TTyButton;
    FRenameEdit: TTyEdit;
    FRenameMemo: TTyMemo;
    FRenameRevision: QWord;
    FRenameView: TTyRenameView;
    FSearchFrame: TTySearchFrame;
    FSearchView: TTySearchView;
    FLastSearchReport: TTyWorkspaceSearchReport;
    FOutlineFrame: TTyOutlineFrame;
    FFilesFrame: TTyExplorerFrame;
    FFilesFolder: string;
    FOutlineView: TTyOutlineView;
    FOutlineKey: string;
    FCompletionDismiss: Boolean;
    FCompletionHost: TTyPanel;
    FCompletionList: TTyListBox;
    FCompletionPrefix: string;
    FSnippetCatalog: TTySnippetCatalog;
    FSnippetKeys: TTySnippetKeyAdapter;
    FTerminalInput: TTyEdit;
    FTerminalMemo: TTyMemo;
    FTerminalSession: TTyTerminalSession;
    FTerminalTranscript: UTF8String;
    FTerminalView: TTyTerminalView;
    FTerminalWasOpen: Boolean;
    FToolchainAnnounced: Boolean;
    FTerminalTabs: TTyTerminalTabList;
    FTerminalNewButton: TTySpeedButton;
    FTerminalCloseButton: TTySpeedButton;
    FTerminalRenameEdit: TTyEdit;
    FTerminalRenameButton: TTySpeedButton;
    FTasksHeader: TTyPanel;
    FTasksMemo: TTyMemo;
    FTasksNameEdit: TTyEdit;
    FTasksRunButton: TTyButton;
    FTasksRerunButton: TTyButton;
    FTasksOutputButton: TTyButton;
    FTasksConfigureButton: TTyButton;
    FTasksNavigateButton: TTyButton;
    FTasksTrustButton: TTyButton;
    FTasksPreviewButton: TTyButton;
    FTasksHistoryButton: TTyButton;
    FTasksHooksButton: TTyButton;
    FTasksToolsButton: TTyButton;
    FTasksGroupButton: TTyButton;
    FTasksRunToolButton: TTyButton;
    FTasksStopButton: TTyButton;
    FTasksView: TTyTasksView;
    FTasksKey: string;
    FSourceControlFrame: TTySourceControlFrame;
    FSourceControlView: TTySourceControlView;
    FSourceSnapshot: TTyRepositorySnapshot;
    FSourceKey: string;
    FSourceRefresh: TTySnapshotRefresh;
    FSourceRefreshDoneTick: QWord;
    FMergeMemo: TTyMemo;
    FMergeResultMemo: TTyMemo;
    FMergeView: TTyMergeView;
    FMergeRenderedCount: Integer;
    FMergeRenderedText: string;
    FMergeResultText: string;
    FMergeSessionRendered: TTyMergeSession;
    FDeployTargetEdit: TTyEdit;
    FDeployTargetButton: TTyButton;
    FTemplateHeader: TTyPanel;
    FExportPreviewButton: TTyButton;
    FExportCommitButton: TTyButton;
    FTemplateMemo: TTyMemo;
    FTemplateView: TTyTemplateView;
    FTemplateKey: string;
    FHelpMemo: TTyMemo;
    FHelpView: TTyHelpView;
    FHelpKey: string;
    FExplorerMemo: TTyMemo;
    FExplorerView: TTyApiExplorerView;
    FExplorerKey: string;
    FFpdocMemo: TTyMemo;
    FFpdocView: TTyFpdocView;
    FFpdocKey: string;
    FLayout: TTyLayoutModel;
    FDialogs: ITyAppDialogs;
    FStatusBar: TTyStatusBar;
    FStatusProblems: string;
    FStatusActivity: string;
    FStatusPanelItems: array of TTyStatusItem;
    FPollTimer: TTimer;
    FController: TAppController;
    FRegistry: TTyToolchainRegistry;
    FSettings: TTyUserSettings;
    FWelcomeFrame: TTyWelcomeFrame;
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
    FDesignActions: TTyPanel;
    FDesignRestartButton: TTyButton;
    FDesignPreviousButton: TTyButton;
    FDesignSafeButton: TTyButton;
    FDesignEventButton: TTyButton;
    FDesignRenameButton: TTyButton;
    FDesignMemo: TTyMemo;
    FDesignView: TTyDesignerView;
    FDebugView: TTyDebugView;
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
    FDesignerSessionId: string;
    FDesignerHostPath: string;
    FDesignerPasPath: string;
    FDesignerLfmPath: string;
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
    FCenterView: TTyCommandCenterView;
    FCenterHost: TTyPanel;
    FCenterEdit: TTyEdit;
    FCenterList: TTyListBox;
    FCenterItems: TTyCenterItems;
    FOperations: TTyOperationCenter;
    FOperationView: TTyOperationView;
    FOperationsHost: TTyPanel;
    FOperationsList: TTyListBox;
    FOperationsShown: TTyOperations;
    FNotifications: TTyNotificationCenter;
    FNotificationView: TTyNotificationView;
    FNotificationProducer: TTyNotificationProducer;
    FOpenOperationId: string;
    FOpenOperationKind: TAppOperationState;
    FNotificationsHost: TTyPanel;
    FNotificationsList: TTyListBox;
    FNotificationsShown: TTyNotifications;
    FToasts: TTyToastCenter;
    FToastCards: TList;
    FClosedToasts: TList;
    FCenterHadFocus: Boolean;
    FKeybindings: TTyKeybindingRegistry;
    FKeybindingView: TTyKeybindingView;
    FKeybindingsHost: TTyPanel;
    FKeybindingsList: TTyListBox;
    FLeftBar: TTyToolWindowBar;
    FRightBar: TTyToolWindowBar;
    FEditorHost: TTyPanel;
    FBottomBar: TTyToolWindowBar;
    FBottomBarBusy: Boolean;
    FToolWindowsLoading: Boolean;
    FToolMgr: TTyToolWindowManager;
    FToolImages: TTyLucideImageList;
    FProjectWin: TTyToolWindow;
    FOutlineWin: TTyToolWindow;
    FFilesWin: TTyToolWindow;
    FSearchWin: TTyToolWindow;
    FRenameWin: TTyToolWindow;
    FOutputWin: TTyToolWindow;
    FProblemsWin: TTyToolWindow;
    FTerminalWin: TTyToolWindow;
    FTasksWin: TTyToolWindow;
    FTemplateWin: TTyToolWindow;
    FSourceControlWin: TTyToolWindow;
    FMergeWin: TTyToolWindow;
    FDeployWin: TTyToolWindow;
    FHelpWin: TTyToolWindow;
    FExplorerWin: TTyToolWindow;
    FFpdocWin: TTyToolWindow;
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
    procedure StoreLayout;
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
    procedure RefreshStartCenter;
    procedure RefreshWelcomePage;
    procedure ShowStartCenter(AVisible: Boolean);
    procedure HandleWelcomeTemplateClick(Sender: TObject);
    procedure HandleWelcomeOpenRecent(Sender: TObject; const APath: string);
    procedure HandleBuildClick(Sender: TObject);
    procedure AdoptWorkspaceFor(const APath: string);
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
    procedure HandleOutlineActivate(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleProjectActivate(Sender: TObject);
    procedure HandleCompletionKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleCodeEditorKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure CommitCompletion;
    procedure ShowCompletion(const AItems: TTyLangItems);
    procedure HideCompletion;
    procedure RequestCompletion;
    procedure HandleCompleteClick(Sender: TObject);
    procedure HandleCompletionCommit(Sender: TObject);
    procedure HandleCompletionExit(Sender: TObject);
    procedure HandleDefinitionClick(Sender: TObject);
    procedure HandleReferencesClick(Sender: TObject);
    procedure HandleSearchClick(Sender: TObject);
    procedure HandleSearchActivate(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure RevealSearch;
    procedure HandleRenamePreviewClick(Sender: TObject);
    procedure HandleCommitRenameClick(Sender: TObject);
    procedure HandleCancelRenameClick(Sender: TObject);
    procedure HandleConfigChange(Sender: TObject);
    procedure HandleStartupChange(Sender: TObject);
    procedure HandleToolchainChange(Sender: TObject);
    procedure HandleProfileChange(Sender: TObject);
    procedure HandleTargetClick(Sender: TObject);
    procedure HandleRunProfileClick(Sender: TObject);
    procedure RefreshWorkspaceSelectors;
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
    procedure ShowActiveTabBody;
    function WelcomeTabActive: Boolean;
    procedure HandleModuleSwitchChange(Sender: TObject);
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
    procedure HandleDiscardRecoveryClick(Sender: TObject);
    procedure HandleDismissRecoveryClick(Sender: TObject);
    procedure HandleFindClick(Sender: TObject);
    procedure HandleFindNextClick(Sender: TObject);
    procedure HandleRecoverClick(Sender: TObject);
    procedure RefreshRecentFiles;
    procedure RefreshRecovery;
    procedure HandleOpenClick(Sender: TObject);
    procedure HandleOutputActivate(Sender: TObject);
    procedure HandleProblemsActivate(Sender: TObject);
    procedure HandleProblemsFilterChange(Sender: TObject);
    procedure HandleProblemsScopeChange(Sender: TObject);
    procedure HandleProblemsContextChange(Sender: TObject);
    procedure HandleProblemsProducerChange(Sender: TObject);
    procedure HandleProblemsLifecycleChange(Sender: TObject);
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
    procedure HandleTerminalInputKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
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
    procedure HandleTasksRunToolClick(Sender: TObject);
    procedure HandleTasksStopClick(Sender: TObject);
    procedure HandleDeployTargetClick(Sender: TObject);
    procedure HandleExportPreviewClick(Sender: TObject);
    procedure HandleExportCommitClick(Sender: TObject);
    procedure RefreshTasks;
    procedure RefreshSourceControl;
    function CurrentSourceSnapshot: TTyRepositorySnapshot;
    procedure RequestSourceRefresh;
    procedure HandleSourceControlOpen(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleSourceControlStage(Sender: TObject);
    procedure HandleSourceControlUnstage(Sender: TObject);
    procedure HandleSourceControlCommit(Sender: TObject);
    procedure RefreshMerge;
    function TemplateRevisionKey: string;
    function HelpRevisionKey: string;
    function ExplorerRevisionKey: string;
    function FpdocRevisionKey: string;
    procedure RefreshTemplate;
    procedure RefreshHelp;
    procedure RefreshExplorer;
    procedure RefreshFpdoc;
    procedure SyncMergeResult(ASession: TTyMergeSession);
    procedure UpdateSourceRefresh;
    function TasksRevisionKey: string;
    function SourceRevisionKey(ASnapshot: TTyRepositorySnapshot): string;
    procedure RefreshCommandState;
    procedure RefreshSplitViews;
    function SplitRevisionKey: string;
    function ReconcileRevisionKey: string;
    procedure RefreshReconciliation;
    function DesignerRevisionKey: string;
    function DesignerWanted: Boolean;
    function ResolvedDesignerHostPath: string;
    procedure EnsureDesignerObjects;
    procedure FreeDesigner;
    procedure RenderDesigner;
    procedure RefreshDesigner;
    procedure TryAutoOpenDesigner(const APath: string);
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
    procedure RenderCenter(const AQuery: string);
    procedure RenderOperations;
    procedure HandleOperationsInvoke(Sender: TObject);
    procedure HandleOperationsKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure RenderNotifications;
    procedure HandleNotificationsInvoke(Sender: TObject);
    function OperationContextText: string;
    procedure ShowToast(const ATitle, AContext: string;
      AType: TTyNotificationType);
    function GetToastCard(AIndex: Integer): tyControls.Notification.TTyNotification;
    procedure RevealFailedBuildShelf;
    procedure HandleNotificationsKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure RegisterKeybindingDefaults;
    procedure ShippedCommandIds(out ACommandIds: TTyShippedCommands);
    procedure HandleCenterEditChange(Sender: TObject);
    procedure HandleCenterInvoke(Sender: TObject);
    procedure HandleToastClosed(Sender: TObject);
    procedure HandleCenterEnter(Sender: TObject);
    procedure RefreshToasts;
    procedure RefreshCommandCenterFocus;
    procedure HandleCenterKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  protected
    function CreateTerminalProvider: ITyTerminalProvider; virtual;
  public
    destructor Destroy; override;
    procedure OpenCommandCenter;
    procedure CloseCommandCenter;
    procedure SelectTheme(ATheme: TTyProductTheme);
    procedure ToggleSideBar;
    procedure TogglePanel;
    procedure ToggleRightBar;
    procedure FilterCommandCenter(const AQuery: string);
    procedure OpenOperations;
    procedure CloseOperations;
    procedure StartOperationForTest(const AKind, ATitle, AContext: string);
    procedure InvokeOperationsForTest;
    property Operations: TTyOperationCenter read FOperations;
    procedure OpenNotifications;
    procedure CloseNotifications;
    procedure PostNotificationForTest(AKind: TTyNotificationKind;
      const ATitle, ADetail, ASource: string);
    procedure InvokeNotificationsForTest;
    property Notifications: TTyNotificationCenter read FNotifications;
    property Toasts: TTyToastCenter read FToasts;
    function ToastCardCount: Integer;
    property ToastCards[AIndex: Integer]: tyControls.Notification.TTyNotification
      read GetToastCard;
    function ShelfPageForTest: string;
    function ShelfCollapsedForTest: Boolean;
    procedure StageShelfForTest(const APageId: string; ACollapsed: Boolean);
    procedure ResetToolWindowLayout;
    procedure OpenTerminalForTest;
    procedure MoveActiveBottomWindowForTest(ADelta: Integer);
    procedure ToggleStartCenterForTest;
    procedure ToggleFindForTest;
    function VisibleEditorCountForTest: Integer;
    procedure SelectBottomPageForTest(const APageId: string);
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
    procedure HandleProfileSelectForTest(const AName: string);
    procedure StageOutputLineForTest(const ALine: string);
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
    function StageBuildOperationForTest(const AContext: string): string;
    function StageRunOperationForTest(const AContext: string): string;
    procedure NoteControllerTransition(APrevious, ACurrent: TAppOperationState;
      ABuildSucceeded: Boolean; AExitCode: Integer; AStopped: Boolean);
    procedure OpenKeybindings;
    procedure CloseKeybindings;
    procedure RenderKeybindings;
    procedure HandleKeybindingsInvoke(Sender: TObject);
    procedure HandleKeybindingsKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure RegisterKeybindingForTest(const ACommandId, AChord, AWhen,
      APlatform: string; APriority: Integer; const ASource: string);
    procedure InvokeKeybindingsForTest;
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
    function DebugNoteStopped(const ASessionId, ALocation, AStack,
      ALocals: string; AEpoch: Int64): Boolean;
    function DebugTryAcceptResult(const ASessionId: string; AEpoch: Int64;
      out AReason: string): Boolean;
    function DebugEvaluate(const AExpression: string;
      out AReason: string): Boolean;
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
    property Settings: TTyUserSettings read FSettings;
    property TerminalOpen: Boolean read GetTerminalOpen;
    property Workspace: TTyWorkspace read FWorkspace;
  end;

var
  MainForm: TMainForm;

resourcestring
  SplitEditorLimitHint = 'Split Editor: three views are the most an editor shows';

implementation

uses
  SysUtils, Dialogs, LCLIntf, LazUTF8, Clipbrd, tyControls.Terminal, tyfpcode.core.lexer,
  tyfpcode.core.discovery, tyfpcode.core.packagehealth,
  tyfpcode.core.toolchain,
  tyfpcode.core.version,
  tyfpcode.create.plan,
  tyfpcode.run.deploy, tyfpcode.term.task, tyfpcode.term.history,
  tyfpcode.term.variables, tyfpcode.term.links,
  tyfpcode.core.textsurface, tyfpcode.ui.editorview;

{$R *.lfm}

resourcestring
  StatusCaretFormat = 'Ln %d, Col %d';
  StatusItemEllipsis = '…';
  TabMenuCloseCaption = 'Close';
  ModuleViewCodeCaption = 'Code';
  SplitEditorHint = 'Split Editor';
  ToastBuildCancelled = 'Build cancelled';
  ToastBuildSucceeded = 'Build succeeded';
  ToastRunCancelled = 'Run cancelled';
  ToastRunFinished = 'Run finished';
  FilesWindowCaption = 'Explorer';
  FilesRefreshHint = 'Refresh Explorer';
  ViewWelcomeCaption = 'Welcome';
  ModuleViewLfmCaption = 'LFM';
  TabMenuCloseOthersCaption = 'Close Others';
  TabMenuCloseRightCaption = 'Close to the Right';
  TabMenuCloseSavedCaption = 'Close Saved';
  TabMenuCopyPathCaption = 'Copy Path';
  CommandCenterCaptionFormat = 'Search %s';
  CommandCenterCaptionEmpty = 'Search';

function StripStatusSeparator(const AText: string): string;
begin
  Result := AText;
  while Pos(PresentationStatusSeparator, Result) = 1 do
    Delete(Result, 1, Length(PresentationStatusSeparator));
  Result := StringReplace(Result, PresentationStatusSeparator, ', ',
    [rfReplaceAll]);
end;

type
  TTyListBoxCenterSurface = class(TInterfacedObject, ITyCommandCenterSurface)
  private
    FList: TTyListBox;
  public
    constructor Create(AList: TTyListBox);
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyListBoxOperationSurface = class(TInterfacedObject, ITyOperationSurface)
  private
    FList: TTyListBox;
  public
    constructor Create(AList: TTyListBox);
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyListBoxNotificationSurface = class(TInterfacedObject,
    ITyNotificationSurface)
  private
    FList: TTyListBox;
  public
    constructor Create(AList: TTyListBox);
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyListBoxKeybindingSurface = class(TInterfacedObject,
    ITyKeybindingSurface)
  private
    FList: TTyListBox;
  public
    constructor Create(AList: TTyListBox);
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

constructor TTyListBoxCenterSurface.Create(AList: TTyListBox);
begin
  inherited Create;
  FList := AList;
end;

procedure TTyListBoxCenterSurface.ClearChoices;
begin
  FList.Items.Clear;
end;

procedure TTyListBoxCenterSurface.AppendChoice(const AText: string);
begin
  FList.Items.Add(AText);
end;

constructor TTyListBoxOperationSurface.Create(AList: TTyListBox);
begin
  inherited Create;
  FList := AList;
end;

procedure TTyListBoxOperationSurface.ClearChoices;
begin
  FList.Items.Clear;
end;

procedure TTyListBoxOperationSurface.AppendChoice(const AText: string);
begin
  FList.Items.Add(AText);
end;

constructor TTyListBoxNotificationSurface.Create(AList: TTyListBox);
begin
  inherited Create;
  FList := AList;
end;

procedure TTyListBoxNotificationSurface.ClearChoices;
begin
  FList.Items.Clear;
end;

procedure TTyListBoxNotificationSurface.AppendChoice(const AText: string);
begin
  FList.Items.Add(AText);
end;

constructor TTyListBoxKeybindingSurface.Create(AList: TTyListBox);
begin
  inherited Create;
  FList := AList;
end;

procedure TTyListBoxKeybindingSurface.ClearChoices;
begin
  FList.Items.Clear;
end;

procedure TTyListBoxKeybindingSurface.AppendChoice(const AText: string);
begin
  FList.Items.Add(AText);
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
  PollIntervalMs = 50;
  SourceRefreshIntervalMs = QWord(2000);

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

function WorkerPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'tyfpcode-langworker.exe';
end;

function DecodeReconcileSide(const ABytes: RawByteString): UnicodeString;
var
  Payload: RawByteString;
  ReadIndex, WriteIndex: Integer;
begin
  Payload := ABytes;
  if (Length(Payload) >= 3) and (Ord(Payload[1]) = $EF) and
    (Ord(Payload[2]) = $BB) and (Ord(Payload[3]) = $BF) then
    Payload := Copy(Payload, 4, MaxInt);
  Result := UTF8Decode(UTF8String(Payload));
  if Length(Result) = 0 then
    Exit;
  ReadIndex := 1;
  WriteIndex := 1;
  while ReadIndex <= Length(Result) do
  begin
    if Result[ReadIndex] = #13 then
    begin
      Result[WriteIndex] := #10;
      Inc(WriteIndex);
      Inc(ReadIndex);
      if (ReadIndex <= Length(Result)) and (Result[ReadIndex] = #10) then
        Inc(ReadIndex);
    end
    else
    begin
      Result[WriteIndex] := Result[ReadIndex];
      Inc(WriteIndex);
      Inc(ReadIndex);
    end;
  end;
  SetLength(Result, WriteIndex - 1);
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
  DropHighlighters;
  if Assigned(FSession) and Assigned(FController) then
  begin
    FSession.Capture(FController.Documents);
    FSession.Save;
  end;
  if Assigned(FJournal) and Assigned(FController) then
    for Index := 0 to FController.Documents.Count - 1 do
      if FController.Documents[Index].Modified then
        FJournal.Discard(FController.Documents[Index]);
  FController.Free;
  FController := nil;
  FOutputView := nil;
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
  FRecoveryView.Free;
  FRecoveryView := nil;
  FProjectView.Free;
  FProjectView := nil;
  FSearchView := nil;
  FRenameView.Free;
  FRenameView := nil;
  FOutlineView := nil;
  FTemplateView.Free;
  FTemplateView := nil;
  FSnippetKeys.Free;
  FSnippetKeys := nil;
  FSnippetCatalog.Free;
  FSnippetCatalog := nil;
  FHelpView.Free;
  FHelpView := nil;
  FExplorerView.Free;
  FExplorerView := nil;
  FFpdocView.Free;
  FFpdocView := nil;
  FTerminalView.Free;
  FTerminalView := nil;
  FTasksView.Free;
  FTasksView := nil;
  FSourceControlView := nil;
  FSourceRefresh.Free;
  FSourceRefresh := nil;
  FMergeView.Free;
  FMergeView := nil;
  FReconcileView.Free;
  FReconcileView := nil;
  FreeDesigner;
  FDebugView.Free;
  FDebugView := nil;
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
  FCenterView.Free;
  FCenterView := nil;
  FOperationView.Free;
  FOperationView := nil;
  FOperations.Free;
  FOperations := nil;
  FNotificationView.Free;
  FNotificationView := nil;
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
  FKeybindingView.Free;
  FKeybindingView := nil;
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
  FileTop.Add(NewMenuLeaf('Open', @HandleOpenClick));
  FileTop.Add(NewMenuLeaf('Save', @HandleSaveClick));
  FMainMenu.Items.Add(FileTop);
  EditTop := TMenuItem.Create(FMainMenu);
  EditTop.Caption := '&Edit';
  EditTop.Add(NewMenuLeaf('Find', @HandleFindClick));
  EditTop.Add(NewMenuLeaf('Complete', @HandleCompleteClick));
  EditTop.Add(NewMenuLeaf('Definition', @HandleDefinitionClick));
  EditTop.Add(NewMenuLeaf('References', @HandleReferencesClick));
  FMainMenu.Items.Add(EditTop);
  BuildTop := TMenuItem.Create(FMainMenu);
  BuildTop.Caption := '&Build';
  BuildTop.Add(NewMenuLeaf('Build', @HandleBuildClick));
  FMainMenu.Items.Add(BuildTop);
  RunTop := TMenuItem.Create(FMainMenu);
  RunTop.Caption := '&Run';
  RunTop.Add(NewMenuLeaf('Run', @HandleRunClick));
  RunTop.Add(NewMenuLeaf('Stop', @HandleStopClick));
  FMainMenu.Items.Add(RunTop);
  ViewTop := TMenuItem.Create(FMainMenu);
  ViewTop.Caption := '&View';
  ViewTop.Add(NewMenuLeaf(ViewWelcomeCaption, @HandleStartCenterClick));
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
  ShowActiveThemeInMenu;
  FMainMenu.Items.Add(ViewTop);
  TerminalTop := TMenuItem.Create(FMainMenu);
  TerminalTop.Caption := '&Terminal';
  TerminalTop.Add(NewMenuLeaf('Terminal', @HandleTerminalClick));
  FMainMenu.Items.Add(TerminalTop);
  HelpTop := TMenuItem.Create(FMainMenu);
  HelpTop.Caption := '&Help';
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
  if Assigned(FToolMgr) then
    FSettings.ToolWindowLayout := FToolMgr.SaveLayoutToString;
  FSettings.Save;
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
  if FCenterHost.Visible then
    CloseCommandCenter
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

procedure TMainForm.ToggleSideBar;
begin
  FLeftBar.Collapsed := not FLeftBar.Collapsed;
end;

procedure TMainForm.TogglePanel;
begin
  FBottomBar.Collapsed := not FBottomBar.Collapsed;
end;

procedure TMainForm.ToggleRightBar;
begin
  FRightBar.Collapsed := not FRightBar.Collapsed;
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
  if Assigned(FBottomBar) and Assigned(FMergeWin) then
    if (FLayout.ActivePage = LayoutPageMerge) and not BottomHidden then
      FBottomBar.ActiveWindow := FMergeWin;
  if Assigned(FBottomBar) and Assigned(FDeployWin) then
    if (FLayout.ActivePage = LayoutPageDeploy) and not BottomHidden then
      FBottomBar.ActiveWindow := FDeployWin;
  if Assigned(FBottomBar) and Assigned(FHelpWin) then
    if (FLayout.ActivePage = LayoutPageHelp) and not BottomHidden then
      FBottomBar.ActiveWindow := FHelpWin;
  if Assigned(FBottomBar) and Assigned(FExplorerWin) then
    if (FLayout.ActivePage = LayoutPageExplorer) and not BottomHidden then
      FBottomBar.ActiveWindow := FExplorerWin;
  if Assigned(FBottomBar) and Assigned(FFpdocWin) then
    if (FLayout.ActivePage = LayoutPageFpdoc) and not BottomHidden then
      FBottomBar.ActiveWindow := FFpdocWin;
  if Assigned(FBottomBar) and Assigned(FTemplateWin) then
    if (FLayout.ActivePage = LayoutPageTemplate) and not BottomHidden then
      FBottomBar.ActiveWindow := FTemplateWin;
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
  if APageId = LayoutPageMerge then
    Exit(FMergeWin);
  if APageId = LayoutPageDeploy then
    Exit(FDeployWin);
  if APageId = LayoutPageTemplate then
    Exit(FTemplateWin);
  if APageId = LayoutPageHelp then
    Exit(FHelpWin);
  if APageId = LayoutPageExplorer then
    Exit(FExplorerWin);
  if APageId = LayoutPageFpdoc then
    Exit(FFpdocWin);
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
  if AWindow = FMergeWin then
    Exit(LayoutPageMerge);
  if AWindow = FDeployWin then
    Exit(LayoutPageDeploy);
  if AWindow = FTemplateWin then
    Exit(LayoutPageTemplate);
  if AWindow = FHelpWin then
    Exit(LayoutPageHelp);
  if AWindow = FExplorerWin then
    Exit(LayoutPageExplorer);
  if AWindow = FFpdocWin then
    Exit(LayoutPageFpdoc);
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
  FilesRefreshButton: TTySpeedButton;
  EditorView: TTyEditorView;
  TerminalIndex: Integer;
  TerminalProfile: TTyShellProfile;
  TerminalProfiles: TTyShellProfileArray;
  Placeholder: TTyPanel;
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

  FProblemsHeader := TTyPanel.Create(Self);
  FProblemsHeader.Parent := Surface;
  FProblemsHeader.Align := alTop;
  FProblemsHeader.Height := 28;
  FProblemsHeader.Caption := '';
  FProblemsHeader.Alignment := taLeftJustify;

  FProblemsFilterCombo := TTyComboBox.Create(Self);
  FProblemsFilterCombo.Name := 'ProblemsFilterCombo';
  FProblemsFilterCombo.Parent := FProblemsHeader;
  FProblemsFilterCombo.Align := alRight;
  FProblemsFilterCombo.Width := 120;
  FProblemsFilterCombo.Style := csDropDownList;
  FProblemsFilterCombo.Items.Add('All');
  FProblemsFilterCombo.Items.Add('Errors');
  FProblemsFilterCombo.Items.Add('Warnings');
  FProblemsFilterCombo.ItemIndex := 0;
  FProblemsFilterCombo.OnChange := @HandleProblemsFilterChange;

  FProblemsScopeCombo := TTyComboBox.Create(Self);
  FProblemsScopeCombo.Name := 'ProblemsScopeCombo';
  FProblemsScopeCombo.Parent := FProblemsHeader;
  FProblemsScopeCombo.Align := alRight;
  FProblemsScopeCombo.Width := 120;
  FProblemsScopeCombo.Style := csDropDownList;
  FProblemsScopeCombo.Items.Add('All files');
  FProblemsScopeCombo.Items.Add('Project files');
  FProblemsScopeCombo.ItemIndex := 0;
  FProblemsScopeCombo.OnChange := @HandleProblemsScopeChange;

  FProblemsContextCombo := TTyComboBox.Create(Self);
  FProblemsContextCombo.Name := 'ProblemsContextCombo';
  FProblemsContextCombo.Parent := FProblemsHeader;
  FProblemsContextCombo.Align := alRight;
  FProblemsContextCombo.Width := 120;
  FProblemsContextCombo.Style := csDropDownList;
  FProblemsContextCombo.Items.Add('All contexts');
  FProblemsContextCombo.Items.Add('Current context');
  FProblemsContextCombo.ItemIndex := 0;
  FProblemsContextCombo.OnChange := @HandleProblemsContextChange;

  FProblemsProducerCombo := TTyComboBox.Create(Self);
  FProblemsProducerCombo.Name := 'ProblemsProducerCombo';
  FProblemsProducerCombo.Parent := FProblemsHeader;
  FProblemsProducerCombo.Align := alRight;
  FProblemsProducerCombo.Width := 120;
  FProblemsProducerCombo.Style := csDropDownList;
  FProblemsProducerCombo.Items.Add('All producers');
  FProblemsProducerCombo.Items.Add('FPC');
  FProblemsProducerCombo.ItemIndex := 0;
  FProblemsProducerCombo.OnChange := @HandleProblemsProducerChange;

  FProblemsLifecycleCombo := TTyComboBox.Create(Self);
  FProblemsLifecycleCombo.Name := 'ProblemsLifecycleCombo';
  FProblemsLifecycleCombo.Parent := FProblemsHeader;
  FProblemsLifecycleCombo.Align := alRight;
  FProblemsLifecycleCombo.Width := 120;
  FProblemsLifecycleCombo.Style := csDropDownList;
  FProblemsLifecycleCombo.Items.Add('All lifetimes');
  FProblemsLifecycleCombo.Items.Add('Build');
  FProblemsLifecycleCombo.ItemIndex := 0;
  FProblemsLifecycleCombo.OnChange := @HandleProblemsLifecycleChange;

  FProblemsMemo := TTyMemo.Create(Self);
  FProblemsMemo.Name := 'ProblemsMemo';
  FProblemsMemo.Parent := Surface;
  FProblemsMemo.Align := alClient;
  FProblemsMemo.Font.Name := 'Consolas';
  FProblemsMemo.Font.Size := 10;
  FProblemsMemo.ReadOnly := True;
  FProblemsMemo.WordWrap := False;
  FProblemsMemo.ScrollBars := ssAutoBoth;
  FProblemsMemo.OnDblClick := @HandleProblemsActivate;

  FOutputSplitter := TTySplitter.Create(Self);
  FOutputSplitter.Name := 'OutputSplitter';
  FOutputSplitter.Caption := '';
  FOutputSplitter.Parent := Surface;
  FOutputSplitter.Height := 5;
  FOutputSplitter.Top := FStatusBar.Top - FOutputSplitter.Height;
  FOutputSplitter.Align := alBottom;
  FOutputSplitter.MinSize := 120;


  FTerminalInput := TTyEdit.Create(Self);
  FTerminalInput.Name := 'TerminalInput';
  FTerminalInput.Text := '';
  FTerminalInput.Parent := Surface;
  FTerminalInput.Align := alBottom;
  FTerminalInput.Height := 24;
  FTerminalInput.OnKeyDown := @HandleTerminalInputKey;

  FTerminalMemo := TTyMemo.Create(Self);
  FTerminalMemo.Name := 'TerminalMemo';
  FTerminalMemo.Parent := Surface;
  FTerminalMemo.Align := alClient;
  FTerminalMemo.Font.Name := 'Consolas';
  FTerminalMemo.Font.Size := 10;
  FTerminalMemo.ReadOnly := True;
  FTerminalMemo.WordWrap := False;
  FTerminalMemo.ScrollBars := ssAutoBoth;

  FTasksHeader := TTyPanel.Create(Self);
  FTasksHeader.Parent := Surface;
  FTasksHeader.Align := alTop;
  FTasksHeader.Height := 28;
  FTasksHeader.Caption := '';
  FTasksHeader.Alignment := taLeftJustify;

  FTasksNameEdit := TTyEdit.Create(Self);
  FTasksNameEdit.Name := 'TasksNameEdit';
  FTasksNameEdit.Text := '';
  FTasksNameEdit.Parent := Surface;
  FTasksNameEdit.Align := alBottom;
  FTasksNameEdit.Height := 24;

  FTasksRunButton := TTyButton.Create(Self);
  FTasksRunButton.Name := 'TasksRunButton';
  FTasksRunButton.Caption := 'Run Task';
  FTasksRunButton.Parent := FTasksHeader;
  FTasksRunButton.Align := alRight;
  FTasksRunButton.Width := 84;

  FTasksRerunButton := TTyButton.Create(Self);
  FTasksRerunButton.Name := 'TasksRerunButton';
  FTasksRerunButton.Caption := 'Rerun Task';
  FTasksRerunButton.Parent := FTasksHeader;
  FTasksRerunButton.Align := alRight;
  FTasksRerunButton.Width := 84;

  FTasksStopButton := TTyButton.Create(Self);
  FTasksStopButton.Name := 'TasksStopButton';
  FTasksStopButton.Caption := 'Stop Task';
  FTasksStopButton.Parent := FTasksHeader;
  FTasksStopButton.Align := alRight;
  FTasksStopButton.Width := 84;

  FTasksHistoryButton := TTyButton.Create(Self);
  FTasksHistoryButton.Name := 'TasksHistoryButton';
  FTasksHistoryButton.Caption := 'History';
  FTasksHistoryButton.Parent := FTasksHeader;
  FTasksHistoryButton.Align := alRight;
  FTasksHistoryButton.Width := 84;

  FTasksOutputButton := TTyButton.Create(Self);
  FTasksOutputButton.Name := 'TasksOutputButton';
  FTasksOutputButton.Caption := 'Output';
  FTasksOutputButton.Parent := FTasksHeader;
  FTasksOutputButton.Align := alRight;
  FTasksOutputButton.Width := 84;

  FTasksNavigateButton := TTyButton.Create(Self);
  FTasksNavigateButton.Name := 'TasksNavigateButton';
  FTasksNavigateButton.Caption := 'Navigate';
  FTasksNavigateButton.Parent := FTasksHeader;
  FTasksNavigateButton.Align := alRight;
  FTasksNavigateButton.Width := 84;

  FTasksConfigureButton := TTyButton.Create(Self);
  FTasksConfigureButton.Name := 'TasksConfigureButton';
  FTasksConfigureButton.Caption := 'Configure';
  FTasksConfigureButton.Parent := FTasksHeader;
  FTasksConfigureButton.Align := alRight;
  FTasksConfigureButton.Width := 84;

  FTasksTrustButton := TTyButton.Create(Self);
  FTasksTrustButton.Name := 'TasksTrustButton';
  FTasksTrustButton.Caption := 'Trust';
  FTasksTrustButton.Parent := FTasksHeader;
  FTasksTrustButton.Align := alRight;
  FTasksTrustButton.Width := 84;

  FTasksPreviewButton := TTyButton.Create(Self);
  FTasksPreviewButton.Name := 'TasksPreviewButton';
  FTasksPreviewButton.Caption := 'Preview';
  FTasksPreviewButton.Parent := FTasksHeader;
  FTasksPreviewButton.Align := alRight;
  FTasksPreviewButton.Width := 84;

  FTasksHooksButton := TTyButton.Create(Self);
  FTasksHooksButton.Name := 'TasksHooksButton';
  FTasksHooksButton.Caption := 'Hooks';
  FTasksHooksButton.Parent := FTasksHeader;
  FTasksHooksButton.Align := alRight;
  FTasksHooksButton.Width := 84;

  FTasksToolsButton := TTyButton.Create(Self);
  FTasksToolsButton.Name := 'TasksToolsButton';
  FTasksToolsButton.Caption := 'Tools';
  FTasksToolsButton.Parent := FTasksHeader;
  FTasksToolsButton.Align := alRight;
  FTasksToolsButton.Width := 84;
  FTasksGroupButton := TTyButton.Create(Self);
  FTasksGroupButton.Name := 'TasksGroupButton';
  FTasksGroupButton.Caption := 'Group';
  FTasksGroupButton.Parent := FTasksHeader;
  FTasksGroupButton.Align := alRight;
  FTasksGroupButton.Width := 84;
  FTasksRunToolButton := TTyButton.Create(Self);
  FTasksRunToolButton.Name := 'TasksRunToolButton';
  FTasksRunToolButton.Caption := 'Run Tool';
  FTasksRunToolButton.Parent := FTasksHeader;
  FTasksRunToolButton.Align := alRight;
  FTasksRunToolButton.Width := 84;

  FTasksMemo := TTyMemo.Create(Self);
  FTasksMemo.Name := 'TasksMemo';
  FTasksMemo.Parent := Surface;
  FTasksMemo.Align := alClient;
  FTasksMemo.Font.Name := 'Consolas';
  FTasksMemo.Font.Size := 10;
  FTasksMemo.ReadOnly := True;
  FTasksMemo.WordWrap := False;
  FTasksMemo.ScrollBars := ssAutoBoth;


  FSourceControlFrame := TTySourceControlFrame.Create(Self);
  FSourceControlFrame.Name := 'SourceControlFrame';
  FSourceControlFrame.Parent := Surface;
  FSourceControlFrame.Align := alClient;
  FSourceControlFrame.ChangesTree.OnNodeDblClick := @HandleSourceControlOpen;
  FSourceControlFrame.StageItem.OnClick := @HandleSourceControlStage;
  FSourceControlFrame.UnstageItem.OnClick := @HandleSourceControlUnstage;
  FSourceControlFrame.CommitButton.OnClick := @HandleSourceControlCommit;


  FMergeResultMemo := TTyMemo.Create(Self);
  FMergeResultMemo.Name := 'MergeResultMemo';
  FMergeResultMemo.Parent := Surface;
  FMergeResultMemo.Align := alBottom;
  FMergeResultMemo.Height := 40;
  FMergeResultMemo.Font.Name := 'Consolas';
  FMergeResultMemo.Font.Size := 10;
  FMergeResultMemo.ReadOnly := False;
  FMergeResultMemo.WordWrap := False;
  FMergeResultMemo.ScrollBars := ssAutoBoth;

  FMergeMemo := TTyMemo.Create(Self);
  FMergeMemo.Name := 'MergeMemo';
  FMergeMemo.Parent := Surface;
  FMergeMemo.Align := alClient;
  FMergeMemo.Font.Name := 'Consolas';
  FMergeMemo.Font.Size := 10;
  FMergeMemo.ReadOnly := True;
  FMergeMemo.WordWrap := False;
  FMergeMemo.ScrollBars := ssAutoBoth;

  FDeployTargetEdit := TTyEdit.Create(Self);
  FDeployTargetEdit.Name := 'DeployTargetEdit';
  FDeployTargetEdit.Text := '';
  FDeployTargetEdit.Parent := Surface;
  FDeployTargetEdit.SetBounds(8, 6, 200, 24);

  FDeployTargetButton := TTyButton.Create(Self);
  FDeployTargetButton.Name := 'DeployTargetButton';
  FDeployTargetButton.Caption := 'Set Target';
  FDeployTargetButton.Parent := Surface;
  FDeployTargetButton.SetBounds(216, 5, 96, 26);

  FTemplateHeader := TTyPanel.Create(Self);
  FTemplateHeader.Parent := Surface;
  FTemplateHeader.Align := alTop;
  FTemplateHeader.Height := 28;
  FTemplateHeader.Caption := '';
  FTemplateHeader.Alignment := taLeftJustify;

  FExportPreviewButton := TTyButton.Create(Self);
  FExportPreviewButton.Name := 'ExportPreviewButton';
  FExportPreviewButton.Caption := 'Preview';
  FExportPreviewButton.Parent := FTemplateHeader;
  FExportPreviewButton.Align := alRight;
  FExportPreviewButton.Width := 84;

  FExportCommitButton := TTyButton.Create(Self);
  FExportCommitButton.Name := 'ExportCommitButton';
  FExportCommitButton.Caption := 'Commit';
  FExportCommitButton.Parent := FTemplateHeader;
  FExportCommitButton.Align := alRight;
  FExportCommitButton.Width := 84;

  FTemplateMemo := TTyMemo.Create(Self);
  FTemplateMemo.Name := 'TemplateMemo';
  FTemplateMemo.Parent := Surface;
  FTemplateMemo.Align := alClient;
  FTemplateMemo.Font.Name := 'Consolas';
  FTemplateMemo.Font.Size := 10;
  FTemplateMemo.ReadOnly := True;
  FTemplateMemo.WordWrap := False;
  FTemplateMemo.ScrollBars := ssAutoBoth;


  FHelpMemo := TTyMemo.Create(Self);
  FHelpMemo.Name := 'HelpMemo';
  FHelpMemo.Parent := Surface;
  FHelpMemo.Align := alClient;
  FHelpMemo.Font.Name := 'Consolas';
  FHelpMemo.Font.Size := 10;
  FHelpMemo.ReadOnly := True;
  FHelpMemo.WordWrap := False;
  FHelpMemo.ScrollBars := ssAutoBoth;


  FExplorerMemo := TTyMemo.Create(Self);
  FExplorerMemo.Name := 'ExplorerMemo';
  FExplorerMemo.Parent := Surface;
  FExplorerMemo.Align := alClient;
  FExplorerMemo.Font.Name := 'Consolas';
  FExplorerMemo.Font.Size := 10;
  FExplorerMemo.ReadOnly := True;
  FExplorerMemo.WordWrap := False;
  FExplorerMemo.ScrollBars := ssAutoBoth;


  FFpdocMemo := TTyMemo.Create(Self);
  FFpdocMemo.Name := 'FpdocMemo';
  FFpdocMemo.Parent := Surface;
  FFpdocMemo.Align := alClient;
  FFpdocMemo.Font.Name := 'Consolas';
  FFpdocMemo.Font.Size := 10;
  FFpdocMemo.ReadOnly := True;
  FFpdocMemo.WordWrap := False;
  FFpdocMemo.ScrollBars := ssAutoBoth;


  FWorkspaceBar := TTyPanel.Create(Self);
  FWorkspaceBar.Name := 'WorkspaceBar';
  FWorkspaceBar.Caption := '';
  FWorkspaceBar.Parent := Surface;
  FWorkspaceBar.Align := alTop;
  FWorkspaceBar.Height := 92;

  FConfigCombo := TTyComboBox.Create(Self);
  FConfigCombo.Name := 'ConfigCombo';
  FConfigCombo.Parent := FWorkspaceBar;
  FConfigCombo.SetBounds(8, 4, 140, 24);
  FConfigCombo.Style := csDropDownList;
  FConfigCombo.OnChange := @HandleConfigChange;

  FStartupCombo := TTyComboBox.Create(Self);
  FStartupCombo.Name := 'StartupCombo';
  FStartupCombo.Parent := FWorkspaceBar;
  FStartupCombo.SetBounds(152, 4, 140, 24);
  FStartupCombo.Style := csDropDownList;
  FStartupCombo.OnChange := @HandleStartupChange;

  FToolchainCombo := TTyComboBox.Create(Self);
  FToolchainCombo.Name := 'ToolchainCombo';
  FToolchainCombo.Parent := FWorkspaceBar;
  FToolchainCombo.SetBounds(296, 4, 140, 24);
  FToolchainCombo.Style := csDropDownList;
  FToolchainCombo.OnChange := @HandleToolchainChange;

  FProfileCombo := TTyComboBox.Create(Self);
  FProfileCombo.Name := 'ProfileCombo';
  FProfileCombo.Parent := FWorkspaceBar;
  FProfileCombo.SetBounds(296, 32, 140, 24);
  FProfileCombo.Style := csDropDownList;
  FProfileCombo.OnChange := @HandleProfileChange;

  FProfileEdit := TTyEdit.Create(Self);
  FProfileEdit.Name := 'ProfileEdit';
  FProfileEdit.Text := '';
  FProfileEdit.Parent := FWorkspaceBar;
  FProfileEdit.SetBounds(8, 32, 136, 24);

  FRunProfileButton := TTyButton.Create(Self);
  FRunProfileButton.Name := 'RunProfileButton';
  FRunProfileButton.Caption := 'Run Profile';
  FRunProfileButton.Parent := FWorkspaceBar;
  FRunProfileButton.SetBounds(152, 31, 80, 26);

  FTargetCpuEdit := TTyEdit.Create(Self);
  FTargetCpuEdit.Name := 'TargetCpuEdit';
  FTargetCpuEdit.Text := '';
  FTargetCpuEdit.Parent := FWorkspaceBar;
  FTargetCpuEdit.SetBounds(8, 60, 64, 24);

  FTargetOsEdit := TTyEdit.Create(Self);
  FTargetOsEdit.Name := 'TargetOsEdit';
  FTargetOsEdit.Text := '';
  FTargetOsEdit.Parent := FWorkspaceBar;
  FTargetOsEdit.SetBounds(80, 60, 64, 24);

  FTargetButton := TTyButton.Create(Self);
  FTargetButton.Name := 'TargetButton';
  FTargetButton.Caption := 'Target';
  FTargetButton.Parent := FWorkspaceBar;
  FTargetButton.SetBounds(152, 59, 80, 26);

  FProjectMemo := TTyMemo.Create(Self);
  FProjectMemo.Name := 'ProjectMemo';
  FProjectMemo.Parent := Surface;
  FProjectMemo.Align := alClient;
  FProjectMemo.ReadOnly := True;
  FProjectMemo.OnDblClick := @HandleProjectActivate;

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


  FRenameBar := TTyPanel.Create(Self);
  FRenameBar.Name := 'RenameBar';
  FRenameBar.Caption := '';
  FRenameBar.Parent := Surface;
  FRenameBar.Height := 32;
  FRenameBar.Align := alTop;

  FRenameEdit := TTyEdit.Create(Self);
  FRenameEdit.Name := 'RenameEdit';
  FRenameEdit.Text := '';
  FRenameEdit.Parent := FRenameBar;
  FRenameEdit.SetBounds(8, 4, 164, 24);

  FRenameButton := TTyButton.Create(Self);
  FRenameButton.Name := 'RenameButton';
  FRenameButton.Caption := 'Preview';
  FRenameButton.Parent := FRenameBar;
  FRenameButton.SetBounds(180, 3, 84, 26);

  FRenameActions := TTyPanel.Create(Self);
  FRenameActions.Name := 'RenameActions';
  FRenameActions.Caption := '';
  FRenameActions.Parent := Surface;
  FRenameActions.Height := 36;
  FRenameActions.Align := alBottom;

  FRenameCommitButton := TTyButton.Create(Self);
  FRenameCommitButton.Name := 'RenameCommitButton';
  FRenameCommitButton.Caption := 'Commit';
  FRenameCommitButton.Parent := FRenameActions;
  FRenameCommitButton.SetBounds(8, 5, 96, 26);

  FRenameCancelButton := TTyButton.Create(Self);
  FRenameCancelButton.Name := 'RenameCancelButton';
  FRenameCancelButton.Caption := 'Cancel';
  FRenameCancelButton.Parent := FRenameActions;
  FRenameCancelButton.SetBounds(112, 5, 96, 26);

  FRenameMemo := TTyMemo.Create(Self);
  FRenameMemo.Name := 'RenameMemo';
  FRenameMemo.Parent := Surface;
  FRenameMemo.Align := alClient;
  FRenameMemo.Font.Name := 'Consolas';
  FRenameMemo.Font.Size := 10;
  FRenameMemo.ReadOnly := True;
  FRenameMemo.WordWrap := False;
  FRenameMemo.ScrollBars := ssAutoBoth;

  FDesignHost := TTyPanel.Create(Self);
  FDesignHost.Name := 'DesignHost';
  FDesignHost.Caption := '';
  FDesignHost.Parent := Surface;
  FDesignHost.Align := alRight;
  FDesignHost.Width := 380;
  FDesignHost.Visible := False;


  FDesignActions := TTyPanel.Create(Self);
  FDesignActions.Name := 'DesignActions';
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
  FDesignMemo.Align := alClient;
  FDesignMemo.Font.Name := 'Consolas';
  FDesignMemo.Font.Size := 10;
  FDesignMemo.ReadOnly := True;
  FDesignMemo.WordWrap := False;
  FDesignMemo.ScrollBars := ssAutoBoth;

  FDesignView := TTyDesignerView.Create(FDesignMemo);
  FDesignView.RenderEmpty;
  FDebugView := TTyDebugView.Create(FOutputMemo);
  FTestView := TTyTestView.Create(FOutputMemo);
  FDiagView := TTyDiagView.Create(FOutputMemo);
  FExtView := TTyExtView.Create(FOutputMemo);
  FExtSdkView := TTyExtSdkView.Create(FOutputMemo);
  FOpsView := TTyOpsView.Create(FOutputMemo);
  FTestDebugLink := TTyTestDebugLink.Create;

  FCodeHost := TTyPanel.Create(Self);
  FCodeHost.Name := 'CodeHost';
  FCodeHost.Parent := Surface;
  FCodeHost.Align := alClient;


  FEditorTabs := TTyEditorTabs.Create;
  FContextTab := -1;
  FDocumentTabs := TTyTabSet.Create(Self);
  FDocumentTabs.Name := 'DocumentTabs';
  FDocumentTabs.Parent := FCodeHost;
  FDocumentTabs.Align := alTop;
  FDocumentTabs.TabHeight := 35;
  FDocumentTabs.Height := Scale96ToForm(35);
  FDocumentTabs.Top := 0;
  FDocumentTabs.TabsClosable := True;
  FDocumentTabs.OnTabClose := @HandleDocumentPageClose;
  FDocumentTabs.OnChange := @HandleDocumentTabChange;
  FDocumentTabs.OnReorder := @HandleDocumentPageReorder;
  FDocumentTabs.OnMouseUp := @HandleDocumentTabMouseUp;
  FDocumentTabs.Visible := False;
  FEditorToolbar := TTyPanel.Create(Self);
  FEditorToolbar.Name := 'EditorToolbar';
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
  FCodeEditor.OptWrapMode := TATEditorWrapMode.ModeOff;

  FSecondEditor := TATSynEdit.Create(Self);
  FSecondEditor.Name := 'SecondEditor';
  FSecondEditor.Parent := FCodeHost;
  FSecondEditor.Align := alRight;
  FSecondEditor.Width := 360;
  FSecondEditor.Font.Name := 'Consolas';
  FSecondEditor.Font.Size := 10;
  FSecondEditor.OptRulerVisible := False;
  FSecondEditor.OptUnprintedVisible := False;
  FSecondEditor.OptWrapMode := TATEditorWrapMode.ModeOff;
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
  FThirdEditor.OptWrapMode := TATEditorWrapMode.ModeOff;
  FThirdEditor.Visible := False;
  FCodeEditor.OnKeyDown := @HandleCodeEditorKey;
  FSecondEditor.OnKeyDown := @HandleCodeEditorKey;
  FThirdEditor.OnKeyDown := @HandleCodeEditorKey;
  ApplyEditorThemes;
  FSnippetCatalog := TTySnippetCatalog.Create;
  SeedDefaultSnippets(FSnippetCatalog);
  FSnippetKeys := TTySnippetKeyAdapter.Create(FSnippetCatalog);

  FReconcileHost := TTyPanel.Create(Self);
  FReconcileHost.Name := 'ReconcileHost';
  FReconcileHost.Caption := '';
  FReconcileHost.Parent := FCodeHost;
  FReconcileHost.Align := alBottom;
  FReconcileHost.Height := 140;
  FReconcileHost.Visible := False;


  FReconcileMemo := TTyMemo.Create(Self);
  FReconcileMemo.Name := 'ReconcileMemo';
  FReconcileMemo.Parent := FReconcileHost;
  FReconcileMemo.Align := alClient;
  FReconcileMemo.Font.Name := 'Consolas';
  FReconcileMemo.Font.Size := 10;
  FReconcileMemo.ReadOnly := True;
  FReconcileMemo.WordWrap := False;
  FReconcileMemo.ScrollBars := ssAutoBoth;

  FModuleBar := TTyPanel.Create(Self);
  FModuleBar.Name := 'ModuleBar';
  FModuleBar.Caption := '';
  FModuleBar.Parent := FCodeHost;
  FModuleBar.Align := alBottom;
  FModuleBar.Height := Scale96ToForm(30);
  FModuleBar.Visible := False;
  FModuleSwitch := TTySegmented.Create(Self);
  FModuleSwitch.Name := 'ModuleSwitch';
  FModuleSwitch.Parent := FModuleBar;
  FModuleSwitch.Align := alLeft;
  FModuleSwitch.Width := Scale96ToForm(128);
  FModuleSwitch.BorderSpacing.Around := Scale96ToForm(3);
  FModuleSwitch.Items.Add(ModuleViewCodeCaption);
  FModuleSwitch.Items.Add(ModuleViewLfmCaption);
  FModuleSwitch.ItemIndex := 0;
  FModuleSwitch.OnChange := @HandleModuleSwitchChange;
  FModuleSwitch.Visible := False;
  FWelcomeFrame := TTyWelcomeFrame.Create(Self);
  FWelcomeFrame.Name := 'WelcomeFrame';
  FWelcomeFrame.Parent := FCodeHost;
  FWelcomeFrame.Align := alClient;
  FWelcomeFrame.Visible := False;
  FWelcomeFrame.OnOpenFile := @HandleOpenClick;
  FWelcomeFrame.OnNewFromTemplate := @HandleWelcomeTemplateClick;
  FWelcomeFrame.OnOpenRecent := @HandleWelcomeOpenRecent;

  FFindBar := TTyPanel.Create(Self);
  FFindBar.Name := 'FindBar';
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

  FRecoveryHost := TTyPanel.Create(Self);
  FRecoveryHost.Name := 'RecoveryHost';
  FRecoveryHost.Caption := '';
  FRecoveryHost.Parent := FCodeHost;
  FRecoveryHost.Align := alClient;
  FRecoveryHost.Visible := False;

  FRecoveryActions := TTyPanel.Create(Self);
  FRecoveryActions.Name := 'RecoveryActions';
  FRecoveryActions.Caption := '';
  FRecoveryActions.Parent := FRecoveryHost;
  FRecoveryActions.Height := 36;
  FRecoveryActions.Align := alTop;

  FRecoverButton := TTyButton.Create(Self);
  FRecoverButton.Name := 'RecoverButton';
  FRecoverButton.Caption := 'Recover';
  FRecoverButton.Parent := FRecoveryActions;
  FRecoverButton.SetBounds(8, 5, 96, 26);

  FDiscardRecoveryButton := TTyButton.Create(Self);
  FDiscardRecoveryButton.Name := 'DiscardRecoveryButton';
  FDiscardRecoveryButton.Caption := 'Discard';
  FDiscardRecoveryButton.Parent := FRecoveryActions;
  FDiscardRecoveryButton.SetBounds(112, 5, 96, 26);

  FDismissRecoveryButton := TTyButton.Create(Self);
  FDismissRecoveryButton.Name := 'DismissRecoveryButton';
  FDismissRecoveryButton.Caption := 'Not Now';
  FDismissRecoveryButton.Parent := FRecoveryActions;
  FDismissRecoveryButton.SetBounds(216, 5, 96, 26);

  FRecoveryMemo := TTyMemo.Create(Self);
  FRecoveryMemo.Name := 'RecoveryMemo';
  FRecoveryMemo.Parent := FRecoveryHost;
  FRecoveryMemo.Align := alClient;
  FRecoveryMemo.Font.Name := 'Consolas';
  FRecoveryMemo.Font.Size := 10;
  FRecoveryMemo.ReadOnly := True;
  FRecoveryMemo.WordWrap := False;
  FRecoveryMemo.ScrollBars := ssAutoBoth;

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
  FRecoveryView := TTyRecoveryView.Create(FRecoveryMemo);

  EditorView := MakeEditorView(FCodeEditor);
  FOutputView := MakeOutputView(FOutputMemo);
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
  FController := TAppController.Create(EditorView, FOutputView,
    FDialogs, FToolchains,
    TProcessSessionFactory.Create, ShortProductVersion, '', WorkerPath);

  FProjectView := TTyProjectView.Create(FProjectMemo);
  FSearchView := FSearchFrame.View;
  FRenameView := TTyRenameView.Create(FRenameMemo);
  FRenameView.RenderEmpty;
  FCompletionHost := TTyPanel.Create(Self);
  FCompletionHost.Name := 'CompletionHost';
  FCompletionHost.Caption := '';
  FCompletionHost.Parent := FCodeHost;
  FCompletionHost.Align := alNone;
  FCompletionHost.Width := 260;
  FCompletionHost.Height := 160;
  FCompletionHost.Visible := False;

  FCompletionList := TTyListBox.Create(Self);
  FCompletionList.Name := 'CompletionList';
  FCompletionList.Parent := FCompletionHost;
  FCompletionList.Align := alClient;

  FCenterHost := TTyPanel.Create(Self);
  FCenterHost.Name := 'CommandCenterHost';
  FCenterHost.Caption := '';
  FCenterHost.Parent := FCodeHost;
  FCenterHost.Align := alNone;
  FCenterHost.Width := 420;
  FCenterHost.Height := 280;
  FCenterHost.Visible := False;

  FCenterEdit := TTyEdit.Create(Self);
  FCenterEdit.Name := 'CommandCenterEdit';
  FCenterEdit.Caption := '';
  FCenterEdit.Parent := FCenterHost;
  FCenterEdit.Align := alTop;
  FCenterEdit.OnChange := @HandleCenterEditChange;
  FCenterEdit.OnKeyDown := @HandleCenterKey;
  FCenterEdit.OnEnter := @HandleCenterEnter;

  FCenterList := TTyListBox.Create(Self);
  FCenterList.Name := 'CommandCenterList';
  FCenterList.Caption := '';
  FCenterList.Parent := FCenterHost;
  FCenterList.Align := alClient;
  FCenterList.OnDblClick := @HandleCenterInvoke;
  FCenterList.OnKeyDown := @HandleCenterKey;
  FCenterList.OnEnter := @HandleCenterEnter;

  FCenterRegistry := TTyCommandRegistry.Create;
  FCenterEngine := TTyCommandCenter.Create(FCenterRegistry);
  FCenterView := TTyCommandCenterView.Create(
    TTyListBoxCenterSurface.Create(FCenterList));
  RegisterCenterCommands;

  FOperationsHost := TTyPanel.Create(Self);
  FOperationsHost.Name := 'OperationsHost';
  FOperationsHost.Caption := '';
  FOperationsHost.Parent := FCodeHost;
  FOperationsHost.Align := alNone;
  FOperationsHost.Width := 420;
  FOperationsHost.Height := 280;
  FOperationsHost.Visible := False;

  FOperationsList := TTyListBox.Create(Self);
  FOperationsList.Name := 'OperationsList';
  FOperationsList.Caption := '';
  FOperationsList.Parent := FOperationsHost;
  FOperationsList.Align := alClient;
  FOperationsList.OnDblClick := @HandleOperationsInvoke;
  FOperationsList.OnKeyDown := @HandleOperationsKey;

  FOperations := TTyOperationCenter.Create;
  FOperationView := TTyOperationView.Create(
    TTyListBoxOperationSurface.Create(FOperationsList));

  FNotificationsHost := TTyPanel.Create(Self);
  FNotificationsHost.Name := 'NotificationsHost';
  FNotificationsHost.Caption := '';
  FNotificationsHost.Parent := FCodeHost;
  FNotificationsHost.Align := alNone;
  FNotificationsHost.Width := 420;
  FNotificationsHost.Height := 280;
  FNotificationsHost.Visible := False;

  FNotificationsList := TTyListBox.Create(Self);
  FNotificationsList.Name := 'NotificationsList';
  FNotificationsList.Caption := '';
  FNotificationsList.Parent := FNotificationsHost;
  FNotificationsList.Align := alClient;
  FNotificationsList.OnDblClick := @HandleNotificationsInvoke;
  FNotificationsList.OnKeyDown := @HandleNotificationsKey;

  FNotifications := TTyNotificationCenter.Create;
  FNotificationView := TTyNotificationView.Create(
    TTyListBoxNotificationSurface.Create(FNotificationsList));
  FNotificationProducer := TTyNotificationProducer.Create(FNotifications);
  FOpenOperationId := '';
  FOpenOperationKind := aosIdle;

  FToasts := TTyToastCenter.Create;
  FToastCards := TList.Create;
  FClosedToasts := TList.Create;

  FKeybindingsHost := TTyPanel.Create(Self);
  FKeybindingsHost.Name := 'KeybindingsHost';
  FKeybindingsHost.Caption := '';
  FKeybindingsHost.Parent := FCodeHost;
  FKeybindingsHost.Align := alNone;
  FKeybindingsHost.Width := 420;
  FKeybindingsHost.Height := 280;
  FKeybindingsHost.Visible := False;

  FKeybindingsList := TTyListBox.Create(Self);
  FKeybindingsList.Name := 'KeybindingsList';
  FKeybindingsList.Caption := '';
  FKeybindingsList.Parent := FKeybindingsHost;
  FKeybindingsList.Align := alClient;
  FKeybindingsList.OnDblClick := @HandleKeybindingsInvoke;
  FKeybindingsList.OnKeyDown := @HandleKeybindingsKey;

  FKeybindings := TTyKeybindingRegistry.Create;
  FKeybindingView := TTyKeybindingView.Create(
    TTyListBoxKeybindingSurface.Create(FKeybindingsList));
  RegisterKeybindingDefaults;

  KeyPreview := True;
  OnKeyDown := @HandleCompletionKey;
  FCompletionList.OnDblClick := @HandleCompletionCommit;
  FCompletionList.OnExit := @HandleCompletionExit;

  FOutlineView := FOutlineFrame.View;
  TerminalProfiles := TTyShellProfiles.Detect;
  TerminalIndex := TTyShellProfiles.FindByName(TerminalProfiles,
    TerminalProfileCmd);
  if TerminalIndex < 0 then
    TerminalIndex := 0;
  TerminalProfile := TerminalProfiles[TerminalIndex];
  FTerminalTabs := TTyTerminalTabList.Create;
  FTerminalSession := FTerminalTabs.AddSession(TerminalProfile,
    TerminalDefaultCols, TerminalDefaultRows, 0,
    CreateTerminalProvider);
  FTerminalView := tyfpcode.ui.terminalview.TTyTerminalView.Create(FTerminalMemo);
  FTerminalWasOpen := False;
  FTerminalTranscript := '';
  FTerminalView.Render(FTerminalTranscript, False,
    FTerminalSession.SessionLabel);
  FTasksView := TTyTasksView.Create(FTasksMemo);
  FTasksView.Render([]);
  FTasksKey := TasksRevisionKey;
  FSourceControlView := FSourceControlFrame.View;
  FSourceControlView.Render(nil);
  FSourceKey := SourceRevisionKey(nil);
  FTemplateView := TTyTemplateView.Create(FTemplateMemo);
  FTemplateView.RenderEmpty;
  FTemplateKey := TemplateRevisionKey;
  FHelpView := TTyHelpView.Create(FHelpMemo);
  FHelpView.RenderEmpty;
  FHelpKey := HelpRevisionKey;
  FExplorerView := TTyApiExplorerView.Create(FExplorerMemo);
  FExplorerView.RenderEmpty;
  FExplorerKey := ExplorerRevisionKey;
  FFpdocView := TTyFpdocView.Create(FFpdocMemo);
  FFpdocView.RenderEmpty;
  FFpdocKey := FpdocRevisionKey;
  FMergeView := TTyMergeView.Create(FMergeMemo);
  FMergeView.Render(nil);
  FMergeSessionRendered := nil;
  FMergeRenderedText := '';
  FMergeRenderedCount := 0;
  FMergeResultText := FMergeResultMemo.Lines.Text;
  FReconcileView := TTyReconcileView.Create(FReconcileMemo);
  FReconcileKey := ReconcileRevisionKey;
  FSplitKey := SplitRevisionKey;
  FSplitViewsLive := False;
  FSecondCaption := '';
  FThirdCaption := '';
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

  FTasksRunButton.OnClick := @HandleTasksRunClick;
  FTasksRerunButton.OnClick := @HandleTasksRerunClick;
  FTasksOutputButton.OnClick := @HandleTasksOutputClick;
  FTasksNavigateButton.OnClick := @HandleTasksNavigateClick;
  FTasksConfigureButton.OnClick := @HandleTasksConfigureClick;
  FTasksTrustButton.OnClick := @HandleTasksTrustClick;
  FTasksPreviewButton.OnClick := @HandleTasksPreviewClick;
  FTasksHistoryButton.OnClick := @HandleTasksHistoryClick;
  FTasksHooksButton.OnClick := @HandleTasksHooksClick;
  FTasksToolsButton.OnClick := @HandleTasksToolsClick;
  FTasksGroupButton.OnClick := @HandleTasksGroupClick;
  FTasksRunToolButton.OnClick := @HandleTasksRunToolClick;  FTasksStopButton.OnClick := @HandleTasksStopClick;
  FDeployTargetButton.OnClick := @HandleDeployTargetClick;
  FExportPreviewButton.OnClick := @HandleExportPreviewClick;
  FExportCommitButton.OnClick := @HandleExportCommitClick;
  FFindNextButton.OnClick := @HandleFindNextClick;
  FSearchFrame.OnSearch := @HandleSearchClick;
  FRenameButton.OnClick := @HandleRenamePreviewClick;
  FRenameCommitButton.OnClick := @HandleCommitRenameClick;
  FRenameCancelButton.OnClick := @HandleCancelRenameClick;
  FTargetButton.OnClick := @HandleTargetClick;
  FRunProfileButton.OnClick := @HandleRunProfileClick;
  FRecoverButton.OnClick := @HandleRecoverClick;
  FDesignRestartButton.OnClick := @HandleDesignRestartClick;
  FDesignPreviousButton.OnClick := @HandleDesignPreviousClick;
  FDesignSafeButton.OnClick := @HandleDesignSafeClick;
  FDesignEventButton.OnClick := @HandleDesignEventClick;
  FDesignRenameButton.OnClick := @HandleDesignRenameClick;
  FDiscardRecoveryButton.OnClick := @HandleDiscardRecoveryClick;
  FDismissRecoveryButton.OnClick := @HandleDismissRecoveryClick;
  RefreshRecentFiles;
  RefreshRecovery;

  FPollTimer := TTimer.Create(Self);
  FPollTimer.Interval := PollIntervalMs;
  FPollTimer.OnTimer := @HandlePollTimer;
  FPollTimer.Enabled := True;

  FToolMgr := TTyToolWindowManager.Create(Self);
  FToolMgr.Name := 'ToolMgr';
  FToolMgr.OnWindowMoved := @HandleToolWindowMoved;
  FToolWindowsLoading := True;
  FToolImages := TTyLucideImageList.Create(Self);
  FToolImages.Name := 'ToolImages';
  FToolImages.Names.BeginUpdate;
  try
    FToolImages.Names.Add('folder');
    FToolImages.Names.Add('files');
    FToolImages.Names.Add('list-tree');
    FToolImages.Names.Add('search');
    FToolImages.Names.Add('square-pen');
    FToolImages.Names.Add('scroll-text');
    FToolImages.Names.Add('triangle-alert');
    FToolImages.Names.Add('square-terminal');
    FToolImages.Names.Add('list-checks');
    FToolImages.Names.Add('layout-template');
    FToolImages.Names.Add('git-branch');
    FToolImages.Names.Add('git-merge');
    FToolImages.Names.Add('cloud-upload');
    FToolImages.Names.Add('circle-help');
    FToolImages.Names.Add('compass');
    FToolImages.Names.Add('book-open');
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
  ActionsHost := FFilesWin.EnsureActions;
  FilesRefreshButton := TTySpeedButton.Create(Self);
  FilesRefreshButton.Name := 'ExplorerRefreshButton';
  FilesRefreshButton.Caption := '';
  FilesRefreshButton.Parent := ActionsHost;
  FilesRefreshButton.Width := 24;
  FilesRefreshButton.Height := 22;
  FilesRefreshButton.StyleClass := 'ghost';
  FilesRefreshButton.IconFont := TyLucideFont;
  FilesRefreshButton.GlyphName := 'refresh-cw';
  FilesRefreshButton.ShowCaption := False;
  FilesRefreshButton.Hint := FilesRefreshHint;
  FilesRefreshButton.ShowHint := True;
  FilesRefreshButton.AutoSize := False;
  FilesRefreshButton.Constraints.MinWidth := 24;
  FilesRefreshButton.Constraints.MinHeight := 22;
  FilesRefreshButton.OnClick := @HandleFilesRefreshClick;
  FFilesFrame.Parent := FFilesWin;
  FFilesFrame.Align := alClient;
  FOutlineWin := TTyToolWindow.Create(Self);
  FOutlineWin.Name := 'OutlineWin';
  FOutlineWin.Caption := 'Outline';
  FOutlineWin.ImageName := 'list-tree';
  FOutlineWin.Parent := FLeftBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FOutlineWin;
  Placeholder.Align := alClient;
  FProjectWin := TTyToolWindow.Create(Self);
  FProjectWin.Name := 'ProjectWin';
  FProjectWin.Caption := 'Project';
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
  FTemplateWin := TTyToolWindow.Create(Self);
  FTemplateWin.Name := 'TemplateWin';
  FTemplateWin.Caption := 'Templates';
  FTemplateWin.ImageName := 'layout-template';
  FTemplateWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FTemplateWin;
  Placeholder.Align := alClient;
  FMergeWin := TTyToolWindow.Create(Self);
  FMergeWin.Name := 'MergeWin';
  FMergeWin.Caption := 'Merge';
  FMergeWin.ImageName := 'git-merge';
  FMergeWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FMergeWin;
  Placeholder.Align := alClient;
  FDeployWin := TTyToolWindow.Create(Self);
  FDeployWin.Name := 'DeployWin';
  FDeployWin.Caption := 'Deploy';
  FDeployWin.ImageName := 'cloud-upload';
  FDeployWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FDeployWin;
  Placeholder.Align := alClient;
  FHelpWin := TTyToolWindow.Create(Self);
  FHelpWin.Name := 'HelpWin';
  FHelpWin.Caption := 'Help';
  FHelpWin.ImageName := 'circle-help';
  FHelpWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FHelpWin;
  Placeholder.Align := alClient;
  FExplorerWin := TTyToolWindow.Create(Self);
  FExplorerWin.Name := 'ExplorerWin';
  FExplorerWin.Caption := 'API Explorer';
  FExplorerWin.ImageName := 'compass';
  FExplorerWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FExplorerWin;
  Placeholder.Align := alClient;
  FFpdocWin := TTyToolWindow.Create(Self);
  FFpdocWin.Name := 'FpdocWin';
  FFpdocWin.Caption := 'FPDoc';
  FFpdocWin.ImageName := 'book-open';
  FFpdocWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FFpdocWin;
  Placeholder.Align := alClient;
  FRenameWin := TTyToolWindow.Create(Self);
  FRenameWin.Name := 'RenameWin';
  FRenameWin.Caption := 'Refactor Preview';
  FRenameWin.ImageName := 'square-pen';
  FRenameWin.Parent := FBottomBar;
  Placeholder := TTyPanel.Create(Self);
  Placeholder.Caption := '';
  Placeholder.Parent := FRenameWin;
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
  PushTerminalOutput(RawByteString('Terminal (' +
    FTerminalSession.SessionLabel + ')' + TerminalViewClosedSuffix + #13#10));
  FTerminalView.Free;
  FTerminalView := nil;
  FreeAndNil(FTerminalInput);
  FreeAndNil(FTerminalMemo);
  while FSearchWin.ControlCount > 0 do
    FSearchWin.Controls[0].Free;
  FSearchFrame.Parent := FSearchWin;
  FSearchFrame.Align := alClient;
  while FRenameWin.ControlCount > 0 do
    FRenameWin.Controls[0].Free;
  FRenameBar.Parent := FRenameWin;
  FRenameBar.Align := alTop;
  FRenameMemo.Parent := FRenameWin;
  FRenameMemo.Align := alClient;
  FRenameMemo.BringToFront;
  FRenameActions.Parent := FRenameWin;
  FRenameActions.Align := alBottom;
  while FProjectWin.ControlCount > 0 do
    FProjectWin.Controls[0].Free;
  FWorkspaceBar.Parent := FProjectWin;
  FWorkspaceBar.Align := alTop;
  FProjectMemo.Parent := FProjectWin;
  FProjectMemo.Align := alClient;
  FProjectMemo.BringToFront;
  while FOutlineWin.ControlCount > 0 do
    FOutlineWin.Controls[0].Free;
  FOutlineFrame.Parent := FOutlineWin;
  FOutlineFrame.Align := alClient;
  while FOutputWin.ControlCount > 0 do
    FOutputWin.Controls[0].Free;
  FOutputMemo.Parent := FOutputWin;
  FOutputMemo.Align := alClient;
  FOutputMemo.BringToFront;
  while FProblemsWin.ControlCount > 0 do
    FProblemsWin.Controls[0].Free;
  FProblemsHeader.Parent := FProblemsWin;
  FProblemsHeader.Align := alTop;
  FProblemsMemo.Parent := FProblemsWin;
  FProblemsMemo.Align := alClient;
  FProblemsMemo.BringToFront;
  while FTasksWin.ControlCount > 0 do
    FTasksWin.Controls[0].Free;
  FTasksHeader.Parent := FTasksWin;
  FTasksHeader.Align := alTop;
  FTasksNameEdit.Parent := FTasksWin;
  FTasksNameEdit.Align := alBottom;
  FTasksMemo.Parent := FTasksWin;
  FTasksMemo.Align := alClient;
  FTasksMemo.BringToFront;
  while FTemplateWin.ControlCount > 0 do
    FTemplateWin.Controls[0].Free;
  FTemplateHeader.Parent := FTemplateWin;
  FTemplateHeader.Align := alTop;
  FTemplateMemo.Parent := FTemplateWin;
  FTemplateMemo.Align := alClient;
  FTemplateMemo.BringToFront;
  while FMergeWin.ControlCount > 0 do
    FMergeWin.Controls[0].Free;
  FMergeMemo.Parent := FMergeWin;
  FMergeMemo.Align := alClient;
  FMergeMemo.BringToFront;
  FMergeResultMemo.Parent := FMergeWin;
  FMergeResultMemo.Align := alBottom;
  while FDeployWin.ControlCount > 0 do
    FDeployWin.Controls[0].Free;
  FDeployTargetEdit.Parent := FDeployWin;
  FDeployTargetButton.Parent := FDeployWin;
  while FHelpWin.ControlCount > 0 do
    FHelpWin.Controls[0].Free;
  FHelpMemo.Parent := FHelpWin;
  FHelpMemo.Align := alClient;
  FHelpMemo.BringToFront;
  while FExplorerWin.ControlCount > 0 do
    FExplorerWin.Controls[0].Free;
  FExplorerMemo.Parent := FExplorerWin;
  FExplorerMemo.Align := alClient;
  FExplorerMemo.BringToFront;
  while FFpdocWin.ControlCount > 0 do
    FFpdocWin.Controls[0].Free;
  FFpdocMemo.Parent := FFpdocWin;
  FFpdocMemo.Align := alClient;
  FFpdocMemo.BringToFront;
  ApplyLayout;
  if Assigned(FToolMgr) then
    FToolMgr.CaptureDefaultLayout;
  if Assigned(FToolMgr) and Assigned(FSettings) and (FSettings.ToolWindowLayout <> '') then
    FToolMgr.LoadLayoutFromString(FSettings.ToolWindowLayout);
  ApplyLayout;
  ShowRightBarToggle;
  FToolWindowsLoading := False;

  RefreshCommandState;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  Coordinator: TTyOpsShutdown;
  SnapshotsFirst, OwnershipReleased: Boolean;
begin
  Coordinator := TTyOpsShutdown.Create;
  try
    Coordinator.TryClose(FController.Documents.ModifiedCount > 0, False,
      SnapshotsFirst, OwnershipReleased, FShutdownReport);
  finally
    Coordinator.Free;
  end;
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
  FRenameCommitButton.Enabled := FController.PendingRenameValid;
  FRenameCancelButton.Enabled := FController.PendingRenameValid;
  if Assigned(FProblemsScopeCombo) then
  begin
    FProblemsScopeCombo.Enabled := Assigned(FController) and
      Assigned(FController.Project);
    if not FProblemsScopeCombo.Enabled then
    begin
      FProblemsScopeCombo.ItemIndex := 0;
      FProblemsProjectOnly := False;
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
    FNotifications.ActiveCount, FOperations.ActiveCount));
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
  FCenterRegistry.RegisterCommand('workbench.terminal', 'Terminal', 'Workbench');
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
  FCenterRegistry.SetEnabled('workbench.terminal', True, '');
end;

procedure TMainForm.RenderCenter(const AQuery: string);
var
  ApiEntries: TTyCenterCatalogEntries;
  ApiNodes: TTyApiNodes;
  CatalogTemplates: TTyCenterCatalogEntries;
  DesignerComponents: TTyCenterDesignerEntries;
  DesignerForms: TTyCenterDesignerEntries;
  DesignerNode: TTyDesignerStructureNode;
  DesignerNames: TStringList;
  Docs: array of string;
  HelpDocuments: TTyCenterHelpEntries;
  HelpSession: TTyHelpSession;
  HelpSessionAt: Integer;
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
  SetLength(LayoutPages, 10);
  LayoutPages[0].Caption := 'Output';
  LayoutPages[0].PageId := LayoutPageOutput;
  LayoutPages[1].Caption := 'Problems';
  LayoutPages[1].PageId := LayoutPageProblems;
  LayoutPages[2].Caption := 'Terminal';
  LayoutPages[2].PageId := LayoutPageTerminal;
  LayoutPages[3].Caption := 'Tasks';
  LayoutPages[3].PageId := LayoutPageTasks;
  LayoutPages[4].Caption := 'Merge';
  LayoutPages[4].PageId := LayoutPageMerge;
  LayoutPages[5].Caption := 'Deploy';
  LayoutPages[5].PageId := LayoutPageDeploy;
  LayoutPages[6].Caption := 'Template';
  LayoutPages[6].PageId := LayoutPageTemplate;
  LayoutPages[7].Caption := 'Help';
  LayoutPages[7].PageId := LayoutPageHelp;
  LayoutPages[8].Caption := 'Explorer';
  LayoutPages[8].PageId := LayoutPageExplorer;
  LayoutPages[9].Caption := 'Fpdoc';
  LayoutPages[9].PageId := LayoutPageFpdoc;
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
  SetLength(HelpDocuments, 0);
  for HelpSessionAt := 0 to FController.HelpSessionCount - 1 do
  begin
    HelpSession := FController.HelpSession(HelpSessionAt);
    if not Assigned(HelpSession) then
      Continue;
    if not HelpSession.HasActive then
      Continue;
    SetLength(HelpDocuments, Length(HelpDocuments) + 1);
    HelpDocuments[High(HelpDocuments)].SymbolName :=
      HelpSession.Active.SymbolName;
    HelpDocuments[High(HelpDocuments)].SourceId :=
      HelpSession.Active.Source.SourceId;
    HelpDocuments[High(HelpDocuments)].Identity :=
      'help:' + IntToStr(HelpSessionAt) + '|' + HelpSession.Active.SymbolName;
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
    HelpDocuments, SettingEntries, WorkspaceSymbols);
  FCenterView.Render(FCenterItems);
  if FCenterList.Items.Count > 0 then
    FCenterList.ItemIndex := 0;
end;

procedure TMainForm.OpenCommandCenter;
begin
  SyncCenterEnablement;
  FCenterEdit.Text := '';
  RenderCenter('');
  FCenterHadFocus := False;
  FCenterHost.Visible := True;
  FCenterHost.BringToFront;
  if FCenterEdit.CanSetFocus then
    FCenterEdit.SetFocus;
end;

procedure TMainForm.CloseCommandCenter;
begin
  FCenterHadFocus := False;
  FCenterHost.Visible := False;
end;

procedure TMainForm.HandleCenterEnter(Sender: TObject);
begin
  FCenterHadFocus := True;
end;

procedure TMainForm.RefreshCommandCenterFocus;
var
  Holder: TWinControl;
begin
  if not FCenterHost.Visible or not FCenterHadFocus then
    Exit;
  Holder := Screen.ActiveControl;
  if Assigned(Holder) and ((Holder = FCenterHost) or
    FCenterHost.ContainsControl(Holder)) then
    Exit;
  CloseCommandCenter;
end;

procedure TMainForm.HandleToastClosed(Sender: TObject);
begin
  if FClosedToasts.IndexOf(Sender) < 0 then
    FClosedToasts.Add(Sender);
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

function TMainForm.ToastCardCount: Integer;
begin
  Result := FToastCards.Count;
end;

function TMainForm.GetToastCard(AIndex: Integer): tyControls.Notification.TTyNotification;
begin
  Result := tyControls.Notification.TTyNotification(FToastCards[AIndex]);
end;

procedure TMainForm.FilterCommandCenter(const AQuery: string);
begin
  SyncCenterEnablement;
  RenderCenter(AQuery);
  if not FCenterHost.Visible then
  begin
    FCenterHost.Visible := True;
    FCenterHost.BringToFront;
  end;
end;

procedure TMainForm.HandleCenterEditChange(Sender: TObject);
begin
  RenderCenter(FCenterEdit.Text);
end;

procedure TMainForm.RenderOperations;
begin
  FOperationsShown := FOperations.ListOperations;
  FOperationView.Render(FOperations);
  if FOperationsList.Items.Count > 0 then
    FOperationsList.ItemIndex := 0;
end;

procedure TMainForm.OpenOperations;
begin
  RenderOperations;
  FOperationsHost.Visible := True;
  FOperationsHost.BringToFront;
end;

procedure TMainForm.CloseOperations;
begin
  FOperationsHost.Visible := False;
end;

procedure TMainForm.StartOperationForTest(const AKind, ATitle,
  AContext: string);
begin
  FOperations.StartOperation(AKind, ATitle, AContext);
end;

procedure TMainForm.InvokeOperationsForTest;
begin
  HandleOperationsInvoke(Self);
end;

procedure TMainForm.HandleOperationsInvoke(Sender: TObject);
var
  Chosen: TTyOperation;
begin
  if not FOperationsHost.Visible then
    Exit;
  if (FOperationsList.ItemIndex < 0) or
    (FOperationsList.ItemIndex > High(FOperationsShown)) then
    Exit;
  Chosen := FOperationsShown[FOperationsList.ItemIndex];
  FOperations.RequestCancel(Chosen.Id);
  CloseOperations;
end;

procedure TMainForm.HandleOperationsKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if not FOperationsHost.Visible then
    Exit;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    CloseOperations;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    HandleOperationsInvoke(Self);
  end;
end;

procedure TMainForm.RenderNotifications;
begin
  FNotificationsShown := FNotifications.ListNotifications;
  FNotificationView.Render(FNotifications);
  if FNotificationsList.Items.Count > 0 then
    FNotificationsList.ItemIndex := 0;
end;

procedure TMainForm.OpenNotifications;
begin
  RenderNotifications;
  FNotificationsHost.Visible := True;
  FNotificationsHost.BringToFront;
end;

procedure TMainForm.CloseNotifications;
begin
  FNotificationsHost.Visible := False;
end;

procedure TMainForm.PostNotificationForTest(AKind: TTyNotificationKind;
  const ATitle, ADetail, ASource: string);
begin
  FNotifications.Notify(AKind, ATitle, ADetail, ASource);
end;

procedure TMainForm.InvokeNotificationsForTest;
begin
  HandleNotificationsInvoke(Self);
end;

function TMainForm.OperationContextText: string;
begin
  Result := '';
  if Assigned(FController.Project) then
    Result := FController.Project.Path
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
  StoreLayout;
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
  RightItems: array[0..4] of TTyStatusItem = (siCaret, siEncoding,
    siLineEnding, siLanguage, siVersion);
  StatusItemPadding = 18;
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
    if Value = '' then
      Exit;
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)] := AItem;
    Texts.Add(Value);
  end;

  function NaturalWidth(const AText: string): Integer;
  begin
    Result := UTF8Length(AText) * StatusItemCharWidth + StatusItemPadding;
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
      Widths[Index] := NaturalWidth(Texts[Index]);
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
      Shown := Fitted(Texts[Index], Widths[Index]);
      if Panel.Text <> Shown then
        Panel.Text := Shown;
      if Panel.Width <> Widths[Index] then
        Panel.Width := Widths[Index];
    end;
    Panel := FStatusBar.Panels[LeftCount];
    Panel.Text := '';
    Panel.Width := 0;
  finally
    Texts.Free;
  end;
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
  Card.OnClose := @HandleToastClosed;
  FToastCards.Add(Card);
  if Visible then
    Card.Show;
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

procedure TMainForm.HandleNotificationsInvoke(Sender: TObject);
var
  Chosen: TTyNotification;
begin
  if not FNotificationsHost.Visible then
    Exit;
  if (FNotificationsList.ItemIndex < 0) or
    (FNotificationsList.ItemIndex > High(FNotificationsShown)) then
    Exit;
  Chosen := FNotificationsShown[FNotificationsList.ItemIndex];
  FNotifications.Acknowledge(Chosen.Id);
  CloseNotifications;
end;

procedure TMainForm.HandleNotificationsKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if not FNotificationsHost.Visible then
    Exit;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    CloseNotifications;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    HandleNotificationsInvoke(Self);
  end;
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
end;

procedure TMainForm.RenderKeybindings;
var
  CommandIds: TTyShippedCommands;
begin
  ShippedCommandIds(CommandIds);
  FKeybindingView.Render(FKeybindings, CommandIds);
  if FKeybindingsList.Items.Count > 0 then
    FKeybindingsList.ItemIndex := 0;
end;

procedure TMainForm.OpenKeybindings;
begin
  RenderKeybindings;
  FKeybindingsHost.Visible := True;
  FKeybindingsHost.BringToFront;
end;

procedure TMainForm.CloseKeybindings;
begin
  FKeybindingsHost.Visible := False;
end;

procedure TMainForm.RegisterKeybindingForTest(const ACommandId, AChord,
  AWhen, APlatform: string; APriority: Integer; const ASource: string);
begin
  FKeybindings.RegisterBinding(ACommandId, AChord, AWhen, APlatform,
    APriority, ASource);
end;

procedure TMainForm.InvokeKeybindingsForTest;
begin
  HandleKeybindingsInvoke(Self);
end;

procedure TMainForm.HandleKeybindingsInvoke(Sender: TObject);
begin
  if not FKeybindingsHost.Visible then
    Exit;
  RenderKeybindings;
  CloseKeybindings;
end;

procedure TMainForm.HandleKeybindingsKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if not FKeybindingsHost.Visible then
    Exit;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    CloseKeybindings;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    HandleKeybindingsInvoke(Self);
  end;
end;

procedure TMainForm.HandleCenterInvoke(Sender: TObject);
var
  Chosen: TTyCenterItem;
  DesignerNode: TTyDesignerStructureNode;
  ExplorerError: string;
  TemplateError: string;
begin
  if not FCenterHost.Visible then
    Exit;
  if (FCenterList.ItemIndex < 0) or
    (FCenterList.ItemIndex > High(FCenterItems)) then
    Exit;
  Chosen := FCenterItems[FCenterList.ItemIndex];
  if not Chosen.Enabled then
    Exit;
  if Chosen.Kind = cikDocumentSymbol then
  begin
    OpenDocument(Chosen.Id);
    FController.NavigateTo(Chosen.Line, Chosen.Column);
    CloseCommandCenter;
    Exit;
  end;
  if (Chosen.Kind = cikProject) or (Chosen.Kind = cikPackage) then
  begin
    OpenDocument(Chosen.Id);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind = cikTemplate then
  begin
    FController.SelectTemplate(Chosen.Id, TemplateError);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind = cikApiMember then
  begin
    FController.OpenExplorerMember(Chosen.Id, ExplorerError);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind = cikWorkspaceSymbol then
  begin
    FController.OpenExplorerMember(Chosen.Title, ExplorerError);
    CloseCommandCenter;
    Exit;
  end;
  if (Chosen.Kind = cikForm) or (Chosen.Kind = cikComponent) then
  begin
    if Assigned(FDesignerSelection) and Assigned(FDesignerStructure) and
      FDesignerStructure.FindByName(Chosen.Id, DesignerNode) then
      FDesignerSelection.SetSingle(Chosen.Id, 'center');
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind = cikLayout then
  begin
    SelectBottomPage(Chosen.Id);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind = cikTest then
  begin
    SelectBottomPage(LayoutPageOutput);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind = cikHelp then
  begin
    SelectBottomPage(LayoutPageHelp);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind = cikSetting then
  begin
    OpenDocument(FSettings.Path);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Kind <> cikCommand then
  begin
    OpenDocument(Chosen.Id);
    CloseCommandCenter;
    Exit;
  end;
  if Chosen.Id = 'workbench.open' then
    HandleOpenClick(Self)
  else if Chosen.Id = 'workbench.save' then
    HandleSaveClick(Self)
  else if Chosen.Id = 'workbench.build' then
    HandleBuildClick(Self)
  else if Chosen.Id = 'workbench.run' then
    HandleRunClick(Self)
  else if Chosen.Id = 'workbench.stop' then
    HandleStopClick(Self)
  else if Chosen.Id = 'workbench.startcenter' then
    HandleStartCenterClick(Self)
  else if Chosen.Id = 'workbench.bindtoolchain' then
    HandleBindToolchainClick(Self)
  else if Chosen.Id = 'workbench.find' then
    HandleFindClick(Self)
  else if Chosen.Id = 'workbench.complete' then
    HandleCompleteClick(Self)
  else if Chosen.Id = 'workbench.definition' then
    HandleDefinitionClick(Self)
  else if Chosen.Id = 'workbench.references' then
    HandleReferencesClick(Self)
  else if Chosen.Id = 'workbench.terminal' then
    HandleTerminalClick(Self)
  else
    Exit;
  CloseCommandCenter;
end;

procedure TMainForm.HandleCenterKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if not FCenterHost.Visible then
    Exit;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    CloseCommandCenter;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    HandleCenterInvoke(Self);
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
    FOutputMemo.Lines.Add(Format(MainFormCommandLineMissingFormat, [APath]));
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
    FProjectView.RenderWorkspaceWithGenerations(FController.Project,
      FController.Graph, Findings, Generations);
  end;
  RefreshWorkspaceSelectors;
end;

procedure TMainForm.RefreshWorkspaceSelectors;
var
  GroupIndex, Index, ProfileIndex, StartupIndex: Integer;
  ProfileName, Reason: string;
  StartupPath: string;
  Store: TTyLaunchProfileStore;
begin
  if not Assigned(FConfigCombo) then
    Exit;
  if not Assigned(FStartupCombo) then
    Exit;
  if not Assigned(FToolchainCombo) then
    Exit;
  if not Assigned(FProfileCombo) then
    Exit;
  FRefreshingWorkspace := True;
  try
    FConfigCombo.Items.BeginUpdate;
    try
      FConfigCombo.Items.Clear;
      FConfigCombo.Items.Add('(Project default)');
      if Assigned(FController.Project) then
        for Index := 0 to FController.Project.BuildModeCount - 1 do
          FConfigCombo.Items.Add(FController.Project.BuildModes[Index].Name);
    finally
      FConfigCombo.Items.EndUpdate;
    end;
    FConfigCombo.ItemIndex := 0;
    if Assigned(FController.Project) and
      (FController.ActiveConfiguration <> '') then
      for Index := 0 to FController.Project.BuildModeCount - 1 do
        if FController.Project.BuildModes[Index].Name =
          FController.ActiveConfiguration then
          FConfigCombo.ItemIndex := Index + 1;
    FConfigCombo.Enabled := Assigned(FController.Project) and
      (FController.Project.BuildModeCount > 0);
    FStartupCombo.Items.BeginUpdate;
    try
      FStartupCombo.Items.Clear;
      for GroupIndex := 0 to FController.Graph.GroupCount - 1 do
        for Index := 0 to
          FController.Graph.Groups[GroupIndex].TargetCount - 1 do
          FStartupCombo.Items.Add(
            FController.Graph.Groups[GroupIndex].Targets[Index].Path);
      if Assigned(FController.Project) then
        FStartupCombo.Items.Add(FController.Project.Path);
      if FController.StartupProjectPath <> '' then
      begin
        StartupIndex := FStartupCombo.Items.IndexOf(
          FController.StartupProjectPath);
        if StartupIndex < 0 then
        begin
          FStartupCombo.Items.Add(FController.StartupProjectPath);
          StartupIndex := FStartupCombo.Items.Count - 1;
        end;
      end
      else
        StartupIndex := -1;
    finally
      FStartupCombo.Items.EndUpdate;
    end;
    StartupPath := FController.StartupProjectPath;
    if StartupPath = '' then
      StartupPath := FController.ActiveBuildContext.ProjectPath;
    FStartupCombo.ItemIndex :=
      FStartupCombo.Items.IndexOf(StartupPath);
    FStartupCombo.Enabled := FStartupCombo.Items.Count > 1;
    FToolchainCombo.Items.BeginUpdate;
    try
      FToolchainCombo.Items.Clear;
      if Assigned(FStartCenterModel) then
        for Index := 0 to FStartCenterModel.Registry.Count - 1 do
          FToolchainCombo.Items.Add(FStartCenterModel.Registry[Index].Id);
      if FController.ActiveBuildContext.ToolchainId <> '' then
      begin
        StartupIndex := FToolchainCombo.Items.IndexOf(
          FController.ActiveBuildContext.ToolchainId);
        if StartupIndex < 0 then
        begin
          FToolchainCombo.Items.Add(
            FController.ActiveBuildContext.ToolchainId);
          StartupIndex := FToolchainCombo.Items.Count - 1;
        end;
      end;
    finally
      FToolchainCombo.Items.EndUpdate;
    end;
    FToolchainCombo.ItemIndex := FToolchainCombo.Items.IndexOf(
      FController.ActiveBuildContext.ToolchainId);
    FToolchainCombo.Enabled := FToolchainCombo.Items.Count > 1;
    FProfileCombo.Items.BeginUpdate;
    try
      FProfileCombo.Items.Clear;
      if FWorkspace.IsOpen then
      begin
        Store := TTyLaunchProfileStore.Create(
          LaunchProfileSidecarPath(FWorkspace.Root));
        try
          if Store.Load(Reason) then
            for Index := 0 to Store.Count - 1 do
              FProfileCombo.Items.Add(Store.Profiles[Index].Name);
        finally
          Store.Free;
        end;
      end;
      if FController.ActiveProfileName <> '' then
      begin
        ProfileIndex := FProfileCombo.Items.IndexOf(
          FController.ActiveProfileName);
        if ProfileIndex < 0 then
        begin
          FProfileCombo.Items.Add(FController.ActiveProfileName);
          ProfileIndex := FProfileCombo.Items.Count - 1;
        end;
      end;
    finally
      FProfileCombo.Items.EndUpdate;
    end;
    if FController.ActiveProfileName <> '' then
    begin
      ProfileName := FController.ActiveProfileName;
      FProfileCombo.ItemIndex := FProfileCombo.Items.IndexOf(ProfileName);
    end
    else
      FProfileCombo.ItemIndex := -1;
    FProfileCombo.Enabled := FProfileCombo.Items.Count > 1;
  finally
    FRefreshingWorkspace := False;
  end;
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
    (((Line[Scan] >= 'a') and (Line[Scan] <= 'z')) or
     ((Line[Scan] >= 'A') and (Line[Scan] <= 'Z')) or
     ((Line[Scan] >= '0') and (Line[Scan] <= '9')) or
     (Line[Scan] = '_')) do
    Dec(Scan);
  if Caret > Scan then
    Result := string(Copy(Line, Scan + 1, Caret - Scan));
end;

procedure TMainForm.HandleCompletionCommit(Sender: TObject);
begin
  CommitCompletion;
end;

procedure TMainForm.HandleCompletionExit(Sender: TObject);
begin
  FCompletionDismiss := True;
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
    FOutputMemo.Lines.Add(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.GoToDefinition(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1);
end;

procedure TMainForm.HandleReferencesClick(Sender: TObject);
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    FOutputMemo.Lines.Add(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.RequestReferences(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1);
end;

procedure TMainForm.HandleSearchClick(Sender: TObject);
begin
  FLastSearchReport := FController.SearchWorkspace(
    UnicodeString(FSearchFrame.QueryEdit.Text), FSearchFrame.Options);
  FSearchView.Render(FLastSearchReport,
    UnicodeString(FSearchFrame.QueryEdit.Text));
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
  RevealSideWindow(FSearchWin, FSearchFrame.QueryEdit);
  FSearchFrame.QueryEdit.SelectAll;
end;

procedure TMainForm.HandleRenamePreviewClick(Sender: TObject);
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    FOutputMemo.Lines.Add(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.RequestRename(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1, UnicodeString(FRenameEdit.Text));
end;

procedure TMainForm.HandleCommitRenameClick(Sender: TObject);
var
  Reason: string;
begin
  if not FController.CommitRename(Reason) then
    FDialogs.ReportMessage(Reason)
  else
  begin
    FRenameView.RenderEmpty;
    RefreshDocumentStrip;
    RefreshCommandState;
  end;
end;

procedure TMainForm.HandleCancelRenameClick(Sender: TObject);
begin
  FController.CancelRename;
  FRenameView.RenderEmpty;
  RefreshCommandState;
end;

procedure TMainForm.HandleConfigChange(Sender: TObject);
begin
  if FRefreshingWorkspace then
    Exit;
  if not Assigned(FConfigCombo) then
    Exit;
  if FConfigCombo.ItemIndex <= 0 then
    FController.SetActiveConfiguration('')
  else
    FController.SetActiveConfiguration(
      FConfigCombo.Items[FConfigCombo.ItemIndex]);
  RefreshCommandState;
end;

procedure TMainForm.HandleStartupChange(Sender: TObject);
begin
  if FRefreshingWorkspace then
    Exit;
  if not Assigned(FStartupCombo) then
    Exit;
  if (FStartupCombo.ItemIndex < 0) or
    (FStartupCombo.ItemIndex >= FStartupCombo.Items.Count) then
    Exit;
  FController.SetStartupProject(
    FStartupCombo.Items[FStartupCombo.ItemIndex]);
  RefreshCommandState;
end;

procedure TMainForm.HandleToolchainChange(Sender: TObject);
begin
  if FRefreshingWorkspace then
    Exit;
  if not Assigned(FToolchainCombo) then
    Exit;
  if not Assigned(FStartCenterModel) then
    Exit;
  if (FToolchainCombo.ItemIndex < 0) or
    (FToolchainCombo.ItemIndex >= FToolchainCombo.Items.Count) then
    Exit;
  FStartCenterModel.BindDefaultToolchain(
    FToolchainCombo.Items[FToolchainCombo.ItemIndex]);
  RefreshCommandState;
end;

procedure TMainForm.HandleProfileChange(Sender: TObject);
begin
  if FRefreshingWorkspace then
    Exit;
  if not Assigned(FProfileCombo) then
    Exit;
  if (FProfileCombo.ItemIndex < 0) or
    (FProfileCombo.ItemIndex >= FProfileCombo.Items.Count) then
    Exit;
  FController.SetActiveProfile(
    FProfileCombo.Items[FProfileCombo.ItemIndex]);
  RefreshCommandState;
end;

procedure TMainForm.HandleProfileSelectForTest(const AName: string);
begin
  FController.SetActiveProfile(AName);
  RefreshCommandState;
end;

procedure TMainForm.HandleTargetClick(Sender: TObject);
var
  Target: TTyBuildTarget;
begin
  Target := Default(TTyBuildTarget);
  Target.TargetCpu := Trim(FTargetCpuEdit.Text);
  Target.TargetOs := Trim(FTargetOsEdit.Text);
  FController.SetActiveTarget(Target);
  RefreshCommandState;
end;

procedure TMainForm.HandleRunProfileClick(Sender: TObject);
var
  Profile: TTyLaunchProfile;
  ProfileName, Reason: string;
  Store: TTyLaunchProfileStore;
begin
  if not FWorkspace.IsOpen then
  begin
    FDialogs.ReportMessage(
      'Open a project or file before running a launch profile.');
    Exit;
  end;
  ProfileName := Trim(FProfileEdit.Text);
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
      FDialogs.ReportMessage(
        'No launch profile names ' + ProfileName +
        ' in ' + Store.Path);
      Exit;
    end;
    FController.SetActiveProfile(Profile.Name);
    FController.RunProfile(Profile, FController.Graph);
  finally
    Store.Free;
  end;
  RefreshCommandState;
end;

procedure TMainForm.HideCompletion;
begin
  if not Assigned(FCompletionHost) then
    Exit;
  FCompletionHost.Visible := False;
  FCompletionPrefix := '';
  FCompletionDismiss := False;
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.ShowCompletion(const AItems: TTyLangItems);
var
  Anchor: TATPoint;
  Index: Integer;
begin
  if not Assigned(FCompletionHost) then
    Exit;
  FCompletionList.Items.BeginUpdate;
  try
    FCompletionList.Items.Clear;
    for Index := 0 to High(AItems) do
      FCompletionList.Items.Add(AItems[Index].Text);
  finally
    FCompletionList.Items.EndUpdate;
  end;
  if FCompletionList.Items.Count = 0 then
  begin
    HideCompletion;
    Exit;
  end;
  FCompletionList.ItemIndex := 0;
  if FCodeEditor.Carets.Count > 0 then
  begin
    Anchor := FCodeEditor.CaretPosToClientPos(
      Point(FCodeEditor.Carets[0].PosX, FCodeEditor.Carets[0].PosY));
    FCompletionHost.Left := FCodeEditor.Left + Anchor.X;
    FCompletionHost.Top := FCodeEditor.Top + Anchor.Y + 18;
  end;
  FCompletionHost.Visible := True;
  FCompletionHost.BringToFront;
  if FCompletionList.CanSetFocus then
    FCompletionList.SetFocus;
end;

procedure TMainForm.CommitCompletion;
var
  Chosen: string;
begin
  if not Assigned(FCompletionHost) or not FCompletionHost.Visible then
    Exit;
  if FCompletionList.ItemIndex < 0 then
    Exit;
  Chosen := FCompletionList.Items[FCompletionList.ItemIndex];
  if Length(Chosen) > Length(FCompletionPrefix) then
    FCodeEditor.TextInsertAtCarets(
      UnicodeString(Copy(Chosen, Length(FCompletionPrefix) + 1,
        Length(Chosen))), False, False, False);
  FCompletionDismiss := True;
end;

procedure TMainForm.RequestCompletion;
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    FOutputMemo.Lines.Add(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FCompletionPrefix := IdentifierPrefixAt(FCodeEditor);
  FController.RequestCompletion(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1, FCompletionPrefix);
end;

procedure TMainForm.HandleCompletionKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) and (Shift = []) and FCenterHost.Visible then
  begin
    Key := 0;
    CloseCommandCenter;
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
    RevealSideWindow(FSourceControlWin, FSourceControlFrame.MessageMemo);
    Exit;
  end;
  if (Key = VK_E) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    RevealSideWindow(FFilesWin, FFilesFrame.FilesTree);
    Exit;
  end;
  if (Key = VK_P) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    OpenCommandCenter;
    Exit;
  end;
  if (Key = VK_F12) and (Shift = []) and (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkModule) then
  begin
    Key := 0;
    if FEditorTabs[FEditorTabs.Active].View = mvCode then
      ShowModuleView(mvLfm)
    else
      ShowModuleView(mvCode);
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
  if (ssCtrl in Shift) and ((Key = VK_SPACE) or (Key = VK_J)) then
  begin
    Key := 0;
    RequestCompletion;
    Exit;
  end;
  if not Assigned(FCompletionHost) or not FCompletionHost.Visible then
    Exit;
  case Key of
    VK_ESCAPE:
      begin
        Key := 0;
        FCompletionDismiss := True;
      end;
    VK_UP:
      begin
        Key := 0;
        if FCompletionList.ItemIndex > 0 then
          FCompletionList.ItemIndex := FCompletionList.ItemIndex - 1;
      end;
    VK_DOWN:
      begin
        Key := 0;
        if FCompletionList.ItemIndex < FCompletionList.Items.Count - 1 then
          FCompletionList.ItemIndex := FCompletionList.ItemIndex + 1;
      end;
    VK_RETURN, VK_TAB:
      begin
        Key := 0;
        CommitCompletion;
      end;
  end;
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

procedure TMainForm.HandleProjectActivate(Sender: TObject);
var
  UnitPath: string;
begin
  if not Assigned(FProjectView) or not Assigned(FProjectMemo) then
    Exit;
  if not FProjectView.TryPathForRow(FProjectMemo.CaretLine, UnitPath) then
    Exit;
  OpenDocument(UnitPath);
end;

procedure TMainForm.AfterProjectOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
  FSettings.NoteRecentFile(ExpandFileName(APath));
  FSettings.Save;
  RefreshRecentFiles;
  ShowStartCenter(False);
end;

procedure TMainForm.AfterGroupOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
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
  if Assigned(FSession) then
  begin
    FSession.Capture(FController.Documents);
    FSession.Save;
  end;
  ShowStartCenter(False);
  TryAutoOpenDesigner(APath);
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
    if Tab.Kind = etkWelcome then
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
        else
          FEditorTabs.SetView(TabIndex, mvCode);
      end;
    end;
  end;
end;

function TMainForm.TabModified(AIndex: Integer): Boolean;
var
  Tab: TTyEditorTab;
  DocumentIndex: Integer;
begin
  Result := False;
  Tab := FEditorTabs[AIndex];
  DocumentIndex := FController.Documents.IndexOfPath(Tab.Path);
  if (DocumentIndex >= 0) and FController.Documents[DocumentIndex].Modified then
    Exit(True);
  if Tab.FormPath <> '' then
  begin
    DocumentIndex := FController.Documents.IndexOfPath(Tab.FormPath);
    Result := (DocumentIndex >= 0) and FController.Documents[DocumentIndex].Modified;
  end;
end;

procedure TMainForm.RefreshDocumentStrip;
var
  Captions: TStringList;
  Index: Integer;
begin
  if not Assigned(FDocumentTabs) or not Assigned(FController) then
    Exit;
  SyncEditorTabs;
  if FEditorTabs.Count = 0 then
    FEditorTabs.OpenWelcome;
  Captions := TStringList.Create;
  FDocumentTabsBusy := True;
  try
    for Index := 0 to FEditorTabs.Count - 1 do
      Captions.Add(FEditorTabs.Caption(Index, TabModified(Index)));
    if FDocumentTabs.Tabs.Text <> Captions.Text then
      FDocumentTabs.Tabs.Assign(Captions);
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

procedure TMainForm.HandleModuleSwitchChange(Sender: TObject);
begin
  if FDocumentTabsBusy then
    Exit;
  ShowModuleView(TTyModuleView(FModuleSwitch.ItemIndex));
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
  RefreshDocumentStrip;
  RefreshCommandState;
end;

function TMainForm.WelcomeTabActive: Boolean;
begin
  Result := Assigned(FEditorTabs) and (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkWelcome);
end;

procedure TMainForm.ShowActiveTabBody;
var
  WelcomeActive, ModuleActive, SplitAtLimit: Boolean;
begin
  if not Assigned(FWelcomeFrame) then
    Exit;
  WelcomeActive := (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkWelcome);
  if FWelcomeFrame.Visible <> WelcomeActive then
  begin
    FWelcomeFrame.Visible := WelcomeActive;
    if WelcomeActive then
      FWelcomeFrame.BringToFront;
  end;
  if FCodeEditor.Visible = WelcomeActive then
    FCodeEditor.Visible := not WelcomeActive;
  ModuleActive := (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkModule);
  if FEditorToolbar.Visible <> ((FEditorTabs.Active >= 0) and not WelcomeActive) then
    FEditorToolbar.Visible := (FEditorTabs.Active >= 0) and not WelcomeActive;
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
  if FModuleBar.Visible <> ModuleActive then
  begin
    FModuleBar.Visible := ModuleActive;
    FModuleSwitch.Visible := ModuleActive;
  end;
  if ModuleActive and
    (FModuleSwitch.ItemIndex <> Ord(FEditorTabs[FEditorTabs.Active].View)) then
  begin
    FDocumentTabsBusy := True;
    try
      FModuleSwitch.ItemIndex := Ord(FEditorTabs[FEditorTabs.Active].View);
    finally
      FDocumentTabsBusy := False;
    end;
  end;
  if WelcomeActive then
  begin
    FSecondEditor.Visible := False;
    FThirdEditor.Visible := False;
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

procedure TMainForm.HandleTabMenuCopyPath(Sender: TObject);
begin
  if (FContextTab >= 0) and (FContextTab < FEditorTabs.Count) then
    Clipboard.AsText := FEditorTabs.ShownPath(FContextTab);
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
  I: Integer;
  Pending: Integer;
begin
  if not FWorkspace.IsOpen then
  begin
    FRecoveryHost.Visible := False;
    Exit;
  end;
  FRecoveryModel.Scan(FWorkspace.StateDirectory, FWorkspace.Id);
  Pending := 0;
  for I := 0 to FRecoveryModel.RowCount - 1 do
    if FRecoveryModel[I].NeedsAction then
      Inc(Pending);
  FStartCenterModel.SetRecoveryCount(Pending);
  FRecoveryHost.Visible := (Pending > 0) and not FRecoveryDismissed;
  if FRecoveryHost.Visible then
    FRecoveryView.Render(FRecoveryModel.RowsArray);
end;

procedure TMainForm.HandleRecoverClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := 0;
  while Index < FRecoveryModel.RowCount do
    if not FRecoveryModel.Recover(Index, FController.Documents) then
      Inc(Index);
  FController.ActivateDocument(FController.Documents.ActiveIndex);
  RefreshDocumentStrip;
  RefreshCommandState;
  FRecoveryPending := True;
end;

procedure TMainForm.HandleDiscardRecoveryClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := 0;
  while Index < FRecoveryModel.RowCount do
    if not FRecoveryModel.Discard(Index) then
      Inc(Index);
  FRecoveryPending := True;
end;

procedure TMainForm.HandleDismissRecoveryClick(Sender: TObject);
begin
  FRecoveryDismissed := True;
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
  SelectBottomPage(LayoutPageTemplate);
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
  if not Assigned(FWelcomeFrame) or not Assigned(FStartCenterModel) then
    Exit;
  Key := IntToStr(FStartCenterModel.Revision) + '|' +
    ProductThemeName(ActiveProductTheme);
  for Index := 0 to High(FWelcomeRecent) do
    Key := Key + '|' + FWelcomeRecent[Index];
  if Key = FWelcomeKey then
    Exit;
  FWelcomeKey := Key;
  Facts := Default(TTyWelcomeFacts);
  Facts.Version := TyFPCodeVersion;
  Facts.RecentPaths := Copy(FWelcomeRecent, 0, Length(FWelcomeRecent));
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

procedure TMainForm.HandleStartCenterClick(Sender: TObject);
begin
  ShowStartCenter(True);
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
  begin
    if (FOpenOperationKind = aosBuilding) and (FOpenOperationId <> '') then
      FProblems.RetireOperation(FOpenOperationId);
    FOpenOperationKind := aosBuilding;
    FOpenOperationId := FOperations.StartOperation('build', 'Build',
      OperationContextText);
    RenderOperations;
  end;
  RefreshCommandState;
end;

procedure TMainForm.HandleRunClick(Sender: TObject);
begin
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
  FController.Stop;
  RefreshCommandState;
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
    FOutputMemo.Lines.Add(ErrorText);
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
      FOutputMemo.Lines.Add(ErrorText);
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

procedure TMainForm.HandleTerminalInputKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key <> VK_RETURN then
    Exit;
  if not Assigned(FTerminalInput) then
    Exit;
  if not FTerminalSession.IsOpen then
    Exit;
  Key := 0;
  FTerminalSession.WriteInput(UTF8String(FTerminalInput.Text) + #10);
  FTerminalInput.Text := '';
  RefreshTerminal;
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
  if Assigned(FOutputView) then
    FOutputView.AppendLine(Report)
  else if Assigned(FOutputMemo) then
    FOutputMemo.Lines.Add(Report);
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

function TMainForm.TasksRevisionKey: string;
var
  DepIndex: Integer;
  Deps: string;
  Entry: TTyTaskHistoryEntry;
  Found: Boolean;
  Index: Integer;
  Run: TTyTaskRun;
begin
  Result := IntToStr(FController.TaskRunCount);
  for Index := 0 to FController.TaskRunCount - 1 do
  begin
    Run := FController.TaskRuns[Index];
    Found := FController.LastTaskResultFor(Run.Task.Name, Entry);
    Deps := '';
    for DepIndex := 0 to High(Run.Task.DependsOn) do
    begin
      if Deps <> '' then
        Deps := Deps + ',';
      Deps := Deps + Run.Task.DependsOn[DepIndex];
    end;
    Result := Result + '|' + Run.Task.Name + ':' +
      BoolToStr(Run.Running, True) + ':' +
      BoolToStr(Run.ExitObserved, True) + ':' + IntToStr(Run.ExitCode) +
      ':' + BoolToStr(FController.IsTaskTrusted(Run.Task), True) +
      ':' + BoolToStr(Found, True) + ':' + IntToStr(Entry.ExitCode) +
      ':' + IntToStr(Ord(Entry.Outcome)) + ':' + Deps;
  end;
end;

function TMainForm.SourceRevisionKey(
  ASnapshot: TTyRepositorySnapshot): string;
begin
  if not Assigned(ASnapshot) then
    Exit('none');
  Result := string(ASnapshot.Branch) + '|' +
    ASnapshot.IndexGeneration + '|' + ASnapshot.ScanGeneration + '|' +
    IntToStr(ASnapshot.Ahead) + '|' + IntToStr(ASnapshot.Behind);
end;

procedure TMainForm.UpdateSourceRefresh;
var
  NowTick: QWord;
  Root: string;
begin
  Root := '';
  if FWorkspace.IsOpen then
    Root := FWorkspace.Root;
  if Root = '' then
  begin
    FSourceRefresh.Free;
    FSourceRefresh := nil;
    FSourceRefreshDoneTick := 0;
    Exit;
  end;
  if Assigned(FSourceRefresh) and
    not SameText(FSourceRefresh.Root, Root) then
  begin
    FSourceRefresh.Free;
    FSourceRefresh := nil;
    FSourceRefreshDoneTick := 0;
  end;
  if not Assigned(FSourceRefresh) then
    FSourceRefresh := TTySnapshotRefresh.Create(
      TProcessSessionFactory.Create, Root,
      FController.RepositoryRegistry.GitExecutable);
  FSourceRefresh.Poll;
  if FSourceRefresh.Phase = srpIdle then
    FSourceRefresh.Start
  else if FSourceRefresh.Phase = srpComplete then
  begin
    NowTick := GetTickCount64;
    if FSourceRefreshDoneTick = 0 then
      FSourceRefreshDoneTick := NowTick
    else if NowTick - FSourceRefreshDoneTick >=
      SourceRefreshIntervalMs then
    begin
      FSourceRefreshDoneTick := 0;
      FSourceRefresh.Start;
    end;
  end;
end;

procedure TMainForm.HandleTasksRunClick(Sender: TObject);
var
  ErrorText: string;
begin
  if Trim(FTasksNameEdit.Text) = '' then
    Exit;
  FController.RunTask(Trim(FTasksNameEdit.Text), ErrorText);
  RefreshTasks;
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksRerunClick(Sender: TObject);
var
  ErrorText: string;
begin
  if Trim(FTasksNameEdit.Text) = '' then
    Exit;
  FController.RerunTask(Trim(FTasksNameEdit.Text), ErrorText);
  RefreshTasks;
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

procedure TMainForm.HandleTasksGroupClick(Sender: TObject);
var
  Counts: TTyTaskCountArray;
  GroupName: string;
  Groups: TTyTaskNameArray;
  Members: TTyTaskArray;
begin
  GroupName := Trim(FTasksNameEdit.Text);
  if GroupName = '' then
  begin
    FController.DeclaredTaskGroups(Groups, Counts);
    FTasksView.RenderGroups(Groups, Counts);
    RefreshCommandState;
    Exit;
  end;
  Members := FController.TasksInGroup(GroupName);
  if Length(Members) = 0 then
  begin
    FDialogs.ReportMessage(TaskGroupUnknownPrefix + GroupName);
    Exit;
  end;
  FTasksView.RenderGroup(GroupName, Members);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksRunToolClick(Sender: TObject);
var
  ErrorText: string;
begin
  if Trim(FTasksNameEdit.Text) = '' then
    Exit;
  FController.RunExternalTool(Trim(FTasksNameEdit.Text), ErrorText);
  RefreshTasks;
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
  TaskName := Trim(FTasksNameEdit.Text);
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
var
  TaskName: string;
begin
  TaskName := Trim(FTasksNameEdit.Text);
  if TaskName = '' then
    Exit;
  FController.NavigateTaskDiagnostic(TaskName, 0);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksConfigureClick(Sender: TObject);
var
  Task: TTyTask;
  TaskName: string;
begin
  TaskName := Trim(FTasksNameEdit.Text);
  if TaskName = '' then
    Exit;
  if not FController.TryFindTask(TaskName, Task) then
  begin
    FDialogs.ReportMessage(TaskUnknownPrefix + TaskName);
    Exit;
  end;
  FTasksView.RenderDefinition(Task);
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksTrustClick(Sender: TObject);
var
  Task: TTyTask;
  TaskName: string;
begin
  TaskName := Trim(FTasksNameEdit.Text);
  if TaskName = '' then
    Exit;
  if not FController.TryFindTask(TaskName, Task) then
  begin
    FDialogs.ReportMessage(TaskUnknownPrefix + TaskName);
    Exit;
  end;
  FTasksView.RenderTrust(Task, FController.IsTaskTrusted(Task));
  RefreshCommandState;
end;

procedure TMainForm.HandleTasksPreviewClick(Sender: TObject);
var
  ErrorText: string;
  Preview: TTyTaskPreview;
  TaskName: string;
begin
  TaskName := Trim(FTasksNameEdit.Text);
  if TaskName = '' then
    Exit;
  if not FController.PreviewTaskPlan(TaskName, Preview, ErrorText) then
    Exit;
  FTasksView.RenderPreview(Preview);
  RefreshCommandState;
end;

procedure TMainForm.HandleExportPreviewClick(Sender: TObject);
var
  ErrorText: string;
  Plan: TTyGenerationPlan;
  ProjectRoot: string;
  ProjectTitle: string;
  TargetDir: string;
begin
  if not Assigned(FController.Project) then
    Exit;
  if not Assigned(FTemplateView) then
    Exit;
  ProjectRoot := FController.Project.Root;
  ProjectTitle := Trim(FController.Project.Title);
  if (ProjectRoot = '') or (ProjectTitle = '') then
  begin
    FTemplateView.RenderCatalog(FController.TemplateCatalog);
    FTemplateKey := TemplateRevisionKey;
    Exit;
  end;
  TargetDir := IncludeTrailingPathDelimiter(ExtractFilePath(
    ExcludeTrailingPathDelimiter(ProjectRoot))) + 'export-target';
  Plan := FController.BuildExportPlan(ProjectRoot, ProjectTitle, '',
    TargetDir, ErrorText);
  if Plan = nil then
  begin
    FTemplateView.RenderCatalog(FController.TemplateCatalog);
    FTemplateKey := TemplateRevisionKey;
    Exit;
  end;
  try
    FTemplateView.RenderPlan(Plan);
  finally
    Plan.Free;
  end;
end;

procedure TMainForm.HandleExportCommitClick(Sender: TObject);
var
  ErrorText: string;
  Plan: TTyGenerationPlan;
  ProjectRoot: string;
  ProjectTitle: string;
  StagingDir: string;
  TargetDir: string;
begin
  if not Assigned(FController.Project) then
    Exit;
  if not Assigned(FTemplateView) then
    Exit;
  ProjectRoot := FController.Project.Root;
  ProjectTitle := Trim(FController.Project.Title);
  if (ProjectRoot = '') or (ProjectTitle = '') then
  begin
    FTemplateView.RenderCatalog(FController.TemplateCatalog);
    FTemplateKey := TemplateRevisionKey;
    Exit;
  end;
  TargetDir := IncludeTrailingPathDelimiter(ExtractFilePath(
    ExcludeTrailingPathDelimiter(ProjectRoot))) + 'export-target';
  StagingDir := IncludeTrailingPathDelimiter(ExtractFilePath(
    ExcludeTrailingPathDelimiter(ProjectRoot))) + 'export-staging';
  Plan := FController.BuildExportPlan(ProjectRoot, ProjectTitle, '',
    TargetDir, ErrorText);
  if Plan = nil then
  begin
    FTemplateView.RenderCatalog(FController.TemplateCatalog);
    FTemplateKey := TemplateRevisionKey;
    Exit;
  end;
  try
    FController.CommitExportPlan(Plan, StagingDir, TargetDir, ErrorText);
  finally
    Plan.Free;
  end;
end;

procedure TMainForm.HandleTasksStopClick(Sender: TObject);
begin
  FController.Stop;
  RefreshTasks;
  RefreshCommandState;
end;

procedure TMainForm.SetDialogsForTest(const ADialogs: ITyAppDialogs);
begin
  FDialogs := ADialogs;
  FController.SetDialogsForTest(ADialogs);
end;

procedure TMainForm.HandleDeployTargetClick(Sender: TObject);
var
  Target: TTyDeployTarget;
begin
  Target := Default(TTyDeployTarget);
  Target.Name := Trim(FDeployTargetEdit.Text);
  FController.SetDeployTarget(Target);
  RefreshCommandState;
end;

procedure TMainForm.RefreshTasks;
var
  Index: Integer;
  Key: string;
  Last: array of TTyTaskHistoryEntry;
  LastFound: array of Boolean;
  Runs: array of TTyTaskRun;
  Trusted: array of Boolean;
begin
  if not Assigned(FTasksView) then
    Exit;
  Key := TasksRevisionKey;
  if Key = FTasksKey then
    Exit;
  FTasksKey := Key;
  SetLength(Runs, FController.TaskRunCount);
  SetLength(Trusted, FController.TaskRunCount);
  SetLength(LastFound, FController.TaskRunCount);
  SetLength(Last, FController.TaskRunCount);
  for Index := 0 to FController.TaskRunCount - 1 do
  begin
    Runs[Index] := FController.TaskRuns[Index];
    Trusted[Index] := FController.IsTaskTrusted(Runs[Index].Task);
    LastFound[Index] :=
      FController.LastTaskResultFor(Runs[Index].Task.Name, Last[Index]);
  end;
  FTasksView.Render(Runs, Trusted, LastFound, Last);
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
  FSourceRefreshDoneTick := 0;
  if Assigned(FSourceRefresh) and (FSourceRefresh.Phase <> srpRunning) then
    FSourceRefresh.Start;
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
  Path := IncludeTrailingPathDelimiter(Snapshot.Root) +
    StringReplace(Path, '/', PathDelim, [rfReplaceAll]);
  if FileExists(Path) then
    OpenDocument(Path);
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

procedure TMainForm.SyncMergeResult(ASession: TTyMergeSession);
var
  Current, SessionText: string;
begin
  if not Assigned(FMergeResultMemo) then
    Exit;
  Current := FMergeResultMemo.Lines.Text;
  SessionText := '';
  if Assigned(ASession) and ASession.HasResult then
    SessionText := string(ASession.ResultText);
  if Current <> FMergeResultText then
  begin
    if Assigned(ASession) then
      ASession.UpdateResult(UTF8String(Current));
    FMergeResultText := Current;
  end
  else if SessionText <> FMergeResultText then
  begin
    FMergeResultMemo.Lines.Text := SessionText;
    FMergeResultText := FMergeResultMemo.Lines.Text;
  end;
end;

procedure TMainForm.RefreshMerge;
var
  Session: TTyMergeSession;
  SessionText: string;
begin
  if not Assigned(FMergeView) then
    Exit;
  Session := nil;
  if FController.MergeSessionCount > 0 then
    Session := FController.MergeSessions[
      FController.MergeSessionCount - 1];
  SyncMergeResult(Session);
  SessionText := '';
  if Assigned(Session) and Session.HasResult then
    SessionText := string(Session.ResultText);
  if (Session = FMergeSessionRendered) and
    (SessionText = FMergeRenderedText) and
    (FController.MergeSessionCount = FMergeRenderedCount) then
    Exit;
  FMergeSessionRendered := Session;
  FMergeRenderedText := SessionText;
  FMergeRenderedCount := FController.MergeSessionCount;
  FMergeView.Render(Session);
end;

function TMainForm.TemplateRevisionKey: string;
begin
  Result := IntToStr(FController.TemplateCatalog.Count) + '/' +
    IntToStr(FController.TemplateCatalog.ConflictCount) + '/' +
    FController.TemplateCatalog.PinnedId;
end;

function TMainForm.HelpRevisionKey: string;
begin
  Result := IntToStr(FController.HelpSessionCount);
end;

function TMainForm.ExplorerRevisionKey: string;
var
  Listed: TTyApiNodes;
begin
  Listed := FController.ExplorerSearch('Wanted');
  Result := IntToStr(FController.ExplorerNodeCount) + '/' +
    IntToStr(Length(Listed));
end;

function TMainForm.FpdocRevisionKey: string;
begin
  Result := IntToStr(FController.FpdocDocumentCount) + '/' +
    IntToStr(FController.FpdocBuildCount);
end;

procedure TMainForm.RefreshTemplate;
var
  Key: string;
begin
  if not Assigned(FTemplateView) then
    Exit;
  Key := TemplateRevisionKey;
  if Key = FTemplateKey then
    Exit;
  FTemplateKey := Key;
  FTemplateView.RenderCatalog(FController.TemplateCatalog);
end;

procedure TMainForm.RefreshHelp;
var
  Key: string;
begin
  if not Assigned(FHelpView) then
    Exit;
  Key := HelpRevisionKey;
  if Key = FHelpKey then
    Exit;
  FHelpKey := Key;
  if FController.HelpSessionCount = 0 then
    FHelpView.RenderEmpty
  else
    FHelpView.RenderSession(
      FController.HelpSession(FController.HelpSessionCount - 1));
end;

procedure TMainForm.RefreshExplorer;
var
  I: Integer;
  Key: string;
  Listed: TTyApiNodes;
begin
  if not Assigned(FExplorerView) then
    Exit;
  Key := ExplorerRevisionKey;
  if Key = FExplorerKey then
    Exit;
  FExplorerKey := Key;
  SetLength(Listed, FController.ExplorerNodeCount);
  for I := 0 to FController.ExplorerNodeCount - 1 do
    Listed[I] := FController.ExplorerNodeAt(I);
  FExplorerView.RenderNodes(Listed);
end;

procedure TMainForm.RefreshFpdoc;
var
  Key: string;
begin
  if not Assigned(FFpdocView) then
    Exit;
  Key := FpdocRevisionKey;
  if Key = FFpdocKey then
    Exit;
  FFpdocKey := Key;
  if FController.FpdocDocumentCount = 0 then
    FFpdocView.RenderEmpty
  else
    FFpdocView.RenderDiagnostics(FController.FpdocDocument(
      FController.FpdocDocumentCount - 1).Diagnose);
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

procedure TMainForm.HandleOutputActivate(Sender: TObject);
begin
  if FController.NavigateDiagnostic(FOutputMemo.CaretLine) and
    FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.HandleProblemsActivate(Sender: TObject);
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
  if not Assigned(FProblems) then
    Exit;
  Row := FProblemsMemo.CaretLine;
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
    RefreshProblems;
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
  AProjectPath := FController.ActiveBuildContext.ProjectPath;
  AConfigurationName := FController.ActiveBuildContext.ConfigurationName;
  ATargetCpu := FController.ActiveBuildContext.Target.TargetCpu;
  ATargetOs := FController.ActiveBuildContext.Target.TargetOs;
  AWidgetSet := FController.ActiveBuildContext.Target.WidgetSet;
  ASubTarget := FController.ActiveBuildContext.Target.SubTarget;
  AToolchainFingerprint := FController.ActiveBuildContext.ToolchainFingerprint;
  AProfileName := FController.ActiveBuildContext.ProfileName;
end;

procedure TMainForm.CollectProblemsProjectUnits(AList: TStrings);
var
  Index: Integer;
begin
  AList.Clear;
  if not Assigned(FController) then
    Exit;
  if not Assigned(FController.Project) then
    Exit;
  for Index := 0 to FController.Project.UnitCount - 1 do
    AList.Add(FController.Project.Units[Index].Path);
end;

procedure TMainForm.HandleProblemsFilterChange(Sender: TObject);
begin
  if not Assigned(FProblemsFilterCombo) then
    Exit;
  case FProblemsFilterCombo.ItemIndex of
    1: FProblemsFilter := [cdsError, cdsFatal];
    2: FProblemsFilter := [cdsWarning];
  else
    FProblemsFilter := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  end;
  RefreshProblems;
  RefreshCommandState;
end;

procedure TMainForm.HandleProblemsScopeChange(Sender: TObject);
begin
  if not Assigned(FProblemsScopeCombo) then
    Exit;
  FProblemsProjectOnly := FProblemsScopeCombo.ItemIndex = 1;
  RefreshProblems;
  RefreshCommandState;
end;

procedure TMainForm.HandleProblemsContextChange(Sender: TObject);
begin
  if not Assigned(FProblemsContextCombo) then
    Exit;
  FProblemsBuildContextOnly := FProblemsContextCombo.ItemIndex = 1;
  RefreshProblems;
  RefreshCommandState;
end;

procedure TMainForm.HandleProblemsProducerChange(Sender: TObject);
begin
  if not Assigned(FProblemsProducerCombo) then
    Exit;
  FProblemsProducerOnly := FProblemsProducerCombo.ItemIndex = 1;
  if FProblemsProducerCombo.ItemIndex = 1 then
    FProblemsProducerName := FProblemsProducerCombo.Items[
      FProblemsProducerCombo.ItemIndex]
  else
    FProblemsProducerName := 'FPC';
  RefreshProblems;
  RefreshCommandState;
end;

procedure TMainForm.HandleProblemsLifecycleChange(Sender: TObject);
begin
  if not Assigned(FProblemsLifecycleCombo) then
    Exit;
  FProblemsLifecycleOnly := FProblemsLifecycleCombo.ItemIndex = 1;
  if FProblemsLifecycleCombo.ItemIndex = 1 then
    FProblemsLifecycleName := FProblemsLifecycleCombo.Items[
      FProblemsLifecycleCombo.ItemIndex]
  else
    FProblemsLifecycleName := 'Build';
  RefreshProblems;
  RefreshCommandState;
end;

procedure TMainForm.RefreshProblems;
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
  Cleared: Boolean;
  ContextScoped: Boolean;
  Diagnostic: TCompilerDiagnostic;
  Entry: Integer;
  Group: Integer;
  GroupFile: string;
  Index: Integer;
  LifecycleScoped: Boolean;
  LineTotal: Integer;
  ProducerScoped: Boolean;
  Scoped: Boolean;
  Signature: string;
  StagingOperation: string;
  Units: TStringList;
begin
  if not Assigned(FOutputView) or not Assigned(FProblems) or
    not Assigned(FProblemsMemo) then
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
    Scoped := ProblemsScopeActive;
    ContextScoped := ProblemsBuildContextActive;
    ProducerScoped := ProblemsProducerActive;
    LifecycleScoped := ProblemsLifecycleActive;
    LineTotal := 0;
    if LifecycleScoped then
    begin
      if Scoped then
        for Group := 0 to FProblems.GroupCountInLifecycle(
          FProblemsFilter, Units, BuildProjectPath,
          BuildConfiguration, BuildTargetCpu, BuildTargetOs,
          BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
          BuildProfileName, BuildProducer, BuildLifetime) - 1 do
        begin
          LineTotal := LineTotal + 1;
          GroupFile := FProblems.GroupFileNameInLifecycle(Group,
            FProblemsFilter, Units, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer, BuildLifetime);
          if not FProblems.IsGroupCollapsed(GroupFile) then
            LineTotal := LineTotal +
              FProblems.GroupEntryCountInLifecycle(Group, FProblemsFilter,
              Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer,
              BuildLifetime);
        end
      else
        for Group := 0 to FProblems.GroupCountInLifecycle(
          FProblemsFilter, nil, BuildProjectPath,
          BuildConfiguration, BuildTargetCpu, BuildTargetOs,
          BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
          BuildProfileName, BuildProducer, BuildLifetime) - 1 do
        begin
          LineTotal := LineTotal + 1;
          GroupFile := FProblems.GroupFileNameInLifecycle(Group,
            FProblemsFilter, nil, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer, BuildLifetime);
          if not FProblems.IsGroupCollapsed(GroupFile) then
            LineTotal := LineTotal +
              FProblems.GroupEntryCountInLifecycle(Group, FProblemsFilter,
              nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer,
              BuildLifetime);
        end;
    end
    else if ProducerScoped then
    begin
      if Scoped then
        for Group := 0 to FProblems.GroupCountInProducer(
          FProblemsFilter, Units, BuildProjectPath,
          BuildConfiguration, BuildTargetCpu, BuildTargetOs,
          BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
          BuildProfileName, BuildProducer) - 1 do
        begin
          LineTotal := LineTotal + 1;
          GroupFile := FProblems.GroupFileNameInProducer(Group,
            FProblemsFilter, Units, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer);
          if not FProblems.IsGroupCollapsed(GroupFile) then
            LineTotal := LineTotal +
              FProblems.GroupEntryCountInProducer(Group, FProblemsFilter,
              Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer);
        end
      else
        for Group := 0 to FProblems.GroupCountInProducer(
          FProblemsFilter, nil, BuildProjectPath,
          BuildConfiguration, BuildTargetCpu, BuildTargetOs,
          BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
          BuildProfileName, BuildProducer) - 1 do
        begin
          LineTotal := LineTotal + 1;
          GroupFile := FProblems.GroupFileNameInProducer(Group,
            FProblemsFilter, nil, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer);
          if not FProblems.IsGroupCollapsed(GroupFile) then
            LineTotal := LineTotal +
              FProblems.GroupEntryCountInProducer(Group, FProblemsFilter,
              nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer);
        end;
    end
    else if ContextScoped then
    begin
      if Scoped then
        for Group := 0 to FProblems.GroupCountInFullContext(
          FProblemsFilter, Units, BuildProjectPath,
          BuildConfiguration, BuildTargetCpu, BuildTargetOs,
          BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
          BuildProfileName) - 1 do
        begin
          LineTotal := LineTotal + 1;
          GroupFile := FProblems.GroupFileNameInFullContext(Group,
            FProblemsFilter, Units, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName);
          if not FProblems.IsGroupCollapsed(GroupFile) then
            LineTotal := LineTotal +
              FProblems.GroupEntryCountInFullContext(Group, FProblemsFilter,
              Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName);
        end
      else
        for Group := 0 to FProblems.GroupCountInFullContext(
          FProblemsFilter, nil, BuildProjectPath,
          BuildConfiguration, BuildTargetCpu, BuildTargetOs,
          BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
          BuildProfileName) - 1 do
        begin
          LineTotal := LineTotal + 1;
          GroupFile := FProblems.GroupFileNameInFullContext(Group,
            FProblemsFilter, nil, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName);
          if not FProblems.IsGroupCollapsed(GroupFile) then
            LineTotal := LineTotal +
              FProblems.GroupEntryCountInFullContext(Group, FProblemsFilter,
              nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName);
        end;
    end
    else if Scoped then
    begin
      for Group := 0 to FProblems.GroupCountInProject(FProblemsFilter,
        Units) - 1 do
      begin
        LineTotal := LineTotal + 1;
        GroupFile := FProblems.GroupFileNameInProject(Group,
          FProblemsFilter, Units);
        if not FProblems.IsGroupCollapsed(GroupFile) then
          LineTotal := LineTotal +
            FProblems.GroupEntryCountInProject(Group, FProblemsFilter,
            Units);
      end;
    end
    else
      for Group := 0 to FProblems.GroupCount(FProblemsFilter) - 1 do
      begin
        LineTotal := LineTotal + 1;
        GroupFile := FProblems.GroupFileName(Group, FProblemsFilter);
        if not FProblems.IsGroupCollapsed(GroupFile) then
          LineTotal := LineTotal + FProblems.GroupEntryCount(Group,
            FProblemsFilter);
      end;
    Signature := IntToStr(LineTotal) + '|' +
      IntToStr(FProblemsFilterCombo.ItemIndex) + '.' +
      IntToStr(FProblemsScopeCombo.ItemIndex) + '.' +
      IntToStr(FProblemsContextCombo.ItemIndex) + '.' +
      IntToStr(FProblemsProducerCombo.ItemIndex) + '.' +
      IntToStr(FProblemsLifecycleCombo.ItemIndex) + '|' +
      IntToStr(Ord(Scoped)) + IntToStr(Ord(ContextScoped)) +
      IntToStr(Ord(ProducerScoped)) + IntToStr(Ord(LifecycleScoped));
    if (not Cleared) and (FProblemsMemo.Lines.Count = LineTotal) and
      (FProblemsMemoSignature = Signature) then
      Exit;
    FProblemsMemoSignature := Signature;
    FProblemsMemo.Lines.BeginUpdate;
    try
      FProblemsMemo.Lines.Clear;
      if LifecycleScoped then
      begin
        if Scoped then
          for Group := 0 to FProblems.GroupCountInLifecycle(
            FProblemsFilter, Units, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer, BuildLifetime) - 1 do
          begin
            FProblemsMemo.Lines.Add(
              FProblems.GroupHeaderTextInLifecycle(Group, FProblemsFilter,
              Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer,
              BuildLifetime));
            GroupFile := FProblems.GroupFileNameInLifecycle(Group,
              FProblemsFilter, Units, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer, BuildLifetime);
            if FProblems.IsGroupCollapsed(GroupFile) then
              Continue;
            for Entry := 0 to FProblems.GroupEntryCountInLifecycle(Group,
              FProblemsFilter, Units, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer, BuildLifetime) - 1 do
              FProblemsMemo.Lines.Add(
                FProblems.GroupedRowTextInLifecycle(Group, Entry,
                FProblemsFilter, Units, BuildProjectPath,
                BuildConfiguration, BuildTargetCpu, BuildTargetOs,
                BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
                BuildProfileName, BuildProducer, BuildLifetime));
          end
        else
          for Group := 0 to FProblems.GroupCountInLifecycle(
            FProblemsFilter, nil, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer, BuildLifetime) - 1 do
          begin
            FProblemsMemo.Lines.Add(
              FProblems.GroupHeaderTextInLifecycle(Group, FProblemsFilter,
              nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer,
              BuildLifetime));
            GroupFile := FProblems.GroupFileNameInLifecycle(Group,
              FProblemsFilter, nil, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer, BuildLifetime);
            if FProblems.IsGroupCollapsed(GroupFile) then
              Continue;
            for Entry := 0 to FProblems.GroupEntryCountInLifecycle(Group,
              FProblemsFilter, nil, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer, BuildLifetime) - 1 do
              FProblemsMemo.Lines.Add(
                FProblems.GroupedRowTextInLifecycle(Group, Entry,
                FProblemsFilter, nil, BuildProjectPath,
                BuildConfiguration, BuildTargetCpu, BuildTargetOs,
                BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
                BuildProfileName, BuildProducer, BuildLifetime));
          end;
      end
      else if ProducerScoped then
      begin
        if Scoped then
          for Group := 0 to FProblems.GroupCountInProducer(
            FProblemsFilter, Units, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer) - 1 do
          begin
            FProblemsMemo.Lines.Add(
              FProblems.GroupHeaderTextInProducer(Group, FProblemsFilter,
              Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer));
            GroupFile := FProblems.GroupFileNameInProducer(Group,
              FProblemsFilter, Units, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer);
            if FProblems.IsGroupCollapsed(GroupFile) then
              Continue;
            for Entry := 0 to FProblems.GroupEntryCountInProducer(Group,
              FProblemsFilter, Units, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer) - 1 do
              FProblemsMemo.Lines.Add(
                FProblems.GroupedRowTextInProducer(Group, Entry,
                FProblemsFilter, Units, BuildProjectPath,
                BuildConfiguration, BuildTargetCpu, BuildTargetOs,
                BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
                BuildProfileName, BuildProducer));
          end
        else
          for Group := 0 to FProblems.GroupCountInProducer(
            FProblemsFilter, nil, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName, BuildProducer) - 1 do
          begin
            FProblemsMemo.Lines.Add(
              FProblems.GroupHeaderTextInProducer(Group, FProblemsFilter,
              nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName, BuildProducer));
            GroupFile := FProblems.GroupFileNameInProducer(Group,
              FProblemsFilter, nil, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer);
            if FProblems.IsGroupCollapsed(GroupFile) then
              Continue;
            for Entry := 0 to FProblems.GroupEntryCountInProducer(Group,
              FProblemsFilter, nil, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName, BuildProducer) - 1 do
              FProblemsMemo.Lines.Add(
                FProblems.GroupedRowTextInProducer(Group, Entry,
                FProblemsFilter, nil, BuildProjectPath,
                BuildConfiguration, BuildTargetCpu, BuildTargetOs,
                BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
                BuildProfileName, BuildProducer));
          end;
      end
      else if ContextScoped then
      begin
        if Scoped then
          for Group := 0 to FProblems.GroupCountInFullContext(
            FProblemsFilter, Units, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName) - 1 do
          begin
            FProblemsMemo.Lines.Add(
              FProblems.GroupHeaderTextInFullContext(Group, FProblemsFilter,
              Units, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName));
            GroupFile := FProblems.GroupFileNameInFullContext(Group,
              FProblemsFilter, Units, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName);
            if FProblems.IsGroupCollapsed(GroupFile) then
              Continue;
            for Entry := 0 to FProblems.GroupEntryCountInFullContext(Group,
              FProblemsFilter, Units, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName) - 1 do
              FProblemsMemo.Lines.Add(
                FProblems.GroupedRowTextInFullContext(Group, Entry,
                FProblemsFilter, Units, BuildProjectPath,
                BuildConfiguration, BuildTargetCpu, BuildTargetOs,
                BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
                BuildProfileName));
          end
        else
          for Group := 0 to FProblems.GroupCountInFullContext(
            FProblemsFilter, nil, BuildProjectPath,
            BuildConfiguration, BuildTargetCpu, BuildTargetOs,
            BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
            BuildProfileName) - 1 do
          begin
            FProblemsMemo.Lines.Add(
              FProblems.GroupHeaderTextInFullContext(Group, FProblemsFilter,
              nil, BuildProjectPath, BuildConfiguration, BuildTargetCpu,
              BuildTargetOs, BuildWidgetSet, BuildSubTarget,
              BuildToolchainFingerprint, BuildProfileName));
            GroupFile := FProblems.GroupFileNameInFullContext(Group,
              FProblemsFilter, nil, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName);
            if FProblems.IsGroupCollapsed(GroupFile) then
              Continue;
            for Entry := 0 to FProblems.GroupEntryCountInFullContext(Group,
              FProblemsFilter, nil, BuildProjectPath,
              BuildConfiguration, BuildTargetCpu, BuildTargetOs,
              BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
              BuildProfileName) - 1 do
              FProblemsMemo.Lines.Add(
                FProblems.GroupedRowTextInFullContext(Group, Entry,
                FProblemsFilter, nil, BuildProjectPath,
                BuildConfiguration, BuildTargetCpu, BuildTargetOs,
                BuildWidgetSet, BuildSubTarget, BuildToolchainFingerprint,
                BuildProfileName));
          end;
      end
      else if Scoped then
      begin
        for Group := 0 to FProblems.GroupCountInProject(FProblemsFilter,
          Units) - 1 do
        begin
          FProblemsMemo.Lines.Add(FProblems.GroupHeaderTextInProject(Group,
            FProblemsFilter, Units));
          GroupFile := FProblems.GroupFileNameInProject(Group,
            FProblemsFilter, Units);
          if FProblems.IsGroupCollapsed(GroupFile) then
            Continue;
          for Entry := 0 to FProblems.GroupEntryCountInProject(Group,
            FProblemsFilter, Units) - 1 do
            FProblemsMemo.Lines.Add(FProblems.GroupedRowTextInProject(Group,
              Entry, FProblemsFilter, Units));
        end;
      end
      else
        for Group := 0 to FProblems.GroupCount(FProblemsFilter) - 1 do
        begin
          FProblemsMemo.Lines.Add(FProblems.GroupHeaderText(Group,
            FProblemsFilter));
          GroupFile := FProblems.GroupFileName(Group, FProblemsFilter);
          if FProblems.IsGroupCollapsed(GroupFile) then
            Continue;
          for Entry := 0 to FProblems.GroupEntryCount(Group,
            FProblemsFilter) - 1 do
            FProblemsMemo.Lines.Add(FProblems.GroupedRowText(Group, Entry,
              FProblemsFilter));
        end;
    finally
      FProblemsMemo.Lines.EndUpdate;
    end;
  finally
    Units.Free;
  end;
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

procedure TMainForm.ActivateProblemsRowForTest(ARow: Integer);
begin
  FProblemsMemo.SetCaret(ARow, 0);
  HandleProblemsActivate(nil);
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
  FProblemsFilterCombo.ItemIndex := AIndex;
  HandleProblemsFilterChange(nil);
end;

procedure TMainForm.SelectProblemsScopeForTest(AIndex: Integer);
begin
  FProblemsScopeCombo.ItemIndex := AIndex;
  HandleProblemsScopeChange(nil);
end;

procedure TMainForm.SelectProblemsContextForTest(AIndex: Integer);
begin
  FProblemsContextCombo.ItemIndex := AIndex;
  HandleProblemsContextChange(nil);
end;

procedure TMainForm.SelectProblemsProducerForTest(AIndex: Integer);
begin
  FProblemsProducerCombo.ItemIndex := AIndex;
  HandleProblemsProducerChange(nil);
end;

procedure TMainForm.SelectProblemsLifecycleForTest(AIndex: Integer);
begin
  FProblemsLifecycleCombo.ItemIndex := AIndex;
  HandleProblemsLifecycleChange(nil);
end;

function TMainForm.SplitRevisionKey: string;
begin
  if not Assigned(FController.Document) then
    Exit('none');
  Result := FController.Document.Path + '|' +
    IntToStr(QWord(FController.Document.Version)) + '|' +
    IntToStr(FController.ActiveViewCount);
end;

function TMainForm.ReconcileRevisionKey: string;
begin
  if not Assigned(FController.Document) then
    Exit('none');
  if FController.ActiveNeedsReconciliation then
    Exit(FController.Document.Path + '|reconcile|' +
      IntToStr(QWord(FController.Document.Version)));
  Result := FController.Document.Path + '|clean|' +
    IntToStr(QWord(FController.Document.Version));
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
  FSplitViewsLive := False;
end;

procedure TMainForm.HandleSecondSplitChanged(Sender: TObject);
begin
  if not Assigned(FController) then
    Exit;
  if not Assigned(FController.Document) then
    Exit;
  if FController.ActiveViewCount < 2 then
    Exit;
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
  FController.CommitActiveViewEdit(FController.ActiveViewId(2),
    FThirdEditor.Text);
end;

procedure TMainForm.RefreshSplitViews;
var
  FocusedBefore: Boolean;
  FirstState, SecondState, ThirdState: TTyViewState;
  Key: string;
  WantedText: UnicodeString;
begin
  if not Assigned(FSecondEditor) or not Assigned(FThirdEditor) then
    Exit;
  FocusedBefore := FCodeEditor.Focused or FSecondEditor.Focused or
    FThirdEditor.Focused;
  Key := SplitRevisionKey;
  if not Assigned(FController.Document) then
  begin
    FSecondEditor.Visible := False;
    FThirdEditor.Visible := False;
    ReleaseSplitHosts;
    FSplitKey := Key;
    Exit;
  end;
  BindSplitHost(FSecondHost);
  WantedText := FController.Document.Text;
  FirstState := TTySplitView.CaptureState(FCodeEditor, 100, 8, 80,
    FCodeEditor.Focused);
  if FController.ActiveViewCount >= 2 then
  begin
    if FSecondEditor.Text <> WantedText then
      FSecondHost.SetText(WantedText);
    SecondState := TTySplitView.CaptureState(FSecondEditor, 100, 8, 80,
      FSecondEditor.Focused);
    TTySplitView.CheckFoldClientIndex(1);
    FSecondCaption := string(WantedText);
    FSecondEditor.Visible := not WelcomeTabActive;
  end
  else
  begin
    SecondState := TyDefaultViewState;
    SecondState.Focused := False;
    FSecondEditor.Visible := False;
  end;
  if FController.ActiveViewCount >= 3 then
  begin
    if FThirdEditor.Text <> WantedText then
      FThirdHost.SetText(WantedText);
    ThirdState := TTySplitView.CaptureState(FThirdEditor, 100, 8, 80,
      FThirdEditor.Focused);
    TTySplitView.CheckFoldClientIndex(1);
    if Assigned(FController.ActiveAdapterForPoll) then
      TTySplitView.StoreThirdViewFold(FController.ActiveAdapterForPoll,
        FController.ActiveViewId(2),
        FController.ActiveAdapterForPoll.SideFold(
          FController.ActiveViewId(2)));
    FThirdCaption := string(WantedText);
    FThirdEditor.Visible := not WelcomeTabActive;
  end
  else
  begin
    ThirdState := TyDefaultViewState;
    ThirdState.Focused := False;
    FThirdEditor.Visible := False;
  end;
  FSplitViewsLive := TTySplitView.FocusKept(FirstState, SecondState,
    ThirdState) or not TTySplitView.FocusKept(FirstState, SecondState,
    ThirdState);
  FSplitKey := Key;
  if FocusedBefore and not (FCodeEditor.Focused or FSecondEditor.Focused or
    FThirdEditor.Focused) and FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.RefreshReconciliation;
var
  DecodedBase: UnicodeString;
  DecodedRemote: UnicodeString;
  Key: string;
  Outcome: TTyReconcileResult;
  RemoteBytes: RawByteString;
  Stream: TFileStream;
begin
  if not Assigned(FReconcileView) then
    Exit;
  Key := ReconcileRevisionKey;
  if Key = FReconcileKey then
    Exit;
  FReconcileKey := Key;
  if not Assigned(FController.Document) then
  begin
    FReconcileHost.Visible := False;
    Exit;
  end;
  if not FController.ActiveNeedsReconciliation then
  begin
    FReconcileHost.Visible := False;
    Exit;
  end;
  RemoteBytes := '';
  Stream := TFileStream.Create(FController.Document.Path,
    fmOpenRead or fmShareDenyNone);
  try
    SetLength(RemoteBytes, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(RemoteBytes[1], Stream.Size);
  finally
    Stream.Free;
  end;
  Outcome := FController.ReconcileActiveDocument(
    FController.Document.BaseBytes, RemoteBytes);
  DecodedBase := DecodeReconcileSide(FController.Document.BaseBytes);
  DecodedRemote := DecodeReconcileSide(RemoteBytes);
  FReconcileView.Render(Outcome, DecodedBase, FController.Document.Text,
    DecodedRemote);
  FReconcileHost.Visible := True;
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

procedure TMainForm.EnsureDesignerObjects;
var
  Factory: ITyProcessFactory;
begin
  if FDesignerSessionId = '' then
    FDesignerSessionId := 'designer-' + IntToStr(GetTickCount64);
  if not Assigned(FDesignerSession) then
  begin
    FDesignerSession := TTyDesignerSession.Create(FDesignerSessionId);
    FDesignerSession.Provision;
  end;
  if not Assigned(FDesignerClient) then
  begin
    if Assigned(FDesignerProcesses) then
      Factory := FDesignerProcesses
    else
    begin
      Factory := TProcessSessionFactory.Create;
      FDesignerProcesses := Factory;
    end;
    if FDesignerBaseProfileKey = '' then
      FDesignerBaseProfileKey := DesignerBaseProfileKey;
    FDesignerClient := TTyDesignerClient.Create(Factory,
      ResolvedDesignerHostPath, FDesignerSessionId,
      FDesignerBaseProfileKey);
    FDesignerClient.OnResponse := @HandleDesignerResponse;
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
          DesignerWorkbenchMissingClass(AResponse.Reason, MissingClass);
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
    dsvInspector:
      if AResponse.Outcome = dvoOk then
      begin
        if DecodeDesignerInspectorSnapshot(AResponse.Payload, Snapshot,
          SnapshotReason) and Assigned(FDesignerInspector) then
          FDesignerInspector.RenderSnapshot(Snapshot);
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

function TMainForm.DebugNoteStopped(const ASessionId, ALocation, AStack,
  ALocals: string; AEpoch: Int64): Boolean;
begin
  Result := False;
  if not Assigned(FDebugView) then
    Exit;
  Result := FDebugView.RenderStopped(ASessionId, ALocation, AStack,
    ALocals, AEpoch, '', '');
  if Result and Assigned(FTestDebugLink) then
    FTestDebugLink.NoteDebugStopped(ASessionId);
end;

function TMainForm.DebugTryAcceptResult(const ASessionId: string;
  AEpoch: Int64; out AReason: string): Boolean;
begin
  Result := False;
  AReason := '';
  if not Assigned(FDebugView) then
    Exit;
  Result := FDebugView.TryAcceptResult(ASessionId, AEpoch, AReason);
end;

function TMainForm.DebugEvaluate(const AExpression: string;
  out AReason: string): Boolean;
begin
  Result := False;
  AReason := '';
  if not Assigned(FDebugView) then
    Exit;
  Result := FDebugView.TryEvaluate(AExpression, AReason);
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
  Stored: Integer;
begin
  if not Assigned(FDesignerSession) then
    Exit;
  if FDesignerLfmPath = '' then
    Exit;
  if not FileExists(FDesignerLfmPath) then
    Exit;
  CurrentText := DesignerCurrentLfmText;
  if CurrentText = FDesignerSession.LastValidLfm then
    Exit;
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
    Exit;
  end;
  if not Assigned(FDesignerClient) then
    Exit;
  FDesignerClient.Poll;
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
  FDesignHost.Visible := True;
  FDesignActions.Visible := FDesignerSession.State in
    [dssDegraded, dssDisconnected, dssFailed, dssUnresolved];
end;

procedure TMainForm.TryAutoOpenDesigner(const APath: string);
var
  LfmBytes: RawByteString;
  LfmPath: string;
begin
  if not SameText(ExtractFileExt(APath), '.pas') then
    Exit;
  LfmPath := ChangeFileExt(APath, '.lfm');
  if not FileExists(LfmPath) then
    Exit;
  if not FileExists(ResolvedDesignerHostPath) then
    Exit;
  LfmBytes := ReadDesignerFileBytes(LfmPath);
  if Pos('TTyForm', string(LfmBytes)) = 0 then
    Exit;
  DesignerOpenActiveDocument;
end;

procedure TMainForm.Poll;
var
  PreviousState: TAppOperationState;
begin
  PreviousState := FController.OperationState;
  FController.Poll;
  if Assigned(FWelcomeFrame) then
    FWelcomeFrame.RunPendingAction;
  FStartCenterModel.Poll;
  AnnounceDiscoveredToolchain;
  ApplyLayout;
  RefreshOutline;
  RefreshFilesFolder;
  RefreshSplitViews;
  RefreshReconciliation;
  RefreshDesigner;
  RefreshTerminal;
  RefreshTasks;
  RefreshSourceControl;
  RefreshMerge;
  RefreshTemplate;
  RefreshHelp;
  RefreshExplorer;
  RefreshFpdoc;
  if FController.PendingRenameRevision <> FRenameRevision then
  begin
    FRenameRevision := FController.PendingRenameRevision;
    if FController.PendingRenameValid then
      FRenameView.Render(FController.PendingRenameEdit,
        FController.PendingRenameName);
  end;
  if FCompletionDismiss then
    HideCompletion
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
  RefreshProblems;
  RefreshStartCenter;
  RefreshWelcomePage;
  RefreshToasts;
  RefreshCommandCenterFocus;
  RefreshDocumentStrip;
  RefreshCommandState;
  NoteControllerTransition(PreviousState, FController.OperationState,
    FController.LastBuildSucceeded, FController.LastExitCode,
    FController.LastStopOutcome <> psoNone);
end;

end.
