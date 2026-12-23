unit test_mainform_session;

{$mode objfpc}{$H+}

interface

uses
  tyControls.TabSet, tyControls.HtmlLabel,
  Classes, SysUtils, Controls, fpcunit, testregistry,
  ATSynEdit, tyControls.PageControl,
  tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.core.journal, tyfpcode.core.settings, tyfpcode.core.workspace,
  tyfpcode.app.editortabs, tyfpcode.app.notifications, tyfpcode.mainform, tyfpcode.app.commands,
  tyfpcode.app.controller, tyfpcode.ui.projectsframe, tyControls.TreeView,
  test_support, test_controller;

type
  TTySessionControlAccess = class(TControl);

  TMainFormSessionTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
    function CodeEditor: TATSynEdit;
    function RecoveryHtml: string;
    function RecoveryNotificationActive: Boolean;
    function WelcomeIsActive: Boolean;
    function WriteOrphanJournal(const APath, AText: string): string;
    function WriteSource(const AName, AText: string): string;
    function AnswerDiscard(AAnswer: Boolean): TFakeAppDialogs;
    function ProjectFolder(const AName: string): string;
    function ProjectsTreeShows(const APrefix: string): Boolean;
    function SessionNotification(out ANotification: TTyNotification): Boolean;
    function WriteProject(const AFolder, AName: string): string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OpeningAFileAdoptsItsFolderAsTheWorkspace;
    procedure TheFindBarIsHiddenUntilItIsAskedFor;
    procedure NoRecoveryOverlayRemains;
    procedure OpeningAFileNotesItAsRecent;
    procedure TheWorkspaceIsAdoptedOnceAndDoesNotFollowLaterFiles;
    procedure AnOrphanedJournalShowsInWelcomeAndNotifies;
    procedure ASavedSessionReopensItsDocumentsInTheNextWorkbench;
    procedure OpeningAFileThatRestoresASessionKeepsThatFileActive;
    procedure TheWorkbenchJournalsADirtyDocumentOnItsPollTick;
    procedure ADocumentButtonSurvivesItsOwnClick;
    procedure APollTickDoesNotRebuildTheDocumentStrip;
    procedure ClosingADocumentShrinksTheStrip;
    procedure TheFindBoxStartsEmptyRatherThanShowingItsName;
    procedure FindNextAdvancesThroughTheMatches;
    procedure ARestoredSessionLeavesTheEditorOnTheActiveDocument;
    procedure RecoveringFromWelcomeFillsTheDocumentAndLeavesItDirty;
    procedure DiscardingFromWelcomeLeavesTheFileAlone;
    procedure DecliningTheDiscardKeepsTheJournalAndTheRow;
    procedure AcknowledgingTheNotificationKeepsTheJournalForNextTime;
    procedure AnOrderlyExitDropsTheJournalOfWorkTheUserDiscarded;
    procedure AnOrderlyExitKeepsAJournalTheUserHasNotActedOn;
    procedure ARestartReopensTheProjectBeforeItsDocuments;
    procedure ARestoredProjectLeavesItsClosedMainUnitClosed;
    procedure ARestartReopensTheGroupAndItsActiveProject;
    procedure AProjectThatHasGoneIsNamedAndItsDocumentsStillOpen;
    procedure OpeningAProjectNamesItInTheSessionAtOnce;
    procedure AProjectOpenedOnPurposeWinsOverTheSessionsProject;
    procedure RelaunchWaitsForABuildThatReplacedItself;
    procedure RelaunchReopensWhatBringsTheWorkspaceBack;
  end;

implementation

const
  StripSentinel = 'strip-instance-sentinel';


procedure TMainFormSessionTests.OpeningAFileThatRestoresASessionKeepsThatFileActive;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.pas', 'unit first;');
  SecondPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second file opens', FForm.OpenDocument(SecondPath));
  AssertTrue('the first is left active',
    FForm.Controller.ActivateDocument(0));
  FForm.Free;
  FForm := TMainForm.Create(nil);
  AssertTrue('opening the second restores the session',
    FForm.OpenDocument(SecondPath));
  AssertEquals('both documents are back', 2, FForm.Controller.Documents.Count);
  AssertEquals('and the file just opened is the active one',
    ExpandFileName(SecondPath), FForm.Controller.Document.Path);
