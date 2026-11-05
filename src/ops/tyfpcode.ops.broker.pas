unit tyfpcode.ops.broker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsBroker = class
  private
    FAvailable: Boolean;
    FWorkspaces: array of string;
    FOwners: array of string;
    FRequests: array of string;
    FExpires: array of Int64;
    FVersions: array of Integer;
    function IndexOf(const AWorkspace: string): Integer;
    function IsExpired(ASlot: Integer; ANowMs: Int64): Boolean;
  public
    constructor Create;
    procedure SetAvailable(AValue: Boolean);
    function TryNegotiateVersion(AClientVersion, ABrokerVersion: Integer;
      out AReason: string): Boolean;
    function TryAcquire(const AWorkspace, AOwnerId, ARequestId: string;
      AVersion: Integer; ANowMs: Int64; out ALease,
      AReason: string): Boolean;
    function TryHeartbeat(const AWorkspace, AOwnerId: string;
      ANowMs: Int64; out AReason: string): Boolean;
    function TryStartIsolated(const AWorkspace: string;
      out AReason: string): Boolean;
    function OwnerOf(const AWorkspace: string): string;
  end;

implementation

constructor TTyOpsBroker.Create;
begin
  inherited Create;
  FAvailable := True;
end;

procedure TTyOpsBroker.SetAvailable(AValue: Boolean);
begin
  FAvailable := AValue;
end;

function TTyOpsBroker.IndexOf(const AWorkspace: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FWorkspaces) do
    if SameText(FWorkspaces[I], AWorkspace) then
      Exit(I);
  Result := -1;
end;

function TTyOpsBroker.IsExpired(ASlot: Integer; ANowMs: Int64): Boolean;
begin
  Result := ANowMs > FExpires[ASlot];
end;

function TTyOpsBroker.TryNegotiateVersion(AClientVersion,
  ABrokerVersion: Integer; out AReason: string): Boolean;
begin
  if AClientVersion <> ABrokerVersion then
  begin
    AReason := 'broker version ' + IntToStr(AClientVersion) +
      ' does not match ' + IntToStr(ABrokerVersion) +
      ' and was refused.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

function TTyOpsBroker.TryAcquire(const AWorkspace, AOwnerId,
  ARequestId: string; AVersion: Integer; ANowMs: Int64; out ALease,
  AReason: string): Boolean;
var
  Slot: Integer;
begin
  ALease := '';
  if Trim(AWorkspace) = '' then
  begin
    AReason := 'the workspace is empty and was refused.';
    Exit(False);
  end;
  if Trim(AOwnerId) = '' then
  begin
    AReason := 'the owner is empty and was refused.';
    Exit(False);
  end;
  Slot := IndexOf(AWorkspace);
  if (Slot >= 0) and not IsExpired(Slot, ANowMs) then
  begin
    if SameText(FOwners[Slot], AOwnerId) then
    begin
      FRequests[Slot] := ARequestId;
      FExpires[Slot] := ANowMs + 3000;
      ALease := 'lease:' + AWorkspace + ':' + AOwnerId + ':' + ARequestId;
      AReason := '';
      Exit(True);
    end;
    AReason := 'workspace "' + AWorkspace + '" belongs to "' +
      FOwners[Slot] + '" and was refused.';
    Exit(False);
  end;
  if Slot < 0 then
  begin
    Slot := Length(FWorkspaces);
    SetLength(FWorkspaces, Slot + 1);
    SetLength(FOwners, Slot + 1);
    SetLength(FRequests, Slot + 1);
    SetLength(FExpires, Slot + 1);
    SetLength(FVersions, Slot + 1);
    FWorkspaces[Slot] := AWorkspace;
  end;
  FOwners[Slot] := AOwnerId;
  FRequests[Slot] := ARequestId;
  FVersions[Slot] := AVersion;
  FExpires[Slot] := ANowMs + 3000;
  ALease := 'lease:' + AWorkspace + ':' + AOwnerId + ':' + ARequestId;
  AReason := '';
  Result := True;
end;

function TTyOpsBroker.TryHeartbeat(const AWorkspace, AOwnerId: string;
  ANowMs: Int64; out AReason: string): Boolean;
var
  Slot: Integer;
begin
  Slot := IndexOf(AWorkspace);
  if Slot < 0 then
  begin
    AReason := 'workspace "' + AWorkspace + '" has no owner and was refused.';
    Exit(False);
  end;
  if IsExpired(Slot, ANowMs) then
  begin
    AReason := 'stale registration for "' + AWorkspace +
      '" expired and was refused.';
    Exit(False);
  end;
  if not SameText(FOwners[Slot], AOwnerId) then
  begin
    AReason := 'workspace "' + AWorkspace + '" belongs to "' +
      FOwners[Slot] + '" and was refused.';
    Exit(False);
  end;
  FExpires[Slot] := ANowMs + 3000;
  AReason := '';
  Result := True;
end;

function TTyOpsBroker.TryStartIsolated(const AWorkspace: string;
  out AReason: string): Boolean;
begin
  AReason := 'the broker is unavailable so "' + AWorkspace +
    '" starts in isolated mode.';
  Result := True;
end;

function TTyOpsBroker.OwnerOf(const AWorkspace: string): string;
var
  Slot: Integer;
begin
  Slot := IndexOf(AWorkspace);
  if Slot < 0 then
    Exit('');
  Result := FOwners[Slot];
end;

end.
