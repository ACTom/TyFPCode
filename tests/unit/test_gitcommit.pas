unit test_gitcommit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.process, tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.vcs.snapshot, tyfpcode.vcs.registry, tyfpcode.vcs.gitprovider;

const
  GitCommitFixtureTimeoutMs = QWord(15000);

type
  TGitCommitTests = class(TTestCase)
  private
    FGitExecutable: string;
    FProvider: TTyGitProvider;
    FRegistry: TTyRepositoryRegistry;
    FRepoRoot: string;
    FStore: TTyDocumentStore;
    FTempDir: string;
    function BaselineNotes: RawByteString;
    function FindDiffFile(const AFiles: TTyDiffFileArray;
      const APath: UTF8String): Integer;
    function FindHunkWithText(const AHunks: TTyDiffHunkArray;
      const AFragment: string): Integer;
    function DiffFileHasLineKind(const AFile: TTyDiffFile; AKind: Char;
      const AFragment: string): Boolean;
    function DiffFilesCarryText(const AFiles: TTyDiffFileArray;
      const APath: UTF8String; const AFragment: string): Boolean;
    function GitLogSingleLine(const AFormat: string): string;
    function GitShowHeadFile(const ARepoPath: UTF8String): UTF8String;
    function MessageFileName: string;
    function NotesFileName: string;
    function NotesWithEdits(ARowA: Integer; const ATextA: string;
      ARowB: Integer; const ATextB: string): RawByteString;
    function NotesWithInserts(AAfterRow: Integer; const ATextA: string;
      const ATextB: string): RawByteString;
    function OtherFileName: string;
    function RefreshRepo(out AError: string;
      out ARepository: TTyGitRepository): TTyRepositorySnapshot;
    procedure BuildFixtureRepository;
    procedure RunFixtureGit(const ADirectory: string;
      const AArguments: array of string);
    function RunGitCapture(const ADirectory: string;
      const AArguments: array of string): UTF8String;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FileStageStagesTheWholeFile;
    procedure FileUnstageReturnsTheWholeFile;
    procedure HunkStageSplitsTheFixtureChange;
    procedure HunkUnstageReturnsOneHunk;
    procedure LineStageStagesOnlySelectedLines;
    procedure LineUnstageReturnsSelectedLines;
    procedure StageRefusesOnMovedGeneration;
    procedure CommitWithDirtyOpenDocumentRefusesNamingThePath;
    procedure CommitAfterSaveSucceeds;
    procedure AmendKeepsAuthorshipSemantics;
  end;

implementation

function TGitCommitTests.BaselineNotes: RawByteString;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to 30 do
    Result := Result + 'row ' + IntToStr(I) + #10;
end;

function TGitCommitTests.NotesFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FRepoRoot) + 'notes.txt';
end;

function TGitCommitTests.OtherFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FRepoRoot) + 'other.txt';
end;

function TGitCommitTests.MessageFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + 'commit-msg.txt';
end;

function TGitCommitTests.NotesWithEdits(ARowA: Integer;
  const ATextA: string; ARowB: Integer;
  const ATextB: string): RawByteString;
var
  I: Integer;
  Line: string;
begin
  Result := '';
  for I := 1 to 30 do
  begin
    if I = ARowA then
      Line := ATextA
    else if (ARowB > 0) and (I = ARowB) then
      Line := ATextB
    else
      Line := 'row ' + IntToStr(I);
    Result := Result + Line + #10;
  end;
end;

function TGitCommitTests.NotesWithInserts(AAfterRow: Integer;
  const ATextA: string; const ATextB: string): RawByteString;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to 30 do
  begin
    Result := Result + 'row ' + IntToStr(I) + #10;
    if I = AAfterRow then
      Result := Result + ATextA + #10 + ATextB + #10;
  end;
end;

function TGitCommitTests.FindDiffFile(const AFiles: TTyDiffFileArray;
  const APath: UTF8String): Integer;
var
  I: Integer;
begin
  for I := 0 to High(AFiles) do
    if AFiles[I].Path = APath then
      Exit(I);
  Result := -1;
