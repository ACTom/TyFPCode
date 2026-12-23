unit test_project_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.project,
  tyfpcode.core.package, tyfpcode.core.workspacegraph,
  tyfpcode.core.packagehealth, tyfpcode.core.treesurface,
  tyfpcode.lazarus.lpkprovider, tyfpcode.ui.projectview, test_tree_support,
  test_support;

type
  TProjectViewTests = class(TTestCase)
  private
    FGraph: TTyWorkspaceGraph;
    FSurface: TRecordingTreeSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyProjectView;
    function AddProject(const AName: string): TTyProject;
    function Facts(const AGroupPath: string;
      const APaths: array of string): TTyProjectGroupFacts;
    function ChildNamed(AParent: TTyTreeNodeId;
      const APrefix: string): TTyTreeNodeId;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheGroupHoldsItsTargetsInOrder;
    procedure AProjectHasModesFilesAndPackages;
    procedure ActiveAndStartupAreMarked;
    procedure TheActiveModeAndPlatformAreMarked;
    procedure WhatWasOpenedStaysOpen;
    procedure ABrokenTargetShowsItsReason;
    procedure ALoneProjectIsAGroupOfOne;
    procedure AMissingFileIsMarked;
    procedure FileNodesLeadToTheirPaths;
    procedure ARequiredPackageLeadsToItsPackage;
    procedure NothingOpenSaysSo;
    procedure RenderBracketsOneUpdate;
    procedure APackageListsItsFilesAndRequires;
    procedure UnresolvedPackagesCarryRepairText;
    procedure GenerationsListFingerprintWithLogPath;
  end;

implementation

procedure TProjectViewTests.SetUp;
begin
  FGraph := TTyWorkspaceGraph.Create;
  FSurface := TRecordingTreeSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyProjectView.Create(FSurfaceRef);
end;

procedure TProjectViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  FGraph.Free;
  FGraph := nil;
end;

