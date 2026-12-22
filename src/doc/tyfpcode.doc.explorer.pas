unit tyfpcode.doc.explorer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.protocol, tyfpcode.doc.symbolid,
  tyfpcode.doc.sources;

type
  TTyApiNodeKind = (akPackage, akUnit, akType, akMember);

  TTyApiNode = record
    Kind: TTyApiNodeKind;
    QualifiedName: string;
    ShortName: string;
    Signature: string;
    Visibility: string;
    BaseType: string;
    PackageId: string;
    PackageVersion: string;
    UnitName: string;
    UnitPath: string;
    DeclarationPath: string;
    DeclarationLine: Integer;
    DeclarationColumn: Integer;
    SourcePath: string;
    DocLink: string;
    Documentation: string;
    Example: string;
    HasDocumentation: Boolean;
    HasExample: Boolean;
  end;

  TTyApiNodes = array of TTyApiNode;

  TTyApiCommand = record
    Name: string;
    Enabled: Boolean;
    DisabledReason: string;
  end;

  TTyApiCommands = array of TTyApiCommand;

  TTyApiExplorer = class
  private
    FActiveSymbol: string;
    FActiveUnit: string;
    FDocExamples: array of string;
    FDocKeys: array of string;
    FDocSourceIds: array of string;
    FDocSymbols: array of string;
    FDocTexts: array of string;
    FFirstAtPlace: array of Integer;
    FIndexedNodes: Integer;
    FNextAtPlace: array of Integer;
    FNodes: TTyApiNodes;
    FPackageIds: array of string;
    FPackageRoots: array of string;
    FPackageVersions: array of string;
    FRevision: Int64;
    FVisitCounter: Integer;
    FVisitKeys: array of string;
    FVisitNames: array of string;
    FVisitOrders: array of Integer;
    function GetPackageVersion(const APackageId: string): string;
    function IndexOfDoc(const ASymbolName: string): Integer;
    function IndexOfNode(const AQualifiedName: string): Integer;
    function IndexOfNodeAt(const AQualifiedName, APath: string;
      ALine, AColumn: Integer): Integer;
    procedure IndexNewNodes;
    function IndexOfPackage(const APackageId: string): Integer;
    function IndexOfUnitNode(const APackageId,
      AUnitName: string): Integer;
    function IndexOfVisit(const AQualifiedName: string): Integer;
    function OutlineMatch(const AOutline: TTyLangItems;
      const APath: string; ALine, AColumn: Integer;
      out AItem: TTyLangItem): Boolean;
    function PackageForFile(const APath: string; out AId,
      AVersion: string): Boolean;
    function ParseTypedQuery(const AQuery: string;
      out AWantedKind: Integer; out ANeedle: string): Boolean;
    function QueryScore(const ANode: TTyApiNode;
      const ANeedle: string): Integer;
    function VisitOrderFor(const AQualifiedName: string): Integer;
    procedure ApplyDocumentation(var ANode: TTyApiNode);
    procedure EnsurePackageNode(const APackageId, APackageVersion,
      ARoot: string);
    procedure EnsureUnitNode(const APackageId, AUnitName,
      AUnitPath: string);
    procedure AppendTypeOrMember(const APackageId, APackageVersion,
      AUnitName, AUnitPath, AQualifiedName, ADetail, APath: string;
      ALine, AColumn: Integer);
  public
    constructor Create;
    procedure AddPackage(const APackageId, APackageVersion,
      ARoot: string);
    procedure AddUnitOutline(const APackageId, AUnitName,
      AUnitPath: string; const AOutline: TTyLangItems);
    procedure RefreshUnitOutline(const APackageId, AUnitName,
      AUnitPath: string; const AOutline: TTyLangItems);
    procedure IngestDefinition(const ACaretText: string;
      const ADefinition: TTyLangResponse; const AOutline: TTyLangItems);
    procedure RegisterDocumentation(const ASource: TTyDocSource;
      const ASymbolName, ADocumentation, AExample: string);
    procedure SetActiveContext(const AUnitName,
      AQualifiedName: string);
    procedure NoteVisit(const AQualifiedName: string);
    function NodeCount: Integer;
    function NodeAt(AIndex: Integer): TTyApiNode;
    function FindNode(const AQualifiedName: string;
      out ANode: TTyApiNode): Boolean;
    function FindNodes(const AQualifiedName: string): TTyApiNodes;
    function FindNodeAt(const AQualifiedName, APath: string;
      ALine, AColumn: Integer; out ANode: TTyApiNode): Boolean;
    function CommandsFor(const AQualifiedName: string;
      out ACommands: TTyApiCommands; out AError: string): Boolean;
    function Search(const AQuery: string): TTyApiNodes;
    property Revision: Int64 read FRevision;
  end;

