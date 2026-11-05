unit test_gitops;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.process, tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.vcs.snapshot, tyfpcode.vcs.registry, tyfpcode.vcs.gitprovider;

const
  GitOpsFixtureTimeoutMs = QWord(15000);

type
  TGitOpsTests = class(TTestCase)
  private
    FGitExecutable: string;
    FProvider: TTyGitProvider;
    FRegistry: TTyRepositoryRegistry;
    FRemotePath: string;
    FRepoRoot: string;
    FStore: TTyDocumentStore;
    FTempDir: string;
    FWorkRoot: string;
    function BaselineNotes: RawByteString;
    function NotesFileName: string;
    function WorkNotesFileName: string;
    function RefreshRepo(out AError: string;
      out ARepository: TTyGitRepository): TTyRepositorySnapshot;
    procedure BuildBaselineRepository;
    procedure CloneRemoteToWork;
    procedure CommitWorkFile(const AContent: RawByteString;
      const AMessage: string);
    procedure RunFixtureGit(const ADirectory: string;
      const AArguments: array of string);
    function RunGitCapture(const ADirectory: string;
      const AArguments: array of string): UTF8String;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure PullFastForwardReloadsCleanDocument;
    procedure PullAgainstDirtyDocumentRefusesThroughExternallyChangedPath;
    procedure StashRoundTripRestoresBytes;
    procedure PushClearsAhead;
    procedure FetchRevealsBehindWithoutTouchingWorktree;
    procedure AheadBehindOrderSurvivesDivergence;
    procedure BranchCreateListAndSwitch;
    procedure TagCreateAndList;
    procedure HistoryReturnsRowsInOrder;
    procedure BlameMapsLinesToCommits;
  end;

implementation

function TGitOpsTests.BaselineNotes: RawByteString;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to 10 do
    Result := Result + 'row ' + IntToStr(I) + #10;
end;

function TGitOpsTests.NotesFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FRepoRoot) + 'notes.txt';
end;

function TGitOpsTests.WorkNotesFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FWorkRoot) + 'notes.txt';
end;

procedure TGitOpsTests.RunFixtureGit(const ADirectory: string;
  const AArguments: array of string);
var
  Deadline: QWord;
  Full: TProcessArguments;
  I: Integer;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  SetLength(Full, Length(AArguments) + 8);
  Full[0] := '-c';
  Full[1] := 'core.autocrlf=false';
  Full[2] := '-c';
  Full[3] := 'user.email=tyfpcode@example.invalid';
  Full[4] := '-c';
  Full[5] := 'user.name=TyFPCode Fixture';
  Full[6] := '-c';
  Full[7] := 'commit.gpgsign=false';
  for I := 0 to High(AArguments) do
    Full[8 + I] := AArguments[I];
  Spec.Executable := FGitExecutable;
  Spec.Arguments := Full;
  Spec.WorkingDirectory := ADirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(Spec);
    Deadline := GetTickCount64 + GitOpsFixtureTimeoutMs;
    while Session.Running do
    begin
      Session.Poll;
      if Session.Running then
      begin
        if GetTickCount64 >= Deadline then
          Fail('the fixture git command timed out in ' + ADirectory);
        Sleep(GitSyncPollSliceMs);
      end;
    end;
    Session.Poll;
    AssertEquals('the fixture git command succeeds in ' + ADirectory,
      0, Session.ExitCode);
  finally
    Session.Free;
  end;
end;

function TGitOpsTests.RunGitCapture(const ADirectory: string;
  const AArguments: array of string): UTF8String;
