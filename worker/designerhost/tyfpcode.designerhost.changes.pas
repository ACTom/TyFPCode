unit tyfpcode.designerhost.changes;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, TypInfo, Controls, Menus, PropEdits, PropEditUtils,
  tyfpcode.design.details, tyfpcode.designerhost.forms,
  tyfpcode.designerhost.bridge, tyfpcode.designerhost.inspector;

const
  DesignAnchorKinds: array[0..3] of TAnchorKind = (akLeft, akTop, akRight,
    akBottom);

type
  ETyDesignChange = class(Exception);

  TTyDesignRequest = record
    Operation: string;
    Selection: TStringArray;
    Name: string;
    Value: string;
    Parent: string;
    ClassText: string;
    Left, Top, Width, Height: Integer;
    Text: string;
  end;

  TTyDesignChanges = class
  private
    FEnvironment: TTyDesignEnvironment;
    FInspector: TTyDesignInspector;
    FLabel: string;
    FRenames: array of TTyDesignRename;
    function Chosen(const ARequest: TTyDesignRequest): TPersistentSelectionList;
    function ComponentAt(const APath: string): TComponent;
    function ParentFor(AClass: TClass; AStart: TComponent): TComponent;
    function PropertyLabel(const ARequest: TTyDesignRequest): string;
    procedure ApplyValue(AEditor: TPropertyEditor; AData: Pointer);
    procedure ApplyDefault(AEditor: TPropertyEditor; AData: Pointer);
    procedure ApplyEvent(AEditor: TPropertyEditor; AData: Pointer);
    procedure ApplyDialog(AEditor: TPropertyEditor; AData: Pointer);
    procedure FindFreePlace(AParent: TComponent; AWithIcon: Boolean;
      var APlace: TPoint);
    procedure ChangeBounds(const ARequest: TTyDesignRequest);
    procedure ChangeCreate(const ARequest: TTyDesignRequest);
    procedure ChangeDefault(const ARequest: TTyDesignRequest);
    procedure ChangeDelete(const ARequest: TTyDesignRequest);
    procedure ChangeOrder(const ARequest: TTyDesignRequest);
    procedure ChangePlace(const ARequest: TTyDesignRequest);
    procedure ChangeAnchor(const ARequest: TTyDesignRequest);
    procedure PlaceBeside(AComponent, AAnchor: TComponent;
      ABefore: Boolean);
    procedure TakeInto(AComponent, AParent: TComponent);
    procedure ChangeParent(const ARequest: TTyDesignRequest);
    procedure ChangePaste(const ARequest: TTyDesignRequest);
    procedure ChangeProperty(const ARequest: TTyDesignRequest);
    procedure ChangeRename(const ARequest: TTyDesignRequest);
    procedure ChangeTabOrder(const ARequest: TTyDesignRequest);
    function MenuAt(const APath: string): TMenuItem;
    procedure ChangeMenuAdd(const ARequest: TTyDesignRequest);
    procedure ChangeMenuMove(const ARequest: TTyDesignRequest);
    procedure ChangeVerb(const ARequest: TTyDesignRequest);
    procedure Place(AComponent: TComponent; ALeft, ATop: Integer);
    procedure Remove(AComponent: TComponent);
    procedure RenameHandlers(AComponent: TComponent; const AOld, ANew,
      AOldClass: string);
    procedure SelectComponents(AComponents: TFPList);
  public
    constructor Create(AEnvironment: TTyDesignEnvironment;
      AInspector: TTyDesignInspector);
    procedure Run(const ARequest: TTyDesignRequest);
    function Verbs(const ASelection: TStringArray): TTyDesignVerbs;
    function Copy_(const ASelection: TStringArray): string;
    property LabelText: string read FLabel;
    function Renames: TTyDesignChange;
  end;

function LeftOf(AComponent: TComponent): Integer;
function TopOf(AComponent: TComponent): Integer;

function DesignSpacing(AControl: TControl; AKind: TAnchorKind): Integer;

implementation

uses
  Types, Math, Forms, ComponentEditors, tyfpcode.design.scene,
  tyfpcode.designerhost.classes;

type
  TTyControlAccess = class(TControl);
  TTyWinControlAccess = class(TWinControl);

resourcestring
  ChangeUnknownComponent = 'the form has no component "%s".';
  ChangeUnknownClass = 'the class %s is not registered.';
  ChangeUnknownProperty = 'the selection has no property "%s".';
  ChangeKeepsRoot = 'the form itself cannot be deleted.';
  ChangeKeepsInherited =
    '%s comes from the ancestor and can only be deleted there.';
  ChangeKeepsInFrame =
    '%s belongs to the frame and can only be deleted there.';
  ChangeNoParent = '%s cannot be placed on %s.';
  ChangeIntoItself = '%s cannot move into itself.';
  ChangeNameTaken = 'the name "%s" is taken.';
  ChangeNameInvalid = '"%s" is not a name.';
  ChangeNoSuchValue = '%s does not take the value "%s".';
  ChangeNoMenu = '%s is no menu.';
  ChangeNotBeside = '%s cannot stand beside %s.';
  ChangeNoAnchor = '%s can be anchored to its parent and to what stands in it, not to %s.';
  ChangeNoVerb = '%s offers no such action.';

function LeftOf(AComponent: TComponent): Integer;
begin
  Result := LongRec(AComponent.DesignInfo).Lo;
  Result := SmallInt(Result);
