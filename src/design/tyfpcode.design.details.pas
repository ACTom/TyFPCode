unit tyfpcode.design.details;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  DesignUnknownUnit = '?';
  DesignSmallIconSize = 16;
  DesignPlaceAnywhere = 'anywhere';

type
  TTyDesignRowKind = (drkText, drkBoolean, drkList, drkColor, drkSet,
    drkClass, drkEvent);

  TTyDesignRowFlag = (drfReadOnly, drfModified, drfDialog, drfMore,
    drfMixed, drfListOnly, drfInherited, drfReference);

  TTyDesignRowLook = (drlPlain, drlReference, drlPart, drlFixed);

  TTyDesignRowFlags = set of TTyDesignRowFlag;

  TTyDesignRow = record
    Name: string;
    Value: string;
    Depth: Integer;
    Kind: TTyDesignRowKind;
    Flags: TTyDesignRowFlags;
    List: Integer;
    TypeText: string;
    Signature: string;
  end;

  TTyDesignRows = record
    Components: string;
    ClassText: string;
    Rows: array of TTyDesignRow;
    Lists: array of TStringArray;
  end;

  TTyDesignComponent = record
    ClassText: string;
    Page: string;
    UnitText: string;
    PackageText: string;
    IsControl: Boolean;
    Icon: Integer;
  end;

  TTyDesignComponents = record
    Items: array of TTyDesignComponent;
    IconFile: string;
    IconSize: Integer;
    IconCount: Integer;
    Problems: TStringArray;
  end;

  TTyDesignVerb = record
    Caption: string;
    Enabled: Boolean;
    Checked: Boolean;
    Depth: Integer;
    Action: string;
  end;

  TTyDesignVerbs = array of TTyDesignVerb;

  TTyDesignMethodNeed = record
    Name: string;
    Signature: string;
    Units: TStringArray;
  end;

  TTyDesignRename = record
    FromName: string;
    ToName: string;
  end;

  TTyDesignChange = record
    Changed: Boolean;
    Lfm: string;
    LabelText: string;
    Selection: TStringArray;
    Scene: string;
    ShowMethod: string;
    Methods: array of TTyDesignMethodNeed;
    Renames: array of TTyDesignRename;
    Units: TStringArray;
  end;

  TTyDesignPlace = record
    Name: string;
    Left, Top, Width, Height: Integer;
  end;

  TTyDesignPlaces = array of TTyDesignPlace;

function EncodeDesignRows(const ARows: TTyDesignRows): string;
function DesignRowLook(const ARows: TTyDesignRows; AIndex: Integer
  ): TTyDesignRowLook;
function DecodeDesignRows(const AText: string; out ARows: TTyDesignRows;
  out AReason: string): Boolean;
function EncodeDesignComponents(const AItems: TTyDesignComponents): string;
function DecodeDesignComponents(const AText: string;
  out AItems: TTyDesignComponents; out AReason: string): Boolean;
function EncodeDesignVerbs(const AVerbs: TTyDesignVerbs): string;
function DecodeDesignVerbs(const AText: string; out AVerbs: TTyDesignVerbs;
  out AReason: string): Boolean;
function EncodeDesignChange(const AChange: TTyDesignChange): string;
function DecodeDesignChange(const AText: string;
  out AChange: TTyDesignChange; out AReason: string): Boolean;
function EncodeDesignPlaces(const APlaces: TTyDesignPlaces): string;
function DecodeDesignPlaces(const AText: string; out APlaces: TTyDesignPlaces;
  out AReason: string): Boolean;
function DesignRowPath(const ARows: TTyDesignRows; AIndex: Integer): string;
function JoinNames(const ANames: TStringArray): string;
function SplitNames(const AText: string): TStringArray;

implementation

uses
  fpjson, jsonparser, jsonscanner;

function JoinNames(const ANames: TStringArray): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(ANames) do
  begin
    if Index > 0 then
      Result := Result + ',';
    Result := Result + ANames[Index];
  end;
end;

function SplitNames(const AText: string): TStringArray;
var
  Cut: Integer;
  Rest: string;
begin
  Result := nil;
  Rest := AText;
  while Rest <> '' do
  begin
    Cut := Pos(',', Rest);
    if Cut = 0 then
      Cut := Length(Rest) + 1;
    if Cut > 1 then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Copy(Rest, 1, Cut - 1);
    end;
    Delete(Rest, 1, Cut);
  end;
end;

function TextList(const AItems: TStringArray): TJSONArray;
var
  Item: string;
begin
  Result := TJSONArray.Create;
  for Item in AItems do
    Result.Add(Item);
