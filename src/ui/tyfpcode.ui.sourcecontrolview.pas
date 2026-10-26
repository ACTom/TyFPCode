unit tyfpcode.ui.sourcecontrolview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.vcs.snapshot,
  tyfpcode.vcs.gitprovider;

const
  SourceControlHeadingFormat = 'Source control - %s ahead %d behind %d';
  SourceControlHeadingDetachedFormat =
    'Source control - detached ahead %d behind %d';
  SourceControlHeadingEmpty = 'Source control - no repository is open.';
  SourceControlLineSelectionRefusedPrefix =
    'line selection stages only additive hunks, ' +
    'stage the whole hunk instead: ';
  SourceControlSectionStaged = 'Staged';
  SourceControlSectionUnstaged = 'Unstaged';
  SourceControlSectionUntracked = 'Untracked';
  SourceControlSectionHunks = 'Hunks';
  SourceControlHunkFormat = '%s hunk %d: %d additions, %d deletions';
  SourceControlHunkOnlySuffix = ' (stage as hunk only)';
  SourceControlLinesSelectableSuffix = ' (lines selectable)';
  SourceControlRowIndent = '  ';

type
  ITySourceControlSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTySourceControlView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITySourceControlSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITySourceControlSurface);
    procedure Emit(const AText: string);
    procedure EmitGroups(const ASnapshot: TTyRepositorySnapshot);
    procedure EmitHunks(const ASnapshot: TTyRepositorySnapshot);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITySourceControlSurface); overload;
    destructor Destroy; override;
    class function LineSelectionAllowed(
      const AHunk: TTyDiffHunk): Boolean;
    function StageSelectedLines(
      const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
      AHunkIndex: Integer; const ALineIndexes: array of Integer;
      AProvider: TTyGitProvider; out AError: string): Boolean;
    procedure Render(const ASnapshot: TTyRepositorySnapshot);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoSourceControlSurface = class(TInterfacedObject,
    ITySourceControlSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoSourceControlSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoSourceControlSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoSourceControlSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoSourceControlSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoSourceControlSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTySourceControlView.Create(AMemo: TTyMemo);
var
  Surface: ITySourceControlSurface;
begin
  inherited Create;
  Surface := TTyMemoSourceControlSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTySourceControlView.Create(
  const ASurface: ITySourceControlSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTySourceControlView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTySourceControlView.AttachSurface(
  const ASurface: ITySourceControlSurface);
begin
  FSurface := ASurface;
end;

function TTySourceControlView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTySourceControlView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

class function TTySourceControlView.LineSelectionAllowed(
  const AHunk: TTyDiffHunk): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(AHunk.Lines) do
    if AHunk.Lines[Index].Kind = '-' then
      Exit(False);
  Result := True;
end;

function TTySourceControlView.StageSelectedLines(
  const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
  AHunkIndex: Integer; const ALineIndexes: array of Integer;
  AProvider: TTyGitProvider; out AError: string): Boolean;
var
  FileIndex, HunkIndex: Integer;
  Hunk: TTyDiffHunk;
  Found: Boolean;
begin
  Result := False;
  if not Assigned(ASnapshot) then
  begin
    AError := 'no repository snapshot was supplied for line staging';
    Exit;
  end;
  if not Assigned(AProvider) then
  begin
    AError := 'no repository provider was supplied for line staging in ' +
      ASnapshot.Root;
    Exit;
  end;
  Found := False;
  Hunk := Default(TTyDiffHunk);
  for FileIndex := 0 to High(ASnapshot.DiffFiles) do
    if ASnapshot.DiffFiles[FileIndex].Path = APath then
      for HunkIndex := 0 to
        High(ASnapshot.DiffFiles[FileIndex].Hunks) do
        if HunkIndex = AHunkIndex then
        begin
          Hunk := ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex];
          Found := True;
        end;
  if not Found then
  begin
    AError := 'the hunk is not in the snapshot: ' + string(APath) +
      ' hunk ' + IntToStr(AHunkIndex);
    Exit;
  end;
  if not LineSelectionAllowed(Hunk) then
  begin
    AError := SourceControlLineSelectionRefusedPrefix + string(APath) +
      ' hunk ' + IntToStr(AHunkIndex);
    Exit;
  end;
  Result := AProvider.Stage(ASnapshot,
    StageLineSelection(APath, AHunkIndex, ALineIndexes), AError);
end;

procedure TTySourceControlView.EmitGroups(
  const ASnapshot: TTyRepositorySnapshot);
var
  Index: Integer;
begin
  Emit(SourceControlSectionStaged);
  for Index := 0 to High(ASnapshot.Paths) do
    if ASnapshot.Paths[Index].Staged then
      Emit(SourceControlRowIndent + string(ASnapshot.Paths[Index].Path));
  Emit(SourceControlSectionUnstaged);
  for Index := 0 to High(ASnapshot.Paths) do
    if ASnapshot.Paths[Index].Unstaged then
      Emit(SourceControlRowIndent + string(ASnapshot.Paths[Index].Path));
  Emit(SourceControlSectionUntracked);
  for Index := 0 to High(ASnapshot.Paths) do
    if ASnapshot.Paths[Index].Untracked then
      Emit(SourceControlRowIndent + string(ASnapshot.Paths[Index].Path));
end;

procedure TTySourceControlView.EmitHunks(
  const ASnapshot: TTyRepositorySnapshot);
var
  Additions, Deletions, FileIndex, HunkIndex, LineIndex: Integer;
  Suffix: string;
begin
  Emit(SourceControlSectionHunks);
  for FileIndex := 0 to High(ASnapshot.DiffFiles) do
    for HunkIndex := 0 to High(ASnapshot.DiffFiles[FileIndex].Hunks) do
    begin
      Additions := 0;
      Deletions := 0;
      for LineIndex := 0 to
        High(ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines) do
      begin
        if ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines[
          LineIndex].Kind = '+' then
          Inc(Additions);
        if ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines[
          LineIndex].Kind = '-' then
          Inc(Deletions);
      end;
      if LineSelectionAllowed(
        ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex]) then
        Suffix := SourceControlLinesSelectableSuffix
      else
        Suffix := SourceControlHunkOnlySuffix;
      Emit(SourceControlRowIndent + Format(SourceControlHunkFormat,
        [string(ASnapshot.DiffFiles[FileIndex].Path), HunkIndex,
        Additions, Deletions]) + Suffix);
    end;
end;

procedure TTySourceControlView.Render(
  const ASnapshot: TTyRepositorySnapshot);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if not Assigned(ASnapshot) then
    begin
      Emit(SourceControlHeadingEmpty);
      Exit;
    end;
    if ASnapshot.Detached or (ASnapshot.Branch = '') then
      Emit(Format(SourceControlHeadingDetachedFormat,
        [ASnapshot.Ahead, ASnapshot.Behind]))
    else
      Emit(Format(SourceControlHeadingFormat,
        [string(ASnapshot.Branch), ASnapshot.Ahead, ASnapshot.Behind]));
    EmitGroups(ASnapshot);
    EmitHunks(ASnapshot);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
