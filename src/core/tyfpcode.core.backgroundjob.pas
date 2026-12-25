unit tyfpcode.core.backgroundjob;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  JobEndWaitMs = 1000;

type
  ETyBackgroundJob = class(Exception);

  ITyJobTicket = interface
    function Wanted: Boolean;
    procedure Cancel;
  end;

  TTyJob = class
  private
    FFailure: string;
    FTicket: ITyJobTicket;
  protected
    function StillWanted: Boolean;
  public
    procedure Run; virtual; abstract;
  end;

  TTyBackgroundJobs = class
  private
    FQuiet: Boolean;
    FStarted: QWord;
    FThread: TThread;
    FTicket: ITyJobTicket;
    procedure EndThread(AWaitMs: Cardinal);
  public
    constructor Create(AQuiet: Boolean = False);
    destructor Destroy; override;
    procedure Start(AJob: TTyJob);
    procedure Forget;
    procedure Abandon;
    function Age: QWord;
    function Pending: Boolean;
    function TryTake(out AJob: TTyJob): Boolean;
    function TakeWithin(AWaitMs: Cardinal; out AJob: TTyJob): Boolean;
  end;

implementation

uses
  SyncObjs;

type
  TTyJobTicket = class(TInterfacedObject, ITyJobTicket)
  private
    FCancelled: Boolean;
  public
    function Wanted: Boolean;
    procedure Cancel;
  end;

  TTyJobThread = class(TThread)
  private
    FDone: TTyJob;
    FEnded: TEvent;
    FLock: TCriticalSection;
    FReady: TEvent;
    FWaiting: TTyJob;
    FWake: TEvent;
    function NextJob: TTyJob;
    procedure Deliver(AJob: TTyJob);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Give(AJob: TTyJob);
    function TakeDone: TTyJob;
    property Ended: TEvent read FEnded;
    property Ready: TEvent read FReady;
    property Wake: TEvent read FWake;
  end;

function TTyJobTicket.Wanted: Boolean;
begin
  Result := not FCancelled;
end;

procedure TTyJobTicket.Cancel;
begin
  FCancelled := True;
end;

function TTyJob.StillWanted: Boolean;
begin
  Result := not Assigned(FTicket) or FTicket.Wanted;
end;

constructor TTyJobThread.Create;
begin
  FLock := TCriticalSection.Create;
  FWake := TEvent.Create(nil, False, False, '');
  FReady := TEvent.Create(nil, False, False, '');
  FEnded := TEvent.Create(nil, True, False, '');
  inherited Create(False);
end;

destructor TTyJobThread.Destroy;
begin
  inherited Destroy;
  FWaiting.Free;
  FDone.Free;
  FEnded.Free;
  FReady.Free;
  FWake.Free;
  FLock.Free;
end;

procedure TTyJobThread.Give(AJob: TTyJob);
var
  Overtaken: TTyJob;
begin
  FLock.Acquire;
  try
    Overtaken := FWaiting;
    FWaiting := AJob;
  finally
    FLock.Release;
  end;
  Overtaken.Free;
  FWake.SetEvent;
end;

function TTyJobThread.NextJob: TTyJob;
begin
  FLock.Acquire;
  try
    Result := FWaiting;
    FWaiting := nil;
  finally
    FLock.Release;
  end;
end;

procedure TTyJobThread.Deliver(AJob: TTyJob);
var
  Older: TTyJob;
begin
  FLock.Acquire;
  try
    Older := FDone;
    FDone := AJob;
  finally
    FLock.Release;
  end;
  Older.Free;
  FReady.SetEvent;
end;

function TTyJobThread.TakeDone: TTyJob;
begin
  FLock.Acquire;
  try
    Result := FDone;
    FDone := nil;
  finally
    FLock.Release;
  end;
end;

procedure TTyJobThread.Execute;
var
  Job: TTyJob;
begin
  while not Terminated do
  begin
    FWake.WaitFor(INFINITE);
    repeat
      Job := nil;
      if not Terminated then
        Job := NextJob;
      if not Assigned(Job) then
        Break;
      try
        if Job.StillWanted then
          Job.Run;
      except
        on E: Exception do
          Job.FFailure := E.Message;
      end;
      Deliver(Job);
    until False;
  end;
  FEnded.SetEvent;
end;

constructor TTyBackgroundJobs.Create(AQuiet: Boolean);
begin
  inherited Create;
  FQuiet := AQuiet;
end;

destructor TTyBackgroundJobs.Destroy;
begin
  Forget;
  EndThread(JobEndWaitMs);
  inherited Destroy;
end;

procedure TTyBackgroundJobs.EndThread(AWaitMs: Cardinal);
var
  Thread: TTyJobThread;
begin
  Thread := TTyJobThread(FThread);
  FThread := nil;
  if not Assigned(Thread) then
    Exit;
  Thread.Terminate;
  Thread.Wake.SetEvent;
  if Thread.Ended.WaitFor(AWaitMs) = wrSignaled then
    Thread.Free
  else
  begin
    Thread.Priority := tpIdle;
    Thread.FreeOnTerminate := True;
  end;
end;

procedure TTyBackgroundJobs.Forget;
begin
  if Assigned(FTicket) then
    FTicket.Cancel;
  FTicket := nil;
end;

procedure TTyBackgroundJobs.Abandon;
begin
  Forget;
  EndThread(0);
end;

procedure TTyBackgroundJobs.Start(AJob: TTyJob);
begin
  Forget;
  if not Assigned(FThread) then
  begin
    FThread := TTyJobThread.Create;
    if FQuiet then
      FThread.Priority := tpLowest;
  end;
  FTicket := TTyJobTicket.Create;
  AJob.FTicket := FTicket;
  FStarted := GetTickCount64;
  TTyJobThread(FThread).Give(AJob);
end;

function TTyBackgroundJobs.Age: QWord;
begin
  Result := 0;
  if Pending then
    Result := GetTickCount64 - FStarted;
end;

function TTyBackgroundJobs.Pending: Boolean;
begin
  Result := Assigned(FTicket);
end;

function TTyBackgroundJobs.TryTake(out AJob: TTyJob): Boolean;
var
  Failure: string;
begin
  AJob := nil;
  Result := False;
  if not Pending then
    Exit;
  AJob := TTyJobThread(FThread).TakeDone;
  if not Assigned(AJob) then
    Exit;
  if not AJob.StillWanted then
  begin
    FreeAndNil(AJob);
    Exit;
  end;
  FTicket := nil;
  Failure := AJob.FFailure;
  if Failure <> '' then
  begin
    FreeAndNil(AJob);
    raise ETyBackgroundJob.Create(Failure);
  end;
  Result := True;
end;

function TTyBackgroundJobs.TakeWithin(AWaitMs: Cardinal;
  out AJob: TTyJob): Boolean;
var
  Spent, Until_: QWord;
begin
  Until_ := GetTickCount64 + AWaitMs;
  repeat
    Result := TryTake(AJob);
    if Result or not Pending then
      Exit;
    Spent := GetTickCount64;
    if Spent >= Until_ then
      Exit;
    TTyJobThread(FThread).Ready.WaitFor(Until_ - Spent);
  until False;
end;

end.