var
  Deadline: QWord;
  Full: TProcessArguments;
  I: Integer;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  SetLength(Full, Length(AArguments) + 8);
  Full[0] := '-c';
  Full[1] := 'core.autocrlf=false';
  Full[2] := '-c';
  Full[3] := 'user.email=tyfpcode@example.invalid';
  Full[4] := '-c';
  Full[5] := 'user.name=TyFPCode Fixture';
  Full[6] := '-c';
  Full[7] := 'commit.gpgsign=false';
  for I := 0 to High(AArguments) do
    Full[8 + I] := AArguments[I];
  Spec.Executable := FGitExecutable;
  Spec.Arguments := Full;
  Spec.WorkingDirectory := ADirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(Spec);
    Deadline := GetTickCount64 + GitOpsFixtureTimeoutMs;
    while Session.Running do
    begin
      Session.Poll;
      if Session.Running then
      begin
        if GetTickCount64 >= Deadline then
          Fail('the capture git command timed out in ' + ADirectory);
        Sleep(GitSyncPollSliceMs);
      end;
    end;
    Session.Poll;
    AssertEquals('the capture git command succeeds in ' + ADirectory,
      0, Session.ExitCode);
    Result := Session.StdOutText;
  finally
    Session.Free;
  end;
end;

procedure TGitOpsTests.BuildBaselineRepository;
begin
  FRepoRoot := IncludeTrailingPathDelimiter(FTempDir) + 'repo';
  FRemotePath := IncludeTrailingPathDelimiter(FTempDir) + 'remote.git';
  FWorkRoot := IncludeTrailingPathDelimiter(FTempDir) + 'work';
  if not ForceDirectories(FRepoRoot) then
    Fail('the fixture root cannot be created: ' + FRepoRoot);
  WriteTestFile(NotesFileName, BaselineNotes);
  RunFixtureGit(FRepoRoot, ['init', '-b', 'main']);
  RunFixtureGit(FRepoRoot, ['config', 'user.email',
    'tyfpcode@example.invalid']);
  RunFixtureGit(FRepoRoot, ['config', 'user.name', 'TyFPCode Fixture']);
  RunFixtureGit(FRepoRoot, ['config', 'commit.gpgsign', 'false']);
  RunFixtureGit(FRepoRoot, ['config', 'core.autocrlf', 'false']);
  RunFixtureGit(FRepoRoot, ['add', '-A']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'baseline']);
  RunFixtureGit(FTempDir, ['init', '--bare', 'remote.git']);
  RunFixtureGit(FRemotePath, ['symbolic-ref', 'HEAD', 'refs/heads/main']);
  RunFixtureGit(FRepoRoot, ['remote', 'add', 'origin', FRemotePath]);
  RunFixtureGit(FRepoRoot, ['push', '-u', 'origin', 'main']);
end;

procedure TGitOpsTests.CloneRemoteToWork;
begin
  RunFixtureGit(FTempDir, ['clone', '-b', 'main', FRemotePath, 'work']);
  RunFixtureGit(FWorkRoot, ['config', 'user.email',
    'tyfpcode@example.invalid']);
  RunFixtureGit(FWorkRoot, ['config', 'user.name', 'TyFPCode Fixture']);
  RunFixtureGit(FWorkRoot, ['config', 'commit.gpgsign', 'false']);
  RunFixtureGit(FWorkRoot, ['config', 'core.autocrlf', 'false']);
end;

procedure TGitOpsTests.CommitWorkFile(const AContent: RawByteString;
  const AMessage: string);
begin
  WriteTestFile(WorkNotesFileName, AContent);
  RunFixtureGit(FWorkRoot, ['add', '--', 'notes.txt']);
  RunFixtureGit(FWorkRoot, ['commit', '-m', AMessage]);
  RunFixtureGit(FWorkRoot, ['push', 'origin', 'HEAD:main']);
end;

procedure TGitOpsTests.SetUp;
begin
  inherited SetUp;
  FGitExecutable := FileSearch(GitDefaultExecutable,
    SysUtils.GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the ops suite',
    FGitExecutable <> '');
  FTempDir := CreateTestDirectory('tyfpcode gitops ');
  BuildBaselineRepository;
  FRegistry := TTyRepositoryRegistry.Create(FGitExecutable);
  FStore := TTyDocumentStore.Create;
  FProvider := TTyGitProvider.Create(FRepoRoot, FGitExecutable, FStore);
