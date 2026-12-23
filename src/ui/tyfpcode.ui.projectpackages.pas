unit tyfpcode.ui.projectpackages;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.Button, tyControls.SearchBox,
  tyControls.ListBox, tyControls.ListView, tyfpcode.core.listsurface,
  tyfpcode.lazarus.lpioptions, tyfpcode.ui.listsurface;

type
  TTyKnownPackagesFunc = function: TStringArray of object;
  TTyPackageNameFunc = function(const AKnown: string): string of object;

  TTyProjectPackagesFrame = class(TTyFrame)
    RequiredPanel: TTyPanel;
    RequiredLabel: TTyLabel;
    RequiredList: TTyListView;
    RemoveButton: TTyButton;
    KnownPanel: TTyPanel;
    FilterBox: TTySearchBox;
    KnownList: TTyListBox;
    AddButton: TTyButton;
  private
    FKnown: TStringArray;
    FNameOf: TTyPackageNameFunc;
    FOptions: TTyLpiOptions;
    FRevision: Integer;
    FSurface: TTyListViewSurface;
    FSurfaceRef: ITyListSurface;
    function Requires(const AName: string): Boolean;
    procedure HandleAddClick(Sender: TObject);
    procedure HandleFilter(Sender: TObject);
    procedure HandleRemoveClick(Sender: TObject);
    procedure HandleSelect(Sender: TObject);
    procedure HandleSelectItem(Sender: TObject; AIndex: Integer;
      ASelected: Boolean);
    procedure ShowButtons;
    procedure ShowKnown;
    procedure ShowRequired;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(AOptions: TTyLpiOptions; const AKnown: TStringArray;
      ANameOf: TTyPackageNameFunc);
    procedure Filter(const AText: string);
    procedure Poll;
    procedure Unbind;
    property Surface: TTyListViewSurface read FSurface;
  end;

resourcestring
  ProjectPackageLeast = '%s or later';

implementation

{$R *.lfm}

constructor TTyProjectPackagesFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyListViewSurface.Create(RequiredList);
  FSurfaceRef := FSurface;
  RequiredList.OnSelectItem := @HandleSelectItem;
  FilterBox.OnInvokeSearch := @HandleFilter;
  KnownList.OnClick := @HandleSelect;
  KnownList.OnDblClick := @HandleAddClick;
  AddButton.OnClick := @HandleAddClick;
  RemoveButton.OnClick := @HandleRemoveClick;
end;

destructor TTyProjectPackagesFrame.Destroy;
begin
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyProjectPackagesFrame.Bind(AOptions: TTyLpiOptions;
  const AKnown: TStringArray; ANameOf: TTyPackageNameFunc);
begin
  FOptions := AOptions;
  FKnown := AKnown;
  FNameOf := ANameOf;
  ShowRequired;
  ShowKnown;
end;

procedure TTyProjectPackagesFrame.Unbind;
begin
  FOptions := nil;
end;

procedure TTyProjectPackagesFrame.Poll;
begin
  if not Assigned(FOptions) or (FRevision = FOptions.Revision) then
    Exit;
  ShowRequired;
  ShowKnown;
end;

function TTyProjectPackagesFrame.Requires(const AName: string): Boolean;
var
  Package: TTyLpiPackage;
begin
  for Package in FOptions.Packages do
    if SameText(Package.Name, AName) then
      Exit(True);
  Result := False;
end;

procedure TTyProjectPackagesFrame.ShowRequired;
var
  Least: string;
  Package: TTyLpiPackage;
begin
  FRevision := FOptions.Revision;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    for Package in FOptions.Packages do
    begin
      Least := '';
      if Package.MinVersion <> '' then
        Least := Format(ProjectPackageLeast, [Package.MinVersion]);
      FSurface.AddRow([Package.Name, Least], 'package', True);
    end;
  finally
    FSurface.EndUpdate;
  end;
  ShowButtons;
end;

procedure TTyProjectPackagesFrame.ShowKnown;
var
  Entry, Wanted: string;
  Index: Integer;
begin
  KnownList.Items.BeginUpdate;
  try
    KnownList.Items.Clear;
    for Entry in FKnown do
      if ((Trim(FilterBox.Text) = '') or
        (Pos(LowerCase(Trim(FilterBox.Text)), LowerCase(Entry)) > 0)) and
        not Requires(Entry) then
        KnownList.Items.Add(Entry);
  finally
    KnownList.Items.EndUpdate;
  end;
  Wanted := LowerCase(Trim(FilterBox.Text));
  if Wanted <> '' then
    for Index := KnownList.Items.Count - 1 downto 0 do
      if (Index = 0) and (KnownList.ItemIndex < 0) or
        (Pos(Wanted, LowerCase(KnownList.Items[Index])) = 1) then
        KnownList.ItemIndex := Index;
  ShowButtons;
end;

procedure TTyProjectPackagesFrame.ShowButtons;
begin
  RemoveButton.Enabled := FSurface.SelectedRow >= 0;
  AddButton.Enabled := KnownList.ItemIndex >= 0;
end;

procedure TTyProjectPackagesFrame.HandleFilter(Sender: TObject);
begin
  if Assigned(FOptions) then
    ShowKnown;
end;

procedure TTyProjectPackagesFrame.Filter(const AText: string);
begin
  FilterBox.Text := AText;
  ShowKnown;
end;

procedure TTyProjectPackagesFrame.HandleSelect(Sender: TObject);
begin
  ShowButtons;
end;

procedure TTyProjectPackagesFrame.HandleSelectItem(Sender: TObject;
  AIndex: Integer; ASelected: Boolean);
begin
  if Assigned(FOptions) then
    ShowButtons;
end;

procedure TTyProjectPackagesFrame.HandleAddClick(Sender: TObject);
begin
  if not Assigned(FOptions) or (KnownList.ItemIndex < 0) then
    Exit;
  FOptions.AddPackage(FNameOf(KnownList.Items[KnownList.ItemIndex]));
  Poll;
end;

procedure TTyProjectPackagesFrame.HandleRemoveClick(Sender: TObject);
var
  Row: Integer;
begin
  Row := FSurface.SelectedRow;
  if (Row < 0) or (Row > High(FOptions.Packages)) then
    Exit;
  FOptions.DropPackage(FOptions.Packages[Row].Name);
  Poll;
end;

end.