function ApiNodeKindName(AKind: TTyApiNodeKind): string;

implementation

const
  ApiKindNames: array[TTyApiNodeKind] of string = ('package', 'unit',
    'type', 'member');
  PlaceBuckets = 4096;

function ApiNodeKindName(AKind: TTyApiNodeKind): string;
begin
  Result := ApiKindNames[AKind];
end;

function ExplorerShortName(const AQualifiedName: string): string;
var
  Dot: Integer;
begin
  Dot := Length(AQualifiedName);
  while (Dot > 0) and (AQualifiedName[Dot] <> '.') do
    Dec(Dot);
  Result := Copy(AQualifiedName, Dot + 1, MaxInt);
end;

function ExplorerContains(const AHaystack, ANeedle: string): Boolean;
begin
  Result := Pos(LowerCase(ANeedle), LowerCase(AHaystack)) > 0;
end;

function ExplorerStarts(const AHaystack, ANeedle: string): Boolean;
begin
  Result := Copy(LowerCase(AHaystack), 1, Length(ANeedle)) =
    LowerCase(ANeedle);
end;

function ExplorerKindOf(const ADetail: string): TTyApiNodeKind;
var
  SymbolKind: TTySymbolKind;
begin
  SymbolKind := SymbolKindFromOutlineDetail(ADetail);
  if SymbolKind = skUnit then
    Exit(akUnit);
  if SymbolKind = skType then
    Exit(akType);
  Result := akMember;
end;

function ExplorerSignatureOf(const AQualifiedName,
  ADetail: string): string;
var
  Short: string;
begin
  if ADetail = '' then
    Exit(AQualifiedName);
  Short := ExplorerShortName(AQualifiedName);
  if ExplorerContains(ADetail, Short) then
    Exit(ADetail);
  Result := ADetail + ' ' + AQualifiedName;
end;

function ExplorerVisibilityOf(const ADetail: string): string;
var
  Lowered: string;
begin
  Lowered := LowerCase(ADetail);
  if Pos('published', Lowered) > 0 then
    Exit('published');
  if Pos('protected', Lowered) > 0 then
    Exit('protected');
  if Pos('private', Lowered) > 0 then
    Exit('private');
  if Pos('public', Lowered) > 0 then
    Exit('public');
  Result := '';
end;

function ExplorerBaseOf(const ADetail: string): string;
var
  CloseAt, OpenAt: Integer;
begin
  OpenAt := Pos('(', ADetail);
  CloseAt := Pos(')', ADetail);
  if (OpenAt > 0) and (CloseAt > OpenAt) then
    Exit(Trim(Copy(ADetail, OpenAt + 1, CloseAt - OpenAt - 1)));
  Result := '';
end;

constructor TTyApiExplorer.Create;
begin
  inherited Create;
  FVisitCounter := 0;
end;

function TTyApiExplorer.GetPackageVersion(
  const APackageId: string): string;
var
  Slot: Integer;
begin
  Slot := IndexOfPackage(APackageId);
  if Slot < 0 then
    Exit('');
  Result := FPackageVersions[Slot];
end;

function TTyApiExplorer.IndexOfDoc(
  const ASymbolName: string): Integer;
var
  Index: Integer;
  Wanted: string;
begin
  Wanted := LowerCase(ASymbolName);
  for Index := 0 to High(FDocKeys) do
    if FDocKeys[Index] = Wanted then
      Exit(Index);
  Result := -1;
end;

function TTyApiExplorer.IndexOfNode(
  const AQualifiedName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FNodes) do
    if SameText(FNodes[Index].QualifiedName, AQualifiedName) then
      Exit(Index);
  Result := -1;
end;

function PlaceBucket(ALine, AColumn: Integer): Integer;
begin
  Result := (Int64(ALine) * 61 + AColumn) and (PlaceBuckets - 1);
