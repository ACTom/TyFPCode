unit tyfpcode.ui.sourcecontrolview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.treesurface, tyfpcode.vcs.snapshot,
  tyfpcode.vcs.gitprovider;

resourcestring
  SourceControlHeadingEmpty = 'No repository is open.';
  SourceControlNoChanges = 'There are no changes.';
  SourceControlGroupStaged = 'Staged Changes';
  SourceControlGroupChanges = 'Changes';
  SourceControlGroupMerge = 'Merge Changes';
  SourceControlLineSelectionRefusedPrefix =
    'line selection stages only additive hunks, ' +
    'stage the whole hunk instead: ';

type
  TTySourceControlEntry = record
    Path: string;
    Staged: Boolean;
    Conflict: Boolean;
  end;

  TTySourceControlView = class
  private
    FEntries: array of TTySourceControlEntry;
    FNodes: array of Integer;
    FNodeCount: Integer;
    FSurface: ITyTreeSurface;
    procedure Note(ANode: TTyTreeNodeId; AEntry: Integer);
    procedure AddFile(AGroup: TTyTreeNodeId; const APath: UTF8String;
      ALetter: Char; AStaged: Boolean; AConflict: Boolean = False);
    procedure RenderMessage(const AText: string);
  public
    constructor Create(const ASurface: ITyTreeSurface);
    destructor Destroy; override;
    class function LineSelectionAllowed(
      const AHunk: TTyDiffHunk): Boolean;
    function StageSelectedLines(
      const ASnapshot: TTyRepositorySnapshot; const APath: UTF8String;
      AHunkIndex: Integer; const ALineIndexes: array of Integer;
      AProvider: TTyGitProvider; out AError: string): Boolean;
    procedure Render(const ASnapshot: TTyRepositorySnapshot);
    function TryPathForNode(ANode: TTyTreeNodeId; out APath: string;
      out AStaged: Boolean): Boolean;
    function IsConflictNode(ANode: TTyTreeNodeId): Boolean;
  end;

implementation

