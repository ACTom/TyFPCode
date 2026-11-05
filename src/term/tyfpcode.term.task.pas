unit tyfpcode.term.task;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

const
  TaskShellExecutable = 'cmd.exe';
  TaskShellFlag = '/c';
  TaskCyclePrefix = 'The task dependencies contain a cycle: ';
  TaskUnknownPrefix = 'The task is not declared: ';
  TaskUnknownDependencyMiddle = ' depends on a task that is not declared: ';
  TaskUnknownCommandPrefix = 'The task names an unregistered command: ';
  TaskNoCommandPrefix = 'The task names no executable or shell line: ';
  TaskResourcePrefix = 'The task plan claims one resource twice: ';
  TaskResourceSeparator = ' claimed by ';
  TaskUnsupportedPrefix = 'The task names an unsupported contributed type: ';
  TaskTargetPrefix = 'The task plan spans incompatible execution targets: ';
  TaskTargetMiddle = ' differs from ';
  TaskGroupDefaultPrefix = 'The group names no default task: ';
  TaskGroupConflictPrefix = 'The group claims two default tasks: ';
  TaskGroupUnknownPrefix = 'The task group is unknown: ';
  TaskMatcherInvalidPrefix = 'Invalid regular expression: ';
  TaskLoopSeparator = ' -> ';
  LocalExecutionTargetId = 'local';
  LocalExecutionTargetTitle = 'Local machine';
  ReadinessPortProbeHost = '127.0.0.1';
  ReadinessPortProbeTimeoutMs = 500;
  ReadinessPortMax = 65535;

