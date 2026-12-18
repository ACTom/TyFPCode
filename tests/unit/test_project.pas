unit test_project;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.project, tyfpcode.lazarus.lpiprovider;

type
  TProjectTests = class(TTestCase)
  published
    procedure ProjectionReadsTitleRootAndUnits;
    procedure ProjectionReadsBuildModesAndNamesTheDefault;
    procedure ProjectionReadsRequiredPackages;
    procedure ProjectionResolvesUnitPathsAgainstTheProjectRoot;
    procedure ProjectionMarksAUnitWhoseFileIsMissing;
    procedure ProjectionIgnoresTargetFilenameElements;
    procedure ProjectionKeepsTheOriginalBytesForUnrepresentedContent;
    procedure ProjectionOfMalformedXmlReportsAndYieldsNoProject;
    procedure ProjectionReadsIncludePaths;
    procedure ProjectionReadsUnitPathsAndDefines;
    procedure ProjectionReadsTheDefaultTargetPath;
    procedure ProjectionReadsPerModeTargetPaths;
    procedure ProjectionReadsAUnitListThatDeclaresNoCount;
    procedure ProjectionReadsModesAndPackagesThatDeclareNoCount;
    procedure ProjectionReadsIndexedItemsWhenTheContainerDeclaresNoCount;
    procedure ProjectionReadsTheDefaultFilenameOfARequiredPackage;
  end;

implementation

function CorpusRoot: string;
begin
  Result := ExcludeTrailingPathDelimiter(
    ExtractFilePath(LpiFixturePath('build_modes.lpi')));
end;

procedure TProjectTests.ProjectionReadsTitleRootAndUnits;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('The title comes from General/Title', 'build modes',
      Project.Title);
    AssertEquals('The root is the directory holding the .lpi', CorpusRoot,
      Project.Root);
    AssertEquals('build_modes.lpi declares two units', 2, Project.UnitCount);
    AssertEquals('The first unit is the program', 'build_modes.lpr',
      ExtractFileName(Project.Units[0].Path));
    AssertEquals('The second unit carries its declared unit name', 'helper',
      Project.Units[1].UnitName);
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsBuildModesAndNamesTheDefault;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('build_modes.lpi declares three modes', 3,
      Project.BuildModeCount);
    AssertEquals('Item1 is Debug', 'Debug', Project.BuildModes[0].Name);
    AssertEquals('Item3 is Profiling', 'Profiling',
      Project.BuildModes[2].Name);
    AssertEquals('Debug carries Default="True"', 'Debug',
      Project.DefaultBuildModeName);
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsTheDefaultFilenameOfARequiredPackage;
var
  ErrorReason, FailedPath, Path, Root: string;
  Project: TTyProject;
