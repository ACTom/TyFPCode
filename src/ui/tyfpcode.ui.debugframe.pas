unit tyfpcode.ui.debugframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Accordion, tyControls.ExPanel,
  tyControls.GlyphButtons, tyControls.Icons.Lucide, tyControls.Frame,
  tyControls.ToolBar, tyControls.TyLabel, tyControls.ValueListEditor,
  tyControls.Grid, tyControls.MRUComboBox,
  tyfpcode.debug.payload;

type
  TTyRunDebugFrame = class(TTyFrame)
    DebugToolBar: TTyToolBar;
    StartButton: TTySpeedButton;
    PauseButton: TTySpeedButton;
    StepOverButton: TTySpeedButton;
    StepIntoButton: TTySpeedButton;
    StepOutButton: TTySpeedButton;
    DebugStopButton: TTySpeedButton;
    StateLabel: TTyLabel;
    DebugSections: TTyAccordion;
    VariablesSection: TTyExPanel;
    VariablesEditor: TTyValueListEditor;
    StackSection: TTyExPanel;
    StackGrid: TTyDrawGrid;
    EvaluateSection: TTyExPanel;
    ExpressionCombo: TTyMRUComboBox;
    ValueLabel: TTyLabel;
  private
    FFrames: TTyDebugFrames;
    procedure HandleStackCellText(Sender: TObject; ACol, ARow: Integer;
      var AText: string);
  public
    constructor Create(AOwner: TComponent); override;
    procedure ShowState(const AText: string; AActive, ARunning,
      AStopped: Boolean);
    procedure ShowVariables(const AVariables: TTyDebugVariables);
    procedure ShowFrames(const AFrames: TTyDebugFrames; ASelected: Integer);
    procedure ShowEvaluation(const AText: string);
    function StackCellText(ACol, ARow: Integer): string;
  end;

resourcestring
  DebugStackFunctionColumn = 'Routine';
  DebugStackFileColumn = 'File';
  DebugStackLineColumn = 'Line';

implementation

uses
  tyControls.Columns;

{$R *.lfm}

function OneLine(const AText: string): string;
begin
  Result := StringReplace(StringReplace(AText, #13#10, ' ', [rfReplaceAll]),
    #10, ' ', [rfReplaceAll]);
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
  Column := StackGrid.Header.Columns.Add as TTyColumn;
  Column.Text := DebugStackFunctionColumn;
  Column.Width := 150;
  Column := StackGrid.Header.Columns.Add as TTyColumn;
  Column.Text := DebugStackFileColumn;
  Column.Width := 90;
  Column := StackGrid.Header.Columns.Add as TTyColumn;
  Column.Text := DebugStackLineColumn;
  Column.Width := 40;
  ShowState('', False, False, False);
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
end;

procedure TTyRunDebugFrame.ShowVariables(const AVariables: TTyDebugVariables);
var
  Index: Integer;
begin
  VariablesEditor.BeginUpdate;
  try
    VariablesEditor.Clear;
    for Index := 0 to High(AVariables) do
      VariablesEditor.AddRow(AVariables[Index].Name,
        OneLine(AVariables[Index].Value));
  finally
    VariablesEditor.EndUpdate;
  end;
end;

procedure TTyRunDebugFrame.HandleStackCellText(Sender: TObject; ACol,
  ARow: Integer; var AText: string);
begin
  AText := StackCellText(ACol, ARow);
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
  StackGrid.Invalidate;
end;

procedure TTyRunDebugFrame.ShowEvaluation(const AText: string);
begin
  ValueLabel.Caption := AText;
end;

end.
