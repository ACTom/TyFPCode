unit tyfpcode.app.testing;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.app.controller, tyfpcode.core.backgroundjob,
  tyfpcode.core.process, tyfpcode.core.project, tyfpcode.test.session,
  tyfpcode.test.sources;

type
  TTyTestProject = class
  private
    FKind: TTyTestRunnerKind;
    FListedFor: string;
    FPath: string;
    FPlaces: TTyTestPlaces;
    FSession: TTyTestSession;
  public
    constructor Create(const APath: string; AKind: TTyTestRunnerKind);
    destructor Destroy; override;
    function TryPlace(const ASuite, AName: string;
      out APlace: TTyTestPlace): Boolean;
    property Kind: TTyTestRunnerKind read FKind;
    property Path: string read FPath;
    property Places: TTyTestPlaces read FPlaces;
    property Session: TTyTestSession read FSession;
  end;

  TTyTestWish = record
    Project: string;
    Tests: TStringArray;
    Debug: Boolean;
  end;

  TTyTestingState = (tisIdle, tisBuilding, tisListing, tisRunning);

  TTyTesting = class
  private
    FController: TAppController;
    FJobs: TTyBackgroundJobs;
    FOnBuildBegun: TNotifyEvent;
    FOnDebugBegun: TNotifyEvent;
    FProjects: array of TTyTestProject;
    FQueue: array of TTyTestWish;
    FReason: string;
    FRevision: Integer;
    FScans: TStringArray;
    FScanned: string;
    FState: TTyTestingState;
    FStopped: Boolean;
    FDebugged: TTyTestWish;
    FWish: TTyTestWish;
    function GetCount: Integer;
    function GetProject(AIndex: Integer): TTyTestProject;
    function KindOf(AProject: TTyProject): TTyTestRunnerKind;
    function ListingKey(const ASpec: TProcessSpec): string;
    function NumbersOf(AProject: TTyTestProject): TTyTestNumbers;
    procedure AskForSources;
    procedure Fail(const AReason: string);
    procedure ListOrRun;
    procedure RescanSources;
    procedure Next;
    procedure RunNow(const ASpec: TProcessSpec);
    procedure TakeSources;
  public
    constructor Create(AController: TAppController);
    destructor Destroy; override;
    procedure Refresh;
    procedure Poll;
    procedure RunAll;
    procedure RunFailed;
    procedure RunTests(const AProject: string; const ATests: TStringArray);
    procedure DebugTest(const AProject, ATest: string);
    procedure DebugAgain;
    procedure Stop;
    function CountOf(AState: TTyTestState): Integer;
    function Done: Integer;
    function Planned: Integer;
    function Find(const APath: string): TTyTestProject;
    function TestAt(const APath: string; ALine: Integer;
      out AProject, ATest: string): Boolean;
    function HasWindowRunner: Boolean;
    property Count: Integer read GetCount;
    property Projects[AIndex: Integer]: TTyTestProject read GetProject;
      default;
    property Reason: string read FReason;
    property Revision: Integer read FRevision;
    property State: TTyTestingState read FState;
    property OnBuildBegun: TNotifyEvent read FOnBuildBegun
      write FOnBuildBegun;
    property OnDebugBegun: TNotifyEvent read FOnDebugBegun
      write FOnDebugBegun;
  end;

function TestName(const ARow: TTyTestRow): string;
function IsTestNamed(const ARow: TTyTestRow; const AName: string): Boolean;

resourcestring
  TestingBuildFailed = 'The project did not build. Its problems say why.';
  TestingBusy = 'Something else is being built or run.';
  TestingGone = 'The program no longer has the tests that were chosen.';

implementation

uses
  StrUtils, tyfpcode.core.document, tyfpcode.build.directfpc,
  tyfpcode.lang.symbolindex;

function TestName(const ARow: TTyTestRow): string;
begin
  Result := ARow.Name;
  if ARow.Suite <> '' then
    Result := ARow.Suite + '.' + ARow.Name;
end;

function IsTestNamed(const ARow: TTyTestRow; const AName: string): Boolean;
begin
  Result := (TestName(ARow) = AName) or
    AnsiEndsStr('.' + AName, TestName(ARow));
end;

constructor TTyTestProject.Create(const APath: string;
  AKind: TTyTestRunnerKind);
begin
  inherited Create;
  FPath := APath;
  FKind := AKind;
  FSession := TTyTestSession.Create(TTyProcessTreeFactory.Create);
end;

destructor TTyTestProject.Destroy;
begin
  FSession.Free;
  inherited Destroy;
end;

function TTyTestProject.TryPlace(const ASuite, AName: string;
  out APlace: TTyTestPlace): Boolean;
