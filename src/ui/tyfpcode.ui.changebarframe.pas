unit tyfpcode.ui.changebarframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, tyControls.Alert,
  tyfpcode.app.externalchange, tyControls.Frame;

const
  ChangeBarMergeTag = 1;
  ChangeBarReloadTag = 2;
  ChangeBarKeepTag = 3;

type
  TTyChangeBarFrame = class(TTyFrame)
    ChangeAlert: TTyAlert;
  private
    FOnKeepRequest: TNotifyEvent;
    FOnMergeRequest: TNotifyEvent;
    FOnReloadRequest: TNotifyEvent;
    FPlainReloadCaption: string;
    function GetBarAction(ATag: Integer): TTyAlertAction;
    procedure HandleAlertAction(Sender: TObject; AAction: TTyAlertAction);
  public
    constructor Create(AOwner: TComponent); override;
    procedure ShowChange(const AChange: TTyExternalChange;
      ADocumentModified: Boolean);
    property MergeAction: TTyAlertAction index ChangeBarMergeTag
      read GetBarAction;
    property ReloadAction: TTyAlertAction index ChangeBarReloadTag
      read GetBarAction;
    property KeepAction: TTyAlertAction index ChangeBarKeepTag
      read GetBarAction;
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

function TTyChangeBarFrame.GetBarAction(ATag: Integer): TTyAlertAction;
var
  Index: Integer;
begin
  for Index := 0 to ChangeAlert.Actions.Count - 1 do
    if ChangeAlert.Actions[Index].Tag = ATag then
      Exit(ChangeAlert.Actions[Index]);
  raise EListError.CreateFmt('The change bar has no action tagged %d',
    [ATag]);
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
