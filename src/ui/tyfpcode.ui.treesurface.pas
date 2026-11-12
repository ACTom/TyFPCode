unit tyfpcode.ui.treesurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, tyControls.TreeView, tyControls.Icons.Lucide,
  tyfpcode.core.treesurface;

type
  TTyTreeNodeExpandEvent = procedure(ANode: TTyTreeNodeId;
    AExpanded: Boolean) of object;

  TTyTreeViewSurface = class(TInterfacedObject, ITyTreeSurface)
  private
    FCount: Integer;
    FEmphasised: array of Boolean;
    FImages: TTyLucideImageList;
    FItems: array of TTyTreeNodeItem;
    FOnNodeExpandChanged: TTyTreeNodeExpandEvent;
    FRebuilding: Boolean;
    FTree: TTyTreeView;
    procedure EnsureIcon(const AIcon: string);
    procedure HandlePaintText(Sender: TTyCustomTreeView;
      const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
      TextType: TTyVSTTextType);
    procedure HandleCollapsed(Sender: TTyCustomTreeView; Node: PTyTreeNode);
    procedure HandleExpanded(Sender: TTyCustomTreeView; Node: PTyTreeNode);
    procedure NotifyExpand(Node: PTyTreeNode; AExpanded: Boolean);
  public
    constructor Create(ATree: TTyTreeView);
    procedure Detach;
    procedure BeginUpdate;
    procedure Clear;
    function AddNode(AParent: TTyTreeNodeId; const AText, AIcon: string;
      AExpanded: Boolean): TTyTreeNodeId;
    procedure EndUpdate;
    function SelectedNode: TTyTreeNodeId;
    function NodeOf(ANode: PTyTreeNode): TTyTreeNodeId;
    function NodeForTest(ANode: TTyTreeNodeId): TTyTreeNodeItem;
    procedure SelectNode(ANode: TTyTreeNodeId);
    procedure EmphasiseNode(ANode: TTyTreeNodeId);
    function NodeEmphasised(ANode: TTyTreeNodeId): Boolean;
    property Count: Integer read FCount;
    property OnNodeExpandChanged: TTyTreeNodeExpandEvent
      read FOnNodeExpandChanged write FOnNodeExpandChanged;
    property Tree: TTyTreeView read FTree;
  end;

implementation

uses
  tyfpcode.ui.theme;

constructor TTyTreeViewSurface.Create(ATree: TTyTreeView);
begin
  inherited Create;
  FTree := ATree;
  if FTree.Images is TTyLucideImageList then
    FImages := TTyLucideImageList(FTree.Images)
  else
  begin
    FImages := TTyLucideImageList.Create(FTree);
    FTree.Images := FImages;
  end;
  FTree.OnExpanded := @HandleExpanded;
  FTree.OnCollapsed := @HandleCollapsed;
  FTree.OnPaintText := @HandlePaintText;
end;

procedure TTyTreeViewSurface.Detach;
begin
  if FTree = nil then
    Exit;
  FTree.OnExpanded := nil;
  FTree.OnCollapsed := nil;
  FTree.OnPaintText := nil;
end;

procedure TTyTreeViewSurface.EnsureIcon(const AIcon: string);
begin
  if (AIcon <> '') and (FImages.Names.IndexOf(AIcon) < 0) then
    FImages.Names.Add(AIcon);
end;

procedure TTyTreeViewSurface.BeginUpdate;
begin
  FTree.Items.BeginUpdate;
end;

procedure TTyTreeViewSurface.Clear;
begin
  FTree.Items.Clear;
  FCount := 0;
  FEmphasised := nil;
end;

function TTyTreeViewSurface.AddNode(AParent: TTyTreeNodeId;
  const AText, AIcon: string; AExpanded: Boolean): TTyTreeNodeId;
var
  ParentItem, Item: TTyTreeNodeItem;
begin
  ParentItem := nil;
  if (AParent >= 0) and (AParent < FCount) then
    ParentItem := FItems[AParent];
  EnsureIcon(AIcon);
  Item := FTree.Items.AddChild(ParentItem, AText);
  Item.ImageName := AIcon;
  Item.Expanded := AExpanded;
  if FCount = Length(FItems) then
    SetLength(FItems, FCount * 2 + 16);
  FItems[FCount] := Item;
  Result := FCount;
  Item.Data := Pointer(PtrUInt(Result + 1));
  Inc(FCount);
end;

procedure TTyTreeViewSurface.EndUpdate;
begin
  FRebuilding := True;
  try
    FTree.Items.EndUpdate;
  finally
    FRebuilding := False;
  end;
end;

function TTyTreeViewSurface.NodeOf(ANode: PTyTreeNode): TTyTreeNodeId;
var
  Item: TTyTreeNodeItem;
begin
  Result := TyNoTreeNode;
  if ANode = nil then
    Exit;
  Item := FTree.NodeItem[ANode];
  if Item = nil then
    Exit;
  Result := TTyTreeNodeId(PtrUInt(Item.Data)) - 1;
  if (Result < 0) or (Result >= FCount) then
    Result := TyNoTreeNode;
end;

function TTyTreeViewSurface.SelectedNode: TTyTreeNodeId;
begin
  Result := NodeOf(FTree.Selected);
end;

function TTyTreeViewSurface.NodeForTest(ANode: TTyTreeNodeId): TTyTreeNodeItem;
begin
  Result := nil;
  if (ANode >= 0) and (ANode < FCount) then
    Result := FItems[ANode];
end;

procedure TTyTreeViewSurface.SelectNode(ANode: TTyTreeNodeId);
begin
  if (ANode < 0) or (ANode >= FCount) then
    FTree.Selected := nil
  else
    FTree.Selected := FItems[ANode].Node;
end;

procedure TTyTreeViewSurface.EmphasiseNode(ANode: TTyTreeNodeId);
begin
  if (ANode < 0) or (ANode >= FCount) then
    Exit;
  if Length(FEmphasised) < FCount then
    SetLength(FEmphasised, FCount);
  FEmphasised[ANode] := True;
  FTree.Invalidate;
end;

function TTyTreeViewSurface.NodeEmphasised(ANode: TTyTreeNodeId): Boolean;
begin
  Result := (ANode >= 0) and (ANode < Length(FEmphasised)) and
    FEmphasised[ANode];
end;

procedure TTyTreeViewSurface.HandlePaintText(Sender: TTyCustomTreeView;
  const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
  TextType: TTyVSTTextType);
begin
  if NodeEmphasised(NodeOf(Node)) then
    TargetCanvas.Font.Style := TargetCanvas.Font.Style + [fsBold];
end;

procedure TTyTreeViewSurface.NotifyExpand(Node: PTyTreeNode;
  AExpanded: Boolean);
var
  Id: TTyTreeNodeId;
begin
  if FRebuilding or not Assigned(FOnNodeExpandChanged) then
    Exit;
  Id := NodeOf(Node);
  if Id <> TyNoTreeNode then
    FOnNodeExpandChanged(Id, AExpanded);
end;

procedure TTyTreeViewSurface.HandleExpanded(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  NotifyExpand(Node, True);
end;

procedure TTyTreeViewSurface.HandleCollapsed(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  NotifyExpand(Node, False);
end;

end.
