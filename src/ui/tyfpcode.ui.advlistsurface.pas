unit tyfpcode.ui.advlistsurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LCLType, tyControls.AdvancedListBox,
  tyfpcode.core.listsurface, tyfpcode.ui.listsurface;

type
  TTyAdvancedListBoxSurface = class(TInterfacedObject, ITyListSurface)
  private
    FList: TTyAdvancedListBox;
    FOnRowActivate: TTyListRowActivateEvent;
    procedure HandleDoubleClick(Sender: TObject);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ActivateSelected;
  public
    constructor Create(AList: TTyAdvancedListBox);
    procedure Detach;
    procedure BeginUpdate;
    procedure Clear;
    function AddRow(const ATexts: array of string; const AIcon: string;
      AEnabled: Boolean): TTyListRowId;
    procedure EndUpdate;
    function SelectedRow: TTyListRowId;
    procedure SelectRow(ARow: TTyListRowId);
    procedure MoveSelection(ADelta: Integer);
    function IconNameOf(ARow: TTyListRowId): string;
    property List: TTyAdvancedListBox read FList;
    property OnRowActivate: TTyListRowActivateEvent
      read FOnRowActivate write FOnRowActivate;
  end;

implementation

uses
  tyfpcode.ui.icons;

constructor TTyAdvancedListBoxSurface.Create(AList: TTyAdvancedListBox);
begin
  inherited Create;
  FList := AList;
  FList.Images := TyFPCodeIcons.Images;
  FList.OnDblClick := @HandleDoubleClick;
  FList.OnKeyDown := @HandleKeyDown;
end;

procedure TTyAdvancedListBoxSurface.Detach;
begin
  if FList = nil then
    Exit;
  FList.OnDblClick := nil;
  FList.OnKeyDown := nil;
end;

procedure TTyAdvancedListBoxSurface.BeginUpdate;
begin
  TyFPCodeIcons.BeginUpdate;
  FList.Items.BeginUpdate;
end;

procedure TTyAdvancedListBoxSurface.Clear;
begin
  FList.Items.Clear;
end;

function TTyAdvancedListBoxSurface.AddRow(const ATexts: array of string;
  const AIcon: string; AEnabled: Boolean): TTyListRowId;
var
  Subtitle, Title: string;
begin
  Title := '';
  Subtitle := '';
  if Length(ATexts) > 0 then
    Title := ATexts[0];
  if Length(ATexts) > 1 then
    Subtitle := ATexts[1];
  FList.AddItem(Title, Subtitle, TyFPCodeIcons.IndexOf(AIcon));
  Result := FList.Items.Count - 1;
  FList.ItemEnabled[Result] := AEnabled;
end;

procedure TTyAdvancedListBoxSurface.EndUpdate;
begin
  TyFPCodeIcons.EndUpdate;
  FList.Items.EndUpdate;
end;

function TTyAdvancedListBoxSurface.SelectedRow: TTyListRowId;
begin
  Result := FList.ItemIndex;
  if (Result < 0) or (Result >= FList.Items.Count) then
    Result := TyNoListRow;
end;

procedure TTyAdvancedListBoxSurface.SelectRow(ARow: TTyListRowId);
begin
  if (ARow < 0) or (ARow >= FList.Items.Count) then
    FList.ItemIndex := -1
  else
    FList.ItemIndex := ARow;
end;

procedure TTyAdvancedListBoxSurface.MoveSelection(ADelta: Integer);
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

function TTyAdvancedListBoxSurface.IconNameOf(ARow: TTyListRowId): string;
var
  Index: Integer;
begin
  Result := '';
  Index := FList.ImageIndexOf(ARow);
  if (Index >= 0) and (Index < TyFPCodeIcons.Images.Names.Count) then
    Result := TyFPCodeIcons.Images.Names[Index];
end;

procedure TTyAdvancedListBoxSurface.ActivateSelected;
begin
  if Assigned(FOnRowActivate) and (SelectedRow <> TyNoListRow) then
    FOnRowActivate(SelectedRow);
end;

procedure TTyAdvancedListBoxSurface.HandleDoubleClick(Sender: TObject);
begin
  ActivateSelected;
end;

procedure TTyAdvancedListBoxSurface.HandleKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    ActivateSelected;
  end;
end;

end.
