unit tyfpcode.ui.debugframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Accordion, tyControls.ExPanel,
  tyControls.GlyphButtons, tyControls.Icons.Lucide, tyControls.Frame,
  tyControls.ToolBar, tyControls.TyLabel, tyControls.ValueListEditor,
  tyControls.Grid, tyControls.MRUComboBox, tyControls.Alert,
  tyControls.CheckListBox, tyControls.Menu, tyControls.Types, Graphics,
  Menus, LCLType,
  tyfpcode.debug.payload;

type
  TTyWatchRow = record
    Expression: string;
    Value: string;
    TypeName: string;
  end;

  TTyWatchRows = array of TTyWatchRow;

  TTyBreakpointCheckEvent = procedure(AIndex: Integer;
    AChecked: Boolean) of object;
  TTyWatchTextEvent = procedure(AIndex: Integer;
    const AText: string) of object;

  TTyRunDebugFrame = class(TTyFrame)
    DebugToolBar: TTyToolBar;
    StartButton: TTySpeedButton;
    PauseButton: TTySpeedButton;
    StepOverButton: TTySpeedButton;
    StepIntoButton: TTySpeedButton;
    StepOutButton: TTySpeedButton;
    DebugStopButton: TTySpeedButton;
    StateLabel: TTyLabel;
    StopAlert: TTyAlert;
    DebugSections: TTyAccordion;
    VariablesSection: TTyExPanel;
    VariablesEditor: TTyValueListEditor;
    WatchesSection: TTyExPanel;
    WatchesEditor: TTyValueListEditor;
    StackSection: TTyExPanel;
    StackGrid: TTyDrawGrid;
    BreakpointsSection: TTyExPanel;
    BreakpointsList: TTyCheckListBox;
    BreakpointsMenu: TTyPopupMenu;
    GoToItem: TMenuItem;
    PropertiesItem: TMenuItem;
    BreakpointLine: TMenuItem;
    RemoveItem: TMenuItem;
    RemoveAllItem: TMenuItem;
    GutterMenu: TTyPopupMenu;
    GutterToggleItem: TMenuItem;
    GutterEnableItem: TMenuItem;
    GutterPropertiesItem: TMenuItem;
    GutterLine: TMenuItem;
    GutterCursorItem: TMenuItem;
    EvaluateSection: TTyExPanel;
    ExpressionCombo: TTyMRUComboBox;
    ValueLabel: TTyLabel;
  private
    FChecks: array of Boolean;
    FFrames: TTyDebugFrames;
    FOnBreakpointCheck: TTyBreakpointCheckEvent;
    FOnWatchExpression: TTyWatchTextEvent;
    FOnWatchValue: TTyWatchTextEvent;
    FSelectedFrame: Integer;
    FStopped: Boolean;
    FVariables: TTyDebugVariables;
    FVariablesDue: Boolean;
    FWatches: TTyWatchRows;
    FWatchesDue: Boolean;
    procedure HandleBreakpointCheck(Sender: TObject);
    procedure HandleStackStyle(Sender: TObject; ACol, ARow: Integer;
      var ABackground: TTyFill; var ATextColor: TTyColor;
      var AFontName: string; var AFontSize, AFontWeight: Integer;
      var AHAlign: TAlignment; var AVAlign: TTextLayout);
    function WatchIndexOf(ARow: TTyValueRow): Integer;
    procedure HandleWatchChanging(Sender: TObject; ARow: TTyValueRow;
      var AText: string; var AAllow: Boolean);
    procedure HandleWatchRenamed(Sender: TObject; ARow: TTyValueRow);
    procedure RenderVariables;
    procedure RenderWatches;
    procedure HandleWatchKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleStackCellText(Sender: TObject; ACol, ARow: Integer;
      var AText: string);
  public
    constructor Create(AOwner: TComponent); override;
    procedure ShowState(const AText: string; AActive, ARunning,
      AStopped: Boolean);
    procedure ShowVariables(const AVariables: TTyDebugVariables);
    procedure ShowFrames(const AFrames: TTyDebugFrames; ASelected: Integer);
    procedure ShowEvaluation(const AText: string);
    procedure ShowBreakpoints(const ATexts: TStringArray;
      const AChecked: array of Boolean);
    procedure ShowStop(const ATitle, AText: string; ACanIgnore: Boolean);
    procedure ShowWatches(const ARows: TTyWatchRows; AStopped: Boolean);
    procedure EditNewWatch;
    procedure Poll;
    property OnBreakpointCheck: TTyBreakpointCheckEvent
      read FOnBreakpointCheck write FOnBreakpointCheck;
    property OnWatchExpression: TTyWatchTextEvent read FOnWatchExpression
      write FOnWatchExpression;
    property OnWatchValue: TTyWatchTextEvent read FOnWatchValue
      write FOnWatchValue;
    function StackCellText(ACol, ARow: Integer): string;
  end;