end;

function TopOf(AComponent: TComponent): Integer;
begin
  Result := LongRec(AComponent.DesignInfo).Hi;
  Result := SmallInt(Result);
end;

constructor TTyDesignChanges.Create(AEnvironment: TTyDesignEnvironment;
  AInspector: TTyDesignInspector);
begin
  inherited Create;
  FEnvironment := AEnvironment;
  FInspector := AInspector;
end;

function TTyDesignChanges.ComponentAt(const APath: string): TComponent;
var
  Found: TPersistent;
begin
  Found := FEnvironment.PersistentAt(APath);
  if not (Found is TComponent) then
    raise ETyDesignChange.CreateFmt(ChangeUnknownComponent, [APath]);
  Result := TComponent(Found);
end;

function TTyDesignChanges.Chosen(
  const ARequest: TTyDesignRequest): TPersistentSelectionList;
var
  Found: TPersistent;
  Path: string;
begin
  Result := FEnvironment.Selection;
  Result.BeginUpdate;
  try
    Result.Clear;
    for Path in ARequest.Selection do
    begin
      Found := FEnvironment.PersistentAt(Path);
      if not Assigned(Found) then
        raise ETyDesignChange.CreateFmt(ChangeUnknownComponent, [Path]);
      Result.Add(Found);
    end;
  finally
    Result.EndUpdate;
  end;
end;

procedure TTyDesignChanges.SelectComponents(AComponents: TFPList);
var
  Index: Integer;
  Items: array of TPersistent;
begin
  SetLength(Items, AComponents.Count);
  for Index := 0 to AComponents.Count - 1 do
    Items[Index] := TPersistent(AComponents[Index]);
  FEnvironment.Select(Items);
end;

function TTyDesignChanges.PropertyLabel(
  const ARequest: TTyDesignRequest): string;
begin
  if Length(ARequest.Selection) = 1 then
    Result := 'Set ' + ARequest.Selection[0] + '.' + ARequest.Name
  else
    Result := 'Set ' + ARequest.Name + ' of ' +
      IntToStr(Length(ARequest.Selection)) + ' components';
end;

procedure TTyDesignChanges.Place(AComponent: TComponent; ALeft,
  ATop: Integer);
begin
  AComponent.DesignInfo := LongInt(LongWord(Word(ALeft)) or
    (LongWord(Word(ATop)) shl 16));
end;

procedure TTyDesignChanges.ChangeBounds(const ARequest: TTyDesignRequest);
var
  Component: TComponent;
  Index: Integer;
  Places: TTyDesignPlaces;
  Reason: string;
begin
  if not DecodeDesignPlaces(ARequest.Text, Places, Reason) then
    raise ETyDesignChange.Create(Reason);
  for Index := 0 to High(Places) do
  begin
    Component := ComponentAt(Places[Index].Name);
    if Component = FEnvironment.Root then
    begin
      if Component is TControl then
        TControl(Component).SetBounds(TControl(Component).Left,
          TControl(Component).Top, Places[Index].Width, Places[Index].Height);
    end
    else if Component is TControl then
      TControl(Component).SetBounds(Places[Index].Left, Places[Index].Top,
        Places[Index].Width, Places[Index].Height)
    else
      Place(Component, Places[Index].Left, Places[Index].Top);
  end;
  FLabel := ARequest.Value;
  if FLabel = '' then
    FLabel := 'Move';
  if Length(Places) = 1 then
    FLabel := FLabel + ' ' + Places[0].Name
  else
    FLabel := FLabel + ' ' + IntToStr(Length(Places)) + ' components';
  FEnvironment.NoteChange;
end;

function TTyDesignChanges.ParentFor(AClass: TClass;
  AStart: TComponent): TComponent;
begin
  Result := AStart;
  if not AClass.InheritsFrom(TControl) then
    Exit(FEnvironment.Root);
  while Assigned(Result) and (Result <> FEnvironment.Root) and
    (not FEnvironment.AcceptsChildren(Result) or
    (Result.Owner <> FEnvironment.Root) or
    (csInline in Result.ComponentState)) do
    if Result is TControl then
      Result := TControl(Result).Parent
    else
      Result := FEnvironment.Root;
  if not Assigned(Result) then
    Result := FEnvironment.Root;
end;

procedure TTyDesignChanges.FindFreePlace(AParent: TComponent;
  AWithIcon: Boolean; var APlace: TPoint);
var
  Index, Step, Strip: Integer;
  Moved: Boolean;
  Other: TControl;
  Window: TWinControl;
begin
  Step := APlace.X;
  if AParent is TWinControl then
  begin
    Window := TWinControl(AParent);
    Strip := 0;
    for Index := 0 to Window.ControlCount - 1 do
    begin
      Other := Window.Controls[Index];
      if (Other.Align = alTop) and Other.Visible then
        Strip := Max(Strip, Other.Top + Other.Height);
    end;
    Inc(APlace.Y, Strip);
  end;
  repeat
    Moved := False;
    if AWithIcon then
    begin
      for Index := 0 to FEnvironment.Root.ComponentCount - 1 do
        if not (FEnvironment.Root.Components[Index] is TControl) and
          (Abs(LeftOf(FEnvironment.Root.Components[Index]) - APlace.X) <
          DesignSceneIconSize) and
          (Abs(TopOf(FEnvironment.Root.Components[Index]) - APlace.Y) <
          DesignSceneIconSize) then
        begin
          APlace.X := LeftOf(FEnvironment.Root.Components[Index]) +
            DesignSceneIconSize + Step;
          Moved := True;
        end;
    end
    else if AParent is TWinControl then
      for Index := 0 to Window.ControlCount - 1 do
        if (Window.Controls[Index].Left = APlace.X) and
          (Window.Controls[Index].Top = APlace.Y) then
        begin
          APlace.Offset(Step, Step);
          Moved := True;
        end;
  until not Moved or (Step <= 0);
