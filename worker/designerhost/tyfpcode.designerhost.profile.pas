unit tyfpcode.designerhost.profile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs, LazarusPackageIntf;

type
  TTyRegisteredComponent = class
  public
    ClassRef: TComponentClass;
    PackageName: string;
    Page: string;
    UnitText: string;
  end;

  TTyDesignRegistry = class
  private
    FItems: TFPObjectList;
    FPackage: string;
    FProblems: TStringList;
    function GetCount: Integer;
    function GetItem(AIndex: Integer): TTyRegisteredComponent;
    procedure HandleUnit(const TheUnitName: string;
      RegisterProc: TRegisterProc);
    procedure RunPackages;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Load;
    procedure Add(const APage: string; AClass: TComponentClass);
    function Find(const AClassName: string): TTyRegisteredComponent;
    property Count: Integer read GetCount;
    property Items[AIndex: Integer]: TTyRegisteredComponent read GetItem;
      default;
    property Problems: TStringList read FProblems;
  end;

function DesignRegistry: TTyDesignRegistry;
function ComponentUnit(AClass: TClass): string;

var
  DesignFolder: string;

implementation

uses
  TypInfo, Forms, ActnList, ProjectIntf, NewItemIntf, IDEWindowIntf,
  IDEOptEditorIntf,
  Controls, Process, DB, BufDataset, CSVDataset, FPJSONDataset, SimpleIPC, XMLConf,
  EventLog, ServiceManager, ComponentEditors,
  FormEditingIntf, LazIDEIntf, SrcEditorIntf, MacroIntf, RegisterLCL, FCLLaz, IDEIntf, LazControls,
  LazControlDsgn, AllSynEdit, AllSynEditDsgn, DateTimeCtrls,
  DateTimeCtrlsDsgn, RunTimeTypeInfoControls, TAChartLazarusPkg, SQLDBLaz,
  DBFLaz, MemDSLaz, SDFLaz, TurboPowerIPro, TurboPowerIProDsgn,
  Printer4Lazarus, tyControls.Design;


type
  TTyBridgeFileDescriptors = class(TProjectFileDescriptors)
  private
    FItems: TObjectList;
  protected
    function GetItems(AIndex: Integer): TProjectFileDescriptor; override;
  public
    constructor Create;
    destructor Destroy; override;
    function Count: Integer; override;
    function GetUniqueName(const AName: string): string; override;
    function IndexOf(const AName: string): Integer; override;
    function IndexOf(AFileDescriptor: TProjectFileDescriptor): Integer;
      override;
    function FindByName(const AName: string): TProjectFileDescriptor;
      override;
    procedure RegisterFileDescriptor(
      AFileDescriptor: TProjectFileDescriptor); override;
    procedure UnregisterFileDescriptor(
      AFileDescriptor: TProjectFileDescriptor); override;
  end;

  TTyBridgeProjectDescriptors = class(TProjectDescriptors)
  private
    FItems: TObjectList;
  protected
    function GetItems(AIndex: Integer): TProjectDescriptor; override;
  public
    constructor Create;
    destructor Destroy; override;
    function Count: Integer; override;
    function GetUniqueName(const AName: string): string; override;
    function IndexOf(const AName: string): Integer; override;
    function IndexOf(ADescriptor: TProjectDescriptor): Integer; override;
    function FindByName(const AName: string): TProjectDescriptor; override;
    procedure RegisterDescriptor(ADescriptor: TProjectDescriptor); override;
    procedure UnregisterDescriptor(ADescriptor: TProjectDescriptor);
      override;
  end;

  TTyBridgeNewItems = class(TNewIDEItemCategories)
  private
    FItems: TObjectList;
  protected
    function GetItems(AIndex: Integer): TNewIDEItemCategory; override;
    procedure SetItems(AIndex: Integer;
      const AValue: TNewIDEItemCategory); override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear; override;
    procedure Add(ACategory: TNewIDEItemCategory); override;
    function Count: Integer; override;
    function IndexOf(const ACategoryName: string): Integer; override;
    function FindByName(
      const ACategoryName: string): TNewIDEItemCategory; override;
    procedure RegisterItem(const APaths: string;
      ANewItem: TNewIDEItemTemplate); override;
    procedure UnregisterItem(ANewItem: TNewIDEItemTemplate); override;
    function FindCategoryByPath(const APath: string;
      AErrorOnNotFound: Boolean): TNewIDEItemCategory; override;
  end;

