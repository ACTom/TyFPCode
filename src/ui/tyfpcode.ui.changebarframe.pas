unit tyfpcode.ui.changebarframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, tyControls.Alert, tyControls.Button,
  tyfpcode.app.externalchange,
  tyControls.Types, tyControls.Base;

type
  TTyChangeBarFrame = class(TFrame, ITyThemedBackground)
    ChangeAlert: TTyAlert;
    MergeButton: TTyButton;
    ReloadButton: TTyButton;
    KeepButton: TTyButton;
  private
    FOnKeepRequest: TNotifyEvent;
    FOnMergeRequest: TNotifyEvent;
    FOnReloadRequest: TNotifyEvent;
    FPlainReloadCaption: string;
    procedure HandleKeepClick(Sender: TObject);
    procedure HandleMergeClick(Sender: TObject);
    procedure HandleReloadClick(Sender: TObject);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    procedure ShowChange(const AChange: TTyExternalChange;
      ADocumentModified: Boolean);
    property OnKeepRequest: TNotifyEvent read FOnKeepRequest
      write FOnKeepRequest;
    property OnMergeRequest: TNotifyEvent read FOnMergeRequest
      write FOnMergeRequest;
    property OnReloadRequest: TNotifyEvent read FOnReloadRequest
      write FOnReloadRequest;
  end;

implementation

{$R *.lfm}

resourcestring
  ChangeBarChangedFormat = '%s changed on disk.';
  ChangeBarMergeableFormat =
    '%s changed on disk. Your edits do not overlap the changes.';
  ChangeBarConflictFormat =
    '%s changed on disk and conflicts with your edits at line %d.';
  ChangeBarDeletedFormat = '%s was deleted on disk.';
  ChangeBarDiscardAndReloadCaption = 'Discard and Reload';

constructor TTyChangeBarFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPlainReloadCaption := ReloadButton.Caption;
  MergeButton.OnClick := @HandleMergeClick;
  ReloadButton.OnClick := @HandleReloadClick;
  KeepButton.OnClick := @HandleKeepClick;
end;

procedure TTyChangeBarFrame.ShowChange(const AChange: TTyExternalChange;
  ADocumentModified: Boolean);
var
  FileName: string;
begin
  FileName := ExtractFileName(AChange.Path);
  case AChange.Kind of
    eckMergeable:
      begin
        ChangeAlert.AlertType := atWarning;
        ChangeAlert.Message := Format(ChangeBarMergeableFormat, [FileName]);
      end;
    eckConflict:
      begin
        ChangeAlert.AlertType := atError;
        ChangeAlert.Message := Format(ChangeBarConflictFormat,
          [FileName, AChange.ConflictLine]);
      end;
    eckDeleted:
      begin
        ChangeAlert.AlertType := atError;
        ChangeAlert.Message := Format(ChangeBarDeletedFormat, [FileName]);
      end;
  else
    ChangeAlert.AlertType := atWarning;
    ChangeAlert.Message := Format(ChangeBarChangedFormat, [FileName]);
  end;
  MergeButton.Visible := AChange.Kind = eckMergeable;
  ReloadButton.Visible := AChange.Kind in [eckChanged, eckMergeable,
    eckConflict];
  KeepButton.Visible := AChange.Kind <> eckNone;
  if ADocumentModified then
    ReloadButton.Caption := ChangeBarDiscardAndReloadCaption
  else
    ReloadButton.Caption := FPlainReloadCaption;
end;

procedure TTyChangeBarFrame.HandleKeepClick(Sender: TObject);
begin
  if Assigned(FOnKeepRequest) then
    FOnKeepRequest(Self);
end;

procedure TTyChangeBarFrame.HandleMergeClick(Sender: TObject);
begin
  if Assigned(FOnMergeRequest) then
    FOnMergeRequest(Self);
end;

procedure TTyChangeBarFrame.HandleReloadClick(Sender: TObject);
begin
  if Assigned(FOnReloadRequest) then
    FOnReloadRequest(Self);
end;

function TTyChangeBarFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
