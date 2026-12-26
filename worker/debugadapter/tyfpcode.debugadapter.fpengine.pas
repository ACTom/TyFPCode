unit tyfpcode.debugadapter.fpengine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SyncObjs,
  FpDbgClasses, FPDbgController, FpDbgInfo, FpDbgUtil, FpdMemoryTools,
  FpDbgDwarf, FpDbgDwarfFreePascal, FpPascalParser, FpPascalBuilder,
  FpErrorMessages, DbgIntfBaseTypes,
  tyfpcode.debug.protocol, tyfpcode.debug.payload,
  tyfpcode.debug.typedtext, tyfpcode.debugadapter.changes,
  tyfpcode.debugadapter.landings, tyfpcode.debugadapter.stacks,
  tyfpcode.debugadapter.texts,
  tyfpcode.debugadapter.values;

type
  TTyDebugWriter = class
  private
    FBroken: Boolean;
    FLock: TCriticalSection;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Send(const AResponse: TTyDebugResponse);
  end;

  TTyEngineMemReader = class(TDbgMemReader)
  private
    FController: TDbgController;
  protected
    function GetDbgProcess: TDbgProcess; override;
  end;

  TTyFileBreakpoints = record
    FileName: string;
    Lines: TTyDebugBreakpointLines;
    Hits: array of Integer;
    Told: Integer;
    Handles: array of TFpDbgBreakpoint;
  end;

  TTyFpDebugEngine = class(TThread)
  private
    FBook: TTyValueBook;
    FChanges: TTyValueChanges;
    FChanging: TDbgThread;
    FBreakpoints: array of TTyFileBreakpoints;
    FController: TDbgController;
    FEpoch: Int64;
    FExceptions: TTyDebugExceptions;
    FExitCode: Integer;
    FExited: Boolean;
    FMemConvertor: TFpDbgMemConvertorLittleEndian;
    FMemManager: TFpDbgMemManager;
    FMemModel: TFpDbgMemModel;
    FMemReader: TTyEngineMemReader;
    FQueue: TThreadList;
    FQuickPause: Boolean;
    FPauseThreadId: Integer;
    FPauseRequested: Boolean;
    FLoaderBreaks: Boolean;
    FRaiseBreakpoint: TFpDbgBreakpoint;
    FRunning: Boolean;
    FLanded: Boolean;
    FLandedInFinally: Boolean;
    FLandingBreaks: array of TFpDbgBreakpoint;
    FLandings: TTyLandings;
    FLandingsSet: TTyLandingArray;
    FLandingThreadId: Integer;
    FPending: TTyLanding;
    FPendingEpoch: Int64;
    FUnwindBreak: TFpDbgBreakpoint;
    FRunToBreakpoint: TFpDbgBreakpoint;
    FRunToFile: string;
    FRunToLine: Integer;
    FSessionId: string;
    FStacks: TTyStacks;
    FStateLock: TCriticalSection;
    FStop: TTyDebugStop;
    FStopDecided: Boolean;
    FStopThreadId: Integer;
    FStopWanted: Boolean;
    FTerminating: Boolean;
    FWake: TEvent;
    FWriter: TTyDebugWriter;
    function Answer(const ARequest: TTyDebugRequest): TTyDebugResponse;
    procedure Refuse(const ARequest: TTyDebugRequest; const AReason: string);
    function TakeRequest(out ARequest: TTyDebugRequest): Boolean;
    function GoesOnSoon: Boolean;
    function TakeBreakpointRequest(out ARequest: TTyDebugRequest): Boolean;
    procedure Handle(const ARequest: TTyDebugRequest);
    function ProcessAlive: Boolean;
    procedure CreateController;
    procedure FreeController;
    procedure ReleaseController;
    procedure FreeBreakpointHandles;
    procedure ApplyBreakpoints(AIndex: Integer);
    function BreakpointStates(AIndex: Integer): TTyDebugBreakpointSet;
    function BreakpointIndex(const AFileName: string): Integer;
    function ConditionHolds(const ACondition: string;
      out AReason: string): Boolean;
    function PassesBreakpoint(AFileIndex, ALineIndex: Integer): Boolean;
    function TryAssign(AThread: TDbgThread; AFrame: Integer;
      const AAssignment: TTyDebugAssignment; out AReason: string): Boolean;
    function TryEvaluate(AThread: TDbgThread; AFrame: Integer;
      const AExpression: string; out AValue: TTyDebugValue;
      out AReason: string): Boolean;
    procedure AnswerLines(const ARequest: TTyDebugRequest; ADone: Boolean;
      const ALines: TTyDebugLines; const AReason: string);
    function AssignFor(const AExpression, AText: string; AFrame: Integer;
      out AReason: string): Boolean;
    procedure FollowCalls;
    function HasBook(const ARequest: TTyDebugRequest): Boolean;
    function HasThread(const ARequest: TTyDebugRequest;
      out AThread: TDbgThread): Boolean;
    function DescribeThread(AThread: TDbgThread): TTyDebugThread;
    procedure HandleThreads(const ARequest: TTyDebugRequest);
    function TryMove(AThread: TDbgThread; const AMove: TTyDebugMove;
      out AReason: string): Boolean;
    procedure HandleMoveTo(const ARequest: TTyDebugRequest);
    procedure DropLandings;
    procedure AddLanding(const ALanding: TTyLanding);
    procedure NotePending;
    function NameOfFrame(AEntry: TDbgCallstackEntry): string;
    procedure EnterFinally(ATarget: TDBGPtr);
    procedure FollowStep(AVerb: TTyDebugVerb);
    procedure SetLandings(AThread: TDbgThread; AVerb: TTyDebugVerb);
    function TryLanding(ABreakpoint: TFpDbgBreakpoint;
      out AContinue: Boolean): Boolean;
    procedure BeginStep(AThread: TDbgThread; AVerb: TTyDebugVerb);
    procedure LeaveRoutine(AThread: TDbgThread);
    function HasJustBegun(AThread: TDbgThread; AEntry: TDBGPtr): Boolean;
    function IsAtException(AThread: TDbgThread): Boolean;
    function IsOutdated(const ARequest: TTyDebugRequest): Boolean;
    function RoutineAt(AAddress: TDBGPtr; out AHasLine: Boolean): TDBGPtr;
    procedure HandlePlaces(const ARequest: TTyDebugRequest);
    procedure HandleDeclared(const ARequest: TTyDebugRequest);
    procedure HandleOpen(const ARequest: TTyDebugRequest);
    function IsIgnoredException(AObject: TDBGPtr;
      AContext: TFpDbgLocationContext;
      AClassMap: TFpDwarfFreePascalSymbolClassMap): Boolean;
    procedure DropRunTo;
    procedure StartRunTo;
    procedure HandleExceptions(const ARequest: TTyDebugRequest);
    procedure HandleRunTo(const ARequest: TTyDebugRequest);
    procedure HandleSetValue(const ARequest: TTyDebugRequest);
    function TryUserBreakpoint(ABreakpoint: TFpDbgBreakpoint;
      out AFileIndex, ALineIndex: Integer): Boolean;
    procedure HandleLaunch(const ARequest: TTyDebugRequest);
    procedure HandleBreakpoints(const ARequest: TTyDebugRequest);
    procedure HandleResume(const ARequest: TTyDebugRequest);
    function LeavesForeignCode(AThread: TDbgThread): Boolean;
    procedure HandleStack(const ARequest: TTyDebugRequest);
    procedure HandleVariables(const ARequest: TTyDebugRequest);
    procedure HandleEvaluate(const ARequest: TTyDebugRequest);
    procedure HandleTerminate(const ARequest: TTyDebugRequest);
    procedure RunUntilStop;
    procedure ReportHits;
    procedure ReportStop;
    function DecodePascalException: Boolean;
    function StopThread: TDbgThread;
    procedure LocateStop(AAddress: TDBGPtr);
    procedure DoCreateProcess(var AContinue: Boolean);
    procedure DoHitBreakpoint(var AContinue: Boolean;
      const ABreakpoint: TFpDbgBreakpoint; AnEventType: TFPDEvent;
      AMoreHitEventsPending: Boolean);
    procedure DoException(var AContinue: Boolean;
      const AExceptionClass, AExceptionMessage: string);
    procedure DoProcessExit(AExitCode: DWord);
  protected
    procedure Execute; override;
  public
    constructor Create(const ASessionId: string; AWriter: TTyDebugWriter);
    destructor Destroy; override;
    procedure Submit(const ARequest: TTyDebugRequest);
    procedure Shutdown;
  end;

function DebuggerBackendName: string;

implementation

resourcestring
  EngineRunning = 'the program is running; pause it first.';
  EngineOvertaken = 'the program goes on.';
  EngineNoProgram = 'no program is being debugged.';
  EngineAlreadyDebugging = 'a program is already being debugged.';
  EngineLaunchFailed = 'the program could not be started: ';
  EngineProgramMissingFormat = 'the program %s does not exist.';
  EngineLaunched = 'the program started.';
  EnginePausing = 'the program is being paused.';
  EngineAlreadyStopped = 'the program is already stopped.';
  EngineResumed = 'the program runs.';
  EngineNoScope = 'frame %d has no debug information. Project Options, ' +
    'Debugging, Write debug information turns it on.';
  EngineExited = 'the debug adapter exited.';
  EngineThreadGone = 'this thread has ended.';
  EngineMoved = 'the program goes on from there.';
  EngineMoveException = 'an exception has just left this routine.';
  EngineMoveForeign = 'the thread is not in a line of the program now.';
  EngineMoveOutsideFormat = 'line %d is not in the routine the program ' +
    'is in.';
  EngineMoveBegin = 'the beginning of a routine has already been run. ' +
    'Choose its first statement.';
  EngineMoveHandler = 'the way leads into or out of an except block, ' +
    'whose exception belongs to it.';
  EngineMoveTry = 'the way leads into or out of a try block, and a 32-bit ' +
    'program would break at its next exception.';
  EngineConditionFormat = 'the condition "%s" cannot be used: %s';
  EngineNotBoolean = 'it is not a Boolean.';
  EngineNoCodeFormat = 'line %d has no code.';
  EngineNotAssignable = 'a value of this type cannot be changed.';
  EngineBadValueFormat = '"%s" is no value for it.';
  EngineNotWritten = 'the value could not be written.';
  EngineNotWrittenFormat = '"%s" could not be written: %s';
  EngineProgramExitedFormat = 'the program exited with code %d.';
  EngineStoppedFormat = 'the program stopped: %s.';

type
  PTyDebugRequest = ^TTyDebugRequest;

  TTyClassNames = class(TFpSymbolDwarfFreePascalTypeStructure)
  public
    class function OfInstance(AObject: TDBGPtr;
      AContext: TFpDbgLocationContext; out AName: string;
      AParent: Integer): Boolean;
  end;