end;

procedure TGitOpsTests.TearDown;
var
  FailedPath: string;
begin
  FProvider.Free;
  FProvider := nil;
  FStore.Free;
  FStore := nil;
  FRegistry.Free;
  FRegistry := nil;
  AssertTrue('the gitops test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TGitOpsTests.RefreshRepo(out AError: string;
  out ARepository: TTyGitRepository): TTyRepositorySnapshot;
begin
  if not FRegistry.TryFind(FRepoRoot, ARepository) then
  begin
    FRegistry.Discover(FRepoRoot);
    if not FRegistry.TryFind(FRepoRoot, ARepository) then
      Fail('the fixture repository is discovered');
  end;
  Result := ARepository.Refresh(AError);
end;

procedure TGitOpsTests.PullFastForwardReloadsCleanDocument;
var
  Document: TTyDocument;
  DocumentIndex: Integer;
  ErrorText: string;
  Fresh: TTyRepositorySnapshot;
  RemoteNotes: RawByteString;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  DocumentIndex := FStore.Open(NotesFileName);
  Document := FStore.Documents[DocumentIndex];
  AssertFalse('the opened document starts clean', Document.Modified);
  CloneRemoteToWork;
  RemoteNotes := BaselineNotes + 'remote row eleven' + #10;
  CommitWorkFile(RemoteNotes, 'remote eleven');
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('pull fast-forwards: ' + ErrorText,
    FProvider.Pull(Snapshot, ErrorText));
  AssertFalse('the clean document stays clean', Document.Modified);
  AssertFalse('the clean document tracks disk',
    Document.ExternallyChanged);
  AssertTrue('the clean document reloads the pulled bytes',
    RawByteString(UTF8Encode(Document.Text)) = RemoteNotes);
  AssertTrue('the pulled bytes reach disk',
    ReadTestFile(NotesFileName) = RemoteNotes);
  Fresh := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after pull succeeds: ' + ErrorText,
    Assigned(Fresh));
  AssertEquals('pull leaves no behind', 0, Fresh.Behind);
  AssertEquals('pull leaves no ahead', 0, Fresh.Ahead);
end;

procedure TGitOpsTests.PullAgainstDirtyDocumentRefusesThroughExternallyChangedPath;
var
  DirtyText: UnicodeString;
  DiskAfter: RawByteString;
  Document: TTyDocument;
  DocumentIndex: Integer;
  ErrorText: string;
  Failed: Boolean;
  RemoteNotes: RawByteString;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  DocumentIndex := FStore.Open(NotesFileName);
  Document := FStore.Documents[DocumentIndex];
  DirtyText := Document.Text + 'live unsaved row' + #10;
  Document.ReplaceText(DirtyText);
  AssertTrue('the open document is dirty', Document.Modified);
  CloneRemoteToWork;
  RemoteNotes := BaselineNotes + 'remote other eleven' + #10;
  CommitWorkFile(RemoteNotes, 'remote other eleven');
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertFalse('pull against a dirty document refuses',
    FProvider.Pull(Snapshot, ErrorText));
  AssertTrue('the refusal enters the externally-changed path: ' + ErrorText,
    Pos('changed on disk', ErrorText) > 0);
  DiskAfter := ReadTestFile(NotesFileName);
  AssertTrue('the pulled disk copy survives', DiskAfter = RemoteNotes);
  AssertTrue('the dirty memory copy survives',
    Document.Text = DirtyText);
  AssertTrue('the dirty document stays dirty', Document.Modified);
  AssertTrue('the dirty document reports the external write',
    Document.ExternallyChanged);
  Failed := False;
  try
    Document.Save;
  except
    Failed := True;
  end;
  AssertTrue('a later save still refuses through the same path', Failed);
end;

procedure TGitOpsTests.StashRoundTripRestoresBytes;
var
  DirtyNotes: RawByteString;
  ErrorText: string;
  Repository: TTyGitRepository;
  Shown: UTF8String;
  Snapshot: TTyRepositorySnapshot;