function TProjectViewTests.AddProject(const AName: string): TTyProject;
begin
  Result := TTyProject.Create('D:\work\' + AName + '\' + AName + '.lpi',
    'D:\work\' + AName, '');
  Result.SetTitle(AName + ' title');
  Result.AddUnit('D:\work\' + AName + '\' + AName + '.lpr', '', True);
  Result.AddUnit('D:\work\' + AName + '\helper.pas', 'helper', True);
  Result.AddBuildMode('Debug', True, '');
  Result.AddBuildMode('Release', False, '');
  Result.AddPackage('LCL');
  FGraph.AddProject(Result);
end;

function TProjectViewTests.Facts(const AGroupPath: string;
  const APaths: array of string): TTyProjectGroupFacts;
var
  Index: Integer;
begin
  Result := Default(TTyProjectGroupFacts);
  Result.GroupPath := AGroupPath;
  SetLength(Result.Targets, Length(APaths));
  for Index := 0 to High(APaths) do
  begin
    Result.Targets[Index].Path := APaths[Index];
    Result.Targets[Index].Problem := '';
  end;
end;

function TProjectViewTests.ChildNamed(AParent: TTyTreeNodeId;
  const APrefix: string): TTyTreeNodeId;
var
  Children: TTyTreeNodeIds;
  Index: Integer;
begin
  Children := FSurface.ChildrenOf(AParent);
  for Index := 0 to High(Children) do
    if Pos(APrefix, FSurface.TextOf(Children[Index])) = 1 then
      Exit(Children[Index]);
  Result := TyNoTreeNode;
  Fail('a child of node ' + IntToStr(AParent) + ' starts with ' + APrefix);
end;

procedure TProjectViewTests.TheGroupHoldsItsTargetsInOrder;
var
  Roots, Targets: TTyTreeNodeIds;
begin
  AddProject('app');
  AddProject('tool');
  FView.Render(Facts('D:\work\work.lpg', ['D:\work\tool\tool.lpi',
    'D:\work\app\app.lpi']), FGraph);
  Roots := FSurface.ChildrenOf(TyNoTreeNode);
  AssertTrue('the group comes first', FView.NodeKind(Roots[0]) = pnkGroup);
  AssertTrue('and only once', (Length(Roots) = 1) or
    (FView.NodeKind(Roots[1]) <> pnkGroup));
  AssertEquals('named by its file', 'work.lpg', FSurface.TextOf(Roots[0]));
  AssertTrue('a group node', FView.NodeKind(Roots[0]) = pnkGroup);
  AssertTrue('the group is expanded', FSurface.ExpandedOf(Roots[0]));
  Targets := FSurface.ChildrenOf(Roots[0]);
  AssertEquals('two targets', 2, Length(Targets));
  AssertTrue('in group order', Pos('tool.lpi', FSurface.TextOf(Targets[0])) = 1);
  AssertTrue('then the app', Pos('app.lpi', FSurface.TextOf(Targets[1])) = 1);
  AssertTrue('a project node', FView.NodeKind(Targets[0]) = pnkProject);
end;

procedure TProjectViewTests.AProjectHasModesFilesAndPackages;
var
  Project, Modes, Files, Packages: TTyTreeNodeId;
begin
  AddProject('app');
  FView.Render(Facts('', ['D:\work\app\app.lpi']), FGraph);
  Project := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0])[0];
  Modes := ChildNamed(Project, ProjectSectionBuildModes);
  Files := ChildNamed(Project, ProjectSectionUnits);
  Packages := ChildNamed(Project, ProjectSectionPackages);
  AssertEquals('build modes come first', Modes,
    FSurface.ChildrenOf(Project)[0]);
  AssertEquals('both modes are listed', 2, Length(FSurface.ChildrenOf(Modes)));
  AssertEquals('the default mode is marked', 'Debug' + ProjectDefaultSuffix,
    FSurface.TextOf(FSurface.ChildrenOf(Modes)[0]));
  AssertTrue('a mode node', FView.NodeKind(FSurface.ChildrenOf(Modes)[0]) =
    pnkBuildMode);
  AssertEquals('both files are listed', 2, Length(FSurface.ChildrenOf(Files)));
  AssertEquals('by file name', 'app.lpr',
    FSurface.TextOf(FSurface.ChildrenOf(Files)[0]));
  AssertEquals('the package is listed', 'LCL',
    FSurface.TextOf(FSurface.ChildrenOf(Packages)[0]));
  AssertTrue('a required package node',
    FView.NodeKind(FSurface.ChildrenOf(Packages)[0]) = pnkRequiredPackage);
  AssertTrue('a section node', FView.NodeKind(Files) = pnkSection);
end;

procedure TProjectViewTests.ActiveAndStartupAreMarked;
var
  Targets: TTyTreeNodeIds;
  Shown: TTyProjectGroupFacts;
begin
  AddProject('app');
  AddProject('tool');
  Shown := Facts('D:\work\work.lpg', ['D:\work\app\app.lpi',
    'D:\work\tool\tool.lpi']);
  Shown.ActivePath := 'D:\work\tool\tool.lpi';
  Shown.StartupPath := 'D:\work\app\app.lpi';
  FView.Render(Shown, FGraph);
  Targets := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0]);
  AssertEquals('the active project keeps its bare name', 'tool.lpi',
    FSurface.TextOf(Targets[1]));
  AssertTrue('the active project is emphasised',
    FSurface.EmphasisedOf(Targets[1]));
  AssertFalse('the startup project is not emphasised',
    FSurface.EmphasisedOf(Targets[0]));
  AssertEquals('the startup project does not', 'app.lpi',
    FSurface.TextOf(Targets[0]));
  AssertEquals('the startup project carries the run marker', 'play',
    FSurface.IconOf(Targets[0]));
  AssertTrue('the active one does not',
    FSurface.IconOf(Targets[1]) <> 'play');
end;

procedure TProjectViewTests.TheActiveModeAndPlatformAreMarked;
var
  Modes, Platforms, Project: TTyTreeNodeId;
  Nodes: TTyTreeNodeIds;
  Path: string;
  Shown: TTyProjectGroupFacts;