type
  TTyBridgeIde = class(TLazIDEInterface)
  protected
    function GetActiveProject: TLazProject; override;
  end;

  TTyBridgeMacros = class(TIDEMacros)
  public
    function StrHasMacros(const s: string): Boolean; override;
    function SubstituteMacros(var s: string): Boolean; override;
    function IsMacro(const Name: string): Boolean; override;
  end;

  TTyBridgeSourceEditors = class(TSourceEditorManagerInterface)
  protected
    function GetActiveEditor: TSourceEditorInterface; override;
    function GetActiveSourceWindow: TSourceEditorWindowInterface; override;
  public
    function GetEditorControlSettings(
      AEditor: TControl): Boolean; override;
    function GetHighlighterSettings(AHighlighter: TObject): Boolean; override;
    function SourceEditorCount: Integer; override;
  end;

var
  BridgeEditors: TSourceEditorManagerInterface;
  BridgeIde: TLazIDEInterface;
  BridgeMacros: TIDEMacros;
  Registry: TTyDesignRegistry;
  BridgeFiles: TTyBridgeFileDescriptors;
  BridgeProjects: TTyBridgeProjectDescriptors;
  BridgeItems: TTyBridgeNewItems;

constructor TTyBridgeFileDescriptors.Create;
begin
  inherited Create;
  FItems := TObjectList.Create(False);
end;

destructor TTyBridgeFileDescriptors.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

function TTyBridgeFileDescriptors.GetItems(
  AIndex: Integer): TProjectFileDescriptor;
begin
  Result := TProjectFileDescriptor(FItems[AIndex]);
end;

function TTyBridgeFileDescriptors.Count: Integer;
begin
  Result := FItems.Count;
end;

function TTyBridgeFileDescriptors.GetUniqueName(const AName: string): string;
begin
  Result := AName;
end;

function TTyBridgeFileDescriptors.IndexOf(const AName: string): Integer;
begin
  for Result := 0 to FItems.Count - 1 do
    if SameText(Items[Result].Name, AName) then
      Exit;
  Result := -1;
end;

function TTyBridgeFileDescriptors.IndexOf(
  AFileDescriptor: TProjectFileDescriptor): Integer;
begin
  Result := FItems.IndexOf(AFileDescriptor);
end;

function TTyBridgeFileDescriptors.FindByName(
  const AName: string): TProjectFileDescriptor;
var
  Index: Integer;
begin
  Result := nil;
  Index := IndexOf(AName);
  if Index >= 0 then
    Result := Items[Index];
end;

procedure TTyBridgeFileDescriptors.RegisterFileDescriptor(
  AFileDescriptor: TProjectFileDescriptor);
begin
  FItems.Add(AFileDescriptor);
end;

procedure TTyBridgeFileDescriptors.UnregisterFileDescriptor(
  AFileDescriptor: TProjectFileDescriptor);
begin
  FItems.Remove(AFileDescriptor);
end;

constructor TTyBridgeProjectDescriptors.Create;
begin
  inherited Create;
  FItems := TObjectList.Create(False);
end;

destructor TTyBridgeProjectDescriptors.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

function TTyBridgeProjectDescriptors.GetItems(
  AIndex: Integer): TProjectDescriptor;
begin
  Result := TProjectDescriptor(FItems[AIndex]);
end;

function TTyBridgeProjectDescriptors.Count: Integer;
begin
  Result := FItems.Count;
end;

function TTyBridgeProjectDescriptors.GetUniqueName(
  const AName: string): string;
