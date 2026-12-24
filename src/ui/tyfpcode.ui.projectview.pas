unit tyfpcode.ui.projectview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.project, tyfpcode.core.package,
  tyfpcode.core.packagehealth, tyfpcode.core.workspacegraph,
  tyfpcode.core.treesurface, tyfpcode.build.platforms;

resourcestring
  ProjectHeadingNoProject = 'No project is open.';
  ProjectGroupOfOne = 'Project Group';
  ProjectSectionUnits = 'Files';
  ProjectSectionPackages = 'Required Packages';
  ProjectSectionBuildModes = 'Build Modes';
  ProjectSectionPlatforms = 'Target Platforms';
  ProjectSectionChoiceFormat = '%s (%s)';
  ProjectAddCompiler = 'Add Cross Compiler...';
  ProjectMissingSuffix = ' - missing';
  ProjectDefaultSuffix = ' - default';
  ProjectNotLoaded = 'This target is not loaded.';
  ProjectHealthSection = 'Package Health';
  ProjectHealthRowFormat = '%s %s: %s -> %s';
  ProjectGenerationSection = 'Designer Generations';
  ProjectGenerationRowFormat = '%s %s: %s log %s';
  WorkspaceSectionUnresolved = 'Unresolved Packages';
  WorkspaceRequestedBy = ' requested by ';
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

  TTyProjectTarget = record
    Path: string;
    Problem: string;
    IsLoose: Boolean;
  end;

  TTyProjectGroupFacts = record
    GroupPath: string;
    Targets: array of TTyProjectTarget;
    ActivePath, StartupPath: string;
    ActiveMode, ActivePlatform: string;
    Platforms: TTyPlatforms;
  end;

  TTyProjectNodeKind = (pnkGroup, pnkProject, pnkPackage, pnkBuildMode,
    pnkFile, pnkRequiredPackage, pnkSection, pnkProblem, pnkPlatform,
    pnkAddCompiler);

  TTyProjectView = class
  private
    FGraph: TTyWorkspaceGraph;
    FKeys: array of string;
    FKinds: array of TTyProjectNodeKind;
    FNodeCount: Integer;
    FOpened: TStringList;
    FOwner: string;
    FOwners: array of string;
    FPaths: array of string;
    FSurface: ITyTreeSurface;
    function Add(AParent: TTyTreeNodeId; const AText, AIcon: string;
      AExpanded: Boolean; AKind: TTyProjectNodeKind;
      const APath: string; const AKey: string = ''): TTyTreeNodeId;
    function FindProject(const APath: string): TTyProject;
    function FindPackageFile(const APath: string): TTyPackage;
    procedure AddRequired(AParent: TTyTreeNodeId; const AName: string);
    procedure AddProject(AParent: TTyTreeNodeId; AProject: TTyProject;
      const AFacts: TTyProjectGroupFacts);
    procedure AddPackage(AParent: TTyTreeNodeId; APackage: TTyPackage);
    procedure AddProblem(AParent: TTyTreeNodeId; const APath,
      AProblem: string);
  public
    constructor Create(const ASurface: ITyTreeSurface);
    destructor Destroy; override;
    procedure Render(const AFacts: TTyProjectGroupFacts;
      AGraph: TTyWorkspaceGraph); overload;
    procedure Render(const AFacts: TTyProjectGroupFacts;
      AGraph: TTyWorkspaceGraph; const AFindings: TTyPackageHealthFindings;
      const AGenerations: TTyDesignerGenerationRows); overload;
    function NodeKind(ANode: TTyTreeNodeId): TTyProjectNodeKind;
    function OwnerOf(ANode: TTyTreeNodeId): string;
    procedure NoteExpanded(ANode: TTyTreeNodeId; AExpanded: Boolean);
    function TryPathForNode(ANode: TTyTreeNodeId; out APath: string): Boolean;
  end;

implementation

constructor TTyProjectView.Create(const ASurface: ITyTreeSurface);
begin
  inherited Create;
  FSurface := ASurface;
  FOpened := TStringList.Create;
end;

destructor TTyProjectView.Destroy;
begin
  FSurface := nil;
  FOpened.Free;
  inherited Destroy;
end;

function SamePath(const ALeft, ARight: string): Boolean;
begin
  Result := (ALeft <> '') and (ARight <> '') and
    SameFileName(ExpandFileName(ALeft), ExpandFileName(ARight));
end;

