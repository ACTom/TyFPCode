unit tyfpcode.designerhost.bridge;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, TypInfo, Forms, Controls, LCLType, LMessages,
  PropEdits, PropEditUtils, ComponentEditors, ComponentReg, FormEditingIntf,
  ObjectInspector, UnitResources, CompWriterPas,
  tyfpcode.design.details,
  tyfpcode.designerhost.classes, tyfpcode.designerhost.forms;

type
  TTyWantedMethod = record
    Name: string;
    Signature: string;
    Units: string;
  end;

  TTyWantedMethods = array of TTyWantedMethod;

  TTyDesignEnvironment = class;

  TTyHostDesigner = class(TComponentEditorDesigner)
  private
    FEnvironment: TTyDesignEnvironment;
  protected
    function GetPropertyEditorHook: TPropertyEditorHook; override;
    function GetShowNonVisualComponents: Boolean; override;
    procedure SetShowNonVisualComponents(AValue: Boolean); override;
  public
    constructor Create(AEnvironment: TTyDesignEnvironment);
    procedure Attach(ARoot: TComponent; AForm: TCustomForm);
    function IsDesignMsg(Sender: TControl;
      var Message: TLMessage): Boolean; override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    procedure Modified; override;
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
    procedure PaintGrid; override;
    procedure ValidateRename(AComponent: TComponent;
      const CurName, NewName: string); override;
    function GetShiftState: TShiftState; override;
    procedure SelectOnlyThisComponent(AComponent: TComponent); override;
    function UniqueName(const BaseName: string): string; override;
    procedure PrepareFreeDesigner(AFreeComponent: Boolean); override;
    function CopySelection: Boolean; override;
    function CutSelection: Boolean; override;
    function CanCopy: Boolean; override;
    function CanPaste: Boolean; override;
    function PasteSelection(Flags: TComponentPasteSelectionFlags): Boolean;
      override;
    function ClearSelection: Boolean; override;
    function DeleteSelection: Boolean; override;
    function CopySelectionToStream(s: TStream): Boolean; override;
    function InsertFromStream(s: TStream; Parent: TWinControl;
      Flags: TComponentPasteSelectionFlags): Boolean; override;
    function InvokeComponentEditor(AComponent: TComponent): Boolean; override;
    function ChangeClass: Boolean; override;
    function CanUndo: Boolean; override;
    function CanRedo: Boolean; override;
    function Undo: Boolean; override;
    function Redo: Boolean; override;
    function AddUndoAction(const aPersistent: TPersistent;
      aOpType: TUndoOpType; IsSetNewId: Boolean; aFieldName: string;
      const aOldVal, aNewVal: Variant): Boolean; override;
    function IsUndoLocked: Boolean; override;
    procedure AddComponent(const NewRegisteredComponent: TRegisteredComponent;
      const NewComponentClass: TComponentClass;
      const NewParent: TComponent;
      const NewLeft, NewTop, NewWidth, NewHeight: Integer); override;
    procedure AddComponentCheckParent(var NewParent: TComponent;
      const OriginComponent: TComponent; const OriginWinControl: TWinControl;
      const NewComponentClass: TComponentClass); override;
    procedure DrawDesignerItems(OnlyIfNeeded: Boolean); override;
    function CreateUniqueComponentName(const AClassName: string): string;
      override;
  end;

  TTyHostFormEditor = class(TAbstractFormEditor)
  private
    FBases: TFPList;
    FEnvironment: TTyDesignEnvironment;
    FInspector: TObjectInspectorDlg;
    FMediators: TFPList;
  protected
    function GetDesigner(Index: Integer): TIDesigner; override;
    function GetDesignerBaseClasses(Index: Integer): TComponentClass; override;
    function GetDesignerMediators(Index: Integer): TDesignerMediatorClass;
      override;
    function GetStandardDesignerBaseClasses(Index: Integer): TComponentClass;
      override;
    procedure SetStandardDesignerBaseClasses(Index: Integer;
      AValue: TComponentClass); override;
  public
    constructor Create(AEnvironment: TTyDesignEnvironment);
    destructor Destroy; override;
    procedure RegisterDefineProperty(const APersistentClassName,
      Identifier: string); override;
    function FindComponentByName(const Name: ShortString): TComponent;
      override;
    function CreateUniqueComponentName(AComponent: TComponent): string;
      override;
    function CreateUniqueComponentName(const AClassName: string;
      OwnerComponent: TComponent): string; override;
    function GetDefaultComponentParent(
      TypeClass: TComponentClass): TComponent; override;
    function GetDefaultComponentPosition(TypeClass: TComponentClass;
      ParentComp: TComponent; out X, Y: Integer): Boolean; override;
    function CreateComponent(ParentComp: TComponent;
      TypeClass: TComponentClass; const AUnitName: ShortString;
      X, Y, W, H: Integer; DisableAutoSize: Boolean): TComponent; override;
    function CreateComponentFromStream(BinStream: TStream;
      UnitResourcefileFormat: TUnitResourcefileFormatClass;
      AncestorType: TComponentClass; const NewUnitName: ShortString;
      Interactive: Boolean; Visible: Boolean = True;
      DisableAutoSize: Boolean = False;
      ContextObj: TObject = nil): TComponent; override;
    procedure CreateChildComponentsFromStream(BinStream: TStream;
      ComponentClass: TComponentClass; Root: TComponent;
      ParentControl: TWinControl; NewComponents: TFPList); override;
    function ParentAcceptsChild(Parent, Child,
      aLookupRoot: TComponent): Boolean; override;
    function ParentAcceptsChildClass(Parent: TComponent;
      ChildClass: TComponentClass; aLookupRoot: TComponent): Boolean; override;
    function GetAncestorLookupRoot(AComponent: TComponent): TComponent;
      override;
    function GetAncestorInstance(AComponent: TComponent): TComponent; override;
    function RegisterDesignerBaseClass(AClass: TComponentClass): Integer;
      override;
    function DesignerBaseClassCount: Integer; override;
    procedure UnregisterDesignerBaseClass(AClass: TComponentClass); override;
    function IndexOfDesignerBaseClass(AClass: TComponentClass): Integer;
      override;
    function DescendFromDesignerBaseClass(AClass: TComponentClass): Integer;
      override;
    function FindDesignerBaseClassByName(const AClassName: ShortString;
      WithDefaults: Boolean): TComponentClass; override;
    function DesignerClassCanAppCreateForm(AClass: TComponentClass;
      CheckInherited: Boolean = True): Boolean; override;
    procedure SetDesignerBaseClassCanAppCreateForm(AClass: TComponentClass;
      Value: Boolean); override;
    function StandardDesignerBaseClassesCount: Integer; override;
    function DesignerCount: Integer; override;
    function GetCurrentDesigner: TIDesigner; override;
    function GetDesignerForm(APersistent: TPersistent): TCustomForm; override;
    function GetDesignerByComponent(AComponent: TComponent): TIDesigner;
      override;
    procedure RegisterDesignerMediator(MediatorClass: TDesignerMediatorClass);
      override;
    procedure UnregisterDesignerMediator(
      MediatorClass: TDesignerMediatorClass); override;
    function DesignerMediatorCount: Integer; override;
    function GetDesignerMediatorByComponent(
      AComponent: TComponent): TDesignerMediator; override;
    function SaveSelectionToStream(s: TStream): Boolean; override;
    function InsertFromStream(s: TStream; Parent: TWinControl;
      Flags: TComponentPasteSelectionFlags): Boolean; override;
    function ClearSelection: Boolean; override;
    function DeleteSelection: Boolean; override;
    function CopySelectionToClipboard: Boolean; override;
    function CutSelectionToClipboard: Boolean; override;
    function PasteSelectionFromClipboard(
      Flags: TComponentPasteSelectionFlags): Boolean; override;
    procedure SaveComponentAsPascal(aDesigner: TIDesigner;
      Writer: TCompWriterPas); override;
    function GetCurrentObjectInspector: TObjectInspectorDlg; override;
    procedure DropInspector(Data: PtrInt);
  end;

  TTyDesignEnvironment = class
  private
    FChanged: Boolean;
    FDesignedForm: TCustomForm;
    FDesigner: TTyHostDesigner;
    FEditorForm: TTyHostFormEditor;
    FForms: TTyDesignForms;
    FHook: TPropertyEditorHook;
    FOnChange: TNotifyEvent;
    FPassing: Boolean;
    FRoot: TComponent;
    FSelection: TPersistentSelectionList;
    FSelectionMoved: Boolean;
    FShowMethod: string;
    FStandIn: TForm;
    FUnitsWanted: TStringList;
    FWanted: TTyWantedMethods;
    function DesignerFormOf(APersistent: TPersistent): TCustomForm;
    function HookCreateMethod(const AName: ShortString; ATypeInfo: PTypeInfo;
      APersistent: TPersistent; const APropertyPath: string): TMethod;
    function HookGetMethodName(const AMethod: TMethod; ACheckOwner: TObject;
      ARoot: TPersistent): string;
    function HookMethodExists(const AName: string; AInstProp: PInstProp;
      var ACompatible, APublished, AIsMethod: Boolean): Boolean;
    function HookFromAncestor(const AMethod: TMethod): Boolean;
    function HookFromRoot(const AMethod: TMethod): Boolean;
    function HookGetComponent(const APath: string): TComponent;
    function HookGetRootClass: ShortString;
    function HookAncestorProperty(const AProperty: TInstProp;
      out AAncestor: TInstProp): Boolean;
    procedure HookNoMethods(AInstProp: PInstProp; const AProc: TGetStrProc);
    procedure HookRenameMethod(const AOld, ANew: string);
    procedure HookShowMethod(const AName: string);
    procedure HookGetComponentNames(ATypeData: PTypeData; AProc: TGetStrProc);
    procedure HookGetSelection(const ASelection: TPersistentSelectionList);
    procedure HookSetSelection(const ASelection: TPersistentSelectionList);
    procedure HookModified(Sender: TObject);
    procedure HookDelete(var APersistent: TPersistent);
    procedure HookDependency(const AClass: TClass;
      const AUnitName: ShortString);
  public
    constructor Create(AForms: TTyDesignForms);
    destructor Destroy; override;
    procedure Attach(ARoot: TComponent; AStage: TCustomForm);
    procedure Detach;
    procedure BeginChange;
    procedure NoteChange;
    procedure Select(const APersistents: array of TPersistent);
    function PersistentAt(const APath: string): TPersistent;
    function PathOf(APersistent: TPersistent): string;
    function UniqueName(const AClassName: string;
      AOwner: TComponent): string;
    function AcceptsChildren(AComponent: TComponent): Boolean;
    property Changed: Boolean read FChanged;
    property Designer: TTyHostDesigner read FDesigner;
    property Forms: TTyDesignForms read FForms;
    property Hook: TPropertyEditorHook read FHook;
    property Passing: Boolean read FPassing write FPassing;
    property Root: TComponent read FRoot;
    property Selection: TPersistentSelectionList read FSelection;
    property SelectionMoved: Boolean read FSelectionMoved;
    property ShowMethod: string read FShowMethod write FShowMethod;
    procedure WantUnitsOf(AComponent: TComponent);
    property UnitsWanted: TStringList read FUnitsWanted;
    property Wanted: TTyWantedMethods read FWanted;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

