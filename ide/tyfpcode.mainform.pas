unit tyfpcode.mainform;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, ExtCtrls, StdCtrls, Graphics, Menus, LCLType,
  tyControls.Notification, tyControls.Alert, tyControls.ValueListEditor,
  tyfpcode.ui.designcanvas, tyfpcode.design.scene,
  tyControls.Form, tyControls.Panel, tyControls.Button, tyControls.GlyphButtons,
  tyControls.Menu, tyControls.Edit, tyControls.ComboBox, tyControls.ListBox,
  tyControls.StatusBar, tyControls.Memo,
  tyControls.ActivityIndicator, tyControls.Types,
  tyControls.ToolWindows, tyControls.ToolWindows.Manager, tyControls.TreeView,
  tyControls.Icons.Lucide, tyControls.PageControl, tyControls.TabSheet,
  ATSynEdit, ATSynEdit_Carets, ATSynEdit_Globals, ATStringProc,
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
  tyfpcode.core.document, tyfpcode.core.encodings,
  tyfpcode.ops.shutdown,
  tyfpcode.app.designer, tyfpcode.app.designdocuments,
  tyfpcode.ui.designdesk, tyfpcode.app.designerpackages,
  tyfpcode.ui.designerpackages,
  tyfpcode.ui.objectinspector, tyfpcode.ui.componentpalette,
  tyControls.DropButtons, tyfpcode.term.session, tyfpcode.term.shells,
  tyfpcode.term.tabs,
  tyfpcode.term.tools,
  tyfpcode.vcs.merge, tyfpcode.vcs.snapshot, tyfpcode.vcs.gitrunner,
  tyfpcode.vcs.registry,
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
  tyfpcode.ui.listsurface, tyfpcode.ui.codehints, tyfpcode.core.lexer,
  tyControls.Popover, tyfpcode.app.quickpick, tyfpcode.ui.quickpickframe,
  tyfpcode.ui.mergeframe, tyfpcode.ui.outlineview, tyfpcode.ui.outlineframe, tyfpcode.ui.explorerframe,
  tyfpcode.ui.explorersectionsframe, tyfpcode.ui.searchframe,
  tyfpcode.ui.debugframe, tyfpcode.debug.client, tyfpcode.debug.payload,
  tyfpcode.ui.problemsframe, tyfpcode.ui.problemsview, tyfpcode.core.treesurface,
  tyfpcode.ui.sourcecontrolframe, tyfpcode.ui.projectsframe,
  tyfpcode.ui.runbar, tyfpcode.build.platforms, tyfpcode.core.project,
  tyfpcode.ui.projectview,
  tyfpcode.ui.renameframe, tyfpcode.ui.refactorpreview,
  tyfpcode.ui.refactorpreviewframe, tyfpcode.ui.searchview,
  tyfpcode.ui.sourcecontrolview, tyfpcode.ui.tasksview,
  tyfpcode.ui.warmwindows,
  tyfpcode.ui.tasksframe,
  tyfpcode.ui.framedialog,
  tyfpcode.ui.newitemflow, tyfpcode.ui.exportflow, tyfpcode.ui.deployflow,
  tyfpcode.create.snippet, tyfpcode.ui.snippetkeys,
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
  tyfpcode.ui.commandmenu, tyfpcode.lazarus.lpibook,
  tyfpcode.ui.editorcommands, tyfpcode.ui.editordesk,
  tyfpcode.ui.symboldesk, tyfpcode.ui.vcsdesk, tyfpcode.ui.debugdesk,
  tyfpcode.ui.groupdesk, tyfpcode.ui.testingdesk, tyfpcode.ui.testingframe,
  tyfpcode.ui.findbar,
  tyfpcode.ui.optionsframe, tyfpcode.ui.keyboardframe,
  tyfpcode.ui.modebar, tyfpcode.ui.projectforms,
  tyfpcode.ui.projectpackages, tyfpcode.app.projectoptions,
  tyfpcode.ui.editorlook, tyfpcode.ui.editorchange,
  tyfpcode.core.tidytext, tyfpcode.app.autosave, tyfpcode.app.preferences,
  tyfpcode.app.keyassign, tyfpcode.core.options,
  tyfpcode.ui.about, tyfpcode.ui.icons, LMessages,
  tyfpcode.app.menumodel, tyfpcode.app.places,
  tyControls.Painter, BGRABitmap,
  tyfpcode.test.debuglink;

type
  TTyDocumentTabState = record
    Modified: Boolean;
    Preview: Boolean;
    Hint: string;
    TextColor: TTyColor;
  end;

  TTyDocumentTabStates = array of TTyDocumentTabState;

  TTyRenameStep = (rsNone, rsApply, rsPreview, rsCancel);

  TTyChangeStep = (cbsNone, cbsMerge, cbsReload, cbsKeep);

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
    FEditorMenu: TTyPopupMenu;
    FManageMenu: TTyPopupMenu;
    FStripClickPending: Boolean;
    FContextTab: Integer;
    FTerminalPages: TTyPageControl;
    FTerminalPagesBusy: Boolean;
    FFindBar: TTyFindBarFrame;
    FCommandMenu: TTyCommandMenu;
    FEditorCommands: TTyEditorCommands;
    FExitWanted: Boolean;
    FPreferences: TTyPreferences;
    FPreferenceStore: ITyOptionStore;
    FKeyAssignments: TTyKeyAssignments;
    FSettingsFrame: TTyOptionsFrame;
    FSettingsDialog: TTyFrameDialog;
    FSettingsKept: TStringArray;
    FKeysKept: TStringArray;
    FProjectOptions: TTyProjectOptions;
    FProjectOptionsStore: ITyOptionStore;
    FProjectOptionsFrame: TTyOptionsFrame;
    FProjectOptionsDialog: TTyFrameDialog;
    FProjectOptionsRevision: Integer;
    FProjectOptionsSeen: Integer;
    FModeBar: TTyModeBarFrame;
    FProjectFormsFrame: TTyProjectFormsFrame;
    FProjectPackagesFrame: TTyProjectPackagesFrame;
    FKeyboardFrame: TTyKeyboardFrame;
    FAutoSave: TTyAutoSave;
    FAutoSaveShown: TTyDocument;
    FProgramLeft: Boolean;
    FSettingsLookAt: QWord;
    FLeaving: Boolean;
    FPlaces: TTyPlaceHistory;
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
    FProjectsFrame: TTyProjectsFrame;
    FRunBar: TTyRunBarFrame;
    FChoiceFor: string;
    FPendingChoice: record
      Waiting: Boolean;
      Project, Name: string;
      Kind: TTyProjectNodeKind;
    end;
    FProjectView: TTyProjectView;
    FRenameAwaiting: TTyRenameStep;
    FRenameClosing: Boolean;
    FRenameColumn: Integer;
    FRenameFrame: TTyRenameFrame;
    FRenameLine: Integer;
    FRenameOldName: string;
    FRenamePopover: TTyPopover;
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
    FHints: TTyCodeHints;
    FSnippetCatalog: TTySnippetCatalog;
    FSnippetKeys: TTySnippetKeyAdapter;
    FTerminalSession: TTyTerminalSession;
    FTerminalTranscript: UTF8String;
    FTerminalWasOpen: Boolean;
    FTerminalBehindConPty: Boolean;
    FToolchainAnnounced: Boolean;
    FTerminalTabs: TTyTerminalTabList;
    FTerminalNewButton: TTyDropDownButton;
    FTerminalMenu: TTyPopupMenu;
    FTerminalLeftEmpty: Boolean;
    FTerminalShells: TTyShellProfileArray;
    FTerminalToClose: Integer;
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
    FNewItemDialog: TTyFrameDialog;
    FExportFrame: TTyExportFlowFrame;
    FExportDialog: TTyFrameDialog;
    FMergeClosePath: string;
    FDeployFrame: TTyDeployFlowFrame;
    FDeployDialog: TTyFrameDialog;
    FDesignerHosts: TTyDesignerHosts;
    FDesignerPackagesFrame: TTyDesignerPackagesFrame;
    FDesignerConfigFolder: string;
    FFlowBody: TObject;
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
    FSyncedJumps: QWord;
    FStartCenterModel: TTyStartCenterModel;
    FStartCenterRevision: QWord;
    FWelcomeRecent: array of string;
    FWelcomeKey: string;
    FStartCenterView: TTyStartCenterView;
    FDesignCanvas: TTyDesignCanvasFrame;
    FDesignDesk: TTyDesignDesk;
    FDesignHostPath: string;
    FDesignProcesses: ITyProcessFactory;
    FDesignWindowsShown: Boolean;
    FInspectorFrame: TTyObjectInspectorFrame;
    FInspectorOnRight: Boolean;
    FInspectorWin: TTyToolWindow;
    FPaletteFrame: TTyComponentPaletteFrame;
    FPaletteOnLeft: Boolean;
    FPaletteWin: TTyToolWindow;
    FStoodLeft: TTyCustomToolWindow;
    FStoodLeftCollapsed: Boolean;
    FStoodRight: TTyCustomToolWindow;
    FStoodRightCollapsed: Boolean;
    FWantedView: Integer;
    FSeenProjectRevision: Integer;
    FPackagesWanted: Boolean;
    FTestView: TTyTestView;
    FDiagView: TTyDiagView;
    FExtView: TTyExtView;
    FExtSdkView: TTyExtSdkView;
    FOpsView: TTyOpsView;
    FShutdownReport: string;
    FTestDebugLink: TTyTestDebugLink;
    FAnswerTimer: TTimer;
    FPollWanted: Boolean;
    FShownTab: string;
    FToolchains: ITyToolchainSource;
    FCenterRegistry: TTyCommandRegistry;
    FCenterEngine: TTyCommandCenter;
    FCenterItems: TTyCenterItems;
    FQuickPick: TTyPopover;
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
    FNotificationsPopover: TTyPopover;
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
    FDebugWidth: Integer;
    FSideWidth: Integer;
    FShownBefore: TTyCustomToolWindow;
    FEditorDesk: TTyEditorDesk;
    FSymbolDesk: TTySymbolDesk;
    FVcsDesk: TTyVcsDesk;
    FDebugDesk: TTyDebugDesk;
    FGroupDesk: TTyGroupDesk;
    FTestingDesk: TTyTestingDesk;
    FTestingFrame: TTyTestingFrame;
    FTestingWin: TTyToolWindow;
    FVcsOperation: string;
    FSwitching: Boolean;
    FSourceFolder: string;
    FSourceRoot: string;
    FDebugViewChanges: Integer;
    FDebugViewState: TTyDebugClientState;
    FTerminalControl: TControl;
    FTerminalLastLinkReport: string;
    FTerminalLastLinkOpen: string;
    FTerminalLastLinkLocation: string;
    FMenuBar: TTyMenuBar;
    FHighlighters: array[0..2] of TTyLexerHighlighter;
    FHighlightedPath: string;
    FMainMenu: TMainMenu;
    function NewMenuLeaf(const ACaption: string;
      AHandler: TNotifyEvent): TMenuItem;
    procedure BuildWorkbenchMenu;
    procedure BuildEditorMenu;
    procedure HandleEditorMenu(Sender: TObject);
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
    procedure HandleLeftBarChange(Sender: TObject);
    procedure HandleDebugAsk(Sender: TObject);
    procedure RevealDebugWindow(Sender: TObject);
    procedure HandleDebugColumns(Sender: TObject);
    procedure ChooseDebugFrame(AThread: Int64; AFrame: Integer);
    procedure ReadDebugWidth;
    procedure TakeDebugWidth;
    function DebugViewIsShown: Boolean;
    procedure HandleLeftBarCollapseChange(Sender: TObject);
    procedure HandleRightBarCollapseChange(Sender: TObject);
    function GetTerminalOpen: Boolean;
    procedure HandleBindToolchainClick(Sender: TObject);
    procedure HandleStartCenterClick(Sender: TObject);
    procedure HandleApiExplorerClick(Sender: TObject);
    procedure OpenApiExplorer;
    procedure HandleNewItemClick(Sender: TObject);
    procedure HandleNewFormClick(Sender: TObject);
    procedure HandleNewDialogClick(Sender: TObject);
    procedure HandleNewFrameClick(Sender: TObject);
    procedure HandleNewDataModuleClick(Sender: TObject);
    procedure CreateItem(const ATemplateId: string);
    procedure RefreshCreated;
    procedure OpenDesignerPackages;
    procedure HandleDesignerPackagesClick(Sender: TObject);
    procedure HandleDesignerPackagesChosen(Sender: TObject);
    procedure RefreshDesignerHosts;
    procedure HandleExportFlowClick(Sender: TObject);
    procedure OpenNewItem(const ATemplateId: string);
    procedure OpenExportFlow;
    procedure HandleDeployFlowClick(Sender: TObject);
    procedure OpenDeployFlow;
    function FlowStagingRoot: string;
    function FlowDefaultFolder: string;
    function ProjectsFolder: string;
    procedure NoteProjectsFolder(const AProjectPath: string);
    procedure ReadyNewItem;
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
    function LeaveProjectFor(const APath: string): Boolean;
    procedure ReleaseWorkspace;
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
    procedure HandleCompleteClick(Sender: TObject);
    procedure HandleHintCommand(Sender: TObject; ACommand: Integer;
      AInvoke: TATCommandInvoke; const AText: string;
      var AHandled: Boolean);
    procedure HandleHintCommandAfter(Sender: TObject; ACommand: Integer;
      const AText: string);
    procedure HandleHintCaret(Sender: TObject);
    procedure HandleHintExit(Sender: TObject);
    procedure HandleHintWake(Sender: TObject);
    procedure HandleParametersClick(Sender: TObject);
    procedure HandleQuickInfoClick(Sender: TObject);
    procedure HandleCompleteCodeClick(Sender: TObject);
    procedure HandleDeclarationBodyClick(Sender: TObject);
    procedure HookHints(AEditor: TATSynEdit);
    function ExpandSnippetAtCarets(AEditor: TATSynEdit): Boolean;
    function HintToken(AEditor: TATSynEdit; ALine, AX: Integer;
      out AToken: TTyToken): Boolean;
    procedure HandleDefinitionClick(Sender: TObject);
    procedure HandleReferencesClick(Sender: TObject);
    procedure HandleSearchClick(Sender: TObject);
    procedure HandleReplaceInFiles(Sender: TObject);
    procedure HandleUndoReplace(Sender: TObject);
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
    function DesignDeskRect: TRect;
    function DesignShown: Boolean;
    procedure HandleDesignEditText(Sender: TObject);
    procedure HandleDesignFavorites(Sender: TObject);
    procedure HandleDesignOptions(Sender: TObject);
    procedure HandleDesignShowPlace(Sender: TObject; const APath: string;
      ALine, AColumn: Integer);
    procedure OpenActiveDesign;
    procedure ReadDesignOptions;
    procedure RefreshDesign;
    procedure RequireDesignDesk;
    procedure ShowDesignWindows(AShown: Boolean);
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
    procedure BindCommands;
    procedure BindEditorDesk;
    procedure GoToPlace(const APath: string; ALine: Integer);
    procedure CreatePreferences;
    procedure HandlePreference(const AId: string);
    procedure ApplyPreference(const AId: string);
    procedure ApplyPreferences;
    procedure ApplyEditorLooks;
    procedure WriteSettingsSoon;
    procedure MakeSettingsFrame;
    procedure OpenSettings(const APage: string; const AOption: string = '');
    procedure HandleSettingsFileClick(Sender: TObject);
    procedure HandleProjectOptionsClick(Sender: TObject);
    procedure HandleRunParametersClick(Sender: TObject);
    function AcceptProjectOptions: Boolean;
    function AcceptSettings: Boolean;
    procedure HandleProjectOptionsCancelled(Sender: TObject);
    procedure HandleSettingsCancelled(Sender: TObject);
    procedure MakeProjectOptionsFrame;
    procedure DropProjectOptions;
    procedure PollProjectOptions;
    function SaveProjectOptions: Boolean;
    procedure HandleEditorOption(const AId: string);
    procedure HandleKeysChanged(Sender: TObject);
    function CaretEditor: TATSynEdit;
    function CaretLines: TTyIntegerArray;
    function EditorWithFocus: TATSynEdit;
    procedure HandleBeforeSave(ADocument: TTyDocument; AByItself: Boolean);
    procedure HandleProgramLeft(Sender: TObject);
    procedure TakeSettingsOfTheFile;
    procedure RunAutoSave;
    function ShellProfile: TTyShellProfile;
    procedure StartTerminal(const AShell: TTyShellProfile);
    procedure StartFirstTerminal;
    procedure CloseTerminal(AIndex: Integer);
    procedure CloseEndedTerminals;
    procedure FollowTerminals;
    procedure HandleTerminalMenu(Sender: TObject);
    procedure HandleTerminalShell(Sender: TObject);
    procedure HandleTerminalDefault(Sender: TObject);
    procedure AskCommand(const AId: string; var AState: TTyCommandState);
    procedure FillMenuList(const AList: string; out AItems: TTyMenuListItems);
    procedure PickFromMenuList(const AList, AId: string);
    procedure HandleSaveAsClick(Sender: TObject);
    procedure HandleSaveAllClick(Sender: TObject);
    procedure HandleReloadFromDiskClick(Sender: TObject);
    procedure HandleKeepMineClick(Sender: TObject);
    procedure HandleMergeFromDiskClick(Sender: TObject);
    procedure HandleCloseClick(Sender: TObject);
    procedure HandleCloseAllClick(Sender: TObject);
    procedure HandleExitClick(Sender: TObject);
    procedure HandleNewUnitClick(Sender: TObject);
    procedure HandleOpenProjectClick(Sender: TObject);
    procedure HandleAddFileClick(Sender: TObject);
    procedure HandleRemoveFileClick(Sender: TObject);
    procedure HandleCloseProjectClick(Sender: TObject);
    procedure HandleViewSourceClick(Sender: TObject);
    procedure HandleRebuildClick(Sender: TObject);
    procedure HandleRunProfileClick(Sender: TObject);
    procedure HandleRelaunchClick(Sender: TObject);
    procedure HandleToggleBreakpointClick(Sender: TObject);
    procedure HandlePickClick(const AId: string);
    procedure HandleShowClick(const AId: string);
    procedure HandleNextProblemClick(Sender: TObject);
    procedure HandlePreviousProblemClick(Sender: TObject);
    procedure StepProblem(AForward: Boolean);
    procedure HandleBackClick(Sender: TObject);
    procedure HandleForwardClick(Sender: TObject);
    procedure HandleAnchorEditorClick(Sender: TObject);
    procedure HandleRestartDesignerClick(Sender: TObject);
    procedure HandleActivityBarClick(Sender: TObject);
    procedure HandleToggleFormClick(Sender: TObject);
    procedure HandleKeybindingsClick(Sender: TObject);
    procedure HandleNotificationsClick(Sender: TObject);
    procedure HandleAboutClick(Sender: TObject);
    function CurrentPlace: TTyPlace;
    procedure GoToPlace(const APlace: TTyPlace);
    procedure LeavePlace(Sender: TObject);
    procedure GoToLine(const AText: string);
    function FocusedEditor: TATSynEdit;
    function ShownDesign: TTyDesignDesk;
    function LineCommentMark: UnicodeString;
    function KeyPlaces: TStringArray;
    function FindText(out AText: UnicodeString; out AVersion: QWord): Boolean;
    procedure HandleFindClosed(Sender: TObject);
    procedure HandleFindClick(Sender: TObject);
    procedure HandleFindNextClick(Sender: TObject);
    procedure HandleFindPreviousClick(Sender: TObject);
    procedure HandleReplaceClick(Sender: TObject);
    procedure RefreshRecentFiles;
    procedure RefreshRecovery;
    procedure HandleOpenClick(Sender: TObject);
    procedure HandleOutputActivate(Sender: TObject);
    procedure HandleOutputChannelChange(Sender: TObject);
    procedure HandleOutputShownChange(Sender: TObject);
    procedure NoteWorkbenchOutput(const ALine: string);
    procedure ShowLanguageReason(const AReason: string);
    procedure ActivateProblemsRow(ARow: Integer);
    function TryProblemAt(ARow: Integer; out IsHeader: Boolean;
      out Diagnostic: TCompilerDiagnostic; out OutputRow: Integer): Boolean;
    procedure HandleProblemMenu(Sender: TObject);
    procedure HandleProblemAddUnit(Sender: TObject);
    procedure HandleProblemCopy(Sender: TObject);
    procedure HandleProblemGo(Sender: TObject);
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
    function RunFacts: TTyRunFacts;
    procedure CreateRunBar;
    procedure ArrangeTitleBar(Sender: TObject);
    procedure HandleRunCommand(Sender: TObject; ACommand: TTyRunCommand);
    procedure HandleChooseMode(Sender: TObject; const AName: string);
    procedure HandleChoosePlatform(Sender: TObject; const AName: string);
    procedure HandleAddCompiler(Sender: TObject);
    procedure ChooseIn(const AProject: string; AKind: TTyProjectNodeKind;
      const AName: string);
    procedure ChooseLater(const AProject: string; AKind: TTyProjectNodeKind;
      const AName: string);
    procedure RunPendingChoice;
    procedure FollowProjectChoice;
    procedure KeepProjectChoice;
    procedure OfferCompilers;
    procedure NoteLaunched;
    procedure StartLaunch(AKind: TTyLaunchKind);
    procedure HandleSaveClick(Sender: TObject);
    procedure HandleStopClick(Sender: TObject);
    procedure HandleDebugStartClick(Sender: TObject);
    procedure HandleDebugPauseClick(Sender: TObject);
    procedure HandleDebugStepOverClick(Sender: TObject);
    procedure HandleDebugStepIntoClick(Sender: TObject);
    procedure HandleDebugStepOutClick(Sender: TObject);
    procedure HandleDebugStopClick(Sender: TObject);
    procedure HandleDebugRestartClick(Sender: TObject);
    procedure StartDebuggingAgain;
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
    procedure ToggleBreakpointAtCaret;
    procedure RefreshDebug;
    procedure RefreshDebugMarks;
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
    function DebugNeedsEverything: Boolean;
    procedure HandleAnswerTimer(Sender: TObject);
    procedure HandleActionWanted(Sender: TObject);
    procedure ExpectAnswer;
    procedure PollSoon;
    procedure HandleSecondSplitChanged(Sender: TObject);
    procedure HandleThirdSplitChanged(Sender: TObject);
    procedure BindSplitHost(ASurface: ITySplitHostSurface);
    procedure ReleaseSplitHosts;
    function PreferenceEntries: TTyCenterSettingEntries;
    procedure QueryCenter(const AQuery: string);
    procedure RenderOperations;
    procedure RenderQuickPick;
    function QuickPickSourceItems(AList: TTyQuickPickList): TTyPickItems;
    procedure ChangeText(const AId: string);
    procedure InvokeQuickPickSelection;
    procedure RunCenterItem(const AChosen: TTyCenterItem);
    procedure RunPendingQuickPick;
    procedure RenewQuickPick;
    procedure GoToSymbol(const APath: string; ALine, AColumn: Integer);
    procedure SayUses(const AText: string);
    procedure OpenUnitsFor(const AName: string);
    function HasVcsPage(const AId: string): Boolean;
    function MayMoveFiles(const ARoot: string): Boolean;
    function TryCurrentPlace(out APath: string; out ALine: Integer): Boolean;
    procedure CreateVcsDesk;
    procedure CreateDebugDesk;
    procedure CreateGroupDesk;
    procedure CreateTestingDesk;
    procedure HandleShowDebugging(Sender: TObject);
    procedure HandleShowTesting(Sender: TObject);
    procedure HandleGroupChanged(Sender: TObject);
    procedure HandlePackageBuildBegun(Sender: TObject);
    procedure HandleRunToLaunch(Sender: TObject);
    procedure IgnoreException(const AClassName: string);
    procedure ApplyDebugExceptions;
    procedure RenewVcsFont;
    procedure HandleVcsBegun(const ATitle: string);
    procedure HandleVcsChanged(Sender: TObject);
    procedure HandleVcsEnded(const ATitle: string; ASucceeded: Boolean;
      const AText: string);
    procedure HandleVcsShown(Sender: TObject);
    procedure OpenPlace(const APath: string; ALine: Integer);
    procedure OpenVcsPage(const AId, ATitle: string; APreview: Boolean);
    procedure RunCenterCommand(const AId: string);
    procedure SayGit(const AText: string);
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
    function IsShortcut(var Message: TLMKey): Boolean; override;
    procedure OpenCommandCenter;
    procedure CloseCommandCenter;
    procedure SelectTheme(ATheme: TTyProductTheme);
    procedure ToggleSideBar;
    procedure TogglePanel;
    procedure ToggleRightBar;
    procedure FilterCommandCenter(const AQuery: string);
    function RelaunchOpenPath: string;
    procedure ClickGutterForTest(ALine: Integer);
    property DebugFrame: TTyRunDebugFrame read FDebugFrame;
    property EditorDesk: TTyEditorDesk read FEditorDesk;
    property VcsDesk: TTyVcsDesk read FVcsDesk;
    property SymbolDesk: TTySymbolDesk read FSymbolDesk;
    procedure OpenCreatedProject(const APath: string);
    function WorkspaceRoot: string;
    property DebugDesk: TTyDebugDesk read FDebugDesk;
    property ProjectsFrame: TTyProjectsFrame read FProjectsFrame;
    property GroupDesk: TTyGroupDesk read FGroupDesk;
    property TestingDesk: TTyTestingDesk read FTestingDesk;
    property TestingFrame: TTyTestingFrame read FTestingFrame;
    property OutputChannels: TTyOutputChannels read FOutputChannels;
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
    procedure RevealBookmarks;
    procedure RevealFolders;
    procedure OpenTerminalForTest;
    procedure MoveActiveBottomWindowForTest(ADelta: Integer);
    procedure ToggleStartCenterForTest;
    procedure ToggleFindForTest;
    procedure NoteBuildStartedForTest;
    function ShellProfileForTest: TTyShellProfile;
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
    property Commands: TTyCommandRegistry read FCenterRegistry;
    property Hints: TTyCodeHints read FHints;
    property FindBar: TTyFindBarFrame read FFindBar;
    property KeyAssignments: TTyKeyAssignments read FKeyAssignments;
    property Preferences: TTyPreferences read FPreferences;
    property SettingsFrame: TTyOptionsFrame read FSettingsFrame;
    procedure OpenProjectOptions(const APage: string);
    property ProjectOptions: TTyProjectOptions read FProjectOptions;
    property ProjectOptionsFrame: TTyOptionsFrame
      read FProjectOptionsFrame;
    property ModeBar: TTyModeBarFrame read FModeBar;
    property ProjectFormsFrame: TTyProjectFormsFrame
      read FProjectFormsFrame;
    property ProjectPackagesFrame: TTyProjectPackagesFrame
      read FProjectPackagesFrame;
    property KeyboardFrame: TTyKeyboardFrame read FKeyboardFrame;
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
    property DesignCanvas: TTyDesignCanvasFrame read FDesignCanvas;
    property DesignDesk: TTyDesignDesk read FDesignDesk;
    function DesignerHosts: TTyDesignerHosts;
    property DesignerPackagesFrame: TTyDesignerPackagesFrame
      read FDesignerPackagesFrame;
    property DesignerConfigFolder: string read FDesignerConfigFolder
      write FDesignerConfigFolder;
    property InspectorFrame: TTyObjectInspectorFrame read FInspectorFrame;
    property PaletteFrame: TTyComponentPaletteFrame read FPaletteFrame;
    procedure InstallDesignerHost(const AFactory: ITyProcessFactory;
      const AHostPath: string);
    property WelcomeFrame: TTyWelcomeFrame read FWelcomeFrame;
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
    property Controller: TAppController read FController;
    property OutputChannelCombo: TTyComboBox read FOutputChannelCombo;
    property Settings: TTyUserSettings read FSettings;
    property TerminalOpen: Boolean read GetTerminalOpen;
    property Workspace: TTyWorkspace read FWorkspace;
  end;

