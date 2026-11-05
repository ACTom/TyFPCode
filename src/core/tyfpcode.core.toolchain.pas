unit tyfpcode.core.toolchain;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils, Process;

const
  ProbeTimeoutMs = QWord(5000);
  MinimumFpcVersion = '3.2.0';
  ToolchainIdPrefix = 'fpc-';

type
  TFpcToolchain = record
    Executable: string;
    Version: string;
    TargetCpu: string;
    TargetOs: string;
    ErrorReason: string;
    function IsValid: Boolean;
  end;

  TTyToolchainOrigin = (ttoUnknown, ttoEnvironment, ttoSearchPath);

  TFpcToolchainIdentity = record
    Id: string;
    Fingerprint: string;
    Compiler: TFpcToolchain;
    CompilerSizeBytes: Int64;
    CompilerModifiedUnix: Int64;
    LazBuildPath: string;
    LazBuildVersion: string;
    LazBuildFailure: string;
    Origin: TTyToolchainOrigin;
    function HasLazBuild: Boolean;
    function IsValid: Boolean;
  end;

  TFpcToolchainLocator = class
  public
    class function Find(const AExplicitPath: string = ''): TFpcToolchain; static;
  end;

function CompareFpcVersions(const ALeft, ARight: string): Integer;
function FindFpcCandidate(out AOrigin: TTyToolchainOrigin): string;
function FindLazBuildCandidate(out AOrigin: TTyToolchainOrigin): string;
function StampToolchainIdentity(
  const AIdentity: TFpcToolchainIdentity): TFpcToolchainIdentity;
function ToolchainFingerprintText(
  const AIdentity: TFpcToolchainIdentity): string;
function ToolchainIdFromFingerprint(const AFingerprint: string): string;
function ToolchainOriginName(AOrigin: TTyToolchainOrigin): string;

implementation

uses
  DateUtils;

const
  Fnv1aOffsetBasis = QWord($CBF29CE484222325);
  Fnv1aPrime = QWord($00000100000001B3);
  FingerprintSchemaLine = 'schema=1';
  ProbePollMs = 10;
  ProbeCleanupReserveMs = QWord(200);
  ProbeForcedStopDeadlineMs = QWord(3000);

function TFpcToolchain.IsValid: Boolean;
begin
  Result := (Executable <> '') and (Version <> '') and (TargetCpu <> '') and
    (TargetOs <> '') and (ErrorReason = '');
end;

function InvalidToolchain(const AReason: string): TFpcToolchain;
begin
  Result.Executable := '';
  Result.Version := '';
  Result.TargetCpu := '';
  Result.TargetOs := '';
  Result.ErrorReason := AReason;
end;

procedure DrainProcessOutput(AProcess: TProcess; var AOutput: RawByteString);
var
  Available: DWord;
  Chunk: RawByteString;
  BytesToRead, BytesRead: LongInt;
begin
  Chunk := '';
  Available := AProcess.Output.NumBytesAvailable;
  while Available > 0 do
  begin
    if Available > 4096 then
      BytesToRead := 4096
    else
      BytesToRead := Available;
    SetLength(Chunk, BytesToRead);
    BytesRead := AProcess.Output.Read(Chunk[1], BytesToRead);
    if BytesRead <= 0 then
      Exit;
    SetLength(Chunk, BytesRead);
    AOutput := AOutput + Chunk;
    Available := AProcess.Output.NumBytesAvailable;
  end;
end;

procedure StopTimedOutProbe(AProbe: TProcess; const AParameter: string;
  ADeadline: QWord; var AOutput: RawByteString; out AError: string);
var
  CleanupExceededBudget, ProcessStopped, TerminationAccepted: Boolean;
  ForcedDeadline: QWord;