function MethodSignature(ATypeInfo: PTypeInfo; out AUnits: string): string;

implementation

type
  PPPTypeInfo = ^PPTypeInfo;

function IsCommonType(const AName: string): Boolean;
const
  Common: array[0..38] of string = ('Byte', 'ShortInt', 'SmallInt', 'Word',
    'Cardinal', 'LongWord', 'LongInt', 'Integer', 'Int64', 'QWord',
    'PtrInt', 'PtrUInt', 'NativeInt', 'NativeUInt', 'SizeInt', 'Boolean',
    'ByteBool', 'WordBool', 'LongBool', 'Char', 'AnsiChar', 'WideChar',
    'AnsiString', 'ShortString', 'WideString', 'UnicodeString',
    'UTF8String', 'RawByteString', 'Single', 'Double', 'Extended',
    'Currency', 'Comp', 'Pointer', 'Variant', 'OleVariant', 'TDateTime',
    'TPoint', 'TRect');
var
  Name: string;
begin
  for Name in Common do
    if SameText(Name, AName) then
      Exit(True);
  Result := AName = '';
end;

function MethodSignature(ATypeInfo: PTypeInfo; out AUnits: string): string;
var
  Count, Index: Integer;
  Data: PTypeData;
  Entry: PByte;
  Flags: TParamFlags;
  IsFunction: Boolean;
  Name, TypeText: string;
  Text: string;

  function TakeText: string;
  begin
    SetLength(Result, Entry^);
    if Entry^ > 0 then
      Move((Entry + 1)^, Result[1], Entry^);
    Inc(Entry, Entry^ + 1);
  end;

  procedure NoteUnit(AReference: PPTypeInfo);
  var
    Data_: PTypeData;
    Info: PTypeInfo;
    Name_: PByte;
    Place: Integer;
    UnitName_: string;
  begin
    if not Assigned(AReference) or not Assigned(AReference^) then
      Exit;
    Info := AReference^;
    Data_ := GetTypeData(Info);
    UnitName_ := '';
    if (Info^.Kind = tkSet) and Assigned(Data_^.CompType) then
    begin
      Info := Data_^.CompType;
      Data_ := GetTypeData(Info);
    end;
    if Info^.Kind = tkClass then
      UnitName_ := Data_^.UnitName
    else if Info^.Kind = tkEnumeration then
    begin
      Name_ := @Data_^.NameList;
      for Place := Data_^.MinValue to Data_^.MaxValue do
        Inc(Name_, Name_^ + 1);
      SetLength(UnitName_, Name_^);
      if Name_^ > 0 then
        Move((Name_ + 1)^, UnitName_[1], Name_^);
    end
    else if Info^.Kind in [tkInterface, tkInterfaceRaw] then
      UnitName_ := Data_^.IntfUnit;
    if (UnitName_ = '') and not IsCommonType(Info^.Name) then
      UnitName_ := DesignUnknownUnit + Info^.Name;
    if (UnitName_ = '') or SameText(UnitName_, 'System') or
      (Pos(',' + UnitName_ + ',', ',' + AUnits + ',') > 0) then
      Exit;
    if AUnits <> '' then
      AUnits := AUnits + ',';
    AUnits := AUnits + UnitName_;
  end;