function TTyProjectView.Add(AParent: TTyTreeNodeId; const AText,
  AIcon: string; AExpanded: Boolean; AKind: TTyProjectNodeKind;
  const APath: string; const AKey: string): TTyTreeNodeId;
var
  Key: string;
  Place: Integer;
begin
  Key := AKey;
  if Key = '' then
    Key := AText;
  if (AParent >= 0) and (AParent < FNodeCount) then
    Key := FKeys[AParent] + '/' + Key;
  Place := FOpened.IndexOfName(Key);
  if Place >= 0 then
    AExpanded := FOpened.ValueFromIndex[Place] = '1';
  Result := FSurface.AddNode(AParent, AText, AIcon, AExpanded);
  if Result >= Length(FKinds) then
  begin
    SetLength(FKeys, Result * 2 + 16);
    SetLength(FKinds, Result * 2 + 16);
    SetLength(FOwners, Result * 2 + 16);
    SetLength(FPaths, Result * 2 + 16);
  end;
  FKeys[Result] := Key;
  FKinds[Result] := AKind;
  FOwners[Result] := FOwner;
  FPaths[Result] := APath;
  if Result >= FNodeCount then
    FNodeCount := Result + 1;
end;

function TTyProjectView.FindProject(const APath: string): TTyProject;
var
  Index: Integer;
begin
  Result := nil;
  if not Assigned(FGraph) then
    Exit;
  for Index := 0 to FGraph.ProjectCount - 1 do
    if SamePath(FGraph.Projects[Index].Path, APath) then
      Exit(FGraph.Projects[Index]);
end;

function TTyProjectView.FindPackageFile(const APath: string): TTyPackage;
var
  Index: Integer;
begin
  Result := nil;
  if not Assigned(FGraph) then
    Exit;
  for Index := 0 to FGraph.PackageCount - 1 do
    if SamePath(FGraph.Packages[Index].Path, APath) then
      Exit(FGraph.Packages[Index]);
end;

procedure TTyProjectView.AddRequired(AParent: TTyTreeNodeId;
  const AName: string);
var
  Provider: TTyPackage;
  Path: string;
begin
  Path := '';
  if Assigned(FGraph) then
  begin
    Provider := FGraph.FindPackage(AName);
    if Assigned(Provider) then
      Path := Provider.Path;
  end;
  Add(AParent, AName, 'package', False, pnkRequiredPackage, Path);
end;

procedure TTyProjectView.AddProject(AParent: TTyTreeNodeId;
  AProject: TTyProject; const AFacts: TTyProjectGroupFacts);
var
  Child, Node, Section: TTyTreeNodeId;
  Index: Integer;
  Text, Icon, Mode, Suffix: string;
  IsActive: Boolean;

  function Chosen(const ASection, AChoice: string): string;
  begin
    Result := ASection;
    if AChoice <> '' then
      Result := Format(ProjectSectionChoiceFormat, [ASection, AChoice]);
  end;

