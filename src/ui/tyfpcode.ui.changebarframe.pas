unit tyfpcode.ui.changebarframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, tyControls.Alert,
  tyfpcode.app.externalchange, tyControls.Frame;

type
  TTyChangeBarFrame = class(TTyFrame)
    ChangeAlert: TTyAlert;
  private
    FOnKeepRequest: TNotifyEvent;
    FOnMergeRequest: TNotifyEvent;
    FOnReloadRequest: TNotifyEvent;
    FPlainReloadCaption: string;
    function GetBarAction(AIndex: Integer): TTyAlertAction;
    procedure HandleAlertAction(Sender: TObject; AAction: TTyAlertAction);
  public
    constructor Create(AOwner: TComponent); override;
    procedure ShowChange(const AChange: TTyExternalChange;
      ADocumentModified: Boolean);
    property MergeAction: TTyAlertAction index 0 read GetBarAction;
    property ReloadAction: TTyAlertAction index 1 read GetBarAction;
    property KeepAction: TTyAlertAction index 2 read GetBarAction;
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
  FPlainReloadCaption := ReloadAction.Caption;
  ChangeAlert.OnAction := @HandleAlertAction;
end;

function TTyChangeBarFrame.GetBarAction(AIndex: Integer): TTyAlertAction;
begin
  Result := ChangeAlert.Actions[AIndex];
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
  MergeAction.Visible := AChange.Kind = eckMergeable;
  ReloadAction.Visible := AChange.Kind in [eckChanged, eckMergeable,
    eckConflict];
  KeepAction.Visible := AChange.Kind <> eckNone;
  if ADocumentModified then
    ReloadAction.Caption := ChangeBarDiscardAndReloadCaption
  else
    ReloadAction.Caption := FPlainReloadCaption;
end;

procedure TTyChangeBarFrame.HandleAlertAction(Sender: TObject;
  AAction: TTyAlertAction);
begin
  if (AAction = MergeAction) and Assigned(FOnMergeRequest) then
    FOnMergeRequest(Self)
  else if (AAction = ReloadAction) and Assigned(FOnReloadRequest) then
    FOnReloadRequest(Self)
  else if (AAction = KeepAction) and Assigned(FOnKeepRequest) then
    FOnKeepRequest(Self);
end;

end.
