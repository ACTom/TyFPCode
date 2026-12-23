unit tyfpcode.ui.designcanvas;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Types, BGRABitmap, BGRABitmapTypes,
  tyControls.Alert, tyControls.ScrollBox, tyControls.PaintPanel,
  tyControls.TyLabel, tyControls.GearActivityIndicator,
  tyControls.Painter, tyControls.Frame, tyfpcode.design.scene;

type
  TTyDesignSelectEvent = procedure(Sender: TObject;
    const AName: string) of object;

  TTyDesignCanvasFrame = class(TTyFrame)
    StateAlert: TTyAlert;
    CanvasScroll: TTyScrollBox;
    CanvasSurface: TTyPaintPanel;
    PreparingGear: TTyGearActivityIndicator;
    PreparingLabel: TTyLabel;
  private
    FContentOrigin: TPoint;
    FOnSelect: TTyDesignSelectEvent;
    FPicture: TBGRABitmap;
    FScene: TTyDesignScene;
    FSelected: string;
    FStale: Boolean;
    procedure HandlePaintSurface(Sender: TObject; APainter: TTyPainter;
      const AContent: TRect);
    procedure HandleSurfaceMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HidePreparing;
    procedure PaintSelection(APainter: TTyPainter);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ShowPicture(const AFrame: TTyDesignFrame;
      out AReason: string): Boolean;
    procedure ShowScene(const AScene: TTyDesignScene);
    procedure ShowState(const AText: string; AType: TTyAlertType);
    procedure ShowPreparing(const AText: string);
    procedure HideState;
    procedure MarkStale;
    procedure Clear;
    procedure Select(const AName: string);
    function ClickAt(AX, AY: Integer): string;
    function HasPicture: Boolean;
    function PictureWidth: Integer;
    function PictureHeight: Integer;
    property Scene: TTyDesignScene read FScene;
    property Selected: string read FSelected;
    property Stale: Boolean read FStale;
    property OnSelect: TTyDesignSelectEvent read FOnSelect write FOnSelect;
  end;

resourcestring
  DesignCanvasStaleText = 'The last drawn frame is shown while the next one is prepared.';
  DesignCanvasPictureMissing = 'the frame file "%s" holds no picture of %d x %d pixels.';

implementation

{$R *.lfm}

const
  DesignCanvasMargin = 16;
  DesignHandleSize = 6;

constructor TTyDesignCanvasFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CanvasSurface.OnPaintSurface := @HandlePaintSurface;
  CanvasSurface.OnMouseDown := @HandleSurfaceMouseDown;
end;

destructor TTyDesignCanvasFrame.Destroy;
begin
  FPicture.Free;
  inherited Destroy;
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
  HidePreparing;
  CanvasSurface.SetBounds(0, 0, AFrame.Width + 2 * DesignCanvasMargin,
    AFrame.Height + 2 * DesignCanvasMargin);
  if StateAlert.Visible and (StateAlert.Message = DesignCanvasStaleText) then
    HideState;
  CanvasSurface.Invalidate;
  Result := True;
end;

procedure TTyDesignCanvasFrame.ShowScene(const AScene: TTyDesignScene);
var
  Bounds: TRect;
begin
  FScene := AScene;
  if (FSelected <> '') and not DesignSceneBounds(FScene, FSelected, Bounds) then
    FSelected := '';
  CanvasSurface.Invalidate;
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
  PreparingGear.Active := False;
  PreparingGear.Visible := False;
  PreparingLabel.Visible := False;
end;

procedure TTyDesignCanvasFrame.ShowState(const AText: string;
  AType: TTyAlertType);
begin
  HidePreparing;
  StateAlert.AlertType := AType;
  StateAlert.Message := AText;
  StateAlert.Visible := True;
end;

procedure TTyDesignCanvasFrame.HideState;
begin
  StateAlert.Visible := False;
end;

procedure TTyDesignCanvasFrame.MarkStale;
begin
  if not HasPicture then
    Exit;
  FStale := True;
  ShowState(DesignCanvasStaleText, atInfo);
end;

procedure TTyDesignCanvasFrame.Clear;
begin
  FreeAndNil(FPicture);
  HidePreparing;
  FScene := Default(TTyDesignScene);
  FSelected := '';
  FStale := False;
  CanvasSurface.Invalidate;
end;

procedure TTyDesignCanvasFrame.Select(const AName: string);
begin
  if FSelected = AName then
    Exit;
  FSelected := AName;
  CanvasSurface.Invalidate;
end;

function TTyDesignCanvasFrame.ClickAt(AX, AY: Integer): string;
begin
  Result := DesignSceneHit(FScene, AX, AY);
  if Result = '' then
    Exit;
  Select(Result);
  if Assigned(FOnSelect) then
    FOnSelect(Self, Result);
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

procedure TTyDesignCanvasFrame.PaintSelection(APainter: TTyPainter);
var
  Bounds: TRect;
  Corner: TPoint;
  Corners: array[0..7] of TPoint;
  Ink: TBGRAPixel;
  Index: Integer;
begin
  if (FSelected = '') or not DesignSceneBounds(FScene, FSelected, Bounds) then
    Exit;
  OffsetRect(Bounds, FContentOrigin.X, FContentOrigin.Y);
  Ink := BGRA($25, $63, $EB);
  APainter.Bitmap.Rectangle(Bounds, Ink, dmSet);
  Corners[0] := Bounds.TopLeft;
  Corners[1] := Point((Bounds.Left + Bounds.Right) div 2, Bounds.Top);
  Corners[2] := Point(Bounds.Right - 1, Bounds.Top);
  Corners[3] := Point(Bounds.Right - 1, (Bounds.Top + Bounds.Bottom) div 2);
  Corners[4] := Point(Bounds.Right - 1, Bounds.Bottom - 1);
  Corners[5] := Point((Bounds.Left + Bounds.Right) div 2, Bounds.Bottom - 1);
  Corners[6] := Point(Bounds.Left, Bounds.Bottom - 1);
  Corners[7] := Point(Bounds.Left, (Bounds.Top + Bounds.Bottom) div 2);
  for Index := 0 to High(Corners) do
  begin
    Corner := Corners[Index];
    APainter.Bitmap.FillRect(Corner.X - DesignHandleSize div 2,
      Corner.Y - DesignHandleSize div 2, Corner.X + DesignHandleSize div 2,
      Corner.Y + DesignHandleSize div 2, Ink, dmSet);
  end;
end;

procedure TTyDesignCanvasFrame.HandlePaintSurface(Sender: TObject;
  APainter: TTyPainter; const AContent: TRect);
begin
  FContentOrigin := Point(AContent.Left + DesignCanvasMargin,
    AContent.Top + DesignCanvasMargin);
  if Assigned(FPicture) then
    APainter.Bitmap.PutImage(FContentOrigin.X, FContentOrigin.Y, FPicture,
      dmSet);
  PaintSelection(APainter);
end;

procedure TTyDesignCanvasFrame.HandleSurfaceMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then
    Exit;
  ClickAt(X - FContentOrigin.X, Y - FContentOrigin.Y);
end;

end.
