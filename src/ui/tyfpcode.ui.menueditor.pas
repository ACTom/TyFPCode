unit tyfpcode.ui.menueditor;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.GlyphButtons, tyControls.TreeView,
  tyfpcode.design.scene, tyfpcode.app.designer;

type
  TTyMenuEditorFrame = class(TTyFrame)
    ActionsBar: TTyPanel;
    MenuLabel: TTyLabel;
    ItemButton: TTySpeedButton;
    ChildButton: TTySpeedButton;
    LineButton: TTySpeedButton;
    DeleteButton: TTySpeedButton;
    UpButton: TTySpeedButton;
    DownButton: TTySpeedButton;
    OutButton: TTySpeedButton;
    InButton: TTySpeedButton;
    ClickButton: TTySpeedButton;
    ItemTree: TTyTreeView;
    procedure ChildButtonClick(Sender: TObject);
    procedure ClickButtonClick(Sender: TObject);
    procedure DeleteButtonClick(Sender: TObject);
    procedure DownButtonClick(Sender: TObject);
    procedure InButtonClick(Sender: TObject);
    procedure ItemButtonClick(Sender: TObject);
    procedure LineButtonClick(Sender: TObject);
    procedure OutButtonClick(Sender: TObject);
    procedure UpButtonClick(Sender: TObject);
  private
    FDesigner: TTyDesigner;
    FItems: array of TTyTreeNodeItem;
    FMenuName: string;
    FNames: TStringArray;
    FShape: string;
    FShowing: Boolean;
    function NameOf(ANode: PTyTreeNode): string;
    function PlaceIn(const AParent, AName: string): Integer;
    function Selected: string;
    function SortedChildren(const AParent: string): TStringArray;
    function ParentOf(const AName: string): string;
    procedure AddCaption(const ACaption: string; AInside: Boolean);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleNewText(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      Column: Integer; const NewText: string);
    procedure HandleNodeMoved(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleSelection(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure Move(ADown, AOut, AIn: Boolean);
    procedure ShowItems;
    procedure ShowSelection;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(ADesigner: TTyDesigner);
    procedure Unbind;
    procedure ShowParts(AParts: TTyDesignerParts);
    procedure Pick(const AName: string);
    function MenuOf(const AName: string): string;
    function Names: TStringArray;
    property MenuName: string read FMenuName;
  end;

resourcestring
  MenuEditorNewItem = 'New Item';

implementation

{$R *.lfm}

uses
  LCLType, tyControls.Icons.Lucide;

const
  LineCaption = '-';

constructor TTyMenuEditorFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ItemButton.IconFont := TyLucideFont;
  ChildButton.IconFont := TyLucideFont;
  LineButton.IconFont := TyLucideFont;
  DeleteButton.IconFont := TyLucideFont;
  UpButton.IconFont := TyLucideFont;
  DownButton.IconFont := TyLucideFont;
  OutButton.IconFont := TyLucideFont;
  InButton.IconFont := TyLucideFont;
  ClickButton.IconFont := TyLucideFont;
  ItemTree.OnChange := @HandleSelection;
  ItemTree.OnNewText := @HandleNewText;
  ItemTree.OnNodeMoved := @HandleNodeMoved;
  ItemTree.OnKeyDown := @HandleKeyDown;
end;

procedure TTyMenuEditorFrame.Bind(ADesigner: TTyDesigner);
begin
  FDesigner := ADesigner;
end;

procedure TTyMenuEditorFrame.Unbind;
begin
  FDesigner := nil;
  FMenuName := '';
  FShape := '';
  FShowing := True;
  ItemTree.Items.Clear;
  FShowing := False;
  FItems := nil;
  FNames := nil;
end;

function TTyMenuEditorFrame.MenuOf(const AName: string): string;
var
  Index: Integer;
begin
  Result := '';
  Index := DesignSceneIndexOf(FDesigner.Scene, AName);
  while (Index >= 0) and FDesigner.Scene.Items[Index].IsMenuItem do
    Index := DesignSceneIndexOf(FDesigner.Scene,
      FDesigner.Scene.Items[Index].ParentName);
  if (Index >= 0) and FDesigner.Scene.Items[Index].IsMenu then
    Result := FDesigner.Scene.Items[Index].Name;
end;

function TTyMenuEditorFrame.ParentOf(const AName: string): string;
var
  Index: Integer;
begin
  Result := '';
  Index := DesignSceneIndexOf(FDesigner.Scene, AName);
  if Index >= 0 then
    Result := FDesigner.Scene.Items[Index].ParentName;
end;

function TTyMenuEditorFrame.SortedChildren(
  const AParent: string): TStringArray;
begin
  Result := DesignSceneChildren(FDesigner.Scene, AParent);
end;

function TTyMenuEditorFrame.PlaceIn(const AParent,
  AName: string): Integer;
var
  Children: TStringArray;
begin
  Children := SortedChildren(AParent);
  for Result := 0 to High(Children) do
    if SameText(Children[Result], AName) then
      Exit;
  Result := -1;
end;

procedure TTyMenuEditorFrame.ShowParts(AParts: TTyDesignerParts);
var
  Menu_: string;
begin
  if not Assigned(FDesigner) or
    (AParts * [tdpScene, tdpSelection, tdpState] = []) then
    Exit;
  Menu_ := '';
  if FDesigner.State = tdsReady then
    Menu_ := MenuOf(FDesigner.Primary);
  if Menu_ <> FMenuName then
  begin
    FMenuName := Menu_;
    FShape := '';
  end;
  if Visible <> (FMenuName <> '') then
    Visible := FMenuName <> '';
  if FMenuName = '' then
    Exit;
  ShowItems;
  ShowSelection;
end;

procedure TTyMenuEditorFrame.ShowItems;
var
  Shape: string;

  function Label_(AIndex: Integer): string;
  begin
    Result := FDesigner.Scene.Items[AIndex].Text;
    if FDesigner.Scene.Items[AIndex].ShortcutText <> '' then
      Result := Result + '    ' +
        FDesigner.Scene.Items[AIndex].ShortcutText;
  end;

  procedure Describe(const AParent: string);
  var
    Child: string;
  begin
    for Child in SortedChildren(AParent) do
    begin
      Shape := Shape + #10 + AParent + '/' + Child + '=' +
        Label_(DesignSceneIndexOf(FDesigner.Scene, Child));
      Describe(Child);
    end;
  end;

  procedure AddChildren(AParent: TTyTreeNodeItem;
    const AParentName: string);
  var
    Child: string;
    Item: TTyTreeNodeItem;
  begin
    for Child in SortedChildren(AParentName) do
    begin
      Item := ItemTree.Items.AddChild(AParent,
        Label_(DesignSceneIndexOf(FDesigner.Scene, Child)));
      Item.Expanded := True;
      FItems := Concat(FItems, [Item]);
      FNames := Concat(FNames, [Child]);
      Item.Data := Pointer(PtrUInt(Length(FNames)));
      AddChildren(Item, Child);
    end;
  end;

begin
  Shape := FMenuName;
  Describe(FMenuName);
  if Shape = FShape then
    Exit;
  FShape := Shape;
  MenuLabel.Caption := FMenuName;
  FShowing := True;
  ItemTree.Items.BeginUpdate;
  try
    ItemTree.Items.Clear;
    FItems := nil;
    FNames := nil;
    AddChildren(nil, FMenuName);
  finally
    ItemTree.Items.EndUpdate;
    FShowing := False;
  end;
end;

procedure TTyMenuEditorFrame.ShowSelection;
var
  Index: Integer;
begin
  FShowing := True;
  try
    ItemTree.Selected := nil;
    for Index := 0 to High(FNames) do
      if SameText(FNames[Index], FDesigner.Primary) then
      begin
        ItemTree.Selected := FItems[Index].Node;
        ItemTree.ScrollIntoView(FItems[Index].Node);
      end;
  finally
    FShowing := False;
  end;
end;

function TTyMenuEditorFrame.NameOf(ANode: PTyTreeNode): string;
var
  Index: Integer;
  Item: TTyTreeNodeItem;
begin
  Result := '';
  if not Assigned(ANode) then
    Exit;
  Item := ItemTree.NodeItem[ANode];
  if not Assigned(Item) then
    Exit;
  Index := Integer(PtrUInt(Item.Data)) - 1;
  if (Index >= 0) and (Index <= High(FNames)) then
    Result := FNames[Index];
end;

function TTyMenuEditorFrame.Selected: string;
begin
  Result := NameOf(ItemTree.Selected);
end;

function TTyMenuEditorFrame.Names: TStringArray;
begin
  Result := FNames;
end;

procedure TTyMenuEditorFrame.Pick(const AName: string);
begin
  if Assigned(FDesigner) then
    FDesigner.Select([AName]);
end;

procedure TTyMenuEditorFrame.HandleSelection(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Name_: string;
begin
  if FShowing or not Assigned(FDesigner) then
    Exit;
  Name_ := Selected;
  if Name_ <> '' then
    FDesigner.Select([Name_]);
end;

procedure TTyMenuEditorFrame.HandleNewText(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; const NewText: string);
var
  Cut: Integer;
  Name_, Text_: string;
begin
  Name_ := NameOf(Node);
  if (Name_ = '') or not Assigned(FDesigner) then
    Exit;
  Text_ := NewText;
  Cut := Pos('    ', Text_);
  if Cut > 0 then
    SetLength(Text_, Cut - 1);
  FShape := '';
  if not SameText(FDesigner.Primary, Name_) then
    FDesigner.Select([Name_]);
  FDesigner.SetProperty('Caption', Text_);
end;

procedure TTyMenuEditorFrame.HandleNodeMoved(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Before: PTyTreeNode;
  Name_, Parent_: string;
  Place: Integer;
begin
  Name_ := NameOf(Node);
  if (Name_ = '') or not Assigned(FDesigner) then
    Exit;
  Parent_ := NameOf(ItemTree.GetParent(Node));
  if Parent_ = '' then
    Parent_ := FMenuName;
  Place := 0;
  Before := ItemTree.GetPrevSibling(Node);
  while Assigned(Before) do
  begin
    Inc(Place);
    Before := ItemTree.GetPrevSibling(Before);
  end;
  FShape := '';
  FDesigner.MoveMenuItem(Name_, Parent_, Place);
end;

procedure TTyMenuEditorFrame.AddCaption(const ACaption: string;
  AInside: Boolean);
var
  Name_, Parent_: string;
  Place: Integer;
begin
  if not Assigned(FDesigner) or (FMenuName = '') then
    Exit;
  Name_ := Selected;
  Parent_ := FMenuName;
  Place := MaxInt;
  if (Name_ <> '') and AInside then
    Parent_ := Name_
  else if Name_ <> '' then
  begin
    Parent_ := ParentOf(Name_);
    Place := PlaceIn(Parent_, Name_) + 1;
  end;
  FDesigner.AddMenuItem(Parent_, ACaption, Place);
end;

procedure TTyMenuEditorFrame.ItemButtonClick(Sender: TObject);
begin
  AddCaption(MenuEditorNewItem, False);
end;

procedure TTyMenuEditorFrame.ChildButtonClick(Sender: TObject);
begin
  AddCaption(MenuEditorNewItem, True);
end;

procedure TTyMenuEditorFrame.LineButtonClick(Sender: TObject);
begin
  AddCaption(LineCaption, False);
end;

procedure TTyMenuEditorFrame.DeleteButtonClick(Sender: TObject);
begin
  if Assigned(FDesigner) and (Selected <> '') then
    FDesigner.Delete_;
end;

procedure TTyMenuEditorFrame.Move(ADown, AOut, AIn: Boolean);
var
  Children: TStringArray;
  Name_, Parent_: string;
  Place: Integer;
begin
  Name_ := Selected;
  if (Name_ = '') or not Assigned(FDesigner) then
    Exit;
  Parent_ := ParentOf(Name_);
  Place := PlaceIn(Parent_, Name_);
  if AOut then
  begin
    if SameText(Parent_, FMenuName) then
      Exit;
    FDesigner.MoveMenuItem(Name_, ParentOf(Parent_),
      PlaceIn(ParentOf(Parent_), Parent_) + 1);
  end
  else if AIn then
  begin
    if Place < 1 then
      Exit;
    Children := SortedChildren(Parent_);
    FDesigner.MoveMenuItem(Name_, Children[Place - 1], MaxInt);
  end
  else if ADown then
    FDesigner.MoveMenuItem(Name_, Parent_, Place + 1)
  else if Place > 0 then
    FDesigner.MoveMenuItem(Name_, Parent_, Place - 1);
end;

procedure TTyMenuEditorFrame.UpButtonClick(Sender: TObject);
begin
  Move(False, False, False);
end;

procedure TTyMenuEditorFrame.DownButtonClick(Sender: TObject);
begin
  Move(True, False, False);
end;

procedure TTyMenuEditorFrame.OutButtonClick(Sender: TObject);
begin
  Move(False, True, False);
end;

procedure TTyMenuEditorFrame.InButtonClick(Sender: TObject);
begin
  Move(False, False, True);
end;

procedure TTyMenuEditorFrame.ClickButtonClick(Sender: TObject);
begin
  if Assigned(FDesigner) and (Selected <> '') then
    FDesigner.OpenEvent('OnClick');
end;

procedure TTyMenuEditorFrame.HandleKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if ItemTree.IsEditing then
    Exit;
  if (Key = VK_INSERT) and (Shift = []) then
    ItemButtonClick(Sender)
  else if (Key = VK_INSERT) and (Shift = [ssCtrl]) then
    ChildButtonClick(Sender)
  else if (Key = VK_DELETE) and (Shift = []) then
    DeleteButtonClick(Sender)
  else if (Key = VK_UP) and (Shift = [ssCtrl]) then
    UpButtonClick(Sender)
  else if (Key = VK_DOWN) and (Shift = [ssCtrl]) then
    DownButtonClick(Sender)
  else if (Key = VK_LEFT) and (Shift = [ssCtrl]) then
    OutButtonClick(Sender)
  else if (Key = VK_RIGHT) and (Shift = [ssCtrl]) then
    InButtonClick(Sender)
  else if (Key = VK_RETURN) and (Shift = []) then
    ClickButtonClick(Sender)
  else
    Exit;
  Key := 0;
end;

end.
