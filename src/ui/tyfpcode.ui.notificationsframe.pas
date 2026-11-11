unit tyfpcode.ui.notificationsframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, tyControls.AdvancedListBox, tyControls.GlyphButtons,
  tyfpcode.app.notifications, tyfpcode.core.listsurface,
  tyfpcode.ui.listsurface, tyfpcode.ui.advlistsurface,
  tyfpcode.ui.notifications,
  tyControls.Types, tyControls.Base;

type
  TTyNotificationsFrame = class(TFrame, ITyThemedBackground)
    NotificationsList: TTyAdvancedListBox;
    ClearButton: TTySpeedButton;
  private
    FOnClearRequest: TNotifyEvent;
    FOnRowActivate: TTyListRowActivateEvent;
    FSurface: TTyAdvancedListBoxSurface;
    FSurfaceRef: ITyListSurface;
    FView: TTyNotificationView;
    procedure HandleClearClick(Sender: TObject);
    procedure HandleRowActivate(ARow: TTyListRowId);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Render(const ACenter: TTyNotificationCenter);
    property Surface: TTyAdvancedListBoxSurface read FSurface;
    property OnClearRequest: TNotifyEvent read FOnClearRequest
      write FOnClearRequest;
    property OnRowActivate: TTyListRowActivateEvent read FOnRowActivate
      write FOnRowActivate;
  end;

implementation

uses
  tyControls.Icons.Lucide;

{$R *.lfm}

constructor TTyNotificationsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ClearButton.IconFont := TyLucideFont;
  FSurface := TTyAdvancedListBoxSurface.Create(NotificationsList);
  FSurfaceRef := FSurface;
  FSurface.OnRowActivate := @HandleRowActivate;
  FView := TTyNotificationView.Create(FSurfaceRef);
  ClearButton.OnClick := @HandleClearClick;
end;

destructor TTyNotificationsFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyNotificationsFrame.Render(const ACenter: TTyNotificationCenter);
var
  Selected: Integer;
begin
  Selected := FSurfaceRef.SelectedRow;
  FView.Render(ACenter);
  if NotificationsList.Items.Count = 0 then
    Exit;
  if Selected = TyNoListRow then
    Selected := 0;
  if Selected > NotificationsList.Items.Count - 1 then
    Selected := NotificationsList.Items.Count - 1;
  FSurfaceRef.SelectRow(Selected);
end;

procedure TTyNotificationsFrame.HandleClearClick(Sender: TObject);
begin
  if Assigned(FOnClearRequest) then
    FOnClearRequest(Self);
end;

procedure TTyNotificationsFrame.HandleRowActivate(ARow: TTyListRowId);
begin
  if Assigned(FOnRowActivate) then
    FOnRowActivate(ARow);
end;

function TTyNotificationsFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
