unit tyfpcode.debug.health;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDebugAdapterHealth = record
    Executable: string;
    Version: string;
    SupportsOsCpu: Boolean;
    SupportsDebugInfo: Boolean;
    RequiredOptions: string;
    Capabilities: string;
    Limitations: string;
  end;

  TTyDebugPreflight = class
    class function CheckSymbols(const AArtifactPath: string;
      AHasSymbols: Boolean; out AReason, ARepair: string): Boolean;
    class function CheckAdapter(const AAdapter: TTyDebugAdapterHealth;
      out AReason: string): Boolean;
    class function SelectAdapter(
      const ACandidates: array of TTyDebugAdapterHealth;
      out APicked: Integer): Integer;
    class function Run(const AArtifactPath: string; AHasSymbols: Boolean;
      const AAdapter: TTyDebugAdapterHealth; out AStep, AReason,
      ARepair: string): Boolean;
  end;

implementation

class function TTyDebugPreflight.CheckSymbols(const AArtifactPath: string;
  AHasSymbols: Boolean; out AReason, ARepair: string): Boolean;
begin
  if AHasSymbols then
  begin
    AReason := '';
    ARepair := '';
    Exit(True);
  end;
  AReason := 'the artifact "' + AArtifactPath +
    '" carries no debug symbols and cannot be debugged.';
  ARepair := 'rebuild the artifact with debug info and launch again.';
  Result := False;
end;

class function TTyDebugPreflight.CheckAdapter(
  const AAdapter: TTyDebugAdapterHealth; out AReason: string): Boolean;
begin
  if not AAdapter.SupportsOsCpu then
  begin
    AReason := AAdapter.Limitations;
    if AReason = '' then
      AReason :=
        'the adapter has no support on this operating system and cpu.';
    Exit(False);
  end;
  if not AAdapter.SupportsDebugInfo then
  begin
    AReason := AAdapter.Limitations;
    if AReason = '' then
      AReason := 'the adapter cannot read the debug info of this artifact.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

class function TTyDebugPreflight.SelectAdapter(
  const ACandidates: array of TTyDebugAdapterHealth;
  out APicked: Integer): Integer;
var
  Index: Integer;
  Reason: string;
begin
  APicked := -1;
  for Index := 0 to High(ACandidates) do
    if CheckAdapter(ACandidates[Index], Reason) then
    begin
      APicked := Index;
      Exit(Index);
    end;
  Result := -1;
end;

class function TTyDebugPreflight.Run(const AArtifactPath: string;
  AHasSymbols: Boolean; const AAdapter: TTyDebugAdapterHealth;
  out AStep, AReason, ARepair: string): Boolean;
begin
  if AArtifactPath = '' then
  begin
    AStep := 'validate';
    AReason := 'no debuggable artifact was resolved.';
    ARepair := 'build the project and launch again.';
    Exit(False);
  end;
  if not CheckSymbols(AArtifactPath, AHasSymbols, AReason, ARepair) then
  begin
    AStep := 'verify-symbols';
    Exit(False);
  end;
  if not CheckAdapter(AAdapter, AReason) then
  begin
    AStep := 'start-adapter';
    ARepair := 'pick a healthy adapter and launch again.';
    Exit(False);
  end;
  AStep := 'launch';
  AReason := '';
  ARepair := '';
  Result := True;
end;

end.
