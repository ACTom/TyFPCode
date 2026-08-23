unit test_build_run;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.build.diagnostics, tyfpcode.build.directfpc,
  tyfpcode.core.process, tyfpcode.core.toolchain, tyfpcode.run.local;

type
  TBuildRunIntegrationTests = class(TTestCase)
  private
    FArtifactRoot: string;
    FBuildExitCode: Integer;
    FBuildOutput: string;
    FChunkBytes: array[Boolean] of SizeUInt;
    FCompilerPath: string;
    FExitCount: Integer;
    FLargestChunkBytes: SizeUInt;
    FMarkerCount: array[Boolean] of Integer;
    FPollCount: Integer;
    FRoot: string;
    FSourceRoot: string;
    FTotalBytes: array[Boolean] of SizeUInt;
    FUnitRoot: string;
    function BuildFixture(const AName: string): TBuildPlan;
    function DrainSession(ASession: TProcessSession;
      ATimeoutMs: QWord): Boolean;
    function PollUntilOutput(ASession: TProcessSession;
      const AMarker: string; ATimeoutMs: QWord): Boolean;
    function RemoveTree(const APath: string; ADeadline: QWord;
      out AFailedPath: string): Boolean;
    function StageFixture(const AName: string): string;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ResetCounters;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure HelloFixtureCompilesToAnArtifactAndRunsWithExitZero;
    procedure BrokenFixtureFailsWithALocatedDiagnostic;
    procedure SpewFixtureIsReadInBoundedChunksAndRetainedInFull;
    procedure SpewFixtureLeavesAFilledPipeAfterOneBoundedPoll;
    procedure SpewFixtureBoundsRetentionAndMarksDiscardedOutput;
    procedure RetentionLimitNeverFallsBelowTheTruncationMarker;
    procedure LoopFixtureStopsOnRequestWithinTheBoundedDeadline;
    procedure ChildIgnoringTerminationReportsTheExceededDeadline;
    procedure StartIsRejectedWhileAnOwnedProcessIsStillRunning;
  end;

implementation

uses
  StrUtils;

const
  BuildTimeoutMs = QWord(120000);
  CleanupDeadlineMs = QWord(2000);
  CleanupRetryIntervalMs = 10;
  PipeFillIntervalMs = 100;
  RunTimeoutMs = QWord(60000);
  SpewLineCount = 4096;
  SpewLineTextBytes = 24;
  StopTimeoutMs = QWord(15000);
  UnstoppableForcedDeadlineMs = QWord(150);
  UnstoppableRequestDeadlineMs = QWord(100);
  TruncatedRetentionBytes = SizeUInt(32 * 1024);

type
  TUnstoppableProcessSession = class(TProcessSession)
  private
    FForceRequests: Integer;
    FStopRequests: Integer;
  protected
    function ForcedStopDeadlineMs: QWord; override;
    function StopRequestDeadlineMs: QWord; override;
    procedure ForceChildTermination; override;
    procedure RequestChildTermination; override;
  public
    property ForceRequests: Integer read FForceRequests;
    property StopRequests: Integer read FStopRequests;
  end;

var
  CachedToolchain: TFpcToolchain;
  TemporarySerial: LongInt;
  ToolchainResolved: Boolean;

function TUnstoppableProcessSession.ForcedStopDeadlineMs: QWord;
begin
  Result := UnstoppableForcedDeadlineMs;
end;

function TUnstoppableProcessSession.StopRequestDeadlineMs: QWord;
begin
  Result := UnstoppableRequestDeadlineMs;
end;

procedure TUnstoppableProcessSession.ForceChildTermination;
begin
  Inc(FForceRequests);
end;

procedure TUnstoppableProcessSession.RequestChildTermination;
begin
  Inc(FStopRequests);
end;

function AsText(const AValue: UTF8String): string;
begin
  Result := string(AValue);
end;

function LocatedToolchain: TFpcToolchain;
begin
  if not ToolchainResolved then
  begin
    CachedToolchain := TFpcToolchainLocator.Find;
    ToolchainResolved := CachedToolchain.IsValid;
  end;
  Result := CachedToolchain;
