unit test_merge;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.process, tyfpcode.core.documentstore,
  tyfpcode.core.encodings,
  tyfpcode.vcs.snapshot, tyfpcode.vcs.registry, tyfpcode.vcs.gitprovider,
  tyfpcode.vcs.merge;

const
  MergeFixtureTimeoutMs = QWord(60000);

type
  TMergeTests = class(TTestCase)
  private
    FGitExecutable: string;
    FProvider: TTyGitProvider;
    FRepoRoot: string;
    FStore: TTyDocumentStore;
    FTempDir: string;
    FTracker: TTyGitRepository;
    function RepoFileName(const AName: string): string;
    function RefreshRepo(out AError: string): TTyRepositorySnapshot;
    procedure BuildConflictRepo(const AFileName: UTF8String;
      const ABase, AOurs, ATheirs: RawByteString);
    procedure RunFixtureGit(const ADirectory: string;
      const AArguments: array of string);
    function RunGitCapture(const ADirectory: string;
      const AArguments: array of string): UTF8String;
    procedure RunMergeExpectingConflict;
    function TextBase: RawByteString;
    function TextOurs: RawByteString;
    function TextTheirs: RawByteString;
    function TextResolved: RawByteString;
    function PasBase: RawByteString;
    function PasOurs: RawByteString;
    function PasTheirs: RawByteString;
    function PasResolved: RawByteString;
    function PasBroken: RawByteString;
    function LfmBase: RawByteString;
    function LfmOurs: RawByteString;
    function LfmTheirs: RawByteString;
    function LfmResolved: RawByteString;
    function LfmWithMarkers: RawByteString;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AGbkFileKeepsItsCharacters;
    procedure ASideInAnotherEncodingIsRefused;
    procedure TextResolveCommitsThroughVersionCheckedPath;
    procedure PasResolveWithValidSyntaxCommits;
    procedure PasWithSyntaxErrorRefusesNamingParseFailure;
    procedure LfmWithLeftoverMarkersRefuses;
    procedure LfmResolveWithValidSyntaxCommits;
    procedure PasLfmPairGroupsAsOneModule;
    procedure ResolveAndStageStagesWithoutCommitting;
    procedure ABaseThatCannotBeReadIsNotTakenForNone;
    procedure AFileBothSidesAddedHasNoBase;
  end;

implementation

function TMergeTests.RepoFileName(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRepoRoot) + AName;
end;

function TMergeTests.TextBase: RawByteString;
begin
  Result := 'line one' + #10 + 'line two base' + #10 + 'line three' + #10;
end;

function TMergeTests.TextOurs: RawByteString;
begin
  Result := 'line one' + #10 + 'line two ours' + #10 + 'line three' + #10;
end;

function TMergeTests.TextTheirs: RawByteString;
begin
  Result := 'line one' + #10 + 'line two theirs' + #10 + 'line three' + #10;
end;

function TMergeTests.TextResolved: RawByteString;
begin
  Result := 'line one' + #10 + 'line two resolved' + #10 + 'line three' + #10;
end;

function TMergeTests.PasBase: RawByteString;
begin
  Result := 'program Sample;' + #10 + 'begin' + #10 +
    '  WriteLn(''base'');' + #10 + 'end.' + #10;
end;

function TMergeTests.PasOurs: RawByteString;
begin
  Result := 'program Sample;' + #10 + 'begin' + #10 +
    '  WriteLn(''ours'');' + #10 + 'end.' + #10;
end;

function TMergeTests.PasTheirs: RawByteString;
begin
  Result := 'program Sample;' + #10 + 'begin' + #10 +
    '  WriteLn(''theirs'');' + #10 + 'end.' + #10;
end;

function TMergeTests.PasResolved: RawByteString;
begin
  Result := 'program Sample;' + #10 + 'begin' + #10 +
    '  WriteLn(''resolved'');' + #10 + 'end.' + #10;
end;

