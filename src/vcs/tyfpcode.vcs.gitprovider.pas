unit tyfpcode.vcs.gitprovider;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.vcs.snapshot, tyfpcode.core.documentstore;

type
  TTyStageScope = (ssFile, ssHunk, ssLines);

  TTyStageSelection = record
    Path: UTF8String;
    Scope: TTyStageScope;
    HunkIndex: Integer;
    LineIndexes: array of Integer;
  end;

  TTyBranchNameArray = array of UTF8String;

  TTyTagNameArray = array of UTF8String;

  TTyHistoryRow = record
    Oid: UTF8String;
    Author: UTF8String;
    Subject: UTF8String;
  end;

  TTyHistoryRows = array of TTyHistoryRow;

  TTyBlameRow = record
    Oid: UTF8String;
    LineNumber: Integer;
    Text: UTF8String;
  end;

  TTyBlameRows = array of TTyBlameRow;

  TTyGitProvider = class
  private
    FGitExecutable: string;
    FRoot: string;
    FStore: TTyDocumentStore;
    function RunGit(const AArguments: array of string;
      out AOutput: UTF8String; out AError: string): Boolean;
    function CheckSnapshot(const ASnapshot: TTyRepositorySnapshot;
      out AError: string): Boolean;
    function FreshGenerations(out AIndexGeneration,
      AScanGeneration: string; out AError: string): Boolean;
    function CheckGenerations(const ASnapshot: TTyRepositorySnapshot;
      out AError: string): Boolean;
    function FindWorktreeFile(const ASnapshot: TTyRepositorySnapshot;
      const APath: UTF8String; out AFile: TTyDiffFile;
      out AError: string): Boolean;
    function FindStagedFile(const ASnapshot: TTyRepositorySnapshot;
      const APath: UTF8String; out AFile: TTyDiffFile;
      out AError: string): Boolean;
    function BuildPatch(const AFile: TTyDiffFile; AHunkIndex: Integer;
      const ALineIndexes: array of Integer; APartial, AUnstage: Boolean;
      out APatch: UTF8String; out AError: string): Boolean;
    function ApplyPatch(const APatch: UTF8String;
      out AError: string): Boolean;
    function AbsoluteForPath(const APath: UTF8String): string;
    function FindDirtyDocument(const ASnapshot: TTyRepositorySnapshot;
      out ADirtyPath: string): Boolean;
    function CommitIndex(const ASnapshot: TTyRepositorySnapshot;
      const AMessage: UnicodeString; AAlsoAmend: Boolean;
      out AError: string): Boolean;
    function PathWithinRoot(const APath: string): Boolean;
  public
    constructor Create(const ARoot, AGitExecutable: string;
      AStore: TTyDocumentStore);
    function SyncOpenDocuments(out AError: string): Boolean;
    function Stage(const ASnapshot: TTyRepositorySnapshot;
      const ASelection: TTyStageSelection; out AError: string): Boolean;
    function Unstage(const ASnapshot: TTyRepositorySnapshot;
      const ASelection: TTyStageSelection; out AError: string): Boolean;
    function Commit(const ASnapshot: TTyRepositorySnapshot;
      const AMessage: UnicodeString; out AError: string): Boolean;
    function Amend(const ASnapshot: TTyRepositorySnapshot;
      const AMessage: UnicodeString; out AError: string): Boolean;
    function ConflictInputs(const ASnapshot: TTyRepositorySnapshot;
      const APath: UTF8String; out ABase, AOurs, ATheirs: UTF8String;
      out AError: string): Boolean;
    function Fetch(out AError: string): Boolean;
    function Pull(const ASnapshot: TTyRepositorySnapshot;
      out AError: string): Boolean;
    function Push(out AError: string): Boolean;
    function CreateBranch(const ABranch: UTF8String;
      out AError: string): Boolean;
    function ListBranches(out ABranches: TTyBranchNameArray;
      out AError: string): Boolean;
    function SwitchBranch(const ASnapshot: TTyRepositorySnapshot;
      const ABranch: UTF8String; out AError: string): Boolean;
    function CreateTag(const ATag: UTF8String;
      out AError: string): Boolean;
    function ListTags(out ATags: TTyTagNameArray;
      out AError: string): Boolean;
    function StashSave(const AMessage: UnicodeString;
      out AError: string): Boolean;
    function StashPop(const ASnapshot: TTyRepositorySnapshot;
      out AError: string): Boolean;
    function History(AMaxCount: Integer; out ARows: TTyHistoryRows;
      out AError: string): Boolean;
    function Blame(const APath: UTF8String; out ARows: TTyBlameRows;
      out AError: string): Boolean;
    property GitExecutable: string read FGitExecutable;
    property Root: string read FRoot;
  end;