end;

function TTyApiExplorer.IndexOfNodeAt(const AQualifiedName,
  APath: string; ALine, AColumn: Integer): Integer;
var
  Index: Integer;
begin
  IndexNewNodes;
  Result := -1;
  Index := FFirstAtPlace[PlaceBucket(ALine, AColumn)];
  while Index >= 0 do
  begin
    if (FNodes[Index].DeclarationLine = ALine) and
      (FNodes[Index].DeclarationColumn = AColumn) and
      SameText(FNodes[Index].QualifiedName, AQualifiedName) and
      SameFileName(FNodes[Index].DeclarationPath, APath) then
      Result := Index;
    Index := FNextAtPlace[Index];
  end;
end;

procedure TTyApiExplorer.IndexNewNodes;
var
  Bucket, Index: Integer;
begin
  if FIndexedNodes = 0 then
  begin
    SetLength(FFirstAtPlace, PlaceBuckets);
    for Bucket := 0 to High(FFirstAtPlace) do
      FFirstAtPlace[Bucket] := -1;
  end;
  if Length(FNextAtPlace) < Length(FNodes) then
    SetLength(FNextAtPlace, Length(FNodes) * 2);
  for Index := FIndexedNodes to High(FNodes) do
  begin
    Bucket := PlaceBucket(FNodes[Index].DeclarationLine,
      FNodes[Index].DeclarationColumn);
    FNextAtPlace[Index] := FFirstAtPlace[Bucket];
    FFirstAtPlace[Bucket] := Index;
  end;
  FIndexedNodes := Length(FNodes);
end;

function TTyApiExplorer.IndexOfPackage(
  const APackageId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FPackageIds) do
    if SameText(FPackageIds[Index], APackageId) then
      Exit(Index);
  Result := -1;
end;

function TTyApiExplorer.IndexOfUnitNode(const APackageId,
  AUnitName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FNodes) do
    if (FNodes[Index].Kind = akUnit) and
      SameText(FNodes[Index].PackageId, APackageId) and
      SameText(FNodes[Index].QualifiedName, AUnitName) then
      Exit(Index);
  Result := -1;
end;

function TTyApiExplorer.IndexOfVisit(
  const AQualifiedName: string): Integer;
var
  Index: Integer;
  Wanted: string;
begin
  Wanted := LowerCase(AQualifiedName);
  for Index := 0 to High(FVisitKeys) do
    if FVisitKeys[Index] = Wanted then
      Exit(Index);
  Result := -1;
end;

function TTyApiExplorer.OutlineMatch(const AOutline: TTyLangItems;
  const APath: string; ALine, AColumn: Integer;
  out AItem: TTyLangItem): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(AOutline) do
    if SameFileName(AOutline[Index].Path, APath) and
      (AOutline[Index].Line = ALine) and
      (AOutline[Index].Column = AColumn) then
    begin
      AItem := AOutline[Index];
      Exit(True);
    end;
  Result := False;
end;

function TTyApiExplorer.PackageForFile(const APath: string; out AId,
  AVersion: string): Boolean;
var
  Best: Integer;
  Index: Integer;
  Lowered, Root: string;
begin
  AId := '';
  AVersion := '';
  Best := -1;
  Lowered := LowerCase(APath);
  for Index := 0 to High(FPackageRoots) do
  begin
    Root := LowerCase(IncludeTrailingPathDelimiter(FPackageRoots[Index]));
    if Copy(Lowered, 1, Length(Root)) <> Root then
      Continue;
    if (Best < 0) or (Length(Root) >
      Length(LowerCase(FPackageRoots[Best]))) then
      Best := Index;
  end;
  if Best < 0 then
    Exit(False);
  AId := FPackageIds[Best];
  AVersion := FPackageVersions[Best];
  Result := True;
end;

function TTyApiExplorer.ParseTypedQuery(const AQuery: string;
  out AWantedKind: Integer; out ANeedle: string): Boolean;
var
  Colon: Integer;
  Prefix: string;
