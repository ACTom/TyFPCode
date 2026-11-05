unit tyfpcode.design.structure;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDesignerStructureNode = record
    Name: string;
    ClassName: string;
    CaptionText: string;
    ParentName: string;
  end;

  TTyDesignerStructure = class
  private
    FNodes: array of TTyDesignerStructureNode;
    FRootName: string;
    function GetCount: Integer;
    function IndexOf(const AName: string): Integer;
    function IsLive(const ANames: array of string;
      const AName: string): Boolean;
    procedure AppendNode(const ANode: TTyDesignerStructureNode);
  public
    procedure BuildFromScene(const ARootName, ARootClass,
      AScenePayload: string);
    function FindByName(const AName: string;
      out ANode: TTyDesignerStructureNode): Boolean;
    function ChildrenOf(const AParent: string): TStringList;
    function SearchByText(const AText: string): TStringList;
    procedure Rebind(const ANames: array of string);
    property Count: Integer read GetCount;
    property RootName: string read FRootName;
  end;

implementation

uses
  fpjson, jsonparser, jsonscanner, tyfpcode.design.protocol;

function TTyDesignerStructure.GetCount: Integer;
begin
  Result := Length(FNodes);
end;

function TTyDesignerStructure.IndexOf(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FNodes) do
    if FNodes[Index].Name = AName then
      Exit(Index);
  Result := -1;
end;

function TTyDesignerStructure.IsLive(const ANames: array of string;
  const AName: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(ANames) do
    if ANames[Index] = AName then
      Exit(True);
  Result := False;
end;

procedure TTyDesignerStructure.AppendNode(
  const ANode: TTyDesignerStructureNode);
begin
  SetLength(FNodes, Length(FNodes) + 1);
  FNodes[High(FNodes)] := ANode;
end;

procedure TTyDesignerStructure.BuildFromScene(const ARootName,
  ARootClass, AScenePayload: string);
var
  Parser: TJSONParser;
  Parsed: TJSONData;
  Children: TJSONArray;
  Child: TJSONObject;
  Index: Integer;
  Node: TTyDesignerStructureNode;
begin
  SetLength(FNodes, 0);
  FRootName := ARootName;
  Node.Name := ARootName;
  Node.ClassName := ARootClass;
  Node.CaptionText := '';
  Node.ParentName := '';
  AppendNode(Node);
  if Trim(AScenePayload) = '' then
    Exit;
  Parser := TJSONParser.Create(AScenePayload, [joUTF8]);
  try
    try
      Parsed := Parser.Parse;
    except
      Exit;
    end;
    try
      Children := nil;
      if Parsed is TJSONArray then
        Children := TJSONArray(Parsed)
      else if Parsed is TJSONObject then
        if Assigned(TJSONObject(Parsed).Find('children')) and
          (TJSONObject(Parsed).Find('children') is TJSONArray) then
          Children := TJSONArray(TJSONObject(Parsed).Find('children'));
      if not Assigned(Children) then
        Exit;
      for Index := 0 to Children.Count - 1 do
      begin
        if not (Children.Items[Index] is TJSONObject) then
          Continue;
        Child := TJSONObject(Children.Items[Index]);
        Node.Name := Child.Get('name', '');
        if Node.Name = '' then
          Continue;
        if IndexOf(Node.Name) >= 0 then
          Continue;
        Node.ClassName := Child.Get('class', '');
        Node.CaptionText := Child.Get('caption', '');
        Node.ParentName :=
          DesignerSceneChildParentName(Child.AsJSON, ARootName);
        AppendNode(Node);
      end;
    finally
      Parsed.Free;
    end;
  finally
    Parser.Free;
  end;
end;

function TTyDesignerStructure.FindByName(const AName: string;
  out ANode: TTyDesignerStructureNode): Boolean;
var
  Index: Integer;
begin
  Index := IndexOf(AName);
  Result := Index >= 0;
  if Result then
    ANode := FNodes[Index]
  else
    ANode := Default(TTyDesignerStructureNode);
end;

function TTyDesignerStructure.ChildrenOf(
  const AParent: string): TStringList;
var
  Index: Integer;
begin
  Result := TStringList.Create;
  for Index := 0 to High(FNodes) do
    if FNodes[Index].ParentName = AParent then
      Result.Add(FNodes[Index].Name);
end;

function TTyDesignerStructure.SearchByText(
  const AText: string): TStringList;
var
  Index: Integer;
  Needle: string;
begin
  Result := TStringList.Create;
  Needle := UpperCase(AText);
  for Index := 0 to High(FNodes) do
    if (Needle = '') or
      (Pos(Needle, UpperCase(FNodes[Index].Name)) > 0) or
      (Pos(Needle, UpperCase(FNodes[Index].ClassName)) > 0) or
      (Pos(Needle, UpperCase(FNodes[Index].CaptionText)) > 0) then
      Result.Add(FNodes[Index].Name);
end;

procedure TTyDesignerStructure.Rebind(const ANames: array of string);
var
  Index: Integer;
  Kept: array of TTyDesignerStructureNode;
begin
  SetLength(Kept, 0);
  for Index := 0 to High(FNodes) do
    if (FNodes[Index].Name = FRootName) or
      IsLive(ANames, FNodes[Index].Name) then
    begin
      SetLength(Kept, Length(Kept) + 1);
      Kept[High(Kept)] := FNodes[Index];
    end;
  FNodes := Kept;
  for Index := 0 to High(FNodes) do
    if (FNodes[Index].Name <> FRootName) and
      (IndexOf(FNodes[Index].ParentName) < 0) then
      FNodes[Index].ParentName := FRootName;
end;

end.