type
  TTyTaskEnvironment = record
    Name: string;
    Value: string;
    Secret: Boolean;
  end;

  TTyTaskEnvironmentArray = array of TTyTaskEnvironment;

  TTyProblemMatcher = record
    Name: string;
    Pattern: string;
    MaxLines: Integer;
  end;

  TTyProblemMatcherArray = array of TTyProblemMatcher;

  TTyTaskNameArray = array of string;

  TTyTaskCountArray = array of Integer;

  TTyTaskInputKind = (tikText, tikPassword, tikSingleChoice,
    tikMultipleChoice);

  TTyTaskInput = record
    Name: string;
    Prompt: string;
    DefaultValue: string;
    Options: TProcessArguments;
    Required: Boolean;
    Kind: TTyTaskInputKind;
  end;

  TTyTaskInputArray = array of TTyTaskInput;

  TTyTaskInputValue = record
    Name: string;
    Value: string;
    Sensitive: Boolean;
  end;

  TTyTaskInputValueArray = array of TTyTaskInputValue;

  TTyTaskOrigin = (ttoUser, ttoWorkspace, ttoExtension, ttoImported);

  TTyExecutionTarget = record
    Id: string;
    Title: string;
    SupportsPty: Boolean;
    SupportsShell: Boolean;
    TargetPrefix: string;
    LocalPrefix: string;
    Environment: TTyTaskEnvironmentArray;
    WorkingDirectory: string;
  end;

  TTyExecutionTargetArray = array of TTyExecutionTarget;

  TTyReadinessRule = record
    Pattern: string;
    TimeoutMs: Cardinal;
    Port: Integer;
  end;

  TTyReadinessState = (rsStarting, rsWatching, rsReady, rsDegraded, rsStopped);

  TTyBuildHooks = record
    PreBuildTask: string;
    PostBuildTask: string;
  end;

  TTyLaunchHooks = record
    PreLaunchTask: string;
    PostRunTask: string;
  end;

  TTyOnSaveReentry = (torSkip, torQueue, torRestart);

  TTyOnSaveBehavior = record
    DebounceMs: Cardinal;
    Reentry: TTyOnSaveReentry;
    MaxParallel: Integer;
    MaxDurationMs: Cardinal;
    CancelRunning: Boolean;
  end;

  TTyDeployHooks = record
    PreDeployTask: string;
    PostDeployTask: string;
  end;

  TTyDebugHooks = record
    PostDebugTask: string;
  end;

  TTyTask = record
    Name: string;
    LabelText: string;
    Origin: TTyTaskOrigin;
    Group: string;
    DefaultInGroup: Boolean;
    Description: string;
    ContextExpression: string;
    Executable: string;
    Arguments: TProcessArguments;
    ShellLine: string;
    Command: string;
    WorkingDirectory: string;
    Environment: TTyTaskEnvironmentArray;
    Matchers: TTyProblemMatcherArray;
    DependsOn: TTyTaskNameArray;
    DependencyOrder: string;
    PresentationPolicy: string;
    CancellationPolicy: string;
    RestartPolicy: string;
    DeclaredResources: TTyTaskNameArray;
    Inputs: TTyTaskInputArray;
    Readiness: TTyReadinessRule;
    Background: Boolean;
    AlwaysRun: Boolean;
    ContinueIndependent: Boolean;
    AutoRun: Boolean;
    OnOpen: Boolean;
    OnSave: Boolean;
    OnSaveBehavior: TTyOnSaveBehavior;
    TargetId: string;
    RequiresPty: Boolean;
    ClosePolicy: string;
    AllowDetached: Boolean;
  end;

  TTyTaskArray = array of TTyTask;

  TTyCommandDepsResolver = function(const ACommandId: string;
    out ARegistered: Boolean): TTyTaskNameArray of object;

  TTyTaskDiagnostic = record
    TaskName: string;
    FileName: string;
    Line: Integer;
    Column: Integer;
    MessageText: string;
    RawLine: string;
    IsStdErr: Boolean;
  end;

  TTyTaskDiagnosticArray = array of TTyTaskDiagnostic;

  TTyTaskGraph = class
  private
    FTasks: TTyTaskArray;
    function GetCount: Integer;
    function GetTask(AIndex: Integer): TTyTask;
  public
    procedure Add(const ATask: TTyTask);
    procedure Clear;
    function Find(const AName: string): Integer;
    function Redefine(const ATask: TTyTask): Boolean;
    function TryFind(const AName: string; out ATask: TTyTask): Boolean;
    function DefaultTaskInGroup(const AGroup: string; out ATask: TTyTask;
      out AError: string): Boolean;
    function ResolveRunPlan(const AName: string; out APlan: TTyTaskArray;
      out AError: string): Boolean;
    function ResolveRunPlanWithCommands(const AName: string;
      AResolver: TTyCommandDepsResolver; out APlan: TTyTaskArray;
      out AError: string): Boolean;
    property Count: Integer read GetCount;
    property Tasks[AIndex: Integer]: TTyTask read GetTask; default;
  end;

  TTyTaskRun = class
  private
    FDiagnostics: TTyTaskDiagnosticArray;
    FExitCode: Integer;
    FExitObserved: Boolean;
    FFactory: ITyProcessFactory;
    FLastStreamIsStdErr: Boolean;
    FMultiline: array of TObject;
    FPending: UTF8String;
    FReadiness: TTyReadinessState;
    FReadinessNote: string;
    FReadinessSignal: TObject;
    FReadinessStart: QWord;
    FRunner: ITyProcessRunner;
    FSecrets: TTyTaskEnvironmentArray;
    FSingleValid: array of Boolean;
    FStopRequested: Boolean;
    FSpec: TProcessSpec;
    FStartedAt: TDateTime;
    FFinishedAt: TDateTime;
    FTask: TTyTask;
    FTranscript: UTF8String;
    function GetRunning: Boolean;
    function GetOwnedProcessId: DWord;
    function HasReadinessRule: Boolean;
    procedure AcquireMultilineMatchers;
    procedure DrainMultilineCompletions;
    procedure ReleaseMultilineMatchers;
    procedure AcquireSingleValidators;
    procedure ReleaseSingleValidators;
    procedure AcquireReadinessSignal;
    procedure ReleaseReadinessSignal;
    procedure PromoteReadinessFromSignal;
    procedure CheckReadinessTimeout;
    procedure CheckReadinessPort;
    procedure ApplyExitReadiness;
    procedure TrimTranscript;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ScanLine(const ALine: string; AIsStdErr: Boolean);
  public
    constructor Create(AFactory: ITyProcessFactory; const ATask: TTyTask);
    destructor Destroy; override;
    procedure Detach;
    function Start(out AError: string): Boolean;
    procedure Poll;
    procedure RequestStop;
    procedure SetSecret(const AName, AValue: string);
    procedure SignalReady;
    procedure SignalDegraded(const AReason: string);
    function WaitForReady(ATimeoutMs: Cardinal): Boolean;
    function WaitsForReady: Boolean;
    function ResolvedEnvironment: TTyTaskEnvironmentArray;
    property Diagnostics: TTyTaskDiagnosticArray read FDiagnostics;
    property ExitCode: Integer read FExitCode;
    property ExitObserved: Boolean read FExitObserved;
    property OwnedProcessId: DWord read GetOwnedProcessId;
    property Readiness: TTyReadinessState read FReadiness;
    property ReadinessNote: string read FReadinessNote;
    property Running: Boolean read GetRunning;
    property Spec: TProcessSpec read FSpec;
    property StartedAt: TDateTime read FStartedAt;
    property FinishedAt: TDateTime read FFinishedAt;
    property StopRequested: Boolean read FStopRequested;
    property Task: TTyTask read FTask;
    property Transcript: UTF8String read FTranscript;
  end;

