unit tyfpcode.ui.projectview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.core.project,
  tyfpcode.core.projectgroup, tyfpcode.core.package,
  tyfpcode.core.packagehealth,
  tyfpcode.core.workspacegraph;

const
  ProjectHeadingFormat = 'Project - %s';
  ProjectHeadingNoProject = 'Project - no project is open.';
  ProjectSectionUnits = 'Files';
  ProjectSectionPackages = 'Required packages';
  ProjectSectionBuildModes = 'Build modes';
  ProjectRowIndent = '  ';
  ProjectMissingSuffix = ' - missing';
  ProjectHealthSection = 'Package health';
  ProjectHealthCleanRow = '  All packages are healthy.';
  ProjectHealthRowFormat = '  %s %s: %s -> %s';
  ProjectGenerationSection = 'Designer generations';
  ProjectGenerationRowFormat = '  %s %s: %s log %s';
  ProjectDefaultSuffix = ' - default';
  WorkspaceGroupFormat = 'Group - %s';
  WorkspacePackageFormat = 'Package - %s';
  WorkspaceSectionUnresolved = 'Unresolved packages';
  WorkspaceRequiresPrefix = 'requires ';
  WorkspaceRepairSuffix = ' - unresolved, open the providing package';

type
  TTyDesignerGenerationHealthView = (dghQueuedView, dghHealthyView,
    dghFailedView);

  TTyDesignerGenerationRow = record
    Fingerprint: string;
    OutputDirectory: string;
    LogPath: string;
    Health: TTyDesignerGenerationHealthView;
    Reason: string;
  end;

  TTyDesignerGenerationRows = array of TTyDesignerGenerationRow;

  ITyProjectSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyProjectView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FPaths: array of string;
    FSurface: ITyProjectSurface;
    function GetRow(AIndex: Integer): string;
    function GetPath(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyProjectSurface);
    procedure Emit(const AText: string); overload;
    procedure Emit(const AText, APath: string); overload;
    procedure EmitHealth(const AFindings: TTyPackageHealthFindings);
    procedure EmitGenerations(const AGenerations: TTyDesignerGenerationRows);
    procedure EmitProject(AProject: TTyProject);
    procedure EmitWorkspace(AGraph: TTyWorkspaceGraph);
    procedure EmitWorkspaceContent(AProject: TTyProject;
      AGraph: TTyWorkspaceGraph);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyProjectSurface); overload;
    destructor Destroy; override;
    procedure Render(AProject: TTyProject);
    procedure RenderWorkspace(AProject: TTyProject;
      AGraph: TTyWorkspaceGraph);
    procedure RenderWorkspaceWithHealth(AProject: TTyProject;
      AGraph: TTyWorkspaceGraph;
      const AFindings: TTyPackageHealthFindings);
    procedure RenderWorkspaceWithGenerations(AProject: TTyProject;
      AGraph: TTyWorkspaceGraph;
      const AFindings: TTyPackageHealthFindings;
      const AGenerations: TTyDesignerGenerationRows);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
    property Paths[AIndex: Integer]: string read GetPath;
    function TryPathForRow(ARow: Integer; out APath: string): Boolean;
  end;

implementation

