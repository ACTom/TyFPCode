unit tyfpcode.core.process;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, tyfpcode.core.pipewriter;

const
  ProcessReadLimitPerPollBytes = SizeUInt(64 * 1024);
  ProcessPassLimitPerPollBytes = SizeUInt(1024 * 1024);
  ProcessPipeBufferBytes = ProcessReadLimitPerPollBytes * 2;
  ProcessRetentionDefaultBytes = SizeUInt(1024 * 1024);
  ProcessPassesOutput = High(SizeUInt);
  ProcessStopRequestDeadlineMs = QWord(2000);
  ProcessStopForcedDeadlineMs = QWord(3000);
  ProcessTerminationExitCode = 1;
  ProcessTruncationMarker =
    '[TyFPCode discarded the oldest output to stay within the retention limit]'
    + #10;
  TreeInterruptDeadlineMs = QWord(1000);
  TreeGracefulDeadlineMs = QWord(2000);
  TreeKillDeadlineMs = QWord(3000);
  TreeSurvivorReasonDeadlineExceeded = 'deadline-exceeded';
  TreeSurvivorReasonUnverifiable = 'unverifiable';

type
  TProcessArguments = array of string;

  TProcessEnvironmentEntry = record
    Name: string;
    Value: string;
  end;

  TProcessEnvironment = array of TProcessEnvironmentEntry;

  TProcessSpec = record
    Executable: string;
    Arguments: TProcessArguments;
    WorkingDirectory: string;
    MaxBufferedBytes: SizeUInt;
    KeepInputOpen: Boolean;
    Environment: TProcessEnvironment;
  end;

  TProcessStopOutcome = (psoNone, psoPending, psoStopped, psoDeadlineExceeded);

  TProcessChunkEvent = procedure(Sender: TObject; const AText: UTF8String;
    AIsStdErr: Boolean) of object;

  TProcessExitEvent = procedure(Sender: TObject; AExitCode: Integer) of object;

  TProcessSession = class
  private
    FExitCode: Integer;
    FExitObserved: Boolean;
    FForcedTermination: Boolean;
    FMaxBufferedBytes: SizeUInt;
    FOnChunk: TProcessChunkEvent;
    FOnExit: TProcessExitEvent;
    FProcess: TProcess;
    FStdErrText: UTF8String;
    FStdErrTruncated: Boolean;
    FStdOutText: UTF8String;
    FStdOutTruncated: Boolean;
    FStopDeadline: QWord;
    FStopOutcome: TProcessStopOutcome;
    FWriter: TTyPipeWriter;
    function GetRunning: Boolean;
    function GetOwnedProcessId: DWord;
    function GetStdErrText: UTF8String;
    function GetStdOutText: UTF8String;
    function HasBufferedOutput: Boolean;
    procedure DrainStream(AIsStdErr: Boolean);
    procedure EndChildInput;
    procedure EscalateStop; virtual;
    procedure ForceTerminateOwnedChild;
    procedure ObserveExit;
    procedure Retain(var AText: UTF8String; var ATruncated: Boolean;
      const AChunk: UTF8String);
  protected
    function ForcedStopDeadlineMs: QWord; virtual;
    function StopRequestDeadlineMs: QWord; virtual;
    function OwnedProcessHandle: THandle;
    function OwnedProcessId: DWord;
    procedure CloseOwnedInput;
    procedure ForceChildTermination; virtual;
    procedure RequestChildTermination; virtual;
    procedure SetStopOutcome(AValue: TProcessStopOutcome);
    procedure TerminateOwnedChild;
  public
    destructor Destroy; override;
    procedure Detach; virtual;
    procedure Poll; virtual;
    procedure RequestStop; virtual;
    procedure Start(const ASpec: TProcessSpec); virtual;
    procedure WriteLine(const AText: string);
    procedure WriteBytes(const AData: UTF8String);
    property ExitCode: Integer read FExitCode;
    property ProcessId: DWord read GetOwnedProcessId;
    property RetentionLimit: SizeUInt read FMaxBufferedBytes;
    property Running: Boolean read GetRunning;
    property StdErrText: UTF8String read GetStdErrText;
    property StdErrTruncated: Boolean read FStdErrTruncated;
    property StdOutText: UTF8String read GetStdOutText;
    property StdOutTruncated: Boolean read FStdOutTruncated;
    property StopOutcome: TProcessStopOutcome read FStopOutcome;
    property OnChunk: TProcessChunkEvent read FOnChunk write FOnChunk;
    property OnExit: TProcessExitEvent read FOnExit write FOnExit;
  end;

  TTyTreeStopStage = (tssIdle, tssInterruptSent, tssGracefulCloseSent,
    tssTreeTerminated, tssReportReady);

  TTyTreeSurvivor = record
    ProcessId: DWord;
    Reason: string;
  end;

  TTyTreeSurvivors = array of TTyTreeSurvivor;

  TTyTreeEscalationReport = record
    Outcome: TProcessStopOutcome;
    Survivors: TTyTreeSurvivors;
  end;

  TTyTreeEscalationLog = array of string;

  TTyProcessTreeSession = class(TProcessSession)
  private
    FDescendants: TTyTreeSurvivors;
    FGracefulDeadlineMs: QWord;
    FInputOpen: Boolean;
    FInterruptDeadlineMs: QWord;
    FJob: THandle;
    FLog: TTyTreeEscalationLog;
    FSurvivors: TTyTreeSurvivors;
    FTreeDeadline: QWord;
    FTreeDeadlineMs: QWord;
    FTreeStage: TTyTreeStopStage;
    function GetEscalationReport: TTyTreeEscalationReport;
    function GetJobOwned: Boolean;
    function GetProcessId: DWord;
    function GetReportText: string;
    function GetStopSettled: Boolean;
    procedure AdvanceTreeStop(AChildAlive: Boolean);
    procedure CloseOwnedJob;
    procedure CollectTreeSurvivors;
    procedure CreateOwnedJob(const AExecutable: string);
    procedure FinishTreeReport;
    procedure KillProcessById(AProcessId: DWord);
    procedure RaiseJobFailure(const AAction, AExecutable: string);
    procedure ShutdownUnownedChild;
  protected
    function CheckDescendantAlive(APid: DWord;
      out AVerifiable: Boolean): Boolean; virtual;
    procedure EscalateStop; override;
    procedure LogTreeStage(const AStage: string);
    procedure RequestInterrupt; virtual;
    procedure RequestGracefulClose; virtual;
    procedure TerminateOwnedTree; virtual;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Detach; override;
    procedure NoteDescendant(AProcessId: DWord; const AReason: string);
    procedure Poll; override;
    procedure RequestStop; override;
    procedure Start(const ASpec: TProcessSpec); override;
    property EscalationLog: TTyTreeEscalationLog read FLog;
    property EscalationReport: TTyTreeEscalationReport
      read GetEscalationReport;
    property GracefulDeadlineMs: QWord read FGracefulDeadlineMs
      write FGracefulDeadlineMs;
    property InterruptDeadlineMs: QWord read FInterruptDeadlineMs
      write FInterruptDeadlineMs;
    property JobOwned: Boolean read GetJobOwned;
    property ProcessId: DWord read GetProcessId;
    property ReportText: string read GetReportText;
    property StopSettled: Boolean read GetStopSettled;
    property TreeDeadlineMs: QWord read FTreeDeadlineMs
      write FTreeDeadlineMs;
  end;

  ITyProcessRunner = interface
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

  ITyProcessFactory = interface
    function CreateRunner: ITyProcessRunner;
  end;

  TProcessSessionFactory = class(TInterfacedObject, ITyProcessFactory)
  public
    function CreateRunner: ITyProcessRunner;
  end;

  TTyProcessTreeFactory = class(TInterfacedObject, ITyProcessFactory)
  public
    function CreateRunner: ITyProcessRunner;
  end;

