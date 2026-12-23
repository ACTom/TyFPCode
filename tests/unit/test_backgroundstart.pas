unit test_backgroundstart;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SyncObjs, fpcunit, testregistry,
  tyfpcode.core.process, tyfpcode.core.backgroundstart;

type
  TGatedRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FFailure: string;
    FGate: TEvent;
    FLines: TStringList;
    FPolls: Integer;
    FRunning: Boolean;
    FStopped: Boolean;
  public
    constructor Create(AGate: TEvent; ALines: TStringList;
      const AFailure: string);
    function IsRunning: Boolean;
    function OwnedProcessId: DWord;
    function StopOutcome: TProcessStopOutcome;
    procedure Detach;
    procedure Poll;
    procedure RequestStop;
    procedure SetOnChunk(AOnChunk: TProcessChunkEvent);
    procedure SetOnExit(AOnExit: TProcessExitEvent);
    procedure Start(const ASpec: TProcessSpec);
    procedure WriteLine(const AText: string);
  end;

  TGatedFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FFailure: string;
    FGate: TEvent;
    FLines: TStringList;
    FRunner: TGatedRunner;
  public
    function CreateRunner: ITyProcessRunner;
  end;

  TBackgroundStartTests = class(TTestCase)
  private
    FFactory: TGatedFactory;
    FFactoryRef: ITyProcessFactory;
    FGate: TEvent;
    FLines: TStringList;
    FRunner: ITyProcessRunner;
    procedure StartChild(const AFailure: string);
    procedure PollUntilStarted;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure StartReturnsWhileTheChildIsStillBeingCreated;
    procedure LinesWrittenBeforeTheChildExistsReachItInOrder;
    procedure AFailedStartIsRaisedOnceByPoll;
    procedure StoppingBeforeTheChildExistsStopsItOnceItDoes;
    procedure ReleasingTheRunnerWaitsForTheStart;
  end;

implementation

constructor TGatedRunner.Create(AGate: TEvent; ALines: TStringList;
  const AFailure: string);
begin
  inherited Create;
  FGate := AGate;
  FLines := ALines;
  FFailure := AFailure;
end;

function TGatedRunner.IsRunning: Boolean;
begin
  Result := FRunning;
end;

function TGatedRunner.OwnedProcessId: DWord;
begin
  Result := 4711;
end;

function TGatedRunner.StopOutcome: TProcessStopOutcome;
begin
  if FStopped then
    Result := psoStopped
  else
    Result := psoNone;
end;

procedure TGatedRunner.Detach;
begin
  FRunning := False;
end;

procedure TGatedRunner.Poll;
begin
  Inc(FPolls);
end;

procedure TGatedRunner.RequestStop;
begin
  FStopped := True;
  FRunning := False;
end;

procedure TGatedRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
end;

procedure TGatedRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
end;

procedure TGatedRunner.Start(const ASpec: TProcessSpec);
begin
  FGate.WaitFor(5000);
  if FFailure <> '' then
    raise Exception.Create(FFailure);
  FLines.Add('started ' + ASpec.Executable);
  FRunning := True;
end;

procedure TGatedRunner.WriteLine(const AText: string);
begin
  FLines.Add(AText);
end;

function TGatedFactory.CreateRunner: ITyProcessRunner;
begin
  FRunner := TGatedRunner.Create(FGate, FLines, FFailure);
  Result := FRunner;
end;

procedure TBackgroundStartTests.SetUp;
begin
  inherited SetUp;
  FGate := TEvent.Create(nil, True, False, '');
  FLines := TStringList.Create;
  FFactory := TGatedFactory.Create;
  FFactory.FGate := FGate;
  FFactory.FLines := FLines;
  FFactoryRef := FFactory;
end;

procedure TBackgroundStartTests.TearDown;
begin
  FGate.SetEvent;
  FRunner := nil;
  FFactoryRef := nil;
  FLines.Free;
  FGate.Free;
  inherited TearDown;
end;

procedure TBackgroundStartTests.StartChild(const AFailure: string);
var
  Background: ITyProcessFactory;
  Spec: TProcessSpec;
begin
  FFactory.FFailure := AFailure;
  Background := TTyBackgroundStartFactory.Create(FFactoryRef);
  FRunner := Background.CreateRunner;
  Spec := Default(TProcessSpec);
  Spec.Executable := 'host.exe';
  FRunner.Start(Spec);
end;

procedure TBackgroundStartTests.PollUntilStarted;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + 60000;
  while (FFactory.FRunner.FPolls = 0) and (GetTickCount64 < Deadline) do
  begin
    FRunner.Poll;
    Sleep(1);
  end;
  AssertTrue('the child is polled once it exists',
    FFactory.FRunner.FPolls > 0);
end;

procedure TBackgroundStartTests.StartReturnsWhileTheChildIsStillBeingCreated;
begin
  StartChild('');
  AssertEquals('the child is not there yet', 0, FLines.Count);
  AssertTrue('and counts as running for the one who asked for it',
    FRunner.IsRunning);
  AssertEquals('without a process id', 0, FRunner.OwnedProcessId);
  FRunner.Poll;
  AssertEquals('a poll does not wait for it', 0, FFactory.FRunner.FPolls);
  FGate.SetEvent;
  PollUntilStarted;
  AssertEquals('started host.exe', FLines[0]);
  AssertEquals('then its own process id is known', 4711,
    FRunner.OwnedProcessId);
end;

procedure TBackgroundStartTests.LinesWrittenBeforeTheChildExistsReachItInOrder;
begin
  StartChild('');
  FRunner.WriteLine('open');
  FRunner.WriteLine('frame');
  AssertEquals('nothing is written yet', 0, FLines.Count);
  FGate.SetEvent;
  PollUntilStarted;
  FRunner.WriteLine('scene');
  AssertEquals('started host.exe,open,frame,scene',
    StringReplace(FLines.CommaText, '"', '', [rfReplaceAll]));
end;

procedure TBackgroundStartTests.AFailedStartIsRaisedOnceByPoll;
var
  Deadline: QWord;
  Reason: string;
begin
  StartChild('no such host');
  FRunner.WriteLine('open');
  FGate.SetEvent;
  Reason := '';
  Deadline := GetTickCount64 + 60000;
  while (Reason = '') and (GetTickCount64 < Deadline) do
  begin
    try
      FRunner.Poll;
    except
      on E: Exception do
        Reason := E.Message;
    end;
    Sleep(1);
  end;
  AssertEquals('no such host', Reason);
  AssertFalse('nothing runs afterwards', FRunner.IsRunning);
  FRunner.Poll;
  AssertEquals('the waiting line is dropped', 0, FLines.Count);
end;

procedure TBackgroundStartTests.StoppingBeforeTheChildExistsStopsItOnceItDoes;
begin
  StartChild('');
  FRunner.WriteLine('open');
  FRunner.RequestStop;
  AssertTrue('the stop is pending', FRunner.StopOutcome = psoPending);
  FGate.SetEvent;
  PollUntilStarted;
  AssertTrue('the child is stopped', FRunner.StopOutcome = psoStopped);
  AssertEquals('and was sent nothing', 1, FLines.Count);
end;

procedure TBackgroundStartTests.ReleasingTheRunnerWaitsForTheStart;
begin
  StartChild('');
  FGate.SetEvent;
  FRunner := nil;
  AssertEquals('the start is over before the child is let go', 1,
    FLines.Count);
end;

initialization
  RegisterTest(TBackgroundStartTests);
end.
