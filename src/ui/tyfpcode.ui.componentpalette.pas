unit tyfpcode.ui.componentpalette;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Types, tyControls.Frame, tyControls.Panel,
  tyControls.SearchBox, tyControls.GlyphButtons, tyControls.ListGroupPanel,
  tyControls.Empty, tyfpcode.design.details, tyfpcode.app.designer,
  tyfpcode.ui.designicons, tyfpcode.ui.designcanvas;

type
  TTyComponentPaletteFrame = class(TTyFrame)
    SearchBar: TTyPanel;
    IconsButton: TTySpeedButton;
    PackagesButton: TTySpeedButton;
    SearchBox: TTySearchBox;
    Palette: TTyListGroupPanel;
    NothingFound: TTyEmpty;
    procedure IconsButtonClick(Sender: TObject);
    procedure PackagesButtonClick(Sender: TObject);
  private
    FCanvas: TTyDesignCanvasFrame;
    FClosedPages: TStringList;
    FDesigner: TTyDesigner;
    FDragging: Boolean;
    FOnPackages: TNotifyEvent;
    FIcons: TTyDesignIcons;
    FPressed: string;
    FPressedAt: TPoint;
    FRecent: TStringList;
    FRecentStale: Boolean;
    FShown: array of TStringArray;
    FShowing: Boolean;
    function ClassAt(AGroup, AItem: Integer): string;
    function HintFor(const AClassText: string): string;
    procedure AddPage(const ACaption: string; const AClasses: TStringArray;
      AOpen: Boolean);
    procedure HandleArmedChange(Sender: TObject);
    procedure HandleDblClick(Sender: TObject; AGroupIndex,
      AItemIndex: Integer);
    procedure HandleGroupToggle(Sender: TObject; AGroupIndex: Integer);
    procedure HandleItemClick(Sender: TObject; AGroupIndex,
      AItemIndex: Integer);
    procedure HandleMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure HandleMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleSearch(Sender: TObject);
    procedure ShowRecent;
    procedure NoteUsed(const AClassText: string);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(ADesigner: TTyDesigner; AIcons: TTyDesignIcons;
      ACanvas: TTyDesignCanvasFrame);
    procedure Unbind;
    procedure ShowParts(AParts: TTyDesignerParts);
    procedure ShowPages;
    function ShownClasses: TStringArray;
    function PlaceOf(const AClassText: string; out AGroup,
      AItem: Integer): Boolean;
    property Recent: TStringList read FRecent;
    property OnPackages: TNotifyEvent read FOnPackages write FOnPackages;
  end;

resourcestring
  PaletteRecentPage = 'Recent';
  PaletteFramesPage = 'Frames of the project';
  PaletteItemHint = '%s' + LineEnding + 'unit %s, package %s';
  PaletteFrameHint = '%s' + LineEnding + 'a frame of the project, in %s';

implementation

{$R *.lfm}

uses
  tyfpcode.app.projectunits, LCLIntf, tyControls.Icons.Lucide;

const
  FirstPages: array[0..8] of string = ('Standard', 'Additional',
    'Common Controls', 'Dialogs', 'Data Controls', 'Data Access', 'System',
    'SQLdb', 'Misc');
  RecentKept = 8;
  IconTile = 32;
  FrameClassText = 'TFrame';
  DragThreshold = 5;

constructor TTyComponentPaletteFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  IconsButton.IconFont := TyLucideFont;
  PackagesButton.IconFont := TyLucideFont;
  FClosedPages := TStringList.Create;
  FClosedPages.Add('+' + FirstPages[0]);
  FRecent := TStringList.Create;
  Palette.OnItemClick := @HandleItemClick;
  Palette.OnItemDblClick := @HandleDblClick;
  Palette.OnGroupToggle := @HandleGroupToggle;
  Palette.OnMouseDown := @HandleMouseDown;
  Palette.OnMouseMove := @HandleMouseMove;
  Palette.OnMouseUp := @HandleMouseUp;
  SearchBox.OnInvokeSearch := @HandleSearch;
end;

destructor TTyComponentPaletteFrame.Destroy;
begin
  FRecent.Free;
  FClosedPages.Free;
  inherited Destroy;
end;

procedure TTyComponentPaletteFrame.Bind(ADesigner: TTyDesigner;
  AIcons: TTyDesignIcons; ACanvas: TTyDesignCanvasFrame);
begin
  FDesigner := ADesigner;
  FIcons := AIcons;
  FCanvas := ACanvas;
  FCanvas.OnArmedChange := @HandleArmedChange;
  Palette.Images := AIcons.Images;
end;

procedure TTyComponentPaletteFrame.Unbind;
begin
  if Assigned(FCanvas) then
    FCanvas.OnArmedChange := nil;
  FShowing := True;
  Palette.Clear;
  FShowing := False;
  Palette.Images := nil;
  FShown := nil;
  FCanvas := nil;
  FDesigner := nil;
  FIcons := nil;
end;

