unit tyfpcode.core.packagehealth;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.package, tyfpcode.core.workspacegraph,
  tyfpcode.core.buildcontext;

type
  TTyPackageHealthKind = (phkMissingSource, phkDependencyCycle,
    phkDuplicateUnit, phkPpuMismatch, phkToolchainMismatch,
    phkUnsupportedTarget, phkStaleArtifact);

  TTyPackageHealthFinding = record
    Kind: TTyPackageHealthKind;
    PackageName: string;
    PackagePath: string;
    DependencyPath: string;
    Detail: string;
    RepairAction: string;
    BuildRecord: string;
  end;

  TTyPackageHealthFindings = array of TTyPackageHealthFinding;

  TTyPackageBuildState = record
    PackageName: string;
    ToolchainFingerprint: string;
    CompilerOptions: string;
    PpuFingerprint: string;
    ArtifactPath: string;
    ArtifactExists: Boolean;
    ArtifactStale: Boolean;
  end;

  TTyPackageHealth = class
  private
    FDevelopmentLpk: string;
    FDevelopmentRegistration: string;
    FExpectedCompilerOptions: string;
    FExpectedPpuFingerprint: string;
    FExpectedToolchainFingerprint: string;
    FHasExpectedBuild: Boolean;
    FStates: array of TTyPackageBuildState;
    FSupportedCpus: array of string;
    FSupportedOses: array of string;
    FSupportedWidgetSets: array of string;
    function FindState(const AName: string): Integer;
    function GraphIndex(const AGraph: TTyWorkspaceGraph;
      const AName: string): Integer;
    function IsSupported(const AValues: array of string;
      const AValue: string): Boolean;
    procedure AppendFinding(var AFindings: TTyPackageHealthFindings;
      AKind: TTyPackageHealthKind; const APackageName, APackagePath,
      ADependencyPath, ADetail, ARepairAction, ABuildRecord: string);
    procedure CollectMissingSources(const AGraph: TTyWorkspaceGraph;
      const ABuildRecord: string; var AFindings: TTyPackageHealthFindings);
    procedure CollectCycles(const AGraph: TTyWorkspaceGraph;
      const ABuildRecord: string; var AFindings: TTyPackageHealthFindings);
    procedure CollectDuplicates(const AGraph: TTyWorkspaceGraph;
      const ABuildRecord: string; var AFindings: TTyPackageHealthFindings);
    procedure CollectPpuMismatches(const AGraph: TTyWorkspaceGraph;
      const ABuildRecord: string; var AFindings: TTyPackageHealthFindings);
    procedure CollectToolchainMismatches(const AGraph: TTyWorkspaceGraph;
      const AContext: TTyBuildContext;
      var AFindings: TTyPackageHealthFindings);
    procedure CollectUnsupportedTargets(const AGraph: TTyWorkspaceGraph;
      const AContext: TTyBuildContext;
      var AFindings: TTyPackageHealthFindings);
    procedure CollectStaleArtifacts(const AGraph: TTyWorkspaceGraph;
      const ABuildRecord: string; var AFindings: TTyPackageHealthFindings);
  public
    procedure AddSupportedCpu(const ACpu: string);
    procedure AddSupportedOs(const AOs: string);
    procedure AddSupportedWidgetSet(const AWidgetSet: string);
    procedure NoteBuild(const AState: TTyPackageBuildState);
    procedure NoteDevelopmentProfile(const ALpkPath, ARegisteredClass: string);
    procedure SetExpectedBuild(const ACompilerOptions,
      APpuFingerprint: string);
    procedure SetExpectedToolchain(const AFingerprint: string);
    function DevelopmentProfileSelftests: Boolean;
    function Evaluate(const AGraph: TTyWorkspaceGraph;
      const AContext: TTyBuildContext): TTyPackageHealthFindings;
    function GenerationRow(const AFingerprint, AFailingClass,
      APackageName, ALogPath: string; AHealthy: Boolean): TTyPackageHealthFinding;
    function TryRemovePackage(const APackageName, AFingerprint,
      AActiveFingerprint: string; out AReason: string): Boolean;
    property DevelopmentRegistration: string read FDevelopmentRegistration;
  end;

