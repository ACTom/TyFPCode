unit tyfpcode.ui.designicons;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Contnrs, BGRABitmap, BGRABitmapTypes,
  tyfpcode.design.details;

type
  TTyDesignIcons = class
  private
    FImages: TImageList;
    FIndexes: TFPDataHashTable;
    FSize: Integer;
    FSmallImages: TImageList;
    FStrip: TBGRABitmap;
  public
    constructor Create;
    destructor Destroy; override;
    function Load(const ACatalog: TTyDesignComponents): Boolean;
    function IndexOf(const AClassText: string): Integer;
    procedure PaintAt(ABitmap: TBGRABitmap; const AClassText: string; AX,
      AY: Integer);
    property Images: TImageList read FImages;
    property Size: Integer read FSize;
    property SmallImages: TImageList read FSmallImages;
  end;

implementation

uses
  Types;

const
  FrameClassText = 'TFrame';
  SmallSize = 16;

constructor TTyDesignIcons.Create;
begin
  inherited Create;
  FIndexes := TFPDataHashTable.Create;
  FImages := TImageList.Create(nil);
  FSmallImages := TImageList.Create(nil);
  FSmallImages.Width := SmallSize;
  FSmallImages.Height := SmallSize;
  FSize := 24;
  FImages.Width := FSize;
  FImages.Height := FSize;
end;

destructor TTyDesignIcons.Destroy;
begin
  FStrip.Free;
  FSmallImages.Free;
  FImages.Free;
  FIndexes.Free;
  inherited Destroy;
end;

function TTyDesignIcons.Load(const ACatalog: TTyDesignComponents): Boolean;
var
  Bytes: TMemoryStream;
  Index, Y: Integer;
  Small: TBGRABitmap;
  Source: PByte;
begin
  Result := False;
  if (ACatalog.IconSize <= 0) or (ACatalog.IconCount <= 0) then
    Exit;
  Bytes := TMemoryStream.Create;
  try
    try
      Bytes.LoadFromFile(ACatalog.IconFile);
    except
      on EStreamError do
        Exit;
    end;
    if Bytes.Size <> Int64(ACatalog.IconSize) * ACatalog.IconSize * 4 *
      ACatalog.IconCount then
      Exit;
    FSize := ACatalog.IconSize;
    FStrip.Free;
    FStrip := TBGRABitmap.Create(FSize, FSize * ACatalog.IconCount);
    Source := Bytes.Memory;
    for Y := 0 to FStrip.Height - 1 do
    begin
      Move(Source^, FStrip.ScanLine[Y]^, FSize * SizeOf(TBGRAPixel));
      Inc(Source, FSize * SizeOf(TBGRAPixel));
    end;
    if TBGRAPixel_RGBAOrder then
      FStrip.SwapRedBlue;
    FStrip.InvalidateBitmap;
  finally
    Bytes.Free;
  end;
  FImages.BeginUpdate;
  try
    FImages.Clear;
    FImages.Width := FSize;
    FImages.Height := FSize;
    FImages.AddSliced(FStrip.Bitmap, 1, ACatalog.IconCount);
  finally
    FImages.EndUpdate;
  end;
  FStrip.ResampleFilter := rfLinear;
  Small := FStrip.Resample(SmallSize, SmallSize * ACatalog.IconCount,
    rmFineResample);
  FSmallImages.BeginUpdate;
  try
    FSmallImages.Clear;
    FSmallImages.AddSliced(Small.Bitmap, 1, ACatalog.IconCount);
  finally
    FSmallImages.EndUpdate;
    Small.Free;
  end;
  FIndexes.Clear;
  for Index := 0 to High(ACatalog.Items) do
    if not Assigned(FIndexes[UpperCase(ACatalog.Items[Index].ClassText)]) then
      FIndexes.Add(UpperCase(ACatalog.Items[Index].ClassText),
        Pointer(PtrUInt(ACatalog.Items[Index].Icon + 2)));
  Result := True;
end;

function TTyDesignIcons.IndexOf(const AClassText: string): Integer;
var
  Known: Pointer;
begin
  Known := FIndexes[UpperCase(AClassText)];
  if not Assigned(Known) then
    Known := FIndexes[UpperCase(FrameClassText)];
  Result := -1;
  if Assigned(Known) then
    Result := Integer(PtrUInt(Known)) - 2;
end;

procedure TTyDesignIcons.PaintAt(ABitmap: TBGRABitmap;
  const AClassText: string; AX, AY: Integer);
var
  Icon: Integer;
begin
  Icon := IndexOf(AClassText);
  if (Icon < 0) or not Assigned(FStrip) then
    Exit;
  ABitmap.PutImagePart(AX, AY, FStrip, Types.Rect(0, Icon * FSize, FSize,
    (Icon + 1) * FSize), dmDrawWithTransparency);
end;

end.