function TMergeTests.PasBroken: RawByteString;
begin
  Result := 'program Sample;' + #10 + 'begin' + #10 +
    '  WriteLn(''resolved'');' + #10;
end;

function TMergeTests.LfmBase: RawByteString;
begin
  Result := 'object Form1: TForm1' + #10 + '  Left = 0' + #10 +
    '  Top = 0' + #10 + '  Caption = ''base''' + #10 + 'end' + #10;
end;

function TMergeTests.LfmOurs: RawByteString;
begin
  Result := 'object Form1: TForm1' + #10 + '  Left = 0' + #10 +
    '  Top = 0' + #10 + '  Caption = ''ours''' + #10 + 'end' + #10;
end;

function TMergeTests.LfmTheirs: RawByteString;
begin
  Result := 'object Form1: TForm1' + #10 + '  Left = 0' + #10 +
    '  Top = 0' + #10 + '  Caption = ''theirs''' + #10 + 'end' + #10;
end;

function TMergeTests.LfmResolved: RawByteString;
begin
  Result := 'object Form1: TForm1' + #10 + '  Left = 0' + #10 +
    '  Top = 0' + #10 + '  Caption = ''resolved''' + #10 + 'end' + #10;
end;

function TMergeTests.LfmWithMarkers: RawByteString;
begin
  Result := LfmResolved + '<<<<<<< ours' + #10;
end;

procedure TMergeTests.RunFixtureGit(const ADirectory: string;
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
    Deadline := GetTickCount64 + MergeFixtureTimeoutMs;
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

function TMergeTests.RunGitCapture(const ADirectory: string;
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
    Deadline := GetTickCount64 + MergeFixtureTimeoutMs;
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

procedure TMergeTests.RunMergeExpectingConflict;
var
  Deadline: QWord;
  Full: TProcessArguments;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  SetLength(Full, 10);
  Full[0] := '-c';
  Full[1] := 'core.autocrlf=false';
  Full[2] := '-c';
  Full[3] := 'user.email=tyfpcode@example.invalid';
  Full[4] := '-c';
  Full[5] := 'user.name=TyFPCode Fixture';
  Full[6] := '-c';
  Full[7] := 'commit.gpgsign=false';
  Full[8] := 'merge';
  Full[9] := 'side';
  Spec.Executable := FGitExecutable;
  Spec.Arguments := Full;
  Spec.WorkingDirectory := FRepoRoot;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(Spec);
    Deadline := GetTickCount64 + MergeFixtureTimeoutMs;
    while Session.Running do
    begin
      Session.Poll;
      if Session.Running then
      begin
        if GetTickCount64 >= Deadline then
          Fail('the fixture merge timed out in ' + FRepoRoot);
        Sleep(GitSyncPollSliceMs);
      end;
    end;
    Session.Poll;
    AssertTrue('the fixture merge leaves a conflict',
      Session.ExitCode <> 0);
  finally
    Session.Free;
  end;
end;

procedure TMergeTests.BuildConflictRepo(const AFileName: UTF8String;
  const ABase, AOurs, ATheirs: RawByteString);
var
  FileName: string;
begin
  FRepoRoot := IncludeTrailingPathDelimiter(FTempDir) + 'repo';
  if not ForceDirectories(FRepoRoot) then
    Fail('the fixture root cannot be created: ' + FRepoRoot);
  FileName := IncludeTrailingPathDelimiter(FRepoRoot) + string(AFileName);
  WriteTestFile(FileName, ABase);
  RunFixtureGit(FRepoRoot, ['init', '-b', 'main']);
  RunFixtureGit(FRepoRoot, ['config', 'user.email',
    'tyfpcode@example.invalid']);
  RunFixtureGit(FRepoRoot, ['config', 'user.name', 'TyFPCode Fixture']);
  RunFixtureGit(FRepoRoot, ['config', 'commit.gpgsign', 'false']);
  RunFixtureGit(FRepoRoot, ['config', 'core.autocrlf', 'false']);
  RunFixtureGit(FRepoRoot, ['add', '-A']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'baseline']);
  RunFixtureGit(FRepoRoot, ['checkout', '-b', 'side']);
  WriteTestFile(FileName, ATheirs);
  RunFixtureGit(FRepoRoot, ['add', '--', string(AFileName)]);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'theirs change']);
  RunFixtureGit(FRepoRoot, ['checkout', 'main']);
  WriteTestFile(FileName, AOurs);
  RunFixtureGit(FRepoRoot, ['add', '--', string(AFileName)]);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'ours change']);
  RunMergeExpectingConflict;