begin
  Result := '';
  AUnits := '';
  if not Assigned(ATypeInfo) or (ATypeInfo^.Kind <> tkMethod) then
    Exit;
  Data := GetTypeData(ATypeInfo);
  IsFunction := Data^.MethodKind in [mkFunction, mkClassFunction];
  Entry := @Data^.ParamList[0];
  Text := '';
  Count := 0;
  for Index := 0 to Data^.ParamCount - 1 do
  begin
    Flags := TParamFlags(PWord(Entry)^);
    Inc(Entry, SizeOf(TParamFlags));
    Name := TakeText;
    TypeText := TakeText;
    if ([pfHidden, pfSelf, pfVmt, pfHigh, pfResult] * Flags) <> [] then
      Continue;
    if Count > 0 then
      Text := Text + '; ';
    Inc(Count);
    if pfVar in Flags then
      Text := Text + 'var '
    else if pfOut in Flags then
      Text := Text + 'out '
    else if pfConst in Flags then
      Text := Text + 'const '
    else if pfConstRef in Flags then
      Text := Text + 'constref ';
    if pfArray in Flags then
      TypeText := 'array of ' + TypeText;
    Text := Text + Name + ': ' + TypeText;
  end;
  if Count > 0 then
    Text := '(' + Text + ')';
  if IsFunction then
  begin
    Result := 'function' + Text + ': ' + TakeText;
    NoteUnit(PPPTypeInfo(Entry)^);
    Inc(Entry, SizeOf(Pointer));
  end
  else
    Result := 'procedure' + Text;
  Inc(Entry, SizeOf(TCallConv));
  for Index := 0 to Data^.ParamCount - 1 do
  begin
    NoteUnit(PPPTypeInfo(Entry)^);
    Inc(Entry, SizeOf(Pointer));
  end;
end;

constructor TTyHostDesigner.Create(AEnvironment: TTyDesignEnvironment);
begin
  inherited Create;
  FEnvironment := AEnvironment;
end;

procedure TTyHostDesigner.Attach(ARoot: TComponent; AForm: TCustomForm);
begin
  FLookupRoot := ARoot;
  FForm := AForm;
  FDefaultFormBoundsValid := False;
end;

function TTyHostDesigner.GetPropertyEditorHook: TPropertyEditorHook;
begin
  Result := FEnvironment.Hook;
end;

function TTyHostDesigner.GetShowNonVisualComponents: Boolean;
begin
  Result := False;
end;

procedure TTyHostDesigner.SetShowNonVisualComponents(AValue: Boolean);
begin
end;

function TTyHostDesigner.IsDesignMsg(Sender: TControl;
  var Message: TLMessage): Boolean;
begin
  if FEnvironment.Passing then
    Exit(False);
  case Message.Msg of
    LM_MOUSEFIRST..LM_MOUSELAST, LM_KEYFIRST..LM_KEYLAST, LM_CONTEXTMENU,
    CN_KEYDOWN, CN_KEYUP, CN_CHAR, CN_SYSKEYDOWN, CN_SYSKEYUP, CN_SYSCHAR:
      Result := True;
  else
    Result := False;
  end;
end;

