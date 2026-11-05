unit tyfpcode.ops.releasecheck;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsReleaseCheck = class
  public
    function RequiredRecordCount: Integer;
    function RequiredRecordId(AIndex: Integer): string;
    function IsRequiredRecord(const ARecordId: string): Boolean;
    function RequiredBinaryCount: Integer;
    function RequiredBinaryId(AIndex: Integer): string;
    function ExternalGateCount: Integer;
    function ExternalGateId(AIndex: Integer): string;
    function ExternalGateStatus(AIndex: Integer): string;
    function ExternalGateOwner(AIndex: Integer): string;
    function ReleaseVerdict: string;
  end;

implementation

const
  RequiredRecords: array[0..21] of string = (
    '0.1.0', '0.1.1', '0.1.2', '0.1.3', '0.1.4', '0.1.5', '0.1.6',
    '0.1.7', '0.1.8', '0.1.9', '0.2.0', '0.2.1', '0.2.2', '0.2.3',
    '0.3.0', '0.3.1', '0.3.2', '0.4.0', '0.4.1', '0.5.0', '0.5.1',
    '0.9.0'
  );
  RequiredBinaries: array[0..8] of string = (
    'tyfpcode.exe',
    'tyfpcode-langworker.exe',
    'tyfpcode-docworker.exe',
    'tyfpcode-designerhost.exe',
    'tyfpcode-debugadapter.exe',
    'tyfpcode-testadapter.exe',
    'tyfpcode-diagcollector.exe',
    'tyfpcode-extdemo.exe',
    'tyfpcode-cli.exe'
  );
  ExternalGates: array[0..2] of string = (
    'g0g-signoff',
    'unix-tier1',
    'at-lab'
  );
  ExternalOwners: array[0..2] of string = (
    'release step: qualified reviewer',
    'release step: unix host',
    'release step: access lab'
  );

function TTyOpsReleaseCheck.RequiredRecordCount: Integer;
begin
  Result := Length(RequiredRecords);
end;

function TTyOpsReleaseCheck.RequiredRecordId(AIndex: Integer): string;
begin
  Result := RequiredRecords[AIndex];
end;

function TTyOpsReleaseCheck.IsRequiredRecord(const ARecordId: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(RequiredRecords) to High(RequiredRecords) do
    if RequiredRecords[Index] = ARecordId then
      Exit(True);
  Result := False;
end;

function TTyOpsReleaseCheck.RequiredBinaryCount: Integer;
begin
  Result := Length(RequiredBinaries);
end;

function TTyOpsReleaseCheck.RequiredBinaryId(AIndex: Integer): string;
begin
  Result := RequiredBinaries[AIndex];
end;

function TTyOpsReleaseCheck.ExternalGateCount: Integer;
begin
  Result := Length(ExternalGates);
end;

function TTyOpsReleaseCheck.ExternalGateId(AIndex: Integer): string;
begin
  Result := ExternalGates[AIndex];
end;

function TTyOpsReleaseCheck.ExternalGateStatus(AIndex: Integer): string;
begin
  Result := 'pending';
end;

function TTyOpsReleaseCheck.ExternalGateOwner(AIndex: Integer): string;
begin
  Result := ExternalOwners[AIndex];
end;

function TTyOpsReleaseCheck.ReleaseVerdict: string;
var
  Index: Integer;
  Pending: string;
begin
  Pending := '';
  for Index := Low(ExternalGates) to High(ExternalGates) do
  begin
    if Pending <> '' then
      Pending := Pending + ', ';
    Pending := Pending + ExternalGates[Index] + ' (' +
      ExternalGateStatus(Index) + ')';
  end;
  Result := 'code-complete on Windows x86-64; pending: ' + Pending + '.';
end;

end.
