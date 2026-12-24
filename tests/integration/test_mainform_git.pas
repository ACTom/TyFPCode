unit test_mainform_git;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_window_support;

type
  TMainFormGitTests = class(TTyCommandWindowTestCase)
  private
    FTitles: string;
    FWanted: string;
    function BranchIsShown: Boolean;
    function DifferenceIsReady: Boolean;
    function BranchIsWanted: Boolean;
    function BranchesAreRead: Boolean;
    function ChangeIsListed: Boolean;
    function DifferenceIsWanted: Boolean;
    function HistoryIsRead: Boolean;
    function BlameIsRead: Boolean;
    function FilesAreRead: Boolean;
    function IsIdle: Boolean;
    function NotificationIsShown: Boolean;
    function OnBranch: string;
    function Tabs: string;
    procedure Commit(const AName, AText, ASubject: string);
    procedure Git(const AArguments: array of string);
    procedure OpenRepository(const AText: string);
    procedure SelectChange(const APath: string);
  published
    procedure TheBarNamesTheBranch;
    procedure ADoubleClickShowsTheDifference;
    procedure ChangesAreSteppedAndStagedFromTheTab;
    procedure TheDifferenceFollowsTheFile;
    procedure ANewFileIsAllAdded;
    procedure AnotherDifferenceTakesTheSameTab;
    procedure ABranchIsCreatedAndSwitched;
    procedure UnsavedFilesAreSavedBeforeASwitch;
    procedure TheHistoryShowsWhatACommitDid;
    procedure BlameLeadsToTheCommit;
    procedure AFailureIsANotificationAndInTheOutput;
    procedure AFolderInsideARepositoryShowsItsDifferences;
    procedure ClosingAsksWhileGitWorks;
    procedure TheCommandsWorkWhileAFormIsDesigned;
    procedure PagesStayWhileTheRepositoryIsUnknown;
    procedure PagesOfAnotherRepositoryAreForgotten;
    procedure WithoutARepositoryTheCommandsSayWhy;
    procedure ClosingThePagesForgetsThem;
  end;

implementation

uses
  LCLType, tyControls.TreeView, tyControls.Edit, tyControls.ListView,
  tyfpcode.app.commandcenter, tyfpcode.app.controller,
  tyfpcode.app.editortabs, tyfpcode.app.quickpick,
  tyfpcode.app.repository, tyfpcode.build.outputchannels,
  tyfpcode.vcs.snapshot, tyfpcode.ui.quickpickframe,
  tyfpcode.ui.sourcecontrolframe,
  tyfpcode.ui.vcsdesk, test_support;

const
  Before = 'unit a;'#10#10'interface'#10#10'procedure One;'#10#10 +
    'implementation'#10#10'procedure One;'#10'begin'#10'  WriteLn(1);'#10 +
    'end;'#10#10'end.'#10;
  After = 'unit a;'#10#10'interface'#10#10'procedure Two;'#10#10 +
    'implementation'#10#10'procedure Two;'#10'begin'#10'  WriteLn(1, 2);'
    + #10'  WriteLn;'#10'end;'#10#10'end.'#10;

procedure TMainFormGitTests.Git(const AArguments: array of string);
var
  Output: UTF8String;
begin
  AssertEquals('git ' + string.Join(' ', AArguments), 0,
    RunTestGit(Root, AArguments, Output));
end;

procedure TMainFormGitTests.Commit(const AName, AText, ASubject: string);
begin
  MakeFile(AName, AText);
  Git(['add', '--', AName]);
  Git(['commit', '--quiet', '-m', ASubject]);
end;

procedure TMainFormGitTests.OpenRepository(const AText: string);
begin
  Git(['init', '--quiet', '--initial-branch=main']);
  Git(['config', 'user.name', 'Fixture']);
  Git(['config', 'user.email', 'fixture@example.invalid']);
  Git(['config', 'core.autocrlf', 'false']);
  Commit('a.pas', Before, 'first');
  Open('a.pas', AText);
  PollFor('reading the repository', @BranchIsShown);
end;

function TMainFormGitTests.OnBranch: string;
begin
  Result := (Form.FindComponent('SourceControlFrame') as
    TTySourceControlFrame).BranchButton.Caption;
end;

