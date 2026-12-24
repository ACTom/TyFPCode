unit tyfpcode.ui.framedialog;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, tyControls.Button, tyControls.Dialogs;

type
  TTyDialogAnswer = function: Boolean of object;

  TTyFrameDialog = class(TTyDialog)
  private
    FAccepted: Boolean;
    FCancelControl: TTyButton;
    FFrame: TControl;
    FOkControl: TTyButton;
    FOnAccept: TTyDialogAnswer;
    FOnCancelled: TNotifyEvent;
    FWantedHeight: Integer;
    FWantedWidth: Integer;
    procedure HandleCancelClick(Sender: TObject);
    procedure HandleOkClick(Sender: TObject);
    procedure Fit;
  protected
    procedure DoClose(var CloseAction: TCloseAction); override;
  public
    constructor CreateFor(AOwner: TComponent; AFrame: TControl;
      AWidth, AHeight: Integer);
    procedure AnswerWith(AOk, ACancel: TTyButton);
    procedure Finish;
    procedure Open(const ATitle: string);
    property Accepted: Boolean read FAccepted;
    property Frame: TControl read FFrame;
    property OnAccept: TTyDialogAnswer read FOnAccept write FOnAccept;
    property OnCancelled: TNotifyEvent read FOnCancelled
      write FOnCancelled;
  end;

  TTyShowFrameDialog = procedure(ADialog: TTyFrameDialog);

procedure ShowAndWait(ADialog: TTyFrameDialog);
procedure ShowWithoutWaiting(ADialog: TTyFrameDialog);

var
  ShowFrameDialog: TTyShowFrameDialog = @ShowAndWait;

implementation

uses
  Math;

const
  EdgeForSizing = 5;

procedure ShowAndWait(ADialog: TTyFrameDialog);
begin
  ADialog.ShowModal;
end;

procedure ShowWithoutWaiting(ADialog: TTyFrameDialog);
begin
  ADialog.Show;
end;

constructor TTyFrameDialog.CreateFor(AOwner: TComponent; AFrame: TControl;
  AWidth, AHeight: Integer);
begin
  CreateNew(AOwner);
  Name := AFrame.Name + 'Dialog';
  Caption := '';
  Resizable := True;
  ButtonBar.Visible := False;
  FWantedWidth := AWidth;
  FWantedHeight := AHeight;
  FFrame := AFrame;
  AFrame.Align := alClient;
  AFrame.BorderSpacing.Left := EdgeForSizing;
  AFrame.BorderSpacing.Right := EdgeForSizing;
  AFrame.BorderSpacing.Bottom := EdgeForSizing;
  AFrame.Parent := Self;
  AFrame.Visible := True;
end;

procedure TTyFrameDialog.AnswerWith(AOk, ACancel: TTyButton);
begin
  FOkControl := AOk;
  FCancelControl := ACancel;
  if Assigned(AOk) then
  begin
    AOk.Default := True;
    AOk.OnClick := @HandleOkClick;
  end;
  ACancel.OnClick := @HandleCancelClick;
end;

procedure TTyFrameDialog.HandleOkClick(Sender: TObject);
begin
  if not Assigned(FOnAccept) or FOnAccept() then
    Finish;
end;

procedure TTyFrameDialog.HandleCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TTyFrameDialog.Finish;
begin
  if not Visible then
    Exit;
  FAccepted := True;
  Close;
  if fsModal in FormState then
    ModalResult := mrOk;
end;

procedure TTyFrameDialog.Fit;
var
  Room: TRect;
begin
  Room := Screen.WorkAreaRect;
  SetBounds(Left, Top, Min(Px(FWantedWidth), Room.Right - Room.Left),
    Min(Px(FWantedHeight), Room.Bottom - Room.Top));
end;

procedure TTyFrameDialog.Open(const ATitle: string);
begin
  Caption := ATitle;
  if Visible then
  begin
    BringToFront;
    Exit;
  end;
  FAccepted := False;
  ModalResult := mrNone;
  Fit;
  ShowFrameDialog(Self);
end;

procedure TTyFrameDialog.DoClose(var CloseAction: TCloseAction);
begin
  inherited DoClose(CloseAction);
  if not FAccepted and Assigned(FOnCancelled) then
    FOnCancelled(Self);
end;

end.
