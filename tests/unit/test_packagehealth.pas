unit test_packagehealth;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.package, tyfpcode.core.workspacegraph,
  tyfpcode.core.buildcontext, tyfpcode.core.packagehealth;

type
  TPackageHealthTests = class(TTestCase)
  private
    function MakePackage(const AName: string): TTyPackage;
    function DemoContext: TTyBuildContext;
    function CountKind(const AFindings: TTyPackageHealthFindings;
      AKind: TTyPackageHealthKind): Integer;
    function FirstOfKind(const AFindings: TTyPackageHealthFindings;
      AKind: TTyPackageHealthKind): TTyPackageHealthFinding;
  published
    procedure CycleNamesTheLoop;
    procedure MissingSourceNamesThePath;
    procedure DuplicateUnitNamesBothOwners;
    procedure HealthyPackageReportsClean;
    procedure PpuMismatchNamesThePackage;
    procedure PpuFingerprintMismatchNamesThePackage;
    procedure ToolchainMismatchNamesBothFingerprints;
    procedure ExpectedToolchainMismatchNamesBothFingerprints;
    procedure UnsupportedTargetNamesTheTarget;
    procedure UnsupportedCpuNamesTheTarget;
    procedure UnsupportedWidgetSetNamesTheTarget;
    procedure MissingArtifactNamesTheArtifact;
    procedure StaleArtifactNamesTheArtifact;
    procedure NilGraphEvaluatesEmpty;
    procedure GenerationRowNamesFingerprintClassAndLog;
    procedure DevelopmentProfileSelftestsGreen;
    procedure ActivePackageRemovalRefusesNamingTheGeneration;
  end;

implementation

const
  GenerationHealthBaseKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';

function TPackageHealthTests.MakePackage(const AName: string): TTyPackage;
begin
  Result := TTyPackage.Create('D:' + PathDelim + 'fake' + PathDelim +
    LowerCase(AName) + '.lpk', 'D:' + PathDelim + 'fake', '');
  Result.SetName(AName);
end;

function TPackageHealthTests.DemoContext: TTyBuildContext;
begin
  Result := Default(TTyBuildContext);
  Result.ProjectPath := 'D:' + PathDelim + 'fake' + PathDelim + 'demo.lpi';
  Result.ConfigurationName := 'Debug';
  Result.ToolchainId := 'tc-demo';
  Result.ToolchainFingerprint := 'toolchain-demo';
end;

function TPackageHealthTests.CountKind(
  const AFindings: TTyPackageHealthFindings;
  AKind: TTyPackageHealthKind): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(AFindings) do
    if AFindings[Index].Kind = AKind then
      Inc(Result);
end;

function TPackageHealthTests.FirstOfKind(
  const AFindings: TTyPackageHealthFindings;
  AKind: TTyPackageHealthKind): TTyPackageHealthFinding;
var
  Index: Integer;
begin
  for Index := 0 to High(AFindings) do
    if AFindings[Index].Kind = AKind then
      Exit(AFindings[Index]);
  Fail('the expected health kind is reported: ' +
    PackageHealthKindName(AKind));
end;

procedure TPackageHealthTests.CycleNamesTheLoop;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  PackageA, PackageB: TTyPackage;
begin
  PackageA := MakePackage('Alpha');
  PackageA.AddRequired('Beta');
  PackageB := MakePackage('Beta');
  PackageB.AddRequired('Alpha');
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(PackageA);
    Graph.AddPackage(PackageB);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the cycle is reported', 1,
        CountKind(Findings, phkDependencyCycle));
      Finding := FirstOfKind(Findings, phkDependencyCycle);
      AssertTrue('the loop names Alpha: ' + Finding.Detail,
        Pos('Alpha', Finding.Detail) > 0);
      AssertTrue('the loop names Beta: ' + Finding.Detail,
        Pos('Beta', Finding.Detail) > 0);
      AssertTrue('the dependency path names Alpha: ' +
        Finding.DependencyPath, Pos('Alpha', Finding.DependencyPath) > 0);
      AssertTrue('the finding links the package: ' + Finding.PackageName,
        Finding.PackageName <> '');
      AssertTrue('the finding links the package path: ' +
        Finding.PackagePath, Finding.PackagePath <> '');
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.MissingSourceNamesThePath;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  MissingPath: string;
  Package: TTyPackage;