function TMainFormGitTests.BranchIsShown: Boolean;
begin
  Result := OnBranch <> '';
end;

function TMainFormGitTests.BranchIsWanted: Boolean;
begin
  Result := OnBranch = FWanted;
end;

function TMainFormGitTests.IsIdle: Boolean;
begin
  Result := Form.VcsDesk.Desk.Action = rpaNone;
end;

function TMainFormGitTests.BranchesAreRead: Boolean;
begin
  Result := Form.VcsDesk.Desk.BranchesKnown and
    not Form.VcsDesk.Desk.IsReading;
end;

function TMainFormGitTests.NotificationIsShown: Boolean;
begin
  Result := Length(Form.NotificationTitlesForTest) > 0;
end;

procedure TMainFormGitTests.SelectChange(const APath: string);
var
  Frame: TTySourceControlFrame;
  Node: PTyTreeNode;
  Path: string;
  Staged: Boolean;
begin
  Frame := Form.FindComponent('SourceControlFrame') as
    TTySourceControlFrame;
  Node := Frame.ChangesTree.GetFirst;
  while Assigned(Node) do
  begin
    if Frame.TryPathAt(Node, Path, Staged) and (Path = APath) then
    begin
      Frame.ChangesTree.Selected := Node;
      Exit;
    end;
    Node := Frame.ChangesTree.GetNext(Node);
  end;
end;

function TMainFormGitTests.ChangeIsListed: Boolean;
var
  Path: string;
  Staged: Boolean;
begin
  SelectChange(FWanted);
  Result := (Form.FindComponent('SourceControlFrame') as
    TTySourceControlFrame).TrySelected(Path, Staged) and (Path = FWanted);
end;

function TMainFormGitTests.DifferenceIsWanted: Boolean;
begin
  FTitles := Form.VcsDesk.DifferenceFrame.RowTexts;
  Result := FTitles = FWanted;
end;

function TMainFormGitTests.Tabs: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to Form.EditorTabs.Count - 1 do
    Result := Result + Form.EditorTabs.Caption(Index) + '|';
end;

function TMainFormGitTests.HistoryIsRead: Boolean;
begin
  Result := Length(Form.VcsDesk.HistoryFrame.Titles) > 0;
end;

function TMainFormGitTests.FilesAreRead: Boolean;
begin
  Result := Form.VcsDesk.HistoryFrame.FilesList.Items.Count > 0;
end;

function TMainFormGitTests.BlameIsRead: Boolean;
begin
  Result := Assigned(Form.VcsDesk.BlameFrame.Blamed) and
    Form.VcsDesk.BlameFrame.Blamed.Ready;
end;

procedure TMainFormGitTests.TheBarNamesTheBranch;
var
  Frame: TTySourceControlFrame;
begin
  OpenRepository(Before);
  AssertEquals('main', OnBranch);
  Frame := Form.FindComponent('SourceControlFrame') as
    TTySourceControlFrame;
  AssertTrue('the bar is there', Frame.RepositoryBar.Visible);
  AssertTrue('its buttons work', Frame.PushButton.Enabled);
  Frame.BranchButton.OnClick(Frame.BranchButton);
  AssertTrue('the branch opens the box', Form.QuickPickShowing);
  AssertEquals('with the branches', Ord(qplBranches),
    Ord(Form.QuickPickListForTest));
end;

procedure TMainFormGitTests.ADoubleClickShowsTheDifference;
var
  Frame: TTySourceControlFrame;
begin
  OpenRepository(After);
  FWanted := 'a.pas';
  PollFor('listing the change', @ChangeIsListed);
  ShowWindow;
  Run('workbench.sourcecontrol');
  Frame := Form.FindComponent('SourceControlFrame') as
    TTySourceControlFrame;
  Frame.ChangesTree.OnNodeDblClick(Frame.ChangesTree,
    Frame.ChangesTree.Selected);
  FWanted := 'procedure One;>procedure Two;|' +
    'procedure One;>procedure Two;|  WriteLn(1);>  WriteLn(1, 2);|>  ' +
    'WriteLn;|';
  PollFor('comparing the file', @DifferenceIsWanted);
  AssertEquals('it is a tab of its own', 'a.pas|a.pas (Working Tree)|',
    Tabs);
  AssertTrue('it is shown', Form.VcsDesk.DifferenceFrame.Visible);
  AssertFalse('instead of the editor', Editor.Visible);
  Picture('git-difference');
  Form.VcsDesk.DifferenceFrame.OpenButton.OnClick(nil);
  AssertTrue('Open goes back to the file', Editor.Visible);
  AssertEquals('to the line of the change', 4, Editor.Carets[0].PosY);
