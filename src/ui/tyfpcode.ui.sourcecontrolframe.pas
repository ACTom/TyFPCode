unit tyfpcode.ui.sourcecontrolframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Menus, tyControls.TreeView,
  tyControls.Memo, tyControls.Button, tyControls.Menu,
  tyfpcode.core.treesurface, tyfpcode.ui.treesurface,
  tyfpcode.ui.sourcecontrolview,
  tyControls.Types, tyControls.Base;

type
  TTySourceControlFrame = class(TFrame, ITyThemedBackground)
    MessageMemo: TTyMemo;
    CommitButton: TTyButton;
    ChangesTree: TTyTreeView;
    ChangesMenu: TTyPopupMenu;
    StageItem: TMenuItem;
    UnstageItem: TMenuItem;
    OpenMergeItem: TMenuItem;
  private
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTySourceControlView;
    procedure HandleMenuPopup(Sender: TObject);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TrySelected(out APath: string; out AStaged: Boolean): Boolean;
    function TryPathAt(ANode: PTyTreeNode; out APath: string;
      out AStaged: Boolean): Boolean;
    function IsConflictAt(ANode: PTyTreeNode): Boolean;
    function IsSelectedConflict: Boolean;
    property View: TTySourceControlView read FView;
  end;

implementation

{$R *.lfm}

constructor TTySourceControlFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyTreeViewSurface.Create(ChangesTree);
  FSurfaceRef := FSurface;
  FView := TTySourceControlView.Create(FSurfaceRef);
  ChangesMenu.OnPopup := @HandleMenuPopup;
end;

destructor TTySourceControlFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

function TTySourceControlFrame.TryPathAt(ANode: PTyTreeNode;
  out APath: string; out AStaged: Boolean): Boolean;
begin
  Result := FView.TryPathForNode(FSurface.NodeOf(ANode), APath, AStaged);
end;

function TTySourceControlFrame.TrySelected(out APath: string;
  out AStaged: Boolean): Boolean;
begin
  Result := TryPathAt(ChangesTree.Selected, APath, AStaged);
end;

function TTySourceControlFrame.IsConflictAt(ANode: PTyTreeNode): Boolean;
begin
  Result := FView.IsConflictNode(FSurface.NodeOf(ANode));
end;

function TTySourceControlFrame.IsSelectedConflict: Boolean;
begin
  Result := IsConflictAt(ChangesTree.Selected);
end;

procedure TTySourceControlFrame.HandleMenuPopup(Sender: TObject);
var
  Path: string;
  Staged, Found: Boolean;
begin
  Found := TrySelected(Path, Staged);
  StageItem.Visible := Found and not Staged;
  UnstageItem.Visible := Found and Staged;
  OpenMergeItem.Visible := Found and IsSelectedConflict;
end;

function TTySourceControlFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
