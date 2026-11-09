unit tyfpcode.ui.notifications;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.notifications, tyfpcode.core.listsurface;

type
  TTyNotificationView = class
  private
    FSurface: ITyListSurface;
  public
    constructor Create(const ASurface: ITyListSurface);
    destructor Destroy; override;
    procedure Render(const ACenter: TTyNotificationCenter);
  end;

function NotificationRowTitle(const ANotification: TTyNotification): string;
function NotificationKindIcon(AKind: TTyNotificationKind): string;

implementation

function NotificationKindIcon(AKind: TTyNotificationKind): string;
begin
  case AKind of
    ntDecision: Result := 'circle-help';
    ntSecurityRisk: Result := 'shield-alert';
    ntDataLossRisk: Result := 'triangle-alert';
    ntBackgroundOutcome: Result := 'info';
    ntAlert: Result := 'circle-alert';
  end;
end;

function NotificationRowTitle(const ANotification: TTyNotification): string;
begin
  Result := ANotification.Title;
  if ANotification.Occurrences > 1 then
    Result := Result + ' (x' + IntToStr(ANotification.Occurrences) + ')';
end;

constructor TTyNotificationView.Create(const ASurface: ITyListSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyNotificationView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyNotificationView.Render(const ACenter: TTyNotificationCenter);
var
  I: Integer;
  Listed: TTyNotifications;
begin
  Listed := ACenter.ListNotifications;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    for I := 0 to High(Listed) do
      FSurface.AddRow([NotificationRowTitle(Listed[I]), Listed[I].Detail],
        NotificationKindIcon(Listed[I].Kind), not Listed[I].Acknowledged);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
