unit tyfpcode.design.scene;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types;

type
  TTyAnchorEdge = (tneLeft, tneTop, tneRight, tneBottom);

  TTyDesignAnchor = record
    Held: Boolean;
    ToName: string;
    Side: Integer;
    Space: Integer;
  end;

  TTyDesignAnchors = array[TTyAnchorEdge] of TTyDesignAnchor;

  TTyDesignSceneItem = record
    Name: string;
    ClassName: string;
    ParentName: string;
    X: Integer;
    Y: Integer;
    Width: Integer;
    Height: Integer;
    Visible: Boolean;
    Z: Integer;
    IsControl: Boolean;
    Left: Integer;
    Top: Integer;
    Align: Integer;
    AutoSize: Boolean;
    Container: Boolean;
    Inherited_: Boolean;
    Inline_: Boolean;
    TabOrder: Integer;
    Text: string;
    IsIcon: Boolean;
    IsMenu: Boolean;
    IsMenuItem: Boolean;
    ShortcutText: string;
    Anchors: TTyDesignAnchors;
    Around: Integer;
  end;

  TTyDesignHandler = record
    Name: string;
    Signature: string;
    Units: string;
  end;

  TTyDesignScene = record
    RootName: string;
    RootClass: string;
    MenuName: string;
    Width: Integer;
    Height: Integer;
    Left: Integer;
    Top: Integer;
    Items: array of TTyDesignSceneItem;
    Handlers: array of TTyDesignHandler;
  end;

  TTyDesignFrame = record
    Width: Integer;
    Height: Integer;
    FilePath: string;
    Pixels: Boolean;
  end;

const
  DesignSceneIconSize = 28;

function DecodeDesignScene(const APayload: string; out AScene: TTyDesignScene;
  out AReason: string): Boolean;
function DecodeDesignFrame(const APayload: string; out AFrame: TTyDesignFrame;
  out AReason: string): Boolean;
function DesignSceneHit(const AScene: TTyDesignScene; AX, AY: Integer;
  AWithIcons: Boolean = True): string;
function EncodeDesignAnchor(const AAnchor: TTyDesignAnchor): string;
function DecodeDesignAnchor(const AText: string;
  out AAnchor: TTyDesignAnchor; out AReason: string): Boolean;
function DesignSceneIndexOf(const AScene: TTyDesignScene;
  const AName: string): Integer;
function DesignSceneContainer(const AScene: TTyDesignScene; AX, AY: Integer;
  const AWithout: array of string): string;
function DesignSceneInside(const AScene: TTyDesignScene; const AName,
  AOuter: string): Boolean;
procedure DesignSceneMove(var AScene: TTyDesignScene; const AName: string;
  ALeft, ATop, AWidth, AHeight: Integer);
function DesignSceneBounds(const AScene: TTyDesignScene; const AName: string;
  out ABounds: TRect): Boolean;
function DesignSceneChildren(const AScene: TTyDesignScene;
  const AParent: string): TStringArray;
function DesignSceneNextTab(const AScene: TTyDesignScene;
  const AParent: string; const AWithout: array of string): Integer;

implementation

uses
  fpjson, jsonparser;

function ParseObject(const APayload, AWhat: string; out AObject: TJSONObject;
  out AReason: string): Boolean;
var
  Parsed: TJSONData;
begin
  AObject := nil;
  AReason := '';
  try
    Parsed := GetJSON(APayload, True);
  except
    on E: Exception do
    begin
      AReason := 'the ' + AWhat + ' is not JSON: ' + E.Message;
      Exit(False);
    end;
  end;
  if not (Parsed is TJSONObject) then
  begin
    Parsed.Free;
    AReason := 'the ' + AWhat + ' is not a JSON object.';
    Exit(False);
  end;
  AObject := TJSONObject(Parsed);
  Result := True;
end;

procedure ReadAnchor(AFrom: TJSONObject; out AAnchor: TTyDesignAnchor);
begin
  AAnchor.Held := AFrom.Get('held', False);
  AAnchor.ToName := AFrom.Get('to', '');
  AAnchor.Side := AFrom.Get('side', 0);
  AAnchor.Space := AFrom.Get('space', 0);
end;

function EncodeDesignAnchor(const AAnchor: TTyDesignAnchor): string;
var
  Entry: TJSONObject;
begin
  Entry := TJSONObject.Create(['held', AAnchor.Held, 'to', AAnchor.ToName,
    'side', AAnchor.Side, 'space', AAnchor.Space]);
  try
    Result := Entry.AsJSON;
  finally
    Entry.Free;
  end;
