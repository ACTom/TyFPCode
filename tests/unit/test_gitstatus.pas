unit test_gitstatus;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.process, tyfpcode.vcs.snapshot, tyfpcode.vcs.registry;

const
  GitStatusFixtureTimeoutMs = QWord(15000);
  GitStatusMissingExecutable = 'missing-git-no-such-binary-77.exe';

type
  TGitStatusTests = class(TTestCase)
  private
    FGitExecutable: string;
    FOuterRoot: string;
    FNestedRoot: string;
    FRegistry: TTyRepositoryRegistry;
    FTempDir: string;
    function AsciiFileName: string;
    function NewFileName: string;
    function NonAsciiName: UnicodeString;
    function NonAsciiNameUtf8: UTF8String;
    function RefreshOuter(out AError: string;
      out ARepository: TTyGitRepository): TTyRepositorySnapshot;
    procedure BuildFixtureRepository;
    procedure RunFixtureGit(const ADirectory: string;
      const AArguments: array of string);
    procedure WriteAsciiFile(const APath: string;
      const AContent: RawByteString);
    procedure WriteUnicodeFile(const ADirectory: string;
      const AName: UnicodeString; const AContent: RawByteString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure DiscoveryFindsTheNestedRoot;
    procedure UnchangedGenerationsReuseTheSnapshot;
    procedure ARefreshWritesNothingIntoTheRepository;
    procedure StagedVersusUnstagedSplitMatchesTheFixture;
    procedure NonAsciiPathsSurviveTheZSplit;
    procedure WorktreeDiffArrivesAsHunksWithLineMapping;
    procedure DirtyWorktreeInvalidatesTheReusedSnapshot;
    procedure MissingGitRefusesEveryRefresh;
  end;

function FixtureBytesEqual(const A, B: UTF8String): Boolean;

implementation

uses
  Windows;

function FixtureBytesEqual(const A, B: UTF8String): Boolean;
begin
  if Length(A) <> Length(B) then
    Exit(False);
  if Length(A) = 0 then
    Exit(True);
  Result := CompareByte(A[1], B[1], Length(A)) = 0;
end;

function TGitStatusTests.AsciiFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FOuterRoot) + 'ascii.txt';
end;

function TGitStatusTests.NewFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FOuterRoot) + 'newfile.txt';
end;

function TGitStatusTests.NonAsciiName: UnicodeString;
begin
  Result := 'unit-' + WideChar($4E2D) + WideChar($6587) + '.pas';
end;

function TGitStatusTests.NonAsciiNameUtf8: UTF8String;
begin
  Result := UTF8Encode(NonAsciiName);
end;

