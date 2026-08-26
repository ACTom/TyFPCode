unit tyfpcode.core.process;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process;

const
  ProcessReadLimitPerPollBytes = SizeUInt(64 * 1024);
  ProcessPipeBufferBytes = ProcessReadLimitPerPollBytes * 2;
  ProcessRetentionDefaultBytes = SizeUInt(1024 * 1024);
  ProcessStopRequestDeadlineMs = QWord(2000);
  ProcessStopForcedDeadlineMs = QWord(3000);
  ProcessTerminationExitCode = 1;
  ProcessTruncationMarker =
    '[TyFPCode discarded the oldest output to stay within the retention limit]'
    + #10;

type
  TProcessArguments = array of string;

  TProcessSpec = record
    Executable: string;
    Arguments: TProcessArguments;
    WorkingDirectory: string;
    MaxBufferedBytes: SizeUInt;
    KeepInputOpen: Boolean;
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
    function GetRunning: Boolean;
    function GetStdErrText: UTF8String;
    function GetStdOutText: UTF8String;
    function HasBufferedOutput: Boolean;
    procedure DrainStream(AIsStdErr: Boolean);
    procedure EscalateStop;
    procedure ForceTerminateOwnedChild;
    procedure ObserveExit;
    procedure Retain(var AText: UTF8String; var ATruncated: Boolean;
      const AChunk: UTF8String);
    procedure TerminateOwnedChild;
  protected
    function ForcedStopDeadlineMs: QWord; virtual;
    function StopRequestDeadlineMs: QWord; virtual;
    procedure ForceChildTermination; virtual;
    procedure RequestChildTermination; virtual;
  public
    destructor Destroy; override;
    procedure Poll;
    procedure RequestStop;
    procedure Start(const ASpec: TProcessSpec);
    procedure WriteLine(const AText: string);
    property ExitCode: Integer read FExitCode;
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

  ITyProcessRunner = interface
    function IsRunning: Boolean;
    function StopOutcome: TProcessStopOutcome;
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

function FormatProcessCommand(const ASpec: TProcessSpec): string;

implementation

uses
  Pipes{$IFDEF WINDOWS}, Windows{$ELSE}, BaseUnix{$ENDIF};

type
  TProcessSessionRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FSession: TProcessSession;
  public
    constructor Create;
    destructor Destroy; override;
    function IsRunning: Boolean;
    function StopOutcome: TProcessStopOutcome;
    procedure Poll;
    procedure RequestStop;
    procedure SetOnChunk(AOnChunk: TProcessChunkEvent);
    procedure SetOnExit(AOnExit: TProcessExitEvent);
    procedure Start(const ASpec: TProcessSpec);
    procedure WriteLine(const AText: string);
  end;

  ETyProcessError = class(Exception);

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

constructor TProcessSessionRunner.Create;
begin
  inherited Create;
  FSession := TProcessSession.Create;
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

function TProcessSessionRunner.StopOutcome: TProcessStopOutcome;
begin
  Result := FSession.StopOutcome;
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
  Result := TProcessSessionRunner.Create;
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
    FProcess.Free;
  end;
  inherited Destroy;
end;

function TProcessSession.GetRunning: Boolean;
begin
  Result := Assigned(FProcess) and not FExitObserved;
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
var
  Payload: UTF8String;
begin
  if not Running then
    raise ETyProcessError.Create(
      'No process is running in this session to write to');
  Payload := UTF8String(AText) + #10;
  if Length(Payload) > 0 then
    FProcess.Input.WriteBuffer(Payload[1], Length(Payload));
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

end.