end;

function SpewStreamBytes: Int64;
begin
  Result := Int64(SpewLineCount) * (SpewLineTextBytes + Length(LineEnding));
end;

function OccurrenceCount(const ANeedle, AHaystack: string): Integer;
var
  Offset, Position: Integer;
begin
  Result := 0;
  if ANeedle = '' then
    Exit;
  Offset := 1;
  repeat
    Position := PosEx(ANeedle, AHaystack, Offset);
    if Position = 0 then
      Exit;
    Inc(Result);
    Offset := Position + Length(ANeedle);
  until False;
end;

function DeleteWithRetry(const APath: string; ADeadline: QWord): Boolean;
begin
  repeat
    if SysUtils.DeleteFile(APath) or not FileExists(APath) then
      Exit(True);
    Sleep(CleanupRetryIntervalMs);
  until GetTickCount64 >= ADeadline;
  Result := not FileExists(APath);
end;

function RemoveDirWithRetry(const APath: string;
  ADeadline: QWord): Boolean;
begin
  repeat
    if RemoveDir(APath) or not DirectoryExists(APath) then
      Exit(True);
    Sleep(CleanupRetryIntervalMs);
  until GetTickCount64 >= ADeadline;
  Result := not DirectoryExists(APath);
end;

procedure CopyFixtureFile(const ASource, ADestination: string);
var
  Destination, Source: TFileStream;
begin
  Source := TFileStream.Create(ASource, fmOpenRead or fmShareDenyWrite);
  try
    Destination := TFileStream.Create(ADestination, fmCreate);
    try
      if Source.Size > 0 then
        Destination.CopyFrom(Source, Source.Size);
    finally
      Destination.Free;
    end;
  finally
    Source.Free;
  end;
end;

procedure TBuildRunIntegrationTests.ResetCounters;
begin
  FChunkBytes[False] := 0;
  FChunkBytes[True] := 0;
  FExitCount := 0;
  FLargestChunkBytes := 0;
  FMarkerCount[False] := 0;
  FMarkerCount[True] := 0;
  FPollCount := 0;
  FTotalBytes[False] := 0;
  FTotalBytes[True] := 0;
end;

procedure TBuildRunIntegrationTests.SetUp;
var
  Toolchain: TFpcToolchain;
begin
  inherited SetUp;
  Toolchain := LocatedToolchain;
  AssertTrue('locate a real FPC compiler: ' + Toolchain.ErrorReason,
    Toolchain.IsValid);
  FCompilerPath := Toolchain.Executable;
  FRoot := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ty fpcode build ' + IntToHex(GetTickCount64, 16) + '-' +
    IntToStr(InterlockedIncrement(TemporarySerial));
  FSourceRoot := IncludeTrailingPathDelimiter(FRoot) + 'my sources';
  FArtifactRoot := IncludeTrailingPathDelimiter(FRoot) + 'artifact out';
  FUnitRoot := IncludeTrailingPathDelimiter(FRoot) + 'unit out';
  AssertTrue('create the source directory', ForceDirectories(FSourceRoot));
  AssertTrue('create the artifact directory', ForceDirectories(FArtifactRoot));
  AssertTrue('create the unit directory', ForceDirectories(FUnitRoot));
  FBuildExitCode := 0;
  FBuildOutput := '';
  ResetCounters;
end;

procedure TBuildRunIntegrationTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTree(FRoot, GetTickCount64 + CleanupDeadlineMs,
    FailedPath);
  inherited TearDown;
  AssertTrue('the test tree is removed; a surviving entry means a live ' +
    'child still owns it: ' + FailedPath, Removed);
end;

function TBuildRunIntegrationTests.RemoveTree(const APath: string;
  ADeadline: QWord; out AFailedPath: string): Boolean;
var
  Entry: string;
  Info: TSearchRec;
