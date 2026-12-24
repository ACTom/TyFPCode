unit tyfpcode.ui.icons;

{$mode objfpc}{$H+}

interface

uses
  Contnrs, tyControls.GlyphButtons, tyControls.Icons.Lucide;

const
  ListIconSize = 16;
  MenuIconSize = 14;
  ToolIconSize = 14;

type
  TTyIconStore = class
  private
    FAdding: Boolean;
    FDepth: Integer;
    FImages: TTyLucideImageList;
    FIndexes: TFPDataHashTable;
  public
    constructor Create(ASize: Integer = ListIconSize);
    destructor Destroy; override;
    procedure BeginUpdate;
    procedure EndUpdate;
    function IndexOf(const AIcon: string): Integer;
    property Images: TTyLucideImageList read FImages;
  end;

function TyFPCodeIcons: TTyIconStore;
function TyFPCodeMenuIcons: TTyIconStore;
procedure GiveToolIcon(AButton: TTySpeedButton; const AIcon: string);

implementation

uses
  SysUtils;

var
  SharedIcons: TTyIconStore = nil;
  SharedMenuIcons: TTyIconStore = nil;

function TyFPCodeIcons: TTyIconStore;
begin
  if not Assigned(SharedIcons) then
    SharedIcons := TTyIconStore.Create;
  Result := SharedIcons;
end;

function TyFPCodeMenuIcons: TTyIconStore;
begin
  if not Assigned(SharedMenuIcons) then
    SharedMenuIcons := TTyIconStore.Create(MenuIconSize);
  Result := SharedMenuIcons;
end;

procedure GiveToolIcon(AButton: TTySpeedButton; const AIcon: string);
begin
  AButton.IconFont := TyLucideFont;
  AButton.GlyphName := AIcon;
  AButton.GlyphSize := ToolIconSize;
end;

constructor TTyIconStore.Create(ASize: Integer);
begin
  inherited Create;
  FIndexes := TFPDataHashTable.Create;
  FImages := TTyLucideImageList.Create(nil);
  FImages.DefaultSize := ASize;
end;

destructor TTyIconStore.Destroy;
begin
  FImages.Free;
  FIndexes.Free;
  inherited Destroy;
end;

procedure TTyIconStore.BeginUpdate;
begin
  Inc(FDepth);
end;

procedure TTyIconStore.EndUpdate;
begin
  Dec(FDepth);
  if (FDepth > 0) or not FAdding then
    Exit;
  FAdding := False;
  FImages.Names.EndUpdate;
end;

function TTyIconStore.IndexOf(const AIcon: string): Integer;
var
  Known: Pointer;
begin
  if AIcon = '' then
    Exit(-1);
  Known := FIndexes[AIcon];
  if Assigned(Known) then
    Exit(Integer(PtrUInt(Known)) - 1);
  if (FDepth > 0) and not FAdding then
  begin
    FAdding := True;
    FImages.Names.BeginUpdate;
  end;
  Result := FImages.Names.Add(AIcon);
  FIndexes.Add(AIcon, Pointer(PtrUInt(Result + 1)));
end;

finalization
  FreeAndNil(SharedMenuIcons);
  FreeAndNil(SharedIcons);

end.