resourcestring
  DebugStackFunctionColumn = 'Routine';
  DebugStackFileColumn = 'File';
  DebugStackLineColumn = 'Line';
  DebugWatchValueFormat = '%s  (%s)';
  DebugIgnoreException = 'Ignore';
  DebugIgnoreExceptionHint = 'Go on, and never stop at %s again. The ' +
    'settings of the debugger list these classes.';

implementation

uses
  tyControls.Columns;

const
  SelectedFrameWeight = 700;

{$R *.lfm}

function OneLine(const AText: string): string;
begin
  Result := StringReplace(StringReplace(AText, #13#10, ' ', [rfReplaceAll]),
    #10, ' ', [rfReplaceAll]);
end;

procedure FillWith(AHeader: TTyGridHeader; AColumn: Integer);
begin
  AHeader.AutoSizeIndex := AColumn;
  AHeader.Options := AHeader.Options + [hoAutoResize];
end;

constructor TTyRunDebugFrame.Create(AOwner: TComponent);
var
  Column: TTyColumn;
begin
  inherited Create(AOwner);
  StartButton.IconFont := TyLucideFont;
  PauseButton.IconFont := TyLucideFont;
  StepOverButton.IconFont := TyLucideFont;
  StepIntoButton.IconFont := TyLucideFont;
  StepOutButton.IconFont := TyLucideFont;
  DebugStopButton.IconFont := TyLucideFont;
  StackGrid.OnGetCellText := @HandleStackCellText;
  StackGrid.OnGetCellStyle := @HandleStackStyle;
  Column := StackGrid.Header.Columns.Add as TTyColumn;
  Column.Text := DebugStackFunctionColumn;
  Column.Width := 150;
  Column := StackGrid.Header.Columns.Add as TTyColumn;
  Column.Text := DebugStackFileColumn;
  Column.Width := 90;
  Column := StackGrid.Header.Columns.Add as TTyColumn;
  Column.Text := DebugStackLineColumn;
  Column.Width := 40;
  FillWith(StackGrid.Header, 0);
  WatchesEditor.OnKeyChanged := @HandleWatchRenamed;
  WatchesEditor.OnValueChanging := @HandleWatchChanging;
  WatchesEditor.OnKeyDown := @HandleWatchKeyDown;
  BreakpointsList.OnClickCheck := @HandleBreakpointCheck;
  ShowWatches(nil, False);
  ShowStop('', '', False);
  ShowState('', False, False, False);
end;

procedure TTyRunDebugFrame.ShowStop(const ATitle, AText: string;
  ACanIgnore: Boolean);
var
  Ignore: TTyAlertAction;
begin
  StopAlert.Actions.Clear;
  if ACanIgnore then
  begin
    Ignore := StopAlert.Actions.Add;
    Ignore.Caption := DebugIgnoreException;
    Ignore.Hint := Format(DebugIgnoreExceptionHint, [ATitle]);
  end;
  StopAlert.Message := ATitle;
  StopAlert.Description := OneLine(AText);
  StopAlert.Hint := AText;
  StopAlert.Visible := ATitle <> '';
end;

procedure TTyRunDebugFrame.ShowBreakpoints(const ATexts: TStringArray;
  const AChecked: array of Boolean);
var
  Chosen, Index: Integer;
begin
  Chosen := BreakpointsList.ItemIndex;
  BreakpointsList.Items.BeginUpdate;
  try
    BreakpointsList.Items.Clear;
    SetLength(FChecks, Length(ATexts));
    for Index := 0 to High(ATexts) do
    begin
      BreakpointsList.Items.Add(ATexts[Index]);
      FChecks[Index] := AChecked[Index];
      BreakpointsList.Checked[Index] := AChecked[Index];
    end;
  finally
    BreakpointsList.Items.EndUpdate;
  end;
  if Chosen > High(ATexts) then
    Chosen := High(ATexts);
  BreakpointsList.ItemIndex := Chosen;
end;

procedure TTyRunDebugFrame.HandleBreakpointCheck(Sender: TObject);
var
  Index: Integer;
begin
  for Index := 0 to High(FChecks) do
    if (Index < BreakpointsList.Items.Count) and
      (BreakpointsList.Checked[Index] <> FChecks[Index]) then
    begin
      FChecks[Index] := BreakpointsList.Checked[Index];
      if Assigned(FOnBreakpointCheck) then
        FOnBreakpointCheck(Index, FChecks[Index]);
      Exit;
    end;
end;

procedure TTyRunDebugFrame.ShowWatches(const ARows: TTyWatchRows;
  AStopped: Boolean);
begin
  FStopped := AStopped;
  FWatches := Copy(ARows);
  FWatchesDue := True;
  Poll;
end;

procedure TTyRunDebugFrame.Poll;
begin
  if FVariablesDue and (VariablesEditor.EditingRow < 0) then
    RenderVariables;
  if FWatchesDue and (WatchesEditor.EditingRow < 0) then
    RenderWatches;
end;

procedure TTyRunDebugFrame.RenderWatches;
var
  Chosen, Index: Integer;
  Row: TTyValueRow;
begin
  FWatchesDue := False;
  Chosen := WatchesEditor.ItemIndex;
  WatchesEditor.BeginUpdate;
  try
    WatchesEditor.Clear;
    for Index := 0 to High(FWatches) do
    begin
      Row := WatchesEditor.AddRow(FWatches[Index].Expression,
        FWatches[Index].Value);
      Row.DisplayValue := OneLine(Row.Value);
      if FWatches[Index].TypeName <> '' then
        Row.DisplayValue := Format(DebugWatchValueFormat,
          [Row.DisplayValue, FWatches[Index].TypeName]);
      if not FStopped then
        Row.EditorKind := vekReadOnly;
    end;
    WatchesEditor.AddRow('', '').EditorKind := vekReadOnly;
  finally
    WatchesEditor.EndUpdate;
  end;
  if (Chosen >= 0) and (Chosen < WatchesEditor.RowCount) then
    WatchesEditor.ItemIndex := Chosen;
end;

function TTyRunDebugFrame.WatchIndexOf(ARow: TTyValueRow): Integer;
begin
  for Result := 0 to WatchesEditor.RowCount - 1 do
    if WatchesEditor.Row(Result) = ARow then
      Exit;
  Result := -1;
end;

procedure TTyRunDebugFrame.HandleWatchRenamed(Sender: TObject;
  ARow: TTyValueRow);
begin
  FWatchesDue := True;
  if Assigned(FOnWatchExpression) and (WatchIndexOf(ARow) >= 0) then
    FOnWatchExpression(WatchIndexOf(ARow), ARow.Key);
end;

procedure TTyRunDebugFrame.HandleWatchChanging(Sender: TObject;
  ARow: TTyValueRow; var AText: string; var AAllow: Boolean);
begin
  AAllow := False;
  if Assigned(FOnWatchValue) and (AText <> ARow.Value) then
    FOnWatchValue(WatchIndexOf(ARow), AText);
end;

procedure TTyRunDebugFrame.HandleWatchKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key <> VK_DELETE) or (Shift <> []) or
    (WatchesEditor.EditingRow >= 0) or (WatchesEditor.ItemIndex < 0) or
    (WatchesEditor.ItemIndex > High(FWatches)) or
    not Assigned(FOnWatchExpression) then
    Exit;
  Key := 0;
  FOnWatchExpression(WatchesEditor.ItemIndex, '');
end;

procedure TTyRunDebugFrame.EditNewWatch;
begin
  WatchesSection.Collapsed := False;
  if WatchesEditor.CanSetFocus then
    WatchesEditor.SetFocus;
  WatchesEditor.ItemIndex := WatchesEditor.RowCount - 1;
  WatchesEditor.BeginKeyEdit(WatchesEditor.RowCount - 1);
end;

procedure TTyRunDebugFrame.ShowState(const AText: string; AActive, ARunning,
  AStopped: Boolean);
begin
  StateLabel.Caption := AText;
  StartButton.Enabled := not AActive or AStopped;
  PauseButton.Enabled := ARunning;
  StepOverButton.Enabled := AStopped;
  StepIntoButton.Enabled := AStopped;
  StepOutButton.Enabled := AStopped;
  DebugStopButton.Enabled := AActive;
  ExpressionCombo.Enabled := AStopped;
  VariablesEditor.ReadOnly := not AStopped;
end;

procedure TTyRunDebugFrame.ShowVariables(const AVariables: TTyDebugVariables);
begin
  FVariables := Copy(AVariables);
  FVariablesDue := True;
  Poll;
end;

procedure TTyRunDebugFrame.RenderVariables;
var
  Index: Integer;
begin
  FVariablesDue := False;
  VariablesEditor.BeginUpdate;
  try
    VariablesEditor.Clear;
    for Index := 0 to High(FVariables) do
      VariablesEditor.AddRow(FVariables[Index].Name,
        OneLine(FVariables[Index].Value));
  finally
    VariablesEditor.EndUpdate;
  end;
end;

procedure TTyRunDebugFrame.HandleStackCellText(Sender: TObject; ACol,
  ARow: Integer; var AText: string);
begin
  AText := StackCellText(ACol, ARow);
end;

procedure TTyRunDebugFrame.HandleStackStyle(Sender: TObject; ACol,
  ARow: Integer; var ABackground: TTyFill; var ATextColor: TTyColor;
  var AFontName: string; var AFontSize, AFontWeight: Integer;
  var AHAlign: TAlignment; var AVAlign: TTextLayout);
begin
  if ARow = FSelectedFrame then
    AFontWeight := SelectedFrameWeight;
end;

function TTyRunDebugFrame.StackCellText(ACol, ARow: Integer): string;
begin
  Result := '';
  if (ARow < 0) or (ARow > High(FFrames)) then
    Exit;
  case ACol of
    0: Result := FFrames[ARow].FunctionName;
    1: Result := ExtractFileName(FFrames[ARow].FileName);
    2:
      if FFrames[ARow].Line > 0 then
        Result := IntToStr(FFrames[ARow].Line);
  end;
end;

procedure TTyRunDebugFrame.ShowFrames(const AFrames: TTyDebugFrames;
  ASelected: Integer);
begin
  FFrames := Copy(AFrames);
  StackGrid.RowCount := Length(FFrames);
  FSelectedFrame := ASelected;
  StackGrid.Invalidate;
end;

procedure TTyRunDebugFrame.ShowEvaluation(const AText: string);
begin
  ValueLabel.Caption := AText;
end;

end.