end;

function ReadTextList(AData: TJSONData): TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  if not (AData is TJSONArray) then
    Exit;
  SetLength(Result, AData.Count);
  for Index := 0 to AData.Count - 1 do
    Result[Index] := AData.Items[Index].AsString;
end;

function Finish(AData: TJSONData): string;
begin
  try
    Result := AData.AsJSON;
  finally
    AData.Free;
  end;
end;

function Parse(const AText, AWhat: string; AWanted: TJSONDataClass;
  out AData: TJSONData; out AReason: string): Boolean;
var
  Parser: TJSONParser;
begin
  AData := nil;
  AReason := '';
  Parser := TJSONParser.Create(AText, [joUTF8]);
  try
    try
      AData := Parser.Parse;
    except
      on E: Exception do
        AReason := 'the ' + AWhat + ' is not JSON: ' + E.Message;
    end;
  finally
    Parser.Free;
  end;
  Result := AData is AWanted;
  if Result then
    Exit;
  if AReason = '' then
    AReason := 'the ' + AWhat + ' holds something else.';
  FreeAndNil(AData);
end;

function EncodeDesignRows(const ARows: TTyDesignRows): string;
var
  Bits: Integer;
  Flag: TTyDesignRowFlag;
  Index: Integer;
  Lists, Rows: TJSONArray;
  Root: TJSONObject;
begin
  Root := TJSONObject.Create;
  Root.Add('of', ARows.Components);
  Root.Add('class', ARows.ClassText);
  Rows := TJSONArray.Create;
  Root.Add('rows', Rows);
  for Index := 0 to High(ARows.Rows) do
    with ARows.Rows[Index] do
    begin
      Bits := 0;
      for Flag in Flags do
        Bits := Bits or (1 shl Ord(Flag));
      Rows.Add(TJSONArray.Create([Name, Value, Depth, Ord(Kind), Bits, List,
        TypeText, Signature]));
    end;
  Lists := TJSONArray.Create;
  Root.Add('lists', Lists);
  for Index := 0 to High(ARows.Lists) do
    Lists.Add(TextList(ARows.Lists[Index]));
  Result := Finish(Root);
end;

function DecodeDesignRows(const AText: string; out ARows: TTyDesignRows;
  out AReason: string): Boolean;
var
  Data: TJSONData;
  Flag: TTyDesignRowFlag;
  Index: Integer;
  Lists, Row, Rows: TJSONArray;
begin
  ARows := Default(TTyDesignRows);
  Result := Parse(AText, 'inspector', TJSONObject, Data,
    AReason);
  if not Result then
    Exit;
  try
    try
      ARows.Components := TJSONObject(Data).Get('of', '');
      ARows.ClassText := TJSONObject(Data).Get('class', '');
      Rows := TJSONObject(Data).Arrays['rows'];
      SetLength(ARows.Rows, Rows.Count);
      for Index := 0 to Rows.Count - 1 do
      begin
        Row := Rows.Arrays[Index];
        ARows.Rows[Index].Name := Row.Strings[0];
        ARows.Rows[Index].Value := Row.Strings[1];
        ARows.Rows[Index].Depth := Row.Integers[2];
        ARows.Rows[Index].Kind := TTyDesignRowKind(Row.Integers[3]);
        for Flag := Low(TTyDesignRowFlag) to High(TTyDesignRowFlag) do
          if Row.Integers[4] and (1 shl Ord(Flag)) <> 0 then
            Include(ARows.Rows[Index].Flags, Flag);
        ARows.Rows[Index].List := Row.Integers[5];
        ARows.Rows[Index].TypeText := Row.Strings[6];
        ARows.Rows[Index].Signature := Row.Strings[7];
      end;
      Lists := TJSONObject(Data).Arrays['lists'];
      SetLength(ARows.Lists, Lists.Count);
      for Index := 0 to Lists.Count - 1 do
        ARows.Lists[Index] := ReadTextList(Lists[Index]);
    except
      on E: Exception do
      begin
        AReason := 'the inspector is malformed: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Data.Free;
  end;
end;

function DesignRowLook(const ARows: TTyDesignRows; AIndex: Integer
  ): TTyDesignRowLook;
var
  Depth, Index: Integer;