end;

procedure TMainFormGitTests.ChangesAreSteppedAndStagedFromTheTab;
begin
  OpenRepository(After);
  Run('workbench.git.changes');
  FWanted := 'procedure One;>procedure Two;|' +
    'procedure One;>procedure Two;|  WriteLn(1);>  WriteLn(1, 2);|>  ' +
    'WriteLn;|';
  PollFor('comparing the file', @DifferenceIsWanted);
  AssertEquals('the first change', 0, Form.VcsDesk.DifferenceFrame.Change);
  AssertFalse('none before it',
    Command('workbench.git.previouschange').Enabled);
  Press(VK_F5, [ssAlt]);
  AssertEquals('Alt+F5 goes on', 1, Form.VcsDesk.DifferenceFrame.Change);
  Run('workbench.git.stagechange');
  FWanted := 'procedure One;>procedure Two;|  WriteLn(1);>  ' +
    'WriteLn(1, 2);|>  WriteLn;|';
  PollFor('staging the change', @DifferenceIsWanted);
  Press(VK_F5, [ssAlt, ssShift]);
  AssertEquals('Shift+Alt+F5 goes back', 0,
    Form.VcsDesk.DifferenceFrame.Change);
end;

procedure TMainFormGitTests.TheDifferenceFollowsTheFile;
begin
  OpenRepository(Before);
  Run('workbench.git.changes');
  FWanted := 'There is no difference.';
  PollFor('comparing the file', @DifferenceIsWanted);
  MakeFile('a.pas', StringReplace(Before, 'WriteLn(1)', 'Halt', []));
  FWanted := '  WriteLn(1);>  Halt;|';
  PollFor('seeing the new text', @DifferenceIsWanted);
end;