function TaskProcessSpec(const ATask: TTyTask): TProcessSpec;
function TaskOriginName(AOrigin: TTyTaskOrigin): string;
function TaskCommandChanged(const AOld, ANew: TTyTask): Boolean;

implementation

uses
  RegExpr, ssockets, tyfpcode.build.diagnostics;

function TaskOriginName(AOrigin: TTyTaskOrigin): string;
begin
  case AOrigin of
    ttoUser:
      Result := 'user';
    ttoExtension:
      Result := 'extension';
    ttoImported:
      Result := 'imported';
  else
    Result := 'workspace';
  end;
end;

function TaskCommandChanged(const AOld, ANew: TTyTask): Boolean;
var
  Changed: Integer;
begin
  if AOld.Executable <> ANew.Executable then
    Exit(True);
  if AOld.ShellLine <> ANew.ShellLine then
    Exit(True);
  if AOld.Command <> ANew.Command then
    Exit(True);
  if AOld.WorkingDirectory <> ANew.WorkingDirectory then
    Exit(True);
  if Length(AOld.Arguments) <> Length(ANew.Arguments) then
    Exit(True);
  for Changed := 0 to High(AOld.Arguments) do
    if AOld.Arguments[Changed] <> ANew.Arguments[Changed] then
      Exit(True);
  Result := False;
end;

function TaskProcessSpec(const ATask: TTyTask): TProcessSpec;
var
  I: Integer;
begin
  Result := Default(TProcessSpec);
  if ATask.Executable <> '' then
  begin
    Result.Executable := ATask.Executable;
    Result.Arguments := ATask.Arguments;
  end
  else
  begin
    Result.Executable := TaskShellExecutable;
    SetLength(Result.Arguments, 2);
    Result.Arguments[0] := TaskShellFlag;
    Result.Arguments[1] := ATask.ShellLine;
  end;
  Result.WorkingDirectory := ATask.WorkingDirectory;
  Result.MaxBufferedBytes := 0;
  Result.KeepInputOpen := False;
  SetLength(Result.Environment, Length(ATask.Environment));
  for I := 0 to High(ATask.Environment) do
  begin
    Result.Environment[I].Name := ATask.Environment[I].Name;
    Result.Environment[I].Value := ATask.Environment[I].Value;
  end;
end;

function TTyTaskGraph.GetCount: Integer;
begin
  Result := Length(FTasks);
end;

function TTyTaskGraph.GetTask(AIndex: Integer): TTyTask;
begin
  Result := FTasks[AIndex];
end;

procedure TTyTaskGraph.Add(const ATask: TTyTask);
begin
  SetLength(FTasks, Length(FTasks) + 1);
  FTasks[High(FTasks)] := ATask;
end;

procedure TTyTaskGraph.Clear;
begin
  SetLength(FTasks, 0);
end;

