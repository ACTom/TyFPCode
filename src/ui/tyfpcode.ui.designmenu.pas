unit tyfpcode.ui.designmenu;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Menus, tyfpcode.design.layout, tyfpcode.app.designer,
  tyfpcode.ui.designcanvas;

type
  TTyDesignMenuCommand = (tdmUndo, tdmRedo, tdmCut, tdmCopy, tdmPaste,
    tdmDelete, tdmSelectAll, tdmTabOrder, tdmToFront, tdmToBack, tdmForward,
    tdmBackward, tdmShowGrid, tdmSnapToGrid, tdmSnapToGuides, tdmViewText,
    tdmAnchors, tdmChangeClass, tdmShowIcons);

  TTyDesignMenu = class
  private
    FCanvas: TTyDesignCanvasFrame;
    FDesigner: TTyDesigner;
    FMenus: TFPList;
    FAnchorsShown: Boolean;
    FOnAnchors: TNotifyEvent;
    FOnChangeClass: TNotifyEvent;
    FOnViewText: TNotifyEvent;
    procedure Add(AParent: TMenuItem; ACommand: TTyDesignMenuCommand;
      const ACaption: string; AEnabled: Boolean; AShortCut: TShortCut = 0);
    procedure AddLayout(AParent: TMenuItem; ACommand: TTyLayoutCommand;
      ALeast: Integer);
    procedure AddLine(AParent: TMenuItem);
    procedure FillParents(AParent: TMenuItem);
    procedure HandleCommand(Sender: TObject);
    procedure HandleLayout(Sender: TObject);
    procedure HandleParent(Sender: TObject);
    procedure HandlePopup(Sender: TObject);
    procedure HandleScale(Sender: TObject);
    procedure HandleVerb(Sender: TObject);
  public
    constructor Create(ADesigner: TTyDesigner; ACanvas: TTyDesignCanvasFrame);
    destructor Destroy; override;
    procedure Attach(AMenu: TPopupMenu);
    procedure Fill(ARoot: TMenuItem);
    procedure Run(ACommand: TTyDesignMenuCommand);
    property AnchorsShown: Boolean read FAnchorsShown write FAnchorsShown;
    property OnAnchors: TNotifyEvent read FOnAnchors write FOnAnchors;
    property OnChangeClass: TNotifyEvent read FOnChangeClass
      write FOnChangeClass;
    property OnViewText: TNotifyEvent read FOnViewText write FOnViewText;
  end;

function ClipboardHoldsComponents: Boolean;

resourcestring
  DesignMenuUndo = 'Undo';
  DesignMenuRedo = 'Redo';
  DesignMenuCut = 'Cut';
  DesignMenuCopy = 'Copy';
  DesignMenuPaste = 'Paste';
  DesignMenuDelete = 'Delete';
  DesignMenuSelectAll = 'Select All';
  DesignMenuAlign = 'Align';
  DesignMenuSize = 'Size';
  DesignMenuScale = 'Scale to %d%%';
  DesignMenuOrder = 'Z-order';
  DesignMenuToFront = 'Bring to Front';
  DesignMenuToBack = 'Send to Back';
  DesignMenuForward = 'Forward One';
  DesignMenuBackward = 'Back One';
  DesignMenuTabOrder = 'Tab Order (click the controls in order)';
  DesignMenuParent = 'Change Parent';
  DesignMenuShowGrid = 'Show Grid';
  DesignMenuSnapToGrid = 'Snap to Grid';
  DesignMenuSnapToGuides = 'Snap to Guide Lines';
  DesignMenuOptions = 'Grid and Guide Lines';
  DesignMenuViewText = 'View as Text';
  DesignMenuAnchors = 'Anchor Editor';
  DesignMenuChangeClass = 'Change Class...';
  DesignMenuShowIcons = 'Show Non-Visual Components';

implementation

uses
  Clipbrd, LCLType, tyfpcode.design.scene, tyfpcode.design.details;

const
  ParentsOffered = 40;
  Scales: array[0..5] of Integer = (50, 75, 90, 110, 125, 150);

function ClipboardHoldsComponents: Boolean;
var
  Text: string;
begin
  Result := False;
  if not Clipboard.HasFormat(CF_TEXT) then
    Exit;
  Text := TrimLeft(Clipboard.AsText);
  Result := (Copy(Text, 1, 7) = 'object ') or (Copy(Text, 1, 7) = 'inline ');
