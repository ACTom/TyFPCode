unit test_backgroundrefresh;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.vcs.registry, tyfpcode.vcs.snapshot,
  tyfpcode.vcs.backgroundrefresh, tyfpcode.vcs.worktreewatch, test_support;

type
  TThreadNotingFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FCreated: LongInt;
    FThreads: array[0..63] of TThreadID;
  public
    function CreateRunner: ITyProcessRunner;
    function CreatedOn(AThread: TThreadID): Integer;
    property Created: LongInt read FCreated;
  end;

  TBackgroundRefreshTests = class(TTestCase)
  private
    FFactory: TThreadNotingFactory;
    FFactoryRef: ITyProcessFactory;
    FFirstRefreshMs: QWord;
    FRefresh: TTyBackgroundRefresh;
    FRoot: string;
    function Completes(ACount: Integer): Boolean;
    procedure StartRefresh(AFallbackMs: QWord);
    procedure WaitUntilQuiet;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure GitStartsOnAnotherThread;
    procedure AnUnchangedTreeIsNotScannedAgain;
    procedure AWrittenFileBringsAFreshSnapshot;
    procedure ACommitBringsAFreshSnapshot;
    procedure ARequestRefreshesWithoutAChange;
    procedure TheFallbackRefreshesWithoutAChange;
    procedure FreeingARunningRefreshEndsIt;
    procedure ARefreshWritesNothingIntoTheRepository;
    procedure AWarningFromGitIsNotPartOfTheDiff;
    procedure AFolderWithoutARepositoryNamesTheError;
    procedure GitsOwnLocksAndObjectsAreNotChanges;
  end;

implementation

const
  RefreshDeadlineMs = QWord(60000);
  RefreshesAChangeMayTake = 8;
  RestMs = QWord(100);
  NoFallbackMs = QWord(600000);

function TThreadNotingFactory.CreateRunner: ITyProcessRunner;
var
  Factory: ITyProcessFactory;
begin
  FThreads[FCreated and 63] := GetCurrentThreadId;
  Inc(FCreated);
  Factory := TProcessSessionFactory.Create;
  Result := Factory.CreateRunner;
end;

function TThreadNotingFactory.CreatedOn(AThread: TThreadID): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FThreads) do
    if (Index < FCreated) and (FThreads[Index] = AThread) then
      Inc(Result);
end;

procedure TBackgroundRefreshTests.SetUp;
var
  Output: UTF8String;
begin
  inherited SetUp;
  FFactory := TThreadNotingFactory.Create;
  FFactoryRef := FFactory;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-refresh-'));
  AssertEquals('the repository starts', 0,
    RunTestGit(FRoot, ['init', '-b', 'main'], Output));
  WriteTestFile(FRoot + 'kept.txt', 'kept'#10);
  AssertEquals('the file is staged', 0,
    RunTestGit(FRoot, ['add', 'kept.txt'], Output));
  AssertEquals('the file is committed', 0,
    RunTestGit(FRoot, ['commit', '-m', 'first'], Output));
end;

procedure TBackgroundRefreshTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FreeAndNil(FRefresh);
  FFactoryRef := nil;
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 30000, FailedPath);
  inherited TearDown;
  AssertTrue('the refresh test tree is removed: ' + FailedPath, Removed);
end;

procedure TBackgroundRefreshTests.StartRefresh(AFallbackMs: QWord);
begin
  FFirstRefreshMs := 0;
  FRefresh := TTyBackgroundRefresh.Create(FFactoryRef,
    ExcludeTrailingPathDelimiter(FRoot), GitDefaultExecutable, RestMs,
    AFallbackMs);
end;

function TBackgroundRefreshTests.Completes(ACount: Integer): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + RefreshDeadlineMs +
    FFirstRefreshMs * RefreshesAChangeMayTake;
  while (FRefresh.Completed < ACount) and (GetTickCount64 < Deadline) do
  begin
    Sleep(5);
    FRefresh.Poll;
  end;
  Result := FRefresh.Completed >= ACount;
end;

procedure TBackgroundRefreshTests.WaitUntilQuiet;
var
  Began, Deadline, Quiet: QWord;
  Seen: Integer;
begin
  Began := GetTickCount64;
  AssertTrue('the first refresh completes', Completes(1));
  FFirstRefreshMs := GetTickCount64 - Began;
  Deadline := GetTickCount64 + RefreshDeadlineMs;
  repeat
    Seen := FFactory.Created;
    Quiet := GetTickCount64 + 1500;
    while (GetTickCount64 < Quiet) and (FFactory.Created = Seen) do
      Sleep(20);
  until (FFactory.Created = Seen) or (GetTickCount64 > Deadline);
  AssertEquals('an unchanged tree starts no more git', Seen,
    FFactory.Created);
  FRefresh.Poll;
end;

procedure TBackgroundRefreshTests.GitStartsOnAnotherThread;
begin
  StartRefresh(NoFallbackMs);
  AssertTrue('a refresh completes', Completes(1));
  AssertEquals('without an error', '', FRefresh.Error);
  AssertEquals('on the branch', 'main', string(FRefresh.Snapshot.Branch));
  AssertTrue('git ran', FFactory.Created >= 5);
  AssertEquals('and never on the caller''s thread', 0,
    FFactory.CreatedOn(GetCurrentThreadId));
end;

procedure TBackgroundRefreshTests.AnUnchangedTreeIsNotScannedAgain;
begin
  StartRefresh(NoFallbackMs);
  WaitUntilQuiet;
  AssertTrue('a quiet tree is scanned at most twice',
    FRefresh.Completed <= 2);