function FormatProcessCommand(const ASpec: TProcessSpec): string;
function FormatTreeEscalationReport(
  const AReport: TTyTreeEscalationReport): string;
function CheckProcessAlive(APid: DWord): Boolean;

implementation

uses
  Pipes{$IFDEF WINDOWS}, Windows{$ELSE}, BaseUnix{$ENDIF};

type
  TProcessSessionRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FSession: TProcessSession;
  public
    constructor Create(ASession: TProcessSession);
    destructor Destroy; override;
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

  ETyProcessError = class(Exception);

{$IFDEF WINDOWS}
type
  TTyJobBasicLimits = record
    PerProcessUserTimeLimit: Int64;
    PerJobUserTimeLimit: Int64;
    LimitFlags: DWord;
    LimitFlagsPad: DWord;
    MinimumWorkingSetSize: QWord;
    MaximumWorkingSetSize: QWord;
    ActiveProcessLimit: DWord;
    ActiveProcessLimitPad: DWord;
    Affinity: QWord;
    PriorityClass: DWord;
    SchedulingClass: DWord;
  end;

  TTyJobIoCounters = record
    ReadOperationCount: QWord;
    WriteOperationCount: QWord;
    OtherOperationCount: QWord;
    ReadTransferCount: QWord;
    WriteTransferCount: QWord;
    OtherTransferCount: QWord;
  end;

  TTyJobExtendedLimits = record
    Basic: TTyJobBasicLimits;
    Io: TTyJobIoCounters;
    ProcessMemoryLimit: QWord;
    JobMemoryLimit: QWord;
    PeakProcessMemoryUsed: QWord;
    PeakJobMemoryUsed: QWord;
  end;