begin
  AWantedKind := -1;
  ANeedle := Trim(AQuery);
  Colon := Pos(':', ANeedle);
  if Colon = 0 then
    Exit(ANeedle <> '');
  Prefix := LowerCase(Trim(Copy(ANeedle, 1, Colon - 1)));
  ANeedle := Trim(Copy(ANeedle, Colon + 1, MaxInt));
  if ANeedle = '' then
    Exit(False);
  if Prefix = 'package' then
    AWantedKind := Ord(akPackage)
  else if Prefix = 'unit' then
    AWantedKind := Ord(akUnit)
  else if Prefix = 'type' then
    AWantedKind := Ord(akType)
  else if Prefix = 'member' then
    AWantedKind := Ord(akMember)
  else
  begin
    ANeedle := Trim(AQuery);
    AWantedKind := -1;
  end;
  Result := ANeedle <> '';
end;

function TTyApiExplorer.QueryScore(const ANode: TTyApiNode;
  const ANeedle: string): Integer;
begin
  if SameText(ANode.QualifiedName, ANeedle) then
    Exit(4);
  if SameText(ANode.ShortName, ANeedle) then
    Exit(3);
  if ExplorerStarts(ANode.QualifiedName, ANeedle) or
    ExplorerStarts(ANode.ShortName, ANeedle) then
    Exit(2);
  if ExplorerContains(ANode.QualifiedName, ANeedle) or
    ExplorerContains(ANode.ShortName, ANeedle) or
    ExplorerContains(ANode.Signature, ANeedle) then
    Exit(1);
  Result := 0;
end;

function TTyApiExplorer.VisitOrderFor(
  const AQualifiedName: string): Integer;
var
  Slot: Integer;
begin
  Slot := IndexOfVisit(AQualifiedName);
  if Slot < 0 then
    Exit(0);
  Result := FVisitOrders[Slot];
end;

procedure TTyApiExplorer.ApplyDocumentation(var ANode: TTyApiNode);
var
  Slot: Integer;
begin
  Slot := IndexOfDoc(ANode.QualifiedName);
  if Slot < 0 then
  begin
    ANode.Documentation := '';
    ANode.Example := '';
    ANode.HasDocumentation := False;
    ANode.HasExample := False;
    if ANode.DeclarationPath <> '' then
      ANode.DocLink := 'source:' + ANode.DeclarationPath
    else
      ANode.DocLink := 'source:' + ANode.SourcePath;
    Exit;
  end;
  ANode.Documentation := FDocTexts[Slot];
  ANode.Example := FDocExamples[Slot];
  ANode.HasDocumentation := FDocTexts[Slot] <> '';
  ANode.HasExample := FDocExamples[Slot] <> '';
  ANode.DocLink := 'doc:' + FDocSourceIds[Slot] + ':' +
    FDocSymbols[Slot];
end;

procedure TTyApiExplorer.EnsurePackageNode(const APackageId,
  APackageVersion, ARoot: string);
var
  Node: TTyApiNode;
  Slot: Integer;
begin
  Slot := IndexOfNode(APackageId);
  if Slot >= 0 then
  begin
    FNodes[Slot].PackageVersion := APackageVersion;
    FNodes[Slot].UnitPath :=
      ExcludeTrailingPathDelimiter(ARoot);
    FNodes[Slot].SourcePath :=
      ExcludeTrailingPathDelimiter(ARoot);
    if FNodes[Slot].Signature = '' then
      FNodes[Slot].Signature := 'package ' + APackageId;
    Exit;
  end;
  Node := Default(TTyApiNode);
  Node.Kind := akPackage;
  Node.QualifiedName := APackageId;
  Node.ShortName := APackageId;
  if APackageVersion <> '' then
    Node.Signature := 'package ' + APackageId + ' ' + APackageVersion
  else
    Node.Signature := 'package ' + APackageId;
  Node.Visibility := '';
  Node.BaseType := '';
  Node.PackageId := APackageId;
  Node.PackageVersion := APackageVersion;
  Node.UnitName := '';
  Node.UnitPath := ExcludeTrailingPathDelimiter(ARoot);
  Node.DeclarationPath := '';
  Node.DeclarationLine := 0;
  Node.DeclarationColumn := 0;
  Node.SourcePath := ExcludeTrailingPathDelimiter(ARoot);
  ApplyDocumentation(Node);
  if (not Node.HasDocumentation) and (Node.SourcePath <> '') then
    Node.DocLink := 'source:' + Node.SourcePath;
  SetLength(FNodes, Length(FNodes) + 1);
  FNodes[High(FNodes)] := Node;
