unit tyfpcode.build.lazbuild;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.build.directfpc, tyfpcode.core.buildcontext,
  tyfpcode.core.project;

const
  {$IFDEF WINDOWS}
  LazBuildArtifactExtension = '.exe';
  {$ELSE}
  LazBuildArtifactExtension = '';
  {$ENDIF}

type
  TLazBuildPlanner = class
  public
    class function Plan(const ALazBuildPath: string; AProject: TTyProject;
      const ABuildModeName, APrimaryConfigPath: string;
      AIntent: TBuildIntent): TBuildPlan; static;
    class function PlanWithContext(const ALazBuildPath: string;
      AProject: TTyProject; const AContext: TTyBuildContext;
      const APrimaryConfigPath: string;
      AIntent: TBuildIntent): TBuildPlan; static;
  end;

implementation

uses
  tyfpcode.core.process;

procedure AppendArgument(var AArguments: TProcessArguments;
  const AValue: string);
begin
  SetLength(AArguments, Length(AArguments) + 1);
  AArguments[High(AArguments)] := AValue;
end;

class function TLazBuildPlanner.Plan(const ALazBuildPath: string;
  AProject: TTyProject; const ABuildModeName, APrimaryConfigPath: string;
  AIntent: TBuildIntent): TBuildPlan;
var
  Target: string;
begin
  Result.ProcessSpec.Executable := ALazBuildPath;
  SetLength(Result.ProcessSpec.Arguments, 0);
  if APrimaryConfigPath <> '' then
    AppendArgument(Result.ProcessSpec.Arguments,
      '--pcp=' + APrimaryConfigPath);
  AppendArgument(Result.ProcessSpec.Arguments, '--bm=' + ABuildModeName);
  if AIntent = biRebuild then
    AppendArgument(Result.ProcessSpec.Arguments, '-B');
  AppendArgument(Result.ProcessSpec.Arguments, AProject.Path);
  Result.ProcessSpec.WorkingDirectory := AProject.Root;
  Result.ProcessSpec.MaxBufferedBytes := 0;
  Result.ProcessSpec.KeepInputOpen := False;

  Target := AProject.TargetPathForMode(ABuildModeName);
  if Target = '' then
    Result.ArtifactPath := ''
  else
    Result.ArtifactPath := ChangeFileExt(Target, LazBuildArtifactExtension);
  Result.UnitOutputPath := '';
  Result.DisplayCommand := FormatProcessCommand(Result.ProcessSpec);
end;

class function TLazBuildPlanner.PlanWithContext(const ALazBuildPath: string;
  AProject: TTyProject; const AContext: TTyBuildContext;
  const APrimaryConfigPath: string; AIntent: TBuildIntent): TBuildPlan;
begin
  Result := Plan(ALazBuildPath, AProject, AContext.ConfigurationName,
    APrimaryConfigPath, AIntent);
end;

end.
