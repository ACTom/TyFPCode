unit test_projectgroup;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.projectgroup, tyfpcode.lazarus.lpgprovider;

type
  TProjectGroupTests = class(TTestCase)
  published
    procedure GroupReadsTwoTargetsWithTheirBuildModes;
    procedure GroupReadsTheNumberedTargetsOfOldFiles;
    procedure GroupResolvesTargetPathsAgainstTheGroupRoot;
    procedure GroupMarksAMissingTargetAsUnresolved;
    procedure GroupKeepsTheOriginalBytesForUnrepresentedContent;
    procedure GroupOfMalformedXmlReportsAndYieldsNoGroup;
  end;

implementation

procedure TProjectGroupTests.GroupReadsTwoTargetsWithTheirBuildModes;
var
  ErrorReason: string;
  Group: TTyProjectGroup;
begin
  AssertTrue('group_two.lpg must open',
    TTyLpgProvider.TryOpen(LpgFixturePath('group_two.lpg'), Group,
      ErrorReason));
  try
    AssertEquals('group_two.lpg declares two targets', 2, Group.TargetCount);
    AssertEquals('The first target carries two modes', 2,
      Length(Group.Targets[0].BuildModes));
    AssertEquals('The first mode of the first target is Default', 'Default',
      Group.Targets[0].BuildModes[0]);
    AssertEquals('The second mode of the first target is Release', 'Release',
      Group.Targets[0].BuildModes[1]);
    AssertEquals('The second target carries one mode', 1,
      Length(Group.Targets[1].BuildModes));
    AssertEquals('The mode of the second target is Debug', 'Debug',
      Group.Targets[1].BuildModes[0]);
  finally
    Group.Free;
  end;
end;

procedure TProjectGroupTests.GroupReadsTheNumberedTargetsOfOldFiles;
var
  ErrorReason, Folder: string;
  Group: TTyProjectGroup;
begin
  Folder := IncludeTrailingPathDelimiter(CreateTestDirectory('oldgroup'));
  try
    WriteTestFile(Folder + 'old.lpg', '<?xml version="1.0"?>'#10 +
      '<CONFIG>'#10'  <ProjectGroup FileVersion="1">'#10 +
      '    <Targets Count="2">'#10 +
      '      <Target0 FileName="alpha.lpi"/>'#10 +
      '      <Target1 FileName="beta.lpi"/>'#10'    </Targets>'#10 +
      '  </ProjectGroup>'#10'</CONFIG>'#10);
    AssertTrue(TTyLpgProvider.TryOpen(Folder + 'old.lpg', Group,
      ErrorReason));
    try
      AssertEquals('both are read', 2, Group.TargetCount);
      AssertEquals('beta.lpi', ExtractFileName(Group.Targets[1].Path));
    finally
      Group.Free;
    end;
  finally
    DeleteFile(Folder + 'old.lpg');
    RemoveDir(Folder);
  end;
end;

procedure TProjectGroupTests.GroupResolvesTargetPathsAgainstTheGroupRoot;
var
  ErrorReason: string;
  Group: TTyProjectGroup;
begin
  AssertTrue('group_two.lpg must open',
    TTyLpgProvider.TryOpen(LpgFixturePath('group_two.lpg'), Group,
      ErrorReason));
  try
    AssertEquals('The first target is the alpha project', 'alpha.lpi',
      ExtractFileName(Group.Targets[0].Path));
    AssertEquals('The second target is the beta project', 'beta.lpi',
      ExtractFileName(Group.Targets[1].Path));
    AssertTrue('Both declared targets exist beside the fixture',
      Group.Targets[0].FileExists and Group.Targets[1].FileExists);
  finally
    Group.Free;
  end;
end;

procedure TProjectGroupTests.GroupMarksAMissingTargetAsUnresolved;
var
  ErrorReason: string;
  Group: TTyProjectGroup;
begin
  AssertTrue('group_missing.lpg must open',
    TTyLpgProvider.TryOpen(LpgFixturePath('group_missing.lpg'), Group,
      ErrorReason));
  try
    AssertEquals('group_missing.lpg declares two targets', 2,
      Group.TargetCount);
    AssertTrue('The present target exists', Group.Targets[0].FileExists);
    AssertFalse('The gone target is unresolved',
      Group.Targets[1].FileExists);
    AssertEquals('The unresolved target keeps its declared name', 'gone.lpi',
      ExtractFileName(Group.Targets[1].Path));
  finally
    Group.Free;
  end;
end;

procedure TProjectGroupTests.GroupKeepsTheOriginalBytesForUnrepresentedContent;
var
  ErrorReason: string;
  Group: TTyProjectGroup;
begin
  AssertTrue('group_two.lpg must open',
    TTyLpgProvider.TryOpen(LpgFixturePath('group_two.lpg'), Group,
      ErrorReason));
  try
    AssertEquals('The original bytes must be kept verbatim',
      ReadTestFile(LpgFixturePath('group_two.lpg')), Group.OriginalBytes);
  finally
    Group.Free;
  end;
end;

procedure TProjectGroupTests.GroupOfMalformedXmlReportsAndYieldsNoGroup;
var
  ErrorReason: string;
  FailedPath: string;
  Group: TTyProjectGroup;
  Path: string;
  Root: string;
begin
  Root := CreateTestDirectory('tyfpcode-lpg-malformed-');
  try
    Path := IncludeTrailingPathDelimiter(Root) + 'broken.lpg';
    WriteTestFile(Path, '<?xml version="1.0"?>' + #13#10 + '<CONFIG>' + #13#10);
    Group := nil;
    AssertFalse('A malformed group must not open',
      TTyLpgProvider.TryOpen(Path, Group, ErrorReason));
    AssertNull('A malformed group yields no group', Group);
    AssertTrue('The reason must name the file',
      Pos('broken.lpg', ErrorReason) > 0);
  finally
    AssertTrue('The fixture tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

initialization
  RegisterTest(TProjectGroupTests);

end.
