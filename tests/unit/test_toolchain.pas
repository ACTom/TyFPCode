unit test_toolchain;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, Process, fpcunit, testregistry,
  tyfpcode.core.toolchain, tyfpcode.core.settings, tyfpcode.mainform,
  test_support;

const
  FakePidPollIntervalMs = 5;
  FakePidWaitMarginMs = QWord(1000);
  FakePidWaitMs = ProbeTimeoutMs - FakePidWaitMarginMs;
  ProbeReportMarginMs = QWord(100);

type
  TToolchainTests = class(TTestCase)
  private
    FTempDir: string;
    FLogFileName: string;
    FOriginalCompiler: string;
    FOriginalFakeLog: string;
    FOriginalFakePidFile: string;
    FOriginalPath: string;
    FOriginalCurrentDirectory: string;
    FPidFileName: string;
    function FakeCompilerPath(const AName: string): string;
    procedure SetEnvironment(const AName, AValue: string);
    function ReadLog: TStringList;
    function TryReadFakePid(out APid: DWord): Boolean;
    function CopyFakeCompilerTo(const ADirectory: string): string;
    function WaitForFakePid(out APid: DWord): Boolean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ExplicitCompilerWinsOverEnvironmentAndPath;
    procedure EnvironmentCompilerWinsOverPath;
    procedure PathOnlyCompilerIsDiscoveredWhenEnvironmentIsUnset;
    procedure QuotedPathEntryIsDiscoveredWhenEnvironmentIsUnset;
    procedure EmptyPathEntrySearchesCurrentDirectory;
    procedure MissingExplicitCompilerReturnsTypedFailure;
    procedure TimedOutProbeReturnsTypedFailureAndStops;
    procedure ClosingTheWindowEndsTheCompilerItAsked;
    procedure ImpersonationRefusesOutsideALiveFixtureDirectory;
  end;

implementation

var
  SharedFakeDirectory: string;
  SharedFakeCleanupFailure: string;

type
  TFindToolchainThread = class(TThread)
  private
    FExplicitPath: string;
    FToolchain: TFpcToolchain;
  protected
    procedure Execute; override;
  public
    constructor Create(const AExplicitPath: string);
    property Toolchain: TFpcToolchain read FToolchain;
  end;

constructor TFindToolchainThread.Create(const AExplicitPath: string);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FExplicitPath := AExplicitPath;
end;

procedure TFindToolchainThread.Execute;
begin
  FToolchain := TFpcToolchainLocator.Find(FExplicitPath);
end;

procedure TToolchainTests.SetEnvironment(const AName, AValue: string);
begin
  if AValue = '' then
    Windows.SetEnvironmentVariable(PChar(AName), nil)
  else
    Windows.SetEnvironmentVariable(PChar(AName), PChar(AValue));
end;

procedure StartOnce(const AExecutable: string);
var
  First: TProcess;
begin
  First := TProcess.Create(nil);
  try
    First.Executable := AExecutable;
    First.Parameters.Add('--ty-tree-flood');
    First.Parameters.Add('0');
    First.Options := [poNoConsole, poWaitOnExit];
    First.Execute;
  finally
    First.Free;
  end;
end;

function SharedFakeCompilerDirectory: string;
const
  FakeNames: array[0..4] of string =
    ('explicit-fpc', 'env-fpc', 'fpc', 'slow-fpc', 'parent-fpc');
var
  I: Integer;
begin
  if SharedFakeDirectory = '' then
  begin
    SharedFakeDirectory := CreateTestDirectory('tyfpcode-fake-compilers-');
    for I := Low(FakeNames) to High(FakeNames) do
      if not Windows.CopyFile(PChar(ParamStr(0)),
        PChar(IncludeTrailingPathDelimiter(SharedFakeDirectory) +
        FakeNames[I] + '.exe'), False) then
        RaiseLastOSError;
    for I := Low(FakeNames) to High(FakeNames) do
      StartOnce(IncludeTrailingPathDelimiter(SharedFakeDirectory) +
        FakeNames[I] + '.exe');
  end;
  Result := SharedFakeDirectory;
