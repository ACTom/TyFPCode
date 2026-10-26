unit tyfpcode.run.local;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TRunPlan = record
    ProcessSpec: TProcessSpec;
    DisplayCommand: string;
  end;

  TLocalRunPlanner = class
  public
    class function Plan(const AArtifactPath,
      ASourceDirectory: string): TRunPlan; static;
    class function PlanCommand(const AExecutable: string;
      const AArguments: array of string;
      const AWorkingDirectory: string): TRunPlan; static;
  end;

implementation

class function TLocalRunPlanner.Plan(const AArtifactPath,
  ASourceDirectory: string): TRunPlan;
begin
  Result.ProcessSpec.Executable := ExpandFileName(AArtifactPath);
  SetLength(Result.ProcessSpec.Arguments, 0);
  Result.ProcessSpec.WorkingDirectory :=
    ExcludeTrailingPathDelimiter(ExpandFileName(ASourceDirectory));
  Result.ProcessSpec.MaxBufferedBytes := 0;
  Result.ProcessSpec.KeepInputOpen := False;
  Result.DisplayCommand := FormatProcessCommand(Result.ProcessSpec);
end;

class function TLocalRunPlanner.PlanCommand(const AExecutable: string;
  const AArguments: array of string;
  const AWorkingDirectory: string): TRunPlan;
var
  Index: Integer;
begin
  Result.ProcessSpec.Executable := ExpandFileName(AExecutable);
  SetLength(Result.ProcessSpec.Arguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    Result.ProcessSpec.Arguments[Index] := AArguments[Index];
  Result.ProcessSpec.WorkingDirectory :=
    ExcludeTrailingPathDelimiter(ExpandFileName(AWorkingDirectory));
  Result.ProcessSpec.MaxBufferedBytes := 0;
  Result.ProcessSpec.KeepInputOpen := False;
  Result.DisplayCommand := FormatProcessCommand(Result.ProcessSpec);
end;

end.
