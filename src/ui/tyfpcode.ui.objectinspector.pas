unit tyfpcode.ui.objectinspector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Menus, tyControls.Frame,
  tyControls.TreeView,
  tyControls.Splitter, tyControls.TabSet, tyControls.SearchBox,
  tyControls.ValueListEditor, tyControls.TyLabel, tyControls.Menu,
  tyfpcode.ui.rowink,
  tyfpcode.design.scene, tyfpcode.design.details, tyfpcode.app.designer,
  tyfpcode.ui.designicons, tyfpcode.ui.designcanvas, tyfpcode.ui.theme;

type
  TTyObjectInspectorFrame = class(TTyFrame)
    ComponentTree: TTyTreeView;
    TreeSplitter: TTySplitter;
    PageTabs: TTyTabSet;
    FilterBox: TTySearchBox;
    RowGrid: TTyValueListEditor;
    InfoLabel: TTyLabel;
    RowMenu: TTyPopupMenu;
    EditItem: TMenuItem;
    HandlerItem: TMenuItem;
    RowSeparator: TMenuItem;
    ResetItem: TMenuItem;
    FavoriteItem: TMenuItem;
    RowSeparator2: TMenuItem;
    CopyNameItem: TMenuItem;
    CopyValueItem: TMenuItem;
    PasteValueItem: TMenuItem;
    procedure CopyNameItemClick(Sender: TObject);
    procedure CopyValueItemClick(Sender: TObject);
    procedure EditItemClick(Sender: TObject);
    procedure FavoriteItemClick(Sender: TObject);
    procedure HandlerItemClick(Sender: TObject);
    procedure PasteValueItemClick(Sender: TObject);
    procedure ResetItemClick(Sender: TObject);
  private
    FChangedInk: TColor;
    FCollapsed: TStringList;
    FDragged: TStringArray;
    FDrop: TTyTreeDrop;
    FDropPending: Boolean;
    FDropTarget: string;
    FDesigner: TTyDesigner;
    FEditPressedAt: QWord;
    FEditPressedPath: string;
    FEditorSeen: TControl;
    FFavorites: TStringList;
    FIcons: TTyDesignIcons;
    FInks: array[TTyDesignRowLook] of TColor;
    FInksOf: TTyProductTheme;
    FItems: array of TTyTreeNodeItem;
    FNames: TStringArray;
    FOnCommandKey: TTyDesignKeyEvent;
    FOnDesk: TTyDesignDeskEvent;
    FOnFavorites: TNotifyEvent;
    FOpenPaths: TStringList;
    FRowMap: array of TTyValueRow;
    FSelecting: Boolean;
    FShape: string;
    FShown: TTyDesignRows;
    FShownPage: Integer;
    FTreeMenu: TPopupMenu;
    function DeskRect: TRect;
    function NameOfNode(ANode: PTyTreeNode): string;
    function GetFavorites: string;
    function PageHolds(AIndex: Integer): Boolean;
    procedure SetFavorites(const AValue: string);
    function IndexOfRow(ARow: TTyValueRow): Integer;
    function RowsKeepTheirShape: Boolean;
    function ShapeOf(const AScene: TTyDesignScene): string;
    procedure AddTreeItem(AParent: TTyTreeNodeItem; const AName, AText,
      AClassText: string);
    procedure ActivateRow(ARow: TTyValueRow);
    procedure BuildRow(ARow: TTyValueRow; AIndex: Integer);
    procedure CheckExpansion;
    procedure CloseEditor;
    procedure HandleEditRow(Sender: TObject; ARow: TTyValueRow);
    procedure HandleEditorMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleFilter(Sender: TObject);
    procedure HandleGridChange(Sender: TObject);
    procedure HandleGridDblClick(Sender: TObject);
    procedure HandleGridKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleGridKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleGridMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandlePageChange(Sender: TObject);
    procedure HandlePickList(Sender: TObject; const KeyName: string;
      Values: TStrings);
    procedure HandleRowColors(Sender: TObject; ARow: TTyValueRow;
      AColors: TStrings);
    procedure HandleRowInk(ARow: TTyValueRow; var AName, AValue: TColor);
    procedure HandleRowMenu(Sender: TObject);
    procedure HandleTreeCollapsed(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleTreeDragOver(Sender: TTyCustomTreeView; Src,
      Target: PTyTreeNode; Mode: TTyTreeDropMode; var Allowed: Boolean);
    procedure HandleTreeMoved(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure TakeDrop(Data: PtrInt);
    procedure HandleTreeDblClick(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleTreeKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleTreeMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleTreeSelection(Sender: TObject);
    procedure HandleValueChanging(Sender: TObject; ARow: TTyValueRow;
      var AText: string; var AAllow: Boolean);
    procedure ShowInfo;
    procedure TakeInks;
    procedure ShowRows;
    procedure ShowSelection;
    procedure ShowTree;
    procedure UpdateValues;
    procedure WatchEditor;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(ADesigner: TTyDesigner; AIcons: TTyDesignIcons);
    procedure Unbind;
    procedure ShowParts(AParts: TTyDesignerParts);
    function RowIndexOf(const APath: string): Integer;
    function RowFor(const APath: string): TTyValueRow;
    function TreeNames: TStringArray;
    procedure PickInTree(const AName: string);
    property OnCommandKey: TTyDesignKeyEvent read FOnCommandKey
      write FOnCommandKey;
    property Favorites: string read GetFavorites write SetFavorites;
    property OnFavorites: TNotifyEvent read FOnFavorites write FOnFavorites;
    property OnDesk: TTyDesignDeskEvent read FOnDesk write FOnDesk;
    property TreeMenu: TPopupMenu read FTreeMenu write FTreeMenu;
  end;

resourcestring
  InspectorSeveral = '%d components';
  InspectorMixedValue = '(several values)';
  InspectorNothing = 'Open a form in Design to see its properties.';
  InspectorAddFavorite = 'Add to Favorites';
  InspectorRemoveFavorite = 'Remove from Favorites';

implementation

{$R *.lfm}

uses
  Clipbrd, Forms, LCLType, LCLIntf, tyControls.Edit;

type
  TTyControlAccess = class(TControl);
  TTyValueListAccess = class(TTyValueListEditor);

const
  DummyKey = '...';
  FavoritesPage = 2;
  NoFavorites = '-';
  UsualFavorites = 'Name,Caption,Text,Align,Anchors,Enabled,Visible,Color,' +
    'Font,Hint,ShowHint,Items,Lines,Checked,ReadOnly,PopupMenu,Images,' +
    'ImageIndex,Left,Top,Width,Height,OnClick,OnChange,OnCreate,OnShow,' +
    'OnClose,OnKeyDown,OnTimer';

constructor TTyObjectInspectorFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFavorites := TStringList.Create;
  FFavorites.CaseSensitive := False;
  FFavorites.CommaText := UsualFavorites;
  FCollapsed := TStringList.Create;
  FCollapsed.CaseSensitive := False;
  FOpenPaths := TStringList.Create;
  FOpenPaths.CaseSensitive := False;
  ComponentTree.OnSelectionChanged := @HandleTreeSelection;
  ComponentTree.OnCollapsed := @HandleTreeCollapsed;
  ComponentTree.OnExpanded := @HandleTreeCollapsed;
  ComponentTree.OnNodeDblClick := @HandleTreeDblClick;
  ComponentTree.OnNodeDragOver := @HandleTreeDragOver;
  ComponentTree.OnNodeMoved := @HandleTreeMoved;
  ComponentTree.OnKeyDown := @HandleTreeKeyDown;
  ComponentTree.OnMouseUp := @HandleTreeMouseUp;
  PageTabs.OnChange := @HandlePageChange;
  FilterBox.OnInvokeSearch := @HandleFilter;
  RowGrid.OnValueChanging := @HandleValueChanging;
  RowGrid.OnGetPickList := @HandlePickList;
  RowGrid.OnGetRowColors := @HandleRowColors;
  RowGrid.OnRowInk := @HandleRowInk;
  RowGrid.OnEditRow := @HandleEditRow;
  RowGrid.OnDblClick := @HandleGridDblClick;
  RowGrid.OnMouseUp := @HandleGridMouseUp;
  RowGrid.OnKeyDown := @HandleGridKeyDown;
  RowGrid.OnKeyUp := @HandleGridKeyUp;
  RowGrid.OnChange := @HandleGridChange;
  RowMenu.OnPopup := @HandleRowMenu;
  InfoLabel.Caption := InspectorNothing;
  TakeInks;
end;

destructor TTyObjectInspectorFrame.Destroy;
begin
  Application.RemoveAsyncCalls(Self);
  FFavorites.Free;
  FOpenPaths.Free;
  FCollapsed.Free;
  inherited Destroy;
end;

procedure TTyObjectInspectorFrame.Bind(ADesigner: TTyDesigner;
  AIcons: TTyDesignIcons);
begin
  FDesigner := ADesigner;
  FIcons := AIcons;
  FShownPage := -1;
  ComponentTree.Images := AIcons.SmallImages;
end;

procedure TTyObjectInspectorFrame.Unbind;
begin
  CloseEditor;
  RowGrid.Clear;
  FRowMap := nil;
  FShown := Default(TTyDesignRows);
  FSelecting := True;
  ComponentTree.Items.Clear;
  FSelecting := False;
  ComponentTree.Images := nil;
  FItems := nil;
  FNames := nil;
  FShape := '';
  FOnCommandKey := nil;
  FTreeMenu := nil;
  FDesigner := nil;
  FIcons := nil;
  InfoLabel.Caption := InspectorNothing;
end;

procedure TTyObjectInspectorFrame.HandleTreeKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Assigned(FOnCommandKey) and FOnCommandKey(Key,
    Shift * [ssShift, ssCtrl, ssAlt]) then
    Key := 0;
end;

procedure TTyObjectInspectorFrame.HandleTreeMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Place: TPoint;
begin
  if (Button <> mbRight) or not Assigned(FTreeMenu) or
    not Assigned(FDesigner) then
    Exit;
  Place := ComponentTree.ClientToScreen(Point(X, Y));
  FTreeMenu.PopUp(Place.X, Place.Y);
end;

function TTyObjectInspectorFrame.DeskRect: TRect;
begin
  Result := Rect(0, 0, 0, 0);
  if Assigned(FOnDesk) then
    Result := FOnDesk();
end;

function TTyObjectInspectorFrame.PageHolds(AIndex: Integer): Boolean;
var
  IsEvent: Boolean;
begin
  IsEvent := FDesigner.Rows.Rows[AIndex].Kind = drkEvent;
  case PageTabs.TabIndex of
    0: Exit(not IsEvent);
    1: Exit(IsEvent);
  end;
  while (AIndex > 0) and (FDesigner.Rows.Rows[AIndex].Depth > 0) do
    Dec(AIndex);
  Result := FFavorites.IndexOf(FDesigner.Rows.Rows[AIndex].Name) >= 0;
end;

function TTyObjectInspectorFrame.GetFavorites: string;
begin
  Result := FFavorites.CommaText;
  if Result = '' then
    Result := NoFavorites;
end;

procedure TTyObjectInspectorFrame.SetFavorites(const AValue: string);
begin
  if AValue = '' then
    FFavorites.CommaText := UsualFavorites
  else if AValue = NoFavorites then
    FFavorites.Clear
  else
    FFavorites.CommaText := AValue;
end;

procedure TTyObjectInspectorFrame.FavoriteItemClick(Sender: TObject);
var
  Index, Place: Integer;
begin
  Index := IndexOfRow(RowGrid.SelectedRow);
  if Index < 0 then
    Exit;
  while (Index > 0) and (FDesigner.Rows.Rows[Index].Depth > 0) do
    Dec(Index);
  Place := FFavorites.IndexOf(FDesigner.Rows.Rows[Index].Name);
  if Place >= 0 then
    FFavorites.Delete(Place)
  else
    FFavorites.Add(FDesigner.Rows.Rows[Index].Name);
  if PageTabs.TabIndex = FavoritesPage then
  begin
    FShownPage := -1;
    ShowRows;
  end;
  if Assigned(FOnFavorites) then
    FOnFavorites(Self);
end;

procedure TTyObjectInspectorFrame.ShowParts(AParts: TTyDesignerParts);
begin
  if not Assigned(FDesigner) then
    Exit;
  if (tdpScene in AParts) or (tdpCatalog in AParts) or
    ((FShape = '') and (tdpMessage in AParts)) then
    ShowTree;
  if AParts * [tdpScene, tdpSelection, tdpCatalog] <> [] then
    ShowSelection;
  if tdpRows in AParts then
    ShowRows;
end;

function TTyObjectInspectorFrame.ShapeOf(
  const AScene: TTyDesignScene): string;
var
  Item: TTyDesignSceneItem;
begin
  Result := AScene.RootName + ':' + AScene.RootClass;
  for Item in AScene.Items do
    Result := Result + #10 + Item.ParentName + '/' + Item.Name + ':' +
      Item.ClassName + IntToStr(Item.Z);
end;

procedure TTyObjectInspectorFrame.AddTreeItem(AParent: TTyTreeNodeItem;
  const AName, AText, AClassText: string);
var
  Item: TTyTreeNodeItem;
begin
  Item := ComponentTree.Items.AddChild(AParent, AText);
  Item.ImageIndex := FIcons.IndexOf(AClassText);
  Item.Expanded := FCollapsed.IndexOf(AName) < 0;
  Item.Data := Pointer(PtrUInt(Length(FNames) + 1));
  FItems := Concat(FItems, [Item]);
  FNames := Concat(FNames, [AName]);
end;

procedure TTyObjectInspectorFrame.ShowTree;
var
  Shape: string;

  procedure AddChildren(AParent: TTyTreeNodeItem; const AParentName: string);
  var
    Child: string;
    Item: TTyDesignSceneItem;
  begin
    for Child in DesignSceneChildren(FDesigner.Scene, AParentName) do
    begin
      Item := FDesigner.Scene.Items[DesignSceneIndexOf(FDesigner.Scene,
        Child)];
      AddTreeItem(AParent, Item.Name, Item.Name + ': ' + Item.ClassName,
        Item.ClassName);
      AddChildren(FItems[High(FItems)], Item.Name);
    end;
  end;

begin
  Shape := ShapeOf(FDesigner.Scene);
  if (Shape = FShape) and (Length(FDesigner.Catalog.Items) = 0) then
    Exit;
  if (Shape = FShape) and (Length(FItems) > 0) and
    (FItems[0].ImageIndex >= 0) then
    Exit;
  FShape := Shape;
  FSelecting := True;
  ComponentTree.Items.BeginUpdate;
  try
    ComponentTree.Items.Clear;
    FItems := nil;
    FNames := nil;
    if FDesigner.Scene.RootName <> '' then
    begin
      AddTreeItem(nil, FDesigner.Scene.RootName, FDesigner.Scene.RootName +
        ': ' + FDesigner.Scene.RootClass, FDesigner.Scene.RootClass);
      AddChildren(FItems[0], FDesigner.Scene.RootName);
      AddChildren(FItems[0], '');
    end;
  finally
    ComponentTree.Items.EndUpdate;
    FSelecting := False;
  end;
end;

procedure TTyObjectInspectorFrame.ShowSelection;
var
  First: PTyTreeNode;
  Index: Integer;
begin
  if FSelecting or (Length(FItems) = 0) then
    Exit;
  FSelecting := True;
  try
    First := nil;
    ComponentTree.ClearSelection;
    for Index := 0 to High(FNames) do
      if SameText(FNames[Index], FDesigner.Primary) then
      begin
        First := FItems[Index].Node;
        ComponentTree.NodeSelected[First] := True;
      end;
    for Index := 0 to High(FNames) do
      if FDesigner.IsSelected(FNames[Index]) then
        ComponentTree.InternalSetSelected(FItems[Index].Node, True);
    ComponentTree.Invalidate;
    if Assigned(First) then
      ComponentTree.ScrollIntoView(First);
  finally
    FSelecting := False;
  end;
end;

procedure TTyObjectInspectorFrame.HandleTreeSelection(Sender: TObject);
var
  Index, Place: Integer;
  Swapped: string;
  Names: TStringArray;
  Primary: string;
begin
  if FSelecting or not Assigned(FDesigner) then
    Exit;
  Names := nil;
  Primary := '';
  if Assigned(ComponentTree.FocusedNode) and
    Assigned(ComponentTree.NodeItem[ComponentTree.FocusedNode]) then
  begin
    Place := Integer(PtrUInt(ComponentTree.NodeItem[
      ComponentTree.FocusedNode].Data)) - 1;
    if (Place >= 0) and (Place <= High(FNames)) then
      Primary := FNames[Place];
  end;
  for Index := 0 to High(FItems) do
    if ComponentTree.NodeSelected[FItems[Index].Node] then
      Names := Concat(Names, [FNames[Index]]);
  if Length(Names) = 0 then
    Exit;
  if (Length(Names) > 1) and SameText(Names[0],
    FDesigner.Scene.RootName) then
    Delete(Names, 0, 1);
  Swapped := Names[0];
  for Index := 1 to High(Names) do
    if SameText(Names[Index], Primary) then
    begin
      Names[Index] := Swapped;
      Names[0] := Primary;
    end;
  FSelecting := True;
  try
    FDesigner.Select(Names);
  finally
    FSelecting := False;
  end;
end;

procedure TTyObjectInspectorFrame.HandleTreeCollapsed(
  Sender: TTyCustomTreeView; Node: PTyTreeNode);
var
  Index, Place: Integer;
  Item: TTyTreeNodeItem;
begin
  if FSelecting then
    Exit;
  Item := ComponentTree.NodeItem[Node];
  if not Assigned(Item) then
    Exit;
  Index := Integer(PtrUInt(Item.Data)) - 1;
  if (Index < 0) or (Index > High(FNames)) then
    Exit;
  Place := FCollapsed.IndexOf(FNames[Index]);
  if ComponentTree.Expanded[Node] and (Place >= 0) then
    FCollapsed.Delete(Place)
  else if not ComponentTree.Expanded[Node] and (Place < 0) then
    FCollapsed.Add(FNames[Index]);
end;

function TTyObjectInspectorFrame.NameOfNode(ANode: PTyTreeNode): string;
var
  Place: Integer;
begin
  Result := '';
  if not Assigned(ANode) or not Assigned(ComponentTree.NodeItem[ANode]) then
    Exit;
  Place := Integer(PtrUInt(ComponentTree.NodeItem[ANode].Data)) - 1;
  if (Place >= 0) and (Place <= High(FNames)) then
    Result := FNames[Place];
end;

procedure TTyObjectInspectorFrame.HandleTreeDragOver(
  Sender: TTyCustomTreeView; Src, Target: PTyTreeNode;
  Mode: TTyTreeDropMode; var Allowed: Boolean);
begin
  Allowed := Allowed and Assigned(FDesigner) and not FDropPending and
    (Mode <> dmNone);
  if not Allowed then
    Exit;
  FDragged := [NameOfNode(Src)];
  if FDesigner.IsSelected(FDragged[0]) then
    FDragged := Copy(FDesigner.Selection);
  FDropTarget := NameOfNode(Target);
  case Mode of
    dmAbove: FDrop := ttdBefore;
    dmBelow: FDrop := ttdAfter;
  else
    FDrop := ttdInside;
  end;
  Allowed := FDesigner.CanDrop(FDragged, FDropTarget, FDrop);
end;

procedure TTyObjectInspectorFrame.HandleTreeMoved(
  Sender: TTyCustomTreeView; Node: PTyTreeNode);
begin
  if FDropPending then
    Exit;
  FDropPending := True;
  Application.QueueAsyncCall(@TakeDrop, 0);
end;

procedure TTyObjectInspectorFrame.TakeDrop(Data: PtrInt);
begin
  FDropPending := False;
  FShape := '';
  if not Assigned(FDesigner) then
    Exit;
  if FDesigner.CanDrop(FDragged, FDropTarget, FDrop) then
    FDesigner.Drop(FDragged, FDropTarget, FDrop)
  else
    ShowTree;
end;

procedure TTyObjectInspectorFrame.HandleTreeDblClick(
  Sender: TTyCustomTreeView; Node: PTyTreeNode);
begin
  if Assigned(FDesigner) then
    FDesigner.EditDefault(DeskRect);
end;

procedure TTyObjectInspectorFrame.PickInTree(const AName: string);
var
  Index: Integer;
begin
  for Index := 0 to High(FNames) do
    if SameText(FNames[Index], AName) then
    begin
      FSelecting := True;
      try
        ComponentTree.ClearSelection;
        ComponentTree.NodeSelected[FItems[Index].Node] := True;
      finally
        FSelecting := False;
      end;
      HandleTreeSelection(ComponentTree);
      Exit;
    end;
end;

function TTyObjectInspectorFrame.TreeNames: TStringArray;
begin
  Result := FNames;
end;

procedure TTyObjectInspectorFrame.BuildRow(ARow: TTyValueRow;
  AIndex: Integer);
var
  Row: TTyDesignRow;
begin
  Row := FDesigner.Rows.Rows[AIndex];
  ARow.Data := Pointer(PtrUInt(AIndex + 1));
  ARow.Bold := drfModified in Row.Flags;
  ARow.DisplayValue := '';
  if (drfMixed in Row.Flags) and (Row.Value = '') then
    ARow.DisplayValue := InspectorMixedValue;
  ARow.EditorKind := vekText;
  ARow.EnumValues := '';
  if drfReadOnly in Row.Flags then
    ARow.EditorKind := vekReadOnly;
  case Row.Kind of
    drkBoolean:
      if not (drfReadOnly in Row.Flags) then
        ARow.EditorKind := vekBoolean;
    drkColor:
      if not (drfReadOnly in Row.Flags) then
        ARow.EditorKind := vekColor;
    drkEvent:
      begin
        ARow.EditorKind := vekEnum;
        ARow.TextEditable := True;
      end;
  else
    if drfReadOnly in Row.Flags then
    begin
      if drfDialog in Row.Flags then
        ARow.EditorKind := vekDialog;
    end
    else if Row.List >= 0 then
    begin
      ARow.EditorKind := vekEnum;
      ARow.TextEditable := not (drfListOnly in Row.Flags);
    end
    else if drfDialog in Row.Flags then
    begin
      ARow.EditorKind := vekDialog;
      ARow.TextEditable := True;
    end;
  end;
end;

function TTyObjectInspectorFrame.RowsKeepTheirShape: Boolean;
var
  Index: Integer;
begin
  Result := (Length(FShown.Rows) = Length(FDesigner.Rows.Rows)) and
    (FShownPage = PageTabs.TabIndex) and
    (Length(FRowMap) = Length(FShown.Rows));
  if Result then
    for Index := 0 to High(FShown.Rows) do
      if (FShown.Rows[Index].Name <> FDesigner.Rows.Rows[Index].Name) or
        (FShown.Rows[Index].Depth <> FDesigner.Rows.Rows[Index].Depth) or
        (FShown.Rows[Index].Kind <> FDesigner.Rows.Rows[Index].Kind) or
        ((drfMore in FShown.Rows[Index].Flags) <>
        (drfMore in FDesigner.Rows.Rows[Index].Flags)) then
        Exit(False);
end;

procedure TTyObjectInspectorFrame.UpdateValues;
var
  Index: Integer;
begin
  if FShown.Components <> FDesigner.Rows.Components then
    CloseEditor;
  for Index := 0 to High(FRowMap) do
  begin
    if not Assigned(FRowMap[Index]) then
      Continue;
    if FRowMap[Index] <> RowGrid.EditedRow then
      BuildRow(FRowMap[Index], Index);
    FRowMap[Index].Value := FDesigner.Rows.Rows[Index].Value;
  end;
  FShown := FDesigner.Rows;
  RowGrid.Invalidate;
  ShowInfo;
end;

procedure TTyObjectInspectorFrame.ShowRows;
var
  Current: string;
  Index: Integer;
  Kept: Integer;
  Outer: array of TTyValueRow;
  Row: TTyValueRow;
begin
  if RowsKeepTheirShape then
  begin
    UpdateValues;
    Exit;
  end;
  FShown := FDesigner.Rows;
  FShownPage := PageTabs.TabIndex;
  Current := '';
  if Assigned(RowGrid.SelectedRow) then
    Current := RowGrid.RowPath(RowGrid.SelectedRow);
  Kept := RowGrid.TopIndex;
  CloseEditor;
  RowGrid.BeginUpdate;
  try
    RowGrid.Clear;
    FRowMap := nil;
    SetLength(FRowMap, Length(FDesigner.Rows.Rows));
    Outer := nil;
    for Index := 0 to High(FDesigner.Rows.Rows) do
      with FDesigner.Rows.Rows[Index] do
      begin
        if not PageHolds(Index) then
          Continue;
        if Depth = 0 then
          Row := RowGrid.AddRow(Name, Value)
        else if (Depth <= High(Outer)) or (Depth = Length(Outer)) then
          Row := Outer[Depth - 1].AddChild(Name, Value)
        else
          Continue;
        FRowMap[Index] := Row;
        BuildRow(Row, Index);
        SetLength(Outer, Depth + 1);
        Outer[Depth] := Row;
        if (drfMore in Flags) and not ((Index < High(FDesigner.Rows.Rows)) and
          (FDesigner.Rows.Rows[Index + 1].Depth > Depth)) then
          Row.AddChild(DummyKey, '').EditorKind := vekReadOnly;
        Row.Expanded := FDesigner.Expanded.IndexOf(
          DesignRowPath(FDesigner.Rows, Index)) >= 0;
      end;
    RowGrid.UpdateRows;
  finally
    RowGrid.EndUpdate;
  end;
  if Current <> '' then
    RowGrid.ItemIndex := RowGrid.DisplayIndexOf(RowGrid.FindRow(Current));
  RowGrid.TopIndex := Kept;
  ShowInfo;
end;

function TTyObjectInspectorFrame.IndexOfRow(ARow: TTyValueRow): Integer;
begin
  Result := -1;
  if Assigned(ARow) then
    Result := Integer(PtrUInt(ARow.Data)) - 1;
  if (Result < 0) or (Result > High(FDesigner.Rows.Rows)) then
    Result := -1;
end;

function TTyObjectInspectorFrame.RowIndexOf(const APath: string): Integer;
begin
  for Result := 0 to High(FDesigner.Rows.Rows) do
    if SameText(DesignRowPath(FDesigner.Rows, Result), APath) then
      Exit;
  Result := -1;
end;

function TTyObjectInspectorFrame.RowFor(const APath: string): TTyValueRow;
var
  Index: Integer;
begin
  Result := nil;
  Index := RowIndexOf(APath);
  if (Index >= 0) and (Index <= High(FRowMap)) then
    Result := FRowMap[Index];
end;

procedure TTyObjectInspectorFrame.ShowInfo;
var
  Index: Integer;
  Shown: string;
begin
  if not Assigned(FDesigner) or (FDesigner.Scene.RootName = '') then
  begin
    InfoLabel.Caption := InspectorNothing;
    Exit;
  end;
  Index := IndexOfRow(RowGrid.SelectedRow);
  if Index < 0 then
  begin
    if Length(FDesigner.Selection) > 1 then
      Shown := Format(InspectorSeveral, [Length(FDesigner.Selection)])
    else
      Shown := FDesigner.Primary;
    if FDesigner.Rows.ClassText <> '' then
      Shown := Shown + ': ' + FDesigner.Rows.ClassText;
  end
  else
  begin
    Shown := DesignRowPath(FDesigner.Rows, Index) + ': ' +
      FDesigner.Rows.Rows[Index].TypeText;
    if FDesigner.Rows.Rows[Index].Signature <> '' then
      Shown := Shown + LineEnding + FDesigner.Rows.Rows[Index].Signature;
  end;
  if InfoLabel.Caption <> Shown then
    InfoLabel.Caption := Shown;
end;

procedure TTyObjectInspectorFrame.HandleGridChange(Sender: TObject);
begin
  if Assigned(FDesigner) then
    ShowInfo;
end;

procedure TTyObjectInspectorFrame.HandlePageChange(Sender: TObject);
begin
  if Assigned(FDesigner) then
    ShowRows;
end;

procedure TTyObjectInspectorFrame.HandleFilter(Sender: TObject);
begin
  RowGrid.FilterText := FilterBox.Text;
end;

procedure TTyObjectInspectorFrame.HandleValueChanging(Sender: TObject;
  ARow: TTyValueRow; var AText: string; var AAllow: Boolean);
var
  Index: Integer;
begin
  AAllow := False;
  Index := IndexOfRow(ARow);
  if (Index < 0) or not FDesigner.CanChange then
    Exit;
  if AText = FDesigner.Rows.Rows[Index].Value then
    Exit;
  if FDesigner.Rows.Rows[Index].Kind = drkEvent then
    FDesigner.SetEvent(DesignRowPath(FDesigner.Rows, Index), Trim(AText))
  else
    FDesigner.SetProperty(DesignRowPath(FDesigner.Rows, Index), AText);
end;

procedure TTyObjectInspectorFrame.HandlePickList(Sender: TObject;
  const KeyName: string; Values: TStrings);
var
  Index: Integer;
  Choice: string;
begin
  Index := IndexOfRow(RowGrid.EditedRow);
  if Index < 0 then
    Index := IndexOfRow(RowGrid.SelectedRow);
  if Index < 0 then
    Exit;
  Values.Clear;
  if FDesigner.Rows.Rows[Index].Kind = drkEvent then
    for Choice in FDesigner.FittingHandlers(Index) do
      Values.Add(Choice)
  else if FDesigner.Rows.Rows[Index].List >= 0 then
    for Choice in FDesigner.Rows.Lists[FDesigner.Rows.Rows[Index].List] do
      Values.Add(Choice);
end;

procedure TTyObjectInspectorFrame.HandleRowInk(ARow: TTyValueRow;
  var AName, AValue: TColor);
var
  Index: Integer;
begin
  Index := IndexOfRow(ARow);
  if (Index < 0) or not Assigned(FDesigner) or
    (Index > High(FDesigner.Rows.Rows)) then
    Exit;
  if FInksOf <> ActiveProductTheme then
    TakeInks;
  case DesignRowLook(FDesigner.Rows, Index) of
    drlReference: AName := FInks[drlReference];
    drlPart: AName := FInks[drlPart];
    drlFixed:
      begin
        AName := FInks[drlFixed];
        AValue := FInks[drlFixed];
      end;
  end;
  if drfModified in FDesigner.Rows.Rows[Index].Flags then
    AValue := FChangedInk
  else if drfMixed in FDesigner.Rows.Rows[Index].Flags then
    AValue := FInks[drlFixed];
end;

procedure TTyObjectInspectorFrame.TakeInks;
begin
  FInksOf := ActiveProductTheme;
  FInks[drlReference] := ThemeTokenColor('--inspector-reference');
  FInks[drlPart] := ThemeTokenColor('--inspector-part');
  FInks[drlFixed] := ThemeTokenColor('--inspector-fixed');
  FChangedInk := ThemeTokenColor('--inspector-changed');
end;

procedure TTyObjectInspectorFrame.HandleRowColors(Sender: TObject;
  ARow: TTyValueRow; AColors: TStrings);
var
  Shade: LongInt;
  Index: Integer;
  Choice: string;
begin
  Index := IndexOfRow(ARow);
  if (Index < 0) or (FDesigner.Rows.Rows[Index].List < 0) then
    Exit;
  AColors.Clear;
  for Choice in FDesigner.Rows.Lists[FDesigner.Rows.Rows[Index].List] do
    if IdentToColor(Choice, Shade) then
      AColors.AddObject(Choice, TObject(PtrInt(Shade)));
end;

procedure TTyObjectInspectorFrame.HandleEditRow(Sender: TObject;
  ARow: TTyValueRow);
var
  Index: Integer;
begin
  Index := IndexOfRow(ARow);
  if Index >= 0 then
    FDesigner.EditProperty(DesignRowPath(FDesigner.Rows, Index), DeskRect);
end;

procedure TTyObjectInspectorFrame.ActivateRow(ARow: TTyValueRow);
var
  Index, Next: Integer;
  List: TStringArray;
  Row: TTyDesignRow;
begin
  Index := IndexOfRow(ARow);
  if (Index < 0) or not FDesigner.CanChange then
    Exit;
  Row := FDesigner.Rows.Rows[Index];
  CloseEditor;
  if Row.Kind = drkEvent then
    FDesigner.OpenEvent(DesignRowPath(FDesigner.Rows, Index))
  else if drfDialog in Row.Flags then
    FDesigner.EditProperty(DesignRowPath(FDesigner.Rows, Index), DeskRect)
  else if (Row.Kind = drkBoolean) and not (drfReadOnly in Row.Flags) then
    FDesigner.SetProperty(DesignRowPath(FDesigner.Rows, Index),
      BoolToStr(not SameText(Row.Value, 'True'), 'True', 'False'))
  else if (Row.List >= 0) and not (drfReadOnly in Row.Flags) then
  begin
    List := FDesigner.Rows.Lists[Row.List];
    for Next := 0 to High(List) do
      if SameText(List[Next], Row.Value) then
      begin
        FDesigner.SetProperty(DesignRowPath(FDesigner.Rows, Index),
          List[(Next + 1) mod Length(List)]);
        Exit;
      end;
  end;
end;

procedure TTyObjectInspectorFrame.HandleGridDblClick(Sender: TObject);
begin
  ActivateRow(RowGrid.SelectedRow);
end;

procedure TTyObjectInspectorFrame.WatchEditor;
var
  Index: Integer;
begin
  for Index := 0 to RowGrid.ControlCount - 1 do
    if (RowGrid.Controls[Index] is TTyCustomEdit) and
      RowGrid.Controls[Index].Visible and
      (RowGrid.Controls[Index] <> FEditorSeen) then
    begin
      FEditorSeen := RowGrid.Controls[Index];
      TTyControlAccess(FEditorSeen).OnMouseDown := @HandleEditorMouseDown;
    end;
end;

procedure TTyObjectInspectorFrame.HandleEditorMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  if (Button <> mbLeft) or
    (GetTickCount64 > FEditPressedAt + GetDoubleClickTime) then
    Exit;
  Index := IndexOfRow(RowGrid.EditedRow);
  if (Index >= 0) and (FDesigner.Rows.Rows[Index].Kind = drkEvent) and
    (RowGrid.RowPath(RowGrid.EditedRow) = FEditPressedPath) then
    HandlerItemClick(Sender);
end;

procedure TTyObjectInspectorFrame.CloseEditor;
begin
  TTyValueListAccess(RowGrid).EndEdit(False);
end;

procedure TTyObjectInspectorFrame.CheckExpansion;
var
  Index, Known: Integer;
  Path: string;
begin
  for Index := 0 to High(FRowMap) do
  begin
    if not Assigned(FRowMap[Index]) or not FRowMap[Index].HasChildren then
      Continue;
    Path := DesignRowPath(FDesigner.Rows, Index);
    Known := FDesigner.Expanded.IndexOf(Path);
    if FRowMap[Index].Expanded <> (Known >= 0) then
      FDesigner.SetExpanded(Path, FRowMap[Index].Expanded);
  end;
end;

procedure TTyObjectInspectorFrame.HandleGridMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if not Assigned(FDesigner) then
    Exit;
  WatchEditor;
  if Assigned(RowGrid.EditedRow) then
  begin
    FEditPressedAt := GetTickCount64;
    FEditPressedPath := RowGrid.RowPath(RowGrid.EditedRow);
  end;
  if FilterBox.Text = '' then
    CheckExpansion;
end;

procedure TTyObjectInspectorFrame.HandleGridKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = [ssCtrl]) and Assigned(FDesigner) then
  begin
    Key := 0;
    ActivateRow(RowGrid.SelectedRow);
  end;
end;

procedure TTyObjectInspectorFrame.HandleGridKeyUp(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Assigned(FDesigner) and (FilterBox.Text = '') then
    CheckExpansion;
end;

procedure TTyObjectInspectorFrame.HandleRowMenu(Sender: TObject);
var
  Index: Integer;
  Row: TTyDesignRow;
begin
  Index := -1;
  if Assigned(FDesigner) and FDesigner.CanChange then
    Index := IndexOfRow(RowGrid.SelectedRow);
  Row := Default(TTyDesignRow);
  if Index >= 0 then
    Row := FDesigner.Rows.Rows[Index];
  EditItem.Visible := Row.Kind <> drkEvent;
  EditItem.Enabled := drfDialog in Row.Flags;
  HandlerItem.Visible := (Index >= 0) and (Row.Kind = drkEvent);
  ResetItem.Enabled := (Index >= 0) and ((drfModified in Row.Flags) or
    ((Row.Kind = drkEvent) and (Row.Value <> '')));
  FavoriteItem.Enabled := Index >= 0;
  FavoriteItem.Caption := InspectorAddFavorite;
  if (Index >= 0) and (FFavorites.IndexOf(DesignRowPath(FDesigner.Rows,
    Index).Split(['.'])[0]) >= 0) then
    FavoriteItem.Caption := InspectorRemoveFavorite;
  CopyNameItem.Enabled := Index >= 0;
  CopyValueItem.Enabled := Index >= 0;
  PasteValueItem.Enabled := (Index >= 0) and
    not (drfReadOnly in Row.Flags) and Clipboard.HasFormat(CF_TEXT);
end;

procedure TTyObjectInspectorFrame.EditItemClick(Sender: TObject);
begin
  HandleEditRow(RowGrid, RowGrid.SelectedRow);
end;

procedure TTyObjectInspectorFrame.HandlerItemClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := IndexOfRow(RowGrid.SelectedRow);
  if Assigned(RowGrid.EditedRow) then
    Index := IndexOfRow(RowGrid.EditedRow);
  if Index < 0 then
    Exit;
  CloseEditor;
  FDesigner.OpenEvent(DesignRowPath(FDesigner.Rows, Index));
end;

procedure TTyObjectInspectorFrame.ResetItemClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := IndexOfRow(RowGrid.SelectedRow);
  if Index < 0 then
    Exit;
  CloseEditor;
  if FDesigner.Rows.Rows[Index].Kind = drkEvent then
    FDesigner.SetEvent(DesignRowPath(FDesigner.Rows, Index), '')
  else
    FDesigner.ResetProperty(DesignRowPath(FDesigner.Rows, Index));
end;

procedure TTyObjectInspectorFrame.CopyNameItemClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := IndexOfRow(RowGrid.SelectedRow);
  if Index >= 0 then
    Clipboard.AsText := DesignRowPath(FDesigner.Rows, Index);
end;

procedure TTyObjectInspectorFrame.CopyValueItemClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := IndexOfRow(RowGrid.SelectedRow);
  if Index >= 0 then
    Clipboard.AsText := FDesigner.Rows.Rows[Index].Value;
end;

procedure TTyObjectInspectorFrame.PasteValueItemClick(Sender: TObject);
var
  Allow: Boolean;
  Pasted: string;
begin
  Pasted := Clipboard.AsText;
  Allow := True;
  HandleValueChanging(RowGrid, RowGrid.SelectedRow, Pasted, Allow);
end;

end.