function PackageHealthKindName(AKind: TTyPackageHealthKind): string;

implementation

function PackageHealthKindName(AKind: TTyPackageHealthKind): string;
begin
  case AKind of
    phkMissingSource: Result := 'MissingSource';
    phkDependencyCycle: Result := 'DependencyCycle';
    phkDuplicateUnit: Result := 'DuplicateUnit';
    phkPpuMismatch: Result := 'PpuMismatch';
    phkToolchainMismatch: Result := 'ToolchainMismatch';
    phkUnsupportedTarget: Result := 'UnsupportedTarget';
    phkStaleArtifact: Result := 'StaleArtifact';
  end;
end;

function TTyPackageHealth.FindState(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FStates) do
    if SameText(FStates[Index].PackageName, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyPackageHealth.GraphIndex(const AGraph: TTyWorkspaceGraph;
  const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to AGraph.PackageCount - 1 do
    if SameText(AGraph.Packages[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyPackageHealth.IsSupported(const AValues: array of string;
  const AValue: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(AValues) do
    if SameText(AValues[Index], AValue) then
      Exit(True);
  Result := False;
end;

procedure TTyPackageHealth.AppendFinding(
  var AFindings: TTyPackageHealthFindings;
  AKind: TTyPackageHealthKind; const APackageName, APackagePath,
  ADependencyPath, ADetail, ARepairAction, ABuildRecord: string);
var
  Slot: Integer;
begin
  Slot := Length(AFindings);
  SetLength(AFindings, Slot + 1);
  AFindings[Slot].Kind := AKind;
  AFindings[Slot].PackageName := APackageName;
  AFindings[Slot].PackagePath := APackagePath;
  AFindings[Slot].DependencyPath := ADependencyPath;
  AFindings[Slot].Detail := ADetail;
  AFindings[Slot].RepairAction := ARepairAction;
  AFindings[Slot].BuildRecord := ABuildRecord;
end;

procedure TTyPackageHealth.CollectMissingSources(
  const AGraph: TTyWorkspaceGraph; const ABuildRecord: string;
  var AFindings: TTyPackageHealthFindings);
var
  FileIndex, PackageIndex: Integer;
  Package: TTyPackage;
begin
  for PackageIndex := 0 to AGraph.PackageCount - 1 do
  begin
    Package := AGraph.Packages[PackageIndex];
    for FileIndex := 0 to Package.FileCount - 1 do
      if not Package.Files[FileIndex].FileExists then
        AppendFinding(AFindings, phkMissingSource, Package.Name,
          Package.Path, Package.Name + ' -> ' +
          Package.Files[FileIndex].Path,
          'The package source is missing: ' +
          Package.Files[FileIndex].Path + ' in ' + Package.Name,
          'Restore the file or remove it from ' + Package.Name,
          ABuildRecord);
  end;
end;

procedure TTyPackageHealth.CollectCycles(const AGraph: TTyWorkspaceGraph;
  const ABuildRecord: string; var AFindings: TTyPackageHealthFindings);
var
  Reported: array of string;
  Stack: array of Integer;
  State: array of Integer;

  function AlreadyReported(const ALoop: string): Boolean;
  var
    Index: Integer;
  begin
    for Index := 0 to High(Reported) do
      if SameText(Reported[Index], ALoop) then
        Exit(True);
    Result := False;
  end;

  procedure Visit(AAt: Integer);
  var
    Depth, RequiredIndex, Target: Integer;
    Loop: string;
    Package: TTyPackage;
  begin
    State[AAt] := 1;
    SetLength(Stack, Length(Stack) + 1);
    Stack[High(Stack)] := AAt;
    Package := AGraph.Packages[AAt];
    for RequiredIndex := 0 to Package.RequiredCount - 1 do
    begin
      Target := GraphIndex(AGraph, Package.Required[RequiredIndex]);
      if Target < 0 then
        Continue;
      if State[Target] = 0 then
        Visit(Target)
      else if State[Target] = 1 then
      begin
        Loop := '';
        Depth := High(Stack);
        while (Depth >= 0) and (Stack[Depth] <> Target) do
          Dec(Depth);
        if Depth >= 0 then
        begin
          Loop := AGraph.Packages[Stack[Depth]].Name;
          Inc(Depth);
          while Depth <= High(Stack) do
          begin
            Loop := Loop + ' -> ' +
              AGraph.Packages[Stack[Depth]].Name;
            Inc(Depth);
          end;
          Loop := Loop + ' -> ' + AGraph.Packages[Target].Name;
        end;
        if (Loop <> '') and not AlreadyReported(Loop) then
        begin
          SetLength(Reported, Length(Reported) + 1);
          Reported[High(Reported)] := Loop;
          AppendFinding(AFindings, phkDependencyCycle,
            AGraph.Packages[Target].Name,
            AGraph.Packages[Target].Path, Loop,
            'The package dependencies contain a cycle: ' + Loop,
            'Remove one dependency of the cycle: ' + Loop,
            ABuildRecord);
        end;
      end;
    end;
    SetLength(Stack, Length(Stack) - 1);
    State[AAt] := 2;
  end;

var
  Start: Integer;
begin
  Reported := nil;
  Stack := nil;
  State := nil;
  SetLength(State, AGraph.PackageCount);
  for Start := 0 to AGraph.PackageCount - 1 do
    if State[Start] = 0 then
      Visit(Start);
end;

procedure TTyPackageHealth.CollectDuplicates(
  const AGraph: TTyWorkspaceGraph; const ABuildRecord: string;
  var AFindings: TTyPackageHealthFindings);
type
  TUnitEntry = record
    Key: string;
    Display: string;
    PackageName: string;
    PackagePath: string;
    FilePath: string;
  end;
var
  Entries: array of TUnitEntry;
  FileIndex, Handled, Index, Other, PackageIndex: Integer;
  Owners, Paths: string;
  Package: TTyPackage;
  Seen: array of string;

  function HandledKey(const AKey: string): Boolean;
  var
    SeenIndex: Integer;
  begin
    for SeenIndex := 0 to High(Seen) do
      if Seen[SeenIndex] = AKey then
        Exit(True);
    Result := False;
  end;

begin
  Entries := nil;
  Seen := nil;
  for PackageIndex := 0 to AGraph.PackageCount - 1 do
  begin
    Package := AGraph.Packages[PackageIndex];
    for FileIndex := 0 to Package.FileCount - 1 do
    begin
      if Package.Files[FileIndex].UnitName = '' then
        Continue;
      SetLength(Entries, Length(Entries) + 1);
      Entries[High(Entries)].Key :=
        LowerCase(Package.Files[FileIndex].UnitName);
      Entries[High(Entries)].Display :=
        Package.Files[FileIndex].UnitName;
      Entries[High(Entries)].PackageName := Package.Name;
      Entries[High(Entries)].PackagePath := Package.Path;
      Entries[High(Entries)].FilePath := Package.Files[FileIndex].Path;
    end;
  end;
  for Index := 0 to High(Entries) do
  begin
    if HandledKey(Entries[Index].Key) then
      Continue;
    Owners := '';
    Paths := '';
    Handled := 0;
    for Other := 0 to High(Entries) do
      if Entries[Other].Key = Entries[Index].Key then
      begin
        Inc(Handled);
        if Owners = '' then
          Owners := Entries[Other].PackageName
        else
          Owners := Owners + ' and ' + Entries[Other].PackageName;
        if Paths = '' then
          Paths := Entries[Other].PackageName + '(' +
            Entries[Other].FilePath + ')'
        else
          Paths := Paths + ' | ' + Entries[Other].PackageName + '(' +
            Entries[Other].FilePath + ')';
      end;
    SetLength(Seen, Length(Seen) + 1);
    Seen[High(Seen)] := Entries[Index].Key;
    if Handled > 1 then
      AppendFinding(AFindings, phkDuplicateUnit,
        Entries[Index].PackageName, Entries[Index].PackagePath, Paths,
        'The unit ' + Entries[Index].Display +
        ' is declared by ' + Owners,
        'Rename the unit in one package: ' + Entries[Index].Display,
        ABuildRecord);
  end;
end;

procedure TTyPackageHealth.CollectPpuMismatches(
  const AGraph: TTyWorkspaceGraph; const ABuildRecord: string;
  var AFindings: TTyPackageHealthFindings);
var
  PackageIndex, StateIndex: Integer;
  Package: TTyPackage;
  State: TTyPackageBuildState;
  Target: string;
begin
  if not FHasExpectedBuild then
    Exit;
  for PackageIndex := 0 to AGraph.PackageCount - 1 do
  begin
    Package := AGraph.Packages[PackageIndex];
    StateIndex := FindState(Package.Name);
    if StateIndex < 0 then
      Continue;
    State := FStates[StateIndex];
    if (FExpectedCompilerOptions <> '') and (State.CompilerOptions <> '')
      and not SameText(State.CompilerOptions,
      FExpectedCompilerOptions) then
    begin
      if State.ArtifactPath <> '' then
        Target := Package.Name + ' -> ' + State.ArtifactPath
      else
        Target := Package.Path;
      AppendFinding(AFindings, phkPpuMismatch, Package.Name,
        Package.Path, Target,
        'The cached PPU does not match the compiler options: ' +
        Package.Name + ' expected ' + FExpectedCompilerOptions +
        ' found ' + State.CompilerOptions,
        'Rebuild ' + Package.Name +
        ' with the current compiler options', ABuildRecord);
      Continue;
    end;
    if (FExpectedPpuFingerprint <> '') and (State.PpuFingerprint <> '')
      and not SameText(State.PpuFingerprint, FExpectedPpuFingerprint) then
    begin
      if State.ArtifactPath <> '' then
        Target := Package.Name + ' -> ' + State.ArtifactPath
      else
        Target := Package.Path;
      AppendFinding(AFindings, phkPpuMismatch, Package.Name,
        Package.Path, Target,
        'The cached PPU does not match the compiler options: ' +
        Package.Name + ' expected ' + FExpectedPpuFingerprint +
        ' found ' + State.PpuFingerprint,
        'Rebuild ' + Package.Name +
        ' with the current compiler options', ABuildRecord);
    end;
  end;
end;

procedure TTyPackageHealth.CollectToolchainMismatches(
  const AGraph: TTyWorkspaceGraph; const AContext: TTyBuildContext;
  var AFindings: TTyPackageHealthFindings);
var
  PackageIndex, StateIndex: Integer;
  Package: TTyPackage;
  State: TTyPackageBuildState;
  Target: string;
begin
  for PackageIndex := 0 to AGraph.PackageCount - 1 do
  begin
    Package := AGraph.Packages[PackageIndex];
    StateIndex := FindState(Package.Name);
    if StateIndex >= 0 then
    begin
      State := FStates[StateIndex];
      if (State.ToolchainFingerprint = '') or
        (AContext.ToolchainFingerprint = '') then
        Continue;
      if SameText(State.ToolchainFingerprint,
        AContext.ToolchainFingerprint) then
        Continue;
      if State.ArtifactPath <> '' then
        Target := Package.Name + ' -> ' + State.ArtifactPath
      else
        Target := Package.Path;
      AppendFinding(AFindings, phkToolchainMismatch, Package.Name,
        Package.Path, Target,
        'The package was built with another toolchain: ' +
        Package.Name + ' recorded ' + State.ToolchainFingerprint +
        ' but the context uses ' + AContext.ToolchainFingerprint,
        'Rebuild ' + Package.Name + ' with the current toolchain',
        AContext.Identity);
      Continue;
    end;
    if (FExpectedToolchainFingerprint = '') or
      (AContext.ToolchainFingerprint = '') then
      Continue;
    if SameText(FExpectedToolchainFingerprint,
      AContext.ToolchainFingerprint) then
      Continue;
    AppendFinding(AFindings, phkToolchainMismatch, Package.Name,
      Package.Path, Package.Name + ' -> ' + Package.Path,
      'The package was built with another toolchain: ' +
      Package.Name + ' recorded ' + FExpectedToolchainFingerprint +
      ' but the context uses ' + AContext.ToolchainFingerprint,
      'Rebuild ' + Package.Name + ' with the current toolchain',
      AContext.Identity);
  end;
end;

procedure TTyPackageHealth.CollectUnsupportedTargets(
  const AGraph: TTyWorkspaceGraph; const AContext: TTyBuildContext;
  var AFindings: TTyPackageHealthFindings);
var
  PackageIndex: Integer;
  Package: TTyPackage;
begin
  for PackageIndex := 0 to AGraph.PackageCount - 1 do
  begin
    Package := AGraph.Packages[PackageIndex];
    if (Length(FSupportedOses) > 0) and
      (AContext.Target.TargetOs <> '') and
      not IsSupported(FSupportedOses, AContext.Target.TargetOs) then
      AppendFinding(AFindings, phkUnsupportedTarget, Package.Name,
        Package.Path, Package.Name + ' -> ' +
        AContext.Target.TargetOs,
        'The target OS is not supported: ' +
        AContext.Target.TargetOs + ' in ' + Package.Name,
        'Select a supported target OS for ' + Package.Name,
        AContext.Identity);
    if (Length(FSupportedCpus) > 0) and
      (AContext.Target.TargetCpu <> '') and
      not IsSupported(FSupportedCpus, AContext.Target.TargetCpu) then
      AppendFinding(AFindings, phkUnsupportedTarget, Package.Name,
        Package.Path, Package.Name + ' -> ' +
        AContext.Target.TargetCpu,
        'The target CPU is not supported: ' +
        AContext.Target.TargetCpu + ' in ' + Package.Name,
        'Select a supported target CPU for ' + Package.Name,
        AContext.Identity);
    if (Length(FSupportedWidgetSets) > 0) and
      (AContext.Target.WidgetSet <> '') and
      not IsSupported(FSupportedWidgetSets, AContext.Target.WidgetSet) then
      AppendFinding(AFindings, phkUnsupportedTarget, Package.Name,
        Package.Path, Package.Name + ' -> ' +
        AContext.Target.WidgetSet,
        'The widgetset is not supported: ' +
        AContext.Target.WidgetSet + ' in ' + Package.Name,
        'Select a supported widgetset for ' + Package.Name,
        AContext.Identity);
  end;
end;

procedure TTyPackageHealth.CollectStaleArtifacts(
  const AGraph: TTyWorkspaceGraph; const ABuildRecord: string;
  var AFindings: TTyPackageHealthFindings);
var
  PackageIndex, StateIndex: Integer;
  Package: TTyPackage;
  State: TTyPackageBuildState;
  Target: string;
begin
  for PackageIndex := 0 to AGraph.PackageCount - 1 do
  begin
    Package := AGraph.Packages[PackageIndex];
    StateIndex := FindState(Package.Name);
    if StateIndex < 0 then
      Continue;
    State := FStates[StateIndex];
    if not State.ArtifactExists then
    begin
      if State.ArtifactPath <> '' then
      begin
        Target := Package.Name + ' -> ' + State.ArtifactPath;
        AppendFinding(AFindings, phkStaleArtifact, Package.Name,
          Package.Path, Target,
          'The cached artifact is missing: ' + State.ArtifactPath +
          ' in ' + Package.Name,
          'Rebuild ' + Package.Name +
          ' to refresh the cached artifact', ABuildRecord);
      end
      else
        AppendFinding(AFindings, phkStaleArtifact, Package.Name,
          Package.Path, Package.Path,
          'The cached artifact is missing in ' + Package.Name,
          'Rebuild ' + Package.Name +
          ' to refresh the cached artifact', ABuildRecord);
      Continue;
    end;
    if State.ArtifactStale then
    begin
      if State.ArtifactPath <> '' then
        Target := Package.Name + ' -> ' + State.ArtifactPath
      else
        Target := Package.Path;
      AppendFinding(AFindings, phkStaleArtifact, Package.Name,
        Package.Path, Target,
        'The cached artifact is stale: ' + State.ArtifactPath +
        ' in ' + Package.Name,
        'Rebuild ' + Package.Name +
        ' to refresh the cached artifact', ABuildRecord);
    end;
  end;
end;

procedure TTyPackageHealth.AddSupportedCpu(const ACpu: string);
begin
  SetLength(FSupportedCpus, Length(FSupportedCpus) + 1);
  FSupportedCpus[High(FSupportedCpus)] := ACpu;
end;

procedure TTyPackageHealth.AddSupportedOs(const AOs: string);
begin
  SetLength(FSupportedOses, Length(FSupportedOses) + 1);
  FSupportedOses[High(FSupportedOses)] := AOs;
end;

procedure TTyPackageHealth.AddSupportedWidgetSet(const AWidgetSet: string);
begin
  SetLength(FSupportedWidgetSets, Length(FSupportedWidgetSets) + 1);
  FSupportedWidgetSets[High(FSupportedWidgetSets)] := AWidgetSet;
end;

procedure TTyPackageHealth.NoteBuild(const AState: TTyPackageBuildState);
begin
  SetLength(FStates, Length(FStates) + 1);
  FStates[High(FStates)] := AState;
end;

procedure TTyPackageHealth.NoteDevelopmentProfile(const ALpkPath,
  ARegisteredClass: string);
begin
  FDevelopmentLpk := ALpkPath;
  FDevelopmentRegistration := ARegisteredClass;
end;

function TTyPackageHealth.DevelopmentProfileSelftests: Boolean;
begin
  Result := (FDevelopmentLpk <> '') and (FDevelopmentRegistration <> '');
end;

function TTyPackageHealth.GenerationRow(const AFingerprint, AFailingClass,
  APackageName, ALogPath: string; AHealthy: Boolean): TTyPackageHealthFinding;
begin
  Result := Default(TTyPackageHealthFinding);
  if AHealthy then
    Result.Kind := phkStaleArtifact
  else
    Result.Kind := phkMissingSource;
  Result.PackageName := APackageName;
  Result.PackagePath := APackageName;
  Result.DependencyPath := ALogPath;
  Result.Detail := 'the generation "' + AFingerprint +
    '" reports class "' + AFailingClass + '" log "' + ALogPath + '"';
  Result.RepairAction := 'Retry the generation or switch to the base profile';
  Result.BuildRecord := AFingerprint;
end;

function TTyPackageHealth.TryRemovePackage(const APackageName, AFingerprint,
  AActiveFingerprint: string; out AReason: string): Boolean;
begin
  if AFingerprint = AActiveFingerprint then
  begin
    AReason := 'the package "' + APackageName +
      '" belongs to the active generation "' + AActiveFingerprint +
      '" and was refused.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

procedure TTyPackageHealth.SetExpectedBuild(const ACompilerOptions,
  APpuFingerprint: string);
begin
  FExpectedCompilerOptions := ACompilerOptions;
  FExpectedPpuFingerprint := APpuFingerprint;
  FHasExpectedBuild := True;
end;

procedure TTyPackageHealth.SetExpectedToolchain(const AFingerprint: string);
begin
  FExpectedToolchainFingerprint := AFingerprint;
end;

function TTyPackageHealth.Evaluate(const AGraph: TTyWorkspaceGraph;
  const AContext: TTyBuildContext): TTyPackageHealthFindings;
begin
  Result := nil;
  if not Assigned(AGraph) then
    Exit;
  CollectMissingSources(AGraph, AContext.Identity, Result);
  CollectCycles(AGraph, AContext.Identity, Result);
  CollectDuplicates(AGraph, AContext.Identity, Result);
  CollectPpuMismatches(AGraph, AContext.Identity, Result);
  CollectToolchainMismatches(AGraph, AContext, Result);
  CollectUnsupportedTargets(AGraph, AContext, Result);
  CollectStaleArtifacts(AGraph, AContext.Identity, Result);
end;

end.
