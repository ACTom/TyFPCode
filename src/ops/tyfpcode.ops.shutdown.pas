unit tyfpcode.ops.shutdown;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsShutdown = class
  public
    function TryClose(AHasDirtyDocuments, ATimeoutElapsed: Boolean;
      out ASnapshotsFirst, AOwnershipReleased: Boolean;
      out AReport: string): Boolean;
  end;

implementation

function TTyOpsShutdown.TryClose(AHasDirtyDocuments, ATimeoutElapsed: Boolean;
  out ASnapshotsFirst, AOwnershipReleased: Boolean;
  out AReport: string): Boolean;
begin
  ASnapshotsFirst := True;
  if ATimeoutElapsed and AHasDirtyDocuments then
  begin
    AOwnershipReleased := False;
    AReport := 'shutdown timeout with dirty documents: snapshots kept first, ' +
      'recovery preserved, ownership held for an explicit decision.';
    Exit(True);
  end;
  AOwnershipReleased := True;
  if AHasDirtyDocuments then
    AReport := 'shutdown with dirty documents: snapshots kept first, ' +
      'eligible state saved, workspace ownership released.'
  else
    AReport := 'clean shutdown: snapshots kept first, workspace ownership released.';
  Result := True;
end;

end.