constructor TTySourceControlView.Create(const ASurface: ITyTreeSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTySourceControlView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTySourceControlView.Note(ANode: TTyTreeNodeId; AEntry: Integer);
begin
  if ANode >= Length(FNodes) then
    SetLength(FNodes, ANode * 2 + 16);
  FNodes[ANode] := AEntry;
  if ANode >= FNodeCount then
    FNodeCount := ANode + 1;
end;

function StatusIcon(ALetter: Char): string;
begin
  case ALetter of
    'A': Result := 'file-plus';
    'D': Result := 'file-minus';
    'R': Result := 'file-symlink';
    'U': Result := 'file-question';
    'C': Result := 'file-warning';
  else
    Result := 'file-pen';
  end;
end;

procedure TTySourceControlView.AddFile(AGroup: TTyTreeNodeId;
  const APath: UTF8String; ALetter: Char; AStaged: Boolean;
  AConflict: Boolean);
var
  Path, Name, Folder, Text: string;
  Slash: Integer;
begin
  Path := string(APath);
  Slash := LastDelimiter('/', Path);
  Name := Copy(Path, Slash + 1, MaxInt);
  Folder := Copy(Path, 1, Slash - 1);
  if Folder = '' then
    Text := Name + '  ' + ALetter
  else
    Text := Name + '  ' + Folder + '  ' + ALetter;
  SetLength(FEntries, Length(FEntries) + 1);
  FEntries[High(FEntries)].Path := Path;
  FEntries[High(FEntries)].Staged := AStaged;
  FEntries[High(FEntries)].Conflict := AConflict;
  Note(FSurface.AddNode(AGroup, Text, StatusIcon(ALetter), False),
    High(FEntries));
end;

procedure TTySourceControlView.RenderMessage(const AText: string);
begin
  FSurface.Clear;
  Note(FSurface.AddNode(TyNoTreeNode, AText, 'info', False), -1);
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

function IsConflicted(const ASnapshot: TTyRepositorySnapshot;
  const APath: UTF8String): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(ASnapshot.ConflictStages) do
    if ASnapshot.ConflictStages[Index].Path = APath then
      Exit(True);
  Result := False;
end;

function ChangeLetter(ACode: Char): Char;
begin
  if (ACode = ' ') or (ACode = #0) then
    Result := 'M'
  else
    Result := ACode;
end;

procedure TTySourceControlView.Render(const ASnapshot: TTyRepositorySnapshot);
var
  Index: Integer;
  Group: TTyTreeNodeId;
  HasStaged, HasChanges: Boolean;
begin
  FEntries := nil;
  FNodes := nil;
  FNodeCount := 0;
  FSurface.BeginUpdate;
  try
    if not Assigned(ASnapshot) then
    begin
      RenderMessage(SourceControlHeadingEmpty);
      Exit;
    end;
    FSurface.Clear;
    HasStaged := False;
    HasChanges := False;
    for Index := 0 to High(ASnapshot.Paths) do
      if not IsConflicted(ASnapshot, ASnapshot.Paths[Index].Path) then
      begin
        HasStaged := HasStaged or ASnapshot.Paths[Index].Staged;
        HasChanges := HasChanges or ASnapshot.Paths[Index].Unstaged or
          ASnapshot.Paths[Index].Untracked;
      end;
    if not HasStaged and not HasChanges and
      (Length(ASnapshot.ConflictStages) = 0) then
    begin
      RenderMessage(SourceControlNoChanges);
      Exit;
    end;
    if HasStaged then
    begin
      Group := FSurface.AddNode(TyNoTreeNode, SourceControlGroupStaged, '',
        True);
      Note(Group, -1);
      for Index := 0 to High(ASnapshot.Paths) do
        if ASnapshot.Paths[Index].Staged and
          not IsConflicted(ASnapshot, ASnapshot.Paths[Index].Path) then
          AddFile(Group, ASnapshot.Paths[Index].Path,
            ChangeLetter(ASnapshot.Paths[Index].IndexCode), True);
    end;
    if HasChanges then
    begin
      Group := FSurface.AddNode(TyNoTreeNode, SourceControlGroupChanges, '',
        True);
      Note(Group, -1);
      for Index := 0 to High(ASnapshot.Paths) do
        if not IsConflicted(ASnapshot, ASnapshot.Paths[Index].Path) then
        begin
          if ASnapshot.Paths[Index].Untracked then
            AddFile(Group, ASnapshot.Paths[Index].Path, 'U', False)
          else if ASnapshot.Paths[Index].Unstaged then
            AddFile(Group, ASnapshot.Paths[Index].Path,
              ChangeLetter(ASnapshot.Paths[Index].WorkTreeCode), False);
        end;
    end;
    if Length(ASnapshot.ConflictStages) > 0 then
    begin
      Group := FSurface.AddNode(TyNoTreeNode, SourceControlGroupMerge, '',
        True);
      Note(Group, -1);
      for Index := 0 to High(ASnapshot.ConflictStages) do
        AddFile(Group, ASnapshot.ConflictStages[Index].Path, 'C', False,
          True);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

function TTySourceControlView.IsConflictNode(
  ANode: TTyTreeNodeId): Boolean;
var
  Entry: Integer;
begin
  Result := False;
  if (ANode < 0) or (ANode >= FNodeCount) then
    Exit;
  Entry := FNodes[ANode];
  if (Entry < 0) or (Entry > High(FEntries)) then
    Exit;
  Result := FEntries[Entry].Conflict;
end;

function TTySourceControlView.TryPathForNode(ANode: TTyTreeNodeId;
  out APath: string; out AStaged: Boolean): Boolean;
var
  Entry: Integer;
begin
  APath := '';
  AStaged := False;
  Result := False;
  if (ANode < 0) or (ANode >= FNodeCount) then
    Exit;
  Entry := FNodes[ANode];
  if (Entry < 0) or (Entry > High(FEntries)) then
    Exit;
  APath := FEntries[Entry].Path;
  AStaged := FEntries[Entry].Staged;
  Result := True;
end;

end.