end;

procedure TTyApiExplorer.EnsureUnitNode(const APackageId, AUnitName,
  AUnitPath: string);
var
  Node: TTyApiNode;
  Slot: Integer;
begin
  Slot := IndexOfUnitNode(APackageId, AUnitName);
  if Slot >= 0 then
  begin
    FNodes[Slot].DeclarationPath := AUnitPath;
    FNodes[Slot].SourcePath := AUnitPath;
    FNodes[Slot].PackageId := APackageId;
    FNodes[Slot].PackageVersion := GetPackageVersion(APackageId);
    ApplyDocumentation(FNodes[Slot]);
    if (not FNodes[Slot].HasDocumentation) and
      (FNodes[Slot].DocLink = '') then
      FNodes[Slot].DocLink := 'source:' + AUnitPath;
    Exit;
  end;
  Node := Default(TTyApiNode);
  Node.Kind := akUnit;
  Node.QualifiedName := AUnitName;
  Node.ShortName := AUnitName;
  Node.Signature := 'unit ' + AUnitName;
  Node.Visibility := '';
  Node.BaseType := '';
  Node.PackageId := APackageId;
  Node.PackageVersion := GetPackageVersion(APackageId);
  Node.UnitName := AUnitName;
  Node.UnitPath :=
    ExcludeTrailingPathDelimiter(ExtractFilePath(AUnitPath));
  Node.DeclarationPath := AUnitPath;
  Node.DeclarationLine := 1;
  Node.DeclarationColumn := 1;
  Node.SourcePath := AUnitPath;
  ApplyDocumentation(Node);
  if (not Node.HasDocumentation) and (Node.DocLink = '') then
    Node.DocLink := 'source:' + AUnitPath;
  SetLength(FNodes, Length(FNodes) + 1);
  FNodes[High(FNodes)] := Node;
end;

procedure TTyApiExplorer.AppendTypeOrMember(const APackageId,
  APackageVersion, AUnitName, AUnitPath, AQualifiedName, ADetail,
  APath: string; ALine, AColumn: Integer);
var
  Kind: TTyApiNodeKind;
  Node: TTyApiNode;
  Visibility: string;
begin
  if AQualifiedName = '' then
    Exit;
  if IndexOfNodeAt(AQualifiedName, APath, ALine, AColumn) >= 0 then
    Exit;
  Kind := ExplorerKindOf(ADetail);
  if Kind = akUnit then
    Exit;
  Node := Default(TTyApiNode);
  Node.Kind := Kind;
  Node.QualifiedName := AQualifiedName;
  Node.ShortName := ExplorerShortName(AQualifiedName);
  Node.Signature := ExplorerSignatureOf(AQualifiedName, ADetail);
  Visibility := ExplorerVisibilityOf(ADetail);
  if (Visibility = '') and (Trim(ADetail) <> '') then
    Visibility := 'public';
  Node.Visibility := Visibility;
  if Kind = akType then
    Node.BaseType := ExplorerBaseOf(ADetail)
  else
    Node.BaseType := '';
  Node.PackageId := APackageId;
  Node.PackageVersion := APackageVersion;
  Node.UnitName := AUnitName;
  Node.UnitPath :=
    ExcludeTrailingPathDelimiter(ExtractFilePath(AUnitPath));
  Node.DeclarationPath := APath;
  Node.DeclarationLine := ALine;
  Node.DeclarationColumn := AColumn;
  Node.SourcePath := APath;
  ApplyDocumentation(Node);
  SetLength(FNodes, Length(FNodes) + 1);
  FNodes[High(FNodes)] := Node;
end;

procedure TTyApiExplorer.AddPackage(const APackageId, APackageVersion,
  ARoot: string);
var
  Slot: Integer;
begin
  Inc(FRevision);
  Slot := IndexOfPackage(APackageId);
  if Slot < 0 then
  begin
    Slot := Length(FPackageIds);
    SetLength(FPackageIds, Slot + 1);
    SetLength(FPackageVersions, Slot + 1);
    SetLength(FPackageRoots, Slot + 1);
  end;
  FPackageIds[Slot] := APackageId;
  FPackageVersions[Slot] := APackageVersion;
  FPackageRoots[Slot] := ExcludeTrailingPathDelimiter(ARoot);
  EnsurePackageNode(APackageId, APackageVersion, ARoot);