begin
  Text := ExtractFileName(AProject.Path);
  FOwner := AProject.Path;
  IsActive := SamePath(AProject.Path, AFacts.ActivePath);
  Mode := AProject.DefaultBuildModeName;
  if IsActive and (AFacts.ActiveMode <> '') then
    Mode := AFacts.ActiveMode;
  if SamePath(AProject.Path, AFacts.StartupPath) then
    Icon := 'play'
  else
    Icon := 'app-window';
  Node := Add(AParent, Text, Icon, True, pnkProject, AProject.Path);
  if IsActive then
    FSurface.EmphasiseNode(Node);
  if AProject.BuildModeCount > 0 then
  begin
    Section := Add(Node, Chosen(ProjectSectionBuildModes, Mode),
      'sliders-horizontal', False, pnkSection, '',
      ProjectSectionBuildModes);
    for Index := 0 to AProject.BuildModeCount - 1 do
    begin
      Suffix := '';
      if AProject.BuildModes[Index].IsDefault then
        Suffix := ProjectDefaultSuffix;
      Child := Add(Section, AProject.BuildModes[Index].Name + Suffix, '',
        False, pnkBuildMode, AProject.BuildModes[Index].Name);
      if SameText(AProject.BuildModes[Index].Name, Mode) then
        FSurface.EmphasiseNode(Child);
    end;
  end;
  if IsActive and (Length(AFacts.Platforms) > 0) then
  begin
    Index := High(AFacts.Platforms);
    while (Index >= 0) and
      (AFacts.Platforms[Index].Name <> AFacts.ActivePlatform) do
      Dec(Index);
    Suffix := AFacts.ActivePlatform;
    if Index >= 0 then
      Suffix := AFacts.Platforms[Index].Caption;
    Section := Add(Node, Chosen(ProjectSectionPlatforms, Suffix), 'cpu',
      False, pnkSection, '', ProjectSectionPlatforms);
    for Index := 0 to High(AFacts.Platforms) do
    begin
      Child := Add(Section, AFacts.Platforms[Index].Caption, '', False,
        pnkPlatform, AFacts.Platforms[Index].Name);
      if AFacts.Platforms[Index].Name = AFacts.ActivePlatform then
        FSurface.EmphasiseNode(Child);
    end;
    Add(Section, ProjectAddCompiler, 'plus', False, pnkAddCompiler, '');
  end;
  if AProject.UnitCount > 0 then
  begin
    Section := Add(Node, ProjectSectionUnits, 'files', False, pnkSection, '');
    for Index := 0 to AProject.UnitCount - 1 do
    begin
      Suffix := '';
      if not AProject.Units[Index].FileExists then
        Suffix := ProjectMissingSuffix;
      Add(Section, ExtractFileName(AProject.Units[Index].Path) + Suffix,
        'file-code', False, pnkFile, AProject.Units[Index].Path);
    end;
  end;
  if AProject.PackageCount > 0 then
  begin
    Section := Add(Node, ProjectSectionPackages, 'boxes', False, pnkSection,
      '');
    for Index := 0 to AProject.PackageCount - 1 do
      AddRequired(Section, AProject.Packages[Index]);
  end;
end;

procedure TTyProjectView.AddPackage(AParent: TTyTreeNodeId;
  APackage: TTyPackage);
var
  Node, Section: TTyTreeNodeId;
  Index: Integer;
  Suffix: string;
begin
  FOwner := APackage.Path;
  Node := Add(AParent, APackage.Name, 'package', True, pnkPackage,
    APackage.Path);
  if APackage.FileCount > 0 then
  begin
    Section := Add(Node, ProjectSectionUnits, 'files', False, pnkSection, '');
    for Index := 0 to APackage.FileCount - 1 do
    begin
      Suffix := '';
      if not APackage.Files[Index].FileExists then
        Suffix := ProjectMissingSuffix;
      Add(Section, ExtractFileName(APackage.Files[Index].Path) + Suffix,
        'file-code', False, pnkFile, APackage.Files[Index].Path);
    end;
  end;
  if APackage.RequiredCount > 0 then
  begin
    Section := Add(Node, ProjectSectionPackages, 'boxes', False, pnkSection,
      '');
    for Index := 0 to APackage.RequiredCount - 1 do
      AddRequired(Section, APackage.Required[Index]);
  end;
end;

procedure TTyProjectView.AddProblem(AParent: TTyTreeNodeId; const APath,
  AProblem: string);
var
  Node: TTyTreeNodeId;
begin
  Node := Add(AParent, ExtractFileName(APath), 'triangle-alert', True,
    pnkProblem, APath);
  Add(Node, AProblem, '', False, pnkProblem, '');
end;