end;

function TGitCommitTests.FindHunkWithText(const AHunks: TTyDiffHunkArray;
  const AFragment: string): Integer;
var
  HunkIndex, LineIndex: Integer;
begin
  for HunkIndex := 0 to High(AHunks) do
    for LineIndex := 0 to High(AHunks[HunkIndex].Lines) do
      if Pos(AFragment, string(AHunks[HunkIndex].Lines[LineIndex].Text)) > 0 then
        Exit(HunkIndex);
  Result := -1;
end;

function TGitCommitTests.DiffFileHasLineKind(const AFile: TTyDiffFile;
  AKind: Char; const AFragment: string): Boolean;
var
  HunkIndex, LineIndex: Integer;
begin
  for HunkIndex := 0 to High(AFile.Hunks) do
    for LineIndex := 0 to High(AFile.Hunks[HunkIndex].Lines) do
      if (AFile.Hunks[HunkIndex].Lines[LineIndex].Kind = AKind) and
        (Pos(AFragment,
          string(AFile.Hunks[HunkIndex].Lines[LineIndex].Text)) > 0) then
        Exit(True);
  Result := False;
end;

function TGitCommitTests.DiffFilesCarryText(const AFiles: TTyDiffFileArray;
  const APath: UTF8String; const AFragment: string): Boolean;
var
  FileIndex, HunkIndex, LineIndex: Integer;
begin
  FileIndex := FindDiffFile(AFiles, APath);
  if FileIndex < 0 then
    Exit(False);
  for HunkIndex := 0 to High(AFiles[FileIndex].Hunks) do
    for LineIndex := 0 to High(AFiles[FileIndex].Hunks[HunkIndex].Lines) do
      if Pos(AFragment,
        string(AFiles[FileIndex].Hunks[HunkIndex].Lines[LineIndex].Text)) > 0 then
        Exit(True);
  Result := False;
end;

