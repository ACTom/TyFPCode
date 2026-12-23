unit tyfpcode.designerhost.profile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

function LoadDefaultDesignerProfile(out AReason: string): Boolean;
function DesignerProfileCatalog: TStrings;

implementation

uses
  Contnrs, Controls, Forms, StdCtrls, ExtCtrls, Buttons, ComCtrls, Menus,
  Grids, ActnList, Dialogs, Spin, CheckLst, ProjectIntf, NewItemIntf,
  tyControls.Design;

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

var
  Catalog: TStringList;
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

procedure CollectComponents(const APage: string;
  AComponentClasses: array of TComponentClass);
var
  Index: Integer;
begin
  for Index := 0 to High(AComponentClasses) do
  begin
    RegisterClass(AComponentClasses[Index]);
    Catalog.Add(APage + '=' + AComponentClasses[Index].ClassName);
  end;
end;

procedure CollectNoIcon(AComponentClasses: array of TComponentClass);
var
  Index: Integer;
begin
  for Index := 0 to High(AComponentClasses) do
    RegisterClass(AComponentClasses[Index]);
end;

procedure CollectActions(const ACategory: string;
  const AActionClasses: array of TBasicActionClass;
  AResource: TComponentClass);
var
  Index: Integer;
begin
  for Index := 0 to High(AActionClasses) do
    RegisterClass(AActionClasses[Index]);
end;

procedure RegisterLclClasses;
begin
  CollectComponents('Standard', [TMainMenu, TPopupMenu, TButton, TLabel,
    TEdit, TMemo, TToggleBox, TCheckBox, TRadioButton, TListBox, TComboBox,
    TScrollBar, TGroupBox, TRadioGroup, TCheckGroup, TPanel, TFrame,
    TActionList]);
  CollectComponents('Additional', [TBitBtn, TSpeedButton, TStaticText,
    TImage, TShape, TBevel, TPaintBox, TSplitter, TScrollBox,
    TCheckListBox, TStringGrid, TDrawGrid]);
  CollectComponents('Common Controls', [TTrackBar, TProgressBar,
    TTreeView, TListView, TStatusBar, TToolBar, TUpDown, TPageControl,
    TImageList, TSpinEdit, TFloatSpinEdit]);
  CollectComponents('System', [TTimer, TIdleTimer]);
  CollectNoIcon([TMenuItem, TAction, TTabSheet, TToolButton]);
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
end;

function LoadDefaultDesignerProfile(out AReason: string): Boolean;
begin
  AReason := '';
  Catalog.Clear;
  RegisterLclClasses;
  InstallBridge;
  RegisterComponentsProc := @CollectComponents;
  RegisterNoIconProc := @CollectNoIcon;
  RegisterActionsProc := @CollectActions;
  try
    tyControls.Design.Register;
    Result := True;
  except
    on E: Exception do
    begin
      AReason := 'the TyControls design-time registration raised ' +
        E.ClassName + ': ' + E.Message;
      Result := False;
    end;
  end;
end;

function DesignerProfileCatalog: TStrings;
begin
  Result := Catalog;
end;

initialization
  Catalog := TStringList.Create;
finalization
  if ProjectFileDescriptors = BridgeFiles then
    ProjectFileDescriptors := nil;
  if ProjectDescriptors = BridgeProjects then
    ProjectDescriptors := nil;
  if NewIDEItems = BridgeItems then
    NewIDEItems := nil;
  BridgeFiles.Free;
  BridgeProjects.Free;
  BridgeItems.Free;
  Catalog.Free;
end.
