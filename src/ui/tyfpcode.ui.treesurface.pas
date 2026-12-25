unit tyfpcode.ui.treesurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, tyControls.TreeView,
  tyfpcode.core.treesurface;

type
  TTyTreeNodeExpandEvent = procedure(ANode: TTyTreeNodeId;
    AExpanded: Boolean) of object;

  TTyTreeViewSurface = class(TInterfacedObject, ITyTreeSurface)
  private
    FCount: Integer;
    FEmphasised: array of Boolean;
    FItems: array of TTyTreeNodeItem;
    FOnNodeExpandChanged: TTyTreeNodeExpandEvent;
    FRebuilding: Boolean;
    FTree: TTyTreeView;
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
    function ItemOf(ANode: TTyTreeNodeId): TTyTreeNodeItem;
    function IsChecked(ANode: TTyTreeNodeId): Boolean;
    procedure SelectNode(ANode: TTyTreeNodeId);
    procedure EmphasiseNode(ANode: TTyTreeNodeId);
    function NodeEmphasised(ANode: TTyTreeNodeId): Boolean;
    property Count: Integer read FCount;
    property OnNodeExpandChanged: TTyTreeNodeExpandEvent
      read FOnNodeExpandChanged write FOnNodeExpandChanged;
    property Tree: TTyTreeView read FTree;
  end;

  TTyVirtualTreeSurface = class(TInterfacedObject, ITyTreeSurface)
  private
    FChildren: array of TTyTreeNodeIds;
    FCount: Integer;
    FEmphasised: array of Boolean;
    FExpanded: array of Boolean;
    FIcons: array of string;
    FImageIndexes: array of Integer;
    FIndexes: array of Integer;
    FInks: array of TColor;
    FOnNodeExpandChanged: TTyTreeNodeExpandEvent;
    FParents: array of TTyTreeNodeId;
    FRebuilding: Boolean;
    FTexts: array of string;
    FTree: TTyTreeView;
    FUpdating: Integer;
    function ChildrenOf(AParent: TTyTreeNodeId): TTyTreeNodeIds;
    procedure Sync(AParentNode: PTyTreeNode; AParent: TTyTreeNodeId);
    procedure SyncTree;
    procedure HandleGetText(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      var Text: string);
    procedure HandleGetImageIndex(Sender: TTyCustomTreeView;
      Node: PTyTreeNode; Kind: TTyVTImageKind; Column: Integer;
      var Ghosted: Boolean; var ImageIndex: Integer);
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
    function TreeNodeOf(ANode: TTyTreeNodeId): PTyTreeNode;
    procedure ChangeNode(ANode: TTyTreeNodeId; const AText, AIcon: string;
      AInk: TColor = clDefault);
    function TextOf(ANode: TTyTreeNodeId): string;
    function IconOf(ANode: TTyTreeNodeId): string;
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
  tyfpcode.ui.icons;

constructor TTyTreeViewSurface.Create(ATree: TTyTreeView);
begin
  inherited Create;
  FTree := ATree;
  FTree.Images := TyFPCodeIcons.Images;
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

procedure TTyTreeViewSurface.BeginUpdate;
begin
  TyFPCodeIcons.BeginUpdate;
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
  TyFPCodeIcons.IndexOf(AIcon);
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
  TyFPCodeIcons.EndUpdate;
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
  Result := ItemOf(ANode);
end;

function TTyTreeViewSurface.ItemOf(ANode: TTyTreeNodeId): TTyTreeNodeItem;
begin
  Result := nil;
  if (ANode >= 0) and (ANode < FCount) then
    Result := FItems[ANode];
end;

function TTyTreeViewSurface.IsChecked(ANode: TTyTreeNodeId): Boolean;
var
  Item: TTyTreeNodeItem;
begin
  Item := ItemOf(ANode);
  if not Assigned(Item) then
    Exit(False);
  if Assigned(Item.Node) then
    Result := Item.Node^.CheckState = csChecked
  else
    Result := Item.CheckState = csChecked;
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

constructor TTyVirtualTreeSurface.Create(ATree: TTyTreeView);
begin
  inherited Create;
  FTree := ATree;
  FTree.Images := TyFPCodeIcons.Images;
  SetLength(FChildren, 1);
  FTree.OnGetText := @HandleGetText;
  FTree.OnGetImageIndex := @HandleGetImageIndex;
  FTree.OnExpanded := @HandleExpanded;
  FTree.OnCollapsed := @HandleCollapsed;
  FTree.OnPaintText := @HandlePaintText;
end;

procedure TTyVirtualTreeSurface.Detach;
begin
  if FTree = nil then
    Exit;
  FTree.OnGetText := nil;
  FTree.OnGetImageIndex := nil;
  FTree.OnExpanded := nil;
  FTree.OnCollapsed := nil;
  FTree.OnPaintText := nil;
  FTree := nil;