procedure TGitCommitTests.RunFixtureGit(const ADirectory: string;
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
    Deadline := GetTickCount64 + GitCommitFixtureTimeoutMs;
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

function TGitCommitTests.RunGitCapture(const ADirectory: string;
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
    Deadline := GetTickCount64 + GitCommitFixtureTimeoutMs;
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

procedure TGitCommitTests.BuildFixtureRepository;
begin
  FRepoRoot := IncludeTrailingPathDelimiter(FTempDir) + 'repo';
  if not ForceDirectories(FRepoRoot) then
    Fail('the fixture root cannot be created: ' + FRepoRoot);
  WriteTestFile(NotesFileName, BaselineNotes);
  WriteTestFile(OtherFileName, 'other one' + #10);
  RunFixtureGit(FRepoRoot, ['init', '-b', 'main']);
  RunFixtureGit(FRepoRoot, ['config', 'user.email',
    'tyfpcode@example.invalid']);
  RunFixtureGit(FRepoRoot, ['config', 'user.name', 'TyFPCode Fixture']);
  RunFixtureGit(FRepoRoot, ['config', 'commit.gpgsign', 'false']);
  RunFixtureGit(FRepoRoot, ['config', 'core.autocrlf', 'false']);
  RunFixtureGit(FRepoRoot, ['add', '-A']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'baseline']);
end;

procedure TGitCommitTests.SetUp;
begin
  inherited SetUp;
  FGitExecutable := FileSearch(GitDefaultExecutable,
    SysUtils.GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the commit suite',
    FGitExecutable <> '');
  FTempDir := CreateTestDirectory('tyfpcode gitcommit ');
  BuildFixtureRepository;
  FRegistry := TTyRepositoryRegistry.Create(FGitExecutable);
  FStore := TTyDocumentStore.Create;
  FProvider := TTyGitProvider.Create(FRepoRoot, FGitExecutable, FStore);
end;

procedure TGitCommitTests.TearDown;
var
  FailedPath: string;
begin
  FProvider.Free;
  FProvider := nil;
  FStore.Free;
  FStore := nil;
  FRegistry.Free;
  FRegistry := nil;
  AssertTrue('the gitcommit test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TGitCommitTests.RefreshRepo(out AError: string;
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

function TGitCommitTests.GitLogSingleLine(const AFormat: string): string;
begin
  Result := Trim(string(RunGitCapture(FRepoRoot,
    ['log', '-1', '--format=' + AFormat])));
end;

function TGitCommitTests.GitShowHeadFile(
  const ARepoPath: UTF8String): UTF8String;
begin
  Result := RunGitCapture(FRepoRoot, ['show', 'HEAD:' + string(ARepoPath)]);
end;

procedure TGitCommitTests.FileStageStagesTheWholeFile;
var
  ErrorText: string;
  PathIndex: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(OtherFileName, 'other one' + #10 + 'other two' + #10);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('file stage stages the whole file: ' + ErrorText,
    FProvider.Stage(Snapshot, StageFileSelection('other.txt'), ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after stage succeeds: ' + ErrorText,
    Assigned(Snapshot));
  PathIndex := Snapshot.FindPath('other.txt');
  AssertTrue('other.txt is listed', PathIndex >= 0);
  AssertTrue('other.txt is staged', Snapshot.Paths[PathIndex].Staged);
  AssertFalse('other.txt keeps no unstaged remainder',
    Snapshot.Paths[PathIndex].Unstaged);
end;

procedure TGitCommitTests.FileUnstageReturnsTheWholeFile;
var
  ErrorText: string;
  PathIndex: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(OtherFileName, 'other one' + #10 + 'other two' + #10);
  RunFixtureGit(FRepoRoot, ['add', '--', 'other.txt']);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertTrue('file unstage returns the whole file: ' + ErrorText,
    FProvider.Unstage(Snapshot, StageFileSelection('other.txt'),
      ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after unstage succeeds: ' + ErrorText,
    Assigned(Snapshot));
  PathIndex := Snapshot.FindPath('other.txt');
  AssertTrue('other.txt is listed', PathIndex >= 0);
  AssertFalse('other.txt keeps no staged change',
    Snapshot.Paths[PathIndex].Staged);
  AssertTrue('other.txt is unstaged again',
    Snapshot.Paths[PathIndex].Unstaged);
end;

procedure TGitCommitTests.HunkStageSplitsTheFixtureChange;
var
  ErrorText: string;
  HunkIndex, PathIndex, StagedIndex: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(NotesFileName,
    NotesWithEdits(3, 'row 03 staged edit', 25, 'row 25 worktree edit'));
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertEquals('the fixture change arrives as two hunks', 2,
    Length(Snapshot.DiffFiles[0].Hunks));
  HunkIndex := FindHunkWithText(Snapshot.DiffFiles[0].Hunks,
    'row 03 staged edit');
  AssertTrue('the staged edit hunk is found', HunkIndex >= 0);
  AssertTrue('hunk stage stages one hunk: ' + ErrorText,
    FProvider.Stage(Snapshot,
      StageHunkSelection('notes.txt', HunkIndex), ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after hunk stage succeeds: ' + ErrorText,
    Assigned(Snapshot));
  PathIndex := Snapshot.FindPath('notes.txt');
  AssertTrue('notes.txt stays staged', Snapshot.Paths[PathIndex].Staged);
  AssertTrue('notes.txt keeps an unstaged remainder',
    Snapshot.Paths[PathIndex].Unstaged);
  StagedIndex := FindDiffFile(Snapshot.StagedFiles, 'notes.txt');
  AssertTrue('the staged diff holds notes.txt', StagedIndex >= 0);
  AssertEquals('the staged diff holds one hunk', 1,
    Length(Snapshot.StagedFiles[StagedIndex].Hunks));
  AssertTrue('the staged hunk carries the staged edit',
    DiffFileHasLineKind(Snapshot.StagedFiles[StagedIndex], '+',
      'row 03 staged edit'));
  AssertFalse('the staged hunk carries no worktree edit',
    DiffFilesCarryText(Snapshot.StagedFiles, 'notes.txt',
      'row 25 worktree edit'));
  AssertTrue('the worktree diff keeps the remaining edit',
    DiffFilesCarryText(Snapshot.DiffFiles, 'notes.txt',
      'row 25 worktree edit'));
end;

procedure TGitCommitTests.HunkUnstageReturnsOneHunk;
var
  ErrorText: string;
  HunkIndex, PathIndex: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(NotesFileName,
    NotesWithEdits(3, 'row 03 first edit', 25, 'row 25 second edit'));
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  AssertEquals('both edits arrive staged as two hunks', 2,
    Length(Snapshot.StagedFiles[0].Hunks));
  HunkIndex := FindHunkWithText(Snapshot.StagedFiles[0].Hunks,
    'row 03 first edit');
  AssertTrue('the first staged hunk is found', HunkIndex >= 0);
  AssertTrue('hunk unstage returns one hunk: ' + ErrorText,
    FProvider.Unstage(Snapshot,
      StageHunkSelection('notes.txt', HunkIndex), ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after hunk unstage succeeds: ' + ErrorText,
    Assigned(Snapshot));
  PathIndex := Snapshot.FindPath('notes.txt');
  AssertTrue('notes.txt stays staged', Snapshot.Paths[PathIndex].Staged);
  AssertTrue('notes.txt regains an unstaged hunk',
    Snapshot.Paths[PathIndex].Unstaged);
  AssertTrue('the staged diff keeps the second edit',
    DiffFilesCarryText(Snapshot.StagedFiles, 'notes.txt',
      'row 25 second edit'));
  AssertFalse('the staged diff loses the returned edit',
    DiffFilesCarryText(Snapshot.StagedFiles, 'notes.txt',
      'row 03 first edit'));
  AssertTrue('the worktree diff regains the returned edit',
    DiffFilesCarryText(Snapshot.DiffFiles, 'notes.txt',
      'row 03 first edit'));
end;

procedure TGitCommitTests.LineStageStagesOnlySelectedLines;
var
  AddedIndex, HunkIndex, LineIndex: Integer;
  AddedLines: array of Integer;
  ErrorText: string;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
  StagedIndex: Integer;
begin
  WriteTestFile(NotesFileName,
    NotesWithInserts(10, 'inserted-alpha-line', 'inserted-beta-line'));
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  HunkIndex := FindHunkWithText(Snapshot.DiffFiles[0].Hunks,
    'inserted-alpha-line');
  AssertTrue('the insert hunk is found', HunkIndex >= 0);
  SetLength(AddedLines, 0);
  for LineIndex := 0 to High(
    Snapshot.DiffFiles[0].Hunks[HunkIndex].Lines) do
    if (Snapshot.DiffFiles[0].Hunks[HunkIndex].Lines[LineIndex].Kind = '+') and
      (Pos('inserted-alpha-line',
        string(Snapshot.DiffFiles[0].Hunks[HunkIndex].Lines[
          LineIndex].Text)) > 0) then
    begin
      AddedIndex := Length(AddedLines);
      SetLength(AddedLines, AddedIndex + 1);
      AddedLines[AddedIndex] := LineIndex;
    end;
  AssertEquals('one added line is selected', 1, Length(AddedLines));
  AssertTrue('line stage stages only selected lines: ' + ErrorText,
    FProvider.Stage(Snapshot,
      StageLineSelection('notes.txt', HunkIndex, AddedLines), ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after line stage succeeds: ' + ErrorText,
    Assigned(Snapshot));
  StagedIndex := FindDiffFile(Snapshot.StagedFiles, 'notes.txt');
  AssertTrue('the staged diff holds notes.txt', StagedIndex >= 0);
  AssertTrue('the staged hunk carries the selected line',
    DiffFileHasLineKind(Snapshot.StagedFiles[StagedIndex], '+',
      'inserted-alpha-line'));
  AssertFalse('the staged hunk carries no unselected line',
    DiffFilesCarryText(Snapshot.StagedFiles, 'notes.txt',
      'inserted-beta-line'));
  AssertTrue('the worktree diff keeps the unselected line',
    DiffFileHasLineKind(Snapshot.DiffFiles[
      FindDiffFile(Snapshot.DiffFiles, 'notes.txt')], '+',
      'inserted-beta-line'));
end;

procedure TGitCommitTests.LineUnstageReturnsSelectedLines;
var
  AddedIndex, HunkIndex, LineIndex: Integer;
  AddedLines: array of Integer;
  ErrorText: string;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(NotesFileName,
    NotesWithInserts(10, 'inserted-alpha-line', 'inserted-beta-line'));
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  HunkIndex := FindHunkWithText(Snapshot.StagedFiles[0].Hunks,
    'inserted-beta-line');
  AssertTrue('the staged insert hunk is found', HunkIndex >= 0);
  SetLength(AddedLines, 0);
  for LineIndex := 0 to High(
    Snapshot.StagedFiles[0].Hunks[HunkIndex].Lines) do
    if (Snapshot.StagedFiles[0].Hunks[HunkIndex].Lines[LineIndex].Kind = '+') and
      (Pos('inserted-beta-line',
        string(Snapshot.StagedFiles[0].Hunks[HunkIndex].Lines[
          LineIndex].Text)) > 0) then
    begin
      AddedIndex := Length(AddedLines);
      SetLength(AddedLines, AddedIndex + 1);
      AddedLines[AddedIndex] := LineIndex;
    end;
  AssertEquals('one staged line is selected', 1, Length(AddedLines));
  AssertTrue('line unstage returns selected lines: ' + ErrorText,
    FProvider.Unstage(Snapshot,
      StageLineSelection('notes.txt', HunkIndex, AddedLines), ErrorText));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after line unstage succeeds: ' + ErrorText,
    Assigned(Snapshot));
  AssertTrue('the staged diff keeps the unselected line',
    DiffFilesCarryText(Snapshot.StagedFiles, 'notes.txt',
      'inserted-alpha-line'));
  AssertFalse('the staged diff loses the returned line',
    DiffFilesCarryText(Snapshot.StagedFiles, 'notes.txt',
      'inserted-beta-line'));
  AssertTrue('the worktree diff regains the returned line',
    DiffFilesCarryText(Snapshot.DiffFiles, 'notes.txt',
      'inserted-beta-line'));
end;

procedure TGitCommitTests.StageRefusesOnMovedGeneration;
var
  ErrorText: string;
  Fresh: TTyRepositorySnapshot;
  PathIndex: Integer;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(NotesFileName, NotesWithEdits(3, 'row 03 first', 0, ''));
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  WriteTestFile(NotesFileName,
    NotesWithEdits(3, 'row 03 first', 25, 'row 25 second'));
  AssertFalse('stage refuses on a moved generation',
    FProvider.Stage(Snapshot, StageFileSelection('notes.txt'), ErrorText));
  AssertTrue('the refusal names the moved generation: ' + ErrorText,
    Pos('generation', ErrorText) > 0);
  Fresh := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after refusal succeeds: ' + ErrorText,
    Assigned(Fresh));
  PathIndex := Fresh.FindPath('notes.txt');
  AssertTrue('notes.txt is listed', PathIndex >= 0);
  AssertFalse('the refused stage stages nothing',
    Fresh.Paths[PathIndex].Staged);
end;

procedure TGitCommitTests.CommitWithDirtyOpenDocumentRefusesNamingThePath;
var
  Document: TTyDocument;
  DocumentIndex: Integer;
  ErrorText: string;
  HeadBefore: UTF8String;
  HeadNow: UTF8String;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(NotesFileName, NotesWithEdits(3, 'row 03 staged one', 0, ''));
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  HeadBefore := Snapshot.HeadOid;
  DocumentIndex := FStore.Open(NotesFileName);
  Document := FStore.Documents[DocumentIndex];
  Document.ReplaceText(Document.Text + 'live unsaved line' + #10);
  AssertTrue('the open document is dirty', Document.Modified);
  AssertFalse('commit refuses with a dirty open document',
    FProvider.Commit(Snapshot, 'commit the staged row edit', ErrorText));
  AssertTrue('the refusal names the unsaved state: ' + ErrorText,
    Pos('unsaved', ErrorText) > 0);
  AssertTrue('the refusal names the dirty path: ' + ErrorText,
    Pos('notes.txt', ErrorText) > 0);
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after refusal succeeds: ' + ErrorText,
    Assigned(Snapshot));
  HeadNow := Snapshot.HeadOid;
  AssertTrue('the refused commit moves no HEAD',
    HeadNow = HeadBefore);
end;

procedure TGitCommitTests.CommitAfterSaveSucceeds;
var
  Document: TTyDocument;
  DocumentIndex: Integer;
  ErrorText: string;
  MessageDocument: TTyDocument;
  MessageIndex: Integer;
  Repository: TTyGitRepository;
  Shown: UTF8String;
  Snapshot: TTyRepositorySnapshot;
begin
  WriteTestFile(NotesFileName, NotesWithEdits(3, 'row 03 staged one', 0, ''));
  RunFixtureGit(FRepoRoot, ['add', '--', 'notes.txt']);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  DocumentIndex := FStore.Open(NotesFileName);
  Document := FStore.Documents[DocumentIndex];
  Document.ReplaceText(Document.Text + 'live second line' + #10);
  Document.Save;
  AssertFalse('the saved document is clean', Document.Modified);
  WriteTestFile(MessageFileName, 'placeholder' + #10);
  MessageIndex := FStore.Open(MessageFileName);
  MessageDocument := FStore.Documents[MessageIndex];
  MessageDocument.ReplaceText('commit the staged row edit');
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after save succeeds: ' + ErrorText,
    Assigned(Snapshot));
  AssertTrue('commit after save succeeds: ' + ErrorText,
    FProvider.Commit(Snapshot, MessageDocument.Text, ErrorText));
  AssertEquals('the commit message entry is the document text',
    'commit the staged row edit', GitLogSingleLine('%s'));
  Shown := GitShowHeadFile('notes.txt');
  AssertTrue('the commit records the staged content',
    Pos('row 03 staged one', string(Shown)) > 0);
  AssertFalse('the commit excludes later saved content',
    Pos('live second line', string(Shown)) > 0);
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after commit succeeds: ' + ErrorText,
    Assigned(Snapshot));
end;

procedure TGitCommitTests.AmendKeepsAuthorshipSemantics;
var
  AuthorAfter, AuthorBefore: string;
  ErrorText: string;
  HeadAfter: UTF8String;
  HeadBefore: UTF8String;
  Repository: TTyGitRepository;
  Snapshot: TTyRepositorySnapshot;
begin
  AuthorBefore := GitLogSingleLine('%an/%ae');
  WriteTestFile(OtherFileName, 'other one' + #10 + 'other two' + #10);
  RunFixtureGit(FRepoRoot, ['add', '--', 'other.txt']);
  Snapshot := RefreshRepo(ErrorText, Repository);
  AssertTrue('the refresh succeeds: ' + ErrorText, Assigned(Snapshot));
  HeadBefore := Snapshot.HeadOid;
  AssertTrue('amend succeeds: ' + ErrorText,
    FProvider.Amend(Snapshot, 'amended baseline message', ErrorText));
  AuthorAfter := GitLogSingleLine('%an/%ae');
  AssertEquals('amend keeps the authorship from git.exe', AuthorBefore,
    AuthorAfter);
  AssertEquals('amend records the new message', 'amended baseline message',
    GitLogSingleLine('%s'));
  Snapshot := Repository.Refresh(ErrorText);
  AssertTrue('the refresh after amend succeeds: ' + ErrorText,
    Assigned(Snapshot));
  HeadAfter := Snapshot.HeadOid;
  AssertTrue('amend moves HEAD', HeadAfter <> HeadBefore);
  AssertTrue('amend leaves a clean worktree note',
    Snapshot.FindPath('other.txt') < 0);
end;

initialization
  RegisterTest(TGitCommitTests);

end.
