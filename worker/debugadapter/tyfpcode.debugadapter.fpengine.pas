unit tyfpcode.debugadapter.fpengine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SyncObjs,
  FpDbgClasses, FPDbgController, FpDbgInfo, FpDbgUtil, FpdMemoryTools,
  FpDbgDwarf, FpDbgDwarfFreePascal, FpPascalParser, FpPascalBuilder,
  FpErrorMessages, DbgIntfBaseTypes,
  tyfpcode.debug.protocol, tyfpcode.debug.payload;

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
    Lines: array of Integer;
    Handles: array of TFpDbgBreakpoint;
  end;

  TTyFpDebugEngine = class(TThread)
  private
    FBreakpoints: array of TTyFileBreakpoints;
    FController: TDbgController;
    FEpoch: Int64;
    FExitCode: Integer;
    FExited: Boolean;
    FMemConvertor: TFpDbgMemConvertorLittleEndian;
    FMemManager: TFpDbgMemManager;
    FMemModel: TFpDbgMemModel;
    FMemReader: TTyEngineMemReader;
    FQueue: TThreadList;
    FQuickPause: Boolean;
    FPauseRequested: Boolean;
    FRaiseBreakpoint: TFpDbgBreakpoint;
    FRunning: Boolean;
    FSessionId: string;
    FStateLock: TCriticalSection;
    FStop: TTyDebugStop;
    FStopDecided: Boolean;
    FStopThreadId: Integer;
    FTerminating: Boolean;
    FWake: TEvent;
    FWriter: TTyDebugWriter;
    function Answer(const ARequest: TTyDebugRequest): TTyDebugResponse;
    procedure Refuse(const ARequest: TTyDebugRequest; const AReason: string);
    function TakeRequest(out ARequest: TTyDebugRequest): Boolean;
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
    function IsUserBreakpoint(ABreakpoint: TFpDbgBreakpoint): Boolean;
    procedure HandleLaunch(const ARequest: TTyDebugRequest);
    procedure HandleBreakpoints(const ARequest: TTyDebugRequest);
    procedure HandleResume(const ARequest: TTyDebugRequest);
    procedure HandleStack(const ARequest: TTyDebugRequest);
    procedure HandleVariables(const ARequest: TTyDebugRequest);
    procedure HandleEvaluate(const ARequest: TTyDebugRequest);
    procedure HandleTerminate(const ARequest: TTyDebugRequest);
    procedure RunUntilStop;
    procedure ReportStop;
    procedure DecodePascalException;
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
  EngineNoProgram = 'no program is being debugged.';
  EngineAlreadyDebugging = 'a program is already being debugged.';
  EngineLaunchFailed = 'the program could not be started: ';
  EngineProgramMissingFormat = 'the program %s does not exist.';
  EngineLaunched = 'the program started.';
  EnginePausing = 'the program is being paused.';
  EngineAlreadyStopped = 'the program is already stopped.';
  EngineResumed = 'the program runs.';
  EngineNoScope = 'frame %d has no debug information.';
  EngineExited = 'the debug adapter exited.';
  EngineProgramExitedFormat = 'the program exited with code %d.';
  EngineStoppedFormat = 'the program stopped: %s.';

type
  PTyDebugRequest = ^TTyDebugRequest;

function DebuggerBackendName: string;
begin
  Result := TDbgController.ClassName;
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
        dbgTerminate, dbgBreakpoints:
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
    if FRunning then
      case ARequest.Verb of
        dbgTerminate:
          begin
            FTerminating := True;
            FController.Stop;
          end;
        dbgBreakpoints:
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
      if PTyDebugRequest(List[Index])^.Verb = dbgBreakpoints then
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

procedure TTyFpDebugEngine.Handle(const ARequest: TTyDebugRequest);
var
  Response: TTyDebugResponse;
begin
  case ARequest.Verb of
    dbgLaunch:
      HandleLaunch(ARequest);
    dbgBreakpoints:
      HandleBreakpoints(ARequest);
    dbgContinue, dbgStepOver, dbgStepInto, dbgStepOut:
      HandleResume(ARequest);
    dbgStack:
      HandleStack(ARequest);
    dbgVariables:
      HandleVariables(ARequest);
    dbgEvaluate:
      HandleEvaluate(ARequest);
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
      FBreakpoints[AIndex].FileName, FBreakpoints[AIndex].Lines[LineIndex]);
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
    Result.Lines[LineIndex].Line := FBreakpoints[AIndex].Lines[LineIndex];
    Result.Lines[LineIndex].State := dbsPending;
    if (LineIndex <= High(FBreakpoints[AIndex].Handles)) and
      Assigned(FBreakpoints[AIndex].Handles[LineIndex]) then
      case FBreakpoints[AIndex].Handles[LineIndex].State of
        bksOk: Result.Lines[LineIndex].State := dbsVerified;
        bksFailed: Result.Lines[LineIndex].State := dbsFailed;
      end;
  end;
