unit tyfpcode.run.local;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.core.project;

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
    class function PlanProject(const AArtifactPath, AProjectPath: string;
      const ARun: TTyProjectRun): TRunPlan; static;
  end;

function SplitParameters(const AText: string): TStringArray;

implementation

function SplitParameters(const AText: string): TStringArray;
var
  Index: Integer;
  Open, Started: Boolean;
  Word: string;
begin
  Result := nil;
  Word := '';
  Open := False;
  Started := False;
  for Index := 1 to Length(AText) do
    if AText[Index] = '"' then
    begin
      Open := not Open;
      Started := True;
    end
    else if (AText[Index] in [' ', #9, #10, #13]) and not Open then
    begin
      if Started then
        Result := Concat(Result, [Word]);
      Word := '';
      Started := False;
    end
    else
    begin
      Word := Word + AText[Index];
      Started := True;
    end;
  if Started then
    Result := Concat(Result, [Word]);
end;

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

class function TLocalRunPlanner.PlanProject(const AArtifactPath,
  AProjectPath: string; const ARun: TTyProjectRun): TRunPlan;
var
  Arguments: TStringArray;
  Index, Mark: Integer;
  Line, Root, WorkingFolder, Started: string;

  function Told(const AText: string): string;
  begin
    Result := StringReplace(AText, '$(ProjPath)',
      ExcludeTrailingPathDelimiter(Root), [rfReplaceAll, rfIgnoreCase]);
    Result := StringReplace(Result, '$(ProjFile)', AProjectPath,
      [rfReplaceAll, rfIgnoreCase]);
    Result := StringReplace(Result, '$(TargetFile)', AArtifactPath,
      [rfReplaceAll, rfIgnoreCase]);
  end;

  function InProject(const APath: string): string;
  begin
    Result := Told(APath);
    if (ExtractFileDrive(Result) = '') and
      not ((Result <> '') and (Result[1] in AllowDirectorySeparators)) then
      Result := Root + Result;
  end;

begin
  Root := ExtractFilePath(ExpandFileName(AProjectPath));
  Started := AArtifactPath;
  if ARun.HostProgram <> '' then
    Started := InProject(ARun.HostProgram);
  WorkingFolder := Root;
  if ARun.WorkingFolder <> '' then
    WorkingFolder := InProject(ARun.WorkingFolder);
  Arguments := SplitParameters(ARun.Parameters);
  for Index := 0 to High(Arguments) do
    Arguments[Index] := Told(Arguments[Index]);
  Result := PlanCommand(Started, Arguments, WorkingFolder);
  for Index := 0 to High(ARun.Environment) do
  begin
    Line := ARun.Environment[Index];
    Mark := Pos('=', Line);
    if Mark < 2 then
      Continue;
    SetLength(Result.ProcessSpec.Environment,
      Length(Result.ProcessSpec.Environment) + 1);
    with Result.ProcessSpec.Environment[
      High(Result.ProcessSpec.Environment)] do
    begin
      Name := Copy(Line, 1, Mark - 1);
      Value := Told(Copy(Line, Mark + 1, Length(Line)));
    end;
  end;
end;

end.
