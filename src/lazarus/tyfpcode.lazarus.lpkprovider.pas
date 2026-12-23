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

  TTyPackageLinks = class
  private
    FGlobal: TStringList;
    FUser: TStringList;
    FUserLastUsed: TStringList;
    procedure ReadGlobalLinks(const ALazarusDirectory: string);
    procedure ReadUserLinks(const AConfigDirectory: string);
  public
    constructor Create(const ALazarusDirectory, AConfigDirectory: string);
    destructor Destroy; override;
    function Locate(const AName: string): string;
    function Known: TStringArray;
  end;

function DefaultLazarusConfigDirectory: string;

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
  if ExtractFileDrive(SetDirSeparators(ADeclared)) <> '' then
    Exit(ExpandFileName(SetDirSeparators(ADeclared)));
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
      FileExists(Resolved),
      ChildValue(ItemElement, 'HasRegisterProc') = 'True');
  end;
end;

function PackageWidgetType: string;
begin
  {$IFDEF WINDOWS}
  Result := 'win32';
  {$ELSE}
  {$IFDEF DARWIN}
  Result := 'cocoa';
  {$ELSE}
  Result := 'gtk2';
  {$ENDIF}
  {$ENDIF}
end;

function ExpandedPackageMacros(const ADeclared: string;
  out AExpanded: string): Boolean;
var
  Close, Open: Integer;
  MacroName, Value: string;
begin
  AExpanded := ADeclared;
  repeat
    Open := Pos('$(', AExpanded);
    if Open = 0 then
      Exit(True);
    Close := Pos(')', Copy(AExpanded, Open, MaxInt));
    if Close = 0 then
      Exit(False);
    Close := Open + Close - 1;
    MacroName := LowerCase(Copy(AExpanded, Open + 2, Close - Open - 2));
    if MacroName = 'lclwidgettype' then
      Value := PackageWidgetType
    else if MacroName = 'targetos' then
      Value := LowerCase({$I %FPCTARGETOS%})
    else if MacroName = 'targetcpu' then
      Value := LowerCase({$I %FPCTARGETCPU%})
    else if MacroName = 'srcos' then
      {$IFDEF WINDOWS}
      Value := 'win'
      {$ELSE}
      Value := 'unix'
      {$ENDIF}
    else
      Exit(False);
    AExpanded := Copy(AExpanded, 1, Open - 1) + Value +
      Copy(AExpanded, Close + 1, MaxInt);
  until False;
end;

procedure PackageSearchPaths(APackage: TTyPackage;
  APackageElement: TDOMElement);
var
  Container: TDOMElement;

  procedure AddEach(const ADeclared: string; AAsInclude: Boolean);
  var
    Cut: Integer;
    Expanded, Piece, Rest: string;
  begin
    Rest := ADeclared;
    while Rest <> '' do
    begin
      Cut := Pos(';', Rest);
      if Cut = 0 then
      begin
        Piece := Rest;
        Rest := '';
      end
      else
      begin
        Piece := Copy(Rest, 1, Cut - 1);
        Delete(Rest, 1, Cut);
      end;
      Piece := Trim(Piece);
      if (Piece = '') or not ExpandedPackageMacros(Piece, Expanded) then
        Continue;
      if AAsInclude then
        APackage.AddIncludePath(ResolvedAgainst(APackage.Root, Expanded))
      else
        APackage.AddUnitPath(ResolvedAgainst(APackage.Root, Expanded));
    end;
  end;

begin
  Container := ChildElement(ChildElement(APackageElement, 'CompilerOptions'),
    'SearchPaths');
  if not Assigned(Container) then
    Exit;
  AddEach(ChildValue(Container, 'IncludeFiles'), True);
  AddEach(ChildValue(Container, 'OtherUnitFiles'), False);
end;

procedure PackageRequires(APackage: TTyPackage; APackageElement: TDOMElement);
var
  Container: TDOMElement;
  DefaultPath: string;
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
    if RequiredName = '' then
      Continue;
    DefaultPath := ChildValue(ItemElement, 'DefaultFilename');
    if DefaultPath <> '' then
      DefaultPath := ResolvedAgainst(APackage.Root, DefaultPath);
    APackage.AddRequired(RequiredName, DefaultPath);
  end;
end;

function DefaultLazarusConfigDirectory: string;
begin
  {$IFDEF WINDOWS}
  Result := GetEnvironmentVariable('LOCALAPPDATA');
  if Result <> '' then
    Result := IncludeTrailingPathDelimiter(Result) + 'lazarus';
  {$ELSE}
  Result := IncludeTrailingPathDelimiter(GetUserDir) + '.lazarus';
  {$ENDIF}
end;