procedure TTyComponentPaletteFrame.ShowParts(AParts: TTyDesignerParts);
begin
  if tdpCatalog in AParts then
    ShowPages
  else if FRecentStale and (tdpScene in AParts) then
    ShowRecent;
end;

procedure TTyComponentPaletteFrame.ShowRecent;
var
  Item: Integer;
begin
  FRecentStale := False;
  if Palette.GroupCount = 0 then
    Exit;
  FShowing := True;
  Palette.BeginUpdate;
  try
    Palette.Groups[0].Items.Clear;
    for Item := 0 to FRecent.Count - 1 do
    begin
      Palette.AddItem(0, FRecent[Item], FIcons.IndexOf(FRecent[Item]));
      Palette.Groups[0].Items[Item].Hint := HintFor(FRecent[Item]);
    end;
    Palette.Groups[0].Visible := (SearchBox.Text = '') and
      (FRecent.Count > 0);
    FShown[0] := FRecent.ToStringArray;
  finally
    Palette.EndUpdate;
    FShowing := False;
  end;
end;

function TTyComponentPaletteFrame.ClassAt(AGroup, AItem: Integer): string;
begin
  Result := '';
  if (AGroup >= 0) and (AGroup <= High(FShown)) and (AItem >= 0) and
    (AItem <= High(FShown[AGroup])) then
    Result := FShown[AGroup][AItem];
end;

function TTyComponentPaletteFrame.HintFor(const AClassText: string): string;
var
  Component: TTyDesignComponent;
  Frame: TTyProjectForm;
begin
  for Frame in FDesigner.Frames do
    if Frame.ClassText = AClassText then
      Exit(Format(PaletteFrameHint, [AClassText, Frame.UnitText]));
  for Component in FDesigner.Catalog.Items do
    if Component.ClassText = AClassText then
      Exit(Format(PaletteItemHint, [AClassText, Component.UnitText,
        Component.PackageText]));
  Result := AClassText;
end;

procedure TTyComponentPaletteFrame.AddPage(const ACaption: string;
  const AClasses: TStringArray; AOpen: Boolean);
var
  ClassText: string;
  Group, Item: Integer;
begin
  Group := Palette.AddGroup(ACaption);
  Palette.Groups[Group].Visible := Length(AClasses) > 0;
  for ClassText in AClasses do
  begin
    Item := Palette.AddItem(Group, ClassText, FIcons.IndexOf(ClassText));
    Palette.Groups[Group].Items[Item].Hint := HintFor(ClassText);
  end;
  Palette.Expanded[Group] := AOpen;
  SetLength(FShown, Group + 1);
  FShown[Group] := Copy(AClasses);
end;

procedure TTyComponentPaletteFrame.ShowPages;
var
  Classes_: TStringArray;
  Component: TTyDesignComponent;
  Found: Boolean;
  Frame: TTyProjectForm;
  Page, Sought: string;
  Pages: TStringList;

  function Fits(const AName: string): Boolean;
  begin
    Result := (Sought = '') or (Pos(Sought, LowerCase(AName)) > 0);
  end;

begin
  if not Assigned(FDesigner) then
    Exit;
  Sought := LowerCase(Trim(SearchBox.Text));
  FShowing := True;
  Pages := TStringList.Create;
  Palette.BeginUpdate;
  try
    Palette.Clear;
    FShown := nil;
    AddPage(PaletteRecentPage, FRecent.ToStringArray,
      FClosedPages.IndexOf(PaletteRecentPage) < 0);
    if Sought <> '' then
      Palette.Groups[0].Visible := False;
    Classes_ := nil;
    for Frame in FDesigner.Frames do
      if Fits(Frame.ClassText) then
        Classes_ := Concat(Classes_, [Frame.ClassText]);
    AddPage(PaletteFramesPage, Classes_, (Sought <> '') or
      (FClosedPages.IndexOf(PaletteFramesPage) < 0));
    for Page in FirstPages do
      for Component in FDesigner.Catalog.Items do
        if (Component.Page = Page) and (Pages.IndexOf(Page) < 0) then
          Pages.Add(Page);
    for Component in FDesigner.Catalog.Items do
      if Pages.IndexOf(Component.Page) < 0 then
        Pages.Add(Component.Page);
    Found := Length(Classes_) > 0;
    for Page in Pages do
    begin
      if Page = '' then
        Continue;
      Classes_ := nil;
      for Component in FDesigner.Catalog.Items do
        if (Component.Page = Page) and (Component.ClassText <>
          FrameClassText) and Fits(Component.ClassText) then
          Classes_ := Concat(Classes_, [Component.ClassText]);
      Found := Found or (Length(Classes_) > 0);
      AddPage(Page, Classes_, (Sought <> '') or
        (FClosedPages.IndexOf('+' + Page) >= 0));
    end;
  finally
    Palette.EndUpdate;
    Pages.Free;
    FShowing := False;
  end;
  Palette.Visible := Found or (Sought = '');
  NothingFound.Visible := not Palette.Visible;
end;

procedure TTyComponentPaletteFrame.HandleGroupToggle(Sender: TObject;
  AGroupIndex: Integer);
