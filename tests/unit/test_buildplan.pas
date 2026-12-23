unit test_buildplan;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.build.directfpc, tyfpcode.core.process, tyfpcode.core.project,
  tyfpcode.run.local;

type
  TBuildPlanTests = class(TTestCase)
  private
    FArtifactRoot: string;
    FCompilerPath: string;
    FSourcePath: string;
    FUnitRoot: string;
    function PlanFor(AIntent: TBuildIntent): TBuildPlan;
  protected
    procedure SetUp; override;
  published
    procedure RebuildAddsExactlyTheRebuildArgument;
    procedure OutputSwitchesKeepSpacesWithoutQuotingOrSplitting;
    procedure TrailingPathDelimitersAreExcludedFromOutputSwitches;
    procedure ArtifactPathIsAnExecutableFileInTheArtifactDirectory;
    procedure WorkingDirectoryIsTheSourceDirectory;
    procedure DisplayCommandQuotesWithoutChangingTheArguments;
  end;

  TRunPlanTests = class(TTestCase)
  private
    FArtifactPath: string;
    FSourceDirectory: string;
  protected
    procedure SetUp; override;
  published
    procedure RunPlanLaunchesTheArtifactWithoutArguments;
    procedure RunPlanRunsInTheSourceDirectory;
    procedure RunPlanDisplayCommandQuotesTheSpacedArtifact;
    procedure ParametersAreSplitAsLazarusDoes;
    procedure MacrosAreFilledInAsLazarusDoes;
    procedure AnUnknownMacroIsTold;
    procedure AMissingWorkingFolderIsTold;
  end;

implementation

const
  {$IFDEF WINDOWS}
  ArtifactExtension = '.exe';
  {$ELSE}
  ArtifactExtension = '';
  {$ENDIF}

function PlanRoot: string;
begin
  Result := IncludeTrailingPathDelimiter(ExpandFileName(
    IncludeTrailingPathDelimiter(GetTempDir(False)) + 'ty fpcode plan'));
end;

procedure TBuildPlanTests.SetUp;
var
  Root: string;
begin
  inherited SetUp;
  Root := PlanRoot;
  FCompilerPath := Root + 'fpc tools' + PathDelim + 'fpc.exe';
  FSourcePath := Root + 'my sources' + PathDelim + 'my program.lpr';
  FArtifactRoot := Root + 'artifact out';
  FUnitRoot := Root + 'unit out';
end;

function TBuildPlanTests.PlanFor(AIntent: TBuildIntent): TBuildPlan;
begin
  Result := TDirectFpcBuildPlanner.Plan(FCompilerPath, FSourcePath,
    FArtifactRoot, FUnitRoot, AIntent);
end;

procedure TBuildPlanTests.RebuildAddsExactlyTheRebuildArgument;
var
  BuildPlan, RebuildPlan: TBuildPlan;
  I: Integer;
begin
  BuildPlan := PlanFor(biBuild);
  RebuildPlan := PlanFor(biRebuild);
  AssertEquals('a build emits three arguments', 3,
    Length(BuildPlan.ProcessSpec.Arguments));
  AssertEquals('a rebuild emits four arguments', 4,
    Length(RebuildPlan.ProcessSpec.Arguments));
  AssertEquals('the rebuild flag leads the vector', '-B',
    RebuildPlan.ProcessSpec.Arguments[0]);
  for I := 0 to High(BuildPlan.ProcessSpec.Arguments) do
  begin
    AssertTrue('a build never requests a rebuild',
      BuildPlan.ProcessSpec.Arguments[I] <> '-B');
    AssertEquals('argument ' + IntToStr(I) + ' survives the rebuild flag',
      BuildPlan.ProcessSpec.Arguments[I],
      RebuildPlan.ProcessSpec.Arguments[I + 1]);
  end;
  AssertEquals('both intents share one compiler',
    BuildPlan.ProcessSpec.Executable, RebuildPlan.ProcessSpec.Executable);
end;

procedure TBuildPlanTests.OutputSwitchesKeepSpacesWithoutQuotingOrSplitting;
var
  I: Integer;
  Plan: TBuildPlan;
begin
  Plan := PlanFor(biRebuild);
  AssertEquals('the artifact directory rides one -FE argument',
    '-FE' + FArtifactRoot, Plan.ProcessSpec.Arguments[1]);
  AssertEquals('the unit directory rides one -FU argument',
    '-FU' + FUnitRoot, Plan.ProcessSpec.Arguments[2]);
  AssertEquals('the source path is the final argument', FSourcePath,
    Plan.ProcessSpec.Arguments[3]);
  for I := 0 to High(Plan.ProcessSpec.Arguments) do
    AssertEquals('argument ' + IntToStr(I) + ' is never shell quoted', 0,
      Pos('"', Plan.ProcessSpec.Arguments[I]));
  AssertTrue('the artifact switch carries its spaces',
    Pos(' ', Plan.ProcessSpec.Arguments[1]) > 0);
  AssertEquals('the compiler is never shell quoted', 0,
    Pos('"', Plan.ProcessSpec.Executable));
end;

procedure TBuildPlanTests.TrailingPathDelimitersAreExcludedFromOutputSwitches;
var
  Plan: TBuildPlan;
begin
  Plan := TDirectFpcBuildPlanner.Plan(FCompilerPath, FSourcePath,
    FArtifactRoot + PathDelim, FUnitRoot + PathDelim, biRebuild);
  AssertEquals('a trailing delimiter never reaches -FE',
    '-FE' + FArtifactRoot, Plan.ProcessSpec.Arguments[1]);
  AssertEquals('a trailing delimiter never reaches -FU',
    '-FU' + FUnitRoot, Plan.ProcessSpec.Arguments[2]);
  AssertEquals('the unit output path drops its trailing delimiter',
    FUnitRoot, Plan.UnitOutputPath);
