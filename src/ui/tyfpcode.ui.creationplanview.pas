unit tyfpcode.ui.creationplanview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.treesurface, tyfpcode.create.manifest,
  tyfpcode.create.plan;

resourcestring
  PlanViewNoPlan = 'No plan preview: select a template and build a plan.';
  PlanViewFilesNode = 'Files';
  PlanViewThenNode = 'Then';
  TemplateCategoryProjects = 'Projects';
  TemplateCategoryItems = 'Items';
  PlanViewGraphEditFormat = 'graph-edit %s %s';
  PlanViewDependencyFormat = 'dependency %s %s';
  PlanViewPostActionFormat = 'post-action %s %s';

const
  PlanViewFileIcon = 'file-plus';
  PlanViewFolderIcon = 'folder-plus';
  PlanViewModifyIcon = 'file-pen';
  PlanViewConflictIcon = 'triangle-alert';
  PlanViewFilesIcon = 'files';
  PlanViewThenIcon = 'list-checks';
  PlanViewActionIcon = 'play';

type
  TTyTemplateManifests = array of TTyTemplateManifest;

  TTyTemplateGroup = record
    Caption: string;
    Templates: TTyTemplateManifests;
  end;
  TTyTemplateGroups = array of TTyTemplateGroup;

  TTyCreationPlanView = class
  private
    FSurface: ITyTreeSurface;
    function ConflictIndexFor(const APlan: TTyGenerationPlan;
      const ARelPath: string): Integer;
  public
    constructor Create(const ASurface: ITyTreeSurface);
    destructor Destroy; override;
    procedure Render(const APlan: TTyGenerationPlan);
    procedure Render(const APlan: TTyGenerationPlan;
      const AViolations: TTyPlanViolations);
  end;

function GroupTemplatesByCategory(ACatalog: TTyTemplateCatalog
  ): TTyTemplateGroups;

implementation