end;

procedure TTyDesignChanges.ChangeCreate(const ARequest: TTyDesignRequest);
var
  Spot: TPoint;
  ClassRef: TPersistentClass;
  Component, Parent: TComponent;
  Control: TControl;
  Height, Width: Integer;
begin
  ClassRef := GetClass(ARequest.ClassText);
  Parent := FEnvironment.Root;
  if ARequest.Parent <> '' then
    Parent := ComponentAt(ARequest.Parent);
  if Assigned(ClassRef) and not ClassRef.InheritsFrom(TComponent) then
    raise ETyDesignChange.CreateFmt(ChangeUnknownClass, [ARequest.ClassText]);
  if not Assigned(ClassRef) or IsDesignerBase(ClassRef) then
  begin
    Parent := ParentFor(TControl, Parent);
    if not FEnvironment.AcceptsChildren(Parent) then
      raise ETyDesignChange.CreateFmt(ChangeNoParent, [ARequest.ClassText,
        Parent.Name]);
    Component := FEnvironment.Forms.CreateFrame(ARequest.ClassText,
      FEnvironment.Root);
  end
  else
  begin
    Parent := ParentFor(ClassRef, Parent);
    if ClassRef.InheritsFrom(TControl) and
      not FEnvironment.AcceptsChildren(Parent) then
      raise ETyDesignChange.CreateFmt(ChangeNoParent, [ARequest.ClassText,
        Parent.Name]);
    Component := TComponent(ClassRef.NewInstance);
    TTyDesignState.Mark(Component, False);
    TTyDesignState.LeaveDesignInstance(Component);
    Component.Create(FEnvironment.Root);
  end;
  try
    Spot := Point(ARequest.Left, ARequest.Top);
    if ARequest.Value = DesignPlaceAnywhere then
      FindFreePlace(Parent, not (Component is TControl), Spot);
    Component.Name := FEnvironment.UniqueName(Component.ClassName,
      FEnvironment.Root);
    if Component is TControl then
    begin
      Control := TControl(Component);
      Width := ARequest.Width;
      if Width <= 0 then
        Width := Control.Width;
      Height := ARequest.Height;
      if Height <= 0 then
        Height := Control.Height;
      Control.SetBounds(Spot.X, Spot.Y, Width, Height);
      Control.Parent := TWinControl(Parent);
      Control.SetBounds(Spot.X, Spot.Y, Width, Height);
    end
    else
      Place(Component, Spot.X, Spot.Y);
  except
    Component.Free;
    raise;
  end;
  FEnvironment.Hook.PersistentAdded(Component, True);
  FEnvironment.WantUnitsOf(Component);
  FEnvironment.Select([Component]);
  FLabel := 'Create ' + Component.Name;
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.Remove(AComponent: TComponent);
var
  Child: TComponent;
  Children, Leftovers: TFPList;
  Index: Integer;

  function Lives(ACandidate: Pointer): Boolean;
  var
    Position: Integer;
  begin
    for Position := 0 to FEnvironment.Root.ComponentCount - 1 do
      if Pointer(FEnvironment.Root.Components[Position]) = ACandidate then
        Exit(True);
    Result := False;
  end;

begin
  Children := TFPList.Create;
  try
    for Index := 0 to FEnvironment.Root.ComponentCount - 1 do
    begin
      Child := FEnvironment.Root.Components[Index];
      if Child.HasParent and (Child.GetParentComponent = AComponent) and
        not ((Child is TWinControl) and
        TWinControl(Child).IsSpecialSubControl) then
        Children.Add(Child);
    end;
    for Index := Children.Count - 1 downto 0 do
      if Lives(Children[Index]) then
        Remove(TComponent(Children[Index]));
  finally
    Children.Free;
  end;
  Leftovers := TFPList.Create;
  try
    if AComponent is TWinControl then
      for Index := 0 to TWinControl(AComponent).ControlCount - 1 do
        if (TWinControl(AComponent).Controls[Index] is TWinControl) and
          TWinControl(TWinControl(AComponent).Controls[Index]).
          IsSpecialSubControl then
          Leftovers.Add(TWinControl(AComponent).Controls[Index]);
    FEnvironment.Hook.PersistentDeleting(AComponent);
    FEnvironment.Selection.Remove(AComponent);
    AComponent.Free;
    for Index := 0 to Leftovers.Count - 1 do
      if Lives(Leftovers[Index]) then
        TComponent(Leftovers[Index]).Free;
  finally
    Leftovers.Free;
  end;
end;

procedure TTyDesignChanges.ChangeDelete(const ARequest: TTyDesignRequest);
var
  Component, Heir: TComponent;
  Index: Integer;
  Path: string;
  Victims: TFPList;
