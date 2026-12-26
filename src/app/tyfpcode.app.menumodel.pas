unit tyfpcode.app.menumodel;

{$mode objfpc}{$H+}

interface

type
  TTyMenuPart = (mpOpen, mpClose, mpCommand, mpSeparator, mpList);

  TTyMenuEntry = record
    Part: TTyMenuPart;
    Id: string;
    Title: string;
  end;

  TTyMenuEntries = array of TTyMenuEntry;

  TTyMenuListItem = record
    Id: string;
    Title: string;
    Hint: string;
    Checked: Boolean;
  end;

  TTyMenuListItems = array of TTyMenuListItem;

const
  MenuListRecent = 'recent';
  MenuListModes = 'modes';
  MenuListPlatforms = 'platforms';

function WorkbenchMenu: TTyMenuEntries;
function EditorMenu: TTyMenuEntries;

resourcestring
  MenuFile = '&File';
  MenuEdit = '&Edit';
  MenuSearch = '&Search';
  MenuView = '&View';
  MenuProject = '&Project';
  MenuRun = '&Run';
  MenuTools = '&Tools';
  MenuGit = '&Git';
  MenuHelp = '&Help';
  MenuNew = 'New';
  MenuOpenRecent = 'Open Recent';
  MenuLines = 'Lines';
  MenuEditorView = 'Editor';
  MenuAppearance = 'Appearance';
  MenuTheme = 'Theme';
  MenuProjectGroup = 'Project Group';
  MenuPackage = 'Package';
  MenuTests = 'Tests';
  MenuBuildMode = 'Build Mode';
  MenuPlatform = 'Target Platform';
  MenuBookmarks = 'Bookmarks';
  MenuBookmarkSet = 'Toggle Numbered';
  MenuBookmarkGo = 'Go to Numbered';
  MenuFolding = 'Folding';

implementation

function EditorMenu: TTyMenuEntries;
const
  Separator = '';
  Ids: array[0..15] of string = (
    'workbench.definition', 'workbench.references', 'workbench.rename',
    Separator, 'editor.cut', 'editor.copy', 'editor.paste',
    'editor.selectall', Separator, 'editor.togglecomment', Separator,
    'workbench.debug.togglebreakpoint', 'workbench.debug.runtocursor',
    'workbench.debug.setnext', 'workbench.debug.addwatch',
    'workbench.debug.evaluate');
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, Length(Ids));
  for Index := 0 to High(Ids) do
  begin
    Result[Index].Id := Ids[Index];
    Result[Index].Title := '';
    Result[Index].Part := mpCommand;
    if Ids[Index] = Separator then
      Result[Index].Part := mpSeparator;
  end;
end;

function WorkbenchMenu: TTyMenuEntries;
var
  Count: Integer;

  procedure Add(APart: TTyMenuPart; const AId, ATitle: string);
  begin
    if Count = Length(Result) then
      SetLength(Result, Count + 32);
    Result[Count].Part := APart;
    Result[Count].Id := AId;
    Result[Count].Title := ATitle;
    Inc(Count);
  end;

  procedure Open(const AId, ATitle: string);
  begin
    Add(mpOpen, AId, ATitle);
  end;

  procedure Close;
  begin
    Add(mpClose, '', '');
  end;

  procedure Line;
  begin
    Add(mpSeparator, '', '');
  end;

  procedure Commands(const AIds: array of string);
  var
    Id: string;
  begin
    for Id in AIds do
      Add(mpCommand, Id, '');
  end;

  procedure List(const AId, ATitle: string);
  begin
    Open(AId, ATitle);
    Add(mpList, AId, '');
    Close;
  end;

  procedure Numbered(const AId, ATitle, APrefix: string);
  var
    Number: Char;
  begin
    Open(AId, ATitle);
    for Number := '0' to '9' do
      Add(mpCommand, APrefix + Number, '');
    Close;
  end;