const
  FpcVersionWithParentReference = $030200;
  FurthestPlace = 2000;
  MostFollowed = 8;
  ValueVerbs = [dbgStack, dbgVariables, dbgEvaluate, dbgOpen, dbgRead,
    dbgThreads, dbgPlaces];
  GoingOnVerbs = [dbgContinue, dbgStepOver, dbgStepInto, dbgStepOut,
    dbgRunTo, dbgTerminate, dbgMoveTo];

class function TTyClassNames.OfInstance(AObject: TDBGPtr;
  AContext: TFpDbgLocationContext; out AName: string;
  AParent: Integer): Boolean;
var
  Error: TFpError;
begin
  AName := '';
  Result := GetInstanceClassNameFromPVmt(AObject, AContext,
    AContext.SizeOfAddress, @AName, nil, Error, AParent,
    FpcVersionWithParentReference);
end;

function DebuggerBackendName: string;
begin
  Result := TDbgController.ClassName;
end;

function WithoutZeros(const AText: string): string;
var
  Index: Integer;
begin
  Result := AText;
  Index := 1;
  while Index < Length(Result) - 1 do
    if (Result[Index] = '$') and (Result[Index + 1] = '0') and
      (Result[Index + 2] in ['0'..'9', 'A'..'F', 'a'..'f']) then
      Delete(Result, Index + 1, 1)
    else
      Inc(Index);
end;

function CutValue(const AText: string): string;
begin
  if Length(AText) <= DebugValueTextLimit then
    Result := AText
  else
    Result := Copy(AText, 1, DebugValueTextLimit) + DebugValueCutMarker;
end;

constructor TTyDebugWriter.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
end;

destructor TTyDebugWriter.Destroy;
begin
  FLock.Free;
  inherited Destroy;
end;

procedure TTyDebugWriter.Send(const AResponse: TTyDebugResponse);
begin
  FLock.Acquire;
  try
    if FBroken then
      Exit;
    try
      if TextRec(Output).CodePage <> CP_UTF8 then
        SetTextCodePage(Output, CP_UTF8);
      Write(TTyDebugProtocol.EncodeResponse(AResponse));
      Write(DebugProtocolLineTerminator);
      Flush(Output);
    except
      on EInOutError do
        FBroken := True;
    end;
  finally
    FLock.Release;
  end;
end;

function TTyEngineMemReader.GetDbgProcess: TDbgProcess;
begin
  Result := FController.CurrentProcess;
end;

constructor TTyFpDebugEngine.Create(const ASessionId: string;
  AWriter: TTyDebugWriter);
begin
  FSessionId := ASessionId;
  FWriter := AWriter;
  FExceptions.Stop := True;
  FQueue := TThreadList.Create;
  FWake := TEvent.Create(nil, False, False, '');
  FStateLock := TCriticalSection.Create;
  inherited Create(False);
end;

destructor TTyFpDebugEngine.Destroy;
var
  Index: Integer;
  List: TList;
begin
  ReleaseController;
  List := FQueue.LockList;
  try
    for Index := 0 to List.Count - 1 do
      Dispose(PTyDebugRequest(List[Index]));
    List.Clear;
  finally
    FQueue.UnlockList;
  end;
  FQueue.Free;
  FWake.Free;
  FStateLock.Free;
  inherited Destroy;
end;

function TTyFpDebugEngine.Answer(
  const ARequest: TTyDebugRequest): TTyDebugResponse;
begin
  Result := Default(TTyDebugResponse);
  Result.Outcome := dbgOk;
  Result.Correlation := ARequest.Correlation;
  Result.SessionId := FSessionId;
  Result.StopEpoch := FEpoch;
  Result.ProcessId := ARequest.ProcessId;
  Result.ThreadId := ARequest.ThreadId;
  Result.FrameId := ARequest.FrameId;
end;

procedure TTyFpDebugEngine.Refuse(const ARequest: TTyDebugRequest;
  const AReason: string);
var
  Response: TTyDebugResponse;
begin
  Response := Answer(ARequest);
  Response.Outcome := dbgProtocolError;
  Response.Reason := AReason;
  FWriter.Send(Response);
end;

procedure TTyFpDebugEngine.Submit(const ARequest: TTyDebugRequest);
var
  Queued: PTyDebugRequest;
  Response: TTyDebugResponse;
begin
  FStateLock.Acquire;
  try
    if FRunning then
      case ARequest.Verb of
        dbgPause:
          begin
            FPauseRequested := True;
            FController.Pause;
            Response := Answer(ARequest);
            Response.Reason := EnginePausing;
            FWriter.Send(Response);
            Exit;
          end;
        dbgTerminate, dbgBreakpoints, dbgExceptions:
          ;
      else
        begin
          Refuse(ARequest, EngineRunning);
          Exit;
        end;
      end;
    New(Queued);
    Queued^ := ARequest;
    FQueue.Add(Queued);
    if not FRunning and (ARequest.Verb = dbgTerminate) then
      FStopWanted := True;
    if FRunning then
      case ARequest.Verb of
        dbgTerminate:
          begin
            FTerminating := True;
            FController.Stop;
          end;
        dbgBreakpoints, dbgExceptions:
          begin
            FQuickPause := True;
            FController.Pause;
          end;
      end;
  finally
    FStateLock.Release;
  end;
  FWake.SetEvent;
end;

procedure TTyFpDebugEngine.Shutdown;
var
  Request: TTyDebugRequest;
begin
  Request := Default(TTyDebugRequest);
  Request.Verb := dbgTerminate;
  Submit(Request);
end;

function TTyFpDebugEngine.TakeRequest(out ARequest: TTyDebugRequest): Boolean;
var
  List: TList;
begin
  List := FQueue.LockList;
  try
    Result := List.Count > 0;
    if Result then
    begin
      ARequest := PTyDebugRequest(List[0])^;
      Dispose(PTyDebugRequest(List[0]));
      List.Delete(0);
    end;
  finally
    FQueue.UnlockList;
  end;
end;

function TTyFpDebugEngine.GoesOnSoon: Boolean;
var
  Index: Integer;
  List: TList;
begin
  Result := False;
  List := FQueue.LockList;
  try
    for Index := 0 to List.Count - 1 do
      if PTyDebugRequest(List[Index])^.Verb in GoingOnVerbs then
        Exit(True);
  finally
    FQueue.UnlockList;
  end;
end;

function TTyFpDebugEngine.TakeBreakpointRequest(
  out ARequest: TTyDebugRequest): Boolean;
var
  Index: Integer;
  List: TList;
begin
  Result := False;
  List := FQueue.LockList;
  try
    for Index := 0 to List.Count - 1 do
      if PTyDebugRequest(List[Index])^.Verb in [dbgBreakpoints,
        dbgExceptions] then
      begin
        ARequest := PTyDebugRequest(List[Index])^;
        Dispose(PTyDebugRequest(List[Index]));
        List.Delete(Index);
        Exit(True);
      end;
  finally
    FQueue.UnlockList;
  end;
end;

procedure TTyFpDebugEngine.Execute;
var
  Request: TTyDebugRequest;
begin
  try
    while not Terminated do
    begin
      FWake.WaitFor(INFINITE);
      while TakeRequest(Request) do
      begin
        try
          if (Request.Verb in ValueVerbs) and GoesOnSoon then
            Refuse(Request, EngineOvertaken)
          else
            Handle(Request);
        except
          on E: Exception do
            Refuse(Request, E.ClassName + ': ' + E.Message);
        end;
        if Request.Verb = dbgTerminate then
        begin
          Terminate;
          Break;
        end;
      end;
    end;
  finally
    FreeController;
  end;
end;

function TTyFpDebugEngine.IsOutdated(
  const ARequest: TTyDebugRequest): Boolean;
begin
  Result := (ARequest.StopEpoch <> 0) and (ARequest.StopEpoch <> FEpoch);
end;

procedure TTyFpDebugEngine.Handle(const ARequest: TTyDebugRequest);
var
  Response: TTyDebugResponse;
begin
  if (ARequest.Verb in [dbgMoveTo, dbgSetValue]) and IsOutdated(ARequest)
    then
  begin
    Refuse(ARequest, EngineOvertaken);
    Exit;
  end;
  case ARequest.Verb of
    dbgLaunch:
      HandleLaunch(ARequest);
    dbgBreakpoints:
      HandleBreakpoints(ARequest);
    dbgContinue, dbgStepOver, dbgStepInto, dbgStepOut:
      HandleResume(ARequest);
    dbgStack:
      HandleStack(ARequest);
    dbgThreads:
      HandleThreads(ARequest);
    dbgMoveTo:
      HandleMoveTo(ARequest);
    dbgPlaces:
      HandlePlaces(ARequest);
    dbgVariables:
      HandleVariables(ARequest);
    dbgEvaluate:
      HandleEvaluate(ARequest);
    dbgRunTo:
      HandleRunTo(ARequest);
    dbgSetValue:
      HandleSetValue(ARequest);
    dbgExceptions:
      HandleExceptions(ARequest);
    dbgOpen, dbgRead:
      HandleOpen(ARequest);
    dbgDeclared:
      HandleDeclared(ARequest);
    dbgTerminate:
      HandleTerminate(ARequest);
    dbgPause:
      begin
        Response := Answer(ARequest);
        if ProcessAlive then
          Response.Reason := EngineAlreadyStopped
        else
          Response.Reason := EngineNoProgram;
        FWriter.Send(Response);
      end;
  else
    Refuse(ARequest, 'the debug verb "' + DebugVerbName(ARequest.Verb) +
      '" is not supported by the debugger backend.');
  end;
end;

function TTyFpDebugEngine.ProcessAlive: Boolean;
begin
  Result := Assigned(FController) and (FController.MainProcess <> nil);
end;

procedure TTyFpDebugEngine.CreateController;
begin
  FMemReader := TTyEngineMemReader.Create;
  FMemModel := TFpDbgMemModel.Create;
  FMemConvertor := TFpDbgMemConvertorLittleEndian.Create;
  FMemManager := TFpDbgMemManager.Create(FMemReader, FMemConvertor,
    FMemModel);
  FController := TDbgController.Create(FMemManager, FMemModel);
  FMemReader.FController := FController;
  FController.OnCreateProcessEvent := @DoCreateProcess;
  FController.OnHitBreakpointEvent := @DoHitBreakpoint;
  FController.OnExceptionEvent := @DoException;
  FController.OnProcessExitEvent := @DoProcessExit;
end;

procedure TTyFpDebugEngine.FreeController;
begin
  if not Assigned(FController) then
    Exit;
  if ProcessAlive then
  begin
    FTerminating := True;
    FController.Stop;
    while ProcessAlive do
      RunUntilStop;
  end;
  ReleaseController;