var
  MainForm: TMainForm;

const
  OptionsDialogWidth = 1080;
  OptionsDialogHeight = 700;
  FlowDialogWidth = 760;
  FlowDialogHeight = 560;
  CenterSettingPrefix = 'setting:';
  DefinitionLinkTag = 7302;

resourcestring
  TerminalDefaultShell = 'Default Shell';
  SwitchWhileRunningFormat = 'Something is still running or being ' +
    'debugged: %s'#10'Stop it and open the other project?';
  SplitEditorLimitHint = 'Split Editor: three views are the most an editor shows';
  DebugWindowCaption = 'Run and Debug';
  TestingWindowCaption = 'Testing';
  CommandNeedsFile = 'Open a file first.';
  ProjectOptionsTabTitle = 'Options: %s';
  SettingsTabTitle = 'Settings';
  ReplacedInFilesFormat = 'Replaced %d in %d files.';
  ReplaceUndone = 'The files are as they were.';
  ReplaceUndoneLeftFormat = '%d files changed since and were left alone, ' +
    'such as %s.';
  CommandNothingToSave = 'The file has no changes to save.';
  CommandNeedsTab = 'No tab is open.';
  CommandNeedsProject = 'Open a project first.';
  CommandNeedsPascalFile = 'Available for a file of Pascal source.';
  CommandNeedsDesign = 'Available while a form is shown in Design.';
  CommandNeedsForm = 'Available for a unit with a form.';
  CommandNoWayBack = 'There is no earlier place to go back to.';
  CommandNoWayForward = 'There is no later place to go to.';
  CommandNoProblems = 'There are no problems.';
  CommandRightBarEmpty = 'The right side holds no window.';
  CommandAlreadyInProject = 'The file belongs to the project.';
  CommandNotInProject = 'The file does not belong to the project.';
  CommandIsMainFile = 'The program itself cannot be taken out.';
  CommandNothingToStop = 'Nothing to stop now.';
  CommandToolchainBound = 'The first Toolchain is already bound.';
  CommandDebugNeedsAStop = 'Available while a debugged program is stopped.';
  CommandDebugNeedsARun = 'Available while a debugged program runs.';
  CommandDebugNeedsASession = 'Available while a program is debugged.';
  CommandToggleBreakpointNeedsDocument = 'Open a file to set a breakpoint in.';
  DebugStateIdle = 'Not debugging.';
  DebugStateStarting = 'Starting the program...';
  DebugStateRunning = 'Running.';
  DebugStateStoppedFormat = 'Stopped (%s) at %s:%d';
  DebugStateStoppedOnlyFormat = 'Stopped (%s)';
  DebugMoveRefused = 'The next statement stays where it is';
  DebugStateThreadFormat = '%s, looking at %s';
  DebugStateExitedFormat = 'The program exited with code %d.';
  DebugStateFailedFormat = 'Debugging failed: %s';
  CommandRelaunchUnavailable =
    'Available once a build has replaced this TyFPCode''s own executable.';
  UsesToastTitle = 'Uses clause';
  VcsFailedFormat = '%s failed';
  VcsSaveFirstFormat =
    '%d files of the repository have changes that are not saved. ' +
    'Save them and go on?';
  ReloadFromDiskUnavailable =
    'Available while the active file has newer text on disk.';
  KeepMineUnavailable = 'Available while the active file has changed on disk.';
  MergeFromDiskUnavailable =
    'Available while a change on disk does not overlap your edits.';

implementation

uses
  Math, Dialogs, LCLIntf, tyControls.HotKey, LazUTF8, Clipbrd, tyControls.Terminal, tyControls.Terminal.Buffer,
  ATSynEdit_Commands,
  tyfpcode.app.commands, tyfpcode.app.keychords,
  tyfpcode.app.symbolsources, tyfpcode.lang.contextbuilder, tyControls.Controller,
  tyfpcode.core.discovery, tyfpcode.core.packagehealth, tyfpcode.core.workspacegraph,
  tyfpcode.build.directfpc,
  tyfpcode.core.toolchain,
  tyfpcode.core.version,
  tyfpcode.create.builtin, tyfpcode.create.plan,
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

  LayoutWriteDelayMs = 1000;

  RecoveryNotificationSource = 'recovery';
  SessionNotificationSource = 'session';
  LayoutNotificationSource = 'layout';

resourcestring
  SaveAsDialogTitle = 'Save As';
  AutoSaveFailedTitle = 'A file could not be saved';
  StatusCaretFormat = 'Ln %d, Col %d';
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
  RestartDesignerUnavailable = 'No form has been designed yet.';
  AddCompilerTitle = 'Folder of the Cross Compiler';
  AddCompilerNothingFormat = 'No compiler for another platform was found in ' +
    '%s. Choose the folder it is installed in, for example the one of ' +
    'fpcupdeluxe.';
  AddCompilerDone = 'Platforms added';
  ToastRelaunchTitle = 'TyFPCode was rebuilt';
  ToastRelaunchMessage = 'Click here to relaunch it with the new build.';
  SettingsSaveFailed = 'The settings file could not be written: %s';
  SettingsOpenFailed = 'The settings file could not be opened: %s';
  ModuleViewLfmCaption = 'LFM';
  ModuleViewDesignCaption = 'Design';
  ObjectInspectorWindowCaption = 'Object Inspector';
  ComponentsWindowCaption = 'Components';
  TabMenuCloseOthersCaption = 'Close Others';
  TabMenuCloseRightCaption = 'Close to the Right';
  TabMenuCloseSavedCaption = 'Close Saved';
  TabMenuCopyPathCaption = 'Copy Path';
  CommandCenterCaptionFormat = 'Search %s';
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

const
  PascalSourceFilter =
    'Pascal source and Lazarus projects (*.lpr;*.pas;*.pp;*.lpi;*.lpg;*.lpk)' +
    '|*.lpr;*.pas;*.pp;*.lpi;*.lpg;*.lpk|All files (*.*)|*.*';
  ProjectFileExtension = '.lpi';
  CenterWorkspaceFileLimit = 100;
  GroupFileExtension = '.lpg';
  PackageFileExtension = '.lpk';
  MainFormCommandLineMissingFormat =
    'The file named on the command line was not found: %s';
  AnswerIntervalMs = 10;
  DefaultDebugWidth = 360;
  DefaultSideWidth = 240;
  PollIntervalMs = 50;
  SearchNoticeAfterMs = 300;
  SettingsLookMs = 1000;

var
  OpenQuestions: Integer = 0;

type
  TWorkbenchDialogs = class(TInterfacedObject, ITyAppDialogs)
  private
    FOwner: TCustomForm;
    function Ask(const AText: string; AKind: TMsgDlgType;
      AButtons: TMsgDlgButtons): TModalResult;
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

function TWorkbenchDialogs.Ask(const AText: string; AKind: TMsgDlgType;
  AButtons: TMsgDlgButtons): TModalResult;
begin
  Inc(OpenQuestions);
  try
    Result := MessageDlg('TyFPCode', AText, AKind, AButtons, 0);
  finally
    Dec(OpenQuestions);
  end;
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
    Dialog.Title := SaveAsDialogTitle;
    if IsPascalSourcePath(ASuggestedPath) then
      Dialog.Filter := PascalSourceFilter;
    Dialog.DefaultExt := ExtractFileExt(ASuggestedPath);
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
  case Ask('Save the changes to ' + APath + ' before continuing?',
    mtConfirmation, [mbYes, mbNo, mbCancel]) of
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
  AAllowed := Ask('Run the shared task "' + ATask.Name + '" from ' +
    TaskOriginName(ATask.Origin) + ' on ' + ATargetText + ShellText +
    '?' + LineEnding + CommandText + ScopeText, mtConfirmation,
    [mbYes, mbNo]) = mrYes;
  Result := True;
end;

procedure TWorkbenchDialogs.ReportMessage(const AMessage: string);
begin
  Ask(AMessage, mtInformation, [mbOK]);
end;

function TWorkbenchDialogs.AskShutdownWithActiveOperations(
  const AOperations: string): Boolean;
begin
  Result := Ask('The following operations are still active:' + LineEnding +
    AOperations + LineEnding + 'Close TyFPCode anyway?', mtConfirmation,
    [mbYes, mbNo]) = mrYes;
end;

function TWorkbenchDialogs.AskConfirmation(const AQuestion: string): Boolean;
begin
  Result := Ask(AQuestion, mtConfirmation, [mbYes, mbNo]) = mrYes;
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

destructor TMainForm.Destroy;
var
  Index: Integer;
begin
  if Assigned(FPollTimer) then
    FPollTimer.Enabled := False;
  if Assigned(FAnswerTimer) then
    FAnswerTimer.Enabled := False;
  Application.RemoveOnUserInputHandler(@NoteUserInput);
  Application.RemoveOnDeactivateHandler(@HandleProgramLeft);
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
  if FDesignWindowsShown then
    ShowDesignWindows(False);
  WriteLayout;
  if Assigned(FJournal) and Assigned(FController) then
    for Index := 0 to FController.Documents.Count - 1 do
      if FController.Documents[Index].Modified then
        FJournal.Discard(FController.Documents[Index]);
  if Assigned(FMergeFrame) then
    FMergeFrame.Unbind;
  FreeAndNil(FDesignDesk);
  FreeAndNil(FDesignerHosts);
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
  FreeAndNil(FHints);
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
  FreeAndNil(FEditorCommands);
  FreeAndNil(FKeyAssignments);
  FreeAndNil(FAutoSave);
  FreeAndNil(FPlaces);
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
begin
  FMainMenu := TMainMenu.Create(Self);
  FMainMenu.Name := 'MainMenu';
  FMainMenu.Images := TyFPCodeMenuIcons.Images;
  FCommandMenu := TTyCommandMenu.Create(Self, FCenterRegistry, FKeybindings);
  FCommandMenu.OnFill := @FillMenuList;
  FCommandMenu.OnPick := @PickFromMenuList;
  FCommandMenu.Build(FMainMenu.Items, WorkbenchMenu);
  ToggleSideBarButton.IconFont := TyLucideFont;
  TogglePanelButton.IconFont := TyLucideFont;
  ToggleRightBarButton.IconFont := TyLucideFont;
  FMenuBar := TTyMenuBar.Create(Self);
  FMenuBar.Name := 'MenuBar';
  FMenuBar.AutoHotkeys := maAutomatic;
  FMenuBar.Menu := FMainMenu;
  FMenuBar.Parent := AppTitleBar;
  FMenuBar.Align := alLeft;
  FMenuBar.AutoSizeWidth := True;
  CreateRunBar;
  MenuBar := FMenuBar;
  {$IFNDEF DARWIN}
  Menu := nil;
  {$ENDIF}
end;

procedure TMainForm.BuildEditorMenu;

  procedure Offer(AEditor: TATSynEdit);
  begin
    AEditor.PopupText := FEditorMenu;
    AEditor.OptMouseRightClickMovesCaret := True;
  end;

begin
  FEditorMenu := TTyPopupMenu.Create(Self);
  FEditorMenu.Name := 'EditorMenu';
  FEditorMenu.Images := TyFPCodeMenuIcons.Images;
  FEditorMenu.OnPopup := @HandleEditorMenu;
  FCommandMenu.Build(FEditorMenu.Items, EditorMenu);
  Offer(FCodeEditor);
  Offer(FSecondEditor);
  Offer(FThirdEditor);
end;

procedure TMainForm.HandleEditorMenu(Sender: TObject);
begin
  FCommandMenu.Refresh(FEditorMenu.Items);
end;

function TMainForm.IsShortcut(var Message: TLMKey): Boolean;
begin
  Result := False;
end;

procedure TMainForm.BindCommands;

  procedure On_(const AId: string; AEvent: TNotifyEvent);
  begin
    FCenterRegistry.BindEvent(AId, AEvent, @AskCommand);
  end;

  procedure Show_(const AIds: array of string);
  var
    Id: string;
  begin
    for Id in AIds do
      FCenterRegistry.Bind(Id, @HandleShowClick, @AskCommand);
  end;

  procedure Pick_(const AIds: array of string);
  var
    Id: string;
  begin
    for Id in AIds do
      FCenterRegistry.Bind(Id, @HandlePickClick, @AskCommand);
  end;

begin
  On_('workbench.open', @HandleOpenClick);
  On_('workbench.save', @HandleSaveClick);
  On_('workbench.saveas', @HandleSaveAsClick);
  On_('workbench.saveall', @HandleSaveAllClick);
  On_('workbench.newitem', @HandleNewItemClick);
  On_('workbench.newunit', @HandleNewUnitClick);
  On_('workbench.newform', @HandleNewFormClick);
  On_('workbench.newdialog', @HandleNewDialogClick);
  On_('workbench.newframe', @HandleNewFrameClick);
  On_('workbench.newdatamodule', @HandleNewDataModuleClick);
  On_('workbench.reloadfromdisk', @HandleReloadFromDiskClick);
  On_('workbench.keepmine', @HandleKeepMineClick);
  On_('workbench.mergefromdisk', @HandleMergeFromDiskClick);
  On_('workbench.close', @HandleCloseClick);
  On_('workbench.closeall', @HandleCloseAllClick);
  On_('workbench.export', @HandleExportFlowClick);
  On_('workbench.exit', @HandleExitClick);
  On_('workbench.complete', @HandleCompleteClick);
  On_('workbench.parameters', @HandleParametersClick);
  On_('workbench.quickinfo', @HandleQuickInfoClick);
  On_('workbench.completecode', @HandleCompleteCodeClick);
  On_('workbench.declarationbody', @HandleDeclarationBodyClick);
  On_('workbench.find', @HandleFindClick);
  On_('workbench.findnext', @HandleFindNextClick);
  On_('workbench.findprevious', @HandleFindPreviousClick);
  On_('workbench.replace', @HandleReplaceClick);
  On_('workbench.definition', @HandleDefinitionClick);
  On_('workbench.references', @HandleReferencesClick);
  On_('workbench.rename', @HandleRenameClick);
  On_('workbench.back', @HandleBackClick);
  On_('workbench.forward', @HandleForwardClick);
  On_('workbench.nextproblem', @HandleNextProblemClick);
  On_('workbench.previousproblem', @HandlePreviousProblemClick);
  Pick_(['workbench.commandcenter', 'workbench.quickopen',
    'workbench.gotoline', 'workbench.buildcontext', 'workbench.launch',
    'workbench.toolchain', 'workbench.operations', 'workbench.encoding',
    'workbench.lineending', 'workbench.gotosymbol', 'workbench.addunit']);
  Show_(['workbench.findinfiles', 'workbench.replaceinfiles',
    'workbench.explorer',
    'workbench.bookmarks',
    'workbench.projects', 'workbench.sourcecontrol', 'workbench.debug.view',
    'workbench.testing',
    'workbench.outline', 'workbench.problems', 'workbench.output',
    'workbench.terminal', 'workbench.tasks', 'workbench.inspector',
    'workbench.components', 'workbench.sidebar', 'workbench.panel',
    'workbench.rightbar', 'workbench.resetlayout', 'workbench.theme.dark',
    'workbench.theme.light', 'workbench.apiexplorer']);
  On_('workbench.toggleform', @HandleToggleFormClick);
  On_('workbench.anchoreditor', @HandleAnchorEditorClick);
  On_('workbench.activitybar', @HandleActivityBarClick);
  On_('workbench.movewindowleft', @HandleMoveWindowLeftClick);
  On_('workbench.movewindowright', @HandleMoveWindowRightClick);
  On_('workbench.split', @HandleSplitEditorClick);
  On_('workbench.notifications', @HandleNotificationsClick);
  On_('workbench.openproject', @HandleOpenProjectClick);
  On_('workbench.closeproject', @HandleCloseProjectClick);
  On_('workbench.addfile', @HandleAddFileClick);
  On_('workbench.removefile', @HandleRemoveFileClick);
  On_('workbench.viewsource', @HandleViewSourceClick);
  On_('workbench.addcompiler', @HandleAddCompiler);
  On_('workbench.run', @HandleRunClick);
  On_('workbench.stop', @HandleStopClick);
  On_('workbench.build', @HandleBuildClick);
  On_('workbench.rebuild', @HandleRebuildClick);
  On_('workbench.buildall', @HandleProjectsBuildAll);
  On_('workbench.runprofile', @HandleRunProfileClick);
  On_('workbench.projectoptions', @HandleProjectOptionsClick);
  On_('workbench.runparameters', @HandleRunParametersClick);
  On_('workbench.deploy', @HandleDeployFlowClick);
  On_('workbench.debug.start', @HandleDebugStartClick);
  On_('workbench.debug.pause', @HandleDebugPauseClick);
  On_('workbench.debug.stepover', @HandleDebugStepOverClick);
  On_('workbench.debug.stepinto', @HandleDebugStepIntoClick);
  On_('workbench.debug.stepout', @HandleDebugStepOutClick);
  On_('workbench.debug.stop', @HandleDebugStopClick);
  On_('workbench.debug.restart', @HandleDebugRestartClick);
  On_('workbench.debug.togglebreakpoint', @HandleToggleBreakpointClick);
  On_('workbench.bindtoolchain', @HandleBindToolchainClick);
  On_('workbench.designerpackages', @HandleDesignerPackagesClick);
  On_('workbench.restartdesigner', @HandleRestartDesignerClick);
  On_('workbench.keybindings', @HandleKeybindingsClick);
  On_('workbench.settings', @HandleSettingsClick);
  On_('workbench.settingsfile', @HandleSettingsFileClick);
  FCenterRegistry.Bind('editor.wrap', @HandleEditorOption, @AskCommand);
  FCenterRegistry.Bind('editor.linenumbers', @HandleEditorOption,
    @AskCommand);
  FCenterRegistry.Bind('editor.whitespace', @HandleEditorOption,
    @AskCommand);
  FCenterRegistry.Bind('editor.minimap', @HandleEditorOption, @AskCommand);
  On_('workbench.relaunch', @HandleRelaunchClick);
  On_('workbench.startcenter', @HandleStartCenterClick);
  On_('workbench.about', @HandleAboutClick);