begin
  Victims := TFPList.Create;
  try
    Heir := nil;
    for Path in ARequest.Selection do
    begin
      Component := ComponentAt(Path);
      if Component = FEnvironment.Root then
        raise ETyDesignChange.Create(ChangeKeepsRoot);
      if csAncestor in Component.ComponentState then
        if Component.Owner <> FEnvironment.Root then
          raise ETyDesignChange.CreateFmt(ChangeKeepsInFrame, [Path])
        else
          raise ETyDesignChange.CreateFmt(ChangeKeepsInherited, [Path]);
      Victims.Add(Component);
    end;
    if Victims.Count > 0 then
    begin
      Heir := TComponent(Victims[0]).GetParentComponent;
      while Assigned(Heir) and (Victims.IndexOf(Heir) >= 0) do
        Heir := Heir.GetParentComponent;
      if not Assigned(Heir) then
        Heir := FEnvironment.Root;
    end;
    if Victims.Count = 1 then
      FLabel := 'Delete ' + ARequest.Selection[0]
    else
      FLabel := 'Delete ' + IntToStr(Victims.Count) + ' components';
    for Index := 0 to High(ARequest.Selection) do
    begin
      Component := TComponent(FEnvironment.PersistentAt(
        ARequest.Selection[Index]));
      if Assigned(Component) then
        Remove(Component);
    end;
    if Assigned(Heir) and (Heir.Owner <> FEnvironment.Root) and
      (Heir <> FEnvironment.Root) then
      Heir := FEnvironment.Root;
    FEnvironment.Select([Heir]);
  finally
    Victims.Free;
  end;
  FEnvironment.NoteChange;
end;

type
  PTyValue = ^string;

procedure TTyDesignChanges.ApplyValue(AEditor: TPropertyEditor;
  AData: Pointer);
begin
  if (AEditor.ClassType = TEnumPropertyEditor) and
    (GetEnumValue(AEditor.GetPropType, PTyValue(AData)^) < 0) then
    raise ETyDesignChange.CreateFmt(ChangeNoSuchValue, [AEditor.GetName,
      PTyValue(AData)^]);
  AEditor.SetValue(PTyValue(AData)^);
end;

procedure TTyDesignChanges.ApplyDefault(AEditor: TPropertyEditor;
  AData: Pointer);
var
  Nothing: TMethod;
begin
  if AEditor is TMethodPropertyEditor then
  begin
    Nothing.Code := nil;
    Nothing.Data := nil;
    AEditor.SetMethodValue(Nothing);
  end
  else if AEditor.IsRevertableToInherited then
    AEditor.RevertToInherited
  else if (AEditor is TPersistentPropertyEditor) then
    AEditor.SetPtrValue(nil)
  else
    AEditor.SetValue(AEditor.GetDefaultValue);
end;

procedure TTyDesignChanges.ApplyEvent(AEditor: TPropertyEditor;
  AData: Pointer);
begin
  if PTyValue(AData)^ = '' then
    AEditor.SetMethodValue(FEnvironment.Forms.Methods.MethodNamed(''))
  else
    AEditor.SetMethodValue(FEnvironment.Hook.CreateMethod(PTyValue(AData)^,
      AEditor.GetPropType, nil, ''));
end;

procedure TTyDesignChanges.ApplyDialog(AEditor: TPropertyEditor;
  AData: Pointer);
begin
  AEditor.Edit;
end;

procedure TTyDesignChanges.ChangeProperty(const ARequest: TTyDesignRequest);
var
  Action: TTyPropertyAction;
  Value: string;
begin
  case ARequest.Operation of
    'reset': Action := @ApplyDefault;
    'event': Action := @ApplyEvent;
    'edit': Action := @ApplyDialog;
  else
    Action := @ApplyValue;
  end;
  Value := ARequest.Value;
  FLabel := PropertyLabel(ARequest);
  if not FInspector.WithEditor(Chosen(ARequest), ARequest.Name, Action,
    @Value) then
    raise ETyDesignChange.CreateFmt(ChangeUnknownProperty, [ARequest.Name]);
end;

procedure TTyDesignChanges.RenameHandlers(AComponent: TComponent;
  const AOld, ANew, AOldClass: string);
var
  Count, Index: Integer;
  Current, Expected, Wanted: string;
  Properties: PPropList;
begin
  Count := GetPropList(AComponent, Properties);
  try
    for Index := 0 to Count - 1 do
    begin
      if Properties^[Index]^.PropType^.Kind <> tkMethod then
        Continue;
      Current := DesignMethodName(GetMethodProp(AComponent,
        Properties^[Index]));
      if Current = '' then
        Continue;
      Expected := TMethodPropertyEditor.GetDefaultMethodName(
        FEnvironment.Root, AComponent, AOldClass, AOld,
        Properties^[Index]^.Name);
      Wanted := TMethodPropertyEditor.GetDefaultMethodName(
        FEnvironment.Root, AComponent, FEnvironment.Root.ClassName, ANew,
        Properties^[Index]^.Name);
      if not SameText(Current, Expected) or SameText(Current, Wanted) then
        Continue;
      FEnvironment.Forms.Methods.Rename(Current, Wanted);
      SetLength(FRenames, Length(FRenames) + 1);
      FRenames[High(FRenames)].FromName := Current;
      FRenames[High(FRenames)].ToName := Wanted;
    end;
  finally
    if Count > 0 then
      FreeMem(Properties);
  end;
end;

procedure TTyDesignChanges.ChangeRename(const ARequest: TTyDesignRequest);
var
  Component: TComponent;
  NewClass, OldClass, OldName: string;