end;

constructor TTyDesignMenu.Create(ADesigner: TTyDesigner;
  ACanvas: TTyDesignCanvasFrame);
begin
  inherited Create;
  FDesigner := ADesigner;
  FCanvas := ACanvas;
  FMenus := TFPList.Create;
end;

destructor TTyDesignMenu.Destroy;
begin
  FMenus.Free;
  inherited Destroy;
end;

procedure TTyDesignMenu.Attach(AMenu: TPopupMenu);
begin
  FMenus.Add(AMenu);
  AMenu.OnPopup := @HandlePopup;
end;

procedure TTyDesignMenu.HandlePopup(Sender: TObject);
begin
  Fill(TPopupMenu(Sender).Items);
end;

procedure TTyDesignMenu.AddLine(AParent: TMenuItem);
var
  Item: TMenuItem;
begin
  if (AParent.Count = 0) or
    (AParent.Items[AParent.Count - 1].Caption = '-') then
    Exit;
  Item := TMenuItem.Create(AParent);
  Item.Caption := '-';
  AParent.Add(Item);
end;

procedure TTyDesignMenu.Add(AParent: TMenuItem;
  ACommand: TTyDesignMenuCommand; const ACaption: string; AEnabled: Boolean;
  AShortCut: TShortCut);
var
  Item: TMenuItem;
begin
  Item := TMenuItem.Create(AParent);
  Item.Caption := ACaption;
  Item.Enabled := AEnabled;
  Item.ShortCut := AShortCut;
  Item.Tag := Ord(ACommand);
  Item.OnClick := @HandleCommand;
  case ACommand of
    tdmShowGrid: Item.Checked := FCanvas.Options.ShowGrid;
    tdmSnapToGrid: Item.Checked := FCanvas.Options.SnapToGrid;
    tdmSnapToGuides: Item.Checked := FCanvas.Options.SnapToGuides;
    tdmTabOrder: Item.Checked := FCanvas.Ordering;
    tdmAnchors: Item.Checked := FAnchorsShown;
    tdmShowIcons: Item.Checked := FCanvas.Options.ShowIcons;
  end;
  AParent.Add(Item);
end;

procedure TTyDesignMenu.AddLayout(AParent: TMenuItem;
  ACommand: TTyLayoutCommand; ALeast: Integer);
var
  Item: TMenuItem;
begin
  Item := TMenuItem.Create(AParent);
  Item.Caption := LayoutCommandText(ACommand);
  Item.Tag := Ord(ACommand);
  Item.Enabled := FDesigner.CanChange and
    (Length(FDesigner.SelectionItems) >= ALeast);
  Item.OnClick := @HandleLayout;
  AParent.Add(Item);
end;

procedure TTyDesignMenu.FillParents(AParent: TMenuItem);
var
  Index: Integer;

  procedure Offer(const AName, AClassText: string);
  var
    Item: TMenuItem;
  begin
    if AParent.Count >= ParentsOffered then
      Exit;
    Item := TMenuItem.Create(AParent);
    Item.Caption := AName + ': ' + AClassText;
    Item.Hint := AName;
    Item.OnClick := @HandleParent;
    AParent.Add(Item);
  end;

  function InsideSelection(const AName: string): Boolean;
  var
    Chosen: string;
  begin
    for Chosen in FDesigner.Selection do
      if DesignSceneInside(FDesigner.Scene, AName, Chosen) then
        Exit(True);
    Result := False;
  end;

begin
  Offer(FDesigner.Scene.RootName, FDesigner.Scene.RootClass);
  for Index := 0 to High(FDesigner.Scene.Items) do
    with FDesigner.Scene.Items[Index] do
      if Container and not Inline_ and (Pos('.', Name) = 0) and
        not InsideSelection(Name) then
        Offer(Name, ClassName);
end;

procedure TTyDesignMenu.Fill(ARoot: TMenuItem);
var
  Change, Chosen: Boolean;
  Index: Integer;
  Item, Outer, Sub: TMenuItem;
  RootChosen: Boolean;

  function Submenu(const ACaption: string; AEnabled: Boolean): TMenuItem;
  begin
    Result := TMenuItem.Create(ARoot);
    Result.Caption := ACaption;
    Result.Enabled := AEnabled;
    ARoot.Add(Result);
  end;