end;

function DecodeDesignAnchor(const AText: string;
  out AAnchor: TTyDesignAnchor; out AReason: string): Boolean;
var
  Entry: TJSONObject;
begin
  AAnchor := Default(TTyDesignAnchor);
  Result := ParseObject(AText, 'anchor', Entry, AReason);
  if not Result then
    Exit;
  try
    ReadAnchor(Entry, AAnchor);
  finally
    Entry.Free;
  end;
end;

procedure ReadAnchors(AFrom: TJSONData; var AItem: TTyDesignSceneItem);
var
  Edge: TTyAnchorEdge;
begin
  AItem.Anchors := Default(TTyDesignAnchors);
  AItem.Anchors[tneLeft].Held := AItem.IsControl;
  AItem.Anchors[tneTop].Held := AItem.IsControl;
  if not (AFrom is TJSONArray) then
    Exit;
  for Edge in TTyAnchorEdge do
    if Ord(Edge) < AFrom.Count then
      ReadAnchor(TJSONArray(AFrom).Objects[Ord(Edge)], AItem.Anchors[Edge]);
end;

function DecodeDesignScene(const APayload: string; out AScene: TTyDesignScene;
  out AReason: string): Boolean;
var
  Child: TJSONObject;
  Children: TJSONArray;
  Data: TJSONData;
  Index, Count: Integer;
  Root, Scene: TJSONObject;
begin
  AScene := Default(TTyDesignScene);
  Result := False;
  if not ParseObject(APayload, 'scene', Scene, AReason) then
    Exit;
  try
    Data := Scene.Find('root');
    if not (Data is TJSONObject) then
    begin
      AReason := 'the scene names no root.';
      Exit;
    end;
    Root := TJSONObject(Data);
    AScene.RootName := Root.Get('name', '');
    AScene.RootClass := Root.Get('class', '');
    AScene.MenuName := Root.Get('menu', '');
    AScene.Width := Root.Get('width', 0);
    AScene.Height := Root.Get('height', 0);
    AScene.Left := Root.Get('left', 0);
    AScene.Top := Root.Get('top', 0);
    Data := Scene.Find('children');
    if Data is TJSONArray then
    begin
      Children := TJSONArray(Data);
      SetLength(AScene.Items, Children.Count);
      Count := 0;
      for Index := 0 to Children.Count - 1 do
      begin
        if not (Children.Items[Index] is TJSONObject) then
          Continue;
        Child := TJSONObject(Children.Items[Index]);
        AScene.Items[Count].Name := Child.Get('name', '');
        AScene.Items[Count].ClassName := Child.Get('class', '');
        AScene.Items[Count].ParentName := Child.Get('parent', '');
        AScene.Items[Count].IsControl := Assigned(Child.Find('x'));
        AScene.Items[Count].X := Child.Get('x', 0);
        AScene.Items[Count].Y := Child.Get('y', 0);
        AScene.Items[Count].Width := Child.Get('width', 0);
        AScene.Items[Count].Height := Child.Get('height', 0);
        AScene.Items[Count].Visible := Child.Get('visible', True);
        AScene.Items[Count].Z := Child.Get('z', 0);
        AScene.Items[Count].Left := Child.Get('left', 0);
        AScene.Items[Count].Top := Child.Get('top', 0);
        AScene.Items[Count].Align := Child.Get('align', 0);
        AScene.Items[Count].AutoSize := Child.Get('autosize', False);
        AScene.Items[Count].Container := Child.Get('container', False);
        AScene.Items[Count].Inherited_ := Child.Get('inherited', False);
        AScene.Items[Count].Inline_ := Child.Get('inline', False);
        AScene.Items[Count].TabOrder := Child.Get('tab', -1);
        AScene.Items[Count].Text := Child.Get('text', '');
        AScene.Items[Count].IsMenu := Child.Get('menu', False);
        AScene.Items[Count].IsMenuItem := Child.Get('menuitem', False);
        AScene.Items[Count].ShortcutText := Child.Get('shortcut', '');
        AScene.Items[Count].Around := Child.Get('around', 0);
        ReadAnchors(Child.Find('anchors'), AScene.Items[Count]);
        if not AScene.Items[Count].IsControl and
          (AScene.Items[Count].ParentName = '') then
        begin
          AScene.Items[Count].IsIcon := True;
          AScene.Items[Count].X := AScene.Items[Count].Left;
          AScene.Items[Count].Y := AScene.Items[Count].Top;
          AScene.Items[Count].Width := DesignSceneIconSize;
          AScene.Items[Count].Height := DesignSceneIconSize;
        end;
        Inc(Count);
      end;
      SetLength(AScene.Items, Count);
    end;
    Data := Scene.Find('handlers');
    if Data is TJSONArray then
    begin
      SetLength(AScene.Handlers, Data.Count);
      for Index := 0 to Data.Count - 1 do
      begin
        AScene.Handlers[Index].Name :=
          TJSONArray(Data).Arrays[Index].Strings[0];
        AScene.Handlers[Index].Signature :=
          TJSONArray(Data).Arrays[Index].Strings[1];
        AScene.Handlers[Index].Units :=
          TJSONArray(Data).Arrays[Index].Strings[2];
      end;
    end;
    Result := True;
  finally
    Scene.Free;
  end;
