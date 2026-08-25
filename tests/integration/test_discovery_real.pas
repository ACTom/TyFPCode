unit test_discovery_real;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.discovery, tyfpcode.core.process, tyfpcode.core.toolchain;

type
  TDiscoveryIntegrationTests = class(TTestCase)
  private
    FDiscovery: TTyToolchainDiscovery;
    FProcesses: ITyProcessFactory;
    function DirectorySnapshot(const APath: string): string;
    function DriveToCompletion(ATimeoutMs: QWord): Boolean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RealDiscoveryProbesTheInstalledCompiler;
    procedure RealDiscoveryToleratesAnAbsentLazBuild;
    procedure RealDiscoveryWritesNothingIntoTheCompilerDirectory;
  end;

implementation

const
  DiscoveryDriveTimeoutMs = QWord(30000);
  DiscoveryDrivePollMs = 10;

procedure TDiscoveryIntegrationTests.SetUp;
begin
  inherited SetUp;
  FProcesses := TProcessSessionFactory.Create;
  FDiscovery := TTyToolchainDiscovery.Create(FProcesses);
end;

procedure TDiscoveryIntegrationTests.TearDown;
begin
  FDiscovery.Free;
  FDiscovery := nil;
  FProcesses := nil;
  inherited TearDown;
end;

function TDiscoveryIntegrationTests.DriveToCompletion(
  ATimeoutMs: QWord): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + ATimeoutMs;
  repeat
    FDiscovery.Poll;
    if FDiscovery.Phase = tdpComplete then
      Exit(True);
    Sleep(DiscoveryDrivePollMs);
  until GetTickCount64 >= Deadline;
  Result := FDiscovery.Phase = tdpComplete;
end;

function TDiscoveryIntegrationTests.DirectorySnapshot(
  const APath: string): string;
var
  Entries: TStringList;
  Info: TSearchRec;
begin
  Entries := TStringList.Create;
  try
    Entries.Sorted := True;
    if FindFirst(IncludeTrailingPathDelimiter(APath) + '*', faAnyFile,
      Info) = 0 then
      try
        repeat
          if (Info.Name <> '.') and (Info.Name <> '..') then
            Entries.Add(Info.Name + '|' + IntToStr(Info.Size) + '|' +
              IntToStr(Info.Time));
        until FindNext(Info) <> 0;
      finally
        FindClose(Info);
      end;
    Result := Entries.Text;
  finally
    Entries.Free;
  end;
end;

procedure TDiscoveryIntegrationTests.RealDiscoveryProbesTheInstalledCompiler;
var
  Candidate, LazBuild: string;
  FpcOrigin, LazBuildOrigin: TTyToolchainOrigin;
  Identity: TFpcToolchainIdentity;
begin
  Candidate := FindFpcCandidate(FpcOrigin);
  AssertTrue('an installed compiler is required by this integration suite',
    Candidate <> '');
  LazBuild := FindLazBuildCandidate(LazBuildOrigin);
  FDiscovery.Start(Candidate, LazBuild, FpcOrigin);
  AssertTrue('discovery completes inside its bound',
    DriveToCompletion(DiscoveryDriveTimeoutMs));
  AssertEquals('the real compiler probe reported no failure', '',
    FDiscovery.State(tdtFpcCompiler).Failure);
  AssertTrue('the real compiler reported a version',
    FDiscovery.State(tdtFpcCompiler).Version <> '');
  AssertTrue('the real compiler reported a target cpu',
    FDiscovery.State(tdtFpcCompiler).TargetCpu <> '');
  AssertTrue('the real compiler reported a target os',
    FDiscovery.State(tdtFpcCompiler).TargetOs <> '');
  Identity := FDiscovery.Identity;
  AssertTrue('a real discovery mints a valid identity', Identity.IsValid);
  AssertTrue('a real compiler has a non zero size on disk',
    Identity.CompilerSizeBytes > 0);
end;

procedure TDiscoveryIntegrationTests.RealDiscoveryToleratesAnAbsentLazBuild;
var
  Candidate: string;
  FpcOrigin: TTyToolchainOrigin;
begin
  Candidate := FindFpcCandidate(FpcOrigin);
  AssertTrue('an installed compiler is required by this integration suite',
    Candidate <> '');
  FDiscovery.Start(Candidate, '', FpcOrigin);
  AssertTrue('discovery completes inside its bound',
    DriveToCompletion(DiscoveryDriveTimeoutMs));
  AssertEquals('an absent optional tool names its own reason',
    DiscoveryMessageNoCandidate, FDiscovery.State(tdtLazBuild).Failure);
  AssertTrue('an absent optional tool leaves the compiler discovered',
    FDiscovery.Identity.IsValid);
end;

procedure TDiscoveryIntegrationTests.
  RealDiscoveryWritesNothingIntoTheCompilerDirectory;
var
  After, Before, Candidate, CompilerDirectory: string;
  FpcOrigin, LazBuildOrigin: TTyToolchainOrigin;
begin
  Candidate := FindFpcCandidate(FpcOrigin);
  AssertTrue('an installed compiler is required by this integration suite',
    Candidate <> '');
  CompilerDirectory := ExtractFileDir(Candidate);
  Before := DirectorySnapshot(CompilerDirectory);
  FDiscovery.Start(Candidate, FindLazBuildCandidate(LazBuildOrigin),
    FpcOrigin);
  AssertTrue('discovery completes inside its bound',
    DriveToCompletion(DiscoveryDriveTimeoutMs));
  After := DirectorySnapshot(CompilerDirectory);
  AssertEquals('discovery never writes into an externally managed toolchain',
    Before, After);
end;

initialization
  RegisterTest(TDiscoveryIntegrationTests);

end.
