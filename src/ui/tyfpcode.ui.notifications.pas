unit tyfpcode.ui.notifications;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.notifications;

type
  ITyNotificationSurface = interface
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyNotificationView = class
  private
    FSurface: ITyNotificationSurface;
  public
    constructor Create(const ASurface: ITyNotificationSurface);
    destructor Destroy; override;
    procedure Render(const ACenter: TTyNotificationCenter);
  end;

function NotificationRowText(const ANotification: TTyNotification): string;

implementation

function NotificationKindText(const AKind: TTyNotificationKind): string;
begin
  case AKind of
    ntDecision: Result := 'Decision';
    ntSecurityRisk: Result := 'Security';
    ntDataLossRisk: Result := 'Data loss';
    ntBackgroundOutcome: Result := 'Background';
    ntAlert: Result := 'Alert';
  end;
end;

function NotificationRowText(const ANotification: TTyNotification): string;
begin
  Result := NotificationKindText(ANotification.Kind) + ': ' +
    ANotification.Title + ' (' + ANotification.Id + ') x' +
    IntToStr(ANotification.Occurrences);
  if ANotification.Detail <> '' then
    Result := Result + ' - ' + ANotification.Detail;
end;

constructor TTyNotificationView.Create(const ASurface: ITyNotificationSurface);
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
  FSurface.ClearChoices;
  for I := 0 to High(Listed) do
    FSurface.AppendChoice(NotificationRowText(Listed[I]));
end;

end.
