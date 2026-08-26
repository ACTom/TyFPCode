unit tyfpcode.lang.context;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils, tyfpcode.core.project, tyfpcode.core.toolchain;

const
  AnalysisContextPathSeparator = ';';
  AnalysisContextNeedsCompiler =
    'No FPC compiler is bound, so Pascal analysis cannot be configured.';
  AnalysisContextNeedsProject =
    'No project is open, so Pascal analysis has no search paths or defines.';
  AnalysisContextNeedsRoot =
    'The project directory no longer exists: ';

type
  TTyAnalysisContext = record
    ProjectPath: string;
    ProjectRoot: string;
    CompilerPath: string;
    CompilerVersion: string;
    TargetCpu: string;
    TargetOs: string;
    BuildMode: string;
    UnitPaths: string;
    IncludePaths: string;
    Defines: string;
    SourceDirectories: string;
    function Identity: string;
    function IsComplete(out AReason: string): Boolean;
  end;

  TTyAnalysisContextBuilder = class
  public
    class function FromProject(AProject: TTyProject;
      const AToolchain: TFpcToolchain;
      const ABuildMode: string): TTyAnalysisContext; static;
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

function TTyAnalysisContext.Identity: string;
begin
  Result := LowerCase(ProjectPath) + '|' + LowerCase(CompilerPath) + '|' +
    CompilerVersion + '|' + TargetCpu + '-' + TargetOs + '|' + BuildMode +
    '|' + LowerCase(UnitPaths) + '|' + LowerCase(IncludePaths) + '|' +
    Defines;
end;

function TTyAnalysisContext.IsComplete(out AReason: string): Boolean;
begin
  AReason := '';
  if CompilerPath = '' then
  begin
    AReason := AnalysisContextNeedsCompiler;
    Exit(False);
  end;
  if ProjectPath = '' then
  begin
    AReason := AnalysisContextNeedsProject;
    Exit(False);
  end;
  if not DirectoryExists(ProjectRoot) then
  begin
    AReason := AnalysisContextNeedsRoot + ProjectRoot;
    Exit(False);
  end;
  Result := True;
end;

class function TTyAnalysisContextBuilder.FromProject(AProject: TTyProject;
  const AToolchain: TFpcToolchain;
  const ABuildMode: string): TTyAnalysisContext;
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

end.
