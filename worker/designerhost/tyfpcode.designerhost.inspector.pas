unit tyfpcode.designerhost.inspector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs, TypInfo, PropEdits, PropEditUtils,
  GraphPropEdits,
  tyfpcode.design.details, tyfpcode.designerhost.bridge;

type
  TTyPropertyVisitor = class
  private
    FEditors: TFPObjectList;
    procedure Collect(AEditor: TPropertyEditor);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Open(ASelection: TPersistentSelectionList;
      AHook: TPropertyEditorHook);
    procedure OpenChildren(AParent: TPropertyEditor);
    function Find(const AName: string): TPropertyEditor;
    property Editors: TFPObjectList read FEditors;
  end;

  TTyPropertyAction = procedure(AEditor: TPropertyEditor;
    AData: Pointer) of object;

  TTyDesignInspector = class
  private
    FEnvironment: TTyDesignEnvironment;
    FExpanded: TStringList;
    FLists: TStringList;
    FResult: TTyDesignRows;
    FValues: TStringList;
    function ListIndex(AEditor: TPropertyEditor; ASorted: Boolean): Integer;
    procedure AddRows(AVisitor: TTyPropertyVisitor; const APath: string;
      ADepth: Integer);
    procedure CollectValue(const AValue: string);
  public
    constructor Create(AEnvironment: TTyDesignEnvironment);
    destructor Destroy; override;
    function Snapshot(ASelection: TPersistentSelectionList;
      const AExpanded: string): TTyDesignRows;
    function WithEditor(ASelection: TPersistentSelectionList;
      const APath: string; AAction: TTyPropertyAction;
      AData: Pointer): Boolean;
  end;

implementation

const
  DeepestRow = 6;

type
  TTySortedEditors = class(TFPObjectList);

constructor TTyPropertyVisitor.Create;
begin
  inherited Create;
  FEditors := TFPObjectList.Create(True);
end;

destructor TTyPropertyVisitor.Destroy;
begin
  FEditors.Free;
  inherited Destroy;
end;

procedure TTyPropertyVisitor.Collect(AEditor: TPropertyEditor);
begin
  FEditors.Add(AEditor);
end;

function CompareEditors(AFirst, ASecond: Pointer): Integer;
begin
  Result := CompareText(TPropertyEditor(AFirst).GetName,
    TPropertyEditor(ASecond).GetName);
end;

procedure TTyPropertyVisitor.Open(ASelection: TPersistentSelectionList;
  AHook: TPropertyEditorHook);
begin
  FEditors.Clear;
  if ASelection.Count = 0 then
    Exit;
  GetPersistentProperties(ASelection, AllTypeKinds, AHook, @Collect, nil);
  FEditors.Sort(@CompareEditors);
end;

procedure TTyPropertyVisitor.OpenChildren(AParent: TPropertyEditor);
begin
  FEditors.Clear;
  if not (paSubProperties in AParent.GetAttributes) or
    (paDisableSubProperties in AParent.GetAttributes) then
    Exit;
  AParent.GetProperties(@Collect);
  if not (AParent is TSetPropertyEditor) and
    not (AParent is TListPropertyEditor) then
    FEditors.Sort(@CompareEditors);
end;

function TTyPropertyVisitor.Find(const AName: string): TPropertyEditor;
var
  Index: Integer;
begin
  for Index := 0 to FEditors.Count - 1 do
  begin
    Result := TPropertyEditor(FEditors[Index]);
    if SameText(Result.GetName, AName) then
      Exit;
  end;
  Result := nil;
end;

constructor TTyDesignInspector.Create(AEnvironment: TTyDesignEnvironment);
begin
  inherited Create;
  FEnvironment := AEnvironment;
  FExpanded := TStringList.Create;
  FExpanded.CaseSensitive := False;
  FLists := TStringList.Create;
  FLists.CaseSensitive := True;
  FValues := TStringList.Create;
end;

destructor TTyDesignInspector.Destroy;
begin
  FValues.Free;
  FLists.Free;
  FExpanded.Free;
  inherited Destroy;
end;

procedure TTyDesignInspector.CollectValue(const AValue: string);
begin
  FValues.Add(AValue);
end;

function TTyDesignInspector.ListIndex(AEditor: TPropertyEditor;
  ASorted: Boolean): Integer;
var
  Index: Integer;
begin
  FValues.Clear;
  AEditor.GetValues(@CollectValue);
  if ASorted then
    FValues.Sort;
  if FValues.Count = 0 then
    Exit(-1);
  Result := FLists.IndexOf(FValues.Text);
  if Result >= 0 then
    Exit;
  Result := FLists.Add(FValues.Text);
  SetLength(FResult.Lists, FLists.Count);
  SetLength(FResult.Lists[Result], FValues.Count);
  for Index := 0 to FValues.Count - 1 do
    FResult.Lists[Result][Index] := FValues[Index];
end;

procedure TTyDesignInspector.AddRows(AVisitor: TTyPropertyVisitor;
  const APath: string; ADepth: Integer);
var
  Attributes: TPropertyAttributes;
  Children: TTyPropertyVisitor;
  Editor: TPropertyEditor;
  Index, Place: Integer;
  Path, Units: string;
  Row: TTyDesignRow;
