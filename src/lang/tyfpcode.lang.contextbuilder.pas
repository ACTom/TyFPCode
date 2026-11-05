unit tyfpcode.lang.contextbuilder;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.buildcontext, tyfpcode.core.package,
  tyfpcode.core.project, tyfpcode.core.toolchain,
  tyfpcode.core.workspacegraph, tyfpcode.lang.context;

type
  TTyAnalysisContextBuilder = class
  public
    class function FromProject(AProject: TTyProject;
      const AToolchain: TFpcToolchain;
      const ABuildMode: string): TTyAnalysisContext; static; overload;
    class function FromProject(AProject: TTyProject;
      const AToolchain: TFpcToolchain;
      const ABuildMode, AFpcSourceDirectory,
      ALazarusDirectory: string): TTyAnalysisContext; static; overload;
    class function FromProjectWithContext(AProject: TTyProject;
      const AToolchain: TFpcToolchain;
      const ABuildContext: TTyBuildContext; AGraph: TTyWorkspaceGraph;
      const AFpcSourceDirectory,
      ALazarusDirectory: string): TTyAnalysisContext; static;
  end;

implementation

function JoinedWith(const AExisting, AValue: string): string;
begin
  if AValue = '' then
    Exit(AExisting);
  if AExisting = '' then
    Exit(AValue);
  Result := AExisting + AnalysisContextPathSeparator + AValue;
end;

function ContainsPath(const AList, AValue: string): Boolean;
begin
  Result := (AList = AValue) or
    (Pos(AnalysisContextPathSeparator + AValue +
      AnalysisContextPathSeparator,
      AnalysisContextPathSeparator + AList +
      AnalysisContextPathSeparator) > 0);
end;

class function TTyAnalysisContextBuilder.FromProject(AProject: TTyProject;
  const AToolchain: TFpcToolchain;
  const ABuildMode: string): TTyAnalysisContext;
begin
  Result := FromProject(AProject, AToolchain, ABuildMode, '', '');
end;

class function TTyAnalysisContextBuilder.FromProject(AProject: TTyProject;
  const AToolchain: TFpcToolchain;
  const ABuildMode, AFpcSourceDirectory,
  ALazarusDirectory: string): TTyAnalysisContext;
var
  Directory: string;
  Index: Integer;
begin
  Result.ProjectPath := '';
  Result.ProjectRoot := '';
  Result.CompilerPath := AToolchain.Executable;
  Result.CompilerVersion := AToolchain.Version;
  Result.TargetCpu := AToolchain.TargetCpu;
  Result.TargetOs := AToolchain.TargetOs;
  Result.BuildMode := ABuildMode;
  Result.UnitPaths := '';
  Result.IncludePaths := '';
  Result.Defines := '';
  Result.SourceDirectories := '';
  Result.FpcSourceDirectory := AFpcSourceDirectory;
  Result.LazarusDirectory := ALazarusDirectory;
  if not Assigned(AProject) then
    Exit;

  Result.ProjectPath := AProject.Path;
  Result.ProjectRoot := AProject.Root;
  Result.UnitPaths := AProject.Root;
  Result.IncludePaths := AProject.Root;

  for Index := 0 to AProject.UnitPathCount - 1 do
    Result.UnitPaths := JoinedWith(Result.UnitPaths,
      AProject.UnitPaths[Index]);
  for Index := 0 to AProject.IncludePathCount - 1 do
    Result.IncludePaths := JoinedWith(Result.IncludePaths,
      AProject.IncludePaths[Index]);
  for Index := 0 to AProject.DefineCount - 1 do
    Result.Defines := JoinedWith(Result.Defines, AProject.Defines[Index]);

  for Index := 0 to AProject.UnitCount - 1 do
  begin
    Directory := ExcludeTrailingPathDelimiter(
      ExtractFilePath(AProject.Units[Index].Path));
    if Directory = '' then
      Continue;
    if not ContainsPath(Result.SourceDirectories, Directory) then
      Result.SourceDirectories := JoinedWith(Result.SourceDirectories,
        Directory);
  end;
end;

class function TTyAnalysisContextBuilder.FromProjectWithContext(
  AProject: TTyProject; const AToolchain: TFpcToolchain;
  const ABuildContext: TTyBuildContext; AGraph: TTyWorkspaceGraph;
  const AFpcSourceDirectory,
  ALazarusDirectory: string): TTyAnalysisContext;
var
  Index: Integer;
  Package: TTyPackage;
begin
  Result := FromProject(AProject, AToolchain,
    ABuildContext.ConfigurationName, AFpcSourceDirectory,
    ALazarusDirectory);
  Result.ToolchainFingerprint := ABuildContext.ToolchainFingerprint;
  if ABuildContext.Target.TargetCpu <> '' then
    Result.TargetCpu := ABuildContext.Target.TargetCpu;
  if ABuildContext.Target.TargetOs <> '' then
    Result.TargetOs := ABuildContext.Target.TargetOs;
  if not Assigned(AGraph) or not Assigned(AProject) then
    Exit;
  for Index := 0 to AProject.PackageCount - 1 do
  begin
    Package := AGraph.FindPackage(AProject.Packages[Index]);
    if not Assigned(Package) then
      Continue;
    if not ContainsPath(Result.SourceDirectories, Package.Root) then
      Result.SourceDirectories := JoinedWith(Result.SourceDirectories,
        Package.Root);
  end;
end;

end.
