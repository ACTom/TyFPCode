unit tyfpcode.ui.projectsframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Menus, tyControls.TreeView,
  tyControls.Menu, tyfpcode.core.treesurface, tyfpcode.ui.treesurface,
  tyfpcode.ui.projectview,
  tyControls.Types, tyControls.Base;

type
  TTyProjectsFrame = class(TFrame, ITyThemedBackground)
    ProjectsTree: TTyTreeView;
    ProjectMenu: TTyPopupMenu;
    ActivateItem: TMenuItem;
    StartupItem: TMenuItem;
    CompileItem: TMenuItem;
    BuildItem: TMenuItem;
    OpenItem: TMenuItem;
  private
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyProjectView;
    procedure HandleMenuPopup(Sender: TObject);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TryNodeAt(ANode: PTyTreeNode; out AKind: TTyProjectNodeKind;
      out APath: string): Boolean;
    function TrySelected(out AKind: TTyProjectNodeKind;
      out APath: string): Boolean;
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

function TTyProjectsFrame.TrySelected(out AKind: TTyProjectNodeKind;
  out APath: string): Boolean;
begin
  Result := TryNodeAt(ProjectsTree.Selected, AKind, APath);
end;

procedure TTyProjectsFrame.HandleMenuPopup(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
  Found, IsProject, Openable: Boolean;
begin
  Found := TrySelected(Kind, Path);
  IsProject := Found and (Kind = pnkProject);
  Openable := Found and (Path <> '') and
    (Kind in [pnkProject, pnkPackage, pnkFile, pnkRequiredPackage]);
  ActivateItem.Visible := IsProject;
  StartupItem.Visible := IsProject;
  CompileItem.Visible := IsProject;
  BuildItem.Visible := IsProject;
  OpenItem.Visible := Openable;
end;

function TTyProjectsFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