end;

procedure TTyFpDebugEngine.ReleaseController;
begin
  FreeBreakpointHandles;
  FreeAndNil(FChanges);
  FreeAndNil(FBook);
  FreeAndNil(FLandings);
  FreeAndNil(FStacks);
  FreeAndNil(FController);
  FreeAndNil(FMemManager);
  FreeAndNil(FMemConvertor);
  FreeAndNil(FMemModel);
  FreeAndNil(FMemReader);
end;

procedure TTyFpDebugEngine.FreeBreakpointHandles;
var
  FileIndex, LineIndex: Integer;
begin
  for FileIndex := 0 to High(FBreakpoints) do
  begin
    for LineIndex := 0 to High(FBreakpoints[FileIndex].Handles) do
      FreeAndNil(FBreakpoints[FileIndex].Handles[LineIndex]);
    SetLength(FBreakpoints[FileIndex].Handles, 0);
  end;
  FreeAndNil(FRaiseBreakpoint);
  FreeAndNil(FRunToBreakpoint);
end;

function TTyFpDebugEngine.BreakpointIndex(const AFileName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FBreakpoints) do
    if SameFileName(FBreakpoints[Index].FileName, AFileName) then
      Exit(Index);
  Result := -1;
end;

procedure TTyFpDebugEngine.ApplyBreakpoints(AIndex: Integer);
var
  LineIndex: Integer;
  Process: TDbgProcess;
begin
  for LineIndex := 0 to High(FBreakpoints[AIndex].Handles) do
    if Assigned(FBreakpoints[AIndex].Handles[LineIndex]) then
    begin
      if ProcessAlive then
        FController.CurrentProcess.RemoveBreak(
          FBreakpoints[AIndex].Handles[LineIndex]);
      FreeAndNil(FBreakpoints[AIndex].Handles[LineIndex]);
    end;
  SetLength(FBreakpoints[AIndex].Handles, Length(FBreakpoints[AIndex].Lines));
  if not ProcessAlive then
    Exit;
  Process := FController.CurrentProcess;
  for LineIndex := 0 to High(FBreakpoints[AIndex].Lines) do
    FBreakpoints[AIndex].Handles[LineIndex] := Process.AddBreak(
      FBreakpoints[AIndex].FileName,
      FBreakpoints[AIndex].Lines[LineIndex].Line);
end;

function TTyFpDebugEngine.BreakpointStates(
  AIndex: Integer): TTyDebugBreakpointSet;
var
  LineIndex: Integer;
begin
  Result := Default(TTyDebugBreakpointSet);
  Result.FileName := FBreakpoints[AIndex].FileName;
  SetLength(Result.Lines, Length(FBreakpoints[AIndex].Lines));
  for LineIndex := 0 to High(Result.Lines) do
  begin
    Result.Lines[LineIndex].Line := FBreakpoints[AIndex].Lines[
      LineIndex].Line;
    Result.Lines[LineIndex].State := dbsPending;
    if LineIndex <= High(FBreakpoints[AIndex].Hits) then
      Result.Lines[LineIndex].Hits := FBreakpoints[AIndex].Hits[LineIndex];
    if (LineIndex <= High(FBreakpoints[AIndex].Handles)) and
      Assigned(FBreakpoints[AIndex].Handles[LineIndex]) then
      case FBreakpoints[AIndex].Handles[LineIndex].State of
        bksOk: Result.Lines[LineIndex].State := dbsVerified;
        bksFailed: Result.Lines[LineIndex].State := dbsFailed;
      end;
  end;
end;

function TTyFpDebugEngine.TryUserBreakpoint(ABreakpoint: TFpDbgBreakpoint;
  out AFileIndex, ALineIndex: Integer): Boolean;
var
  FileIndex, LineIndex: Integer;
begin
  Result := False;
  AFileIndex := -1;
  ALineIndex := -1;
  if not Assigned(ABreakpoint) then
    Exit;
  for FileIndex := 0 to High(FBreakpoints) do
    for LineIndex := 0 to High(FBreakpoints[FileIndex].Handles) do
      if FBreakpoints[FileIndex].Handles[LineIndex] = ABreakpoint then
      begin
        AFileIndex := FileIndex;
        ALineIndex := LineIndex;
        Exit(True);
      end;
end;

function TTyFpDebugEngine.ConditionHolds(const ACondition: string;
  out AReason: string): Boolean;
var
  Expression: TFpPascalExpression;
  Scope: TFpDbgSymbolScope;
  Value: TFpValue;
begin
  AReason := '';
  Result := True;
  Scope := FController.CurrentProcess.FindSymbolScope(
    FController.CurrentThread.ID, 0);
  if Scope = nil then
  begin
    AReason := Format(EngineConditionFormat, [ACondition,
      Format(EngineNoScope, [0])]);
    Exit;
  end;
  Expression := TFpPascalExpression.Create(ACondition, Scope, True);
  try
    Expression.Parse;
    Value := Expression.ResultValue;
    if not Expression.Valid or (Value = nil) then
      AReason := ErrorHandler.ErrorAsString(Expression.Error)
    else if not (svfBoolean in Value.FieldFlags) then
      AReason := EngineNotBoolean
    else
      Result := Value.AsBool;
    if (AReason = '') and (Value <> nil) and IsError(Value.LastError) then
      AReason := ErrorHandler.ErrorAsString(Value.LastError);
  finally
    Expression.Free;
    Scope.ReleaseReference;
  end;
  if AReason <> '' then
  begin
    Result := True;
    AReason := Format(EngineConditionFormat, [ACondition, AReason]);
  end;
end;

function TTyFpDebugEngine.PassesBreakpoint(AFileIndex,
  ALineIndex: Integer): Boolean;
var
  Reason: string;
begin
  Result := False;
  with FBreakpoints[AFileIndex] do
  begin
    if (Lines[ALineIndex].Condition <> '') and
      not ConditionHolds(Lines[ALineIndex].Condition, Reason) then
      Exit(True);
    if (Lines[ALineIndex].Condition <> '') and (Reason <> '') then
    begin
      FStop.ExceptionText := Reason;
      Exit;
    end;
    Inc(Hits[ALineIndex]);
    Result := Hits[ALineIndex] <= Lines[ALineIndex].PassCount;
  end;
end;

procedure TTyFpDebugEngine.HandleLaunch(const ARequest: TTyDebugRequest);
var
  Index, Mark: Integer;
  Launch: TTyDebugLaunch;
  Reason: string;
  Response: TTyDebugResponse;
begin
  if ProcessAlive then
  begin
    Refuse(ARequest, EngineAlreadyDebugging);
    Exit;
  end;
  if not DecodeDebugLaunch(ARequest.Payload, Launch, Reason) then
  begin
    Refuse(ARequest, Reason);
    Exit;
  end;
  if not FileExists(Launch.ExecutablePath) then
  begin
    Refuse(ARequest, Format(EngineProgramMissingFormat,
      [Launch.ExecutablePath]));
    Exit;
  end;
  FreeController;
  CreateController;
  for Index := 0 to High(FBreakpoints) do
    for Mark := 0 to High(FBreakpoints[Index].Hits) do
      FBreakpoints[Index].Hits[Mark] := 0;
  FExited := False;
  FExitCode := 0;
  FController.ExecutableFilename := Launch.ExecutablePath;
  FController.Params.Clear;
  for Index := 0 to High(Launch.Arguments) do
    FController.Params.Add(Launch.Arguments[Index]);
  FController.WorkingDirectory := Launch.WorkingDirectory;
  FController.Environment.Clear;
  if Length(Launch.Environment) > 0 then
    for Index := 1 to GetEnvironmentVariableCount do
      FController.Environment.Add(string(GetEnvironmentString(Index)));
  for Index := 0 to High(Launch.Environment) do
  begin
    Mark := Pos('=', Launch.Environment[Index]);
    if Mark > 1 then
      FController.Environment.Values[Copy(Launch.Environment[Index], 1,
        Mark - 1)] := Copy(Launch.Environment[Index], Mark + 1,
        Length(Launch.Environment[Index]));
  end;
  FController.CurrentProcess.Config.StdInRedirFile := 'NUL';
  if Launch.OutputPath <> '' then
  begin
    FController.CurrentProcess.Config.StdOutRedirFile := Launch.OutputPath;
    FController.CurrentProcess.Config.FileOverwriteStdOut := True;
    FController.CurrentProcess.Config.StdErrRedirFile :=
      Launch.OutputPath + '.err';
    FController.CurrentProcess.Config.FileOverwriteStdErr := True;
  end
  else
  begin
    FController.CurrentProcess.Config.StdOutRedirFile := 'NUL';
    FController.CurrentProcess.Config.StdErrRedirFile := 'NUL';
  end;
  if not FController.Run then
  begin
    Refuse(ARequest, EngineLaunchFailed +
      ErrorHandler.ErrorAsString(FController.LastError));
    FreeController;
    Exit;
  end;
  Response := Answer(ARequest);
  Response.ProcessId := FController.CurrentProcess.ProcessID;
  Response.Reason := EngineLaunched;
  FWriter.Send(Response);
  RunUntilStop;
  ReportStop;
end;

procedure TTyFpDebugEngine.HandleBreakpoints(const ARequest: TTyDebugRequest);
var
  At, Known, LineIndex: Integer;
  Hits: array of Integer;
  Reason: string;
  Requested, States: TTyDebugBreakpointSet;
  Response: TTyDebugResponse;
begin
  if not DecodeDebugBreakpointSet(ARequest.Payload, Requested, Reason) then
  begin
    Refuse(ARequest, Reason);
    Exit;
  end;
  At := BreakpointIndex(Requested.FileName);
  if At < 0 then
  begin
    At := Length(FBreakpoints);
    SetLength(FBreakpoints, At + 1);
    FBreakpoints[At].FileName := Requested.FileName;
  end;
  Hits := nil;
  SetLength(Hits, Length(Requested.Lines));
  for LineIndex := 0 to High(Requested.Lines) do
    for Known := 0 to High(FBreakpoints[At].Lines) do
      if (FBreakpoints[At].Lines[Known].Line =
        Requested.Lines[LineIndex].Line) and
        (FBreakpoints[At].Lines[Known].Condition =
        Requested.Lines[LineIndex].Condition) and
        (FBreakpoints[At].Lines[Known].PassCount =
        Requested.Lines[LineIndex].PassCount) then
        Hits[LineIndex] := FBreakpoints[At].Hits[Known];
  FBreakpoints[At].Lines := Requested.Lines;
  FBreakpoints[At].Hits := Hits;
  FBreakpoints[At].Told := 0;
  for LineIndex := 0 to High(Hits) do
    Inc(FBreakpoints[At].Told, Hits[LineIndex]);
  ApplyBreakpoints(At);
  States := BreakpointStates(At);
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugBreakpointSet(States);
  FWriter.Send(Response);