begin
  Component := ComponentAt(ARequest.Selection[0]);
  OldName := Component.Name;
  if not IsValidIdent(ARequest.Value) then
    raise ETyDesignChange.CreateFmt(ChangeNameInvalid, [ARequest.Value]);
  if not SameText(OldName, ARequest.Value) and
    (Assigned(FEnvironment.Root.FindComponent(ARequest.Value)) or
    SameText(FEnvironment.Root.Name, ARequest.Value)) then
    raise ETyDesignChange.CreateFmt(ChangeNameTaken, [ARequest.Value]);
  OldClass := FEnvironment.Root.ClassName;
  if Component = FEnvironment.Root then
  begin
    NewClass := OldClass;
    if SameText(OldClass, 'T' + OldName) then
      NewClass := 'T' + ARequest.Value;
    FEnvironment.Forms.RenameRoot(Component, ARequest.Value, NewClass);
  end
  else
  begin
    Component.Name := ARequest.Value;
    RenameHandlers(Component, OldName, ARequest.Value, OldClass);
  end;
  FEnvironment.Hook.ComponentRenamed(Component);
  FEnvironment.Select([Component]);
  FLabel := 'Rename ' + OldName + ' to ' + ARequest.Value;
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.TakeInto(AComponent, AParent: TComponent);
var
  Outer: TComponent;
begin
  if not (AComponent is TControl) or (AComponent = FEnvironment.Root) or
    (csAncestor in AComponent.ComponentState) or
    not FEnvironment.AcceptsChildren(AParent) then
    raise ETyDesignChange.CreateFmt(ChangeNoParent, [AComponent.Name,
      AParent.Name]);
  Outer := AParent;
  while Outer is TControl do
  begin
    if Outer = AComponent then
      raise ETyDesignChange.CreateFmt(ChangeIntoItself, [AComponent.Name]);
    Outer := TControl(Outer).Parent;
  end;
  TControl(AComponent).Parent := TWinControl(AParent);
end;

function SteppedTo(AFrom, AAnchor: Integer; ABefore: Boolean): Integer;
begin
  Result := AAnchor;
  if ABefore and (AFrom < AAnchor) then
    Dec(Result)
  else if not ABefore and (AFrom > AAnchor) then
    Inc(Result);
end;

procedure TTyDesignChanges.PlaceBeside(AComponent, AAnchor: TComponent;
  ABefore: Boolean);
var
  Parent: TWinControl;
begin
  if (AComponent is TControl) <> (AAnchor is TControl) then
    raise ETyDesignChange.CreateFmt(ChangeNotBeside, [AComponent.Name,
      AAnchor.Name]);
  if not (AComponent is TControl) then
  begin
    AComponent.ComponentIndex := SteppedTo(AComponent.ComponentIndex,
      AAnchor.ComponentIndex, ABefore);
    Exit;
  end;
  if IsPublishedProp(AComponent, 'PageIndex') and
    IsPublishedProp(AAnchor, 'PageIndex') then
  begin
    SetOrdProp(AComponent, 'PageIndex', SteppedTo(GetOrdProp(AComponent,
      'PageIndex'), GetOrdProp(AAnchor, 'PageIndex'), ABefore));
    Exit;
  end;
  Parent := TControl(AComponent).Parent;
  if not Assigned(Parent) or (TControl(AAnchor).Parent <> Parent) then
    raise ETyDesignChange.CreateFmt(ChangeNotBeside, [AComponent.Name,
      AAnchor.Name]);
  Parent.SetControlIndex(TControl(AComponent), SteppedTo(
    Parent.GetControlIndex(TControl(AComponent)),
    Parent.GetControlIndex(TControl(AAnchor)), ABefore));
end;

function DesignSpacing(AControl: TControl; AKind: TAnchorKind): Integer;
begin
  Result := 0;
  case AKind of
    akLeft: Result := AControl.BorderSpacing.Left;
    akTop: Result := AControl.BorderSpacing.Top;
    akRight: Result := AControl.BorderSpacing.Right;
    akBottom: Result := AControl.BorderSpacing.Bottom;
  end;
end;

procedure SetSpacing(AControl: TControl; AKind: TAnchorKind;
  AValue: Integer);
begin
  case AKind of
    akLeft: AControl.BorderSpacing.Left := AValue;
    akTop: AControl.BorderSpacing.Top := AValue;
    akRight: AControl.BorderSpacing.Right := AValue;
    akBottom: AControl.BorderSpacing.Bottom := AValue;
  end;
end;

procedure TTyDesignChanges.ChangeAnchor(const ARequest: TTyDesignRequest);
var
  Anchor: TTyDesignAnchor;
  Control: TControl;
  Edge: Integer;
  Kind: TAnchorKind;
  Path, Reason: string;
  Target: TComponent;
