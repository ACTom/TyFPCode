unit tyfpcode.design.catalog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDesignerCatalogEntry = record
    ClassName: string;
    Category: string;
    Kind: string;
    AllowedParents: string;
    DefaultWidth: Integer;
    DefaultHeight: Integer;
    Available: Boolean;
    UnavailableReason: string;
    PackageAction: string;
    UnitName: string;
    PackageId: string;
  end;

  TTyDesignerCatalog = class
  private
    FEntries: array of TTyDesignerCatalogEntry;
    function GetCount: Integer;
    function GetEntry(AIndex: Integer): TTyDesignerCatalogEntry;
  public
    constructor Create;
    function FindClass(const AClassName: string;
      out AEntry: TTyDesignerCatalogEntry): Boolean;
    function ActionForClass(const AClassName: string): string;
    function ResolvePlanFor(const AClassName: string;
      const AQueuedGenerations: array of string;
      const ALocalLpkPaths: array of string): string;
    function ValidateCreate(const AClassName: string;
      out AReason: string): Boolean;
    property Count: Integer read GetCount;
    property Entries[AIndex: Integer]: TTyDesignerCatalogEntry
      read GetEntry; default;
  end;

implementation

constructor TTyDesignerCatalog.Create;
begin
  inherited Create;
  SetLength(FEntries, 2);
  FEntries[0].ClassName := 'TATButton';
  FEntries[0].Category := 'TyControls';
  FEntries[0].Kind := 'visual';
  FEntries[0].AllowedParents := 'TTyForm';
  FEntries[0].DefaultWidth := 160;
  FEntries[0].DefaultHeight := 40;
  FEntries[0].Available := True;
  FEntries[0].UnitName := 'ATButtons';
  FEntries[0].PackageId := 'atflatcontrols';
  FEntries[1].ClassName := 'TATChart';
  FEntries[1].Category := 'TyControls';
  FEntries[1].Kind := 'visual';
  FEntries[1].AllowedParents := 'TTyForm';
  FEntries[1].DefaultWidth := 200;
  FEntries[1].DefaultHeight := 150;
  FEntries[1].Available := False;
  FEntries[1].UnavailableReason :=
    'the package atflatcontrols-charts is not installed';
  FEntries[1].PackageAction := 'Install the charts package in Package Center';
  FEntries[1].UnitName := 'ATChart';
  FEntries[1].PackageId := 'atflatcontrols-charts';
end;

function TTyDesignerCatalog.GetCount: Integer;
begin
  Result := Length(FEntries);
end;

function TTyDesignerCatalog.GetEntry(
  AIndex: Integer): TTyDesignerCatalogEntry;
begin
  if (AIndex >= 0) and (AIndex < Length(FEntries)) then
    Result := FEntries[AIndex]
  else
    Result := Default(TTyDesignerCatalogEntry);
end;

function TTyDesignerCatalog.FindClass(const AClassName: string;
  out AEntry: TTyDesignerCatalogEntry): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FEntries) do
    if FEntries[Index].ClassName = AClassName then
    begin
      AEntry := FEntries[Index];
      Exit(True);
    end;
  Result := False;
end;

function TTyDesignerCatalog.ActionForClass(
  const AClassName: string): string;
var
  Entry: TTyDesignerCatalogEntry;
begin
  if not FindClass(AClassName, Entry) then
    Exit('Add "' + AClassName +
      '" to the palette catalog or install its package');
  if Entry.Available then
    Exit('');
  Result := Entry.PackageAction;
end;

function TTyDesignerCatalog.ResolvePlanFor(const AClassName: string;
  const AQueuedGenerations: array of string;
  const ALocalLpkPaths: array of string): string;
var
  Index: Integer;
begin
  if Length(AQueuedGenerations) > 0 then
    Exit('Switch to the queued generation "' + AQueuedGenerations[0] +
      '" to resolve "' + AClassName + '"');
  if Length(ALocalLpkPaths) > 0 then
    Exit('Install "' + ALocalLpkPaths[0] + '" to resolve "' +
      AClassName + '"');
  for Index := 0 to High(FEntries) do
    if FEntries[Index].ClassName = AClassName then
      Exit(FEntries[Index].PackageAction);
  Result := 'Add "' + AClassName +
    '" to the palette catalog or install its package';
end;

function TTyDesignerCatalog.ValidateCreate(const AClassName: string;
  out AReason: string): Boolean;
var
  Entry: TTyDesignerCatalogEntry;
begin
  if not FindClass(AClassName, Entry) then
  begin
    AReason := 'the class "' + AClassName +
      '" is not in the palette catalog and was refused.';
    Exit(False);
  end;
  if not Entry.Available then
  begin
    AReason := 'the class "' + AClassName + '" is unavailable: ' +
      Entry.UnavailableReason + ' and was refused.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

end.