procedure TTyHostDesigner.UTF8KeyPress(var UTF8Key: TUTF8Char);
begin
  UTF8Key := '';
end;

procedure TTyHostDesigner.Modified;
begin
  inherited Modified;
  FEnvironment.NoteChange;
end;

procedure TTyHostDesigner.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
end;

procedure TTyHostDesigner.PaintGrid;
begin
end;

procedure TTyHostDesigner.ValidateRename(AComponent: TComponent;
  const CurName, NewName: string);
begin
end;

function TTyHostDesigner.GetShiftState: TShiftState;
begin
  Result := [];
end;

procedure TTyHostDesigner.SelectOnlyThisComponent(AComponent: TComponent);
begin
  FEnvironment.Hook.SelectOnlyThis(AComponent);
end;

function TTyHostDesigner.UniqueName(const BaseName: string): string;
begin
  Result := CreateUniqueComponentName(BaseName);
end;

procedure TTyHostDesigner.PrepareFreeDesigner(AFreeComponent: Boolean);
begin
end;

function TTyHostDesigner.CopySelection: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.CutSelection: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.CanCopy: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.CanPaste: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.PasteSelection(
  Flags: TComponentPasteSelectionFlags): Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.ClearSelection: Boolean;
begin
  FEnvironment.Select([]);
  Result := True;
end;

function TTyHostDesigner.DeleteSelection: Boolean;
var
  Index: Integer;
  Item: TPersistent;
begin
  Result := False;
  for Index := FEnvironment.Selection.Count - 1 downto 0 do
  begin
    Item := FEnvironment.Selection[Index];
    if (Item = LookupRoot) or not (Item is TComponent) then
      Continue;
    FEnvironment.Hook.DeletePersistent(Item);
    Result := True;
  end;
  if Result then
    Modified;
end;

function TTyHostDesigner.CopySelectionToStream(s: TStream): Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.InsertFromStream(s: TStream; Parent: TWinControl;
  Flags: TComponentPasteSelectionFlags): Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.InvokeComponentEditor(
  AComponent: TComponent): Boolean;
var
  Editor: TBaseComponentEditor;
begin
  Editor := GetComponentEditor(AComponent, Self);
  Result := Assigned(Editor);
  if not Result then
    Exit;
  try
    Editor.Edit;
  finally
    Editor.Free;
  end;
end;

function TTyHostDesigner.ChangeClass: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.CanUndo: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.CanRedo: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.Undo: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.Redo: Boolean;
begin
  Result := False;
end;

function TTyHostDesigner.AddUndoAction(const aPersistent: TPersistent;
  aOpType: TUndoOpType; IsSetNewId: Boolean; aFieldName: string;
  const aOldVal, aNewVal: Variant): Boolean;
begin
  Result := True;
end;

function TTyHostDesigner.IsUndoLocked: Boolean;
begin
  Result := False;
end;

procedure TTyHostDesigner.AddComponent(
  const NewRegisteredComponent: TRegisteredComponent;
  const NewComponentClass: TComponentClass; const NewParent: TComponent;
  const NewLeft, NewTop, NewWidth, NewHeight: Integer);
begin
  FormEditingHook.CreateComponent(NewParent, NewComponentClass, '', NewLeft,
    NewTop, NewWidth, NewHeight, False);
end;

procedure TTyHostDesigner.AddComponentCheckParent(var NewParent: TComponent;
  const OriginComponent: TComponent; const OriginWinControl: TWinControl;
  const NewComponentClass: TComponentClass);
begin
  if Assigned(OriginComponent) then
    NewParent := OriginComponent
  else
    NewParent := OriginWinControl;
  while (NewParent is TControl) and not FEnvironment.AcceptsChildren(NewParent)
    and Assigned(TControl(NewParent).Parent) and
    (NewParent <> LookupRoot) do
    NewParent := TControl(NewParent).Parent;
  if not Assigned(NewParent) then
    NewParent := LookupRoot;
end;

procedure TTyHostDesigner.DrawDesignerItems(OnlyIfNeeded: Boolean);
begin
end;

function TTyHostDesigner.CreateUniqueComponentName(
  const AClassName: string): string;
begin
  Result := FEnvironment.UniqueName(AClassName, LookupRoot);
end;

constructor TTyHostFormEditor.Create(AEnvironment: TTyDesignEnvironment);
begin
  inherited Create;
  FEnvironment := AEnvironment;
  FBases := TFPList.Create;
  FMediators := TFPList.Create;
end;

destructor TTyHostFormEditor.Destroy;
begin
  Application.RemoveAsyncCalls(Self);
  FInspector.Free;
  FMediators.Free;
  FBases.Free;
  inherited Destroy;
end;

function TTyHostFormEditor.GetDesigner(Index: Integer): TIDesigner;
begin
  Result := FEnvironment.Designer;
end;

function TTyHostFormEditor.GetDesignerBaseClasses(
  Index: Integer): TComponentClass;
begin
  Result := TComponentClass(FBases[Index]);
end;

function TTyHostFormEditor.GetDesignerMediators(
  Index: Integer): TDesignerMediatorClass;
begin
  Result := TDesignerMediatorClass(FMediators[Index]);
end;

function TTyHostFormEditor.GetStandardDesignerBaseClasses(
  Index: Integer): TComponentClass;
begin
  case Index of
    DesignerBaseClassId_TForm: Result := TForm;
    DesignerBaseClassId_TDataModule: Result := TDataModule;
    DesignerBaseClassId_TFrame: Result := TFrame;
  else
    Result := nil;
  end;
end;

procedure TTyHostFormEditor.SetStandardDesignerBaseClasses(Index: Integer;
  AValue: TComponentClass);
begin
end;

procedure TTyHostFormEditor.RegisterDefineProperty(
  const APersistentClassName, Identifier: string);
begin
end;

function TTyHostFormEditor.FindComponentByName(
  const Name: ShortString): TComponent;
begin
  Result := FEnvironment.HookGetComponent(Name);