end;

function TToolchainTests.FakeCompilerPath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(SharedFakeCompilerDirectory) +
    AName + '.exe';
end;

function TToolchainTests.ReadLog: TStringList;
begin
  Result := TStringList.Create;
  if FileExists(FLogFileName) then
    Result.LoadFromFile(FLogFileName);
end;

function TToolchainTests.CopyFakeCompilerTo(const ADirectory: string): string;
begin
  AssertTrue('create fake compiler directory ' + ADirectory,
    ForceDirectories(ADirectory));
  Result := IncludeTrailingPathDelimiter(ADirectory) + 'fpc.exe';
  AssertTrue('copy fake compiler to ' + Result,
    Windows.CopyFile(PChar(ParamStr(0)), PChar(Result), False));
  StartOnce(Result);
end;

function TToolchainTests.TryReadFakePid(out APid: DWord): Boolean;
var
  Lines: TStringList;
  Value: QWord;
begin
  Result := False;
  APid := 0;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(FPidFileName);
    except
      on EStreamError do
        Exit;
    end;
    if (Lines.Count > 0) and TryStrToQWord(Trim(Lines[0]), Value) and
      (Value <= High(DWord)) then
    begin
      APid := DWord(Value);
      Result := True;
    end;
  finally
    Lines.Free;
  end;
end;

function TToolchainTests.WaitForFakePid(out APid: DWord): Boolean;
var
  Deadline: QWord;
begin
  APid := 0;
  Deadline := GetTickCount64 + FakePidWaitMs;
  repeat
    if FileExists(FPidFileName) and TryReadFakePid(APid) then
      Exit(True);
    Sleep(FakePidPollIntervalMs);
  until GetTickCount64 >= Deadline;
  Result := False;
end;

procedure TToolchainTests.SetUp;
begin
  inherited SetUp;
  FOriginalCompiler := SysUtils.GetEnvironmentVariable('TYFPCODE_FPC');
  FOriginalFakeLog := SysUtils.GetEnvironmentVariable('TYFPCODE_FAKE_FPC_LOG');
  FOriginalFakePidFile :=
    SysUtils.GetEnvironmentVariable('TYFPCODE_FAKE_FPC_PID_FILE');
  FOriginalPath := SysUtils.GetEnvironmentVariable('PATH');
  FOriginalCurrentDirectory := GetCurrentDir;
  FTempDir := CreateTestDirectory('tyfpcode-toolchain-');
  FLogFileName := IncludeTrailingPathDelimiter(FTempDir) + 'probe.log';
  WriteTestFile(IncludeTrailingPathDelimiter(FTempDir) +
    'tyfpcode-fake-fpc.marker', 'fake fpc fixture');
  FPidFileName := IncludeTrailingPathDelimiter(FTempDir) + 'probe.pid';
  SetEnvironment('TYFPCODE_FAKE_FPC_LOG', FLogFileName);
end;

procedure TToolchainTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  SetCurrentDir(FOriginalCurrentDirectory);
  SetEnvironment('TYFPCODE_FPC', FOriginalCompiler);
  SetEnvironment('PATH', FOriginalPath);
  SetEnvironment('TYFPCODE_FAKE_FPC_LOG', FOriginalFakeLog);
  SetEnvironment('TYFPCODE_FAKE_FPC_PID_FILE', FOriginalFakePidFile);
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the toolchain temp directory is removed; a surviving entry ' +
    'means a probe still owns it: ' + FailedPath, Removed);
end;

procedure TToolchainTests.ExplicitCompilerWinsOverEnvironmentAndPath;
var
  Toolchain: TFpcToolchain;
  Log: TStringList;