end;

procedure TBackgroundRefreshTests.AWrittenFileBringsAFreshSnapshot;
var
  Seen: Integer;
begin
  StartRefresh(NoFallbackMs);
  WaitUntilQuiet;
  AssertEquals('the tree starts clean', -1,
    FRefresh.Snapshot.FindPath('new.txt'));
  Seen := FRefresh.Completed;
  WriteTestFile(FRoot + 'new.txt', 'new'#10);
  AssertTrue('the written file brings a refresh', Completes(Seen + 1));
  AssertTrue('and the snapshot lists it',
    FRefresh.Snapshot.FindPath('new.txt') >= 0);
end;

procedure TBackgroundRefreshTests.ACommitBringsAFreshSnapshot;
var
  Head: UTF8String;
  Output: UTF8String;
  Seen: Integer;
begin
  StartRefresh(NoFallbackMs);
  WaitUntilQuiet;
  Head := FRefresh.Snapshot.HeadOid;
  Seen := FRefresh.Completed;
  AssertEquals('the empty commit lands', 0, RunTestGit(FRoot,
    ['commit', '--allow-empty', '-m', 'second'], Output));
  AssertTrue('the commit brings a refresh', Completes(Seen + 1));
  WaitUntilQuiet;
  AssertTrue('and the snapshot names the new head',
    FRefresh.Snapshot.HeadOid <> Head);
end;

procedure TBackgroundRefreshTests.ARequestRefreshesWithoutAChange;
var
  Seen: Integer;
begin
  StartRefresh(NoFallbackMs);
  WaitUntilQuiet;
  Seen := FRefresh.Completed;
  FRefresh.Request;
  AssertTrue('a request brings a refresh', Completes(Seen + 1));
end;

procedure TBackgroundRefreshTests.TheFallbackRefreshesWithoutAChange;
begin
  StartRefresh(300);
  AssertTrue('the fallback keeps refreshing', Completes(3));
end;

procedure TBackgroundRefreshTests.FreeingARunningRefreshEndsIt;
var
  Start: QWord;
begin
  StartRefresh(NoFallbackMs);
  while FFactory.Created = 0 do
    Sleep(1);
  Start := GetTickCount64;
  FreeAndNil(FRefresh);
  AssertTrue('ending a running refresh takes under two seconds',
    GetTickCount64 - Start < 2000);
end;

procedure TBackgroundRefreshTests.ARefreshWritesNothingIntoTheRepository;
var
  Before: string;
  Output: UTF8String;
begin
  WriteTestFile(FRoot + 'staged.txt', 'staged'#10);
  AssertEquals('a new file is staged', 0,
    RunTestGit(FRoot, ['add', 'staged.txt'], Output));
  AssertEquals('a committed file gets a new time and the same text', 0,
    FileSetDate(FRoot + 'kept.txt', DateTimeToFileDate(Now - 1)));
  Before := TreeContents(FRoot + '.git');
  StartRefresh(NoFallbackMs);
  AssertTrue('a refresh completes', Completes(1));
  AssertEquals('without an error', '', FRefresh.Error);
  FreeAndNil(FRefresh);
  AssertEquals('git holds the index lock while it writes, so a refresh ' +
    'cut short by closing the window would block every later commit',
    Before, TreeContents(FRoot + '.git'));
end;

procedure TBackgroundRefreshTests.AWarningFromGitIsNotPartOfTheDiff;
var
  Output: UTF8String;
begin
  AssertEquals('the repository turns line endings round', 0,
    RunTestGit(FRoot, ['config', 'core.autocrlf', 'true'], Output));
  WriteTestFile(FRoot + 'kept.txt', 'kept'#10'and more'#10);
  StartRefresh(NoFallbackMs);
  AssertTrue('a refresh completes', Completes(1));
  AssertEquals('a warning about line endings is no error', '',
    FRefresh.Error);
  AssertEquals('the edited file is in the snapshot', 1,
    Length(FRefresh.Snapshot.DiffFiles));
end;

procedure TBackgroundRefreshTests.AFolderWithoutARepositoryNamesTheError;
var
  Outside: string;
  FailedPath: string;
begin
  Outside := CreateTestDirectory('tyfpcode-norepo-');
  try
    FRefresh := TTyBackgroundRefresh.Create(FFactoryRef, Outside,
      GitDefaultExecutable, RestMs, NoFallbackMs);
    AssertTrue('the refresh completes', Completes(1));
    AssertNull('there is no snapshot', FRefresh.Snapshot);
    AssertTrue('the error names the folder: ' + FRefresh.Error,
      Pos(Outside, FRefresh.Error) > 0);
    FreeAndNil(FRefresh);
  finally
    AssertTrue('the plain folder is removed', RemoveTestTree(Outside,
      GetTickCount64 + 30000, FailedPath));
  end;
end;

procedure TBackgroundRefreshTests.GitsOwnLocksAndObjectsAreNotChanges;
begin
  AssertTrue('the repository folder', IsRepositoryChurn('.git'));
  AssertTrue('the index lock', IsRepositoryChurn('.git\index.lock'));
  AssertTrue('a written object',
    IsRepositoryChurn('.git\objects\ab\cdef'));
  AssertFalse('the index', IsRepositoryChurn('.git\index'));
  AssertFalse('a branch', IsRepositoryChurn('.git\refs\heads\main'));
  AssertFalse('a lock file of the project', IsRepositoryChurn('yarn.lock'));
  AssertFalse('the ignore list', IsRepositoryChurn('.gitignore'));
end;

initialization
  RegisterTest(TBackgroundRefreshTests);

end.
