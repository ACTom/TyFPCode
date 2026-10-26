unit tyfpcode.ops.license;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsLicense = class
  public
    function LockedWorkCount: Integer;
    function LockedWorkId(AIndex: Integer): string;
    function IsLockedWork(const AWorkId: string): Boolean;
    function DeliveredBinaryCount: Integer;
    function DeliveredBinaryId(AIndex: Integer): string;
    function CombinedConclusion: string;
    function ManifestText(const ARevision, AFingerprint: string): string;
    function CheckFresh(const AManifest: string;
      out AReason: string): Boolean;
  end;

implementation

const
  LockedWorks: array[0..4] of string = (
    'TyControls',
    'ATSynEdit',
    'BGRABitmap',
    'EncConv',
    'ATFlatControls'
  );
  DeliveredBinaries: array[0..8] of string = (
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

function TTyOpsLicense.LockedWorkCount: Integer;
begin
  Result := Length(LockedWorks);
end;

function TTyOpsLicense.LockedWorkId(AIndex: Integer): string;
begin
  Result := LockedWorks[AIndex];
end;

function TTyOpsLicense.IsLockedWork(const AWorkId: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(LockedWorks) to High(LockedWorks) do
    if LockedWorks[Index] = AWorkId then
      Exit(True);
  Result := False;
end;

function TTyOpsLicense.DeliveredBinaryCount: Integer;
begin
  Result := Length(DeliveredBinaries);
end;

function TTyOpsLicense.DeliveredBinaryId(AIndex: Integer): string;
begin
  Result := DeliveredBinaries[AIndex];
end;

function TTyOpsLicense.CombinedConclusion: string;
begin
  Result := 'combined-work conclusion: GPLv2-or-later TyFPCode Core linking ' +
    'the pinned works under their per-file licenses; process isolation ' +
    'changes no license obligation.';
end;

function TTyOpsLicense.ManifestText(const ARevision,
  AFingerprint: string): string;
var
  Lines: TStringList;
  Index: Integer;
begin
  Lines := TStringList.Create;
  try
    Lines.Add('tyfpcode-license-manifest/v1 revision=' + ARevision +
      ' fingerprint=' + AFingerprint);
    for Index := Low(LockedWorks) to High(LockedWorks) do
      Lines.Add('work ' + LockedWorks[Index]);
    for Index := Low(DeliveredBinaries) to High(DeliveredBinaries) do
      Lines.Add('binary ' + DeliveredBinaries[Index]);
    Lines.Add(CombinedConclusion);
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

function TTyOpsLicense.CheckFresh(const AManifest: string;
  out AReason: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(LockedWorks) to High(LockedWorks) do
    if Pos(LockedWorks[Index], AManifest) = 0 then
    begin
      AReason := 'stale manifest: locked work "' + LockedWorks[Index] +
        '" is missing.';
      Exit(False);
    end;
  for Index := Low(DeliveredBinaries) to High(DeliveredBinaries) do
    if Pos(DeliveredBinaries[Index], AManifest) = 0 then
    begin
      AReason := 'stale manifest: binary "' + DeliveredBinaries[Index] +
        '" is missing.';
      Exit(False);
    end;
  if Pos('combined-work conclusion', LowerCase(AManifest)) = 0 then
  begin
    AReason := 'stale manifest: combined-work conclusion is missing.';
    Exit(False);
  end;
  AReason := 'manifest fresh: every locked work and binary is named.';
  Result := True;
end;

end.