function StageFileSelection(const APath: UTF8String): TTyStageSelection;
function StageHunkSelection(const APath: UTF8String;
  AHunkIndex: Integer): TTyStageSelection;
function StageLineSelection(const APath: UTF8String; AHunkIndex: Integer;
  const ALineIndexes: array of Integer): TTyStageSelection;

implementation

uses
  tyfpcode.core.process, tyfpcode.vcs.registry, tyfpcode.core.document;

var
  StagePatchSerial: LongInt;

function SelectedPatchLine(const ALineIndexes: array of Integer;
  AIndex: Integer): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(ALineIndexes) do
    if ALineIndexes[I] = AIndex then
      Exit(True);
  Result := False;
end;

function StageFileSelection(const APath: UTF8String): TTyStageSelection;
begin
  Result.Path := APath;
  Result.Scope := ssFile;
  Result.HunkIndex := -1;
  SetLength(Result.LineIndexes, 0);
end;

function StageHunkSelection(const APath: UTF8String;
  AHunkIndex: Integer): TTyStageSelection;
begin
  Result.Path := APath;
  Result.Scope := ssHunk;
  Result.HunkIndex := AHunkIndex;
  SetLength(Result.LineIndexes, 0);
end;

function StageLineSelection(const APath: UTF8String; AHunkIndex: Integer;
  const ALineIndexes: array of Integer): TTyStageSelection;
var
  I: Integer;
begin
  Result.Path := APath;
  Result.Scope := ssLines;
  Result.HunkIndex := AHunkIndex;
  SetLength(Result.LineIndexes, Length(ALineIndexes));
  for I := 0 to High(ALineIndexes) do
    Result.LineIndexes[I] := ALineIndexes[I];
end;

constructor TTyGitProvider.Create(const ARoot, AGitExecutable: string;
  AStore: TTyDocumentStore);
begin
  inherited Create;
  FRoot := ARoot;
  FGitExecutable := AGitExecutable;
  FStore := AStore;
end;

function TTyGitProvider.RunGit(const AArguments: array of string;
  out AOutput: UTF8String; out AError: string): Boolean;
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
    Spec.Executable := FGitExecutable;
    SetLength(Spec.Arguments, Length(AArguments));
    for I := 0 to High(AArguments) do
      Spec.Arguments[I] := AArguments[I];
    Spec.WorkingDirectory := FRoot;
    Spec.MaxBufferedBytes := 0;
    Spec.KeepInputOpen := False;
    try
      Session.Start(Spec);
    except
      on E: Exception do
      begin
        AError := Command + ' could not start in ' + FRoot + ': ' +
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
        AError := Command + ' timed out in ' + FRoot;
        Exit(False);
      end;
      Sleep(GitSyncPollSliceMs);
    end;
    Session.Poll;
    AOutput := Session.StdOutText;
    if Session.ExitCode <> 0 then
    begin
      AError := Command + ' reported exit code ' +
        IntToStr(Session.ExitCode) + ' in ' + FRoot;
      Exit(False);
    end;
    AError := '';
    Result := True;
  finally
    Session.Free;
  end;
end;

function TTyGitProvider.CheckSnapshot(const ASnapshot: TTyRepositorySnapshot;
  out AError: string): Boolean;
begin
  Result := False;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied for ' + FRoot;
    Exit;
  end;
  if not SameText(ASnapshot.Root, FRoot) then
  begin
    AError := 'the snapshot belongs to another repository: ' +
      ASnapshot.Root;
    Exit;
  end;
  AError := '';
  Result := True;
