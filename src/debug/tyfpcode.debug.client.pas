unit tyfpcode.debug.client;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.debug.protocol,
  tyfpcode.debug.payload;

type
  TTyDebugClientState = (dcsIdle, dcsStarting, dcsRunning, dcsStopped,
    dcsExited, dcsFailed);

  TTyDebugClientBreakpoints = record
    FileName: string;
    Lines: TTyDebugBreakpointLines;
  end;

  TTyDebugPendingRequest = record
    Correlation: Int64;
    Verb: TTyDebugVerb;
    Expression: string;
    Frame: Integer;
    Thread: Int64;
    Peeks: Boolean;
    Keeps: Boolean;
  end;

  TTyDebugThreadFrames = record
    Thread: Int64;
    Frames: TTyDebugFrames;
  end;

  TTyDebugKeptAnswer = record
    Correlation: Int64;
    Lines: TTyDebugLines;
    Error: string;
  end;

  TTyDebugClient = class
  private
    FAdapterPath: string;
    FBreakpoints: array of TTyDebugClientBreakpoints;
    FBuffer: string;
    FChanges: Integer;
    FPeeked: TTyDebugVariable;
    FPeekedExpression: string;
    FDeclaredCount: Integer;
    FExitCode: Integer;
    FMoveCount: Integer;
    FMoveError: string;
    FPlaces: TTyDebugPlaces;
    FPlacesEpoch: Int64;
    FStacks: array of TTyDebugThreadFrames;
    FThread: Int64;
    FThreads: TTyDebugThreads;
    FThreadsEpoch: Int64;
    FKept: array of TTyDebugKeptAnswer;
    FNextCorrelation: Int64;
    FExceptions: TTyDebugExceptions;
    FExceptionsKnown: Boolean;
    FRunToFile: string;
    FRunToLine: Integer;
    FPending: array of TTyDebugPendingRequest;
    FProcesses: ITyProcessFactory;
    FReason: string;
    FRunner: ITyProcessRunner;
    FRunnerExited: Boolean;
    FRunnerExitCode: Integer;
    FSessionId: string;
    FState: TTyDebugClientState;
    FStop: TTyDebugStop;
    FStopEpoch: Int64;
    FTerminating: Boolean;
    FSetCount: Integer;
    FRunToError: string;
    FRunToFailures: Integer;
    FSetError: string;
    function GetActive: Boolean;
    function GetFrames: TTyDebugFrames;
    function GetThread: Int64;
    procedure SetThread(AThread: Int64);
    procedure KeepStack(AThread: Int64; const APayload: string);
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure Changed;
    function Send(AVerb: TTyDebugVerb; const APayload: string;
      AFrame: Integer; AThread: Int64 = 0): Int64;
    function IsAsked(AVerb: TTyDebugVerb; AThread: Int64): Boolean;
    function NumberOf(AThread: Int64): Int64;
    function TakePending(ACorrelation: Int64;
      out APending: TTyDebugPendingRequest): Boolean;
    function BreakpointIndex(const AFileName: string): Integer;
    function BreakpointPayload(AIndex: Integer): string;
    procedure ApplyBreakpointStates(const APayload: string);
    procedure HandleEvent(const AResponse: TTyDebugResponse);
    procedure NoteRunTo(const AError: string);
    procedure KeepAnswer(const AResponse: TTyDebugResponse);
    procedure HandleAnswer(const AResponse: TTyDebugResponse);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AAdapterPath: string);
    destructor Destroy; override;
    function Launch(const ALaunch: TTyDebugLaunch): Boolean;
    procedure SetBreakpoints(const AFileName: string;
      const ALines: array of Integer); overload;
    procedure SetBreakpoints(const AFileName: string;
      const ALines: TTyDebugBreakpointLines); overload;
    procedure SetExceptions(const AExceptions: TTyDebugExceptions);
    procedure RunTo(const AFileName: string; ALine: Integer);
    procedure SetValue(const AExpression, AValue: string; AFrame: Integer);
    procedure Continue_;
    procedure StepOver;
    procedure StepInto;
    procedure StepOut;
    procedure Pause;
    procedure Terminate;
    procedure RequestStack;
    procedure AskStack(AThread: Int64);
    procedure AskThreads;
    function AwaitsStack: Boolean;
    function IsSettling: Boolean;
    function FramesOf(AThread: Int64; out AFrames: TTyDebugFrames): Boolean;
    procedure MoveTo(const AFileName: string; ALine: Integer;
      ACrossesTry: Boolean; AThread: Int64 = 0);
    procedure AskPlaces;
    procedure Peek(const AExpression: string; AFrame: Integer);
    procedure Poll;
    function AskValues(AVerb: TTyDebugVerb; const APayload: string;
      AFrame: Integer): Int64;
    function TakeValues(ACorrelation: Int64; out ALines: TTyDebugLines;
      out AReason: string): TTyAnswerState;
    procedure Declare(const ADeclared: TTyDebugDeclarations);
    function BreakpointHits(const AFileName: string;
      ALine: Integer): Integer;
    function BreakpointState(const AFileName: string;
      ALine: Integer): TTyDebugBreakpointState;
    property Active: Boolean read GetActive;
    property Changes: Integer read FChanges;
    property Peeked: TTyDebugVariable read FPeeked;
    property PeekedExpression: string read FPeekedExpression;
    property DeclaredCount: Integer read FDeclaredCount;
    property ExitCode: Integer read FExitCode;
    property Frames: TTyDebugFrames read GetFrames;
    property MoveCount: Integer read FMoveCount;
    property MoveError: string read FMoveError;
    property Places: TTyDebugPlaces read FPlaces;
    property PlacesEpoch: Int64 read FPlacesEpoch;
    property Thread: Int64 read GetThread write SetThread;
    property Threads: TTyDebugThreads read FThreads;
    property ThreadsEpoch: Int64 read FThreadsEpoch;
    property Reason: string read FReason;
    property SessionId: string read FSessionId;
    property State: TTyDebugClientState read FState;
    property Stop: TTyDebugStop read FStop;
    property StopEpoch: Int64 read FStopEpoch;
    property SetCount: Integer read FSetCount;
    property SetError: string read FSetError;
    property RunToError: string read FRunToError;
    property RunToFailures: Integer read FRunToFailures;
  end;

