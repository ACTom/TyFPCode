unit tyfpcode.designerhost.images;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  DesignIconSize = 24;

procedure LoadLazarusImages(const ALazarusFolder: string);
function LazarusFolderFrom(const AGiven: string): string;
function WriteComponentIcon(AClass: TClass; ATarget: TStream): Boolean;
procedure AppendSmallIcons(AIcons: TStream; ACount, ASize: Integer);

implementation

uses
  Windows, Graphics, IntfGraphics, GraphType, FPImage, LResources,
  LazFileUtils, ImgList, IDEImagesIntf, resource, resreader;

function LazarusFolderFrom(const AGiven: string): string;
var
  Tool: string;

  function Holds(const AFolder: string): Boolean;
  begin
    Result := (AFolder <> '') and FileExists(AppendPathDelim(AFolder) +
      'images' + PathDelim + 'components_images.res');
  end;

begin
  if Holds(AGiven) then
    Exit(AppendPathDelim(AGiven));
  Tool := SysUtils.GetEnvironmentVariable('TYFPCODE_LAZBUILD');
  if Holds(ExtractFilePath(Tool)) then
    Exit(ExtractFilePath(Tool));
  Tool := FileSearch('lazbuild.exe', SysUtils.GetEnvironmentVariable('PATH'));
  if Holds(ExtractFilePath(Tool)) then
    Exit(ExtractFilePath(Tool));
  Result := '';
end;

procedure AddImages(const APath: string);
var
  Data: string;
  Images: TResources;
  Index: Integer;
  Item: TAbstractResource;
  Reader: TResResourceReader;
begin
  if not FileExists(APath) then
    Exit;
  Images := TResources.Create;
  Reader := TResResourceReader.Create;
  try
    Images.LoadFromFile(APath, Reader);
    for Index := 0 to Integer(Images.Count) - 1 do
    begin
      Item := Images[Index];
      if (Item.Name.DescType <> dtName) or (Item.RawData.Size = 0) then
        Continue;
      SetLength(Data, Item.RawData.Size);
      Item.RawData.Position := 0;
      Item.RawData.ReadBuffer(Data[1], Length(Data));
      if LazarusResources.Find(string(Item.Name.Name)) = nil then
        LazarusResources.Add(string(Item.Name.Name), 'PNG', Data);
    end;
  finally
    Reader.Free;
    Images.Free;
  end;
end;

procedure LoadLazarusImages(const ALazarusFolder: string);
begin
  IDEImages.Images_12.MissingResources := gmrIgnoreAll;
  IDEImages.Images_16.MissingResources := gmrIgnoreAll;
  IDEImages.Images_24.MissingResources := gmrIgnoreAll;
  if ALazarusFolder = '' then
    Exit;
  AddImages(ALazarusFolder + 'images' + PathDelim + 'components_images.res');
  AddImages(ALazarusFolder + 'images' + PathDelim + 'laz_images.res');
end;

function FindIcon(AClass: TClass): TCustomBitmap;
var
  Current: TClass;
begin
  Current := AClass;
  while Assigned(Current) and (Current <> TComponent) and
    (Current <> TObject) do
  begin
    Result := GetDefaultGlyph(Current.ClassName, 100, True);
    if Assigned(Result) then
      Exit;
    Current := Current.ClassParent;
  end;
  Result := GetDefaultGlyph('tcomponent', 100, True);
  if not Assigned(Result) then
    Result := GetDefaultGlyph('pkg_component', 100, True);
end;

procedure AppendSmallIcons(AIcons: TStream; ACount, ASize: Integer);
type
  TStrip = array of LongWord;