begin
  AFailedPath := '';
  Result := True;
  if not DirectoryExists(APath) then
    Exit;
  if FindFirst(IncludeTrailingPathDelimiter(APath) + '*', faAnyFile,
    Info) = 0 then
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(APath) + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
      begin
        if not RemoveTree(Entry, ADeadline, AFailedPath) then
          Exit(False);
      end
      else if not DeleteWithRetry(Entry, ADeadline) then
      begin
        AFailedPath := Entry;
        Exit(False);
      end;
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
  if not RemoveDirWithRetry(APath, ADeadline) then
  begin
    AFailedPath := APath;
    Exit(False);
  end;
end;

procedure TBuildRunIntegrationTests.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AText = ProcessTruncationMarker then
  begin
    Inc(FMarkerCount[AIsStdErr]);
    Exit;
  end;
  Inc(FChunkBytes[AIsStdErr], SizeUInt(Length(AText)));
  Inc(FTotalBytes[AIsStdErr], SizeUInt(Length(AText)));
  if SizeUInt(Length(AText)) > FLargestChunkBytes then
    FLargestChunkBytes := SizeUInt(Length(AText));
end;

procedure TBuildRunIntegrationTests.HandleExit(Sender: TObject;
  AExitCode: Integer);
begin
  Inc(FExitCount);
end;

function TBuildRunIntegrationTests.DrainSession(ASession: TProcessSession;
  ATimeoutMs: QWord): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + ATimeoutMs;
  while ASession.Running and (GetTickCount64 < Deadline) do
  begin
    FChunkBytes[False] := 0;
    FChunkBytes[True] := 0;
    ASession.Poll;
    Inc(FPollCount);
    AssertTrue('one poll reads at most the stdout limit',
      FChunkBytes[False] <= ProcessReadLimitPerPollBytes);
    AssertTrue('one poll reads at most the stderr limit',
      FChunkBytes[True] <= ProcessReadLimitPerPollBytes);
    if (FChunkBytes[False] = 0) and (FChunkBytes[True] = 0) then
      Sleep(1);
  end;
  Result := not ASession.Running;
end;

function TBuildRunIntegrationTests.PollUntilOutput(ASession: TProcessSession;
  const AMarker: string; ATimeoutMs: QWord): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + ATimeoutMs;
  repeat
    ASession.Poll;
    if Pos(AMarker, AsText(ASession.StdOutText)) > 0 then
      Exit(True);
    Sleep(1);
  until (GetTickCount64 >= Deadline) or not ASession.Running;
  Result := Pos(AMarker, AsText(ASession.StdOutText)) > 0;
end;

function TBuildRunIntegrationTests.StageFixture(const AName: string): string;
var
  SourcePath: string;
begin
  SourcePath := ExtractFilePath(ParamStr(0)) + 'fixtures' + PathDelim +
    AName + PathDelim + AName + '.lpr';
  AssertTrue('the fixture source exists: ' + SourcePath,
    FileExists(SourcePath));
  Result := IncludeTrailingPathDelimiter(FSourceRoot) + AName + '.lpr';
  CopyFixtureFile(SourcePath, Result);
end;

function TBuildRunIntegrationTests.BuildFixture(
  const AName: string): TBuildPlan;
var
  Session: TProcessSession;
  SourcePath: string;
begin
  SourcePath := StageFixture(AName);
  Result := TDirectFpcBuildPlanner.Plan(FCompilerPath, SourcePath,
    FArtifactRoot, FUnitRoot, biRebuild);
  Session := TProcessSession.Create;
  try
    Session.Start(Result.ProcessSpec);
    AssertTrue('the compiler exits within the build timeout',
      DrainSession(Session, BuildTimeoutMs));
    FBuildExitCode := Session.ExitCode;
    FBuildOutput := AsText(Session.StdOutText) + AsText(Session.StdErrText);
  finally
    Session.Free;
  end;
  ResetCounters;
end;

procedure TBuildRunIntegrationTests.
  HelloFixtureCompilesToAnArtifactAndRunsWithExitZero;