begin
  SetEnvironment('TYFPCODE_FPC', FakeCompilerPath('env-fpc'));
  SetEnvironment('PATH', SharedFakeCompilerDirectory + ';' + FOriginalPath);
  Toolchain := TFpcToolchainLocator.Find(FakeCompilerPath('explicit-fpc'));
  AssertTrue('explicit compiler is valid', Toolchain.IsValid);
  AssertEquals(FakeCompilerPath('explicit-fpc'), Toolchain.Executable);
  AssertEquals('9.1.2', Toolchain.Version);
  AssertEquals('explicit-cpu', Toolchain.TargetCpu);
  AssertEquals('explicit-os', Toolchain.TargetOs);
  AssertEquals('', Toolchain.ErrorReason);
  Log := ReadLog;
  try
    AssertEquals('exactly three explicit probes', 3, Log.Count);
    AssertEquals('explicit-fpc.exe|-iV', Log[0]);
    AssertEquals('explicit-fpc.exe|-iTP', Log[1]);
    AssertEquals('explicit-fpc.exe|-iTO', Log[2]);
  finally
    Log.Free;
  end;
end;

procedure TToolchainTests.EnvironmentCompilerWinsOverPath;
var
  Toolchain: TFpcToolchain;
begin
  SetEnvironment('TYFPCODE_FPC', FakeCompilerPath('env-fpc'));
  SetEnvironment('PATH', SharedFakeCompilerDirectory + ';' + FOriginalPath);
  Toolchain := TFpcToolchainLocator.Find;
  AssertTrue('environment compiler is valid', Toolchain.IsValid);
  AssertEquals(FakeCompilerPath('env-fpc'), Toolchain.Executable);
  AssertEquals('8.2.0', Toolchain.Version);
  AssertEquals('environment-cpu', Toolchain.TargetCpu);
  AssertEquals('environment-os', Toolchain.TargetOs);
end;

procedure TToolchainTests.PathOnlyCompilerIsDiscoveredWhenEnvironmentIsUnset;
var
  Toolchain: TFpcToolchain;
begin
  SetEnvironment('TYFPCODE_FPC', '');
  SetEnvironment('PATH', SharedFakeCompilerDirectory);
  try
    Toolchain := TFpcToolchainLocator.Find;
    AssertTrue('PATH-only compiler is valid', Toolchain.IsValid);
    AssertEquals(FakeCompilerPath('fpc'), Toolchain.Executable);
    AssertEquals('7.3.0', Toolchain.Version);
    AssertEquals('path-cpu', Toolchain.TargetCpu);
    AssertEquals('path-os', Toolchain.TargetOs);
  finally
    SetEnvironment('PATH', FOriginalPath);
    SetEnvironment('TYFPCODE_FPC', FOriginalCompiler);
  end;
end;

procedure TToolchainTests.QuotedPathEntryIsDiscoveredWhenEnvironmentIsUnset;
var
  CompilerPath, QuotedDirectory: string;
  Toolchain: TFpcToolchain;
begin
  QuotedDirectory := IncludeTrailingPathDelimiter(FTempDir) + 'quoted tools';
  CompilerPath := CopyFakeCompilerTo(QuotedDirectory);
  SetEnvironment('TYFPCODE_FPC', '');
  SetEnvironment('PATH', '"' + QuotedDirectory + '"');
  try
    Toolchain := TFpcToolchainLocator.Find;
    AssertTrue('compiler in quoted PATH entry is valid', Toolchain.IsValid);
    AssertEquals(CompilerPath, Toolchain.Executable);
  finally
    SetEnvironment('PATH', FOriginalPath);
    SetEnvironment('TYFPCODE_FPC', FOriginalCompiler);
    if FileExists(CompilerPath) then
      SysUtils.DeleteFile(CompilerPath);
    if DirectoryExists(QuotedDirectory) then
      RemoveDir(QuotedDirectory);
  end;
end;

procedure TToolchainTests.EmptyPathEntrySearchesCurrentDirectory;
var
  CompilerPath, CurrentDirectory, MissingDirectory: string;
  Toolchain: TFpcToolchain;
