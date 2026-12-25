unit tyfpcode.ui.packagefiles;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.Button, tyControls.CheckBox, tyControls.ListView,
  tyfpcode.core.listsurface, tyfpcode.lazarus.lpioptions,
  tyfpcode.ui.listsurface;

type
  TTyPackageFilesFrame = class(TTyFrame)
    FilesList: TTyListView;
    ButtonPanel: TTyPanel;
    AddButton: TTyButton;
    RemoveButton: TTyButton;
    ChoicePanel: TTyPanel;
    RegistersCheck: TTyCheckBox;
    UsedCheck: TTyCheckBox;
  private
    FFilling: Boolean;
    FOnAdd: TNotifyEvent;
    FOptions: TTyLpiOptions;
    FRevision: Integer;
    FSurface: TTyListViewSurface;
    FSurfaceRef: ITyListSurface;
    function TryChosen(out AFile: TTyLpkFile): Boolean;
    procedure HandleAddClick(Sender: TObject);
    procedure HandleChoice(Sender: TObject);
    procedure HandleRemoveClick(Sender: TObject);
    procedure HandleSelectItem(Sender: TObject; AIndex: Integer;
      ASelected: Boolean);
    procedure ShowChoice;
    procedure ShowFiles;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(AOptions: TTyLpiOptions);
    procedure Choose(const APath: string);
    procedure Poll;
    procedure Unbind;
    property Surface: TTyListViewSurface read FSurface;
    property OnAdd: TNotifyEvent read FOnAdd write FOnAdd;
  end;

resourcestring
  PackageFileRegisters = 'registers components';
  PackageFileUnused = 'not in the uses section';

implementation

uses
  tyfpcode.lazarus.lpkbook;

{$R *.lfm}

constructor TTyPackageFilesFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyListViewSurface.Create(FilesList);
  FSurfaceRef := FSurface;
  FilesList.OnSelectItem := @HandleSelectItem;
  AddButton.OnClick := @HandleAddClick;
  RemoveButton.OnClick := @HandleRemoveClick;
  RegistersCheck.OnClick := @HandleChoice;
  UsedCheck.OnClick := @HandleChoice;
end;

destructor TTyPackageFilesFrame.Destroy;
begin
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyPackageFilesFrame.Bind(AOptions: TTyLpiOptions);
begin
  FOptions := AOptions;
  ShowFiles;
end;

procedure TTyPackageFilesFrame.Unbind;
begin
  FOptions := nil;
end;

procedure TTyPackageFilesFrame.Poll;
begin
  if Assigned(FOptions) and (FRevision <> FOptions.Revision) then
    ShowFiles;
end;

procedure TTyPackageFilesFrame.ShowFiles;
var
  Chosen: Integer;
  Entry: TTyLpkFile;
  Icon, Remark: string;
begin
  FRevision := FOptions.Revision;
  Chosen := FSurface.SelectedRow;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    for Entry in FOptions.Files do
    begin
      Icon := 'file';
      Remark := '';
      if Entry.Kind = FileKindUnit then
      begin
        Icon := 'file-code';
        if not Entry.IsUsed then
          Remark := PackageFileUnused;
      end;
      if Entry.Registers then
        Remark := PackageFileRegisters;
      FSurface.AddRow([Entry.Path, Entry.Kind, Remark], Icon, True);
    end;
  finally
    FSurface.EndUpdate;
  end;
  if (Chosen >= 0) and (Chosen < FilesList.Items.Count) then
    FilesList.ItemIndex := Chosen;
  ShowChoice;
end;

function TTyPackageFilesFrame.TryChosen(out AFile: TTyLpkFile): Boolean;
var
  Row: Integer;
begin
  AFile := Default(TTyLpkFile);
  Row := -1;
  if Assigned(FOptions) then
    Row := FSurface.SelectedRow;
  Result := (Row >= 0) and (Row <= High(FOptions.Files));
  if Result then
    AFile := FOptions.Files[Row];
end;

procedure TTyPackageFilesFrame.ShowChoice;
var
  Chosen: TTyLpkFile;
begin
  FFilling := True;
  try
    RemoveButton.Enabled := TryChosen(Chosen);
    RegistersCheck.Enabled := Chosen.Kind = FileKindUnit;
    UsedCheck.Enabled := RegistersCheck.Enabled;
    RegistersCheck.Checked := Chosen.Registers;
    UsedCheck.Checked := Chosen.IsUsed;
  finally
    FFilling := False;
  end;
end;

procedure TTyPackageFilesFrame.Choose(const APath: string);
var
  Index: Integer;
begin
  for Index := 0 to High(FOptions.Files) do
    if SameText(FOptions.Files[Index].Path, APath) then
      FilesList.ItemIndex := Index;
  ShowChoice;
end;

procedure TTyPackageFilesFrame.HandleSelectItem(Sender: TObject;
  AIndex: Integer; ASelected: Boolean);
begin
  if Assigned(FOptions) then
    ShowChoice;
end;

procedure TTyPackageFilesFrame.HandleAddClick(Sender: TObject);
begin
  if Assigned(FOnAdd) then
    FOnAdd(Self);
  Poll;
end;

procedure TTyPackageFilesFrame.HandleRemoveClick(Sender: TObject);
var
  Chosen: TTyLpkFile;
begin
  if not TryChosen(Chosen) then
    Exit;
  FOptions.DropFile(Chosen.Path);
  Poll;
end;

procedure TTyPackageFilesFrame.HandleChoice(Sender: TObject);
var
  Chosen: TTyLpkFile;
begin
  if FFilling or not TryChosen(Chosen) then
    Exit;
  Chosen.Registers := RegistersCheck.Checked;
  Chosen.IsUsed := UsedCheck.Checked;
  FOptions.ChangeFile(Chosen);
  Poll;
end;

end.