const
  TreeJobExtendedLimitClass = DWord(9);
  TreeJobLimitKillOnJobClose = DWord($2000);

function CreateJobObjectA(lpJobAttributes: Pointer;
  lpName: PAnsiChar): THandle; external 'kernel32' name 'CreateJobObjectA';
function SetInformationJobObject(hJob: THandle;
  JobObjectInformationClass: DWord; lpJobObjectInformation: Pointer;
  cbJobObjectInformationLength: DWord): BOOL;
  external 'kernel32' name 'SetInformationJobObject';
function AssignProcessToJobObject(hJob: THandle;
  hProcess: THandle): BOOL;
  external 'kernel32' name 'AssignProcessToJobObject';
{$ENDIF}

function PipeHasBytes(AStream: TInputPipeStream): Boolean;
begin
  Result := Assigned(AStream) and (AStream.NumBytesAvailable > 0);
end;

function ReadBounded(AStream: TInputPipeStream; ALimit: SizeUInt): UTF8String;
var
  Available: DWord;
  BytesRead, BytesToRead: LongInt;
begin
  Result := '';
  if not Assigned(AStream) or (ALimit = 0) then
    Exit;
  Available := AStream.NumBytesAvailable;
  if Available = 0 then
    Exit;
  if SizeUInt(Available) > ALimit then
    BytesToRead := LongInt(ALimit)
  else
    BytesToRead := LongInt(Available);
  SetLength(Result, BytesToRead);
  BytesRead := AStream.Read(Result[1], BytesToRead);
  if BytesRead <= 0 then
    Exit('');
  SetLength(Result, BytesRead);
end;

function QuoteForDisplay(const AValue: string): string;
begin
  if (AValue <> '') and (Pos(' ', AValue) = 0) then
    Result := AValue
  else
    Result := '"' + AValue + '"';
end;

constructor TProcessSessionRunner.Create(ASession: TProcessSession);
begin
  inherited Create;
  FSession := ASession;
end;

destructor TProcessSessionRunner.Destroy;
begin
  FSession.Free;
  inherited Destroy;
end;

function TProcessSessionRunner.IsRunning: Boolean;
begin
  Result := FSession.Running;
end;

function TProcessSessionRunner.OwnedProcessId: DWord;
begin
  Result := FSession.ProcessId;
end;

function TProcessSessionRunner.StopOutcome: TProcessStopOutcome;
begin
  Result := FSession.StopOutcome;
end;

procedure TProcessSessionRunner.Detach;
begin
  FSession.Detach;
end;

procedure TProcessSessionRunner.Poll;
begin
  FSession.Poll;
end;

procedure TProcessSessionRunner.RequestStop;
begin
  FSession.RequestStop;
end;

procedure TProcessSessionRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FSession.OnChunk := AOnChunk;
end;

procedure TProcessSessionRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FSession.OnExit := AOnExit;
end;

procedure TProcessSessionRunner.Start(const ASpec: TProcessSpec);
begin
  FSession.Start(ASpec);
end;
procedure TProcessSessionRunner.WriteLine(const AText: string);
begin
  FSession.WriteLine(AText);
end;


function TProcessSessionFactory.CreateRunner: ITyProcessRunner;
begin
  Result := TProcessSessionRunner.Create(TProcessSession.Create);
end;

function TTyProcessTreeFactory.CreateRunner: ITyProcessRunner;
begin
  Result := TProcessSessionRunner.Create(TTyProcessTreeSession.Create);
end;

function CheckProcessAlive(APid: DWord): Boolean;
{$IFDEF WINDOWS}
var
  ChildExit: DWord;
  Handle: THandle;
{$ENDIF}
begin
  {$IFNDEF WINDOWS}
  Result := False;
  {$ELSE}
  Result := False;
  if APid = 0 then
    Exit;
  Handle := Windows.OpenProcess(PROCESS_QUERY_INFORMATION, False, APid);
  if Handle = 0 then
    Exit;
  try
    if Windows.GetExitCodeProcess(Handle, ChildExit) then
      Result := ChildExit = STILL_ACTIVE;
  finally
    Windows.CloseHandle(Handle);
  end;
  {$ENDIF}
