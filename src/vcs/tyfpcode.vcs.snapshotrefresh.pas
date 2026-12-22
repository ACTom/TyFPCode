unit tyfpcode.vcs.snapshotrefresh;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.vcs.snapshot;

type
  TTySnapshotRefreshPhase = (srpIdle, srpRunning, srpComplete);

  TTySnapshotRefresh = class
  private
    FAhead: Integer;
    FBehind: Integer;
    FBranch: UTF8String;
    FDetached: Boolean;
    FDiffBytes: UTF8String;
    FError: string;
    FExitCode: Integer;
    FExitObserved: Boolean;
    FGitExecutable: string;
    FHeadOid: UTF8String;
    FIndexGeneration: string;
    FProcesses: ITyProcessFactory;
    FPhase: TTySnapshotRefreshPhase;
    FRoot: string;
    FRunner: ITyProcessRunner;
    FScanGeneration: string;
    FSnapshot: TTyRepositorySnapshot;
    FStagedBytes: UTF8String;
    FStatusBytes: UTF8String;
    FStep: Integer;
    FStepCommand: string;
    FStepOutput: UTF8String;
    FStepStartedTick: QWord;
    FTriedBranchFallback: Boolean;
    FTreeOid: UTF8String;
    FWriteTreeFailed: Boolean;
    procedure CompleteRefresh;
    procedure FailRefresh(const AReason: string);
    procedure FinishStep;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ReleaseRunner;
    procedure StartStep;
    function StepArguments: TProcessArguments;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ARoot, AGitExecutable: string);
    destructor Destroy; override;
    procedure Start;
    procedure Poll;
    function TakeSnapshot: TTyRepositorySnapshot;
    property Error: string read FError;
    property Phase: TTySnapshotRefreshPhase read FPhase;
    property Root: string read FRoot;
    property Snapshot: TTyRepositorySnapshot read FSnapshot;
  end;

implementation

uses
  md5, tyfpcode.vcs.registry;

const
  RefreshStepStatus = 0;
  RefreshStepRevision = 1;
  RefreshStepCached = 2;
  RefreshStepWriteTree = 3;
  RefreshStepDiff = 4;
  RefreshStepAheadBehind = 5;

function RefreshOutputLine(const AOutput: UTF8String;
  AIndex: Integer): UTF8String;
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

function RefreshHashBytes(const ABytes: UTF8String): string;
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

function RefreshGitDir(const ARoot: string): string;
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

function RefreshInProgressOperation(const ARoot: string): string;
var
  GitDir: string;
begin
  Result := '';
  GitDir := RefreshGitDir(ARoot);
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