end;

procedure TTyFpDebugEngine.HandleExceptions(
  const ARequest: TTyDebugRequest);
var
  Asked: TTyDebugExceptions;
  Reason: string;
begin
  if not DecodeDebugExceptions(ARequest.Payload, Asked, Reason) then
  begin
    Refuse(ARequest, Reason);
    Exit;
  end;
  FExceptions := Asked;
  FWriter.Send(Answer(ARequest));
end;

procedure TTyFpDebugEngine.DropRunTo;
begin
  if Assigned(FRunToBreakpoint) then
  begin
    if ProcessAlive then
      FController.CurrentProcess.RemoveBreak(FRunToBreakpoint);
    FreeAndNil(FRunToBreakpoint);
  end;
  FRunToFile := '';
  FRunToLine := 0;
end;

procedure TTyFpDebugEngine.HandleRunTo(const ARequest: TTyDebugRequest);
var
  Asked: TTyDebugBreakpointSet;
  Reason: string;
  Response: TTyDebugResponse;
begin
  if not DecodeDebugBreakpointSet(ARequest.Payload, Asked, Reason) or
    (Length(Asked.Lines) <> 1) then
  begin
    Refuse(ARequest, Reason);
    Exit;
  end;
  DropRunTo;
  if not ProcessAlive then
  begin
    FRunToFile := Asked.FileName;
    FRunToLine := Asked.Lines[0].Line;
    FWriter.Send(Answer(ARequest));
    Exit;
  end;
  FRunToBreakpoint := FController.CurrentProcess.AddBreak(Asked.FileName,
    Asked.Lines[0].Line);
  if not Assigned(FRunToBreakpoint) or
    (FRunToBreakpoint.State = bksFailed) then
  begin
    DropRunTo;
    Refuse(ARequest, Format(EngineNoCodeFormat, [Asked.Lines[0].Line]));
    Exit;
  end;
  if FStopThreadId <> 0 then
    FController.CurrentThreadId := FStopThreadId;
  Response := Answer(ARequest);
  Response.Reason := EngineResumed;
  FWriter.Send(Response);
  RunUntilStop;
  ReportStop;
end;

function TTyFpDebugEngine.LeavesForeignCode(
  AThread: TDbgThread): Boolean;
var
  Entry: TDbgCallstackEntry;
  Index: Integer;
begin
  Result := False;
  if IsAtException(AThread) then
    Exit;
  FStacks.Fill(AThread);
  for Index := 0 to AThread.CallStackEntryList.Count - 1 do
  begin
    Entry := AThread.CallStackEntryList[Index];
    if (Entry.Line <= 0) or (Entry.SourceFile = '') then
      Continue;
    Result := Index > 0;
    if Result then
      FController.InitializeCommand(TDbgControllerRunToCmd.Create(
        FController, [Entry.AnAddress]));
    Exit;
  end;
end;

procedure TTyFpDebugEngine.HandleResume(const ARequest: TTyDebugRequest);
var
  Response: TTyDebugResponse;
  Thread: TDbgThread;
begin
  if not HasThread(ARequest, Thread) then
    Exit;
  FController.CurrentThreadId := Thread.ID;
  try
    if ARequest.Verb <> dbgContinue then
      BeginStep(Thread, ARequest.Verb);
    Response := Answer(ARequest);
    Response.Reason := EngineResumed;
    FWriter.Send(Response);
    RunUntilStop;
    if ARequest.Verb <> dbgContinue then
      FollowStep(ARequest.Verb);
  finally
    DropLandings;
  end;
  ReportStop;
  if ARequest.Verb <> dbgContinue then
    FPendingEpoch := FEpoch;
end;

procedure TTyFpDebugEngine.BeginStep(AThread: TDbgThread;
  AVerb: TTyDebugVerb);
var
  Target: TDBGPtr;
begin
  SetLandings(AThread, AVerb);
  if IsAtException(AThread) or LeavesForeignCode(AThread) then
    Exit;
  if (AVerb <> dbgStepOut) and FLandings.CleanupAt(
    AThread.GetInstructionPointerRegisterValue, Target) and
    not FLandings.IsHidden(Target) then
    EnterFinally(Target)
  else
    case AVerb of
      dbgStepOver: FController.Next;
      dbgStepInto: FController.Step;
      dbgStepOut: LeaveRoutine(AThread);
    end;
end;

procedure TTyFpDebugEngine.LeaveRoutine(AThread: TDbgThread);
var
  Entry: TDbgCallstackEntry;
  Frame: TDBGPtr;
  Index: Integer;
begin
  if FStacks.OwnerOf(AThread.GetInstructionPointerRegisterValue) = 0 then
  begin
    FController.StepOut;
    Exit;
  end;
  FStacks.Fill(AThread);
  Frame := AThread.CallStackEntryList[0].FrameAdress;
  for Index := AThread.CallStackEntryList.Count - 1 downto 1 do
    if AThread.CallStackEntryList[Index].FrameAdress = Frame then
    begin
      if Index + 1 < AThread.CallStackEntryList.Count then
      begin
        Entry := AThread.CallStackEntryList[Index + 1];
        FController.InitializeCommand(TDbgControllerRunToCmd.Create(
          FController, [Entry.AnAddress]));
      end;
      Exit;
    end;
  FController.StepOut;
end;

procedure TTyFpDebugEngine.SetLandings(AThread: TDbgThread;
  AVerb: TTyDebugVerb);
var
  Landing: TTyLanding;
begin
  DropLandings;
  FLandingThreadId := AThread.ID;
  if FPendingEpoch <> FEpoch then
    FPending := Default(TTyLanding);
  if (FPending.Address <> 0) and (AVerb <> dbgStepOut) then
    AddLanding(FPending);
  if FLandings.Unwinder <> 0 then
    FUnwindBreak := FController.CurrentProcess.AddBreak(FLandings.Unwinder);
  for Landing in FLandings.Of_(AThread) do
    if (AVerb <> dbgStepOut) or not Landing.IsFinally or
      not Landing.IsOfInnermost then
      AddLanding(Landing);
end;

procedure TTyFpDebugEngine.AddLanding(const ALanding: TTyLanding);
var
  IsKnown: Boolean;
  Known: TTyLanding;
begin
  IsKnown := False;
  for Known in FLandingsSet do
    IsKnown := IsKnown or (Known.Address = ALanding.Address);
  SetLength(FLandingBreaks, Length(FLandingBreaks) + 1);
  FLandingBreaks[High(FLandingBreaks)] := nil;
  if not IsKnown then
    FLandingBreaks[High(FLandingBreaks)] :=
      FController.CurrentProcess.AddBreak(ALanding.Address);
  FLandingsSet := Concat(FLandingsSet, [ALanding]);
end;

procedure TTyFpDebugEngine.NotePending;
var
  Frame, Target: TDbgRegisterValue;
begin
  if FController.CurrentThread.ID <> FLandingThreadId then
    Exit;
  Frame := FController.CurrentThread.RegisterValueList.FindRegisterByName(
    'rbp');
  Target := FController.CurrentThread.RegisterValueList.FindRegisterByName(
    'rdx');
  if (Frame = nil) or (Target = nil) then
    Exit;
  FPending := Default(TTyLanding);
  FPending.Address := Target.NumValue;
  FPending.Frame := Frame.NumValue;
  AddLanding(FPending);
end;

function TTyFpDebugEngine.NameOfFrame(AEntry: TDbgCallstackEntry): string;
var
  Owner: TDBGPtr;
  Routine: TFpSymbol;
begin
  Result := AEntry.FunctionName;
  Owner := FStacks.OwnerOf(AEntry.AnAddress);
  if Owner = 0 then
    Exit;
  Routine := FController.CurrentProcess.FindProcSymbol(Owner);
  if Assigned(Routine) then
    Result := Routine.Name;
  Routine.ReleaseReference;
end;

procedure TTyFpDebugEngine.DropLandings;
var
  Index: Integer;
begin
  for Index := 0 to High(FLandingBreaks) do
    if Assigned(FLandingBreaks[Index]) then
    begin
      if ProcessAlive then
        FController.CurrentProcess.RemoveBreak(FLandingBreaks[Index]);
      FreeAndNil(FLandingBreaks[Index]);
    end;
  if Assigned(FUnwindBreak) then
  begin
    if ProcessAlive then
      FController.CurrentProcess.RemoveBreak(FUnwindBreak);
    FreeAndNil(FUnwindBreak);
  end;
  FLandingBreaks := nil;
  FLandingsSet := nil;
  FLanded := False;
  FLandedInFinally := False;
end;

function TTyFpDebugEngine.TryLanding(ABreakpoint: TFpDbgBreakpoint;
  out AContinue: Boolean): Boolean;
const
  BaseNames: array[Boolean] of string = ('ebp', 'rbp');
  FirstParameterNames: array[Boolean] of string = ('eax', 'rcx');
var
  Address: TDBGPtr;
  Index: Integer;
  IsWide: Boolean;
  Landing: TTyLanding;
  Name: string;
  Thread: TDbgThread;
  Value: TDbgRegisterValue;
begin
  AContinue := not FStopDecided;
  Result := Assigned(ABreakpoint) and (ABreakpoint = FUnwindBreak);
  if Result then
  begin
    NotePending;
    Exit;
  end;
  if ABreakpoint = nil then
    Exit;
  Address := 0;
  for Index := 0 to High(FLandingBreaks) do
    if FLandingBreaks[Index] = ABreakpoint then
      Address := FLandingsSet[Index].Address;
  Result := Address <> 0;
  Thread := FController.CurrentThread;
  if not Result or (Thread = nil) or (Thread.ID <> FLandingThreadId) then
    Exit;
  IsWide := FController.CurrentProcess.Mode = dm64;
  for Landing in FLandingsSet do
  begin
    if Landing.Address <> Address then
      Continue;
    Name := BaseNames[IsWide];
    if Landing.IsFinally then
      Name := FirstParameterNames[IsWide];
    Value := Thread.RegisterValueList.FindRegisterByName(Name);
    if (Value = nil) or (Value.NumValue <> Landing.Frame) then
      Continue;
    FLanded := True;
    FLandedInFinally := Landing.IsFinally;
    if (Landing.Address = FPending.Address) and
      (Landing.Frame = FPending.Frame) then
      FPending := Default(TTyLanding);
    if not FStopDecided then
      FStop.Reason := dsrStep;
    FStopDecided := True;
    AContinue := False;
    Exit;
  end;
end;