procedure TMainFormGitTests.ANewFileIsAllAdded;
begin
  OpenRepository(Before);
  Open('new.pas', 'unit new;'#10'end.'#10);
  Run('workbench.git.changes');
  FWanted := '>unit new;|>end.|';
  PollFor('comparing the file', @DifferenceIsWanted);
end;

procedure TMainFormGitTests.AnotherDifferenceTakesTheSameTab;
begin
  OpenRepository(After);
  MakeFile('b.pas', 'unit b;'#10);
  Form.VcsDesk.OpenChange('a.pas', False);
  Form.VcsDesk.OpenChange('b.pas', False);
  AssertEquals('one tab for both', 'a.pas|b.pas (Working Tree)|', Tabs);
  FWanted := '>unit b;|';
  PollFor('comparing the second file', @DifferenceIsWanted);
end;

procedure TMainFormGitTests.ABranchIsCreatedAndSwitched;
begin
  OpenRepository(Before);
  Run('workbench.git.branch');
  PollFor('reading the branches', @BranchesAreRead);
  Form.Poll;
  AssertEquals('the branches', 'main|', PickTitles);
  Pick('switch:main');
  Run('workbench.git.branch');
  (Form.FindComponent('QuickPickFrame') as TTyQuickPickFrame)
    .QueryEdit.Text := 'feature/x';
  AssertEquals('a new name is offered', 'Create branch feature/x|',
    PickTitles);
  Pick('create:feature/x');
  FWanted := 'feature/x';
  PollFor('creating the branch', @BranchIsWanted);
  Form.ClickStatusItemForTest(siBranch);
  PollFor('reading the branches', @BranchesAreRead);
  Form.Poll;
  AssertTrue('both are listed: ' + PickTitles,
    Pos('main|', PickTitles) > 0);
  Pick('switch:main');
  FWanted := 'main';
  PollFor('switching back', @BranchIsWanted);
end;

procedure TMainFormGitTests.UnsavedFilesAreSavedBeforeASwitch;
begin
  OpenRepository(Before);
  Git(['branch', 'other']);
  Put(1);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  Form.Poll;
  Run('workbench.git.branch');
  PollFor('reading the branches', @BranchesAreRead);
  Form.Poll;
  Dialogs.ConfirmAnswer := False;
  Pick('switch:other');
  AssertEquals('it asks', 1, Dialogs.ConfirmPrompts);
  AssertTrue('a No leaves all as it is', IsIdle and
    Form.Controller.Document.Modified);
  Dialogs.ConfirmAnswer := True;
  Run('workbench.git.branch');
  Pick('switch:other');
  AssertFalse('a Yes saves first', Form.Controller.Document.Modified);
  FWanted := 'other';
  PollFor('switching', @BranchIsWanted);
end;

procedure TMainFormGitTests.TheHistoryShowsWhatACommitDid;
begin
  OpenRepository(Before);
  Commit('a.pas', After, 'second');
  Run('workbench.git.history');
  PollFor('reading the history', @HistoryIsRead);
  AssertEquals('the newest first', 'second,first', string.Join(',',
    Form.VcsDesk.HistoryFrame.Titles));
  PollFor('reading the files', @FilesAreRead);
  ShowWindow;
  Picture('git-history');
  AssertEquals('of the first commit in the list', 'a.pas',
    Form.VcsDesk.HistoryFrame.FilesList.Items[0].SubItems[0]);
  Form.VcsDesk.HistoryFrame.FilesList.ItemIndex := 0;
  Form.VcsDesk.HistoryFrame.FilesList.OnDblClick(nil);
  FWanted := 'procedure One;>procedure Two;|' +
    'procedure One;>procedure Two;|  WriteLn(1);>  WriteLn(1, 2);|>  ' +
    'WriteLn;|';
  PollFor('comparing the commit with the one before', @DifferenceIsWanted);
  AssertFalse('what is committed cannot be staged',
    Command('workbench.git.stagechange').Enabled);
end;

procedure TMainFormGitTests.BlameLeadsToTheCommit;
begin
  OpenRepository(Before);
  Commit('a.pas', After, 'second');
  Form.Poll;
  Put(5);
  Run('workbench.git.blame');
  PollFor('reading the lines', @BlameIsRead);
  ShowWindow;
  Picture('git-blame');
  AssertTrue('an old line: ' + Form.VcsDesk.BlameFrame.NoteAt(0),
    Pos('first', Form.VcsDesk.BlameFrame.NoteAt(0)) > 0);
  AssertTrue('a new line: ' + Form.VcsDesk.BlameFrame.NoteAt(4),
    Pos('second', Form.VcsDesk.BlameFrame.NoteAt(4)) > 0);
  Form.VcsDesk.BlameFrame.ChooseCommitAt(0);
  PollFor('reading the history of the file', @HistoryIsRead);
  Form.Poll;
  AssertEquals('its commit is chosen', 1,
    Form.VcsDesk.HistoryFrame.CommitsList.ItemIndex);
  AssertTrue('in the history of the file: ' + Tabs,
    Pos('a.pas (History)', Tabs) > 0);
end;

procedure TMainFormGitTests.AFailureIsANotificationAndInTheOutput;
begin
  OpenRepository(Before);
  Run('workbench.git.push');
  PollFor('the end of the push', @NotificationIsShown);
  AssertEquals('Push failed', Form.NotificationTitlesForTest[0]);
  Form.OutputChannels.Show(tocGit);
  AssertTrue('the commands are in the output',
    Form.OutputChannels.View(tocGit).RowCount > 0);
  AssertTrue('the next one may run',
    Command('workbench.git.push').Enabled);
end;

function TMainFormGitTests.DifferenceIsReady: Boolean;
begin
  Result := Assigned(Form.VcsDesk.DifferenceFrame.Difference) and
    Form.VcsDesk.DifferenceFrame.Difference.Ready;
end;

procedure TMainFormGitTests.AFolderInsideARepositoryShowsItsDifferences;
begin
  Git(['init', '--quiet', '--initial-branch=main']);
  Git(['config', 'user.name', 'Fixture']);
  Git(['config', 'user.email', 'fixture@example.invalid']);
  Git(['config', 'core.autocrlf', 'false']);
  ForceDirectories(Root + 'sub');
  Commit('sub/a.pas', Before, 'first');
  Open('sub' + PathDelim + 'a.pas', After);
  PollFor('reading the repository', @BranchIsShown);
  AssertTrue('the repository is the one around the folder', SameFileName(
    ExcludeTrailingPathDelimiter(Root), ExcludeTrailingPathDelimiter(
    Form.VcsDesk.Desk.Root)));
  Run('workbench.git.changes');
  PollFor('reading the difference', @DifferenceIsReady);
  AssertTrue('there is one', Length(
    Form.VcsDesk.DifferenceFrame.Difference.Comparison.Changes) > 0);
end;

procedure TMainFormGitTests.ClosingAsksWhileGitWorks;
begin
  OpenRepository(Before);
  Form.Controller.OutsideOperation := 'Pull';
  AssertTrue(Form.Controller.HasActiveOperations);
  AssertTrue('it is named', Pos('Pull',
    Form.Controller.ActiveOperationNames) > 0);
  Form.VcsDesk.OnBegun('Fetch');
  AssertEquals('what Git begins is told', 'Fetch',
    Form.Controller.OutsideOperation);
  Form.VcsDesk.OnEnded('Fetch', True, '');
  AssertEquals('and its end', '', Form.Controller.OutsideOperation);
end;

procedure TMainFormGitTests.TheCommandsWorkWhileAFormIsDesigned;
begin
  OpenRepository(Before);
  MakeFile('main.lfm', 'object Main: TMain'#10'end'#10);
  Open('main.pas', 'unit main;'#10'interface'#10'uses Forms;'#10'type'#10 +
    '  TMain = class(TForm)'#10'  end;'#10'implementation'#10 +
    '{$R *.lfm}'#10'end.'#10);
  Run('workbench.toggleform');
  AssertTrue('the form is shown', Command('workbench.toggleform').Enabled);
  Run('workbench.commandcenter');
  Form.Poll;
  AssertTrue('the history can be asked for',
    Command('workbench.git.filehistory').Enabled);
  Run('workbench.git.filehistory');
  PollFor('reading the history', @IsIdle);
end;

procedure TMainFormGitTests.PagesStayWhileTheRepositoryIsUnknown;
begin
  OpenRepository(After);
  Run('workbench.git.history');
  Form.VcsDesk.Follow(nil, '');
  AssertNotNull('the page is kept',
    Form.VcsDesk.Desk.PageOf('history:'));
  Form.VcsDesk.Poll;
end;

procedure TMainFormGitTests.PagesOfAnotherRepositoryAreForgotten;
var
  Other: TTyRepositorySnapshot;
begin
  OpenRepository(After);
  Run('workbench.git.changes');
  Run('workbench.git.history');
  Other := TTyRepositorySnapshot.Create(Root + 'other', '', '', 'main',
    False, '', '', nil, nil, nil, 0, 0, '', nil, 0);
  try
    Form.VcsDesk.Follow(Other, 'other');
    AssertNull('the difference is not shown any more',
      Form.VcsDesk.DifferenceFrame.Difference);
    AssertNull('nor the history', Form.VcsDesk.HistoryFrame.History);
    Form.VcsDesk.Poll;
  finally
    Form.VcsDesk.Follow(nil, '');
    Other.Free;
  end;
end;

procedure TMainFormGitTests.WithoutARepositoryTheCommandsSayWhy;
begin
  Open('a.pas', Before);
  AssertFalse('there are no branches to read',
    Command('workbench.git.branch').Enabled);
  AssertEquals(VcsNeedsRepository, Command('workbench.git.branch').Reason);
  AssertFalse(Command('workbench.git.push').Enabled);
  AssertEquals(VcsNeedsRepository, Command('workbench.git.push').Reason);
end;

procedure TMainFormGitTests.ClosingThePagesForgetsThem;
var
  Index: Integer;
begin
  OpenRepository(After);
  Run('workbench.git.changes');
  Run('workbench.git.history');
  Form.Poll;
  AssertEquals('a.pas|a.pas (Working Tree)|History|', Tabs);
  for Index := Form.EditorTabs.Count - 1 downto 1 do
    AssertTrue('it closes', Form.CloseTab(Index));
  Form.Poll;
  AssertNull('the history is forgotten',
    Form.VcsDesk.Desk.PageOf('history:'));
  AssertTrue('the editor is back', Editor.Visible);
end;

initialization
  RegisterTest(TMainFormGitTests);
end.