type
  TTyMemoProjectSurface = class(TInterfacedObject, ITyProjectSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoProjectSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoProjectSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoProjectSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoProjectSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoProjectSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyProjectView.Create(AMemo: TTyMemo);
var
  Surface: ITyProjectSurface;
begin
  inherited Create;
  Surface := TTyMemoProjectSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyProjectView.Create(const ASurface: ITyProjectSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyProjectView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyProjectView.AttachSurface(const ASurface: ITyProjectSurface);
begin
  FSurface := ASurface;
end;

function TTyProjectView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

function TTyProjectView.GetPath(AIndex: Integer): string;
begin
  Result := '';
  if (AIndex >= 0) and (AIndex < Length(FPaths)) then
    Result := FPaths[AIndex];
end;

function TTyProjectView.TryPathForRow(ARow: Integer; out APath: string): Boolean;
begin
  APath := GetPath(ARow);
  Result := APath <> '';
end;

procedure TTyProjectView.Emit(const AText: string);
begin
  Emit(AText, '');
end;

procedure TTyProjectView.Emit(const AText, APath: string);
begin
  if FRowCount = Length(FRows) then
  begin
    SetLength(FRows, FRowCount + 8);
    SetLength(FPaths, FRowCount + 8);
  end;
  FRows[FRowCount] := AText;
  FPaths[FRowCount] := APath;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyProjectView.Render(AProject: TTyProject);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if not Assigned(AProject) then
    begin
      Emit(ProjectHeadingNoProject);
      Exit;
    end;
    EmitProject(AProject);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyProjectView.RenderWorkspace(AProject: TTyProject;
  AGraph: TTyWorkspaceGraph);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    EmitWorkspaceContent(AProject, AGraph);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyProjectView.RenderWorkspaceWithHealth(AProject: TTyProject;
  AGraph: TTyWorkspaceGraph; const AFindings: TTyPackageHealthFindings);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    EmitWorkspaceContent(AProject, AGraph);
    EmitHealth(AFindings);
  finally
    FSurface.EndUpdate;
  end;
end;

function DesignerGenerationHealthName(
  AHealth: TTyDesignerGenerationHealthView): string;
begin
  case AHealth of
    dghQueuedView: Result := 'queued';
    dghHealthyView: Result := 'healthy';
    dghFailedView: Result := 'failed';
  end;
end;

procedure TTyProjectView.EmitGenerations(
  const AGenerations: TTyDesignerGenerationRows);
var
  Index: Integer;
begin
  Emit(ProjectGenerationSection);
  for Index := 0 to High(AGenerations) do
    Emit(Format(ProjectGenerationRowFormat,
      [DesignerGenerationHealthName(AGenerations[Index].Health),
      AGenerations[Index].Fingerprint, AGenerations[Index].Reason,
      AGenerations[Index].LogPath]));
end;

procedure TTyProjectView.RenderWorkspaceWithGenerations(AProject: TTyProject;
  AGraph: TTyWorkspaceGraph; const AFindings: TTyPackageHealthFindings;
  const AGenerations: TTyDesignerGenerationRows);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    EmitWorkspaceContent(AProject, AGraph);
    EmitHealth(AFindings);
    EmitGenerations(AGenerations);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyProjectView.EmitWorkspaceContent(AProject: TTyProject;
  AGraph: TTyWorkspaceGraph);
var
  WorkspaceEmpty: Boolean;
begin
  WorkspaceEmpty := not Assigned(AGraph) or
    ((AGraph.GroupCount = 0) and (AGraph.ProjectCount = 0) and
     (AGraph.PackageCount = 0) and
     (AGraph.UnresolvedPackageCount = 0));
  if not Assigned(AProject) and WorkspaceEmpty then
  begin
    Emit(ProjectHeadingNoProject);
    Exit;
  end;
  if Assigned(AProject) then
    EmitProject(AProject)
  else
    Emit(ProjectHeadingNoProject);
  if not WorkspaceEmpty then
    EmitWorkspace(AGraph);
end;

procedure TTyProjectView.EmitHealth(
  const AFindings: TTyPackageHealthFindings);
var
  Index: Integer;
begin
  Emit(ProjectHealthSection);
  if Length(AFindings) = 0 then
  begin
    Emit(ProjectHealthCleanRow);
    Exit;
  end;
  for Index := 0 to High(AFindings) do
    Emit(Format(ProjectHealthRowFormat,
      [PackageHealthKindName(AFindings[Index].Kind),
      AFindings[Index].PackageName, AFindings[Index].Detail,
      AFindings[Index].RepairAction]));
end;

procedure TTyProjectView.EmitProject(AProject: TTyProject);
var
  Index: Integer;
  Suffix: string;
begin
  Emit(Format(ProjectHeadingFormat, [AProject.Title]));

  if AProject.UnitCount > 0 then
  begin
    Emit(ProjectSectionUnits);
    for Index := 0 to AProject.UnitCount - 1 do
    begin
      Suffix := '';
      if not AProject.Units[Index].FileExists then
        Suffix := ProjectMissingSuffix;
      Emit(ProjectRowIndent + ExtractFileName(AProject.Units[Index].Path) +
        Suffix, AProject.Units[Index].Path);
    end;
  end;

  if AProject.BuildModeCount > 0 then
  begin
    Emit(ProjectSectionBuildModes);
    for Index := 0 to AProject.BuildModeCount - 1 do
    begin
      Suffix := '';
      if AProject.BuildModes[Index].IsDefault then
        Suffix := ProjectDefaultSuffix;
      Emit(ProjectRowIndent + AProject.BuildModes[Index].Name + Suffix);
    end;
  end;

  if AProject.PackageCount > 0 then
  begin
    Emit(ProjectSectionPackages);
    for Index := 0 to AProject.PackageCount - 1 do
      Emit(ProjectRowIndent + AProject.Packages[Index]);
  end;
end;

procedure TTyProjectView.EmitWorkspace(AGraph: TTyWorkspaceGraph);
var
  FileIndex, GroupIndex, Index, ModeIndex: Integer;
  Modes, Suffix: string;
begin
  for GroupIndex := 0 to AGraph.GroupCount - 1 do
  begin
    Emit(Format(WorkspaceGroupFormat,
      [ExtractFileName(AGraph.Groups[GroupIndex].Path)]));
    for Index := 0 to AGraph.Groups[GroupIndex].TargetCount - 1 do
    begin
      Suffix := '';
      if not AGraph.Groups[GroupIndex].Targets[Index].FileExists then
        Suffix := ProjectMissingSuffix;
      Modes := '';
      for ModeIndex := 0 to
        High(AGraph.Groups[GroupIndex].Targets[Index].BuildModes) do
      begin
        if Modes <> '' then
          Modes := Modes + ', ';
        Modes := Modes +
          AGraph.Groups[GroupIndex].Targets[Index].BuildModes[ModeIndex];
      end;
      if Modes <> '' then
        Suffix := Suffix + ' [' + Modes + ']';
      Emit(ProjectRowIndent +
        ExtractFileName(AGraph.Groups[GroupIndex].Targets[Index].Path) +
        Suffix, AGraph.Groups[GroupIndex].Targets[Index].Path);
    end;
  end;

  for Index := 0 to AGraph.PackageCount - 1 do
  begin
    Emit(Format(WorkspacePackageFormat, [AGraph.Packages[Index].Name]));
    for FileIndex := 0 to AGraph.Packages[Index].FileCount - 1 do
    begin
      Suffix := '';
      if not AGraph.Packages[Index].Files[FileIndex].FileExists then
        Suffix := ProjectMissingSuffix;
      Emit(ProjectRowIndent +
        ExtractFileName(AGraph.Packages[Index].Files[FileIndex].Path) +
        Suffix, AGraph.Packages[Index].Files[FileIndex].Path);
    end;
    for FileIndex := 0 to AGraph.Packages[Index].RequiredCount - 1 do
      Emit(ProjectRowIndent + WorkspaceRequiresPrefix +
        AGraph.Packages[Index].Required[FileIndex]);
  end;

  if AGraph.UnresolvedPackageCount > 0 then
  begin
    Emit(WorkspaceSectionUnresolved);
    for Index := 0 to AGraph.UnresolvedPackageCount - 1 do
      Emit(ProjectRowIndent + AGraph.UnresolvedPackages[Index].Name +
        ' requested by ' +
        ExtractFileName(AGraph.UnresolvedPackages[Index].RequestedBy) +
        WorkspaceRepairSuffix);
  end;
end;

end.
