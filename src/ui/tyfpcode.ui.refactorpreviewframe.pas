unit tyfpcode.ui.refactorpreviewframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, tyControls.TreeView, tyfpcode.core.treesurface,
  tyfpcode.ui.treesurface, tyfpcode.ui.refactorpreview,
  tyControls.Types, tyControls.Base;

type
  TTyRefactorPreviewFrame = class(TFrame, ITyThemedBackground)
    RefactorPreviewTree: TTyTreeView;
  private
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyRefactorPreviewView;
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TryLocationAt(ANode: PTyTreeNode; out APath: string;
      out AOffset: Integer): Boolean;
    property View: TTyRefactorPreviewView read FView;
  end;

implementation

{$R *.lfm}

constructor TTyRefactorPreviewFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyTreeViewSurface.Create(RefactorPreviewTree);
  FSurfaceRef := FSurface;
  FView := TTyRefactorPreviewView.Create(FSurfaceRef);
end;

destructor TTyRefactorPreviewFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

function TTyRefactorPreviewFrame.TryLocationAt(ANode: PTyTreeNode;
  out APath: string; out AOffset: Integer): Boolean;
begin
  Result := FView.TryLocationForNode(FSurface.NodeOf(ANode), APath, AOffset);
end;

function TTyRefactorPreviewFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
