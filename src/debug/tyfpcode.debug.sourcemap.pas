unit tyfpcode.debug.sourcemap;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDebugSourceMapping = (dsmExact, dsmChanged, dsmSnapshot);

  TTyDebugMappedLocation = record
    State: TTyDebugSourceMapping;
    DisplayLine: Integer;
    Message: string;
    SnapshotPath: string;
  end;

  TTyStoredArtifactSource = record
    ArtifactId: string;
    SourcePath: string;
    SourceHash: string;
  end;

  TTyDebugSourceMapper = class
  private
    FSources: array of TTyStoredArtifactSource;
    function IndexOf(const AArtifactId, ASourcePath: string): Integer;
  public
    procedure RegisterArtifactSource(const AArtifactId, ASourcePath,
      ASourceHash: string);
    function Map(const AArtifactId, ASourcePath, ACurrentHash: string;
      ALine: Integer; out AMapped: TTyDebugMappedLocation): Boolean;
    function BreakpointStaysPending(const AArtifactId, ASourcePath,
      ACurrentHash: string): Boolean;
    function RestartProposesRebuild(const AArtifactId, ASourcePath,
      ACurrentHash: string; AAutoRebuild: Boolean): Boolean;
    function Count: Integer;
  end;

implementation

function TTyDebugSourceMapper.IndexOf(const AArtifactId,
  ASourcePath: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSources) do
    if (FSources[Index].ArtifactId = AArtifactId) and
      (FSources[Index].SourcePath = ASourcePath) then
      Exit(Index);
  Result := -1;
end;

procedure TTyDebugSourceMapper.RegisterArtifactSource(const AArtifactId,
  ASourcePath, ASourceHash: string);
var
  At: Integer;
  Slot: Integer;
begin
  At := IndexOf(AArtifactId, ASourcePath);
  if At >= 0 then
  begin
    FSources[At].SourceHash := ASourceHash;
    Exit;
  end;
  Slot := Length(FSources);
  SetLength(FSources, Slot + 1);
  FSources[Slot].ArtifactId := AArtifactId;
  FSources[Slot].SourcePath := ASourcePath;
  FSources[Slot].SourceHash := ASourceHash;
end;

function TTyDebugSourceMapper.Map(const AArtifactId, ASourcePath,
  ACurrentHash: string; ALine: Integer;
  out AMapped: TTyDebugMappedLocation): Boolean;
var
  At: Integer;
begin
  AMapped := Default(TTyDebugMappedLocation);
  AMapped.DisplayLine := ALine;
  At := IndexOf(AArtifactId, ASourcePath);
  if At < 0 then
  begin
    AMapped.State := dsmSnapshot;
    AMapped.SnapshotPath := AArtifactId + '/' + ExtractFileName(ASourcePath);
    AMapped.Message :=
      'the source is unreliable and the read-only snapshot opens instead.';
    Exit(True);
  end;
  if FSources[At].SourceHash = ACurrentHash then
  begin
    AMapped.State := dsmExact;
    AMapped.Message := 'the source matches the current build.';
    Exit(True);
  end;
  AMapped.State := dsmChanged;
  AMapped.Message :=
    'the source changed since the build and the location is marked.';
  Result := True;
end;

function TTyDebugSourceMapper.BreakpointStaysPending(const AArtifactId,
  ASourcePath, ACurrentHash: string): Boolean;
var
  At: Integer;
begin
  At := IndexOf(AArtifactId, ASourcePath);
  if At < 0 then
    Exit(True);
  Result := FSources[At].SourceHash <> ACurrentHash;
end;

function TTyDebugSourceMapper.RestartProposesRebuild(const AArtifactId,
  ASourcePath, ACurrentHash: string; AAutoRebuild: Boolean): Boolean;
begin
  if AAutoRebuild then
    Exit(False);
  Result := BreakpointStaysPending(AArtifactId, ASourcePath, ACurrentHash);
end;

function TTyDebugSourceMapper.Count: Integer;
begin
  Result := Length(FSources);
end;

end.