end;

function TTyHostFormEditor.CreateUniqueComponentName(
  AComponent: TComponent): string;
begin
  Result := AComponent.Name;
  if (Result = '') and Assigned(AComponent.Owner) then
    Result := CreateUniqueComponentName(AComponent.ClassName,
      AComponent.Owner);
end;

function TTyHostFormEditor.CreateUniqueComponentName(
  const AClassName: string; OwnerComponent: TComponent): string;
begin
  Result := FEnvironment.UniqueName(AClassName, OwnerComponent);
end;

function TTyHostFormEditor.GetDefaultComponentParent(
  TypeClass: TComponentClass): TComponent;
begin
  Result := FEnvironment.Root;
end;

function TTyHostFormEditor.GetDefaultComponentPosition(
  TypeClass: TComponentClass; ParentComp: TComponent; out X,
  Y: Integer): Boolean;
begin
  X := 8;
  Y := 8;
  Result := True;
end;

function TTyHostFormEditor.CreateComponent(ParentComp: TComponent;
  TypeClass: TComponentClass; const AUnitName: ShortString; X, Y, W,
  H: Integer; DisableAutoSize: Boolean): TComponent;
var
  Control: TControl;
begin
  Result := TypeClass.Create(FEnvironment.Root);
  Result.Name := FEnvironment.UniqueName(TypeClass.ClassName,
    FEnvironment.Root);
  if Result is TControl then
  begin
    Control := TControl(Result);
    if (W <= 0) then
      W := Control.Width;
    if (H <= 0) then
      H := Control.Height;
    if ParentComp is TWinControl then
      Control.Parent := TWinControl(ParentComp);
    Control.SetBounds(X, Y, W, H);
  end
  else if Assigned(ParentComp) and ParentComp.InheritsFrom(TComponent) then
    TTyDesignState.Adopt(Result, ParentComp);
end;

function TTyHostFormEditor.CreateComponentFromStream(BinStream: TStream;
  UnitResourcefileFormat: TUnitResourcefileFormatClass;
  AncestorType: TComponentClass; const NewUnitName: ShortString; Interactive,
  Visible, DisableAutoSize: Boolean; ContextObj: TObject): TComponent;
begin
  Result := nil;
end;

procedure TTyHostFormEditor.CreateChildComponentsFromStream(
  BinStream: TStream; ComponentClass: TComponentClass; Root: TComponent;
  ParentControl: TWinControl; NewComponents: TFPList);
begin
end;

function TTyHostFormEditor.ParentAcceptsChild(Parent, Child,
  aLookupRoot: TComponent): Boolean;
begin
  Result := ParentAcceptsChildClass(Parent,
    TComponentClass(Child.ClassType), aLookupRoot);
end;

function TTyHostFormEditor.ParentAcceptsChildClass(Parent: TComponent;
  ChildClass: TComponentClass; aLookupRoot: TComponent): Boolean;
begin
  Result := not ChildClass.InheritsFrom(TControl) or
    FEnvironment.AcceptsChildren(Parent);
end;

function TTyHostFormEditor.GetAncestorLookupRoot(
  AComponent: TComponent): TComponent;
begin
  Result := nil;
end;

function TTyHostFormEditor.GetAncestorInstance(
  AComponent: TComponent): TComponent;
begin
  Result := FEnvironment.Forms.AncestorOf(FEnvironment.Root, AComponent);
end;

function TTyHostFormEditor.RegisterDesignerBaseClass(
  AClass: TComponentClass): Integer;
begin
  Classes.RegisterClass(AClass);
  Result := FBases.IndexOf(Pointer(AClass));
  if Result < 0 then
    Result := FBases.Add(Pointer(AClass));
end;

function TTyHostFormEditor.DesignerBaseClassCount: Integer;
begin
  Result := FBases.Count;
end;

procedure TTyHostFormEditor.UnregisterDesignerBaseClass(
  AClass: TComponentClass);
begin
  FBases.Remove(Pointer(AClass));
end;

function TTyHostFormEditor.IndexOfDesignerBaseClass(
  AClass: TComponentClass): Integer;
begin
  Result := FBases.IndexOf(Pointer(AClass));
end;

function TTyHostFormEditor.DescendFromDesignerBaseClass(
  AClass: TComponentClass): Integer;
begin
  for Result := FBases.Count - 1 downto 0 do
    if AClass.InheritsFrom(TComponentClass(FBases[Result])) then
      Exit;
  Result := -1;
end;

function TTyHostFormEditor.FindDesignerBaseClassByName(
  const AClassName: ShortString; WithDefaults: Boolean): TComponentClass;
var
  Index: Integer;
begin
  for Index := 0 to FBases.Count - 1 do
    if SameText(TComponentClass(FBases[Index]).ClassName, AClassName) then
      Exit(TComponentClass(FBases[Index]));
  Result := nil;
end;

function TTyHostFormEditor.DesignerClassCanAppCreateForm(
  AClass: TComponentClass; CheckInherited: Boolean): Boolean;
begin
  Result := AClass.InheritsFrom(TCustomForm) or
    AClass.InheritsFrom(TDataModule);
end;

procedure TTyHostFormEditor.SetDesignerBaseClassCanAppCreateForm(
  AClass: TComponentClass; Value: Boolean);
begin
end;

function TTyHostFormEditor.StandardDesignerBaseClassesCount: Integer;
begin
  Result := 3;
end;

function TTyHostFormEditor.DesignerCount: Integer;
begin
  Result := 1;
end;

function TTyHostFormEditor.GetCurrentDesigner: TIDesigner;
begin
  Result := FEnvironment.Designer;
end;

function TTyHostFormEditor.GetDesignerForm(
  APersistent: TPersistent): TCustomForm;
begin
  Result := FEnvironment.Designer.Form;
end;

function TTyHostFormEditor.GetDesignerByComponent(
  AComponent: TComponent): TIDesigner;
