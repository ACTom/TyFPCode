unit test_toolchain_identity;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, fpcunit, testregistry,
  tyfpcode.core.toolchain, test_support;

type
  TToolchainIdentityTests = class(TTestCase)
  private
    FOriginalFpc: string;
    FOriginalLazBuild: string;
    FOriginalPath: string;
    FTempDir: string;
    function SampleIdentity(const ACompilerPath: string):
      TFpcToolchainIdentity;
    procedure SetEnvironment(const AName, AValue: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FingerprintTextNamesEveryInputItObserves;
    procedure FingerprintExcludesOriginSoOneInstallKeepsOneIdentity;
    procedure IdentityIdIsStableForAnUnchangedFingerprint;
    procedure AChangedCompilerVersionYieldsANewIdentity;
    procedure AChangedCompilerFileSizeYieldsANewIdentity;
    procedure AChangedLazBuildVersionYieldsANewIdentity;
    procedure IdentityIsInvalidWhileItsCompilerIsInvalid;
    procedure EnvironmentCandidateWinsOverSearchPath;
    procedure AnAbsentCandidateReportsUnknownOrigin;
    procedure LazBuildCandidateComesFromItsOwnEnvironmentVariable;
    procedure CompareFpcVersionsOrdersNumericFields;
    procedure CompareFpcVersionsTreatsMissingFieldsAsZero;
  end;

implementation

const
  SampleFpcVersion = '3.2.2';
  SampleLazBuildVersion = '4.4';
  SampleCompilerBytes = 'compiler bytes';

procedure TToolchainIdentityTests.SetEnvironment(const AName,
  AValue: string);
begin
  if AValue = '' then
    Windows.SetEnvironmentVariable(PChar(AName), nil)
  else
    Windows.SetEnvironmentVariable(PChar(AName), PChar(AValue));
end;

procedure TToolchainIdentityTests.SetUp;
begin
  inherited SetUp;
  FOriginalFpc := SysUtils.GetEnvironmentVariable('TYFPCODE_FPC');
  FOriginalLazBuild := SysUtils.GetEnvironmentVariable('TYFPCODE_LAZBUILD');
  FOriginalPath := SysUtils.GetEnvironmentVariable('PATH');
  FTempDir := CreateTestDirectory('tyfpcode-identity-');
end;

procedure TToolchainIdentityTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  SetEnvironment('TYFPCODE_FPC', FOriginalFpc);
  SetEnvironment('TYFPCODE_LAZBUILD', FOriginalLazBuild);
  SetEnvironment('PATH', FOriginalPath);
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the identity temp directory is removed: ' + FailedPath,
    Removed);
end;

function TToolchainIdentityTests.SampleIdentity(const ACompilerPath: string):
  TFpcToolchainIdentity;
begin
  Result := Default(TFpcToolchainIdentity);
  Result.Compiler.Executable := ACompilerPath;
  Result.Compiler.Version := SampleFpcVersion;
  Result.Compiler.TargetCpu := 'x86_64';
  Result.Compiler.TargetOs := 'win64';
  Result.Compiler.ErrorReason := '';
  Result.LazBuildPath := IncludeTrailingPathDelimiter(FTempDir) +
    'lazbuild.exe';
  Result.LazBuildVersion := SampleLazBuildVersion;
  Result.Origin := ttoSearchPath;
end;

procedure TToolchainIdentityTests.FingerprintTextNamesEveryInputItObserves;
var
  CompilerPath, Fingerprint: string;
  Identity: TFpcToolchainIdentity;
begin
  CompilerPath := IncludeTrailingPathDelimiter(FTempDir) + 'fpc.exe';
  WriteTestFile(CompilerPath, SampleCompilerBytes);
  Identity := StampToolchainIdentity(SampleIdentity(CompilerPath));
  Fingerprint := Identity.Fingerprint;
  AssertTrue('the fingerprint carries a schema field',
    Pos('schema=1', Fingerprint) > 0);
  AssertTrue('the fingerprint carries the compiler path',
    Pos('compiler=', Fingerprint) > 0);
  AssertTrue('the fingerprint carries the compiler version',
    Pos('version=' + SampleFpcVersion, Fingerprint) > 0);
  AssertTrue('the fingerprint carries the target cpu',
    Pos('targetcpu=x86_64', Fingerprint) > 0);
  AssertTrue('the fingerprint carries the target os',
    Pos('targetos=win64', Fingerprint) > 0);
  AssertTrue('the fingerprint carries the compiler size',
    Pos('compilersize=' + IntToStr(Length(SampleCompilerBytes)),
    Fingerprint) > 0);
  AssertTrue('the fingerprint carries the compiler modification time',
    Pos('compilermodified=', Fingerprint) > 0);
  AssertTrue('the fingerprint carries the lazbuild path',
    Pos('lazbuild=', Fingerprint) > 0);
  AssertTrue('the fingerprint carries the lazbuild version',
    Pos('lazbuildversion=' + SampleLazBuildVersion, Fingerprint) > 0);
