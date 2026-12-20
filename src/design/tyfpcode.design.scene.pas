unit tyfpcode.design.scene;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types;

type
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
  end;

  TTyDesignScene = record
    RootName: string;
    RootClass: string;
    Width: Integer;
    Height: Integer;
    ClientX: Integer;
    ClientY: Integer;
    Items: array of TTyDesignSceneItem;
  end;

  TTyDesignFrame = record
    Width: Integer;
    Height: Integer;
    FilePath: string;
    Pixels: Boolean;
  end;

function DecodeDesignScene(const APayload: string; out AScene: TTyDesignScene;
  out AReason: string): Boolean;
function DecodeDesignFrame(const APayload: string; out AFrame: TTyDesignFrame;
  out AReason: string): Boolean;
function DesignSceneHit(const AScene: TTyDesignScene; AX, AY: Integer): string;
function DesignSceneBounds(const AScene: TTyDesignScene; const AName: string;
  out ABounds: TRect): Boolean;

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
    AScene.Width := Root.Get('width', 0);
    AScene.Height := Root.Get('height', 0);
    AScene.ClientX := Root.Get('clientX', 0);
    AScene.ClientY := Root.Get('clientY', 0);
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
        Inc(Count);
      end;
      SetLength(AScene.Items, Count);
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

function IndexOfItem(const AScene: TTyDesignScene; const AName: string): Integer;
begin
  for Result := 0 to High(AScene.Items) do
    if AScene.Items[Result].Name = AName then
      Exit;
  Result := -1;
end;

function DepthIfShown(const AScene: TTyDesignScene; AIndex: Integer): Integer;
var
  Guard, Parent: Integer;
begin
  Result := 0;
  Guard := 0;
  while (AIndex >= 0) and (Guard <= Length(AScene.Items)) do
  begin
    if not AScene.Items[AIndex].Visible then
      Exit(-1);
    Inc(Result);
    Parent := IndexOfItem(AScene, AScene.Items[AIndex].ParentName);
    AIndex := Parent;
    Inc(Guard);
  end;
end;

function DesignSceneHit(const AScene: TTyDesignScene; AX, AY: Integer): string;
var
  BestDepth, BestZ, Depth, Index: Integer;
  Item: TTyDesignSceneItem;
begin
  Result := '';
  if (AX < 0) or (AY < 0) or (AX >= AScene.Width) or (AY >= AScene.Height) then
    Exit;
  Result := AScene.RootName;
  BestDepth := 0;
  BestZ := -1;
  for Index := 0 to High(AScene.Items) do
  begin
    Item := AScene.Items[Index];
    if not Item.IsControl then
      Continue;
    if (AX < Item.X) or (AY < Item.Y) or (AX >= Item.X + Item.Width) or
      (AY >= Item.Y + Item.Height) then
      Continue;
    Depth := DepthIfShown(AScene, Index);
    if Depth < 0 then
      Continue;
    if (Depth > BestDepth) or ((Depth = BestDepth) and (Item.Z > BestZ)) then
    begin
      BestDepth := Depth;
      BestZ := Item.Z;
      Result := Item.Name;
    end;
  end;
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
  Index := IndexOfItem(AScene, AName);
  Result := (Index >= 0) and AScene.Items[Index].IsControl;
  if Result then
    ABounds := Rect(AScene.Items[Index].X, AScene.Items[Index].Y,
      AScene.Items[Index].X + AScene.Items[Index].Width,
      AScene.Items[Index].Y + AScene.Items[Index].Height);
end;

end.