begin
  TerminationAccepted := AProbe.Terminate(1);
  ProcessStopped := False;
  repeat
    DrainProcessOutput(AProbe, AOutput);
    ProcessStopped := AProbe.WaitOnExit(ProbePollMs);
    if ProcessStopped then
      ProcessStopped := not AProbe.Running;
    if not ProcessStopped and not TerminationAccepted then
      TerminationAccepted := AProbe.Terminate(1);
  until ProcessStopped or (GetTickCount64 >= ADeadline);

  CleanupExceededBudget := not ProcessStopped;
  ForcedDeadline := GetTickCount64 + ProbeForcedStopDeadlineMs;
  while (not ProcessStopped) and (GetTickCount64 < ForcedDeadline) do
  begin
    if not TerminationAccepted then
      TerminationAccepted := AProbe.Terminate(1);
    DrainProcessOutput(AProbe, AOutput);
    ProcessStopped := AProbe.WaitOnExit(ProbePollMs);
    if ProcessStopped then
      ProcessStopped := not AProbe.Running;
  end;
  DrainProcessOutput(AProbe, AOutput);

  if not TerminationAccepted then
    AError := 'FPC metadata probe ' + AParameter +
      ' timed out; termination request failed before the owned process exited; process id=' +
      IntToStr(AProbe.ProcessID)
  else if CleanupExceededBudget then
    AError := 'FPC metadata probe ' + AParameter +
      ' timed out; owned process cleanup exceeded the five-second budget; process id=' +
      IntToStr(AProbe.ProcessID)
  else
    AError := 'FPC metadata probe ' + AParameter +
      ' timed out within the five-second budget; process id=' +
      IntToStr(AProbe.ProcessID);
end;

function RunProbe(const AExecutable, AParameter: string; ADeadline: QWord;
  out AOutput, AError: string): Boolean;
var
  Probe: TProcess;
  OutputBytes: RawByteString;
  ExitCode: Integer;
  CleanupStart: QWord;
begin
  Result := False;
  AOutput := '';
  AError := '';
  if GetTickCount64 >= ADeadline then
  begin
    AError := 'FPC metadata probe timed out before ' + AParameter;
    Exit;
  end;

  OutputBytes := '';
  CleanupStart := ADeadline - ProbeCleanupReserveMs;
  Probe := TProcess.Create(nil);
  try
    Probe.Executable := AExecutable;
    Probe.Parameters.Add(AParameter);
    Probe.Options := [poUsePipes, poStderrToOutPut, poNoConsole];
    try
      Probe.Execute;
    except
      on E: Exception do
      begin
        AError := 'Could not start FPC probe ' + AParameter + ': ' + E.Message;
        Exit;
      end;
    end;

    while Probe.Running do
    begin
      DrainProcessOutput(Probe, OutputBytes);
      if GetTickCount64 >= CleanupStart then
      begin
        StopTimedOutProbe(Probe, AParameter, ADeadline, OutputBytes, AError);
        Exit;
      end;
      Sleep(ProbePollMs);
    end;

    DrainProcessOutput(Probe, OutputBytes);
    ExitCode := Probe.ExitStatus;
    AOutput := Trim(string(OutputBytes));
    if ExitCode <> 0 then
    begin
      AError := Format('FPC metadata probe %s exited with code %d',
        [AParameter, ExitCode]);
      if AOutput <> '' then
        AError := AError + ': ' + AOutput;
      Exit;
    end;
    if AOutput = '' then
    begin
      AError := 'FPC metadata probe ' + AParameter + ' returned no output';
      Exit;
    end;
    Result := True;
  finally
    Probe.Free;
  end;
end;

function ProbeCompiler(const AExecutable: string): TFpcToolchain;
var
  Deadline: QWord;
  VersionText, CpuText, OsText, ErrorText: string;
begin
  Deadline := GetTickCount64 + ProbeTimeoutMs;
  if not RunProbe(AExecutable, '-iV', Deadline, VersionText, ErrorText) then
    Exit(InvalidToolchain(ErrorText));
  if not RunProbe(AExecutable, '-iTP', Deadline, CpuText, ErrorText) then
    Exit(InvalidToolchain(ErrorText));
  if not RunProbe(AExecutable, '-iTO', Deadline, OsText, ErrorText) then
    Exit(InvalidToolchain(ErrorText));
  Result.Executable := ExpandFileName(AExecutable);
  Result.Version := VersionText;
  Result.TargetCpu := CpuText;
  Result.TargetOs := OsText;
  Result.ErrorReason := '';
end;

function UnquotePathEntry(const AValue: string): string;
begin
  Result := Trim(AValue);
  if (Length(Result) >= 2) and (Result[1] = '"') and
    (Result[Length(Result)] = '"') then
    Result := Copy(Result, 2, Length(Result) - 2);