begin
  ARoot.Clear;
  if FDesigner.State <> tdsReady then
    Exit;
  Change := FDesigner.CanChange;
  RootChosen := SameText(FDesigner.Primary, FDesigner.Scene.RootName);
  Chosen := (Length(FDesigner.Selection) > 0) and not RootChosen;
  Outer := ARoot;
  for Index := 0 to High(FDesigner.Verbs) do
  begin
    Sub := ARoot;
    if FDesigner.Verbs[Index].Depth > 0 then
      Sub := Outer;
    if FDesigner.Verbs[Index].Caption = '-' then
    begin
      AddLine(Sub);
      Continue;
    end;
    Item := TMenuItem.Create(ARoot);
    Item.Caption := FDesigner.Verbs[Index].Caption;
    Item.Enabled := Change and FDesigner.Verbs[Index].Enabled;
    Item.Checked := FDesigner.Verbs[Index].Checked;
    Item.Tag := Index;
    Item.OnClick := @HandleVerb;
    Sub.Add(Item);
    if Sub = ARoot then
      Outer := Item;
  end;
  AddLine(ARoot);
  Add(ARoot, tdmUndo, DesignMenuUndo, FDesigner.CanUndo,
    ShortCut(VK_Z, [ssCtrl]));
  Add(ARoot, tdmRedo, DesignMenuRedo, FDesigner.CanRedo,
    ShortCut(VK_Z, [ssCtrl, ssShift]));
  AddLine(ARoot);
  Add(ARoot, tdmCut, DesignMenuCut, Change and Chosen,
    ShortCut(VK_X, [ssCtrl]));
  Add(ARoot, tdmCopy, DesignMenuCopy, Chosen, ShortCut(VK_C, [ssCtrl]));
  Add(ARoot, tdmPaste, DesignMenuPaste, Change and ClipboardHoldsComponents,
    ShortCut(VK_V, [ssCtrl]));
  Add(ARoot, tdmDelete, DesignMenuDelete, Change and Chosen,
    ShortCut(VK_DELETE, []));
  Add(ARoot, tdmSelectAll, DesignMenuSelectAll,
    Length(FDesigner.Scene.Items) > 0, ShortCut(VK_A, [ssCtrl]));
  AddLine(ARoot);
  Sub := Submenu(DesignMenuAlign, Change and Chosen);
  AddLayout(Sub, tlcLefts, 2);
  AddLayout(Sub, tlcCenters, 2);
  AddLayout(Sub, tlcRights, 2);
  AddLine(Sub);
  AddLayout(Sub, tlcTops, 2);
  AddLayout(Sub, tlcMiddles, 2);
  AddLayout(Sub, tlcBottoms, 2);
  AddLine(Sub);
  AddLayout(Sub, tlcSpaceAcross, 3);
  AddLayout(Sub, tlcSpaceDown, 3);
  AddLine(Sub);
  AddLayout(Sub, tlcCenterAcross, 1);
  AddLayout(Sub, tlcCenterDown, 1);
  AddLine(Sub);
  AddLayout(Sub, tlcToGrid, 1);
  AddLayout(Sub, tlcMirrorAcross, 2);
  AddLayout(Sub, tlcMirrorDown, 2);
  Sub := Submenu(DesignMenuSize, Change and Chosen);
  AddLayout(Sub, tlcSameWidth, 2);
  AddLayout(Sub, tlcSameHeight, 2);
  AddLayout(Sub, tlcSameSize, 2);
  AddLine(Sub);
  AddLayout(Sub, tlcSizeToGrid, 1);
  AddLine(Sub);
  for Index := 0 to High(Scales) do
  begin
    Item := TMenuItem.Create(Sub);
    Item.Caption := Format(DesignMenuScale, [Scales[Index]]);
    Item.Tag := Scales[Index];
    Item.OnClick := @HandleScale;
    Sub.Add(Item);
  end;
  Sub := Submenu(DesignMenuOrder, Change and Chosen);
  Add(Sub, tdmToFront, DesignMenuToFront, True, ShortCut(VK_HOME, [ssCtrl]));
  Add(Sub, tdmToBack, DesignMenuToBack, True, ShortCut(VK_END, [ssCtrl]));
  Add(Sub, tdmForward, DesignMenuForward, True,
    ShortCut(VK_PRIOR, [ssCtrl]));
  Add(Sub, tdmBackward, DesignMenuBackward, True,
    ShortCut(VK_NEXT, [ssCtrl]));
  Sub := Submenu(DesignMenuParent, Change and Chosen);
  if Sub.Enabled then
    FillParents(Sub);
  Add(ARoot, tdmChangeClass, DesignMenuChangeClass, Change and
    (Length(FDesigner.ClassesToChangeTo) > 0));
  Add(ARoot, tdmAnchors, DesignMenuAnchors, True);
  Add(ARoot, tdmTabOrder, DesignMenuTabOrder, Change);
  AddLine(ARoot);
  Sub := Submenu(DesignMenuOptions, True);
  Add(Sub, tdmShowGrid, DesignMenuShowGrid, True);
  Add(Sub, tdmSnapToGrid, DesignMenuSnapToGrid, True);
  Add(Sub, tdmSnapToGuides, DesignMenuSnapToGuides, True);
  Add(ARoot, tdmShowIcons, DesignMenuShowIcons, True);
  if Assigned(FOnViewText) then
    Add(ARoot, tdmViewText, DesignMenuViewText, True);