end;

function TMainFormSessionTests.ProjectFolder(const AName: string): string;
var
  FailedPath: string;
  Workspace: TTyWorkspace;
begin
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-formsession-' + AName + PathDelim;
  ForceDirectories(Result);
  Workspace := TTyWorkspace.Create;
  try
    AssertTrue('the project folder opens as a workspace',
      Workspace.OpenFolder(ExcludeTrailingPathDelimiter(Result)));
    RemoveTestTree(Workspace.StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  finally
    Workspace.Free;
  end;
end;

function TMainFormSessionTests.ProjectsTreeShows(const APrefix: string): Boolean;
var
  Frame: TTyProjectsFrame;
  Index: Integer;
begin
  Frame := ChildNamed('ProjectsFrame') as TTyProjectsFrame;
  for Index := 0 to Frame.ProjectsTree.Items.Count - 1 do
    if Pos(APrefix, Frame.ProjectsTree.Items[Index].Text) = 1 then
      Exit(True);
  Result := False;
end;

function TMainFormSessionTests.SessionNotification(
  out ANotification: TTyNotification): Boolean;
var
  Index: Integer;
  Listed: TTyNotifications;
begin
  Result := False;
  ANotification := Default(TTyNotification);
  Listed := FForm.Notifications.ListNotifications;
  for Index := 0 to High(Listed) do
    if Listed[Index].Source = 'session' then
    begin
      ANotification := Listed[Index];
      Exit(True);
    end;
end;

function TMainFormSessionTests.WriteProject(const AFolder,
  AName: string): string;
begin
  ForceDirectories(AFolder);
  Result := AFolder + AName + '.lpi';
  WriteTestFile(Result, '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/><General><Title Value="' +
    AName + '"/></General><BuildModes Count="1"><Item1 Name="Default" ' +
    'Default="True"/></BuildModes><MainUnit Value="0"/><Units Count="1">' +
    '<Unit0><Filename Value="' + AName + '.lpr"/><IsPartOfProject ' +
    'Value="True"/></Unit0></Units></ProjectOptions></CONFIG>'#10);
  WriteTestFile(AFolder + AName + '.lpr',
    'program ' + AName + ';'#10'begin'#10'end.'#10);
end;

procedure TMainFormSessionTests.ARestartReopensTheProjectBeforeItsDocuments;
var
  Folder, ProjectPath, Reason, UnitPath: string;
begin
  Folder := ProjectFolder('project');
  ProjectPath := WriteProject(Folder, 'app');
  UnitPath := Folder + 'helper.pas';
  WriteTestFile(UnitPath, 'unit helper;'#10);
  AssertTrue('the project opens', FForm.OpenDocument(ProjectPath));
  AssertTrue('a unit beside it opens', FForm.OpenDocument(UnitPath));
  AssertEquals('its main unit and the unit are open', 2,
    FForm.Controller.Documents.Count);

  FForm.Free;
  FForm := TMainForm.Create(nil);

  AssertEquals('the second workbench starts without a project', '',
    FForm.Controller.ActiveProjectPath);
  AssertTrue('opening the unit restores the session',
    FForm.OpenDocument(UnitPath));
  AssertEquals('the project is open again', ExpandFileName(ProjectPath),
    FForm.Controller.ActiveProjectPath);
  FForm.Controller.LanguageAvailable(Reason);
  AssertTrue('so Pascal navigation no longer asks for a project: ' + Reason,
    Reason <> AppMessageLanguageNeedsProject);
  AssertTrue('the Projects view shows it', ProjectsTreeShows('app.lpi'));
  AssertEquals('both documents are back and no other', 2,
    FForm.Controller.Documents.Count);
  AssertEquals('and the unit just opened stays active',
    ExpandFileName(UnitPath), FForm.Controller.Document.Path);
end;

procedure TMainFormSessionTests.ARestoredProjectLeavesItsClosedMainUnitClosed;
var
  Folder, ProjectPath, UnitPath: string;
begin
  Folder := ProjectFolder('closedmain');
  ProjectPath := WriteProject(Folder, 'app');
  UnitPath := Folder + 'helper.pas';
  WriteTestFile(UnitPath, 'unit helper;'#10);
  AssertTrue('the project opens', FForm.OpenDocument(ProjectPath));
  AssertTrue('a unit beside it opens', FForm.OpenDocument(UnitPath));
  AssertTrue('the main unit is closed',
    FForm.Controller.CloseDocument(FForm.Controller.Documents.IndexOfPath(
    ExpandFileName(Folder + 'app.lpr'))));

  FForm.Free;
  FForm := TMainForm.Create(nil);

  AssertTrue('opening the unit restores the session',
    FForm.OpenDocument(UnitPath));
  AssertEquals('the project is open again', ExpandFileName(ProjectPath),
    FForm.Controller.ActiveProjectPath);
  AssertEquals('and its main unit stays closed', 1,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormSessionTests.ARestartReopensTheGroupAndItsActiveProject;
var
  Folder, GroupPath, ToolPath, UnitPath: string;
begin
  Folder := ProjectFolder('group');
  WriteProject(Folder + 'app' + PathDelim, 'app');
  ToolPath := WriteProject(Folder + 'tool' + PathDelim, 'tool');
  GroupPath := Folder + 'work.lpg';
  WriteTestFile(GroupPath, '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectGroup FileVersion="2"><Targets>' +
    '<Target FileName="app' + PathDelim + 'app.lpi"/>' +
    '<Target FileName="tool' + PathDelim + 'tool.lpi"/>' +
    '</Targets></ProjectGroup></CONFIG>'#10);
  UnitPath := Folder + 'notes.pas';
  WriteTestFile(UnitPath, 'unit notes;'#10);
  AssertTrue('the group opens', FForm.OpenDocument(GroupPath));
  AssertTrue('its second project becomes active',
    FForm.OpenDocument(ToolPath));
  AssertTrue('a unit beside the group opens', FForm.OpenDocument(UnitPath));

  FForm.Free;
  FForm := TMainForm.Create(nil);

  AssertTrue('opening the unit restores the session',
    FForm.OpenDocument(UnitPath));
  AssertEquals('the group is open again', 1, FForm.Controller.Graph.GroupCount);
  AssertEquals('it is the same group', ExpandFileName(GroupPath),
    FForm.Controller.Graph.Groups[0].Path);
  AssertEquals('and the project that was active is active again',
    ExpandFileName(ToolPath), FForm.Controller.ActiveProjectPath);
end;

procedure TMainFormSessionTests.
  AProjectThatHasGoneIsNamedAndItsDocumentsStillOpen;
var
  Folder, ProjectPath, UnitPath: string;
  Notification: TTyNotification;
begin
  Folder := ProjectFolder('gone');
  ProjectPath := WriteProject(Folder, 'app');
  UnitPath := Folder + 'helper.pas';
  WriteTestFile(UnitPath, 'unit helper;'#10);
  AssertTrue('the project opens', FForm.OpenDocument(ProjectPath));
  AssertTrue('a unit beside it opens', FForm.OpenDocument(UnitPath));

  FForm.Free;
  FForm := TMainForm.Create(nil);
  AssertTrue('the project file is removed', SysUtils.DeleteFile(ProjectPath));

  AssertTrue('opening the unit still restores the session',
    FForm.OpenDocument(UnitPath));
  AssertEquals('no project is open', '', FForm.Controller.ActiveProjectPath);
  AssertEquals('both documents are back', 2,
    FForm.Controller.Documents.Count);
  AssertTrue('a notification says the project was not restored',
    SessionNotification(Notification));
  AssertTrue('and names the missing file: ' + Notification.Detail,
    Pos(ExpandFileName(ProjectPath), Notification.Detail) > 0);
end;

procedure TMainFormSessionTests.RelaunchWaitsForABuildThatReplacedItself;
var
  Details, Titles: TStringArray;
  Index, Found: Integer;
begin
  FForm.FilterCommandCenter(CommandTitleRelaunch);
  Titles := FForm.QuickPickTitlesForTest;
  Details := FForm.QuickPickDetailsForTest;
  Found := -1;
  for Index := 0 to High(Titles) do
    if Titles[Index] = CommandTitleRelaunch then
      Found := Index;
  AssertTrue('the Command Center offers a relaunch', Found >= 0);
  AssertTrue('and says it waits for a build that replaced this TyFPCode: ' +
    Details[Found], Pos(CommandRelaunchUnavailable, Details[Found]) > 0);
  AssertFalse('nothing has been rebuilt', FForm.Controller.RelaunchAvailable);
end;

procedure TMainFormSessionTests.RelaunchReopensWhatBringsTheWorkspaceBack;
var
  Folder, ProjectPath, UnitPath: string;
begin
  AssertEquals('with nothing open there is nothing to reopen', '',
    FForm.RelaunchOpenPath);
  Folder := ProjectFolder('relaunched');
  ProjectPath := WriteProject(Folder, 'app');
  AssertTrue('the project opens', FForm.OpenDocument(ProjectPath));
  UnitPath := IncludeTrailingPathDelimiter(Folder) + 'helper.pas';
  WriteTestFile(UnitPath, 'unit helper;'#10'interface'#10'implementation'#10'end.');
  AssertTrue('a unit opens', FForm.OpenDocument(UnitPath));
  AssertEquals('the active document brings the workspace back', UnitPath,
    FForm.RelaunchOpenPath);
end;

procedure TMainFormSessionTests.OpeningAProjectNamesItInTheSessionAtOnce;
var
  Folder, ProjectPath, Saved, SessionPath: string;
begin
  Folder := ProjectFolder('named');
  ProjectPath := WriteProject(Folder, 'app');
  AssertTrue('the project opens', FForm.OpenDocument(ProjectPath));
  SessionPath := IncludeTrailingPathDelimiter(
    FForm.Workspace.StateDirectory) + 'session.cfg';
  AssertTrue('the session is on disk before the window closes',
    FileExists(SessionPath));
  Saved := string(ReadTestFile(SessionPath));
  AssertTrue('and it names the project: ' + Saved,
    Pos('project=' + ExpandFileName(ProjectPath), Saved) > 0);
end;

procedure TMainFormSessionTests.
  AProjectOpenedOnPurposeWinsOverTheSessionsProject;
var
  AppPath, Folder, ToolPath: string;
begin
  Folder := ProjectFolder('purpose');
  AppPath := WriteProject(Folder, 'app');
  ToolPath := WriteProject(Folder, 'tool');
  AssertTrue('the first project opens', FForm.OpenDocument(AppPath));

  FForm.Free;
  FForm := TMainForm.Create(nil);

  AssertTrue('the other project in the same folder opens',
    FForm.OpenDocument(ToolPath));
  AssertEquals('it stays the active project', ExpandFileName(ToolPath),
    FForm.Controller.ActiveProjectPath);
end;

procedure TMainFormSessionTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormSessionTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormSessionTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-formsession-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormSessionTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
  StateDirectory: string;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  RestoreUserSettings;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the form session temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormSessionTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

function TMainFormSessionTests.CodeEditor: TATSynEdit;
var
  I: Integer;
begin
  Result := TATSynEdit(FindOwnedComponentOfClass(FForm, TATSynEdit));
end;

function TMainFormSessionTests.RecoveryHtml: string;
begin
  Result := (FForm.WelcomeFrame.FindComponent('RecoveryLabel') as
    TTyHtmlLabel).Html;
end;

function TMainFormSessionTests.RecoveryNotificationActive: Boolean;
var
  Index: Integer;
  Listed: TTyNotifications;
begin
  Result := False;
  Listed := FForm.Notifications.ListNotifications;
  for Index := 0 to High(Listed) do
    if (Listed[Index].Source = 'recovery') and
      not Listed[Index].Acknowledged then
      Result := True;
end;

function TMainFormSessionTests.WelcomeIsActive: Boolean;
begin
  Result := (FForm.EditorTabs.Active >= 0) and
    (FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkWelcome);
end;

function TMainFormSessionTests.WriteOrphanJournal(const APath,
  AText: string): string;
var
  Journal: TTyJournal;
  Store: TTyDocumentStore;
  Workspace: TTyWorkspace;
begin
  Workspace := TTyWorkspace.Create;
  Store := TTyDocumentStore.Create;
  try
    AssertTrue('the workspace opens for the file',
      Workspace.OpenForFile(APath));
    Result := Workspace.StateDirectory;
    Journal := TTyJournal.Create(Result);
    try
      Store.Open(APath);
      Store[0].ReplaceText(UnicodeString(AText));
      Journal.NoteDocument(Store[0]);
      Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
    finally
      Journal.Free;
    end;
    AssertEquals('the interrupted process left one journal behind', 1,
      Length(TTyJournalScan.Scan(Result)));
  finally
    Store.Free;
    Workspace.Free;
  end;
end;

function TMainFormSessionTests.WriteSource(const AName,
  AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMainFormSessionTests.OpeningAFileAdoptsItsFolderAsTheWorkspace;
var
  Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertFalse('no workspace before anything is opened',
    FForm.Workspace.IsOpen);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertTrue('the workspace is now open', FForm.Workspace.IsOpen);
  AssertEquals('and it is the containing folder',
    IncludeTrailingPathDelimiter(ExpandFileName(FRoot)),
    FForm.Workspace.Root);
end;

procedure TMainFormSessionTests.
  TheWorkspaceIsAdoptedOnceAndDoesNotFollowLaterFiles;
var
  Nested, NestedPath, Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  Nested := IncludeTrailingPathDelimiter(FRoot) + 'nested';
  AssertTrue('create a nested folder', ForceDirectories(Nested));
  NestedPath := IncludeTrailingPathDelimiter(Nested) + 'second.pas';
  WriteTestFile(NestedPath, 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(Path));
  AssertTrue('the nested file opens', FForm.OpenDocument(NestedPath));
  AssertEquals('the workspace is still the first folder',
    IncludeTrailingPathDelimiter(ExpandFileName(FRoot)),
    FForm.Workspace.Root);
  AssertEquals('and both documents are open', 2,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormSessionTests.
  AnOrphanedJournalShowsInWelcomeAndNotifies;
var
  Journal: TTyJournal;
  Path: string;
  Store: TTyDocumentStore;
  Workspace: TTyWorkspace;
begin
  Path := WriteSource('first.pas', 'unit first;');
  Workspace := TTyWorkspace.Create;
  Store := TTyDocumentStore.Create;
  try
    AssertTrue('the workspace opens for the file',
      Workspace.OpenForFile(Path));
    Journal := TTyJournal.Create(Workspace.StateDirectory);
    try
      Store.Open(Path);
      Store[0].ReplaceText(UnicodeString('unit first edited;'));
      Journal.NoteDocument(Store[0]);
      Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
    finally
      Journal.Free;
    end;
    AssertEquals('the interrupted process left one journal behind', 1,
      Length(TTyJournalScan.Scan(Workspace.StateDirectory)));
  finally
    Store.Free;
    Workspace.Free;
  end;

  AssertEquals('Welcome offers nothing before a workspace is adopted', '',
    RecoveryHtml);
  AssertFalse('and nothing is posted', RecoveryNotificationActive);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertTrue('adopting the workspace puts a Recover section in Welcome',
    Pos('first.pas', RecoveryHtml) > 0);
  AssertTrue('it links Recover for the document',
    Pos('tyfpcode:recover/0', RecoveryHtml) > 0);
  AssertTrue('Welcome is the active tab though a file is open',
    WelcomeIsActive);
  AssertTrue('the data loss notification is posted', RecoveryNotificationActive);
  AssertEquals('with the number of files in its detail',
    '1 files from an earlier session',
    FForm.Notifications.ListNotifications[0].Detail);
end;

procedure TMainFormSessionTests.
  ASavedSessionReopensItsDocumentsInTheNextWorkbench;
var
  FailedPath, FirstPath, SecondPath, StateDirectory: string;
begin
  FirstPath := WriteSource('first.pas', 'unit first;');
  SecondPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second file opens', FForm.OpenDocument(SecondPath));
  AssertEquals('both are open in the first workbench', 2,
    FForm.Controller.Documents.Count);
  AssertTrue('switching back to the first makes it active',
    FForm.Controller.ActivateDocument(0));
  StateDirectory := FForm.Workspace.StateDirectory;

  FForm.Free;
  FForm := TMainForm.Create(nil);

  AssertEquals('the second workbench starts empty', 0,
    FForm.Controller.Documents.Count);
  AssertTrue('opening one of them restores the session',
    FForm.OpenDocument(FirstPath));
  AssertEquals('both documents are open again', 2,
    FForm.Controller.Documents.Count);
  AssertEquals('and the second one came back with them',
    ExpandFileName(SecondPath), FForm.Controller.Documents[1].Path);
  AssertEquals('the restored workspace is the same one', StateDirectory,
    FForm.Workspace.StateDirectory);
  AssertEquals('and the document that was active when it closed is active',
    0, FForm.Controller.Documents.ActiveIndex);
  AssertEquals('which is the first one', ExpandFileName(FirstPath),
    FForm.Controller.Document.Path);
  RemoveTestTree(StateDirectory,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
end;

procedure TMainFormSessionTests.TheWorkbenchJournalsADirtyDocumentOnItsPollTick;
var
  Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  FForm.Controller.Document.ReplaceText(UnicodeString('unit first edited;'));
  FForm.Poll;
  AssertEquals('the debounce holds the first tick back', 0,
    Length(TTyJournalScan.Scan(FForm.Workspace.StateDirectory)));
  Sleep(JournalDebounceMs + 100);
  FForm.Poll;
  AssertEquals('a later tick writes the journal', 1,
    Length(TTyJournalScan.Scan(FForm.Workspace.StateDirectory)));
end;

procedure TMainFormSessionTests.ADocumentButtonSurvivesItsOwnClick;
var
  DocumentPages: TTyTabSet;
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.pas', 'unit first;');
  SecondPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second file opens', FForm.OpenDocument(SecondPath));
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  DocumentPages.TabIndex := 0;
  FForm.Poll;
  AssertEquals('selecting the first page activates its document', 0,
    FForm.Controller.Documents.ActiveIndex);
end;

procedure TMainFormSessionTests.APollTickDoesNotRebuildTheDocumentStrip;
var
  DocumentPages: TTyTabSet;
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.pas', 'unit first;');
  SecondPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second file opens', FForm.OpenDocument(SecondPath));
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  FForm.Poll;
  FForm.Poll;
  AssertEquals('a poll tick keeps both document pages', 2,
    DocumentPages.Tabs.Count);
  AssertEquals('and the captions still name their documents', 'second.pas',
    DocumentPages.Tabs[1]);
end;

procedure TMainFormSessionTests.ClosingADocumentShrinksTheStrip;
var
  DocumentPages: TTyTabSet;
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.pas', 'unit first;');
  SecondPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second file opens', FForm.OpenDocument(SecondPath));
  DocumentPages := ChildNamed('DocumentTabs') as TTyTabSet;
  AssertEquals('both pages are present', 2, DocumentPages.Tabs.Count);
  AssertTrue('the second document closes',
    FForm.Controller.CloseDocument(1));
  FForm.RefreshDocumentStrip;
  AssertEquals('the surviving page stays', 1, DocumentPages.Tabs.Count);
  AssertEquals('and names the surviving document', 'first.pas',
    DocumentPages.Tabs[0]);
end;

procedure TMainFormSessionTests.TheFindBoxStartsEmptyRatherThanShowingItsName;
begin
  AssertEquals('the find box is not pre-filled with its own component name',
    '', TTySessionControlAccess(ChildNamed('FindEdit')).Text);
end;

procedure TMainFormSessionTests.FindNextAdvancesThroughTheMatches;
var
  Editor: TATSynEdit;
  First, Second: Integer;
  Path: string;
begin
  Path := WriteSource('many.pas',
    'unit many;'#13#10 +
    'begin'#13#10 +
    '  WriteLn(1);'#13#10 +
    '  WriteLn(2);'#13#10 +
    '  WriteLn(3);'#13#10 +
    'end.'#13#10);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  Editor := CodeEditor;
  AssertNotNull('the workbench has a code editor', Editor);
  TTySessionControlAccess(ChildNamed('FindEdit')).Text := 'WriteLn';
  TTySessionControlAccess(ChildNamed('FindNextButton')).Click;
  First := Editor.Carets[0].PosY;
  TTySessionControlAccess(ChildNamed('FindNextButton')).Click;
  Second := Editor.Carets[0].PosY;
  AssertTrue('the second Next advances past the first match',
    Second > First);
end;

procedure TMainFormSessionTests.
  ARestoredSessionLeavesTheEditorOnTheActiveDocument;
var
  FailedPath, FirstPath, SecondPath, StateDirectory: string;
begin
  FirstPath := WriteSource('first.pas', 'unit first;');
  SecondPath := WriteSource('second.pas', 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second file opens', FForm.OpenDocument(SecondPath));
  AssertTrue('the first document activates through the controller',
    FForm.Controller.ActivateDocument(0));
  AssertEquals('the first document is the active one when it closes', 0,
    FForm.Controller.Documents.ActiveIndex);
  StateDirectory := FForm.Workspace.StateDirectory;

  FForm.Free;
  FForm := TMainForm.Create(nil);

  AssertTrue('the second file opens in the next workbench',
    FForm.OpenDocument(SecondPath));
  AssertEquals('the session restored both documents', 2,
    FForm.Controller.Documents.Count);
  AssertEquals('and kept the file just opened active',
    ExpandFileName(SecondPath), FForm.Controller.Document.Path);
  AssertNotNull('the workbench has a code editor', CodeEditor);
  AssertTrue('the code view shows the document every command acts on',
    CodeEditor.Text = FForm.Controller.Document.Text);
  RemoveTestTree(StateDirectory,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
end;

procedure TMainFormSessionTests.
  RecoveringFromWelcomeFillsTheDocumentAndLeavesItDirty;
var
  OnDisk: RawByteString;
  Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  WriteOrphanJournal(Path, 'unit first; { unsaved }');
  OnDisk := ReadTestFile(Path);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertTrue('Welcome offers recovery', Pos('tyfpcode:recover/0', RecoveryHtml) > 0);
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:recover/0');
  FForm.Poll;
  AssertEquals('the section goes away once nothing needs action', '',
    RecoveryHtml);
  AssertFalse('and so does the notification', RecoveryNotificationActive);
  AssertTrue('the document holds the unsaved text',
    Pos(UnicodeString('{ unsaved }'), FForm.Controller.Document.Text) > 0);
  AssertTrue('and is left dirty for the user to save',
    FForm.Controller.Document.Modified);
  AssertEquals('the file on disk is untouched until they do',
    string(OnDisk), string(ReadTestFile(Path)));
end;

function TMainFormSessionTests.AnswerDiscard(
  AAnswer: Boolean): TFakeAppDialogs;
begin
  Result := TFakeAppDialogs.Create;
  Result.ConfirmAnswer := AAnswer;
  FForm.SetDialogsForTest(Result);
end;

procedure TMainFormSessionTests.DiscardingFromWelcomeLeavesTheFileAlone;
var
  OnDisk: RawByteString;
  Path, StateDirectory: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  StateDirectory := WriteOrphanJournal(Path, 'unit first; { unsaved }');
  OnDisk := ReadTestFile(Path);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AnswerDiscard(True);
  AssertTrue('Welcome offers recovery', Pos('tyfpcode:discard-recovery/0', RecoveryHtml) > 0);
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:discard-recovery/0');
  FForm.Poll;
  AssertEquals('the section goes away', '', RecoveryHtml);
  AssertEquals('the journal is gone', 0,
    Length(TTyJournalScan.Scan(StateDirectory)));
  AssertFalse('the open document was not touched',
    FForm.Controller.Document.Modified);
  AssertEquals('and neither was the file on disk', string(OnDisk),
    string(ReadTestFile(Path)));
end;

procedure TMainFormSessionTests.DecliningTheDiscardKeepsTheJournalAndTheRow;
var
  Dialogs: TFakeAppDialogs;
  Path, StateDirectory: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  StateDirectory := WriteOrphanJournal(Path, 'unit first; { unsaved }');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  Dialogs := AnswerDiscard(False);
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:discard-recovery/0');
  FForm.Poll;
  AssertEquals('answering No keeps the journal', 1,
    Length(TTyJournalScan.Scan(StateDirectory)));
  AssertTrue('and the row', Pos('tyfpcode:discard-recovery/0',
    RecoveryHtml) > 0);
  AssertEquals('Discard asked once', 1, Dialogs.ConfirmPrompts);
  AssertTrue('the question names the document: ' + Dialogs.ConfirmQuestion,
    Pos('first.pas', Dialogs.ConfirmQuestion) > 0);
end;

procedure TMainFormSessionTests.
  AcknowledgingTheNotificationKeepsTheJournalForNextTime;
var
  Path, StateDirectory: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  StateDirectory := WriteOrphanJournal(Path, 'unit first; { unsaved }');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertTrue('the notification is up', RecoveryNotificationActive);
  FForm.Notifications.Acknowledge(FForm.Notifications.ListNotifications[0].Id);
  FForm.Poll;
  AssertFalse('acknowledging retires it', RecoveryNotificationActive);
  AssertEquals('but decides nothing, so the journal survives', 1,
    Length(TTyJournalScan.Scan(StateDirectory)));
end;

procedure TMainFormSessionTests.
  AnOrderlyExitDropsTheJournalOfWorkTheUserDiscarded;
var
  FailedPath, Path, StateDirectory: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Controller.Document.ReplaceText(UnicodeString('unit first edited;'));
  FForm.Poll;
  Sleep(JournalDebounceMs + 100);
  FForm.Poll;
  AssertEquals('the unsaved edit is journalled', 1,
    Length(TTyJournalScan.Scan(StateDirectory)));
  AssertTrue('and the document is still modified',
    FForm.Controller.Document.Modified);

  FForm.Free;
  FForm := nil;

  AssertEquals('an orderly exit takes the journal with it', 0,
    Length(TTyJournalScan.Scan(StateDirectory)));
  RemoveTestTree(StateDirectory,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormSessionTests.
  AnOrderlyExitKeepsAJournalTheUserHasNotActedOn;
var
  FailedPath, Path, StateDirectory: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  StateDirectory := WriteOrphanJournal(Path, 'unit first; { unsaved }');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertTrue('the notification is up', RecoveryNotificationActive);
  FForm.Notifications.Acknowledge(FForm.Notifications.ListNotifications[0].Id);
  FForm.Poll;
  AssertFalse('the document was left alone',
    FForm.Controller.Document.Modified);

  FForm.Free;
  FForm := nil;

  AssertEquals('work the user has not decided about survives the exit', 1,
    Length(TTyJournalScan.Scan(StateDirectory)));
  RemoveTestTree(StateDirectory,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormSessionTests.TheFindBarIsHiddenUntilItIsAskedFor;
var
  Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertFalse('the find bar starts hidden',
    ChildNamed('FindBar').Visible);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertFalse('opening a file does not show it',
    ChildNamed('FindBar').Visible);
  FForm.ToggleFindForTest;
  AssertTrue('the find menu shows it', ChildNamed('FindBar').Visible);
  FForm.ToggleFindForTest;
  AssertFalse('and toggles it back off', ChildNamed('FindBar').Visible);
end;

procedure TMainFormSessionTests.NoRecoveryOverlayRemains;
begin
  AssertNull('the overlay panel is gone',
    FindOwnedComponent(FForm, 'RecoveryHost'));
  AssertNull('its memo is gone', FindOwnedComponent(FForm, 'RecoveryMemo'));
  AssertNull('its Recover button is gone',
    FindOwnedComponent(FForm, 'RecoverButton'));
  AssertNull('its Discard button is gone',
    FindOwnedComponent(FForm, 'DiscardRecoveryButton'));
  AssertNull('and its Not Now button',
    FindOwnedComponent(FForm, 'DismissRecoveryButton'));
  AssertEquals('a clean launch offers nothing in Welcome', '', RecoveryHtml);
  AssertFalse('and posts nothing', RecoveryNotificationActive);
end;

procedure TMainFormSessionTests.OpeningAFileNotesItAsRecent;
var
  Path: string;
  Recent: TStringList;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  Recent := FForm.Settings.RecentFiles;
  try
    AssertTrue('the opened file is remembered', Recent.Count > 0);
    AssertEquals('and it is the newest', ExpandFileName(Path), Recent[0]);
  finally
    Recent.Free;
  end;
end;

initialization
  RegisterTest(TMainFormSessionTests);

end.
