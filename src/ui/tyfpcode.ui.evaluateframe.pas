unit tyfpcode.ui.evaluateframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.Button, tyControls.MRUComboBox, tyfpcode.debug.valuetree,
  tyfpcode.ui.valuesframe;

type
  TTyEvaluateFrame = class(TTyFrame)
    QuestionRow: TTyPanel;
    ExpressionCombo: TTyMRUComboBox;
    EvaluateButton: TTyButton;
    ResultPanel: TTyPanel;
    ButtonRow: TTyPanel;
    WatchButton: TTyButton;
    CloseButton: TTyButton;
  private
    FOnAddWatch: TTyValueTextEvent;
    FValues: TTyValuesFrame;
    procedure HandleEvaluate(Sender: TObject);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleWatch(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure Evaluate(const AExpression: string);
    property Values: TTyValuesFrame read FValues;
    property OnAddWatch: TTyValueTextEvent read FOnAddWatch
      write FOnAddWatch;
  end;

implementation

uses
  LCLType;

{$R *.lfm}

constructor TTyEvaluateFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FValues := TTyValuesFrame.Create(Self);
  FValues.Name := 'EvaluatedValues';
  FValues.Parent := ResultPanel;
  FValues.Align := alClient;
  EvaluateButton.OnClick := @HandleEvaluate;
  WatchButton.OnClick := @HandleWatch;
  ExpressionCombo.OnKeyDown := @HandleKeyDown;
end;

procedure TTyEvaluateFrame.Evaluate(const AExpression: string);
var
  Model: TTyValueTree;
begin
  ExpressionCombo.Text := AExpression;
  Model := FValues.Model;
  if not Assigned(Model) then
    Exit;
  if Trim(AExpression) = '' then
  begin
    Model.ShowExpressions(nil, False);
    Exit;
  end;
  ExpressionCombo.AddToHistory(Trim(AExpression));
  Model.ShowExpressions([Trim(AExpression)], False);
  Model.Refresh(True);
  Model.Open(Model.Roots[0], True);
end;

procedure TTyEvaluateFrame.HandleEvaluate(Sender: TObject);
begin
  Evaluate(ExpressionCombo.Text);
  if Assigned(FValues.OnAsk) then
    FValues.OnAsk(Self);
end;

procedure TTyEvaluateFrame.HandleWatch(Sender: TObject);
begin
  if Assigned(FOnAddWatch) then
    FOnAddWatch(Trim(ExpressionCombo.Text));
end;

procedure TTyEvaluateFrame.HandleKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key <> VK_RETURN) or (Shift <> []) then
    Exit;
  Key := 0;
  HandleEvaluate(Self);
end;

end.