begin
  Result := FEnvironment.Designer;
end;

procedure TTyHostFormEditor.RegisterDesignerMediator(
  MediatorClass: TDesignerMediatorClass);
begin
  if FMediators.IndexOf(Pointer(MediatorClass)) < 0 then
    FMediators.Add(Pointer(MediatorClass));
end;

procedure TTyHostFormEditor.UnregisterDesignerMediator(
  MediatorClass: TDesignerMediatorClass);
begin
  FMediators.Remove(Pointer(MediatorClass));
end;

function TTyHostFormEditor.DesignerMediatorCount: Integer;
begin
  Result := FMediators.Count;
end;

function TTyHostFormEditor.GetDesignerMediatorByComponent(
  AComponent: TComponent): TDesignerMediator;
begin
  Result := nil;
end;

function TTyHostFormEditor.SaveSelectionToStream(s: TStream): Boolean;
begin
  Result := False;
end;

function TTyHostFormEditor.InsertFromStream(s: TStream; Parent: TWinControl;
  Flags: TComponentPasteSelectionFlags): Boolean;
begin
  Result := False;
end;

function TTyHostFormEditor.ClearSelection: Boolean;
begin
  Result := FEnvironment.Designer.ClearSelection;
end;

function TTyHostFormEditor.DeleteSelection: Boolean;
begin
  Result := FEnvironment.Designer.DeleteSelection;
end;

function TTyHostFormEditor.CopySelectionToClipboard: Boolean;
begin
  Result := False;
end;

function TTyHostFormEditor.CutSelectionToClipboard: Boolean;
begin
  Result := False;
end;

function TTyHostFormEditor.PasteSelectionFromClipboard(
  Flags: TComponentPasteSelectionFlags): Boolean;
begin
  Result := False;
end;

procedure TTyHostFormEditor.SaveComponentAsPascal(aDesigner: TIDesigner;
  Writer: TCompWriterPas);
begin
end;

function TTyHostFormEditor.GetCurrentObjectInspector: TObjectInspectorDlg;
begin
  if not Assigned(FInspector) then
  begin
    FInspector := TObjectInspectorDlg.Create(nil);
    FInspector.PropertyEditorHook := GlobalDesignHook;
    Application.QueueAsyncCall(@DropInspector, 0);
  end;
  FInspector.Selection := FEnvironment.Selection;
  Result := FInspector;
end;

procedure TTyHostFormEditor.DropInspector(Data: PtrInt);
begin
  FreeAndNil(FInspector);
end;

procedure TTyDesignEnvironment.WantUnitsOf(AComponent: TComponent);
var
  Needs: TComponentRequirements;
begin
  Needs := GetComponentRequirements(TComponentClass(AComponent.ClassType));
  if Assigned(Needs) then
    Needs.RequiredUnits(FUnitsWanted);
end;

constructor TTyDesignEnvironment.Create(AForms: TTyDesignForms);
begin
  inherited Create;
  FForms := AForms;
  FSelection := TPersistentSelectionList.Create;
  FUnitsWanted := TStringList.Create;
  FUnitsWanted.CaseSensitive := False;
  FUnitsWanted.Sorted := True;
  FUnitsWanted.Duplicates := dupIgnore;
  FHook := TPropertyEditorHook.Create(nil);
  FHook.AddHandlerCreateMethod(@HookCreateMethod);
  FHook.AddHandlerGetMethodName(@HookGetMethodName);
  FHook.AddHandlerCompatibleMethodExists(@HookMethodExists);
  FHook.AddHandlerGetCompatibleMethods(@HookNoMethods);
  FHook.AddHandlerMethodFromAncestor(@HookFromAncestor);
  FHook.AddHandlerMethodFromLookupRoot(@HookFromRoot);
  FHook.AddHandlerRenameMethod(@HookRenameMethod);
  FHook.AddHandlerShowMethod(@HookShowMethod);
  FHook.AddHandlerGetComponent(@HookGetComponent);
  FHook.AddHandlerGetComponentNames(@HookGetComponentNames);
  FHook.AddHandlerGetRootClassName(@HookGetRootClass);
  FHook.AddHandlerGetAncestorInstProp(@HookAncestorProperty);
  FHook.AddHandlerGetSelection(@HookGetSelection);
  FHook.AddHandlerSetSelection(@HookSetSelection);
  FHook.AddHandlerModified(@HookModified);
  FHook.AddHandlerDeletePersistent(@HookDelete);
  FHook.AddHandlerAddDependency(@HookDependency);
  GlobalDesignHook := FHook;
  FDesigner := TTyHostDesigner.Create(Self);
  FEditorForm := TTyHostFormEditor.Create(Self);
  FormEditingHook := FEditorForm;
  OnGetDesignerForm := @DesignerFormOf;
end;

destructor TTyDesignEnvironment.Destroy;
begin
  Detach;
  OnGetDesignerForm := nil;
  FStandIn.Free;
  if FormEditingHook = FEditorForm then
    FormEditingHook := nil;
  if GlobalDesignHook = FHook then
    GlobalDesignHook := nil;
  FEditorForm.Free;
  FDesigner.Free;
  FHook.Free;
  FUnitsWanted.Free;
  FSelection.Free;
  inherited Destroy;
end;

function TTyDesignEnvironment.DesignerFormOf(
  APersistent: TPersistent): TCustomForm;
begin
  Result := FDesignedForm;
end;

procedure TTyDesignEnvironment.Attach(ARoot: TComponent;
  AStage: TCustomForm);
begin
  FRoot := ARoot;
  FHook.LookupRoot := ARoot;
  FDesignedForm := AStage;
  if ARoot is TCustomForm then
    FDesignedForm := TCustomForm(ARoot);
  if not Assigned(FDesignedForm) then
  begin
    if not Assigned(FStandIn) then
      FStandIn := TForm.CreateNew(nil);
    FDesignedForm := FStandIn;
  end;
  FDesigner.Attach(ARoot, FDesignedForm);
  FDesignedForm.Designer := FDesigner;
  if Assigned(AStage) then
    AStage.Designer := FDesigner;
  FSelection.Clear;
  FChanged := False;