end;

procedure TTyApiExplorer.AddUnitOutline(const APackageId, AUnitName,
  AUnitPath: string; const AOutline: TTyLangItems);
var
  Index: Integer;
  Version: string;
begin
  Inc(FRevision);
  if IndexOfPackage(APackageId) < 0 then
    AddPackage(APackageId, '', ExtractFilePath(AUnitPath));
  Version := GetPackageVersion(APackageId);
  EnsureUnitNode(APackageId, AUnitName, AUnitPath);
  for Index := 0 to High(AOutline) do
  begin
    if Trim(AOutline[Index].Text) = '' then
      Continue;
    AppendTypeOrMember(APackageId, Version, AUnitName, AUnitPath,
      AOutline[Index].Text, AOutline[Index].Detail,
      AOutline[Index].Path, AOutline[Index].Line,
      AOutline[Index].Column);
  end;
end;

procedure TTyApiExplorer.RefreshUnitOutline(const APackageId, AUnitName,
  AUnitPath: string; const AOutline: TTyLangItems);
var
  Index, Kept: Integer;
begin
  Kept := 0;
  for Index := 0 to High(FNodes) do
  begin
    if ((FNodes[Index].Kind = akType) or
      (FNodes[Index].Kind = akMember)) and
      SameText(FNodes[Index].PackageId, APackageId) and
      SameText(FNodes[Index].UnitName, AUnitName) then
      Continue;
    FNodes[Kept] := FNodes[Index];
    Inc(Kept);
  end;
  SetLength(FNodes, Kept);
  FIndexedNodes := 0;
  AddUnitOutline(APackageId, AUnitName, AUnitPath, AOutline);
end;

procedure TTyApiExplorer.IngestDefinition(const ACaretText: string;
  const ADefinition: TTyLangResponse; const AOutline: TTyLangItems);
var
  Detail, PackageIdValue, PackageVersionValue, Qualified: string;
  Index: Integer;
  Matched: TTyLangItem;
  UnitNameValue, UnitPathValue: string;
begin
  if ACaretText = '' then
    Exit;
  if Length(ADefinition.Items) = 0 then
    Exit;
  Inc(FRevision);
  for Index := 0 to High(ADefinition.Items) do
  begin
    if OutlineMatch(AOutline, ADefinition.Items[Index].Path,
      ADefinition.Items[Index].Line,
      ADefinition.Items[Index].Column, Matched) then
    begin
      Qualified := Matched.Text;
      Detail := Matched.Detail;
    end
    else
    begin
      Qualified := ACaretText;
      Detail := '';
    end;
    if Trim(Qualified) = '' then
      Continue;
    if not PackageForFile(ADefinition.Items[Index].Path,
      PackageIdValue, PackageVersionValue) then
    begin
      PackageIdValue := '';
      PackageVersionValue := '';
    end;
    UnitNameValue := ChangeFileExt(
      ExtractFileName(ADefinition.Items[Index].Path), '');
    UnitPathValue := ADefinition.Items[Index].Path;
    if PackageIdValue <> '' then
      EnsureUnitNode(PackageIdValue, UnitNameValue, UnitPathValue)
    else
      EnsureUnitNode('', UnitNameValue, UnitPathValue);
    AppendTypeOrMember(PackageIdValue, PackageVersionValue,
      UnitNameValue, UnitPathValue, Qualified, Detail,
      ADefinition.Items[Index].Path, ADefinition.Items[Index].Line,
      ADefinition.Items[Index].Column);
  end;
end;

procedure TTyApiExplorer.RegisterDocumentation(const ASource: TTyDocSource;
  const ASymbolName, ADocumentation, AExample: string);
var
  Index: Integer;
  Slot: Integer;