begin
  DirtyNotes := BaselineNotes + 'stashed row eleven' + #10;
  WriteTestFile(NotesFileName, DirtyNotes);
  AssertTrue('stash save stashes the worktree edit: ' + ErrorText,
    FProvider.StashSave('stash the eleven row', ErrorText));
  AssertTrue('stash save restores the head bytes',
    ReadTestFile(NotesFileName) = BaselineNotes);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh after stash succeeds: ' + ErrorText,
    Assigned(Snapshot));
  AssertTrue('stash pop restores the worktree edit: ' + ErrorText,
    FProvider.StashPop(Snapshot, ErrorText));
  AssertTrue('stash pop returns the stashed bytes',
    ReadTestFile(NotesFileName) = DirtyNotes);
  Shown := RunGitCapture(FRepoRoot, ['stash', 'list']);
  AssertEquals('the round trip leaves no stash entry', '', Trim(string(Shown)));
end;

procedure TGitOpsTests.PushClearsAhead;
var
  ErrorText: string;
  Fresh: TTyRepositorySnapshot;
  LocalNotes: RawByteString;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  LocalNotes := BaselineNotes + 'local row eleven' + #10;
  WriteTestFile(NotesFileName, LocalNotes);
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'local eleven']);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertEquals('one local commit reads as ahead', 1, Snapshot.Ahead);
  AssertEquals('no remote commit reads as behind', 0, Snapshot.Behind);
  AssertTrue('push publishes the local commit: ' + ErrorText,
    FProvider.Push(ErrorText));
  Fresh := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after push succeeds: ' + ErrorText,
    Assigned(Fresh));
  AssertEquals('push clears ahead', 0, Fresh.Ahead);
  AssertEquals('push leaves no behind', 0, Fresh.Behind);
end;

procedure TGitOpsTests.FetchRevealsBehindWithoutTouchingWorktree;
var
  Document: TTyDocument;
  DocumentIndex: Integer;
  ErrorText: string;
  Fresh: TTyRepositorySnapshot;
  RemoteNotes: RawByteString;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  DocumentIndex := FStore.Open(NotesFileName);
  Document := FStore.Documents[DocumentIndex];
  CloneRemoteToWork;
  RemoteNotes := BaselineNotes + 'remote fetch row' + #10;
  CommitWorkFile(RemoteNotes, 'remote fetch row');
  AssertTrue('fetch reaches the remote: ' + ErrorText,
    FProvider.Fetch(ErrorText));
  Fresh := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh after fetch succeeds: ' + ErrorText,
    Assigned(Fresh));
  AssertEquals('fetch reveals one behind', 1, Fresh.Behind);
  AssertEquals('fetch keeps no ahead', 0, Fresh.Ahead);
  AssertTrue('fetch leaves the worktree bytes alone',
    ReadTestFile(NotesFileName) = BaselineNotes);
  AssertTrue('fetch leaves the clean document alone',
    RawByteString(UTF8Encode(Document.Text)) = BaselineNotes);
  AssertFalse('fetch leaves no external change', Document.ExternallyChanged);
  Snapshot := Fresh;
  AssertTrue('the fetched branch stays main', Snapshot.Branch = 'main');
end;

procedure TGitOpsTests.AheadBehindOrderSurvivesDivergence;
var
  ErrorText: string;
  LocalOnce, LocalTwice: RawByteString;
  RemoteNotes: RawByteString;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  CloneRemoteToWork;
  LocalOnce := BaselineNotes + 'local diverge one' + #10;
  WriteTestFile(NotesFileName, LocalOnce);
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'local diverge one']);
  LocalTwice := LocalOnce + 'local diverge two' + #10;
  WriteTestFile(NotesFileName, LocalTwice);
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'local diverge two']);
  RemoteNotes := BaselineNotes + 'remote diverge one' + #10;
  CommitWorkFile(RemoteNotes, 'remote diverge one');
  AssertTrue('fetch reveals the divergence: ' + ErrorText,
    FProvider.Fetch(ErrorText));
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertEquals('two local commits read as ahead', 2, Snapshot.Ahead);
  AssertEquals('one remote commit reads as behind', 1, Snapshot.Behind);