function FactsListPackage(const AFacts: TTyProjectGroupFacts;
  const AName: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 0 to High(AFacts.Targets) do
    if SameText(ExtractFileExt(AFacts.Targets[Index].Path), '.lpk') and
      SameText(ChangeFileExt(ExtractFileName(AFacts.Targets[Index].Path), ''),
      AName) then
      Exit(True);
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

procedure TTyProjectView.Render(const AFacts: TTyProjectGroupFacts;
  AGraph: TTyWorkspaceGraph);
begin
  Render(AFacts, AGraph, nil, nil);
end;

procedure TTyProjectView.Render(const AFacts: TTyProjectGroupFacts;
  AGraph: TTyWorkspaceGraph; const AFindings: TTyPackageHealthFindings;
  const AGenerations: TTyDesignerGenerationRows);
var
  Group, Section: TTyTreeNodeId;
  Index, Other: Integer;
  Project: TTyProject;
  Package: TTyPackage;
  Listed: Boolean;
  GroupText: string;
begin
  FGraph := AGraph;
  FKeys := nil;
  FKinds := nil;
  FOwner := '';
  FOwners := nil;
  FPaths := nil;
  FNodeCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(AFacts.Targets) > 0 then
    begin
      if AFacts.GroupPath <> '' then
        GroupText := ExtractFileName(AFacts.GroupPath)
      else
        GroupText := ProjectGroupOfOne;
      Group := Add(TyNoTreeNode, GroupText, 'layers', True, pnkGroup,
        AFacts.GroupPath);
      for Index := 0 to High(AFacts.Targets) do
      begin
        if AFacts.Targets[Index].Problem <> '' then
        begin
          AddProblem(Group, AFacts.Targets[Index].Path,
            AFacts.Targets[Index].Problem);
          Continue;
        end;
        Project := FindProject(AFacts.Targets[Index].Path);
        if Assigned(Project) then
        begin
          if AFacts.Targets[Index].IsLoose then
            AddProject(TyNoTreeNode, Project, AFacts)
          else
            AddProject(Group, Project, AFacts);
          Continue;
        end;
        Package := FindPackageFile(AFacts.Targets[Index].Path);
        if Assigned(Package) then
          AddPackage(Group, Package)
        else
          AddProblem(Group, AFacts.Targets[Index].Path, ProjectNotLoaded);
      end;
    end;
    if Assigned(FGraph) then
      for Other := 0 to FGraph.PackageCount - 1 do
      begin
        Listed := False;
        for Index := 0 to High(AFacts.Targets) do
          Listed := Listed or SamePath(AFacts.Targets[Index].Path,
            FGraph.Packages[Other].Path);
        if not Listed then
          AddPackage(TyNoTreeNode, FGraph.Packages[Other]);
      end;
    Section := TyNoTreeNode;
    if Assigned(FGraph) then
      for Index := 0 to FGraph.UnresolvedPackageCount - 1 do
      begin
        if not FactsListPackage(AFacts,
          FGraph.UnresolvedPackages[Index].Name) then
          Continue;
        if Section = TyNoTreeNode then
          Section := Add(TyNoTreeNode, WorkspaceSectionUnresolved,
            'package-x', True, pnkSection, '');
        Add(Section, FGraph.UnresolvedPackages[Index].Name +
          WorkspaceRequestedBy +
          ExtractFileName(FGraph.UnresolvedPackages[Index].RequestedBy) +
          WorkspaceRepairSuffix, 'triangle-alert', False, pnkProblem, '');
      end;
    if Length(AFindings) > 0 then
    begin
      Section := Add(TyNoTreeNode, ProjectHealthSection, 'triangle-alert',
        True, pnkSection, '');
      for Index := 0 to High(AFindings) do
        Add(Section, Format(ProjectHealthRowFormat,
          [PackageHealthKindName(AFindings[Index].Kind),
          AFindings[Index].PackageName, AFindings[Index].Detail,
          AFindings[Index].RepairAction]), 'triangle-alert', False,
          pnkProblem, AFindings[Index].PackagePath);
    end;
    if Length(AGenerations) > 0 then
    begin
      Section := Add(TyNoTreeNode, ProjectGenerationSection, 'layers', True,
        pnkSection, '');
      for Index := 0 to High(AGenerations) do
        Add(Section, Format(ProjectGenerationRowFormat,
          [DesignerGenerationHealthName(AGenerations[Index].Health),
          AGenerations[Index].Fingerprint, AGenerations[Index].Reason,
          AGenerations[Index].LogPath]), '', False, pnkProblem,
          AGenerations[Index].LogPath);
    end;
    if FNodeCount = 0 then
      Add(TyNoTreeNode, ProjectHeadingNoProject, 'info', False, pnkSection,
        '');
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyProjectView.OwnerOf(ANode: TTyTreeNodeId): string;
begin
  Result := '';
  if (ANode >= 0) and (ANode < FNodeCount) then
    Result := FOwners[ANode];
end;

procedure TTyProjectView.NoteExpanded(ANode: TTyTreeNodeId;
  AExpanded: Boolean);
begin
  if (ANode >= 0) and (ANode < FNodeCount) then
    FOpened.Values[FKeys[ANode]] := IntToStr(Ord(AExpanded));
end;

function TTyProjectView.NodeKind(ANode: TTyTreeNodeId): TTyProjectNodeKind;
begin
  if (ANode < 0) or (ANode >= FNodeCount) then
    Exit(pnkSection);
  Result := FKinds[ANode];
end;

function TTyProjectView.TryPathForNode(ANode: TTyTreeNodeId;
  out APath: string): Boolean;
begin
  APath := '';
  if (ANode >= 0) and (ANode < FNodeCount) then
    APath := FPaths[ANode];
  Result := APath <> '';
end;

end.