end;

procedure TMergeTests.SetUp;
begin
  inherited SetUp;
  FGitExecutable := FileSearch(GitDefaultExecutable,
    SysUtils.GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the merge suite',
    FGitExecutable <> '');
  FTempDir := CreateTestDirectory('tyfpcode mergerepo ');
  FRepoRoot := IncludeTrailingPathDelimiter(FTempDir) + 'repo';
  FTracker := TTyGitRepository.Create(FRepoRoot, FGitExecutable);
  FStore := TTyDocumentStore.Create;
  FProvider := TTyGitProvider.Create(FRepoRoot, FGitExecutable, FStore);
end;

procedure TMergeTests.TearDown;
var
  FailedPath: string;
begin
  FProvider.Free;
  FProvider := nil;
  FStore.Free;
  FStore := nil;
  FTracker.Free;
  FTracker := nil;
  AssertTrue('the merge test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TMergeTests.RefreshRepo(out AError: string): TTyRepositorySnapshot;
var
  Found: TTyGitRepository;
  Registry: TTyRepositoryRegistry;
begin
  Registry := TTyRepositoryRegistry.Create(FGitExecutable);
  try
    Registry.Discover(FRepoRoot);
    if not Registry.TryFind(FRepoRoot, Found) then
      Fail('the fixture repository is discovered');
  finally
    Registry.Free;
  end;
  Result := FTracker.Refresh(AError);
end;

procedure TMergeTests.ResolveAndStageStagesWithoutCommitting;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText, HeadAfter, HeadBefore: string;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('merge.txt', TextBase, TextOurs, TextTheirs);
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('the stage inputs load: ' + ErrorText,
    FProvider.ConflictInputs(Snapshot, 'merge.txt', Base, Ours, Theirs,
      ErrorText));
  HeadBefore := Trim(string(RunGitCapture(FRepoRoot,
    ['rev-parse', 'HEAD'])));
  Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
    'merge.txt', Base, Ours, Theirs);
  try
    AssertTrue('the result is editable', Session.UpdateResult(TextResolved));
    AssertTrue('the result is staged: ' + ErrorText,
      Session.ResolveAndStage(ErrorText));
  finally
    Session.Free;
  end;
  HeadAfter := Trim(string(RunGitCapture(FRepoRoot,
    ['rev-parse', 'HEAD'])));
  AssertEquals('HEAD does not move', HeadBefore, HeadAfter);
  AssertTrue('the resolved bytes reach disk',
    ReadTestFile(RepoFileName('merge.txt')) = TextResolved);
  AssertEquals('the file is no longer unmerged', '',
    Trim(string(RunGitCapture(FRepoRoot,
      ['diff', '--name-only', '--diff-filter=U']))));
  AssertEquals('the resolved text is staged', 'M  merge.txt',
    Trim(string(RunGitCapture(FRepoRoot,
      ['status', '--porcelain', '--', 'merge.txt']))));
end;

