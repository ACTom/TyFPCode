unit test_repositorydesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.repository,
  test_support;

type
  TRepositoryDeskTests = class(TTestCase)
  private
    FAction: TTyRepositoryAction;
    FDesk: TTyRepositoryDesk;
    FDone: Integer;
    FFolder: string;
    FSucceeded: Boolean;
    FText: string;
    FTold: string;
    function Git(const ARoot: string;
      const AArguments: array of string): string;
    function Clone_(const AName: string): string;
    function Compared(ADifference: TTyDifference): string;
    function Indexed(const APath: string): string;
    function ReadPage(const ASpec: TTyDifferenceSpec): TTyDifference;
    procedure MakeTemplate;
    procedure AwaitAction;
    procedure AwaitReading;
    procedure Commit(const ARoot, AName, AText, ASubject: string);
    procedure NoteDone(AAction: TTyRepositoryAction; ASucceeded: Boolean;
      const AText: string);
    procedure NoteText(const AText: string);
    procedure WriteWork(const AName, AText: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FetchAndPullBringTheWorkOfOthers;
    procedure APushSetsTheUpstreamOfANewBranch;
    procedure ARefusedPushSaysWhy;
    procedure WithoutARemoteThereIsNothingToPushTo;
    procedure BranchesAreListedSwitchedAndCreated;
    procedure ANameGitRefusesIsNoBranch;
    procedure ARemoteBranchIsFollowed;
    procedure OneActionAtATime;
    procedure ADifferenceComparesIndexAndFile;
    procedure ADifferenceFollowsTheRepository;
    procedure NewDeletedAndRenamedFilesAreCompared;
    procedure OneChangeIsStagedAndUnstaged;
    procedure StagingKeepsTheLineEndsOfTheRepository;
    procedure AFileThatIsNoTextIsNotStagedByChanges;
    procedure StagingKeepsLineEndsThatAreInTheIndex;
    procedure TheHistoryOfAFileHasPagesToo;
    procedure BeforeTheFirstCommitThereIsNothingOnTheLeft;
    procedure AClosedPageStopsItsQuestion;
    procedure AnIndexThatMovedIsNotOverwritten;
    procedure ADeletedAndANewFileAreStagedWhole;
    procedure TheHistoryIsReadInPages;
    procedure TheHistoryOfAFileFollowsItsRename;
    procedure ACommitNamesItsFiles;
    procedure BlameNamesTheCommitOfEachLine;
    procedure SecretsAreNotShown;
  end;

implementation

uses
  tyfpcode.core.process, tyfpcode.vcs.comparison, tyfpcode.vcs.gitlog,
  tyfpcode.vcs.gitrunner;

const
  WaitMs = QWord(30000);

var
  Template: string = '';

procedure CopyTree(const ASource, ATarget: string);
var
  Info: TSearchRec;
begin
  ForceDirectories(ATarget);
  if FindFirst(ASource + PathDelim + '*', faAnyFile, Info) <> 0 then
    Exit;
  repeat
    if (Info.Name = '.') or (Info.Name = '..') then
      Continue;
    if (Info.Attr and faDirectory) <> 0 then
      CopyTree(ASource + PathDelim + Info.Name, ATarget + PathDelim +
        Info.Name)
    else
      CopyTestFile(ASource + PathDelim + Info.Name, ATarget + PathDelim +
        Info.Name);
  until FindNext(Info) <> 0;
  FindClose(Info);
end;

procedure TRepositoryDeskTests.MakeTemplate;
begin
  Template := CreateTestDirectory('repotemplate');
  FFolder := IncludeTrailingPathDelimiter(Template);
  Git(FFolder, ['init', '--bare', '--initial-branch=main', 'remote.git']);
  Commit(Clone_('mine'), 'a.pas',
    'one'#10'two'#10'three'#10'four'#10'five'#10, 'first');
  Git(FFolder + 'mine', ['push', '--set-upstream', 'origin', 'main']);
end;

procedure TRepositoryDeskTests.SetUp;
begin
  if Template = '' then
    MakeTemplate;
  FFolder := IncludeTrailingPathDelimiter(CreateTestDirectory('repodesk'));
  CopyTree(Template, ExcludeTrailingPathDelimiter(FFolder));
  Git(FFolder + 'mine', ['remote', 'set-url', 'origin', FFolder +
    'remote.git']);
  FDesk := TTyRepositoryDesk.Create(TTyProcessTreeFactory.Create,
    FileSearch('git.exe', SysUtils.GetEnvironmentVariable('PATH')));
  FDesk.OnDone := @NoteDone;
  FDesk.OnText := @NoteText;
  FDesk.Root := FFolder + 'mine';
end;

procedure TRepositoryDeskTests.TearDown;
var
  Reason: string;
begin
  FreeAndNil(FDesk);
  AssertTrue('the test tree is removed: ' + Reason,
    RemoveTestTree(FFolder, GetTickCount64 + 10000, Reason));
end;

function TRepositoryDeskTests.Git(const ARoot: string;
  const AArguments: array of string): string;
var
  Output: UTF8String;
begin
  AssertEquals('git ' + string.Join(' ', AArguments), 0,
    RunTestGit(ARoot, AArguments, Output));
  Result := Trim(Output);
end;

function TRepositoryDeskTests.Clone_(const AName: string): string;
begin
  Git(FFolder, ['clone', '--quiet', 'remote.git', AName]);
  Result := FFolder + AName;
  Git(Result, ['config', 'user.name', 'Fixture ' + AName]);
  Git(Result, ['config', 'user.email', AName + '@example.invalid']);
  Git(Result, ['config', 'core.autocrlf', 'false']);
  Git(Result, ['config', 'commit.gpgsign', 'false']);
end;

procedure TRepositoryDeskTests.WriteWork(const AName, AText: string);
begin
  ForceDirectories(ExtractFileDir(FDesk.FullPath(AName)));
  WriteTestFile(FDesk.FullPath(AName), AText);
end;

procedure TRepositoryDeskTests.Commit(const ARoot, AName, AText,
  ASubject: string);
begin
  WriteTestFile(IncludeTrailingPathDelimiter(ARoot) + AName, AText);
  Git(ARoot, ['add', '--', AName]);
  Git(ARoot, ['commit', '--quiet', '-m', ASubject]);
end;

procedure TRepositoryDeskTests.NoteDone(AAction: TTyRepositoryAction;
  ASucceeded: Boolean; const AText: string);
begin
  Inc(FDone);
  FAction := AAction;
  FSucceeded := ASucceeded;
  FText := AText;
end;

procedure TRepositoryDeskTests.NoteText(const AText: string);
begin
  FTold := FTold + AText + #10;
end;

procedure TRepositoryDeskTests.AwaitAction;
var
  Since: QWord;
begin
  Since := GetTickCount64;
  FDone := 0;
  while (FDone = 0) and (GetTickCount64 < Since + WaitMs) do
  begin
    FDesk.Poll;
    Sleep(2);
  end;
  AssertEquals('the action ends once', 1, FDone);
end;

procedure TRepositoryDeskTests.AwaitReading;
var
  Since: QWord;
begin
  Since := GetTickCount64;
  repeat
    FDesk.Poll;
    Sleep(2);
  until not FDesk.IsReading or (GetTickCount64 > Since + WaitMs);
  AssertFalse('the reading ends', FDesk.IsReading);
end;

function TRepositoryDeskTests.ReadPage(
  const ASpec: TTyDifferenceSpec): TTyDifference;
begin
  Result := FDesk.OpenDifference(ASpec);
  AwaitReading;
  AssertEquals('it can be read', '', Result.Failure);
  AssertTrue('it is ready', Result.Ready);
end;

function TRepositoryDeskTests.Compared(ADifference: TTyDifference): string;
var
  Row: TTyComparedRow;
begin
  Result := '';
  for Row in ADifference.Comparison.Rows do
    if Row.Change <> NoChange then
      Result := Result + Format('%s>%s ', [
        UTF8Encode(LineText(ADifference.Comparison.Left, Row.Left)),
        UTF8Encode(LineText(ADifference.Comparison.Right, Row.Right))]);
  Result := Trim(Result);
end;

function TRepositoryDeskTests.Indexed(const APath: string): string;
var
  Output: UTF8String;
begin
  RunTestGit(FDesk.Root, ['cat-file', 'blob', ':' + APath], Output);
  Result := Output;
end;

procedure TRepositoryDeskTests.FetchAndPullBringTheWorkOfOthers;
var
  Other: string;
begin
  Other := Clone_('other');
  Commit(Other, 'b.pas', 'b'#10, 'from the other');
  Git(Other, ['push']);
  AssertTrue('a fetch begins', FDesk.Fetch);
  AwaitAction;
  AssertTrue('it succeeds: ' + FText, FSucceeded);
  AssertEquals('and is told', Ord(rpaFetch), Ord(FAction));
  AssertEquals('it changes no file', '1', Git(FDesk.Root, ['rev-list',
    '--count', 'HEAD..@{upstream}']));
  AssertTrue('the command is shown', Pos('> git fetch', FTold) > 0);
  AssertTrue('a pull begins', FDesk.Pull);
  AwaitAction;
  AssertTrue('it succeeds: ' + FText, FSucceeded);
  AssertTrue('the file is there', FileExists(FDesk.FullPath('b.pas')));
end;

procedure TRepositoryDeskTests.APushSetsTheUpstreamOfANewBranch;
begin
  AssertTrue(FDesk.CreateBranch('feature/x'));
  AwaitAction;
  AssertTrue('the branch is made: ' + FText, FSucceeded);
  Commit(FDesk.Root, 'c.pas', 'c'#10, 'on the branch');
  AssertTrue(FDesk.Push);
  AwaitAction;
  AssertTrue('the push succeeds: ' + FText, FSucceeded);
  AssertEquals('it has an upstream', 'origin/feature/x', Git(FDesk.Root,
    ['rev-parse', '--abbrev-ref', '@{upstream}']));
  Commit(FDesk.Root, 'c.pas', 'cc'#10, 'again');
  AssertTrue(FDesk.Push);
  AwaitAction;
  AssertTrue('the next push succeeds too: ' + FText, FSucceeded);
  AssertEquals('all is pushed', '0', Git(FDesk.Root, ['rev-list', '--count',
    '@{upstream}..HEAD']));
end;

procedure TRepositoryDeskTests.ARefusedPushSaysWhy;
var
  Other: string;
begin
  Other := Clone_('other');
  Commit(Other, 'b.pas', 'b'#10, 'from the other');
  Git(Other, ['push']);
  Commit(FDesk.Root, 'c.pas', 'c'#10, 'mine');
  AssertTrue(FDesk.Push);
  AwaitAction;
  AssertFalse('it is refused', FSucceeded);
  AssertTrue('with a sentence of Git: ' + FText, FText <> '');
  AssertEquals('of one line', 0, Pos(#10, FText));
end;

procedure TRepositoryDeskTests.WithoutARemoteThereIsNothingToPushTo;
begin
  Git(FDesk.Root, ['remote', 'remove', 'origin']);
  AssertTrue(FDesk.Push);
  AwaitAction;
  AssertFalse(FSucceeded);
  AssertEquals(RepositoryNoRemote, FText);
end;

procedure TRepositoryDeskTests.BranchesAreListedSwitchedAndCreated;
var
  Branch: TTyBranch;
  Names: string;
begin
  Git(FDesk.Root, ['branch', 'other']);
  FDesk.AskBranches;
  AwaitReading;
  Names := '';
  for Branch in FDesk.Branches do
  begin
    Names := Names + Branch.Name;
    if Branch.Current then
      Names := Names + '*';
    Names := Names + ' ';
  end;
  AssertEquals('local and remote ones', 'main* other origin/main ', Names);
  AssertEquals('main has an upstream', 'origin/main',
    FDesk.Branches[0].Upstream);
  AssertEquals('and its last commit', 'first', FDesk.Branches[0].Subject);
  AssertTrue(FDesk.SwitchTo(FDesk.Branches[1]));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('other', Git(FDesk.Root, ['branch', '--show-current']));
  AwaitReading;
  AssertTrue('the list is read again', FDesk.Branches[1].Current);
end;

procedure TRepositoryDeskTests.ANameGitRefusesIsNoBranch;
var
  Name: string;
  Output: UTF8String;
begin
  for Name in TStringArray.Create('main', 'feature/one-2', 'v1.0', '-x',
    '/x', 'x/', '.x', 'x.', 'a..b', 'a//b', 'a/.b', 'a@{b', 'x.lock',
    'a b', 'a~b', 'a^b', 'a:b', 'a?b', 'a*b', 'a[b', 'a\b') do
    AssertEquals('Git and the window agree about ' + Name,
      RunTestGit(FDesk.Root, ['check-ref-format', '--branch', Name],
      Output) = 0, IsBranchName(Name));
  AssertFalse('short for the last commit', IsBranchName('@'));
end;

procedure TRepositoryDeskTests.ARemoteBranchIsFollowed;
var
  Branch: TTyBranch;
  Other: string;
begin
  Other := Clone_('other');
  Git(Other, ['switch', '--quiet', '--create', 'theirs']);
  Commit(Other, 'b.pas', 'b'#10, 'on theirs');
  Git(Other, ['push', '--set-upstream', 'origin', 'theirs']);
  AssertTrue(FDesk.Fetch);
  AwaitAction;
  FDesk.AskBranches;
  AwaitReading;
  for Branch in FDesk.Branches do
    if Branch.Name = 'origin/theirs' then
      AssertTrue(FDesk.SwitchTo(Branch));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('a branch of its own', 'theirs', Git(FDesk.Root, ['branch',
    '--show-current']));
  AssertEquals('that follows it', 'origin/theirs', Git(FDesk.Root,
    ['rev-parse', '--abbrev-ref', '@{upstream}']));
end;

procedure TRepositoryDeskTests.OneActionAtATime;
begin
  AssertTrue(FDesk.Fetch);
  AssertFalse('no second one', FDesk.Pull);
  FDesk.Poll;
  FDesk.Cancel;
  AwaitAction;
  AssertFalse('it was cancelled', FSucceeded);
  AssertEquals(GitCancelledText, FText);
  AssertTrue('then the next may begin', FDesk.Fetch);
  AwaitAction;
  AssertTrue(FText, FSucceeded);
end;

procedure TRepositoryDeskTests.ADifferenceComparesIndexAndFile;
var
  Page: TTyDifference;
begin
  WriteWork('a.pas', 'one'#13#10'2'#13#10'three'#13#10'four'#13#10 +
    'five'#13#10'six'#13#10);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionIndex,
    RevisionWorkingTree));
  AssertEquals('the changed lines', 'two>2 >six', Compared(Page));
  AssertTrue('other line ends are no change, but known',
    Page.Comparison.LineEndsDiffer);
  AssertEquals('a.pas (Working Tree)', Page.Title);
  AssertTrue('its changes can be staged', Page.CanStage);
  AssertFalse('not unstaged', Page.CanUnstage);
  Git(FDesk.Root, ['add', 'a.pas']);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionHead, RevisionIndex));
  AssertEquals('what is staged', 'two>2 >six', Compared(Page));
  AssertTrue('can be unstaged', Page.CanUnstage);
end;

procedure TRepositoryDeskTests.ADifferenceFollowsTheRepository;
var
  Page: TTyDifference;
  Revision: QWord;
begin
  FDesk.Follow('first');
  WriteWork('a.pas', 'one'#10'2'#10'three'#10'four'#10'five'#10);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionIndex,
    RevisionWorkingTree));
  Revision := Page.Revision;
  FDesk.Follow('second');
  AwaitReading;
  AssertEquals('the same is not shown again', Revision, Page.Revision);
  WriteWork('a.pas', 'one'#10'two'#10'3'#10'four'#10'five'#10);
  FDesk.Follow('third');
  AwaitReading;
  AssertEquals('a change is', 'three>3', Compared(Page));
end;

procedure TRepositoryDeskTests.NewDeletedAndRenamedFilesAreCompared;
begin
  WriteWork('new.pas', 'n'#10);
  AssertEquals('a new file', '>n', Compared(ReadPage(DifferenceSpec(
    'new.pas', RevisionIndex, RevisionWorkingTree))));
  DeleteFile(FDesk.FullPath('a.pas'));
  AssertEquals('a deleted one', 'one> two> three> four> five>', Compared(
    ReadPage(DifferenceSpec('a.pas', RevisionIndex, RevisionWorkingTree))));
  Git(FDesk.Root, ['checkout', '--', 'a.pas']);
  Git(FDesk.Root, ['mv', 'a.pas', 'z.pas']);
  AssertEquals('a renamed one is compared with its old name', '',
    Compared(ReadPage(DifferenceSpec('z.pas', RevisionHead, RevisionIndex,
    'a.pas'))));
end;

procedure TRepositoryDeskTests.OneChangeIsStagedAndUnstaged;
var
  Page: TTyDifference;
begin
  WriteWork('a.pas', 'one'#10'2'#10'three'#10'four'#10'5'#10);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionIndex,
    RevisionWorkingTree));
  AssertTrue('the second change', FDesk.StageChange(Page, 1));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('just that is in the index',
    'one'#10'two'#10'three'#10'four'#10'5'#10, Indexed('a.pas'));
  Page := ReadPage(DifferenceSpec('a.pas', RevisionHead, RevisionIndex));
  AssertTrue(FDesk.UnstageChange(Page, 0));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('and out again',
    'one'#10'two'#10'three'#10'four'#10'five'#10, Indexed('a.pas'));
  AssertEquals('the file was not touched',
    'one'#10'2'#10'three'#10'four'#10'5'#10,
    ReadTestFile(FDesk.FullPath('a.pas')));
end;

procedure TRepositoryDeskTests.StagingKeepsTheLineEndsOfTheRepository;
var
  Page: TTyDifference;
begin
  Git(FDesk.Root, ['config', 'core.autocrlf', 'true']);
  WriteWork('a.pas', 'one'#13#10'2'#13#10'three'#13#10'four'#13#10 +
    '5'#13#10);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionIndex,
    RevisionWorkingTree));
  AssertTrue(FDesk.StageChange(Page, 0));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('no CR comes in',
    'one'#10'2'#10'three'#10'four'#10'five'#10, Indexed('a.pas'));
end;

procedure TRepositoryDeskTests.AFileThatIsNoTextIsNotStagedByChanges;
var
  Page: TTyDifference;
begin
  WriteWork('a.pas', 'one'#0'two'#10);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionIndex,
    RevisionWorkingTree));
  AssertFalse('there is no line to take', Page.CanStage);
  AssertFalse(FDesk.StageChange(Page, 0));
  Git(FDesk.Root, ['add', '--', 'a.pas']);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionHead, RevisionIndex));
  AssertFalse('nor to take back', Page.CanUnstage);
end;

procedure TRepositoryDeskTests.StagingKeepsLineEndsThatAreInTheIndex;
var
  Page: TTyDifference;
begin
  Git(FDesk.Root, ['config', 'core.autocrlf', 'false']);
  Commit(FDesk.Root, 'a.pas', 'one'#13#10'two'#13#10'three'#13#10,
    'with carriage returns');
  Git(FDesk.Root, ['config', 'core.autocrlf', 'true']);
  WriteWork('a.pas', 'one'#13#10'2'#13#10'three'#13#10);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionIndex,
    RevisionWorkingTree));
  AssertTrue(FDesk.StageChange(Page, 0));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('one line changed and no other',
    'one'#13#10'2'#13#10'three'#13#10, Indexed('a.pas'));
end;

procedure TRepositoryDeskTests.TheHistoryOfAFileHasPagesToo;
var
  History: TTyHistory;
  Index: Integer;
  Subjects: string;
begin
  for Index := 1 to 5 do
  begin
    Commit(FDesk.Root, 'a.pas', Format('a%d'#10, [Index]),
      Format('a%d', [Index]));
    Commit(FDesk.Root, 'b.pas', Format('b%d'#10, [Index]),
      Format('b%d', [Index]));
  end;
  FDesk.HistoryPage := 2;
  History := FDesk.OpenHistory('a.pas');
  AwaitReading;
  while not History.Complete do
  begin
    FDesk.MoreHistory(History);
    AwaitReading;
  end;
  Subjects := '';
  for Index := 0 to High(History.Commits) do
    Subjects := Subjects + History.Commits[Index].Subject + '|';
  AssertEquals('each once', 'a5|a4|a3|a2|a1|first|', Subjects);
end;

procedure TRepositoryDeskTests.BeforeTheFirstCommitThereIsNothingOnTheLeft;
var
  Page: TTyDifference;
begin
  ForceDirectories(FFolder + 'fresh');
  Git(FFolder + 'fresh', ['init', '--quiet']);
  FDesk.Root := FFolder + 'fresh';
  WriteWork('new.pas', 'one'#10);
  Git(FDesk.Root, ['add', '--', 'new.pas']);
  Page := ReadPage(DifferenceSpec('new.pas', RevisionHead,
    RevisionIndex));
  AssertEquals('it is no failure', '', Page.Failure);
  AssertTrue(Page.Left.Missing);
  AssertEquals('everything is new', 1, Length(Page.Comparison.Changes));
end;

procedure TRepositoryDeskTests.AClosedPageStopsItsQuestion;
var
  Page: TTyBlamed;
begin
  Page := FDesk.OpenBlame('a.pas');
  FDesk.Poll;
  AssertTrue('it runs', FDesk.IsReading);
  FDesk.ClosePage(Page.Id);
  AssertTrue('its process is asked to end', FDesk.ReaderIsStopping);
  AwaitReading;
end;

procedure TRepositoryDeskTests.AnIndexThatMovedIsNotOverwritten;
var
  Page: TTyDifference;
begin
  WriteWork('a.pas', 'one'#10'2'#10'three'#10'four'#10'5'#10);
  Page := ReadPage(DifferenceSpec('a.pas', RevisionIndex,
    RevisionWorkingTree));
  Git(FDesk.Root, ['add', 'a.pas']);
  AssertTrue(FDesk.StageChange(Page, 0));
  AwaitAction;
  AssertFalse('it is refused', FSucceeded);
  AssertEquals(RepositoryIndexMoved, FText);
  AssertEquals('the index stays',
    'one'#10'2'#10'three'#10'four'#10'5'#10, Indexed('a.pas'));
end;

procedure TRepositoryDeskTests.ADeletedAndANewFileAreStagedWhole;
begin
  WriteWork('new.pas', 'n'#10);
  AssertTrue(FDesk.StageChange(ReadPage(DifferenceSpec('new.pas',
    RevisionIndex, RevisionWorkingTree)), 0));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('n'#10, Indexed('new.pas'));
  AssertTrue(FDesk.UnstageChange(ReadPage(DifferenceSpec('new.pas',
    RevisionHead, RevisionIndex)), 0));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('it is untracked again', '?? new.pas', Git(FDesk.Root,
    ['status', '--porcelain']));
  DeleteFile(FDesk.FullPath('new.pas'));
  DeleteFile(FDesk.FullPath('a.pas'));
  AssertTrue(FDesk.StageChange(ReadPage(DifferenceSpec('a.pas',
    RevisionIndex, RevisionWorkingTree)), 0));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('the deletion is staged', 'D  a.pas', Git(FDesk.Root,
    ['status', '--porcelain']));
  AssertTrue(FDesk.UnstageChange(ReadPage(DifferenceSpec('a.pas',
    RevisionHead, RevisionIndex)), 0));
  AwaitAction;
  AssertTrue(FText, FSucceeded);
  AssertEquals('and taken back', 'one'#10'two'#10'three'#10'four'#10 +
    'five'#10, Indexed('a.pas'));
end;

procedure TRepositoryDeskTests.TheHistoryIsReadInPages;
const
  Page = 5;
var
  History: TTyHistory;
  Index: Integer;
begin
  FDesk.HistoryPage := Page;
  for Index := 1 to Page + 3 do
    Git(FDesk.Root, ['commit', '--quiet', '--allow-empty', '-m',
      'number ' + IntToStr(Index)]);
  History := FDesk.OpenHistory('');
  AwaitReading;
  AssertEquals('one page', Page, Length(History.Commits));
  AssertEquals('the newest first', 'number ' +
    IntToStr(Page + 3), History.Commits[0].Subject);
  AssertEquals('its author', 'TyFPCode Fixture', History.Commits[0].Author);
  AssertTrue('its time', Abs(Now - History.Commits[0].Time) < 1);
  AssertTrue('its branch: ' + History.Commits[0].Refs,
    Pos('main', History.Commits[0].Refs) > 0);
  AssertFalse('there is more', History.Complete);
  FDesk.MoreHistory(History);
  AwaitReading;
  AssertEquals('all of them', Page + 4, Length(History.Commits));
  AssertTrue('now it is complete', History.Complete);
  FDesk.Follow('a');
  Git(FDesk.Root, ['commit', '--quiet', '--allow-empty', '-m', 'newest']);
  FDesk.Follow('b');
  AwaitReading;
  AssertEquals('a new commit comes on top', 'newest',
    History.Commits[0].Subject);
end;

procedure TRepositoryDeskTests.TheHistoryOfAFileFollowsItsRename;
var
  History: TTyHistory;
begin
  Commit(FDesk.Root, 'b.pas', 'b'#10, 'another file');
  Git(FDesk.Root, ['mv', 'a.pas', 'z.pas']);
  Git(FDesk.Root, ['commit', '--quiet', '-m', 'renamed']);
  History := FDesk.OpenHistory('z.pas');
  AwaitReading;
  AssertEquals('only its commits', 2, Length(History.Commits));
  AssertEquals('renamed', History.Commits[0].Subject);
  AssertEquals('z.pas', History.Commits[0].Path);
  AssertEquals('first', History.Commits[1].Subject);
  AssertEquals('with the name it had', 'a.pas', History.Commits[1].Path);
  AssertEquals('z.pas (History)', History.Title);
end;

procedure TRepositoryDeskTests.ACommitNamesItsFiles;
var
  History: TTyHistory;
begin
  Git(FDesk.Root, ['mv', 'a.pas', 'z.pas']);
  Commit(FDesk.Root, 'b.pas', 'b'#10, 'two files');
  History := FDesk.OpenHistory('');
  AwaitReading;
  FDesk.ReadFiles(History, History.Commits[0].Id);
  AwaitReading;
  AssertEquals('of the commit', History.Commits[0].Id, History.FilesOf);
  AssertEquals('both', 2, Length(History.Files));
  AssertEquals('b.pas', History.Files[0].Path);
  AssertEquals('A', History.Files[0].Status);
  AssertEquals('z.pas', History.Files[1].Path);
  AssertEquals('renamed', 'R', History.Files[1].Status);
  AssertEquals('from', 'a.pas', History.Files[1].OldPath);
  FDesk.ReadFiles(History, History.Commits[1].Id);
  AwaitReading;
  AssertEquals('the first commit has files too', 'a.pas',
    History.Files[0].Path);
end;

procedure TRepositoryDeskTests.BlameNamesTheCommitOfEachLine;
var
  Blamed: TTyBlamed;
begin
  Commit(FDesk.Root, 'a.pas', 'one'#10'2'#10'three'#10'four'#10'five'#10,
    'changed two');
  WriteWork('a.pas', 'one'#10'2'#10'three'#10'four'#10'mine'#10);
  Blamed := FDesk.OpenBlame('a.pas');
  AwaitReading;
  AssertTrue('it is read: ' + Blamed.Failure, Blamed.Ready);
  AssertEquals('each line', 5, Length(Blamed.Blame.Lines));
  AssertEquals('its text', '2', UTF8Encode(Blamed.Blame.Lines[1].Text));
  AssertEquals('its commit', 'changed two', CommitOf(Blamed.Blame,
    Blamed.Blame.Lines[1].Commit).Subject);
  AssertEquals('the others', 'first', CommitOf(Blamed.Blame,
    Blamed.Blame.Lines[2].Commit).Subject);
  AssertTrue('a block starts', Blamed.Blame.Lines[2].StartsBlock);
  AssertFalse('and goes on', Blamed.Blame.Lines[3].StartsBlock);
  AssertEquals('what is not committed', NoCommitYet,
    Blamed.Blame.Lines[4].Commit);
end;

procedure TRepositoryDeskTests.SecretsAreNotShown;
begin
  AssertEquals('fatal: https://***@host/x.git',
    WithoutSecrets('fatal: https://me:token@host/x.git'));
  AssertEquals('a name alone stays', 'ssh://git@host/x.git',
    WithoutSecrets('ssh://git@host/x.git'));
end;

procedure DropTemplate;
var
  Left: string;
begin
  if Template <> '' then
    RemoveTestTree(Template, GetTickCount64 + 10000, Left);
end;

initialization
  RegisterTest(TRepositoryDeskTests);

finalization
  DropTemplate;
end.