begin
  Inc(FRevision);
  Slot := IndexOfDoc(ASymbolName);
  if Slot < 0 then
  begin
    Slot := Length(FDocKeys);
    SetLength(FDocKeys, Slot + 1);
    SetLength(FDocSourceIds, Slot + 1);
    SetLength(FDocSymbols, Slot + 1);
    SetLength(FDocTexts, Slot + 1);
    SetLength(FDocExamples, Slot + 1);
  end;
  FDocKeys[Slot] := LowerCase(ASymbolName);
  FDocSourceIds[Slot] := ASource.SourceId;
  FDocSymbols[Slot] := ASymbolName;
  FDocTexts[Slot] := ADocumentation;
  FDocExamples[Slot] := AExample;
  for Index := 0 to High(FNodes) do
    if SameText(FNodes[Index].QualifiedName, ASymbolName) then
      ApplyDocumentation(FNodes[Index]);
end;

procedure TTyApiExplorer.SetActiveContext(const AUnitName,
  AQualifiedName: string);
begin
  FActiveUnit := AUnitName;
  FActiveSymbol := AQualifiedName;
end;

procedure TTyApiExplorer.NoteVisit(const AQualifiedName: string);
var
  Slot: Integer;
begin
  Inc(FVisitCounter);
  Slot := IndexOfVisit(AQualifiedName);
  if Slot < 0 then
  begin
    Slot := Length(FVisitKeys);
    SetLength(FVisitKeys, Slot + 1);
    SetLength(FVisitNames, Slot + 1);
    SetLength(FVisitOrders, Slot + 1);
    FVisitKeys[Slot] := LowerCase(AQualifiedName);
    FVisitNames[Slot] := AQualifiedName;
  end;
  FVisitOrders[Slot] := FVisitCounter;
end;

function TTyApiExplorer.NodeCount: Integer;
begin
  Result := Length(FNodes);
end;

function TTyApiExplorer.NodeAt(AIndex: Integer): TTyApiNode;
begin
  if (AIndex < 0) or (AIndex >= Length(FNodes)) then
    Exit(Default(TTyApiNode));
  Result := FNodes[AIndex];
end;

function TTyApiExplorer.FindNode(const AQualifiedName: string;
  out ANode: TTyApiNode): Boolean;
var
  Slot: Integer;
begin
  Slot := IndexOfNode(AQualifiedName);
  if Slot < 0 then
  begin
    ANode := Default(TTyApiNode);
    Exit(False);
  end;
  ANode := FNodes[Slot];
  Result := True;
end;

function TTyApiExplorer.FindNodes(
  const AQualifiedName: string): TTyApiNodes;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to High(FNodes) do
    if SameText(FNodes[Index].QualifiedName, AQualifiedName) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := FNodes[Index];
    end;
end;

function TTyApiExplorer.FindNodeAt(const AQualifiedName, APath: string;
  ALine, AColumn: Integer; out ANode: TTyApiNode): Boolean;
var
  Slot: Integer;
begin
  Slot := IndexOfNodeAt(AQualifiedName, APath, ALine, AColumn);
  if Slot < 0 then
  begin
    ANode := Default(TTyApiNode);
    Exit(False);
  end;
  ANode := FNodes[Slot];
  Result := True;
end;

function TTyApiExplorer.CommandsFor(const AQualifiedName: string;
  out ACommands: TTyApiCommands; out AError: string): Boolean;
var
  Index: Integer;
  Listing: string;
  Matches: TTyApiNodes;
  Node: TTyApiNode;
