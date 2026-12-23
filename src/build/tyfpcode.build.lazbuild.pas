unit tyfpcode.build.lazbuild;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.build.directfpc, tyfpcode.core.buildcontext,
  tyfpcode.build.platforms, tyfpcode.core.project;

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
    class function PlanOn(const ALazBuildPath: string;
      AProject: TTyProject; const ABuildModeName, APrimaryConfigPath: string;
      AIntent: TBuildIntent; const APlatform: TTyPlatform;
      AChosen: Boolean): TBuildPlan; static;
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
  Host: TTyPlatform;
begin
  Host.Cpu := {$I %FPCTARGETCPU%};
  Host.Os := {$I %FPCTARGETOS%};
  Host.Os := LowerCase(Host.Os);
  Host.Compiler := '';
  Result := PlanOn(ALazBuildPath, AProject, ABuildModeName,
    APrimaryConfigPath, AIntent, Host, False);
end;

class function TLazBuildPlanner.PlanOn(const ALazBuildPath: string;
  AProject: TTyProject; const ABuildModeName, APrimaryConfigPath: string;
  AIntent: TBuildIntent; const APlatform: TTyPlatform;
  AChosen: Boolean): TBuildPlan;
var
  Cpu, Os: string;
  Output: TTyProjectOutput;
begin
  Result.ProcessSpec.Executable := ALazBuildPath;
  SetLength(Result.ProcessSpec.Arguments, 0);
  if APrimaryConfigPath <> '' then
    AppendArgument(Result.ProcessSpec.Arguments,
      '--pcp=' + APrimaryConfigPath);
  AppendArgument(Result.ProcessSpec.Arguments, '--bm=' + ABuildModeName);
  if AIntent = biRebuild then
    AppendArgument(Result.ProcessSpec.Arguments, '-B');
  if AChosen then
  begin
    AppendArgument(Result.ProcessSpec.Arguments, '--os=' + APlatform.Os);
    AppendArgument(Result.ProcessSpec.Arguments, '--cpu=' + APlatform.Cpu);
    if SameText(APlatform.Os, 'darwin') then
      AppendArgument(Result.ProcessSpec.Arguments, '--ws=cocoa');
    if APlatform.Compiler <> '' then
      AppendArgument(Result.ProcessSpec.Arguments, '--compiler=' +
        APlatform.Compiler);
  end;
  AppendArgument(Result.ProcessSpec.Arguments, AProject.Path);
  Result.ProcessSpec.WorkingDirectory := AProject.Root;
  Result.ProcessSpec.MaxBufferedBytes := 0;
  Result.ProcessSpec.KeepInputOpen := False;

  Output := AProject.OutputFor(ABuildModeName);
  Cpu := APlatform.Cpu;
  Os := APlatform.Os;
  if not AChosen and (Output.Cpu <> '') then
    Cpu := Output.Cpu;
  if not AChosen and (Output.Os <> '') then
    Os := Output.Os;
  Result.ArtifactPath := FillBuildMacros(Output.TargetPath, ABuildModeName,
    Cpu, Os);
  if (Result.ArtifactPath <> '') and not Output.KeepsName then
    Result.ArtifactPath := ProgramFileName(Result.ArtifactPath, Os,
      Output.IsLibrary);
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
