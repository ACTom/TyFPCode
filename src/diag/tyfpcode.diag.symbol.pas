unit tyfpcode.diag.symbol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDiagLocationState = (dlsExact, dlsSymbolOnly, dlsApproximate,
    dlsSourceChanged, dlsSymbolMismatch, dlsUnknown);

  TTyDiagSymbolizationContext = record
    Executable: string;
    Modules: string;
    BuildRecord: string;
    RecordedHash: string;
    PathMaps: string;
  end;

  TTyDiagSymbolizer = class
    function MapAddress(const AAddress, ASymbol, ACurrentHash,
      ARecordedHash: string; out AState: TTyDiagLocationState;
      out ARaw, ASnapshot: string): Boolean;
  end;

implementation

function TTyDiagSymbolizer.MapAddress(const AAddress, ASymbol,
  ACurrentHash, ARecordedHash: string; out AState: TTyDiagLocationState;
  out ARaw, ASnapshot: string): Boolean;
begin
  ARaw := AAddress;
  if ACurrentHash = ARecordedHash then
  begin
    AState := dlsExact;
    ASnapshot := '';
  end
  else
  begin
    AState := dlsSourceChanged;
    ASnapshot := 'snapshot:' + AAddress + ':' + ASymbol + ':' + ARecordedHash;
  end;
  Result := True;
end;

end.