begin
  AddProject('app');
  AddProject('tool');
  Shown := Facts('D:\work\work.lpg', ['D:\work\app\app.lpi',
    'D:\work\tool\tool.lpi']);
  Shown.ActivePath := 'D:\work\app\app.lpi';
  Shown.ActiveMode := 'Release';
  SetLength(Shown.Platforms, 2);
  Shown.Platforms[0].Cpu := 'x86_64';
  Shown.Platforms[0].Os := 'win64';
  Shown.Platforms[1].Cpu := 'aarch64';
  Shown.Platforms[1].Os := 'linux';
  Shown.ActivePlatform := 'aarch64-linux';
  FView.Render(Shown, FGraph);
  Nodes := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0]);
  Project := Nodes[0];
  Modes := ChildNamed(Project, ProjectSectionBuildModes);
  AssertEquals('the closed section says the mode', 'Build Modes (Release)',
    FSurface.TextOf(Modes));
  AssertFalse(FSurface.EmphasisedOf(FSurface.ChildrenOf(Modes)[0]));
  AssertTrue('the active mode is emphasised',
    FSurface.EmphasisedOf(FSurface.ChildrenOf(Modes)[1]));
  AssertTrue(FView.TryPathForNode(FSurface.ChildrenOf(Modes)[1], Path));
  AssertEquals('a mode knows its name', 'Release', Path);
  AssertEquals('and its project', 'D:\work\app\app.lpi',
    FView.OwnerOf(FSurface.ChildrenOf(Modes)[1]));
  Platforms := ChildNamed(Project, ProjectSectionPlatforms);
  AssertEquals('Target Platforms (Linux ARM64)', FSurface.TextOf(Platforms));
  Nodes := FSurface.ChildrenOf(Platforms);
  AssertEquals('the platforms and a way to more', 3, Length(Nodes));
  AssertEquals('Windows 64-bit', FSurface.TextOf(Nodes[0]));
  AssertTrue(FView.NodeKind(Nodes[1]) = pnkPlatform);
  AssertTrue('the active platform is emphasised',
    FSurface.EmphasisedOf(Nodes[1]));
  AssertTrue(FView.TryPathForNode(Nodes[1], Path));
  AssertEquals('aarch64-linux', Path);
  AssertTrue(FView.NodeKind(Nodes[2]) = pnkAddCompiler);
  Nodes := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0]);
  AssertEquals('another project says its own mode', 'Build Modes (Debug)',
    FSurface.TextOf(ChildNamed(Nodes[1], ProjectSectionBuildModes)));
end;

procedure TProjectViewTests.WhatWasOpenedStaysOpen;
var
  Project: TTyTreeNodeId;
  Shown: TTyProjectGroupFacts;
begin
  AddProject('app');
  Shown := Facts('', ['D:\work\app\app.lpi']);
  Shown.ActivePath := 'D:\work\app\app.lpi';
  FView.Render(Shown, FGraph);
  Project := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0])[0];
  AssertFalse('sections start closed', FSurface.ExpandedOf(ChildNamed(
    Project, ProjectSectionBuildModes)));
  FView.NoteExpanded(ChildNamed(Project, ProjectSectionBuildModes), True);
  Shown.ActiveMode := 'Release';
  FView.Render(Shown, FGraph);
  Project := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0])[0];
  AssertTrue('an opened one stays open whatever it says now',
    FSurface.ExpandedOf(ChildNamed(Project, ProjectSectionBuildModes)));
  FView.NoteExpanded(Project, False);
  FView.Render(Shown, FGraph);
  Project := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0])[0];
  AssertFalse('a closed project stays closed', FSurface.ExpandedOf(Project));
end;

procedure TProjectViewTests.ABrokenTargetShowsItsReason;
var
  Shown: TTyProjectGroupFacts;
  Targets, Children: TTyTreeNodeIds;