end;

procedure TTyDesignEnvironment.Detach;
var
  EditorForm: TObject;
  Index: Integer;
begin
  if Assigned(FRoot) then
    for Index := FRoot.ComponentCount - 1 downto 0 do
    begin
      EditorForm := FindEditorForm(FRoot.Components[Index]);
      if EditorForm is TCustomForm then
        EditorForm.Free;
    end;
  if Assigned(FStandIn) then
    FStandIn.Designer := nil;
  FDesignedForm := nil;
  if FRoot is TCustomForm then
    TCustomForm(FRoot).Designer := nil;
  if Assigned(FRoot) and Assigned(FHook) then
  begin
    for Index := FRoot.ComponentCount - 1 downto 0 do
      FHook.PersistentDeleting(FRoot.Components[Index]);
    FHook.PersistentDeleting(FRoot);
  end;
  FRoot := nil;
  FSelection.Clear;
  if Assigned(FHook) then
    FHook.LookupRoot := nil;
  if Assigned(FDesigner) then
    FDesigner.Attach(nil, nil);
end;

procedure TTyDesignEnvironment.BeginChange;
begin
  FChanged := False;
  FSelectionMoved := False;
  FShowMethod := '';
  FWanted := nil;
  FUnitsWanted.Clear;
end;

procedure TTyDesignEnvironment.NoteChange;
begin
  FChanged := True;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TTyDesignEnvironment.Select(
  const APersistents: array of TPersistent);
var
  Index: Integer;
begin
  FSelection.BeginUpdate;
  try
    FSelection.Clear;
    for Index := 0 to High(APersistents) do
      if Assigned(APersistents[Index]) then
        FSelection.Add(APersistents[Index]);
  finally
    FSelection.EndUpdate;
  end;
end;

function TTyDesignEnvironment.UniqueName(const AClassName: string;
  AOwner: TComponent): string;
var
  Base: string;
  Number: Integer;
begin
  Base := AClassName;
  if (Length(Base) > 1) and (Base[1] in ['T', 't']) then
    Delete(Base, 1, 1);
  if (Base <> '') and (Base[Length(Base)] in ['0'..'9']) then
    Base := Base + '_';
  Number := 1;
  while Assigned(AOwner) and
    Assigned(AOwner.FindComponent(Base + IntToStr(Number))) do
    Inc(Number);
  Result := Base + IntToStr(Number);
end;

function TTyDesignEnvironment.AcceptsChildren(
  AComponent: TComponent): Boolean;
begin
  Result := (AComponent is TWinControl) and
    (csAcceptsControls in TWinControl(AComponent).ControlStyle);
end;

function TTyDesignEnvironment.PersistentAt(const APath: string): TPersistent;
var
  Cut, Index: Integer;
  Inner: TObject;
  Part, Rest: string;
begin
  Result := nil;
  if (APath = '') or not Assigned(FRoot) then
    Exit;
  Cut := Pos('.', APath);
  if Cut = 0 then
    Cut := Length(APath) + 1;
  Part := Copy(APath, 1, Cut - 1);
  Rest := Copy(APath, Cut + 1, MaxInt);
  if SameText(Part, FRoot.Name) then
    Result := FRoot
  else
    Result := FRoot.FindComponent(Part);
  while Assigned(Result) and (Rest <> '') do
  begin
    Cut := Pos('.', Rest);
    if Cut = 0 then
      Cut := Length(Rest) + 1;
    Part := Copy(Rest, 1, Cut - 1);
    Delete(Rest, 1, Cut);
    Index := -1;
    Cut := Pos('[', Part);
    if Cut > 0 then
    begin
      Index := StrToIntDef(Copy(Part, Cut + 1, Length(Part) - Cut - 1), -1);
      Part := Copy(Part, 1, Cut - 1);
    end;
    if (Result is TComponent) and
      Assigned(TComponent(Result).FindComponent(Part)) then
      Inner := TComponent(Result).FindComponent(Part)
    else if IsPublishedProp(Result, Part) and
      (PropType(Result, Part) = tkClass) then
      Inner := GetObjectProp(Result, Part)
    else
      Inner := nil;
    if (Index >= 0) and (Inner is TCollection) then
      if Index < TCollection(Inner).Count then
        Inner := TCollection(Inner).Items[Index]
      else
        Inner := nil;
    if Inner is TPersistent then
      Result := TPersistent(Inner)
    else
      Result := nil;
  end;
end;

type
  TTyPersistentAccess = class(TPersistent);

function TTyDesignEnvironment.PathOf(APersistent: TPersistent): string;
var
  Collection: TCollection;
  Count, Index: Integer;
  Holder: TPersistent;
  Properties: PPropList;
begin
  Result := '';
  if not Assigned(APersistent) then
    Exit;
  if APersistent is TComponent then
  begin
    Result := TComponent(APersistent).Name;
    Holder := TComponent(APersistent).Owner;
    if (Holder <> FRoot) and (APersistent <> FRoot) and Assigned(Holder) and
      (Result <> '') then
      Result := PathOf(Holder) + '.' + Result;
    Exit;
  end;
  Collection := nil;
  if APersistent is TCollectionItem then
    Collection := TCollectionItem(APersistent).Collection;
  if Assigned(Collection) then
    Holder := Collection.Owner
  else
    Holder := TTyPersistentAccess(APersistent).GetOwner;
  if not Assigned(Holder) then
    Exit;
  Count := GetPropList(Holder, Properties);
  try
    for Index := 0 to Count - 1 do
      if (Properties^[Index]^.PropType^.Kind = tkClass) and
        ((GetObjectProp(Holder, Properties^[Index]) = Collection) and
        Assigned(Collection) or
        (GetObjectProp(Holder, Properties^[Index]) = APersistent)) then
      begin
        Result := PathOf(Holder) + '.' + Properties^[Index]^.Name;
        if Assigned(Collection) then
          Result := Result + '[' +
            IntToStr(TCollectionItem(APersistent).Index) + ']';
        Break;
      end;
  finally
    if Count > 0 then
      FreeMem(Properties);
  end;