begin
  Result := drlPlain;
  with ARows.Rows[AIndex] do
  begin
    if drfReference in Flags then
      Exit(drlReference);
    if (Kind = drkText) and (drfReadOnly in Flags) and
      (Flags * [drfDialog, drfMore] = []) then
      Exit(drlFixed);
  end;
  Depth := ARows.Rows[AIndex].Depth;
  Index := AIndex - 1;
  while (Depth > 0) and (Index >= 0) do
  begin
    if ARows.Rows[Index].Depth < Depth then
    begin
      if (ARows.Rows[Index].Kind = drkClass) or
        (drfReference in ARows.Rows[Index].Flags) then
        Exit(drlPart);
      Depth := ARows.Rows[Index].Depth;
    end;
    Dec(Index);
  end;
end;

function EncodeDesignComponents(const AItems: TTyDesignComponents): string;
var
  Index: Integer;
  Items: TJSONArray;
  Root: TJSONObject;
begin
  Root := TJSONObject.Create;
  Items := TJSONArray.Create;
  Root.Add('items', Items);
  for Index := 0 to High(AItems.Items) do
    with AItems.Items[Index] do
      Items.Add(TJSONArray.Create([ClassText, Page, UnitText, PackageText,
        Ord(IsControl), Icon]));
  Root.Add('icons', AItems.IconFile);
  Root.Add('size', AItems.IconSize);
  Root.Add('count', AItems.IconCount);
  Root.Add('problems', TextList(AItems.Problems));
  Result := Finish(Root);
end;

function DecodeDesignComponents(const AText: string;
  out AItems: TTyDesignComponents; out AReason: string): Boolean;
var
  Data: TJSONData;
  Index: Integer;
  Items, Item: TJSONArray;
begin
  AItems := Default(TTyDesignComponents);
  Result := Parse(AText, 'catalog', TJSONObject, Data,
    AReason);
  if not Result then
    Exit;
  try
    try
      Items := TJSONObject(Data).Arrays['items'];
      SetLength(AItems.Items, Items.Count);
      for Index := 0 to Items.Count - 1 do
      begin
        Item := Items.Arrays[Index];
        AItems.Items[Index].ClassText := Item.Strings[0];
        AItems.Items[Index].Page := Item.Strings[1];
        AItems.Items[Index].UnitText := Item.Strings[2];
        AItems.Items[Index].PackageText := Item.Strings[3];
        AItems.Items[Index].IsControl := Item.Integers[4] <> 0;
        AItems.Items[Index].Icon := Item.Integers[5];
      end;
      AItems.IconFile := TJSONObject(Data).Get('icons', '');
      AItems.IconSize := TJSONObject(Data).Get('size', 0);
      AItems.IconCount := TJSONObject(Data).Get('count', 0);
      AItems.Problems := ReadTextList(TJSONObject(Data).Find('problems'));
    except
      on E: Exception do
      begin
        AReason := 'the catalog is malformed: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Data.Free;
  end;
end;

function EncodeDesignVerbs(const AVerbs: TTyDesignVerbs): string;
var
  Index: Integer;
  Root: TJSONArray;
begin
  Root := TJSONArray.Create;
  for Index := 0 to High(AVerbs) do
    Root.Add(TJSONArray.Create([AVerbs[Index].Caption,
      Ord(AVerbs[Index].Enabled), Ord(AVerbs[Index].Checked),
      AVerbs[Index].Depth, AVerbs[Index].Action]));
  Result := Finish(Root);
end;

function DecodeDesignVerbs(const AText: string; out AVerbs: TTyDesignVerbs;
  out AReason: string): Boolean;
var
  Data: TJSONData;
  Index: Integer;
begin
  AVerbs := nil;
  Result := Parse(AText, 'action list', TJSONArray, Data,
    AReason);
  if not Result then
    Exit;
  try
    try
      SetLength(AVerbs, Data.Count);
      for Index := 0 to Data.Count - 1 do
      begin
        AVerbs[Index].Caption := TJSONArray(Data).Arrays[Index].Strings[0];
        AVerbs[Index].Enabled :=
          TJSONArray(Data).Arrays[Index].Integers[1] <> 0;
        AVerbs[Index].Checked :=
          TJSONArray(Data).Arrays[Index].Integers[2] <> 0;
        AVerbs[Index].Depth := TJSONArray(Data).Arrays[Index].Integers[3];
        AVerbs[Index].Action := TJSONArray(Data).Arrays[Index].Strings[4];
      end;
    except
      on E: Exception do
      begin
        AReason := 'the action list is malformed: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Data.Free;
  end;
end;

function EncodeDesignChange(const AChange: TTyDesignChange): string;
var
  Index: Integer;
  Methods, Renames: TJSONArray;
  Root: TJSONObject;
