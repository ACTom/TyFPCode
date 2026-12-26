unit tyfpcode.app.commands;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.app.commandcenter, tyfpcode.app.keybindings;

const
  PlaceEditor = 'editor';
  KeySourceDefault = 'default';
  KeySourceUser = 'user';
  KeyPriorityDefault = 0;
  KeyPriorityUser = 100;

type
  TTyCommandSpec = record
    Id, Title, Category, Icon, Keys, Place: string;
  end;

  TTyCommandSpecs = array of TTyCommandSpec;

function WorkbenchCommands: TTyCommandSpecs;
procedure RegisterWorkbenchCommands(ARegistry: TTyCommandRegistry);
procedure RegisterWorkbenchKeys(AKeys: TTyKeybindingRegistry);

resourcestring
  CategoryFile = 'File';
  CategoryEdit = 'Edit';
  CategorySearch = 'Search';
  CategoryView = 'View';
  CategoryProject = 'Project';
  CategoryRun = 'Run';
  CategoryGit = 'Git';
  CategoryDebug = 'Debug';
  CategoryTools = 'Tools';
  CategoryHelp = 'Help';

  CommandTitleNewItem = 'New Project or Item...';
  CommandTitleNewUnit = 'New Unit';
  CommandTitleNewForm = 'New Form';
  CommandTitleNewDialog = 'New Dialog';
  CommandTitleNewFrame = 'New Frame';
  CommandTitleNewDataModule = 'New Data Module';
  CommandTitleOpen = 'Open...';
  CommandTitleSave = 'Save';
  CommandTitleSaveAs = 'Save As...';
  CommandTitleSaveAll = 'Save All';
  CommandTitleReloadFromDisk = 'Reload from Disk';
  CommandTitleDiscardAndReloadFromDisk = 'Discard and Reload from Disk';
  CommandTitleKeepMine = 'Keep Mine';
  CommandTitleMergeFromDisk = 'Merge Changes from Disk';
  CommandTitleClose = 'Close';
  CommandTitleCloseAll = 'Close All';
  CommandTitleExport = 'Export as Lazarus Template...';
  CommandTitleExit = 'Exit';

  CommandTitleUndo = 'Undo';
  CommandTitleRedo = 'Redo';
  CommandTitleCut = 'Cut';
  CommandTitleCopy = 'Copy';
  CommandTitlePaste = 'Paste';
  CommandTitleSelectAll = 'Select All';
  CommandTitleToggleComment = 'Toggle Comment';
  CommandTitleIndent = 'Indent';
  CommandTitleUnindent = 'Unindent';
  CommandTitleDuplicateLine = 'Duplicate Line';
  CommandTitleDeleteLine = 'Delete Line';
  CommandTitleMoveLineUp = 'Move Line Up';
  CommandTitleMoveLineDown = 'Move Line Down';
  CommandTitleUppercase = 'Uppercase';
  CommandTitleLowercase = 'Lowercase';
  CommandTitleComplete = 'Suggest';
  CommandTitleParameters = 'Parameter Hints';
  CommandTitleQuickInfo = 'Quick Info';
  CommandTitleCompleteCode = 'Complete Code';
  CommandTitleAddUnit = 'Add Unit to Uses...';
  CommandTitleRunToCursor = 'Run to Cursor';
  CommandTitleSetNext = 'Set Next Statement';
  CommandTitleShowTesting = 'Testing';
  CommandTitleTestAll = 'Run All Tests';
  CommandTitleTestAtCursor = 'Run the Test at the Cursor';
  CommandTitleTestSelected = 'Run the Selected Tests';
  CommandTitleTestFailed = 'Run the Failed Tests Again';
  CommandTitleTestDebug = 'Debug a Test';
  CommandTitleTestStop = 'Stop the Tests';
  CommandTitleGroupNew = 'New Project Group...';
  CommandTitleGroupAdd = 'Add Project to Group...';
  CommandTitleGroupRemove = 'Remove Project from Group';
  CommandTitleGroupMoveUp = 'Move Project Up';
  CommandTitleGroupMoveDown = 'Move Project Down';
  CommandTitleGroupClose = 'Close Project Group';
  CommandTitlePackageCompile = 'Compile Package';
  CommandTitlePackageBuild = 'Build Package';
  CommandTitlePackageAddFile = 'Add File to Package...';
  CommandTitlePackageOptions = 'Package Options...';
  CommandTitleBreakpointProperties = 'Breakpoint Properties...';
  CommandTitleAddWatch = 'Add Watch';
  CommandTitleEvaluate = 'Evaluate/Modify...';
  CommandTitleIgnoreException = 'Ignore This Exception';
  CommandTitleGitChanges = 'Changes of This File';
  CommandTitleNextChange = 'Next Change';
  CommandTitlePreviousChange = 'Previous Change';
  CommandTitleStageChange = 'Stage or Unstage This Change';
  CommandTitleGitFetch = 'Fetch';
  CommandTitleGitPull = 'Pull';
  CommandTitleGitPush = 'Push';
  CommandTitleGitCancel = 'Cancel Git Command';
  CommandTitleGitBranch = 'Switch or Create Branch...';
  CommandTitleGitHistory = 'History';
  CommandTitleGitFileHistory = 'File History';
  CommandTitleGitBlame = 'Blame';
  CommandTitleGoToSymbol = 'Go to Symbol...';
  CommandTitleDeclarationBody = 'Declaration or Body';

  CommandTitleFind = 'Find...';
  CommandTitleFindNext = 'Find Next';
  CommandTitleFindPrevious = 'Find Previous';
  CommandTitleReplace = 'Replace...';
  CommandTitleFindInFiles = 'Find in Files';
  CommandTitleReplaceInFiles = 'Replace in Files';
  CommandTitleQuickOpen = 'Go to File...';
  CommandTitleGoToLine = 'Go to Line...';
  CommandTitleDefinition = 'Go to Definition';
  CommandTitleReferences = 'Find References';
  CommandTitleRenameSymbol = 'Rename Symbol';
  CommandTitleBack = 'Back';
  CommandTitleForward = 'Forward';
  CommandTitleNextProblem = 'Next Problem';
  CommandTitlePreviousProblem = 'Previous Problem';

  CommandTitleCommandCenter = 'Command Center...';
  CommandTitleExplorer = 'Explorer';
  CommandTitleProjects = 'Projects';
  CommandTitleSourceControl = 'Source Control';
  CommandTitleShowDebug = 'Run and Debug';
  CommandTitleOutline = 'Outline';
  CommandTitleProblems = 'Problems';
  CommandTitleOutput = 'Output';
  CommandTitleTerminal = 'Terminal';
  CommandTitleTasks = 'Tasks';
  CommandTitleInspector = 'Object Inspector';
  CommandTitleComponents = 'Components';
  CommandTitleToggleForm = 'Form or Unit';
  CommandTitleAnchorEditor = 'Anchor Editor';
  CommandTitleActivityBar = 'Focus Activity Bar';
  CommandTitleSideBar = 'Side Bar';
  CommandTitlePanel = 'Panel';
  CommandTitleRightBar = 'Right Side Bar';
  CommandTitleMoveWindowLeft = 'Move Panel Page Left';
  CommandTitleMoveWindowRight = 'Move Panel Page Right';
  CommandTitleResetLayout = 'Reset Layout';
  CommandTitleThemeDark = 'Dark';
  CommandTitleThemeLight = 'Light';
  CommandTitleZoomIn = 'Zoom In';
  CommandTitleZoomOut = 'Zoom Out';
  CommandTitleZoomReset = 'Reset Zoom';
  CommandTitleSplitEditor = 'Split Editor';
  CommandTitleWrap = 'Wrap Long Lines';
  CommandTitleLineNumbers = 'Number Every Line';
  CommandTitleWhiteSpace = 'Show Blanks and Tabs';
  CommandTitleMinimap = 'Minimap';
  CommandTitleFold = 'Fold';
  CommandTitleUnfold = 'Unfold';
  CommandTitleFoldAll = 'Fold All';
  CommandTitleFoldRoutines = 'Fold Routines';
  CommandTitleUnfoldAll = 'Unfold All';
  CommandTitleBookmarkToggle = 'Toggle Bookmark';
  CommandTitleBookmarkNext = 'Next Bookmark';
  CommandTitleBookmarkPrevious = 'Previous Bookmark';
  CommandTitleBookmarkClear = 'Clear All Bookmarks';
  CommandTitleBookmarkSetFormat = 'Toggle Bookmark %d';
  CommandTitleBookmarkGoFormat = 'Go to Bookmark %d';
  CommandTitleBookmarks = 'Bookmarks';
  CommandTitleEncoding = 'Change Encoding...';
  CommandTitleLineEnding = 'Change Line Endings...';
  CommandTitleApiExplorer = 'API Explorer';
  CommandTitleNotifications = 'Show Notifications';
  CommandTitleOperations = 'Show Running Operations';

  CommandTitleOpenProject = 'Open Project...';
  CommandTitleCloseProject = 'Close Project';
  CommandTitleAddFile = 'Add File to Project';
  CommandTitleRemoveFile = 'Remove File from Project';
  CommandTitleViewSource = 'View Project Source';
  CommandTitleBuildContext = 'Change Build Context...';
  CommandTitleAddCompiler = 'Add Cross Compiler...';
  CommandTitleLaunch = 'Change Startup Project or Profile...';

  CommandTitleRun = 'Run';
  CommandTitleDebugStart = 'Start Debugging';
  CommandTitleDebugPause = 'Pause';
  CommandTitleStop = 'Stop';
  CommandTitleDebugStepOver = 'Step Over';
  CommandTitleDebugStepInto = 'Step Into';
  CommandTitleDebugStepOut = 'Step Out';
  CommandTitleDebugStop = 'Stop Debugging';
  CommandTitleDebugRestart = 'Restart Debugging';
  CommandTitleToggleBreakpoint = 'Toggle Breakpoint';
  CommandTitleBuild = 'Build';
  CommandTitleRebuild = 'Rebuild';
  CommandTitleBuildAll = 'Build All Projects';
  CommandTitleProjectOptions = 'Project Options...';
  CommandTitleRunParameters = 'Run Parameters...';
  CommandTitleRunProfile = 'Run Active Profile';
  CommandTitleDeploy = 'Deploy...';

  CommandTitleToolchain = 'Change Toolchain...';
  CommandTitleBindToolchain = 'Bind Toolchain';
  CommandTitleDesignerPackages = 'Designer Packages...';
  CommandTitleRestartDesigner = 'Restart the Designer';
  CommandTitleKeybindings = 'Keyboard Shortcuts';
  CommandTitleSettings = 'Settings...';
  CommandTitleSettingsFile = 'Open Settings File';
  CommandTitleRelaunch = 'Relaunch TyFPCode';
  CommandTitleWelcome = 'Welcome';
  CommandTitleAbout = 'About TyFPCode';