end;

procedure TMainForm.BindEditorDesk;
var
  Id: string;
  Number: Integer;

  procedure Bind(const AId: string);
  begin
    FCenterRegistry.Bind(AId, @FEditorDesk.RunCommand,
      @FEditorDesk.AskCommand);
  end;

begin
  for Id in EditorDeskCommands do
    Bind(Id);
  for Number := 0 to 9 do
  begin
    Bind(BookmarkSetPrefix + IntToStr(Number));
    Bind(BookmarkGoPrefix + IntToStr(Number));
  end;
end;

procedure TMainForm.GoToPlace(const APath: string; ALine: Integer);
begin
  LeavePlace(Self);
  if not FController.NavigateToLocation(APath, ALine, 1) then
    Exit;
  RefreshDocumentStrip;
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.CreatePreferences;
var
  Names: TStringArray;
  Profile: TTyShellProfile;
begin
  FAutoSave := TTyAutoSave.Create;
  Names := nil;
  for Profile in DetectShells do
    Names := Concat(Names, [Profile.Name]);
  FPreferences := TTyPreferences.Create(FSettings, Names);
  FPreferenceStore := FPreferences;
  FPreferences.OnChange := @HandlePreference;
  FKeyAssignments := TTyKeyAssignments.Create(FKeybindings, FSettings);
  FKeyAssignments.Load;
end;

function TMainForm.ShellProfile: TTyShellProfile;
begin
  Result := ShellNamed(DetectShells, FPreferences.Value(PrefShell));
end;