end;

function FormatProcessCommand(const ASpec: TProcessSpec): string;
var
  I: Integer;
begin
  Result := QuoteForDisplay(ASpec.Executable);
  for I := 0 to High(ASpec.Arguments) do
    Result := Result + ' ' + QuoteForDisplay(ASpec.Arguments[I]);
end;

destructor TProcessSession.Destroy;
begin
  if Assigned(FProcess) then
  begin
    if not FExitObserved and FProcess.Running then
    begin
      TerminateOwnedChild;
      FProcess.WaitOnExit(DWord(ProcessStopForcedDeadlineMs));
      if FProcess.Running then
        ForceTerminateOwnedChild;
    end;
    FreeAndNil(FWriter);
    FProcess.Free;
  end;
  inherited Destroy;
end;

function TProcessSession.GetRunning: Boolean;
begin
  Result := Assigned(FProcess) and not FExitObserved;
end;

function TProcessSession.GetOwnedProcessId: DWord;
begin
  Result := OwnedProcessId;
end;

function TProcessSession.GetStdOutText: UTF8String;
begin
  if FStdOutTruncated then
    Result := ProcessTruncationMarker + FStdOutText
  else
    Result := FStdOutText;
end;

function TProcessSession.GetStdErrText: UTF8String;
begin
  if FStdErrTruncated then
    Result := ProcessTruncationMarker + FStdErrText
  else
    Result := FStdErrText;
end;

function TProcessSession.HasBufferedOutput: Boolean;
begin
  Result := PipeHasBytes(FProcess.Output) or PipeHasBytes(FProcess.Stderr);
end;

procedure TProcessSession.Retain(var AText: UTF8String;
  var ATruncated: Boolean; const AChunk: UTF8String);
var
  Allowance, MarkerBytes, TextBytes: SizeUInt;
begin
  if FMaxBufferedBytes = ProcessPassesOutput then
    Exit;
  AText := AText + AChunk;
  TextBytes := SizeUInt(Length(AText));
  if not ATruncated and (TextBytes <= FMaxBufferedBytes) then
    Exit;
  MarkerBytes := SizeUInt(Length(ProcessTruncationMarker));
  if MarkerBytes >= FMaxBufferedBytes then
    Allowance := 0
  else
    Allowance := FMaxBufferedBytes - MarkerBytes;
  ATruncated := True;
  if TextBytes > Allowance then
    Delete(AText, 1, SizeInt(TextBytes - Allowance));
end;

procedure TProcessSession.DrainStream(AIsStdErr: Boolean);
var
  Chunk: UTF8String;
  DiscardIsNew, DiscardedBefore: Boolean;
  Remaining: SizeUInt;
begin
  Remaining := ProcessReadLimitPerPollBytes;
  if FMaxBufferedBytes = ProcessPassesOutput then
    Remaining := ProcessPassLimitPerPollBytes;
  while Remaining > 0 do
  begin
    if AIsStdErr then
      Chunk := ReadBounded(FProcess.Stderr, Remaining)
    else
      Chunk := ReadBounded(FProcess.Output, Remaining);
    if Chunk = '' then
      Exit;
    Dec(Remaining, SizeUInt(Length(Chunk)));
    if AIsStdErr then
    begin
      DiscardedBefore := FStdErrTruncated;
      Retain(FStdErrText, FStdErrTruncated, Chunk);
      DiscardIsNew := FStdErrTruncated and not DiscardedBefore;
    end
    else
    begin
      DiscardedBefore := FStdOutTruncated;
      Retain(FStdOutText, FStdOutTruncated, Chunk);
      DiscardIsNew := FStdOutTruncated and not DiscardedBefore;
    end;
    if Assigned(FOnChunk) then
    begin
      if DiscardIsNew then
        FOnChunk(Self, ProcessTruncationMarker, AIsStdErr);
      FOnChunk(Self, Chunk, AIsStdErr);
    end;
  end;
end;

procedure TProcessSession.ForceTerminateOwnedChild;
begin
  {$IFDEF WINDOWS}
  Windows.TerminateProcess(FProcess.ProcessHandle,
    ProcessTerminationExitCode);
  {$ELSE}
  FpKill(FProcess.ProcessID, SIGKILL);
  {$ENDIF}
