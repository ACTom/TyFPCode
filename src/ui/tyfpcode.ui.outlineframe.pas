unit tyfpcode.ui.outlineframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, tyControls.TreeView, tyfpcode.core.treesurface,
  tyfpcode.lang.protocol, tyfpcode.ui.treesurface, tyfpcode.ui.outlineview,
  tyControls.Types, tyControls.Base;

type
  TTyOutlineFrame = class(TFrame, ITyThemedBackground)
    OutlineTree: TTyTreeView;
  private
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyOutlineView;
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TryItemAt(ANode: PTyTreeNode; out AItem: TTyLangItem): Boolean;
    property Surface: TTyTreeViewSurface read FSurface;
    property View: TTyOutlineView read FView;
  end;

implementation

{$R *.lfm}

constructor TTyOutlineFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyTreeViewSurface.Create(OutlineTree);
  FSurfaceRef := FSurface;
  FView := TTyOutlineView.Create(FSurfaceRef);
end;

destructor TTyOutlineFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

function TTyOutlineFrame.TryItemAt(ANode: PTyTreeNode;
  out AItem: TTyLangItem): Boolean;
begin
  Result := FView.TryItemForNode(FSurface.NodeOf(ANode), AItem);
end;

function TTyOutlineFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