function SamePlanPath(const ALeft, ARight: string): Boolean;
begin
  Result := StringReplace(ALeft, '\', '/', [rfReplaceAll]) =
    StringReplace(ARight, '\', '/', [rfReplaceAll]);
end;

function GroupTemplatesByCategory(ACatalog: TTyTemplateCatalog
  ): TTyTemplateGroups;
var
  Index, Slot: Integer;
  Manifest: TTyTemplateManifest;
  Projects, Items: TTyTemplateManifests;
begin
  Result := nil;
  Projects := nil;
  Items := nil;
  if ACatalog = nil then
    Exit;
  for Index := 0 to ACatalog.Count - 1 do
  begin
    Manifest := ACatalog.Manifests[Index];
    if Manifest.AssetKind = takProject then
    begin
      SetLength(Projects, Length(Projects) + 1);
      Projects[High(Projects)] := Manifest;
    end
    else
    begin
      SetLength(Items, Length(Items) + 1);
      Items[High(Items)] := Manifest;
    end;
  end;
  Slot := 0;
  if Length(Projects) > 0 then
  begin
    SetLength(Result, Slot + 1);
    Result[Slot].Caption := TemplateCategoryProjects;
    Result[Slot].Templates := Projects;
    Inc(Slot);
  end;
  if Length(Items) > 0 then
  begin
    SetLength(Result, Slot + 1);
    Result[Slot].Caption := TemplateCategoryItems;
    Result[Slot].Templates := Items;
  end;
end;

constructor TTyCreationPlanView.Create(const ASurface: ITyTreeSurface);
begin
  inherited Create;
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Plan surface must be assigned');
  FSurface := ASurface;
end;

destructor TTyCreationPlanView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

function TTyCreationPlanView.ConflictIndexFor(const APlan: TTyGenerationPlan;
  const ARelPath: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to APlan.ConflictCount - 1 do
    if SamePlanPath(APlan.Conflicts[Index].Target, ARelPath) then
      Exit(Index);
  Result := -1;
end;

procedure TTyCreationPlanView.Render(const APlan: TTyGenerationPlan);
begin
  Render(APlan, nil);
end;

procedure TTyCreationPlanView.Render(const APlan: TTyGenerationPlan;
  const AViolations: TTyPlanViolations);
var
  Files, Then_, Node: TTyTreeNodeId;
  Index, Slot: Integer;
  Matched: array of Boolean;
  Text, Icon: string;
  Violated: array of Boolean;

  function ViolationFor(const ARelPath: string): Integer;
  var
    At: Integer;
  begin
    for At := 0 to High(AViolations) do
      if SamePlanPath(AViolations[At].Target, ARelPath) then
        Exit(At);
    Result := -1;
  end;

  procedure AddPathNode(const ALine, ARelPath, AIcon: string);
  var
    Own, At: Integer;
  begin
    Own := ConflictIndexFor(APlan, ARelPath);
    At := ViolationFor(ARelPath);
    if (Own < 0) and (At < 0) then
    begin
      FSurface.AddNode(Files, ALine, AIcon, False);
      Exit;
    end;
    Node := FSurface.AddNode(Files, ALine, PlanViewConflictIcon, True);
    if Own >= 0 then
    begin
      Matched[Own] := True;
      FSurface.AddNode(Node, APlan.Conflicts[Own].Kind + ': ' +
        APlan.Conflicts[Own].Detail, '', False);
    end;
    if At >= 0 then
    begin
      Violated[At] := True;
      FSurface.AddNode(Node, AViolations[At].Reason + ': ' +
        AViolations[At].Detail, '', False);
    end;
  end;

begin
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if APlan = nil then
    begin
      FSurface.AddNode(TyNoTreeNode, PlanViewNoPlan, '', False);
      Exit;
    end;
    SetLength(Matched, APlan.ConflictCount);
    SetLength(Violated, Length(AViolations));
    Files := FSurface.AddNode(TyNoTreeNode, PlanViewFilesNode,
      PlanViewFilesIcon, True);
    for Index := 0 to APlan.DirectoryCount - 1 do
      AddPathNode(PlanOpCreateDir + ' ' + APlan.Directories[Index].RelPath,
        APlan.Directories[Index].RelPath, PlanViewFolderIcon);
    for Index := 0 to APlan.FileCount - 1 do
    begin
      if APlan.Files[Index].Operation = popModifyFile then
      begin
        Text := PlanOpModifyFile;
        Icon := PlanViewModifyIcon;
      end
      else
      begin
        Text := PlanOpCreateFile;
        Icon := PlanViewFileIcon;
      end;
      AddPathNode(Text + ' ' + APlan.Files[Index].RelPath,
        APlan.Files[Index].RelPath, Icon);
    end;
    for Index := 0 to APlan.ConflictCount - 1 do
      if not Matched[Index] then
      begin
        Node := FSurface.AddNode(Files, APlan.Conflicts[Index].Target,
          PlanViewConflictIcon, True);
        FSurface.AddNode(Node, APlan.Conflicts[Index].Kind + ': ' +
          APlan.Conflicts[Index].Detail, '', False);
      end;
    for Index := 0 to High(AViolations) do
      if not Violated[Index] then
      begin
        Node := FSurface.AddNode(Files, AViolations[Index].Target,
          PlanViewConflictIcon, True);
        FSurface.AddNode(Node, AViolations[Index].Reason + ': ' +
          AViolations[Index].Detail, '', False);
      end;
    if (APlan.PostActionCount > 0) or (APlan.GraphEditCount > 0) or
      (APlan.DependencyCount > 0) then
    begin
      Then_ := FSurface.AddNode(TyNoTreeNode, PlanViewThenNode,
        PlanViewThenIcon, True);
      for Slot := 0 to APlan.GraphEditCount - 1 do
        FSurface.AddNode(Then_, Format(PlanViewGraphEditFormat,
          [APlan.GraphEdits[Slot].RelPath, APlan.GraphEdits[Slot].UnitName]),
          PlanViewActionIcon, False);
      for Slot := 0 to APlan.DependencyCount - 1 do
        FSurface.AddNode(Then_, Format(PlanViewDependencyFormat,
          [APlan.Dependencies[Slot].PackageId,
          APlan.Dependencies[Slot].Version]), PlanViewActionIcon, False);
      for Slot := 0 to APlan.PostActionCount - 1 do
        FSurface.AddNode(Then_, Format(PlanViewPostActionFormat,
          [APlan.PostActions[Slot].Kind, APlan.PostActions[Slot].Target]),
          PlanViewActionIcon, False);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

end.