begin
  Edge := StrToIntDef(ARequest.Name, -1);
  if ARequest.Name = 'around' then
  begin
    for Path in ARequest.Selection do
      if ComponentAt(Path) is TControl then
        TControl(ComponentAt(Path)).BorderSpacing.Around :=
          StrToIntDef(ARequest.Value, 0);
    FLabel := 'Space ' + JoinNames(ARequest.Selection);
    FEnvironment.NoteChange;
    Exit;
  end;
  if (Edge < 0) or (Edge > High(DesignAnchorKinds)) or
    not DecodeDesignAnchor(ARequest.Text, Anchor, Reason) then
    raise ETyDesignChange.Create('the host knows no such side: ' +
      ARequest.Name + ' ' + Reason);
  Kind := DesignAnchorKinds[Edge];
  Target := nil;
  if Anchor.ToName <> '' then
    Target := ComponentAt(Anchor.ToName);
  for Path in ARequest.Selection do
  begin
    if not (ComponentAt(Path) is TControl) then
      Continue;
    Control := TControl(ComponentAt(Path));
    if Assigned(Target) and (not (Target is TControl) or
      (Target = Control) or ((Target <> Control.Parent) and
      (TControl(Target).Parent <> Control.Parent))) then
      raise ETyDesignChange.CreateFmt(ChangeNoAnchor, [Path,
        Anchor.ToName]);
    Control.DisableAutoSizing;
    try
      Control.AnchorSide[Kind].Control := TControl(Target);
      Control.AnchorSide[Kind].Side := TAnchorSideReference(Anchor.Side);
      SetSpacing(Control, Kind, Anchor.Space);
      if Anchor.Held then
        Control.Anchors := Control.Anchors + [Kind]
      else
        Control.Anchors := Control.Anchors - [Kind];
    finally
      Control.EnableAutoSizing;
    end;
  end;
  FLabel := 'Anchor ' + JoinNames(ARequest.Selection);
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.ChangePlace(const ARequest: TTyDesignRequest);
var
  Anchor, Component, Parent: TComponent;
  Before: Boolean;
  Index: Integer;
  Places: TTyDesignPlaces;
  Reason: string;
begin
  if not DecodeDesignPlaces(ARequest.Text, Places, Reason) then
    raise ETyDesignChange.Create(Reason);
  Parent := ComponentAt(ARequest.Parent);
  Anchor := nil;
  if ARequest.Name <> '' then
    Anchor := ComponentAt(ARequest.Name);
  Before := ARequest.Value = 'before';
  for Index := 0 to High(Places) do
  begin
    Component := ComponentAt(Places[Index].Name);
    if (Component is TControl) and (TControl(Component).Parent <> Parent) then
    begin
      TakeInto(Component, Parent);
      TControl(Component).SetBounds(Places[Index].Left, Places[Index].Top,
        Places[Index].Width, Places[Index].Height);
    end;
    if Assigned(Anchor) and (Anchor <> Component) then
      PlaceBeside(Component, Anchor, Before);
    Anchor := Component;
    Before := False;
  end;
  FLabel := 'Move ' + JoinNames(ARequest.Selection);
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.ChangeParent(const ARequest: TTyDesignRequest);
var
  Component, Parent: TComponent;
  Index: Integer;
  Places: TTyDesignPlaces;
  Reason: string;
begin
  if not DecodeDesignPlaces(ARequest.Text, Places, Reason) then
    raise ETyDesignChange.Create(Reason);
  Parent := ComponentAt(ARequest.Parent);
  if not FEnvironment.AcceptsChildren(Parent) then
    raise ETyDesignChange.CreateFmt(ChangeNoParent,
      [JoinNames(ARequest.Selection), Parent.Name]);
  for Index := 0 to High(Places) do
  begin
    Component := ComponentAt(Places[Index].Name);
    TakeInto(Component, Parent);
    TControl(Component).SetBounds(Places[Index].Left, Places[Index].Top,
      Places[Index].Width, Places[Index].Height);
  end;
  FLabel := 'Move to ' + Parent.Name;
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.ChangeOrder(const ARequest: TTyDesignRequest);
var
  Component: TComponent;
  Control: TControl;
  Path: string;
  Position: Integer;
begin
  for Path in ARequest.Selection do
  begin
    Component := ComponentAt(Path);
    if (Component is TControl) and Assigned(TControl(Component).Parent) then
    begin
      Control := TControl(Component);
      Position := Control.Parent.GetControlIndex(Control);
      case ARequest.Value of
        'front': Control.BringToFront;
        'back': Control.SendToBack;
        'forward': Control.Parent.SetControlIndex(Control, Position + 1);
        'backward':
          if Position > 0 then
            Control.Parent.SetControlIndex(Control, Position - 1);
      end;
    end
    else
    begin
      Position := Component.ComponentIndex;
      case ARequest.Value of
        'front': Component.ComponentIndex :=
          FEnvironment.Root.ComponentCount - 1;
        'back': Component.ComponentIndex := 0;
        'forward': Component.ComponentIndex := Position + 1;
        'backward':
          if Position > 0 then
            Component.ComponentIndex := Position - 1;
      end;
    end;
  end;
  FLabel := 'Reorder ' + JoinNames(ARequest.Selection);
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.ChangeTabOrder(const ARequest: TTyDesignRequest);
var
  Component: TComponent;
  Index: Integer;
begin
  for Index := 0 to High(ARequest.Selection) do
  begin
    Component := ComponentAt(ARequest.Selection[Index]);
    if Component is TWinControl then
      TWinControl(Component).TabOrder := TTabOrder(Index);
  end;
  FLabel := 'Set the tab order';
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.ChangePaste(const ARequest: TTyDesignRequest);
var
  Added: TFPList;
  Component, Parent: TComponent;
  Control: TControl;
  Index, Step: Integer;

  function Taken: Boolean;
  var
    Other: TControl;
    Position: Integer;
  begin
    for Position := 0 to Control.Parent.ControlCount - 1 do
    begin
      Other := Control.Parent.Controls[Position];
      if (Added.IndexOf(Other) < 0) and (Other.Left = Control.Left) and
        (Other.Top = Control.Top) then
        Exit(True);
    end;
    Result := False;
  end;