begin
  AddProject('app');
  Shown := Facts('D:\work\work.lpg', ['D:\work\gone.lpi',
    'D:\work\app\app.lpi']);
  Shown.Targets[0].Problem := 'The group lists a file that does not exist';
  FView.Render(Shown, FGraph);
  Targets := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0]);
  AssertEquals('the broken target is still shown', 2, Length(Targets));
  AssertEquals('with a warning', 'triangle-alert', FSurface.IconOf(Targets[0]));
  AssertTrue('as a problem', FView.NodeKind(Targets[0]) = pnkProblem);
  Children := FSurface.ChildrenOf(Targets[0]);
  AssertEquals('its reason is its only child', 1, Length(Children));
  AssertEquals('the reason', 'The group lists a file that does not exist',
    FSurface.TextOf(Children[0]));
  AssertTrue('the rest of the group still shows',
    FView.NodeKind(Targets[1]) = pnkProject);
end;

procedure TProjectViewTests.ALoneProjectIsAGroupOfOne;
var
  Roots: TTyTreeNodeIds;
begin
  AddProject('app');
  FView.Render(Facts('', ['D:\work\app\app.lpi']), FGraph);
  Roots := FSurface.ChildrenOf(TyNoTreeNode);
  AssertTrue('the group comes first', FView.NodeKind(Roots[0]) = pnkGroup);
  AssertEquals('a group of one', ProjectGroupOfOne, FSurface.TextOf(Roots[0]));
  AssertEquals('holding the project', 1,
    Length(FSurface.ChildrenOf(Roots[0])));
end;

procedure TProjectViewTests.AMissingFileIsMarked;
var
  Project: TTyProject;
  Files: TTyTreeNodeId;
begin
  Project := AddProject('gap');
  Project.AddUnit('D:\work\gap\absent.pas', '', False);
  FView.Render(Facts('', ['D:\work\gap\gap.lpi']), FGraph);
  Files := ChildNamed(FSurface.ChildrenOf(FSurface.ChildrenOf(
    TyNoTreeNode)[0])[0], ProjectSectionUnits);
  AssertTrue('a missing file is marked, not hidden',
    FSurface.FindText('absent.pas' + ProjectMissingSuffix) <> TyNoTreeNode);
  AssertEquals('under Files', Files, FSurface.ParentOf(
    FSurface.FindText('absent.pas' + ProjectMissingSuffix)));
end;

procedure TProjectViewTests.FileNodesLeadToTheirPaths;
var
  Path: string;
begin
  AddProject('app');
  FView.Render(Facts('', ['D:\work\app\app.lpi']), FGraph);
  AssertTrue('a file leads to its path',
    FView.TryPathForNode(FSurface.FindText('helper.pas'), Path));
  AssertEquals('the path', 'D:\work\app\helper.pas', Path);
  AssertTrue('a file node', FView.NodeKind(FSurface.FindText('helper.pas')) =
    pnkFile);
  AssertTrue('a project leads to its file',
    FView.TryPathForNode(FSurface.FindText('app.lpi'), Path));
  AssertEquals('the project path', 'D:\work\app\app.lpi', Path);
  AssertFalse('a section leads nowhere',
    FView.TryPathForNode(FSurface.FindText(ProjectSectionUnits), Path));
  AssertFalse('nor does no node', FView.TryPathForNode(TyNoTreeNode, Path));
end;

procedure TProjectViewTests.ARequiredPackageLeadsToItsPackage;
var
  Package: TTyPackage;
  Reason, Path: string;
  Required: TTyTreeNodeId;