end;

function DecodeDesignFrame(const APayload: string; out AFrame: TTyDesignFrame;
  out AReason: string): Boolean;
var
  Frame: TJSONObject;
begin
  AFrame := Default(TTyDesignFrame);
  Result := False;
  if not ParseObject(APayload, 'frame', Frame, AReason) then
    Exit;
  try
    AFrame.Width := Frame.Get('width', 0);
    AFrame.Height := Frame.Get('height', 0);
    AFrame.Pixels := Frame.Get('pixels', False);
    AFrame.FilePath := Frame.Get('file', '');
    Result := True;
  finally
    Frame.Free;
  end;
end;

function DesignSceneIndexOf(const AScene: TTyDesignScene;
  const AName: string): Integer;
begin
  for Result := 0 to High(AScene.Items) do
    if SameText(AScene.Items[Result].Name, AName) then
      Exit;
  Result := -1;
end;

function Holds(const AItem: TTyDesignSceneItem; AX, AY: Integer): Boolean;
begin
  Result := (AX >= AItem.X) and (AY >= AItem.Y) and
    (AX < AItem.X + AItem.Width) and (AY < AItem.Y + AItem.Height);
end;

function DepthAt(const AScene: TTyDesignScene; AIndex, AX,
  AY: Integer): Integer;
var
  Guard: Integer;
begin
  Result := 0;
  Guard := 0;
  while (AIndex >= 0) and (Guard <= Length(AScene.Items)) do
  begin
    if not AScene.Items[AIndex].Visible or
      not Holds(AScene.Items[AIndex], AX, AY) then
      Exit(-1);
    Inc(Result);
    AIndex := DesignSceneIndexOf(AScene, AScene.Items[AIndex].ParentName);
    Inc(Guard);
  end;
end;

function TopmostAt(const AScene: TTyDesignScene; AX, AY: Integer;
  AContainersOnly: Boolean; const AWithout: array of string;
  AWithIcons: Boolean): string;
var
  BestDepth, BestZ, Depth, Index, Skip: Integer;
  Item: TTyDesignSceneItem;
  Left_: Boolean;
begin
  Result := AScene.RootName;
  if AWithIcons and not AContainersOnly then
    for Index := High(AScene.Items) downto 0 do
      if AScene.Items[Index].IsIcon and Holds(AScene.Items[Index], AX, AY) then
        Exit(AScene.Items[Index].Name);
  BestDepth := 0;
  BestZ := -1;
  for Index := 0 to High(AScene.Items) do
  begin
    Item := AScene.Items[Index];
    if not Item.IsControl or not Holds(Item, AX, AY) then
      Continue;
    if AContainersOnly then
    begin
      Left_ := not Item.Container or Item.Inline_ or
        (Pos('.', Item.Name) > 0);
      for Skip := 0 to High(AWithout) do
        Left_ := Left_ or DesignSceneInside(AScene, Item.Name,
          AWithout[Skip]);
      if Left_ then
        Continue;
    end;
    Depth := DepthAt(AScene, Index, AX, AY);
    if (Depth > BestDepth) or ((Depth = BestDepth) and (Depth > 0) and
      (Item.Z > BestZ)) then
    begin
      BestDepth := Depth;
      BestZ := Item.Z;
      Result := Item.Name;
    end;
  end;
end;

function DesignSceneHit(const AScene: TTyDesignScene; AX, AY: Integer;
  AWithIcons: Boolean): string;
begin
  Result := '';
  if (AX < 0) or (AY < 0) or (AX >= AScene.Width) or (AY >= AScene.Height) then
    Exit;
  Result := TopmostAt(AScene, AX, AY, False, [], AWithIcons);
