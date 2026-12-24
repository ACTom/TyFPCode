unit tyfpcode.vcs.registry;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.vcs.snapshot;

const
  GitDefaultExecutable = 'git.exe';
  GitSyncTimeoutMs = QWord(15000);
  GitSyncPollSliceMs = 5;
  GitMissingText =
    'git.exe was not found, so repository status is unavailable';

function GitSpawnArguments(const AArguments: array of string): TProcessArguments;

const
  GitReadOnlyArgumentCount = 3;

type
  TTyGitRepository = class
  private
    FGitExecutable: string;
    FLastSnapshot: TTyRepositorySnapshot;
    FRoot: string;
    function RunGit(const AArguments: array of string;
      out AOutput: UTF8String; out AError: string): Boolean;
    function QueryHeadRevision(out AHeadOid, ABranch: UTF8String;
      out ADetached: Boolean; out AError: string): Boolean;
    function QueryIndexGeneration(const AHeadOid: UTF8String;
      out AGeneration: string; out AError: string): Boolean;
    procedure QueryAheadBehind(out AAhead, ABehind: Integer);
    function DetectInProgressOperation: string;
  public
    constructor Create(const ARoot, AGitExecutable: string);
    destructor Destroy; override;
    procedure Invalidate;
    function Refresh(out AError: string): TTyRepositorySnapshot;
    property GitExecutable: string read FGitExecutable;
    property Root: string read FRoot;
  end;

  TTyGitRepositoryArray = array of TTyGitRepository;

  TTyRepositoryRegistry = class
  private
    FGitExecutable: string;
    FRepositories: TTyGitRepositoryArray;
    function FindIndex(const AKey: string): Integer;
    function GetGitAvailable: Boolean;
    procedure RegisterEnclosingRepository(const ARoot: string);
    procedure RegisterRoot(const ARoot: string);
    procedure ScanNestedRepositories(const ARoot: string);
  public
    constructor Create(const AGitExecutable: string);
    destructor Destroy; override;
    function Discover(const AWorkspaceRoot: string): Integer;
    function Count: Integer;
    function GetRepository(AIndex: Integer): TTyGitRepository;
    function TryFind(const ARoot: string;
      out ARepository: TTyGitRepository): Boolean;
    function RepositoryForPath(const APath: string): TTyGitRepository;
    property GitAvailable: Boolean read GetGitAvailable;
    property GitExecutable: string read FGitExecutable;
  end;

function CanonicalRepositoryRoot(const APath: string): string;
function CanonicalRepositoryKey(const APath: string): string;
function EnclosingRepository(const AFolder: string): string;

implementation

uses
  md5;

function ResolveGitExecutable(const AWanted: string): string;
var
  Wanted: string;
begin
  if AWanted = '' then
    Wanted := GitDefaultExecutable
  else
    Wanted := AWanted;
  if ExtractFilePath(Wanted) = '' then
    Result := FileSearch(Wanted, GetEnvironmentVariable('PATH'))
  else if FileExists(Wanted) then
    Result := Wanted
  else
    Result := '';
end;

function GitSpawnArguments(const AArguments: array of string): TProcessArguments;
var
  Index: Integer;
begin
  SetLength(Result, Length(AArguments) + GitReadOnlyArgumentCount);
  Result[0] := '--no-optional-locks';
  Result[1] := '-c';
  Result[2] := 'diff.autoRefreshIndex=false';
  for Index := 0 to High(AArguments) do
    Result[Index + GitReadOnlyArgumentCount] := AArguments[Index];
end;

function RunGitOnce(const AGitExecutable, ARoot: string;
  const AArguments: array of string; out AOutput: UTF8String;
  out AError: string): Boolean;
