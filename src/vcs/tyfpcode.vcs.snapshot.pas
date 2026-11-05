unit tyfpcode.vcs.snapshot;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  SnapshotEncodingUtf8 = 'utf-8';
  SnapshotEncodingBinary = 'binary';
  SnapshotLineEndingLf = 'lf';
  SnapshotLineEndingCrlf = 'crlf';
  SnapshotLineEndingMixed = 'mixed';
  SnapshotLineEndingNone = 'none';
  SnapshotOperationMerge = 'merge';
  SnapshotOperationCherryPick = 'cherry-pick';
  SnapshotOperationRevert = 'revert';
  SnapshotOperationRebase = 'rebase';
  SnapshotOperationApply = 'am';
  SnapshotOperationBisect = 'bisect';

type
  TTyPathState = record
    Path: UTF8String;
    OriginalPath: UTF8String;
    IndexCode: Char;
    WorkTreeCode: Char;
    Staged: Boolean;
    Unstaged: Boolean;
    Untracked: Boolean;
    Ignored: Boolean;
  end;

  TTyPathStateArray = array of TTyPathState;

  TTyConflictStage = record
    Path: UTF8String;
    IndexCode: Char;
    WorkTreeCode: Char;
  end;

  TTyConflictStageArray = array of TTyConflictStage;

  TTyDiffLine = record
    Kind: Char;
    OldLine: Integer;
    NewLine: Integer;
    Text: UTF8String;
    HasCarriageReturn: Boolean;
  end;

  TTyDiffLineArray = array of TTyDiffLine;

  TTyDiffHunk = record
    OldStart: Integer;
    OldCount: Integer;
    NewStart: Integer;
    NewCount: Integer;
    Lines: TTyDiffLineArray;
  end;

  TTyDiffHunkArray = array of TTyDiffHunk;

  TTyDiffFile = record
    Path: UTF8String;
    OldPath: UTF8String;
    IsNew: Boolean;
    IsDeleted: Boolean;
    IsRenamed: Boolean;
    IsBinary: Boolean;
    EncodingName: string;
    LineEnding: string;
    Hunks: TTyDiffHunkArray;
  end;

  TTyDiffFileArray = array of TTyDiffFile;

  TTyRepositorySnapshot = class
  private
    FAhead: Integer;
    FBehind: Integer;
    FBranch: UTF8String;
    FConflictStages: TTyConflictStageArray;
    FDetached: Boolean;
    FDiffFiles: TTyDiffFileArray;
    FGitExecutable: string;
    FHeadOid: UTF8String;
    FInProgressOperation: string;
    FIndexGeneration: string;
    FPaths: TTyPathStateArray;
    FProviderTimestamp: TDateTime;
    FRoot: string;
    FScanGeneration: string;
    FStagedFiles: TTyDiffFileArray;
  public
    constructor Create(const ARoot, AGitExecutable: string;
      const AHeadOid, ABranch: UTF8String; ADetached: Boolean;
      const AIndexGeneration, AScanGeneration: string;
      const APaths: TTyPathStateArray; const ADiffFiles: TTyDiffFileArray;
      const AStagedFiles: TTyDiffFileArray;
      AAhead, ABehind: Integer; const AInProgressOperation: string;
      const AConflictStages: TTyConflictStageArray;
      AProviderTimestamp: TDateTime);
    function FindPath(const APath: UTF8String): Integer;
    property Ahead: Integer read FAhead;
    property Behind: Integer read FBehind;
    property Branch: UTF8String read FBranch;
    property ConflictStages: TTyConflictStageArray read FConflictStages;
    property Detached: Boolean read FDetached;
    property DiffFiles: TTyDiffFileArray read FDiffFiles;
    property GitExecutable: string read FGitExecutable;
    property HeadOid: UTF8String read FHeadOid;
    property IndexGeneration: string read FIndexGeneration;
    property InProgressOperation: string read FInProgressOperation;
    property Paths: TTyPathStateArray read FPaths;
    property ProviderTimestamp: TDateTime read FProviderTimestamp;
    property Root: string read FRoot;
    property ScanGeneration: string read FScanGeneration;
    property StagedFiles: TTyDiffFileArray read FStagedFiles;
  end;

