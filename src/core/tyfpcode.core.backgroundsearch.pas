unit tyfpcode.core.backgroundsearch;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.backgroundjob,
  tyfpcode.core.workspacesearch;

const
  SearchStallMs = QWord(10000);

type
  ETyBackgroundSearch = class(Exception);

  TTyBackgroundSearch = class
  private
    FJob: TTyJob;
    FJobs: TTyBackgroundJobs;
    function Stalled: Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Pending: Boolean;
    function TryTake(out AReport: TTyWorkspaceSearchReport): Boolean;
    procedure Start(const ARequest: TTyWorkspaceSearchRequest);
  end;

resourcestring
  SearchStalled = 'The expression takes too long to match. Make it simpler.';

implementation

type
  TTySearchJob = class(TTyJob)
  private
    FBeat: QWord;
    FReport: TTyWorkspaceSearchReport;
    FRequest: TTyWorkspaceSearchRequest;
    function GoesOn: Boolean;
  public
    procedure Run; override;
  end;

function TTySearchJob.GoesOn: Boolean;
begin
  FBeat := GetTickCount64;
  Result := StillWanted;
end;

procedure TTySearchJob.Run;
begin
  FReport := TTyWorkspaceSearch.Run(FRequest, @GoesOn);
end;

constructor TTyBackgroundSearch.Create;
begin
  inherited Create;
  FJobs := TTyBackgroundJobs.Create;
end;

destructor TTyBackgroundSearch.Destroy;
begin
  FJobs.Free;
  inherited Destroy;
end;

function TTyBackgroundSearch.Pending: Boolean;
begin
  Result := Assigned(FJobs) and FJobs.Pending;
end;

procedure TTyBackgroundSearch.Start(
  const ARequest: TTyWorkspaceSearchRequest);
var
  Job: TTySearchJob;
begin
  if Stalled then
    FJobs.Abandon;
  Job := TTySearchJob.Create;
  Job.FRequest := ARequest;
  Job.FBeat := GetTickCount64;
  FJob := Job;
  FJobs.Start(Job);
end;

function TTyBackgroundSearch.Stalled: Boolean;
begin
  Result := Pending and
    (GetTickCount64 - TTySearchJob(FJob).FBeat > SearchStallMs);
end;

function TTyBackgroundSearch.TryTake(
  out AReport: TTyWorkspaceSearchReport): Boolean;
var
  Job: TTyJob;
begin
  AReport := Default(TTyWorkspaceSearchReport);
  try
    Result := FJobs.TryTake(Job);
  except
    on E: ETyBackgroundJob do
      raise ETyBackgroundSearch.Create(E.Message);
  end;
  if Result then
  begin
    AReport := TTySearchJob(Job).FReport;
    Job.Free;
  end
  else if Stalled then
  begin
    FJobs.Abandon;
    AReport.Problem := SearchStalled;
    Result := True;
  end;
end;

end.