constructor TTyPackageLinks.Create(const ALazarusDirectory,
  AConfigDirectory: string);
begin
  inherited Create;
  FGlobal := TStringList.Create;
  FUser := TStringList.Create;
  FUserLastUsed := TStringList.Create;
  if ALazarusDirectory <> '' then
    ReadGlobalLinks(ALazarusDirectory);
  if AConfigDirectory <> '' then
    ReadUserLinks(AConfigDirectory);
end;

destructor TTyPackageLinks.Destroy;
begin
  FUserLastUsed.Free;
  FUser.Free;
  FGlobal.Free;
  inherited Destroy;
end;

procedure TTyPackageLinks.ReadGlobalLinks(const ALazarusDirectory: string);
var
  Base, Folder, LinkName, Target: string;
  Cut: Integer;
  Found: TSearchRec;
  Lines: TStringList;
begin
  Folder := IncludeTrailingPathDelimiter(ALazarusDirectory) + 'packager' +
    PathDelim + 'globallinks' + PathDelim;
  if FindFirst(Folder + '*.lpl', faAnyFile, Found) <> 0 then
    Exit;
  Lines := TStringList.Create;
  try
    repeat
      Base := ChangeFileExt(Found.Name, '');
      Cut := LastDelimiter('-', Base);
      if Cut > 1 then
        LinkName := LowerCase(Copy(Base, 1, Cut - 1))
      else
        LinkName := LowerCase(Base);
      try
        Lines.LoadFromFile(Folder + Found.Name);
      except
        on E: Exception do
          Continue;
      end;
      if Lines.Count = 0 then
        Continue;
      Target := StringReplace(Trim(Lines[0]), '$(LazarusDir)',
        ExcludeTrailingPathDelimiter(ALazarusDirectory),
        [rfReplaceAll, rfIgnoreCase]);
      FGlobal.Values[LinkName] := ExpandFileName(SetDirSeparators(Target));
    until FindNext(Found) <> 0;
  finally
    FindClose(Found);
    Lines.Free;
  end;
end;

procedure TTyPackageLinks.ReadUserLinks(const AConfigDirectory: string);
var
  Container, ItemElement: TDOMElement;
  Index: Integer;
  LastUsed, LinkName, Target: string;
  LinksFile: TTyLpiFile;
begin
  LinksFile := TTyLpiFile.Create;
  try
    if not LinksFile.LoadFromFile(IncludeTrailingPathDelimiter(
      AConfigDirectory) + 'packagefiles.xml') then
      Exit;
    Container := ChildElement(LinksFile.Document.DocumentElement,
      'UserPkgLinks');
    for Index := 0 to ListItemCount(Container, 'Item') - 1 do
    begin
      ItemElement := ListItem(Container, 'Item', Index, 1);
      if not Assigned(ItemElement) then
        Continue;
      LinkName := LowerCase(ChildValue(ItemElement, 'Name'));
      Target := ChildValue(ItemElement, 'Filename');
      LastUsed := ChildValue(ItemElement, 'LastUsed');
      if (LinkName = '') or (Target = '') or not FileExists(Target) then
        Continue;
      if (FUser.IndexOfName(LinkName) >= 0) and
        (FUserLastUsed.Values[LinkName] >= LastUsed) then
        Continue;
      FUser.Values[LinkName] := ExpandFileName(Target);
      FUserLastUsed.Values[LinkName] := LastUsed;
    end;
  finally
    LinksFile.Free;
  end;
end;

function TTyPackageLinks.Known: TStringArray;
var
  Names: TStringList;

  procedure Take(ALinks: TStringList);
  var
    Index: Integer;
    Path: string;
  begin
    for Index := 0 to ALinks.Count - 1 do
    begin
      Path := Locate(ALinks.Names[Index]);
      if Path = '' then
        Continue;
      Path := ChangeFileExt(ExtractFileName(Path), '');
      if SameText(Path, ALinks.Names[Index]) then
        Names.Add(Path)
      else
        Names.Add(ALinks.Names[Index]);
    end;
  end;

begin
  Names := TStringList.Create;
  try
    Names.CaseSensitive := False;
    Names.Sorted := True;
    Names.Duplicates := dupIgnore;
    Take(FUser);
    Take(FGlobal);
    Result := Names.ToStringArray;
  finally
    Names.Free;
  end;
end;

function TTyPackageLinks.Locate(const AName: string): string;
begin
  Result := FUser.Values[LowerCase(AName)];
  if Result <> '' then
    Exit;
  Result := FGlobal.Values[LowerCase(AName)];
  if (Result <> '') and not FileExists(Result) then
    Result := '';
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
    PackageSearchPaths(APackage, PackageElement);
  finally
    LpkFile.Free;
  end;
  Result := True;
end;

end.