var
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TProcessSession;
begin
  Plan := BuildFixture('hello');
  AssertEquals('hello compiles: ' + FBuildOutput, 0, FBuildExitCode);
  AssertTrue('the build produces the planned artifact: ' + Plan.ArtifactPath,
    FileExists(Plan.ArtifactPath));
  AssertTrue('the display command names the compiler',
    Pos(FCompilerPath, Plan.DisplayCommand) > 0);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  Session := TProcessSession.Create;
  try
    Session.OnChunk := @HandleChunk;
    Session.OnExit := @HandleExit;
    Session.Start(RunPlan.ProcessSpec);
    AssertEquals('an unset retention request defaults to one mebibyte',
      Int64(1048576), Int64(Session.RetentionLimit));
    AssertTrue('hello exits within the run timeout',
      DrainSession(Session, RunTimeoutMs));
    AssertEquals('hello exits zero', 0, Session.ExitCode);
    AssertEquals('the observed exit is reported once', 1, FExitCount);
    AssertEquals('hello prints its marker', 'TYFPCODE_HELLO',
      Trim(AsText(Session.StdOutText)));
    AssertEquals('hello writes nothing to standard error', '',
      AsText(Session.StdErrText));
  finally
    Session.Free;
  end;
end;

procedure TBuildRunIntegrationTests.BrokenFixtureFailsWithALocatedDiagnostic;
var
  Diagnostic, Located: TCompilerDiagnostic;
  I, LocatedCount: Integer;
  Lines: TStringList;
  Plan: TBuildPlan;
begin
  Plan := BuildFixture('broken');
  AssertTrue('broken source fails to compile: ' + FBuildOutput,
    FBuildExitCode <> 0);
  AssertFalse('a failed build publishes no artifact',
    FileExists(Plan.ArtifactPath));
  LocatedCount := 0;
  Located.Line := 0;
  Located.Column := 0;
  Located.Severity := cdsHint;
  Located.MessageText := '';
  Lines := TStringList.Create;
  try
    Lines.Text := FBuildOutput;
    for I := 0 to Lines.Count - 1 do
      if TCompilerDiagnosticParser.TryParse(Lines[I], Diagnostic) and
        (ExtractFileName(Diagnostic.FileName) = 'broken.lpr') then
      begin
        Located := Diagnostic;
        Inc(LocatedCount);
      end;
  finally
    Lines.Free;
  end;
  AssertEquals('exactly one diagnostic locates the broken source: ' +
    FBuildOutput, 1, LocatedCount);
  AssertEquals('the diagnostic names the offending line', 5, Located.Line);
  AssertTrue('the diagnostic carries a column', Located.Column > 0);
  AssertTrue('the diagnostic stops the compilation',
    Located.Severity in [cdsError, cdsFatal]);
  AssertTrue('the diagnostic explains the missing BEGIN: ' +
    Located.MessageText, Pos('BEGIN', UpperCase(Located.MessageText)) > 0);
end;

procedure TBuildRunIntegrationTests.
  SpewFixtureIsReadInBoundedChunksAndRetainedInFull;
var
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TProcessSession;
begin
  Plan := BuildFixture('spew');
  AssertEquals('spew compiles: ' + FBuildOutput, 0, FBuildExitCode);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  RunPlan.ProcessSpec.MaxBufferedBytes := 0;
  Session := TProcessSession.Create;
  try
    Session.OnChunk := @HandleChunk;
    Session.Start(RunPlan.ProcessSpec);
    AssertTrue('spew exits within the run timeout',
      DrainSession(Session, RunTimeoutMs));
    AssertEquals('spew exits zero', 0, Session.ExitCode);
    AssertEquals('every stdout byte reaches the consumer', SpewStreamBytes,
      Int64(FTotalBytes[False]));
    AssertEquals('every stderr byte reaches the consumer', SpewStreamBytes,
      Int64(FTotalBytes[True]));
    AssertTrue('no single read exceeds the per-poll limit; largest=' +
      IntToStr(FLargestChunkBytes),
      FLargestChunkBytes <= ProcessReadLimitPerPollBytes);
    AssertTrue('bounded reads need more than one poll; polls=' +
      IntToStr(FPollCount), FPollCount > 1);
    AssertFalse('the default retention keeps all stdout',
      Session.StdOutTruncated);
    AssertFalse('the default retention keeps all stderr',
      Session.StdErrTruncated);
    AssertEquals('the default retention holds every stdout byte',
      SpewStreamBytes, Int64(Length(Session.StdOutText)));
    AssertEquals('the default retention holds every stderr byte',
      SpewStreamBytes, Int64(Length(Session.StdErrText)));
    AssertEquals('an untruncated stdout stream emits no marker', 0,
      FMarkerCount[False]);
    AssertEquals('an untruncated stderr stream emits no marker', 0,
      FMarkerCount[True]);
  finally
    Session.Free;
  end;