procedure TMergeTests.ABaseThatCannotBeReadIsNotTakenForNone;
var
  Base, Ours, Theirs: UTF8String;
  Blob, BlobFile, ErrorText: string;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('merge.txt', TextBase, TextOurs, TextTheirs);
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  Blob := Trim(string(RunGitCapture(FRepoRoot, ['rev-parse',
    ':1:merge.txt'])));
  BlobFile := FRepoRoot + PathDelim + '.git' + PathDelim + 'objects' +
    PathDelim + Copy(Blob, 1, 2) + PathDelim + Copy(Blob, 3, MaxInt);
  FileSetAttr(BlobFile, faArchive);
  AssertTrue('the base version is lost: ' + BlobFile,
    SysUtils.DeleteFile(BlobFile));
  AssertFalse('a merge without the base it should have is refused',
    FProvider.ConflictInputs(Snapshot, 'merge.txt', Base, Ours, Theirs,
      ErrorText));
  AssertTrue('and says which command failed: ' + ErrorText,
    Pos(':1:merge.txt', ErrorText) > 0);
end;

procedure TMergeTests.AFileBothSidesAddedHasNoBase;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('merge.txt', TextBase, TextOurs, TextTheirs);
  RunFixtureGit(FRepoRoot, ['merge', '--abort']);
  RunFixtureGit(FRepoRoot, ['checkout', 'side']);
  WriteTestFile(RepoFileName('added.txt'), TextTheirs);
  RunFixtureGit(FRepoRoot, ['add', '--', 'added.txt']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'theirs adds']);
  RunFixtureGit(FRepoRoot, ['checkout', 'main']);
  WriteTestFile(RepoFileName('added.txt'), TextOurs);
  RunFixtureGit(FRepoRoot, ['add', '--', 'added.txt']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'ours adds']);
  RunMergeExpectingConflict;
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the inputs load: ' + ErrorText, FProvider.ConflictInputs(
    Snapshot, 'added.txt', Base, Ours, Theirs, ErrorText));
  AssertEquals('there is no version before both', '', string(Base));
  AssertEquals('ours is there', string(TextOurs), string(Ours));
end;