end;

function TTyFpDebugEngine.IsUserBreakpoint(
  ABreakpoint: TFpDbgBreakpoint): Boolean;
var
  FileIndex, LineIndex: Integer;
begin
  Result := False;
  if not Assigned(ABreakpoint) then
    Exit;
  for FileIndex := 0 to High(FBreakpoints) do
    for LineIndex := 0 to High(FBreakpoints[FileIndex].Handles) do
      if FBreakpoints[FileIndex].Handles[LineIndex] = ABreakpoint then
        Exit(True);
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
  At, LineIndex: Integer;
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
  SetLength(FBreakpoints[At].Lines, Length(Requested.Lines));
  for LineIndex := 0 to High(Requested.Lines) do
    FBreakpoints[At].Lines[LineIndex] := Requested.Lines[LineIndex].Line;
  ApplyBreakpoints(At);
  States := BreakpointStates(At);
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugBreakpointSet(States);
  FWriter.Send(Response);
end;

procedure TTyFpDebugEngine.HandleResume(const ARequest: TTyDebugRequest);
var
  Response: TTyDebugResponse;
begin
  if not ProcessAlive then
  begin
    Refuse(ARequest, EngineNoProgram);
    Exit;
  end;
  if FStopThreadId <> 0 then
    FController.CurrentThreadId := FStopThreadId;
  case ARequest.Verb of
    dbgStepOver: FController.Next;
    dbgStepInto: FController.Step;
    dbgStepOut: FController.StepOut;
  end;
  Response := Answer(ARequest);
  Response.Reason := EngineResumed;
  FWriter.Send(Response);
  RunUntilStop;
  ReportStop;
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

procedure TTyFpDebugEngine.HandleStack(const ARequest: TTyDebugRequest);
var
  Entry: TDbgCallstackEntry;
  Frames: TTyDebugFrames;
  Index: Integer;
  Printer: TFpPascalPrettyPrinter;
  Response: TTyDebugResponse;
  Thread: TDbgThread;
begin
  Thread := StopThread;
  if not Assigned(Thread) then
  begin
    Refuse(ARequest, EngineNoProgram);
    Exit;
  end;
  Thread.PrepareCallStackEntryList;
  Printer := TFpPascalPrettyPrinter.Create(
    DBGPTRSIZE[FController.CurrentProcess.Mode]);
  try
    SetLength(Frames, Thread.CallStackEntryList.Count);
    for Index := 0 to Thread.CallStackEntryList.Count - 1 do
    begin
      Entry := Thread.CallStackEntryList[Index];
      Frames[Index].Index := Index;
      Frames[Index].FunctionName := Entry.FunctionName +
        GetParamsAsString(Thread, Entry, FMemManager,
        DBGPTRSIZE[FController.CurrentProcess.Mode] * 8, Printer);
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

procedure TTyFpDebugEngine.HandleVariables(const ARequest: TTyDebugRequest);
var
  Count, Index: Integer;
  Member, Procedure_: TFpValue;
  Printer: TFpPascalPrettyPrinter;
  Response: TTyDebugResponse;
  Scope: TFpDbgSymbolScope;
  Text, TypeName: string;
  Thread: TDbgThread;
  Variables: TTyDebugVariables;
begin
  Thread := StopThread;
  if not Assigned(Thread) then
  begin
    Refuse(ARequest, EngineNoProgram);
    Exit;
  end;
  Scope := FController.CurrentProcess.FindSymbolScope(Thread.ID,
    ARequest.FrameId);
  try
    if (Scope = nil) or (Scope.SymbolAtAddress = nil) then
    begin
      Refuse(ARequest, Format(EngineNoScope, [ARequest.FrameId]));
      Exit;
    end;
    Procedure_ := Scope.ProcedureAtAddress;
    Printer := TFpPascalPrettyPrinter.Create(Scope.SizeOfAddress);
    try
      Printer.Context := Scope.LocationContext;
      Count := 0;
      SetLength(Variables, Procedure_.MemberCount);
      for Index := 0 to Procedure_.MemberCount - 1 do
      begin
        Member := Procedure_.Member[Index];
        if Member = nil then
          Continue;
        try
          if Member.DbgSymbol = nil then
            Continue;
          if Member.DbgSymbol.Kind in [skProcedure, skFunction] then
            Continue;
          Variables[Count].Name := Member.DbgSymbol.Name;
          if not GetTypeName(TypeName, Member.TypeInfo) then
            if not GetTypeAsDeclaration(TypeName, Member.TypeInfo) then
              TypeName := '';
          Variables[Count].TypeName := TypeName;
          if not Printer.PrintValue(Text, Member) then
            Text := '';
          if IsError(Member.LastError) then
            Text := ErrorHandler.ErrorAsString(Member.LastError);
          Variables[Count].Value := CutValue(Text);
          Variables[Count].IsParameter :=
            sfParameter in Member.DbgSymbol.Flags;
          Inc(Count);
        finally
          Member.ReleaseReference;
        end;
      end;
      SetLength(Variables, Count);
    finally
      Printer.Free;
      Procedure_.ReleaseReference;
    end;
  finally
    if Scope <> nil then
      Scope.ReleaseReference;
  end;
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugVariables(Variables);
  FWriter.Send(Response);