end;

function TFpcToolchainIdentity.HasLazBuild: Boolean;
begin
  Result := (LazBuildPath <> '') and (LazBuildVersion <> '');
end;

function TFpcToolchainIdentity.IsValid: Boolean;
begin
  Result := (Id <> '') and (Fingerprint <> '') and Compiler.IsValid;
end;

{$PUSH}{$Q-}{$R-}
function Fnv1a64(const AText: string): QWord;
var
  I: Integer;
begin
  Result := Fnv1aOffsetBasis;
  for I := 1 to Length(AText) do
  begin
    Result := Result xor QWord(Byte(AText[I]));
    Result := Result * Fnv1aPrime;
  end;
end;
{$POP}

function VersionField(const AValue: string; AIndex: Integer): Int64;
var
  Field, Remaining: string;
  I, Position: Integer;
begin
  Remaining := AValue;
  for I := 1 to AIndex - 1 do
  begin
    Position := Pos('.', Remaining);
    if Position = 0 then
      Exit(0);
    Remaining := Copy(Remaining, Position + 1, Length(Remaining) - Position);
  end;
  Position := Pos('.', Remaining);
  if Position = 0 then
    Field := Remaining
  else
    Field := Copy(Remaining, 1, Position - 1);
  if not TryStrToInt64(Trim(Field), Result) then
    Result := 0;
end;

function CompareFpcVersions(const ALeft, ARight: string): Integer;
var
  I: Integer;
  LeftField, RightField: Int64;
begin
  for I := 1 to 4 do
  begin
    LeftField := VersionField(ALeft, I);
    RightField := VersionField(ARight, I);
    if LeftField < RightField then
      Exit(-1);
    if LeftField > RightField then
      Exit(1);
  end;
  Result := 0;
end;

function ToolchainOriginName(AOrigin: TTyToolchainOrigin): string;
begin
  case AOrigin of
    ttoEnvironment: Result := 'Environment';
    ttoSearchPath: Result := 'SearchPath';
  else
    Result := 'Unknown';
  end;
end;

function ToolchainFingerprintText(
  const AIdentity: TFpcToolchainIdentity): string;
begin
  Result := FingerprintSchemaLine + #10 +
    'compiler=' + LowerCase(AIdentity.Compiler.Executable) + #10 +
    'version=' + AIdentity.Compiler.Version + #10 +
    'targetcpu=' + AIdentity.Compiler.TargetCpu + #10 +
    'targetos=' + AIdentity.Compiler.TargetOs + #10 +
    'compilersize=' + IntToStr(AIdentity.CompilerSizeBytes) + #10 +
    'compilermodified=' + IntToStr(AIdentity.CompilerModifiedUnix) + #10 +
    'lazbuild=' + LowerCase(AIdentity.LazBuildPath) + #10 +
    'lazbuildversion=' + AIdentity.LazBuildVersion + #10;
end;

function ToolchainIdFromFingerprint(const AFingerprint: string): string;
begin
  if AFingerprint = '' then
    Exit('');
  Result := ToolchainIdPrefix +
    LowerCase(IntToHex(Int64(Fnv1a64(AFingerprint)), 16));
end;

function StampToolchainIdentity(
  const AIdentity: TFpcToolchainIdentity): TFpcToolchainIdentity;
var
  Age: LongInt;
  Info: TSearchRec;
begin
  Result := AIdentity;
  Result.Id := '';
  Result.Fingerprint := '';
  Result.CompilerSizeBytes := 0;
  Result.CompilerModifiedUnix := 0;
  if Result.Compiler.Executable = '' then
    Exit;
  Result.Compiler.Executable := ExpandFileName(Result.Compiler.Executable);
  if FindFirst(Result.Compiler.Executable, faAnyFile, Info) = 0 then
  begin
    Result.CompilerSizeBytes := Info.Size;
    FindClose(Info);
  end;
  Age := FileAge(Result.Compiler.Executable);
  if Age <> -1 then
    Result.CompilerModifiedUnix := DateTimeToUnix(FileDateToDateTime(Age));
  if Result.LazBuildPath <> '' then
    Result.LazBuildPath := ExpandFileName(Result.LazBuildPath);
  Result.Fingerprint := ToolchainFingerprintText(Result);
  Result.Id := ToolchainIdFromFingerprint(Result.Fingerprint);