end;

function TTyVirtualTreeSurface.ChildrenOf(
  AParent: TTyTreeNodeId): TTyTreeNodeIds;
begin
  Result := nil;
  if (AParent >= TyNoTreeNode) and (AParent + 1 < Length(FChildren)) then
    Result := FChildren[AParent + 1];
end;

procedure TTyVirtualTreeSurface.BeginUpdate;
begin
  TyFPCodeIcons.BeginUpdate;
  Inc(FUpdating);
end;

procedure TTyVirtualTreeSurface.Clear;
begin
  FCount := 0;
  SetLength(FChildren, 1);
  FChildren[0] := nil;
  FEmphasised := nil;
  FInks := nil;
  if FUpdating = 0 then
    SyncTree;
end;

function TTyVirtualTreeSurface.AddNode(AParent: TTyTreeNodeId;
  const AText, AIcon: string; AExpanded: Boolean): TTyTreeNodeId;
var
  Slot: Integer;
begin
  if (AParent < 0) or (AParent >= FCount) then
    AParent := TyNoTreeNode;
  if FCount = Length(FTexts) then
  begin
    SetLength(FTexts, FCount * 2 + 16);
    SetLength(FIcons, Length(FTexts));
    SetLength(FImageIndexes, Length(FTexts));
    SetLength(FExpanded, Length(FTexts));
    SetLength(FParents, Length(FTexts));
    SetLength(FIndexes, Length(FTexts));
  end;
  Result := FCount;
  Inc(FCount);
  FTexts[Result] := AText;
  FIcons[Result] := AIcon;
  FImageIndexes[Result] := TyFPCodeIcons.IndexOf(AIcon);
  FExpanded[Result] := AExpanded;
  FParents[Result] := AParent;
  if Length(FChildren) < FCount + 1 then
    SetLength(FChildren, FCount * 2 + 16);
  FChildren[Result + 1] := nil;
  Slot := Length(FChildren[AParent + 1]);
  SetLength(FChildren[AParent + 1], Slot + 1);
  FChildren[AParent + 1][Slot] := Result;
  FIndexes[Result] := Slot;
  if FUpdating = 0 then
    SyncTree;
end;

procedure TTyVirtualTreeSurface.EndUpdate;
begin
  if FUpdating > 0 then
  begin
    Dec(FUpdating);
    TyFPCodeIcons.EndUpdate;
  end;
  if FUpdating = 0 then
    SyncTree;
end;

procedure TTyVirtualTreeSurface.SyncTree;
begin
  if FTree = nil then
    Exit;
  FRebuilding := True;
  FTree.BeginUpdate;
  try
    Sync(nil, TyNoTreeNode);
  finally
    FTree.EndUpdate;
    FRebuilding := False;
  end;
  FTree.Invalidate;
end;

procedure TTyVirtualTreeSurface.Sync(AParentNode: PTyTreeNode;
  AParent: TTyTreeNodeId);
var
  Id: TTyTreeNodeId;
  Ids: TTyTreeNodeIds;
  Index: Integer;
  Node: PTyTreeNode;
begin
  Ids := ChildrenOf(AParent);
  if AParentNode = nil then
    FTree.RootNodeCount := Length(Ids)
  else
    FTree.SetChildCount(AParentNode, Length(Ids));
  Node := FTree.GetFirstChild(AParentNode);
  for Index := 0 to High(Ids) do
  begin
    Id := Ids[Index];
    if Length(ChildrenOf(Id)) > 0 then
    begin
      FTree.HasChildren[Node] := True;
      Sync(Node, Id);
      FTree.Expanded[Node] := FExpanded[Id];
    end
    else
    begin
      FTree.HasChildren[Node] := False;
      if FTree.GetFirstChild(Node) <> nil then
        FTree.SetChildCount(Node, 0);
    end;
    Node := FTree.GetNextSibling(Node);
  end;
end;

function TTyVirtualTreeSurface.NodeOf(ANode: PTyTreeNode): TTyTreeNodeId;
var
  Ids: TTyTreeNodeIds;
  Parent: PTyTreeNode;
  ParentId: TTyTreeNodeId;
begin
  Result := TyNoTreeNode;
  if (ANode = nil) or (FTree = nil) then
    Exit;
  Parent := FTree.GetParent(ANode);
  ParentId := TyNoTreeNode;
  if Parent <> nil then
  begin
    ParentId := NodeOf(Parent);
    if ParentId = TyNoTreeNode then
      Exit;
  end;
  Ids := ChildrenOf(ParentId);
  if ANode^.Index < Cardinal(Length(Ids)) then
    Result := Ids[ANode^.Index];
end;

function TTyVirtualTreeSurface.TreeNodeOf(ANode: TTyTreeNodeId): PTyTreeNode;
var
  Index: Integer;
  Parent: PTyTreeNode;