end;

procedure TTyDesignMenu.HandleCommand(Sender: TObject);
begin
  Run(TTyDesignMenuCommand(TMenuItem(Sender).Tag));
end;

procedure TTyDesignMenu.Run(ACommand: TTyDesignMenuCommand);
var
  Options: TTyDesignOptions;
begin
  Options := FCanvas.Options;
  case ACommand of
    tdmUndo: FDesigner.Undo;
    tdmRedo: FDesigner.Redo;
    tdmCut: FDesigner.CopySelection(True);
    tdmCopy: FDesigner.CopySelection(False);
    tdmPaste:
      if ClipboardHoldsComponents then
        FDesigner.Paste(Clipboard.AsText);
    tdmDelete: FDesigner.Delete_;
    tdmSelectAll: FDesigner.SelectAll;
    tdmTabOrder:
      if FCanvas.Ordering then
        FCanvas.StopOrdering
      else
        FCanvas.StartOrdering;
    tdmToFront: FDesigner.Reorder('front');
    tdmToBack: FDesigner.Reorder('back');
    tdmForward: FDesigner.Reorder('forward');
    tdmBackward: FDesigner.Reorder('backward');
    tdmShowGrid:
      begin
        Options.ShowGrid := not Options.ShowGrid;
        FCanvas.Options := Options;
      end;
    tdmSnapToGrid:
      begin
        Options.SnapToGrid := not Options.SnapToGrid;
        FCanvas.Options := Options;
      end;
    tdmSnapToGuides:
      begin
        Options.SnapToGuides := not Options.SnapToGuides;
        FCanvas.Options := Options;
      end;
    tdmShowIcons:
      begin
        Options.ShowIcons := not Options.ShowIcons;
        FCanvas.Options := Options;
      end;
    tdmAnchors:
      if Assigned(FOnAnchors) then
        FOnAnchors(Self);
    tdmChangeClass:
      if Assigned(FOnChangeClass) then
        FOnChangeClass(Self);
    tdmViewText:
      if Assigned(FOnViewText) then
        FOnViewText(Self);
  end;
end;

procedure TTyDesignMenu.HandleLayout(Sender: TObject);
begin
  FDesigner.Arrange(TTyLayoutCommand(TMenuItem(Sender).Tag),
    FCanvas.Options.GridSize);
end;

procedure TTyDesignMenu.HandleScale(Sender: TObject);
begin
  FDesigner.ScaleSelection(TMenuItem(Sender).Tag);
end;

procedure TTyDesignMenu.HandleParent(Sender: TObject);
var
  Index: Integer;
  Places: TTyDesignPlaces;
begin
  Places := FDesigner.SelectionItems;
  for Index := 0 to High(Places) do
  begin
    Places[Index].Left := FCanvas.Options.GridSize * (Index + 1);
    Places[Index].Top := FCanvas.Options.GridSize * (Index + 1);
  end;
  FDesigner.MoveToParent(TMenuItem(Sender).Hint, Places);
end;

procedure TTyDesignMenu.HandleVerb(Sender: TObject);
begin
  if TMenuItem(Sender).Count = 0 then
    FCanvas.RunVerb(FDesigner.Verbs[TMenuItem(Sender).Tag].Action);
end;

end.
