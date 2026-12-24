unit tyfpcode.ui.optionrow;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.GlyphButtons, tyControls.TyLabel, tyfpcode.core.options;

type
  TTyOptionCommitEvent = procedure(const AId, AValue: string) of object;
  TTyOptionEvent = procedure(const AId: string) of object;

  TTyOptionShape = (osSwitch, osField, osWide);

  TTyOptionRowFrame = class(TTyFrame)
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
    FStale: Boolean;
    function EditorText: string;
    procedure Fill(const AValue: string);
    procedure HandleAccept(Sender: TObject; var AValue: string);
    procedure HandleChange(Sender: TObject);
    procedure HandleExit(Sender: TObject);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleResetClick(Sender: TObject);
    procedure MakeEditor;
    procedure PutText(ALabel: TTyLabel; ALeft, AWidth: Integer;
      var ATop: Integer);
    procedure SetTitle(const ATitle: string);
    function LeastEditor: Integer;
    function WantedEditor: Integer;
    function WidthOf(ALabel: TTyLabel): Integer;
  public
    constructor CreateFor(AOwner: TComponent; AKind: TTyOptionKind);
    procedure Arrange(AWidth, ALabelWidth: Integer);
    procedure Commit;
    function LabelWidth: Integer;
    function LeastWidth(ALabelWidth: Integer): Integer;
    function IsPlainNumber: Boolean;
    function Shape: TTyOptionShape;
    function WantedWidth(ALabelWidth: Integer): Integer;
    procedure ShowOption(const AOption: TTyOption);
    procedure ShowReason(const AReason: string);
    procedure ShowValue(const AValue: string; AIsDefault: Boolean;
      const ARemark: string);
    property Editor: TWinControl read FEditor;
    property Kind: TTyOptionKind read FKind;
    property Option: TTyOption read FOption;
    property OnCommit: TTyOptionCommitEvent read FOnCommit write FOnCommit;
    property OnReset: TTyOptionEvent read FOnReset write FOnReset;
    property Stale: Boolean read FStale;
  end;

implementation

{$R *.lfm}

uses
  Math, SysUtils, LCLType, tyControls.Icons.Lucide, tyControls.Edit,
  tyControls.NumericEdit, tyControls.ToggleSwitch, tyControls.ComboBox,
  tyControls.FontComboBox, tyControls.DirectoryEdit,
  tyControls.FileNameEdit, tyfpcode.ui.optionlist;

const
  LineHeight = 28;
  SwitchHeight = 22;
  SwitchIndent = 46;
  NumberWidth = 64;
  ChoiceWidth = 190;
  LeastChoiceWidth = 130;
  TextWidth = 520;
  LeastEditorWidth = 220;
  ListHeight = 160;
  PartGap = 8;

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
begin
  case FKind of
    okSwitch:
      begin
        FEditor := TTyToggleSwitch.Create(Self);
        TTyToggleSwitch(FEditor).Caption := '';
        TTyToggleSwitch(FEditor).OnChange := @HandleChange;
        TitleLabel.Visible := False;
      end;
    okNumber:
      begin
        FEditor := TTyNumericEdit.Create(Self);
        TTyNumericEdit(FEditor).Decimals := 0;
        TTyNumericEdit(FEditor).UseThousands := False;
        TTyNumericEdit(FEditor).SmallStep := 1;
        TTyNumericEdit(FEditor).OnExit := @HandleExit;
        TTyNumericEdit(FEditor).OnKeyDown := @HandleKeyDown;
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
  FEditor.Align := alClient;
  if FKind = okSwitch then
  begin
    FEditor.BorderSpacing.Top := Scale96ToForm((LineHeight - SwitchHeight)
      div 2);
    FEditor.BorderSpacing.Bottom := FEditor.BorderSpacing.Top;
  end;
  FEditor.Parent := EditorHost;
end;

function TTyOptionRowFrame.Shape: TTyOptionShape;
begin
  case FKind of
    okSwitch:
      Result := osSwitch;
    okNumber, okChoice, okFont:
      Result := osField;
  else
    Result := osWide;
  end;
end;

function TTyOptionRowFrame.WidthOf(ALabel: TTyLabel): Integer;
var
  High_: Integer;
begin
  ALabel.MeasureCaption(ALabel.Font.PixelsPerInch, 0, Result, High_);
end;

function TTyOptionRowFrame.LabelWidth: Integer;
begin
  Result := WidthOf(TitleLabel);
end;

function TTyOptionRowFrame.WantedEditor: Integer;
begin
  case FKind of
    okNumber:
      Result := NumberWidth;
    okChoice, okFont:
      Result := ChoiceWidth;
  else
    Result := TextWidth;
  end;
  Result := Scale96ToForm(Result);