begin
  Root := TJSONObject.Create;
  Root.Add('changed', AChange.Changed);
  Root.Add('lfm', AChange.Lfm);
  Root.Add('label', AChange.LabelText);
  Root.Add('selection', TextList(AChange.Selection));
  Root.Add('scene', AChange.Scene);
  Root.Add('show', AChange.ShowMethod);
  Methods := TJSONArray.Create;
  Root.Add('methods', Methods);
  for Index := 0 to High(AChange.Methods) do
    Methods.Add(TJSONArray.Create([AChange.Methods[Index].Name,
      AChange.Methods[Index].Signature,
      TextList(AChange.Methods[Index].Units)]));
  Renames := TJSONArray.Create;
  Root.Add('renames', Renames);
  for Index := 0 to High(AChange.Renames) do
    Renames.Add(TJSONArray.Create([AChange.Renames[Index].FromName,
      AChange.Renames[Index].ToName]));
  Root.Add('units', TextList(AChange.Units));
  Result := Finish(Root);
end;

function DecodeDesignChange(const AText: string;
  out AChange: TTyDesignChange; out AReason: string): Boolean;
var
  Data: TJSONData;
  Index: Integer;
  List: TJSONArray;
  Root: TJSONObject;
begin
  AChange := Default(TTyDesignChange);
  Result := Parse(AText, 'change', TJSONObject, Data,
    AReason);
  if not Result then
    Exit;
  try
    try
      Root := TJSONObject(Data);
      AChange.Changed := Root.Get('changed', False);
      AChange.Lfm := Root.Get('lfm', '');
      AChange.LabelText := Root.Get('label', '');
      AChange.Selection := ReadTextList(Root.Find('selection'));
      AChange.Scene := Root.Get('scene', '');
      AChange.ShowMethod := Root.Get('show', '');
      List := Root.Arrays['methods'];
      SetLength(AChange.Methods, List.Count);
      for Index := 0 to List.Count - 1 do
      begin
        AChange.Methods[Index].Name := List.Arrays[Index].Strings[0];
        AChange.Methods[Index].Signature := List.Arrays[Index].Strings[1];
        AChange.Methods[Index].Units := ReadTextList(
          List.Arrays[Index].Items[2]);
      end;
      List := Root.Arrays['renames'];
      SetLength(AChange.Renames, List.Count);
      for Index := 0 to List.Count - 1 do
      begin
        AChange.Renames[Index].FromName := List.Arrays[Index].Strings[0];
        AChange.Renames[Index].ToName := List.Arrays[Index].Strings[1];
      end;
      AChange.Units := ReadTextList(Root.Find('units'));
    except
      on E: Exception do
      begin
        AReason := 'the change is malformed: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Data.Free;
  end;
end;

function EncodeDesignPlaces(const APlaces: TTyDesignPlaces): string;
var
  Index: Integer;
  Root: TJSONArray;
begin
  Root := TJSONArray.Create;
  for Index := 0 to High(APlaces) do
    Root.Add(TJSONArray.Create([APlaces[Index].Name, APlaces[Index].Left,
      APlaces[Index].Top, APlaces[Index].Width, APlaces[Index].Height]));
  Result := Finish(Root);
end;

function DecodeDesignPlaces(const AText: string; out APlaces: TTyDesignPlaces;
  out AReason: string): Boolean;
var
  Data: TJSONData;
  Index: Integer;
  Item: TJSONArray;
begin
  APlaces := nil;
  Result := Parse(AText, 'place list', TJSONArray, Data,
    AReason);
  if not Result then
    Exit;
  try
    try
      SetLength(APlaces, Data.Count);
      for Index := 0 to Data.Count - 1 do
      begin
        Item := TJSONArray(Data).Arrays[Index];
        APlaces[Index].Name := Item.Strings[0];
        APlaces[Index].Left := Item.Integers[1];
        APlaces[Index].Top := Item.Integers[2];
        APlaces[Index].Width := Item.Integers[3];
        APlaces[Index].Height := Item.Integers[4];
      end;
    except
      on E: Exception do
      begin
        AReason := 'the place list is malformed: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Data.Free;
  end;
end;

function DesignRowPath(const ARows: TTyDesignRows; AIndex: Integer): string;
var
  Depth, Index: Integer;
begin
  Result := ARows.Rows[AIndex].Name;
  Depth := ARows.Rows[AIndex].Depth;
  for Index := AIndex - 1 downto 0 do
    if ARows.Rows[Index].Depth < Depth then
    begin
      Result := ARows.Rows[Index].Name + '.' + Result;
      Depth := ARows.Rows[Index].Depth;
      if Depth = 0 then
        Break;
    end;
end;

end.