begin
  CurrentDirectory := IncludeTrailingPathDelimiter(FTempDir) + 'current tools';
  CompilerPath := CopyFakeCompilerTo(CurrentDirectory);
  MissingDirectory := IncludeTrailingPathDelimiter(FTempDir) + 'missing tools';
  SetEnvironment('TYFPCODE_FPC', '');
  SetEnvironment('PATH', PathSeparator + MissingDirectory);
  SetCurrentDir(CurrentDirectory);
  try
    Toolchain := TFpcToolchainLocator.Find;
    AssertTrue('empty PATH entry searches current directory', Toolchain.IsValid);
    AssertEquals(CompilerPath, Toolchain.Executable);
  finally
    SetCurrentDir(FOriginalCurrentDirectory);
    SetEnvironment('PATH', FOriginalPath);
    SetEnvironment('TYFPCODE_FPC', FOriginalCompiler);
    if FileExists(CompilerPath) then
      SysUtils.DeleteFile(CompilerPath);
    if DirectoryExists(CurrentDirectory) then
      RemoveDir(CurrentDirectory);
  end;
end;

procedure TToolchainTests.MissingExplicitCompilerReturnsTypedFailure;
var
  MissingPath: string;
  Toolchain: TFpcToolchain;
  Log: TStringList;
begin
  MissingPath := FakeCompilerPath('missing-fpc');
  SetEnvironment('TYFPCODE_FPC', FakeCompilerPath('env-fpc'));
  SetEnvironment('PATH', SharedFakeCompilerDirectory + ';' + FOriginalPath);
  Toolchain := TFpcToolchainLocator.Find(MissingPath);
  AssertFalse('missing explicit compiler is invalid', Toolchain.IsValid);
  AssertEquals('', Toolchain.Executable);
  AssertTrue('failure names missing compiler',
    Pos(MissingPath, Toolchain.ErrorReason) > 0);
  AssertTrue('failure explains not found',
    Pos('not found', LowerCase(Toolchain.ErrorReason)) > 0);
  Log := ReadLog;
  try
    AssertEquals('a missing explicit compiler must be rejected before any ' +
      'probe runs', 0, Log.Count);
  finally
    Log.Free;
  end;
end;

procedure TToolchainTests.TimedOutProbeReturnsTypedFailureAndStops;
var
  ExitCode, FakePid: DWord;
  FindThread: TFindToolchainThread;
  ProcessHandle: THandle;
  StartedAt, Elapsed: QWord;
  SlowCompiler: string;
  Toolchain: TFpcToolchain;
begin
  ProcessHandle := 0;
  FindThread := nil;
  ExitCode := STILL_ACTIVE;
  SetEnvironment('TYFPCODE_FAKE_FPC_PID_FILE', FPidFileName);
  SlowCompiler := FakeCompilerPath('slow-fpc');
  StartedAt := GetTickCount64;
  try
    FindThread := TFindToolchainThread.Create(SlowCompiler);
    FindThread.Start;
    AssertTrue('slow fake publishes its OS process id', WaitForFakePid(FakePid));
    ProcessHandle := Windows.OpenProcess(SYNCHRONIZE or PROCESS_QUERY_INFORMATION,
      False, FakePid);
    AssertTrue('open owned fake process by published PID', ProcessHandle <> 0);
    FindThread.WaitFor;
    Elapsed := GetTickCount64 - StartedAt;
    Toolchain := FindThread.Toolchain;
    AssertFalse('timed out compiler is invalid', Toolchain.IsValid);
    AssertTrue('timeout has a typed reason',
      Pos('timed out', LowerCase(Toolchain.ErrorReason)) > 0);
    AssertEquals(
      'owned child is signaled before Find returns; fake pid=' +
      IntToStr(FakePid) + '; ' + Toolchain.ErrorReason,
      QWord(WAIT_OBJECT_0), QWord(Windows.WaitForSingleObject(ProcessHandle, 0)));
    AssertTrue('read owned child final exit state',
      Windows.GetExitCodeProcess(ProcessHandle, ExitCode));
    AssertTrue('owned child is not still active', ExitCode <> STILL_ACTIVE);
    AssertTrue('five-second budget includes cleanup; elapsed=' +
      IntToStr(Elapsed) + 'ms; ' + Toolchain.ErrorReason,
      Elapsed < ProbeTimeoutMs + ProbeReportMarginMs);
  finally
    if ProcessHandle <> 0 then
    begin
      if Windows.WaitForSingleObject(ProcessHandle, 0) = WAIT_TIMEOUT then
      begin
        Windows.TerminateProcess(ProcessHandle, 99);
        Windows.WaitForSingleObject(ProcessHandle, 1000);
      end;
      Windows.CloseHandle(ProcessHandle);
    end;
    if Assigned(FindThread) then
    begin
      FindThread.WaitFor;
      FindThread.Free;
    end;
    SetEnvironment('TYFPCODE_FAKE_FPC_PID_FILE', FOriginalFakePidFile);
  end;