procedure TMergeTests.AGbkFileKeepsItsCharacters;
const
  Chinese: RawByteString = #$D6#$D0#$CE#$C4;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  SetFallbackCodePage(936);
  try
    BuildConflictRepo('merge.txt', 'one ' + Chinese + #10,
      'ours ' + Chinese + #10, 'theirs ' + Chinese + #10);
    Snapshot := RefreshRepo(ErrorText);
    AssertTrue(ErrorText, Assigned(Snapshot) and FProvider.ConflictInputs(
      Snapshot, 'merge.txt', Base, Ours, Theirs, ErrorText));
    Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
      'merge.txt', Base, Ours, Theirs);
    try
      AssertEquals('the sides are readable', 'ours 中文'#10,
        string(Session.Ours));
      AssertEquals('theirs 中文'#10, string(Session.Theirs));
      Session.StartFromConflictedFile;
      AssertTrue('so is the file with the markers', Pos('ours 中文',
        string(Session.ResultText)) > 0);
      Session.UpdateResult(UTF8Encode(UTF8Decode('both 中文'#10)));
      AssertTrue(ErrorText, Session.ResolveAndStage(ErrorText));
    finally
      Session.Free;
    end;
    AssertTrue('the bytes on disk are GBK as before',
      ReadTestFile(RepoFileName('merge.txt')) = 'both ' + Chinese + #10);
    AssertTrue('and in the index', RunGitCapture(FRepoRoot,
      ['show', ':merge.txt']) = 'both ' + Chinese + #10);
  finally
    SetFallbackCodePage(0);
  end;
end;

procedure TMergeTests.ASideInAnotherEncodingIsRefused;
const
  Chinese: array[0..3] of Byte = ($D6, $D0, $CE, $C4);
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('merge.txt', 'one'#10, 'ours 中文'#10,
    'theirs'#10);
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue(ErrorText, Assigned(Snapshot) and FProvider.ConflictInputs(
    Snapshot, 'merge.txt', Base, Ours, Theirs, ErrorText));
  Theirs := 'theirs    '#10;
  Move(Chinese, Theirs[7], SizeOf(Chinese));
  AssertEquals('the bytes of the side are no UTF-8', $D6, Ord(Theirs[7]));
  Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
    'merge.txt', Base, Ours, Theirs);
  try
    Session.UpdateResult('both'#10);
    AssertFalse('nothing is written', Session.ResolveAndStage(ErrorText));
    AssertTrue(ErrorText, Pos('encoding', ErrorText) > 0);
  finally
    Session.Free;
  end;
end;

procedure TMergeTests.TextResolveCommitsThroughVersionCheckedPath;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  Fresh: TTyRepositorySnapshot;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('merge.txt', TextBase, TextOurs, TextTheirs);
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('the stage inputs load: ' + ErrorText,
    FProvider.ConflictInputs(Snapshot, 'merge.txt', Base, Ours, Theirs,
      ErrorText));
  AssertTrue('the base input matches the base commit',
    string(Base) = string(TextBase));
  AssertTrue('the ours input matches the ours commit',
    string(Ours) = string(TextOurs));
  AssertTrue('the theirs input matches the theirs commit',
    string(Theirs) = string(TextTheirs));
  AssertFalse('the base input carries no markers',
    HasConflictMarkers(Base));
  AssertTrue('the worktree still carries markers',
    HasConflictMarkers(ReadTestFile(RepoFileName('merge.txt'))));
  Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
    'merge.txt', Base, Ours, Theirs);
  try
    AssertTrue('the result is editable', Session.UpdateResult(TextResolved));
    AssertTrue('the text resolve commits: ' + ErrorText,
      Session.Resolve('resolve the text conflict', ErrorText));
  finally
    Session.Free;
  end;
  AssertTrue('the resolved bytes reach disk',
    ReadTestFile(RepoFileName('merge.txt')) = TextResolved);
  AssertEquals('the resolve commits with the message',
    'resolve the text conflict',
    Trim(string(RunGitCapture(FRepoRoot, ['log', '-1', '--format=%s']))));
  Fresh := FTracker.Refresh(ErrorText);
  AssertTrue('the refresh after resolve succeeds: ' + ErrorText,
    Assigned(Fresh));
  AssertTrue('the merge operation concludes', Fresh.InProgressOperation = '');
end;

procedure TMergeTests.PasResolveWithValidSyntaxCommits;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('sample.pas', PasBase, PasOurs, PasTheirs);
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('the stage inputs load: ' + ErrorText,
    FProvider.ConflictInputs(Snapshot, 'sample.pas', Base, Ours, Theirs,
      ErrorText));
  Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
    'sample.pas', Base, Ours, Theirs);
  try
    Session.UpdateResult(PasResolved);
    AssertTrue('the valid pascal resolve commits: ' + ErrorText,
      Session.Resolve('resolve the pascal unit', ErrorText));
  finally
    Session.Free;
  end;
  AssertTrue('the resolved unit reaches disk',
    ReadTestFile(RepoFileName('sample.pas')) = PasResolved);
end;

procedure TMergeTests.PasWithSyntaxErrorRefusesNamingParseFailure;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  HeadAfter, HeadBefore: string;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('sample.pas', PasBase, PasOurs, PasTheirs);
  HeadBefore := Trim(string(RunGitCapture(FRepoRoot,
    ['rev-parse', 'HEAD'])));
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('the stage inputs load: ' + ErrorText,
    FProvider.ConflictInputs(Snapshot, 'sample.pas', Base, Ours, Theirs,
      ErrorText));
  Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
    'sample.pas', Base, Ours, Theirs);
  try
    Session.UpdateResult(PasBroken);
    AssertFalse('the broken pascal resolve refuses',
      Session.Resolve('resolve the broken unit', ErrorText));
  finally
    Session.Free;
  end;
  AssertTrue('the refusal names the parse failure: ' + ErrorText,
    Pos('pars', ErrorText) > 0);
  AssertTrue('the refusal names the path: ' + ErrorText,
    Pos('sample.pas', ErrorText) > 0);
  AssertTrue('the refused resolve leaves the markers on disk',
    HasConflictMarkers(ReadTestFile(RepoFileName('sample.pas'))));
  HeadAfter := Trim(string(RunGitCapture(FRepoRoot, ['rev-parse', 'HEAD'])));
  AssertTrue('the refused resolve moves no HEAD', HeadAfter = HeadBefore);
end;

procedure TMergeTests.LfmWithLeftoverMarkersRefuses;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  HeadAfter, HeadBefore: string;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('sample.lfm', LfmBase, LfmOurs, LfmTheirs);
  HeadBefore := Trim(string(RunGitCapture(FRepoRoot,
    ['rev-parse', 'HEAD'])));
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('the stage inputs load: ' + ErrorText,
    FProvider.ConflictInputs(Snapshot, 'sample.lfm', Base, Ours, Theirs,
      ErrorText));
  Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
    'sample.lfm', Base, Ours, Theirs);
  try
    Session.UpdateResult(LfmWithMarkers);
    AssertFalse('the marked lfm resolve refuses',
      Session.Resolve('resolve the marked form', ErrorText));
  finally
    Session.Free;
  end;
  AssertTrue('the refusal names the markers: ' + ErrorText,
    Pos('marker', ErrorText) > 0);
  HeadAfter := Trim(string(RunGitCapture(FRepoRoot, ['rev-parse', 'HEAD'])));
  AssertTrue('the refused resolve moves no HEAD', HeadAfter = HeadBefore);
end;

procedure TMergeTests.LfmResolveWithValidSyntaxCommits;
var
  Base, Ours, Theirs: UTF8String;
  ErrorText: string;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
begin
  BuildConflictRepo('sample.lfm', LfmBase, LfmOurs, LfmTheirs);
  Snapshot := RefreshRepo(ErrorText);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('the stage inputs load: ' + ErrorText,
    FProvider.ConflictInputs(Snapshot, 'sample.lfm', Base, Ours, Theirs,
      ErrorText));
  Session := TTyMergeSession.Create(FProvider, FStore, Snapshot,
    'sample.lfm', Base, Ours, Theirs);
  try
    Session.UpdateResult(LfmResolved);
    AssertTrue('the valid lfm resolve commits: ' + ErrorText,
      Session.Resolve('resolve the form', ErrorText));
  finally
    Session.Free;
  end;
  AssertTrue('the resolved form reaches disk',
    ReadTestFile(RepoFileName('sample.lfm')) = LfmResolved);
end;

procedure TMergeTests.PasLfmPairGroupsAsOneModule;
var
  FoundPair, FoundSingle: Boolean;
  I, J: Integer;
  Modules: TTyMergeModuleArray;
  Paths: array of UTF8String;
begin
  SetLength(Paths, 3);
  Paths[0] := 'unit1.pas';
  Paths[1] := 'unit1.lfm';
  Paths[2] := 'other.txt';
  Modules := GroupMergeConflicts(Paths);
  AssertEquals('the pair plus one file groups as two modules', 2,
    Length(Modules));
  FoundPair := False;
  FoundSingle := False;
  for I := 0 to High(Modules) do
  begin
    if Length(Modules[I].Paths) = 2 then
    begin
      FoundPair := (Modules[I].Name = 'unit1');
      for J := 0 to High(Modules[I].Paths) do
        AssertTrue('the pair module keeps repo-relative paths',
          Pos('/', string(Modules[I].Paths[J])) = 0);
    end;
    if Length(Modules[I].Paths) = 1 then
      FoundSingle := Modules[I].Paths[0] = 'other.txt';
  end;
  AssertTrue('the pas lfm pair groups as one module', FoundPair);
  AssertTrue('the unrelated file keeps its own module', FoundSingle);
end;

initialization
  RegisterTest(TMergeTests);

end.
