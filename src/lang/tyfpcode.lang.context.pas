unit tyfpcode.lang.context;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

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
    FpcSourceDirectory: string;
    LazarusDirectory: string;
    ToolchainFingerprint: string;
    function Identity: string;
    function IsComplete(out AReason: string): Boolean;
  end;

implementation

function TTyAnalysisContext.Identity: string;
begin
  Result := LowerCase(ProjectPath) + '|' + LowerCase(CompilerPath) + '|' +
    CompilerVersion + '|' + TargetCpu + '-' + TargetOs + '|' + BuildMode +
    '|' + LowerCase(UnitPaths) + '|' + LowerCase(IncludePaths) + '|' +
    Defines + '|' + LowerCase(FpcSourceDirectory) + '|' +
    LowerCase(LazarusDirectory) + '|' + ToolchainFingerprint;
end;

function TTyAnalysisContext.IsComplete(out AReason: string): Boolean;
begin
  AReason := '';
  if CompilerPath = '' then
  begin
    AReason := AnalysisContextNeedsCompiler;
    Exit(False);
  end;
  if (ProjectPath = '') and (ProjectRoot = '') then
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

end.