implementation

resourcestring
  DebugClientAdapterDiedFormat =
    'the debug adapter stopped unexpectedly (exit code %d).';
  DebugClientNoReason = 'the debugger gave no reason.';
  DebugClientStartFailed = 'the debug adapter could not start: ';

const
  DebugClientSessionPrefix = 'debug-';

var
  DebugClientSessions: Integer = 0;

constructor TTyDebugClient.Create(const AProcesses: ITyProcessFactory;
  const AAdapterPath: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FAdapterPath := AAdapterPath;
  FState := dcsIdle;
end;

destructor TTyDebugClient.Destroy;
begin
  if Assigned(FRunner) and FRunner.IsRunning then
    FRunner.RequestStop;
  if Assigned(FRunner) then
  begin
    FRunner.SetOnChunk(nil);
    FRunner.SetOnExit(nil);
  end;
  FRunner := nil;
  inherited Destroy;
end;

function TTyDebugClient.GetActive: Boolean;
begin
  Result := FState in [dcsStarting, dcsRunning, dcsStopped];
end;

procedure TTyDebugClient.HandleChunk(Sender: TObject; const AText: UTF8String;
  AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyDebugClient.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FRunnerExited := True;
  FRunnerExitCode := AExitCode;
end;

procedure TTyDebugClient.Changed;
begin
  Inc(FChanges);
end;

function TTyDebugClient.GetThread: Int64;
begin
  Result := NumberOf(FThread);
end;

procedure TTyDebugClient.SetThread(AThread: Int64);
begin
  FThread := AThread;
  if AThread = FStop.ThreadId then
    FThread := 0;
end;

function TTyDebugClient.FramesOf(AThread: Int64;
  out AFrames: TTyDebugFrames): Boolean;
var
  Known: TTyDebugThreadFrames;
begin
  AFrames := nil;
  for Known in FStacks do
    if Known.Thread = AThread then
    begin
      AFrames := Known.Frames;
      Exit(True);
    end;
  Result := False;
end;

function TTyDebugClient.GetFrames: TTyDebugFrames;
begin
  FramesOf(Thread, Result);
end;

procedure TTyDebugClient.KeepStack(AThread: Int64; const APayload: string);
var
  Index: Integer;
  Reason_: string;
begin
  Index := High(FStacks);
  while (Index >= 0) and (FStacks[Index].Thread <> AThread) do
    Dec(Index);
  if Index < 0 then
  begin
    Index := Length(FStacks);
    SetLength(FStacks, Index + 1);
    FStacks[Index].Thread := AThread;
  end;
  DecodeDebugFrames(APayload, FStacks[Index].Frames, Reason_);
end;

function TTyDebugClient.IsAsked(AVerb: TTyDebugVerb;
  AThread: Int64): Boolean;
var
  Pending: TTyDebugPendingRequest;
begin
  Result := False;
  for Pending in FPending do
    Result := Result or (Pending.Verb = AVerb) and
      (NumberOf(Pending.Thread) = NumberOf(AThread));
end;

function TTyDebugClient.NumberOf(AThread: Int64): Int64;
begin
  Result := AThread;
  if Result = 0 then
    Result := FStop.ThreadId;
end;

function TTyDebugClient.Send(AVerb: TTyDebugVerb; const APayload: string;
  AFrame: Integer; AThread: Int64): Int64;
var
  Request: TTyDebugRequest;
  Slot: Integer;
begin
  Result := 0;
  if not Assigned(FRunner) or not FRunner.IsRunning then
    Exit;
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
  Request := Default(TTyDebugRequest);
  Request.Verb := AVerb;
  Request.Correlation := Result;
  Request.SessionId := FSessionId;
  Request.StopEpoch := FStopEpoch;
  Request.FrameId := AFrame;
  if AThread = 0 then
    AThread := FThread;
  Request.ThreadId := AThread;
  Request.Payload := APayload;
  FRunner.WriteLine(TTyDebugProtocol.EncodeRequest(Request));
  Slot := Length(FPending);
  SetLength(FPending, Slot + 1);
  FPending[Slot].Correlation := Result;
  FPending[Slot].Verb := AVerb;
  FPending[Slot].Expression := '';
  FPending[Slot].Frame := AFrame;
  FPending[Slot].Thread := AThread;
  FPending[Slot].Peeks := False;
  FPending[Slot].Keeps := False;
  if AVerb = dbgEvaluate then
    FPending[Slot].Expression := APayload;
end;

function TTyDebugClient.TakePending(ACorrelation: Int64;
  out APending: TTyDebugPendingRequest): Boolean;
var
  Index, Shift: Integer;
begin
  Result := False;
  for Index := 0 to High(FPending) do
    if FPending[Index].Correlation = ACorrelation then
    begin
      APending := FPending[Index];
      for Shift := Index to High(FPending) - 1 do
        FPending[Shift] := FPending[Shift + 1];
      SetLength(FPending, Length(FPending) - 1);
      Exit(True);
    end;
end;

function TTyDebugClient.BreakpointIndex(const AFileName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FBreakpoints) do
    if SameFileName(FBreakpoints[Index].FileName, AFileName) then
      Exit(Index);
  Result := -1;
end;

function TTyDebugClient.BreakpointPayload(AIndex: Integer): string;
var
  Breakpoints: TTyDebugBreakpointSet;
  Line: Integer;
begin
  Breakpoints := Default(TTyDebugBreakpointSet);
  Breakpoints.FileName := FBreakpoints[AIndex].FileName;
  SetLength(Breakpoints.Lines, Length(FBreakpoints[AIndex].Lines));
  for Line := 0 to High(FBreakpoints[AIndex].Lines) do
    Breakpoints.Lines[Line] := FBreakpoints[AIndex].Lines[Line];
  Result := EncodeDebugBreakpointSet(Breakpoints);
end;

function RunToPayload(const AFileName: string; ALine: Integer): string;
var
  Place: TTyDebugBreakpointSet;
begin
  Place := Default(TTyDebugBreakpointSet);
  Place.FileName := AFileName;
  SetLength(Place.Lines, 1);
  Place.Lines[0].Line := ALine;
  Result := EncodeDebugBreakpointSet(Place);
end;

function TTyDebugClient.Launch(const ALaunch: TTyDebugLaunch): Boolean;
var
  Index: Integer;
  Spec: TProcessSpec;
begin
  Result := False;
  if Active then
    Exit;
  FReason := '';
  FBuffer := '';
  FPending := nil;
  FStacks := nil;
  FThread := 0;
  FThreads := nil;
  FThreadsEpoch := 0;
  FPlacesEpoch := 0;
  FStop := Default(TTyDebugStop);
  FStopEpoch := 0;
  FExitCode := 0;
  FTerminating := False;
  FRunnerExited := False;
  FSetError := '';
  Inc(DebugClientSessions);
  FSessionId := DebugClientSessionPrefix + IntToStr(DebugClientSessions);
  Spec := Default(TProcessSpec);
  Spec.Executable := FAdapterPath;
  SetLength(Spec.Arguments, 1);
  Spec.Arguments[0] := '--session=' + FSessionId;
  Spec.KeepInputOpen := True;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(Spec);
  except
    on E: Exception do
    begin
      FRunner := nil;
      FState := dcsFailed;
      FReason := DebugClientStartFailed + E.Message;
      Changed;
      Exit;
    end;
  end;
  FState := dcsStarting;
  for Index := 0 to High(FBreakpoints) do
    Send(dbgBreakpoints, BreakpointPayload(Index), 0);
  if FExceptionsKnown then
    Send(dbgExceptions, EncodeDebugExceptions(FExceptions), 0);
  if FRunToFile <> '' then
    Send(dbgRunTo, RunToPayload(FRunToFile, FRunToLine), 0);
  FRunToFile := '';
  Send(dbgLaunch, EncodeDebugLaunch(ALaunch), 0);
  Changed;
  Result := True;
end;

procedure TTyDebugClient.SetBreakpoints(const AFileName: string;
  const ALines: array of Integer);
var
  Index: Integer;
  Lines: TTyDebugBreakpointLines;
begin
  Lines := nil;
  SetLength(Lines, Length(ALines));
  for Index := 0 to High(ALines) do
    Lines[Index].Line := ALines[Index];
  SetBreakpoints(AFileName, Lines);
end;

procedure TTyDebugClient.SetExceptions(
  const AExceptions: TTyDebugExceptions);
begin
  FExceptions := AExceptions;
  FExceptionsKnown := True;
  if Active then
    Send(dbgExceptions, EncodeDebugExceptions(AExceptions), 0);
end;

procedure TTyDebugClient.RunTo(const AFileName: string; ALine: Integer);
begin
  if FState = dcsStopped then
    Send(dbgRunTo, RunToPayload(AFileName, ALine), 0)
  else if not Active then
  begin
    FRunToFile := AFileName;
    FRunToLine := ALine;
  end;
end;

procedure TTyDebugClient.SetValue(const AExpression, AValue: string;
  AFrame: Integer);
begin
  if FState = dcsStopped then
    Send(dbgSetValue, EncodeDebugAssignment(AExpression, AValue), AFrame);
end;

procedure TTyDebugClient.SetBreakpoints(const AFileName: string;
  const ALines: TTyDebugBreakpointLines);
var
  At, Index: Integer;
begin
  At := BreakpointIndex(AFileName);
  if At < 0 then
  begin
    At := Length(FBreakpoints);
    SetLength(FBreakpoints, At + 1);
    FBreakpoints[At].FileName := AFileName;
  end;
  SetLength(FBreakpoints[At].Lines, Length(ALines));
  for Index := 0 to High(ALines) do
  begin
    FBreakpoints[At].Lines[Index] := ALines[Index];
    FBreakpoints[At].Lines[Index].State := dbsPending;
  end;
  if Active then
    Send(dbgBreakpoints, BreakpointPayload(At), 0);
  Changed;
end;

procedure TTyDebugClient.Continue_;
begin
  if FState = dcsStopped then
    Send(dbgContinue, '', 0);
end;

procedure TTyDebugClient.StepOver;
begin
  if FState = dcsStopped then
    Send(dbgStepOver, '', 0);
end;

procedure TTyDebugClient.StepInto;
begin
  if FState = dcsStopped then
    Send(dbgStepInto, '', 0);
end;

procedure TTyDebugClient.StepOut;
begin
  if FState = dcsStopped then
    Send(dbgStepOut, '', 0);
end;

procedure TTyDebugClient.Pause;
begin
  if FState = dcsRunning then
    Send(dbgPause, '', 0);
end;

procedure TTyDebugClient.Terminate;
begin
  if not Active then
    Exit;
  FTerminating := True;
  Send(dbgTerminate, '', 0);
end;

procedure TTyDebugClient.RequestStack;
begin
  if FState = dcsStopped then
    Send(dbgStack, '', 0);
end;

procedure TTyDebugClient.AskStack(AThread: Int64);
begin
  if (FState = dcsStopped) and not IsAsked(dbgStack, AThread) then
    Send(dbgStack, '', 0, AThread);
end;

procedure TTyDebugClient.AskThreads;
begin
  if (FState = dcsStopped) and (FThreadsEpoch <> FStopEpoch) and
    not IsAsked(dbgThreads, FThread) then
    Send(dbgThreads, '', 0);
end;

function TTyDebugClient.IsSettling: Boolean;
begin
  Result := FTerminating and Assigned(FRunner);
end;

function TTyDebugClient.AwaitsStack: Boolean;
var
  Pending: TTyDebugPendingRequest;
begin
  Result := False;
  for Pending in FPending do
    Result := Result or (Pending.Verb in [dbgStack, dbgThreads, dbgMoveTo,
      dbgPlaces]);
end;

procedure TTyDebugClient.MoveTo(const AFileName: string; ALine: Integer;
  ACrossesTry: Boolean; AThread: Int64);
var
  Move_: TTyDebugMove;
begin
  if FState <> dcsStopped then
    Exit;
  Move_.FileName := AFileName;
  Move_.Line := ALine;
  Move_.CrossesTry := ACrossesTry;
  Send(dbgMoveTo, EncodeDebugMove(Move_), 0, AThread);
end;

procedure TTyDebugClient.AskPlaces;
begin
  if (FState = dcsStopped) and (FPlacesEpoch <> FStopEpoch) and
    not IsAsked(dbgPlaces, FStop.ThreadId) then
    Send(dbgPlaces, '', 0, FStop.ThreadId);
end;

procedure TTyDebugClient.Peek(const AExpression: string; AFrame: Integer);
begin
  FPeekedExpression := '';
  if (FState = dcsStopped) and
    (Send(dbgEvaluate, AExpression, AFrame) > 0) then
    FPending[High(FPending)].Peeks := True;
end;

procedure TTyDebugClient.ApplyBreakpointStates(const APayload: string);
var
  At, Index, Known: Integer;
  Reason_: string;
  States: TTyDebugBreakpointSet;
begin
  if not DecodeDebugBreakpointSet(APayload, States, Reason_) then
    Exit;
  At := BreakpointIndex(States.FileName);
  if At < 0 then
    Exit;
  for Index := 0 to High(States.Lines) do
    for Known := 0 to High(FBreakpoints[At].Lines) do
      if FBreakpoints[At].Lines[Known].Line = States.Lines[Index].Line then
      begin
        FBreakpoints[At].Lines[Known].State := States.Lines[Index].State;
        FBreakpoints[At].Lines[Known].Hits := States.Lines[Index].Hits;
      end;
end;

procedure TTyDebugClient.HandleEvent(const AResponse: TTyDebugResponse);
var
  Reason_: string;
  Stop_: TTyDebugStop;
begin
  case AResponse.Event of
    dbeStopped:
      if DecodeDebugStop(AResponse.Payload, Stop_, Reason_) then
      begin
        FStop := Stop_;
        FStopEpoch := AResponse.StopEpoch;
        FStacks := nil;
        FThread := 0;
        FKept := nil;
        FState := dcsStopped;
      end;
    dbeExited:
      begin
        if not DecodeDebugExitCode(AResponse.Payload, FExitCode, Reason_) then
          FExitCode := 0;
        FStacks := nil;
        FThread := 0;
        FThreads := nil;
        FState := dcsExited;
      end;
    dbeBreakpoints:
      ApplyBreakpointStates(AResponse.Payload);
    dbeRunToFailed:
      NoteRunTo(AResponse.Reason);
  end;
end;

procedure TTyDebugClient.NoteRunTo(const AError: string);
begin
  FRunToError := AError;
  Inc(FRunToFailures);
end;

procedure TTyDebugClient.HandleAnswer(const AResponse: TTyDebugResponse);
var
  Lines: TTyDebugLines;
  Pending: TTyDebugPendingRequest;
  Reason_: string;
begin
  if not TakePending(AResponse.Correlation, Pending) then
    Exit;
  if Pending.Keeps then
  begin
    if AResponse.StopEpoch = FStopEpoch then
      KeepAnswer(AResponse);
    Exit;
  end;
  if Pending.Peeks then
  begin
    FPeekedExpression := Pending.Expression;
    FPeeked := Default(TTyDebugVariable);
    if (AResponse.Outcome = dbgOk) and
      (AResponse.StopEpoch = FStopEpoch) and
      DecodeDebugLines(AResponse.Payload, Lines, Reason_) and
      (Length(Lines.Lines) > 0) then
      FPeeked := Lines.Lines[0];
    Exit;
  end;
  if (Pending.Verb = dbgDeclared) and (AResponse.Outcome = dbgOk) then
    Inc(FDeclaredCount);
  if Pending.Verb = dbgSetValue then
  begin
    Inc(FSetCount);
    FSetError := '';
    if AResponse.Outcome <> dbgOk then
      FSetError := AResponse.Reason;
    Exit;
  end;
  if Pending.Verb = dbgMoveTo then
  begin
    Inc(FMoveCount);
    FMoveError := '';
    if AResponse.Outcome <> dbgOk then
    begin
      FMoveError := AResponse.Reason;
      FStacks := nil;
      FThreadsEpoch := 0;
      RequestStack;
    end;
    Exit;
  end;
  if AResponse.Outcome <> dbgOk then
  begin
    if Pending.Verb = dbgRunTo then
      NoteRunTo(AResponse.Reason);
    if (Pending.Verb = dbgStack) and (AResponse.StopEpoch = FStopEpoch) then
      KeepStack(NumberOf(Pending.Thread), '');
    if (Pending.Verb = dbgThreads) and
      (AResponse.StopEpoch = FStopEpoch) then
      FThreadsEpoch := FStopEpoch;
    FReason := AResponse.Reason;
    if Pending.Verb = dbgLaunch then
      FState := dcsFailed;
    Exit;
  end;
  case Pending.Verb of
    dbgLaunch:
      if FState = dcsStarting then
        FState := dcsRunning;
    dbgRunTo, dbgContinue, dbgStepOver, dbgStepInto, dbgStepOut:
      if FState = dcsStopped then
        FState := dcsRunning;
    dbgStack:
      if AResponse.StopEpoch = FStopEpoch then
        KeepStack(NumberOf(Pending.Thread), AResponse.Payload);
    dbgPlaces:
      if (AResponse.StopEpoch = FStopEpoch) and DecodeDebugPlaces(
        AResponse.Payload, FPlaces, Reason_) then
        FPlacesEpoch := FStopEpoch;
    dbgThreads:
      if (AResponse.StopEpoch = FStopEpoch) and DecodeDebugThreads(
        AResponse.Payload, FThreads, Reason_) then
        FThreadsEpoch := FStopEpoch;
    dbgBreakpoints:
      ApplyBreakpointStates(AResponse.Payload);
  end;
end;

procedure TTyDebugClient.Poll;
var
  Cut: Integer;
  Line, Reason_: string;
  Response: TTyDebugResponse;
begin
  if not Assigned(FRunner) then
    Exit;
  FRunner.Poll;
  Cut := Pos(#10, FBuffer);
  while Cut > 0 do
  begin
    Line := StringReplace(Copy(FBuffer, 1, Cut - 1), #13, '', [rfReplaceAll]);
    Delete(FBuffer, 1, Cut);
    if TTyDebugProtocol.DecodeResponse(Line, Response, Reason_) then
    begin
      if Response.Event <> dbeNone then
        HandleEvent(Response)
      else
        HandleAnswer(Response);
      Changed;
    end;
    Cut := Pos(#10, FBuffer);
  end;
  if FRunnerExited then
  begin
    FRunnerExited := False;
    FRunner := nil;
    if Active then
    begin
      if FTerminating then
        FState := dcsExited
      else
      begin
        FState := dcsFailed;
        FReason := Format(DebugClientAdapterDiedFormat, [FRunnerExitCode]);
      end;
    end;
    FPending := nil;
    Changed;
  end;
end;

procedure TTyDebugClient.KeepAnswer(const AResponse: TTyDebugResponse);
var
  Kept: TTyDebugKeptAnswer;
begin
  Kept := Default(TTyDebugKeptAnswer);
  Kept.Correlation := AResponse.Correlation;
  if AResponse.Payload <> '' then
    DecodeDebugLines(AResponse.Payload, Kept.Lines, Kept.Error);
  if AResponse.Outcome <> dbgOk then
    Kept.Error := AResponse.Reason;
  if (AResponse.Outcome <> dbgOk) and (Kept.Error = '') then
    Kept.Error := DebugClientNoReason;
  FKept := Concat(FKept, [Kept]);
end;

function TTyDebugClient.AskValues(AVerb: TTyDebugVerb;
  const APayload: string; AFrame: Integer): Int64;
begin
  Result := 0;
  if FState <> dcsStopped then
    Exit;
  Result := Send(AVerb, APayload, AFrame);
  if Result > 0 then
    FPending[High(FPending)].Keeps := True;
end;

function TTyDebugClient.TakeValues(ACorrelation: Int64;
  out ALines: TTyDebugLines; out AReason: string): TTyAnswerState;
var
  Index: Integer;
begin
  ALines := Default(TTyDebugLines);
  AReason := '';
  for Index := 0 to High(FKept) do
    if FKept[Index].Correlation = ACorrelation then
    begin
      ALines := FKept[Index].Lines;
      AReason := FKept[Index].Error;
      Delete(FKept, Index, 1);
      if AReason <> '' then
        Exit(tasRefused);
      Exit(tasHere);
    end;
  for Index := 0 to High(FPending) do
    if FPending[Index].Correlation = ACorrelation then
      Exit(tasWaiting);
  Result := tasGone;
end;

procedure TTyDebugClient.Declare(const ADeclared: TTyDebugDeclarations);
begin
  if FState = dcsStopped then
    Send(dbgDeclared, EncodeDebugDeclarations(ADeclared), 0);
end;

function TTyDebugClient.BreakpointHits(const AFileName: string;
  ALine: Integer): Integer;
var
  At, Index: Integer;
begin
  Result := 0;
  At := BreakpointIndex(AFileName);
  if At < 0 then
    Exit;
  for Index := 0 to High(FBreakpoints[At].Lines) do
    if FBreakpoints[At].Lines[Index].Line = ALine then
      Exit(FBreakpoints[At].Lines[Index].Hits);
end;

function TTyDebugClient.BreakpointState(const AFileName: string;
  ALine: Integer): TTyDebugBreakpointState;
var
  At, Index: Integer;
begin
  Result := dbsUnknown;
  At := BreakpointIndex(AFileName);
  if At < 0 then
    Exit;
  for Index := 0 to High(FBreakpoints[At].Lines) do
    if FBreakpoints[At].Lines[Index].Line = ALine then
      Exit(FBreakpoints[At].Lines[Index].State);
end;

end.
