unit tyfpcode.ops.releasegates;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsReleaseGates = class
  public
    function BlockerCount: Integer;
    function BlockerId(AIndex: Integer): string;
    function IsKnown(const ABlockerId: string): Boolean;
    function Check(const ABlockerId: string; AHasFailure: Boolean;
      const AEvidence: string; out AVerdict: string): Boolean;
  end;

implementation

const
  ReleaseBlockers: array[0..9] of string = (
    'data-loss',
    'main-native',
    'profile-update',
    'noop-drift',
    'host-crash',
    'auto-exec',
    'secrets',
    'journey-failure',
    'access-blockers',
    'license'
  );

function TTyOpsReleaseGates.BlockerCount: Integer;
begin
  Result := Length(ReleaseBlockers);
end;

function TTyOpsReleaseGates.BlockerId(AIndex: Integer): string;
begin
  Result := ReleaseBlockers[AIndex];
end;

function TTyOpsReleaseGates.IsKnown(const ABlockerId: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(ReleaseBlockers) to High(ReleaseBlockers) do
    if ReleaseBlockers[Index] = ABlockerId then
      Exit(True);
  Result := False;
end;

function TTyOpsReleaseGates.Check(const ABlockerId: string;
  AHasFailure: Boolean; const AEvidence: string;
  out AVerdict: string): Boolean;
begin
  if not IsKnown(ABlockerId) then
  begin
    AVerdict := 'unknown blocker "' + ABlockerId + '" was refused.';
    Exit(False);
  end;
  if AHasFailure then
  begin
    AVerdict := 'gate ' + ABlockerId + ' failed: ' + AEvidence;
    Exit(False);
  end;
  AVerdict := 'gate ' + ABlockerId + ' passed: ' + AEvidence;
  Result := True;
end;

end.