end;

procedure TBuildRunIntegrationTests.
  SpewFixtureLeavesAFilledPipeAfterOneBoundedPoll;
var
  CappedErrPolls, CappedOutPolls: Integer;
  Deadline: QWord;
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TProcessSession;
begin
  Plan := BuildFixture('spew');
  AssertEquals('spew compiles: ' + FBuildOutput, 0, FBuildExitCode);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  CappedErrPolls := 0;
  CappedOutPolls := 0;
  Session := TProcessSession.Create;
  try
    Session.OnChunk := @HandleChunk;
    Session.Start(RunPlan.ProcessSpec);
    Deadline := GetTickCount64 + RunTimeoutMs;
    while Session.Running and (GetTickCount64 < Deadline) do
    begin
      Sleep(PipeFillIntervalMs);
      FChunkBytes[False] := 0;
      FChunkBytes[True] := 0;
      Session.Poll;
      AssertTrue('no poll ever exceeds the stdout read limit',
        FChunkBytes[False] <= ProcessReadLimitPerPollBytes);
      AssertTrue('no poll ever exceeds the stderr read limit',
        FChunkBytes[True] <= ProcessReadLimitPerPollBytes);
      if FChunkBytes[False] = ProcessReadLimitPerPollBytes then
        Inc(CappedOutPolls);
      if FChunkBytes[True] = ProcessReadLimitPerPollBytes then
        Inc(CappedErrPolls);
    end;
    AssertFalse('spew exits within the run timeout', Session.Running);
    AssertTrue('a filled stdout pipe is read up to the limit and no further',
      CappedOutPolls > 0);
    AssertTrue('a filled stderr pipe is read up to the limit and no further',
      CappedErrPolls > 0);
    AssertEquals('bounded polling still delivers every stdout byte',
      SpewStreamBytes, Int64(FTotalBytes[False]));
    AssertEquals('bounded polling still delivers every stderr byte',
      SpewStreamBytes, Int64(FTotalBytes[True]));
  finally
    Session.Free;
  end;
end;

procedure TBuildRunIntegrationTests.
  SpewFixtureBoundsRetentionAndMarksDiscardedOutput;
var
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TProcessSession;
begin
  Plan := BuildFixture('spew');
  AssertEquals('spew compiles: ' + FBuildOutput, 0, FBuildExitCode);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  RunPlan.ProcessSpec.MaxBufferedBytes := TruncatedRetentionBytes;
  Session := TProcessSession.Create;
  try
    Session.OnChunk := @HandleChunk;
    Session.Start(RunPlan.ProcessSpec);
    AssertEquals('the requested retention limit is honoured',
      Int64(TruncatedRetentionBytes), Int64(Session.RetentionLimit));
    AssertTrue('spew exits within the run timeout',
      DrainSession(Session, RunTimeoutMs));
    AssertTrue('stdout retention stays within the requested bound',
      SizeUInt(Length(Session.StdOutText)) <= TruncatedRetentionBytes);
    AssertTrue('stderr retention stays within the requested bound',
      SizeUInt(Length(Session.StdErrText)) <= TruncatedRetentionBytes);
    AssertTrue('stdout records that output was discarded',
      Session.StdOutTruncated);
    AssertTrue('stderr records that output was discarded',
      Session.StdErrTruncated);
    AssertEquals('stdout carries exactly one truncation marker', 1,
      OccurrenceCount(ProcessTruncationMarker, AsText(Session.StdOutText)));
    AssertEquals('stderr carries exactly one truncation marker', 1,
      OccurrenceCount(ProcessTruncationMarker, AsText(Session.StdErrText)));
    AssertEquals('the truncation marker leads the retained stdout', 1,
      Pos(ProcessTruncationMarker, AsText(Session.StdOutText)));
    AssertEquals('the oldest stdout line is discarded', 0,
      Pos('TYFPCODE_SPEW_OUT 000001', AsText(Session.StdOutText)));
    AssertTrue('the newest stdout line is retained',
      Pos('TYFPCODE_SPEW_OUT 004096', AsText(Session.StdOutText)) > 0);
    AssertEquals('the oldest stderr line is discarded', 0,
      Pos('TYFPCODE_SPEW_ERR 000001', AsText(Session.StdErrText)));
    AssertTrue('the newest stderr line is retained',
      Pos('TYFPCODE_SPEW_ERR 004096', AsText(Session.StdErrText)) > 0);
    AssertEquals('bounded retention never drops a delivered chunk',
      SpewStreamBytes, Int64(FTotalBytes[False]));
    AssertEquals('a chunk consumer is told once that stdout was cut', 1,
      FMarkerCount[False]);
    AssertEquals('a chunk consumer is told once that stderr was cut', 1,
      FMarkerCount[True]);
  finally
    Session.Free;
  end;