begin
  for APlace in FPlaces do
    if SameText(APlace.Name, AName) and (SameText(APlace.Suite, ASuite) or
      SameText('.' + APlace.Suite, Copy(ASuite, Length(ASuite) -
      Length(APlace.Suite), MaxInt))) then
      Exit(True);
  APlace := Default(TTyTestPlace);
  Result := False;
end;

constructor TTyTesting.Create(AController: TAppController);
begin
  inherited Create;
  FController := AController;
  FJobs := TTyBackgroundJobs.Create(True);
end;

destructor TTyTesting.Destroy;
var
  Project_: TTyTestProject;
begin
  FJobs.Free;
  for Project_ in FProjects do
    Project_.Free;
  inherited Destroy;
end;

function TTyTesting.GetCount: Integer;
begin
  Result := Length(FProjects);
end;

function TTyTesting.GetProject(AIndex: Integer): TTyTestProject;
begin
  Result := FProjects[AIndex];
end;

function TTyTesting.Find(const APath: string): TTyTestProject;
begin
  for Result in FProjects do
    if SameFileName(Result.Path, APath) then
      Exit;
  Result := nil;
end;

function TTyTesting.KindOf(AProject: TTyProject): TTyTestRunnerKind;
var
  Document: TTyDocument;
  Text: UnicodeString;
begin
  Result := trkNone;
  if AProject.MainUnitPath = '' then
    Exit;
  Document := FController.DocumentOfPath(AProject.MainUnitPath);
  if Assigned(Document) then
    Text := Document.Text
  else if not ReadSource(AProject.MainUnitPath, Text) then
    Exit;
  Result := TestRunnerOf(Text);
end;

procedure TTyTesting.Refresh;
var
  Index: Integer;
  Kept: array of TTyTestProject;
  Kind: TTyTestRunnerKind;
  Known: TTyTestProject;
begin
  Kept := nil;
  for Index := 0 to FController.Graph.ProjectCount - 1 do
  begin
    Kind := KindOf(FController.Graph.Projects[Index]);
    if Kind = trkNone then
      Continue;
    Known := Find(FController.Graph.Projects[Index].Path);
    if not Assigned(Known) then
      Known := TTyTestProject.Create(
        FController.Graph.Projects[Index].Path, Kind);
    Known.FKind := Kind;
    SetLength(Kept, Length(Kept) + 1);
    Kept[High(Kept)] := Known;
  end;
  for Known in FProjects do
  begin
    Index := High(Kept);
    while (Index >= 0) and (Kept[Index] <> Known) do
      Dec(Index);
    if Index < 0 then
    begin
      if SameFileName(FWish.Project, Known.Path) then
      begin
        FState := tisIdle;
        FQueue := nil;
      end;
      Known.Free;
    end;
  end;
  SetLength(FProjects, Length(Kept));
  for Index := 0 to High(Kept) do
    FProjects[Index] := Kept[Index];
  Inc(FRevision);
  RescanSources;
end;

procedure TTyTesting.RescanSources;
var
  Project_: TTyTestProject;
begin
  FScans := nil;
  for Project_ in FProjects do
    if Project_.Kind = trkConsole then
      FScans := Concat(FScans, [Project_.Path]);
  if FScanned = '' then
    AskForSources;
end;

procedure TTyTesting.AskForSources;
var
  Index: Integer;
  Paths: TStringArray;
  Source: TTyProject;
begin
  while Length(FScans) > 0 do
  begin
    FScanned := FScans[0];
    Delete(FScans, 0, 1);
    Source := FController.FindLoadedProject(FScanned);
    if not Assigned(Source) then
      Continue;
    Paths := nil;
    SetLength(Paths, Source.UnitCount);
    for Index := 0 to High(Paths) do
      Paths[Index] := Source.Units[Index].Path;
    FJobs.Start(TTyTestSourceJob.Create(FScanned, Paths));
    Exit;
  end;
  FScanned := '';
end;

procedure TTyTesting.TakeSources;
var
  Index: Integer;
  Job: TTyJob;
  Known: TTyTestProject;
  Rows: TTyTestRows;
begin
  if not FJobs.TryTake(Job) then
    Exit;
  try
    Known := Find(TTyTestSourceJob(Job).Key);
    if Assigned(Known) then
    begin
      Known.FPlaces := TTyTestSourceJob(Job).Found;
      Rows := nil;
      SetLength(Rows, Length(Known.FPlaces));
      for Index := 0 to High(Rows) do
      begin
        Rows[Index] := Default(TTyTestRow);
        Rows[Index].Suite := Known.FPlaces[Index].Suite;
        Rows[Index].Name := Known.FPlaces[Index].Name;
      end;
      Known.Session.Propose(Rows);
      Inc(FRevision);
    end;
  finally
    Job.Free;
  end;
  AskForSources;
end;