procedure TTyFpDebugEngine.EnterFinally(ATarget: TDBGPtr);
begin
  FLanded := True;
  FLandedInFinally := True;
  FController.InitializeCommand(TDbgControllerRunToCmd.Create(FController,
    [ATarget]));
end;

procedure TTyFpDebugEngine.FollowStep(AVerb: TTyDebugVerb);
var
  Count: Integer;
  HasLine: Boolean;
  Place, Target: TDBGPtr;
begin
  for Count := 1 to MostFollowed do
  begin
    if not ProcessAlive or (FStop.Reason <> dsrStep) then
      Exit;
    if FLandedInFinally then
    begin
      FLandedInFinally := False;
      FController.Next;
      RunUntilStop;
      Continue;
    end;
    if FLanded or (AVerb = dbgStepOut) then
      Exit;
    Place := FController.CurrentThread.GetInstructionPointerRegisterValue;
    RoutineAt(Place, HasLine);
    if FLandings.CleanupAt(Place, Target) then
    begin
      if FLandings.IsHidden(Target) then
        FController.Next
      else
        EnterFinally(Target);
    end
    else if FLandings.LeavesAt(Place) then
      FController.Next
    else if HasLine or not LeavesForeignCode(FController.CurrentThread) then
      Exit
    else
    begin
      RunUntilStop;
      if FLanded or not ProcessAlive or (FStop.Reason <> dsrStep) then
        Continue;
      FController.Next;
    end;
    RunUntilStop;
  end;
end;

function TTyFpDebugEngine.StopThread: TDbgThread;
begin
  Result := nil;
  if not ProcessAlive then
    Exit;
  if (FStopThreadId = 0) or
    not FController.CurrentProcess.GetThread(FStopThreadId, Result) then
    Result := FController.CurrentProcess.MainThread;
end;

function TTyFpDebugEngine.HasThread(const ARequest: TTyDebugRequest;
  out AThread: TDbgThread): Boolean;
begin
  AThread := StopThread;
  Result := Assigned(AThread);
  if not Result then
  begin
    Refuse(ARequest, EngineNoProgram);
    Exit;
  end;
  if ARequest.ThreadId = 0 then
    Exit;
  Result := (ARequest.ThreadId = Int64(Integer(ARequest.ThreadId))) and
    FController.CurrentProcess.GetThread(Integer(ARequest.ThreadId),
    AThread) and Assigned(AThread);
  if not Result then
    Refuse(ARequest, EngineThreadGone);
end;

function TTyFpDebugEngine.DescribeThread(
  AThread: TDbgThread): TTyDebugThread;
var
  ClassName_: string;
  Entry: TDbgCallstackEntry;
  Index: Integer;
begin
  Result := Default(TTyDebugThread);
  Result.Number := AThread.ID;
  Result.Name := AThread.Name;
  Result.IsMain := AThread = FController.CurrentProcess.MainThread;
  Result.IsStopped := AThread.ID = FStopThreadId;
  FStacks.Fill(AThread);
  for Index := 0 to AThread.CallStackEntryList.Count - 1 do
  begin
    Entry := AThread.CallStackEntryList[Index];
    if (Entry.Line <= 0) or (Entry.SourceFile = '') then
      Continue;
    if not Result.IsOwn then
    begin
      Result.IsOwn := True;
      Result.FunctionName := NameOfFrame(Entry);
      Result.FileName := Entry.SourceFile;
      Result.Line := Entry.Line;
    end;
    if Result.IsMain then
      Continue;
    ClassName_ := FBook.ThreadClassOf(AThread, Index);
    if ClassName_ <> '' then
      Result.ClassName_ := ClassName_;
  end;
end;

procedure TTyFpDebugEngine.HandleThreads(const ARequest: TTyDebugRequest);
var
  Response: TTyDebugResponse;
  Thread: TDbgThread;
  Threads: TTyDebugThreads;
begin
  if not HasBook(ARequest) then
    Exit;
  Threads := nil;
  for Thread in FController.CurrentProcess.ThreadMap do
    if Thread.ID <> FPauseThreadId then
      Threads := Concat(Threads, [DescribeThread(Thread)]);
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugThreads(Threads);
  FWriter.Send(Response);
end;

function TTyFpDebugEngine.RoutineAt(AAddress: TDBGPtr;
  out AHasLine: Boolean): TDBGPtr;
var
  Routine: TFpSymbol;
begin
  Result := 0;
  AHasLine := False;
  Routine := FController.CurrentProcess.FindProcSymbol(AAddress);
  if Routine = nil then
    Exit;
  AHasLine := (Routine.Line > 0) and (Routine.FileName <> '');
  if IsTargetNotNil(Routine.Address) then
    Result := Routine.Address.Address;
  Routine.ReleaseReference;
end;

procedure TTyFpDebugEngine.HandlePlaces(const ARequest: TTyDebugRequest);
var
  Address, First, Last: TDBGPtr;
  Addresses: TDBGPtrArray;
  HasLine, IsPlace: Boolean;
  Earliest, Line: Integer;
  Places: TTyDebugPlaces;
  Response: TTyDebugResponse;
  Routine: TFpSymbol;
  Thread: TDbgThread;
begin
  if not HasThread(ARequest, Thread) then
    Exit;
  Places := Default(TTyDebugPlaces);
  Places.IsNarrow := FController.CurrentProcess.Mode = dm32;
  Address := Thread.GetInstructionPointerRegisterValue;
  RoutineAt(Address, HasLine);
  if HasLine and not IsAtException(Thread) and
    FController.CurrentProcess.FindProcStartEndPC(Address, First, Last) then
  begin
    Routine := FController.CurrentProcess.FindProcSymbol(Address);
    try
      Earliest := Routine.Line - FurthestPlace;
      if Earliest < 1 then
        Earliest := 1;
      for Line := Earliest to Routine.Line + FurthestPlace do
      begin
        Addresses := nil;
        if not FController.CurrentProcess.GetLineAddresses(Routine.FileName,
          Line, Addresses) then
          Continue;
        IsPlace := False;
        for Address in Addresses do
          if (Address = First) and (FStacks.OwnerOf(First) = 0) then
          begin
            IsPlace := False;
            Break;
          end
          else
            IsPlace := IsPlace or (Address > First) and (Address < Last);
        if not IsPlace then
          Continue;
        SetLength(Places.Lines, Length(Places.Lines) + 1);
        Places.Lines[High(Places.Lines)] := Line;
      end;
    finally
      Routine.ReleaseReference;
    end;
  end;
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugPlaces(Places);
  FWriter.Send(Response);
end;

function TTyFpDebugEngine.TryMove(AThread: TDbgThread;
  const AMove: TTyDebugMove; out AReason: string): Boolean;
var
  Address, Entry, Target: TDBGPtr;
  Addresses: TDBGPtrArray;
  HasLine, IsBeginning: Boolean;
begin
  Result := False;
  AReason := EngineMoveException;
  if IsAtException(AThread) then
    Exit;
  AReason := EngineMoveForeign;
  Entry := RoutineAt(AThread.GetInstructionPointerRegisterValue, HasLine);
  if (Entry = 0) or not HasLine then
    Exit;
  Addresses := nil;
  AReason := Format(EngineNoCodeFormat, [AMove.Line]);
  if not FController.CurrentProcess.GetLineAddresses(AMove.FileName,
    AMove.Line, Addresses) or (Length(Addresses) = 0) then
    Exit;
  Target := 0;
  IsBeginning := False;
  for Address in Addresses do
    if RoutineAt(Address, HasLine) = Entry then
    begin
      IsBeginning := IsBeginning or (Address = Entry);
      if (Address <> Entry) and ((Target = 0) or (Address < Target)) then
        Target := Address;
    end;
  AReason := EngineMoveBegin;
  if IsBeginning and (FStacks.OwnerOf(Entry) = 0) then
    Exit;
  AReason := Format(EngineMoveOutsideFormat, [AMove.Line]);
  if Target = 0 then
    Exit;
  AReason := EngineMoveHandler;
  if AMove.CrossesHandler then
    Exit;
  AReason := EngineMoveTry;
  if AMove.CrossesTry and (FController.CurrentProcess.Mode = dm32) then
    Exit;
  if HasJustBegun(AThread, Entry) then
  begin
    FController.CurrentThreadId := AThread.ID;
    FController.Next;
    RunUntilStop;
    AReason := '';
    if not ProcessAlive or (FStop.Reason <> dsrStep) then
      Exit(True);
  end;
  AThread.SetInstructionPointerRegisterValue(Target);
  AThread.ClearCallStack;
  FStop := Default(TTyDebugStop);
  FStop.Reason := dsrMoved;
  AReason := '';
  Result := True;
end;

function TTyFpDebugEngine.IsAtException(AThread: TDbgThread): Boolean;
begin
  Result := (FStop.Reason = dsrException) and
    (AThread.ID = FStopThreadId);
end;

function TTyFpDebugEngine.HasJustBegun(AThread: TDbgThread;
  AEntry: TDBGPtr): Boolean;
var
  First, Last, Place, Target: TDBGPtr;
  Address: TDBGPtr;
  Addresses: TDBGPtrArray;
  Routine: TFpSymbol;
begin
  Place := AThread.GetInstructionPointerRegisterValue;
  Result := FStacks.OwnerOf(AEntry) = 0;
  if not Result or (Place = AEntry) then
    Exit;
  Result := False;
  Routine := FController.CurrentProcess.FindProcSymbol(AEntry);
  if Routine = nil then
    Exit;
  Addresses := nil;
  FController.CurrentProcess.GetLineAddresses(Routine.FileName, Routine.Line,
    Addresses);
  Routine.ReleaseReference;
  if FLandings.CleanupAt(Place, Target) or
    not FController.CurrentProcess.FindProcStartEndPC(AEntry, First, Last)
    then
    Exit;
  for Address in Addresses do
    Result := Result or (Address = Place) and (Address < Last);
end;

procedure TTyFpDebugEngine.HandleMoveTo(const ARequest: TTyDebugRequest);
var
  Move_: TTyDebugMove;
  Reason: string;
  Response: TTyDebugResponse;
  Thread: TDbgThread;
begin
  if not HasThread(ARequest, Thread) then
    Exit;
  if not DecodeDebugMove(ARequest.Payload, Move_, Reason) or
    not TryMove(Thread, Move_, Reason) then
  begin
    Refuse(ARequest, Reason);
    Exit;
  end;
  if FStop.Reason = dsrMoved then
  begin
    FController.CurrentThreadId := Thread.ID;
    if Assigned(FBook) then
      FBook.Forget;
    if FController.CurrentProcess.GlobalCache <> nil then
      FController.CurrentProcess.GlobalCache.Clear;
  end;
  Response := Answer(ARequest);
  Response.Reason := EngineMoved;
  FWriter.Send(Response);
  ReportStop;