end;

procedure TBuildRunIntegrationTests.
  RetentionLimitNeverFallsBelowTheTruncationMarker;
var
  MarkerBytes: Int64;
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TProcessSession;
begin
  Plan := BuildFixture('spew');
  AssertEquals('spew compiles: ' + FBuildOutput, 0, FBuildExitCode);
  MarkerBytes := Length(ProcessTruncationMarker);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  RunPlan.ProcessSpec.MaxBufferedBytes := 1;
  Session := TProcessSession.Create;
  try
    Session.OnChunk := @HandleChunk;
    Session.Start(RunPlan.ProcessSpec);
    AssertEquals('a retention request below the marker is raised to it',
      MarkerBytes, Int64(Session.RetentionLimit));
    AssertTrue('spew exits within the run timeout',
      DrainSession(Session, RunTimeoutMs));
    AssertEquals('the smallest retention holds the marker and no more',
      ProcessTruncationMarker, AsText(Session.StdOutText));
    AssertTrue('stdout never exceeds the retention limit',
      SizeUInt(Length(Session.StdOutText)) <= Session.RetentionLimit);
    AssertTrue('stderr never exceeds the retention limit',
      SizeUInt(Length(Session.StdErrText)) <= Session.RetentionLimit);
    AssertEquals('the smallest retention still reports one stdout cut',
      1, FMarkerCount[False]);
  finally
    Session.Free;
  end;
end;

procedure TBuildRunIntegrationTests.
  LoopFixtureStopsOnRequestWithinTheBoundedDeadline;
var
  Elapsed, StartedAt: QWord;
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TProcessSession;
begin
  Plan := BuildFixture('loop');
  AssertEquals('loop compiles: ' + FBuildOutput, 0, FBuildExitCode);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  Session := TProcessSession.Create;
  try
    Session.OnChunk := @HandleChunk;
    Session.OnExit := @HandleExit;
    Session.Start(RunPlan.ProcessSpec);
    AssertTrue('polling observes the loop while it runs',
      PollUntilOutput(Session, 'TYFPCODE_LOOP 000002', RunTimeoutMs));
    AssertTrue('the loop is still running before the stop request',
      Session.Running);
    AssertEquals('no stop outcome exists before the request',
      Ord(psoNone), Ord(Session.StopOutcome));
    StartedAt := GetTickCount64;
    Session.RequestStop;
    AssertTrue('the stop is observed within the deadline',
      DrainSession(Session, StopTimeoutMs));
    Elapsed := GetTickCount64 - StartedAt;
    AssertEquals('the stop is observed rather than abandoned',
      Ord(psoStopped), Ord(Session.StopOutcome));
    AssertEquals('the observed exit is reported once', 1, FExitCount);
    AssertFalse('the session is idle once the exit is observed',
      Session.Running);
    AssertTrue('the stop request alone ends the child before any escalation; ' +
      'elapsed=' + IntToStr(Elapsed) + 'ms',
      Elapsed < ProcessStopRequestDeadlineMs);
    Session.RequestStop;
    AssertEquals('a repeated stop request changes nothing',
      Ord(psoStopped), Ord(Session.StopOutcome));
  finally
    Session.Free;
  end;