begin
  Result := AName;
end;

function TTyBridgeProjectDescriptors.IndexOf(const AName: string): Integer;
begin
  for Result := 0 to FItems.Count - 1 do
    if SameText(Items[Result].Name, AName) then
      Exit;
  Result := -1;
end;

function TTyBridgeProjectDescriptors.IndexOf(
  ADescriptor: TProjectDescriptor): Integer;
begin
  Result := FItems.IndexOf(ADescriptor);
end;

function TTyBridgeProjectDescriptors.FindByName(
  const AName: string): TProjectDescriptor;
var
  Index: Integer;
begin
  Result := nil;
  Index := IndexOf(AName);
  if Index >= 0 then
    Result := Items[Index];
end;

procedure TTyBridgeProjectDescriptors.RegisterDescriptor(
  ADescriptor: TProjectDescriptor);
begin
  FItems.Add(ADescriptor);
end;

procedure TTyBridgeProjectDescriptors.UnregisterDescriptor(
  ADescriptor: TProjectDescriptor);
begin
  FItems.Remove(ADescriptor);
end;

constructor TTyBridgeNewItems.Create;
begin
  inherited Create;
  FItems := TObjectList.Create(False);
end;

destructor TTyBridgeNewItems.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

function TTyBridgeNewItems.GetItems(AIndex: Integer): TNewIDEItemCategory;
begin
  Result := TNewIDEItemCategory(FItems[AIndex]);
end;

procedure TTyBridgeNewItems.SetItems(AIndex: Integer;
  const AValue: TNewIDEItemCategory);
begin
  FItems[AIndex] := AValue;
end;

procedure TTyBridgeNewItems.Clear;
begin
  FItems.Clear;
end;

procedure TTyBridgeNewItems.Add(ACategory: TNewIDEItemCategory);
begin
  FItems.Add(ACategory);
end;

function TTyBridgeNewItems.Count: Integer;
begin
  Result := FItems.Count;
end;

function TTyBridgeNewItems.IndexOf(const ACategoryName: string): Integer;
begin
  for Result := 0 to FItems.Count - 1 do
    if SameText(Items[Result].Name, ACategoryName) then
      Exit;
  Result := -1;
end;

function TTyBridgeNewItems.FindByName(
  const ACategoryName: string): TNewIDEItemCategory;
var
  Index: Integer;
begin
  Result := nil;
  Index := IndexOf(ACategoryName);
  if Index >= 0 then
    Result := Items[Index];
end;

procedure TTyBridgeNewItems.RegisterItem(const APaths: string;
  ANewItem: TNewIDEItemTemplate);
begin
end;

procedure TTyBridgeNewItems.UnregisterItem(ANewItem: TNewIDEItemTemplate);
begin
end;

function TTyBridgeNewItems.FindCategoryByPath(const APath: string;
  AErrorOnNotFound: Boolean): TNewIDEItemCategory;
begin
  Result := FindByName(APath);
end;

function TTyBridgeIde.GetActiveProject: TLazProject;
begin
  Result := nil;
end;

function TTyBridgeSourceEditors.GetActiveEditor: TSourceEditorInterface;
begin
  Result := nil;
end;

function TTyBridgeSourceEditors.GetActiveSourceWindow:
  TSourceEditorWindowInterface;
begin
  Result := nil;
end;

function TTyBridgeSourceEditors.GetEditorControlSettings(
  AEditor: TControl): Boolean;
begin
  Result := False;
end;

function TTyBridgeSourceEditors.GetHighlighterSettings(
  AHighlighter: TObject): Boolean;
begin
  Result := False;
end;

function TTyBridgeSourceEditors.SourceEditorCount: Integer;
begin
  Result := 0;
end;

function TTyBridgeMacros.StrHasMacros(const s: string): Boolean;
begin
  Result := Pos('$', s) > 0;
end;

function TTyBridgeMacros.SubstituteMacros(var s: string): Boolean;
var
  Cut, Stop: Integer;