begin
  Result := nil;
  if (ANode < 0) or (ANode >= FCount) or (FTree = nil) then
    Exit;
  Parent := nil;
  if FParents[ANode] <> TyNoTreeNode then
  begin
    Parent := TreeNodeOf(FParents[ANode]);
    if Parent = nil then
      Exit;
  end;
  Result := FTree.GetFirstChild(Parent);
  for Index := 1 to FIndexes[ANode] do
    if Result <> nil then
      Result := FTree.GetNextSibling(Result);
end;

procedure TTyVirtualTreeSurface.ChangeNode(ANode: TTyTreeNodeId;
  const AText, AIcon: string; AInk: TColor);
var
  Index: Integer;
begin
  if (ANode < 0) or (ANode >= FCount) then
    Exit;
  FTexts[ANode] := AText;
  if FIcons[ANode] <> AIcon then
  begin
    FIcons[ANode] := AIcon;
    FImageIndexes[ANode] := TyFPCodeIcons.IndexOf(AIcon);
  end;
  if (Length(FInks) < FCount) and (AInk <> clDefault) then
  begin
    Index := Length(FInks);
    SetLength(FInks, FCount);
    for Index := Index to High(FInks) do
      FInks[Index] := clDefault;
  end;
  if ANode <= High(FInks) then
    FInks[ANode] := AInk;
end;

function TTyVirtualTreeSurface.TextOf(ANode: TTyTreeNodeId): string;
begin
  Result := '';
  if (ANode >= 0) and (ANode < FCount) then
    Result := FTexts[ANode];
end;

function TTyVirtualTreeSurface.IconOf(ANode: TTyTreeNodeId): string;
begin
  Result := '';
  if (ANode >= 0) and (ANode < FCount) then
    Result := FIcons[ANode];
end;

function TTyVirtualTreeSurface.SelectedNode: TTyTreeNodeId;
begin
  Result := TyNoTreeNode;
  if FTree <> nil then
    Result := NodeOf(FTree.Selected);
end;

procedure TTyVirtualTreeSurface.SelectNode(ANode: TTyTreeNodeId);
begin
  if FTree <> nil then
    FTree.Selected := TreeNodeOf(ANode);
end;

procedure TTyVirtualTreeSurface.EmphasiseNode(ANode: TTyTreeNodeId);
begin
  if (ANode < 0) or (ANode >= FCount) then
    Exit;
  if Length(FEmphasised) < FCount then
    SetLength(FEmphasised, FCount);
  FEmphasised[ANode] := True;
  if FTree <> nil then
    FTree.Invalidate;
end;

function TTyVirtualTreeSurface.NodeEmphasised(ANode: TTyTreeNodeId): Boolean;
begin
  Result := (ANode >= 0) and (ANode < Length(FEmphasised)) and
    FEmphasised[ANode];
end;

procedure TTyVirtualTreeSurface.HandleGetText(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; var Text: string);
begin
  Text := TextOf(NodeOf(Node));
end;

procedure TTyVirtualTreeSurface.HandleGetImageIndex(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Kind: TTyVTImageKind; Column: Integer;
  var Ghosted: Boolean; var ImageIndex: Integer);
var
  Id: TTyTreeNodeId;
begin
  if not (Kind in [ikNormal, ikSelected]) then
    Exit;
  Id := NodeOf(Node);
  if (Id >= 0) and (Id < FCount) then
    ImageIndex := FImageIndexes[Id];
end;

procedure TTyVirtualTreeSurface.HandlePaintText(Sender: TTyCustomTreeView;
  const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
  TextType: TTyVSTTextType);
var
  Id: TTyTreeNodeId;
begin
  Id := NodeOf(Node);
  if (Id >= 0) and (Id <= High(FInks)) and (FInks[Id] <> clDefault) and
    (Sender.Selected <> Node) then
    TargetCanvas.Font.Color := FInks[Id];
  if NodeEmphasised(NodeOf(Node)) then
    TargetCanvas.Font.Style := TargetCanvas.Font.Style + [fsBold];
end;

procedure TTyVirtualTreeSurface.NotifyExpand(Node: PTyTreeNode;
  AExpanded: Boolean);
var
  Id: TTyTreeNodeId;
begin
  if FRebuilding or not Assigned(FOnNodeExpandChanged) then
    Exit;
  Id := NodeOf(Node);
  if Id = TyNoTreeNode then
    Exit;
  FExpanded[Id] := AExpanded;
  FOnNodeExpandChanged(Id, AExpanded);
end;

procedure TTyVirtualTreeSurface.HandleExpanded(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  NotifyExpand(Node, True);
end;

procedure TTyVirtualTreeSurface.HandleCollapsed(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  NotifyExpand(Node, False);
end;

end.
