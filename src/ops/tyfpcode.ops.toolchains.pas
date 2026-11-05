unit tyfpcode.ops.toolchains;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsToolchains = class
  private
    FIds: array of string;
    FFingerprints: array of string;
    FValid: array of Boolean;
    FRepairableIds: array of string;
    FRepairableReasons: array of string;
    FWorkspaceNames: array of string;
    FWorkspaceBindings: array of string;
    function IndexOf(const AId: string): Integer;
    function RepairableIndexOf(const AId: string): Integer;
    function WorkspaceIndexOf(const AWorkspace: string): Integer;
  public
    procedure RegisterToolchain(const AId, AFingerprint: string;
      AValid: Boolean);
    procedure UpdateToolchain(const AOldId, ANewId,
      ANewFingerprint: string; AValid: Boolean);
    function Contains(const AId: string): Boolean;
    function FingerprintOf(const AId: string): string;
    function TryBindWorkspace(const AWorkspace, AToolchainId: string;
      out AReason: string): Boolean;
    function WorkspaceBinding(const AWorkspace: string): string;
    procedure NoteFailedDiscovery(const AId, AReason: string);
    function RepairableCount: Integer;
    function RepairableId(AIndex: Integer): string;
  end;

implementation

function TTyOpsToolchains.IndexOf(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FIds) do
    if SameText(FIds[I], AId) then
      Exit(I);
  Result := -1;
end;

function TTyOpsToolchains.RepairableIndexOf(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FRepairableIds) do
    if SameText(FRepairableIds[I], AId) then
      Exit(I);
  Result := -1;
end;

function TTyOpsToolchains.WorkspaceIndexOf(
  const AWorkspace: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FWorkspaceNames) do
    if SameText(FWorkspaceNames[I], AWorkspace) then
      Exit(I);
  Result := -1;
end;

procedure TTyOpsToolchains.RegisterToolchain(const AId,
  AFingerprint: string; AValid: Boolean);
var
  Slot: Integer;
begin
  if Trim(AId) = '' then
    Exit;
  if IndexOf(AId) >= 0 then
    Exit;
  Slot := Length(FIds);
  SetLength(FIds, Slot + 1);
  SetLength(FFingerprints, Slot + 1);
  SetLength(FValid, Slot + 1);
  FIds[Slot] := AId;
  FFingerprints[Slot] := AFingerprint;
  FValid[Slot] := AValid;
end;

procedure TTyOpsToolchains.UpdateToolchain(const AOldId, ANewId,
  ANewFingerprint: string; AValid: Boolean);
begin
  if Trim(ANewId) = '' then
    Exit;
  if IndexOf(ANewId) >= 0 then
    Exit;
  RegisterToolchain(ANewId, ANewFingerprint, AValid);
end;

function TTyOpsToolchains.Contains(const AId: string): Boolean;
begin
  Result := IndexOf(AId) >= 0;
end;

function TTyOpsToolchains.FingerprintOf(const AId: string): string;
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit('');
  Result := FFingerprints[At];
end;

function TTyOpsToolchains.TryBindWorkspace(const AWorkspace,
  AToolchainId: string; out AReason: string): Boolean;
var
  At, Slot: Integer;
begin
  if RepairableIndexOf(AToolchainId) >= 0 then
  begin
    AReason := 'toolchain "' + AToolchainId +
      '" stays a repairable candidate and was refused.';
    Exit(False);
  end;
  At := IndexOf(AToolchainId);
  if At < 0 then
  begin
    AReason := 'unknown toolchain "' + AToolchainId + '" was refused.';
    Exit(False);
  end;
  if not FValid[At] then
  begin
    AReason := 'toolchain "' + AToolchainId +
      '" is not valid and was refused.';
    Exit(False);
  end;
  Slot := WorkspaceIndexOf(AWorkspace);
  if Slot < 0 then
  begin
    Slot := Length(FWorkspaceNames);
    SetLength(FWorkspaceNames, Slot + 1);
    SetLength(FWorkspaceBindings, Slot + 1);
    FWorkspaceNames[Slot] := AWorkspace;
  end;
  FWorkspaceBindings[Slot] := AToolchainId;
  AReason := '';
  Result := True;
end;

function TTyOpsToolchains.WorkspaceBinding(
  const AWorkspace: string): string;
var
  Slot: Integer;
begin
  Slot := WorkspaceIndexOf(AWorkspace);
  if Slot < 0 then
    Exit('');
  Result := FWorkspaceBindings[Slot];
end;

procedure TTyOpsToolchains.NoteFailedDiscovery(const AId,
  AReason: string);
var
  Slot: Integer;
begin
  if Trim(AId) = '' then
    Exit;
  if RepairableIndexOf(AId) >= 0 then
    Exit;
  Slot := Length(FRepairableIds);
  SetLength(FRepairableIds, Slot + 1);
  SetLength(FRepairableReasons, Slot + 1);
  FRepairableIds[Slot] := AId;
  FRepairableReasons[Slot] := AReason;
end;

function TTyOpsToolchains.RepairableCount: Integer;
begin
  Result := Length(FRepairableIds);
end;

function TTyOpsToolchains.RepairableId(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= Length(FRepairableIds)) then
    Exit('');
  Result := FRepairableIds[AIndex];
end;

end.
