unit tyfpcode.ui.designcanvas;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Types, Menus, BGRABitmap, BGRABitmapTypes,
  tyControls.Alert, tyControls.ScrollBox, tyControls.PaintPanel,
  tyControls.TyLabel, tyControls.GearActivityIndicator, tyControls.Menu,
  tyControls.Painter, tyControls.Frame, tyfpcode.design.scene,
  tyfpcode.design.details, tyfpcode.design.layout, tyfpcode.app.designer,
  tyfpcode.ui.designicons;

type
  TTyCanvasGesture = (tcgNone, tcgPressed, tcgMove, tcgSize, tcgBand,
    tcgCreate);

  TTyHandlePoints = array of TPoint;

  TTyDesignGhost = record
    Source: TRect;
    Target: TRect;
  end;

  TTyMenuBarPart = record
    Name: string;
    Caption: string;
    Area: TRect;
  end;

  TTyDesignOptions = record
    ShowGrid: Boolean;
    SnapToGrid: Boolean;
    SnapToGuides: Boolean;
    GridSize: Integer;
    ShowIcons: Boolean;
  end;

  TTyDesignDeskEvent = function: TRect of object;
  TTyDesignKeyEvent = function(AKey: Word;
    AShift: TShiftState): Boolean of object;

  TTyDesignCanvasFrame = class(TTyFrame)
    StateAlert: TTyAlert;
    CanvasScroll: TTyScrollBox;
    CanvasSurface: TTyPaintPanel;
    PreparingGear: TTyGearActivityIndicator;
    PreparingLabel: TTyLabel;
    ComponentMenu: TTyPopupMenu;
  private
    FArmedClass: string;
    FArmedStays: Boolean;
    FBandParent: string;
    FContentOrigin: TPoint;
    FDesigner: TTyDesigner;
    FDown: TPoint;
    FGesture: TTyCanvasGesture;
    FGhosts: array of TTyDesignGhost;
    FGrid: TBGRABitmap;
    FGridStale: Boolean;
    FGuides: TTyGuides;
    FHeld: TShiftState;
    FIcons: TTyDesignIcons;
    FNow: TPoint;
    FOnArmedChange: TNotifyEvent;
    FOnCommandKey: TTyDesignKeyEvent;
    FOnDesk: TTyDesignDeskEvent;
    FOnOptionsChange: TNotifyEvent;
    FOptions: TTyDesignOptions;
    FOrder: TStringArray;
    FOrdering: Boolean;
    FOrderParent: string;
    FPicture: TBGRABitmap;
    FMenuBar: array of TTyMenuBarPart;
    FMenuBarHeight: Integer;
    FPressedName: string;
    FSides: TTySides;
    FStale: Boolean;
    FStart: TTyDesignPlaces;
    FStartBounds: TRect;
    function BandRect: TRect;
    function DeskRect: TRect;
    function DesignPoint(AX, AY: Integer): TPoint;
    function GestureBounds: TRect;
    function GestureText: string;
    function MenuBarHit(AX, AY: Integer): string;
    function HandlePoints(const ABounds: TRect): TTyHandlePoints;
    function SidesAt(const APoint: TPoint): TTySides;
    function SnapFor(const AParent: string): TTySnap;
    function UnionOfStart: TRect;
    procedure BuildGrid;
    procedure CancelGesture;
    procedure FinishCreate;
    procedure FinishMove;
    procedure FinishSize;
    procedure HandlePaintSurface(Sender: TObject; APainter: TTyPainter;
      const AContent: TRect);
    procedure HandleSurfaceDblClick(Sender: TObject);
    procedure HandleSurfaceKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleSurfaceMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleSurfaceMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure HandleSurfaceMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HidePreparing;
    procedure Nudge(AAcross, ADown: Integer; AShift: TShiftState);
    procedure OrderClick(const AName: string);
    procedure PaintBadge(APainter: TTyPainter; AX, AY: Integer;
      const AText: string);
    procedure PaintGesture(APainter: TTyPainter);
    procedure PaintIcons(APainter: TTyPainter);
    procedure PaintMenuBar(APainter: TTyPainter);
    procedure PaintOrder(APainter: TTyPainter);
    procedure PaintSelection(APainter: TTyPainter);
    procedure ReadMenuBar;
    procedure RememberStart;
    procedure SetOptions(const AValue: TTyDesignOptions);
    procedure ShowCursorAt(const APoint: TPoint);
    procedure SizeSurface;
    procedure SelectToward(AAcross, ADown: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(ADesigner: TTyDesigner; AIcons: TTyDesignIcons);
    procedure Unbind;
    procedure ShowParts(AParts: TTyDesignerParts);
    function ShowPicture(const AFrame: TTyDesignFrame;
      out AReason: string): Boolean;
    procedure ShowState(const AText: string; AType: TTyAlertType);
    procedure ShowPreparing(const AText: string);
    procedure HideState;
    procedure Clear;
    procedure Arm(const AClassText: string; AStays: Boolean);
    procedure StartOrdering;
    procedure StopOrdering;
    procedure RunVerb(const AAction: string);
    procedure TakeFocus;
    function DropAt(const AScreen: TPoint; const AClassText: string): Boolean;
    function HasPicture: Boolean;
    function PictureWidth: Integer;
    function PictureHeight: Integer;
    function SurfacePoint(AX, AY: Integer): TPoint;
    property ArmedClass: string read FArmedClass;
    property Gesture: TTyCanvasGesture read FGesture;
    property Guides: TTyGuides read FGuides;
    property Options: TTyDesignOptions read FOptions write SetOptions;
    property Ordering: Boolean read FOrdering;
    property Stale: Boolean read FStale;
    property OnArmedChange: TNotifyEvent read FOnArmedChange
      write FOnArmedChange;
    property OnCommandKey: TTyDesignKeyEvent read FOnCommandKey
      write FOnCommandKey;
    property OnDesk: TTyDesignDeskEvent read FOnDesk write FOnDesk;
    property OnOptionsChange: TNotifyEvent read FOnOptionsChange
      write FOnOptionsChange;
  end;

const
  DefaultDesignOptions: TTyDesignOptions = (ShowGrid: True;
    SnapToGrid: True; SnapToGuides: True; GridSize: 8; ShowIcons: True);

resourcestring
  DesignCanvasPictureMissing =
    'the frame file "%s" holds no picture of %d x %d pixels.';
  DesignCanvasNoWindow =
    'Components placed here have no window of their own.';

implementation

{$R *.lfm}

uses
  Graphics, LCLType, LCLIntf, tyControls.Types, tyfpcode.ui.theme;

const
  DesignCanvasMargin = 16;
  HandleSize = 6;
  HandleReach = 5;
  DragThreshold = 4;
  SmallestDrawn = 6;
  MenuBarSize = 22;
  MenuBarFont = 'Segoe UI';

  ArrowCursors: array[Boolean, Boolean] of TCursor = ((crDefault, crSizeNS),
    (crSizeWE, crSizeNWSE));

function Ink(const AToken: string; AAlpha: Byte = 255): TBGRAPixel;
begin
  Result := ColorToBGRA(ColorToRGB(ThemeTokenColor(AToken)), AAlpha);
end;

function Normalized(const AFrom, ATo: TPoint): TRect;
begin
  Result := Rect(AFrom.X, AFrom.Y, ATo.X, ATo.Y);
  if ATo.X < AFrom.X then
  begin
    Result.Left := ATo.X;
    Result.Right := AFrom.X;
  end;
  if ATo.Y < AFrom.Y then
  begin
    Result.Top := ATo.Y;
    Result.Bottom := AFrom.Y;
  end;
end;

constructor TTyDesignCanvasFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FOptions := DefaultDesignOptions;
  FGridStale := True;
  CanvasSurface.OnPaintSurface := @HandlePaintSurface;
  CanvasSurface.OnMouseDown := @HandleSurfaceMouseDown;
  CanvasSurface.OnMouseMove := @HandleSurfaceMouseMove;
  CanvasSurface.OnMouseUp := @HandleSurfaceMouseUp;
  CanvasSurface.OnDblClick := @HandleSurfaceDblClick;
  CanvasSurface.OnKeyDown := @HandleSurfaceKeyDown;
end;

destructor TTyDesignCanvasFrame.Destroy;
begin
  FPicture.Free;
  FGrid.Free;
  inherited Destroy;
end;

procedure TTyDesignCanvasFrame.Bind(ADesigner: TTyDesigner;
  AIcons: TTyDesignIcons);
begin
  FDesigner := ADesigner;
  FIcons := AIcons;
end;

procedure TTyDesignCanvasFrame.Unbind;
begin
  Clear;
  HideState;
  FOnCommandKey := nil;
  StateAlert.OnAction := nil;
  StateAlert.OnClose := nil;
  ComponentMenu.OnPopup := nil;
  ComponentMenu.Items.Clear;
  FDesigner := nil;
  FIcons := nil;
end;

procedure TTyDesignCanvasFrame.SetOptions(const AValue: TTyDesignOptions);
begin
  FOptions := AValue;
  if FOptions.GridSize < 2 then
    FOptions.GridSize := DefaultDesignOptions.GridSize;
  FGridStale := True;
  CanvasSurface.Invalidate;
  if Assigned(FOnOptionsChange) then
    FOnOptionsChange(Self);
end;

procedure TTyDesignCanvasFrame.ShowParts(AParts: TTyDesignerParts);
var
  Problem: string;
begin
  if not Assigned(FDesigner) then
    Exit;
  if tdpScene in AParts then
  begin
    FGridStale := True;
    ReadMenuBar;
    SizeSurface;
  end;
  if tdpPicture in AParts then
    if FDesigner.Frame.Pixels then
    begin
      if not ShowPicture(FDesigner.Frame, Problem) then
        ShowState(Problem, atWarning);
    end
    else if FDesigner.State = tdsReady then
    begin
      FreeAndNil(FPicture);
      FGhosts := nil;
      HidePreparing;
      SizeSurface;
    end
    else if FDesigner.State in [tdsClosed, tdsLoading] then
      Clear;
  if AParts * [tdpScene, tdpSelection, tdpPicture] <> [] then
    CanvasSurface.Invalidate;
end;

function TTyDesignCanvasFrame.ShowPicture(const AFrame: TTyDesignFrame;
  out AReason: string): Boolean;
var
  Bytes: TMemoryStream;
  Picture: TBGRABitmap;
  Source: PByte;
  Y: Integer;
begin
  AReason := '';
  Result := False;
  if not AFrame.Pixels or (AFrame.Width <= 0) or (AFrame.Height <= 0) then
  begin
    AReason := Format(DesignCanvasPictureMissing,
      [AFrame.FilePath, AFrame.Width, AFrame.Height]);
    Exit;
  end;
  Bytes := TMemoryStream.Create;
  try
    try
      Bytes.LoadFromFile(AFrame.FilePath);
    except
      on E: Exception do
      begin
        AReason := E.Message;
        Exit;
      end;
    end;
    if Bytes.Size <> Int64(AFrame.Width) * AFrame.Height * 4 then
    begin
      AReason := Format(DesignCanvasPictureMissing,
        [AFrame.FilePath, AFrame.Width, AFrame.Height]);
      Exit;
    end;
    Picture := TBGRABitmap.Create(AFrame.Width, AFrame.Height);
    Source := Bytes.Memory;
    for Y := 0 to AFrame.Height - 1 do
    begin
      Move(Source^, Picture.ScanLine[Y]^, AFrame.Width * SizeOf(TBGRAPixel));
      Inc(Source, AFrame.Width * SizeOf(TBGRAPixel));
    end;
    if TBGRAPixel_RGBAOrder then
      Picture.SwapRedBlue;
    Picture.InvalidateBitmap;
  finally
    Bytes.Free;
  end;
  FPicture.Free;
  FPicture := Picture;
  FStale := False;
  if FGesture in [tcgNone, tcgPressed] then
    FGhosts := nil;
  HidePreparing;
  SizeSurface;
  CanvasSurface.Invalidate;
  Result := True;
end;

procedure TTyDesignCanvasFrame.SizeSurface;
var
  Height_, Index, Width_: Integer;
begin
  if PreparingLabel.Visible then
    Exit;
  Width_ := 0;
  Height_ := 0;
  if Assigned(FPicture) then
  begin
    Width_ := FPicture.Width;
    Height_ := FPicture.Height;
  end;
  if Assigned(FDesigner) then
    with FDesigner.Scene do
    begin
      if Width > Width_ then
        Width_ := Width;
      if Height > Height_ then
        Height_ := Height;
      for Index := 0 to High(Items) do
        if Items[Index].IsIcon then
        begin
          if Items[Index].X + DesignSceneIconSize > Width_ then
            Width_ := Items[Index].X + DesignSceneIconSize;
          if Items[Index].Y + DesignSceneIconSize > Height_ then
            Height_ := Items[Index].Y + DesignSceneIconSize;
        end;
    end;
  Inc(Width_, 2 * DesignCanvasMargin);
  Inc(Height_, 2 * DesignCanvasMargin + FMenuBarHeight);
  if (CanvasSurface.Width <> Width_) or (CanvasSurface.Height <> Height_) then
    CanvasSurface.SetBounds(CanvasSurface.Left, CanvasSurface.Top, Width_,
      Height_);
end;

procedure TTyDesignCanvasFrame.ShowPreparing(const AText: string);
begin
  if PreparingLabel.Visible and (PreparingLabel.Caption = AText) then
    Exit;
  HideState;
  PreparingLabel.Caption := AText;
  CanvasSurface.SetBounds(0, 0,
    PreparingLabel.Left + PreparingLabel.Width + PreparingGear.Left,
    2 * PreparingGear.Top + PreparingGear.Height);
  PreparingGear.Active := True;
  PreparingGear.Visible := True;
  PreparingLabel.Visible := True;
end;

procedure TTyDesignCanvasFrame.HidePreparing;
begin
  if not PreparingLabel.Visible then
    Exit;
  PreparingGear.Active := False;
  PreparingGear.Visible := False;
  PreparingLabel.Visible := False;
end;

procedure TTyDesignCanvasFrame.ShowState(const AText: string;
  AType: TTyAlertType);
begin
  HidePreparing;
  FStale := AType in [atWarning, atError];
  StateAlert.AlertType := AType;
  StateAlert.Message := AText;
  StateAlert.Visible := True;
end;

procedure TTyDesignCanvasFrame.HideState;
begin
  FStale := False;
  if StateAlert.Visible then
    StateAlert.Visible := False;
end;

procedure TTyDesignCanvasFrame.Clear;
begin
  FreeAndNil(FPicture);
  FreeAndNil(FGrid);
  FGhosts := nil;
  FGuides := nil;
  FGesture := tcgNone;
  FGridStale := True;
  HidePreparing;
  StopOrdering;
  CanvasSurface.Invalidate;
end;

function TTyDesignCanvasFrame.HasPicture: Boolean;
begin
  Result := Assigned(FPicture);
end;

function TTyDesignCanvasFrame.PictureWidth: Integer;
begin
  Result := 0;
  if Assigned(FPicture) then
    Result := FPicture.Width;
end;

function TTyDesignCanvasFrame.PictureHeight: Integer;
begin
  Result := 0;
  if Assigned(FPicture) then
    Result := FPicture.Height;
end;

procedure TTyDesignCanvasFrame.TakeFocus;
begin
  if CanvasSurface.CanFocus then
    CanvasSurface.SetFocus;
end;

function TTyDesignCanvasFrame.DesignPoint(AX, AY: Integer): TPoint;
begin
  Result := Point(AX - FContentOrigin.X, AY - FContentOrigin.Y);
end;

function TTyDesignCanvasFrame.SurfacePoint(AX, AY: Integer): TPoint;
begin
  Result := Point(AX + FContentOrigin.X, AY + FContentOrigin.Y);
end;

procedure TTyDesignCanvasFrame.Arm(const AClassText: string;
  AStays: Boolean);
begin
  FArmedStays := AStays;
  if FArmedClass = AClassText then
    Exit;
  FArmedClass := AClassText;
  if AClassText <> '' then
    CanvasSurface.Cursor := crCross
  else
    CanvasSurface.Cursor := crDefault;
  if Assigned(FOnArmedChange) then
    FOnArmedChange(Self);
end;

function TTyDesignCanvasFrame.DropAt(const AScreen: TPoint;
  const AClassText: string): Boolean;
var
  Bounds: TRect;
  Origin, Place, Seen: TPoint;
  Parent_: string;
begin
  Seen := CanvasScroll.ScreenToClient(AScreen);
  Result := Assigned(FDesigner) and FDesigner.CanChange and
    PtInRect(CanvasScroll.ClientRect, Seen);
  if not Result then
    Exit;
  Place := CanvasSurface.ScreenToClient(AScreen);
  Place := DesignPoint(Place.X, Place.Y);
  Parent_ := DesignSceneContainer(FDesigner.Scene, Place.X, Place.Y, []);
  Origin := Point(0, 0);
  if DesignSceneBounds(FDesigner.Scene, Parent_, Bounds) then
    Origin := Bounds.TopLeft;
  if FOptions.SnapToGrid then
  begin
    Place.X := (Place.X - Origin.X) div FOptions.GridSize *
      FOptions.GridSize + Origin.X;
    Place.Y := (Place.Y - Origin.Y) div FOptions.GridSize *
      FOptions.GridSize + Origin.Y;
  end;
  FDesigner.CreateComponent(AClassText, Parent_, Place.X - Origin.X,
    Place.Y - Origin.Y, 0, 0);
end;

function TTyDesignCanvasFrame.HandlePoints(
  const ABounds: TRect): TTyHandlePoints;
var
  MiddleX, MiddleY: Integer;
begin
  MiddleX := (ABounds.Left + ABounds.Right) div 2;
  MiddleY := (ABounds.Top + ABounds.Bottom) div 2;
  Result := [ABounds.TopLeft, Point(MiddleX, ABounds.Top),
    Point(ABounds.Right - 1, ABounds.Top), Point(ABounds.Right - 1, MiddleY),
    Point(ABounds.Right - 1, ABounds.Bottom - 1), Point(MiddleX,
    ABounds.Bottom - 1), Point(ABounds.Left, ABounds.Bottom - 1),
    Point(ABounds.Left, MiddleY)];
end;

function TTyDesignCanvasFrame.SidesAt(const APoint: TPoint): TTySides;
const
  HandleSides: array[0..7] of TTySides = ([tsLeft, tsTop], [tsTop],
    [tsTop, tsRight], [tsRight], [tsRight, tsBottom], [tsBottom],
    [tsLeft, tsBottom], [tsLeft]);
var
  Bounds: TRect;
  Index, Place: Integer;
  Points: TTyHandlePoints;
begin
  Result := [];
  if not Assigned(FDesigner) or not FDesigner.CanChange or
    (Length(FDesigner.Selection) <> 1) or
    not DesignSceneBounds(FDesigner.Scene, FDesigner.Primary, Bounds) then
    Exit;
  Place := DesignSceneIndexOf(FDesigner.Scene, FDesigner.Primary);
  if (Place >= 0) and not FDesigner.Scene.Items[Place].IsControl then
    Exit;
  Points := HandlePoints(Bounds);
  for Index := High(Points) downto 0 do
    if (Abs(APoint.X - Points[Index].X) <= HandleReach) and
      (Abs(APoint.Y - Points[Index].Y) <= HandleReach) then
    begin
      if (Place < 0) and (HandleSides[Index] * [tsLeft, tsTop] <> []) then
        Continue;
      Exit(HandleSides[Index]);
    end;
end;

procedure TTyDesignCanvasFrame.ShowCursorAt(const APoint: TPoint);
var
  Sides: TTySides;
  Wanted: TCursor;
begin
  Wanted := crDefault;
  if FArmedClass <> '' then
    Wanted := crCross
  else if FOrdering then
    Wanted := crHandPoint
  else
  begin
    Sides := SidesAt(APoint);
    if (Sides = [tsTop, tsRight]) or (Sides = [tsLeft, tsBottom]) then
      Wanted := crSizeNESW
    else if Sides <> [] then
      Wanted := ArrowCursors[Sides * [tsLeft, tsRight] <> [],
        Sides * [tsTop, tsBottom] <> []];
  end;
  if CanvasSurface.Cursor <> Wanted then
    CanvasSurface.Cursor := Wanted;
end;

function TTyDesignCanvasFrame.SnapFor(const AParent: string): TTySnap;
var
  Bounds: TRect;
  Index: Integer;
  Item: TTyDesignSceneItem;
begin
  Result := Default(TTySnap);
  Result.Grid := FOptions.GridSize;
  Result.UseGrid := FOptions.SnapToGrid and not (ssAlt in FHeld);
  Result.UseGuides := FOptions.SnapToGuides and not (ssAlt in FHeld);
  if DesignSceneBounds(FDesigner.Scene, AParent, Bounds) then
    Result.Origin := Bounds.TopLeft;
  if not Result.UseGuides then
    Exit;
  for Index := 0 to High(FDesigner.Scene.Items) do
  begin
    Item := FDesigner.Scene.Items[Index];
    if not Item.IsControl or not Item.Visible or
      not SameText(Item.ParentName, AParent) or
      FDesigner.IsSelected(Item.Name) then
      Continue;
    Result.Others := Concat(Result.Others, [Rect(Item.X, Item.Y,
      Item.X + Item.Width, Item.Y + Item.Height)]);
  end;
end;

procedure TTyDesignCanvasFrame.RememberStart;
begin
  FStart := FDesigner.SelectionItems;
  FStartBounds := UnionOfStart;
end;

function TTyDesignCanvasFrame.UnionOfStart: TRect;
var
  Bounds: TRect;
  Index: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if Length(FStart) = 0 then
  begin
    DesignSceneBounds(FDesigner.Scene, FDesigner.Primary, Result);
    Exit;
  end;
  for Index := 0 to High(FStart) do
    if DesignSceneBounds(FDesigner.Scene, FStart[Index].Name, Bounds) then
      if Index = 0 then
        Result := Bounds
      else
      begin
        if Bounds.Left < Result.Left then
          Result.Left := Bounds.Left;
        if Bounds.Top < Result.Top then
          Result.Top := Bounds.Top;
        if Bounds.Right > Result.Right then
          Result.Right := Bounds.Right;
        if Bounds.Bottom > Result.Bottom then
          Result.Bottom := Bounds.Bottom;
      end;
end;

function TTyDesignCanvasFrame.GestureBounds: TRect;
var
  Delta: TPoint;
  Index: Integer;
  Parent_: string;
begin
  Result := FStartBounds;
  FGuides := nil;
  Delta := Point(FNow.X - FDown.X, FNow.Y - FDown.Y);
  Parent_ := FDesigner.Scene.RootName;
  Index := DesignSceneIndexOf(FDesigner.Scene, FDesigner.Primary);
  if (Index >= 0) and (FDesigner.Scene.Items[Index].ParentName <> '') then
    Parent_ := FDesigner.Scene.Items[Index].ParentName;
  if FGesture = tcgMove then
  begin
    Delta := SnapMove(FStartBounds, Delta, SnapFor(Parent_), FGuides);
    Types.OffsetRect(Result, Delta.X, Delta.Y);
  end
  else if FGesture = tcgSize then
    Result := SnapSize(FStartBounds, FSides, Delta, SnapFor(Parent_),
      FGuides);
end;

function TTyDesignCanvasFrame.BandRect: TRect;
var
  Bounds: TRect;
  Grid: Integer;
  Origin: TPoint;

  function Snapped(AValue, AOrigin: Integer): Integer;
  begin
    Result := AValue - AOrigin;
    if Result >= 0 then
      Result := (Result + Grid div 2) div Grid * Grid
    else
      Result := -((-Result + Grid div 2) div Grid * Grid);
    Inc(Result, AOrigin);
  end;

begin
  Result := Normalized(FDown, FNow);
  if (FGesture <> tcgCreate) or not FOptions.SnapToGrid or
    (ssAlt in FHeld) then
    Exit;
  Origin := Point(0, 0);
  if DesignSceneBounds(FDesigner.Scene, FBandParent, Bounds) then
    Origin := Bounds.TopLeft;
  Grid := FOptions.GridSize;
  Result.Left := Snapped(Result.Left, Origin.X);
  Result.Top := Snapped(Result.Top, Origin.Y);
  Result.Right := Snapped(Result.Right, Origin.X);
  Result.Bottom := Snapped(Result.Bottom, Origin.Y);
end;

function TTyDesignCanvasFrame.GestureText: string;
var
  Bounds: TRect;
begin
  Result := '';
  case FGesture of
    tcgMove:
      begin
        Bounds := GestureBounds;
        if Length(FStart) > 0 then
          Result := IntToStr(FStart[0].Left + Bounds.Left -
            FStartBounds.Left) + ', ' + IntToStr(FStart[0].Top + Bounds.Top -
            FStartBounds.Top);
      end;
    tcgSize:
      begin
        Bounds := GestureBounds;
        Result := IntToStr(Bounds.Width) + ' x ' + IntToStr(Bounds.Height);
      end;
    tcgCreate:
      begin
        Bounds := BandRect;
        Result := IntToStr(Bounds.Width) + ' x ' + IntToStr(Bounds.Height);
      end;
  end;
end;

procedure TTyDesignCanvasFrame.CancelGesture;
begin
  FGesture := tcgNone;
  FGuides := nil;
  FGhosts := nil;
  CanvasSurface.Invalidate;
end;

procedure TTyDesignCanvasFrame.HandleSurfaceMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Named: string;
begin
  if not Assigned(FDesigner) or not (FDesigner.State = tdsReady) then
    Exit;
  TakeFocus;
  FHeld := Shift;
  FDown := DesignPoint(X, Y);
  FNow := FDown;
  Named := DesignSceneHit(FDesigner.Scene, FDown.X, FDown.Y,
    FOptions.ShowIcons);
  if (Button = mbLeft) and (FArmedClass = '') and not FOrdering and
    (MenuBarHit(X, Y) <> '') then
  begin
    FDesigner.Select([MenuBarHit(X, Y)]);
    Exit;
  end;
  FPressedName := Named;
  if Button = mbRight then
  begin
    Arm('', False);
    if (Named <> '') and not FDesigner.IsSelected(Named) then
      FDesigner.Select([Named]);
    Exit;
  end;
  if Button <> mbLeft then
    Exit;
  if FOrdering then
  begin
    OrderClick(Named);
    Exit;
  end;
  if FArmedClass <> '' then
  begin
    if not FDesigner.CanChange then
      Exit;
    FBandParent := DesignSceneContainer(FDesigner.Scene, FDown.X, FDown.Y,
      []);
    FGesture := tcgCreate;
    Exit;
  end;
  FSides := SidesAt(FDown);
  if (FSides <> []) and (Shift * [ssShift, ssCtrl] = []) then
  begin
    RememberStart;
    FGesture := tcgPressed;
    Exit;
  end;
  FSides := [];
  if Named = '' then
  begin
    FDesigner.Select([FDesigner.Scene.RootName]);
    Exit;
  end;
  if (ssShift in Shift) and
    not SameText(Named, FDesigner.Scene.RootName) then
  begin
    FDesigner.ToggleSelected(Named);
    Exit;
  end;
  FBandParent := DesignSceneContainer(FDesigner.Scene, FDown.X, FDown.Y, []);
  if SameText(Named, FDesigner.Scene.RootName) or (ssCtrl in Shift) then
  begin
    FGesture := tcgBand;
    Exit;
  end;
  if not FDesigner.IsSelected(Named) then
    FDesigner.Select([Named]);
  RememberStart;
  FGesture := tcgPressed;
end;

procedure TTyDesignCanvasFrame.HandleSurfaceMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  Delta: TPoint;
  Index: Integer;
begin
  if not Assigned(FDesigner) or (FDesigner.State <> tdsReady) then
    Exit;
  FHeld := Shift;
  FNow := DesignPoint(X, Y);
  if FGesture = tcgNone then
  begin
    ShowCursorAt(FNow);
    Exit;
  end;
  if FGesture = tcgPressed then
  begin
    Delta := Point(FNow.X - FDown.X, FNow.Y - FDown.Y);
    if (Abs(Delta.X) < DragThreshold) and (Abs(Delta.Y) < DragThreshold) then
      Exit;
    if not FDesigner.CanChange then
      Exit;
    if FSides <> [] then
      FGesture := tcgSize
    else
    begin
      if Length(FStart) = 0 then
        Exit;
      FGesture := tcgMove;
      SetLength(FGhosts, Length(FStart));
      for Index := 0 to High(FStart) do
        DesignSceneBounds(FDesigner.Scene, FStart[Index].Name,
          FGhosts[Index].Source);
    end;
  end;
  CanvasSurface.Invalidate;
end;

procedure TTyDesignCanvasFrame.FinishMove;
var
  Bounds: TRect;
  Index: Integer;
  Places: TTyDesignPlaces;
begin
  Bounds := GestureBounds;
  Places := Copy(FStart);
  for Index := 0 to High(Places) do
  begin
    Inc(Places[Index].Left, Bounds.Left - FStartBounds.Left);
    Inc(Places[Index].Top, Bounds.Top - FStartBounds.Top);
    FGhosts[Index].Target := FGhosts[Index].Source;
    Types.OffsetRect(FGhosts[Index].Target, Bounds.Left - FStartBounds.Left,
      Bounds.Top - FStartBounds.Top);
  end;
  if (Bounds.Left = FStartBounds.Left) and
    (Bounds.Top = FStartBounds.Top) then
  begin
    FGhosts := nil;
    Exit;
  end;
  FDesigner.PlaceComponents(Places, 'Move');
end;

procedure TTyDesignCanvasFrame.FinishSize;
var
  Bounds: TRect;
  Places: TTyDesignPlaces;
begin
  Bounds := GestureBounds;
  if (Bounds.Left = FStartBounds.Left) and (Bounds.Top = FStartBounds.Top) and
    (Bounds.Right = FStartBounds.Right) and
    (Bounds.Bottom = FStartBounds.Bottom) then
    Exit;
  Places := Copy(FStart);
  if Length(Places) = 0 then
  begin
    SetLength(Places, 1);
    Places[0].Name := FDesigner.Scene.RootName;
    Places[0].Left := 0;
    Places[0].Top := 0;
  end;
  Inc(Places[0].Left, Bounds.Left - FStartBounds.Left);
  Inc(Places[0].Top, Bounds.Top - FStartBounds.Top);
  Places[0].Width := Bounds.Width;
  Places[0].Height := Bounds.Height;
  FDesigner.PlaceComponents(Places, 'Resize');
end;

procedure TTyDesignCanvasFrame.FinishCreate;
var
  Area, Bounds: TRect;
  Origin: TPoint;
begin
  Area := BandRect;
  if (Abs(FNow.X - FDown.X) < SmallestDrawn) and
    (Abs(FNow.Y - FDown.Y) < SmallestDrawn) then
  begin
    Area.Right := Area.Left;
    Area.Bottom := Area.Top;
  end;
  Origin := Point(0, 0);
  if DesignSceneBounds(FDesigner.Scene, FBandParent, Bounds) then
    Origin := Bounds.TopLeft;
  FDesigner.CreateComponent(FArmedClass, FBandParent, Area.Left - Origin.X,
    Area.Top - Origin.Y, Area.Width, Area.Height);
  if not FArmedStays then
    Arm('', False);
end;

procedure TTyDesignCanvasFrame.HandleSurfaceMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Bounds: TRect;
  Finished: TTyCanvasGesture;
  Place: TPoint;
begin
  if not Assigned(FDesigner) then
    Exit;
  FHeld := Shift;
  FNow := DesignPoint(X, Y);
  if Button = mbRight then
  begin
    if (FDesigner.State = tdsReady) and Assigned(ComponentMenu) then
    begin
      Place := CanvasSurface.ClientToScreen(Point(X, Y));
      ComponentMenu.PopUp(Place.X, Place.Y);
    end;
    Exit;
  end;
  if (Button <> mbLeft) or (FGesture = tcgNone) then
    Exit;
  Finished := FGesture;
  case Finished of
    tcgMove: FinishMove;
    tcgSize: FinishSize;
    tcgCreate: FinishCreate;
    tcgBand:
      if (Abs(FNow.X - FDown.X) < DragThreshold) and
        (Abs(FNow.Y - FDown.Y) < DragThreshold) then
      begin
        if (ssCtrl in Shift) and
          not SameText(FPressedName, FDesigner.Scene.RootName) then
          FDesigner.ToggleSelected(FPressedName)
        else if not (ssShift in Shift) then
          FDesigner.Select([FDesigner.Scene.RootName]);
      end
      else
        FDesigner.SelectWithin(BandRect, FBandParent, ssShift in Shift);
    tcgPressed:
      if FSides = [] then
      begin
        if (Length(FDesigner.Selection) > 1) and (FPressedName <> '') then
          FDesigner.Select([FPressedName])
        else if DesignSceneBounds(FDesigner.Scene, FPressedName, Bounds) then
          FDesigner.Press(FPressedName, FNow.X - Bounds.Left,
            FNow.Y - Bounds.Top);
      end;
  end;
  FGesture := tcgNone;
  FGuides := nil;
  CanvasSurface.Invalidate;
end;

function TTyDesignCanvasFrame.DeskRect: TRect;
begin
  Result := Rect(0, 0, 0, 0);
  if Assigned(FOnDesk) then
    Result := FOnDesk();
end;

procedure TTyDesignCanvasFrame.RunVerb(const AAction: string);
begin
  FDesigner.RunVerb(AAction, DeskRect);
end;

procedure TTyDesignCanvasFrame.HandleSurfaceDblClick(Sender: TObject);
begin
  if not Assigned(FDesigner) or not FDesigner.CanChange or FOrdering or
    (FArmedClass <> '') then
    Exit;
  FGesture := tcgNone;
  FDesigner.EditDefault(DeskRect);
end;

procedure TTyDesignCanvasFrame.Nudge(AAcross, ADown: Integer;
  AShift: TShiftState);
begin
  if AShift = [ssCtrl] then
    FDesigner.MoveSelection(AAcross, ADown, 0, 0)
  else if AShift = [ssCtrl, ssShift] then
    FDesigner.MoveSelection(AAcross * FOptions.GridSize,
      ADown * FOptions.GridSize, 0, 0)
  else if AShift = [ssShift] then
    FDesigner.MoveSelection(0, 0, AAcross, ADown)
  else if AShift = [] then
    SelectToward(AAcross, ADown);
end;

procedure TTyDesignCanvasFrame.SelectToward(AAcross, ADown: Integer);
var
  Across, Best, Down, Far, Index, Shortest: Integer;
  Bounds: TRect;
  From, There: TPoint;
  Item: TTyDesignSceneItem;
begin
  if not DesignSceneBounds(FDesigner.Scene, FDesigner.Primary, Bounds) or
    SameText(FDesigner.Primary, FDesigner.Scene.RootName) then
  begin
    FDesigner.SelectNext(tdtForward);
    Exit;
  end;
  From := Point((Bounds.Left + Bounds.Right) div 2,
    (Bounds.Top + Bounds.Bottom) div 2);
  Best := -1;
  Shortest := MaxInt;
  for Index := 0 to High(FDesigner.Scene.Items) do
  begin
    Item := FDesigner.Scene.Items[Index];
    if not ((Item.IsControl and Item.Visible) or Item.IsIcon) or
      SameText(Item.Name, FDesigner.Primary) then
      Continue;
    There := Point(Item.X + Item.Width div 2, Item.Y + Item.Height div 2);
    Across := There.X - From.X;
    Down := There.Y - From.Y;
    if (AAcross * Across + ADown * Down) <= 0 then
      Continue;
    if AAcross <> 0 then
      Far := Abs(Across) + 3 * Abs(Down)
    else
      Far := Abs(Down) + 3 * Abs(Across);
    if Far < Shortest then
    begin
      Shortest := Far;
      Best := Index;
    end;
  end;
  if Best >= 0 then
    FDesigner.Select([FDesigner.Scene.Items[Best].Name]);
end;

procedure TTyDesignCanvasFrame.HandleSurfaceKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if not Assigned(FDesigner) or (FDesigner.State <> tdsReady) then
    Exit;
  Shift := Shift * [ssShift, ssCtrl, ssAlt];
  if Assigned(FOnCommandKey) and FOnCommandKey(Key, Shift) then
  begin
    Key := 0;
    Exit;
  end;
  case Key of
    VK_ESCAPE:
      if FGesture in [tcgMove, tcgSize, tcgBand, tcgCreate] then
        CancelGesture
      else if FArmedClass <> '' then
        Arm('', False)
      else if FOrdering then
        StopOrdering
      else
        FDesigner.SelectParent;
    VK_TAB:
      if Shift = [ssShift] then
        FDesigner.SelectNext(tdtBackward)
      else if Shift = [] then
        FDesigner.SelectNext(tdtForward)
      else
        Exit;
    VK_LEFT: Nudge(-1, 0, Shift);
    VK_RIGHT: Nudge(1, 0, Shift);
    VK_UP: Nudge(0, -1, Shift);
    VK_DOWN: Nudge(0, 1, Shift);
    VK_PRIOR:
      if Shift = [ssCtrl] then
        FDesigner.Reorder('forward')
      else
        Exit;
    VK_NEXT:
      if Shift = [ssCtrl] then
        FDesigner.Reorder('backward')
      else
        Exit;
    VK_HOME:
      if Shift = [ssCtrl] then
        FDesigner.Reorder('front')
      else
        Exit;
    VK_END:
      if Shift = [ssCtrl] then
        FDesigner.Reorder('back')
      else
        Exit;
  else
    Exit;
  end;
  Key := 0;
end;

procedure TTyDesignCanvasFrame.StartOrdering;
begin
  if not Assigned(FDesigner) or not FDesigner.CanChange then
    Exit;
  Arm('', False);
  FOrdering := True;
  FOrder := nil;
  FOrderParent := '';
  CanvasSurface.Invalidate;
end;

procedure TTyDesignCanvasFrame.StopOrdering;
begin
  if not FOrdering then
    Exit;
  FOrdering := False;
  FOrder := nil;
  CanvasSurface.Cursor := crDefault;
  CanvasSurface.Invalidate;
end;

procedure TTyDesignCanvasFrame.OrderClick(const AName: string);
var
  Index: Integer;
  Item: TTyDesignSceneItem;
  Named: string;
  Rest: TStringArray;
begin
  Index := DesignSceneIndexOf(FDesigner.Scene, AName);
  if (Index < 0) or (FDesigner.Scene.Items[Index].TabOrder < 0) then
  begin
    StopOrdering;
    Exit;
  end;
  Item := FDesigner.Scene.Items[Index];
  if not SameText(Item.ParentName, FOrderParent) then
  begin
    FOrderParent := Item.ParentName;
    FOrder := nil;
  end;
  for Named in FOrder do
    if SameText(Named, AName) then
      Exit;
  FOrder := Concat(FOrder, [AName]);
  Rest := Copy(FOrder);
  while True do
  begin
    Index := DesignSceneNextTab(FDesigner.Scene, FOrderParent, Rest);
    if Index < 0 then
      Break;
    Rest := Concat(Rest, [FDesigner.Scene.Items[Index].Name]);
  end;
  FDesigner.SetTabOrder(Rest);
end;

procedure TTyDesignCanvasFrame.BuildGrid;
var
  Bounds: TRect;
  Dots: TBGRAPixel;

  procedure PutDots(const AArea: TRect; AContainer: Boolean);
  var
    Area: TRect;
    Step, X, Y: Integer;
  begin
    Area := AArea;
    if not IntersectRect(Area, AArea, Rect(0, 0, FGrid.Width,
      FGrid.Height)) then
      Exit;
    FGrid.FillRect(Area, BGRAPixelTransparent, dmSet);
    if not AContainer then
      Exit;
    Step := FOptions.GridSize;
    Y := AArea.Top + Step;
    while Y < AArea.Bottom do
    begin
      X := AArea.Left + Step;
      while X < AArea.Right do
      begin
        if (X >= 0) and (Y >= 0) and (X < FGrid.Width) and
          (Y < FGrid.Height) then
          FGrid.SetPixel(X, Y, Dots);
        Inc(X, Step);
      end;
      Inc(Y, Step);
    end;
  end;

  procedure PutChildren(const AParent: string);
  var
    Count, Index, Other, Swap: Integer;
    Inner: array of Integer;
  begin
    Inner := nil;
    for Index := 0 to High(FDesigner.Scene.Items) do
      if FDesigner.Scene.Items[Index].IsControl and
        FDesigner.Scene.Items[Index].Visible and
        SameText(FDesigner.Scene.Items[Index].ParentName, AParent) then
        Inner := Concat(Inner, [Index]);
    Count := Length(Inner);
    for Index := 1 to Count - 1 do
      for Other := Index downto 1 do
        if FDesigner.Scene.Items[Inner[Other]].Z <
          FDesigner.Scene.Items[Inner[Other - 1]].Z then
        begin
          Swap := Inner[Other];
          Inner[Other] := Inner[Other - 1];
          Inner[Other - 1] := Swap;
        end;
    for Index := 0 to Count - 1 do
    begin
      with FDesigner.Scene.Items[Inner[Index]] do
      begin
        PutDots(Rect(X, Y, X + Width, Y + Height), Container and
          not Inline_);
        PutChildren(Name);
      end;
    end;
  end;

begin
  FGridStale := False;
  FreeAndNil(FGrid);
  if not FOptions.ShowGrid or not Assigned(FPicture) then
    Exit;
  FGrid := TBGRABitmap.Create(FPicture.Width, FPicture.Height,
    BGRAPixelTransparent);
  Dots := BGRA(128, 128, 128, 150);
  Bounds := Rect(0, 0, FGrid.Width, FGrid.Height);
  PutDots(Bounds, True);
  PutChildren(FDesigner.Scene.RootName);
end;

procedure TTyDesignCanvasFrame.PaintBadge(APainter: TTyPainter; AX,
  AY: Integer; const AText: string);
var
  Area: TRect;
  Extent: TSize;
  Font_: string;
begin
  Font_ := CanvasSurface.Font.Name;
  if (Font_ = 'default') or (Font_ = '') then
    Font_ := 'Segoe UI';
  Extent := APainter.MeasureText(AText, Font_, 9, 400);
  Area := Bounds(AX, AY, Extent.cx + 10, Extent.cy + 4);
  if Area.Right > CanvasSurface.Width then
    Types.OffsetRect(Area, CanvasSurface.Width - Area.Right, 0);
  if Area.Bottom > CanvasSurface.Height then
    Types.OffsetRect(Area, 0, CanvasSurface.Height - Area.Bottom);
  APainter.Bitmap.FillRect(Area, BGRA($20, $20, $20, 230),
    dmDrawWithTransparency);
  APainter.DrawText(Area, AText, Font_, 9, 400, TyRGB(255, 255, 255),
    taCenter, tlCenter, False);
end;

procedure TTyDesignCanvasFrame.ReadMenuBar;
var
  Index: Integer;
begin
  FMenuBar := nil;
  FMenuBarHeight := 0;
  if FDesigner.Scene.MenuName = '' then
    Exit;
  FMenuBarHeight := MenuBarSize;
  for Index := 0 to High(FDesigner.Scene.Items) do
    with FDesigner.Scene.Items[Index] do
      if IsMenuItem and SameText(ParentName, FDesigner.Scene.MenuName) then
      begin
        if Z >= Length(FMenuBar) then
          SetLength(FMenuBar, Z + 1);
        FMenuBar[Z].Name := Name;
        FMenuBar[Z].Caption := StringReplace(Text, '&', '', []);
      end;
end;

procedure TTyDesignCanvasFrame.PaintMenuBar(APainter: TTyPainter);
var
  Area: TRect;
  Extent: TSize;
  Index, Left_: Integer;
begin
  if FMenuBarHeight = 0 then
    Exit;
  Area := Types.Bounds(FContentOrigin.X, FContentOrigin.Y - FMenuBarHeight,
    FDesigner.Scene.Width, FMenuBarHeight);
  APainter.Bitmap.FillRect(Area, BGRA(250, 250, 250), dmSet);
  Left_ := Area.Left;
  for Index := 0 to High(FMenuBar) do
  begin
    Extent := APainter.MeasureText(FMenuBar[Index].Caption, MenuBarFont, 9,
      400);
    FMenuBar[Index].Area := Types.Bounds(Left_, Area.Top, Extent.cx + 16,
      FMenuBarHeight);
    if FDesigner.IsSelected(FMenuBar[Index].Name) then
      APainter.Bitmap.FillRect(FMenuBar[Index].Area, Ink('--accent', 60),
        dmDrawWithTransparency);
    APainter.DrawText(FMenuBar[Index].Area, FMenuBar[Index].Caption,
      MenuBarFont, 9, 400, TyRGB(30, 30, 30), taCenter, tlCenter, False);
    Inc(Left_, Extent.cx + 16);
  end;
  if FDesigner.IsSelected(FDesigner.Scene.MenuName) then
    APainter.Bitmap.Rectangle(Area, Ink('--accent'), dmSet);
end;

function TTyDesignCanvasFrame.MenuBarHit(AX, AY: Integer): string;
var
  Index: Integer;
begin
  Result := '';
  if (FMenuBarHeight = 0) or (AY >= FContentOrigin.Y) or
    (AY < FContentOrigin.Y - FMenuBarHeight) or (AX < FContentOrigin.X) or
    (AX >= FContentOrigin.X + FDesigner.Scene.Width) then
    Exit;
  for Index := 0 to High(FMenuBar) do
    if (AX >= FMenuBar[Index].Area.Left) and
      (AX < FMenuBar[Index].Area.Right) then
      Exit(FMenuBar[Index].Name);
  Result := FDesigner.Scene.MenuName;
end;

procedure TTyDesignCanvasFrame.PaintIcons(APainter: TTyPainter);
var
  Area: TRect;
  Index: Integer;
begin
  if not FOptions.ShowIcons then
    Exit;
  for Index := 0 to High(FDesigner.Scene.Items) do
    with FDesigner.Scene.Items[Index] do
    begin
      if not IsIcon then
        Continue;
      Area := Types.Bounds(X + FContentOrigin.X, Y + FContentOrigin.Y,
        DesignSceneIconSize, DesignSceneIconSize);
      APainter.Bitmap.FillRect(Area, BGRA(245, 245, 245), dmSet);
      APainter.Bitmap.Rectangle(Area, BGRA(150, 150, 150), dmSet);
      if Assigned(FIcons) then
        FIcons.PaintAt(APainter.Bitmap, ClassName, Area.Left +
          (DesignSceneIconSize - FIcons.Size) div 2, Area.Top +
          (DesignSceneIconSize - FIcons.Size) div 2);
    end;
end;

procedure TTyDesignCanvasFrame.PaintSelection(APainter: TTyPainter);
var
  Accent, Muted, Shade: TBGRAPixel;
  Bounds: TRect;
  Corner: TPoint;
  Index: Integer;
  Named: string;
begin
  Accent := Ink('--accent');
  Muted := BGRA(128, 128, 128);
  for Index := High(FDesigner.Selection) downto 0 do
  begin
    Named := FDesigner.Selection[Index];
    if not DesignSceneBounds(FDesigner.Scene, Named, Bounds) then
      Continue;
    Types.OffsetRect(Bounds, FContentOrigin.X, FContentOrigin.Y);
    Shade := Accent;
    if Index > 0 then
      Shade := Muted;
    APainter.Bitmap.Rectangle(Bounds, Shade, dmSet);
    if FGesture in [tcgMove, tcgSize] then
      Continue;
    for Corner in HandlePoints(Bounds) do
    begin
      APainter.Bitmap.FillRect(Corner.X - HandleSize div 2,
        Corner.Y - HandleSize div 2, Corner.X + HandleSize div 2 + 1,
        Corner.Y + HandleSize div 2 + 1, Shade, dmSet);
      if Length(FDesigner.Selection) = 1 then
        APainter.Bitmap.FillRect(Corner.X - HandleSize div 2 + 1,
          Corner.Y - HandleSize div 2 + 1, Corner.X + HandleSize div 2,
          Corner.Y + HandleSize div 2, BGRAWhite, dmSet);
    end;
  end;
end;

procedure TTyDesignCanvasFrame.PaintGesture(APainter: TTyPainter);
var
  Accent, Line: TBGRAPixel;
  Area, Bounds: TRect;
  Guide: TTyGuide;
  Index: Integer;
begin
  Accent := Ink('--accent');
  if (FGesture = tcgMove) or ((FGesture = tcgNone) and
    (Length(FGhosts) > 0)) then
  begin
    Bounds := FStartBounds;
    if FGesture = tcgMove then
      Bounds := GestureBounds;
    for Index := 0 to High(FGhosts) do
    begin
      Area := FGhosts[Index].Target;
      if FGesture = tcgMove then
      begin
        Area := FGhosts[Index].Source;
        Types.OffsetRect(Area, Bounds.Left - FStartBounds.Left,
          Bounds.Top - FStartBounds.Top);
      end;
      Types.OffsetRect(Area, FContentOrigin.X, FContentOrigin.Y);
      if Assigned(FPicture) then
        APainter.Bitmap.PutImagePart(Area.Left, Area.Top, FPicture,
          FGhosts[Index].Source, dmDrawWithTransparency, 200);
      APainter.Bitmap.Rectangle(Area, Accent, dmSet);
    end;
  end;
  if FGesture = tcgSize then
  begin
    Area := GestureBounds;
    Types.OffsetRect(Area, FContentOrigin.X, FContentOrigin.Y);
    APainter.Bitmap.Rectangle(Area, Accent, dmSet);
  end;
  if FGesture in [tcgBand, tcgCreate] then
  begin
    Area := BandRect;
    Types.OffsetRect(Area, FContentOrigin.X, FContentOrigin.Y);
    if (Area.Width > 0) and (Area.Height > 0) then
    begin
      APainter.Bitmap.FillRect(Area, Ink('--accent', 40),
        dmDrawWithTransparency);
      APainter.Bitmap.Rectangle(Area, Accent, dmSet);
    end;
  end;
  Line := BGRA(230, 60, 140);
  for Guide in FGuides do
    if Guide.Vertical then
      APainter.Bitmap.DrawVertLine(Guide.Position + FContentOrigin.X,
        Guide.FromPlace + FContentOrigin.Y, Guide.ToPlace + FContentOrigin.Y,
        Line)
    else
      APainter.Bitmap.DrawHorizLine(Guide.FromPlace + FContentOrigin.X,
        Guide.Position + FContentOrigin.Y, Guide.ToPlace + FContentOrigin.X,
        Line);
  if FGesture in [tcgMove, tcgSize, tcgCreate] then
    PaintBadge(APainter, FNow.X + FContentOrigin.X + 14,
      FNow.Y + FContentOrigin.Y + 18, GestureText);
end;

procedure TTyDesignCanvasFrame.PaintOrder(APainter: TTyPainter);
var
  Index: Integer;
begin
  for Index := 0 to High(FDesigner.Scene.Items) do
    with FDesigner.Scene.Items[Index] do
      if IsControl and Visible and (TabOrder >= 0) and
        (Pos('.', Name) = 0) then
        PaintBadge(APainter, X + FContentOrigin.X, Y + FContentOrigin.Y,
          IntToStr(TabOrder));
end;

procedure TTyDesignCanvasFrame.HandlePaintSurface(Sender: TObject;
  APainter: TTyPainter; const AContent: TRect);
begin
  FContentOrigin := Point(AContent.Left + DesignCanvasMargin,
    AContent.Top + DesignCanvasMargin + FMenuBarHeight);
  if not Assigned(FDesigner) or PreparingLabel.Visible then
    Exit;
  if Assigned(FPicture) then
  begin
    APainter.Bitmap.PutImage(FContentOrigin.X, FContentOrigin.Y, FPicture,
      dmSet);
    if FGridStale then
      BuildGrid;
    if Assigned(FGrid) then
      APainter.Bitmap.PutImage(FContentOrigin.X, FContentOrigin.Y, FGrid,
        dmDrawWithTransparency);
  end
  else if FDesigner.State = tdsReady then
    PaintBadge(APainter, FContentOrigin.X, FContentOrigin.Y,
      DesignCanvasNoWindow);
  if FDesigner.State <> tdsReady then
    Exit;
  PaintMenuBar(APainter);
  PaintIcons(APainter);
  PaintGesture(APainter);
  if FOrdering then
    PaintOrder(APainter)
  else
    PaintSelection(APainter);
end;

end.
