unit tyfpcode.ui.optionrow;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.GlyphButtons, tyControls.TyLabel, tyfpcode.core.options;

type
  TTyOptionCommitEvent = procedure(const AId, AValue: string) of object;
  TTyOptionEvent = procedure(const AId: string) of object;

  TTyOptionRowFrame = class(TTyFrame)
    HeadPanel: TTyPanel;
    TitleLabel: TTyLabel;
    ResetButton: TTySpeedButton;
    DetailLabel: TTyLabel;
    EditorHost: TTyPanel;
    ReasonLabel: TTyLabel;
  private
    FEditor: TWinControl;
    FFilling: Boolean;
    FKind: TTyOptionKind;
    FOnCommit: TTyOptionCommitEvent;
    FOnReset: TTyOptionEvent;
    FOption: TTyOption;
    FShown: string;
    function EditorText: string;
    procedure Fill(const AValue: string);
    procedure HandleAccept(Sender: TObject; var AValue: string);
    procedure HandleChange(Sender: TObject);
    procedure HandleExit(Sender: TObject);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleResetClick(Sender: TObject);
    procedure MakeEditor;
  public
    constructor CreateFor(AOwner: TComponent; AKind: TTyOptionKind);
    procedure Commit;
    procedure ShowOption(const AOption: TTyOption);
    procedure ShowReason(const AReason: string);
    procedure ShowValue(const AValue: string; AIsDefault: Boolean;
      const ARemark: string);
    property Editor: TWinControl read FEditor;
    property Kind: TTyOptionKind read FKind;
    property Option: TTyOption read FOption;
    property OnCommit: TTyOptionCommitEvent read FOnCommit write FOnCommit;
    property OnReset: TTyOptionEvent read FOnReset write FOnReset;
  end;

implementation

{$R *.lfm}

uses
  SysUtils, LCLType, tyControls.Icons.Lucide, tyControls.Edit,
  tyControls.NumericEdit, tyControls.ToggleSwitch, tyControls.ComboBox,
  tyControls.FontComboBox, tyControls.DirectoryEdit,
  tyControls.FileNameEdit, tyfpcode.ui.optionlist;

const
  EditorWidth = 340;
  NumberWidth = 96;
  SwitchWidth = 44;
  EditorHeight = 28;
  ListHeight = 144;

constructor TTyOptionRowFrame.CreateFor(AOwner: TComponent;
  AKind: TTyOptionKind);
begin
  inherited Create(AOwner);
  FKind := AKind;
  ResetButton.IconFont := TyLucideFont;
  ResetButton.OnClick := @HandleResetClick;
  MakeEditor;
end;

procedure TTyOptionRowFrame.MakeEditor;
var
  Wide: Integer;
begin
  Wide := EditorWidth;
  case FKind of
    okSwitch:
      begin
        FEditor := TTyToggleSwitch.Create(Self);
        TTyToggleSwitch(FEditor).Caption := '';
        TTyToggleSwitch(FEditor).OnChange := @HandleChange;
        Wide := SwitchWidth;
      end;
    okNumber:
      begin
        FEditor := TTyNumericEdit.Create(Self);
        TTyNumericEdit(FEditor).Decimals := 0;
        TTyNumericEdit(FEditor).UseThousands := False;
        TTyNumericEdit(FEditor).SmallStep := 1;
        TTyNumericEdit(FEditor).OnExit := @HandleExit;
        TTyNumericEdit(FEditor).OnKeyDown := @HandleKeyDown;
        Wide := NumberWidth;
      end;
    okText:
      begin
        FEditor := TTyEdit.Create(Self);
        TTyEdit(FEditor).OnExit := @HandleExit;
        TTyEdit(FEditor).OnKeyDown := @HandleKeyDown;
      end;
    okChoice:
      begin
        FEditor := TTyComboBox.Create(Self);
        TTyComboBox(FEditor).OnChange := @HandleChange;
      end;
    okFont:
      begin
        FEditor := TTyFontComboBox.Create(Self);
        TTyFontComboBox(FEditor).FixedPitchOnly := True;
        TTyFontComboBox(FEditor).OnChange := @HandleChange;
      end;
    okFolder, okPath:
      begin
        FEditor := TTyDirectoryEdit.Create(Self);
        TTyDirectoryEdit(FEditor).OnExit := @HandleExit;
        TTyDirectoryEdit(FEditor).OnKeyDown := @HandleKeyDown;
        TTyDirectoryEdit(FEditor).OnAcceptDirectory := @HandleAccept;
      end;
    okFile:
      begin
        FEditor := TTyFileNameEdit.Create(Self);
        TTyFileNameEdit(FEditor).OnExit := @HandleExit;
        TTyFileNameEdit(FEditor).OnKeyDown := @HandleKeyDown;
        TTyFileNameEdit(FEditor).OnAcceptFileName := @HandleAccept;
      end;
    okList, okFolderList, okPathList:
      begin
        FEditor := TTyOptionListFrame.Create(Self);
        TTyOptionListFrame(FEditor).UseFolders(FKind <> okList);
        TTyOptionListFrame(FEditor).OnChange := @HandleChange;
      end;
  end;
  FEditor.Name := 'OptionEditor';
  if FKind in [okList, okFolderList, okPathList] then
  begin
    EditorHost.Height := Scale96ToForm(ListHeight);
    FEditor.Align := alClient;
  end
  else
    FEditor.SetBounds(0, 0, Scale96ToForm(Wide),
      Scale96ToForm(EditorHeight));
  FEditor.Parent := EditorHost;