end;

function TTyOptionRowFrame.LeastEditor: Integer;
begin
  case FKind of
    okNumber:
      Result := NumberWidth;
    okChoice, okFont:
      Result := LeastChoiceWidth;
  else
    Result := LeastEditorWidth;
  end;
  Result := Scale96ToForm(Result);
end;

function TTyOptionRowFrame.WantedWidth(ALabelWidth: Integer): Integer;
begin
  if Shape = osSwitch then
    Result := Scale96ToForm(SwitchIndent) + LabelWidth
  else
    Result := ALabelWidth + Scale96ToForm(PartGap) + WantedEditor;
  Inc(Result, Scale96ToForm(PartGap) div 2 + ResetButton.Width);
end;

function TTyOptionRowFrame.LeastWidth(ALabelWidth: Integer): Integer;
begin
  Result := WantedWidth(ALabelWidth);
  if Shape <> osSwitch then
    Dec(Result, WantedEditor - LeastEditor);
end;

function TTyOptionRowFrame.IsPlainNumber: Boolean;
begin
  Result := (FKind = okNumber) and not DetailLabel.Visible;
end;

procedure TTyOptionRowFrame.PutText(ALabel: TTyLabel; ALeft,
  AWidth: Integer; var ATop: Integer);
var
  Tall, Wide: Integer;
begin
  if not ALabel.Visible then
    Exit;
  ALabel.MeasureCaption(ALabel.Font.PixelsPerInch, AWidth, Wide, Tall);
  ALabel.SetBounds(ALeft, ATop, AWidth, Tall);
  ATop := ALabel.Top + ALabel.Height;
end;

procedure TTyOptionRowFrame.Arrange(AWidth, ALabelWidth: Integer);
var
  Bottom, Gap, Indent, Line, Place, Room: Integer;
begin
  FStale := False;
  Gap := Scale96ToForm(PartGap);
  Line := Scale96ToForm(LineHeight);
  Bottom := 0;
  Room := AWidth - Gap div 2 - ResetButton.Width;
  if Shape = osSwitch then
  begin
    Place := 0;
    Indent := Scale96ToForm(SwitchIndent);
    EditorHost.SetBounds(0, 0, Min(Room, Indent + LabelWidth + 2), Line);
  end
  else
  begin
    Place := ALabelWidth + Gap;
    if Room - Place < LeastEditor then
    begin
      TitleLabel.SetBounds(0, 0, AWidth, Line);
      Bottom := Line;
      Place := 0;
    end
    else
      TitleLabel.SetBounds(0, 0, Min(ALabelWidth, AWidth), Line);
    if FKind in [okList, okFolderList, okPathList] then
      Line := Scale96ToForm(ListHeight);
    EditorHost.SetBounds(Place, Bottom, Max(1, Min(WantedEditor,
      Room - Place)), Line);
    Indent := 0;
    if Shape = osWide then
      Indent := Place;
  end;
  ResetButton.SetBounds(EditorHost.Left + EditorHost.Width + Gap div 2,
    Bottom + (Scale96ToForm(LineHeight) - ResetButton.Height) div 2,
    ResetButton.Width, ResetButton.Height);
  Inc(Bottom, Line);
  PutText(DetailLabel, Indent, AWidth - Indent, Bottom);
  PutText(ReasonLabel, Indent, AWidth - Indent, Bottom);
  SetBounds(Left, Top, AWidth, Bottom);
end;

procedure TTyOptionRowFrame.SetTitle(const ATitle: string);
begin
  if TitleLabel.Caption = ATitle then
    Exit;
  TitleLabel.Caption := ATitle;
  if FKind = okSwitch then
    TTyToggleSwitch(FEditor).Caption := ATitle;
  FStale := True;
end;

procedure TTyOptionRowFrame.ShowOption(const AOption: TTyOption);
var
  Title: string;
begin
  FOption := AOption;
  FFilling := True;
  try
    if Copy(FOption.Detail, 1, 1) = '(' then
    begin
      FOption.Title := FOption.Title + ' ' + FOption.Detail;
      FOption.Detail := '';
    end;
    SetTitle(FOption.Title);
    FStale := True;
    DetailLabel.Caption := FOption.Detail;
    DetailLabel.Visible := FOption.Detail <> '';
    ShowReason('');
    case FKind of
      okNumber:
        TTyNumericEdit(FEditor).EmptyAllowed := True;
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
    SetTitle(FOption.Title)
  else
    SetTitle(FOption.Title + '  ' + ARemark);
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
  if ReasonLabel.Caption <> AReason then
    FStale := True;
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