end;

procedure TTyFpDebugEngine.HandleEvaluate(const ARequest: TTyDebugRequest);
var
  Expression: TFpPascalExpression;
  Printer: TFpPascalPrettyPrinter;
  Response: TTyDebugResponse;
  Result_: TTyDebugValue;
  Scope: TFpDbgSymbolScope;
  Text, TypeName: string;
  Thread: TDbgThread;
  Value: TFpValue;
begin
  Thread := StopThread;
  if not Assigned(Thread) then
  begin
    Refuse(ARequest, EngineNoProgram);
    Exit;
  end;
  Scope := FController.CurrentProcess.FindSymbolScope(Thread.ID,
    ARequest.FrameId);
  Expression := TFpPascalExpression.Create(ARequest.Payload, Scope, True);
  try
    Expression.Parse;
    Value := Expression.ResultValue;
    if not Expression.Valid or (Value = nil) then
    begin
      Refuse(ARequest, ErrorHandler.ErrorAsString(Expression.Error));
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
      Refuse(ARequest, ErrorHandler.ErrorAsString(Value.LastError));
      Exit;
    end;
    if not GetTypeName(TypeName, Value.TypeInfo) then
      TypeName := '';
    Result_.Value := CutValue(Text);
    Result_.TypeName := TypeName;
  finally
    Expression.Free;
    Scope.ReleaseReference;
  end;
  Response := Answer(ARequest);
  Response.Payload := EncodeDebugValue(Result_);
  FWriter.Send(Response);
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
  FStop := Default(TTyDebugStop);
  FStopDecided := False;
  FStateLock.Acquire;
  try
    FRunning := True;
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

procedure TTyFpDebugEngine.ReportStop;
var
  Response: TTyDebugResponse;
  Thread: TDbgThread;
begin
  Response := Default(TTyDebugResponse);
  Response.Outcome := dbgOk;
  Response.SessionId := FSessionId;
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
  Inc(FEpoch);
  if FStop.Reason = dsrPause then
    Thread := FController.CurrentProcess.MainThread
  else
    Thread := FController.CurrentThread;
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

procedure TTyFpDebugEngine.DecodePascalException;
var
  ClassMap: TFpDwarfFreePascalSymbolClassMap;
  ClassName_, Message_: string;
  Context: TFpDbgLocationContext;
  Error: TFpError;
  ObjectSize: Int64;
  Length_, ObjectAddress, RaiseAddress, TextAddress: TDBGPtr;
  Process: TDbgProcess;
begin
  Process := FController.CurrentProcess;
  Context := FController.DefaultContext;
  if not Context.ReadUnsignedInt(Process.CallParamDefaultLocation(0),
    SizeVal(8), ObjectAddress) then
    ObjectAddress := 0;
  if not Context.ReadUnsignedInt(Process.CallParamDefaultLocation(1),
    SizeVal(8), RaiseAddress) then
    RaiseAddress := 0;
  ClassName_ := '';
  Message_ := '';
  ClassMap := TFpDwarfFreePascalSymbolClassMap.GetInstanceForDbgInfo(
    Process.DbgInfo);
  if (ObjectAddress <> 0) and Assigned(ClassMap) then
  begin
    ClassMap.GetInstanceClassNameFromPVmt(ObjectAddress, Context, 8,
      @ClassName_, nil, Error);
    if ClassMap.GetInstanceSizeFromPVmt(ObjectAddress, Context, 8,
      ObjectSize, Error, -1) then
      if Process.ReadAddress(ObjectAddress + TDBGPtr(ObjectSize),
        TextAddress) and (TextAddress <> 0) and
        Process.ReadAddress(TextAddress - 8, Length_) and (Length_ > 0) and
        (Length_ < 65536) then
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
  FreeAndNil(FRaiseBreakpoint);
  FRaiseBreakpoint := FController.CurrentProcess.AddBreak(
    'FPC_RAISEEXCEPTION');
  AContinue := True;
end;

procedure TTyFpDebugEngine.DoHitBreakpoint(var AContinue: Boolean;
  const ABreakpoint: TFpDbgBreakpoint; AnEventType: TFPDEvent;
  AMoreHitEventsPending: Boolean);
var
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
        HandleBreakpoints(Request);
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
    DecodePascalException;
    FStopDecided := True;
    AContinue := False;
    Exit;
  end;
  if IsUserBreakpoint(ABreakpoint) or
    (AnEventType = deHardCodedBreakpoint) then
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
  if FTerminating then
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