end;

procedure TTyOptionRowFrame.ShowOption(const AOption: TTyOption);
var
  Title: string;
begin
  FOption := AOption;
  FFilling := True;
  try
    TitleLabel.Caption := AOption.Title;
    DetailLabel.Caption := AOption.Detail;
    DetailLabel.Visible := AOption.Detail <> '';
    ShowReason('');
    case FKind of
      okNumber:
        begin
          TTyNumericEdit(FEditor).MinValue := AOption.Least;
          TTyNumericEdit(FEditor).MaxValue := AOption.Most;
        end;
      okChoice:
        begin
          TTyComboBox(FEditor).Items.Clear;
          for Title in AOption.ChoiceTitles do
            TTyComboBox(FEditor).Items.Add(Title);
        end;
      okFile:
        TTyFileNameEdit(FEditor).Filter := AOption.Filter;
    end;
  finally
    FFilling := False;
  end;
end;

procedure TTyOptionRowFrame.Fill(const AValue: string);
var
  Index: Integer;
begin
  case FKind of
    okSwitch:
      begin
        TTyToggleSwitch(FEditor).AnimationsEnabled := False;
        TTyToggleSwitch(FEditor).Checked := AValue = OptionOn;
        TTyToggleSwitch(FEditor).AnimationsEnabled := True;
      end;
    okNumber:
      if AValue = '' then
        TTyNumericEdit(FEditor).Text := ''
      else
        TTyNumericEdit(FEditor).Value := StrToIntDef(AValue, 0);
    okText, okFolder, okFile, okPath:
      TTyCustomEdit(FEditor).Text := AValue;
    okChoice:
      begin
        Index := High(FOption.Choices);
        while (Index >= 0) and (FOption.Choices[Index] <> AValue) do
          Dec(Index);
        TTyComboBox(FEditor).ItemIndex := Index;
      end;
    okFont:
      TTyFontComboBox(FEditor).SelectedFont := AValue;
    okList, okFolderList, okPathList:
      TTyOptionListFrame(FEditor).Value := AValue;
  end;
end;

function TTyOptionRowFrame.EditorText: string;
begin
  Result := '';
  case FKind of
    okSwitch:
      Result := SwitchText(TTyToggleSwitch(FEditor).Checked);
    okNumber, okText, okFolder, okFile, okPath:
      Result := Trim(TTyCustomEdit(FEditor).Text);
    okChoice:
      if TTyComboBox(FEditor).ItemIndex >= 0 then
        Result := FOption.Choices[TTyComboBox(FEditor).ItemIndex];
    okFont:
      Result := TTyFontComboBox(FEditor).SelectedFont;
    okList, okFolderList, okPathList:
      Result := TTyOptionListFrame(FEditor).Value;
  end;
end;

procedure TTyOptionRowFrame.ShowValue(const AValue: string;
  AIsDefault: Boolean; const ARemark: string);
begin
  ResetButton.Visible := not AIsDefault;
  if ARemark = '' then
    TitleLabel.Caption := FOption.Title
  else
    TitleLabel.Caption := FOption.Title + '  ' + ARemark;
  if (EditorText = AValue) and (FShown = AValue) then
    Exit;
  FFilling := True;
  try
    Fill(AValue);
    FShown := AValue;
  finally
    FFilling := False;
  end;
end;

procedure TTyOptionRowFrame.ShowReason(const AReason: string);
begin
  ReasonLabel.Caption := AReason;
  ReasonLabel.Visible := AReason <> '';
end;

procedure TTyOptionRowFrame.Commit;
var
  Wanted: string;
begin
  if FFilling then
    Exit;
  Wanted := EditorText;
  if Wanted = FShown then
  begin
    ShowReason('');
    Exit;
  end;
  if Assigned(FOnCommit) then
    FOnCommit(FOption.Id, Wanted);
end;

procedure TTyOptionRowFrame.HandleChange(Sender: TObject);
begin
  Commit;
end;

procedure TTyOptionRowFrame.HandleExit(Sender: TObject);
begin
  Commit;
end;

procedure TTyOptionRowFrame.HandleAccept(Sender: TObject;
  var AValue: string);
begin
  FFilling := True;
  try
    TTyCustomEdit(FEditor).Text := AValue;
  finally
    FFilling := False;
  end;
  Commit;
end;

procedure TTyOptionRowFrame.HandleKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key <> VK_RETURN) or (Shift <> []) then
    Exit;
  Key := 0;
  Commit;
end;

procedure TTyOptionRowFrame.HandleResetClick(Sender: TObject);
begin
  if Assigned(FOnReset) then
    FOnReset(FOption.Id);
end;

end.
