unit tyfpcode.ui.listsurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.ListView, tyControls.ListView.Layout,
  tyControls.Columns, tyfpcode.core.listsurface;

type
  TTyListRowActivateEvent = procedure(ARow: TTyListRowId) of object;

  TTyListViewSurface = class(TInterfacedObject, ITyListSurface)
  private
    FList: TTyListView;
    FOnRowActivate: TTyListRowActivateEvent;
    procedure EnsureColumns(ACount: Integer);
    procedure HandleItemActivate(Sender: TObject; AIndex: Integer);
  public
    constructor Create(AList: TTyListView);
    procedure Detach;
    procedure BeginUpdate;
    procedure Clear;
    function AddRow(const ATexts: array of string; const AIcon: string;
      AEnabled: Boolean): TTyListRowId;
    procedure EndUpdate;
    function SelectedRow: TTyListRowId;
    procedure SelectRow(ARow: TTyListRowId);
    procedure MoveSelection(ADelta: Integer);
    property List: TTyListView read FList;
    property OnRowActivate: TTyListRowActivateEvent
      read FOnRowActivate write FOnRowActivate;
  end;

implementation

uses
  tyfpcode.ui.icons;

const
  DetailColumnWidth = 96;

constructor TTyListViewSurface.Create(AList: TTyListView);
begin
  inherited Create;
  FList := AList;
  FList.SmallImages := TyFPCodeIcons.Images;
  FList.ViewStyle := lvsReport;
  FList.ShowColumnHeaders := False;
  FList.Header.Options := FList.Header.Options + [hoAutoResize];
  FList.Header.AutoSizeIndex := 0;
  FList.OnItemActivate := @HandleItemActivate;
end;

procedure TTyListViewSurface.Detach;
begin
  if FList = nil then
    Exit;
  FList.OnItemActivate := nil;
end;

procedure TTyListViewSurface.EnsureColumns(ACount: Integer);
var
  Column: TTyColumn;
begin
  while FList.Columns.Count < ACount do
  begin
    Column := FList.Columns.Add as TTyColumn;
    if FList.Columns.Count > 1 then
      Column.Width := DetailColumnWidth;
  end;
end;

procedure TTyListViewSurface.BeginUpdate;
begin
  TyFPCodeIcons.BeginUpdate;
  FList.BeginUpdate;
end;

procedure TTyListViewSurface.Clear;
begin
  FList.Items.Clear;
end;

function TTyListViewSurface.AddRow(const ATexts: array of string;
  const AIcon: string; AEnabled: Boolean): TTyListRowId;
var
  Item: TTyListItem;
  Column: Integer;
begin
  EnsureColumns(Length(ATexts));
  TyFPCodeIcons.IndexOf(AIcon);
  Item := FList.Items.Add;
  if Length(ATexts) > 0 then
    Item.Caption := ATexts[0];
  for Column := 1 to High(ATexts) do
    Item.SubItems.Add(ATexts[Column]);
  Item.ImageName := AIcon;
  if not AEnabled then
    Item.States := Item.States + [lisDisabled];
  Result := FList.Items.Count - 1;
end;

procedure TTyListViewSurface.EndUpdate;
begin
  TyFPCodeIcons.EndUpdate;
  FList.EndUpdate;
end;

function TTyListViewSurface.SelectedRow: TTyListRowId;
begin
  Result := FList.ItemIndex;
  if (Result < 0) or (Result >= FList.Items.Count) then
    Result := TyNoListRow;
end;

procedure TTyListViewSurface.SelectRow(ARow: TTyListRowId);
begin
  if (ARow < 0) or (ARow >= FList.Items.Count) then
  begin
    FList.ItemIndex := -1;
    Exit;
  end;
  FList.ItemIndex := ARow;
  FList.ScrollIntoView(ARow);
end;

procedure TTyListViewSurface.MoveSelection(ADelta: Integer);
var
  Target: Integer;
begin
  if FList.Items.Count = 0 then
    Exit;
  if SelectedRow = TyNoListRow then
    Target := 0
  else
    Target := SelectedRow + ADelta;
  if Target < 0 then
    Target := 0;
  if Target > FList.Items.Count - 1 then
    Target := FList.Items.Count - 1;
  SelectRow(Target);
end;

procedure TTyListViewSurface.HandleItemActivate(Sender: TObject;
  AIndex: Integer);
begin
  if Assigned(FOnRowActivate) and (AIndex >= 0) and
    (AIndex < FList.Items.Count) then
    FOnRowActivate(AIndex);
end;

end.
