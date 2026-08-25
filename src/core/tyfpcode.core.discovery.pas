unit tyfpcode.core.discovery;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.core.toolchain;

const
  DiscoveryFpcVersionSwitch = '-iV';
  DiscoveryFpcTargetCpuSwitch = '-iTP';
  DiscoveryFpcTargetOsSwitch = '-iTO';
  DiscoveryLazBuildVersionSwitch = '--version';
  DiscoveryMessageNoCandidate = 'no executable was found';
  DiscoveryMessageNoOutput = 'the probe produced no output';
  DiscoveryMessageTimedOut = 'the probe timed out';
  DiscoveryMessageExitCode = 'the probe exited with code ';
  DiscoveryMessageStartFailed = 'the probe could not be started: ';

type
  TTyDiscoveryTarget = (tdtFpcCompiler, tdtLazBuild);

  TTyDiscoveryPhase = (tdpIdle, tdpRunning, tdpComplete);

  TTyDiscoveryTargetState = record
    Executable: string;
    Version: string;
    TargetCpu: string;
    TargetOs: string;
    Failure: string;
    Finished: Boolean;
  end;

  TTyDiscoveryEvent = procedure(Sender: TObject) of object;

  TTyProbeQueue = class
  private
    FCandidate: string;
    FDeadline: QWord;
    FDeadlineMs: QWord;
    FExitCode: Integer;
    FExitObserved: Boolean;
    FFailure: string;
    FFinished: Boolean;
    FOutput: UTF8String;
    FProcesses: ITyProcessFactory;
    FRunner: ITyProcessRunner;
    FStopRequested: Boolean;
    FSwitchIndex: Integer;
    FSwitches: TStringList;
    FValues: TStringList;
    function GetValue(AIndex: Integer): string;
    procedure Fail(const AReason: string);
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure RecordProbeValue;
    procedure ReleaseRunner;
    procedure StartNextProbe;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ASwitches: array of string);
    destructor Destroy; override;
    procedure Launch(const ACandidate: string; ADeadlineMs: QWord);
    procedure Poll;
    property Candidate: string read FCandidate;
    property Failure: string read FFailure;
    property Finished: Boolean read FFinished;
    property Values[AIndex: Integer]: string read GetValue;
  end;

  TTyToolchainDiscovery = class
  private
    FCompleteNotified: Boolean;
    FFpc: TTyProbeQueue;
    FLazBuild: TTyProbeQueue;
    FOnComplete: TTyDiscoveryEvent;
    FOrigin: TTyToolchainOrigin;
    FPhase: TTyDiscoveryPhase;
    FProbeDeadlineMs: QWord;
    procedure NotifyWhenComplete;
  public
    constructor Create(const AProcesses: ITyProcessFactory);
    destructor Destroy; override;
    function Identity: TFpcToolchainIdentity;
    function State(ATarget: TTyDiscoveryTarget): TTyDiscoveryTargetState;
    procedure Poll;
    procedure Start(const AFpcCandidate, ALazBuildCandidate: string;
      AOrigin: TTyToolchainOrigin);
    property OnComplete: TTyDiscoveryEvent read FOnComplete write FOnComplete;
    property Phase: TTyDiscoveryPhase read FPhase;
    property ProbeDeadlineMs: QWord read FProbeDeadlineMs
      write FProbeDeadlineMs;
  end;

implementation

constructor TTyProbeQueue.Create(const AProcesses: ITyProcessFactory;
  const ASwitches: array of string);
var
  I: Integer;
begin
  inherited Create;
  FProcesses := AProcesses;
  FSwitches := TStringList.Create;
  FValues := TStringList.Create;
  for I := Low(ASwitches) to High(ASwitches) do
    FSwitches.Add(ASwitches[I]);
end;

destructor TTyProbeQueue.Destroy;
begin
  ReleaseRunner;
  FValues.Free;
  FSwitches.Free;
  FProcesses := nil;
  inherited Destroy;
end;

function TTyProbeQueue.GetValue(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FValues.Count) then
    Exit('');
  Result := FValues[AIndex];
end;

procedure TTyProbeQueue.ReleaseRunner;
begin
  if not Assigned(FRunner) then
    Exit;
  FRunner.SetOnChunk(nil);
  FRunner.SetOnExit(nil);
  FRunner := nil;
end;

procedure TTyProbeQueue.Fail(const AReason: string);
begin
  FFailure := AReason;
  FFinished := True;
  ReleaseRunner;
end;

procedure TTyProbeQueue.HandleChunk(Sender: TObject; const AText: UTF8String;
  AIsStdErr: Boolean);
begin
  FOutput := FOutput + AText;
end;

procedure TTyProbeQueue.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExitCode := AExitCode;
  FExitObserved := True;
end;

procedure TTyProbeQueue.StartNextProbe;
var
  Spec: TProcessSpec;
begin
  if FSwitchIndex >= FSwitches.Count then
  begin
    FFinished := True;
    ReleaseRunner;
    Exit;
  end;
  FOutput := '';
  FExitCode := 0;
  FExitObserved := False;
  FStopRequested := False;
  FDeadline := GetTickCount64 + FDeadlineMs;
  Spec.Executable := FCandidate;
  SetLength(Spec.Arguments, 1);
  Spec.Arguments[0] := FSwitches[FSwitchIndex];
  Spec.WorkingDirectory := ExtractFileDir(FCandidate);
  Spec.MaxBufferedBytes := 0;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(Spec);
  except
    on E: Exception do
      Fail(DiscoveryMessageStartFailed + E.Message);
  end;