var
  Command: string;
  Deadline: QWord;
  I: Integer;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  Result := False;
  AOutput := '';
  Command := GitDefaultExecutable;
  for I := 0 to High(AArguments) do
    Command := Command + ' ' + AArguments[I];
  Session := TTyProcessTreeSession.Create;
  try
    Spec.Executable := AGitExecutable;
    Spec.Arguments := GitSpawnArguments(AArguments);
    Spec.WorkingDirectory := ARoot;
    Spec.MaxBufferedBytes := 0;
    Spec.KeepInputOpen := False;
    try
      Session.Start(Spec);
    except
      on E: Exception do
      begin
        AError := Command + ' could not start in ' + ARoot + ': ' +
          E.Message;
        Exit(False);
      end;
    end;
    Deadline := GetTickCount64 + GitSyncTimeoutMs;
    while Session.Running do
    begin
      Session.Poll;
      if not Session.Running then
        Break;
      if GetTickCount64 >= Deadline then
      begin
        Session.RequestStop;
        Session.Poll;
        AError := Command + ' timed out in ' + ARoot;
        Exit(False);
      end;
      Sleep(GitSyncPollSliceMs);
    end;
    Session.Poll;
    AOutput := Session.StdOutText;
    if Session.ExitCode <> 0 then
    begin
      AError := Command + ' reported exit code ' +
        IntToStr(Session.ExitCode) + ' in ' + ARoot;
      Exit(False);
    end;
    AError := '';
    Result := True;
  finally
    Session.Free;
  end;
end;

function HashGitBytes(const ABytes: UTF8String): string;
var
  Copy: UTF8String;
  Digest: TMD5Digest;
  Empty: Byte;
begin
  Empty := 0;
  if Length(ABytes) = 0 then
    Digest := MD5Buffer(Empty, 0)
  else
  begin
    Copy := ABytes;
    UniqueString(Copy);
    Digest := MD5Buffer(Copy[1], Length(Copy));
  end;
  Result := MD5Print(Digest);
end;

function FindOutputByte(const AOutput: UTF8String; AByte: Char): Integer;
var
  I: Integer;
begin
  for I := 1 to Length(AOutput) do
    if AOutput[I] = AByte then
      Exit(I);
  Result := 0;
end;

function OutputLine(const AOutput: UTF8String; AIndex: Integer): UTF8String;
var
  Cursor, Seen, Start: Integer;
