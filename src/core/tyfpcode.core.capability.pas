unit tyfpcode.core.capability;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

type
  TTyCapabilityHealth = (tchReady, tchDegraded, tchMissing, tchIncompatible,
    tchNeedsConfiguration, tchUnsupportedOnTarget);

  TTyCapabilityId = (tciEditPascal, tciBuild, tciRun);

  TTyCapabilityReport = record
    Capability: TTyCapabilityId;
    Health: TTyCapabilityHealth;
    Reason: string;
    RepairHint: string;
    function IsAvailable: Boolean;
  end;

function CapabilityDisplayName(ACapability: TTyCapabilityId): string;
function CapabilityHealthName(AHealth: TTyCapabilityHealth): string;
function MakeCapabilityReport(ACapability: TTyCapabilityId;
  AHealth: TTyCapabilityHealth;
  const AReason, ARepairHint: string): TTyCapabilityReport;

implementation

function TTyCapabilityReport.IsAvailable: Boolean;
begin
  Result := Health in [tchReady, tchDegraded];
end;

function CapabilityDisplayName(ACapability: TTyCapabilityId): string;
begin
  case ACapability of
    tciEditPascal: Result := 'Edit Pascal';
    tciBuild: Result := 'Build';
  else
    Result := 'Run';
  end;
end;

function CapabilityHealthName(AHealth: TTyCapabilityHealth): string;
begin
  case AHealth of
    tchReady: Result := 'Ready';
    tchDegraded: Result := 'Degraded';
    tchMissing: Result := 'Missing';
    tchIncompatible: Result := 'Incompatible';
    tchNeedsConfiguration: Result := 'NeedsConfiguration';
  else
    Result := 'UnsupportedOnTarget';
  end;
end;

function MakeCapabilityReport(ACapability: TTyCapabilityId;
  AHealth: TTyCapabilityHealth;
  const AReason, ARepairHint: string): TTyCapabilityReport;
begin
  Result.Capability := ACapability;
  Result.Health := AHealth;
  Result.Reason := AReason;
  Result.RepairHint := ARepairHint;
end;

end.