procedure RefreshConflictStages(const APaths: TTyPathStateArray;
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

constructor TTySnapshotRefresh.Create(const AProcesses: ITyProcessFactory;
  const ARoot, AGitExecutable: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FRoot := ARoot;
  FGitExecutable := AGitExecutable;
  FPhase := srpIdle;
end;

destructor TTySnapshotRefresh.Destroy;
begin
  ReleaseRunner;
  FSnapshot.Free;
  FProcesses := nil;
  inherited Destroy;
end;

procedure TTySnapshotRefresh.ReleaseRunner;
begin
  if not Assigned(FRunner) then
    Exit;
  FRunner.SetOnChunk(nil);
  FRunner.SetOnExit(nil);
  FRunner := nil;
end;

procedure TTySnapshotRefresh.FailRefresh(const AReason: string);
begin
  FError := AReason;
  FPhase := srpComplete;
  ReleaseRunner;
end;

procedure TTySnapshotRefresh.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if not AIsStdErr then
    FStepOutput := FStepOutput + AText;
end;

procedure TTySnapshotRefresh.HandleExit(Sender: TObject;
  AExitCode: Integer);
begin
  FExitCode := AExitCode;
  FExitObserved := True;
end;

function TTySnapshotRefresh.StepArguments: TProcessArguments;
var
  Args: TProcessArguments;
begin
  SetLength(Args, 0);
  case FStep of
    RefreshStepStatus:
      begin
        SetLength(Args, 3);
        Args[0] := 'status';
        Args[1] := '--porcelain=v1';
        Args[2] := '-z';
      end;
    RefreshStepRevision:
      if FTriedBranchFallback then
      begin
        SetLength(Args, 3);
        Args[0] := 'symbolic-ref';
        Args[1] := '--short';
        Args[2] := 'HEAD';
      end
      else
      begin
        SetLength(Args, 4);
        Args[0] := 'rev-parse';
        Args[1] := 'HEAD';
        Args[2] := '--abbrev-ref';
        Args[3] := 'HEAD';
      end;
    RefreshStepCached:
      begin
        SetLength(Args, 4);
        Args[0] := 'diff';
        Args[1] := '--cached';
        Args[2] := '--no-color';
        Args[3] := '--no-ext-diff';
      end;
    RefreshStepWriteTree:
      begin
        SetLength(Args, 1);
        Args[0] := 'write-tree';
      end;
    RefreshStepDiff:
      begin
        SetLength(Args, 3);
        Args[0] := 'diff';
        Args[1] := '--no-color';
        Args[2] := '--no-ext-diff';
      end;
    RefreshStepAheadBehind:
      begin
        SetLength(Args, 4);
        Args[0] := 'rev-list';
        Args[1] := '--left-right';
        Args[2] := '--count';
        Args[3] := '@{u}...HEAD';
      end;
  end;
  Result := Args;
end;

procedure TTySnapshotRefresh.StartStep;
var
  Arguments: TProcessArguments;
  I: Integer;
  Spec: TProcessSpec;
begin
  ReleaseRunner;
  FStepOutput := '';
  FExitCode := 0;
  FExitObserved := False;
  FStepStartedTick := GetTickCount64;
  FStepCommand := GitDefaultExecutable;
  Spec.Executable := FGitExecutable;
  Arguments := StepArguments;
  Spec.Arguments := GitSpawnArguments(Arguments);
  for I := 0 to High(Arguments) do
    FStepCommand := FStepCommand + ' ' + Arguments[I];
  Spec.WorkingDirectory := FRoot;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(Spec);
  except
    on E: Exception do
      FailRefresh(FStepCommand + ' could not start in ' + FRoot + ': ' +
        E.Message);
  end;
end;

procedure TTySnapshotRefresh.FinishStep;
var
  BehindText, BranchLine, HeadLine: UTF8String;
  Tab: Integer;
begin
  case FStep of
    RefreshStepStatus:
      begin
        if FExitCode <> 0 then
        begin
          FailRefresh(FStepCommand + ' reported exit code ' +
            IntToStr(FExitCode) + ' in ' + FRoot);
          Exit;
        end;
        FStatusBytes := FStepOutput;
      end;
    RefreshStepRevision:
      begin
        if FExitCode <> 0 then
        begin
          if not FTriedBranchFallback then
          begin
            FTriedBranchFallback := True;
            Exit;
          end;
          FailRefresh(FStepCommand + ' reported exit code ' +
            IntToStr(FExitCode) + ' in ' + FRoot);
          Exit;
        end;
        if FTriedBranchFallback then
        begin
          FHeadOid := '';
          FBranch := RefreshOutputLine(FStepOutput, 0);
          FDetached := False;
        end
        else
        begin
          HeadLine := RefreshOutputLine(FStepOutput, 0);
          BranchLine := RefreshOutputLine(FStepOutput, 1);
          if HeadLine = '' then
          begin
            FailRefresh('git.exe returned no HEAD oid in ' + FRoot);
            Exit;
          end;
          FHeadOid := HeadLine;
          if (BranchLine = '') or (BranchLine = 'HEAD') then
          begin
            FDetached := True;
            FBranch := '';
          end
          else
          begin
            FDetached := False;
            FBranch := BranchLine;
          end;
        end;
      end;
    RefreshStepCached:
      begin
        if FExitCode <> 0 then
        begin
          FailRefresh(FStepCommand + ' reported exit code ' +
            IntToStr(FExitCode) + ' in ' + FRoot);
          Exit;
        end;
        FStagedBytes := FStepOutput;
      end;
    RefreshStepWriteTree:
      begin
        if FExitCode <> 0 then
          FWriteTreeFailed := True
        else
          FTreeOid := RefreshOutputLine(FStepOutput, 0);
      end;
    RefreshStepDiff:
      begin
        if FExitCode <> 0 then
        begin
          FailRefresh(FStepCommand + ' reported exit code ' +
            IntToStr(FExitCode) + ' in ' + FRoot);
          Exit;
        end;
        FDiffBytes := FStepOutput;
      end;
    RefreshStepAheadBehind:
      begin
        FAhead := 0;
        FBehind := 0;
        if FExitCode = 0 then
        begin
          Tab := 0;
          while (Tab < Length(FStepOutput)) and
            (FStepOutput[Tab + 1] <> #9) do
            Inc(Tab);
          if (Tab < Length(FStepOutput)) and
            (FStepOutput[Tab + 1] = #9) then
          begin
            BehindText := RefreshOutputLine(
              Copy(FStepOutput, 1, Tab), 0);
            FBehind := StrToIntDef(string(BehindText), 0);
            FAhead := StrToIntDef(string(RefreshOutputLine(
              Copy(FStepOutput, Tab + 2,
                Length(FStepOutput) - Tab - 1), 0)), 0);
          end;
        end;
        CompleteRefresh;
        Exit;
      end;
  end;
  Inc(FStep);
end;

procedure TTySnapshotRefresh.CompleteRefresh;
var
  Conflicts: TTyConflictStageArray;
  Files: TTyDiffFileArray;
  Fresh: TTyRepositorySnapshot;
  Paths: TTyPathStateArray;
  StagedFiles: TTyDiffFileArray;
begin
  if not TryParsePorcelainV1Z(FStatusBytes, Paths) then
  begin
    FailRefresh('git.exe returned a status listing the snapshot ' +
      'cannot split in ' + FRoot);
    Exit;
  end;
  if not TryParseWorktreeDiff(FDiffBytes, Files) then
  begin
    FailRefresh('git.exe returned a diff the snapshot cannot map in ' +
      FRoot);
    Exit;
  end;
  if not TryParseWorktreeDiff(FStagedBytes, StagedFiles) then
  begin
    FailRefresh('git.exe returned a cached diff the snapshot cannot map ' +
      'in ' + FRoot);
    Exit;
  end;
  if FWriteTreeFailed then
    FIndexGeneration := string(FHeadOid) + ':cached:' +
      UTF8String(RefreshHashBytes(FStagedBytes))
  else
    FIndexGeneration := string(FHeadOid) + ':' + string(FTreeOid);
  FScanGeneration := IntToStr(Length(FDiffBytes)) + ':' +
    RefreshHashBytes(FDiffBytes);
  RefreshConflictStages(Paths, Conflicts);
  Fresh := TTyRepositorySnapshot.Create(FRoot, FGitExecutable, FHeadOid,
    FBranch, FDetached, FIndexGeneration, FScanGeneration, Paths, Files,
    StagedFiles, FAhead, FBehind, RefreshInProgressOperation(FRoot),
    Conflicts, Now);
  FSnapshot.Free;
  FSnapshot := Fresh;
  FError := '';
  FPhase := srpComplete;
  ReleaseRunner;
end;

procedure TTySnapshotRefresh.Start;
begin
  if FPhase = srpRunning then
    Exit;
  FError := '';
  FStep := 0;
  FTriedBranchFallback := False;
  FWriteTreeFailed := False;
  FStatusBytes := '';
  FStagedBytes := '';
  FDiffBytes := '';
  FTreeOid := '';
  FHeadOid := '';
  FBranch := '';
  FAhead := 0;
  FBehind := 0;
  FDetached := False;
  FPhase := srpRunning;
  StartStep;
end;

procedure TTySnapshotRefresh.Poll;
begin
  if FPhase <> srpRunning then
    Exit;
  if not Assigned(FRunner) then
    Exit;
  FRunner.Poll;
  if FExitObserved then
  begin
    FinishStep;
    if FPhase = srpRunning then
      StartStep;
    Exit;
  end;
  if GetTickCount64 - FStepStartedTick > GitSyncTimeoutMs then
  begin
    FRunner.RequestStop;
    FailRefresh(FStepCommand + ' timed out in ' + FRoot);
  end;
end;

function TTySnapshotRefresh.TakeSnapshot: TTyRepositorySnapshot;
begin
  Result := FSnapshot;
  FSnapshot := nil;
end;

end.
