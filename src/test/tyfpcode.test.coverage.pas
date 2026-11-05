unit tyfpcode.test.coverage;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyCoverageLine = record
    RunId: string;
    Artifact: string;
    Context: string;
    Snapshot: string;
    FileName: string;
    Line: Integer;
    Hits: Integer;
  end;

  TTyCoverageStore = class
  private
    FLines: array of TTyCoverageLine;
    function IndexOf(const ARunId, AArtifact, ASnapshot, AFile: string;
      ALine: Integer): Integer;
    function RunInfo(const ARunId: string; out AArtifact, AContext,
      ASnapshot: string): Boolean;
  public
    procedure NoteLine(const ARunId, AArtifact, AContext, ASnapshot,
      AFile: string; ALine, AHits: Integer);
    function TryLineHits(const ARunId, AArtifact, ASnapshot,
      AFile: string; ALine: Integer; out AHits: Integer): Boolean;
    function TryMerge(const ASourceRun, ATargetRun: string;
      out AReason: string): Boolean;
    function LineCount: Integer;
  end;

implementation

function TTyCoverageStore.IndexOf(const ARunId, AArtifact, ASnapshot,
  AFile: string; ALine: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FLines) do
    if (FLines[Index].RunId = ARunId) and
      (FLines[Index].Artifact = AArtifact) and
      (FLines[Index].Snapshot = ASnapshot) and
      (FLines[Index].FileName = AFile) and
      (FLines[Index].Line = ALine) then
      Exit(Index);
  Result := -1;
end;

function TTyCoverageStore.RunInfo(const ARunId: string; out AArtifact,
  AContext, ASnapshot: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FLines) do
    if FLines[Index].RunId = ARunId then
    begin
      AArtifact := FLines[Index].Artifact;
      AContext := FLines[Index].Context;
      ASnapshot := FLines[Index].Snapshot;
      Exit(True);
    end;
  AArtifact := '';
  AContext := '';
  ASnapshot := '';
  Result := False;
end;

procedure TTyCoverageStore.NoteLine(const ARunId, AArtifact, AContext,
  ASnapshot, AFile: string; ALine, AHits: Integer);
var
  At, Slot: Integer;
begin
  At := IndexOf(ARunId, AArtifact, ASnapshot, AFile, ALine);
  if At >= 0 then
  begin
    FLines[At].Hits := AHits;
    Exit;
  end;
  Slot := Length(FLines);
  SetLength(FLines, Slot + 1);
  FLines[Slot].RunId := ARunId;
  FLines[Slot].Artifact := AArtifact;
  FLines[Slot].Context := AContext;
  FLines[Slot].Snapshot := ASnapshot;
  FLines[Slot].FileName := AFile;
  FLines[Slot].Line := ALine;
  FLines[Slot].Hits := AHits;
end;

function TTyCoverageStore.TryLineHits(const ARunId, AArtifact, ASnapshot,
  AFile: string; ALine: Integer; out AHits: Integer): Boolean;
var
  At: Integer;
begin
  At := IndexOf(ARunId, AArtifact, ASnapshot, AFile, ALine);
  Result := At >= 0;
  if Result then
    AHits := FLines[At].Hits
  else
    AHits := 0;
end;

function TTyCoverageStore.TryMerge(const ASourceRun, ATargetRun: string;
  out AReason: string): Boolean;
var
  Index, Slot: Integer;
  SourceArtifact, SourceContext, SourceSnapshot: string;
  TargetArtifact, TargetContext, TargetSnapshot: string;
  TargetHasRun: Boolean;
begin
  if not RunInfo(ASourceRun, SourceArtifact, SourceContext,
    SourceSnapshot) then
  begin
    AReason := 'the source run "' + ASourceRun +
      '" names no coverage and was refused.';
    Exit(False);
  end;
  TargetHasRun := RunInfo(ATargetRun, TargetArtifact, TargetContext,
    TargetSnapshot);
  if TargetHasRun then
  begin
    if SourceArtifact <> TargetArtifact then
    begin
      AReason := 'the artifact "' + SourceArtifact +
        '" does not match "' + TargetArtifact +
        '" and was refused without merging.';
      Exit(False);
    end;
    if SourceContext <> TargetContext then
    begin
      AReason := 'the context "' + SourceContext +
        '" does not match "' + TargetContext +
        '" and was refused without merging.';
      Exit(False);
    end;
    if SourceSnapshot <> TargetSnapshot then
    begin
      AReason := 'the snapshot "' + SourceSnapshot +
        '" does not match "' + TargetSnapshot +
        '" and was refused without merging.';
      Exit(False);
    end;
  end;
  for Index := 0 to High(FLines) do
    if FLines[Index].RunId = ASourceRun then
    begin
      if IndexOf(ATargetRun, FLines[Index].Artifact,
        FLines[Index].Snapshot, FLines[Index].FileName,
        FLines[Index].Line) < 0 then
      begin
        Slot := Length(FLines);
        SetLength(FLines, Slot + 1);
        FLines[Slot].RunId := ATargetRun;
        FLines[Slot].Artifact := FLines[Index].Artifact;
        FLines[Slot].Context := FLines[Index].Context;
        FLines[Slot].Snapshot := FLines[Index].Snapshot;
        FLines[Slot].FileName := FLines[Index].FileName;
        FLines[Slot].Line := FLines[Index].Line;
        FLines[Slot].Hits := FLines[Index].Hits;
      end;
    end;
  AReason := '';
  Result := True;
end;

function TTyCoverageStore.LineCount: Integer;
begin
  Result := Length(FLines);
end;

end.