end;

procedure TProcessSession.TerminateOwnedChild;
begin
  FProcess.Terminate(ProcessTerminationExitCode);
end;

function TProcessSession.OwnedProcessHandle: THandle;
begin
  if Assigned(FProcess) then
    Result := FProcess.ProcessHandle
  else
    Result := 0;
end;

function TProcessSession.OwnedProcessId: DWord;
begin
  if Assigned(FProcess) then
    Result := FProcess.ProcessID
  else
    Result := 0;
end;

procedure TProcessSession.EndChildInput;
begin
  FProcess.CloseInput;
end;

procedure TProcessSession.CloseOwnedInput;
begin
  if not Assigned(FProcess) then
    Exit;
  if Assigned(FWriter) then
    FWriter.EndAfterQueue
  else
    EndChildInput;
end;

procedure TProcessSession.SetStopOutcome(AValue: TProcessStopOutcome);
begin
  FStopOutcome := AValue;
end;

function TProcessSession.ForcedStopDeadlineMs: QWord;
begin
  Result := ProcessStopForcedDeadlineMs;
end;

function TProcessSession.StopRequestDeadlineMs: QWord;
begin
  Result := ProcessStopRequestDeadlineMs;
end;

procedure TProcessSession.ForceChildTermination;
begin
  ForceTerminateOwnedChild;
end;

procedure TProcessSession.RequestChildTermination;
begin
  TerminateOwnedChild;
end;

procedure TProcessSession.EscalateStop;
begin
  if GetTickCount64 < FStopDeadline then
    Exit;
  if FForcedTermination then
  begin
    FStopOutcome := psoDeadlineExceeded;
    Exit;
  end;
  FForcedTermination := True;
  ForceChildTermination;
  FStopDeadline := GetTickCount64 + ForcedStopDeadlineMs;
end;

procedure TProcessSession.ObserveExit;
begin
  FExitObserved := True;
  FExitCode := FProcess.ExitStatus;
  if FStopOutcome = psoPending then
    FStopOutcome := psoStopped;
  if Assigned(FOnExit) then
    FOnExit(Self, FExitCode);
end;

procedure TProcessSession.Detach;
begin
  if not GetRunning then
    Exit;
  FreeAndNil(FWriter);
  FreeAndNil(FProcess);
  FForcedTermination := False;
  FStopDeadline := 0;
  FStopOutcome := psoNone;
end;

procedure TProcessSession.Poll;
var
  ChildWasRunning: Boolean;
begin
  if not Assigned(FProcess) or FExitObserved then
    Exit;
  ChildWasRunning := FProcess.Running;
  DrainStream(False);
  DrainStream(True);
  if not ChildWasRunning then
  begin
    if not HasBufferedOutput then
      ObserveExit;
    Exit;
  end;
  if FStopOutcome = psoPending then
    EscalateStop;
end;

procedure TProcessSession.RequestStop;
begin
  if not Assigned(FProcess) or FExitObserved then
    Exit;
  if FStopOutcome <> psoNone then
    Exit;
  FStopOutcome := psoPending;
  FForcedTermination := False;
  FStopDeadline := GetTickCount64 + StopRequestDeadlineMs;
  RequestChildTermination;
end;

