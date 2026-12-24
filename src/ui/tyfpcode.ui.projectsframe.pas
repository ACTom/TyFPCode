unit tyfpcode.ui.projectsframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Menus, tyControls.TreeView,
  tyControls.Menu, tyfpcode.core.treesurface, tyfpcode.ui.treesurface,
  tyfpcode.ui.projectview, tyControls.Frame;

type
  TTyProjectsFrame = class(TTyFrame)
    ProjectsTree: TTyTreeView;
    ProjectMenu: TTyPopupMenu;
    ActivateItem: TMenuItem;
    StartupItem: TMenuItem;
    CompileItem: TMenuItem;
    BuildItem: TMenuItem;
    OpenItem: TMenuItem;
    AddCompilerItem: TMenuItem;
    FilesLine: TMenuItem;
    OptionsItem: TMenuItem;
    AddFileItem: TMenuItem;
    RemoveFileItem: TMenuItem;
    GroupLine: TMenuItem;
    AddToGroupItem: TMenuItem;
    JoinGroupItem: TMenuItem;
    RemoveFromGroupItem: TMenuItem;
    MoveUpItem: TMenuItem;
    MoveDownItem: TMenuItem;
  private
    FOnMenu: TNotifyEvent;
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyProjectView;
    procedure HandleMenuPopup(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TryNodeAt(ANode: PTyTreeNode; out AKind: TTyProjectNodeKind;
      out APath: string): Boolean;
    function TrySelected(out AKind: TTyProjectNodeKind;
      out APath: string): Boolean;
    function OwnerAt(ANode: PTyTreeNode): string;
    property OnMenu: TNotifyEvent read FOnMenu write FOnMenu;
    property Surface: TTyTreeViewSurface read FSurface;
    property View: TTyProjectView read FView;
  end;

implementation

{$R *.lfm}

constructor TTyProjectsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyTreeViewSurface.Create(ProjectsTree);
  FSurfaceRef := FSurface;
  FView := TTyProjectView.Create(FSurfaceRef);
  FSurface.OnNodeExpandChanged := @FView.NoteExpanded;
  ProjectMenu.OnPopup := @HandleMenuPopup;
end;

destructor TTyProjectsFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

function TTyProjectsFrame.TryNodeAt(ANode: PTyTreeNode;
  out AKind: TTyProjectNodeKind; out APath: string): Boolean;
var
  Id: TTyTreeNodeId;
begin
  Id := FSurface.NodeOf(ANode);
  AKind := FView.NodeKind(Id);
  FView.TryPathForNode(Id, APath);
  Result := Id <> TyNoTreeNode;
end;

function TTyProjectsFrame.OwnerAt(ANode: PTyTreeNode): string;
begin
  Result := FView.OwnerOf(FSurface.NodeOf(ANode));
end;

function TTyProjectsFrame.TrySelected(out AKind: TTyProjectNodeKind;
  out APath: string): Boolean;
begin
  Result := TryNodeAt(ProjectsTree.Selected, AKind, APath);
end;

procedure TTyProjectsFrame.HandleMenuPopup(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
  Found, IsPackage, IsProject, Openable: Boolean;
begin
  Found := TrySelected(Kind, Path);
  IsProject := Found and (Kind = pnkProject);
  IsPackage := Found and (Kind = pnkPackage);
  Openable := Found and (Path <> '') and
    (Kind in [pnkProject, pnkPackage, pnkFile, pnkRequiredPackage]);
  ActivateItem.Visible := IsProject or (Found and
    (Kind in [pnkBuildMode, pnkPlatform]));
  AddCompilerItem.Visible := Found and
    (Kind in [pnkPlatform, pnkAddCompiler]);
  StartupItem.Visible := IsProject;
  CompileItem.Visible := IsProject or IsPackage;
  BuildItem.Visible := IsProject or IsPackage;
  OpenItem.Visible := Openable;
  if Assigned(FOnMenu) then
    FOnMenu(Self);
  FilesLine.Visible := OptionsItem.Visible or RemoveFileItem.Visible;
  GroupLine.Visible := (AddToGroupItem.Visible or JoinGroupItem.Visible or
    RemoveFromGroupItem.Visible) and
    (OpenItem.Visible or OptionsItem.Visible);
end;

end.