end;

procedure TBuildRunIntegrationTests.
  ChildIgnoringTerminationReportsTheExceededDeadline;
var
  BytesAtReport: SizeUInt;
  Elapsed, Guard, StartedAt: QWord;
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TUnstoppableProcessSession;
begin
  Plan := BuildFixture('loop');
  AssertEquals('loop compiles: ' + FBuildOutput, 0, FBuildExitCode);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  Session := TUnstoppableProcessSession.Create;
  try
    Session.OnChunk := @HandleChunk;
    Session.OnExit := @HandleExit;
    Session.Start(RunPlan.ProcessSpec);
    AssertTrue('polling observes the loop while it runs',
      PollUntilOutput(Session, 'TYFPCODE_LOOP 000002', RunTimeoutMs));
    StartedAt := GetTickCount64;
    Session.RequestStop;
    AssertEquals('the stop request reaches the child exactly once', 1,
      Session.StopRequests);
    AssertEquals('a pending stop is not yet an outcome',
      Ord(psoPending), Ord(Session.StopOutcome));
    Guard := GetTickCount64 + StopTimeoutMs;
    while (Session.StopOutcome = psoPending) and
      (GetTickCount64 < Guard) do
    begin
      Session.Poll;
      Sleep(1);
    end;
    Elapsed := GetTickCount64 - StartedAt;
    AssertEquals('an exit never observed is reported as a deadline',
      Ord(psoDeadlineExceeded), Ord(Session.StopOutcome));
    AssertEquals('termination escalates exactly once', 1,
      Session.ForceRequests);
    AssertTrue('the report waits for both stages; elapsed=' +
      IntToStr(Elapsed) + 'ms', Elapsed >=
      UnstoppableRequestDeadlineMs + UnstoppableForcedDeadlineMs);
    AssertTrue('the report arrives instead of waiting forever; elapsed=' +
      IntToStr(Elapsed) + 'ms', Elapsed < StopTimeoutMs);
    AssertEquals('a deadline report never claims an observed exit', 0,
      FExitCount);
    AssertTrue('the session stays non-idle without an observed exit',
      Session.Running);
    BytesAtReport := FTotalBytes[False];
    Sleep(UnstoppableForcedDeadlineMs);
    Session.Poll;
    AssertTrue('the child that ignored termination is still alive',
      FTotalBytes[False] > BytesAtReport);
    AssertEquals('further polling keeps the terminal outcome',
      Ord(psoDeadlineExceeded), Ord(Session.StopOutcome));
    AssertEquals('a spent deadline never escalates again', 1,
      Session.ForceRequests);
  finally
    Session.Free;
  end;
end;

procedure TBuildRunIntegrationTests.
  StartIsRejectedWhileAnOwnedProcessIsStillRunning;
var
  Failure: string;
  Plan: TBuildPlan;
  RunPlan: TRunPlan;
  Session: TProcessSession;
begin
  Plan := BuildFixture('loop');
  AssertEquals('loop compiles: ' + FBuildOutput, 0, FBuildExitCode);
  RunPlan := TLocalRunPlanner.Plan(Plan.ArtifactPath, FSourceRoot);
  Failure := '';
  Session := TProcessSession.Create;
  try
    Session.Start(RunPlan.ProcessSpec);
    AssertTrue('the loop is running', Session.Running);
    try
      Session.Start(RunPlan.ProcessSpec);
    except
      on E: Exception do
        Failure := E.ClassName + '|' + E.Message;
    end;
    AssertEquals('a second start is refused while one process is owned',
      'ETyProcessError|A process is already running in this session', Failure);
    Session.RequestStop;
    AssertTrue('the owned process still stops',
      DrainSession(Session, StopTimeoutMs));
  finally
    Session.Free;
  end;
end;

initialization
  RegisterTest(TBuildRunIntegrationTests);

end.