begin
  Cut := Pos('$', s);
  while Cut > 0 do
  begin
    Stop := Cut + 1;
    while (Stop <= Length(s)) and (s[Stop] in ['A'..'Z', 'a'..'z', '0'..'9',
      '_', '(', ')']) do
      Inc(Stop);
    Delete(s, Cut, Stop - Cut);
    Insert(DesignFolder, s, Cut);
    Cut := Pos('$', s);
  end;
  Result := True;
end;

function TTyBridgeMacros.IsMacro(const Name: string): Boolean;
begin
  Result := False;
end;

procedure CollectComponents(const APage: string;
  AComponentClasses: array of TComponentClass);
var
  Index: Integer;
begin
  for Index := 0 to High(AComponentClasses) do
    Registry.Add(APage, AComponentClasses[Index]);
end;

type
  TTyDatasetNeeds = class(TComponentRequirements)
    procedure RequiredUnits(AUnits: TStrings); override;
  end;

procedure TTyDatasetNeeds.RequiredUnits(AUnits: TStrings);
begin
  AUnits.Add('DB');
end;

procedure CollectFreePascalComponents;
begin
  CollectComponents('Data Access', [TDataSource, TBufDataset, TCSVDataset,
    TJSONDataset]);
  RegisterComponentRequirements([TBufDataset, TCSVDataset, TJSONDataset],
    TTyDatasetNeeds);
  CollectComponents('System', [TSimpleIPCClient, TSimpleIPCServer,
    TXMLConfig, TEventLog, TServiceManager, TProcess]);
end;

procedure CollectNoIcon(AComponentClasses: array of TComponentClass);
var
  Index: Integer;
begin
  for Index := 0 to High(AComponentClasses) do
    Registry.Add('', AComponentClasses[Index]);
end;

procedure CollectActions(const ACategory: string;
  const AActionClasses: array of TBasicActionClass;
  AResource: TComponentClass);
var
  Index: Integer;
begin
  for Index := 0 to High(AActionClasses) do
    Registry.Add('', AActionClasses[Index]);
end;

procedure InstallBridge;
begin
  if ProjectFileDescriptors = nil then
  begin
    BridgeFiles := TTyBridgeFileDescriptors.Create;
    ProjectFileDescriptors := BridgeFiles;
  end;
  if ProjectDescriptors = nil then
  begin
    BridgeProjects := TTyBridgeProjectDescriptors.Create;
    ProjectDescriptors := BridgeProjects;
  end;
  if NewIDEItems = nil then
  begin
    BridgeItems := TTyBridgeNewItems.Create;
    NewIDEItems := BridgeItems;
  end;
  if LazarusIDE = nil then
  begin
    {$PUSH}{$WARN 4046 OFF}
    BridgeIde := TTyBridgeIde.Create(nil);
    {$POP}
    LazarusIDE := BridgeIde;
  end;
  if SourceEditorManagerIntf = nil then
  begin
    {$PUSH}{$WARN 4046 OFF}
    BridgeEditors := TTyBridgeSourceEditors.Create(nil);
    {$POP}
    SourceEditorManagerIntf := BridgeEditors;
  end;
  if IDEMacros = nil then
  begin
    BridgeMacros := TTyBridgeMacros.Create;
    IDEMacros := BridgeMacros;
  end;
  if IDEDialogLayoutList = nil then
    IDEDialogLayoutList := TIDEDialogLayoutList.Create;
end;

function ComponentUnit(AClass: TClass): string;
var
  Info: PTypeInfo;
begin
  Result := '';
  Info := AClass.ClassInfo;
  if Assigned(Info) then
    Result := GetTypeData(Info)^.UnitName;
end;

function DesignRegistry: TTyDesignRegistry;
begin
  Result := Registry;
end;

constructor TTyDesignRegistry.Create;
begin
  inherited Create;
  FItems := TFPObjectList.Create(True);
  FProblems := TStringList.Create;
end;