end;

function TTyGitProvider.FreshGenerations(out AIndexGeneration,
  AScanGeneration: string; out AError: string): Boolean;
var
  Fresh: TTyRepositorySnapshot;
  Repository: TTyGitRepository;
begin
  Result := False;
  AIndexGeneration := '';
  AScanGeneration := '';
  Repository := TTyGitRepository.Create(FRoot, FGitExecutable);
  try
    Fresh := Repository.Refresh(AError);
    if not Assigned(Fresh) then
      Exit(False);
    AIndexGeneration := Fresh.IndexGeneration;
    AScanGeneration := Fresh.ScanGeneration;
  finally
    Repository.Free;
  end;
  AError := '';
  Result := True;
end;

function TTyGitProvider.CheckGenerations(
  const ASnapshot: TTyRepositorySnapshot; out AError: string): Boolean;
var
  FreshIndex, FreshScan: string;
begin
  Result := False;
  if not FreshGenerations(FreshIndex, FreshScan, AError) then
    Exit(False);
  if (FreshIndex <> ASnapshot.IndexGeneration) or
    (FreshScan <> ASnapshot.ScanGeneration) then
  begin
    AError := 'the repository generation moved since the snapshot ' +
      'was taken in ' + FRoot;
    Exit(False);
  end;
  AError := '';
  Result := True;
end;