begin
  MissingPath := 'D:' + PathDelim + 'fake' + PathDelim + 'goneunit.pas';
  Package := MakePackage('Lonely');
  Package.AddFile(MissingPath, 'GoneUnit', False);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the missing source is reported', 1,
        CountKind(Findings, phkMissingSource));
      Finding := FirstOfKind(Findings, phkMissingSource);
      AssertTrue('the detail names the path: ' + Finding.Detail,
        Pos('goneunit.pas', Finding.Detail) > 0);
      AssertTrue('the dependency path names the path: ' +
        Finding.DependencyPath,
        Pos('goneunit.pas', Finding.DependencyPath) > 0);
      AssertEquals('the finding links the package', 'Lonely',
        Finding.PackageName);
      AssertTrue('the finding links the package path: ' +
        Finding.PackagePath, Finding.PackagePath <> '');
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.DuplicateUnitNamesBothOwners;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  PackageA, PackageB: TTyPackage;
begin
  PackageA := MakePackage('OwnerA');
  PackageA.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'a' +
    PathDelim + 'shared.pas', 'SharedUnit', True);
  PackageB := MakePackage('OwnerB');
  PackageB.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'b' +
    PathDelim + 'shared.pas', 'SharedUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(PackageA);
    Graph.AddPackage(PackageB);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the duplicate unit is reported', 1,
        CountKind(Findings, phkDuplicateUnit));
      Finding := FirstOfKind(Findings, phkDuplicateUnit);
      AssertTrue('the detail names the unit: ' + Finding.Detail,
        Pos('SharedUnit', Finding.Detail) > 0);
      AssertTrue('the detail names OwnerA: ' + Finding.Detail,
        Pos('OwnerA', Finding.Detail) > 0);
      AssertTrue('the detail names OwnerB: ' + Finding.Detail,
        Pos('OwnerB', Finding.Detail) > 0);
      AssertTrue('the dependency path names OwnerA: ' +
        Finding.DependencyPath, Pos('OwnerA', Finding.DependencyPath) > 0);
      AssertTrue('the dependency path names OwnerB: ' +
        Finding.DependencyPath, Pos('OwnerB', Finding.DependencyPath) > 0);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.HealthyPackageReportsClean;
var
  Context: TTyBuildContext;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
begin
  Package := MakePackage('Healthy');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'healthy.pas',
    'HealthyUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the healthy package reports clean', 0,
        Length(Findings));
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.PpuMismatchNamesThePackage;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
  State: TTyPackageBuildState;