end;

procedure TBuildPlanTests.ArtifactPathIsAnExecutableFileInTheArtifactDirectory;
var
  Plan: TBuildPlan;
begin
  Plan := PlanFor(biRebuild);
  AssertEquals('the artifact is a file path',
    IncludeTrailingPathDelimiter(FArtifactRoot) + 'my program' +
    ArtifactExtension, Plan.ArtifactPath);
  AssertEquals('the unit output path is the -FU directory', FUnitRoot,
    Plan.UnitOutputPath);
end;

procedure TBuildPlanTests.WorkingDirectoryIsTheSourceDirectory;
var
  Plan: TBuildPlan;
begin
  Plan := PlanFor(biRebuild);
  AssertEquals('the compiler runs beside the source',
    ExcludeTrailingPathDelimiter(ExtractFilePath(FSourcePath)),
    Plan.ProcessSpec.WorkingDirectory);
end;

procedure TBuildPlanTests.DisplayCommandQuotesWithoutChangingTheArguments;
var
  Plan: TBuildPlan;
begin
  Plan := PlanFor(biRebuild);
  AssertEquals('presentation quotes every spaced entry',
    '"' + FCompilerPath + '" -B "-FE' + FArtifactRoot + '" "-FU' + FUnitRoot +
    '" "' + FSourcePath + '"', Plan.DisplayCommand);
  AssertEquals('presentation leaves the artifact switch unquoted',
    '-FE' + FArtifactRoot, Plan.ProcessSpec.Arguments[1]);
end;

procedure TRunPlanTests.SetUp;
var
  Root: string;
begin
  inherited SetUp;
  Root := PlanRoot;
  FArtifactPath := Root + 'artifact out' + PathDelim + 'my program' +
    ArtifactExtension;
  FSourceDirectory := Root + 'my sources';
end;

procedure TRunPlanTests.RunPlanLaunchesTheArtifactWithoutArguments;
var
  Plan: TRunPlan;
begin
  Plan := TLocalRunPlanner.Plan(FArtifactPath, FSourceDirectory);
  AssertEquals('the artifact is the executable', FArtifactPath,
    Plan.ProcessSpec.Executable);
  AssertEquals('a local run passes no arguments', 0,
    Length(Plan.ProcessSpec.Arguments));
end;

procedure TRunPlanTests.RunPlanRunsInTheSourceDirectory;
var
  Plan: TRunPlan;
begin
  Plan := TLocalRunPlanner.Plan(FArtifactPath, FSourceDirectory + PathDelim);
  AssertEquals('the program runs beside its source', FSourceDirectory,
    Plan.ProcessSpec.WorkingDirectory);
end;

procedure TRunPlanTests.RunPlanDisplayCommandQuotesTheSpacedArtifact;
var
  Plan: TRunPlan;
begin
  Plan := TLocalRunPlanner.Plan(FArtifactPath, FSourceDirectory);
  AssertEquals('presentation quotes the spaced artifact',
    '"' + FArtifactPath + '"', Plan.DisplayCommand);
end;

procedure TRunPlanTests.ParametersAreSplitAsLazarusDoes;
begin
  AssertEquals('one|two words|it''s|a "b" c||last', string.Join('|',
    SplitParameters('one "two words"  "it''s" ''a "b" c'' "" la''''st')));
end;

procedure TRunPlanTests.MacrosAreFilledInAsLazarusDoes;
var
  Plan: TRunPlan;
  Root: string;
  Wanted: TTyProjectRun;
begin
  Root := IncludeTrailingPathDelimiter(GetTempDir(False));
  Wanted := Default(TTyProjectRun);
  Wanted.Parameters := '$(ProjPath)data $(projfile) $(TargetFile)';
  Plan := TLocalRunPlanner.PlanProject(FArtifactPath, Root + 'demo.lpi',
    Wanted);
  AssertEquals('', Plan.Problem);
  AssertEquals('the folder ends with its delimiter', Root + 'data',
    Plan.ProcessSpec.Arguments[0]);
  AssertEquals(Root + 'demo.lpi', Plan.ProcessSpec.Arguments[1]);
  AssertEquals(FArtifactPath, Plan.ProcessSpec.Arguments[2]);
end;

procedure TRunPlanTests.AnUnknownMacroIsTold;
var
  Plan: TRunPlan;
  Wanted: TTyProjectRun;
begin
  Wanted := Default(TTyProjectRun);
  Wanted.Parameters := '--dir=$(LazarusDir)\\lcl';
  Plan := TLocalRunPlanner.PlanProject(FArtifactPath, GetTempDir(False) +
    'demo.lpi', Wanted);
  AssertEquals('The run parameters of the project use $(LazarusDir), which ' +
    'TyFPCode does not know. It knows $(ProjPath), $(ProjFile) and ' +
    '$(TargetFile).', Plan.Problem);
end;

procedure TRunPlanTests.AMissingWorkingFolderIsTold;
var
  Plan: TRunPlan;
  Wanted: TTyProjectRun;
begin
  Wanted := Default(TTyProjectRun);
  Wanted.WorkingFolder := 'gone';
  Plan := TLocalRunPlanner.PlanProject(FArtifactPath, GetTempDir(False) +
    'demo.lpi', Wanted);
  AssertEquals('The working folder of the project does not exist: ' +
    ExcludeTrailingPathDelimiter(GetTempDir(False)) + PathDelim + 'gone',
    Plan.Problem);
end;

initialization
  RegisterTest(TBuildPlanTests);
  RegisterTest(TRunPlanTests);

end.
