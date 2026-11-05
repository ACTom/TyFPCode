unit tyfpcode.app.notifications;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  NotificationHistoryLimit = 20;

type
  TTyNotificationKind = (ntDecision, ntSecurityRisk, ntDataLossRisk,
    ntBackgroundOutcome, ntAlert);

  TTyNotification = record
    Id: string;
    Kind: TTyNotificationKind;
    Title: string;
    Detail: string;
    Source: string;
    Occurrences: Integer;
    Acknowledged: Boolean;
    FirstTick: QWord;
    LastTick: QWord;
  end;

  TTyNotifications = array of TTyNotification;

  TTyNotificationCenter = class
  private
    FItems: TTyNotifications;
    FNext: Integer;
    function IndexOf(const AId: string): Integer;
    function IsActive(const ANotification: TTyNotification): Boolean;
    function SameKey(const ANotification: TTyNotification;
      AKind: TTyNotificationKind; const ATitle, ASource: string): Boolean;
  public
    constructor Create;
    function Notify(AKind: TTyNotificationKind; const ATitle, ADetail,
      ASource: string): string;
    procedure Acknowledge(const AId: string);
    function TryFind(const AId: string;
      out ANotification: TTyNotification): Boolean;
    function ActiveCount: Integer;
    function RecentCount: Integer;
    function ListNotifications: TTyNotifications;
  end;

  TTyNotificationProducer = class
  private
    FCenter: TTyNotificationCenter;
  public
    constructor Create(ACenter: TTyNotificationCenter);
    function NoteBuildFinished(const AContext: string; ASucceeded: Boolean;
      const ADetail: string): string;
    function NoteRunFinished(const AContext: string; AExitCode: Integer;
      AStopped: Boolean; const ADetail: string): string;
  end;

implementation

constructor TTyNotificationCenter.Create;
begin
  inherited Create;
  FNext := 0;
end;

function TTyNotificationCenter.IndexOf(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FItems) do
    if FItems[I].Id = AId then
      Exit(I);
  Result := -1;
end;

function TTyNotificationCenter.IsActive(
  const ANotification: TTyNotification): Boolean;
begin
  Result := ANotification.Acknowledged = False;
end;

function TTyNotificationCenter.SameKey(
  const ANotification: TTyNotification; AKind: TTyNotificationKind;
  const ATitle, ASource: string): Boolean;
begin
  Result := (ANotification.Kind = AKind) and
    (ANotification.Title = ATitle) and
    (ANotification.Source = ASource);
end;

function TTyNotificationCenter.Notify(AKind: TTyNotificationKind;
  const ATitle, ADetail, ASource: string): string;
var
  Current: TTyNotification;
  I: Integer;
begin
  for I := 0 to High(FItems) do
    if IsActive(FItems[I]) and SameKey(FItems[I], AKind, ATitle, ASource) then
    begin
      Inc(FItems[I].Occurrences);
      FItems[I].Detail := ADetail;
      FItems[I].LastTick := GetTickCount64;
      Exit(FItems[I].Id);
    end;
  Inc(FNext);
  Current.Id := 'nt-' + IntToStr(FNext);
  Current.Kind := AKind;
  Current.Title := ATitle;
  Current.Detail := ADetail;
  Current.Source := ASource;
  Current.Occurrences := 1;
  Current.Acknowledged := False;
  Current.FirstTick := GetTickCount64;
  Current.LastTick := Current.FirstTick;
  SetLength(FItems, Length(FItems) + 1);
  FItems[High(FItems)] := Current;
  Result := Current.Id;
end;

procedure TTyNotificationCenter.Acknowledge(const AId: string);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit;
  if IsActive(FItems[At]) = False then
    Exit;
  FItems[At].Acknowledged := True;
end;

function TTyNotificationCenter.TryFind(const AId: string;
  out ANotification: TTyNotification): Boolean;
var
  At: Integer;
begin
  At := IndexOf(AId);
  Result := At >= 0;
  if Result then
    ANotification := FItems[At]
  else
    ANotification := Default(TTyNotification);
end;

function TTyNotificationCenter.ActiveCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FItems) do
    if IsActive(FItems[I]) then
      Inc(Result);
end;

function TTyNotificationCenter.RecentCount: Integer;
var
  Listed: TTyNotifications;
begin
  Listed := ListNotifications;
  Result := Length(Listed) - ActiveCount;
end;

function TTyNotificationCenter.ListNotifications: TTyNotifications;
var
  I: Integer;
  Kept: Integer;
begin
  Result := nil;
  for I := 0 to High(FItems) do
    if IsActive(FItems[I]) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := FItems[I];
    end;
  Kept := 0;
  for I := High(FItems) downto 0 do
  begin
    if IsActive(FItems[I]) then
      Continue;
    if Kept >= NotificationHistoryLimit then
      Break;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := FItems[I];
    Inc(Kept);
  end;
end;

constructor TTyNotificationProducer.Create(ACenter: TTyNotificationCenter);
begin
  inherited Create;
  FCenter := ACenter;
end;

function TTyNotificationProducer.NoteBuildFinished(const AContext: string;
  ASucceeded: Boolean; const ADetail: string): string;
begin
  if ASucceeded then
    Exit('');
  Result := FCenter.Notify(ntBackgroundOutcome, 'Build failed: ' + AContext,
    ADetail, 'build');
end;

function TTyNotificationProducer.NoteRunFinished(const AContext: string;
  AExitCode: Integer; AStopped: Boolean; const ADetail: string): string;
begin
  if AStopped then
    Exit('');
  if AExitCode = 0 then
    Exit('');
  Result := FCenter.Notify(ntBackgroundOutcome, 'Run failed: ' + AContext,
    ADetail, 'run');
end;

end.
