unit tyfpcode.core.backgroundsearch;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.workspacesearch;

type
  ETyBackgroundSearch = class(Exception);

  TTyBackgroundSearch = class
  private
    FAsked: Integer;
    FTaken: Integer;
    FThread: TThread;
  public
    destructor Destroy; override;
    function Pending: Boolean;
    function TryTake(out AReport: TTyWorkspaceSearchReport): Boolean;
    procedure Start(const ARequest: TTyWorkspaceSearchRequest);
  end;

implementation

uses
  SyncObjs;

type
  TTySearchThread = class(TThread)
  private
    FAnswered: Integer;
    FAsked: Integer;
    FFailure: string;
    FLock: TCriticalSection;
    FReport: TTyWorkspaceSearchReport;
    FRequest: TTyWorkspaceSearchRequest;
    FServing: Integer;
    FWake: TEvent;
    function StillWanted: Boolean;
    function TakeRequest(out ARequest: TTyWorkspaceSearchRequest): Boolean;
    procedure Answer(const AReport: TTyWorkspaceSearchReport;
      const AFailure: string);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
    function Take(ASerial: Integer; out AReport: TTyWorkspaceSearchReport;
      out AFailure: string): Boolean;
    procedure Ask(ASerial: Integer;
      const ARequest: TTyWorkspaceSearchRequest);
    procedure Finish;
  end;

constructor TTySearchThread.Create;
begin
  FLock := TCriticalSection.Create;
  FWake := TEvent.Create(nil, False, False, '');
  inherited Create(False);
end;

destructor TTySearchThread.Destroy;
begin
  inherited Destroy;
  FWake.Free;
  FLock.Free;
end;

procedure TTySearchThread.Finish;
begin
  Terminate;
  FWake.SetEvent;
  WaitFor;
end;

procedure TTySearchThread.Ask(ASerial: Integer;
  const ARequest: TTyWorkspaceSearchRequest);
begin
  FLock.Acquire;
  try
    FAsked := ASerial;
    FRequest := ARequest;
  finally
    FLock.Release;
  end;
  FWake.SetEvent;
end;

function TTySearchThread.StillWanted: Boolean;
begin
  Result := not Terminated and (FAsked = FServing);
end;

function TTySearchThread.TakeRequest(
  out ARequest: TTyWorkspaceSearchRequest): Boolean;
begin
  ARequest := Default(TTyWorkspaceSearchRequest);
  FLock.Acquire;
  try
    Result := FAsked <> FServing;
    if not Result then
      Exit;
    FServing := FAsked;
    ARequest := FRequest;
    FRequest := Default(TTyWorkspaceSearchRequest);
  finally
    FLock.Release;
  end;
end;

procedure TTySearchThread.Answer(const AReport: TTyWorkspaceSearchReport;
  const AFailure: string);
begin
  FLock.Acquire;
  try
    FReport := AReport;
    FFailure := AFailure;
    FAnswered := FServing;
  finally
    FLock.Release;
  end;
end;

function TTySearchThread.Take(ASerial: Integer;
  out AReport: TTyWorkspaceSearchReport; out AFailure: string): Boolean;
begin
  AReport := Default(TTyWorkspaceSearchReport);
  AFailure := '';
  FLock.Acquire;
  try
    Result := FAnswered = ASerial;
    if not Result then
      Exit;
    AReport := FReport;
    AFailure := FFailure;
    FReport := Default(TTyWorkspaceSearchReport);
  finally
    FLock.Release;
  end;
end;

procedure TTySearchThread.Execute;
var
  Failure: string;
  Report: TTyWorkspaceSearchReport;
  Request: TTyWorkspaceSearchRequest;
begin
  while not Terminated do
  begin
    FWake.WaitFor(INFINITE);
    while not Terminated and TakeRequest(Request) do
    begin
      Failure := '';
      Report := Default(TTyWorkspaceSearchReport);
      try
        Report := TTyWorkspaceSearch.Run(Request, @StillWanted);
      except
        on E: Exception do
          Failure := E.Message;
      end;
      Answer(Report, Failure);
    end;
  end;
end;

destructor TTyBackgroundSearch.Destroy;
begin
  if Assigned(FThread) then
    TTySearchThread(FThread).Finish;
  FThread.Free;
  inherited Destroy;
end;

function TTyBackgroundSearch.Pending: Boolean;
begin
  Result := FTaken <> FAsked;
end;

procedure TTyBackgroundSearch.Start(
  const ARequest: TTyWorkspaceSearchRequest);
begin
  if not Assigned(FThread) then
    FThread := TTySearchThread.Create;
  Inc(FAsked);
  TTySearchThread(FThread).Ask(FAsked, ARequest);
end;

function TTyBackgroundSearch.TryTake(
  out AReport: TTyWorkspaceSearchReport): Boolean;
var
  Failure: string;
begin
  AReport := Default(TTyWorkspaceSearchReport);
  Result := Pending and
    TTySearchThread(FThread).Take(FAsked, AReport, Failure);
  if not Result then
    Exit;
  FTaken := FAsked;
  if Failure <> '' then
    raise ETyBackgroundSearch.Create(Failure);
end;

end.