begin
  Package := MakePackage('PpuPkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'ppu.pas',
    'PpuUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      Health.SetExpectedBuild('-O2 -Xs', 'ppu-expected');
      State := Default(TTyPackageBuildState);
      State.PackageName := 'PpuPkg';
      State.ToolchainFingerprint := 'toolchain-demo';
      State.CompilerOptions := '-O1 -Xs';
      State.PpuFingerprint := 'ppu-stale';
      State.ArtifactPath := 'D:' + PathDelim + 'fake' + PathDelim +
        'ppu.ppu';
      State.ArtifactExists := True;
      Health.NoteBuild(State);
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the ppu mismatch is reported', 1,
        CountKind(Findings, phkPpuMismatch));
      Finding := FirstOfKind(Findings, phkPpuMismatch);
      AssertTrue('the detail names the package: ' + Finding.Detail,
        Pos('PpuPkg', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'PpuPkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.PpuFingerprintMismatchNamesThePackage;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
  State: TTyPackageBuildState;
begin
  Package := MakePackage('PrintPkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'print.pas',
    'PrintUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      Health.SetExpectedBuild('-O2 -Xs', 'ppu-expected');
      State := Default(TTyPackageBuildState);
      State.PackageName := 'PrintPkg';
      State.ToolchainFingerprint := 'toolchain-demo';
      State.CompilerOptions := '-O2 -Xs';
      State.PpuFingerprint := 'ppu-other';
      State.ArtifactPath := 'D:' + PathDelim + 'fake' + PathDelim +
        'print.ppu';
      State.ArtifactExists := True;
      Health.NoteBuild(State);
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the ppu fingerprint mismatch is reported', 1,
        CountKind(Findings, phkPpuMismatch));
      Finding := FirstOfKind(Findings, phkPpuMismatch);
      AssertTrue('the detail names the package: ' + Finding.Detail,
        Pos('PrintPkg', Finding.Detail) > 0);
      AssertTrue('the detail names the expected fingerprint: ' +
        Finding.Detail, Pos('ppu-expected', Finding.Detail) > 0);
      AssertTrue('the detail names the recorded fingerprint: ' +
        Finding.Detail, Pos('ppu-other', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'PrintPkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.ToolchainMismatchNamesBothFingerprints;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
  State: TTyPackageBuildState;
begin
  Package := MakePackage('ToolPkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'tool.pas',
    'ToolUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Context.ToolchainFingerprint := 'toolchain-current';
    Health := TTyPackageHealth.Create;
    try
      State := Default(TTyPackageBuildState);
      State.PackageName := 'ToolPkg';
      State.ToolchainFingerprint := 'toolchain-recorded';
      State.CompilerOptions := '-O2';
      State.PpuFingerprint := 'ppu-same';
      State.ArtifactPath := 'D:' + PathDelim + 'fake' + PathDelim +
        'tool.ppu';
      State.ArtifactExists := True;
      Health.NoteBuild(State);
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the toolchain mismatch is reported', 1,
        CountKind(Findings, phkToolchainMismatch));
      Finding := FirstOfKind(Findings, phkToolchainMismatch);
      AssertTrue('the detail names the recorded toolchain: ' +
        Finding.Detail, Pos('toolchain-recorded', Finding.Detail) > 0);
      AssertTrue('the detail names the current toolchain: ' +
        Finding.Detail, Pos('toolchain-current', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'ToolPkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.ExpectedToolchainMismatchNamesBothFingerprints;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
begin
  Package := MakePackage('ExpectPkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'expect.pas',
    'ExpectUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Context.ToolchainFingerprint := 'toolchain-current';
    Health := TTyPackageHealth.Create;
    try
      Health.SetExpectedToolchain('toolchain-expected');
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the expected toolchain mismatch is reported', 1,
        CountKind(Findings, phkToolchainMismatch));
      Finding := FirstOfKind(Findings, phkToolchainMismatch);
      AssertTrue('the detail names the expected toolchain: ' +
        Finding.Detail, Pos('toolchain-expected', Finding.Detail) > 0);
      AssertTrue('the detail names the current toolchain: ' +
        Finding.Detail, Pos('toolchain-current', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'ExpectPkg',
        Finding.PackageName);
      AssertTrue('the dependency path names the package: ' +
        Finding.DependencyPath,
        Pos('ExpectPkg', Finding.DependencyPath) > 0);
      AssertTrue('the dependency path names the package path: ' +
        Finding.DependencyPath,
        Pos(Package.Path, Finding.DependencyPath) > 0);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.UnsupportedTargetNamesTheTarget;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
begin
  Package := MakePackage('TargetPkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'target.pas',
    'TargetUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Context.Target.TargetOs := 'Win64';
    Health := TTyPackageHealth.Create;
    try
      Health.AddSupportedOs('Linux');
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the unsupported target is reported', 1,
        CountKind(Findings, phkUnsupportedTarget));
      Finding := FirstOfKind(Findings, phkUnsupportedTarget);
      AssertTrue('the detail names the target: ' + Finding.Detail,
        Pos('Win64', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'TargetPkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.UnsupportedCpuNamesTheTarget;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
begin
  Package := MakePackage('CpuPkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'cpu.pas',
    'CpuUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Context.Target.TargetCpu := 'x86_64';
    Health := TTyPackageHealth.Create;
    try
      Health.AddSupportedCpu('aarch64');
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the unsupported cpu is reported', 1,
        CountKind(Findings, phkUnsupportedTarget));
      Finding := FirstOfKind(Findings, phkUnsupportedTarget);
      AssertTrue('the detail names the cpu: ' + Finding.Detail,
        Pos('x86_64', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'CpuPkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.UnsupportedWidgetSetNamesTheTarget;
var
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
begin
  Package := MakePackage('WidgetPkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'widget.pas',
    'WidgetUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Context.Target.WidgetSet := 'win32';
    Health := TTyPackageHealth.Create;
    try
      Health.AddSupportedWidgetSet('gtk2');
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the unsupported widgetset is reported', 1,
        CountKind(Findings, phkUnsupportedTarget));
      Finding := FirstOfKind(Findings, phkUnsupportedTarget);
      AssertTrue('the detail names the widgetset: ' + Finding.Detail,
        Pos('win32', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'WidgetPkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.MissingArtifactNamesTheArtifact;
var
  ArtifactPath: string;
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
  State: TTyPackageBuildState;
begin
  ArtifactPath := 'D:' + PathDelim + 'fake' + PathDelim + 'out' +
    PathDelim + 'gone.ppu';
  Package := MakePackage('CachePkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'cache.pas',
    'CacheUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      State := Default(TTyPackageBuildState);
      State.PackageName := 'CachePkg';
      State.ToolchainFingerprint := 'toolchain-demo';
      State.ArtifactPath := ArtifactPath;
      State.ArtifactExists := False;
      Health.NoteBuild(State);
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the missing artifact is reported', 1,
        CountKind(Findings, phkStaleArtifact));
      Finding := FirstOfKind(Findings, phkStaleArtifact);
      AssertTrue('the detail names the artifact: ' + Finding.Detail,
        Pos('gone.ppu', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'CachePkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.StaleArtifactNamesTheArtifact;
var
  ArtifactPath: string;
  Context: TTyBuildContext;
  Finding: TTyPackageHealthFinding;
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Health: TTyPackageHealth;
  Package: TTyPackage;
  State: TTyPackageBuildState;
begin
  ArtifactPath := 'D:' + PathDelim + 'fake' + PathDelim + 'out' +
    PathDelim + 'stale.ppu';
  Package := MakePackage('StalePkg');
  Package.AddFile('D:' + PathDelim + 'fake' + PathDelim + 'stale.pas',
    'StaleUnit', True);
  Graph := TTyWorkspaceGraph.Create;
  try
    Graph.AddPackage(Package);
    Context := DemoContext;
    Health := TTyPackageHealth.Create;
    try
      State := Default(TTyPackageBuildState);
      State.PackageName := 'StalePkg';
      State.ToolchainFingerprint := 'toolchain-demo';
      State.ArtifactPath := ArtifactPath;
      State.ArtifactExists := True;
      State.ArtifactStale := True;
      Health.NoteBuild(State);
      Findings := Health.Evaluate(Graph, Context);
      AssertEquals('the stale artifact is reported', 1,
        CountKind(Findings, phkStaleArtifact));
      Finding := FirstOfKind(Findings, phkStaleArtifact);
      AssertTrue('the detail names the artifact: ' + Finding.Detail,
        Pos('stale.ppu', Finding.Detail) > 0);
      AssertEquals('the finding links the package', 'StalePkg',
        Finding.PackageName);
      AssertTrue('the finding names a repair: ' + Finding.RepairAction,
        Finding.RepairAction <> '');
      AssertTrue('the finding links the build record: ' +
        Finding.BuildRecord, Finding.BuildRecord <> '');
    finally
      Health.Free;
    end;
  finally
    Graph.Free;
  end;
end;

procedure TPackageHealthTests.NilGraphEvaluatesEmpty;
var
  Context: TTyBuildContext;
  Findings: TTyPackageHealthFindings;
  Health: TTyPackageHealth;
begin
  Context := DemoContext;
  Health := TTyPackageHealth.Create;
  try
    Findings := Health.Evaluate(nil, Context);
    AssertEquals('a nil graph reports no findings', 0, Length(Findings));
  finally
    Health.Free;
  end;
end;

procedure TPackageHealthTests.GenerationRowNamesFingerprintClassAndLog;
var
  Health: TTyPackageHealth;
  Row: TTyPackageHealthFinding;
begin
  Health := TTyPackageHealth.Create;
  try
    Row := Health.GenerationRow(GenerationHealthBaseKey,
      'TBrokenWidget', 'BrokenPkg',
      'D:\fake\generation-9\generation.log', False);
    AssertEquals('the row links the package', 'BrokenPkg',
      Row.PackageName);
    AssertTrue('the row names the fingerprint',
      Pos(GenerationHealthBaseKey, Row.Detail) > 0);
    AssertTrue('the row names the failing class',
      Pos('TBrokenWidget', Row.Detail) > 0);
    AssertTrue('the row names the log',
      Pos('generation.log', Row.DependencyPath) > 0);
    AssertEquals('the row links the package', 'BrokenPkg',
      Row.PackageName);
  finally
    Health.Free;
  end;
end;

procedure TPackageHealthTests.DevelopmentProfileSelftestsGreen;
var
  Health: TTyPackageHealth;
begin
  Health := TTyPackageHealth.Create;
  try
    Health.NoteDevelopmentProfile('D:\fake\dev.lpk', 'TDevWidget');
    AssertTrue('the development profile selftests green',
      Health.DevelopmentProfileSelftests);
    AssertTrue('the development registration proof is kept',
      Pos('TDevWidget', Health.DevelopmentRegistration) > 0);
  finally
    Health.Free;
  end;
end;

procedure TPackageHealthTests.ActivePackageRemovalRefusesNamingTheGeneration;
var
  Health: TTyPackageHealth;
  Reason: string;
begin
  Health := TTyPackageHealth.Create;
  try
    AssertFalse('removal of the active package refuses',
      Health.TryRemovePackage('BrokenPkg', GenerationHealthBaseKey,
        GenerationHealthBaseKey, Reason));
    AssertTrue('the refusal names the active generation',
      Pos(GenerationHealthBaseKey, Reason) > 0);
    AssertTrue('removal outside the active generation succeeds',
      Health.TryRemovePackage('BrokenPkg',
        'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=other@rev1|opts=-O1',
        GenerationHealthBaseKey, Reason));
  finally
    Health.Free;
  end;
end;

initialization
  RegisterTest(TPackageHealthTests);

end.