end;

function DesignSceneContainer(const AScene: TTyDesignScene; AX, AY: Integer;
  const AWithout: array of string): string;
begin
  Result := TopmostAt(AScene, AX, AY, True, AWithout, True);
end;

function DesignSceneChildren(const AScene: TTyDesignScene;
  const AParent: string): TStringArray;
var
  Index, Order, Place: Integer;
  Orders: array of Integer;
begin
  Result := nil;
  Orders := nil;
  for Index := 0 to High(AScene.Items) do
  begin
    if not SameText(AScene.Items[Index].ParentName, AParent) then
      Continue;
    Order := MaxInt;
    if AScene.Items[Index].IsMenuItem or AScene.Items[Index].IsControl then
      Order := AScene.Items[Index].Z;
    Place := Length(Result);
    while (Place > 0) and (Orders[Place - 1] > Order) do
      Dec(Place);
    Insert(AScene.Items[Index].Name, Result, Place);
    Insert(Order, Orders, Place);
  end;
end;

function DesignSceneNextTab(const AScene: TTyDesignScene;
  const AParent: string; const AWithout: array of string): Integer;
var
  Index: Integer;
  Name: string;
  Taken: Boolean;
begin
  Result := -1;
  for Index := 0 to High(AScene.Items) do
  begin
    if (AScene.Items[Index].TabOrder < 0) or
      not SameText(AScene.Items[Index].ParentName, AParent) then
      Continue;
    Taken := False;
    for Name in AWithout do
      Taken := Taken or SameText(Name, AScene.Items[Index].Name);
    if not Taken and ((Result < 0) or
      (AScene.Items[Index].TabOrder < AScene.Items[Result].TabOrder)) then
      Result := Index;
  end;
end;

function DesignSceneInside(const AScene: TTyDesignScene; const AName,
  AOuter: string): Boolean;
var
  Guard: Integer;
  Name: string;
begin
  Name := AName;
  Guard := 0;
  while (Name <> '') and (Guard <= Length(AScene.Items)) do
  begin
    if SameText(Name, AOuter) then
      Exit(True);
    if DesignSceneIndexOf(AScene, Name) < 0 then
      Exit(False);
    Name := AScene.Items[DesignSceneIndexOf(AScene, Name)].ParentName;
    Inc(Guard);
  end;
  Result := False;
end;

procedure DesignSceneMove(var AScene: TTyDesignScene; const AName: string;
  ALeft, ATop, AWidth, AHeight: Integer);
var
  AcrossBy, DownBy, Index, Moved: Integer;
begin
  if SameText(AName, AScene.RootName) then
  begin
    AScene.Width := AWidth;
    AScene.Height := AHeight;
    Exit;
  end;
  Moved := DesignSceneIndexOf(AScene, AName);
  if Moved < 0 then
    Exit;
  AcrossBy := ALeft - AScene.Items[Moved].Left;
  DownBy := ATop - AScene.Items[Moved].Top;
  for Index := 0 to High(AScene.Items) do
    if (AScene.Items[Index].IsControl or (Index = Moved)) and
      DesignSceneInside(AScene, AScene.Items[Index].Name, AName) then
    begin
      Inc(AScene.Items[Index].X, AcrossBy);
      Inc(AScene.Items[Index].Y, DownBy);
    end;
  AScene.Items[Moved].Left := ALeft;
  AScene.Items[Moved].Top := ATop;
  if not AScene.Items[Moved].IsControl then
    Exit;
  AScene.Items[Moved].Width := AWidth;
  AScene.Items[Moved].Height := AHeight;
end;

function DesignSceneBounds(const AScene: TTyDesignScene; const AName: string;
  out ABounds: TRect): Boolean;
var
  Index: Integer;
begin
  ABounds := Rect(0, 0, 0, 0);
  if (AName <> '') and (AName = AScene.RootName) then
  begin
    ABounds := Rect(0, 0, AScene.Width, AScene.Height);
    Exit(True);
  end;
  Index := DesignSceneIndexOf(AScene, AName);
  Result := (Index >= 0) and (AScene.Items[Index].IsControl or
    AScene.Items[Index].IsIcon);
  if Result then
    ABounds := Rect(AScene.Items[Index].X, AScene.Items[Index].Y,
      AScene.Items[Index].X + AScene.Items[Index].Width,
      AScene.Items[Index].Y + AScene.Items[Index].Height);
end;

end.
