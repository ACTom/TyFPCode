unit test_designprofiles;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support, test_controller,
  tyfpcode.core.process, tyfpcode.design.profiles;

type
  TDesignerProfilesTests = class(TTestCase)
  private
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FRoot: string;
    FSupervisor: TTyDesignerProfileSupervisor;
    function GenerationFor(const AGenerations: TTyDesignerGenerations;
      const AFingerprint: string): TTyDesignerGeneration;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure QueueNeverReusesTheActiveDirectory;
    procedure FailedHealthNeverBecomesActive;
    procedure LogsNameTheFailingClass;
    procedure TwoGenerationsQueueInParallelWithoutSharingADirectory;
  end;

implementation

const
  ProfilesBaseKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';
  ProfilesButtonKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4,atflatcontrols@a11815006f884f20625ba3aacedf18ef1f72ecf7|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';

procedure TDesignerProfilesTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode designprofiles ');
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
  FSupervisor := TTyDesignerProfileSupervisor.Create(FProcessesRef, FRoot);
end;

procedure TDesignerProfilesTests.TearDown;
var
  FailedPath: string;
begin
  FSupervisor.Free;
  FSupervisor := nil;
  FProcessesRef := nil;
  FProcesses := nil;
  AssertTrue('The profile tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TDesignerProfilesTests.GenerationFor(
  const AGenerations: TTyDesignerGenerations;
  const AFingerprint: string): TTyDesignerGeneration;
var
  Index: Integer;
begin
  for Index := 0 to High(AGenerations) do
    if AGenerations[Index].Fingerprint = AFingerprint then
      Exit(AGenerations[Index]);
  Fail('the generation for the fingerprint is missing');
  Result := Default(TTyDesignerGeneration);
end;

procedure TDesignerProfilesTests.QueueNeverReusesTheActiveDirectory;
var
  ActiveDir, ActiveKey, FirstDir, SecondDir, Reason: string;
begin
  AssertTrue('the base generation queues',
    FSupervisor.QueueGeneration(ProfilesBaseKey, FirstDir, Reason));
  AssertTrue('the base generation records health',
    FSupervisor.RecordHealth(ProfilesBaseKey, 0, ['TWidget'],
      ['TWidget'], Reason));
  AssertTrue('there is an active generation',
    FSupervisor.ActiveGeneration(ActiveKey, ActiveDir));
  AssertEquals('the base generation is active', ProfilesBaseKey,
    ActiveKey);
  AssertTrue('the second generation queues',
    FSupervisor.QueueGeneration(ProfilesButtonKey, SecondDir, Reason));
  AssertTrue('the second directory differs from the first',
    SecondDir <> FirstDir);
  AssertTrue('the second directory never reuses the active one',
    SecondDir <> ActiveDir);
  AssertTrue('the second directory exists',
    DirectoryExists(SecondDir));
  AssertTrue('the build runs behind the process seam',
    FProcesses.CreatedCount >= 2);
end;

procedure TDesignerProfilesTests.FailedHealthNeverBecomesActive;
var
  ActiveKey, ActiveDir, QueuedDir, Reason: string;
begin
  AssertTrue('the base generation queues',
    FSupervisor.QueueGeneration(ProfilesBaseKey, QueuedDir, Reason));
  AssertTrue('the base generation records health',
    FSupervisor.RecordHealth(ProfilesBaseKey, 0, ['TWidget'],
      ['TWidget'], Reason));
  AssertTrue('the button generation queues',
    FSupervisor.QueueGeneration(ProfilesButtonKey, QueuedDir, Reason));
  AssertFalse('the broken health records a refusal',
    FSupervisor.RecordHealth(ProfilesButtonKey, 0,
      ['TWidget', 'TBrokenWidget'], ['TWidget'], Reason));
  AssertTrue('the refusal names the failing class',
    Pos('TBrokenWidget', Reason) > 0);
  AssertTrue('there is still an active generation',
    FSupervisor.ActiveGeneration(ActiveKey, ActiveDir));
  AssertEquals('the failed generation never becomes active',
    ProfilesBaseKey, ActiveKey);
end;

procedure TDesignerProfilesTests.LogsNameTheFailingClass;
var
  Found: TTyDesignerGeneration;
  Generations: TTyDesignerGenerations;
  LogText: RawByteString;
  QueuedDir, Reason: string;
begin
  AssertTrue('the button generation queues',
    FSupervisor.QueueGeneration(ProfilesButtonKey, QueuedDir, Reason));
  AssertFalse('the broken health records a refusal',
    FSupervisor.RecordHealth(ProfilesButtonKey, 0,
      ['TWidget', 'TBrokenWidget'], ['TWidget'], Reason));
  Generations := FSupervisor.Generations;
  Found := GenerationFor(Generations, ProfilesButtonKey);
  AssertTrue('the failed generation carries a log path',
    Found.LogPath <> '');
  AssertTrue('the log file exists', FileExists(Found.LogPath));
  LogText := ReadTestFile(Found.LogPath);
  AssertTrue('the log names the failing class',
    Pos('TBrokenWidget', string(LogText)) > 0);
end;

procedure TDesignerProfilesTests.TwoGenerationsQueueInParallelWithoutSharingADirectory;
var
  FirstDir, SecondDir, Reason: string;
  Generations: TTyDesignerGenerations;
begin
  AssertTrue('the base generation queues',
    FSupervisor.QueueGeneration(ProfilesBaseKey, FirstDir, Reason));
  AssertTrue('the button generation queues',
    FSupervisor.QueueGeneration(ProfilesButtonKey, SecondDir, Reason));
  AssertTrue('parallel generations never share a directory',
    FirstDir <> SecondDir);
  AssertTrue('the first directory exists', DirectoryExists(FirstDir));
  AssertTrue('the second directory exists', DirectoryExists(SecondDir));
  Generations := FSupervisor.Generations;
  AssertEquals('both generations are listed', 2, Length(Generations));
  AssertTrue('the listing carries the first fingerprint',
    (Generations[0].Fingerprint = ProfilesBaseKey) or
    (Generations[1].Fingerprint = ProfilesBaseKey));
  AssertTrue('the listing carries the second fingerprint',
    (Generations[0].Fingerprint = ProfilesButtonKey) or
    (Generations[1].Fingerprint = ProfilesButtonKey));
end;

initialization
  RegisterTest(TDesignerProfilesTests);

end.