begin
  Result := '';
  Cursor := 1;
  Seen := 0;
  while Cursor <= Length(AOutput) + 1 do
  begin
    Start := Cursor;
    while (Cursor <= Length(AOutput)) and (AOutput[Cursor] <> #10) do
      Inc(Cursor);
    if Seen = AIndex then
    begin
      Result := Copy(AOutput, Start, Cursor - Start);
      while (Length(Result) > 0) and
        (Result[Length(Result)] in [#13, ' ', #9]) do
        Delete(Result, Length(Result), 1);
      Exit;
    end;
    Inc(Seen);
    Inc(Cursor);
  end;
end;

function NormalizedSeparators(const APath: string): string;
var
  I: Integer;
begin
  Result := APath;
  UniqueString(Result);
  for I := 1 to Length(Result) do
    if Result[I] = '/' then
      Result[I] := PathDelim;
end;

function IsWithinRoot(const APath, ARoot: string): Boolean;
var
  WithDelim: string;
begin
  if SameText(APath, ARoot) then
    Exit(True);
  WithDelim := IncludeTrailingPathDelimiter(ARoot);
  if Length(APath) <= Length(WithDelim) then
    Exit(False);
  Result := SameText(Copy(APath, 1, Length(WithDelim)), WithDelim);
end;

function IsRepositoryRoot(const ADirectory: string): Boolean;
var
  Marker: string;
begin
  Marker := IncludeTrailingPathDelimiter(ADirectory) + '.git';
  Result := DirectoryExists(Marker) or FileExists(Marker);
end;

function EnclosingRepository(const AFolder: string): string;
var
  Above: string;
begin
  Result := ExcludeTrailingPathDelimiter(AFolder);
  while (Result <> '') and not IsRepositoryRoot(Result) do
  begin
    Above := ExcludeTrailingPathDelimiter(ExtractFilePath(Result));
    if Above = Result then
      Exit(ExcludeTrailingPathDelimiter(AFolder));
    Result := Above;
  end;
  if Result = '' then
    Result := ExcludeTrailingPathDelimiter(AFolder);
end;

function ResolveGitDir(const ARoot: string): string;
var
  Candidate, FirstLine, Marker: string;
  Stream: TFileStream;
begin
  Result := '';
  Marker := IncludeTrailingPathDelimiter(ARoot) + '.git';
  if DirectoryExists(Marker) then
    Exit(Marker);
  if not FileExists(Marker) then
    Exit;
  Stream := TFileStream.Create(Marker, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(FirstLine, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(FirstLine[1], Stream.Size);
  finally
    Stream.Free;
  end;
  FirstLine := Trim(FirstLine);
  if Copy(FirstLine, 1, 8) <> 'gitdir: ' then
    Exit;
  Delete(FirstLine, 1, 8);
  Candidate := Trim(FirstLine);
  if Candidate = '' then
    Exit;
  if ExtractFilePath(Candidate) = '' then
    Candidate := IncludeTrailingPathDelimiter(ARoot) + Candidate;
  if DirectoryExists(Candidate) then
    Result := Candidate;
end;

procedure CollectConflictStages(const APaths: TTyPathStateArray;
  out AStages: TTyConflictStageArray);
var
  I: Integer;
begin
  SetLength(AStages, 0);
  for I := 0 to High(APaths) do
    if PorcelainEntryIsUnmerged(APaths[I].IndexCode,
      APaths[I].WorkTreeCode) then
    begin
      SetLength(AStages, Length(AStages) + 1);
      AStages[High(AStages)].Path := APaths[I].Path;
      AStages[High(AStages)].IndexCode := APaths[I].IndexCode;
      AStages[High(AStages)].WorkTreeCode := APaths[I].WorkTreeCode;
    end;
end;

function CanonicalRepositoryRoot(const APath: string): string;
begin
  Result := ExcludeTrailingPathDelimiter(ExpandFileName(APath));
end;

function CanonicalRepositoryKey(const APath: string): string;
begin
  Result := LowerCase(CanonicalRepositoryRoot(APath));
end;

constructor TTyGitRepository.Create(const ARoot, AGitExecutable: string);
begin
  inherited Create;
  FRoot := ARoot;
  FGitExecutable := ResolveGitExecutable(AGitExecutable);
end;

destructor TTyGitRepository.Destroy;
begin
  FLastSnapshot.Free;
  inherited Destroy;
end;

procedure TTyGitRepository.Invalidate;
begin
  FreeAndNil(FLastSnapshot);
end;

function TTyGitRepository.RunGit(const AArguments: array of string;
  out AOutput: UTF8String; out AError: string): Boolean;
begin
  Result := RunGitOnce(FGitExecutable, FRoot, AArguments, AOutput,
    AError);
end;

function TTyGitRepository.QueryHeadRevision(out AHeadOid,
  ABranch: UTF8String; out ADetached: Boolean;
  out AError: string): Boolean;
var
  BranchLine, HeadLine: UTF8String;
  InnerError: string;
  Output: UTF8String;
begin
  Result := False;
  AHeadOid := '';
  ABranch := '';
  ADetached := False;
  if not RunGit(['rev-parse', 'HEAD', '--abbrev-ref', 'HEAD'], Output,
    InnerError) then
  begin
    if not RunGit(['symbolic-ref', '--short', 'HEAD'], Output,
      InnerError) then
    begin
      AError := 'git.exe cannot read HEAD in ' + FRoot + ': ' +
        InnerError;
      Exit(False);
    end;
    ABranch := OutputLine(Output, 0);
    AError := '';
    Result := True;
    Exit;
  end;
  HeadLine := OutputLine(Output, 0);
  BranchLine := OutputLine(Output, 1);
  if HeadLine = '' then
  begin
    AError := 'git.exe returned no HEAD oid in ' + FRoot;
    Exit(False);
  end;
  AHeadOid := HeadLine;
  if (BranchLine = '') or (BranchLine = 'HEAD') then
  begin
    ADetached := True;
    ABranch := '';
  end
  else
  begin
    ADetached := False;
    ABranch := BranchLine;
  end;
  AError := '';
  Result := True;
end;

function TTyGitRepository.QueryIndexGeneration(const AHeadOid: UTF8String;
  out AGeneration: string; out AError: string): Boolean;
var
  CachedBytes: UTF8String;
  InnerError: string;
begin
  Result := False;
  AGeneration := '';
  if not RunGit(['diff', '--cached', '--no-color', '--no-ext-diff'],
    CachedBytes, InnerError) then
  begin
    AError := 'git.exe cannot read the index in ' + FRoot + ': ' +
      InnerError;
    Exit(False);
  end;
  AGeneration := string(AHeadOid) + ':cached:' + HashGitBytes(CachedBytes);
  AError := '';
  Result := True;
end;

procedure TTyGitRepository.QueryAheadBehind(out AAhead, ABehind: Integer);
var
  BehindText, CountText: UTF8String;
  ErrorText: string;
  Output: UTF8String;
  Tab: Integer;
begin
  AAhead := 0;
  ABehind := 0;
  if not RunGit(['rev-list', '--left-right', '--count', '@{u}...HEAD'],
    Output, ErrorText) then
    Exit;
  Tab := FindOutputByte(Output, #9);
  if Tab = 0 then
    Exit;
  BehindText := OutputLine(Copy(Output, 1, Tab - 1), 0);
  CountText := OutputLine(Copy(Output, Tab + 1,
    Length(Output) - Tab), 0);
  ABehind := StrToIntDef(string(BehindText), 0);
  AAhead := StrToIntDef(string(CountText), 0);
end;

function TTyGitRepository.DetectInProgressOperation: string;
var
  GitDir: string;
begin
  Result := '';
  GitDir := ResolveGitDir(FRoot);
  if GitDir = '' then
    Exit;
  if FileExists(GitDir + PathDelim + 'MERGE_HEAD') then
    Exit(SnapshotOperationMerge);
  if FileExists(GitDir + PathDelim + 'CHERRY_PICK_HEAD') then
    Exit(SnapshotOperationCherryPick);
  if FileExists(GitDir + PathDelim + 'REVERT_HEAD') then
    Exit(SnapshotOperationRevert);
  if DirectoryExists(GitDir + PathDelim + 'rebase-merge') then
    Exit(SnapshotOperationRebase);
  if DirectoryExists(GitDir + PathDelim + 'rebase-apply') then
    Exit(SnapshotOperationApply);
  if FileExists(GitDir + PathDelim + 'BISECT_LOG') then
    Exit(SnapshotOperationBisect);
end;

function TTyGitRepository.Refresh(
  out AError: string): TTyRepositorySnapshot;
var
  Ahead, Behind: Integer;
  Branch, HeadOid: UTF8String;
  Conflicts: TTyConflictStageArray;
  Detached: Boolean;
  DiffBytes, StatusBytes: UTF8String;
  Files: TTyDiffFileArray;
  IndexGeneration, ScanGeneration: string;
  Operation: string;
  Paths: TTyPathStateArray;
  StagedBytes: UTF8String;
  StagedFiles: TTyDiffFileArray;
begin
  Result := nil;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(nil);
  end;
  if not RunGit(['status', '--porcelain=v1', '-z'], StatusBytes,
    AError) then
    Exit(nil);
  if not QueryHeadRevision(HeadOid, Branch, Detached, AError) then
    Exit(nil);
  if not QueryIndexGeneration(HeadOid, IndexGeneration, AError) then
    Exit(nil);
  if not RunGit(['diff', '--no-color', '--no-ext-diff'], DiffBytes,
    AError) then
    Exit(nil);
  if not RunGit(['diff', '--cached', '--no-color', '--no-ext-diff'],
    StagedBytes, AError) then
    Exit(nil);
  ScanGeneration := IntToStr(Length(DiffBytes)) + ':' +
    HashGitBytes(DiffBytes);
  QueryAheadBehind(Ahead, Behind);
  if not TryParsePorcelainV1Z(StatusBytes, Paths) then
  begin
    AError := 'git.exe returned a status listing the snapshot ' +
      'cannot split in ' + FRoot;
    Exit(nil);
  end;
  if not TryParseWorktreeDiff(DiffBytes, Files) then
  begin
    AError := 'git.exe returned a diff the snapshot cannot map in ' +
      FRoot;
    Exit(nil);
  end;
  if not TryParseWorktreeDiff(StagedBytes, StagedFiles) then
  begin
    AError := 'git.exe returned a cached diff the snapshot cannot map in ' +
      FRoot;
    Exit(nil);
  end;
  CollectConflictStages(Paths, Conflicts);
  Operation := DetectInProgressOperation;
  if Assigned(FLastSnapshot) and
    (FLastSnapshot.IndexGeneration = IndexGeneration) and
    (FLastSnapshot.ScanGeneration = ScanGeneration) and
    (FLastSnapshot.HeadOid = HeadOid) and
    (FLastSnapshot.Branch = Branch) and
    (FLastSnapshot.Detached = Detached) and
    (FLastSnapshot.Ahead = Ahead) and
    (FLastSnapshot.Behind = Behind) then
  begin
    AError := '';
    Exit(FLastSnapshot);
  end;
  Result := TTyRepositorySnapshot.Create(FRoot, FGitExecutable, HeadOid,
    Branch, Detached, IndexGeneration, ScanGeneration, Paths, Files,
    StagedFiles, Ahead, Behind, Operation, Conflicts, Now);
  FLastSnapshot.Free;
  FLastSnapshot := Result;
  AError := '';
end;

constructor TTyRepositoryRegistry.Create(const AGitExecutable: string);
begin
  inherited Create;
  FGitExecutable := ResolveGitExecutable(AGitExecutable);
end;

destructor TTyRepositoryRegistry.Destroy;
var
  I: Integer;
begin
  for I := 0 to High(FRepositories) do
    FRepositories[I].Free;
  inherited Destroy;
end;

function TTyRepositoryRegistry.GetGitAvailable: Boolean;
begin
  Result := FGitExecutable <> '';
end;

function TTyRepositoryRegistry.FindIndex(const AKey: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FRepositories) do
    if CanonicalRepositoryKey(FRepositories[I].Root) = AKey then
      Exit(I);
  Result := -1;
end;

procedure TTyRepositoryRegistry.RegisterRoot(const ARoot: string);
var
  Repository: TTyGitRepository;
begin
  if ARoot = '' then
    Exit;
  if FindIndex(CanonicalRepositoryKey(ARoot)) >= 0 then
    Exit;
  Repository := TTyGitRepository.Create(ARoot, FGitExecutable);
  SetLength(FRepositories, Length(FRepositories) + 1);
  FRepositories[High(FRepositories)] := Repository;
end;

procedure TTyRepositoryRegistry.RegisterEnclosingRepository(
  const ARoot: string);
var
  ErrorText: string;
  Output: UTF8String;
  TopLevel: string;
begin
  if not RunGitOnce(FGitExecutable, ARoot,
    ['rev-parse', '--show-toplevel'], Output, ErrorText) then
    Exit;
  TopLevel := string(OutputLine(Output, 0));
  if TopLevel = '' then
    Exit;
  RegisterRoot(CanonicalRepositoryRoot(NormalizedSeparators(TopLevel)));
end;

procedure TTyRepositoryRegistry.ScanNestedRepositories(const ARoot: string);
var
  Entry: string;
  Info: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ARoot) + '*', faAnyFile,
    Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      if (Info.Attr and faDirectory) = 0 then
        Continue;
      if (Info.Attr and faSymLink) <> 0 then
        Continue;
      if SameText(Info.Name, '.git') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(ARoot) + Info.Name;
      if IsRepositoryRoot(Entry) then
        RegisterRoot(CanonicalRepositoryRoot(Entry));
      ScanNestedRepositories(Entry);
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
end;

function TTyRepositoryRegistry.Discover(
  const AWorkspaceRoot: string): Integer;
var
  Canonical: string;
begin
  if not GitAvailable then
    Exit(0);
  Canonical := CanonicalRepositoryRoot(AWorkspaceRoot);
  if Canonical = '' then
    Exit(Length(FRepositories));
  RegisterEnclosingRepository(Canonical);
  ScanNestedRepositories(Canonical);
  Result := Length(FRepositories);
end;

function TTyRepositoryRegistry.Count: Integer;
begin
  Result := Length(FRepositories);
end;

function TTyRepositoryRegistry.GetRepository(
  AIndex: Integer): TTyGitRepository;
begin
  Result := FRepositories[AIndex];
end;

function TTyRepositoryRegistry.TryFind(const ARoot: string;
  out ARepository: TTyGitRepository): Boolean;
var
  Index: Integer;
begin
  Index := FindIndex(CanonicalRepositoryKey(ARoot));
  Result := Index >= 0;
  if Result then
    ARepository := FRepositories[Index]
  else
    ARepository := nil;
end;

function TTyRepositoryRegistry.RepositoryForPath(
  const APath: string): TTyGitRepository;
var
  Best: string;
  Candidate: string;
  I: Integer;
begin
  Result := nil;
  Best := '';
  Candidate := CanonicalRepositoryRoot(APath);
  for I := 0 to High(FRepositories) do
    if IsWithinRoot(Candidate, FRepositories[I].Root) and
      (Length(FRepositories[I].Root) > Length(Best)) then
    begin
      Best := FRepositories[I].Root;
      Result := FRepositories[I];
    end;
end;

end.
