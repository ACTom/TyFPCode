unit tyfpcode.ui.breakpointframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.CheckBox,
  tyControls.LabeledEdit, tyControls.SpinEdit, tyControls.TyLabel,
  tyControls.Button, tyControls.Panel, tyfpcode.debug.breakpointdetail;

type
  TTyBreakpointFrame = class(TTyFrame)
    EnabledCheck: TTyCheckBox;
    ConditionEdit: TTyLabeledEdit;
    PassLabel: TTyLabel;
    PassEdit: TTySpinEdit;
    PassHint: TTyLabel;
    ButtonRow: TTyPanel;
    OkButton: TTyButton;
    CancelButton: TTyButton;
  public
    procedure ShowDetail(const ADetail: TTyBreakpointDetail);
    function Detail: TTyBreakpointDetail;
  end;

implementation

{$R *.lfm}

procedure TTyBreakpointFrame.ShowDetail(const ADetail: TTyBreakpointDetail);
begin
  EnabledCheck.Checked := ADetail.Enabled;
  ConditionEdit.Text := ADetail.Condition;
  PassEdit.Value := ADetail.PassCount;
end;

function TTyBreakpointFrame.Detail: TTyBreakpointDetail;
begin
  Result.Enabled := EnabledCheck.Checked;
  Result.Condition := Trim(ConditionEdit.Text);
  Result.PassCount := PassEdit.Value;
end;

end.