end;

procedure TToolchainIdentityTests.
  FingerprintExcludesOriginSoOneInstallKeepsOneIdentity;
var
  CompilerPath: string;
  FromEnvironment, FromPath: TFpcToolchainIdentity;
begin
  CompilerPath := IncludeTrailingPathDelimiter(FTempDir) + 'fpc.exe';
  WriteTestFile(CompilerPath, SampleCompilerBytes);
  FromPath := SampleIdentity(CompilerPath);
  FromPath.Origin := ttoSearchPath;
  FromEnvironment := SampleIdentity(CompilerPath);
  FromEnvironment.Origin := ttoEnvironment;
  FromPath := StampToolchainIdentity(FromPath);
  FromEnvironment := StampToolchainIdentity(FromEnvironment);
  AssertEquals('the fingerprint text names no origin', 0,
    Pos('origin', FromPath.Fingerprint));
  AssertEquals('one installation reached two ways keeps one identity',
    FromPath.Id, FromEnvironment.Id);
  AssertEquals('SearchPath', ToolchainOriginName(FromPath.Origin));
  AssertEquals('Environment', ToolchainOriginName(FromEnvironment.Origin));
end;

procedure TToolchainIdentityTests.IdentityIdIsStableForAnUnchangedFingerprint;
var
  CompilerPath: string;
  First, Second: TFpcToolchainIdentity;
begin
  CompilerPath := IncludeTrailingPathDelimiter(FTempDir) + 'fpc.exe';
  WriteTestFile(CompilerPath, SampleCompilerBytes);
  First := StampToolchainIdentity(SampleIdentity(CompilerPath));
  Second := StampToolchainIdentity(SampleIdentity(CompilerPath));
  AssertEquals('an unchanged fingerprint yields the same identity',
    First.Id, Second.Id);
  AssertEquals('the identity carries the readable prefix', 1,
    Pos(ToolchainIdPrefix, First.Id));
  AssertEquals('the identity carries a sixteen digit hash',
    Length(ToolchainIdPrefix) + 16, Length(First.Id));
  AssertTrue('the stamped identity is valid', First.IsValid);
end;

procedure TToolchainIdentityTests.AChangedCompilerVersionYieldsANewIdentity;
var
  CompilerPath: string;
  Original, Updated: TFpcToolchainIdentity;
begin
  CompilerPath := IncludeTrailingPathDelimiter(FTempDir) + 'fpc.exe';
  WriteTestFile(CompilerPath, SampleCompilerBytes);
  Original := StampToolchainIdentity(SampleIdentity(CompilerPath));
  Updated := SampleIdentity(CompilerPath);
  Updated.Compiler.Version := '3.2.4';
  Updated := StampToolchainIdentity(Updated);
  AssertFalse('a changed compiler version mints a new identity',
    Original.Id = Updated.Id);
end;

procedure TToolchainIdentityTests.AChangedCompilerFileSizeYieldsANewIdentity;
var
  CompilerPath: string;
  Original, Updated: TFpcToolchainIdentity;
begin
  CompilerPath := IncludeTrailingPathDelimiter(FTempDir) + 'fpc.exe';
  WriteTestFile(CompilerPath, SampleCompilerBytes);
  Original := StampToolchainIdentity(SampleIdentity(CompilerPath));
  WriteTestFile(CompilerPath, SampleCompilerBytes + ' plus an update');
  Updated := StampToolchainIdentity(SampleIdentity(CompilerPath));
  AssertFalse('a changed compiler file mints a new identity',
    Original.Id = Updated.Id);
end;

procedure TToolchainIdentityTests.AChangedLazBuildVersionYieldsANewIdentity;
var
  CompilerPath: string;
  Original, Updated: TFpcToolchainIdentity;
begin
  CompilerPath := IncludeTrailingPathDelimiter(FTempDir) + 'fpc.exe';
  WriteTestFile(CompilerPath, SampleCompilerBytes);
  Original := StampToolchainIdentity(SampleIdentity(CompilerPath));
  Updated := SampleIdentity(CompilerPath);
  Updated.LazBuildVersion := '4.6';
  Updated := StampToolchainIdentity(Updated);
  AssertFalse('a changed lazbuild version mints a new identity',
    Original.Id = Updated.Id);
end;