function TTyTaskGraph.Find(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTasks) do
    if SameText(FTasks[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyTaskGraph.TryFind(const AName: string;
  out ATask: TTyTask): Boolean;
var
  Index: Integer;
begin
  Index := Find(AName);
  Result := Index >= 0;
  if Result then
    ATask := FTasks[Index]
  else
    ATask := Default(TTyTask);
end;

function TTyTaskGraph.DefaultTaskInGroup(const AGroup: string;
  out ATask: TTyTask; out AError: string): Boolean;
var
  Claimants: string;
  Found: Integer;
  Index: Integer;
begin
  ATask := Default(TTyTask);
  AError := '';
  Result := False;
  Found := 0;
  Claimants := '';
  for Index := 0 to High(FTasks) do
  begin
    if not SameText(FTasks[Index].Group, AGroup) then
      Continue;
    if not FTasks[Index].DefaultInGroup then
      Continue;
    if Found = 0 then
      ATask := FTasks[Index];
    if Claimants <> '' then
      Claimants := Claimants + TaskLoopSeparator;
    Claimants := Claimants + FTasks[Index].Name;
    Inc(Found);
  end;
  if Found = 0 then
  begin
    AError := TaskGroupDefaultPrefix + AGroup + '.';
    Exit;
  end;
  if Found > 1 then
  begin
    ATask := Default(TTyTask);
    AError := TaskGroupConflictPrefix + AGroup +
      TaskResourceSeparator + Claimants + '.';
    Exit;
  end;
  Result := True;
end;

function TTyTaskGraph.Redefine(const ATask: TTyTask): Boolean;
var
  Index: Integer;
begin
  Index := Find(ATask.Name);
  Result := Index >= 0;
  if Result then
    FTasks[Index] := ATask;
end;

function TTyTaskGraph.ResolveRunPlan(const AName: string;
  out APlan: TTyTaskArray; out AError: string): Boolean;
begin
  Result := ResolveRunPlanWithCommands(AName, nil, APlan, AError);
end;

function TTyTaskGraph.ResolveRunPlanWithCommands(const AName: string;
  AResolver: TTyCommandDepsResolver; out APlan: TTyTaskArray;
  out AError: string): Boolean;
var
  CommandDeps: TTyTaskNameArray;
  Conflicting, Claimed: string;
  ClaimedBy: array of string;
  Dependents: array of array of Integer;
  Emitted, Reached: array of Boolean;
  ExtraDeps: array of TTyTaskNameArray;
  FirstTarget, NodeTarget: string;
  Head, I, J, K, Root: Integer;
  Indegree: array of Integer;
  LoopText: string;
  Queue: array of Integer;
  Registered: Boolean;
  Unsupported: string;
begin
  SetLength(APlan, 0);
  AError := '';
  Result := False;
  Root := Find(AName);
  if Root < 0 then
  begin
    AError := TaskUnknownPrefix + AName;
    Exit;
  end;
  SetLength(Reached, Length(FTasks));
  SetLength(ExtraDeps, Length(FTasks));
  SetLength(Queue, 1);
  Queue[0] := Root;
  Reached[Root] := True;
  Head := 0;
  while Head < Length(Queue) do
  begin
    I := Queue[Head];
    Inc(Head);
    for K := 0 to High(FTasks[I].DependsOn) do
    begin
      J := Find(FTasks[I].DependsOn[K]);
      if J < 0 then
      begin
        AError := 'The task ' + FTasks[I].Name +
          TaskUnknownDependencyMiddle + FTasks[I].DependsOn[K];
        Exit;
      end;
      if not Reached[J] then
      begin
        Reached[J] := True;
        SetLength(Queue, Length(Queue) + 1);
        Queue[High(Queue)] := J;
      end;
    end;
    if (FTasks[I].Command <> '') and Assigned(AResolver) then
    begin
      CommandDeps := AResolver(FTasks[I].Command, Registered);
      if not Registered then
      begin
        AError := TaskUnknownCommandPrefix + FTasks[I].Command;
        Exit;
      end;
      ExtraDeps[I] := CommandDeps;
      for K := 0 to High(CommandDeps) do
      begin
        J := Find(CommandDeps[K]);
        if J < 0 then
        begin
          AError := 'The task ' + FTasks[I].Name +
            TaskUnknownDependencyMiddle + CommandDeps[K];
          Exit;
        end;
        if not Reached[J] then
        begin
          Reached[J] := True;
          SetLength(Queue, Length(Queue) + 1);
          Queue[High(Queue)] := J;
        end;
      end;
    end;
  end;
  SetLength(Indegree, Length(FTasks));
  SetLength(Dependents, Length(FTasks));
  for I := 0 to High(FTasks) do
    if Reached[I] then
    begin
      Indegree[I] := Length(FTasks[I].DependsOn) + Length(ExtraDeps[I]);
      for K := 0 to High(FTasks[I].DependsOn) do
      begin
        J := Find(FTasks[I].DependsOn[K]);
        SetLength(Dependents[J], Length(Dependents[J]) + 1);
        Dependents[J][High(Dependents[J])] := I;
      end;
      for K := 0 to High(ExtraDeps[I]) do
      begin
        J := Find(ExtraDeps[I][K]);
        SetLength(Dependents[J], Length(Dependents[J]) + 1);
        Dependents[J][High(Dependents[J])] := I;
      end;
    end;
  SetLength(Emitted, Length(FTasks));
  repeat
    J := -1;
    for I := 0 to High(FTasks) do
      if Reached[I] and not Emitted[I] and (Indegree[I] = 0) then
      begin
        J := I;
        Break;
      end;
    if J < 0 then
      Break;
    Emitted[J] := True;
    SetLength(APlan, Length(APlan) + 1);
    APlan[High(APlan)] := FTasks[J];
    for K := 0 to High(Dependents[J]) do
      Dec(Indegree[Dependents[J][K]]);
  until False;
  LoopText := '';
  for I := 0 to High(FTasks) do
    if Reached[I] and not Emitted[I] then
    begin
      if LoopText <> '' then
        LoopText := LoopText + TaskLoopSeparator;
      LoopText := LoopText + FTasks[I].Name;
    end;
  if LoopText <> '' then
  begin
    SetLength(APlan, 0);
    AError := TaskCyclePrefix + LoopText;
    Exit;
  end;
  SetLength(ClaimedBy, 0);
  for I := 0 to High(FTasks) do
    if Reached[I] then
      for K := 0 to High(FTasks[I].DeclaredResources) do
      begin
        Conflicting := FTasks[I].DeclaredResources[K];
        Claimed := '';
        for J := 0 to (Length(ClaimedBy) div 2) - 1 do
          if SameText(ClaimedBy[J * 2], Conflicting) then
          begin
            Claimed := ClaimedBy[J * 2 + 1];
            Break;
          end;
        if Claimed <> '' then
        begin
          SetLength(APlan, 0);
          AError := TaskResourcePrefix + Conflicting +
            TaskResourceSeparator + Claimed + TaskLoopSeparator + FTasks[I].Name;
          Exit;
        end;
        SetLength(ClaimedBy, Length(ClaimedBy) + 2);
        ClaimedBy[High(ClaimedBy) - 1] := Conflicting;
        ClaimedBy[High(ClaimedBy)] := FTasks[I].Name;
      end;
  for I := 0 to High(APlan) do
    if (APlan[I].Executable = '') and (APlan[I].ShellLine = '') and
      (APlan[I].Command = '') then
    begin
      Unsupported := APlan[I].Name;
      SetLength(APlan, 0);
      AError := TaskUnsupportedPrefix + Unsupported;
      Exit;
    end;
  FirstTarget := '';
  for I := 0 to High(APlan) do
  begin
    NodeTarget := APlan[I].TargetId;
    if NodeTarget = '' then
      NodeTarget := LocalExecutionTargetId;
    if FirstTarget = '' then
      FirstTarget := NodeTarget
    else if not SameText(FirstTarget, NodeTarget) then
    begin
      SetLength(APlan, 0);
      AError := TaskTargetPrefix + FirstTarget + TaskTargetMiddle + NodeTarget;
      Exit;
    end;
  end;
  Result := True;
end;

constructor TTyTaskRun.Create(AFactory: ITyProcessFactory;
  const ATask: TTyTask);
begin
  inherited Create;
  FFactory := AFactory;
  FTask := ATask;
  FReadiness := rsStarting;
end;

destructor TTyTaskRun.Destroy;
begin
  ReleaseMultilineMatchers;
  ReleaseSingleValidators;
  ReleaseReadinessSignal;
  inherited Destroy;
end;

function TTyTaskRun.HasReadinessRule: Boolean;
begin
  Result := (FTask.Readiness.Pattern <> '') or
    (FTask.Readiness.TimeoutMs > 0) or
    (FTask.Readiness.Port <> 0);
end;

function TTyTaskRun.WaitsForReady: Boolean;
begin
  Result := FTask.Background and HasReadinessRule;
end;

procedure TTyTaskRun.AcquireReadinessSignal;
begin
  ReleaseReadinessSignal;
  if FTask.Readiness.Pattern = '' then
    Exit;
  FReadinessSignal := TBoundedMultilineMatcher.Create(
    FTask.Readiness.Pattern, 1);
end;

procedure TTyTaskRun.ReleaseReadinessSignal;
begin
  FReadinessSignal.Free;
  FReadinessSignal := nil;
end;

procedure TTyTaskRun.PromoteReadinessFromSignal;
var
  Completed: TCompilerDiagnostic;
  Signal: TBoundedMultilineMatcher;
begin
  if FReadiness <> rsWatching then
    Exit;
  if not Assigned(FReadinessSignal) then
    Exit;
  Signal := TBoundedMultilineMatcher(FReadinessSignal);
  if Signal.TryTakeCompleted(Completed) then
  begin
    FReadiness := rsReady;
    FReadinessNote := '';
  end;
end;

procedure TTyTaskRun.CheckReadinessTimeout;
begin
  if FReadiness <> rsWatching then
    Exit;
  if FTask.Readiness.TimeoutMs = 0 then
    Exit;
  if not GetRunning then
    Exit;
  if GetTickCount64 - FReadinessStart >= FTask.Readiness.TimeoutMs then
  begin
    FReadiness := rsDegraded;
    FReadinessNote := 'timeout';
  end;
end;

procedure TTyTaskRun.CheckReadinessPort;
var
  Probe: TInetSocket;
begin
  if FReadiness <> rsWatching then
    Exit;
  if (FTask.Readiness.Port <= 0) or
    (FTask.Readiness.Port > ReadinessPortMax) then
    Exit;
  if not GetRunning then
    Exit;
  try
    Probe := TInetSocket.Create(ReadinessPortProbeHost,
      Word(FTask.Readiness.Port), ReadinessPortProbeTimeoutMs);
  except
    on E: ESocketError do
      Exit;
  end;
  Probe.Free;
  FReadiness := rsReady;
  FReadinessNote := '';
end;

procedure TTyTaskRun.ApplyExitReadiness;
begin
  if FStopRequested then
  begin
    FReadiness := rsStopped;
    Exit;
  end;
  if (FReadiness = rsReady) or (FReadiness = rsDegraded) then
    FReadiness := rsStopped
  else if FReadiness = rsWatching then
  begin
    if HasReadinessRule then
    begin
      FReadiness := rsDegraded;
      FReadinessNote := 'exit before ready';
    end
    else
      FReadiness := rsStopped;
  end;
end;

procedure TTyTaskRun.AcquireMultilineMatchers;
var
  Entry: TTyTaskDiagnostic;
  I: Integer;
  Matcher: TBoundedMultilineMatcher;
begin
  ReleaseMultilineMatchers;
  SetLength(FMultiline, Length(FTask.Matchers));
  for I := 0 to High(FTask.Matchers) do
  begin
    FMultiline[I] := nil;
    if FTask.Matchers[I].MaxLines <= 0 then
      Continue;
    Matcher := TBoundedMultilineMatcher.Create(
      FTask.Matchers[I].Pattern, FTask.Matchers[I].MaxLines);
    if Matcher.IsValid then
      FMultiline[I] := Matcher
    else
    begin
      Entry.TaskName := FTask.Name;
      Entry.FileName := '';
      Entry.Line := 0;
      Entry.Column := 0;
      Entry.MessageText := TaskMatcherInvalidPrefix +
        FTask.Matchers[I].Pattern;
      Entry.RawLine := Entry.MessageText;
      Entry.IsStdErr := False;
      SetLength(FDiagnostics, Length(FDiagnostics) + 1);
      FDiagnostics[High(FDiagnostics)] := Entry;
      Matcher.Free;
    end;
  end;
end;

procedure TTyTaskRun.ReleaseMultilineMatchers;
var
  I: Integer;
begin
  for I := 0 to High(FMultiline) do
    FMultiline[I].Free;
  SetLength(FMultiline, 0);
end;

procedure TTyTaskRun.AcquireSingleValidators;
var
  Entry: TTyTaskDiagnostic;
  Expression: TRegExpr;
  I: Integer;
begin
  ReleaseSingleValidators;
  SetLength(FSingleValid, Length(FTask.Matchers));
  for I := 0 to High(FTask.Matchers) do
  begin
    FSingleValid[I] := True;
    if FTask.Matchers[I].MaxLines > 0 then
      Continue;
    if FTask.Matchers[I].Pattern = '' then
      Continue;
    Expression := TRegExpr.Create;
    try
      Expression.Expression := FTask.Matchers[I].Pattern;
      Expression.Exec('');
    except
      on E: Exception do
      begin
        FSingleValid[I] := False;
        Entry.TaskName := FTask.Name;
        Entry.FileName := '';
        Entry.Line := 0;
        Entry.Column := 0;
        Entry.MessageText := TaskMatcherInvalidPrefix +
          FTask.Matchers[I].Pattern;
        Entry.RawLine := Entry.MessageText;
        Entry.IsStdErr := False;
        SetLength(FDiagnostics, Length(FDiagnostics) + 1);
        FDiagnostics[High(FDiagnostics)] := Entry;
      end;
    end;
    Expression.Free;
  end;
end;

procedure TTyTaskRun.ReleaseSingleValidators;
begin
  SetLength(FSingleValid, 0);
end;

procedure TTyTaskRun.DrainMultilineCompletions;
var
  Completed: TCompilerDiagnostic;
  Entry: TTyTaskDiagnostic;
  I: Integer;
  Matcher: TBoundedMultilineMatcher;
begin
  for I := 0 to High(FMultiline) do
  begin
    if not Assigned(FMultiline[I]) then
      Continue;
    Matcher := TBoundedMultilineMatcher(FMultiline[I]);
    while Matcher.TryTakeCompleted(Completed) do
    begin
      Entry.TaskName := FTask.Name;
      Entry.FileName := Completed.FileName;
      Entry.Line := Completed.Line;
      Entry.Column := Completed.Column;
      Entry.MessageText := Completed.MessageText;
      Entry.RawLine := Completed.RawLine;
      Entry.IsStdErr := FLastStreamIsStdErr;
      SetLength(FDiagnostics, Length(FDiagnostics) + 1);
      FDiagnostics[High(FDiagnostics)] := Entry;
    end;
  end;
end;

function TTyTaskRun.GetRunning: Boolean;
begin
  Result := Assigned(FRunner) and FRunner.IsRunning;
end;

function TTyTaskRun.GetOwnedProcessId: DWord;
begin
  Result := 0;
  if Assigned(FRunner) then
    Result := FRunner.OwnedProcessId;
end;

procedure TTyTaskRun.SetSecret(const AName, AValue: string);
var
  I: Integer;
begin
  for I := 0 to High(FSecrets) do
    if FSecrets[I].Name = AName then
    begin
      FSecrets[I].Value := AValue;
      Exit;
    end;
  SetLength(FSecrets, Length(FSecrets) + 1);
  FSecrets[High(FSecrets)].Name := AName;
  FSecrets[High(FSecrets)].Value := AValue;
  FSecrets[High(FSecrets)].Secret := True;
end;

function TTyTaskRun.ResolvedEnvironment: TTyTaskEnvironmentArray;
var
  Found: Boolean;
  I, J: Integer;
begin
  Result := nil;
  for I := 0 to High(FTask.Environment) do
  begin
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := FTask.Environment[I];
  end;
  for I := 0 to High(FSecrets) do
  begin
    Found := False;
    for J := 0 to High(Result) do
      if Result[J].Name = FSecrets[I].Name then
      begin
        Result[J].Value := FSecrets[I].Value;
        Result[J].Secret := True;
        Found := True;
        Break;
      end;
    if not Found then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := FSecrets[I];
    end;
  end;
end;

procedure TTyTaskRun.Detach;
begin
  if not GetRunning then
    Exit;
  FStopRequested := True;
  FRunner.Detach;
end;

function TTyTaskRun.Start(out AError: string): Boolean;
var
  I: Integer;
  Resolved: TTyTaskEnvironmentArray;
begin
  Result := False;
  if GetRunning then
    Exit(True);
  if (FTask.Executable = '') and (FTask.ShellLine = '') then
  begin
    AError := TaskNoCommandPrefix + FTask.Name;
    Exit;
  end;
  FSpec := TaskProcessSpec(FTask);
  Resolved := ResolvedEnvironment;
  SetLength(FSpec.Environment, Length(Resolved));
  for I := 0 to High(Resolved) do
  begin
    FSpec.Environment[I].Name := Resolved[I].Name;
    FSpec.Environment[I].Value := Resolved[I].Value;
  end;
  FRunner := FFactory.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(FSpec);
  except
    on E: Exception do
    begin
      FRunner := nil;
      AError := E.Message;
      Exit;
    end;
  end;
  AcquireMultilineMatchers;
  AcquireSingleValidators;
  AcquireReadinessSignal;
  FReadiness := rsWatching;
  FReadinessNote := '';
  FReadinessStart := GetTickCount64;
  FStopRequested := False;
  FStartedAt := Now;
  FFinishedAt := 0;
  AError := '';
  Result := True;
end;

procedure TTyTaskRun.Poll;
begin
  if Assigned(FRunner) then
    FRunner.Poll;
  CheckReadinessTimeout;
  CheckReadinessPort;
end;

procedure TTyTaskRun.RequestStop;
begin
  if not GetRunning then
    Exit;
  FStopRequested := True;
  FRunner.RequestStop;
end;

procedure TTyTaskRun.SignalReady;
begin
  if FReadiness <> rsWatching then
    Exit;
  FReadiness := rsReady;
  FReadinessNote := '';
end;

procedure TTyTaskRun.SignalDegraded(const AReason: string);
begin
  if (FReadiness <> rsWatching) and (FReadiness <> rsReady) then
    Exit;
  FReadiness := rsDegraded;
  FReadinessNote := AReason;
end;

function TTyTaskRun.WaitForReady(ATimeoutMs: Cardinal): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + ATimeoutMs;
  repeat
    Poll;
    if FReadiness = rsReady then
      Exit(True);
    if (FReadiness = rsDegraded) or (FReadiness = rsStopped) then
      Exit(False);
    if GetTickCount64 >= Deadline then
      Exit(False);
    Sleep(1);
  until False;
end;

procedure TTyTaskRun.ScanLine(const ALine: string; AIsStdErr: Boolean);
var
  Entry: TTyTaskDiagnostic;
  I: Integer;
  Matcher: TBoundedMultilineMatcher;
  Signal: TBoundedMultilineMatcher;
begin
  for I := 0 to High(FTask.Matchers) do
  begin
    if FTask.Matchers[I].MaxLines > 0 then
      Continue;
    if FTask.Matchers[I].Pattern = '' then
      Continue;
    if (I <= High(FSingleValid)) and not FSingleValid[I] then
      Continue;
    if Pos(FTask.Matchers[I].Pattern, ALine) = 0 then
      Continue;
    Entry.TaskName := FTask.Name;
    Entry.FileName := '';
    Entry.Line := 0;
    Entry.Column := 0;
    Entry.MessageText := ALine;
    Entry.RawLine := ALine;
    Entry.IsStdErr := AIsStdErr;
    SetLength(FDiagnostics, Length(FDiagnostics) + 1);
    FDiagnostics[High(FDiagnostics)] := Entry;
  end;
  for I := 0 to High(FMultiline) do
    if Assigned(FMultiline[I]) then
    begin
      Matcher := TBoundedMultilineMatcher(FMultiline[I]);
      Matcher.FeedLine(ALine);
    end;
  DrainMultilineCompletions;
  if Assigned(FReadinessSignal) then
  begin
    Signal := TBoundedMultilineMatcher(FReadinessSignal);
    Signal.FeedLine(ALine);
  end;
  PromoteReadinessFromSignal;
end;

function ChunkLineBreakAt(const AText: UTF8String): Integer;
var
  I: Integer;
begin
  for I := 1 to Length(AText) do
    if AText[I] = #10 then
      Exit(I);
  Result := 0;
end;

procedure TTyTaskRun.TrimTranscript;
var
  Allowance, MarkerBytes, Overflow: SizeUInt;
begin
  if SizeUInt(Length(FTranscript)) <= ProcessRetentionDefaultBytes then
    Exit;
  MarkerBytes := SizeUInt(Length(ProcessTruncationMarker));
  if MarkerBytes >= ProcessRetentionDefaultBytes then
    Allowance := 0
  else
    Allowance := ProcessRetentionDefaultBytes - MarkerBytes;
  Overflow := SizeUInt(Length(FTranscript)) - Allowance;
  Delete(FTranscript, 1, SizeInt(Overflow));
  FTranscript := ProcessTruncationMarker + FTranscript;
end;

procedure TTyTaskRun.HandleChunk(Sender: TObject; const AText: UTF8String;
  AIsStdErr: Boolean);
var
  BreakAt: Integer;
  Line: UTF8String;
begin
  FTranscript := FTranscript + AText;
  TrimTranscript;
  FPending := FPending + AText;
  FLastStreamIsStdErr := AIsStdErr;
  repeat
    BreakAt := ChunkLineBreakAt(FPending);
    if BreakAt = 0 then
      Exit;
    Line := Copy(FPending, 1, BreakAt - 1);
    Delete(FPending, 1, BreakAt);
    if (Line <> '') and (Line[Length(Line)] = #13) then
      Delete(Line, Length(Line), 1);
    ScanLine(string(Line), AIsStdErr);
  until False;
end;

procedure TTyTaskRun.HandleExit(Sender: TObject; AExitCode: Integer);
var
  I: Integer;
  Matcher: TBoundedMultilineMatcher;
  Signal: TBoundedMultilineMatcher;
  Trailing: UTF8String;
begin
  FExitObserved := True;
  FExitCode := AExitCode;
  FFinishedAt := Now;
  Trailing := FPending;
  FPending := '';
  if (Trailing <> '') and (Trailing[Length(Trailing)] = #13) then
    Delete(Trailing, Length(Trailing), 1);
  if Trailing <> '' then
    ScanLine(string(Trailing), FLastStreamIsStdErr);
  for I := 0 to High(FMultiline) do
    if Assigned(FMultiline[I]) then
    begin
      Matcher := TBoundedMultilineMatcher(FMultiline[I]);
      Matcher.Flush;
    end;
  DrainMultilineCompletions;
  if Assigned(FReadinessSignal) then
  begin
    Signal := TBoundedMultilineMatcher(FReadinessSignal);
    Signal.Flush;
  end;
  PromoteReadinessFromSignal;
  ApplyExitReadiness;
end;

end.