var
  Mark: string;
  Place: Integer;
begin
  if FShowing or (SearchBox.Text <> '') then
    Exit;
  Mark := Palette.GroupCaption[AGroupIndex];
  if (Mark <> PaletteRecentPage) and (Mark <> PaletteFramesPage) then
    Mark := '+' + Mark;
  Place := FClosedPages.IndexOf(Mark);
  if Place >= 0 then
    FClosedPages.Delete(Place)
  else
    FClosedPages.Add(Mark);
end;

procedure TTyComponentPaletteFrame.HandleSearch(Sender: TObject);
begin
  ShowPages;
end;

procedure TTyComponentPaletteFrame.PackagesButtonClick(Sender: TObject);
begin
  if Assigned(FOnPackages) then
    FOnPackages(Self);
end;

procedure TTyComponentPaletteFrame.IconsButtonClick(Sender: TObject);
begin
  Palette.BeginUpdate;
  try
    Palette.ShowCaptions := not IconsButton.Down;
    if IconsButton.Down then
      Palette.ItemWidth := IconTile
    else
      Palette.ItemWidth := 0;
  finally
    Palette.EndUpdate;
  end;
end;

procedure TTyComponentPaletteFrame.NoteUsed(const AClassText: string);
begin
  if (AClassText = '') or (FRecent.IndexOf(AClassText) >= 0) then
    Exit;
  FRecent.Insert(0, AClassText);
  while FRecent.Count > RecentKept do
    FRecent.Delete(FRecent.Count - 1);
  FRecentStale := True;
end;

procedure TTyComponentPaletteFrame.HandleItemClick(Sender: TObject;
  AGroupIndex, AItemIndex: Integer);
var
  ClassText: string;
begin
  if FShowing then
    Exit;
  ClassText := ClassAt(AGroupIndex, AItemIndex);
  if ClassText = '' then
    Exit;
  FCanvas.Arm(ClassText, GetKeyState($10) < 0);
end;

procedure TTyComponentPaletteFrame.HandleDblClick(Sender: TObject;
  AGroupIndex, AItemIndex: Integer);
var
  ClassText: string;
  Parent_: string;
begin
  ClassText := ClassAt(AGroupIndex, AItemIndex);
  if (ClassText = '') or not FDesigner.CanChange then
    Exit;
  FCanvas.Arm('', False);
  Parent_ := FDesigner.Primary;
  if Parent_ = '' then
    Parent_ := FDesigner.Scene.RootName;
  FDesigner.CreateComponent(ClassText, Parent_, FCanvas.Options.GridSize,
    FCanvas.Options.GridSize, 0, 0);
  NoteUsed(ClassText);
  FCanvas.TakeFocus;
end;

procedure TTyComponentPaletteFrame.HandleArmedChange(Sender: TObject);
begin
  if (FCanvas.ArmedClass = '') and (Palette.SelectedItem >= 0) then
  begin
    NoteUsed(ClassAt(Palette.SelectedGroup, Palette.SelectedItem));
    FShowing := True;
    try
      Palette.SelectItem(-1, -1);
    finally
      FShowing := False;
    end;
  end;
end;

procedure TTyComponentPaletteFrame.HandleMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Group, Item: Integer;
begin
  FPressed := '';
  FDragging := False;
  if (Button <> mbLeft) or not Palette.RowAt(X, Y, Group, Item) then
    Exit;
  FPressed := ClassAt(Group, Item);
  FPressedAt := Point(X, Y);
end;

procedure TTyComponentPaletteFrame.HandleMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if (FPressed = '') or not (ssLeft in Shift) or FDragging or
    ((Abs(X - FPressedAt.X) < DragThreshold) and
    (Abs(Y - FPressedAt.Y) < DragThreshold)) then
    Exit;
  FDragging := True;
  Palette.Cursor := crDrag;
end;

procedure TTyComponentPaletteFrame.HandleMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ClassText: string;
begin
  ClassText := FPressed;
  FPressed := '';
  if not FDragging then
    Exit;
  FDragging := False;
  Palette.Cursor := crDefault;
  if FCanvas.DropAt(Palette.ClientToScreen(Point(X, Y)), ClassText) then
  begin
    FCanvas.Arm('', False);
    NoteUsed(ClassText);
    FCanvas.TakeFocus;
  end;
end;

function TTyComponentPaletteFrame.ShownClasses: TStringArray;
var
  Page: Integer;
begin
  Result := nil;
  for Page := 0 to High(FShown) do
    Result := Concat(Result, FShown[Page]);
end;

function TTyComponentPaletteFrame.PlaceOf(const AClassText: string;
  out AGroup, AItem: Integer): Boolean;
var
  Group, Item: Integer;
begin
  AGroup := -1;
  AItem := -1;
  for Group := 0 to High(FShown) do
    for Item := 0 to High(FShown[Group]) do
      if SameText(FShown[Group][Item], AClassText) then
      begin
        AGroup := Group;
        AItem := Item;
        Exit(True);
      end;
  Result := False;
end;

end.