implementation

uses
  SysUtils;

function WorkbenchCommands: TTyCommandSpecs;
var
  Category: string;
  Count, Number: Integer;

  procedure Add(const AId, ATitle, AIcon, AKeys: string;
    const APlace: string = '');
  begin
    if Count = Length(Result) then
      SetLength(Result, Count + 32);
    Result[Count].Id := AId;
    Result[Count].Title := ATitle;
    Result[Count].Category := Category;
    Result[Count].Icon := AIcon;
    Result[Count].Keys := AKeys;
    Result[Count].Place := APlace;
    Inc(Count);
  end;

  procedure Edit(const AId, ATitle, AIcon, AKeys: string);
  begin
    Add(AId, ATitle, AIcon, AKeys, PlaceEditor);
  end;

begin
  Result := nil;
  Count := 0;

  Category := CategoryFile;
  Add('workbench.open', CommandTitleOpen, 'folder-open', 'Ctrl+O');
  Add('workbench.save', CommandTitleSave, 'save', 'Ctrl+S');
  Add('workbench.saveas', CommandTitleSaveAs, '', '');
  Add('workbench.saveall', CommandTitleSaveAll, 'save-all', 'Ctrl+Shift+S');
  Add('workbench.newitem', CommandTitleNewItem, 'file-plus', '');
  Add('workbench.newunit', CommandTitleNewUnit, 'file-code', '');
  Add('workbench.newform', CommandTitleNewForm, 'app-window', '');
  Add('workbench.newdialog', CommandTitleNewDialog, '', '');
  Add('workbench.newframe', CommandTitleNewFrame, '', '');
  Add('workbench.newdatamodule', CommandTitleNewDataModule, '', '');
  Add('workbench.reloadfromdisk', CommandTitleReloadFromDisk, 'refresh-cw',
    '');
  Add('workbench.keepmine', CommandTitleKeepMine, '', '');
  Add('workbench.mergefromdisk', CommandTitleMergeFromDisk, '', '');
  Add('workbench.encoding', CommandTitleEncoding, '', '');
  Add('workbench.lineending', CommandTitleLineEnding, '', '');
  Add('workbench.close', CommandTitleClose, 'x', 'Ctrl+F4');
  Add('workbench.closeall', CommandTitleCloseAll, '', '');
  Add('workbench.export', CommandTitleExport, '', '');
  Add('workbench.exit', CommandTitleExit, 'log-out', '');

  Category := CategoryEdit;
  Edit('editor.undo', CommandTitleUndo, 'undo-2', 'Ctrl+Z');
  Edit('editor.redo', CommandTitleRedo, 'redo-2', 'Ctrl+Shift+Z');
  Edit('editor.cut', CommandTitleCut, 'scissors',
    'Ctrl+X|Shift+Delete');
  Edit('editor.copy', CommandTitleCopy, 'copy', 'Ctrl+C|Ctrl+Insert');
  Edit('editor.paste', CommandTitlePaste, 'clipboard-paste',
    'Ctrl+V|Shift+Insert');
  Edit('editor.selectall', CommandTitleSelectAll, '', 'Ctrl+A');
  Edit('editor.togglecomment', CommandTitleToggleComment, '', 'Ctrl+/');
  Edit('editor.indent', CommandTitleIndent, 'indent-increase', 'Ctrl+I');
  Edit('editor.unindent', CommandTitleUnindent, 'indent-decrease',
    'Ctrl+U|Shift+Tab');
  Edit('editor.duplicateline', CommandTitleDuplicateLine, '', 'Ctrl+D');
  Edit('editor.deleteline', CommandTitleDeleteLine, '', 'Ctrl+Y');
  Edit('editor.movelineup', CommandTitleMoveLineUp, '',
    'Ctrl+Shift+Alt+Up');
  Edit('editor.movelinedown', CommandTitleMoveLineDown, '',
    'Ctrl+Shift+Alt+Down');
  Edit('editor.uppercase', CommandTitleUppercase, '', '');
  Edit('editor.lowercase', CommandTitleLowercase, '', '');
  Edit('workbench.complete', CommandTitleComplete, '',
    'Ctrl+Space|Ctrl+J');
  Edit('workbench.parameters', CommandTitleParameters, '',
    'Ctrl+Shift+Space');
  Edit('workbench.quickinfo', CommandTitleQuickInfo, '', 'Ctrl+Alt+I');
  Edit('workbench.completecode', CommandTitleCompleteCode, '',
    'Ctrl+Shift+C');
  Edit('workbench.addunit', CommandTitleAddUnit, '', 'Alt+F11');

  Category := CategorySearch;
  Add('workbench.find', CommandTitleFind, 'search', 'Ctrl+F');
  Add('workbench.findnext', CommandTitleFindNext, '', 'F3');
  Add('workbench.findprevious', CommandTitleFindPrevious, '', 'Shift+F3');
  Add('workbench.replace', CommandTitleReplace, 'replace', 'Ctrl+R');
  Add('workbench.findinfiles', CommandTitleFindInFiles, '', 'Ctrl+Shift+F');
  Add('workbench.replaceinfiles', CommandTitleReplaceInFiles, '',
    'Ctrl+Shift+R');
  Add('workbench.quickopen', CommandTitleQuickOpen, '', 'Ctrl+P');
  Add('workbench.gotosymbol', CommandTitleGoToSymbol, '', 'Ctrl+T');
  Add('workbench.gotoline', CommandTitleGoToLine, '', 'Ctrl+G');
  Add('workbench.definition', CommandTitleDefinition, '', 'Alt+Up',
    PlaceEditor);
  Add('workbench.declarationbody', CommandTitleDeclarationBody, '',
    'Ctrl+Shift+Up', PlaceEditor);
  Add('workbench.references', CommandTitleReferences, '', 'Ctrl+Shift+I',
    PlaceEditor);
  Add('workbench.rename', CommandTitleRenameSymbol, '', 'F2', PlaceEditor);
  Add('workbench.back', CommandTitleBack, 'arrow-left',
    'Alt+Left|Ctrl+H');
  Add('workbench.forward', CommandTitleForward, 'arrow-right',
    'Alt+Right|Ctrl+Shift+H');
  Add('workbench.nextproblem', CommandTitleNextProblem, '', 'Ctrl+F8');
  Add('workbench.previousproblem', CommandTitlePreviousProblem, '',
    'Ctrl+Shift+F8');
  Add('workbench.bookmark.toggle', CommandTitleBookmarkToggle, 'bookmark',
    'Ctrl+F11');
  Add('workbench.bookmark.next', CommandTitleBookmarkNext, '',
    'Ctrl+Alt+Down');
  Add('workbench.bookmark.previous', CommandTitleBookmarkPrevious, '',
    'Ctrl+Alt+Up');
  Add('workbench.bookmark.clear', CommandTitleBookmarkClear, '', '');
  for Number := 0 to 9 do
    Add('workbench.bookmark.set' + IntToStr(Number),
      Format(CommandTitleBookmarkSetFormat, [Number]), '',
      'Ctrl+Shift+' + IntToStr(Number));
  for Number := 0 to 9 do
    Add('workbench.bookmark.go' + IntToStr(Number),
      Format(CommandTitleBookmarkGoFormat, [Number]), '',
      'Ctrl+' + IntToStr(Number));

  Category := CategoryView;
  Add('workbench.commandcenter', CommandTitleCommandCenter, 'zap',
    'Ctrl+Shift+P');
  Add('workbench.explorer', CommandTitleExplorer, 'files', 'Ctrl+Shift+E');
  Add('workbench.projects', CommandTitleProjects, 'folder', '');
  Add('workbench.sourcecontrol', CommandTitleSourceControl, 'git-branch',
    'Ctrl+Shift+G');
  Add('workbench.debug.view', CommandTitleShowDebug, 'bug', '');
  Add('workbench.testing', CommandTitleShowTesting, 'flask-conical', '');
  Add('workbench.outline', CommandTitleOutline, '', '');
  Add('workbench.bookmarks', CommandTitleBookmarks, 'bookmark', '');
  Add('workbench.problems', CommandTitleProblems, 'triangle-alert', '');
  Add('workbench.output', CommandTitleOutput, 'scroll-text', '');
  Add('workbench.terminal', CommandTitleTerminal, 'square-terminal', '');
  Add('workbench.tasks', CommandTitleTasks, 'list-checks', '');
  Add('workbench.inspector', CommandTitleInspector, 'sliders-horizontal',
    'F11');
  Add('workbench.components', CommandTitleComponents, 'component', '');
  Add('workbench.toggleform', CommandTitleToggleForm, '', 'F12');
  Add('workbench.anchoreditor', CommandTitleAnchorEditor, '', '');
  Add('workbench.activitybar', CommandTitleActivityBar, '', '');
  Add('workbench.sidebar', CommandTitleSideBar, '', 'Ctrl+B');
  Add('workbench.panel', CommandTitlePanel, '', 'Ctrl+Shift+J');
  Add('workbench.rightbar', CommandTitleRightBar, '', 'Ctrl+Alt+B');
  Add('workbench.movewindowleft', CommandTitleMoveWindowLeft, '', '');
  Add('workbench.movewindowright', CommandTitleMoveWindowRight, '', '');
  Add('workbench.resetlayout', CommandTitleResetLayout, '', '');
  Add('workbench.theme.dark', CommandTitleThemeDark, '', '');
  Add('workbench.theme.light', CommandTitleThemeLight, '', '');
  Add('editor.zoomin', CommandTitleZoomIn, 'zoom-in',
    'Ctrl+=|Ctrl+NumPlus');
  Add('editor.zoomout', CommandTitleZoomOut, 'zoom-out',
    'Ctrl+-|Ctrl+NumMinus');
  Add('editor.zoomreset', CommandTitleZoomReset, '', 'Ctrl+Alt+0');
  Add('editor.fold', CommandTitleFold, '', 'Ctrl+Shift+[');
  Add('editor.unfold', CommandTitleUnfold, '', 'Ctrl+Shift+]');
  Add('editor.foldall', CommandTitleFoldAll, '', '');
  Add('editor.foldroutines', CommandTitleFoldRoutines, '', '');
  Add('editor.unfoldall', CommandTitleUnfoldAll, '', '');
  Add('workbench.split', CommandTitleSplitEditor, 'columns-2', '');
  Add('editor.wrap', CommandTitleWrap, '', '');
  Add('editor.linenumbers', CommandTitleLineNumbers, '', '');
  Add('editor.whitespace', CommandTitleWhiteSpace, '', '');
  Add('editor.minimap', CommandTitleMinimap, '', '');
  Add('workbench.apiexplorer', CommandTitleApiExplorer, 'book-open', '');
  Add('workbench.notifications', CommandTitleNotifications, 'bell', '');
  Add('workbench.operations', CommandTitleOperations, '', '');

  Category := CategoryProject;
  Add('workbench.openproject', CommandTitleOpenProject, 'folder-open', '');
  Add('workbench.closeproject', CommandTitleCloseProject, '', '');
  Add('workbench.group.new', CommandTitleGroupNew, 'layers', '');
  Add('workbench.group.add', CommandTitleGroupAdd, '', '');
  Add('workbench.group.remove', CommandTitleGroupRemove, '', '');
  Add('workbench.group.moveup', CommandTitleGroupMoveUp, '', '');
  Add('workbench.group.movedown', CommandTitleGroupMoveDown, '', '');
  Add('workbench.group.close', CommandTitleGroupClose, '', '');
  Add('workbench.package.compile', CommandTitlePackageCompile, 'package',
    '');
  Add('workbench.package.build', CommandTitlePackageBuild, '', '');
  Add('workbench.package.addfile', CommandTitlePackageAddFile, '', '');
  Add('workbench.package.options', CommandTitlePackageOptions, '', '');
  Add('workbench.addfile', CommandTitleAddFile, 'file-plus', 'Shift+F11');
  Add('workbench.removefile', CommandTitleRemoveFile, 'file-minus', '');
  Add('workbench.viewsource', CommandTitleViewSource, 'file-code', '');
  Add('workbench.buildcontext', CommandTitleBuildContext, '', '');
  Add('workbench.addcompiler', CommandTitleAddCompiler, '', '');
  Add('workbench.launch', CommandTitleLaunch, '', '');
  Add('workbench.projectoptions', CommandTitleProjectOptions, 'file-cog',
    'Ctrl+Shift+F11');

  Category := CategoryGit;
  Add('workbench.git.changes', CommandTitleGitChanges, 'git-compare', '');
  Add('workbench.git.nextchange', CommandTitleNextChange, '', 'Alt+F5');
  Add('workbench.git.previouschange', CommandTitlePreviousChange, '',
    'Shift+Alt+F5');
  Add('workbench.git.stagechange', CommandTitleStageChange, '', '');
  Add('workbench.git.fetch', CommandTitleGitFetch, 'refresh-cw', '');
  Add('workbench.git.pull', CommandTitleGitPull, 'arrow-down-to-line', '');
  Add('workbench.git.push', CommandTitleGitPush, 'arrow-up-from-line', '');
  Add('workbench.git.cancel', CommandTitleGitCancel, '', '');
  Add('workbench.git.branch', CommandTitleGitBranch, 'git-branch', '');
  Add('workbench.git.history', CommandTitleGitHistory, 'history', '');
  Add('workbench.git.filehistory', CommandTitleGitFileHistory, '', '');
  Add('workbench.git.blame', CommandTitleGitBlame, '', '');

  Category := CategoryRun;
  Add('workbench.run', CommandTitleRun, 'play', 'F9');
  Add('workbench.stop', CommandTitleStop, 'square', 'Ctrl+F2');
  Add('workbench.build', CommandTitleBuild, 'hammer', 'Ctrl+F9');
  Add('workbench.rebuild', CommandTitleRebuild, '', '');
  Add('workbench.buildall', CommandTitleBuildAll, '', '');
  Add('workbench.runprofile', CommandTitleRunProfile, '', '');
  Add('workbench.runparameters', CommandTitleRunParameters, '', '');
  Add('workbench.deploy', CommandTitleDeploy, 'upload', '');

  Category := CategoryDebug;
  Add('workbench.debug.start', CommandTitleDebugStart, 'bug', 'Shift+F9');
  Add('workbench.debug.pause', CommandTitleDebugPause, 'pause', '');
  Add('workbench.debug.stepover', CommandTitleDebugStepOver, '', 'F8');
  Add('workbench.debug.stepinto', CommandTitleDebugStepInto, '', 'F7');
  Add('workbench.debug.stepout', CommandTitleDebugStepOut, '', 'Shift+F8');
  Add('workbench.debug.runtocursor', CommandTitleRunToCursor, '', 'F4');
  Add('workbench.debug.setnext', CommandTitleSetNext, '',
    'Ctrl+Shift+F10');
  Add('workbench.debug.stop', CommandTitleDebugStop, '', '');
  Add('workbench.debug.restart', CommandTitleDebugRestart, 'rotate-ccw',
    'Ctrl+Shift+F5');
  Add('workbench.test.all', CommandTitleTestAll, 'flask-conical',
    'Ctrl+Shift+F9');
  Add('workbench.test.atcursor', CommandTitleTestAtCursor, '', 'Alt+F9');
  Add('workbench.test.selected', CommandTitleTestSelected, '', '');
  Add('workbench.test.failed', CommandTitleTestFailed, 'rotate-ccw', '');
  Add('workbench.test.debug', CommandTitleTestDebug, '', '');
  Add('workbench.test.stop', CommandTitleTestStop, '', '');
  Add('workbench.debug.togglebreakpoint', CommandTitleToggleBreakpoint, '',
    'F5');
  Add('workbench.debug.breakpointproperties',
    CommandTitleBreakpointProperties, '', '');
  Add('workbench.debug.addwatch', CommandTitleAddWatch, '', 'Ctrl+F5');
  Add('workbench.debug.evaluate', CommandTitleEvaluate, '', 'Ctrl+F7');
  Add('workbench.debug.ignoreexception', CommandTitleIgnoreException, '',
    '');

  Category := CategoryTools;
  Add('workbench.toolchain', CommandTitleToolchain, 'wrench', '');
  Add('workbench.bindtoolchain', CommandTitleBindToolchain, '', '');
  Add('workbench.designerpackages', CommandTitleDesignerPackages, 'package',
    '');
  Add('workbench.restartdesigner', CommandTitleRestartDesigner, '', '');
  Add('workbench.keybindings', CommandTitleKeybindings, 'keyboard', '');
  Add('workbench.settings', CommandTitleSettings, 'settings', 'Ctrl+,');
  Add('workbench.settingsfile', CommandTitleSettingsFile, '', '');
  Add('workbench.relaunch', CommandTitleRelaunch, '', '');

  Category := CategoryHelp;
  Add('workbench.startcenter', CommandTitleWelcome, 'house', '');
  Add('workbench.about', CommandTitleAbout, 'info', '');
  SetLength(Result, Count);
end;

procedure RegisterWorkbenchCommands(ARegistry: TTyCommandRegistry);
var
  Spec: TTyCommandSpec;
begin
  for Spec in WorkbenchCommands do
  begin
    ARegistry.RegisterCommand(Spec.Id, Spec.Title, Spec.Category);
    ARegistry.SetIcon(Spec.Id, Spec.Icon);
  end;
end;

procedure RegisterWorkbenchKeys(AKeys: TTyKeybindingRegistry);
var
  Chord: string;
  Spec: TTyCommandSpec;
begin
  for Spec in WorkbenchCommands do
    for Chord in Spec.Keys.Split(['|']) do
      if Chord <> '' then
        AKeys.RegisterBinding(Spec.Id, Chord, Spec.Place, '',
          KeyPriorityDefault, KeySourceDefault);
end;

end.
