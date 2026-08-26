unit tyfpcode.build.directfpc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TBuildIntent = (biBuild, biRebuild);

  TBuildPlan = record
    ProcessSpec: TProcessSpec;
    ArtifactPath: string;
    UnitOutputPath: string;
    DisplayCommand: string;
  end;

  TDirectFpcBuildPlanner = class
  public
    class function Plan(const ACompilerPath, ASourcePath,
      AArtifactDirectory, AUnitOutputDirectory: string;
      AIntent: TBuildIntent): TBuildPlan; static;
  end;

implementation

const
  {$IFDEF WINDOWS}
  ArtifactExtension = '.exe';
  {$ELSE}
  ArtifactExtension = '';
  {$ENDIF}

procedure AppendArgument(var AArguments: TProcessArguments;
  const AValue: string);
begin
  SetLength(AArguments, Length(AArguments) + 1);
  AArguments[High(AArguments)] := AValue;
end;

function NormalizedDirectory(const APath: string): string;
begin
  Result := ExcludeTrailingPathDelimiter(ExpandFileName(APath));
end;

class function TDirectFpcBuildPlanner.Plan(const ACompilerPath, ASourcePath,
  AArtifactDirectory, AUnitOutputDirectory: string;
  AIntent: TBuildIntent): TBuildPlan;
var
  ArtifactDirectory, SourcePath, UnitOutputDirectory: string;
begin
  SourcePath := ExpandFileName(ASourcePath);
  ArtifactDirectory := NormalizedDirectory(AArtifactDirectory);
  UnitOutputDirectory := NormalizedDirectory(AUnitOutputDirectory);

  Result.ProcessSpec.Executable := ExpandFileName(ACompilerPath);
  SetLength(Result.ProcessSpec.Arguments, 0);
  if AIntent = biRebuild then
    AppendArgument(Result.ProcessSpec.Arguments, '-B');
  AppendArgument(Result.ProcessSpec.Arguments, '-FE' + ArtifactDirectory);
  AppendArgument(Result.ProcessSpec.Arguments, '-FU' + UnitOutputDirectory);
  AppendArgument(Result.ProcessSpec.Arguments, SourcePath);
  Result.ProcessSpec.WorkingDirectory := ExtractFileDir(SourcePath);
  Result.ProcessSpec.MaxBufferedBytes := 0;
  Result.ProcessSpec.KeepInputOpen := False;

  Result.ArtifactPath := IncludeTrailingPathDelimiter(ArtifactDirectory) +
    ChangeFileExt(ExtractFileName(SourcePath), ArtifactExtension);
  Result.UnitOutputPath := UnitOutputDirectory;
  Result.DisplayCommand := FormatProcessCommand(Result.ProcessSpec);
end;

end.