function PorcelainEntryIsUnmerged(AIndexCode, AWorkTreeCode: Char): Boolean;
function TryParsePorcelainV1Z(const ABytes: UTF8String;
  out APaths: TTyPathStateArray): Boolean;
function TryParseWorktreeDiff(const ABytes: UTF8String;
  out AFiles: TTyDiffFileArray): Boolean;

implementation

type
  TTyDiffRawLine = record
    Text: UTF8String;
    HasCarriageReturn: Boolean;
  end;

  TTyDiffRawLines = array of TTyDiffRawLine;

function PorcelainEntryIsUnmerged(AIndexCode,
  AWorkTreeCode: Char): Boolean;
begin
  if (AIndexCode = 'U') or (AWorkTreeCode = 'U') then
    Exit(True);
  Result := (AIndexCode = 'A') or (AIndexCode = 'D');
  Result := Result and ((AWorkTreeCode = 'A') or (AWorkTreeCode = 'D'));
end;

function NextNulField(const ABytes: UTF8String; ACursor: Integer;
  out AField: UTF8String; out ANext: Integer): Boolean;
var
  Stop: Integer;
begin
  Result := False;
  AField := '';
  ANext := ACursor;
  if ACursor > Length(ABytes) then
    Exit;
  Stop := ACursor;
  while (Stop <= Length(ABytes)) and (ABytes[Stop] <> #0) do
    Inc(Stop);
  if Stop > Length(ABytes) then
    Exit;
  AField := Copy(ABytes, ACursor, Stop - ACursor);
  ANext := Stop + 1;
  Result := True;
end;

function TakePorcelainEntry(const AField: UTF8String;
  out AEntry: TTyPathState): Boolean;
begin
  Result := False;
  AEntry := Default(TTyPathState);
  if Length(AField) < 4 then
    Exit;
  if AField[3] <> ' ' then
    Exit;
  AEntry.IndexCode := AField[1];
  AEntry.WorkTreeCode := AField[2];
  AEntry.Path := Copy(AField, 4, Length(AField) - 3);
  AEntry.Untracked := (AEntry.IndexCode = '?') and
    (AEntry.WorkTreeCode = '?');
  AEntry.Ignored := (AEntry.IndexCode = '!') and
    (AEntry.WorkTreeCode = '!');
  AEntry.Staged := (AEntry.IndexCode <> ' ') and
    (AEntry.IndexCode <> '?') and (AEntry.IndexCode <> '!');
  AEntry.Unstaged := (AEntry.WorkTreeCode <> ' ') and
    (AEntry.WorkTreeCode <> '?') and (AEntry.WorkTreeCode <> '!');
  Result := True;
end;

function TryParsePorcelainV1Z(const ABytes: UTF8String;
  out APaths: TTyPathStateArray): Boolean;
var
  Cursor, EntryIndex, Next: Integer;
  Entry: TTyPathState;
  Field: UTF8String;
begin
  SetLength(APaths, 0);
  Result := False;
  if ABytes = '' then
    Exit(True);
  Cursor := 1;
  while Cursor <= Length(ABytes) do
  begin
    if not NextNulField(ABytes, Cursor, Field, Next) then
      Exit(False);
    Cursor := Next;
    if not TakePorcelainEntry(Field, Entry) then
      Exit(False);
    if (Entry.IndexCode = 'R') or (Entry.IndexCode = 'C') then
    begin
      if not NextNulField(ABytes, Cursor, Field, Next) then
        Exit(False);
      Cursor := Next;
      Entry.OriginalPath := Field;
    end;
    EntryIndex := Length(APaths);
    SetLength(APaths, EntryIndex + 1);
    APaths[EntryIndex] := Entry;
  end;
  Result := True;
end;

function SplitDiffLines(const ABytes: UTF8String): TTyDiffRawLines;
var
  I, Start: Integer;
  Line: TTyDiffRawLine;
begin
  SetLength(Result, 0);
  if ABytes = '' then
    Exit;
  Start := 1;
  for I := 1 to Length(ABytes) do
    if ABytes[I] = #10 then
    begin
      Line.Text := Copy(ABytes, Start, I - Start);
      Line.HasCarriageReturn := False;
      if (Length(Line.Text) > 0) and
        (Line.Text[Length(Line.Text)] = #13) then
      begin
        Line.HasCarriageReturn := True;
        Delete(Line.Text, Length(Line.Text), 1);
      end;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Line;
      Start := I + 1;
    end;
  if Start <= Length(ABytes) then
  begin
    Line.Text := Copy(ABytes, Start, Length(ABytes) - Start + 1);
    Line.HasCarriageReturn := False;
    if (Length(Line.Text) > 0) and
      (Line.Text[Length(Line.Text)] = #13) then
    begin
      Line.HasCarriageReturn := True;
      Delete(Line.Text, Length(Line.Text), 1);
    end;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Line;
  end;
end;

function StartsWithBytes(const AText,
  APrefix: UTF8String): Boolean;
begin
  Result := (Length(AText) >= Length(APrefix)) and
    (Copy(AText, 1, Length(APrefix)) = APrefix);
end;

function EndsWithBytes(const AText, ASuffix: UTF8String): Boolean;
begin
  Result := (Length(AText) >= Length(ASuffix)) and
    (Copy(AText, Length(AText) - Length(ASuffix) + 1,
      Length(ASuffix)) = ASuffix);
end;

function ConsumeDiffLiteral(const AText, ALiteral: UTF8String;
  var ACursor: Integer): Boolean;
begin
  Result := Copy(AText, ACursor, Length(ALiteral)) = ALiteral;
  if Result then
    Inc(ACursor, Length(ALiteral));
end;

function TakeDiffNumber(const AText: UTF8String; var ACursor: Integer;
  out AValue: Integer): Boolean;
var
  Start: Integer;
begin
  Result := False;
  AValue := 0;
  Start := ACursor;
  while (ACursor <= Length(AText)) and (AText[ACursor] in ['0'..'9']) do
    Inc(ACursor);
  if ACursor = Start then
    Exit;
  AValue := StrToIntDef(Copy(AText, Start, ACursor - Start), -1);
  Result := AValue >= 0;
end;

function TakeHunkHeader(const AText: UTF8String;
  out AHunk: TTyDiffHunk): Boolean;
var
  Cursor: Integer;
begin
  Result := False;
  AHunk := Default(TTyDiffHunk);
  Cursor := 1;
  if not ConsumeDiffLiteral(AText, '@@ -', Cursor) then
    Exit;
  if not TakeDiffNumber(AText, Cursor, AHunk.OldStart) then
    Exit;
  AHunk.OldCount := 1;
  if ConsumeDiffLiteral(AText, ',', Cursor) then
    if not TakeDiffNumber(AText, Cursor, AHunk.OldCount) then
      Exit;
  if not ConsumeDiffLiteral(AText, ' +', Cursor) then
    Exit;
  if not TakeDiffNumber(AText, Cursor, AHunk.NewStart) then
    Exit;
  AHunk.NewCount := 1;
  if ConsumeDiffLiteral(AText, ',', Cursor) then
    if not TakeDiffNumber(AText, Cursor, AHunk.NewCount) then
      Exit;
  if not ConsumeDiffLiteral(AText, ' @@', Cursor) then
    Exit;
  Result := True;
end;

function StripDiffPrefix(const AText: UTF8String): UTF8String;
begin
  if (Length(AText) > 2) and (AText[2] = '/') and
    ((AText[1] = 'a') or (AText[1] = 'b')) then
    Result := Copy(AText, 3, Length(AText) - 2)
  else
    Result := AText;
end;

function IsDiffHeaderLine(const ARaw: UTF8String): Boolean;
begin
  Result := StartsWithBytes(ARaw, 'index ') or
    StartsWithBytes(ARaw, 'old mode') or
    StartsWithBytes(ARaw, 'new mode') or
    StartsWithBytes(ARaw, 'similarity index ') or
    StartsWithBytes(ARaw, 'dissimilarity index ');
end;

procedure SummarizeDiffEndings(var AFile: TTyDiffFile);
var
  HunkIndex, LineIndex, WithCr, WithoutCr: Integer;
begin
  WithCr := 0;
  WithoutCr := 0;
  for HunkIndex := 0 to High(AFile.Hunks) do
    for LineIndex := 0 to High(AFile.Hunks[HunkIndex].Lines) do
      if (AFile.Hunks[HunkIndex].Lines[LineIndex].Kind = '+') or
        (AFile.Hunks[HunkIndex].Lines[LineIndex].Kind = ' ') then
        if AFile.Hunks[HunkIndex].Lines[LineIndex].HasCarriageReturn then
          Inc(WithCr)
        else
          Inc(WithoutCr);
  if (WithCr = 0) and (WithoutCr = 0) then
    AFile.LineEnding := SnapshotLineEndingNone
  else if WithCr = 0 then
    AFile.LineEnding := SnapshotLineEndingLf
  else if WithoutCr = 0 then
    AFile.LineEnding := SnapshotLineEndingCrlf
  else
    AFile.LineEnding := SnapshotLineEndingMixed;
end;

function TryParseWorktreeDiff(const ABytes: UTF8String;
  out AFiles: TTyDiffFileArray): Boolean;
var
  FileIndex, HunkIndex, I: Integer;
  Hunk: TTyDiffHunk;
  InCombined: Boolean;
  Line: TTyDiffLine;
  Lines: TTyDiffRawLines;
  NextNew, NextOld: Integer;
  Raw: UTF8String;
begin
  SetLength(AFiles, 0);
  Result := False;
  if ABytes = '' then
    Exit(True);
  Lines := SplitDiffLines(ABytes);
  FileIndex := -1;
  HunkIndex := -1;
  InCombined := False;
  NextOld := 0;
  NextNew := 0;
  for I := 0 to High(Lines) do
  begin
    Raw := Lines[I].Text;
    if StartsWithBytes(Raw, 'diff --cc ') or
      StartsWithBytes(Raw, 'diff --combined ') then
    begin
      InCombined := True;
      FileIndex := -1;
      HunkIndex := -1;
      Continue;
    end;
    if StartsWithBytes(Raw, 'diff --git ') then
    begin
      InCombined := False;
      FileIndex := Length(AFiles);
      SetLength(AFiles, FileIndex + 1);
      AFiles[FileIndex] := Default(TTyDiffFile);
      AFiles[FileIndex].EncodingName := SnapshotEncodingUtf8;
      AFiles[FileIndex].LineEnding := SnapshotLineEndingNone;
      HunkIndex := -1;
    end
    else if StartsWithBytes(Raw, '* Unmerged path ') then
      Continue
    else if InCombined then
      Continue
    else if FileIndex < 0 then
      Exit(False)
    else if StartsWithBytes(Raw, 'Binary files ') and
      EndsWithBytes(Raw, ' differ') then
    begin
      AFiles[FileIndex].IsBinary := True;
      AFiles[FileIndex].EncodingName := SnapshotEncodingBinary;
      AFiles[FileIndex].LineEnding := SnapshotLineEndingNone;
      SetLength(AFiles[FileIndex].Hunks, 0);
      HunkIndex := -1;
    end
    else if StartsWithBytes(Raw, 'new file mode') then
      AFiles[FileIndex].IsNew := True
    else if StartsWithBytes(Raw, 'deleted file mode') then
      AFiles[FileIndex].IsDeleted := True
    else if StartsWithBytes(Raw, 'rename from ') then
    begin
      AFiles[FileIndex].IsRenamed := True;
      AFiles[FileIndex].OldPath :=
        Copy(Raw, 13, Length(Raw) - 12);
    end
    else if StartsWithBytes(Raw, 'rename to ') then
    begin
      AFiles[FileIndex].IsRenamed := True;
      AFiles[FileIndex].Path := Copy(Raw, 11, Length(Raw) - 10);
    end
    else if StartsWithBytes(Raw, '--- ') then
    begin
      if Copy(Raw, 5, Length(Raw) - 4) = '/dev/null' then
        AFiles[FileIndex].IsNew := True
      else
        AFiles[FileIndex].OldPath :=
          StripDiffPrefix(Copy(Raw, 5, Length(Raw) - 4));
    end
    else if StartsWithBytes(Raw, '+++ ') then
    begin
      if Copy(Raw, 5, Length(Raw) - 4) = '/dev/null' then
        AFiles[FileIndex].IsDeleted := True
      else
        AFiles[FileIndex].Path :=
          StripDiffPrefix(Copy(Raw, 5, Length(Raw) - 4));
    end
    else if StartsWithBytes(Raw, '@@ ') then
    begin
      if AFiles[FileIndex].IsBinary then
        Exit(False);
      if not TakeHunkHeader(Raw, Hunk) then
        Exit(False);
      HunkIndex := Length(AFiles[FileIndex].Hunks);
      SetLength(AFiles[FileIndex].Hunks, HunkIndex + 1);
      AFiles[FileIndex].Hunks[HunkIndex] := Hunk;
      NextOld := Hunk.OldStart;
      NextNew := Hunk.NewStart;
    end
    else if HunkIndex >= 0 then
    begin
      if (Raw <> '') and not (Raw[1] in [' ', '-', '+', '\']) then
        Exit(False);
      if (Raw <> '') and (Raw[1] = '\') then
        Continue;
      Line := Default(TTyDiffLine);
      if (Raw = '') or (Raw[1] = ' ') then
      begin
        Line.Kind := ' ';
        Line.OldLine := NextOld;
        Line.NewLine := NextNew;
        Inc(NextOld);
        Inc(NextNew);
      end
      else if Raw[1] = '-' then
      begin
        Line.Kind := '-';
        Line.OldLine := NextOld;
        Line.NewLine := 0;
        Inc(NextOld);
      end
      else
      begin
        Line.Kind := '+';
        Line.OldLine := 0;
        Line.NewLine := NextNew;
        Inc(NextNew);
      end;
      if Raw = '' then
        Line.Text := ''
      else
        Line.Text := Copy(Raw, 2, Length(Raw) - 1);
      Line.HasCarriageReturn := Lines[I].HasCarriageReturn;
      SetLength(AFiles[FileIndex].Hunks[HunkIndex].Lines,
        Length(AFiles[FileIndex].Hunks[HunkIndex].Lines) + 1);
      AFiles[FileIndex].Hunks[HunkIndex].Lines[
        High(AFiles[FileIndex].Hunks[HunkIndex].Lines)] := Line;
    end
    else if IsDiffHeaderLine(Raw) then
      Continue
    else
      Exit(False);
  end;
  for FileIndex := 0 to High(AFiles) do
    if not AFiles[FileIndex].IsBinary then
      SummarizeDiffEndings(AFiles[FileIndex]);
  Result := True;
end;

constructor TTyRepositorySnapshot.Create(const ARoot, AGitExecutable: string;
  const AHeadOid, ABranch: UTF8String; ADetached: Boolean;
  const AIndexGeneration, AScanGeneration: string;
  const APaths: TTyPathStateArray; const ADiffFiles: TTyDiffFileArray;
  const AStagedFiles: TTyDiffFileArray;
  AAhead, ABehind: Integer; const AInProgressOperation: string;
  const AConflictStages: TTyConflictStageArray;
  AProviderTimestamp: TDateTime);
begin
  inherited Create;
  FRoot := ARoot;
  FGitExecutable := AGitExecutable;
  FHeadOid := AHeadOid;
  FBranch := ABranch;
  FDetached := ADetached;
  FIndexGeneration := AIndexGeneration;
  FScanGeneration := AScanGeneration;
  FPaths := APaths;
  FDiffFiles := ADiffFiles;
  FStagedFiles := AStagedFiles;
  FAhead := AAhead;
  FBehind := ABehind;
  FInProgressOperation := AInProgressOperation;
  FConflictStages := AConflictStages;
  FProviderTimestamp := AProviderTimestamp;
end;

function TTyRepositorySnapshot.FindPath(const APath: UTF8String): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FPaths) do
    if FPaths[I].Path = APath then
      Exit(I);
  Result := -1;
end;

end.