end;

procedure TTyProbeQueue.RecordProbeValue;
var
  Lines: TStringList;
  Value: string;
begin
  if FExitCode <> 0 then
  begin
    Fail(DiscoveryMessageExitCode + IntToStr(FExitCode));
    Exit;
  end;
  Value := '';
  Lines := TStringList.Create;
  try
    Lines.Text := Trim(string(FOutput));
    if Lines.Count > 0 then
      Value := Trim(Lines[0]);
  finally
    Lines.Free;
  end;
  if Value = '' then
  begin
    Fail(DiscoveryMessageNoOutput);
    Exit;
  end;
  FValues.Add(Value);
  ReleaseRunner;
  Inc(FSwitchIndex);
  StartNextProbe;
end;

procedure TTyProbeQueue.Launch(const ACandidate: string; ADeadlineMs: QWord);
begin
  FCandidate := ACandidate;
  FDeadlineMs := ADeadlineMs;
  if FCandidate = '' then
  begin
    Fail(DiscoveryMessageNoCandidate);
    Exit;
  end;
  FSwitchIndex := 0;
  StartNextProbe;
end;

procedure TTyProbeQueue.Poll;
begin
  if FFinished or not Assigned(FRunner) then
    Exit;
  FRunner.Poll;
  if FExitObserved then
  begin
    RecordProbeValue;
    Exit;
  end;
  if FStopRequested or (GetTickCount64 < FDeadline) then
    Exit;
  FStopRequested := True;
  FRunner.RequestStop;
  Fail(DiscoveryMessageTimedOut);
end;

constructor TTyToolchainDiscovery.Create(const AProcesses: ITyProcessFactory);
begin
  inherited Create;
  FProbeDeadlineMs := ProbeTimeoutMs;
  FPhase := tdpIdle;
  FFpc := TTyProbeQueue.Create(AProcesses, [DiscoveryFpcVersionSwitch,
    DiscoveryFpcTargetCpuSwitch, DiscoveryFpcTargetOsSwitch]);
  FLazBuild := TTyProbeQueue.Create(AProcesses,
    [DiscoveryLazBuildVersionSwitch]);
end;

destructor TTyToolchainDiscovery.Destroy;
begin
  FLazBuild.Free;
  FFpc.Free;
  inherited Destroy;
end;

procedure TTyToolchainDiscovery.NotifyWhenComplete;
begin
  if not (FFpc.Finished and FLazBuild.Finished) then
    Exit;
  FPhase := tdpComplete;
  if FCompleteNotified then
    Exit;
  FCompleteNotified := True;
  if Assigned(FOnComplete) then
    FOnComplete(Self);
end;

procedure TTyToolchainDiscovery.Start(const AFpcCandidate,
  ALazBuildCandidate: string; AOrigin: TTyToolchainOrigin);
begin
  if FPhase <> tdpIdle then
    Exit;
  FOrigin := AOrigin;
  FPhase := tdpRunning;
  FFpc.Launch(AFpcCandidate, FProbeDeadlineMs);
  FLazBuild.Launch(ALazBuildCandidate, FProbeDeadlineMs);
  NotifyWhenComplete;
end;

procedure TTyToolchainDiscovery.Poll;
begin
  if FPhase <> tdpRunning then
    Exit;
  FFpc.Poll;
  FLazBuild.Poll;
  NotifyWhenComplete;
end;

function TTyToolchainDiscovery.State(
  ATarget: TTyDiscoveryTarget): TTyDiscoveryTargetState;
begin
  Result := Default(TTyDiscoveryTargetState);
  if ATarget = tdtFpcCompiler then
  begin
    Result.Executable := FFpc.Candidate;
    Result.Version := FFpc.Values[0];
    Result.TargetCpu := FFpc.Values[1];
    Result.TargetOs := FFpc.Values[2];
    Result.Failure := FFpc.Failure;
    Result.Finished := FFpc.Finished;
    Exit;
  end;
  Result.Executable := FLazBuild.Candidate;
  Result.Version := FLazBuild.Values[0];
  Result.Failure := FLazBuild.Failure;
  Result.Finished := FLazBuild.Finished;
end;

function TTyToolchainDiscovery.Identity: TFpcToolchainIdentity;
begin
  Result := Default(TFpcToolchainIdentity);
  Result.Origin := FOrigin;
  Result.LazBuildPath := FLazBuild.Candidate;
  Result.LazBuildVersion := FLazBuild.Values[0];
  Result.LazBuildFailure := FLazBuild.Failure;
  if FFpc.Failure <> '' then
  begin
    Result.Compiler.ErrorReason := FFpc.Failure;
    Exit(StampToolchainIdentity(Result));
  end;
  Result.Compiler.Executable := FFpc.Candidate;
  Result.Compiler.Version := FFpc.Values[0];
  Result.Compiler.TargetCpu := FFpc.Values[1];
  Result.Compiler.TargetOs := FFpc.Values[2];
  Result.Compiler.ErrorReason := '';
  Result := StampToolchainIdentity(Result);
end;

end.