procedure TProcessSession.WriteLine(const AText: string);
begin
  WriteBytes(UTF8String(AText) + #10);
end;

procedure TProcessSession.WriteBytes(const AData: UTF8String);
begin
  if not Running then
    raise ETyProcessError.Create(
      'No process is running in this session to write to');
  if not Assigned(FWriter) then
    FWriter := TTyPipeWriter.Create(FProcess.Input, @EndChildInput);
  FWriter.Enqueue(AData);
end;

procedure ApplySpecEnvironment(AProcess: TProcess;
  const ASpec: TProcessSpec);
var
  Merged: TStringList;
  I: Integer;
begin
  if Length(ASpec.Environment) = 0 then
    Exit;
  Merged := TStringList.Create;
  try
    for I := 1 to GetEnvironmentVariableCount do
      Merged.Add(string(GetEnvironmentString(I)));
    for I := 0 to High(ASpec.Environment) do
      if ASpec.Environment[I].Name <> '' then
        Merged.Values[ASpec.Environment[I].Name] :=
          ASpec.Environment[I].Value;
    AProcess.Environment.Assign(Merged);
  finally
    Merged.Free;
  end;
end;

procedure TProcessSession.Start(const ASpec: TProcessSpec);
var
  I: Integer;
begin
  if Running then
    raise ETyProcessError.Create(
      'A process is already running in this session');
  if ASpec.Executable = '' then
    raise ETyProcessError.Create(
      'Cannot start a process without an executable');

  FreeAndNil(FWriter);
  FreeAndNil(FProcess);
  FExitCode := 0;
  FExitObserved := False;
  FForcedTermination := False;
  FStdErrText := '';
  FStdErrTruncated := False;
  FStdOutText := '';
  FStdOutTruncated := False;
  FStopDeadline := 0;
  FStopOutcome := psoNone;
  if ASpec.MaxBufferedBytes = 0 then
    FMaxBufferedBytes := ProcessRetentionDefaultBytes
  else if ASpec.MaxBufferedBytes < SizeUInt(Length(ProcessTruncationMarker)) then
    FMaxBufferedBytes := SizeUInt(Length(ProcessTruncationMarker))
  else
    FMaxBufferedBytes := ASpec.MaxBufferedBytes;

  FProcess := TProcess.Create(nil);
  FProcess.Executable := ASpec.Executable;
  for I := 0 to High(ASpec.Arguments) do
    FProcess.Parameters.Add(ASpec.Arguments[I]);
  if ASpec.WorkingDirectory <> '' then
    FProcess.CurrentDirectory := ASpec.WorkingDirectory;
  ApplySpecEnvironment(FProcess, ASpec);
  FProcess.PipeBufferSize := Cardinal(ProcessPipeBufferBytes);
  FProcess.Options := [poUsePipes, poNoConsole];
  try
    FProcess.Execute;
  except
    on E: Exception do
    begin
      FreeAndNil(FProcess);
      raise ETyProcessError.Create('Could not start process ' +
        ASpec.Executable + ': ' + E.Message);
    end;
  end;
  if not ASpec.KeepInputOpen then
    FProcess.CloseInput;
end;

function FormatTreeEscalationReport(
  const AReport: TTyTreeEscalationReport): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(AReport.Survivors) do
    Result := Result + 'ORPHAN-PID=' +
      IntToStr(AReport.Survivors[I].ProcessId) + ' REASON=' +
      AReport.Survivors[I].Reason + ' SURVIVED=1' + #10;
end;

constructor TTyProcessTreeSession.Create;
begin
  inherited Create;
  FInterruptDeadlineMs := TreeInterruptDeadlineMs;
  FGracefulDeadlineMs := TreeGracefulDeadlineMs;
  FTreeDeadlineMs := TreeKillDeadlineMs;
  FTreeStage := tssIdle;
end;

destructor TTyProcessTreeSession.Destroy;
begin
  CloseOwnedJob;
  inherited Destroy;
end;

function TTyProcessTreeSession.GetEscalationReport: TTyTreeEscalationReport;
begin
  Result.Outcome := StopOutcome;
  Result.Survivors := FSurvivors;
end;

function TTyProcessTreeSession.GetJobOwned: Boolean;
begin
  Result := FJob <> 0;
end;

function TTyProcessTreeSession.GetProcessId: DWord;
begin
  Result := OwnedProcessId;
end;

function TTyProcessTreeSession.GetReportText: string;
begin
  Result := FormatTreeEscalationReport(GetEscalationReport);
end;

function TTyProcessTreeSession.GetStopSettled: Boolean;
begin
  Result := FTreeStage = tssReportReady;
end;

procedure TTyProcessTreeSession.LogTreeStage(const AStage: string);
begin
  SetLength(FLog, Length(FLog) + 1);
  FLog[High(FLog)] := AStage;
end;

procedure TTyProcessTreeSession.CloseOwnedJob;
begin
  {$IFDEF WINDOWS}
  if FJob <> 0 then
  begin
    Windows.CloseHandle(FJob);
    FJob := 0;
  end;
  {$ELSE}
  FJob := 0;
  {$ENDIF}
end;

procedure TTyProcessTreeSession.RaiseJobFailure(const AAction,
  AExecutable: string);
var
  Code: DWord;
begin
  {$IFDEF WINDOWS}
  Code := Windows.GetLastError;
  {$ELSE}
  Code := 0;
  {$ENDIF}
  raise ETyProcessError.Create('Could not ' + AAction + ' ' + AExecutable +
    ' (Win32 ' + IntToStr(Code) + ': ' + SysErrorMessage(LongInt(Code)) + ')');
end;

procedure TTyProcessTreeSession.ShutdownUnownedChild;
var
  ChildHandle: THandle;
begin
  if not Running then
    Exit;
  ChildHandle := OwnedProcessHandle;
  TerminateOwnedChild;
  {$IFDEF WINDOWS}
  if ChildHandle <> 0 then
    Windows.WaitForSingleObject(ChildHandle,
      DWord(ProcessStopForcedDeadlineMs));
  {$ENDIF}
end;

procedure TTyProcessTreeSession.CreateOwnedJob(const AExecutable: string);
{$IFDEF WINDOWS}
var
  Limits: TTyJobExtendedLimits;
{$ENDIF}
begin
  {$IFNDEF WINDOWS}
  FJob := 0;
  {$ELSE}
  FJob := CreateJobObjectA(nil, nil);
  if FJob = 0 then
    RaiseJobFailure('create the Job Object for', AExecutable);
  try
    Limits := Default(TTyJobExtendedLimits);
    Limits.Basic.LimitFlags := TreeJobLimitKillOnJobClose;
    if not SetInformationJobObject(FJob, TreeJobExtendedLimitClass,
      @Limits, SizeOf(Limits)) then
      RaiseJobFailure('apply Job Object limits to', AExecutable);
    if not AssignProcessToJobObject(FJob, OwnedProcessHandle) then
      RaiseJobFailure('assign', AExecutable);
  except
    CloseOwnedJob;
    raise;
  end;
  {$ENDIF}
end;

procedure TTyProcessTreeSession.Detach;
{$IFDEF WINDOWS}
var
  Limits: TTyJobExtendedLimits;
{$ENDIF}
begin
  if not Running then
    Exit;
  {$IFDEF WINDOWS}
  Limits := Default(TTyJobExtendedLimits);
  if not SetInformationJobObject(FJob, TreeJobExtendedLimitClass, @Limits,
    SizeOf(Limits)) then
    RaiseJobFailure('let go of', 'the process');
  {$ENDIF}
  inherited Detach;
  CloseOwnedJob;
  FTreeStage := tssIdle;
end;

procedure TTyProcessTreeSession.KillProcessById(AProcessId: DWord);
{$IFDEF WINDOWS}
var
  Handle: THandle;
{$ENDIF}
begin
  if AProcessId = 0 then
    Exit;
  {$IFDEF WINDOWS}
  Handle := Windows.OpenProcess(PROCESS_TERMINATE, False, AProcessId);
  if Handle = 0 then
    Exit;
  try
    Windows.TerminateProcess(Handle, ProcessTerminationExitCode);
  finally
    Windows.CloseHandle(Handle);
  end;
  {$ENDIF}
end;

function TTyProcessTreeSession.CheckDescendantAlive(APid: DWord;
  out AVerifiable: Boolean): Boolean;
{$IFDEF WINDOWS}
var
  ChildExit: DWord;
  Handle: THandle;
{$ENDIF}
begin
  {$IFNDEF WINDOWS}
  AVerifiable := False;
  Result := True;
  {$ELSE}
  AVerifiable := True;
  Result := False;
  if APid = 0 then
    Exit;
  Handle := Windows.OpenProcess(PROCESS_QUERY_INFORMATION, False, APid);
  if Handle = 0 then
  begin
    if Windows.GetLastError = ERROR_ACCESS_DENIED then
    begin
      AVerifiable := False;
      Result := True;
    end;
    Exit;
  end;
  try
    if Windows.GetExitCodeProcess(Handle, ChildExit) then
      Result := ChildExit = STILL_ACTIVE
    else
    begin
      AVerifiable := False;
      Result := True;
    end;
  finally
    Windows.CloseHandle(Handle);
  end;
  {$ENDIF}
end;

procedure TTyProcessTreeSession.NoteDescendant(AProcessId: DWord;
  const AReason: string);
var
  I: Integer;
begin
  if AProcessId = 0 then
    Exit;
  for I := 0 to High(FDescendants) do
    if FDescendants[I].ProcessId = AProcessId then
    begin
      FDescendants[I].Reason := AReason;
      Exit;
    end;
  SetLength(FDescendants, Length(FDescendants) + 1);
  FDescendants[High(FDescendants)].ProcessId := AProcessId;
  FDescendants[High(FDescendants)].Reason := AReason;
end;

procedure TTyProcessTreeSession.RequestInterrupt;
begin
  if FInputOpen then
  begin
    CloseOwnedInput;
    FInputOpen := False;
  end;
end;

procedure TTyProcessTreeSession.RequestGracefulClose;
begin
  if Running then
    TerminateOwnedChild;
end;

procedure TTyProcessTreeSession.TerminateOwnedTree;
begin
  if Running then
    TerminateOwnedChild;
  CloseOwnedJob;
end;

procedure TTyProcessTreeSession.CollectTreeSurvivors;
var
  I: Integer;
  Survivor: TTyTreeSurvivor;
  Verifiable: Boolean;
begin
  SetLength(FSurvivors, 0);
  if OwnedProcessId <> 0 then
  begin
    if CheckDescendantAlive(OwnedProcessId, Verifiable) then
    begin
      Survivor.ProcessId := OwnedProcessId;
      if Verifiable then
      begin
        Survivor.Reason := TreeSurvivorReasonDeadlineExceeded;
        TerminateOwnedChild;
      end
      else
        Survivor.Reason := TreeSurvivorReasonUnverifiable;
      SetLength(FSurvivors, Length(FSurvivors) + 1);
      FSurvivors[High(FSurvivors)] := Survivor;
    end;
  end;
  for I := 0 to High(FDescendants) do
  begin
    if not CheckDescendantAlive(FDescendants[I].ProcessId, Verifiable) then
      Continue;
    Survivor.ProcessId := FDescendants[I].ProcessId;
    if Verifiable then
    begin
      Survivor.Reason := FDescendants[I].Reason;
      KillProcessById(FDescendants[I].ProcessId);
    end
    else
      Survivor.Reason := TreeSurvivorReasonUnverifiable;
    SetLength(FSurvivors, Length(FSurvivors) + 1);
    FSurvivors[High(FSurvivors)] := Survivor;
  end;
end;

procedure TTyProcessTreeSession.FinishTreeReport;
begin
  FTreeStage := tssReportReady;
  CollectTreeSurvivors;
  if StopOutcome = psoPending then
  begin
    if Length(FSurvivors) = 0 then
      SetStopOutcome(psoStopped)
    else
      SetStopOutcome(psoDeadlineExceeded);
  end;
end;

procedure TTyProcessTreeSession.AdvanceTreeStop(AChildAlive: Boolean);
begin
  if (FTreeStage = tssIdle) or (FTreeStage = tssReportReady) then
    Exit;
  if GetTickCount64 < FTreeDeadline then
    Exit;
  case FTreeStage of
    tssInterruptSent:
      begin
        if AChildAlive then
        begin
          RequestGracefulClose;
          LogTreeStage('graceful-close');
        end;
        FTreeStage := tssGracefulCloseSent;
        FTreeDeadline := GetTickCount64 + FGracefulDeadlineMs;
      end;
    tssGracefulCloseSent:
      begin
        TerminateOwnedTree;
        LogTreeStage('tree-terminate');
        FTreeStage := tssTreeTerminated;
        FTreeDeadline := GetTickCount64 + FTreeDeadlineMs;
      end;
    tssTreeTerminated:
      FinishTreeReport;
  end;
end;

procedure TTyProcessTreeSession.EscalateStop;
begin
  AdvanceTreeStop(True);
end;

procedure TTyProcessTreeSession.Poll;
var
  ChildWasAlive: Boolean;
begin
  ChildWasAlive := Running;
  inherited Poll;
  if ChildWasAlive then
    Exit;
  if (FTreeStage = tssIdle) or (FTreeStage = tssReportReady) then
    Exit;
  AdvanceTreeStop(False);
end;

procedure TTyProcessTreeSession.RequestStop;
begin
  if not Running then
  begin
    if FTreeStage = tssIdle then
      FTreeStage := tssReportReady;
    Exit;
  end;
  if StopOutcome <> psoNone then
    Exit;
  FTreeStage := tssInterruptSent;
  FTreeDeadline := GetTickCount64 + FInterruptDeadlineMs;
  RequestInterrupt;
  LogTreeStage('interrupt');
  SetStopOutcome(psoPending);
end;

procedure TTyProcessTreeSession.Start(const ASpec: TProcessSpec);
begin
  inherited Start(ASpec);
  FInputOpen := ASpec.KeepInputOpen;
  FTreeStage := tssIdle;
  SetLength(FDescendants, 0);
  SetLength(FSurvivors, 0);
  SetLength(FLog, 0);
  FTreeDeadline := 0;
  try
    CreateOwnedJob(ASpec.Executable);
  except
    ShutdownUnownedChild;
    raise;
  end;
end;

end.