end;

procedure TTyFpDebugEngine.HandleStack(const ARequest: TTyDebugRequest);
var
  Entry: TDbgCallstackEntry;
  Frames: TTyDebugFrames;
  Index: Integer;
  Printer: TFpPascalPrettyPrinter;
  Response: TTyDebugResponse;
  Thread: TDbgThread;
begin
  if not HasThread(ARequest, Thread) then
    Exit;
  FStacks.Fill(Thread);
  Printer := TFpPascalPrettyPrinter.Create(
    DBGPTRSIZE[FController.CurrentProcess.Mode]);
  try
    SetLength(Frames, Thread.CallStackEntryList.Count);
    for Index := 0 to Thread.CallStackEntryList.Count - 1 do
    begin
      Entry := Thread.CallStackEntryList[Index];
      Frames[Index].Index := Index;
      Frames[Index].FunctionName := NameOfFrame(Entry);
      if Frames[Index].FunctionName = Entry.FunctionName then
        Frames[Index].FunctionName := Entry.FunctionName + WithoutZeros(
          GetParamsAsString(Thread, Entry, FMemManager,
          DBGPTRSIZE[FController.CurrentProcess.Mode] * 8, Printer));
      Frames[Index].FileName := Entry.SourceFile;
      Frames[Index].Line := Entry.Line;
    end;
  finally
    Printer.Free;
  end;
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugFrames(Frames);
  FWriter.Send(Response);
end;

function TTyFpDebugEngine.HasBook(
  const ARequest: TTyDebugRequest): Boolean;
var
  Thread: TDbgThread;
begin
  Result := HasThread(ARequest, Thread);
  if not Result then
    Exit;
  if FBook = nil then
    FBook := TTyValueBook.Create(FController, FStacks, FMemReader,
      FMemModel, FMemConvertor);
  if FChanges = nil then
    FChanges := TTyValueChanges.Create(FController, FBook, @AssignFor);
  FBook.Use(Thread, StopThread);
end;

procedure TTyFpDebugEngine.AnswerLines(const ARequest: TTyDebugRequest;
  ADone: Boolean; const ALines: TTyDebugLines; const AReason: string);
var
  Response: TTyDebugResponse;
begin
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugLines(ALines);
  if not ADone then
  begin
    Response.Outcome := dbgProtocolError;
    Response.Reason := AReason;
  end;
  FWriter.Send(Response);
  FollowCalls;
end;

procedure TTyFpDebugEngine.FollowCalls;
var
  WillGoOn: Boolean;
begin
  if not FBook.Calls.HasEnded then
    Exit;
  FController.SendEvents(WillGoOn);
  if WillGoOn then
    RunUntilStop;
  ReportStop;
end;

procedure TTyFpDebugEngine.HandleVariables(const ARequest: TTyDebugRequest);
var
  Lines: TTyDebugLines;
begin
  if not HasBook(ARequest) then
    Exit;
  Lines := Default(TTyDebugLines);
  AnswerLines(ARequest, FBook.Locals(ARequest.FrameId, Lines.Lines), Lines,
    Format(EngineNoScope, [ARequest.FrameId]));
end;

procedure TTyFpDebugEngine.HandleOpen(const ARequest: TTyDebugRequest);
var
  IsDone: Boolean;
  Lines: TTyDebugLines;
  Opening: TTyDebugOpening;
  Reason: string;
begin
  if not HasBook(ARequest) then
    Exit;
  Lines := Default(TTyDebugLines);
  IsDone := DecodeDebugOpening(ARequest.Payload, Opening, Reason);
  if IsDone and (ARequest.Verb = dbgOpen) then
    IsDone := FBook.Open(Opening, Lines, Reason)
  else if IsDone then
    IsDone := FBook.Read(Opening, Lines, Reason);
  AnswerLines(ARequest, IsDone, Lines, Reason);
end;

procedure TTyFpDebugEngine.HandleDeclared(const ARequest: TTyDebugRequest);
var
  Declared: TTyDebugDeclarations;
  Reason: string;
begin
  if not HasBook(ARequest) then
    Exit;
  if not DecodeDebugDeclarations(ARequest.Payload, Declared, Reason) then
  begin
    Refuse(ARequest, Reason);
    Exit;
  end;
  FBook.Declare(Declared);
  FWriter.Send(Answer(ARequest));
end;

function TTyFpDebugEngine.TryEvaluate(AThread: TDbgThread; AFrame: Integer;
  const AExpression: string; out AValue: TTyDebugValue;
  out AReason: string): Boolean;
var
  Expression: TFpPascalExpression;
  Printer: TFpPascalPrettyPrinter;
  Scope: TFpDbgSymbolScope;
  Text, TypeName: string;
  Value: TFpValue;
begin
  Result := False;
  AReason := '';
  AValue := Default(TTyDebugValue);
  if AFrame > 0 then
    FStacks.Fill(AThread);
  Scope := FController.CurrentProcess.FindSymbolScope(AThread.ID, AFrame);
  Expression := TFpPascalExpression.Create(AExpression, Scope, True);
  try
    Expression.Parse;
    Value := Expression.ResultValue;
    if not Expression.Valid or (Value = nil) then
    begin
      AReason := ErrorHandler.ErrorAsString(Expression.Error);
      Exit;
    end;
    Printer := TFpPascalPrettyPrinter.Create(Scope.SizeOfAddress);
    try
      Printer.Context := Scope.LocationContext;
      if not Printer.PrintValue(Text, Value) then
        Text := '';
    finally
      Printer.Free;
    end;
    if IsError(Value.LastError) then
    begin
      AReason := ErrorHandler.ErrorAsString(Value.LastError);
      Exit;
    end;
    if not GetTypeName(TypeName, Value.TypeInfo) then
      TypeName := '';
    AValue.Value := CutValue(Text);
    AValue.TypeName := TypeName;
    Result := True;
  finally
    Expression.Free;
    Scope.ReleaseReference;
  end;
end;

procedure TTyFpDebugEngine.HandleEvaluate(const ARequest: TTyDebugRequest);
var
  IsDone: Boolean;
  Lines: TTyDebugLines;
  Question: TTyDebugQuestion;
  Reason: string;
begin
  if not HasBook(ARequest) then
    Exit;
  Lines := Default(TTyDebugLines);
  IsDone := DecodeDebugQuestion(ARequest.Payload, Question, Reason) and
    FBook.Evaluate(Question, ARequest.FrameId, Lines, Reason);
  AnswerLines(ARequest, IsDone, Lines, Reason);
end;

function UnquotedCharacter(const AText: string;
  out AValue: UnicodeString): Boolean;
var
  Code: Integer;
  Text: string;
