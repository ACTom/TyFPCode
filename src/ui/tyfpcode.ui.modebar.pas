unit tyfpcode.ui.modebar;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Frame, tyControls.TyLabel,
  tyControls.ComboBox, tyControls.Edit, tyControls.GlyphButtons,
  tyfpcode.lazarus.lpioptions;

type
  TTyModeBarFrame = class(TTyFrame)
    ModeLabel: TTyLabel;
    ModeCombo: TTyComboBox;
    NameEdit: TTyEdit;
    AcceptButton: TTySpeedButton;
    CancelButton: TTySpeedButton;
    AddButton: TTySpeedButton;
    RenameButton: TTySpeedButton;
    RemoveButton: TTySpeedButton;
    ReasonLabel: TTyLabel;
  private
    FFilling: Boolean;
    FOptions: TTyLpiOptions;
    FRenaming: Boolean;
    FRevision: Integer;
    procedure AskName(ARenaming: Boolean);
    procedure EndName;
    procedure HandleAcceptClick(Sender: TObject);
    procedure HandleAddClick(Sender: TObject);
    procedure HandleCancelClick(Sender: TObject);
    procedure HandleModeChange(Sender: TObject);
    procedure HandleNameKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleRemoveClick(Sender: TObject);
    procedure HandleRenameClick(Sender: TObject);
    procedure ShowModes;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(AOptions: TTyLpiOptions);
    procedure Poll;
    procedure Unbind;
  end;

resourcestring
  ModeBarAll = 'All build modes';

implementation

{$R *.lfm}

uses
  LCLType, tyControls.Icons.Lucide;

constructor TTyModeBarFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  AcceptButton.IconFont := TyLucideFont;
  CancelButton.IconFont := TyLucideFont;
  AddButton.IconFont := TyLucideFont;
  RenameButton.IconFont := TyLucideFont;
  RemoveButton.IconFont := TyLucideFont;
  ModeCombo.OnChange := @HandleModeChange;
  NameEdit.OnKeyDown := @HandleNameKey;
  AcceptButton.OnClick := @HandleAcceptClick;
  CancelButton.OnClick := @HandleCancelClick;
  AddButton.OnClick := @HandleAddClick;
  RenameButton.OnClick := @HandleRenameClick;
  RemoveButton.OnClick := @HandleRemoveClick;
end;

procedure TTyModeBarFrame.Bind(AOptions: TTyLpiOptions);
begin
  FOptions := AOptions;
  EndName;
  ReasonLabel.Caption := '';
  ShowModes;
end;

procedure TTyModeBarFrame.Unbind;
begin
  FOptions := nil;
end;

procedure TTyModeBarFrame.Poll;
begin
  if Assigned(FOptions) and (FRevision <> FOptions.Revision) then
    ShowModes;
end;

procedure TTyModeBarFrame.ShowModes;
var
  Index: Integer;
  Entry: string;
begin
  FRevision := FOptions.Revision;
  FFilling := True;
  ModeCombo.Items.BeginUpdate;
  try
    ModeCombo.Items.Clear;
    if Length(FOptions.Modes) > 1 then
      ModeCombo.Items.Add(ModeBarAll);
    for Entry in FOptions.Modes do
      ModeCombo.Items.Add(Entry);
  finally
    ModeCombo.Items.EndUpdate;
  end;
  Index := ModeCombo.Items.IndexOf(FOptions.Mode);
  if Index < 0 then
    Index := 0;
  ModeCombo.ItemIndex := Index;
  FFilling := False;
  RenameButton.Enabled := (FOptions.Mode <> '') or
    ((Length(FOptions.Modes) = 1) and FOptions.ListsModes);
  RemoveButton.Enabled := (FOptions.Mode <> '') and
    (Length(FOptions.Modes) > 1);
end;

procedure TTyModeBarFrame.HandleModeChange(Sender: TObject);
begin
  if FFilling then
    Exit;
  ReasonLabel.Caption := '';
  if (ModeCombo.ItemIndex = 0) and (Length(FOptions.Modes) > 1) then
    FOptions.Mode := ''
  else
    FOptions.Mode := ModeCombo.Items[ModeCombo.ItemIndex];
  ShowModes;
end;

procedure TTyModeBarFrame.AskName(ARenaming: Boolean);
begin
  FRenaming := ARenaming;
  ReasonLabel.Caption := '';
  NameEdit.Text := '';
  if ARenaming then
    NameEdit.Text := ModeCombo.Text;
  AddButton.Visible := False;
  RenameButton.Visible := False;
  RemoveButton.Visible := False;
  NameEdit.Visible := True;
  AcceptButton.Visible := True;
  CancelButton.Visible := True;
  if NameEdit.CanSetFocus then
    NameEdit.SetFocus;
end;

procedure TTyModeBarFrame.EndName;
begin
  NameEdit.Visible := False;
  AcceptButton.Visible := False;
  CancelButton.Visible := False;
  AddButton.Visible := True;
  RenameButton.Visible := True;
  RemoveButton.Visible := True;
end;

procedure TTyModeBarFrame.HandleAddClick(Sender: TObject);
begin
  AskName(False);
end;

procedure TTyModeBarFrame.HandleRenameClick(Sender: TObject);
begin
  AskName(True);
end;

procedure TTyModeBarFrame.HandleCancelClick(Sender: TObject);
begin
  ReasonLabel.Caption := '';
  EndName;
end;

procedure TTyModeBarFrame.HandleAcceptClick(Sender: TObject);
var
  Reason, Shown: string;
  Taken: Boolean;
begin
  Shown := FOptions.Mode;
  if Shown = '' then
    Shown := FOptions.Modes[0];
  if FRenaming then
    Taken := FOptions.RenameMode(Shown, NameEdit.Text, Reason)
  else
    Taken := FOptions.AddMode(NameEdit.Text, Shown, Reason);
  ReasonLabel.Caption := Reason;
  if not Taken then
    Exit;
  EndName;
  ShowModes;
end;

procedure TTyModeBarFrame.HandleNameKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Shift <> [] then
    Exit;
  if Key = VK_RETURN then
    HandleAcceptClick(Sender)
  else if Key = VK_ESCAPE then
    HandleCancelClick(Sender)
  else
    Exit;
  Key := 0;
end;

procedure TTyModeBarFrame.HandleRemoveClick(Sender: TObject);
var
  Reason: string;
begin
  FOptions.RemoveMode(FOptions.Mode, Reason);
  ReasonLabel.Caption := Reason;
  ShowModes;
end;

end.