function TTyGitProvider.FindWorktreeFile(
  const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
  out AFile: TTyDiffFile; out AError: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  AFile := Default(TTyDiffFile);
  for I := 0 to High(ASnapshot.DiffFiles) do
    if ASnapshot.DiffFiles[I].Path = APath then
    begin
      AFile := ASnapshot.DiffFiles[I];
      AError := '';
      Exit(True);
    end;
  AError := 'the path is not in the snapshot: ' + string(APath);
end;

function TTyGitProvider.FindStagedFile(
  const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
  out AFile: TTyDiffFile; out AError: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  AFile := Default(TTyDiffFile);
  for I := 0 to High(ASnapshot.StagedFiles) do
    if ASnapshot.StagedFiles[I].Path = APath then
    begin
      AFile := ASnapshot.StagedFiles[I];
      AError := '';
      Exit(True);
    end;
  AError := 'the path carries no staged change in the snapshot: ' +
    string(APath);
end;

function TTyGitProvider.BuildPatch(const AFile: TTyDiffFile;
  AHunkIndex: Integer; const ALineIndexes: array of Integer;
  APartial, AUnstage: Boolean; out APatch: UTF8String;
  out AError: string): Boolean;
var
  Body: UTF8String;
  Dropped: Boolean;
  HasChange: Boolean;
  Hunk: TTyDiffHunk;
  I: Integer;
  NewCount, OldCount, StartNew, StartOld: Integer;
  NewSide, OldSide: UTF8String;
  Prefix: Char;
begin
  Result := False;
  APatch := '';
  if (AHunkIndex < 0) or (AHunkIndex > High(AFile.Hunks)) then
  begin
    AError := 'the hunk is not in the snapshot: ' + string(AFile.Path) +
      ' hunk ' + IntToStr(AHunkIndex);
    Exit;
  end;
  if APartial and (Length(ALineIndexes) = 0) then
  begin
    AError := 'no lines were selected for staging in ' +
      string(AFile.Path);
    Exit;
  end;
  Hunk := AFile.Hunks[AHunkIndex];
  if APartial then
    for I := 0 to High(ALineIndexes) do
      if (ALineIndexes[I] < 0) or (ALineIndexes[I] > High(Hunk.Lines)) then
      begin
        AError := 'the line is not in the snapshot: ' +
          string(AFile.Path) + ' line ' + IntToStr(ALineIndexes[I]);
        Exit;
      end;
  Body := '';
  HasChange := False;
  OldCount := 0;
  NewCount := 0;
  if AUnstage then
  begin
    StartOld := Hunk.NewStart;
    StartNew := Hunk.NewStart;
  end
  else
  begin
    StartOld := Hunk.OldStart;
    StartNew := Hunk.NewStart;
  end;
  for I := 0 to High(Hunk.Lines) do
  begin
    Prefix := #0;
    Dropped := False;
    if AUnstage then
      case Hunk.Lines[I].Kind of
        ' ':
          Prefix := ' ';
        '+':
          if (not APartial) or SelectedPatchLine(ALineIndexes, I) then
            Prefix := '-'
          else
            Prefix := ' ';
        '-':
          if (not APartial) or SelectedPatchLine(ALineIndexes, I) then
            Prefix := '+'
          else
            Dropped := True;
      end
    else if APartial and (Hunk.Lines[I].Kind <> ' ') and
      not SelectedPatchLine(ALineIndexes, I) then
    begin
      if Hunk.Lines[I].Kind = '-' then
        Prefix := ' '
      else
        Dropped := True;
    end
    else
      Prefix := Hunk.Lines[I].Kind;
    if Dropped or (Prefix = #0) then
      Continue;
    Body := Body + Prefix + Hunk.Lines[I].Text;
    if Hunk.Lines[I].HasCarriageReturn then
      Body := Body + #13;
    Body := Body + #10;
    if Prefix in [' ', '-'] then
      Inc(OldCount);
    if Prefix in [' ', '+'] then
      Inc(NewCount);
    if Prefix in ['-', '+'] then
      HasChange := True;
  end;
  if not HasChange then
  begin
    AError := 'the selection holds no changes to stage in ' +
      string(AFile.Path);
    Exit;
  end;
  if AFile.IsNew then
    OldSide := '/dev/null'
  else
    OldSide := 'a/' + AFile.Path;
  if AFile.IsDeleted then
    NewSide := '/dev/null'
  else
    NewSide := 'b/' + AFile.Path;
  APatch := 'diff --git a/' + AFile.Path + ' b/' + AFile.Path + #10 +
    '--- ' + OldSide + #10 + '+++ ' + NewSide + #10 +
    '@@ -' + UTF8String(IntToStr(StartOld)) + ',' +
    UTF8String(IntToStr(OldCount)) + ' +' +
    UTF8String(IntToStr(StartNew)) + ',' +
    UTF8String(IntToStr(NewCount)) + ' @@' + #10 + Body;
  AError := '';
  Result := True;
end;

function TTyGitProvider.ApplyPatch(const APatch: UTF8String;
  out AError: string): Boolean;
var
  Arguments: array of string;
  Output: UTF8String;
  Stream: TFileStream;
  TempPath: string;
begin
  Result := False;
  TempPath := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-stage-' + IntToStr(GetProcessID) + '-' +
    IntToStr(InterlockedIncrement(StagePatchSerial)) + '.patch';
  Stream := TFileStream.Create(TempPath, fmCreate);
  try
    if Length(APatch) > 0 then
      Stream.WriteBuffer(APatch[1], Length(APatch));
  finally
    Stream.Free;
  end;
  try
    SetLength(Arguments, 3);
    Arguments[0] := 'apply';
    Arguments[1] := '--cached';
    Arguments[2] := TempPath;
    Result := RunGit(Arguments, Output, AError);
  finally
    SysUtils.DeleteFile(TempPath);
  end;
end;

function TTyGitProvider.AbsoluteForPath(const APath: UTF8String): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) +
    StringReplace(string(APath), '/', string(PathDelim), [rfReplaceAll]);
end;

function TTyGitProvider.FindDirtyDocument(
  const ASnapshot: TTyRepositorySnapshot; out ADirtyPath: string): Boolean;
var
  Absolute: string;
  DocumentIndex, I: Integer;
begin
  Result := False;
  ADirtyPath := '';
  if not Assigned(FStore) then
    Exit;
  for I := 0 to High(ASnapshot.Paths) do
  begin
    if not ASnapshot.Paths[I].Staged then
      Continue;
    Absolute := AbsoluteForPath(ASnapshot.Paths[I].Path);
    DocumentIndex := FStore.IndexOfPath(Absolute);
    if DocumentIndex < 0 then
      Continue;
    if FStore.Documents[DocumentIndex].Modified then
    begin
      ADirtyPath := FStore.Documents[DocumentIndex].Path;
      Exit(True);
    end;
  end;
end;

function TTyGitProvider.CommitIndex(const ASnapshot: TTyRepositorySnapshot;
  const AMessage: UnicodeString; AAlsoAmend: Boolean;
  out AError: string): Boolean;
var
  Arguments: array of string;
  DirtyPath: string;
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not CheckSnapshot(ASnapshot, AError) then
    Exit(False);
  if Trim(AMessage) = '' then
  begin
    AError := 'a commit message is required in ' + FRoot;
    Exit(False);
  end;
  if FindDirtyDocument(ASnapshot, DirtyPath) then
  begin
    AError := 'the document has unsaved changes: ' + DirtyPath;
    Exit(False);
  end;
  if AAlsoAmend then
  begin
    SetLength(Arguments, 4);
    Arguments[0] := 'commit';
    Arguments[1] := '--amend';
    Arguments[2] := '-m';
    Arguments[3] := string(UTF8Encode(AMessage));
  end
  else
  begin
    SetLength(Arguments, 3);
    Arguments[0] := 'commit';
    Arguments[1] := '-m';
    Arguments[2] := string(UTF8Encode(AMessage));
  end;
  Result := RunGit(Arguments, Output, AError);
end;

function TTyGitProvider.PathWithinRoot(const APath: string): Boolean;
var
  Candidate, RootCanonical, WithDelim: string;
begin
  Candidate := ExpandFileName(APath);
  RootCanonical :=
    ExcludeTrailingPathDelimiter(ExpandFileName(FRoot));
  if SameText(Candidate, RootCanonical) then
    Exit(True);
  WithDelim := IncludeTrailingPathDelimiter(RootCanonical);
  if Length(Candidate) <= Length(WithDelim) then
    Exit(False);
  Result := SameText(Copy(Candidate, 1, Length(WithDelim)), WithDelim);
end;

function TTyGitProvider.SyncOpenDocuments(out AError: string): Boolean;
var
  Document: TTyDocument;
  I: Integer;
begin
  Result := False;
  if not Assigned(FStore) then
  begin
    AError := '';
    Exit(True);
  end;
  for I := 0 to FStore.Count - 1 do
  begin
    Document := FStore.Documents[I];
    if not Assigned(Document) then
      Continue;
    if not PathWithinRoot(Document.Path) then
      Continue;
    if Document.Modified then
    begin
      if Document.ExternallyChanged then
      begin
        AError := 'The file changed on disk since it was opened: ' +
          Document.Path;
        Exit(False);
      end;
      Continue;
    end;
    if not Document.ExternallyChanged then
      Continue;
    if not FileExists(Document.Path) then
      Continue;
    try
      Document.Reload;
    except
      on E: Exception do
      begin
        AError := E.Message;
        Exit(False);
      end;
    end;
  end;
  AError := '';
  Result := True;
end;

function TTyGitProvider.Stage(const ASnapshot: TTyRepositorySnapshot;
  const ASelection: TTyStageSelection; out AError: string): Boolean;
var
  DiffFile: TTyDiffFile;
  Output: UTF8String;
  Patch: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not CheckSnapshot(ASnapshot, AError) then
    Exit(False);
  if not CheckGenerations(ASnapshot, AError) then
    Exit(False);
  case ASelection.Scope of
    ssFile:
      Result := RunGit(['add', '--', string(ASelection.Path)], Output,
        AError);
    ssHunk, ssLines:
      begin
        if not FindWorktreeFile(ASnapshot, ASelection.Path, DiffFile,
          AError) then
          Exit(False);
        if not BuildPatch(DiffFile, ASelection.HunkIndex,
          ASelection.LineIndexes, ASelection.Scope = ssLines, False, Patch,
          AError) then
          Exit(False);
        Result := ApplyPatch(Patch, AError);
      end;
  end;
end;

function TTyGitProvider.Unstage(const ASnapshot: TTyRepositorySnapshot;
  const ASelection: TTyStageSelection; out AError: string): Boolean;
var
  Output: UTF8String;
  Patch: UTF8String;
  StagedFile: TTyDiffFile;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not CheckSnapshot(ASnapshot, AError) then
    Exit(False);
  if not CheckGenerations(ASnapshot, AError) then
    Exit(False);
  case ASelection.Scope of
    ssFile:
      Result := RunGit(['reset', 'HEAD', '--', string(ASelection.Path)],
        Output, AError);
    ssHunk, ssLines:
      begin
        if not FindStagedFile(ASnapshot, ASelection.Path, StagedFile,
          AError) then
          Exit(False);
        if not BuildPatch(StagedFile, ASelection.HunkIndex,
          ASelection.LineIndexes, ASelection.Scope = ssLines, True, Patch,
          AError) then
          Exit(False);
        Result := ApplyPatch(Patch, AError);
      end;
  end;
end;

function TTyGitProvider.Commit(const ASnapshot: TTyRepositorySnapshot;
  const AMessage: UnicodeString; out AError: string): Boolean;
begin
  Result := CommitIndex(ASnapshot, AMessage, False, AError);
end;

function TTyGitProvider.Amend(const ASnapshot: TTyRepositorySnapshot;
  const AMessage: UnicodeString; out AError: string): Boolean;
begin
  Result := CommitIndex(ASnapshot, AMessage, True, AError);
end;

function TTyGitProvider.ConflictInputs(
  const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
  out ABase, AOurs, ATheirs: UTF8String; out AError: string): Boolean;
var
  StageError: string;
begin
  Result := False;
  ABase := '';
  AOurs := '';
  ATheirs := '';
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not CheckSnapshot(ASnapshot, AError) then
    Exit(False);
  if Trim(string(APath)) = '' then
  begin
    AError := 'a path is required for merge inputs in ' + FRoot;
    Exit(False);
  end;
  if not RunGit(['show', ':2:' + string(APath)], AOurs, StageError) then
  begin
    AError := 'the path carries no merge conflict in ' + FRoot + ': ' +
      string(APath);
    Exit(False);
  end;
  if not RunGit(['show', ':3:' + string(APath)], ATheirs, StageError) then
  begin
    AError := 'the path carries no merge conflict in ' + FRoot + ': ' +
      string(APath);
    Exit(False);
  end;
  if not RunGit(['show', ':1:' + string(APath)], ABase, StageError) then
    ABase := '';
  AError := '';
  Result := True;
end;

function TTyGitProvider.Fetch(out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  Result := RunGit(['fetch'], Output, AError);
end;

function TTyGitProvider.Pull(const ASnapshot: TTyRepositorySnapshot;
  out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not CheckSnapshot(ASnapshot, AError) then
    Exit(False);
  if not RunGit(['pull', '--ff-only'], Output, AError) then
    Exit(False);
  Result := SyncOpenDocuments(AError);
end;

function TTyGitProvider.Push(out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  Result := RunGit(['push'], Output, AError);
end;

function TTyGitProvider.CreateBranch(const ABranch: UTF8String;
  out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if Trim(string(ABranch)) = '' then
  begin
    AError := 'a branch name is required in ' + FRoot;
    Exit(False);
  end;
  Result := RunGit(['branch', string(ABranch)], Output, AError);
end;

function TTyGitProvider.ListBranches(out ABranches: TTyBranchNameArray;
  out AError: string): Boolean;
var
  Cursor, I, Start: Integer;
  Line: UTF8String;
  Output: UTF8String;
begin
  Result := False;
  SetLength(ABranches, 0);
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not RunGit(['for-each-ref', '--format=%(refname:short)',
    'refs/heads'], Output, AError) then
    Exit(False);
  Start := 1;
  for I := 1 to Length(Output) + 1 do
    if (I > Length(Output)) or (Output[I] = #10) then
    begin
      Line := Copy(Output, Start, I - Start);
      Start := I + 1;
      while (Length(Line) > 0) and (Line[Length(Line)] in [#13, ' ', #9]) do
        Delete(Line, Length(Line), 1);
      while (Length(Line) > 0) and (Line[1] in [' ', #9]) do
        Delete(Line, 1, 1);
      if Line = '' then
        Continue;
      Cursor := Length(ABranches);
      SetLength(ABranches, Cursor + 1);
      ABranches[Cursor] := Line;
    end;
  AError := '';
  Result := True;
end;

function TTyGitProvider.SwitchBranch(const ASnapshot: TTyRepositorySnapshot;
  const ABranch: UTF8String; out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not CheckSnapshot(ASnapshot, AError) then
    Exit(False);
  if Trim(string(ABranch)) = '' then
  begin
    AError := 'a branch name is required in ' + FRoot;
    Exit(False);
  end;
  if not RunGit(['checkout', string(ABranch)], Output, AError) then
    Exit(False);
  Result := SyncOpenDocuments(AError);
end;

function TTyGitProvider.CreateTag(const ATag: UTF8String;
  out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if Trim(string(ATag)) = '' then
  begin
    AError := 'a tag name is required in ' + FRoot;
    Exit(False);
  end;
  Result := RunGit(['tag', string(ATag)], Output, AError);
end;

function TTyGitProvider.ListTags(out ATags: TTyTagNameArray;
  out AError: string): Boolean;
var
  I, Start: Integer;
  Line: UTF8String;
  Output: UTF8String;
begin
  Result := False;
  SetLength(ATags, 0);
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not RunGit(['for-each-ref', '--format=%(refname:short)',
    'refs/tags'], Output, AError) then
    Exit(False);
  Start := 1;
  for I := 1 to Length(Output) + 1 do
    if (I > Length(Output)) or (Output[I] = #10) then
    begin
      Line := Copy(Output, Start, I - Start);
      Start := I + 1;
      while (Length(Line) > 0) and (Line[Length(Line)] in [#13, ' ', #9]) do
        Delete(Line, Length(Line), 1);
      while (Length(Line) > 0) and (Line[1] in [' ', #9]) do
        Delete(Line, 1, 1);
      if Line = '' then
        Continue;
      SetLength(ATags, Length(ATags) + 1);
      ATags[High(ATags)] := Line;
    end;
  AError := '';
  Result := True;
end;

function TTyGitProvider.StashSave(const AMessage: UnicodeString;
  out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if Trim(AMessage) = '' then
  begin
    AError := 'a stash message is required in ' + FRoot;
    Exit(False);
  end;
  if not RunGit(['stash', 'push', '-m', string(UTF8Encode(AMessage))],
    Output, AError) then
    Exit(False);
  Result := SyncOpenDocuments(AError);
end;

function TTyGitProvider.StashPop(const ASnapshot: TTyRepositorySnapshot;
  out AError: string): Boolean;
var
  Output: UTF8String;
begin
  Result := False;
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if not CheckSnapshot(ASnapshot, AError) then
    Exit(False);
  if not RunGit(['stash', 'pop'], Output, AError) then
    Exit(False);
  Result := SyncOpenDocuments(AError);
end;

function TTyGitProvider.History(AMaxCount: Integer;
  out ARows: TTyHistoryRows; out AError: string): Boolean;
var
  Field: UTF8String;
  Fields: array of UTF8String;
  I, Start, TabCount: Integer;
  Line: UTF8String;
  Output: UTF8String;
  Row: TTyHistoryRow;
begin
  Result := False;
  SetLength(ARows, 0);
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if AMaxCount < 1 then
  begin
    AError := 'a history limit is required in ' + FRoot;
    Exit(False);
  end;
  if not RunGit(['log', '--format=%H%x09%an%x09%s', '-n',
    IntToStr(AMaxCount)], Output, AError) then
    Exit(False);
  Start := 1;
  for I := 1 to Length(Output) + 1 do
    if (I > Length(Output)) or (Output[I] = #10) then
    begin
      Line := Copy(Output, Start, I - Start);
      Start := I + 1;
      while (Length(Line) > 0) and (Line[Length(Line)] = #13) do
        Delete(Line, Length(Line), 1);
      if Line = '' then
        Continue;
      SetLength(Fields, 0);
      Field := '';
      TabCount := 0;
      while Length(Line) > 0 do
      begin
        if Line[1] = #9 then
        begin
          SetLength(Fields, Length(Fields) + 1);
          Fields[High(Fields)] := Field;
          Field := '';
          Inc(TabCount);
          Delete(Line, 1, 1);
        end
        else
        begin
          Field := Field + Line[1];
          Delete(Line, 1, 1);
        end;
      end;
      SetLength(Fields, Length(Fields) + 1);
      Fields[High(Fields)] := Field;
      if Length(Fields) <> 3 then
      begin
        AError := 'git.exe returned a history row the provider ' +
          'cannot map in ' + FRoot;
        Exit(False);
      end;
      Row.Oid := Fields[0];
      Row.Author := Fields[1];
      Row.Subject := Fields[2];
      SetLength(ARows, Length(ARows) + 1);
      ARows[High(ARows)] := Row;
    end;
  AError := '';
  Result := True;
end;

function TTyGitProvider.Blame(const APath: UTF8String;
  out ARows: TTyBlameRows; out AError: string): Boolean;
var
  Cursor, FinalLine, I, NumberStart, OrigLine, RowCount, Start: Integer;
  Line: UTF8String;
  Output: UTF8String;
  PendingLine: Integer;
  PendingOid: UTF8String;
  Row: TTyBlameRow;

  function IsHexDigit(AChar: Char): Boolean;
  begin
    Result := (AChar in ['0'..'9']) or (AChar in ['a'..'f']) or
      (AChar in ['A'..'F']);
  end;

  function TakeBlameNumber(const AText: UTF8String;
    var ACursor: Integer): Integer;
  var
    First: Integer;
  begin
    Result := -1;
    while (ACursor <= Length(AText)) and (AText[ACursor] = ' ') do
      Inc(ACursor);
    First := ACursor;
    while (ACursor <= Length(AText)) and (AText[ACursor] in ['0'..'9']) do
      Inc(ACursor);
    if ACursor = First then
      Exit;
    Result := StrToIntDef(Copy(AText, First, ACursor - First), -1);
  end;

begin
  Result := False;
  SetLength(ARows, 0);
  if FGitExecutable = '' then
  begin
    AError := GitMissingText;
    Exit(False);
  end;
  if Trim(string(APath)) = '' then
  begin
    AError := 'a path is required for blame in ' + FRoot;
    Exit(False);
  end;
  if not RunGit(['blame', '--porcelain', '--', string(APath)], Output,
    AError) then
    Exit(False);
  PendingOid := '';
  PendingLine := 0;
  Start := 1;
  for I := 1 to Length(Output) + 1 do
    if (I > Length(Output)) or (Output[I] = #10) then
    begin
      Line := Copy(Output, Start, I - Start);
      Start := I + 1;
      while (Length(Line) > 0) and (Line[Length(Line)] = #13) do
        Delete(Line, Length(Line), 1);
      if Line = '' then
        Continue;
      if Line[1] = #9 then
      begin
        if PendingOid = '' then
        begin
          AError := 'git.exe returned a blame row the provider ' +
            'cannot map in ' + FRoot;
          Exit(False);
        end;
        Row.Oid := PendingOid;
        Row.LineNumber := PendingLine;
        Row.Text := Copy(Line, 2, Length(Line) - 1);
        SetLength(ARows, Length(ARows) + 1);
        ARows[High(ARows)] := Row;
        Inc(PendingLine);
        Continue;
      end;
      if Length(Line) < 42 then
        Continue;
      RowCount := 0;
      for Cursor := 1 to 40 do
        if IsHexDigit(Line[Cursor]) then
          Inc(RowCount);
      if (RowCount <> 40) or (Line[41] <> ' ') then
        Continue;
      PendingOid := Copy(Line, 1, 40);
      NumberStart := 42;
      OrigLine := TakeBlameNumber(Line, NumberStart);
      FinalLine := TakeBlameNumber(Line, NumberStart);
      if (OrigLine < 1) or (FinalLine < 1) then
      begin
        AError := 'git.exe returned a blame row the provider ' +
          'cannot map in ' + FRoot;
        Exit(False);
      end;
      PendingLine := FinalLine;
    end;
  AError := '';
  Result := True;
end;

end.