begin
  Text := AText;
  if (Length(AText) >= 3) and (AText[1] = '''') and
    (AText[Length(AText)] = '''') then
    Text := Copy(AText, 2, Length(AText) - 2);
  if Text = '''''' then
    Text := '''';
  AValue := UTF8Decode(Text);
  if (Length(AText) > 1) and (AText[1] = '#') and
    TryStrToInt(Copy(AText, 2, MaxInt), Code) and (Code >= 0) and
    (Code <= High(Word)) then
    AValue := WideChar(Code);
  Result := Length(AValue) = 1;
end;

function IsByteCharacter(const AText: string;
  const ALetter: UnicodeString): Boolean;
begin
  Result := (Ord(ALetter[1]) < 128) or ((Copy(Trim(AText), 1, 1) = '#') and
    (Ord(ALetter[1]) <= High(Byte)));
end;

function SetParts(const AText: string): TStringArray;
var
  Index, Start: Integer;
  Quoted: Boolean;

  procedure Take(AStop: Integer);
  begin
    if Trim(Copy(AText, Start, AStop - Start)) <> '' then
      Result := Concat(Result, [Copy(AText, Start, AStop - Start)]);
    Start := AStop + 1;
  end;

begin
  Result := nil;
  Start := 1;
  Quoted := False;
  for Index := 1 to Length(AText) do
    if AText[Index] = '''' then
      Quoted := not Quoted
    else if (AText[Index] = ',') and not Quoted then
      Take(Index);
  Take(Length(AText) + 1);
end;

function TTyFpDebugEngine.TryAssign(AThread: TDbgThread; AFrame: Integer;
  const AAssignment: TTyDebugAssignment; out AReason: string): Boolean;
var
  Asked: TTyDebugValue;
  Expression: TFpPascalExpression;
  Scope: TFpDbgSymbolScope;
  Target: TFpValue;

  function WholeText: string;
  var
    Ignored: Int64;
    IgnoredToo: QWord;
  begin
    Result := Trim(AAssignment.Value);
    if not TryStrToInt64(Result, Ignored) and
      not TryStrToQWord(Result, IgnoredToo) and
      TryEvaluate(AThread, AFrame, Result, Asked, AReason) then
      Result := Asked.Value;
    AReason := '';
  end;

  function TryPlace(ALargest: Integer; out ASize: Integer): Boolean;
  var
    Size: TFpDbgValueSize;
  begin
    ASize := 0;
    Result := IsTargetAddr(Target.Address) and Target.GetSize(Size);
    if Result and ((Size.BitSize <> 0) or
      (Target.Address.BitOffset <> 0)) then
    begin
      AReason := EngineNotAssignable;
      Exit(False);
    end;
    Result := Result and (Size.Size > 0) and (Size.Size <= ALargest);
    if Result then
      ASize := Size.Size
    else
      AReason := EngineNotWritten;
  end;

  function WriteOrdinal(const AOrdinal: QWord): Boolean;
  var
    Size: Integer;
  begin
    if not IsTargetAddr(Target.Address) then
    begin
      Target.AsCardinal := AOrdinal;
      Exit(True);
    end;
    Result := TryPlace(SizeOf(AOrdinal), Size);
    if not Result then
      Exit;
    Result := FController.CurrentProcess.WriteData(Target.Address.Address,
      Size, AOrdinal);
    if not Result then
      AReason := EngineNotWritten;
  end;

  function Bits: Integer;
  var
    Size: TFpDbgValueSize;
  begin
    Result := 64;
    if Target.GetSize(Size) and (Size.Size > 0) and (Size.Size < 8) then
      Result := Size.Size * 8;
  end;

  function WriteWhole: Boolean;
  var
    Signed: Int64;
    Unsigned: QWord;
  begin
    if Target.Kind = skInteger then
    begin
      Result := TryStrToInt64(WholeText, Signed) and ((Bits = 64) or
        ((Signed >= -(Int64(1) shl (Bits - 1))) and
        (Signed < Int64(1) shl (Bits - 1))));
      if Result then
        Result := WriteOrdinal(QWord(Signed));
    end
    else
    begin
      Result := TryStrToQWord(WholeText, Unsigned) and ((Bits = 64) or
        (Unsigned < QWord(1) shl Bits));
      if Result then
        Result := WriteOrdinal(Unsigned);
    end;
  end;

  function TryOrdinal(AType: TFpSymbol; const AName: string;
    out AOrdinal: QWord): Boolean;
  var
    Index: Integer;
    Known: TFpSymbol;
  begin
    Result := False;
    AOrdinal := 0;
    if AType = nil then
      Exit;
    for Index := 0 to AType.NestedSymbolCount - 1 do
    begin
      Known := AType.NestedSymbol[Index];
      if Assigned(Known) and SameText(Known.Name, Trim(AName)) then
      begin
        AOrdinal := QWord(Known.OrdinalValue);
        Exit(True);
      end;
    end;
  end;

  function WriteEnumeration(const AName: string): Boolean;
  var
    Ordinal: QWord;
  begin
    Result := TryOrdinal(Target.TypeInfo, AName, Ordinal) and
      WriteOrdinal(Ordinal);
  end;

  function WriteCharacter: Boolean;
  var
    Letter: UnicodeString;
  begin
    Result := UnquotedCharacter(AAssignment.Value, Letter) and
      ((Bits > 8) or IsByteCharacter(AAssignment.Value, Letter)) and
      WriteOrdinal(Ord(Letter[1]));
  end;

  function TryPointer(const AText: string; out AAddress: QWord): Boolean;
  var
    Found: TFpValue;
    Given: TFpPascalExpression;
  begin
    AAddress := 0;
    Result := SameText(AText, 'nil') or TryStrToQWord(AText, AAddress);
    if Result then
      Exit;
    Given := TFpPascalExpression.Create(AText, Scope, True);
    try
      Given.Parse;
      Found := Given.ResultValue;
      Result := Given.Valid and Assigned(Found) and
        (Found.Kind in [skPointer, skAddress, skClass]);
      if Result then
        AAddress := Found.AsCardinal;
    finally
      Given.Free;
    end;
  end;

  function WritePointer: Boolean;
  var
    Address: QWord;
  begin
    Result := TryPointer(Trim(AAssignment.Value), Address) and
      WriteOrdinal(Address);
  end;

  function TryElement(const AText: string; out AOrdinal: QWord): Boolean;
  var
    Element: TFpSymbol;
    Letter: UnicodeString;
  begin
    AOrdinal := 0;
    Element := Target.TypeInfo.TypeInfo;
    if Element = nil then
      Exit(False);
    case Element.Kind of
      skInteger, skCardinal:
        Result := TryStrToQWord(AText, AOrdinal);
      skChar:
        begin
          Result := UnquotedCharacter(AText, Letter) and
            IsByteCharacter(AText, Letter);
          if Result then
            AOrdinal := Ord(Letter[1]);
        end;
    else
      Result := TryOrdinal(Element, AText, AOrdinal);
    end;
  end;

  function WriteSet(const AText: string): Boolean;
  var
    Bits: array[0..31] of Byte;
    First, Last, Ordinal: QWord;
    Mark, Size: Integer;
    Part: string;
  begin
    Result := (Length(AText) >= 2) and (AText[1] = '[') and
      (AText[Length(AText)] = ']') and (Target.TypeInfo <> nil) and
      TryPlace(SizeOf(Bits), Size);
    if not Result then
      Exit;
    FillChar(Bits, SizeOf(Bits), 0);
    for Part in SetParts(Copy(AText, 2, Length(AText) - 2)) do
    begin
      Mark := Pos('..', Part);
      if Mark = 0 then
        Mark := Length(Part) + 1;
      if not TryElement(Trim(Copy(Part, 1, Mark - 1)), First) then
        Exit(False);
      Last := First;
      if (Mark <= Length(Part)) and
        not TryElement(Trim(Copy(Part, Mark + 2, MaxInt)), Last) then
        Exit(False);
      if Last >= QWord(Size) * 8 then
        Exit(False);
      Ordinal := First;
      while Ordinal <= Last do
      begin
        Bits[Ordinal div 8] := Bits[Ordinal div 8] or
          (1 shl (Ordinal mod 8));
        Inc(Ordinal);
      end;
    end;
    Result := FController.CurrentProcess.WriteData(Target.Address.Address,
      Size, Bits);
  end;

  function WriteFloat: Boolean;
  var
    AsDouble: Double;
    AsSingle: Single;
    Format_: TFormatSettings;
    Size: Integer;
  begin
    Format_ := DefaultFormatSettings;
    Format_.DecimalSeparator := '.';
    Result := TryStrToFloat(Trim(AAssignment.Value), AsDouble, Format_);
    if not Result then
      Exit;
    if not TryPlace(SizeOf(Double), Size) then
      Exit(False);
    AsSingle := AsDouble;
    if Size = SizeOf(Double) then
      Result := FController.CurrentProcess.WriteData(Target.Address.Address,
        SizeOf(Double), AsDouble)
    else if Size = SizeOf(Single) then
      Result := FController.CurrentProcess.WriteData(Target.Address.Address,
        SizeOf(Single), AsSingle)
    else
    begin
      AReason := EngineNotAssignable;
      Exit(False);
    end;
    if not Result then
      AReason := EngineNotWritten;
  end;

var
  Text: string;
  TextPlace: TTyTextPlace;
begin
  Result := False;
  AReason := '';
  if AFrame > 0 then
    FStacks.Fill(AThread);
  Scope := FBook.ScopeOf(AFrame);
  Expression := TFpPascalExpression.Create(AAssignment.Expression, Scope,
    True);
  try
    Expression.Parse;
    Target := Expression.ResultValue;
    if not Expression.Valid or (Target = nil) then
    begin
      AReason := ErrorHandler.ErrorAsString(Expression.Error);
      Exit;
    end;
    Text := Trim(AAssignment.Value);
    TextPlace := FBook.Texts.PlaceOf(Target);
    case Target.Kind of
      skInteger, skCardinal:
        Result := WriteWhole;
      skPointer:
        if TextPlace.Kind = ttkNone then
          Result := WritePointer
        else
          Result := FBook.Texts.TryWrite(TextPlace,
            TypedText(AAssignment.Value), AReason);
      skBoolean:
        begin
          Result := SameText(Text, 'true') or SameText(Text, 'false');
          if Result then
            Result := WriteOrdinal(Ord(SameText(Text, 'true')));
        end;
      skChar:
        Result := WriteCharacter;
      skEnum:
        Result := WriteEnumeration(Text);
      skSet:
        Result := WriteSet(Text);
      skFloat:
        Result := WriteFloat;
    else
      begin
        AReason := EngineNotAssignable;
        if TextPlace.Kind <> ttkNone then
          Result := FBook.Texts.TryWrite(TextPlace,
            TypedText(AAssignment.Value), AReason);
      end;
    end;
    if Result and IsError(Target.LastError) then
    begin
      Result := False;
      AReason := Format(EngineNotWrittenFormat, [AAssignment.Value,
        ErrorHandler.ErrorAsString(Target.LastError)]);
    end
    else if not Result and (AReason = '') then
      AReason := Format(EngineBadValueFormat, [AAssignment.Value]);
  finally
    Expression.Free;
    Scope.ReleaseReference;
    if FController.CurrentProcess.GlobalCache <> nil then
      FController.CurrentProcess.GlobalCache.Clear;
  end;
end;

function TTyFpDebugEngine.AssignFor(const AExpression, AText: string;
  AFrame: Integer; out AReason: string): Boolean;
var
  Assignment: TTyDebugAssignment;
begin
  Assignment.Expression := AExpression;
  Assignment.Value := AText;
  Result := TryAssign(FChanging, AFrame, Assignment, AReason);
end;

procedure TTyFpDebugEngine.HandleSetValue(const ARequest: TTyDebugRequest);
var
  Assignment: TTyDebugAssignment;
  IsDone: Boolean;
  Lines: TTyDebugLines;
  Place, Reason: string;
  Question: TTyDebugQuestion;
  Response: TTyDebugResponse;
  Value: TTyDebugValue;
begin
  if not HasBook(ARequest) or not HasThread(ARequest, FChanging) then
    Exit;
  IsDone := DecodeDebugAssignment(ARequest.Payload, Assignment, Reason);
  if IsDone then
    case FChanges.Write(Assignment.Expression, Assignment.Value,
      ARequest.FrameId, Place, Reason) of
      twRefused:
        IsDone := False;
      twElsewhere:
        IsDone := AssignFor(Place, Assignment.Value, ARequest.FrameId,
          Reason);
      twNoProperty:
        IsDone := AssignFor(FBook.PlaceToWrite(Assignment.Expression,
          ARequest.FrameId), Assignment.Value, ARequest.FrameId, Reason);
    end;
  if FController.CurrentProcess.GlobalCache <> nil then
    FController.CurrentProcess.GlobalCache.Clear;
  Response := Answer(ARequest);
  if IsDone then
  begin
    Question := Default(TTyDebugQuestion);
    Question.Expression := Assignment.Expression;
    Question.Reads := True;
    Value := Default(TTyDebugValue);
    if FBook.Evaluate(Question, ARequest.FrameId, Lines, Reason) and
      (Length(Lines.Lines) > 0) then
    begin
      Value.Value := Lines.Lines[0].Value;
      Value.TypeName := Lines.Lines[0].TypeName;
    end;
    Response.Payload := EncodeDebugValue(Value);
  end
  else
  begin
    Response.Outcome := dbgProtocolError;
    Response.Reason := Reason;
  end;
  FWriter.Send(Response);
  FollowCalls;
end;

procedure TTyFpDebugEngine.HandleTerminate(const ARequest: TTyDebugRequest);
var
  Response: TTyDebugResponse;
begin
  if ProcessAlive then
  begin
    FTerminating := True;
    FController.Stop;
    while ProcessAlive do
      RunUntilStop;
    ReportStop;
  end;
  FreeController;
  Response := Answer(ARequest);
  Response.Reason := EngineExited;
  FWriter.Send(Response);
end;

procedure TTyFpDebugEngine.RunUntilStop;
var
  Continue_: Boolean;
begin
  if Assigned(FBook) then
    FBook.Forget;
  if Assigned(FStacks) then
    FStacks.Forget;
  FStop := Default(TTyDebugStop);
  FStopDecided := False;
  FStateLock.Acquire;
  try
    FRunning := True;
    if FStopWanted and not FTerminating and ProcessAlive then
    begin
      FTerminating := True;
      FController.Stop;
    end;
  finally
    FStateLock.Release;
  end;
  try
    repeat
      FController.ProcessLoop;
      FController.SendEvents(Continue_);
    until not Continue_;
  finally
    FStateLock.Acquire;
    try
      FRunning := False;
      FQuickPause := False;
      FPauseRequested := False;
    finally
      FStateLock.Release;
    end;
  end;
end;

procedure TTyFpDebugEngine.ReportHits;
var
  Count, Index, Total: Integer;
  Report: TTyDebugResponse;
begin
  for Index := 0 to High(FBreakpoints) do
  begin
    Total := 0;
    for Count in FBreakpoints[Index].Hits do
      Total := Total + Count;
    if Total = FBreakpoints[Index].Told then
      Continue;
    FBreakpoints[Index].Told := Total;
    Report := Default(TTyDebugResponse);
    Report.Outcome := dbgOk;
    Report.SessionId := FSessionId;
    Report.Event := dbeBreakpoints;
    Report.Payload := EncodeDebugBreakpointSet(BreakpointStates(Index));
    FWriter.Send(Report);
  end;
end;

procedure TTyFpDebugEngine.ReportStop;
var
  Response: TTyDebugResponse;
  Thread: TDbgThread;
begin
  Response := Default(TTyDebugResponse);
  Response.Outcome := dbgOk;
  Response.SessionId := FSessionId;
  ReportHits;
  if FExited or not ProcessAlive then
  begin
    FreeBreakpointHandles;
    Response.Event := dbeExited;
    Response.StopEpoch := FEpoch;
    Response.Reason := Format(EngineProgramExitedFormat, [FExitCode]);
    Response.Payload := EncodeDebugExitCode(FExitCode);
    FWriter.Send(Response);
    Exit;
  end;
  DropRunTo;
  Inc(FEpoch);
  Thread := FController.CurrentThread;
  FPauseThreadId := 0;
  if (FStop.Reason = dsrPause) and
    (Thread <> FController.CurrentProcess.MainThread) then
  begin
    FPauseThreadId := Thread.ID;
    Thread := FController.CurrentProcess.MainThread;
  end;
  FStopThreadId := Thread.ID;
  FStop.ThreadId := Thread.ID;
  if FStop.FileName = '' then
    LocateStop(Thread.GetInstructionPointerRegisterValue);
  Response.Event := dbeStopped;
  Response.StopEpoch := FEpoch;
  Response.ProcessId := FController.CurrentProcess.ProcessID;
  Response.ThreadId := Thread.ID;
  Response.Reason := Format(EngineStoppedFormat,
    [DebugStopReasonName(FStop.Reason)]);
  Response.Payload := EncodeDebugStop(FStop);
  FWriter.Send(Response);
end;

procedure TTyFpDebugEngine.LocateStop(AAddress: TDBGPtr);
var
  Symbol: TFpSymbol;
begin
  Symbol := FController.CurrentProcess.FindProcSymbol(AAddress);
  if Symbol = nil then
    Exit;
  try
    FStop.FileName := Symbol.FileName;
    FStop.Line := Symbol.Line;
    FStop.FunctionName := Symbol.Name;
  finally
    Symbol.ReleaseReference;
  end;
end;

function TTyFpDebugEngine.IsIgnoredException(AObject: TDBGPtr;
  AContext: TFpDbgLocationContext;
  AClassMap: TFpDwarfFreePascalSymbolClassMap): Boolean;
const
  DeepestClass = 50;
var
  Ignored, Name_: string;
  Level: Integer;
begin
  Result := False;
  if (AObject = 0) or not Assigned(AClassMap) or
    (Length(FExceptions.Ignored) = 0) then
    Exit;
  for Level := 0 to DeepestClass do
  begin
    Name_ := '';
    if not TTyClassNames.OfInstance(AObject, AContext, Name_, Level) or
      (Name_ = '') then
      Exit;
    for Ignored in FExceptions.Ignored do
      if SameText(Ignored, Name_) then
        Exit(True);
  end;
end;

function TTyFpDebugEngine.DecodePascalException: Boolean;
var
  ClassMap: TFpDwarfFreePascalSymbolClassMap;
  ClassName_, Message_: string;
  Context: TFpDbgLocationContext;
  Error: TFpError;
  ObjectSize: Int64;
  Length_, ObjectAddress, RaiseAddress, TextAddress: TDBGPtr;
  PointerSize: Integer;
  Process: TDbgProcess;
begin
  Process := FController.CurrentProcess;
  PointerSize := DBGPTRSIZE[Process.Mode];
  Context := FController.DefaultContext;
  if not Context.ReadUnsignedInt(Process.CallParamDefaultLocation(0),
    SizeVal(PointerSize), ObjectAddress) then
    ObjectAddress := 0;
  if not Context.ReadUnsignedInt(Process.CallParamDefaultLocation(1),
    SizeVal(PointerSize), RaiseAddress) then
    RaiseAddress := 0;
  ClassName_ := '';
  Message_ := '';
  ClassMap := TFpDwarfFreePascalSymbolClassMap.GetInstanceForDbgInfo(
    Process.DbgInfo);
  Result := not IsIgnoredException(ObjectAddress, Context, ClassMap);
  if not Result then
    Exit;
  if (ObjectAddress <> 0) and Assigned(ClassMap) then
  begin
    ClassMap.GetInstanceClassNameFromPVmt(ObjectAddress, Context,
      PointerSize, @ClassName_, nil, Error);
    if ClassMap.GetInstanceSizeFromPVmt(ObjectAddress, Context, PointerSize,
      ObjectSize, Error, -1) then
      if Process.ReadAddress(ObjectAddress + TDBGPtr(ObjectSize),
        TextAddress) and (TextAddress <> 0) and
        Process.ReadAddress(TextAddress - TDBGPtr(PointerSize), Length_)
        and (Length_ > 0) and (Length_ < 65536) then
      begin
        SetLength(Message_, Length_);
        Process.ReadData(TextAddress, Length_, Message_[1]);
      end;
  end;
  FStop.Reason := dsrException;
  FStop.ExceptionText := ClassName_ + ': ' + Message_;
  if RaiseAddress <> 0 then
    LocateStop(RaiseAddress);
end;

procedure TTyFpDebugEngine.DoCreateProcess(var AContinue: Boolean);
var
  Index: Integer;
  Report: TTyDebugResponse;
begin
  for Index := 0 to High(FBreakpoints) do
  begin
    ApplyBreakpoints(Index);
    Report := Default(TTyDebugResponse);
    Report.Outcome := dbgOk;
    Report.SessionId := FSessionId;
    Report.Event := dbeBreakpoints;
    Report.Payload := EncodeDebugBreakpointSet(BreakpointStates(Index));
    FWriter.Send(Report);
  end;
  FreeAndNil(FLandings);
  FreeAndNil(FStacks);
  FStacks := TTyStacks.Create(FController.CurrentProcess);
  FLandings := TTyLandings.Create(FController.CurrentProcess, FStacks);
  FLoaderBreaks := (SizeOf(Pointer) = 8) and
    (FController.CurrentProcess.Mode = dm32);
  FreeAndNil(FRaiseBreakpoint);
  FRaiseBreakpoint := FController.CurrentProcess.AddBreak(
    'FPC_RAISEEXCEPTION');
  if FRunToFile <> '' then
    StartRunTo;
  AContinue := True;
end;

procedure TTyFpDebugEngine.StartRunTo;
var
  Report: TTyDebugResponse;
begin
  FRunToBreakpoint := FController.CurrentProcess.AddBreak(FRunToFile,
    FRunToLine);
  if Assigned(FRunToBreakpoint) and
    (FRunToBreakpoint.State <> bksFailed) then
    Exit;
  Report := Default(TTyDebugResponse);
  Report.Outcome := dbgOk;
  Report.SessionId := FSessionId;
  Report.Event := dbeRunToFailed;
  Report.Reason := Format(EngineNoCodeFormat, [FRunToLine]);
  DropRunTo;
  FWriter.Send(Report);
end;

procedure TTyFpDebugEngine.DoHitBreakpoint(var AContinue: Boolean;
  const ABreakpoint: TFpDbgBreakpoint; AnEventType: TFPDEvent;
  AMoreHitEventsPending: Boolean);
var
  FileIndex, LineIndex: Integer;
  IsOurs: Boolean;
  Request: TTyDebugRequest;
begin
  if FTerminating then
  begin
    AContinue := True;
    Exit;
  end;
  if AnEventType = deInternalContinue then
  begin
    if FQuickPause then
    begin
      FQuickPause := False;
      while TakeBreakpointRequest(Request) do
        Handle(Request);
    end;
    if FPauseRequested then
    begin
      FPauseRequested := False;
      if not FStopDecided then
        FStop.Reason := dsrPause;
      FStopDecided := True;
    end;
    AContinue := not FStopDecided;
    Exit;
  end;
  if Assigned(ABreakpoint) and (ABreakpoint = FRaiseBreakpoint) then
  begin
    if FExceptions.Stop and DecodePascalException then
      FStopDecided := True;
    AContinue := not FStopDecided;
    Exit;
  end;
  if TryLanding(ABreakpoint, AContinue) then
    Exit;
  if Assigned(ABreakpoint) and (ABreakpoint = FRunToBreakpoint) then
  begin
    if not FStopDecided then
      FStop.Reason := dsrCursor;
    FStopDecided := True;
    AContinue := False;
    Exit;
  end;
  IsOurs := TryUserBreakpoint(ABreakpoint, FileIndex, LineIndex);
  if IsOurs and not FStopDecided and
    PassesBreakpoint(FileIndex, LineIndex) then
  begin
    AContinue := True;
    Exit;
  end;
  if FLoaderBreaks and not IsOurs and
    (AnEventType = deHardCodedBreakpoint) then
  begin
    FLoaderBreaks := False;
    AContinue := not FStopDecided;
    Exit;
  end;
  if IsOurs or (AnEventType = deHardCodedBreakpoint) then
  begin
    if not FStopDecided then
      FStop.Reason := dsrBreakpoint;
    FStopDecided := True;
    AContinue := False;
    Exit;
  end;
  if AnEventType = deFinishedStep then
  begin
    if not FStopDecided then
      FStop.Reason := dsrStep;
    FStopDecided := True;
    AContinue := False;
    Exit;
  end;
  AContinue := not FStopDecided;
end;

procedure TTyFpDebugEngine.DoException(var AContinue: Boolean;
  const AExceptionClass, AExceptionMessage: string);
begin
  if FTerminating or not FExceptions.Stop then
  begin
    AContinue := True;
    Exit;
  end;
  FStop.Reason := dsrException;
  FStop.ExceptionText := AExceptionClass + ': ' + AExceptionMessage;
  FStopDecided := True;
  AContinue := False;
end;

procedure TTyFpDebugEngine.DoProcessExit(AExitCode: DWord);
begin
  FExited := True;
  FExitCode := Integer(AExitCode);
end;

end.