procedure TToolchainIdentityTests.IdentityIsInvalidWhileItsCompilerIsInvalid;
var
  Identity: TFpcToolchainIdentity;
begin
  Identity := Default(TFpcToolchainIdentity);
  Identity.Compiler.ErrorReason := 'compiler not found';
  Identity := StampToolchainIdentity(Identity);
  AssertEquals('a failed probe mints no identity', '', Identity.Id);
  AssertEquals('a failed probe mints no fingerprint', '',
    Identity.Fingerprint);
  AssertFalse('an identity without a valid compiler is invalid',
    Identity.IsValid);
  AssertFalse('an identity without lazbuild reports so',
    Identity.HasLazBuild);
end;

procedure TToolchainIdentityTests.EnvironmentCandidateWinsOverSearchPath;
var
  Candidate, EnvironmentPath, SearchDirectory: string;
  Origin: TTyToolchainOrigin;
begin
  EnvironmentPath := IncludeTrailingPathDelimiter(FTempDir) + 'env-fpc.exe';
  WriteTestFile(EnvironmentPath, SampleCompilerBytes);
  SearchDirectory := IncludeTrailingPathDelimiter(FTempDir) + 'onpath';
  AssertTrue('create the search directory',
    ForceDirectories(SearchDirectory));
  WriteTestFile(IncludeTrailingPathDelimiter(SearchDirectory) + 'fpc.exe',
    SampleCompilerBytes);
  SetEnvironment('TYFPCODE_FPC', EnvironmentPath);
  SetEnvironment('PATH', SearchDirectory);
  Candidate := FindFpcCandidate(Origin);
  AssertEquals('the environment candidate wins',
    ExpandFileName(EnvironmentPath), Candidate);
  AssertEquals('the origin records the environment', Ord(ttoEnvironment),
    Ord(Origin));
end;

procedure TToolchainIdentityTests.AnAbsentCandidateReportsUnknownOrigin;
var
  Candidate: string;
  Origin: TTyToolchainOrigin;
begin
  SetEnvironment('TYFPCODE_FPC', '');
  SetEnvironment('PATH', IncludeTrailingPathDelimiter(FTempDir) + 'empty');
  Candidate := FindFpcCandidate(Origin);
  AssertEquals('no candidate is reported', '', Candidate);
  AssertEquals('the origin is unknown', Ord(ttoUnknown), Ord(Origin));
  AssertEquals('Unknown', ToolchainOriginName(Origin));
end;

procedure TToolchainIdentityTests.
  LazBuildCandidateComesFromItsOwnEnvironmentVariable;
var
  Candidate, LazBuildPath: string;
  Origin: TTyToolchainOrigin;
begin
  LazBuildPath := IncludeTrailingPathDelimiter(FTempDir) + 'lazbuild.exe';
  WriteTestFile(LazBuildPath, 'lazbuild bytes');
  SetEnvironment('TYFPCODE_LAZBUILD', LazBuildPath);
  SetEnvironment('PATH', IncludeTrailingPathDelimiter(FTempDir) + 'empty');
  Candidate := FindLazBuildCandidate(Origin);
  AssertEquals('the lazbuild candidate comes from its own variable',
    ExpandFileName(LazBuildPath), Candidate);
  AssertEquals('the origin records the environment', Ord(ttoEnvironment),
    Ord(Origin));
end;

procedure TToolchainIdentityTests.CompareFpcVersionsOrdersNumericFields;
begin
  AssertEquals('3.2.2 precedes 3.2.4', -1,
    CompareFpcVersions('3.2.2', '3.2.4'));
  AssertEquals('3.2.4 follows 3.2.2', 1,
    CompareFpcVersions('3.2.4', '3.2.2'));
  AssertEquals('equal versions compare equal', 0,
    CompareFpcVersions('3.2.2', '3.2.2'));
  AssertEquals('2.6.4 precedes the supported minimum', -1,
    CompareFpcVersions('2.6.4', MinimumFpcVersion));
  AssertEquals('3.2.2 exceeds the supported minimum', 1,
    CompareFpcVersions('3.2.2', MinimumFpcVersion));
end;

procedure TToolchainIdentityTests.CompareFpcVersionsTreatsMissingFieldsAsZero;
begin
  AssertEquals('a missing patch field reads as zero', 0,
    CompareFpcVersions('3.2', '3.2.0'));
  AssertEquals('an empty version reads as zero', 0,
    CompareFpcVersions('', '0.0.0'));
  AssertEquals('a non numeric field reads as zero', 0,
    CompareFpcVersions('3.2.rc1', '3.2.0'));
end;

initialization
  RegisterTest(TToolchainIdentityTests);

end.
