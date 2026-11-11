unit tyfpcode.ui.renameframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, tyControls.Edit, tyControls.TyLabel,
  tyControls.Types, tyControls.Base;

type
  TTyRenameFrame = class(TFrame, ITyThemedBackground)
    NameEdit: TTyEdit;
    StatusLabel: TTyLabel;
  private
    FKeysHint: string;
    FOnApplyRequest: TNotifyEvent;
    FOnCancelRequest: TNotifyEvent;
    FOnPreviewRequest: TNotifyEvent;
    procedure HandleNameKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    procedure Prepare(const AName: string);
    procedure ShowFinding;
    procedure ShowReason(const AReason: string);
    property OnApplyRequest: TNotifyEvent read FOnApplyRequest
      write FOnApplyRequest;
    property OnCancelRequest: TNotifyEvent read FOnCancelRequest
      write FOnCancelRequest;
    property OnPreviewRequest: TNotifyEvent read FOnPreviewRequest
      write FOnPreviewRequest;
  end;

implementation

uses
  LCLType;

{$R *.lfm}

resourcestring
  RenameFindingOccurrences = 'Finding occurrences...';
  RenameRefusedWithoutReason = 'The rename was refused.';

constructor TTyRenameFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FKeysHint := StatusLabel.Caption;
  NameEdit.OnKeyDown := @HandleNameKeyDown;
end;

procedure TTyRenameFrame.Prepare(const AName: string);
begin
  NameEdit.Text := AName;
  StatusLabel.Caption := FKeysHint;
end;

procedure TTyRenameFrame.ShowFinding;
begin
  StatusLabel.Caption := RenameFindingOccurrences;
end;

procedure TTyRenameFrame.ShowReason(const AReason: string);
begin
  if AReason = '' then
    StatusLabel.Caption := RenameRefusedWithoutReason
  else
    StatusLabel.Caption := AReason;
end;

procedure TTyRenameFrame.HandleNameKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  Request: TNotifyEvent;
begin
  Request := nil;
  if (Key = VK_RETURN) and (Shift = []) then
    Request := FOnApplyRequest
  else if (Key = VK_RETURN) and (Shift = [ssShift]) then
    Request := FOnPreviewRequest
  else if (Key = VK_ESCAPE) and (Shift = []) then
    Request := FOnCancelRequest
  else
    Exit;
  Key := 0;
  if Assigned(Request) then
    Request(Self);
end;

function TTyRenameFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