end;

function TTyDesignEnvironment.HookCreateMethod(const AName: ShortString;
  ATypeInfo: PTypeInfo; APersistent: TPersistent;
  const APropertyPath: string): TMethod;
var
  Name: string;
begin
  Name := AName;
  if Pos('.', Name) > 0 then
    Name := Copy(Name, LastDelimiter('.', Name) + 1, MaxInt);
  SetLength(FWanted, Length(FWanted) + 1);
  FWanted[High(FWanted)].Name := Name;
  FWanted[High(FWanted)].Signature := MethodSignature(ATypeInfo,
    FWanted[High(FWanted)].Units);
  Result := FForms.Methods.MethodNamed(Name);
end;

function TTyDesignEnvironment.HookGetMethodName(const AMethod: TMethod;
  ACheckOwner: TObject; ARoot: TPersistent): string;
begin
  Result := DesignMethodName(AMethod);
end;

function TTyDesignEnvironment.HookMethodExists(const AName: string;
  AInstProp: PInstProp; var ACompatible, APublished,
  AIsMethod: Boolean): Boolean;
begin
  ACompatible := True;
  APublished := True;
  AIsMethod := True;
  Result := True;
end;

function TTyDesignEnvironment.HookFromAncestor(
  const AMethod: TMethod): Boolean;
begin
  Result := False;
end;

function TTyDesignEnvironment.HookFromRoot(const AMethod: TMethod): Boolean;
begin
  Result := DesignMethodName(AMethod) <> '';
end;

procedure TTyDesignEnvironment.HookNoMethods(AInstProp: PInstProp;
  const AProc: TGetStrProc);
begin
end;

procedure TTyDesignEnvironment.HookRenameMethod(const AOld, ANew: string);
begin
  FForms.Methods.Rename(AOld, ANew);
  NoteChange;
end;

procedure TTyDesignEnvironment.HookShowMethod(const AName: string);
begin
  FShowMethod := AName;
  if Pos('.', FShowMethod) > 0 then
    Delete(FShowMethod, 1, LastDelimiter('.', FShowMethod));
end;

function TTyDesignEnvironment.HookGetComponent(
  const APath: string): TComponent;
var
  Found: TPersistent;
begin
  Found := PersistentAt(APath);
  if Found is TComponent then
    Exit(TComponent(Found));
  Result := FForms.GlobalComponent(APath);
end;

procedure TTyDesignEnvironment.HookGetComponentNames(ATypeData: PTypeData;
  AProc: TGetStrProc);
var
  Index: Integer;
  Names: TStringList;

  procedure Collect(AOwner: TComponent; const APrefix: string);
  var
    Child: TComponent;
    Place: Integer;
  begin
    for Place := 0 to AOwner.ComponentCount - 1 do
    begin
      Child := AOwner.Components[Place];
      if Child.Name = '' then
        Continue;
      if Child.InheritsFrom(ATypeData^.ClassType) then
        Names.Add(APrefix + Child.Name);
      if csInline in Child.ComponentState then
        Collect(Child, APrefix + Child.Name + '.');
    end;
  end;

begin
  if not Assigned(FRoot) then
    Exit;
  Names := TStringList.Create;
  try
    if FRoot.InheritsFrom(ATypeData^.ClassType) then
      Names.Add(FRoot.Name);
    Collect(FRoot, '');
    FForms.GlobalNames(ATypeData^.ClassType, Names);
    for Index := 0 to Names.Count - 1 do
      AProc(Names[Index]);
  finally
    Names.Free;
  end;
end;

function TTyDesignEnvironment.HookGetRootClass: ShortString;
begin
  Result := '';
  if Assigned(FRoot) then
    Result := FRoot.ClassName;
end;

function TTyDesignEnvironment.HookAncestorProperty(
  const AProperty: TInstProp; out AAncestor: TInstProp): Boolean;
var
  Ancestor: TComponent;
begin
  Result := False;
  AAncestor := Default(TInstProp);
  if not (AProperty.Instance is TComponent) then
    Exit;
  Ancestor := FForms.AncestorOf(FRoot, TComponent(AProperty.Instance));
  if not Assigned(Ancestor) then
    Exit;
  AAncestor.Instance := Ancestor;
  AAncestor.PropInfo := GetPropInfo(Ancestor, AProperty.PropInfo^.Name);
  Result := Assigned(AAncestor.PropInfo) and
    (AAncestor.PropInfo^.PropType = AProperty.PropInfo^.PropType);
end;

procedure TTyDesignEnvironment.HookGetSelection(
  const ASelection: TPersistentSelectionList);
begin
  ASelection.Assign(FSelection);
end;

procedure TTyDesignEnvironment.HookSetSelection(
  const ASelection: TPersistentSelectionList);
begin
  if FSelection.IsEqual(ASelection) then
    Exit;
  FSelection.Assign(ASelection);
  FSelectionMoved := True;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TTyDesignEnvironment.HookModified(Sender: TObject);
begin
  NoteChange;
end;

procedure TTyDesignEnvironment.HookDelete(var APersistent: TPersistent);
var
  Item: TPersistent;
begin
  Item := APersistent;
  APersistent := nil;
  if (Item = nil) or (Item = FRoot) then
    Exit;
  FHook.PersistentDeleting(Item);
  FSelection.Remove(Item);
  Item.Free;
  FHook.PersistentDeleted(Item);
  NoteChange;
end;

procedure TTyDesignEnvironment.HookDependency(const AClass: TClass;
  const AUnitName: ShortString);
begin
  if AUnitName <> '' then
    FUnitsWanted.Add(AUnitName);
end;

end.