end;

function FindOnSearchPath(const ABaseName: string): string;
var
  Candidate, Entry: string;
  Entries: TStringList;
  I: Integer;
begin
  Result := '';
  Entries := TStringList.Create;
  try
    Entries.StrictDelimiter := True;
    Entries.Delimiter := PathSeparator;
    Entries.DelimitedText := GetEnvironmentVariable('PATH');
    for I := 0 to Entries.Count - 1 do
    begin
      Entry := UnquotePathEntry(Entries[I]);
      if Entry = '' then
        Entry := GetCurrentDir;
      Candidate := IncludeTrailingPathDelimiter(Entry) + ABaseName + '.exe';
      if FileExists(Candidate) then
        Exit(ExpandFileName(Candidate));
      Candidate := IncludeTrailingPathDelimiter(Entry) + ABaseName;
      if FileExists(Candidate) then
        Exit(ExpandFileName(Candidate));
    end;
  finally
    Entries.Free;
  end;
end;

function FindNamedCandidate(const AVariableName, ABaseName: string;
  out AOrigin: TTyToolchainOrigin): string;
var
  Candidate: string;
begin
  AOrigin := ttoUnknown;
  Result := '';
  Candidate := GetEnvironmentVariable(AVariableName);
  if Candidate <> '' then
  begin
    Candidate := ExpandFileName(Candidate);
    if FileExists(Candidate) then
    begin
      AOrigin := ttoEnvironment;
      Exit(Candidate);
    end;
  end;
  Candidate := FindOnSearchPath(ABaseName);
  if Candidate <> '' then
  begin
    AOrigin := ttoSearchPath;
    Exit(Candidate);
  end;
end;

function FindFpcCandidate(out AOrigin: TTyToolchainOrigin): string;
begin
  Result := FindNamedCandidate('TYFPCODE_FPC', 'fpc', AOrigin);
end;

function FindLazBuildCandidate(out AOrigin: TTyToolchainOrigin): string;
begin
  Result := FindNamedCandidate('TYFPCODE_LAZBUILD', 'lazbuild', AOrigin);
end;

function FindCompilerOnPath: string;
begin
  Result := FindOnSearchPath('fpc');
end;

class function TFpcToolchainLocator.Find(const AExplicitPath: string): TFpcToolchain;
var
  Candidate, EnvironmentFailure, PathFailure: string;
begin
  if AExplicitPath <> '' then
  begin
    Candidate := ExpandFileName(AExplicitPath);
    if not FileExists(Candidate) then
      Exit(InvalidToolchain('Explicit FPC compiler not found: ' + Candidate));
    Result := ProbeCompiler(Candidate);
    if not Result.IsValid then
      Result.ErrorReason := 'Explicit FPC compiler is invalid: ' +
        Result.ErrorReason;
    Exit;
  end;

  EnvironmentFailure := '';
  Candidate := GetEnvironmentVariable('TYFPCODE_FPC');
  if Candidate <> '' then
  begin
    Candidate := ExpandFileName(Candidate);
    if FileExists(Candidate) then
    begin
      Result := ProbeCompiler(Candidate);
      if Result.IsValid then
        Exit;
      EnvironmentFailure := Result.ErrorReason;
    end
    else
      EnvironmentFailure := 'compiler not found: ' + Candidate;
  end;

  PathFailure := '';
  Candidate := FindCompilerOnPath;
  if Candidate <> '' then
  begin
    Result := ProbeCompiler(Candidate);
    if Result.IsValid then
      Exit;
    PathFailure := Result.ErrorReason;
  end
  else
    PathFailure := 'fpc.exe or fpc not found on PATH';

  if EnvironmentFailure <> '' then
    Result := InvalidToolchain('No valid FPC compiler. TYFPCODE_FPC: ' +
      EnvironmentFailure + '; PATH: ' + PathFailure)
  else
    Result := InvalidToolchain('No valid FPC compiler. PATH: ' + PathFailure);
end;

end.