destructor TTyDesignRegistry.Destroy;
begin
  FItems.Free;
  FProblems.Free;
  inherited Destroy;
end;

function TTyDesignRegistry.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TTyDesignRegistry.GetItem(AIndex: Integer): TTyRegisteredComponent;
begin
  Result := TTyRegisteredComponent(FItems[AIndex]);
end;

function TTyDesignRegistry.Find(
  const AClassName: string): TTyRegisteredComponent;
var
  Index: Integer;
begin
  for Index := 0 to Count - 1 do
    if SameText(Items[Index].ClassRef.ClassName, AClassName) then
      Exit(Items[Index]);
  Result := nil;
end;

procedure TTyDesignRegistry.Add(const APage: string;
  AClass: TComponentClass);
var
  Item: TTyRegisteredComponent;
begin
  Classes.RegisterClass(AClass);
  Item := Find(AClass.ClassName);
  if Assigned(Item) then
  begin
    if Item.Page = '' then
      Item.Page := APage;
    Exit;
  end;
  Item := TTyRegisteredComponent.Create;
  Item.ClassRef := AClass;
  Item.Page := APage;
  Item.PackageName := FPackage;
  Item.UnitText := ComponentUnit(AClass);
  FItems.Add(Item);
end;

procedure TTyDesignRegistry.HandleUnit(const TheUnitName: string;
  RegisterProc: TRegisterProc);
begin
  if not Assigned(RegisterProc) then
    Exit;
  try
    RegisterProc();
  except
    on E: Exception do
      FProblems.Add(FPackage + '.' + TheUnitName + ': ' + E.ClassName + ': ' +
        E.Message);
  end;
end;

procedure TTyDesignRegistry.RunPackages;
var
  Index: Integer;
  Package: PRegisteredPackage;
begin
  if not Assigned(RegisteredPackages) then
    Exit;
  for Index := 0 to RegisteredPackages.Count - 1 do
  begin
    Package := PRegisteredPackage(RegisteredPackages[Index]);
    FPackage := Package^.Name;
    if Assigned(Package^.RegisterProc) then
      try
        Package^.RegisterProc();
      except
        on E: Exception do
          FProblems.Add(FPackage + ': ' + E.ClassName + ': ' + E.Message);
      end;
  end;
end;

procedure TTyDesignRegistry.Load;
begin
  FItems.Clear;
  FProblems.Clear;
  InstallBridge;
  RegisterUnitProc := @HandleUnit;
  RegisterComponentsProc := @CollectComponents;
  RegisterNoIconProc := @CollectNoIcon;
  RegisterActionsProc := @CollectActions;
  FormEditingHook.RegisterDesignerBaseClass(TForm);
  FormEditingHook.RegisterDesignerBaseClass(TFrame);
  FormEditingHook.RegisterDesignerBaseClass(TDataModule);
  FormEditingHook.RegisterDesignerBaseClass(TAbstractIDEOptionsEditor);
  RunPackages;
  FPackage := 'FCL';
  CollectFreePascalComponents;
  FPackage := 'tycontrols_dt';
  HandleUnit('tyControls.Design', @tyControls.Design.Register);
end;

initialization
  Registry := TTyDesignRegistry.Create;
  RegisterLCLBase;
finalization
  if ProjectFileDescriptors = BridgeFiles then
    ProjectFileDescriptors := nil;
  if ProjectDescriptors = BridgeProjects then
    ProjectDescriptors := nil;
  if NewIDEItems = BridgeItems then
    NewIDEItems := nil;
  if LazarusIDE = BridgeIde then
    LazarusIDE := nil;
  BridgeIde.Free;
  if SourceEditorManagerIntf = BridgeEditors then
    SourceEditorManagerIntf := nil;
  BridgeEditors.Free;
  if IDEMacros = BridgeMacros then
    IDEMacros := nil;
  BridgeMacros.Free;
  BridgeFiles.Free;
  BridgeProjects.Free;
  BridgeItems.Free;
  Registry.Free;
end.
