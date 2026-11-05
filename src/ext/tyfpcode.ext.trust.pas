unit tyfpcode.ext.trust;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtensionTrust = class
  private
    FCapabilities: array of string;
    FExecutablePhases: string;
    FExtensionId: string;
    FHash: string;
    FLicense: string;
  public
    procedure SetProvenance(const AExtensionId, AHash, ALicense,
      APhases: string);
    procedure AddCapability(const ACapability: string);
    function CapabilitiesText: string;
    property Hash: string read FHash;
    property License: string read FLicense;
    property ExtensionId: string read FExtensionId;
    property ExecutablePhases: string read FExecutablePhases;
  end;

  TTyExtensionUpdate = class
  private
    FActiveGeneration: Int64;
    FUpdatingGeneration: Int64;
    FHasUpdate: Boolean;
  public
    procedure StartInstalled(AGeneration: Int64);
    procedure BeginUpdate(AGeneration: Int64);
    function TryActivateGeneration(AGeneration: Int64; AHealthy: Boolean;
      out AReason: string; AOldMajor: Integer = 1;
      ANewMajor: Integer = 1): Boolean;
    function IsRoutingTo(AGeneration: Int64): Boolean;
    property ActiveGeneration: Int64 read FActiveGeneration;
  end;

implementation

procedure TTyExtensionTrust.SetProvenance(const AExtensionId, AHash,
  ALicense, APhases: string);
begin
  FExtensionId := AExtensionId;
  FHash := AHash;
  FLicense := ALicense;
  FExecutablePhases := APhases;
end;

procedure TTyExtensionTrust.AddCapability(const ACapability: string);
var
  Slot: Integer;
begin
  Slot := Length(FCapabilities);
  SetLength(FCapabilities, Slot + 1);
  FCapabilities[Slot] := ACapability;
end;

function TTyExtensionTrust.CapabilitiesText: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(FCapabilities) do
  begin
    if Result <> '' then
      Result := Result + ',';
    Result := Result + FCapabilities[Index];
  end;
end;

procedure TTyExtensionUpdate.StartInstalled(AGeneration: Int64);
begin
  FActiveGeneration := AGeneration;
  FHasUpdate := False;
  FUpdatingGeneration := 0;
end;

procedure TTyExtensionUpdate.BeginUpdate(AGeneration: Int64);
begin
  FHasUpdate := True;
  FUpdatingGeneration := AGeneration;
end;

function TTyExtensionUpdate.TryActivateGeneration(AGeneration: Int64;
  AHealthy: Boolean; out AReason: string; AOldMajor: Integer;
  ANewMajor: Integer): Boolean;
begin
  if AOldMajor <> ANewMajor then
  begin
    AReason := 'generation mismatch ' + IntToStr(AOldMajor) + ' versus ' +
      IntToStr(ANewMajor) + ' refuses activation.';
    Exit(False);
  end;
  if FHasUpdate and (AGeneration = FUpdatingGeneration) and not AHealthy then
  begin
    AReason := 'generation ' + IntToStr(AGeneration) +
      ' failed its health check and routing stays on ' +
      IntToStr(FActiveGeneration) + '.';
    Exit(False);
  end;
  FActiveGeneration := AGeneration;
  FHasUpdate := False;
  FUpdatingGeneration := 0;
  AReason := '';
  Result := True;
end;

function TTyExtensionUpdate.IsRoutingTo(AGeneration: Int64): Boolean;
begin
  Result := FActiveGeneration = AGeneration;
end;

end.