begin
  Parent := FEnvironment.Root;
  if ARequest.Parent <> '' then
    Parent := ParentFor(TControl, ComponentAt(ARequest.Parent));
  Added := TFPList.Create;
  try
    FEnvironment.Forms.ReadChildren(FEnvironment.Root, Parent, ARequest.Text,
      Added);
    for Index := 0 to Added.Count - 1 do
    begin
      Component := TComponent(Added[Index]);
      FEnvironment.WantUnitsOf(Component);
      if not (Component is TControl) then
      begin
        Place(Component, LeftOf(Component) + 8, TopOf(Component) + 8);
        Continue;
      end;
      Control := TControl(Component);
      Step := 0;
      while Assigned(Control.Parent) and (Control.Align = alNone) and Taken
        and (Step < 100) do
      begin
        Control.SetBounds(Control.Left + 8, Control.Top + 8, Control.Width,
          Control.Height);
        Inc(Step);
      end;
    end;
    SelectComponents(Added);
    if Added.Count = 1 then
      FLabel := 'Paste ' + TComponent(Added[0]).Name
    else
      FLabel := 'Paste ' + IntToStr(Added.Count) + ' components';
  finally
    Added.Free;
  end;
  FEnvironment.NoteChange;
end;

function TTyDesignChanges.MenuAt(const APath: string): TMenuItem;
var
  Component: TComponent;
begin
  Component := ComponentAt(APath);
  if Component is TMenu then
    Exit(TMenu(Component).Items);
  if Component is TMenuItem then
    Exit(TMenuItem(Component));
  raise ETyDesignChange.CreateFmt(ChangeNoMenu, [APath]);
end;

procedure TTyDesignChanges.ChangeMenuAdd(const ARequest: TTyDesignRequest);
var
  Item, Parent: TMenuItem;
  Position: Integer;
begin
  Parent := MenuAt(ARequest.Parent);
  Item := TMenuItem.Create(FEnvironment.Root);
  try
    if ARequest.Name = '-' then
      Item.Name := FEnvironment.UniqueName('TSeparator', FEnvironment.Root)
    else
      Item.Name := FEnvironment.UniqueName(Item.ClassName,
        FEnvironment.Root);
    Item.Caption := ARequest.Name;
    if Item.Caption = '' then
      Item.Caption := Item.Name;
    Position := StrToIntDef(ARequest.Value, Parent.Count);
    if (Position < 0) or (Position > Parent.Count) then
      Position := Parent.Count;
    Parent.Insert(Position, Item);
  except
    Item.Free;
    raise;
  end;
  FEnvironment.Hook.PersistentAdded(Item, True);
  FEnvironment.Select([Item]);
  FLabel := 'Create ' + Item.Name;
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.ChangeMenuMove(const ARequest: TTyDesignRequest);
var
  Item, Outer, Parent: TMenuItem;
  Position: Integer;
begin
  Item := MenuAt(ARequest.Selection[0]);
  Parent := MenuAt(ARequest.Parent);
  Outer := Parent;
  while Assigned(Outer) do
  begin
    if Outer = Item then
      raise ETyDesignChange.CreateFmt(ChangeIntoItself, [Item.Name]);
    Outer := Outer.Parent;
  end;
  if not Assigned(Item.Parent) then
    raise ETyDesignChange.CreateFmt(ChangeNoMenu, [ARequest.Selection[0]]);
  Position := StrToIntDef(ARequest.Value, Parent.Count);
  if Item.Parent = Parent then
  begin
    if Position >= Parent.Count then
      Position := Parent.Count - 1;
    if Position < 0 then
      Position := 0;
    Item.MenuIndex := Position;
  end
  else
  begin
    if (Position < 0) or (Position > Parent.Count) then
      Position := Parent.Count;
    Item.Parent.Remove(Item);
    Parent.Insert(Position, Item);
  end;
  FEnvironment.Select([Item]);
  FLabel := 'Move ' + Item.Name;
  FEnvironment.NoteChange;
end;

procedure TTyDesignChanges.ChangeVerb(const ARequest: TTyDesignRequest);
var
  Child, Cut: Integer;
  Component: TComponent;
  Editor: TBaseComponentEditor;
  Index: Integer;
  Item: TMenuItem;
begin
  Component := ComponentAt(ARequest.Selection[0]);
  Chosen(ARequest);
  Editor := GetComponentEditor(Component, FEnvironment.Designer);
  Cut := Pos('/', ARequest.Value);
  Child := -1;
  if Cut > 0 then
    Child := StrToIntDef(Copy(ARequest.Value, Cut + 1, MaxInt), -1)
  else
    Cut := Length(ARequest.Value) + 1;
  Index := StrToIntDef(Copy(ARequest.Value, 1, Cut - 1), -1);
  try
    if not Assigned(Editor) or (Index < 0) or (Index >= Editor.GetVerbCount)
    then
      raise ETyDesignChange.CreateFmt(ChangeNoVerb, [ARequest.Selection[0]]);
    FLabel := StringReplace(Editor.GetVerb(Index), '&', '', [rfReplaceAll]) +
      ' (' + ARequest.Selection[0] + ')';
    if Child < 0 then
      Editor.ExecuteVerb(Index)
    else
    begin
      Item := TMenuItem.Create(nil);
      try
        Editor.PrepareItem(Index, Item);
        if Child < Item.Count then
          Item.Items[Child].Click;
      finally
        Item.Free;
      end;
    end;
  finally
    Editor.Free;
  end;