end;

procedure TToolchainTests.ClosingTheWindowEndsTheCompilerItAsked;
var
  Child: DWord;
  Form: TMainForm;
  Kept: RawByteString;
  Process: THandle;
  SettingsPath: string;
begin
  SetEnvironment('TYFPCODE_FAKE_FPC_PID_FILE', FPidFileName);
  SetEnvironment('TYFPCODE_FPC', FakeCompilerPath('parent-fpc'));
  SettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  Kept := '';
  if FileExists(SettingsPath) then
    Kept := ReadTestFile(SettingsPath);
  Process := 0;
  Form := TMainForm.Create(nil);
  try
    AssertTrue('the compiler the window asks has started another',
      WaitForFakePid(Child));
    Process := Windows.OpenProcess(SYNCHRONIZE or PROCESS_TERMINATE, False,
      Child);
    AssertTrue('it runs', Process <> 0);
  finally
    Form.Free;
    if Kept <> '' then
      WriteTestFile(SettingsPath, Kept);
  end;
  try
    AssertEquals('both end with the window', QWord(WAIT_OBJECT_0),
      QWord(Windows.WaitForSingleObject(Process, 5000)));
  finally
    Windows.TerminateProcess(Process, 1);
    Windows.CloseHandle(Process);
  end;
end;

procedure TToolchainTests.ImpersonationRefusesOutsideALiveFixtureDirectory;
var
  StrayDirectory, StrayLogPath: string;
  Probe: TProcess;
  FailedPath: string;
begin
  StrayDirectory := CreateTestDirectory('tyfpcode-stray-log-');
  try
    StrayLogPath := IncludeTrailingPathDelimiter(StrayDirectory) + 'probe.log';
    SetEnvironment('TYFPCODE_FAKE_FPC_LOG', StrayLogPath);
    Probe := TProcess.Create(nil);
    try
      Probe.Executable := ParamStr(0);
      Probe.Parameters.Add('-iV');
      Probe.Options := [poUsePipes, poStderrToOutPut, poNoConsole,
        poWaitOnExit];
      Probe.Execute;
      AssertTrue('a leaked fake-compiler log variable must not let the test ' +
        'binary exit zero having run nothing; exit status was ' +
        IntToStr(Probe.ExitStatus), Probe.ExitStatus <> 0);
    finally
      Probe.Free;
    end;
    AssertFalse('impersonation outside a live fixture directory must write ' +
      'no log: ' + StrayLogPath, FileExists(StrayLogPath));
  finally
    SetEnvironment('TYFPCODE_FAKE_FPC_LOG', FLogFileName);
    AssertTrue('the stray log directory is removed: ' + FailedPath,
      RemoveTestTree(StrayDirectory,
        GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath));
  end;
end;

initialization
  RegisterTest(TToolchainTests);

finalization
  if SharedFakeDirectory <> '' then
    RemoveTestTree(SharedFakeDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, SharedFakeCleanupFailure);

end.