end;

procedure TGitOpsTests.BranchCreateListAndSwitch;
var
  Branches: TTyBranchNameArray;
  ErrorText: string;
  FoundFeature, FoundMain: Boolean;
  I: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  AssertTrue('branch creation succeeds: ' + ErrorText,
    FProvider.CreateBranch('feature-x', ErrorText));
  AssertTrue('branch listing succeeds: ' + ErrorText,
    FProvider.ListBranches(Branches, ErrorText));
  FoundMain := False;
  FoundFeature := False;
  for I := 0 to High(Branches) do
  begin
    if Branches[I] = 'main' then
      FoundMain := True;
    if Branches[I] = 'feature-x' then
      FoundFeature := True;
  end;
  AssertTrue('the listing keeps main', FoundMain);
  AssertTrue('the listing carries the new branch', FoundFeature);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('branch switch succeeds: ' + ErrorText,
    FProvider.SwitchBranch(Snapshot, 'feature-x', ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after switch succeeds: ' + ErrorText,
    Assigned(Snapshot));
  AssertTrue('the snapshot follows the switch', Snapshot.Branch = 'feature-x');
  AssertTrue('switch back succeeds: ' + ErrorText,
    FProvider.SwitchBranch(Snapshot, 'main', ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after switch back succeeds: ' + ErrorText,
    Assigned(Snapshot));
  AssertTrue('the snapshot follows the switch back', Snapshot.Branch = 'main');
end;

procedure TGitOpsTests.TagCreateAndList;
var
  ErrorText: string;
  Found: Boolean;
  I: Integer;
  Tags: TTyTagNameArray;
begin
  AssertTrue('tag creation succeeds: ' + ErrorText,
    FProvider.CreateTag('v1', ErrorText));
  AssertTrue('tag listing succeeds: ' + ErrorText,
    FProvider.ListTags(Tags, ErrorText));
  Found := False;
  for I := 0 to High(Tags) do
    if Tags[I] = 'v1' then
      Found := True;
  AssertTrue('the listing carries the new tag', Found);
end;

procedure TGitOpsTests.HistoryReturnsRowsInOrder;
var
  ErrorText: string;
  LocalNotes: RawByteString;
  Rows: TTyHistoryRows;
begin
  LocalNotes := BaselineNotes + 'history row eleven' + #10;
  WriteTestFile(NotesFileName, LocalNotes);
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'history eleven']);
  AssertTrue('history succeeds: ' + ErrorText,
    FProvider.History(10, Rows, ErrorText));
  AssertTrue('history carries the new commit', Length(Rows) >= 2);
  AssertEquals('the newest row carries the newest subject', 'history eleven',
    string(Rows[0].Subject));
  AssertEquals('the older row carries the baseline subject', 'baseline',
    string(Rows[High(Rows)].Subject));
  AssertEquals('every row carries a full oid', 40, Length(Rows[0].Oid));
end;

procedure TGitOpsTests.BlameMapsLinesToCommits;
var
  ErrorText: string;
  Rows: TTyBlameRows;
begin
  AssertTrue('blame succeeds: ' + ErrorText,
    FProvider.Blame('notes.txt', Rows, ErrorText));
  AssertEquals('blame maps every committed line', 10, Length(Rows));
  AssertEquals('the first blamed line is row one', 'row 1',
    string(Rows[0].Text));
  AssertEquals('the last blamed line is row ten', 'row 10',
    string(Rows[High(Rows)].Text));
  AssertEquals('every blamed line carries a full oid', 40,
    Length(Rows[0].Oid));
end;

initialization
  RegisterTest(TGitOpsTests);

end.
