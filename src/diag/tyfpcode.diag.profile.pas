unit tyfpcode.diag.profile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDiagCollectorHealth = record
    Executable: string;
    Version: string;
    SupportsOsCpu: Boolean;
    SupportsDebugInfo: Boolean;
    HasPrivilege: Boolean;
    Limitations: string;
  end;

  TTyDiagProfile = record
    Name: string;
    Collectors: array of string;
    SamplingIntervalMs: Integer;
    MaxTraceBytes: Int64;
    MaxEvents: Int64;
    StartPaused: Boolean;
    SymbolPaths: string;
    RetentionDays: Integer;
  end;

  TTyDiagBuildOverlay = class
    class function DeriveContext(const AProjectPath, ABaseContext,
      AFlags: string; out ANewContext, AReason: string): Boolean;
  end;

  TTyDiagHealth = class
    class function CheckCollector(const ACollector: TTyDiagCollectorHealth;
      out AReason: string): Boolean;
    class function SelectHealthy(
      const ACandidates: array of TTyDiagCollectorHealth;
      out APicked: Integer): Integer;
  end;

implementation

class function TTyDiagBuildOverlay.DeriveContext(const AProjectPath,
  ABaseContext, AFlags: string; out ANewContext, AReason: string): Boolean;
begin
  ANewContext := ABaseContext + '|diag(' + AFlags + ')';
  AReason := '';
  Result := True;
end;

class function TTyDiagHealth.CheckCollector(
  const ACollector: TTyDiagCollectorHealth; out AReason: string): Boolean;
begin
  if not ACollector.SupportsOsCpu then
  begin
    AReason := ACollector.Limitations;
    if AReason = '' then
      AReason :=
        'the collector has no support on this operating system and cpu.';
    Exit(False);
  end;
  if not ACollector.SupportsDebugInfo then
  begin
    AReason := ACollector.Limitations;
    if AReason = '' then
      AReason := 'the collector cannot read the debug info of this artifact.';
    Exit(False);
  end;
  if not ACollector.HasPrivilege then
  begin
    AReason := ACollector.Limitations;
    if AReason = '' then
      AReason := 'the collector lacks the required privilege.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

class function TTyDiagHealth.SelectHealthy(
  const ACandidates: array of TTyDiagCollectorHealth;
  out APicked: Integer): Integer;
var
  Index: Integer;
  Reason: string;
begin
  APicked := -1;
  for Index := 0 to High(ACandidates) do
    if CheckCollector(ACandidates[Index], Reason) then
    begin
      APicked := Index;
      Exit(Index);
    end;
  Result := -1;
end;

end.