procedure TTyTesting.Fail(const AReason: string);
begin
  if FReason = '' then
    FReason := AReason;
  FState := tisIdle;
  Inc(FRevision);
end;

procedure TTyTesting.RunTests(const AProject: string;
  const ATests: TStringArray);
var
  Wish: TTyTestWish;
begin
  Wish.Project := AProject;
  Wish.Tests := Copy(ATests);
  Wish.Debug := False;
  if (FState = tisIdle) and (Length(FQueue) = 0) then
    FReason := '';
  SetLength(FQueue, Length(FQueue) + 1);
  FQueue[High(FQueue)] := Wish;
  Inc(FRevision);
end;

procedure TTyTesting.DebugTest(const AProject, ATest: string);
begin
  RunTests(AProject, [ATest]);
  FQueue[High(FQueue)].Debug := True;
end;

procedure TTyTesting.DebugAgain;
begin
  if Length(FDebugged.Tests) > 0 then
    DebugTest(FDebugged.Project, FDebugged.Tests[0]);
end;

procedure TTyTesting.RunAll;
var
  Project_: TTyTestProject;
begin
  for Project_ in FProjects do
    if Project_.Kind = trkConsole then
      RunTests(Project_.Path, nil);
end;

procedure TTyTesting.RunFailed;
var
  Names: TStringArray;
  Number: Integer;
  Project_: TTyTestProject;
begin
  for Project_ in FProjects do
  begin
    Names := nil;
    for Number in Project_.Session.NumbersOf([tesFailed, tesError]) do
      Names := Concat(Names, [TestName(Project_.Session.Rows[Number])]);
    if Names <> nil then
      RunTests(Project_.Path, Names);
  end;
end;

procedure TTyTesting.Next;
begin
  if Length(FQueue) = 0 then
    Exit;
  FStopped := False;
  FWish := FQueue[0];
  Delete(FQueue, 0, 1);
  if not Assigned(Find(FWish.Project)) then
    Exit;
  if FController.ProgramIsFresh(FWish.Project) then
    ListOrRun
  else if not FController.IsIdle then
  begin
    FQueue := nil;
    Fail(TestingBusy);
  end
  else if FController.BuildProject(FWish.Project, biBuild) then
  begin
    FState := tisBuilding;
    if Assigned(FOnBuildBegun) then
      FOnBuildBegun(Self);
  end
  else
    Fail(TestingBuildFailed);
  Inc(FRevision);
end;

function TTyTesting.ListingKey(const ASpec: TProcessSpec): string;
begin
  Result := Format('%s|%d', [ASpec.Executable, FileAge(ASpec.Executable)]);
end;

procedure TTyTesting.ListOrRun;
var
  Known: TTyTestProject;
  Reason_: string;
  Spec: TProcessSpec;
begin
  Known := Find(FWish.Project);
  if not FController.TryProgramSpec(FWish.Project, Spec, Reason_) then
  begin
    Fail(Reason_);
    Exit;
  end;
  if Known.Session.IsListed and (Known.FListedFor = ListingKey(Spec)) then
  begin
    RunNow(Spec);
    Exit;
  end;
  if not Known.Session.List(Spec) then
  begin
    Fail(Known.Session.Reason);
    Exit;
  end;
  Known.FListedFor := ListingKey(Spec);
  FState := tisListing;
end;

function TTyTesting.NumbersOf(AProject: TTyTestProject): TTyTestNumbers;
var
  Chosen, Index: Integer;
  Name: string;
  Rows: TTyTestRows;
  Taken: array of Boolean;
  Wanted: TStringList;

  function Meets(const AName: string): Boolean;
  var
    At: Integer;
  begin
    Result := Wanted.Find(AName, At);
    if Result then
      Wanted.Objects[At] := Self;
  end;

begin
  Result := nil;
  Rows := AProject.Session.Rows;
  Taken := nil;
  SetLength(Taken, Length(Rows));
  Wanted := TStringList.Create;
  try
    Wanted.UseLocale := False;
    Wanted.CaseSensitive := True;
    Wanted.Sorted := True;
    Wanted.Duplicates := dupIgnore;
    for Name in FWish.Tests do
      Wanted.Add(Name);
    for Index := 0 to High(Rows) do
    begin
      Taken[Index] := Meets(TestName(Rows[Index]));
      Taken[Index] := Meets(Rows[Index].Suite) or Taken[Index] or
        (FWish.Tests = nil);
    end;
    for Index := Wanted.Count - 1 downto 0 do
      if Assigned(Wanted.Objects[Index]) then
        Wanted.Delete(Index);
    for Index := 0 to High(Rows) do
      for Name in Wanted do
        Taken[Index] := Taken[Index] or IsTestNamed(Rows[Index], Name) or
          AnsiEndsStr('.' + Name, Rows[Index].Suite);
  finally
    Wanted.Free;
  end;
  SetLength(Result, Length(Rows));
  Chosen := 0;
  for Index := 0 to High(Rows) do
    if Taken[Index] then
    begin
      Result[Chosen] := Index;
      Inc(Chosen);
    end;
  SetLength(Result, Chosen);
