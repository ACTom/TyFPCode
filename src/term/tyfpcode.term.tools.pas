unit tyfpcode.term.tools;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.term.task;

const
  ToolDetachedDisclaimerText =
    'This external tool runs detached: TyFPCode does not own its ' +
    'lifetime or its output, and it offers no Stop button. Only your ' +
    'explicit run action started it; opening a workspace never runs tools.';
  ToolUnknownPrefix = 'The external tool is not declared: ';

type
  TTyExternalTool = record
    Name: string;
    Title: string;
    Icon: string;
    Origin: TTyTaskOrigin;
    ContextExpression: string;
    InputPolicy: string;
    OutputPolicy: string;
    PresentationPolicy: string;
    Placement: string;
    TrustRequirement: string;
    Executable: string;
    Arguments: TProcessArguments;
    WorkingDirectory: string;
    Environment: TTyTaskEnvironmentArray;
    Detached: Boolean;
  end;

  TTyExternalToolArray = array of TTyExternalTool;

  TTyToolRun = class
  private
    FRun: TTyTaskRun;
    FTool: TTyExternalTool;
    function GetCanStop: Boolean;
    function GetDiagnostics: TTyTaskDiagnosticArray;
    function GetDisclaimer: string;
    function GetExitCode: Integer;
    function GetExitObserved: Boolean;
    function GetRunning: Boolean;
    function GetTranscript: UTF8String;
  public
    constructor Create(AFactory: ITyProcessFactory;
      const ATool: TTyExternalTool);
    destructor Destroy; override;
    function Start(out AError: string): Boolean;
    procedure Poll;
    function RequestStop: Boolean;
    property CanStop: Boolean read GetCanStop;
    property Diagnostics: TTyTaskDiagnosticArray read GetDiagnostics;
    property Disclaimer: string read GetDisclaimer;
    property ExitCode: Integer read GetExitCode;
    property ExitObserved: Boolean read GetExitObserved;
    property Running: Boolean read GetRunning;
    property Tool: TTyExternalTool read FTool;
    property Transcript: UTF8String read GetTranscript;
  end;

function ToolAsTask(const ATool: TTyExternalTool): TTyTask;

implementation

function ToolAsTask(const ATool: TTyExternalTool): TTyTask;
begin
  Result := Default(TTyTask);
  Result.Name := ATool.Name;
  Result.Origin := ATool.Origin;
  Result.Executable := ATool.Executable;
  Result.Arguments := ATool.Arguments;
  Result.WorkingDirectory := ATool.WorkingDirectory;
  Result.Environment := ATool.Environment;
end;

constructor TTyToolRun.Create(AFactory: ITyProcessFactory;
  const ATool: TTyExternalTool);
begin
  inherited Create;
  FTool := ATool;
  FRun := TTyTaskRun.Create(AFactory, ToolAsTask(ATool));
end;

destructor TTyToolRun.Destroy;
begin
  FRun.Free;
  inherited Destroy;
end;

function TTyToolRun.GetCanStop: Boolean;
begin
  Result := not FTool.Detached;
end;

function TTyToolRun.GetDiagnostics: TTyTaskDiagnosticArray;
begin
  Result := FRun.Diagnostics;
  if FTool.Detached then
    Result := nil;
end;

function TTyToolRun.GetDisclaimer: string;
begin
  if FTool.Detached then
    Result := ToolDetachedDisclaimerText
  else
    Result := '';
end;

function TTyToolRun.GetExitCode: Integer;
begin
  Result := FRun.ExitCode;
end;

function TTyToolRun.GetExitObserved: Boolean;
begin
  Result := FRun.ExitObserved;
end;

function TTyToolRun.GetRunning: Boolean;
begin
  Result := FRun.Running;
end;

function TTyToolRun.GetTranscript: UTF8String;
begin
  if FTool.Detached then
    Result := ''
  else
    Result := FRun.Transcript;
end;

function TTyToolRun.Start(out AError: string): Boolean;
begin
  Result := FRun.Start(AError);
end;

procedure TTyToolRun.Poll;
begin
  FRun.Poll;
end;

function TTyToolRun.RequestStop: Boolean;
begin
  if FTool.Detached then
    Exit(False);
  FRun.RequestStop;
  Result := True;
end;

end.
