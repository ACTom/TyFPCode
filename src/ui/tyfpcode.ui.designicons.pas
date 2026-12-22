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
    FLoaded: string;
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

constructor TTyDesignIcons.Create;
begin
  inherited Create;
  FIndexes := TFPDataHashTable.Create;
  FImages := TImageList.Create(nil);
  FSmallImages := TImageList.Create(nil);
  FSmallImages.Width := DesignSmallIconSize;
  FSmallImages.Height := DesignSmallIconSize;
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

function StripFrom(ASource: PByte; ASize, ACount: Integer): TBGRABitmap;
var
  Y: Integer;
begin
  Result := TBGRABitmap.Create(ASize, ASize * ACount);
  for Y := 0 to Result.Height - 1 do
  begin
    Move(ASource^, Result.ScanLine[Y]^, ASize * SizeOf(TBGRAPixel));
    Inc(ASource, ASize * SizeOf(TBGRAPixel));
  end;
  if TBGRAPixel_RGBAOrder then
    Result.SwapRedBlue;
  Result.InvalidateBitmap;
end;

procedure Fill(AList: TImageList; AStrip: TBGRABitmap; ACount: Integer);
begin
  AList.BeginUpdate;
  try
    AList.Clear;
    AList.Width := AStrip.Width;
    AList.Height := AStrip.Width;
    AList.AddSliced(AStrip.Bitmap, 1, ACount);
  finally
    AList.EndUpdate;
  end;
end;

function TTyDesignIcons.Load(const ACatalog: TTyDesignComponents): Boolean;
var
  Bytes: TMemoryStream;
  Index: Integer;
  Large: Int64;
  Small: TBGRABitmap;
begin
  Result := False;
  if (ACatalog.IconSize <= 0) or (ACatalog.IconCount <= 0) or
    (ACatalog.IconFile = FLoaded) then
    Exit;
  Bytes := TMemoryStream.Create;
  try
    try
      Bytes.LoadFromFile(ACatalog.IconFile);
    except
      on EStreamError do
        Exit;
    end;
    Large := Int64(ACatalog.IconSize) * ACatalog.IconSize * 4 *
      ACatalog.IconCount;
    if Bytes.Size <> Large + Int64(DesignSmallIconSize) *
      DesignSmallIconSize * 4 * ACatalog.IconCount then
      Exit;
    FSize := ACatalog.IconSize;
    FStrip.Free;
    FStrip := StripFrom(Bytes.Memory, FSize, ACatalog.IconCount);
    Fill(FImages, FStrip, ACatalog.IconCount);
    Small := StripFrom(PByte(Bytes.Memory) + Large, DesignSmallIconSize,
      ACatalog.IconCount);
    try
      Fill(FSmallImages, Small, ACatalog.IconCount);
    finally
      Small.Free;
    end;
  finally
    Bytes.Free;
  end;
  FIndexes.Clear;
  for Index := 0 to High(ACatalog.Items) do
    if not Assigned(FIndexes[UpperCase(ACatalog.Items[Index].ClassText)]) then
      FIndexes.Add(UpperCase(ACatalog.Items[Index].ClassText),
        Pointer(PtrUInt(ACatalog.Items[Index].Icon + 2)));
  FLoaded := ACatalog.IconFile;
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