procedure TMainForm.StartTerminal(const AShell: TTyShellProfile);
var
  ErrorText: string;
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  FTerminalLeftEmpty := False;
  FTerminalSession := FTerminalTabs.AddSession(AShell,
    TerminalDefaultCols, TerminalDefaultRows, 0, CreateTerminalProvider,
    TerminalInheritDirectory);
  FTerminalTabs.RenameActive(AShell.Name);
  RefreshTerminalTabStrip;
  if not FTerminalSession.Open(True, ErrorText) then
  begin
    NoteWorkbenchOutput(ErrorText);
    PushTerminalOutput(RawByteString(ErrorText + #13#10));
  end;
  RefreshTerminal;
  RefreshCommandState;
end;

procedure TMainForm.StartFirstTerminal;
begin
  if not FTerminalControl.IsVisible then
    FTerminalLeftEmpty := False
  else if (FTerminalTabs.Count = 0) and not FTerminalLeftEmpty then
    StartTerminal(ShellProfile);
end;

procedure TMainForm.CloseTerminal(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= FTerminalTabs.Count) then
    Exit;
  FTerminalTabs.CloseAt(AIndex);
  SyncActiveTerminal;
  if FTerminalTabs.Count = 0 then
  begin
    FTerminalLeftEmpty := True;
    if (FBottomBar.ActiveWindow = FTerminalWin) and
      not FBottomBar.Collapsed then
      TogglePanel;
  end;
  RefreshTerminalTabStrip;
  RefreshTerminal;
  RefreshCommandState;
end;

procedure TMainForm.CloseEndedTerminals;
var
  Code, Index: Integer;
begin
  for Index := FTerminalTabs.Count - 1 downto 0 do
    if FTerminalTabs.IsTabExited(Index) and
      FTerminalTabs.Tabs[Index].TryGetExitCode(Code) and (Code = 0) then
      CloseTerminal(Index);
end;

procedure TMainForm.FollowTerminals;
var
  Index: Integer;
begin
  Index := FTerminalToClose;
  FTerminalToClose := -1;
  CloseTerminal(Index);
  StartFirstTerminal;
  RefreshTerminal;
  CloseEndedTerminals;
end;

procedure TMainForm.HandleTerminalMenu(Sender: TObject);
var
  Chosen: string;
  Choices, Item: TMenuItem;
  Shell: TTyShellProfile;
begin
  FTerminalShells := DetectShells;
  Chosen := ShellProfile.Name;
  FTerminalMenu.Items.Clear;
  for Shell in FTerminalShells do
  begin
    Item := TMenuItem.Create(FTerminalMenu);
    Item.Caption := Shell.Name;
    Item.OnClick := @HandleTerminalShell;
    FTerminalMenu.Items.Add(Item);
  end;
  Item := TMenuItem.Create(FTerminalMenu);
  Item.Caption := '-';
  FTerminalMenu.Items.Add(Item);
  Choices := TMenuItem.Create(FTerminalMenu);
  Choices.Caption := TerminalDefaultShell;
  FTerminalMenu.Items.Add(Choices);
  for Shell in FTerminalShells do
  begin
    Item := TMenuItem.Create(FTerminalMenu);
    Item.Caption := Shell.Name;
    Item.RadioItem := True;
    Item.Checked := Shell.Name = Chosen;
    Item.OnClick := @HandleTerminalDefault;
    Choices.Add(Item);
  end;
end;

procedure TMainForm.HandleTerminalShell(Sender: TObject);
begin
  StartTerminal(FTerminalShells[(Sender as TMenuItem).MenuIndex]);
end;

procedure TMainForm.HandleTerminalDefault(Sender: TObject);
begin
  FPreferences.Put(PrefShell,
    FTerminalShells[(Sender as TMenuItem).MenuIndex].Name);
end;

procedure TMainForm.WriteSettingsSoon;
begin
  FLayoutUnsaved := True;
  FLayoutWriteAt := GetTickCount64 + LayoutWriteDelayMs;
end;

procedure TMainForm.HandlePreference(const AId: string);
begin
  ApplyPreference(AId);
  WriteSettingsSoon;
end;

procedure TMainForm.ApplyEditorLooks;
var
  Path: string;
begin
  Path := '';
  if Assigned(FController) and Assigned(FController.Document) then
    Path := FController.Document.Path;
  ApplyEditorPreferences(FCodeEditor, FPreferences, Path);
  ApplyEditorPreferences(FSecondEditor, FPreferences, Path);
  ApplyEditorPreferences(FThirdEditor, FPreferences, Path);
  FEditorDesk.Folds.Enabled := FPreferences.Flag(PrefFolding);
  RenewVcsFont;
end;

procedure TMainForm.CreateDebugDesk;
var
  Id: string;
begin
  FDebugDesk := TTyDebugDesk.Create(Self, @FocusedEditor, [FCodeEditor,
    FSecondEditor, FThirdEditor], FDebugFrame);
  FDebugDesk.OnGo := @GoToPlace;
  FDebugDesk.OnChooseFrame := @ChooseDebugFrame;
  FDebugDesk.OnAsk := @HandleDebugAsk;
  FDebugDesk.OnReveal := @RevealDebugWindow;
  FDebugDesk.OnIgnore := @IgnoreException;
  FDebugDesk.OnLaunch := @HandleRunToLaunch;
  FDebugDesk.Bind(FController, FEditorDesk);
  for Id in DebugDeskCommands do
    FCenterRegistry.Bind(Id, @FDebugDesk.RunCommand,
      @FDebugDesk.AskCommand);
end;

procedure TMainForm.CreateGroupDesk;
var
  Id: string;
begin
  FGroupDesk := TTyGroupDesk.Create(Self, FProjectsFrame);
  FGroupDesk.OnChanged := @HandleGroupChanged;
  FGroupDesk.OnBuildBegun := @HandlePackageBuildBegun;
  FGroupDesk.OnGroupOpened := @AfterGroupOpened;
  FGroupDesk.OnProjectOptions := @HandleProjectOptionsClick;
  FGroupDesk.Bind(FController);
  for Id in GroupDeskCommands do
    FCenterRegistry.Bind(Id, @FGroupDesk.RunCommand,
      @FGroupDesk.AskCommand);
end;

procedure TMainForm.CreateTestingDesk;
var
  Id: string;
begin
  FTestingDesk := TTyTestingDesk.Create(Self, @FocusedEditor,
    FTestingFrame);
  FTestingDesk.OnGo := @GoToPlace;
  FTestingDesk.OnShow := @HandleShowTesting;
  FTestingDesk.Bind(FController);
  FTestingDesk.Testing.OnBuildBegun := @HandlePackageBuildBegun;
  FTestingDesk.Testing.OnDebugBegun := @HandleShowDebugging;
  for Id in TestingDeskCommands do
    FCenterRegistry.Bind(Id, @FTestingDesk.RunCommand,
      @FTestingDesk.AskCommand);
end;

procedure TMainForm.HandleShowTesting(Sender: TObject);
begin
  RevealSideWindow(FTestingWin, nil);
end;

procedure TMainForm.HandleShowDebugging(Sender: TObject);
begin
  RevealSideWindow(FDebugWin, SideWindowFocus(FDebugWin));
end;

procedure TMainForm.HandleGroupChanged(Sender: TObject);
begin
  FollowProjectChoice;
  RefreshProjectExplorer;
  SaveSession;
  RefreshCommandState;
end;

procedure TMainForm.HandlePackageBuildBegun(Sender: TObject);
begin
  NoteBuildStarted;
  RefreshCommandState;
end;

procedure TMainForm.HandleRunToLaunch(Sender: TObject);
begin
  StartLaunch(tlkDebug);
end;

procedure TMainForm.IgnoreException(const AClassName: string);
var
  Ignored: TStringArray;
begin
  Ignored := SplitOptionList(FPreferences.Value(PrefDebugIgnored));
  Insert(AClassName, Ignored, Length(Ignored));
  FPreferences.Put(PrefDebugIgnored, JoinOptionList(Ignored));
  FController.DebugContinue;
end;

procedure TMainForm.ApplyDebugExceptions;
var
  Asked: TTyDebugExceptions;
begin
  Asked.Stop := FPreferences.Flag(PrefDebugExceptions);
  Asked.Ignored := SplitOptionList(FPreferences.Value(PrefDebugIgnored));
  FController.SetDebugExceptions(Asked);
end;

procedure TMainForm.RenewVcsFont;
begin
  if Assigned(FVcsDesk) then
    FVcsDesk.SetCodeFont(FCodeEditor.Font.Name, FCodeEditor.Font.Size);
end;

procedure TMainForm.ApplyPreference(const AId: string);
var
  Coding: TTyTextCoding;
begin
  case AId of
    PrefTheme:
      begin
        ApplyProductTheme(ProductThemeFromName(
          FPreferences.Value(PrefTheme)));
        ApplyEditorThemes;
        RefreshWelcomePage;
      end;
    PrefAnimations:
      case FPreferences.Value(PrefAnimations) of
        AnimateAlways: TyDefaultController.AnimationMode := tamAlways;
        AnimateNever: TyDefaultController.AnimationMode := tamNever;
      else
        TyDefaultController.AnimationMode := tamFollowSystem;
      end;
    PrefMenuIcons:
      if FPreferences.Flag(PrefMenuIcons) then
        FMainMenu.Images := TyFPCodeMenuIcons.Images
      else
        FMainMenu.Images := nil;
    PrefLazarusFolder:
      begin
        FController.RenewAnalysisContext;
        RefreshCommandState;
      end;
    PrefConfigFolder:
      FController.UsePrimaryConfig(FPreferences.Value(PrefConfigFolder));
    PrefDebugReads:
      FController.DebugValues.ReadsProperties :=
        FPreferences.Flag(PrefDebugReads);
    PrefDebugExceptions, PrefDebugIgnored:
      ApplyDebugExceptions;
    PrefEncoding:
      if TryCodingFromId(FPreferences.Value(PrefEncoding), Coding) then
        SetFallbackCodePage(Coding.CodePage)
      else
        SetFallbackCodePage(0);
    PrefBuildFirst:
      FController.BuildsBeforeLaunch := FPreferences.Flag(PrefBuildFirst);
    PrefCrossCompilers:
      begin
        OfferCompilers;
        RefreshProjectExplorer;
        RefreshCommandState;
      end;
    PrefDesignGrid, PrefDesignGridSize, PrefDesignSnapGrid,
    PrefDesignSnapGuides, PrefDesignIcons:
      ReadDesignOptions;
  else
    if Pos('editor.', AId) = 1 then
      ApplyEditorLooks;
  end;
end;

procedure TMainForm.ApplyPreferences;
begin
  ApplyPreference(PrefAnimations);
  ApplyPreference(PrefMenuIcons);
  ApplyPreference(PrefEncoding);
  ApplyPreference(PrefDebugIgnored);
  ApplyPreference(PrefDebugReads);
  ApplyPreference(PrefBuildFirst);
  if FPreferences.Value(PrefConfigFolder) <> '' then
    ApplyPreference(PrefConfigFolder);
  ApplyEditorLooks;
end;

procedure TMainForm.HandleSettingsFileClick(Sender: TObject);
begin
  OpenSettingsFile;
end;

procedure TMainForm.HandleKeysChanged(Sender: TObject);
begin
  WriteSettingsSoon;
end;

procedure TMainForm.HandleEditorOption(const AId: string);

  procedure Swap(const APreference, AOn, AOff: string);
  begin
    if FPreferences.Value(APreference) = AOn then
      FPreferences.Put(APreference, AOff)
    else
      FPreferences.Put(APreference, AOn);
  end;

begin
  case AId of
    'editor.wrap':
      if FPreferences.Value(PrefWrap) = WrapOff then
        FPreferences.Put(PrefWrap, WrapAtWindow)
      else
        FPreferences.Put(PrefWrap, WrapOff);
    'editor.linenumbers':
      Swap(PrefLineNumbers, LineNumbersAll, LineNumbersFifth);
    'editor.whitespace': Swap(PrefWhiteSpace, WhiteSpaceAll,
      WhiteSpaceNone);
    'editor.minimap': FPreferences.Toggle(PrefMinimap);
  end;
end;

function TMainForm.CaretLines: TTyIntegerArray;

  procedure Collect(AEditor: TATSynEdit);
  var
    Index: Integer;
  begin
    if AEditor.Visible then
      for Index := 0 to AEditor.Carets.Count - 1 do
        Result := Concat(Result, [AEditor.Carets[Index].PosY]);
  end;

begin
  Result := nil;
  Collect(FCodeEditor);
  Collect(FSecondEditor);
  Collect(FThirdEditor);
end;

procedure TMainForm.HandleBeforeSave(ADocument: TTyDocument;
  AByItself: Boolean);
var
  Leave: TTyIntegerArray;
  Tidied: UnicodeString;
begin
  if not FPreferences.Flag(PrefTrimSpaces) and
    not FPreferences.Flag(PrefFinalLineEnd) then
    Exit;
  Leave := nil;
  if AByItself and (ADocument = FController.Document) then
    Leave := CaretLines;
  Tidied := TidyText(ADocument.Text, FPreferences.Flag(PrefTrimSpaces),
    FPreferences.Flag(PrefFinalLineEnd), Leave);
  if Tidied = ADocument.Text then
    Exit;
  if (ADocument = FController.Document) and FCodeEditor.Visible then
    TakeEditorText(FCodeEditor, Tidied)
  else
    FController.CommitDocumentEdit(ADocument, Tidied);
end;

procedure TMainForm.HandleProgramLeft(Sender: TObject);
begin
  FLeaving := True;
  FProgramLeft := True;
end;

procedure TMainForm.RunAutoSave;
var
  Document: TTyDocument;
  Index: Integer;
  WasLeft: Boolean;
  Now_: QWord;
  Reason, Wanted: string;
begin
  if (Application.ModalLevel > 0) or (OpenQuestions > 0) then
    Exit;
  Wanted := FPreferences.Value(PrefAutoSave);
  WasLeft := FProgramLeft or (FController.Document <> FAutoSaveShown) or
    (FLeaving and not (ActiveControl is TATSynEdit));
  FAutoSaveShown := FController.Document;
  FLeaving := False;
  FProgramLeft := False;
  if (Wanted = AutoSaveOff) or ((Wanted = AutoSaveOnLeave) and not WasLeft) then
    Exit;
  Now_ := GetTickCount64;
  FAutoSave.Look(FController.Documents, Now_);
  for Index := FController.Documents.Count - 1 downto 0 do
  begin
    Document := FController.Documents[Index];
    if not FAutoSave.Wants(Document) or ((Wanted = AutoSaveDelayed) and
      not FAutoSave.Rested(Document, Now_,
      QWord(FPreferences.Number(PrefAutoSaveDelay)))) or
      ((Document = FController.Document) and
      (FController.ActiveExternalChange.Kind <> eckNone)) then
      Continue;
    if FController.SaveQuietly(Document, Reason) then
      Continue;
    FAutoSave.Refuse(Document);
    FNotifications.Notify(ntBackgroundOutcome, AutoSaveFailedTitle, Reason,
      Document.Path);
    RenderNotifications;
  end;
end;

procedure TMainForm.TakeSettingsOfTheFile;
var
  ChangedKeys: TStringArray;
  Key: string;
  Keys: Boolean;
  Option: TTyOption;
begin
  if (GetTickCount64 < FSettingsLookAt) or FLayoutUnsaved then
    Exit;
  FSettingsLookAt := GetTickCount64 + SettingsLookMs;
  if not FSettings.TakeChanges(ChangedKeys) then
    Exit;
  Keys := False;
  for Key in ChangedKeys do
  begin
    Keys := Keys or (Pos('keys.', Key) = 1);
    if Key = UserSettingsDesignOptionsKey then
      ApplyPreference(PrefDesignGrid);
  end;
  if Keys then
  begin
    FKeyAssignments.Load;
    if Assigned(FSettingsFrame) then
      FKeyboardFrame.Refill;
  end;
  FPreferences.Reread;
  for Option in FPreferences.Options do
    for Key in ChangedKeys do
      if Key = Option.Id then
        ApplyPreference(Key);
  RefreshCommandState;
end;

procedure TMainForm.AskCommand(const AId: string;
  var AState: TTyCommandState);

  procedure Need(AHolds: Boolean; const AReason: string);
  begin
    if not AHolds and AState.Enabled then
    begin
      AState.Enabled := False;
      AState.Reason := AReason;
    end;
  end;

  procedure NeedChange(AStep: TTyChangeStep; const AReason: string);
  begin
    Need(ChangeBarOffers(AStep), AReason);
  end;

  function HasFile: Boolean;
  begin
    Result := Assigned(FController.Document) and ActiveTabShowsCode;
  end;

  function HasText: Boolean;
  begin
    Result := HasFile and not DesignShown;
  end;

  function InProject: Boolean;
  begin
    Result := HasFile and Assigned(FController.Project) and
      (FController.Project.IndexOfUnitPath(FController.Document.Path) >= 0);
  end;

  procedure Shows(AWindow: TTyToolWindow);
  begin
    AState.Checked := Assigned(AWindow) and
      (AWindow.Parent is TTyToolWindowBar) and
      not TTyToolWindowBar(AWindow.Parent).Collapsed and
      (TTyToolWindowBar(AWindow.Parent).ActiveWindow = AWindow);
  end;

begin
  if not Assigned(FController) or not Assigned(FStartCenterModel) then
    Exit;
  case AId of
    'workbench.open', 'workbench.openproject':
      Need(FController.CanOpen, AppMessageOpenWhileBusy);
    'workbench.save':
      begin
        Need(Assigned(FController.Document), AppMessageSaveNeedsDocument);
        Need(Assigned(FController.Document) and
          FController.Document.Modified, CommandNothingToSave);
      end;
    'workbench.saveas', 'workbench.encoding', 'workbench.lineending':
      Need(HasFile, AppMessageSaveNeedsDocument);
    'workbench.saveall':
      Need(FController.Documents.Count > 0, AppMessageSaveNeedsDocument);
    'workbench.close', 'workbench.closeall':
      Need(FEditorTabs.Active >= 0, CommandNeedsTab);
    'workbench.reloadfromdisk':
      begin
        NeedChange(cbsReload, ReloadFromDiskUnavailable);
        if ChangeBarOffers(cbsReload) and FChangeShownModified then
          AState.Title := CommandTitleDiscardAndReloadFromDisk
        else
          AState.Title := CommandTitleReloadFromDisk;
      end;
    'workbench.keepmine':
      NeedChange(cbsKeep, KeepMineUnavailable);
    'workbench.mergefromdisk':
      NeedChange(cbsMerge, MergeFromDiskUnavailable);
    'workbench.find', 'workbench.findnext', 'workbench.findprevious',
    'workbench.replace', 'workbench.gotoline', 'workbench.definition',
    'workbench.references', 'workbench.rename', 'workbench.complete',
    'workbench.parameters', 'workbench.quickinfo',
    'workbench.completecode', 'workbench.declarationbody',
    'workbench.addunit':
      Need(HasText, CommandNeedsFile);
    'workbench.split':
      begin
        Need(HasText, CommandNeedsFile);
        Need(FController.ActiveViewCount < Length(FHighlighters),
          SplitEditorLimitHint);
      end;
    'workbench.back':
      Need(FPlaces.CanGoBack(CurrentPlace), CommandNoWayBack);
    'workbench.forward':
      Need(FPlaces.CanGoForward(CurrentPlace), CommandNoWayForward);
    'workbench.nextproblem', 'workbench.previousproblem':
      Need(FProblems.Count > 0, CommandNoProblems);
    'workbench.explorer':
      Shows(FFilesWin);
    'workbench.projects':
      Shows(FProjectWin);
    'workbench.sourcecontrol':
      Shows(FSourceControlWin);
    'workbench.debug.view':
      Shows(FDebugWin);
    'workbench.testing':
      Shows(FTestingWin);
    'workbench.problems':
      Shows(FProblemsWin);
    'workbench.output':
      Shows(FOutputWin);
    'workbench.terminal':
      Shows(FTerminalWin);
    'workbench.tasks':
      Shows(FTasksWin);
    'workbench.inspector':
      begin
        Need(FDesignWindowsShown, CommandNeedsDesign);
        Shows(FInspectorWin);
      end;
    'workbench.components':
      begin
        Need(FDesignWindowsShown, CommandNeedsDesign);
        Shows(FPaletteWin);
      end;
    'workbench.toggleform':
      Need((FEditorTabs.Active >= 0) and
        (FEditorTabs[FEditorTabs.Active].Kind = etkModule),
        CommandNeedsForm);
    'workbench.anchoreditor', 'workbench.restartdesigner':
      Need(Assigned(FDesignDesk), RestartDesignerUnavailable);
    'workbench.sidebar':
      AState.Checked := not FLeftBar.Collapsed;
    'workbench.panel':
      AState.Checked := not FBottomBar.Collapsed;
    'workbench.rightbar':
      begin
        Need(FRightBar.WindowCount > 0, CommandRightBarEmpty);
        AState.Checked := AState.Enabled and not FRightBar.Collapsed;
      end;
    'editor.wrap':
      AState.Checked := FPreferences.Value(PrefWrap) <> WrapOff;
    'editor.linenumbers':
      AState.Checked := FPreferences.Value(PrefLineNumbers) =
        LineNumbersAll;
    'editor.whitespace':
      AState.Checked := FPreferences.Value(PrefWhiteSpace) = WhiteSpaceAll;
    'editor.minimap':
      AState.Checked := FPreferences.Flag(PrefMinimap);
    'workbench.theme.dark':
      AState.Checked := ActiveProductTheme = ptDark;
    'workbench.theme.light':
      AState.Checked := ActiveProductTheme = ptLight;
    'workbench.closeproject', 'workbench.viewsource', 'workbench.rebuild',
    'workbench.projectoptions', 'workbench.runparameters':
      begin
        Need(Assigned(FController.Project), CommandNeedsProject);
        if AId = 'workbench.rebuild' then
          Need(FController.CanBuild, AppMessageBuildWhileBusy);
      end;
    'workbench.buildall':
      begin
        Need(FController.Graph.ProjectCount > 0, CommandNeedsProject);
        Need(FController.CanBuild, AppMessageBuildWhileBusy);
      end;
    'workbench.addfile':
      begin
        Need(Assigned(FController.Project), CommandNeedsProject);
        Need(HasFile and IsPascalSourcePath(FController.Document.Path),
          CommandNeedsPascalFile);
        Need(not InProject, CommandAlreadyInProject);
      end;
    'workbench.removefile':
      begin
        Need(InProject, CommandNotInProject);
        Need(InProject and not SameFileName(FController.Document.Path,
          FController.Project.MainUnitPath), CommandIsMainFile);
      end;
    'workbench.build':
      if Assigned(FController.Document) or Assigned(FController.Project) then
        Need(FController.CanBuild, AppMessageBuildWhileBusy)
      else
        Need(FController.CanBuild, AppMessageBuildNeedsDocument);
    'workbench.run', 'workbench.debug.start':
      Need(FController.CanLaunch, AppMessageRunNeedsBuild);
    'workbench.stop':
      Need(FController.CanStop, CommandNothingToStop);
    'workbench.debug.stop', 'workbench.debug.restart':
      Need(FController.Debugging, CommandDebugNeedsASession);
    'workbench.debug.pause':
      Need(FController.DebugState = dcsRunning, CommandDebugNeedsARun);
    'workbench.debug.stepover', 'workbench.debug.stepinto',
    'workbench.debug.stepout':
      Need(FController.DebugState = dcsStopped, CommandDebugNeedsAStop);
    'workbench.debug.togglebreakpoint':
      Need(Assigned(FController.Document),
        CommandToggleBreakpointNeedsDocument);
    'workbench.bindtoolchain':
      begin
        Need(FStartCenterModel.Registry.Count > 0,
          StartCenterDetailNoToolchain);
        Need((FStartCenterModel.Registry.Count > 0) and
          (FStartCenterModel.Registry[0].Id <>
          FStartCenterModel.BoundToolchainId), CommandToolchainBound);
      end;
    'workbench.relaunch':
      Need(FController.RelaunchAvailable, CommandRelaunchUnavailable);
  end;
end;

procedure TMainForm.FillMenuList(const AList: string;
  out AItems: TTyMenuListItems);

  procedure Add(const AId, ATitle, AHint: string; AChecked: Boolean);
  var
    Item: TTyMenuListItem;
  begin
    Item.Id := AId;
    Item.Title := ATitle;
    Item.Hint := AHint;
    Item.Checked := AChecked;
    AItems := Concat(AItems, [Item]);
  end;

var
  Entry, ShownMode: string;
  Platform: TTyPlatform;
begin
  AItems := nil;
  if not Assigned(FController) then
    Exit;
  ShownMode := FController.ActiveConfiguration;
  if (ShownMode = '') and Assigned(FController.Project) then
    ShownMode := FController.Project.DefaultBuildModeName;
  case AList of
    MenuListRecent:
      for Entry in FWelcomeRecent do
        Add(Entry, Entry, '', False);
    MenuListModes:
      for Entry in BuildModeNames do
        Add(Entry, Entry, '', SameText(Entry, ShownMode));
    MenuListPlatforms:
      if Assigned(FController.Project) then
        for Platform in FController.Platforms do
          Add(Platform.Name, Platform.Caption, '',
            Platform.Name = FController.ActivePlatform.Name);
  end;
end;

procedure TMainForm.PickFromMenuList(const AList, AId: string);
begin
  case AList of
    MenuListRecent: OpenDocument(AId);
    MenuListModes: ChooseIn('', pnkBuildMode, AId);
    MenuListPlatforms: ChooseIn('', pnkPlatform, AId);
  end;
end;

procedure TMainForm.HandleSaveAsClick(Sender: TObject);
begin
  if FController.SaveAs then
  begin
    AfterDocumentOpened(FController.Document.Path);
    RefreshDocumentStrip;
  end;
  RefreshCommandState;
end;

procedure TMainForm.HandleSaveAllClick(Sender: TObject);
begin
  FController.SaveAll;
  RefreshDocumentStrip;
  RefreshCommandState;
end;

procedure TMainForm.HandleReloadFromDiskClick(Sender: TObject);
begin
  RequestChangeStep(cbsReload);
end;

procedure TMainForm.HandleKeepMineClick(Sender: TObject);
begin
  RequestChangeStep(cbsKeep);
end;

procedure TMainForm.HandleMergeFromDiskClick(Sender: TObject);
begin
  RequestChangeStep(cbsMerge);
end;

procedure TMainForm.HandleCloseClick(Sender: TObject);
begin
  CloseActiveTab;
end;

procedure TMainForm.HandleCloseAllClick(Sender: TObject);
var
  Index: Integer;
begin
  for Index := FEditorTabs.Count - 1 downto 0 do
    if (Index < FEditorTabs.Count) and not CloseTab(Index) then
      Exit;
end;

procedure TMainForm.HandleExitClick(Sender: TObject);
begin
  FExitWanted := True;
  PollSoon;
end;

procedure TMainForm.HandleNewUnitClick(Sender: TObject);
begin
  CreateItem(BuiltinUnitId);
end;

procedure TMainForm.HandleOpenProjectClick(Sender: TObject);
begin
  HandleOpenClick(Sender);
end;

procedure TMainForm.HandleCloseProjectClick(Sender: TObject);
var
  Index: Integer;
  Path: string;
begin
  if not Assigned(FController.Project) then
    Exit;
  for Index := FEditorTabs.Count - 1 downto 0 do
  begin
    Path := FEditorTabs[Index].Path;
    if (Path <> '') and
      (FController.Project.IndexOfUnitPath(Path) >= 0) and
      not CloseTab(Index) then
      Exit;
  end;
  FController.CloseProject;
  RefreshProjectExplorer;
  RefreshOutline;
  RefreshDocumentStrip;
  SaveSession;
  RefreshCommandState;
end;

procedure TMainForm.HandleAddFileClick(Sender: TObject);
begin
  FController.AddToProject(FController.Document.Path);
  RefreshProjectExplorer;
  RefreshCommandState;
end;

procedure TMainForm.HandleRemoveFileClick(Sender: TObject);
begin
  FController.RemoveFromProject(FController.Document.Path);
  RefreshProjectExplorer;
  RefreshCommandState;
end;

procedure TMainForm.HandleViewSourceClick(Sender: TObject);
begin
  LeavePlace(Sender);
  OpenDocument(FController.Project.MainUnitPath);
end;

procedure TMainForm.HandleRebuildClick(Sender: TObject);
begin
  if FController.BuildProject(FController.Project.Path, biRebuild) then
    NoteBuildStarted;
  RefreshCommandState;
end;

procedure TMainForm.HandleRunProfileClick(Sender: TObject);
begin
  RunActiveProfile;
end;

procedure TMainForm.HandleRelaunchClick(Sender: TObject);
begin
  FRelaunchRequested := True;
end;

procedure TMainForm.HandleToggleBreakpointClick(Sender: TObject);
begin
  ToggleBreakpointAtCaret;
end;

procedure TMainForm.HandlePickClick(const AId: string);
begin
  case AId of
    'workbench.commandcenter': OpenQuickPick(qplCommands);
    'workbench.quickopen': OpenQuickPick(qplQuickOpen);
    'workbench.gotoline': OpenQuickPick(qplGoToLine);
    'workbench.gotosymbol': OpenQuickPick(qplSymbols);
    'workbench.addunit': OpenQuickPick(qplUnits);
    'workbench.git.branch': OpenQuickPick(qplBranches);
    'workbench.buildcontext': OpenQuickPick(qplBuildContext);
    'workbench.launch': OpenQuickPick(qplLaunch);
    'workbench.toolchain': OpenQuickPick(qplToolchain);
    'workbench.operations': OpenOperations;
    'workbench.encoding': OpenQuickPick(qplEncoding);
    'workbench.lineending': OpenQuickPick(qplLineEnding);
  end;
end;

procedure TMainForm.HandleShowClick(const AId: string);

  procedure Reveal(AWindow: TTyToolWindow);
  begin
    RevealSideWindow(AWindow, SideWindowFocus(AWindow));
  end;

begin
  case AId of
    'workbench.findinfiles': RevealSearch;
    'workbench.replaceinfiles':
      begin
        FSearchFrame.ShowReplace(True);
        RevealSearch;
      end;
    'workbench.explorer': RevealFolders;
    'workbench.projects': Reveal(FProjectWin);
    'workbench.sourcecontrol': Reveal(FSourceControlWin);
    'workbench.debug.view': Reveal(FDebugWin);
    'workbench.testing': Reveal(FTestingWin);
    'workbench.outline': RevealOutline;
    'workbench.bookmarks': RevealBookmarks;
    'workbench.problems': SelectBottomPage(LayoutPageProblems);
    'workbench.output': SelectBottomPage(LayoutPageOutput);
    'workbench.tasks': SelectBottomPage(LayoutPageTasks);
    'workbench.terminal':
      begin
        SelectBottomPage(LayoutPageTerminal);
        HandleTerminalClick(Self);
      end;
    'workbench.inspector': Reveal(FInspectorWin);
    'workbench.components': Reveal(FPaletteWin);
    'workbench.sidebar': ToggleSideBar;
    'workbench.panel': TogglePanel;
    'workbench.rightbar': ToggleRightBar;
    'workbench.resetlayout': ResetToolWindowLayout;
    'workbench.theme.dark': SelectTheme(ptDark);
    'workbench.theme.light': SelectTheme(ptLight);
    'workbench.apiexplorer': OpenApiExplorer;
  end;
end;

procedure TMainForm.StepProblem(AForward: Boolean);
var
  Node: TTyTreeNodeId;
  Row, Step, Total: Integer;
begin
  Total := FProblemsFrame.View.RowCount;
  Row := FProblemsFrame.View.RowForNode(FProblemsFrame.Surface.SelectedNode);
  if (Row < 0) and not AForward then
    Row := 0;
  for Step := 1 to Total do
  begin
    Row := (Row + 2 * Ord(AForward) - 1 + Total) mod Total;
    Node := FProblemsFrame.View.NodeForRow(Row);
    if FProblemsFrame.View.GroupFileForNode(Node) <> '' then
      Continue;
    LeavePlace(Self);
    FProblemsFrame.Surface.SelectNode(Node);
    ActivateProblemsRow(Row);
    Exit;
  end;
end;

procedure TMainForm.HandleNextProblemClick(Sender: TObject);
begin
  StepProblem(True);
end;

procedure TMainForm.HandlePreviousProblemClick(Sender: TObject);
begin
  StepProblem(False);
end;

function TMainForm.CurrentPlace: TTyPlace;
begin
  Result := Default(TTyPlace);
  if not Assigned(FController.Document) or
    (CaretEditor.Carets.Count = 0) then
    Exit;
  Result := PlaceAt(FController.Document.Path,
    CaretEditor.Carets[0].PosY + 1, CaretEditor.Carets[0].PosX + 1);
end;

procedure TMainForm.LeavePlace(Sender: TObject);
begin
  FPlaces.Leave(CurrentPlace);
end;

procedure TMainForm.GoToPlace(const APlace: TTyPlace);
begin
  if not FController.NavigateToLocation(APlace.Path, APlace.Line,
    APlace.Column) then
    Exit;
  RefreshDocumentStrip;
  RefreshCommandState;
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.GoToLine(const AText: string);
var
  Column, Line: Integer;
begin
  if not Assigned(FController.Document) or
    not TryReadPlace(AText, FCodeEditor.Strings.Count, Line, Column) then
    Exit;
  LeavePlace(Self);
  GoToPlace(PlaceAt(FController.Document.Path, Line, Column));
end;

procedure TMainForm.HandleBackClick(Sender: TObject);
var
  Place: TTyPlace;
begin
  if FPlaces.GoBack(CurrentPlace, Place) then
    GoToPlace(Place);
end;

procedure TMainForm.HandleForwardClick(Sender: TObject);
var
  Place: TTyPlace;
begin
  if FPlaces.GoForward(CurrentPlace, Place) then
    GoToPlace(Place);
end;

procedure TMainForm.HandleAnchorEditorClick(Sender: TObject);
begin
  FDesignDesk.ToggleAnchorEditor;
end;

procedure TMainForm.HandleRestartDesignerClick(Sender: TObject);
begin
  FDesignDesk.Designer.Restart(False);
end;

procedure TMainForm.HandleActivityBarClick(Sender: TObject);
begin
  FocusActivityBar;
end;

procedure TMainForm.HandleToggleFormClick(Sender: TObject);
begin
  if FEditorTabs[FEditorTabs.Active].View = mvDesign then
    ShowModuleView(mvCode)
  else
    ShowModuleView(mvDesign);
end;

procedure TMainForm.HandleKeybindingsClick(Sender: TObject);
begin
  OpenKeybindings;
end;

procedure TMainForm.HandleNotificationsClick(Sender: TObject);
begin
  ToggleNotifications;
end;

procedure TMainForm.HandleAboutClick(Sender: TObject);
begin
  ShowAboutBox(AboutText(ShortProductVersion,
    FController.ToolchainVersion));
end;

function TMainForm.EditorWithFocus: TATSynEdit;
begin
  Result := nil;
  if ActiveControl is TATSynEdit then
    Result := TATSynEdit(ActiveControl);
end;

function TMainForm.CaretEditor: TATSynEdit;
begin
  Result := EditorWithFocus;
  if not Assigned(Result) then
    Result := FCodeEditor;
end;

function TMainForm.FocusedEditor: TATSynEdit;
begin
  if ActiveControl is TATSynEdit then
    Exit(TATSynEdit(ActiveControl));
  Result := nil;
  if Assigned(FCodeEditor) and Assigned(FController) and
    Assigned(FController.Document) and ActiveTabShowsCode and
    not DesignShown then
    Result := FCodeEditor;
end;

function TMainForm.ShownDesign: TTyDesignDesk;
begin
  Result := nil;
  if Assigned(FDesignDesk) and DesignShown then
    Result := FDesignDesk;
end;

function TMainForm.LineCommentMark: UnicodeString;
var
  Lexer: TTyLineLexer;
begin
  Result := '';
  if not Assigned(FController.Document) then
    Exit;
  Lexer := LineLexerForFile(FController.Document.Path);
  if Assigned(Lexer) then
    Result := Lexer.LineComment;
end;

function TMainForm.KeyPlaces: TStringArray;
begin
  Result := nil;
  if ActiveControl is TATSynEdit then
    Result := [PlaceEditor];
end;

function TMainForm.FindText(out AText: UnicodeString;
  out AVersion: QWord): Boolean;
begin
  AText := '';
  AVersion := 0;
  Result := Assigned(FController) and Assigned(FController.Document);
  if not Result then
    Exit;
  AText := FController.Document.Text;
  AVersion := FController.Document.Version;
end;

procedure TMainForm.StoreLayout;
begin
  if not Assigned(FLayout) or not Assigned(FSettings) then
    Exit;
  TakeDebugWidth;
  FSettings.LayoutBottomPage := FLayout.ActivePage;
  FSettings.LayoutBottomCollapsed := FLayout.BottomCollapsed;
  FSettings.LayoutLeftCollapsed := FLayout.LeftCollapsed;
  FSettings.LayoutRightCollapsed := FLayout.RightCollapsed;
  if Assigned(FToolMgr) and not Assigned(FRefactorPreviewWin) and
    not FDesignWindowsShown then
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
  Editors[0] := FCodeEditor;
  Editors[1] := FSecondEditor;
  Editors[2] := FThirdEditor;
  for Index := 0 to 2 do
    Editors[Index].OptTabSpaces := FPreferences.Flag(PrefTabSpaces) and
      not NeedsTabs(Path);
  Lexer := LineLexerForFile(Path);
  if (Path = '') or not Assigned(Lexer) then
    Exit;
  for Index := 0 to 2 do
  begin
    FHighlighters[Index] := TTyLexerHighlighter.Create(nil, Lexer);
    Editors[Index].AdapterForHilite := FHighlighters[Index];
    Editors[Index].Invalidate;
  end;
end;

procedure TMainForm.ShowRightBarToggle;
var
  Wanted: Boolean;
begin
  if not Assigned(FRightBar) then
    Exit;
  Wanted := FRightBar.WindowCount > 0;
  if Wanted and not ToggleRightBarButton.Visible then
    ToggleRightBarButton.Left := TogglePanelButton.Left +
      TogglePanelButton.Width;
  ToggleRightBarButton.Visible := Wanted;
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
begin
  if not Assigned(FLayout) then
    Exit;
  if Assigned(FCodeHost) then
    FCodeHost.Align := alClient;
  if Assigned(FRefactorPreviewWin) and
    (FBottomBar.ActiveWindow = FRefactorPreviewWin) then
    Exit;
  FBottomBarBusy := True;
  try
  if Assigned(FBottomBar) and Assigned(FOutputWin) then
    if (FLayout.ActivePage = LayoutPageOutput) and not FLayout.BottomCollapsed then
      FBottomBar.ActiveWindow := FOutputWin;
  if Assigned(FBottomBar) and Assigned(FProblemsWin) then
    if (FLayout.ActivePage = LayoutPageProblems) and not FLayout.BottomCollapsed then
      FBottomBar.ActiveWindow := FProblemsWin;
  if Assigned(FBottomBar) and Assigned(FTerminalWin) then
    if (FLayout.ActivePage = LayoutPageTerminal) and not FLayout.BottomCollapsed then
      FBottomBar.ActiveWindow := FTerminalWin;
  if Assigned(FBottomBar) and Assigned(FTasksWin) then
    if (FLayout.ActivePage = LayoutPageTasks) and not FLayout.BottomCollapsed then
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
  begin
    FBottomBar.ActiveWindow := BottomWindowForPage(APageId);
    if FBottomBar.Collapsed then
      TogglePanel;
  end;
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
  TerminalProfile: TTyShellProfile;
  Placeholder: TTyPanel;
  TerminalProvider: ITyTerminalProvider;
  TerminalPty: TTyTerminalWindowsPty;
  ManageCommand: TTyToolWindowCommand;
  MouseActions: TATEditorMouseActions;
begin
  FPlaces := TTyPlaceHistory.Create;
  FCenterRegistry := TTyCommandRegistry.Create;
  FCenterEngine := TTyCommandCenter.Create(FCenterRegistry);
  RegisterWorkbenchCommands(FCenterRegistry);
  FKeybindings := TTyKeybindingRegistry.Create;
  RegisterWorkbenchKeys(FKeybindings);
  FEditorCommands := TTyEditorCommands.Create(Self, FCenterRegistry,
    @FocusedEditor, @ShownDesign, @LineCommentMark);
  BindCommands;
  BuildWorkbenchMenu;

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
  FProblemsFrame.ProblemsMenu.OnPopup := @HandleProblemMenu;
  FProblemsFrame.GoItem.OnClick := @HandleProblemGo;
  FProblemsFrame.CopyItem.OnClick := @HandleProblemCopy;
  FProblemsFrame.AddUnitItem.OnClick := @HandleProblemAddUnit;

  FTasksFrame := TTyTasksFrame.Create(Self);
  FTasksFrame.Name := 'TasksFrame';
  FTasksFrame.Parent := Surface;
  FTasksFrame.Align := alClient;


  FTestingFrame := TTyTestingFrame.Create(Self);
  FTestingFrame.Name := 'TestingFrame';
  FTestingFrame.Parent := Surface;
  FTestingFrame.Align := alClient;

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
  FDebugFrame.RestartButton.OnClick := @HandleDebugRestartClick;
  FDebugFrame.OnColumns := @HandleDebugColumns;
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
  FProjectsFrame.AddCompilerItem.OnClick := @HandleAddCompiler;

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

  FSearchFrame := TTySearchFrame.Create(Self);
  FSearchFrame.Name := 'SearchFrame';
  FSearchFrame.Parent := Surface;
  FSearchFrame.Align := alClient;
  FSearchFrame.ResultsTree.OnNodeDblClick := @HandleSearchActivate;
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
  GiveToolIcon(FSplitEditorButton, 'columns-2');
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
  FCodeEditor.OptRulerVisible := False;
  FCodeEditor.OptUndoForCaretJump := False;
  InstallEditorScrollbars(FCodeEditor);
  InstallEditorKeys(FCodeEditor);
  FCodeEditor.OnResize := @HandleEditorResize;

  FSecondEditor := TATSynEdit.Create(Self);
  FSecondEditor.Name := 'SecondEditor';
  FSecondEditor.Parent := FCodeHost;
  FSecondEditor.Align := alRight;
  FSecondEditor.Width := 360;
  FSecondEditor.OptRulerVisible := False;
  FSecondEditor.OptUndoForCaretJump := False;
  InstallEditorScrollbars(FSecondEditor);
  InstallEditorKeys(FSecondEditor);
  FSecondEditor.OnResize := @HandleEditorResize;
  FSecondEditor.Visible := False;

  FThirdEditor := TATSynEdit.Create(Self);
  FThirdEditor.Name := 'ThirdEditor';
  FThirdEditor.Parent := FCodeHost;
  FThirdEditor.Align := alRight;
  FThirdEditor.Width := 360;
  FThirdEditor.OptRulerVisible := False;
  FThirdEditor.OptUndoForCaretJump := False;
  InstallEditorScrollbars(FThirdEditor);
  InstallEditorKeys(FThirdEditor);
  FThirdEditor.OnResize := @HandleEditorResize;
  FThirdEditor.Visible := False;
  FCodeEditor.OnKeyDown := @HandleCodeEditorKey;
  FSecondEditor.OnKeyDown := @HandleCodeEditorKey;
  FThirdEditor.OnKeyDown := @HandleCodeEditorKey;
  BuildEditorMenu;
  FCodeEditor.OnClickGutter := @HandleCodeGutterClick;
  FSecondEditor.OnClickGutter := @HandleCodeGutterClick;
  FThirdEditor.OnClickGutter := @HandleCodeGutterClick;
  FEditorDesk := TTyEditorDesk.Create(Self, [FCodeEditor, FSecondEditor,
    FThirdEditor], @FocusedEditor);
  FEditorDesk.OnGo := @GoToPlace;
  FSymbolDesk := TTySymbolDesk.Create(Self, @FocusedEditor);
  FSymbolDesk.OnGo := @GoToSymbol;
  FSymbolDesk.OnSay := @SayUses;
  BindEditorDesk;
  InitEditorMouseActions(MouseActions, True);
  FCodeEditor.MouseActions := MouseActions;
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
  BuildTabBodies;

  FFindBar := TTyFindBarFrame.Create(Self);
  FFindBar.Name := 'FindBar';
  FFindBar.Visible := False;
  FFindBar.Parent := FCodeHost;
  FFindBar.Align := alTop;
  FFindBar.Top := FEditorToolbar.Top + FEditorToolbar.Height;
  FFindBar.Bind(FCodeEditor, @EditorWithFocus, @FindText);
  FFindBar.OnJump := @LeavePlace;
  FFindBar.OnClosed := @HandleFindClosed;

  FRegistry := TTyToolchainRegistry.Create;
  FSettings := TTyUserSettings.Create(TyFPCodeUserDataDirectory);
  FSettings.Load;
  CreatePreferences;
  FLayout := TTyLayoutModel.Create;
  FLayout.SelectPage(FSettings.LayoutBottomPage);
  if FSettings.LayoutBottomCollapsed then
    FLayout.ToggleBottom;
  FLayout.SetLeftCollapsed(FSettings.LayoutLeftCollapsed);
  FLayout.SetRightCollapsed(FSettings.LayoutRightCollapsed);
  ApplyLayout;

  FWorkspace := TTyWorkspace.Create;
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
    TTyProcessTreeFactory.Create, ShortProductVersion, '', WorkerPath);
  FController.OnBeforeSave := @HandleBeforeSave;
  FEditorDesk.Bind(FController);
  FSymbolDesk.Bind(FController);
  CreateVcsDesk;
  CreateDebugDesk;
  CreateGroupDesk;
  CreateTestingDesk;
  FController.SetRunningExecutable(ParamStr(0), CommandLineSwitches);
  RemoveSetAsideCopies(ParamStr(0));
  OfferCompilers;

  FProjectView := FProjectsFrame.View;
  FSearchView := FSearchFrame.View;

  FQuickPickFrame := TTyQuickPickFrame.Create(Self);
  FQuickPickFrame.Name := 'QuickPickFrame';
  FQuickPickFrame.Visible := False;
  FQuickPickFrame.Parent := Surface;
  FQuickPickFrame.OnQueryChange := @HandleQuickPickQueryChange;
  FQuickPickFrame.OnInvokeRequest := @HandleQuickPickInvokeRequest;
  FQuickPickFrame.OnCloseRequest := @HandleQuickPickCloseRequest;
  FQuickPick := TTyPopover.Create(Self);
  FQuickPick.Name := 'QuickPickPopover';
  FQuickPick.ShowArrow := False;
  FQuickPick.AnimationsEnabled := False;
  FQuickPick.CloseOnEscape := True;
  FQuickPick.CloseOnClickOutside := True;
  FQuickPick.Content := FQuickPickFrame;
  FQuickPick.KeepContent := True;
  FQuickPick.OnShow := @HandleQuickPickShow;
  FQuickPick.OnHide := @HandleQuickPickHide;
  FRenameFrame := TTyRenameFrame.Create(Self);
  FRenameFrame.Name := 'RenameFrame';
  FRenameFrame.Visible := False;
  FRenameFrame.Parent := Surface;
  FRenameFrame.OnApplyRequest := @HandleRenameApplyRequest;
  FRenameFrame.OnPreviewRequest := @HandleRenamePreviewRequest;
  FRenameFrame.OnCancelRequest := @HandleRenameCancelRequest;
  FRenamePopover := TTyPopover.Create(Self);
  FRenamePopover.Name := 'RenamePopover';
  FRenamePopover.CloseOnEscape := False;
  FRenamePopover.ShowArrow := True;
  FRenamePopover.Placement := ppBottomLeft;
  FRenamePopover.AnimationsEnabled := False;
  FRenamePopover.Content := FRenameFrame;
  FRenamePopover.KeepContent := True;
  FRenamePopover.OnShow := @HandleRenameShow;
  FRenamePopover.OnHide := @HandleRenameHide;

  FOperations := TTyOperationCenter.Create;

  FNotifications := TTyNotificationCenter.Create;
  FNotificationsFrame := TTyNotificationsFrame.Create(Self);
  FNotificationsFrame.Name := 'NotificationsFrame';
  FNotificationsFrame.Visible := False;
  FNotificationsFrame.Parent := Surface;
  FNotificationsFrame.OnRowActivate := @HandleNotificationsRowActivate;
  FNotificationsFrame.OnClearRequest := @HandleNotificationsClear;
  FNotificationsPopover := TTyPopover.Create(Self);
  FNotificationsPopover.Name := 'NotificationsPopover';
  FNotificationsPopover.ShowArrow := True;
  FNotificationsPopover.Placement := ppTopRight;
  FNotificationsPopover.AnimationsEnabled := False;
  FNotificationsPopover.CloseOnEscape := True;
  FNotificationsPopover.CloseOnClickOutside := True;
  FNotificationsPopover.Content := FNotificationsFrame;
  FNotificationsPopover.KeepContent := True;
  FNotificationsPopover.OnShow := @HandleNotificationsShow;
  FNotificationsPopover.OnHide := @HandleNotificationsHide;
  FNotificationProducer := TTyNotificationProducer.Create(FNotifications);
  FOpenOperationId := '';
  FOpenOperationKind := aosIdle;

  FToasts := TTyToastCenter.Create;
  FToastCards := TList.Create;
  FClosedToasts := TList.Create;

  KeyPreview := True;
  OnKeyDown := @HandleCompletionKey;
  FHints := TTyCodeHints.Create(Self, FCodeHost, FController, FPreferences,
    FSnippetCatalog);
  FHints.OnActiveEditor := @FocusedEditor;
  FHints.OnExpandSnippet := @ExpandSnippetAtCarets;
  FHints.OnReason := @ShowLanguageReason;
  FHints.OnToken := @HintToken;
  FHints.OnWake := @HandleHintWake;
  HookHints(FCodeEditor);
  HookHints(FSecondEditor);
  HookHints(FThirdEditor);

  FOutlineView := FOutlineFrame.View;
  FTerminalTabs := TTyTerminalTabList.Create;
  FTerminalToClose := -1;
  TerminalProvider := CreateTerminalProvider;
  FTerminalBehindConPty :=
    Pos(TerminalConPtyProviderKind, TerminalProvider.ProviderKind) > 0;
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
    TTyToolchainDiscovery.Create(TTyProcessTreeFactory.Create), FRegistry,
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
  FSearchFrame.OnSearch := @HandleSearchClick;
  FSearchFrame.OnReplace := @HandleReplaceInFiles;
  FSearchFrame.OnUndo := @HandleUndoReplace;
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
    FToolImages.Names.Add('search');
    FToolImages.Names.Add('bug');
    FToolImages.Names.Add('square-pen');
    FToolImages.Names.Add('scroll-text');
    FToolImages.Names.Add('triangle-alert');
    FToolImages.Names.Add('square-terminal');
    FToolImages.Names.Add('list-checks');
    FToolImages.Names.Add('git-branch');
    FToolImages.Names.Add('settings');
    FToolImages.Names.Add('sliders-horizontal');
    FToolImages.Names.Add('component');
    FToolImages.Names.Add('flask-conical');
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
  FLeftBar.OnChange := @HandleLeftBarChange;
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
  FInspectorWin := TTyToolWindow.Create(Self);
  FInspectorWin.Name := 'ObjectInspectorWin';
  FInspectorWin.Caption := ObjectInspectorWindowCaption;
  FInspectorWin.ImageName := 'sliders-horizontal';
  FInspectorFrame := TTyObjectInspectorFrame.Create(Self);
  FInspectorFrame.Name := 'ObjectInspector';
  FInspectorFrame.Parent := FInspectorWin;
  FInspectorFrame.OnFavorites := @HandleDesignFavorites;
  FInspectorFrame.Align := alClient;
  FPaletteWin := TTyToolWindow.Create(Self);
  FPaletteWin.Name := 'ComponentsWin';
  FPaletteWin.Caption := ComponentsWindowCaption;
  FPaletteWin.ImageName := 'component';
  FPaletteFrame := TTyComponentPaletteFrame.Create(Self);
  FPaletteFrame.Name := 'ComponentPalette';
  FPaletteFrame.Parent := FPaletteWin;
  FPaletteFrame.Align := alClient;
  FWantedView := -1;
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
  FEditorDesk.BookmarksFrame.Parent := FExplorerSections.BookmarksSection;
  FEditorDesk.BookmarksFrame.Align := alClient;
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
  FTestingWin := TTyToolWindow.Create(Self);
  FTestingWin.Name := 'TestingWin';
  FTestingWin.Caption := TestingWindowCaption;
  FTestingWin.ImageName := 'flask-conical';
  FTestingWin.Parent := FLeftBar;
  FTestingFrame.Parent := FTestingWin;
  FTestingFrame.Align := alClient;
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
  FTerminalMenu := TTyPopupMenu.Create(Self);
  FTerminalMenu.Name := 'TerminalShellMenu';
  FTerminalNewButton := TTyDropDownButton.Create(Self);
  FTerminalNewButton.Name := 'TerminalNewTabButton';
  FTerminalNewButton.Caption := '+';
  FTerminalNewButton.DropDownMenu := FTerminalMenu;
  FTerminalNewButton.OnDropDown := @HandleTerminalMenu;
  FTerminalNewButton.Parent := ActionsHost;
  FTerminalNewButton.Width := 44;
  FTerminalNewButton.Height := 22;
  FTerminalNewButton.StyleClass := 'ghost';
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
  GiveToolIcon(FTerminalCloseButton, 'x');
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
  GiveToolIcon(FTerminalRenameButton, 'square-pen');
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
  GiveToolIcon(ProjectsBuildAllButton, 'hammer');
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
  GiveToolIcon(ProjectsCollapseButton, 'chevrons-down-up');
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
  FLeftBar.ActiveWindow := FFilesWin;
  if Assigned(FToolMgr) then
    FToolMgr.CaptureDefaultLayout;
  if Assigned(FToolMgr) and Assigned(FSettings) and (FSettings.ToolWindowLayout <> '') then
  begin
    FToolMgr.LoadLayoutFromString(FSettings.ToolWindowLayout);
    if Pos('|leftActive=OutlineWin|', FSettings.ToolWindowLayout) > 0 then
      FLeftBar.ActiveWindow := FFilesWin;
  end;
  ReadDebugWidth;
  RestoreExplorerSections;
  ReadDesignOptions;
  ApplyPreferences;
  FDesignCanvas.OnOptionsChange := @HandleDesignOptions;
  ApplyLayout;
  ShowRightBarToggle;
  FToolWindowsLoading := False;
  FWarmer := TTyWindowWarmer.Create(Self);
  FWarmer.AddPopover(FQuickPick);
  FWarmer.AddPopover(FNotificationsPopover);
  FWarmer.AddPopover(FRenamePopover);
  Application.AddOnUserInputHandler(@NoteUserInput);
  Application.AddOnDeactivateHandler(@HandleProgramLeft);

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
  FollowProjectChoice;
  if Assigned(FRunBar) then
  begin
    FRunBar.Display(RunFacts);
    ArrangeTitleBar(nil);
  end;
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
end;

procedure TMainForm.QueryCenter(const AQuery: string);
var
  ApiEntries: TTyCenterCatalogEntries;
  ApiNodes: TTyApiNodes;
  CatalogTemplates: TTyCenterCatalogEntries;
  DesignerComponents: TTyCenterDesignerEntries;
  DesignerForms: TTyCenterDesignerEntries;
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
  if Assigned(FDesignDesk) then
    with FDesignDesk.Designer.Scene do
      if RootName <> '' then
      begin
        SetLength(DesignerForms, 1);
        DesignerForms[0].Name := RootName;
        DesignerForms[0].ClassName := RootClass;
        DesignerForms[0].Identity := RootName;
        SetLength(DesignerComponents, Length(Items));
        for I := 0 to High(Items) do
        begin
          DesignerComponents[I].Name := Items[I].Name;
          DesignerComponents[I].ClassName := Items[I].ClassName;
          DesignerComponents[I].Identity := Items[I].Name;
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
  SettingEntries := nil;
  if Trim(AQuery) <> '' then
    SettingEntries := PreferenceEntries;
  WorkspaceSymbols := FSymbolDesk.CenterEntries(AQuery);
  for I := 0 to FController.ExplorerNodeCount - 1 do
  begin
    WorkspaceNode := FController.ExplorerNodeAt(I);
    if (WorkspaceNode.Kind <> akType) and
      (WorkspaceNode.Kind <> akMember) then
      Continue;
    if (WorkspaceNode.QualifiedName = '') or
      FSymbolDesk.HasFound(WorkspaceNode.QualifiedName) then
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

function TMainForm.PreferenceEntries: TTyCenterSettingEntries;
var
  Index: Integer;
  Option: TTyOption;
  Page: TTyOptionPage;
begin
  Result := nil;
  SetLength(Result, Length(FPreferences.Options));
  Index := 0;
  for Option in FPreferences.Options do
  begin
    Result[Index].Name := Option.Title;
    Result[Index].Identity := CenterSettingPrefix + Option.Id;
    for Page in FPreferences.Pages do
      if Page.Id = Option.Page then
        Result[Index].Group := Page.Title;
    Inc(Index);
  end;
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
        FController.ActiveConfiguration, FController.Platforms,
        FController.ActiveTarget, '');
    qplLaunch:
      Result := LaunchPickItems(LoadedProjectPaths(True),
        FController.StartupProjectPath, LaunchProfileNames,
        FController.ActiveProfileName);
    qplToolchain:
      Result := ToolchainPickItems(ToolchainIds,
        FController.ActiveBuildContext.ToolchainId);
    qplOperations:
      Result := OperationPickItems(FOperations);
    qplEncoding:
      if Assigned(FController.Document) then
        Result := EncodingPickItems(FController.Document.Coding);
    qplLineEnding:
      if Assigned(FController.Document) then
        Result := LineEndingPickItems(FController.Document.LineEnding);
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
  if AList in SymbolPickLists then
    FSymbolDesk.Prepare(AList)
  else if AList = qplBranches then
    FVcsDesk.PrepareBranches;
  FQuickPickFrame.Prepare(AList);
  FQuickPickItems := QuickPickSourceItems(AList);
  RenderQuickPick;
  Anchor := CommandCenterButton.ClientToScreen(Point(0, 0));
  FQuickPick.Target := QuickPickOpener(AList);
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
    FCenterRegistry.RefreshAll;
    QueryCenter(FQuickPickFrame.QueryEdit.Text);
    FQuickPickFrame.View.Render(CenterPickItems(FCenterItems));
  end
  else if FQuickPickList = qplGoToLine then
    FQuickPickFrame.View.Render(GoToLinePickItems(
      FQuickPickFrame.QueryEdit.Text, FCodeEditor.Strings.Count))
  else if FQuickPickList in SymbolPickLists then
    FQuickPickFrame.View.Render(FSymbolDesk.Items(FQuickPickList,
      FQuickPickFrame.QueryEdit.Text))
  else if FQuickPickList = qplBranches then
    FQuickPickFrame.View.Render(FVcsDesk.BranchItems(
      FQuickPickFrame.QueryEdit.Text))
  else
  begin
    if FQuickPickList = qplBuildContext then
      FQuickPickItems := BuildContextPickItems(LoadedProjectPaths(False),
        FController.ActiveProjectPath, BuildModeNames,
        FController.ActiveConfiguration, FController.Platforms,
        FController.ActiveTarget,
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
  end
  else if QuickPickShowing and (((FQuickPickList in SymbolPickLists) and
    FSymbolDesk.HasNews) or ((FQuickPickList = qplBranches) and
    FVcsDesk.HasBranchNews)) then
    RenewQuickPick;
  FSymbolDesk.Poll;
end;

procedure TMainForm.RenewQuickPick;
var
  Chosen: TTyPickItem;
  Kept: Boolean;
begin
  Kept := FQuickPickFrame.View.TrySelected(Chosen) and Chosen.Enabled and
    (FQuickPickFrame.Surface.SelectedRow > 0);
  RenderQuickPick;
  if Kept then
    FQuickPickFrame.View.TrySelectId(Chosen.Id);
end;

procedure TMainForm.GoToSymbol(const APath: string; ALine,
  AColumn: Integer);
begin
  LeavePlace(Self);
  if not FController.NavigateToLocation(APath, ALine, AColumn) then
    Exit;
  RefreshDocumentStrip;
  RefreshCommandState;
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.SayUses(const AText: string);
begin
  ShowToast(UsesToastTitle, AText, atInfo);
end;

procedure TMainForm.CreateVcsDesk;
var
  Id: string;
begin
  FVcsDesk := TTyVcsDesk.Create(Self, FExplorerFrame.Parent,
    TTyProcessTreeFactory.Create,
    FController.RepositoryRegistry.GitExecutable);
  FVcsDesk.Desk.OnText := @SayGit;
  FVcsDesk.OnBegun := @HandleVcsBegun;
  FVcsDesk.OnChanged := @HandleVcsChanged;
  FVcsDesk.OnEnded := @HandleVcsEnded;
  FVcsDesk.OnHasPage := @HasVcsPage;
  FVcsDesk.OnMayMove := @MayMoveFiles;
  FVcsDesk.OnOpenFile := @OpenPlace;
  FVcsDesk.OnOpenPage := @OpenVcsPage;
  FVcsDesk.OnPlace := @TryCurrentPlace;
  FVcsDesk.Bind(FSourceControlFrame);
  FTabBodies.Register(etkPage, TTyVcsBody.Create(FVcsDesk,
    @HandleVcsShown));
  FSourceControlFrame.OnCommand := @RunCenterCommand;
  RenewVcsFont;
  for Id in VcsDeskCommands do
    FCenterRegistry.Bind(Id, @FVcsDesk.RunCommand, @FVcsDesk.AskCommand);
  FCenterRegistry.Bind('workbench.git.branch', @HandlePickClick,
    @FVcsDesk.AskCommand);
end;

procedure TMainForm.RunCenterCommand(const AId: string);
begin
  FCenterRegistry.Run(AId);
end;

procedure TMainForm.SayGit(const AText: string);
begin
  FOutputChannels.View(tocGit).AppendLine(AText);
end;

function TMainForm.HasVcsPage(const AId: string): Boolean;
begin
  Result := FEditorTabs.IndexOfPage(AId) >= 0;
end;

procedure TMainForm.OpenVcsPage(const AId, ATitle: string;
  APreview: Boolean);
begin
  LeavePlace(Self);
  ActivateTab(FEditorTabs.OpenPage(AId, ATitle, APreview));
end;

procedure TMainForm.HandleVcsShown(Sender: TObject);
begin
  HideCodeBody;
end;

procedure TMainForm.OpenPlace(const APath: string; ALine: Integer);
begin
  GoToSymbol(APath, ALine, 1);
end;

function TMainForm.TryCurrentPlace(out APath: string;
  out ALine: Integer): Boolean;
var
  Shown: TATSynEdit;
begin
  APath := '';
  ALine := 0;
  Result := (FEditorTabs.Active >= 0) and
    (FEditorTabs.ShownPath(FEditorTabs.Active) <> '');
  if not Result then
    Exit;
  APath := FEditorTabs.ShownPath(FEditorTabs.Active);
  Shown := FocusedEditor;
  if Assigned(Shown) and (Shown.Carets.Count > 0) then
    ALine := Shown.Carets[0].PosY + 1;
end;

function TMainForm.MayMoveFiles(const ARoot: string): Boolean;
var
  Count, Index: Integer;
  Folder: string;
begin
  Folder := IncludeTrailingPathDelimiter(ARoot);
  Count := 0;
  for Index := 0 to FController.Documents.Count - 1 do
    if FController.Documents[Index].Modified and
      SameText(Copy(FController.Documents[Index].Path, 1, Length(Folder)),
      Folder) then
      Inc(Count);
  if Count = 0 then
    Exit(True);
  Result := FDialogs.AskConfirmation(Format(VcsSaveFirstFormat, [Count]));
  if not Result then
    Exit;
  FCenterRegistry.Run('workbench.saveall');
  for Index := 0 to FController.Documents.Count - 1 do
    if FController.Documents[Index].Modified and
      SameText(Copy(FController.Documents[Index].Path, 1, Length(Folder)),
      Folder) then
      Exit(False);
end;

procedure TMainForm.HandleVcsBegun(const ATitle: string);
begin
  FController.OutsideOperation := ATitle;
  FVcsOperation := FOperations.StartOperation('git', ATitle,
    FVcsDesk.Desk.Root);
  RenderOperations;
end;

procedure TMainForm.HandleVcsEnded(const ATitle: string;
  ASucceeded: Boolean; const AText: string);
begin
  FController.OutsideOperation := '';
  if FVcsOperation <> '' then
  begin
    if ASucceeded then
      FOperations.FinishOperation(FVcsOperation, opsSucceeded, '')
    else if AText = GitCancelledText then
      FOperations.FinishOperation(FVcsOperation, opsCancelled, '')
    else
      FOperations.FinishOperation(FVcsOperation, opsFailed, AText);
    FVcsOperation := '';
    RenderOperations;
  end;
  if ASucceeded or (AText = GitCancelledText) then
    Exit;
  FNotifications.Notify(ntBackgroundOutcome,
    Format(VcsFailedFormat, [ATitle]), AText, 'git');
  RenderNotifications;
end;

procedure TMainForm.HandleVcsChanged(Sender: TObject);
begin
  RequestSourceRefresh;
end;

procedure TMainForm.OpenUnitsFor(const AName: string);
begin
  OpenQuickPick(qplUnits);
  FSymbolDesk.PrepareUnitsFor(AName);
  RenderQuickPick;
end;

procedure TMainForm.ChangeText(const AId: string);
var
  Coding: TTyTextCoding;
  Ending: TTyLineEnding;
begin
  if TryPickedCoding(AId, PickReopenPrefix, Coding) then
    FController.ReopenWith(Coding)
  else if TryPickedCoding(AId, PickSavePrefix, Coding) then
    FController.SaveWith(Coding)
  else if TryPickedLineEnding(AId, Ending) then
    FController.ChangeLineEnding(Ending);
  RefreshDocumentStrip;
  RefreshCommandState;
end;

procedure TMainForm.InvokeQuickPickSelection;
var
  Center: TTyCenterItem;
  Chosen: TTyPickItem;
  Other: Boolean;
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
    qplGoToLine:
      begin
        CloseQuickPick;
        GoToLine(Chosen.Id);
      end;
    qplEncoding, qplLineEnding:
      begin
        CloseQuickPick;
        ChangeText(Chosen.Id);
      end;
    qplSymbols, qplUnits:
      begin
        Other := FQuickPickFrame.OtherChosen;
        CloseQuickPick;
        FSymbolDesk.Choose(FQuickPickList, Chosen, Other);
      end;
    qplBranches:
      begin
        CloseQuickPick;
        FVcsDesk.ChooseBranch(Chosen);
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
  begin
    FToolMgr.ResetLayout;
    FDebugWidth := DefaultDebugWidth;
    FSideWidth := DefaultSideWidth;
    FShownBefore := FLeftBar.ActiveWindow;
    if FShownBefore = FDebugWin then
      FLeftBar.ExpandedSize := FDebugWidth
    else
      FLeftBar.ExpandedSize := FSideWidth;
  end;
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

procedure TMainForm.RevealBookmarks;
begin
  if not Assigned(FExplorerSections) then
    Exit;
  FExplorerSections.BookmarksSection.Collapsed := False;
  RevealSideWindow(FFilesWin, FEditorDesk.BookmarksFrame.BookmarksList);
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
    siEncoding:
      AList := qplEncoding;
    siLineEnding:
      AList := qplLineEnding;
    siBranch:
      AList := qplBranches;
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
    ChooseIn('', pnkBuildMode, Rest)
  else if Takes('target:') then
    ChooseIn('', pnkPlatform, Rest)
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

procedure TMainForm.OpenKeybindings;
begin
  OpenSettings(PageKeyboard);
end;

procedure TMainForm.RegisterKeybindingForTest(const ACommandId, AChord,
  AWhen, APlatform: string; APriority: Integer; const ASource: string);
begin
  FKeybindings.RegisterBinding(ACommandId, AChord, AWhen, APlatform,
    APriority, ASource);
end;

procedure TMainForm.RunCenterItem(const AChosen: TTyCenterItem);
var
  ExplorerError: string;
begin
  case AChosen.Kind of
    cikCommand:
      FCenterRegistry.Run(AChosen.Id);
    cikDocumentSymbol:
      begin
        LeavePlace(Self);
        OpenDocument(AChosen.Id);
        FController.NavigateTo(AChosen.Line, AChosen.Column);
      end;
    cikTemplate:
      OpenNewItem(AChosen.Id);
    cikApiMember:
      FController.OpenExplorerMember(AChosen.Id, ExplorerError);
    cikWorkspaceSymbol:
      if AChosen.Detail <> '' then
        GoToSymbol(AChosen.Id, AChosen.Line, AChosen.Column)
      else
        FController.OpenExplorerMember(AChosen.Title, ExplorerError);
    cikForm, cikComponent:
      if Assigned(FDesignDesk) then
      begin
        OpenDocument(FDesignDesk.Designer.UnitPath);
        ShowModuleView(mvDesign);
        FDesignDesk.Designer.Select([AChosen.Id]);
      end;
    cikLayout:
      if AChosen.Id = ApiExplorerTabId then
        OpenApiExplorer
      else
        SelectBottomPage(AChosen.Id);
    cikTest:
      SelectBottomPage(LayoutPageOutput);
    cikSetting:
      begin
        OpenSettings('', Copy(AChosen.Id, Length(CenterSettingPrefix) + 1,
          Length(AChosen.Id)));
      end;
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

function TMainForm.LeaveProjectFor(const APath: string): Boolean;
var
  Index: Integer;
begin
  Result := True;
  if not FWorkspace.IsOpen or FController.IsOpenHere(APath) or
    not FController.CanReadProject(APath) then
    Exit;
  if FController.HasProjects then
  begin
    if (FController.Debugging or FController.HasActiveOperations) and
      not FDialogs.AskConfirmation(Format(SwitchWhileRunningFormat,
      [FController.ActiveOperationNames])) then
      Exit(False);
    SaveSession;
    FSwitching := True;
    try
      for Index := FEditorTabs.Count - 1 downto 0 do
        if (FEditorTabs[Index].Kind <> etkWelcome) and
          not CloseTab(Index) then
          Exit(False);
    finally
      FSwitching := False;
    end;
  end
  else
    SaveSession;
  ReleaseWorkspace;
end;

function TMainForm.WorkspaceRoot: string;
begin
  Result := FWorkspace.Root;
end;

procedure TMainForm.ReleaseWorkspace;
begin
  FController.LeaveWorkspace;
  FreeAndNil(FJournal);
  FreeAndNil(FSession);
  FreeAndNil(FSourceRefresh);
  FSourceFolder := '';
  FSourceRoot := '';
  FVcsDesk.LeaveRepository;
  FSearchFrame.Forget;
  FreeAndNil(FPlaces);
  FPlaces := TTyPlaceHistory.Create;
  FWorkspace.Close;
end;

procedure TMainForm.OpenCreatedProject(const APath: string);
begin
  if FController.GroupPath <> '' then
    FController.AddToGroup(APath);
  OpenDocument(APath);
end;

function TMainForm.OpenDocument(const APath: string): Boolean;
begin
  if (SameText(ExtractFileExt(APath), GroupFileExtension) or
    SameText(ExtractFileExt(APath), ProjectFileExtension)) and
    not LeaveProjectFor(APath) then
    Exit(False);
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

procedure TMainForm.HookHints(AEditor: TATSynEdit);
begin
  AEditor.OnExit := @HandleHintExit;
  AEditor.OnCommand := @HandleHintCommand;
  AEditor.OnCommandAfter := @HandleHintCommandAfter;
  AEditor.OnChangeCaretPos := @HandleHintCaret;
  AEditor.OnMouseMove := @HandleCodeEditorMouseMove;
  AEditor.OnMouseLeave := @HandleCodeEditorMouseLeave;
end;

procedure TMainForm.HandleHintExit(Sender: TObject);
begin
  FLeaving := True;
  FHints.EditorLeft(Sender as TATSynEdit);
end;

procedure TMainForm.HandleHintCommand(Sender: TObject; ACommand: Integer;
  AInvoke: TATCommandInvoke; const AText: string; var AHandled: Boolean);
begin
  if ACommand = cCommand_TextInsert then
    FHints.BeforeTyping(Sender as TATSynEdit, AText);
end;

procedure TMainForm.HandleHintCommandAfter(Sender: TObject;
  ACommand: Integer; const AText: string);
begin
  if ACommand = cCommand_TextInsert then
    FHints.AfterTyping(Sender as TATSynEdit, AText)
  else if ACommand = cCommand_KeyBackspace then
    FHints.AfterErasing(Sender as TATSynEdit);
end;

procedure TMainForm.HandleHintCaret(Sender: TObject);
begin
  if Assigned(FController) and Assigned(FHints) then
    FHints.CaretMoved(Sender as TATSynEdit);
end;

procedure TMainForm.HandleHintWake(Sender: TObject);
begin
  PollSoon;
end;

function TMainForm.HintToken(AEditor: TATSynEdit; ALine, AX: Integer;
  out AToken: TTyToken): Boolean;
var
  Index: Integer;
begin
  AToken := Default(TTyToken);
  Result := False;
  for Index := 0 to 2 do
    if Assigned(FHighlighters[Index]) and
      (AEditor.AdapterForHilite = FHighlighters[Index]) then
      Exit(FHighlighters[Index].TryTokenAt(AEditor, ALine, AX, AToken));
end;

procedure TMainForm.HandleParametersClick(Sender: TObject);
begin
  FHints.ShowParameters(FocusedEditor);
end;

procedure TMainForm.HandleQuickInfoClick(Sender: TObject);
begin
  FHints.ShowInfo(FocusedEditor);
end;

procedure TMainForm.HandleCompleteCodeClick(Sender: TObject);
begin
  FHints.CompleteCode(FocusedEditor);
end;

procedure TMainForm.HandleDeclarationBodyClick(Sender: TObject);
var
  Editor: TATSynEdit;
  Reason: string;
begin
  Editor := FocusedEditor;
  if not Assigned(Editor) or (Editor.Carets.Count = 0) then
    Exit;
  if not FController.LanguageAvailable(Reason) then
  begin
    ShowLanguageReason(Reason);
    Exit;
  end;
  LeavePlace(Sender);
  FController.RequestJump(Editor.Carets[0].PosY + 1,
    Editor.Carets[0].PosX + 1);
  ExpectAnswer;
end;

function TMainForm.CompletionRowsForTest: TStringArray;
begin
  Result := FHints.List.Titles;
end;

function TMainForm.CompletionSelectedForTest: Integer;
begin
  Result := FHints.List.Selected;
end;

procedure TMainForm.HandleCompleteClick(Sender: TObject);
begin
  FHints.Suggest(FocusedEditor);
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
  if CaretEditor.Carets.Count = 0 then
    Exit;
  LeavePlace(Sender);
  FController.GoToDefinition(CaretEditor.Carets[0].PosY + 1,
    CaretEditor.Carets[0].PosX + 1);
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
  if CaretEditor.Carets.Count = 0 then
    Exit;
  FController.RequestReferences(CaretEditor.Carets[0].PosY + 1,
    CaretEditor.Carets[0].PosX + 1);
  ExpectAnswer;
end;

procedure TMainForm.HandleSearchClick(Sender: TObject);
begin
  FSearchedNeedle := UTF8Decode(FSearchFrame.QueryEdit.Text);
  FSearchNoticeAt := GetTickCount64 + SearchNoticeAfterMs;
  FController.StartSearch(FSearchFrame.Wish);
  FSearchFrame.AwaitReport;
  ExpectAnswer;
end;

procedure TMainForm.HandleReplaceInFiles(Sender: TObject);
var
  Files, Hits: Integer;
  Reason: string;
begin
  Hits := Length(FSearchFrame.Chosen);
  if not FController.ReplaceHits(FSearchFrame.Report, FSearchFrame.Chosen,
    Files, Reason) then
  begin
    FSearchFrame.ShowOutcome(Reason, False);
    Exit;
  end;
  RefreshDocumentStrip;
  FSearchFrame.LeaveOutTheRest;
  HandleSearchClick(Sender);
  FSearchFrame.ShowOutcome(Format(ReplacedInFilesFormat, [Hits, Files]),
    True);
end;

procedure TMainForm.HandleUndoReplace(Sender: TObject);
var
  LeftAlone: TStringArray;
  Reason: string;
begin
  if not FController.UndoReplace(LeftAlone, Reason) then
    FSearchFrame.ShowOutcome(Reason, False)
  else if Length(LeftAlone) > 0 then
    FSearchFrame.ShowOutcome(Format(ReplaceUndoneLeftFormat,
      [Length(LeftAlone), ExtractFileName(LeftAlone[0])]), False)
  else
    FSearchFrame.ShowOutcome(ReplaceUndone, False);
  RefreshDocumentStrip;
  HandleSearchClick(Sender);
end;

procedure TMainForm.RefreshSearch;
var
  Report: TTyWorkspaceSearchReport;
begin
  if FController.TakeSearchReport(Report) then
    FSearchFrame.ShowReport(Report, FSearchedNeedle)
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
  LeavePlace(Sender);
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
  if FCodeEditor.Visible and (CaretEditor.Carets.Count > 0) then
    Selected := UTF8Encode(CaretEditor.TextSelected);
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
  Editor: TATSynEdit;
  Finish, Row, Start: Integer;
  First, Last: TATPoint;
  Anchor: TPoint;
begin
  if RenameBoxShowing then
    Exit;
  Editor := CaretEditor;
  if not Assigned(FController.Document) or not Editor.Visible then
    Exit;
  if not IdentifierSpanAt(Editor, Start, Finish) then
    Exit;
  Row := Editor.Carets[0].PosY;
  DiscardRefactorPreview;
  FRenameWanted := rsNone;
  FRenameAwaiting := rsNone;
  FRenameOldName := string(Copy(Editor.Strings.Lines[Row], Start + 1,
    Finish - Start));
  FRenameLine := Row + 1;
  FRenameColumn := Start + 1;
  FRenameFrame.Prepare(FRenameOldName);
  First := Editor.CaretPosToClientPos(Point(Start, Row));
  Last := Editor.CaretPosToClientPos(Point(Finish, Row));
  if (First.Y < 0) or (Last.Y < 0) then
  begin
    First := Default(TATPoint);
    Last := Default(TATPoint);
  end;
  Anchor := Editor.ClientToScreen(Point(Integer(First.X),
    Integer(First.Y)));
  FRenamePopover.Prepare;
  FRenamePopover.ShowAt(Rect(Anchor.X, Anchor.Y,
    Anchor.X + Integer(Last.X - First.X),
    Anchor.Y + Editor.TextCharSize.Y));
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
  ErrorText: string;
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
  if not Modified and (Change.Kind in [eckChanged, eckMergeable]) and
    FPreferences.Flag(PrefAutoReload) and (OpenQuestions = 0) and
    FController.ReloadQuietly(ErrorText) then
  begin
    NoteChangeOnDisk(FController.Document.Path, False);
    if FChangeBar.Visible then
      FChangeBar.Visible := False;
    FChangeShown := NoExternalChange;
    Exit;
  end;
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
    GiveToolIcon(Button, AGlyph);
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

procedure TMainForm.HandleCompletionKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if ActiveControl is TTyCustomHotKey then
    Exit;
  if Assigned(FTerminalControl) and (ActiveControl = FTerminalControl) and
    not TerminalPassesShortcut(Key, Shift) then
    Exit;
  if (Key = VK_ESCAPE) and (Shift = []) and QuickPickShowing then
  begin
    Key := 0;
    CloseQuickPick;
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
  if (Key = VK_ESCAPE) and (Shift = []) and FFindBar.Visible and
    not FHints.ListOpen and (ActiveControl is TATSynEdit) then
  begin
    Key := 0;
    FFindBar.CloseBar;
    Exit;
  end;
  if ((ActiveControl is TATSynEdit) or (Key = VK_ESCAPE) and
    FHints.TipTakesEscape) and FHints.HandleKey(Key, Shift) then
    Exit;
  if DispatchBoundKey(Key, Shift) then
    Key := 0;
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
  ErrorText: string;
begin
  if Assigned(FSnippetKeys) then
    if FSnippetKeys.RouteEditorKey(Key, Shift, ErrorText) then
      Exit;
  if (Key = VK_TAB) and (Shift = []) and (Sender is TATSynEdit) and
    ExpandSnippetAtCarets(TATSynEdit(Sender)) then
    Key := 0;
end;

function TMainForm.ExpandSnippetAtCarets(AEditor: TATSynEdit): Boolean;
var
  CaretIndex: Integer;
  Doc: TTyDocument;
  ErrorText: string;
  Offsets: array of Integer;
begin
  Result := False;
  Doc := FController.Document;
  if not Assigned(FSnippetKeys) or (AEditor.Carets.Count < 1) or
    not Assigned(Doc) then
    Exit;
  Offsets := nil;
  SetLength(Offsets, AEditor.Carets.Count);
  for CaretIndex := 0 to AEditor.Carets.Count - 1 do
    Offsets[CaretIndex] := SnippetOffsetFromLineColumn(Doc.Text,
      AEditor.Carets[CaretIndex].PosY + 1,
      AEditor.Carets[CaretIndex].PosX + 1);
  Result := FSnippetKeys.ExpandTriggerWordAtCarets(Doc, Offsets, ErrorText);
  if Result then
    FController.RefreshActiveEditor;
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
    Result := FDebugFrame.FirstTree
  else if AWindow = FTestingWin then
    Result := FTestingFrame.FirstControl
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
  LeavePlace(Sender);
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
      Result.Targets[Count].IsLoose := True;
    end;
  end;
  Result.ActivePath := FController.ActiveProjectPath;
  Result.StartupPath := FController.StartupProjectPath;
  Result.ActiveMode := FController.ActiveConfiguration;
  if Assigned(FController.Project) then
  begin
    Result.Platforms := FController.Platforms;
    Result.ActivePlatform := FController.ActivePlatform.Name;
  end;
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
  if not FProjectsFrame.TryNodeAt(Node, Kind, Path) then
    Exit;
  case Kind of
    pnkFile: OpenProjectNodePath(Kind, Path);
    pnkBuildMode, pnkPlatform: ChooseLater(FProjectsFrame.OwnerAt(Node),
      Kind, Path);
    pnkAddCompiler: HandleAddCompiler(Sender);
  end;
end;

procedure TMainForm.HandleProjectsActivate(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if not FProjectsFrame.TrySelected(Kind, Path) then
    Exit;
  if Kind in [pnkBuildMode, pnkPlatform] then
    ChooseLater(FProjectsFrame.OwnerAt(FProjectsFrame.ProjectsTree.Selected),
      Kind, Path)
  else if (Kind = pnkProject) and FController.SetActiveProject(Path) then
  begin
    FollowProjectChoice;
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
  if FPreferences.Flag(PrefShowOutput) then
    SelectBottomPage(LayoutPageOutput);
  RenderOperations;
end;

procedure TMainForm.HandleProjectsCompile(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if not FProjectsFrame.TrySelected(Kind, Path) then
    Exit;
  if Kind = pnkPackage then
    FGroupDesk.CompilePackage(Path, False)
  else if (Kind = pnkProject) and FController.BuildProject(Path, biBuild) then
    NoteBuildStarted;
  RefreshCommandState;
end;

procedure TMainForm.HandleProjectsBuild(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if not FProjectsFrame.TrySelected(Kind, Path) then
    Exit;
  if Kind = pnkPackage then
    FGroupDesk.CompilePackage(Path, True)
  else if (Kind = pnkProject) and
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
  AsPreview, Jumped: Boolean;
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
    if Tab.Kind in [etkWelcome, etkText, etkMerge, etkFlow, etkPage] then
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
    Jumped := FController.Jumps <> FSyncedJumps;
    FSyncedJumps := FController.Jumps;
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
        else if (FEditorTabs[TabIndex].View = mvLfm) or (Jumped and
          (FEditorTabs[TabIndex].View = mvDesign)) then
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
  if Tab.Kind in [etkText, etkWelcome, etkFlow, etkPage] then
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
  LeavePlace(Sender);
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
  if AView = mvDesign then
    OpenActiveDesign;
  RefreshDocumentStrip;
  RefreshCommandState;
end;

procedure TMainForm.InstallDesignerHost(const AFactory: ITyProcessFactory;
  const AHostPath: string);
begin
  FreeAndNil(FDesignDesk);
  FreeAndNil(FDesignerHosts);
  FDesignProcesses := AFactory;
  FDesignHostPath := AHostPath;
end;

function TMainForm.DesignerHosts: TTyDesignerHosts;
var
  Places: TTyDesignerPlaces;
begin
  if not Assigned(FDesignerHosts) then
  begin
    Places := Default(TTyDesignerPlaces);
    Places.StandardHost := FDesignHostPath;
    if Places.StandardHost = '' then
      Places.StandardHost := ExtractFilePath(ParamStr(0)) +
        'tyfpcode-designerhost.exe';
    Places.SourceFolder := FindDesignerSources(ExtractFilePath(ParamStr(0)));
    Places.OutputFolder := TyFPCodeUserDataDirectory + 'designers';
    Places.LazBuild := FController.LocatedLazBuild;
    Places.LazarusFolder := FController.LazarusFolder;
    Places.ConfigFolder := FDesignerConfigFolder;
    FDesignerHosts := TTyDesignerHosts.Create(
      TTyBackgroundStartFactory.Create(TTyProcessTreeFactory.Create),
      Places);
    FDesignerHosts.Choose(DesignerPackagesFromText(
      FSettings.DesignPackages));
  end;
  Result := FDesignerHosts;
end;

procedure TMainForm.HandleDesignerPackagesClick(Sender: TObject);
begin
  FPackagesWanted := True;
  PollSoon;
end;

procedure TMainForm.HandleDesignerPackagesChosen(Sender: TObject);
begin
  FSettings.DesignPackages := DesignerPackagesToText(DesignerHosts.Chosen);
  FSettings.Save;
  PollSoon;
end;

procedure TMainForm.RefreshDesignerHosts;
begin
  if FPackagesWanted then
  begin
    FPackagesWanted := False;
    OpenDesignerPackages;
  end;
  if not Assigned(FDesignerHosts) then
    Exit;
  FDesignerHosts.Poll;
  if Assigned(FDesignerPackagesFrame) then
    FDesignerPackagesFrame.Refresh_;
  if Assigned(FDesignDesk) and not FDesignerHosts.Busy then
    FDesignDesk.Designer.UseHost(FDesignerHosts.HostPath);
end;

procedure TMainForm.RequireDesignDesk;
var
  Host: string;
  Processes: ITyProcessFactory;
begin
  if Assigned(FDesignDesk) then
    Exit;
  Host := DesignerHosts.HostPath;
  Processes := FDesignProcesses;
  if not Assigned(Processes) then
    Processes := TTyBackgroundStartFactory.Create(
      TTyProcessTreeFactory.Create);
  FDesignDesk := TTyDesignDesk.Create(Processes,
    TTyDesignDocuments.Create(FController), Host,
    'designer-' + IntToStr(GetTickCount64), FDesignCanvas, FInspectorFrame,
    FPaletteFrame);
  FDesignDesk.OnEditText := @HandleDesignEditText;
  FDesignDesk.OnPackages := @HandleDesignerPackagesClick;
  FPaletteFrame.OnPackages := @HandleDesignerPackagesClick;
  FDesignDesk.Designer.OnShowPlace := @HandleDesignShowPlace;
  FDesignCanvas.OnDesk := @DesignDeskRect;
  FInspectorFrame.OnDesk := @DesignDeskRect;
end;

function TMainForm.DesignDeskRect: TRect;
begin
  Result.TopLeft := ClientToScreen(Point(0, 0));
  Result.BottomRight := ClientToScreen(Point(ClientWidth, ClientHeight));
end;

function TMainForm.DesignShown: Boolean;
begin
  Result := (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkModule) and
    (FEditorTabs[FEditorTabs.Active].View = mvDesign);
end;

procedure TMainForm.OpenActiveDesign;
var
  Tab: TTyEditorTab;
begin
  if not DesignShown then
    Exit;
  Tab := FEditorTabs[FEditorTabs.Active];
  RequireDesignDesk;
  FDesignDesk.Open(Tab.FormPath, Tab.Path);
end;

procedure TMainForm.RefreshDesign;
var
  Wanted: TTyModuleView;
begin
  if FWantedView >= 0 then
  begin
    Wanted := TTyModuleView(FWantedView);
    FWantedView := -1;
    ShowModuleView(Wanted);
  end;
  if DesignShown then
  begin
    OpenActiveDesign;
    FFindBar.Visible := False;
    FDesignDesk.Designer.Showing := True;
  end
  else if Assigned(FDesignDesk) then
    FDesignDesk.Designer.Showing := False
  else if (FEditorTabs.Active >= 0) and
    (FEditorTabs[FEditorTabs.Active].Kind = etkModule) then
  begin
    RequireDesignDesk;
    if FileExists(FDesignDesk.Designer.Client.HostPath) then
      FDesignDesk.Warm;
  end;
  if Assigned(FDesignDesk) then
    FDesignDesk.Poll;
end;

procedure TMainForm.HandleDesignEditText(Sender: TObject);
begin
  FWantedView := Ord(mvLfm);
  PollSoon;
end;

procedure TMainForm.HandleDesignShowPlace(Sender: TObject;
  const APath: string; ALine, AColumn: Integer);
var
  Index: Integer;
begin
  Index := FEditorTabs.IndexOfPath(APath);
  if Index < 0 then
    Exit;
  if FEditorTabs.Active <> Index then
    ActivateTab(Index);
  ShowModuleView(mvCode);
  FController.NavigateTo(ALine, AColumn);
  if FCodeEditor.CanFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.ReadDesignOptions;
var
  Options: TTyDesignOptions;
  Parts: TStringArray;
begin
  if not Assigned(FSettings) then
    Exit;
  FInspectorFrame.Favorites := FSettings.DesignFavorites;
  if FSettings.DesignOptions = '' then
    Exit;
  Parts := FSettings.DesignOptions.Split([',']);
  if Length(Parts) < 6 then
    Exit;
  Options.ShowGrid := Parts[0] = '1';
  Options.SnapToGrid := Parts[1] = '1';
  Options.SnapToGuides := Parts[2] = '1';
  Options.GridSize := StrToIntDef(Parts[3], DefaultDesignOptions.GridSize);
  Options.ShowIcons := (Length(Parts) < 7) or (Parts[6] <> '0');
  FInspectorOnRight := Parts[4] = '1';
  FPaletteOnLeft := Parts[5] = '1';
  FDesignCanvas.Options := Options;
end;

procedure TMainForm.HandleDesignFavorites(Sender: TObject);
begin
  if not Assigned(FSettings) then
    Exit;
  FSettings.DesignFavorites := FInspectorFrame.Favorites;
  FLayoutUnsaved := True;
  FLayoutWriteAt := GetTickCount64 + LayoutWriteDelayMs;
end;

procedure TMainForm.HandleDesignOptions(Sender: TObject);
const
  Flags: array[Boolean] of string = ('0', '1');
begin
  if not Assigned(FSettings) then
    Exit;
  FSettings.DesignOptions := Flags[FDesignCanvas.Options.ShowGrid] + ',' +
    Flags[FDesignCanvas.Options.SnapToGrid] + ',' +
    Flags[FDesignCanvas.Options.SnapToGuides] + ',' +
    IntToStr(FDesignCanvas.Options.GridSize) + ',' +
    Flags[FInspectorOnRight] + ',' + Flags[FPaletteOnLeft] + ',' +
    Flags[FDesignCanvas.Options.ShowIcons];
  FPreferences.Reread;
  WriteSettingsSoon;
end;

procedure TMainForm.ShowDesignWindows(AShown: Boolean);

  procedure Put(AWindow: TTyToolWindow; ABar: TTyToolWindowBar);
  begin
    AWindow.Parent := ABar;
    ABar.ActiveWindow := AWindow;
    ABar.Collapsed := False;
  end;

  function BarFor(ARight: Boolean): TTyToolWindowBar;
  begin
    Result := FLeftBar;
    if ARight then
      Result := FRightBar;
  end;

  procedure Return(ABar: TTyToolWindowBar; AStood: TTyCustomToolWindow;
    ACollapsed, AWasOurs: Boolean);
  begin
    if not AWasOurs then
      Exit;
    if Assigned(AStood) and (AStood.Parent = ABar) then
      ABar.ActiveWindow := AStood;
    ABar.Collapsed := ACollapsed;
  end;

var
  OursLeft, OursRight: Boolean;
begin
  if AShown = FDesignWindowsShown then
    Exit;
  FToolWindowsLoading := True;
  DisableAutoSizing;
  try
    if AShown then
    begin
      StoreLayout;
      FStoodLeft := FLeftBar.ActiveWindow;
      FStoodLeftCollapsed := FLeftBar.Collapsed;
      FStoodRight := FRightBar.ActiveWindow;
      FStoodRightCollapsed := FRightBar.Collapsed;
      Put(FInspectorWin, BarFor(FInspectorOnRight));
      Put(FPaletteWin, BarFor(not FPaletteOnLeft));
      FDesignWindowsShown := True;
    end
    else
    begin
      FInspectorOnRight := FInspectorWin.Parent = FRightBar;
      FPaletteOnLeft := FPaletteWin.Parent = FLeftBar;
      OursLeft := (FLeftBar.ActiveWindow = FInspectorWin) or
        (FLeftBar.ActiveWindow = FPaletteWin);
      OursRight := (FRightBar.ActiveWindow = FInspectorWin) or
        (FRightBar.ActiveWindow = FPaletteWin);
      FInspectorWin.Parent := nil;
      FPaletteWin.Parent := nil;
      FDesignWindowsShown := False;
      Return(FLeftBar, FStoodLeft, FStoodLeftCollapsed, OursLeft);
      Return(FRightBar, FStoodRight, FStoodRightCollapsed, OursRight);
    end;
  finally
    EnableAutoSizing;
    FToolWindowsLoading := False;
  end;
  if not AShown then
  begin
    HandleDesignOptions(Self);
    StoreLayout;
  end;
  ShowRightBarToggle;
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
  FFindBar.Visible := False;
end;

procedure TMainForm.BuildTabBodies;
var
  FlowBody, TextBody: TMainFormTextBody;
begin
  FTabBodies := TTyTabBodies.Create;
  TextBody := TMainFormTextBody.Create(Self, TextTabNoBody);
  TextBody.AddFrame(ApiExplorerTabId, FExplorerFrame);
  FlowBody := TMainFormTextBody.Create(Self, FlowTabNoBody);
  FTabBodies.Register(etkWelcome, TMainFormWelcomeBody.Create(Self));
  FTabBodies.Register(etkCode, TMainFormCodeBody.Create(Self));
  FTabBodies.Register(etkModule, TMainFormModuleBody.Create(Self));
  FTabBodies.Register(etkText, TextBody);
  FTabBodies.Register(etkMerge, TMainFormMergeBody.Create(Self));
  FTabBodies.Register(etkFlow, FlowBody);
  FFlowBody := FlowBody;
end;

procedure TMainForm.MakeSettingsFrame;
begin
  if Assigned(FSettingsFrame) then
    Exit;
  FSettingsFrame := TTyOptionsFrame.Create(Self);
  FSettingsFrame.Name := 'SettingsFrame';
  FSettingsDialog := TTyFrameDialog.CreateFor(Self, FSettingsFrame,
    OptionsDialogWidth, OptionsDialogHeight);
  FSettingsDialog.AnswerWith(FSettingsFrame.OkButton,
    FSettingsFrame.CancelButton);
  FSettingsDialog.OnAccept := @AcceptSettings;
  FSettingsDialog.OnCancelled := @HandleSettingsCancelled;
  FKeyboardFrame := TTyKeyboardFrame.Create(Self);
  FKeyboardFrame.Name := 'KeyboardFrame';
  FKeyboardFrame.OnChange := @HandleKeysChanged;
  FKeyboardFrame.Bind(FKeyAssignments, FKeybindings);
  FSettingsFrame.AddPage(PageKeyboard, FKeyboardFrame);
  FSettingsFrame.Bind(FPreferenceStore);
end;

procedure TMainForm.OpenSettings(const APage: string;
  const AOption: string);
begin
  MakeSettingsFrame;
  if not FSettingsDialog.Visible then
  begin
    FSettingsKept := FPreferences.Snapshot;
    FKeysKept := FKeyAssignments.Snapshot;
    FSettingsFrame.Refill;
    FKeyboardFrame.Refill;
  end;
  if APage <> '' then
    FSettingsFrame.OpenPage(APage);
  FSettingsFrame.RevealSoon(AOption);
  FSettingsDialog.Open(SettingsTabTitle);
end;

function TMainForm.AcceptSettings: Boolean;
begin
  Result := FSettingsFrame.CommitPending;
end;

procedure TMainForm.HandleSettingsCancelled(Sender: TObject);
begin
  FPreferences.PutBack(FSettingsKept);
  FKeyAssignments.PutBack(FKeysKept);
  FSettingsFrame.Refill;
  FKeyboardFrame.Refill;
  WriteSettingsSoon;
end;

procedure TMainForm.HandleProjectOptionsClick(Sender: TObject);
begin
  OpenProjectOptions('');
end;

procedure TMainForm.HandleRunParametersClick(Sender: TObject);
begin
  OpenProjectOptions(PageRun);
end;

procedure TMainForm.MakeProjectOptionsFrame;
begin
  if Assigned(FProjectOptionsFrame) then
    Exit;
  FProjectOptionsFrame := TTyOptionsFrame.Create(Self);
  FProjectOptionsFrame.Name := 'ProjectOptionsFrame';
  FProjectOptionsDialog := TTyFrameDialog.CreateFor(Self,
    FProjectOptionsFrame, OptionsDialogWidth, OptionsDialogHeight);
  FProjectOptionsDialog.AnswerWith(FProjectOptionsFrame.OkButton,
    FProjectOptionsFrame.CancelButton);
  FProjectOptionsDialog.OnAccept := @AcceptProjectOptions;
  FProjectOptionsDialog.OnCancelled := @HandleProjectOptionsCancelled;
  FModeBar := TTyModeBarFrame.Create(Self);
  FModeBar.Name := 'ModeBar';
  FProjectOptionsFrame.AddTool(CompilerPages, FModeBar);
  FProjectFormsFrame := TTyProjectFormsFrame.Create(Self);
  FProjectFormsFrame.Name := 'ProjectFormsFrame';
  FProjectOptionsFrame.AddPage(PageForms, FProjectFormsFrame);
  FProjectPackagesFrame := TTyProjectPackagesFrame.Create(Self);
  FProjectPackagesFrame.Name := 'ProjectPackagesFrame';
  FProjectOptionsFrame.AddPage(PagePackages, FProjectPackagesFrame);
end;

procedure TMainForm.OpenProjectOptions(const APage: string);
var
  Mode: string;
begin
  if not Assigned(FController.Project) then
    Exit;
  MakeProjectOptionsFrame;
  if not Assigned(FProjectOptions) then
  begin
    FProjectOptions := FController.NewProjectOptions;
    FProjectOptionsStore := FProjectOptions;
    FProjectOptionsRevision := FController.ProjectRevision;
    if Length(FProjectOptions.Lpi.Modes) > 1 then
    begin
      Mode := FController.ActiveConfiguration;
      if Mode = '' then
        Mode := FController.Project.DefaultBuildModeName;
      FProjectOptions.Lpi.Mode := Mode;
    end;
    FModeBar.Bind(FProjectOptions.Lpi);
    FProjectFormsFrame.Bind(FProjectOptions);
    FProjectPackagesFrame.Bind(FProjectOptions.Lpi,
      FController.KnownPackages, @FController.PackageNameOf);
    FProjectOptionsFrame.Bind(FProjectOptionsStore);
    FProjectOptionsFrame.ShowRefusal('');
  end;
  if APage <> '' then
    FProjectOptionsFrame.OpenPage(APage);
  FProjectOptionsDialog.Open(Format(ProjectOptionsTabTitle, [ChangeFileExt(
    ExtractFileName(FProjectOptions.Path), '')]));
end;

function TMainForm.AcceptProjectOptions: Boolean;
begin
  Result := FProjectOptionsFrame.CommitPending and SaveProjectOptions;
  if Result then
    DropProjectOptions;
end;

procedure TMainForm.HandleProjectOptionsCancelled(Sender: TObject);
begin
  DropProjectOptions;
end;

procedure TMainForm.PollProjectOptions;
var
  Home: TTyProject;
begin
  if not Assigned(FProjectOptions) then
    Exit;
  Home := FController.FindLoadedProject(FProjectOptions.Path);
  if not Assigned(Home) then
  begin
    FProjectOptionsDialog.Close;
    Exit;
  end;
  if FProjectOptionsRevision <> FController.ProjectRevision then
  begin
    FProjectOptionsRevision := FController.ProjectRevision;
    FProjectOptions.Reread(Home);
  end;
  FProjectOptionsFrame.Poll;
  FModeBar.Poll;
  FProjectFormsFrame.Poll;
  FProjectPackagesFrame.Poll;
end;

procedure TMainForm.DropProjectOptions;
begin
  FProjectOptions := nil;
  if not Assigned(FProjectOptionsFrame) then
    Exit;
  FModeBar.Unbind;
  FProjectFormsFrame.Unbind;
  FProjectPackagesFrame.Unbind;
  FProjectOptionsFrame.Unbind;
  FProjectOptionsStore := nil;
end;

function TMainForm.SaveProjectOptions: Boolean;
var
  Home: TTyProject;
  Reason: string;
begin
  Result := not FProjectOptions.Modified or FProjectOptions.Save(Reason);
  if not Result then
  begin
    FProjectOptionsFrame.ShowRefusal(Reason);
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  Home := FController.FindLoadedProject(FProjectOptions.Path);
  if Assigned(Home) then
    FController.RereadProject(Home);
  RefreshCommandState;
end;

procedure TMainForm.OpenDesignerPackages;
begin
  if not Assigned(FDesignerPackagesFrame) then
  begin
    FDesignerPackagesFrame := TTyDesignerPackagesFrame.Create(Self);
    FDesignerPackagesFrame.Name := 'DesignerPackagesFrame';
    FDesignerPackagesFrame.Visible := False;
    FDesignerPackagesFrame.Parent := FCodeHost;
    FDesignerPackagesFrame.Align := alClient;
    FDesignerPackagesFrame.OnChosen := @HandleDesignerPackagesChosen;
    TMainFormTextBody(FFlowBody).AddFrame(DesignerPackagesTabId, FDesignerPackagesFrame);
  end;
  FDesignerPackagesFrame.Bind(DesignerHosts);
  if FEditorTabs.IndexOfFlow(DesignerPackagesTabId) < 0 then
    FDesignerPackagesFrame.Reset;
  ActivateTab(FEditorTabs.OpenFlow(DesignerPackagesTabId,
    DesignerPackagesTabTitle));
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
    ShowDesignWindows(ATab.View = mvDesign);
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
  LeavePlace(Sender);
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
  RefreshProjectExplorer;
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
  FController.KeepCodings(FSession.NotesOf(SessionNoteEncoding));
  FController.Bookmarks.Restore(FSession.NotesOf(SessionNoteBookmark));
  FController.Breakpoints.Restore(FSession.NotesOf(SessionNoteBreakpoint));
  FController.SetWatchList(FSession.NotesOf(SessionNoteWatch));
  FJournal := TTyJournal.Create(FWorkspace.StateDirectory);
  OpenedPath := '';
  if Assigned(FController.Document) then
    OpenedPath := FController.Document.Path;
  if FPreferences.Flag(PrefRestoreSession) then
  begin
    RestoreSessionProject;
    Dropped := TStringList.Create;
    try
      FSession.Restore(FController.Documents, Dropped);
    finally
      Dropped.Free;
    end;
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
  if FSwitching or not Assigned(FSession) or not Assigned(FController) then
    Exit;
  FSession.Capture(FController.Documents);
  FSession.CaptureNotes(SessionNoteEncoding, FController.KeptCodings);
  FSession.CaptureNotes(SessionNoteBookmark, FController.Bookmarks.Saved);
  FSession.CaptureNotes(SessionNoteBreakpoint,
    FController.Breakpoints.Saved);
  FSession.CaptureNotes(SessionNoteWatch, FController.WatchList);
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
  FFindBar.Open(False);
end;

procedure TMainForm.HandleReplaceClick(Sender: TObject);
begin
  FFindBar.Open(True);
end;

procedure TMainForm.HandleFindClosed(Sender: TObject);
begin
  if FFindBar.Editor.CanSetFocus then
    FFindBar.Editor.SetFocus;
end;

procedure TMainForm.HandleFindNextClick(Sender: TObject);
begin
  FFindBar.Step(True);
end;

procedure TMainForm.HandleFindPreviousClick(Sender: TObject);
begin
  FFindBar.Step(False);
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

procedure TMainForm.HandleNewFormClick(Sender: TObject);
begin
  CreateItem(BuiltinVisualFormId);
end;

procedure TMainForm.HandleNewDialogClick(Sender: TObject);
begin
  CreateItem(BuiltinDialogId);
end;

procedure TMainForm.HandleNewFrameClick(Sender: TObject);
begin
  CreateItem(BuiltinFrameId);
end;

procedure TMainForm.HandleNewDataModuleClick(Sender: TObject);
begin
  CreateItem(BuiltinDataModuleId);
end;

procedure TMainForm.CreateItem(const ATemplateId: string);
begin
  if not Assigned(FController.Project) then
  begin
    OpenNewItem(ATemplateId);
    Exit;
  end;
  ReadyNewItem;
  if not FNewItemFrame.CreateAtOnce(ATemplateId) then
    FNewItemDialog.Open(NewItemTabTitle);
  PollSoon;
end;

procedure TMainForm.RefreshCreated;
var
  Path: string;
begin
  Path := FController.TakeCreatedProject;
  if Path <> '' then
  begin
    NoteProjectsFolder(Path);
    OpenCreatedProject(Path);
  end;
  if FController.ProjectRevision <> FSeenProjectRevision then
  begin
    FSeenProjectRevision := FController.ProjectRevision;
    RefreshProjectExplorer;
  end;
  Path := FController.TakeCreatedDesign;
  if Path = '' then
    Exit;
  OpenDocument(Path);
  ShowModuleView(mvDesign);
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

function TMainForm.ProjectsFolder: string;
const
  ProjectsFolderName = 'TyFPCodeProjects';
begin
  Result := FSettings.ProjectsFolder;
  if Result = '' then
    Result := IncludeTrailingPathDelimiter(GetUserDir) +
      ProjectsFolderName;
end;

procedure TMainForm.NoteProjectsFolder(const AProjectPath: string);
var
  Folder: string;
begin
  Folder := ExtractFileDir(AProjectPath);
  if SameFileName(ExtractFileName(Folder), ChangeFileExt(ExtractFileName(
    AProjectPath), '')) then
    Folder := ExtractFileDir(Folder);
  if (Folder = '') or (FSettings.ProjectsFolder = Folder) then
    Exit;
  FSettings.ProjectsFolder := Folder;
  FPreferences.Reread;
  FSettings.Save;
end;

procedure TMainForm.ReadyNewItem;
begin
  if not Assigned(FNewItemFrame) then
  begin
    FNewItemFrame := TTyNewItemFlowFrame.Create(Self);
    FNewItemFrame.Name := 'NewItemFlowFrame';
    FNewItemDialog := TTyFrameDialog.CreateFor(Self, FNewItemFrame,
      FlowDialogWidth, FlowDialogHeight);
    FNewItemDialog.AnswerWith(nil, FNewItemFrame.CancelButton);
    FNewItemFrame.NextButton.Default := True;
  end;
  FNewItemFrame.ProjectsFolder := ProjectsFolder;
  FNewItemFrame.Bind(FController, FlowStagingRoot, FlowDefaultFolder);
  FNewItemFrame.Reset(FlowDefaultFolder);
end;

procedure TMainForm.OpenNewItem(const ATemplateId: string);
begin
  ReadyNewItem;
  if ATemplateId <> '' then
    FNewItemFrame.ChooseTemplate(ATemplateId);
  FNewItemDialog.Open(NewItemTabTitle);
end;

procedure TMainForm.OpenExportFlow;
begin
  if not Assigned(FExportFrame) then
  begin
    FExportFrame := TTyExportFlowFrame.Create(Self);
    FExportFrame.Name := 'ExportFlowFrame';
    FExportDialog := TTyFrameDialog.CreateFor(Self, FExportFrame,
      FlowDialogWidth, FlowDialogHeight);
    FExportDialog.AnswerWith(nil, FExportFrame.CancelButton);
    FExportFrame.NextButton.Default := True;
  end;
  FExportFrame.Bind(FController);
  FExportFrame.Reset;
  FExportDialog.Open(ExportFlowTabTitle);
end;

procedure TMainForm.HandleDeployFlowClick(Sender: TObject);
begin
  OpenDeployFlow;
end;

procedure TMainForm.OpenDeployFlow;
begin
  if not Assigned(FDeployFrame) then
  begin
    FDeployFrame := TTyDeployFlowFrame.Create(Self);
    FDeployFrame.Name := 'DeployFlowFrame';
    FDeployDialog := TTyFrameDialog.CreateFor(Self, FDeployFrame,
      FlowDialogWidth, FlowDialogHeight);
    FDeployDialog.AnswerWith(nil, FDeployFrame.CancelButton);
    FDeployFrame.NextButton.Default := True;
  end;
  FDeployFrame.Bind(FController);
  FDeployFrame.Reset;
  FDeployDialog.Open(DeployFlowTabTitle);
end;

procedure TMainForm.RefreshFlows;
begin
  if Assigned(FNewItemFrame) and FNewItemFrame.Finished then
    FNewItemDialog.Finish;
  if Assigned(FExportFrame) and FExportFrame.Finished then
    FExportDialog.Finish;
  if Assigned(FDeployFrame) then
  begin
    FDeployFrame.Refresh;
    if FDeployFrame.Finished then
      FDeployDialog.Finish;
  end;
  RefreshDesignerHosts;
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
  OpenSettings('');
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
  FController.SaveModule;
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
  StartLaunch(tlkRun);
end;

procedure TMainForm.StartLaunch(AKind: TTyLaunchKind);
begin
  if FController.Launch(AKind) and FController.LaunchPending then
    NoteBuildStarted;
  NoteLaunched;
  RefreshCommandState;
end;

procedure TMainForm.NoteLaunched;
begin
  case FController.TakeLaunched of
    tlkRun:
      begin
        FOpenOperationKind := aosRunning;
        FOpenOperationId := FOperations.StartOperation('run', 'Run',
          OperationContextText);
        RenderOperations;
      end;
    tlkDebug: RevealSideWindow(FDebugWin, SideWindowFocus(FDebugWin));
  end;
end;

procedure TMainForm.CreateRunBar;
begin
  FRunBar := TTyRunBarFrame.Create(Self);
  FRunBar.Name := 'RunBar';
  FRunBar.Parent := AppTitleBar;
  FRunBar.Left := ToggleSideBarButton.Left - FRunBar.Width - 1;
  FRunBar.Align := alRight;
  FRunBar.OnCommand := @HandleRunCommand;
  FRunBar.OnChooseMode := @HandleChooseMode;
  FRunBar.OnChoosePlatform := @HandleChoosePlatform;
  AppTitleBar.OnResize := @ArrangeTitleBar;
end;

function TMainForm.RunFacts: TTyRunFacts;
begin
  Result := Default(TTyRunFacts);
  Result.HasProject := Assigned(FController.Project);
  if Result.HasProject then
  begin
    Result.Modes := BuildModeNames;
    Result.ActiveMode := FController.ActiveConfiguration;
    if Result.ActiveMode = '' then
      Result.ActiveMode := FController.Project.DefaultBuildModeName;
    Result.Platforms := FController.Platforms;
    Result.ActivePlatform := FController.ActivePlatform;
  end;
  Result.CanBuild := FController.CanBuild;
  Result.Debugging := FController.Debugging;
  Result.Obstacle := FController.LaunchObstacle;
  Result.CanLaunch := FController.CanLaunch and not Result.Debugging and
    (Result.Obstacle = '');
  Result.CanStop := FController.CanStop or Result.Debugging;
  Result.Paused := FController.DebugState = dcsStopped;
end;

procedure TMainForm.ArrangeTitleBar(Sender: TObject);
const
  Gap = 8;
  LeastSearch = 180;
  NarrowSearch = 60;
  UsualSearch = 320;
var
  Middle, Start, Stop, Wanted: Integer;

  function Px(AValue: Integer): Integer;
  begin
    Result := Scale96ToFont(AValue);
  end;

begin
  if not Assigned(FRunBar) or not Assigned(FMenuBar) then
    Exit;
  Start := FMenuBar.Left + FMenuBar.Width + Px(Gap);
  Stop := ToggleSideBarButton.Left;
  FRunBar.Fit(Stop - Start - Px(LeastSearch) - Px(Gap));
  Dec(Stop, FRunBar.Width + Px(Gap));
  Wanted := Min(Px(UsualSearch), Stop - Start);
  CommandCenterButton.Visible := Wanted >= Max(Px(NarrowSearch),
    CommandCenterButton.Constraints.MinWidth);
  if not CommandCenterButton.Visible then
    Exit;
  Middle := (AppTitleBar.ClientWidth - Wanted) div 2;
  Middle := Max(Start, Min(Middle, Stop - Wanted));
  CommandCenterButton.SetBounds(Middle, (AppTitleBar.ClientHeight -
    CommandCenterButton.Height) div 2, Wanted, CommandCenterButton.Height);
end;

procedure TMainForm.HandleRunCommand(Sender: TObject;
  ACommand: TTyRunCommand);
begin
  case ACommand of
    trcBuild: HandleBuildClick(Sender);
    trcRun: HandleRunClick(Sender);
    trcDebug: HandleDebugStartClick(Sender);
    trcStop: HandleStopClick(Sender);
    trcAddCompiler: HandleAddCompiler(Sender);
  end;
end;

procedure TMainForm.HandleChooseMode(Sender: TObject; const AName: string);
begin
  ChooseIn('', pnkBuildMode, AName);
end;

procedure TMainForm.HandleChoosePlatform(Sender: TObject;
  const AName: string);
begin
  ChooseIn('', pnkPlatform, AName);
end;

procedure TMainForm.ChooseIn(const AProject: string;
  AKind: TTyProjectNodeKind; const AName: string);
begin
  if (AProject <> '') and
    not SameFileName(AProject, FController.ActiveProjectPath) then
  begin
    FController.SetActiveProject(AProject);
    FollowProjectChoice;
  end;
  if AKind = pnkBuildMode then
    FController.SetActiveConfiguration(AName)
  else
    FController.ChoosePlatform(AName);
  KeepProjectChoice;
  RefreshProjectExplorer;
  RefreshCommandState;
end;

procedure TMainForm.ChooseLater(const AProject: string;
  AKind: TTyProjectNodeKind; const AName: string);
begin
  FPendingChoice.Waiting := True;
  FPendingChoice.Project := AProject;
  FPendingChoice.Kind := AKind;
  FPendingChoice.Name := AName;
end;

procedure TMainForm.RunPendingChoice;
begin
  if not FPendingChoice.Waiting then
    Exit;
  FPendingChoice.Waiting := False;
  ChooseIn(FPendingChoice.Project, FPendingChoice.Kind,
    FPendingChoice.Name);
end;

procedure TMainForm.KeepProjectChoice;
var
  Choice: string;
begin
  if not Assigned(FController.Project) then
    Exit;
  Choice := FController.ActiveConfiguration + '|';
  if FController.ActiveTarget.HasDetails then
    Choice := Choice + FController.ActiveTarget.TargetCpu + '-' +
      FController.ActiveTarget.TargetOs;
  if Choice = '|' then
    Choice := '';
  if FSettings.ProjectChoice[FController.Project.Path] = Choice then
    Exit;
  FSettings.ProjectChoice[FController.Project.Path] := Choice;
  FSettings.Save;
end;

procedure TMainForm.FollowProjectChoice;
var
  Bar, Index: Integer;
  Choice, Mode: string;
begin
  if FController.ActiveProjectPath = FChoiceFor then
    Exit;
  FChoiceFor := FController.ActiveProjectPath;
  if not Assigned(FController.Project) then
    Exit;
  Choice := FSettings.ProjectChoice[FChoiceFor];
  Bar := Pos('|', Choice);
  if Bar = 0 then
    Exit;
  Mode := Copy(Choice, 1, Bar - 1);
  for Index := 0 to FController.Project.BuildModeCount - 1 do
    if FController.Project.BuildModes[Index].Name = Mode then
      FController.SetActiveConfiguration(Mode);
  FController.ChoosePlatform(Copy(Choice, Bar + 1, MaxInt));
end;

procedure TMainForm.OfferCompilers;
begin
  FController.SetCompilers(UsualCompilerFolders,
    FSettings.CrossCompilers.Split([';'],
    TStringSplitOptions.ExcludeEmpty));
end;

procedure TMainForm.HandleAddCompiler(Sender: TObject);
var
  Compiler, Folder, Kept, Names: string;
  Found: TStringArray;
  Index: Integer;
  Known, New: TTyPlatforms;
begin
  if not BrowseNewItemFolder(AddCompilerTitle, '', Folder) then
    Exit;
  Found := CompilersNear(Folder);
  Known := FController.Platforms;
  New := FindPlatforms(Found);
  Names := '';
  for Index := 0 to High(New) do
    if PlatformIndex(Known, New[Index].Cpu, New[Index].Os) < 0 then
    begin
      if Names <> '' then
        Names := Names + ', ';
      Names := Names + New[Index].Caption;
    end;
  if Names = '' then
  begin
    FDialogs.ReportMessage(Format(AddCompilerNothingFormat, [Folder]));
    Exit;
  end;
  Kept := FSettings.CrossCompilers;
  for Compiler in Found do
  begin
    if Kept <> '' then
      Kept := Kept + ';';
    Kept := Kept + Compiler;
  end;
  FSettings.CrossCompilers := Kept;
  FPreferences.Reread;
  FSettings.Save;
  OfferCompilers;
  RefreshProjectExplorer;
  RefreshCommandState;
  ShowToast(AddCompilerDone, Names, atSuccess);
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
    FController.ForgetRunToCursor;
    StartLaunch(tlkDebug);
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
  ExpectAnswer;
end;

procedure TMainForm.HandleDebugStepIntoClick(Sender: TObject);
begin
  FController.DebugStepInto;
  ExpectAnswer;
end;

procedure TMainForm.HandleDebugStepOutClick(Sender: TObject);
begin
  FController.DebugStepOut;
  ExpectAnswer;
end;

procedure TMainForm.HandleDebugStopClick(Sender: TObject);
begin
  FController.StopDebugging;
end;

procedure TMainForm.HandleDebugRestartClick(Sender: TObject);
begin
  if FController.RestartDebugging then
    ExpectAnswer;
end;

procedure TMainForm.StartDebuggingAgain;
begin
  if FController.DebugsATest and Assigned(FTestingDesk) then
  begin
    FTestingDesk.Testing.DebugAgain;
    Exit;
  end;
  FController.ForgetRunToCursor;
  StartLaunch(tlkDebug);
end;

procedure TMainForm.ChooseDebugFrame(AThread: Int64; AFrame: Integer);
var
  Frames: TTyDebugFrames;
begin
  if FController.DebugState <> dcsStopped then
    Exit;
  if AFrame < 0 then
    FController.SelectDebugThread(AThread)
  else
    FController.SelectDebugFrame(AFrame, AThread);
  ExpectAnswer;
  RefreshDebug;
  FDebugFrame.ShowState(DebugStateText, FController.Debugging,
    FController.DebugState = dcsRunning, FController.DebugState = dcsStopped);
  Frames := FController.DebugFrames;
  if (AFrame >= 0) and (AFrame <= High(Frames)) and
    (Frames[AFrame].Line > 0) and FileExists(Frames[AFrame].FileName) then
    GoToPlace(Frames[AFrame].FileName, Frames[AFrame].Line);
end;

procedure TMainForm.RevealDebugWindow(Sender: TObject);
begin
  RevealSideWindow(FDebugWin, nil);
end;

procedure TMainForm.HandleDebugAsk(Sender: TObject);
begin
  ExpectAnswer;
end;

procedure TMainForm.HandleDebugColumns(Sender: TObject);
begin
  FSettings.DebugColumns := FDebugFrame.Columns;
  StoreLayout;
end;

procedure TMainForm.TakeDebugWidth;
begin
  if not Assigned(FDebugWin) or (FDebugWin.Parent <> FLeftBar) or
    (FDebugWidth = 0) then
    Exit;
  if FLeftBar.ActiveWindow = FDebugWin then
    FDebugWidth := FLeftBar.ExpandedSize
  else
    FSideWidth := FLeftBar.ExpandedSize;
  FSettings.DebugWidth := IntToStr(FDebugWidth) + ',' +
    IntToStr(FSideWidth);
end;

procedure TMainForm.ReadDebugWidth;
var
  Parts: TStringArray;
begin
  FDebugWidth := DefaultDebugWidth;
  FSideWidth := FLeftBar.ExpandedSize;
  Parts := FSettings.DebugWidth.Split([',']);
  if Length(Parts) = 2 then
  begin
    FDebugWidth := StrToIntDef(Parts[0], FDebugWidth);
    if FLeftBar.ActiveWindow = FDebugWin then
      FSideWidth := StrToIntDef(Parts[1], DefaultSideWidth);
  end;
  FShownBefore := FLeftBar.ActiveWindow;
  FDebugFrame.Columns := FSettings.DebugColumns;
end;

procedure TMainForm.HandleLeftBarChange(Sender: TObject);
var
  Before: TTyCustomToolWindow;
begin
  Before := FShownBefore;
  FShownBefore := FLeftBar.ActiveWindow;
  if (Before = FShownBefore) or (FDebugWidth = 0) then
    Exit;
  if Before = FDebugWin then
  begin
    FDebugWidth := FLeftBar.ExpandedSize;
    FLeftBar.ExpandedSize := FSideWidth;
  end
  else if FShownBefore = FDebugWin then
  begin
    FSideWidth := FLeftBar.ExpandedSize;
    FLeftBar.ExpandedSize := FDebugWidth;
  end;
  if not FToolWindowsLoading then
    StoreLayout;
end;

procedure TMainForm.ToggleBreakpointAtCaret;
begin
  if not Assigned(FController.Document) or (CaretEditor.Carets.Count = 0) then
    Exit;
  FController.ToggleBreakpoint(FController.Document.Path,
    CaretEditor.Carets[0].PosY + 1);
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
  if (Sender = FCodeEditor) and (ssCtrl in Shift) and
    not (ssShift in Shift) and not (ssAlt in Shift) then
    ShowDefinitionLink(X, Y)
  else
    HideDefinitionLink;
  if Shift * [ssLeft, ssRight, ssMiddle, ssCtrl] = [] then
    FHints.MouseOver(Sender as TATSynEdit, X, Y)
  else
    FHints.HideInfo;
end;

procedure TMainForm.HandleCodeEditorMouseLeave(Sender: TObject);
begin
  FHints.HideInfo;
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
  LeavePlace(Sender);
  FController.GoToDefinition(AY + 1, AX + 1);
  ExpectAnswer;
end;

procedure TMainForm.HandleCodeGutterClick(Sender: TObject; ABand: Integer;
  ALineNum: Integer; var AHandled: Boolean);
begin
  if not Assigned(FController.Document) or (ALineNum < 0) or
    (ABand = TATSynEdit(Sender).Gutter.FindIndexByTag(
    ATEditorOptions.GutterTagFolding)) then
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

procedure TMainForm.RefreshDebugMarks;
begin
  FEditorDesk.Refresh;
end;

function TMainForm.DebugStateText: string;
begin
  case FController.DebugState of
    dcsStarting: Result := DebugStateStarting;
    dcsRunning: Result := DebugStateRunning;
    dcsStopped:
      begin
        Result := Format(DebugStateStoppedFormat, [
          DebugStopReasonName(FController.DebugStop.Reason),
          ExtractFileName(FController.DebugStop.FileName),
          FController.DebugStop.Line]);
        if FController.DebugStop.FileName = '' then
          Result := Format(DebugStateStoppedOnlyFormat, [
            DebugStopReasonName(FController.DebugStop.Reason)]);
        if FController.DebugThreadName <> '' then
          Result := Format(DebugStateThreadFormat, [Result,
            FController.DebugThreadName]);
      end;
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
  Reason: string;
begin
  if not Assigned(FDebugFrame) then
    Exit;
  if FController.TakeMoveRefusal(Reason) then
    ShowToast(DebugMoveRefused, Reason, atWarning);
  RefreshDebugMarks;
  if Assigned(FDebugDesk) then
  begin
    FDebugDesk.IsInSight := DebugViewIsShown;
    FDebugDesk.Refresh;
  end;
  if (FController.DebugChanges = FDebugViewChanges) and
    (FController.DebugState = FDebugViewState) then
    Exit;
  FDebugViewChanges := FController.DebugChanges;
  FDebugViewState := FController.DebugState;
  FDebugFrame.ShowState(DebugStateText, FController.Debugging,
    FController.DebugState = dcsRunning, FController.DebugState = dcsStopped);
end;

function TMainForm.DebugViewIsShown: Boolean;
var
  Bar: TTyCustomToolWindowBar;
begin
  Result := True;
  if not (FDebugWin.Parent is TTyCustomToolWindowBar) then
    Exit;
  Bar := TTyCustomToolWindowBar(FDebugWin.Parent);
  Result := not Bar.Collapsed and (Bar.ActiveWindow = FDebugWin);
end;

function TMainForm.DispatchBoundKey(AKey: Word;
  AShift: TShiftState): Boolean;
var
  Command: string;
begin
  Result := False;
  if ([ssCtrl, ssAlt] <= AShift) and (GetKeyState(VK_RMENU) < 0) then
    Exit;
  for Command in FKeybindings.CommandsFor(ChordText(AKey,
    AShift * [ssShift, ssCtrl, ssAlt, ssMeta]), KeyPlaces) do
    if FCenterRegistry.Run(Command) then
      Exit(True);
end;

procedure TMainForm.HandleTerminalClick(Sender: TObject);
begin
  if FTerminalTabs.Count = 0 then
    StartTerminal(ShellProfile);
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
  if FWorkspace.IsOpen then
    Result := FWorkspace.Root;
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
begin
  StartTerminal(ShellProfile);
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
  AllowClose := False;
  FTerminalToClose := AIndex;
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

procedure TMainForm.NoteBuildStartedForTest;
begin
  NoteBuildStarted;
end;

function TMainForm.ShellProfileForTest: TTyShellProfile;
begin
  Result := ShellProfile;
end;

procedure TMainForm.ToggleFindForTest;
begin
  if FFindBar.Visible then
    FFindBar.CloseBar
  else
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
  if Assigned(FTerminalTabs) then
    CloseTerminal(FTerminalTabs.ActiveIndex);
end;

procedure TMainForm.HandleTerminalRenameClick(Sender: TObject);
begin
  if not Assigned(FTerminalTabs) then
    Exit;
  if not Assigned(FTerminalRenameEdit) then
    Exit;
  FTerminalTabs.RenameActive(FTerminalRenameEdit.Text);
  if (Trim(FTerminalRenameEdit.Text) = '') and
    Assigned(FTerminalTabs.Active) then
    FTerminalTabs.RenameActive(FTerminalTabs.Active.ShellProfileName);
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
  RenewVcsFont;
end;

procedure TMainForm.SelectTheme(ATheme: TTyProductTheme);
begin
  if FPreferences.Value(PrefTheme) = ProductThemeName(ATheme) then
    ApplyPreference(PrefTheme)
  else
    FPreferences.Put(PrefTheme, ProductThemeName(ATheme));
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
  if FWorkspace.IsOpen and (FWorkspace.Root <> FSourceFolder) then
  begin
    FSourceFolder := FWorkspace.Root;
    FSourceRoot := EnclosingRepository(FSourceFolder);
  end;
  Root := '';
  if FWorkspace.IsOpen then
    Root := FSourceRoot;
  if Assigned(FSourceRefresh) and
    not SameText(FSourceRefresh.Root, Root) then
    FreeAndNil(FSourceRefresh);
  if Root = '' then
    Exit;
  if not Assigned(FSourceRefresh) then
    FSourceRefresh := TTyBackgroundRefresh.Create(
      TTyProcessTreeFactory.Create, Root,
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
  FVcsDesk.OpenChange(Path, Staged);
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
  FVcsDesk.Follow(Snapshot, Key);
  FVcsDesk.Poll;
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
  LeavePlace(Sender);
  if FController.NavigateDiagnostic(FOutputMemo.CaretLine) and
    FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.HandleProblemsNodeActivate(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  LeavePlace(Sender);
  ActivateProblemsRow(FProblemsFrame.RowAt(Node));
end;

procedure TMainForm.HandleProblemMenu(Sender: TObject);
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader, Known: Boolean;
  OutputRow: Integer;
begin
  Known := TryProblemAt(FProblemsFrame.SelectedRow, IsHeader, Diagnostic,
    OutputRow) and not IsHeader;
  FProblemsFrame.GoItem.Enabled := Known;
  FProblemsFrame.CopyItem.Enabled := Known;
  FProblemsFrame.AddUnitItem.Enabled := Known and
    (MissingIdentifier(Diagnostic.MessageText) <> '');
end;

procedure TMainForm.HandleProblemGo(Sender: TObject);
begin
  LeavePlace(Sender);
  ActivateProblemsRow(FProblemsFrame.SelectedRow);
end;

procedure TMainForm.HandleProblemCopy(Sender: TObject);
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
begin
  if TryProblemAt(FProblemsFrame.SelectedRow, IsHeader, Diagnostic,
    OutputRow) and not IsHeader then
    Clipboard.AsText := Diagnostic.RawLine;
end;

procedure TMainForm.HandleProblemAddUnit(Sender: TObject);
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  Missing: string;
  OutputRow: Integer;
begin
  if not TryProblemAt(FProblemsFrame.SelectedRow, IsHeader, Diagnostic,
    OutputRow) or IsHeader then
    Exit;
  Missing := MissingIdentifier(Diagnostic.MessageText);
  if Missing = '' then
    Exit;
  HandleProblemGo(Sender);
  OpenUnitsFor(Missing);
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

function TMainForm.TryProblemAt(ARow: Integer; out IsHeader: Boolean;
  out Diagnostic: TCompilerDiagnostic; out OutputRow: Integer): Boolean;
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
  Row: Integer;
  Units: TStringList;
begin
  Result := False;
  IsHeader := False;
  Diagnostic := Default(TCompilerDiagnostic);
  OutputRow := -1;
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
  Result := True;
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
  if not TryProblemAt(ARow, IsHeader, Diagnostic, OutputRow) then
    Exit;
  Row := ARow;
  BuildProducer := FProblemsProducerName;
  BuildLifetime := FProblemsLifecycleName;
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

function TMainForm.DebugNeedsEverything: Boolean;
var
  Changes: Integer;
  State: TTyDebugClientState;
begin
  Changes := FController.DebugChanges;
  State := FController.DebugState;
  if not FController.PollDebugAnswers then
    Exit(False);
  Result := (FController.DebugChanges <> Changes) or
    (FController.DebugState <> State);
  if Result then
    Exit;
  RefreshDebug;
  if FHints.Tip.Visible then
    FHints.Poll;
end;

procedure TMainForm.HandleAnswerTimer(Sender: TObject);
begin
  FAnswerTimer.Enabled := False;
  if FController.PollLanguageAnswer or DebugNeedsEverything or
    FPollWanted then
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
  if FExitWanted then
  begin
    FExitWanted := False;
    Close;
    Exit;
  end;
  RunPendingQuickPick;
  RunPendingChoice;
  RunPendingStripClick;
  PreviousState := FController.OperationState;
  FController.Poll;
  if FController.TakeRestart then
    StartDebuggingAgain;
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
  RunAutoSave;
  TakeSettingsOfTheFile;
  RefreshChangeBar;
  RefreshDesign;
  FollowTerminals;
  RefreshTasks;
  RefreshSourceControl;
  RefreshMerge;
  RefreshFlows;
  RefreshCreated;
  RefreshExplorer;
  NoteRenameAnswer;
  FHints.Poll;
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
  FFindBar.Poll;
  if Assigned(FSettingsFrame) and FSettingsFrame.Visible then
    FSettingsFrame.Poll;
  PollProjectOptions;
  if Assigned(FGroupDesk) then
    FGroupDesk.Poll;
  if Assigned(FTestingDesk) then
    FTestingDesk.Poll;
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
  NoteLaunched;
  if FLayoutUnsaved and (GetTickCount64 >= FLayoutWriteAt) then
    WriteLayout;
  if Assigned(FWarmer) then
    FWarmer.Step(GetTickCount64);
end;

end.
