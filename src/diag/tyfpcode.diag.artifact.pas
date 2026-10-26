unit tyfpcode.diag.artifact;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDiagNativeFile = record
    Path: string;
    Hash: string;
  end;

  TTyDiagArtifact = class
  private
    FBuildRecord: string;
    FCollector: string;
    FFiles: array of TTyDiagNativeFile;
    FModules: string;
    FRedacted: Boolean;
    FSnapshotRef: string;
    FTimeCalibration: string;
    FToolVersion: string;
    function IsSourceControl(const APath: string): Boolean;
  public
    procedure AddNativeFile(const APath, AHash: string);
    procedure SetCollector(const ACollector, AToolVersion,
      ABuildRecord: string);
    procedure SetModules(const AModules: string);
    procedure SetSnapshotRef(const ASnapshotRef: string);
    procedure SetTimeCalibration(const ACalibration: string);
    procedure SetRedacted(ARedacted: Boolean);
    function NativeFileCount: Integer;
    function NativeFilePath(AIndex: Integer): string;
    function TryExportBundle(AIncludeSourceControl: Boolean;
      out AInventory, AReason: string): Boolean;
  end;

  TTyDiagComparison = class
    function Compare(const ABaseMetric, ACandidateMetric,
      ABaseCollector, ACandidateCollector, ABaseIdentity,
      ACandidateIdentity, ABaseRange, ACandidateRange: string;
      ABaseValue, ACandidateValue: Double; AIsNoisy: Boolean;
      out ADelta: Double; out AWarning, AReason: string): Boolean;
  end;

implementation

function TTyDiagArtifact.IsSourceControl(const APath: string): Boolean;
begin
  Result := (Copy(APath, 1, 5) = '.git/') or (Copy(APath, 1, 5) = '.git\') or
    (APath = '.git');
end;

procedure TTyDiagArtifact.AddNativeFile(const APath, AHash: string);
var
  Slot: Integer;
begin
  Slot := Length(FFiles);
  SetLength(FFiles, Slot + 1);
  FFiles[Slot].Path := APath;
  FFiles[Slot].Hash := AHash;
end;

procedure TTyDiagArtifact.SetCollector(const ACollector, AToolVersion,
  ABuildRecord: string);
begin
  FCollector := ACollector;
  FToolVersion := AToolVersion;
  FBuildRecord := ABuildRecord;
end;

procedure TTyDiagArtifact.SetModules(const AModules: string);
begin
  FModules := AModules;
end;

procedure TTyDiagArtifact.SetSnapshotRef(const ASnapshotRef: string);
begin
  FSnapshotRef := ASnapshotRef;
end;

procedure TTyDiagArtifact.SetTimeCalibration(const ACalibration: string);
begin
  FTimeCalibration := ACalibration;
end;

procedure TTyDiagArtifact.SetRedacted(ARedacted: Boolean);
begin
  FRedacted := ARedacted;
end;

function TTyDiagArtifact.NativeFileCount: Integer;
begin
  Result := Length(FFiles);
end;

function TTyDiagArtifact.NativeFilePath(AIndex: Integer): string;
begin
  Result := FFiles[AIndex].Path;
end;

function TTyDiagArtifact.TryExportBundle(AIncludeSourceControl: Boolean;
  out AInventory, AReason: string): Boolean;
var
  Index: Integer;
  Lines: string;
begin
  Lines := 'artifact ' + FCollector + ' ' + FToolVersion + ' ' +
    FBuildRecord + #10;
  if FModules <> '' then
    Lines := Lines + 'modules ' + FModules + #10;
  if FSnapshotRef <> '' then
    Lines := Lines + 'snapshot ' + FSnapshotRef + #10;
  if FTimeCalibration <> '' then
    Lines := Lines + 'time ' + FTimeCalibration + #10;
  for Index := 0 to High(FFiles) do
  begin
    if IsSourceControl(FFiles[Index].Path) and
      not AIncludeSourceControl then
      Continue;
    Lines := Lines + 'file ' + FFiles[Index].Path + ' ' +
      FFiles[Index].Hash + #10;
  end;
  if FRedacted then
    Lines := Lines + 'privacy redacted' + #10
  else
    Lines := Lines + 'privacy full' + #10;
  AInventory := Lines;
  AReason := '';
  Result := True;
end;

function TTyDiagComparison.Compare(const ABaseMetric, ACandidateMetric,
  ABaseCollector, ACandidateCollector, ABaseIdentity, ACandidateIdentity,
  ABaseRange, ACandidateRange: string; ABaseValue,
  ACandidateValue: Double; AIsNoisy: Boolean; out ADelta: Double;
  out AWarning, AReason: string): Boolean;
begin
  ADelta := 0;
  AWarning := '';
  AReason := '';
  if ABaseMetric <> ACandidateMetric then
  begin
    AReason := 'metric mismatch "' + ABaseMetric + '" versus "' +
      ACandidateMetric + '" refuses comparison.';
    Exit(False);
  end;
  if ABaseCollector <> ACandidateCollector then
  begin
    AReason := 'collector mismatch "' + ABaseCollector + '" versus "' +
      ACandidateCollector + '" refuses comparison.';
    Exit(False);
  end;
  if ABaseIdentity <> ACandidateIdentity then
  begin
    AReason := 'identity mismatch refuses comparison.';
    Exit(False);
  end;
  if ABaseRange <> ACandidateRange then
  begin
    AReason := 'range mismatch refuses comparison.';
    Exit(False);
  end;
  ADelta := ACandidateValue - ABaseValue;
  if AIsNoisy then
    AWarning := 'noise warns: samples are noisy and the delta warns instead.';
  Result := True;
end;

end.
