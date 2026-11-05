unit test_discovery;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.discovery, tyfpcode.core.process, tyfpcode.core.toolchain;

type
  TScriptedProbeResponse = record
    Switch: string;
    Output: string;
    ExitCode: Integer;
    NeverExits: Boolean;
  end;

  TScriptedProcessFactory = class(TInterfacedObject, ITyProcessFactory)
  private
    FCreatedCount: Integer;
    FInvocations: TStringList;
    FResponses: array of TScriptedProbeResponse;
    FStartFailure: string;
    FStopRequests: Integer;
    function ResponseIndex(const ASwitch: string): Integer;
  public
    constructor Create;
    destructor Destroy; override;
    function CreateRunner: ITyProcessRunner;
    function StartFailure: string;
    function TryResponse(const ASwitch: string;
      out AResponse: TScriptedProbeResponse): Boolean;
    procedure FailEveryStart(const AMessage: string);
    procedure RecordInvocation(const AExecutable, ASwitch: string);
    procedure RecordStopRequest;
    procedure Respond(const ASwitch, AOutput: string; AExitCode: Integer = 0);
    procedure RespondWithoutExiting(const ASwitch: string);
    property CreatedCount: Integer read FCreatedCount;
    property Invocations: TStringList read FInvocations;
    property StopRequests: Integer read FStopRequests;
  end;

  TScriptedProcessRunner = class(TInterfacedObject, ITyProcessRunner)
  private
    FDelivered: Boolean;
    FFactory: TScriptedProcessFactory;
    FOnChunk: TProcessChunkEvent;
    FOnExit: TProcessExitEvent;
    FResponse: TScriptedProbeResponse;
    FRunning: Boolean;
    FStopOutcome: TProcessStopOutcome;
  public
    constructor Create(AFactory: TScriptedProcessFactory);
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

  TDiscoveryTests = class(TTestCase)
  private
    FCompletions: Integer;
    FDiscovery: TTyToolchainDiscovery;
    FFactory: TScriptedProcessFactory;
    FFactoryRef: ITyProcessFactory;
    procedure DriveToCompletion(APolls: Integer);
    procedure HandleComplete(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure PollBeforeStartDoesNothing;
    procedure EachCompilerSwitchRunsInDeclaredOrder;
    procedure AnAbsentLazBuildStartsNoProcessAndFailsOnlyItsOwnTarget;
    procedure AnAbsentCompilerLeavesLazBuildDiscoverable;
    procedure ANonZeroProbeExitFailsOnlyItsOwnTarget;
    procedure AnUnstartableProbeFailsWithItsOwnReason;
    procedure AnEmptyProbeOutputIsAFailure;
    procedure ProbeDeadlineRequestsStopOnceAndReportsTimedOut;
    procedure PhaseBecomesCompleteOnlyWhenBothTargetsFinish;
    procedure OnCompleteFiresExactlyOnce;
    procedure IdentityCarriesTheProbedVersionTargetAndLazBuild;
    procedure IdentityIsInvalidWhenTheCompilerProbeFailed;
  end;

implementation

const
  ProbedFpcVersion = '3.2.2';
  ProbedTargetCpu = 'x86_64';
  ProbedTargetOs = 'win64';
  ProbedLazBuildVersion = '4.4';
  FpcCandidatePath = 'C:\toolchains\fpc\fpc.exe';
  LazBuildCandidatePath = 'C:\toolchains\lazarus\lazbuild.exe';

constructor TScriptedProcessFactory.Create;
begin
  inherited Create;
  FInvocations := TStringList.Create;
end;

destructor TScriptedProcessFactory.Destroy;
begin
  FInvocations.Free;
  SetLength(FResponses, 0);
  inherited Destroy;
end;

function TScriptedProcessFactory.CreateRunner: ITyProcessRunner;
begin
  Inc(FCreatedCount);
  Result := TScriptedProcessRunner.Create(Self);
end;

function TScriptedProcessFactory.StartFailure: string;
begin
  Result := FStartFailure;
end;

function TScriptedProcessFactory.TryResponse(const ASwitch: string;
  out AResponse: TScriptedProbeResponse): Boolean;
var
  I: Integer;
begin
  AResponse := Default(TScriptedProbeResponse);
  for I := 0 to High(FResponses) do
    if FResponses[I].Switch = ASwitch then
    begin
      AResponse := FResponses[I];
      Exit(True);
    end;
  AResponse.Switch := ASwitch;
  AResponse.ExitCode := 1;
  Result := False;
end;

procedure TScriptedProcessFactory.FailEveryStart(const AMessage: string);
begin
  FStartFailure := AMessage;
end;

procedure TScriptedProcessFactory.RecordInvocation(const AExecutable,
  ASwitch: string);
begin
  FInvocations.Add(ExtractFileName(AExecutable) + '|' + ASwitch);
end;

procedure TScriptedProcessFactory.RecordStopRequest;
begin
  Inc(FStopRequests);
end;

function TScriptedProcessFactory.ResponseIndex(const ASwitch: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FResponses) do
    if FResponses[I].Switch = ASwitch then
      Exit(I);
  SetLength(FResponses, Length(FResponses) + 1);
  Result := High(FResponses);
  FResponses[Result] := Default(TScriptedProbeResponse);
  FResponses[Result].Switch := ASwitch;
end;

procedure TScriptedProcessFactory.Respond(const ASwitch, AOutput: string;
  AExitCode: Integer);
var
  Index: Integer;
begin
  Index := ResponseIndex(ASwitch);
  FResponses[Index].Output := AOutput;
  FResponses[Index].ExitCode := AExitCode;
  FResponses[Index].NeverExits := False;
end;

procedure TScriptedProcessFactory.RespondWithoutExiting(const ASwitch: string);
var
  Index: Integer;
begin
  Index := ResponseIndex(ASwitch);
  FResponses[Index].Output := '';
  FResponses[Index].ExitCode := 0;
  FResponses[Index].NeverExits := True;
end;

constructor TScriptedProcessRunner.Create(AFactory: TScriptedProcessFactory);
begin
  inherited Create;
  FFactory := AFactory;
  FStopOutcome := psoNone;
end;

function TScriptedProcessRunner.IsRunning: Boolean;
begin
  Result := FRunning;
end;

function TScriptedProcessRunner.OwnedProcessId: DWord;
begin
  Result := 0;
end;

function TScriptedProcessRunner.StopOutcome: TProcessStopOutcome;
begin
  Result := FStopOutcome;
end;

procedure TScriptedProcessRunner.SetOnChunk(AOnChunk: TProcessChunkEvent);
begin
  FOnChunk := AOnChunk;
end;

procedure TScriptedProcessRunner.SetOnExit(AOnExit: TProcessExitEvent);
begin
  FOnExit := AOnExit;
end;

procedure TScriptedProcessRunner.WriteLine(const AText: string);
begin
end;

procedure TScriptedProcessRunner.Start(const ASpec: TProcessSpec);
begin
  FFactory.RecordInvocation(ASpec.Executable, ASpec.Arguments[0]);
  if FFactory.StartFailure <> '' then
    raise Exception.Create(FFactory.StartFailure);
  FFactory.TryResponse(ASpec.Arguments[0], FResponse);
  FDelivered := False;
  FRunning := True;
end;

procedure TScriptedProcessRunner.Detach;
begin
  FRunning := False;
end;

procedure TScriptedProcessRunner.Poll;
begin
  if not FRunning then
    Exit;
  if FResponse.NeverExits then
    Exit;
  if not FDelivered then
  begin
    FDelivered := True;
    if (FResponse.Output <> '') and Assigned(FOnChunk) then
      FOnChunk(Self, UTF8String(FResponse.Output), False);
  end;
  FRunning := False;
  if Assigned(FOnExit) then
    FOnExit(Self, FResponse.ExitCode);
end;

procedure TScriptedProcessRunner.RequestStop;
begin
  FFactory.RecordStopRequest;
  FStopOutcome := psoPending;
end;

procedure TDiscoveryTests.SetUp;
begin
  inherited SetUp;
  FCompletions := 0;
  FFactory := TScriptedProcessFactory.Create;
  FFactoryRef := FFactory;
  FFactory.Respond(DiscoveryFpcVersionSwitch, ProbedFpcVersion);
  FFactory.Respond(DiscoveryFpcTargetCpuSwitch, ProbedTargetCpu);
  FFactory.Respond(DiscoveryFpcTargetOsSwitch, ProbedTargetOs);
  FFactory.Respond(DiscoveryLazBuildVersionSwitch, ProbedLazBuildVersion);
  FDiscovery := TTyToolchainDiscovery.Create(FFactoryRef);
  FDiscovery.OnComplete := @HandleComplete;
end;

procedure TDiscoveryTests.TearDown;
begin
  FDiscovery.Free;
  FDiscovery := nil;
  FFactoryRef := nil;
  FFactory := nil;
  inherited TearDown;
end;

procedure TDiscoveryTests.HandleComplete(Sender: TObject);
begin
  Inc(FCompletions);
end;

procedure TDiscoveryTests.DriveToCompletion(APolls: Integer);
var
  I: Integer;
begin
  for I := 1 to APolls do
  begin
    if FDiscovery.Phase = tdpComplete then
      Exit;
    FDiscovery.Poll;
  end;
end;

procedure TDiscoveryTests.PollBeforeStartDoesNothing;
begin
  FDiscovery.Poll;
  AssertEquals('discovery is idle before it is started', Ord(tdpIdle),
    Ord(FDiscovery.Phase));
  AssertEquals('no process is created before discovery starts', 0,
    FFactory.CreatedCount);
end;

procedure TDiscoveryTests.EachCompilerSwitchRunsInDeclaredOrder;
begin
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  AssertEquals('four probes ran in total', 4, FFactory.Invocations.Count);
  AssertEquals('fpc.exe|' + DiscoveryFpcVersionSwitch,
    FFactory.Invocations[0]);
  AssertEquals('lazbuild.exe|' + DiscoveryLazBuildVersionSwitch,
    FFactory.Invocations[1]);
  AssertEquals('fpc.exe|' + DiscoveryFpcTargetCpuSwitch,
    FFactory.Invocations[2]);
  AssertEquals('fpc.exe|' + DiscoveryFpcTargetOsSwitch,
    FFactory.Invocations[3]);
end;

procedure TDiscoveryTests.
  AnAbsentLazBuildStartsNoProcessAndFailsOnlyItsOwnTarget;
begin
  FDiscovery.Start(FpcCandidatePath, '', ttoSearchPath);
  DriveToCompletion(16);
  AssertEquals('only the three compiler probes ran', 3,
    FFactory.CreatedCount);
  AssertEquals('the compiler target succeeded', '',
    FDiscovery.State(tdtFpcCompiler).Failure);
  AssertEquals('the compiler version was probed', ProbedFpcVersion,
    FDiscovery.State(tdtFpcCompiler).Version);
  AssertEquals('the absent lazbuild names its own reason',
    DiscoveryMessageNoCandidate, FDiscovery.State(tdtLazBuild).Failure);
  AssertTrue('an absent optional tool still yields a valid identity',
    FDiscovery.Identity.IsValid);
  AssertFalse('the identity records that lazbuild is absent',
    FDiscovery.Identity.HasLazBuild);
end;

procedure TDiscoveryTests.AnAbsentCompilerLeavesLazBuildDiscoverable;
begin
  FDiscovery.Start('', LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  AssertEquals('only the lazbuild probe ran', 1, FFactory.CreatedCount);
  AssertEquals('the absent compiler names its own reason',
    DiscoveryMessageNoCandidate, FDiscovery.State(tdtFpcCompiler).Failure);
  AssertEquals('lazbuild was still probed', ProbedLazBuildVersion,
    FDiscovery.State(tdtLazBuild).Version);
end;

procedure TDiscoveryTests.ANonZeroProbeExitFailsOnlyItsOwnTarget;
begin
  FFactory.Respond(DiscoveryLazBuildVersionSwitch, '', 2);
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  AssertEquals('the failing target names its exit code',
    DiscoveryMessageExitCode + '2', FDiscovery.State(tdtLazBuild).Failure);
  AssertEquals('the compiler target is untouched', '',
    FDiscovery.State(tdtFpcCompiler).Failure);
end;

procedure TDiscoveryTests.AnUnstartableProbeFailsWithItsOwnReason;
begin
  FFactory.FailEveryStart('the executable is not a valid image');
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  AssertEquals('discovery finishes even when nothing starts',
    Ord(tdpComplete), Ord(FDiscovery.Phase));
  AssertEquals('the compiler failure names the start error',
    DiscoveryMessageStartFailed + 'the executable is not a valid image',
    FDiscovery.State(tdtFpcCompiler).Failure);
  AssertFalse('an unstartable compiler mints no identity',
    FDiscovery.Identity.IsValid);
end;

procedure TDiscoveryTests.AnEmptyProbeOutputIsAFailure;
begin
  FFactory.Respond(DiscoveryFpcTargetCpuSwitch, '');
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  AssertEquals('a silent probe is a failure', DiscoveryMessageNoOutput,
    FDiscovery.State(tdtFpcCompiler).Failure);
  AssertEquals('the earlier probe value is still recorded',
    ProbedFpcVersion, FDiscovery.State(tdtFpcCompiler).Version);
  AssertEquals('lazbuild is unaffected', ProbedLazBuildVersion,
    FDiscovery.State(tdtLazBuild).Version);
end;

procedure TDiscoveryTests.ProbeDeadlineRequestsStopOnceAndReportsTimedOut;
begin
  FFactory.RespondWithoutExiting(DiscoveryFpcVersionSwitch);
  FDiscovery.ProbeDeadlineMs := 0;
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  AssertEquals('a probe past its deadline reports so',
    DiscoveryMessageTimedOut, FDiscovery.State(tdtFpcCompiler).Failure);
  AssertEquals('a timed out probe is asked to stop exactly once', 1,
    FFactory.StopRequests);
  AssertEquals('discovery still completes', Ord(tdpComplete),
    Ord(FDiscovery.Phase));
  AssertEquals('the unrelated target still succeeded',
    ProbedLazBuildVersion, FDiscovery.State(tdtLazBuild).Version);
end;

procedure TDiscoveryTests.PhaseBecomesCompleteOnlyWhenBothTargetsFinish;
begin
  FFactory.RespondWithoutExiting(DiscoveryFpcTargetOsSwitch);
  FDiscovery.ProbeDeadlineMs := 60000;
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  AssertTrue('the finished target reports so',
    FDiscovery.State(tdtLazBuild).Finished);
  AssertFalse('the unfinished target reports so',
    FDiscovery.State(tdtFpcCompiler).Finished);
  AssertEquals('discovery is still running', Ord(tdpRunning),
    Ord(FDiscovery.Phase));
  AssertEquals('completion has not been announced', 0, FCompletions);
end;

procedure TDiscoveryTests.OnCompleteFiresExactlyOnce;
begin
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  FDiscovery.Poll;
  FDiscovery.Poll;
  AssertEquals('completion is announced exactly once', 1, FCompletions);
  AssertEquals('polling after completion starts nothing further', 4,
    FFactory.CreatedCount);
end;

procedure TDiscoveryTests.IdentityCarriesTheProbedVersionTargetAndLazBuild;
var
  Identity: TFpcToolchainIdentity;
begin
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoEnvironment);
  DriveToCompletion(16);
  Identity := FDiscovery.Identity;
  AssertEquals(ProbedFpcVersion, Identity.Compiler.Version);
  AssertEquals(ProbedTargetCpu, Identity.Compiler.TargetCpu);
  AssertEquals(ProbedTargetOs, Identity.Compiler.TargetOs);
  AssertEquals(ProbedLazBuildVersion, Identity.LazBuildVersion);
  AssertEquals('the identity records how it was discovered', 'Environment',
    ToolchainOriginName(Identity.Origin));
  AssertTrue('a complete discovery mints a valid identity',
    Identity.IsValid);
end;

procedure TDiscoveryTests.IdentityIsInvalidWhenTheCompilerProbeFailed;
var
  Identity: TFpcToolchainIdentity;
begin
  FFactory.Respond(DiscoveryFpcVersionSwitch, '', 3);
  FDiscovery.Start(FpcCandidatePath, LazBuildCandidatePath, ttoSearchPath);
  DriveToCompletion(16);
  Identity := FDiscovery.Identity;
  AssertEquals('a failed discovery mints no identity', '', Identity.Id);
  AssertFalse('a failed discovery is not valid', Identity.IsValid);
  AssertEquals('the failure is preserved for repair',
    DiscoveryMessageExitCode + '3', Identity.Compiler.ErrorReason);
end;

initialization
  RegisterTest(TDiscoveryTests);

end.
