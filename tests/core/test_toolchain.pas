unit test_toolchain;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, fpcunit, testregistry,
  tyfpcode.core.toolchain;

type
  TToolchainTests = class(TTestCase)
  private
    FTempDir: string;
    FLogFileName: string;
    FOriginalCompiler: string;
    FOriginalFakeLog: string;
    FOriginalPath: string;
    function FakeCompilerPath(const AName: string): string;
    procedure SetEnvironment(const AName, AValue: string);
    function ReadLog: TStringList;
    function DeleteWhenReleased(const AFileName: string): Boolean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ExplicitCompilerWinsOverEnvironmentAndPath;
    procedure EnvironmentCompilerWinsOverPath;
    procedure MissingExplicitCompilerReturnsTypedFailure;
    procedure TimedOutProbeReturnsTypedFailureAndStops;
  end;

implementation

procedure TToolchainTests.SetEnvironment(const AName, AValue: string);
begin
  if AValue = '' then
    Windows.SetEnvironmentVariable(PChar(AName), nil)
  else
    Windows.SetEnvironmentVariable(PChar(AName), PChar(AValue));
end;

function TToolchainTests.FakeCompilerPath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + AName + '.exe';
end;

function TToolchainTests.ReadLog: TStringList;
begin
  Result := TStringList.Create;
  if FileExists(FLogFileName) then
    Result.LoadFromFile(FLogFileName);
end;

function TToolchainTests.DeleteWhenReleased(const AFileName: string): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + 1000;
  repeat
    if SysUtils.DeleteFile(AFileName) then
      Exit(True);
    Sleep(10);
  until GetTickCount64 >= Deadline;
  Result := False;
end;

procedure TToolchainTests.SetUp;
const
  FakeNames: array[0..3] of string =
    ('explicit-fpc', 'env-fpc', 'fpc', 'slow-fpc');
var
  I: Integer;
begin
  inherited SetUp;
  FOriginalCompiler := SysUtils.GetEnvironmentVariable('TYFPCODE_FPC');
  FOriginalFakeLog := SysUtils.GetEnvironmentVariable('TYFPCODE_FAKE_FPC_LOG');
  FOriginalPath := SysUtils.GetEnvironmentVariable('PATH');
  FTempDir := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-toolchain-' + IntToHex(GetTickCount64, 16);
  AssertTrue('create toolchain temp directory', CreateDir(FTempDir));
  FLogFileName := IncludeTrailingPathDelimiter(FTempDir) + 'probe.log';
  for I := Low(FakeNames) to High(FakeNames) do
    AssertTrue('copy compiled fake ' + FakeNames[I],
      Windows.CopyFile(PChar(ParamStr(0)),
        PChar(FakeCompilerPath(FakeNames[I])), False));
  SetEnvironment('TYFPCODE_FAKE_FPC_LOG', FLogFileName);
end;

procedure TToolchainTests.TearDown;
const
  FakeNames: array[0..3] of string =
    ('explicit-fpc', 'env-fpc', 'fpc', 'slow-fpc');
var
  I: Integer;
begin
  SetEnvironment('TYFPCODE_FPC', FOriginalCompiler);
  SetEnvironment('PATH', FOriginalPath);
  SetEnvironment('TYFPCODE_FAKE_FPC_LOG', FOriginalFakeLog);
  if FileExists(FLogFileName) then
    SysUtils.DeleteFile(FLogFileName);
  for I := Low(FakeNames) to High(FakeNames) do
    if FileExists(FakeCompilerPath(FakeNames[I])) then
      SysUtils.DeleteFile(FakeCompilerPath(FakeNames[I]));
  if DirectoryExists(FTempDir) then
    RemoveDir(FTempDir);
  inherited TearDown;
end;

procedure TToolchainTests.ExplicitCompilerWinsOverEnvironmentAndPath;
var
  Toolchain: TFpcToolchain;
  Log: TStringList;
begin
  SetEnvironment('TYFPCODE_FPC', FakeCompilerPath('env-fpc'));
  SetEnvironment('PATH', FTempDir + ';' + FOriginalPath);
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
  SetEnvironment('PATH', FTempDir + ';' + FOriginalPath);
  Toolchain := TFpcToolchainLocator.Find;
  AssertTrue('environment compiler is valid', Toolchain.IsValid);
  AssertEquals(FakeCompilerPath('env-fpc'), Toolchain.Executable);
  AssertEquals('8.2.0', Toolchain.Version);
  AssertEquals('environment-cpu', Toolchain.TargetCpu);
  AssertEquals('environment-os', Toolchain.TargetOs);
end;

procedure TToolchainTests.MissingExplicitCompilerReturnsTypedFailure;
var
  MissingPath: string;
  Toolchain: TFpcToolchain;
begin
  MissingPath := FakeCompilerPath('missing-fpc');
  SetEnvironment('TYFPCODE_FPC', FakeCompilerPath('env-fpc'));
  SetEnvironment('PATH', FTempDir + ';' + FOriginalPath);
  Toolchain := TFpcToolchainLocator.Find(MissingPath);
  AssertFalse('missing explicit compiler is invalid', Toolchain.IsValid);
  AssertEquals('', Toolchain.Executable);
  AssertTrue('failure names missing compiler',
    Pos(MissingPath, Toolchain.ErrorReason) > 0);
  AssertTrue('failure explains not found',
    Pos('not found', LowerCase(Toolchain.ErrorReason)) > 0);
end;

procedure TToolchainTests.TimedOutProbeReturnsTypedFailureAndStops;
var
  StartedAt, Elapsed: QWord;
  Toolchain: TFpcToolchain;
begin
  StartedAt := GetTickCount64;
  Toolchain := TFpcToolchainLocator.Find(FakeCompilerPath('slow-fpc'));
  Elapsed := GetTickCount64 - StartedAt;
  AssertFalse('timed out compiler is invalid', Toolchain.IsValid);
  AssertTrue('timeout has a typed reason',
    Pos('timed out', LowerCase(Toolchain.ErrorReason)) > 0);
  AssertTrue('overall probe remains bounded', Elapsed < 7000);
  AssertTrue('timed-out child released its executable',
    DeleteWhenReleased(FakeCompilerPath('slow-fpc')));
end;

initialization
  RegisterTest(TToolchainTests);

end.
