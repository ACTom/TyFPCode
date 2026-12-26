unit tyfpcode.ui.valuesframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Menus, tyControls.Frame,
  tyControls.Menu, tyControls.TreeView, tyControls.Columns,
  tyControls.TyLabel, tyfpcode.debug.payload, tyfpcode.debug.valuetree;

type
  TTyValueTextEvent = procedure(const AText: string) of object;
  TTyWholeTextEvent = procedure(const AExpression: string;
    ACanChange: Boolean) of object;
  TTyValueChangeEvent = procedure(const AExpression,
    AText: string) of object;
  TTyWatchTextEvent = procedure(AIndex: Integer;
    const AText: string) of object;
  TTyValueTypeEvent = procedure(ASender: TObject;
    ANode: Integer) of object;

  TTyValuesFrame = class(TTyFrame)
    NoteLabel: TTyLabel;
    ValuesTree: TTyTreeView;
    ValuesMenu: TTyPopupMenu;
    ChangeItem: TMenuItem;
    ReadItem: TMenuItem;
    ViewAsItem: TMenuItem;
    WatchLine: TMenuItem;
    AddWatchItem: TMenuItem;
    RemoveWatchItem: TMenuItem;
    CopyLine: TMenuItem;
    ShowTextItem: TMenuItem;
    CopyValueItem: TMenuItem;
    CopyExpressionItem: TMenuItem;
    RefreshLine: TMenuItem;
    RefreshItem: TMenuItem;
  private
    FEditedColumn: Integer;
    FEditedExpression: string;
    FEditedGeneration: Integer;
    FEditedWatch: Integer;
    FIsEmptying: Boolean;
    FIsFilling: Boolean;
    FModel: TTyValueTree;
    FOnAddWatch: TTyValueTextEvent;
    FOnAsk: TNotifyEvent;
    FOnChangeValue: TTyValueChangeEvent;
    FOnColumns: TNotifyEvent;
    FOnEscape: TNotifyEvent;
    FOnOtherType: TTyValueTypeEvent;
    FOnRefresh: TNotifyEvent;
    FOnShowText: TTyWholeTextEvent;
    FOnWatchText: TTyWatchTextEvent;
    FRevision: Integer;
    FShapes: Integer;
    function IdOf(ANode: PTyTreeNode): Integer;
    function IsWatch(ANode: Integer): Boolean;
    function NodeOfId(AId: Integer): PTyTreeNode;
    function TextFits(ANode: PTyTreeNode; AColumn: Integer;
      const AText: string): Boolean;
    function WatchIndex(ANode: Integer): Integer;
    procedure HandleAddWatch(Sender: TObject);
    procedure HandleChange(Sender: TObject);
    procedure HandleCollapsed(Sender: TTyCustomTreeView; Node: PTyTreeNode);
    procedure HandleColumnResized(Sender: TTyCustomTreeView;
      Column: Integer);
    procedure HandleCopyExpression(Sender: TObject);
    procedure HandleCopyValue(Sender: TObject);
    procedure HandleDblClick(Sender: TObject);
    function MayChange(ANode: Integer): Boolean;
    procedure HandleEditing(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      Column: Integer; var Allowed: Boolean);
    procedure HandleEditingEnd(Sender: TTyCustomTreeView;
      Node: PTyTreeNode; Column: Integer; Cancel: Boolean);
    procedure HandleExpanding(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      var Allowed: Boolean);
    procedure HandleGetHint(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      Column: Integer; var HintText: string);
    procedure HandleGetText(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      Column: Integer; TextType: TTyVSTTextType; var CellText: string);
    procedure HandleInitChildren(Sender: TTyCustomTreeView;
      Node: PTyTreeNode; var ChildCount: Cardinal);
    procedure HandleInitNode(Sender: TTyCustomTreeView; ParentNode,
      Node: PTyTreeNode; var InitStates: TTyNodeInitStates);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleMenu(Sender: TObject);
    procedure HandleMenuClosed(Sender: TObject);
    procedure HandleNewText(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      Column: Integer; const NewText: string);
    procedure HandleNodeClick(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandlePaintText(Sender: TTyCustomTreeView;
      const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
      TextType: TTyVSTTextType);
    procedure HandleRead(Sender: TObject);
    procedure HandleRefresh(Sender: TObject);
    procedure HandleRemoveWatch(Sender: TObject);
    procedure HandleShowText(Sender: TObject);
    procedure HandleViewAs(Sender: TObject);
    procedure Ask;
    procedure LookAround;
    procedure OfferTypes(ANode: Integer);
    procedure Rebuild;
    procedure SetWidths(const AWidths: string);
    function GetWidths: string;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(AModel: TTyValueTree);
    procedure Render;
    procedure EditNewWatch;
    procedure FitColumn(AColumn: Integer);
    function CellText(ANode, AColumn: Integer): string;
    function HasFocusInside: Boolean;
    function SelectedId: Integer;
    procedure SelectId(ANode: Integer);
    property Model: TTyValueTree read FModel;
    property Widths: string read GetWidths write SetWidths;
    property OnAddWatch: TTyValueTextEvent read FOnAddWatch
      write FOnAddWatch;
    property OnAsk: TNotifyEvent read FOnAsk write FOnAsk;
    property OnChangeValue: TTyValueChangeEvent read FOnChangeValue
      write FOnChangeValue;
    property OnColumns: TNotifyEvent read FOnColumns write FOnColumns;
    property OnEscape: TNotifyEvent read FOnEscape write FOnEscape;
    property OnOtherType: TTyValueTypeEvent read FOnOtherType
      write FOnOtherType;
    property OnRefresh: TNotifyEvent read FOnRefresh write FOnRefresh;
    property OnShowText: TTyWholeTextEvent read FOnShowText
      write FOnShowText;
    property OnWatchText: TTyWatchTextEvent read FOnWatchText
      write FOnWatchText;
  end;

const
  NameColumn = 0;
  ValueColumn = 1;
  TypeColumn = 2;
  NoNode = -2;

resourcestring
  ValuesProperties = 'Properties';
  ValuesInheritedFormat = 'inherited %s';
  ValuesNewWatch = 'Add a watch...';
  ValuesRealTypeFormat = '%s {%s}';
  ValuesLoading = '...';
  ValuesOtherType = 'Other Type...';
  ValuesDeclaredType = 'Declared Type';

implementation

{$R *.lfm}

uses
  Forms, LCLType, Clipbrd, tyfpcode.ui.theme;

const
  CellPadding = 14;
  LevelRoom = 20;
  MostFitted = 600;

type
  PNodeId = ^Integer;

function IsCut(const AText: string): Boolean;
begin
  Result := Copy(AText, Length(AText) - 2, 3) = '...';
end;

function OneLine(const AText: string): string;
begin
  Result := StringReplace(StringReplace(AText, #13#10, ' ', [rfReplaceAll]),
    #10, ' ', [rfReplaceAll]);
end;

constructor TTyValuesFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FShapes := -1;
  FRevision := -1;
  ValuesTree.OnInitNode := @HandleInitNode;
  ValuesTree.OnInitChildren := @HandleInitChildren;
  ValuesTree.OnGetTextWithType := @HandleGetText;
  ValuesTree.OnPaintText := @HandlePaintText;
  ValuesTree.OnGetHint := @HandleGetHint;
  ValuesTree.OnExpanding := @HandleExpanding;
  ValuesTree.OnCollapsed := @HandleCollapsed;
  ValuesTree.OnEditing := @HandleEditing;
  ValuesTree.OnEditingEnd := @HandleEditingEnd;
  ValuesTree.OnNewText := @HandleNewText;
  ValuesTree.OnNodeClick := @HandleNodeClick;
  ValuesTree.OnKeyDown := @HandleKeyDown;
  ValuesTree.OnDblClick := @HandleDblClick;
  ValuesTree.OnColumnResized := @HandleColumnResized;
  ValuesMenu.OnPopup := @HandleMenu;
  ValuesMenu.OnClose := @HandleMenuClosed;
  ChangeItem.OnClick := @HandleChange;
  ReadItem.OnClick := @HandleRead;
  AddWatchItem.OnClick := @HandleAddWatch;
  RemoveWatchItem.OnClick := @HandleRemoveWatch;
  ShowTextItem.OnClick := @HandleShowText;
  CopyValueItem.OnClick := @HandleCopyValue;
  CopyExpressionItem.OnClick := @HandleCopyExpression;
  RefreshItem.OnClick := @HandleRefresh;
end;

procedure TTyValuesFrame.Bind(AModel: TTyValueTree);
begin
  FModel := AModel;
  FShapes := -1;
  Render;
end;

function TTyValuesFrame.IdOf(ANode: PTyTreeNode): Integer;
begin
  Result := NoNode;
  if Assigned(ANode) and (ANode <> ValuesTree.RootNode) then
    Result := PNodeId(ValuesTree.GetNodeData(ANode))^;
end;

function TTyValuesFrame.NodeOfId(AId: Integer): PTyTreeNode;
begin
  Result := ValuesTree.GetFirstVisibleNoInit;
  while Assigned(Result) do
  begin
    ValuesTree.InitNode(Result);
    if IdOf(Result) = AId then
      Exit;
    Result := ValuesTree.GetNextVisibleNoInit(Result);
  end;
end;

function TTyValuesFrame.HasFocusInside: Boolean;
begin
  Result := Assigned(Screen.ActiveControl) and
    ((Screen.ActiveControl = ValuesTree) or
    ValuesTree.IsParentOf(Screen.ActiveControl));
end;

function TTyValuesFrame.SelectedId: Integer;
begin
  Result := IdOf(ValuesTree.FocusedNode);
end;

procedure TTyValuesFrame.SelectId(ANode: Integer);
var
  Found: PTyTreeNode;
begin
  Found := NodeOfId(ANode);
  if not Assigned(Found) then
    Exit;
  ValuesTree.ClearSelection;
  ValuesTree.FocusedNode := Found;
  ValuesTree.NodeSelected[Found] := True;
end;

function TTyValuesFrame.IsWatch(ANode: Integer): Boolean;
begin
  Result := (ANode >= 0) and Assigned(FOnWatchText) and
    (FModel.Node(ANode).Parent = tyfpcode.debug.valuetree.RootNode);
end;

function TTyValuesFrame.WatchIndex(ANode: Integer): Integer;
begin
  for Result := 0 to High(FModel.Roots) do
    if FModel.Roots[Result] = ANode then
      Exit;
  Result := -1;
end;

procedure TTyValuesFrame.Rebuild;
var
  Chosen, Left_, Top_: Integer;
begin
  FShapes := FModel.Shapes;
  Chosen := SelectedId;
  Left_ := ValuesTree.ScrolledLeft;
  Top_ := ValuesTree.ScrolledTop;
  FIsFilling := True;
  ValuesTree.BeginUpdate;
  try
    ValuesTree.RootNodeCount := 0;
    ValuesTree.RootNodeCount := Length(FModel.Roots);
    if Chosen <> NoNode then
      SelectId(Chosen);
  finally
    ValuesTree.EndUpdate;
    FIsFilling := False;
  end;
  ValuesTree.ScrolledLeft := Left_;
  ValuesTree.ScrolledTop := Top_;
end;

procedure TTyValuesFrame.Render;
begin
  if not Assigned(FModel) then
    Exit;
  if ValuesTree.IsEditing then
  begin
    if (FEditedColumn <> ValueColumn) or FModel.IsStopped and
      (FEditedGeneration = FModel.Generation) then
      Exit;
    ValuesTree.CancelEdit;
  end;
  if FShapes <> FModel.Shapes then
  begin
    Rebuild;
    NoteLabel.Caption := FModel.Note;
    NoteLabel.Visible := (FModel.Note <> '') and
      (Length(FModel.Roots) = 0);
    ValuesTree.Visible := not NoteLabel.Visible;
  end
  else if FRevision <> FModel.Revision then
    ValuesTree.Invalidate;
  FRevision := FModel.Revision;
  LookAround;
end;

procedure TTyValuesFrame.Ask;
begin
  if Assigned(FOnAsk) then
    FOnAsk(Self);
end;

procedure TTyValuesFrame.LookAround;
var
  Count: Integer;
  Node: PTyTreeNode;
  Seen: TTyNodeIds;
begin
  Seen := nil;
  Count := ValuesTree.ClientHeight div ValuesTree.DefaultNodeHeight + 1;
  Node := ValuesTree.TopItem;
  while Assigned(Node) and (Count > 0) do
  begin
    if IdOf(Node) >= 0 then
      Seen := Concat(Seen, [IdOf(Node)]);
    Node := ValuesTree.GetNextVisibleNoInit(Node);
    Dec(Count);
  end;
  FModel.SetSight(Seen);
end;

procedure TTyValuesFrame.HandleInitNode(Sender: TTyCustomTreeView;
  ParentNode, Node: PTyTreeNode; var InitStates: TTyNodeInitStates);
var
  Id: Integer;
  Siblings: TTyNodeIds;
begin
  if Assigned(ParentNode) and (ParentNode <> ValuesTree.RootNode) then
    Siblings := FModel.ChildrenOf(IdOf(ParentNode))
  else
    Siblings := FModel.Roots;
  Id := NoNode;
  if Node^.Index < Cardinal(Length(Siblings)) then
    Id := Siblings[Node^.Index];
  PNodeId(ValuesTree.GetNodeData(Node))^ := Id;
  if (Id < 0) or not FModel.CanOpen(Id) then
    Exit;
  Include(InitStates, ivsHasChildren);
  if FModel.Node(Id).IsOpen then
    Include(InitStates, ivsExpanded);
end;

procedure TTyValuesFrame.HandleInitChildren(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; var ChildCount: Cardinal);
begin
  ChildCount := Length(FModel.ChildrenOf(IdOf(Node)));
  if (ChildCount = 0) and not FModel.Node(IdOf(Node)).IsKnown then
    ChildCount := 1;
end;

function TTyValuesFrame.CellText(ANode, AColumn: Integer): string;
var
  Shown: TTyValueNode;
begin
  Result := '';
  if ANode < 0 then
  begin
    if AColumn = NameColumn then
      Result := ValuesLoading;
    Exit;
  end;
  Shown := FModel.Node(ANode);
  case AColumn of
    NameColumn:
      case Shown.Line.Kind of
        dlkProperties: Result := ValuesProperties;
        dlkInherited: Result := Format(ValuesInheritedFormat,
          [Shown.Line.Name]);
      else
        Result := Shown.Line.Name;
        if Shown.IsNew and not FIsEmptying then
          Result := ValuesNewWatch;
      end;
    ValueColumn:
      begin
        Result := OneLine(Shown.Line.Value);
        if Shown.Line.Kind = dlkProperties then
          Result := IntToStr(Shown.Line.Count);
      end;
    TypeColumn:
      begin
        Result := Shown.Line.TypeName;
        if (Shown.Line.RealType <> '') and
          not SameText(Shown.Line.RealType, Result) then
          Result := Trim(Format(ValuesRealTypeFormat, [Result,
            Shown.Line.RealType]));
      end;
  end;
end;

procedure TTyValuesFrame.HandleGetText(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; TextType: TTyVSTTextType;
  var CellText: string);
begin
  CellText := Self.CellText(IdOf(Node), Column);
end;

procedure TTyValuesFrame.HandlePaintText(Sender: TTyCustomTreeView;
  const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
  TextType: TTyVSTTextType);
var
  Shown: TTyValueNode;
begin
  if IdOf(Node) < 0 then
    Exit;
  Shown := FModel.Node(IdOf(Node));
  if Shown.IsNew or not Shown.IsFresh or Shown.Line.Waits or
    (Column = TypeColumn) or (Shown.Line.Failed and
    (Column = ValueColumn)) then
    TargetCanvas.Font.Color := ThemeTokenColor('--inspector-fixed')
  else if Shown.HasChanged and (Column = ValueColumn) then
    TargetCanvas.Font.Color := ThemeTokenColor('--danger');
end;

function TTyValuesFrame.TextFits(ANode: PTyTreeNode; AColumn: Integer;
  const AText: string): Boolean;
var
  Room: Integer;
begin
  Canvas.Font := ValuesTree.Font;
  Room := MulDiv(ValuesTree.Header.Columns[AColumn].Width,
    Font.PixelsPerInch, 96) - CellPadding;
  if AColumn = NameColumn then
    Room := Room - (ValuesTree.GetNodeLevel(ANode) + 1) * LevelRoom;
  Result := Canvas.TextWidth(AText) <= Room;
end;

procedure TTyValuesFrame.HandleGetHint(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; var HintText: string);
var
  Shown: string;
begin
  HintText := '';
  if (IdOf(Node) < 0) or (Column < 0) then
    Exit;
  Shown := CellText(IdOf(Node), Column);
  if not TextFits(Node, Column, Shown) then
    HintText := Shown;
end;

procedure TTyValuesFrame.FitColumn(AColumn: Integer);
var
  Count, Room, Widest: Integer;
  Node: PTyTreeNode;
begin
  Canvas.Font := ValuesTree.Font;
  Widest := Canvas.TextWidth(ValuesTree.Header.Columns[AColumn].Text);
  Node := ValuesTree.GetFirstVisibleNoInit;
  Count := 0;
  while Assigned(Node) and (Count < MostFitted) do
  begin
    ValuesTree.InitNode(Node);
    Room := Canvas.TextWidth(CellText(IdOf(Node), AColumn));
    if AColumn = NameColumn then
      Room := Room + (ValuesTree.GetNodeLevel(Node) + 1) * LevelRoom;
    if Room > Widest then
      Widest := Room;
    Node := ValuesTree.GetNextVisibleNoInit(Node);
    Inc(Count);
  end;
  ValuesTree.Header.Columns[AColumn].Width := MulDiv(Widest + CellPadding,
    96, Font.PixelsPerInch);
  HandleColumnResized(ValuesTree, AColumn);
end;

function TTyValuesFrame.GetWidths: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to ValuesTree.Header.Columns.Count - 1 do
  begin
    if Index > 0 then
      Result := Result + ',';
    Result := Result + IntToStr(ValuesTree.Header.Columns[Index].Width);
  end;
end;

procedure TTyValuesFrame.SetWidths(const AWidths: string);
var
  Index, Width_: Integer;
  Parts: TStringArray;
begin
  Parts := AWidths.Split([',']);
  if Length(Parts) <> ValuesTree.Header.Columns.Count then
    Exit;
  for Index := 0 to High(Parts) do
    if TryStrToInt(Parts[Index], Width_) and (Width_ > 0) then
      ValuesTree.Header.Columns[Index].Width := Width_;
end;

procedure TTyValuesFrame.HandleColumnResized(Sender: TTyCustomTreeView;
  Column: Integer);
begin
  if Assigned(FOnColumns) then
    FOnColumns(Self);
end;

procedure TTyValuesFrame.HandleDblClick(Sender: TObject);
var
  Column: Integer;
  Part: TTyTreeHitPart;
  Place: TPoint;
begin
  Place := ValuesTree.ScreenToClient(Mouse.CursorPos);
  if ValuesTree.GetHeaderHitAt(Place.X, Place.Y, Part, Column) and
    (Part = hpHeaderDivider) then
    FitColumn(Column);
end;

procedure TTyValuesFrame.HandleExpanding(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; var Allowed: Boolean);
begin
  Allowed := IdOf(Node) >= 0;
  if not Allowed or FIsFilling then
    Exit;
  FModel.Open(IdOf(Node), True);
  Ask;
end;

procedure TTyValuesFrame.HandleCollapsed(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  if (IdOf(Node) >= 0) and not FIsFilling then
    FModel.Open(IdOf(Node), False);
end;

procedure TTyValuesFrame.HandleNodeClick(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  if (IdOf(Node) < 0) or not FModel.Node(IdOf(Node)).Line.Waits then
    Exit;
  FModel.ReadNow(IdOf(Node));
  Ask;
end;

function TTyValuesFrame.MayChange(ANode: Integer): Boolean;
begin
  Result := FModel.IsStopped and FModel.Node(ANode).IsFresh and
    FModel.Node(ANode).Line.CanChange and Assigned(FOnChangeValue);
end;

procedure TTyValuesFrame.HandleEditing(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; var Allowed: Boolean);
var
  Id: Integer;
begin
  Id := IdOf(Node);
  Allowed := Id >= 0;
  if not Allowed then
    Exit;
  Allowed := (Column = NameColumn) and IsWatch(Id) or
    (Column = ValueColumn) and MayChange(Id);
  if Allowed and (Column = ValueColumn) and Assigned(FOnShowText) and
    IsCut(FModel.Node(Id).Line.Value) then
  begin
    Allowed := False;
    FOnShowText(FModel.Node(Id).Line.Expression, True);
  end;
  FIsEmptying := Allowed;
  FEditedColumn := Column;
  FEditedExpression := FModel.Node(Id).Line.Expression;
  FEditedGeneration := FModel.Generation;
  FEditedWatch := WatchIndex(Id);
end;

procedure TTyValuesFrame.HandleEditingEnd(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; Cancel: Boolean);
begin
  FIsEmptying := False;
end;

procedure TTyValuesFrame.HandleNewText(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; const NewText: string);
begin
  if Column = NameColumn then
    FOnWatchText(FEditedWatch, NewText)
  else if (Column = ValueColumn) and FModel.IsStopped and
    (FEditedGeneration = FModel.Generation) then
    FOnChangeValue(FEditedExpression, NewText);
end;

procedure TTyValuesFrame.EditNewWatch;
begin
  if not Assigned(FModel) or (Length(FModel.Roots) = 0) then
    Exit;
  Render;
  SelectId(FModel.Roots[High(FModel.Roots)]);
  if ValuesTree.CanSetFocus then
    ValuesTree.SetFocus;
  ValuesTree.ScrollIntoView(ValuesTree.FocusedNode);
  ValuesTree.EditNode(ValuesTree.FocusedNode, NameColumn);
end;

procedure TTyValuesFrame.HandleKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if ValuesTree.IsEditing or (Shift <> []) then
    Exit;
  if (Key = VK_ESCAPE) and Assigned(FOnEscape) then
  begin
    Key := 0;
    FOnEscape(Self);
    Exit;
  end;
  if SelectedId < 0 then
    Exit;
  if Key = VK_F2 then
  begin
    Key := 0;
    if not MayChange(SelectedId) and IsWatch(SelectedId) then
      ValuesTree.EditNode(ValuesTree.FocusedNode, NameColumn)
    else
      HandleChange(Self);
  end
  else if (Key = VK_DELETE) and IsWatch(SelectedId) and
    not FModel.Node(SelectedId).IsNew then
  begin
    Key := 0;
    HandleRemoveWatch(Self);
  end
  else if (Key = VK_RETURN) and FModel.Node(SelectedId).Line.Waits then
  begin
    Key := 0;
    FModel.ReadNow(SelectedId);
    Ask;
  end;
end;

procedure TTyValuesFrame.OfferTypes(ANode: Integer);
var
  Line: TTyDebugVariable;

  procedure Offer(const ACaption, AType: string);
  var
    Item: TMenuItem;
  begin
    Item := TMenuItem.Create(ViewAsItem);
    Item.Caption := ACaption;
    Item.Hint := AType;
    Item.Checked := (AType <> '') and
      SameText(AType, FModel.Node(ANode).ViewedAs);
    Item.OnClick := @HandleViewAs;
    ViewAsItem.Add(Item);
  end;

var
  Ancestor: string;
begin
  ViewAsItem.Clear;
  if ANode < 0 then
    Exit;
  Line := FModel.Node(ANode).Line;
  if (Line.RealType <> '') and (FModel.Node(ANode).ViewedAs = '') then
    Offer(Line.RealType, Line.RealType);
  for Ancestor in Line.Ancestors do
    Offer(Ancestor, Ancestor);
  if ViewAsItem.Count > 0 then
    Offer('-', '');
  if FModel.Node(ANode).ViewedAs <> '' then
    Offer(ValuesDeclaredType, '');
  if Assigned(FOnOtherType) then
    Offer(ValuesOtherType, '?');
end;

procedure TTyValuesFrame.HandleViewAs(Sender: TObject);
var
  Chosen: TMenuItem;
begin
  Chosen := Sender as TMenuItem;
  if (SelectedId < 0) or (Chosen.Caption = '-') then
    Exit;
  if Chosen.Hint = '?' then
    FOnOtherType(Self, SelectedId)
  else
  begin
    FModel.ViewAs(SelectedId, Chosen.Hint);
    Ask;
  end;
end;

procedure TTyValuesFrame.HandleMenu(Sender: TObject);
var
  Id: Integer;
  IsValue: Boolean;
  Line: TTyDebugVariable;
  Pressed: PTyTreeNode;
begin
  Pressed := ValuesTree.GetNodeAt(1,
    ValuesTree.ScreenToClient(ValuesMenu.PopupPoint).Y);
  if IdOf(Pressed) >= 0 then
    SelectId(IdOf(Pressed));
  Id := SelectedId;
  Line := Default(TTyDebugVariable);
  IsValue := (Id >= 0) and not FModel.Node(Id).IsNew;
  if IsValue then
    Line := FModel.Node(Id).Line;
  IsValue := IsValue and (Line.Kind in [dlkValue, dlkProperty]);
  ChangeItem.Enabled := IsValue and Line.CanChange and FModel.IsStopped and
    Assigned(FOnChangeValue);
  ReadItem.Visible := Line.Waits;
  ViewAsItem.Enabled := IsValue and FModel.IsStopped and
    (Line.Expression <> '') and (Line.Kind = dlkValue);
  if ViewAsItem.Enabled then
    OfferTypes(Id)
  else
    OfferTypes(NoNode);
  AddWatchItem.Enabled := IsValue and (Line.Expression <> '') and
    Assigned(FOnAddWatch) and not IsWatch(Id);
  RemoveWatchItem.Visible := Assigned(FOnWatchText);
  RemoveWatchItem.Enabled := IsWatch(Id) and not FModel.Node(Id).IsNew;
  ShowTextItem.Enabled := IsValue and (Line.Expression <> '') and
    ((Pos('''', Line.Value) = 1) or IsCut(Line.Value)) and
    Assigned(FOnShowText);
  CopyValueItem.Enabled := IsValue and (Line.Value <> '');
  CopyExpressionItem.Enabled := IsValue and (Line.Expression <> '');
  RefreshItem.Enabled := FModel.IsStopped and Assigned(FOnRefresh);
end;

procedure TTyValuesFrame.HandleMenuClosed(Sender: TObject);
begin
  ChangeItem.Enabled := True;
  CopyValueItem.Enabled := True;
end;

procedure TTyValuesFrame.HandleChange(Sender: TObject);
begin
  if SelectedId < 0 then
    Exit;
  ValuesTree.ScrollIntoView(ValuesTree.FocusedNode);
  ValuesTree.EditNode(ValuesTree.FocusedNode, ValueColumn);
end;

procedure TTyValuesFrame.HandleRead(Sender: TObject);
begin
  if SelectedId < 0 then
    Exit;
  FModel.ReadNow(SelectedId);
  Ask;
end;

procedure TTyValuesFrame.HandleAddWatch(Sender: TObject);
begin
  if SelectedId >= 0 then
    FOnAddWatch(FModel.Node(SelectedId).Line.Expression);
end;

procedure TTyValuesFrame.HandleRemoveWatch(Sender: TObject);
begin
  if IsWatch(SelectedId) then
    FOnWatchText(WatchIndex(SelectedId), '');
end;

procedure TTyValuesFrame.HandleShowText(Sender: TObject);
var
  Line: TTyDebugVariable;
begin
  if SelectedId < 0 then
    Exit;
  Line := FModel.Node(SelectedId).Line;
  FOnShowText(Line.Expression, Line.CanChange and FModel.IsStopped and
    Assigned(FOnChangeValue));
end;

procedure TTyValuesFrame.HandleCopyValue(Sender: TObject);
begin
  if SelectedId >= 0 then
    Clipboard.AsText := FModel.Node(SelectedId).Line.Value;
end;

procedure TTyValuesFrame.HandleCopyExpression(Sender: TObject);
begin
  if SelectedId >= 0 then
    Clipboard.AsText := FModel.Node(SelectedId).Line.Expression;
end;

procedure TTyValuesFrame.HandleRefresh(Sender: TObject);
begin
  if Assigned(FOnRefresh) then
    FOnRefresh(Self);
end;

end.