begin
  for Index := 0 to AVisitor.Editors.Count - 1 do
  begin
    Editor := TPropertyEditor(AVisitor.Editors[Index]);
    if (ADepth > 0) and (Editor is TMethodPropertyEditor) then
      Continue;
    Row := Default(TTyDesignRow);
    Row.List := -1;
    Row.Depth := ADepth;
    Row.Name := Editor.GetName;
    Path := Row.Name;
    if APath <> '' then
      Path := APath + '.' + Row.Name;
    try
      Attributes := Editor.GetAttributes;
      if Assigned(Editor.GetPropType) then
        Row.TypeText := Editor.GetPropType^.Name;
      if Editor is TMethodPropertyEditor then
      begin
        Row.Kind := drkEvent;
        Row.Signature := MethodSignature(Editor.GetPropType, Units);
      end
      else if Editor is TBoolPropertyEditor then
        Row.Kind := drkBoolean
      else if Editor is TSetElementPropertyEditor then
        Row.Kind := drkBoolean
      else if Editor is TSetPropertyEditor then
        Row.Kind := drkSet
      else if Editor is TColorPropertyEditor then
        Row.Kind := drkColor
      else if paValueList in Attributes then
        Row.Kind := drkList
      else if (paSubProperties in Attributes) and
        not (Editor is TStringPropertyEditor) then
        Row.Kind := drkClass;
      if not Editor.AllEqual then
        Include(Row.Flags, drfMixed)
      else
        Row.Value := Editor.GetVisualValue;
      if (Row.Kind <> drkEvent) and (paValueList in Attributes) then
        Row.List := ListIndex(Editor, paSortList in Attributes);
      if Editor.IsReadOnly or (paReadOnly in Attributes) then
        Include(Row.Flags, drfReadOnly);
      if paDialog in Attributes then
        Include(Row.Flags, drfDialog);
      if paPickList in Attributes then
        Include(Row.Flags, drfListOnly);
      if (paSubProperties in Attributes) and
        not (paDisableSubProperties in Attributes) then
        Include(Row.Flags, drfMore);
      if (Row.Kind <> drkClass) and Editor.ValueIsStreamed then
        Include(Row.Flags, drfModified);
      if Editor.IsRevertableToInherited then
        Include(Row.Flags, drfInherited);
      if (Editor is TComponentOneFormPropertyEditor) or
        (Editor is TComponentPropertyEditor) then
        Include(Row.Flags, drfReference);
    except
      on E: Exception do
      begin
        Row.Value := E.Message;
        Include(Row.Flags, drfReadOnly);
        Exclude(Row.Flags, drfMore);
      end;
    end;
    Place := Length(FResult.Rows);
    SetLength(FResult.Rows, Place + 1);
    FResult.Rows[Place] := Row;
    if not (drfMore in Row.Flags) or (ADepth >= DeepestRow) or
      (FExpanded.IndexOf(Path) < 0) then
      Continue;
    Children := TTyPropertyVisitor.Create;
    try
      try
        Children.OpenChildren(Editor);
        AddRows(Children, Path, ADepth + 1);
      except
        on E: Exception do
          Exclude(FResult.Rows[Place].Flags, drfMore);
      end;
    finally
      Children.Free;
    end;
  end;
end;

function TTyDesignInspector.Snapshot(ASelection: TPersistentSelectionList;
  const AExpanded: string): TTyDesignRows;
var
  Index: Integer;
  Visitor: TTyPropertyVisitor;
begin
  FResult := Default(TTyDesignRows);
  FLists.Clear;
  FExpanded.CommaText := AExpanded;
  for Index := 0 to ASelection.Count - 1 do
  begin
    if Index > 0 then
      FResult.Components := FResult.Components + ',';
    FResult.Components := FResult.Components +
      FEnvironment.PathOf(ASelection[Index]);
  end;
  if ASelection.Count = 1 then
    FResult.ClassText := ASelection[0].ClassName;
  Visitor := TTyPropertyVisitor.Create;
  try
    Visitor.Open(ASelection, FEnvironment.Hook);
    AddRows(Visitor, '', 0);
  finally
    Visitor.Free;
  end;
  Result := FResult;
  FResult := Default(TTyDesignRows);
end;

function TTyDesignInspector.WithEditor(ASelection: TPersistentSelectionList;
  const APath: string; AAction: TTyPropertyAction; AData: Pointer): Boolean;
var
  Cut: Integer;
  Editor: TPropertyEditor;
  Levels: TFPObjectList;
  Rest: string;
  Visitor: TTyPropertyVisitor;
begin
  Result := False;
  Levels := TFPObjectList.Create(True);
  try
    Rest := APath;
    Editor := nil;
    repeat
      Cut := Pos('.', Rest);
      if Cut = 0 then
        Cut := Length(Rest) + 1;
      Visitor := TTyPropertyVisitor.Create;
      Levels.Insert(0, Visitor);
      if Assigned(Editor) then
        Visitor.OpenChildren(Editor)
      else
        Visitor.Open(ASelection, FEnvironment.Hook);
      Editor := Visitor.Find(Copy(Rest, 1, Cut - 1));
      Delete(Rest, 1, Cut);
    until (Rest = '') or not Assigned(Editor);
    if not Assigned(Editor) then
      Exit;
    AAction(Editor, AData);
    Result := True;
  finally
    Levels.Free;
  end;
end;

end.
