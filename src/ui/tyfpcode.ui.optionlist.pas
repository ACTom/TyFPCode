unit tyfpcode.ui.optionlist;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Frame, tyControls.Panel, tyControls.Button,
  tyControls.ListBox, tyControls.Edit;

type
  TTyOptionListFrame = class(TTyFrame)
    EntryHost: TTyPanel;
    ButtonPanel: TTyPanel;
    AddButton: TTyButton;
    RemoveButton: TTyButton;
    UpButton: TTyButton;
    DownButton: TTyButton;
    ItemsList: TTyListBox;
  private
    FEntry: TTyCustomEdit;
    FOnChange: TNotifyEvent;
    function GetValue: string;
    procedure Changed;
    procedure HandleAddClick(Sender: TObject);
    procedure HandleDownClick(Sender: TObject);
    procedure HandleEntryKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleRemoveClick(Sender: TObject);
    procedure HandleSelect(Sender: TObject);
    procedure HandleUpClick(Sender: TObject);
    procedure Move(ABy: Integer);
    procedure SetValue(const AValue: string);
    procedure ShowButtons;
  public
    constructor Create(AOwner: TComponent); override;
    procedure UseFolders(AFolders: Boolean);
    property Entry: TTyCustomEdit read FEntry;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property Value: string read GetValue write SetValue;
  end;

resourcestring
  OptionListEntryHint = 'New entry';
  OptionListFolderHint = 'New folder';

implementation

{$R *.lfm}

uses
  SysUtils, LCLType, tyControls.DirectoryEdit, tyfpcode.core.options;

constructor TTyOptionListFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  AddButton.OnClick := @HandleAddClick;
  RemoveButton.OnClick := @HandleRemoveClick;
  UpButton.OnClick := @HandleUpClick;
  DownButton.OnClick := @HandleDownClick;
  ItemsList.OnClick := @HandleSelect;
  UseFolders(False);
end;

procedure TTyOptionListFrame.UseFolders(AFolders: Boolean);
begin
  if Assigned(FEntry) and ((FEntry is TTyDirectoryEdit) = AFolders) then
    Exit;
  FreeAndNil(FEntry);
  if AFolders then
  begin
    FEntry := TTyDirectoryEdit.Create(Self);
    FEntry.TextHint := OptionListFolderHint;
    TTyDirectoryEdit(FEntry).OnKeyDown := @HandleEntryKey;
  end
  else
  begin
    FEntry := TTyEdit.Create(Self);
    FEntry.TextHint := OptionListEntryHint;
    TTyEdit(FEntry).OnKeyDown := @HandleEntryKey;
  end;
  FEntry.Name := 'EntryEdit';
  FEntry.Text := '';
  FEntry.Align := alClient;
  FEntry.Parent := EntryHost;
end;

function TTyOptionListFrame.GetValue: string;
begin
  Result := JoinOptionList(ItemsList.Items.ToStringArray);
end;

procedure TTyOptionListFrame.SetValue(const AValue: string);
var
  Item: string;
begin
  if AValue <> GetValue then
  begin
    ItemsList.Items.BeginUpdate;
    try
      ItemsList.Items.Clear;
      for Item in SplitOptionList(AValue) do
        ItemsList.Items.Add(Item);
    finally
      ItemsList.Items.EndUpdate;
    end;
  end;
  ShowButtons;
end;

procedure TTyOptionListFrame.ShowButtons;
var
  Index: Integer;
begin
  Index := ItemsList.ItemIndex;
  RemoveButton.Enabled := Index >= 0;
  UpButton.Enabled := Index > 0;
  DownButton.Enabled := (Index >= 0) and (Index < ItemsList.Items.Count - 1);
end;

procedure TTyOptionListFrame.Changed;
begin
  ShowButtons;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TTyOptionListFrame.HandleAddClick(Sender: TObject);
var
  Added: string;
begin
  Added := Trim(FEntry.Text);
  if (Added = '') or (ItemsList.Items.IndexOf(Added) >= 0) then
    Exit;
  ItemsList.ItemIndex := ItemsList.Items.Add(Added);
  FEntry.Text := '';
  Changed;
end;

procedure TTyOptionListFrame.HandleEntryKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key <> VK_RETURN) or (Shift <> []) then
    Exit;
  Key := 0;
  HandleAddClick(Sender);
end;

procedure TTyOptionListFrame.HandleRemoveClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := ItemsList.ItemIndex;
  if Index < 0 then
    Exit;
  FEntry.Text := ItemsList.Items[Index];
  ItemsList.Items.Delete(Index);
  if Index >= ItemsList.Items.Count then
    Dec(Index);
  ItemsList.ItemIndex := Index;
  Changed;
end;

procedure TTyOptionListFrame.Move(ABy: Integer);
var
  Index: Integer;
begin
  Index := ItemsList.ItemIndex;
  if (Index < 0) or (Index + ABy < 0) or
    (Index + ABy >= ItemsList.Items.Count) then
    Exit;
  ItemsList.Items.Move(Index, Index + ABy);
  ItemsList.ItemIndex := Index + ABy;
  Changed;
end;

procedure TTyOptionListFrame.HandleUpClick(Sender: TObject);
begin
  Move(-1);
end;

procedure TTyOptionListFrame.HandleDownClick(Sender: TObject);
begin
  Move(1);
end;

procedure TTyOptionListFrame.HandleSelect(Sender: TObject);
begin
  ShowButtons;
end;

end.
