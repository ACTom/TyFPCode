unit test_workspacegraph;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.project, tyfpcode.core.projectgroup,
  tyfpcode.core.package, tyfpcode.core.workspacegraph,
  tyfpcode.lazarus.lpgprovider, tyfpcode.lazarus.lpkprovider;

type
  TWorkspaceGraphTests = class(TTestCase)
  published
    procedure LinkingAGroupProjectAndPackageLeavesNothingUnresolved;
    procedure AMissingRequiredPackageIsUnresolvedButTheRestStaysUsable;
    procedure FindPackageReturnsNilForAnUnknownName;
  end;

implementation

function HandPackage(const AName: string): TTyPackage;
begin
  Result := TTyPackage.Create('D:' + PathDelim + 'fake' + PathDelim +
    LowerCase(AName) + '.lpk', 'D:' + PathDelim + 'fake', '');
  Result.SetName(AName);
end;

procedure TWorkspaceGraphTests.LinkingAGroupProjectAndPackageLeavesNothingUnresolved;
var
  ErrorReason: string;
  Graph: TTyWorkspaceGraph;
  Group: TTyProjectGroup;
  Package: TTyPackage;
  Project: TTyProject;
begin
  AssertTrue('group_two.lpg must open',
    TTyLpgProvider.TryOpen(LpgFixturePath('group_two.lpg'), Group,
      ErrorReason));
  AssertTrue('minimal.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), Package,
      ErrorReason));
  Project := TTyProject.Create('D:' + PathDelim + 'fake' + PathDelim +
    'demo.lpi', 'D:' + PathDelim + 'fake', '');
  Project.AddPackage('testpkg');
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddGroup(Group);
    Graph.AddProject(Project);
    Graph.AddPackage(Package);
    Graph.AddPackage(HandPackage('LazUtils'));
    Graph.AddPackage(HandPackage('FCL'));
    AssertEquals('The graph holds the group', 1, Graph.GroupCount);
    AssertEquals('The graph holds the project', 1, Graph.ProjectCount);
    AssertEquals('The graph holds three packages', 3, Graph.PackageCount);
    AssertTrue('Package lookup ignores case',
      Assigned(Graph.FindPackage('TESTPKG')));
    AssertEquals('Every required package is provided', 0,
      Graph.UnresolvedPackageCount);
  finally
    Graph.Free;
  end;
end;

procedure TWorkspaceGraphTests.AMissingRequiredPackageIsUnresolvedButTheRestStaysUsable;
var
  ErrorReason: string;
  Graph: TTyWorkspaceGraph;
  Group: TTyProjectGroup;
  Project: TTyProject;
begin
  AssertTrue('group_two.lpg must open',
    TTyLpgProvider.TryOpen(LpgFixturePath('group_two.lpg'), Group,
      ErrorReason));
  Project := TTyProject.Create('D:' + PathDelim + 'fake' + PathDelim +
    'demo.lpi', 'D:' + PathDelim + 'fake', '');
  Project.AddPackage('TestPkg');
  Project.AddPackage('GonePkg');
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddGroup(Group);
    Graph.AddProject(Project);
    Graph.AddPackage(HandPackage('TestPkg'));
    AssertEquals('Only the missing package is unresolved', 1,
      Graph.UnresolvedPackageCount);
    AssertEquals('The unresolved entry names the package', 'GonePkg',
      Graph.UnresolvedPackages[0].Name);
    AssertTrue('The unresolved entry names its requester',
      Pos('demo.lpi', Graph.UnresolvedPackages[0].RequestedBy) > 0);
    AssertTrue('The provided package stays usable',
      Assigned(Graph.FindPackage('TestPkg')));
    AssertEquals('The group stays listed', 1, Graph.GroupCount);
    AssertEquals('The project stays listed', 1, Graph.ProjectCount);
  finally
    Graph.Free;
  end;
end;

procedure TWorkspaceGraphTests.FindPackageReturnsNilForAnUnknownName;
var
  Graph: TTyWorkspaceGraph;
begin
  Graph := TTyWorkspaceGraph.Create;
  try
    AssertNull('An unknown package is not found',
      Graph.FindPackage('NoSuchPkg'));
    AssertEquals('An empty graph has nothing unresolved', 0,
      Graph.UnresolvedPackageCount);
  finally
    Graph.Free;
  end;
end;

initialization
  RegisterTest(TWorkspaceGraphTests);

end.
