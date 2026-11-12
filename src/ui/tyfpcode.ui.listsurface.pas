unit tyfpcode.ui.listsurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.ListView, tyControls.ListView.Layout,
  tyControls.Columns, tyControls.Icons.Lucide, tyfpcode.core.listsurface;

type
  TTyListRowActivateEvent = procedure(ARow: TTyListRowId) of object;

  TTyListViewSurface = class(TInterfacedObject, ITyListSurface)
  private
    FImages: TTyLucideImageList;
    FList: TTyListView;
    FOnRowActivate: TTyListRowActivateEvent;
    FPendingRow: TTyListRowId;
    FRowPending: Boolean;
    FUpdateDepth: Integer;
    procedure EnsureColumns(ACount: Integer);
    procedure EnsureIcon(const AIcon: string);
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
  tyfpcode.ui.theme;

const
  DetailColumnWidth = 96;

constructor TTyListViewSurface.Create(AList: TTyListView);
begin
  inherited Create;
  FList := AList;
  if FList.SmallImages is TTyLucideImageList then
    FImages := TTyLucideImageList(FList.SmallImages)
  else
  begin
    FImages := TTyThemedLucideImageList.CreateFor(FList);
    FList.SmallImages := FImages;
  end;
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

procedure TTyListViewSurface.EnsureIcon(const AIcon: string);
begin
  if (AIcon <> '') and (FImages.Names.IndexOf(AIcon) < 0) then
    FImages.Names.Add(AIcon);
end;

procedure TTyListViewSurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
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
  EnsureIcon(AIcon);
  Item := FList.Items.Add;
  if Length(ATexts) > 0 then
    Item.Caption := ATexts[0];
  for Column := 1 to High(ATexts) do
    Item.SubItems.Add(ATexts[Column]);
  Item.ImageName := AIcon;
  if not AEnabled then
    Item.States := Item.States + [lisDisabled];
  Result := Item.Index;
end;

procedure TTyListViewSurface.EndUpdate;
begin
  FList.EndUpdate;
  if FUpdateDepth > 0 then
    Dec(FUpdateDepth);
  if (FUpdateDepth = 0) and FRowPending then
  begin
    FRowPending := False;
    SelectRow(FPendingRow);
  end;
end;

function TTyListViewSurface.SelectedRow: TTyListRowId;
begin
  if FRowPending then
    Result := FPendingRow
  else
    Result := FList.ItemIndex;
  if (Result < 0) or (Result >= FList.Items.Count) then
    Result := TyNoListRow;
end;

procedure TTyListViewSurface.SelectRow(ARow: TTyListRowId);
begin
  if FUpdateDepth > 0 then
  begin
    FPendingRow := ARow;
    FRowPending := True;
    Exit;
  end;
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
