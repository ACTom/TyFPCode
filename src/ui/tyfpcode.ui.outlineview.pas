unit tyfpcode.ui.outlineview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.treesurface, tyfpcode.lang.protocol;

resourcestring
  OutlineHeadingEmpty = 'Nothing to show.';

type
  TTyOutlineView = class
  private
    FItems: TTyLangItems;
    FNodeItems: array of Integer;
    FSurface: ITyTreeSurface;
    procedure Note(ANode: TTyTreeNodeId; AItem: Integer);
  public
    constructor Create(const ASurface: ITyTreeSurface);
    destructor Destroy; override;
    procedure Render(const AItems: TTyLangItems);
    procedure RenderUnavailable(const AReason: string);
    function TryItemForNode(ANode: TTyTreeNodeId;
      out AItem: TTyLangItem): Boolean;
  end;

implementation

constructor TTyOutlineView.Create(const ASurface: ITyTreeSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyOutlineView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

function OutlineIcon(const AItem: TTyLangItem; AHasMembers: Boolean): string;
begin
  if SameText(AItem.Detail, 'Type') then
  begin
    if AHasMembers then
      Result := 'box'
    else
      Result := 'type';
  end
  else if SameText(AItem.Detail, 'Procedure') then
    Result := 'square-function'
  else if SameText(AItem.Detail, 'Property') then
    Result := 'wrench'
  else if SameText(AItem.Detail, 'Var') or SameText(AItem.Detail, 'Const') then
    Result := 'variable'
  else
    Result := 'circle-dot';
end;

procedure TTyOutlineView.Note(ANode: TTyTreeNodeId; AItem: Integer);
begin
  if ANode >= Length(FNodeItems) then
    SetLength(FNodeItems, ANode + 1);
  FNodeItems[ANode] := AItem;
end;

procedure TTyOutlineView.Render(const AItems: TTyLangItems);
var
  Index, Top: Integer;
  Stack: array of Integer;
  Nodes: array of TTyTreeNodeId;
  Parent, Node: TTyTreeNodeId;
  HasMembers: Boolean;
begin
  FItems := Copy(AItems, 0, Length(AItems));
  FNodeItems := nil;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(FItems) = 0 then
    begin
      Note(FSurface.AddNode(TyNoTreeNode, OutlineHeadingEmpty, '', False), -1);
      Exit;
    end;
    SetLength(Stack, Length(FItems));
    SetLength(Nodes, Length(FItems));
    Top := -1;
    for Index := 0 to High(FItems) do
    begin
      while (Top >= 0) and (FItems[Stack[Top]].Depth >= FItems[Index].Depth) do
        Dec(Top);
      if Top >= 0 then
        Parent := Nodes[Stack[Top]]
      else
        Parent := TyNoTreeNode;
      HasMembers := (Index < High(FItems)) and
        (FItems[Index + 1].Depth > FItems[Index].Depth);
      Node := FSurface.AddNode(Parent, FItems[Index].Text,
        OutlineIcon(FItems[Index], HasMembers), True);
      Nodes[Index] := Node;
      Note(Node, Index);
      Inc(Top);
      Stack[Top] := Index;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOutlineView.RenderUnavailable(const AReason: string);
begin
  FItems := nil;
  FNodeItems := nil;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Note(FSurface.AddNode(TyNoTreeNode, AReason, 'info', False), -1);
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyOutlineView.TryItemForNode(ANode: TTyTreeNodeId;
  out AItem: TTyLangItem): Boolean;
begin
  AItem := Default(TTyLangItem);
  Result := (ANode >= 0) and (ANode < Length(FNodeItems)) and
    (FNodeItems[ANode] >= 0) and (FNodeItems[ANode] <= High(FItems));
  if Result then
    AItem := FItems[FNodeItems[ANode]];
end;

end.