begin
  if not FindNode(AQualifiedName, Node) then
  begin
    ACommands := nil;
    AError := 'There is no API node for "' + AQualifiedName + '".';
    Exit(False);
  end;
  Matches := FindNodes(AQualifiedName);
  if Length(Matches) > 1 then
  begin
    Listing := '';
    for Index := 0 to High(Matches) do
    begin
      if Listing <> '' then
        Listing := Listing + '; ';
      Listing := Listing + Matches[Index].QualifiedName + ' at ' +
        ExtractFileName(Matches[Index].DeclarationPath) + ' ' +
        IntToStr(Matches[Index].DeclarationLine) + ':' +
        IntToStr(Matches[Index].DeclarationColumn);
    end;
    ACommands := nil;
    AError := 'The symbol "' + AQualifiedName +
      '" needs a qualified choice: ' + Listing + '.';
    Exit(False);
  end;
  SetLength(ACommands, 4);
  ACommands[0].Name := 'Go to Declaration';
  ACommands[0].Enabled := Node.DeclarationPath <> '';
  if ACommands[0].Enabled then
    ACommands[0].DisabledReason := ''
  else
    ACommands[0].DisabledReason :=
      'There is no declaration for "' + Node.QualifiedName +
      '" to go to.';
  ACommands[1].Name := 'Find References';
  ACommands[1].Enabled := Node.DeclarationPath <> '';
  if ACommands[1].Enabled then
    ACommands[1].DisabledReason := ''
  else
    ACommands[1].DisabledReason :=
      'There are no references without a declaration for "' +
      Node.QualifiedName + '".';
  ACommands[2].Name := 'Show Documentation';
  ACommands[2].Enabled := Node.HasDocumentation;
  if ACommands[2].Enabled then
    ACommands[2].DisabledReason := ''
  else
    ACommands[2].DisabledReason := 'There is no documentation for "' +
      Node.QualifiedName + '".';
  ACommands[3].Name := 'Show Example';
  ACommands[3].Enabled := Node.HasExample;
  if ACommands[3].Enabled then
    ACommands[3].DisabledReason := ''
  else
    ACommands[3].DisabledReason := 'There is no example for "' +
      Node.QualifiedName + '".';
  AError := '';
  Result := True;
end;

function TTyApiExplorer.Search(const AQuery: string): TTyApiNodes;
type
  TTyRankedEntry = record
    Node: TTyApiNode;
    Score: Integer;
    Active: Integer;
    Recent: Integer;
  end;
var
  ActiveFor: Integer;
  Count, Index, Inner, WantedKind: Integer;
  Entries: array of TTyRankedEntry;
  Needle: string;
  Swapped: TTyRankedEntry;
begin
  Result := nil;
  Entries := nil;
  if not ParseTypedQuery(AQuery, WantedKind, Needle) then
    Exit;
  SetLength(Entries, 0);
  for Index := 0 to High(FNodes) do
  begin
    if (WantedKind >= 0) and (Ord(FNodes[Index].Kind) <> WantedKind) then
      Continue;
    Count := QueryScore(FNodes[Index], Needle);
    if Count = 0 then
      Continue;
    if SameText(FNodes[Index].QualifiedName, FActiveSymbol) then
      ActiveFor := 2
    else if (FActiveUnit <> '') and
      SameText(FNodes[Index].UnitName, FActiveUnit) then
      ActiveFor := 1
    else
      ActiveFor := 0;
    SetLength(Entries, Length(Entries) + 1);
    Entries[High(Entries)].Node := FNodes[Index];
    Entries[High(Entries)].Score := Count;
    Entries[High(Entries)].Active := ActiveFor;
    Entries[High(Entries)].Recent :=
      VisitOrderFor(FNodes[Index].QualifiedName);
  end;
  for Index := 1 to High(Entries) do
    for Inner := Index downto 1 do
    begin
      if Entries[Inner].Score > Entries[Inner - 1].Score then
      begin
        Swapped := Entries[Inner];
        Entries[Inner] := Entries[Inner - 1];
        Entries[Inner - 1] := Swapped;
        Continue;
      end;
      if Entries[Inner].Score < Entries[Inner - 1].Score then
        Break;
      if Entries[Inner].Active > Entries[Inner - 1].Active then
      begin
        Swapped := Entries[Inner];
        Entries[Inner] := Entries[Inner - 1];
        Entries[Inner - 1] := Swapped;
        Continue;
      end;
      if Entries[Inner].Active < Entries[Inner - 1].Active then
        Break;
      if Entries[Inner].Recent > Entries[Inner - 1].Recent then
      begin
        Swapped := Entries[Inner];
        Entries[Inner] := Entries[Inner - 1];
        Entries[Inner - 1] := Swapped;
        Continue;
      end;
      if Entries[Inner].Recent < Entries[Inner - 1].Recent then
        Break;
      if CompareText(Entries[Inner].Node.QualifiedName,
        Entries[Inner - 1].Node.QualifiedName) < 0 then
      begin
        Swapped := Entries[Inner];
        Entries[Inner] := Entries[Inner - 1];
        Entries[Inner - 1] := Swapped;
        Continue;
      end;
      Break;
    end;
  SetLength(Result, Length(Entries));
  for Index := 0 to High(Entries) do
    Result[Index] := Entries[Index].Node;
end;

end.
