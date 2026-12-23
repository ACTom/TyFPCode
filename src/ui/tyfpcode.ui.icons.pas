unit tyfpcode.ui.icons;

{$mode objfpc}{$H+}

interface

uses
  Contnrs, tyControls.Icons.Lucide;

type
  TTyIconStore = class
  private
    FAdding: Boolean;
    FDepth: Integer;
    FImages: TTyLucideImageList;
    FIndexes: TFPDataHashTable;
  public
    constructor Create;
    destructor Destroy; override;
    procedure BeginUpdate;
    procedure EndUpdate;
    function IndexOf(const AIcon: string): Integer;
    property Images: TTyLucideImageList read FImages;
  end;

function TyFPCodeIcons: TTyIconStore;

implementation

uses
  SysUtils;

var
  SharedIcons: TTyIconStore = nil;

function TyFPCodeIcons: TTyIconStore;
begin
  if not Assigned(SharedIcons) then
    SharedIcons := TTyIconStore.Create;
  Result := SharedIcons;
end;

constructor TTyIconStore.Create;
begin
  inherited Create;
  FIndexes := TFPDataHashTable.Create;
  FImages := TTyLucideImageList.Create(nil);
  FImages.MultiResolution := False;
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
  FreeAndNil(SharedIcons);

end.