begin
  AssertTrue('minimal.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), Package, Reason));
  FGraph.AddPackage(Package);
  AddProject('app').AddPackage('TestPkg');
  FView.Render(Facts('', ['D:\work\app\app.lpi']), FGraph);
  Required := FSurface.FindText('TestPkg');
  AssertTrue('a resolved package leads to its file',
    FView.TryPathForNode(Required, Path));
  AssertTrue('the package file', SameFileName(Package.Path, Path));
  AssertFalse('an unresolved one leads nowhere',
    FView.TryPathForNode(FSurface.FindText('LCL'), Path));
end;

procedure TProjectViewTests.NothingOpenSaysSo;
begin
  FView.Render(Default(TTyProjectGroupFacts), FGraph);
  AssertEquals('one node explains', 1, FSurface.Count);
  AssertEquals('nothing is open', ProjectHeadingNoProject, FSurface.TextOf(0));
end;

procedure TProjectViewTests.RenderBracketsOneUpdate;
begin
  AddProject('app');
  FView.Render(Facts('', ['D:\work\app\app.lpi']), FGraph);
  FView.Render(Default(TTyProjectGroupFacts), FGraph);
  AssertEquals('each render is one update', 2, FSurface.UpdateCount);
  AssertEquals('and closed', 0, FSurface.UpdateDepth);
end;

procedure TProjectViewTests.APackageListsItsFilesAndRequires;
var
  Package: TTyPackage;
  Reason: string;
  Node, Files, Required: TTyTreeNodeId;
begin
  AssertTrue('minimal.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), Package, Reason));
  FGraph.AddPackage(Package);
  FView.Render(Facts('', [Package.Path]), FGraph);
  Node := FSurface.ChildrenOf(FSurface.ChildrenOf(TyNoTreeNode)[0])[0];
  AssertTrue('the package is a package node', FView.NodeKind(Node) = pnkPackage);
  AssertEquals('named by its name', 'TestPkg', FSurface.TextOf(Node));
  Files := ChildNamed(Node, ProjectSectionUnits);
  AssertTrue('a package file is listed',
    ChildNamed(Files, 'unitone.pas') <> TyNoTreeNode);
  AssertTrue('a missing package file is marked',
    ChildNamed(Files, 'missingunit.pas' + ProjectMissingSuffix) <> TyNoTreeNode);
  Required := ChildNamed(Node, ProjectSectionPackages);
  AssertTrue('a required package is listed',
    ChildNamed(Required, 'LazUtils') <> TyNoTreeNode);
end;

procedure TProjectViewTests.UnresolvedPackagesCarryRepairText;
var
  Project: TTyProject;
  Section: TTyTreeNodeId;
  Package: TTyPackage;
  Reason: string;
begin
  AssertTrue('minimal.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), Package, Reason));
  FGraph.AddPackage(Package);
  Project := AddProject('demo');
  Project.AddPackage('GonePkg');
  FView.Render(Facts('D:\work\work.lpg', ['D:\work\demo\demo.lpi',
    'D:\work\gone\GonePkg.lpk']), FGraph);
  Section := FSurface.FindText(WorkspaceSectionUnresolved);
  AssertTrue('the unresolved section is listed', Section <> TyNoTreeNode);
  AssertTrue('as a root', FSurface.ParentOf(Section) = TyNoTreeNode);
  AssertTrue('a package the group lists but cannot load carries repair text',
    FSurface.FindText('GonePkg requested by demo.lpi' +
    WorkspaceRepairSuffix) <> TyNoTreeNode);
  AssertEquals('a package the workspace does not provide, such as LCL, is ' +
    'left to lazbuild', TyNoTreeNode, FSurface.FindText('LCL requested by demo.lpi' +
    WorkspaceRepairSuffix));
  AssertEquals('so it is the only entry', 1,
    Length(FSurface.ChildrenOf(Section)));
end;

procedure TProjectViewTests.GenerationsListFingerprintWithLogPath;
const
  GenerationFingerprint = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=chart@rev1|opts=-O1';
var
  Generations: TTyDesignerGenerationRows;
  Section: TTyTreeNodeId;
  Row: string;
begin
  SetLength(Generations, 1);
  Generations[0].Fingerprint := GenerationFingerprint;
  Generations[0].OutputDirectory := 'D:\fake\generation-1';
  Generations[0].LogPath := 'D:\fake\generation-1\generation.log';
  Generations[0].Health := dghFailedView;
  Generations[0].Reason := 'the class "TChartWidget" was not registered';
  FView.Render(Default(TTyProjectGroupFacts), FGraph, nil, Generations);
  Section := FSurface.FindText(ProjectGenerationSection);
  AssertTrue('the generation section is listed', Section <> TyNoTreeNode);
  Row := FSurface.TextOf(FSurface.ChildrenOf(Section)[0]);
  AssertTrue('the fingerprint is listed', Pos(GenerationFingerprint, Row) > 0);
  AssertTrue('the failing class is listed', Pos('TChartWidget', Row) > 0);
  AssertTrue('the log path is listed', Pos('generation.log', Row) > 0);
end;

initialization
  RegisterTest(TProjectViewTests);
end.