end;

procedure TTyTesting.RunNow(const ASpec: TProcessSpec);
var
  Known: TTyTestProject;
  Numbers: TTyTestNumbers;
  Spec: TProcessSpec;
begin
  Known := Find(FWish.Project);
  Numbers := NumbersOf(Known);
  if Length(Numbers) = 0 then
    Fail(TestingGone)
  else if FWish.Debug then
  begin
    FState := tisIdle;
    FDebugged := FWish;
    Spec := ASpec;
    Spec.Arguments := ['--format=plain', '--suite=' +
      TestName(Known.Session.Rows[Numbers[0]])];
    if FController.DebugProgram(Spec) and Assigned(FOnDebugBegun) then
      FOnDebugBegun(Self);
  end
  else if Known.Session.Run(ASpec, Numbers) then
    FState := tisRunning
  else
    Fail(Known.Session.Reason);
end;

procedure TTyTesting.Poll;
var
  Known: TTyTestProject;
  Reason_: string;
  Seen: Integer;
  Spec: TProcessSpec;
begin
  TakeSources;
  case FState of
    tisIdle:
      Next;
    tisBuilding:
      if FController.IsIdle then
      begin
        Inc(FRevision);
        if FStopped then
          FState := tisIdle
        else if FController.LastBuildSucceeded then
          ListOrRun
        else
          Fail(TestingBuildFailed);
      end;
    tisListing, tisRunning:
      begin
        Known := Find(FWish.Project);
        Seen := Known.Session.Revision;
        Known.Session.Poll;
        if Known.Session.Revision <> Seen then
          Inc(FRevision);
        if Known.Session.Phase <> tepIdle then
          Exit;
        if (FState = tisListing) and FStopped then
        begin
          Known.FListedFor := '';
          FState := tisIdle;
        end
        else if (FState = tisListing) and (Known.Session.Reason <> '') then
        begin
          Known.FListedFor := '';
          Fail(Known.Session.Reason);
        end
        else if FState = tisListing then
        begin
          FState := tisIdle;
          if FController.TryProgramSpec(FWish.Project, Spec, Reason_) then
            RunNow(Spec)
          else
            Fail(Reason_);
        end
        else
        begin
          if FReason = '' then
            FReason := Known.Session.Reason;
          FState := tisIdle;
          Inc(FRevision);
        end;
      end;
  end;
end;

procedure TTyTesting.Stop;
var
  Known: TTyTestProject;
begin
  FQueue := nil;
  FStopped := True;
  case FState of
    tisBuilding: FController.Stop;
    tisListing, tisRunning:
      begin
        Known := Find(FWish.Project);
        if Assigned(Known) then
          Known.Session.Stop;
      end;
  end;
end;

function TTyTesting.CountOf(AState: TTyTestState): Integer;
var
  Project_: TTyTestProject;
begin
  Result := 0;
  for Project_ in FProjects do
    Inc(Result, Project_.Session.CountOf(AState));
end;

function TTyTesting.Done: Integer;
var
  Known: TTyTestProject;
begin
  Result := 0;
  Known := Find(FWish.Project);
  if Assigned(Known) and (FState = tisRunning) then
    Result := Known.Session.Done;
end;

function TTyTesting.Planned: Integer;
var
  Known: TTyTestProject;
begin
  Result := 0;
  Known := Find(FWish.Project);
  if Assigned(Known) and (FState = tisRunning) and
    not Known.Session.IsChatty then
    Result := Length(Known.Session.Planned);
end;

function TTyTesting.HasWindowRunner: Boolean;
var
  Project_: TTyTestProject;
begin
  for Project_ in FProjects do
    if Project_.Kind = trkWindow then
      Exit(True);
  Result := False;
end;

function TTyTesting.TestAt(const APath: string; ALine: Integer;
  out AProject, ATest: string): Boolean;
var
  Best: Integer;
  Place: TTyTestPlace;
  Project_: TTyTestProject;
begin
  Best := 0;
  AProject := '';
  ATest := '';
  for Project_ in FProjects do
    for Place in Project_.Places do
      if (Place.Line <= ALine) and (Place.LastLine >= ALine) and
        (Place.Line > Best) and
        SameFileName(Place.Path, APath) then
      begin
        Best := Place.Line;
        AProject := Project_.Path;
        ATest := Place.Suite + '.' + Place.Name;
      end;
  Result := Best > 0;
end;

end.