var
  Alpha, Channel, Row, Share, SourceX, SourceY, Total, X, Y: Integer;
  Large, Small: TStrip;
  Pixel: LongWord;
  Sums: array[0..3] of Integer;

  function Overlap(ASource, ATarget: Integer): Integer;
  var
    First, Last: Integer;
  begin
    First := ATarget * DesignIconSize;
    Last := First + DesignIconSize;
    if ASource * ASize > First then
      First := ASource * ASize;
    if (ASource + 1) * ASize < Last then
      Last := (ASource + 1) * ASize;
    Result := Last - First;
  end;

begin
  Large := nil;
  Small := nil;
  SetLength(Large, ACount * DesignIconSize * DesignIconSize);
  SetLength(Small, ACount * ASize * ASize);
  if ACount = 0 then
    Exit;
  AIcons.Position := 0;
  AIcons.ReadBuffer(Large[0], Length(Large) * SizeOf(LongWord));
  for Row := 0 to ACount * ASize - 1 do
    for X := 0 to ASize - 1 do
    begin
      FillChar(Sums, SizeOf(Sums), 0);
      Total := 0;
      Y := Row mod ASize;
      for SourceY := Y * DesignIconSize div ASize to
        ((Y + 1) * DesignIconSize - 1) div ASize do
        for SourceX := X * DesignIconSize div ASize to
          ((X + 1) * DesignIconSize - 1) div ASize do
        begin
          Share := Overlap(SourceX, X) * Overlap(SourceY, Y);
          Pixel := Large[((Row div ASize) * DesignIconSize + SourceY) *
            DesignIconSize + SourceX];
          Alpha := Integer(Pixel shr 24);
          Inc(Total, Share);
          Inc(Sums[3], Share * Alpha);
          for Channel := 0 to 2 do
            Inc(Sums[Channel], Share * Alpha *
              Integer((Pixel shr (8 * Channel)) and $FF) div 255);
        end;
      if Sums[3] = 0 then
        Continue;
      Pixel := LongWord((Sums[3] + Total div 2) div Total) shl 24;
      for Channel := 0 to 2 do
      begin
        Alpha := Int64(Sums[Channel]) * 255 div Sums[3];
        if Alpha > 255 then
          Alpha := 255;
        Pixel := Pixel or (LongWord(Alpha) shl (8 * Channel));
      end;
      Small[Row * ASize + X] := Pixel;
    end;
  AIcons.Position := AIcons.Size;
  AIcons.WriteBuffer(Small[0], Length(Small) * SizeOf(LongWord));
end;

function WriteComponentIcon(AClass: TClass; ATarget: TStream): Boolean;
var
  Color: TFPColor;
  Icon: TCustomBitmap;
  Image: TLazIntfImage;
  Left, Top, X, Y: Integer;
  Pixels: array[0..DesignIconSize - 1, 0..DesignIconSize - 1] of LongWord;
begin
  Result := False;
  FillChar(Pixels, SizeOf(Pixels), 0);
  Icon := FindIcon(AClass);
  if Assigned(Icon) then
    try
      Image := Icon.CreateIntfImage;
      try
        Left := (DesignIconSize - Image.Width) div 2;
        Top := (DesignIconSize - Image.Height) div 2;
        for Y := 0 to DesignIconSize - 1 do
          for X := 0 to DesignIconSize - 1 do
          begin
            if (X < Left) or (Y < Top) or (X - Left >= Image.Width) or
              (Y - Top >= Image.Height) then
              Continue;
            Color := Image.Colors[X - Left, Y - Top];
            if Icon.Masked and Image.Masked[X - Left, Y - Top] then
              Continue;
            Result := Result or (Color.Alpha > 0);
            Pixels[Y, X] := (LongWord(Color.Alpha shr 8) shl 24) or
              (LongWord(Color.Red shr 8) shl 16) or
              (LongWord(Color.Green shr 8) shl 8) or
              LongWord(Color.Blue shr 8);
          end;
      finally
        Image.Free;
      end;
    finally
      Icon.Free;
    end;
  if Result then
    ATarget.WriteBuffer(Pixels, SizeOf(Pixels));
end;

end.
