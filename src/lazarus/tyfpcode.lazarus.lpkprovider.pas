unit tyfpcode.lazarus.lpkprovider;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.package;

type
  TTyLpkProvider = class
  public
    class function TryOpen(const APath: string; out APackage: TTyPackage;
      out AErrorReason: string): Boolean; static;
  end;

implementation

uses
  laz2_DOM, tyfpcode.lazarus.lpifile;

function ChildElement(AParent: TDOMNode; const AName: string): TDOMElement;
var
  Node: TDOMNode;
begin
  Result := nil;
  if not Assigned(AParent) then
    Exit;
  Node := AParent.FirstChild;
  while Assigned(Node) do
  begin
    if (Node.NodeType = ELEMENT_NODE) and (Node.NodeName = AName) then
      Exit(TDOMElement(Node));
    Node := Node.NextSibling;
  end;
end;

function AttributeText(AElement: TDOMElement; const AName: string): string;
begin
  Result := '';
  if Assigned(AElement) then
    Result := AElement.GetAttribute(AName);
end;

function ChildValue(AParent: TDOMNode; const AChildName: string): string;
begin
  Result := AttributeText(ChildElement(AParent, AChildName), 'Value');
end;

function DeclaredCount(AElement: TDOMElement): Integer;
begin
  Result := StrToIntDef(AttributeText(AElement, 'Count'), 0);
end;

function DeclaresCount(AElement: TDOMElement): Boolean;
begin
  Result := Assigned(AElement) and AElement.hasAttribute('Count');
end;

function NameIsListItem(const ANodeName, APrefix: string): Boolean;
var
  Position: Integer;
begin
  Result := False;
  if Length(ANodeName) < Length(APrefix) then
    Exit;
  if Copy(ANodeName, 1, Length(APrefix)) <> APrefix then
    Exit;
  for Position := Length(APrefix) + 1 to Length(ANodeName) do
    if not (ANodeName[Position] in ['0'..'9']) then
      Exit;
  Result := True;
end;

function ListItemAt(AContainer: TDOMElement; const APrefix: string;
  AOrdinal: Integer): TDOMElement;
var
  Node: TDOMNode;
  Seen: Integer;
begin
  Result := nil;
  if not Assigned(AContainer) then
    Exit;
  Seen := 0;
  Node := AContainer.FirstChild;
  while Assigned(Node) do
  begin
    if (Node.NodeType = ELEMENT_NODE) and
      NameIsListItem(Node.NodeName, APrefix) then
    begin
      if Seen = AOrdinal then
        Exit(TDOMElement(Node));
      Inc(Seen);
    end;
    Node := Node.NextSibling;
  end;
end;

function ListItemCount(AContainer: TDOMElement;
  const APrefix: string): Integer;
var
  Node: TDOMNode;
begin
  if DeclaresCount(AContainer) then
    Exit(DeclaredCount(AContainer));
  Result := 0;
  if not Assigned(AContainer) then
    Exit;
  Node := AContainer.FirstChild;
  while Assigned(Node) do
  begin
    if (Node.NodeType = ELEMENT_NODE) and
      NameIsListItem(Node.NodeName, APrefix) then
      Inc(Result);
    Node := Node.NextSibling;
  end;
end;

function ListItem(AContainer: TDOMElement; const APrefix: string;
  AOrdinal, AFirstDeclaredIndex: Integer): TDOMElement;
begin
  if DeclaresCount(AContainer) then
    Result := ChildElement(AContainer,
      APrefix + IntToStr(AOrdinal + AFirstDeclaredIndex))
  else
    Result := ListItemAt(AContainer, APrefix, AOrdinal);
end;

function ResolvedAgainst(const ARoot, ADeclared: string): string;
begin
  Result := ExpandFileName(IncludeTrailingPathDelimiter(ARoot) +
    SetDirSeparators(ADeclared));
end;

procedure PackageFiles(APackage: TTyPackage; APackageElement: TDOMElement);
var
  Container: TDOMElement;
  Declared: string;
  Index: Integer;
  ItemElement: TDOMElement;
  Resolved: string;
begin
  Container := ChildElement(APackageElement, 'Files');
  for Index := 0 to ListItemCount(Container, 'Item') - 1 do
  begin
    ItemElement := ListItem(Container, 'Item', Index, 1);
    if not Assigned(ItemElement) then
      Continue;
    Declared := ChildValue(ItemElement, 'Filename');
    if Declared = '' then
      Continue;
    Resolved := ResolvedAgainst(APackage.Root, Declared);
    APackage.AddFile(Resolved, ChildValue(ItemElement, 'UnitName'),
      FileExists(Resolved));
  end;
end;

procedure PackageRequires(APackage: TTyPackage; APackageElement: TDOMElement);
var
  Container: TDOMElement;
  Index: Integer;
  ItemElement: TDOMElement;
  RequiredName: string;
begin
  Container := ChildElement(APackageElement, 'RequiredPkgs');
  for Index := 0 to ListItemCount(Container, 'Item') - 1 do
  begin
    ItemElement := ListItem(Container, 'Item', Index, 1);
    if not Assigned(ItemElement) then
      Continue;
    RequiredName := ChildValue(ItemElement, 'PackageName');
    if RequiredName <> '' then
      APackage.AddRequired(RequiredName);
  end;
end;

class function TTyLpkProvider.TryOpen(const APath: string;
  out APackage: TTyPackage; out AErrorReason: string): Boolean;
var
  LpkFile: TTyLpiFile;
  PackageElement: TDOMElement;
  Root: string;
begin
  APackage := nil;
  AErrorReason := '';
  Result := False;
  LpkFile := TTyLpiFile.Create;
  try
    if not LpkFile.LoadFromFile(APath) then
    begin
      AErrorReason := LpkFile.ErrorReason;
      Exit(False);
    end;
    PackageElement := ChildElement(LpkFile.Document.DocumentElement,
      'Package');
    if not Assigned(PackageElement) then
    begin
      AErrorReason := 'The package file has no Package element: ' +
        LpkFile.Path;
      Exit(False);
    end;
    Root := ExcludeTrailingPathDelimiter(ExtractFilePath(LpkFile.Path));
    APackage := TTyPackage.Create(LpkFile.Path, Root,
      LpkFile.OriginalBytes);
    APackage.SetName(ChildValue(PackageElement, 'Name'));
    APackage.SetPackageKind(ChildValue(PackageElement, 'Type'));
    PackageFiles(APackage, PackageElement);
    PackageRequires(APackage, PackageElement);
  finally
    LpkFile.Free;
  end;
  Result := True;
end;

end.