begin
  Root := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-lpi-default-'));
  try
    ForceDirectories(Root + 'app');
    Path := Root + 'app' + PathDelim + 'app.lpi';
    WriteTestFile(Path, '<?xml version="1.0" encoding="UTF-8"?>'#10 +
      '<CONFIG><ProjectOptions><Version Value="12"/>' +
      '<RequiredPackages Count="2">' +
      '<Item1><PackageName Value="own_core"/>' +
      '<DefaultFilename Value="../packages/own_core.lpk"/></Item1>' +
      '<Item2><PackageName Value="LCL"/></Item2>' +
      '</RequiredPackages></ProjectOptions></CONFIG>'#10);
    AssertTrue('the project opens',
      TTyLpiProvider.TryOpen(Path, Project, ErrorReason));
    try
      AssertEquals('both packages are named', 2, Project.PackageCount);
      AssertEquals('the first names where its package is, against the root',
        Root + 'packages' + PathDelim + 'own_core.lpk',
        Project.PackageDefaultPaths[0]);
      AssertEquals('the second names nowhere', '',
        Project.PackageDefaultPaths[1]);
    finally
      Project.Free;
    end;
  finally
    RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  end;
end;

procedure TProjectTests.ProjectionReadsRequiredPackages;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('hand_written.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('hand_written.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('hand_written.lpi declares two packages', 2,
      Project.PackageCount);
    AssertEquals('Item1 is atsynedit_package', 'atsynedit_package',
      Project.Packages[0]);
    AssertEquals('Item2 is tycontrols', 'tycontrols', Project.Packages[1]);
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionResolvesUnitPathsAgainstTheProjectRoot;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('A projected unit path must resolve against the root',
      IncludeTrailingPathDelimiter(CorpusRoot) + 'build_modes.lpr',
      Project.Units[0].Path);
    AssertEquals('A declared unit that exists is found', 0,
      Project.IndexOfUnitPath(
        IncludeTrailingPathDelimiter(CorpusRoot) + 'build_modes.lpr'));
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionMarksAUnitWhoseFileIsMissing;
var
  ErrorReason: string;
  FailedPath: string;
  Path: string;
  Project: TTyProject;
  Root: string;
begin
  Root := CreateTestDirectory('tyfpcode-project-missing-');
  try
    Path := IncludeTrailingPathDelimiter(Root) + 'gap.lpi';
    WriteTestFile(Path,
      '<?xml version="1.0" encoding="UTF-8"?>' + #13#10 +
      '<CONFIG>' + #13#10 +
      '  <ProjectOptions>' + #13#10 +
      '    <Units Count="1">' + #13#10 +
      '      <Unit0><Filename Value="absent.pas"/></Unit0>' + #13#10 +
      '    </Units>' + #13#10 +
      '  </ProjectOptions>' + #13#10 +
      '</CONFIG>' + #13#10);
    AssertTrue('A project naming a missing unit must still open',
      TTyLpiProvider.TryOpen(Path, Project, ErrorReason));
    try
      AssertEquals('The missing unit is still listed', 1, Project.UnitCount);
      AssertFalse('The missing unit is marked absent',
        Project.Units[0].FileExists);
    finally
      Project.Free;
    end;
  finally
    AssertTrue('The fixture tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TProjectTests.ProjectionIgnoresTargetFilenameElements;
var
  ErrorReason: string;
  Index: Integer;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('Only declared units are projected, not Target filenames', 2,
      Project.UnitCount);
    for Index := 0 to Project.UnitCount - 1 do
      AssertEquals('No projected unit may be a build-mode output path', 0,
        Pos('bin', Project.Units[Index].Path));
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionKeepsTheOriginalBytesForUnrepresentedContent;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('unknown_content.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('unknown_content.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('The projection keeps every original byte',
      ReadTestFile(LpiFixturePath('unknown_content.lpi')),
      Project.OriginalBytes);
    AssertTrue('An unrepresented element survives in the original bytes',
      Pos('SharedMatrixOptions', Project.OriginalBytes) > 0);
    AssertTrue('An unrepresented custom option survives too',
      Pos('-dSOMETHING_TYFPCODE_DOES_NOT_MODEL', Project.OriginalBytes) > 0);
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionOfMalformedXmlReportsAndYieldsNoProject;
var
  ErrorReason: string;
  FailedPath: string;
  Path: string;
  Project: TTyProject;
  Root: string;
begin
  Root := CreateTestDirectory('tyfpcode-project-malformed-');
  try
    Path := IncludeTrailingPathDelimiter(Root) + 'broken.lpi';
    WriteTestFile(Path, '<CONFIG><ProjectOptions>' + #13#10);
    Project := nil;
    AssertFalse('A malformed project must not open',
      TTyLpiProvider.TryOpen(Path, Project, ErrorReason));
    AssertTrue('No project is handed back', Project = nil);
    AssertTrue('The reason names the file',
      Pos('broken.lpi', ErrorReason) > 0);
  finally
    AssertTrue('The fixture tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TProjectTests.ProjectionReadsIncludePaths;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('two include paths are declared', 2,
      Project.IncludePathCount);
    AssertEquals('an include path resolves against the root',
      IncludeTrailingPathDelimiter(CorpusRoot) + 'include',
      Project.IncludePaths[0]);
    AssertEquals('a nested include path resolves too',
      ExpandFileName(IncludeTrailingPathDelimiter(CorpusRoot) +
        SetDirSeparators('shared/inc')), Project.IncludePaths[1]);
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsUnitPathsAndDefines;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('two unit paths are declared', 2, Project.UnitPathCount);
    AssertEquals('a unit path resolves against the root',
      IncludeTrailingPathDelimiter(CorpusRoot) + 'units',
      Project.UnitPaths[0]);
    AssertEquals('three -d defines are declared', 3, Project.DefineCount);
    AssertEquals('the first define drops its -d', 'DEMO_DEFINE',
      Project.Defines[0]);
    AssertEquals('the second is carried too', 'SECOND_DEFINE',
      Project.Defines[1]);
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsTheDefaultTargetPath;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('The root CompilerOptions target is the project default',
      ExpandFileName(IncludeTrailingPathDelimiter(CorpusRoot) +
        SetDirSeparators('bin/debug/build_modes')),
      Project.TargetPathForMode('Debug'));
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsPerModeTargetPaths;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('Release carries its own target',
      ExpandFileName(IncludeTrailingPathDelimiter(CorpusRoot) +
        SetDirSeparators('bin/release/build_modes')),
      Project.TargetPathForMode('Release'));
    AssertEquals('An unknown mode falls back to the project target',
      Project.TargetPathForMode('Debug'),
      Project.TargetPathForMode('NoSuchMode'));
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsAUnitListThatDeclaresNoCount;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('modern_lists.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('modern_lists.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('A Units element with no Count still declares its units', 2,
      Project.UnitCount);
    AssertEquals('The first unit is the program', 'build_modes.lpr',
      ExtractFileName(Project.Units[0].Path));
    AssertEquals('The second unit carries its declared unit name', 'helper',
      Project.Units[1].UnitName);
    AssertEquals('And the main unit is found', 'build_modes.lpr',
      ExtractFileName(Project.MainUnitPath));
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsModesAndPackagesThatDeclareNoCount;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('modern_lists.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('modern_lists.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('Both build modes are read', 2, Project.BuildModeCount);
    AssertEquals('The first is the default', 'Default',
      Project.DefaultBuildModeName);
    AssertEquals('Both required packages are read', 2, Project.PackageCount);
    AssertEquals('The first package keeps its name', 'LCL',
      Project.Packages[0]);
  finally
    Project.Free;
  end;
end;

procedure TProjectTests.ProjectionReadsIndexedItemsWhenTheContainerDeclaresNoCount;
var
  ErrorReason: string;
  Project: TTyProject;
begin
  AssertTrue('count_on_parent.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('count_on_parent.lpi'), Project,
      ErrorReason));
  try
    AssertEquals('A numbered item survives a container with no Count', 1,
      Project.BuildModeCount);
    AssertEquals('And it is the default', 'default',
      Project.DefaultBuildModeName);
    AssertEquals('A counted list beside it still reads', 1,
      Project.PackageCount);
  finally
    Project.Free;
  end;
end;

initialization
  RegisterTest(TProjectTests);

end.