begin
  Result := nil;
  Count := 0;

  Open('file', MenuFile);
  Open('new', MenuNew);
  Commands(['workbench.newitem']);
  Line;
  Commands(['workbench.newunit', 'workbench.newform', 'workbench.newdialog',
    'workbench.newframe', 'workbench.newdatamodule']);
  Close;
  Commands(['workbench.open']);
  List(MenuListRecent, MenuOpenRecent);
  Line;
  Commands(['workbench.save', 'workbench.saveas', 'workbench.saveall',
    'workbench.reloadfromdisk']);
  Line;
  Commands(['workbench.encoding', 'workbench.lineending']);
  Line;
  Commands(['workbench.close', 'workbench.closeall',
    'workbench.closeproject']);
  Line;
  Commands(['workbench.export']);
  Line;
  Commands(['workbench.exit']);
  Close;

  Open('edit', MenuEdit);
  Commands(['editor.undo', 'editor.redo']);
  Line;
  Commands(['editor.cut', 'editor.copy', 'editor.paste',
    'editor.selectall']);
  Line;
  Commands(['editor.togglecomment', 'editor.indent', 'editor.unindent']);
  Open('lines', MenuLines);
  Commands(['editor.duplicateline', 'editor.deleteline',
    'editor.movelineup', 'editor.movelinedown']);
  Line;
  Commands(['editor.uppercase', 'editor.lowercase']);
  Close;
  Line;
  Commands(['workbench.complete', 'workbench.parameters',
    'workbench.quickinfo', 'workbench.completecode',
    'workbench.addunit']);
  Close;

  Open('search', MenuSearch);
  Commands(['workbench.find', 'workbench.findnext',
    'workbench.findprevious', 'workbench.replace',
    'workbench.findinfiles', 'workbench.replaceinfiles']);
  Line;
  Commands(['workbench.quickopen', 'workbench.gotosymbol',
    'workbench.gotoline',
    'workbench.definition', 'workbench.declarationbody',
    'workbench.references', 'workbench.rename']);
  Line;
  Commands(['workbench.back', 'workbench.forward']);
  Line;
  Commands(['workbench.nextproblem', 'workbench.previousproblem']);
  Line;
  Open('bookmarks', MenuBookmarks);
  Commands(['workbench.bookmark.toggle', 'workbench.bookmark.next',
    'workbench.bookmark.previous', 'workbench.bookmark.clear']);
  Line;
  Numbered('bookmarkset', MenuBookmarkSet, 'workbench.bookmark.set');
  Numbered('bookmarkgo', MenuBookmarkGo, 'workbench.bookmark.go');
  Close;
  Close;

  Open('view', MenuView);
  Commands(['workbench.commandcenter']);
  Line;
  Commands(['workbench.explorer', 'workbench.projects',
    'workbench.sourcecontrol', 'workbench.debug.view',
    'workbench.testing', 'workbench.outline', 'workbench.bookmarks']);
  Line;
  Commands(['workbench.problems', 'workbench.output', 'workbench.terminal',
    'workbench.tasks']);
  Line;
  Commands(['workbench.toggleform', 'workbench.inspector',
    'workbench.components', 'workbench.anchoreditor']);
  Line;
  Open('editorview', MenuEditorView);
  Commands(['workbench.split']);
  Line;
  Commands(['editor.wrap', 'editor.linenumbers', 'editor.whitespace',
    'editor.minimap']);
  Line;
  Commands(['editor.zoomin', 'editor.zoomout', 'editor.zoomreset']);
  Close;
  Open('folding', MenuFolding);
  Commands(['editor.fold', 'editor.unfold']);
  Line;
  Commands(['editor.foldall', 'editor.foldroutines', 'editor.unfoldall']);
  Close;
  Open('appearance', MenuAppearance);
  Commands(['workbench.sidebar', 'workbench.panel', 'workbench.rightbar']);
  Line;
  Commands(['workbench.movewindowleft', 'workbench.movewindowright',
    'workbench.resetlayout']);
  Close;
  Open('theme', MenuTheme);
  Commands(['workbench.theme.dark', 'workbench.theme.light']);
  Close;
  Line;
  Commands(['workbench.apiexplorer', 'workbench.notifications']);
  Close;

  Open('project', MenuProject);
  Commands(['workbench.newitem', 'workbench.openproject',
    'workbench.closeproject']);
  Line;
  Commands(['workbench.addfile', 'workbench.removefile',
    'workbench.viewsource']);
  Line;
  Open('group', MenuProjectGroup);
  Commands(['workbench.group.new', 'workbench.group.add']);
  Line;
  Commands(['workbench.group.moveup', 'workbench.group.movedown',
    'workbench.group.remove']);
  Line;
  Commands(['workbench.group.close']);
  Close;
  Open('package', MenuPackage);
  Commands(['workbench.package.compile', 'workbench.package.build']);
  Line;
  Commands(['workbench.package.addfile', 'workbench.package.options']);
  Close;
  Line;
  List(MenuListModes, MenuBuildMode);
  List(MenuListPlatforms, MenuPlatform);
  Commands(['workbench.addcompiler', 'workbench.launch']);
  Line;
  Commands(['workbench.projectoptions']);
  Close;

  Open('run', MenuRun);
  Commands(['workbench.run', 'workbench.debug.start',
    'workbench.debug.pause', 'workbench.stop',
    'workbench.debug.restart']);
  Line;
  Commands(['workbench.debug.stepover', 'workbench.debug.stepinto',
    'workbench.debug.stepout', 'workbench.debug.runtocursor',
    'workbench.debug.setnext']);
  Line;
  Commands(['workbench.debug.togglebreakpoint',
    'workbench.debug.breakpointproperties', 'workbench.debug.addwatch',
    'workbench.debug.evaluate',
    'workbench.debug.ignoreexception']);
  Line;
  Commands(['workbench.build', 'workbench.rebuild', 'workbench.buildall']);
  Line;
  Open('tests', MenuTests);
  Commands(['workbench.test.all', 'workbench.test.atcursor',
    'workbench.test.selected', 'workbench.test.failed']);
  Line;
  Commands(['workbench.test.debug', 'workbench.test.stop']);
  Close;
  Line;
  Commands(['workbench.runparameters', 'workbench.runprofile',
    'workbench.deploy']);
  Close;

  Open('git', MenuGit);
  Commands(['workbench.git.changes', 'workbench.git.nextchange',
    'workbench.git.previouschange', 'workbench.git.stagechange']);
  Line;
  Commands(['workbench.git.fetch', 'workbench.git.pull',
    'workbench.git.push', 'workbench.git.branch', 'workbench.git.cancel']);
  Line;
  Commands(['workbench.git.history', 'workbench.git.filehistory',
    'workbench.git.blame']);
  Close;

  Open('tools', MenuTools);
  Commands(['workbench.toolchain', 'workbench.designerpackages',
    'workbench.restartdesigner']);
  Line;
  Commands(['workbench.keybindings', 'workbench.settings',
    'workbench.settingsfile']);
  Close;

  Open('help', MenuHelp);
  Commands(['workbench.startcenter', 'workbench.about']);
  Close;
  SetLength(Result, Count);
end;

end.