procedure TGitStatusTests.RunFixtureGit(const ADirectory: string;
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
    Deadline := GetTickCount64 + GitStatusFixtureTimeoutMs;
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

procedure TGitStatusTests.WriteAsciiFile(const APath: string;
  const AContent: RawByteString);
begin
  WriteTestFile(APath, AContent);
end;

procedure TGitStatusTests.WriteUnicodeFile(const ADirectory: string;
  const AName: UnicodeString; const AContent: RawByteString);
var
  FullName: UnicodeString;
  Handle: THandle;
  Written: DWord;
begin
  FullName := UnicodeString(ADirectory) +
    UnicodeString(PathDelim) + AName;
  Handle := Windows.CreateFileW(PWideChar(FullName), GENERIC_WRITE, 0,
    nil, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
  if Handle = THandle(INVALID_HANDLE_VALUE) then
    Fail('the fixture file cannot be created: ' +
      IntToStr(GetLastError));
  try
    if Length(AContent) > 0 then
      if not Windows.WriteFile(Handle, AContent[1], Length(AContent),
        Written, nil) then
        Fail('the fixture file cannot be written');
  finally
    Windows.CloseHandle(Handle);
  end;
end;

procedure TGitStatusTests.BuildFixtureRepository;
begin
  FOuterRoot := IncludeTrailingPathDelimiter(FTempDir) + 'outer';
  FNestedRoot := IncludeTrailingPathDelimiter(FOuterRoot) + 'nested';
  if not ForceDirectories(FNestedRoot) then
    Fail('the fixture roots cannot be created: ' + FNestedRoot);
  WriteAsciiFile(AsciiFileName, 'line one' + #10 + 'line two' + #10);
  WriteUnicodeFile(FOuterRoot, NonAsciiName,
    'unit fixture;' + #10 + 'end.' + #10);
  RunFixtureGit(FOuterRoot, ['init', '-b', 'main']);
  RunFixtureGit(FOuterRoot, ['add', '-A']);
  RunFixtureGit(FOuterRoot, ['commit', '-m', 'baseline']);
  WriteUnicodeFile(FOuterRoot, NonAsciiName,
    'unit fixture;' + #10 + '// staged change' + #10 + 'end.' + #10);
  RunFixtureGit(FOuterRoot, ['add', '-A']);
  WriteAsciiFile(AsciiFileName,
    'line one' + #10 + 'line two' + #10 + 'line three' + #10);
  WriteAsciiFile(NewFileName, 'untracked' + #10);
  WriteAsciiFile(IncludeTrailingPathDelimiter(FNestedRoot) +
    'nested.txt', 'nested one' + #10);
  RunFixtureGit(FNestedRoot, ['init', '-b', 'main']);
  RunFixtureGit(FNestedRoot, ['add', '-A']);
  RunFixtureGit(FNestedRoot, ['commit', '-m', 'nested baseline']);
end;

procedure TGitStatusTests.SetUp;
begin
  inherited SetUp;
  FGitExecutable := FileSearch(GitDefaultExecutable,
    SysUtils.GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the status suite',
    FGitExecutable <> '');
  FTempDir := CreateTestDirectory('tyfpcode gitstatus ');
  BuildFixtureRepository;
  FRegistry := TTyRepositoryRegistry.Create(FGitExecutable);
end;

procedure TGitStatusTests.TearDown;
var
  FailedPath: string;
begin
  FRegistry.Free;
  FRegistry := nil;
  AssertTrue('the gitstatus test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TGitStatusTests.RefreshOuter(out AError: string;
  out ARepository: TTyGitRepository): TTyRepositorySnapshot;
begin
  if not FRegistry.TryFind(FOuterRoot, ARepository) then
  begin
    FRegistry.Discover(FOuterRoot);
    if not FRegistry.TryFind(FOuterRoot, ARepository) then
      Fail('the outer fixture repository is discovered');
  end;
  Result := ARepository.Refresh(AError);
end;

procedure TGitStatusTests.DiscoveryFindsTheNestedRoot;
var
  Found: Integer;
  Nested, Outer: TTyGitRepository;
  NestedSnapshot: TTyRepositorySnapshot;
  NestedError: string;
begin
  Found := FRegistry.Discover(FOuterRoot);
  AssertEquals('the workspace root plus its nested repository are found',
    2, Found);
  AssertEquals('the registry holds one provider per root', 2,
    FRegistry.Count);
  AssertTrue('the outer root is registered',
    FRegistry.TryFind(FOuterRoot, Outer));
  AssertTrue('the nested root is registered',
    FRegistry.TryFind(FNestedRoot, Nested));
  AssertTrue('each root keeps its own provider', Outer <> Nested);
  AssertEquals('rediscovery keeps one provider per root', 2,
    FRegistry.Discover(FOuterRoot));
  AssertTrue('a nested file maps to the nested repository',
    FRegistry.RepositoryForPath(IncludeTrailingPathDelimiter(
      FNestedRoot) + 'nested.txt') = Nested);
  AssertTrue('an outer file maps to the outer repository',
    FRegistry.RepositoryForPath(AsciiFileName) = Outer);
  NestedSnapshot := Nested.Refresh(NestedError);
  AssertTrue('the nested repository refreshes: ' + NestedError,
    Assigned(NestedSnapshot));
  AssertEquals('the nested fixture is clean', 0,
    Length(NestedSnapshot.Paths));
end;

procedure TGitStatusTests.UnchangedGenerationsReuseTheSnapshot;
var
  ErrorText: string;
  First, Second: TTyRepositorySnapshot;
  Repository: TTyGitRepository;
begin
  First := RefreshOuter(ErrorText, Repository);
  AssertTrue('the first refresh succeeds: ' + ErrorText,
    Assigned(First));
  AssertEquals('no error text arrives on success', '', ErrorText);
  AssertTrue('the snapshot carries an index generation',
    First.IndexGeneration <> '');
  AssertTrue('the snapshot carries a scan generation',
    First.ScanGeneration <> '');
  Second := Repository.Refresh(ErrorText);
  AssertTrue('the second refresh succeeds: ' + ErrorText,
    Assigned(Second));
  AssertTrue('unchanged generations reuse the snapshot',
    Second = First);
end;

procedure TGitStatusTests.ARefreshWritesNothingIntoTheRepository;
var
  Before, ErrorText, Kept, Metadata: string;
  Repository: TTyGitRepository;
begin
  Kept := IncludeTrailingPathDelimiter(FNestedRoot) + 'nested.txt';
  Metadata := IncludeTrailingPathDelimiter(FNestedRoot) + '.git';
  WriteAsciiFile(IncludeTrailingPathDelimiter(FNestedRoot) + 'staged.txt',
    'staged'#10);
  RunFixtureGit(FNestedRoot, ['add', 'staged.txt']);
  AssertEquals('a committed file gets a new time and the same text', 0,
    FileSetDate(Kept, DateTimeToFileDate(Now - 1)));
  FRegistry.Discover(FOuterRoot);
  AssertTrue('the nested root is registered',
    FRegistry.TryFind(FNestedRoot, Repository));
  Before := TreeContents(Metadata);
  AssertNotNull('the repository refreshes', Repository.Refresh(ErrorText));
  AssertEquals('a refresh only reads', Before, TreeContents(Metadata));
end;

procedure TGitStatusTests.StagedVersusUnstagedSplitMatchesTheFixture;
var
  AsciiIndex, Behind, NewIndex, NonAsciiIndex: Integer;
  ErrorText: string;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  Snapshot := RefreshOuter(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText,
    Assigned(Snapshot));
  AsciiIndex := Snapshot.FindPath('ascii.txt');
  AssertTrue('ascii.txt is tracked', AsciiIndex >= 0);
  AssertFalse('ascii.txt carries no staged change',
    Snapshot.Paths[AsciiIndex].Staged);
  AssertTrue('ascii.txt carries an unstaged change',
    Snapshot.Paths[AsciiIndex].Unstaged);
  NonAsciiIndex := Snapshot.FindPath(NonAsciiNameUtf8);
  AssertTrue('the non-ASCII unit is tracked', NonAsciiIndex >= 0);
  AssertTrue('the non-ASCII unit carries a staged change',
    Snapshot.Paths[NonAsciiIndex].Staged);
  AssertFalse('the non-ASCII unit carries no unstaged change',
    Snapshot.Paths[NonAsciiIndex].Unstaged);
  NewIndex := Snapshot.FindPath('newfile.txt');
  AssertTrue('newfile.txt is listed', NewIndex >= 0);
  AssertTrue('newfile.txt is untracked',
    Snapshot.Paths[NewIndex].Untracked);
  AssertEquals('the fixture branch is reported', 'main',
    Snapshot.Branch);
  AssertFalse('the fixture is not detached', Snapshot.Detached);
  AssertEquals('the fixture HEAD is a full OID', 40,
    Length(Snapshot.HeadOid));
  Behind := Snapshot.Behind;
  AssertEquals('the fixture has no upstream behind', 0, Behind);
  AssertEquals('the fixture has no upstream ahead', 0, Snapshot.Ahead);
  AssertEquals('no merge is in progress', '',
    Snapshot.InProgressOperation);
  AssertEquals('no conflict stages are present', 0,
    Length(Snapshot.ConflictStages));
end;

procedure TGitStatusTests.NonAsciiPathsSurviveTheZSplit;
var
  ErrorText: string;
  Expected: UTF8String;
  Found: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  Expected := NonAsciiNameUtf8;
  Snapshot := RefreshOuter(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText,
    Assigned(Snapshot));
  Found := Snapshot.FindPath(Expected);
  AssertTrue('the non-ASCII path is found by its UTF-8 bytes',
    Found >= 0);
  AssertTrue('the stored path keeps the raw UTF-8 bytes',
    FixtureBytesEqual(Expected, Snapshot.Paths[Found].Path));
  AssertEquals('the byte length survives the split', Length(Expected),
    Length(Snapshot.Paths[Found].Path));
  AssertTrue('the path is never octal-quoted',
    Pos('\', RawByteString(Snapshot.Paths[Found].Path)) = 0);
end;

procedure TGitStatusTests.WorktreeDiffArrivesAsHunksWithLineMapping;
var
  ErrorText: string;
  FileIndex, LineIndex, HunkIndex, LastNew: Integer;
  HasAddedLine: Boolean;
  Line: TTyDiffLine;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  Snapshot := RefreshOuter(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText,
    Assigned(Snapshot));
  AssertEquals('the worktree diff holds the one unstaged file', 1,
    Length(Snapshot.DiffFiles));
  FileIndex := 0;
  AssertTrue('the diff file is ascii.txt',
    FixtureBytesEqual('ascii.txt', Snapshot.DiffFiles[FileIndex].Path));
  AssertEquals('the diff encoding is recorded once',
    SnapshotEncodingUtf8, Snapshot.DiffFiles[FileIndex].EncodingName);
  AssertEquals('the diff EOL is recorded once', SnapshotLineEndingLf,
    Snapshot.DiffFiles[FileIndex].LineEnding);
  AssertFalse('ascii.txt is not new',
    Snapshot.DiffFiles[FileIndex].IsNew);
  AssertFalse('ascii.txt is not deleted',
    Snapshot.DiffFiles[FileIndex].IsDeleted);
  AssertFalse('ascii.txt is not binary-degraded',
    Snapshot.DiffFiles[FileIndex].IsBinary);
  AssertTrue('ascii.txt arrives with hunks',
    Length(Snapshot.DiffFiles[FileIndex].Hunks) > 0);
  HasAddedLine := False;
  LastNew := Snapshot.DiffFiles[FileIndex].Hunks[0].NewStart - 1;
  for HunkIndex := 0 to High(Snapshot.DiffFiles[FileIndex].Hunks) do
    for LineIndex := 0 to High(
      Snapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines) do
    begin
      Line := Snapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines[
        LineIndex];
      case Line.Kind of
        ' ':
          begin
            AssertTrue('context lines map to the old side',
              Line.OldLine > 0);
            AssertTrue('context lines map to the new side',
              Line.NewLine > 0);
            AssertTrue('the new-side mapping advances',
              Line.NewLine > LastNew);
            LastNew := Line.NewLine;
          end;
        '+':
          begin
            AssertEquals('added lines map to the new side only', 0,
              Line.OldLine);
            AssertTrue('added lines carry a new line number',
              Line.NewLine > 0);
            AssertTrue('the new-side mapping advances',
              Line.NewLine > LastNew);
            LastNew := Line.NewLine;
            if Pos('line three', string(Line.Text)) > 0 then
              HasAddedLine := True;
          end;
        '-':
          AssertTrue('removed lines map to the old side only',
            (Line.OldLine > 0) and (Line.NewLine = 0));
        else
          Fail('every diff line carries a side mapping: ' +
            Line.Kind);
      end;
    end;
  AssertTrue('the added line is mapped', HasAddedLine);
  AssertTrue('the mapped lines reach the hunk start',
    LastNew >= Snapshot.DiffFiles[FileIndex].Hunks[0].NewStart);
end;

procedure TGitStatusTests.DirtyWorktreeInvalidatesTheReusedSnapshot;
var
  ErrorText: string;
  First, Third: TTyRepositorySnapshot;
  FirstScan: string;
  Repository: TTyGitRepository;
begin
  First := RefreshOuter(ErrorText, Repository);
  AssertTrue('the first refresh succeeds: ' + ErrorText,
    Assigned(First));
  FirstScan := First.ScanGeneration;
  WriteAsciiFile(AsciiFileName, 'line one' + #10 + 'line two' + #10 +
    'line three' + #10 + 'line four' + #10);
  Third := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after dirt succeeds: ' + ErrorText,
    Assigned(Third));
  AssertTrue('a dirty worktree rebuilds the snapshot', Third <> First);
  AssertTrue('the scan generation moves with the worktree',
    Third.ScanGeneration <> FirstScan);
end;

procedure TGitStatusTests.MissingGitRefusesEveryRefresh;
var
  ErrorText: string;
  EmptyRegistry: TTyRepositoryRegistry;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  EmptyRegistry := TTyRepositoryRegistry.Create(
    GitStatusMissingExecutable);
  try
    AssertFalse('no provider is available without git.exe',
      EmptyRegistry.GitAvailable);
    AssertEquals('discovery finds nothing without git.exe', 0,
      EmptyRegistry.Discover(FOuterRoot));
  finally
    EmptyRegistry.Free;
  end;
  Repository := TTyGitRepository.Create(FOuterRoot,
    GitStatusMissingExecutable);
  try
    Snapshot := Repository.Refresh(ErrorText);
    AssertTrue('refresh without git.exe yields no snapshot',
      Snapshot = nil);
    AssertTrue('the refusal names git.exe: ' + ErrorText,
      Pos(GitDefaultExecutable, ErrorText) > 0);
  finally
    Repository.Free;
  end;
end;

initialization
  RegisterTest(TGitStatusTests);

end.