end;

procedure TTyDesignChanges.ChangeDefault(const ARequest: TTyDesignRequest);
var
  Editor: TBaseComponentEditor;
begin
  Chosen(ARequest);
  FLabel := 'Edit ' + ARequest.Selection[0];
  Editor := GetComponentEditor(ComponentAt(ARequest.Selection[0]),
    FEnvironment.Designer);
  if not Assigned(Editor) then
    Exit;
  try
    Editor.Edit;
  finally
    Editor.Free;
  end;
end;

procedure TTyDesignChanges.Run(const ARequest: TTyDesignRequest);
begin
  FLabel := '';
  FRenames := nil;
  if (Length(ARequest.Selection) = 0) and (ARequest.Operation <> 'create') and
    (ARequest.Operation <> 'menuadd') and
    (ARequest.Operation <> 'paste') then
    raise ETyDesignChange.CreateFmt(ChangeUnknownComponent, ['']);
  case ARequest.Operation of
    'bounds': ChangeBounds(ARequest);
    'create': ChangeCreate(ARequest);
    'delete': ChangeDelete(ARequest);
    'set', 'reset', 'event', 'edit': ChangeProperty(ARequest);
    'rename': ChangeRename(ARequest);
    'parent': ChangeParent(ARequest);
    'order': ChangeOrder(ARequest);
    'place': ChangePlace(ARequest);
    'anchor': ChangeAnchor(ARequest);
    'taborder': ChangeTabOrder(ARequest);
    'paste': ChangePaste(ARequest);
    'verb': ChangeVerb(ARequest);
    'menuadd': ChangeMenuAdd(ARequest);
    'menumove': ChangeMenuMove(ARequest);
    'default': ChangeDefault(ARequest);
    'renamemethod':
      begin
        FEnvironment.Forms.Methods.Rename(ARequest.Name, ARequest.Value);
        SetLength(FRenames, 1);
        FRenames[0].FromName := ARequest.Name;
        FRenames[0].ToName := ARequest.Value;
        FLabel := 'Rename ' + ARequest.Name + ' to ' + ARequest.Value;
        FEnvironment.NoteChange;
      end;
  else
    raise ETyDesignChange.Create('the host does not know the operation "' +
      ARequest.Operation + '".');
  end;
end;

function TTyDesignChanges.Renames: TTyDesignChange;
begin
  Result := Default(TTyDesignChange);
  Result.Renames := FRenames;
end;

function TTyDesignChanges.Verbs(
  const ASelection: TStringArray): TTyDesignVerbs;
var
  Child: Integer;
  Editor: TBaseComponentEditor;
  Index: Integer;
  Item: TMenuItem;

  procedure Offer(AItem: TMenuItem; ADepth: Integer; const AAction: string);
  var
    Verb: TTyDesignVerb;
  begin
    if not AItem.Visible then
      Exit;
    Verb.Caption := AItem.Caption;
    Verb.Enabled := AItem.Enabled;
    Verb.Checked := AItem.Checked;
    Verb.Depth := ADepth;
    Verb.Action := AAction;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Verb;
  end;

begin
  Result := nil;
  if Length(ASelection) <> 1 then
    Exit;
  Editor := GetComponentEditor(ComponentAt(ASelection[0]),
    FEnvironment.Designer);
  if not Assigned(Editor) then
    Exit;
  try
    for Index := 0 to Editor.GetVerbCount - 1 do
    begin
      Item := TMenuItem.Create(nil);
      try
        Item.Caption := Editor.GetVerb(Index);
        Editor.PrepareItem(Index, Item);
        Offer(Item, 0, IntToStr(Index));
        for Child := 0 to Item.Count - 1 do
          Offer(Item.Items[Child], 1, IntToStr(Index) + '/' +
            IntToStr(Child));
      finally
        Item.Free;
      end;
    end;
  finally
    Editor.Free;
  end;
end;

function TTyDesignChanges.Copy_(const ASelection: TStringArray): string;
var
  Component, Parent: TComponent;
  Path: string;

  function ParentIsChosen: Boolean;
  var
    Other: string;
    Outer: TComponent;
  begin
    Outer := Component.GetParentComponent;
    while Assigned(Outer) do
    begin
      for Other in ASelection do
        if FEnvironment.PersistentAt(Other) = Outer then
          Exit(True);
      Outer := Outer.GetParentComponent;
    end;
    Result := False;
  end;

begin
  Result := '';
  Parent := nil;
  for Path in ASelection do
  begin
    Component := ComponentAt(Path);
    if (Component = FEnvironment.Root) or
      (Component.Owner <> FEnvironment.Root) or ParentIsChosen then
      Continue;
    if Component is TControl then
    begin
      if not Assigned(Parent) then
        Parent := TControl(Component).Parent
      else if TControl(Component).Parent <> Parent then
        Continue;
    end;
    Result := Result + FEnvironment.Forms.WriteOne(FEnvironment.Root,
      Component);
  end;
end;

end.
