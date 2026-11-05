unit tyfpcode.term.store;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.term.task, tyfpcode.term.tools;

const
  TasksFileName = 'tasks.json';
  TasksSchema = 1;

type
  TTyTaskSecret = record
    TaskName: string;
    Name: string;
    Value: string;
  end;

  TTyTaskStore = class
  private
    FBuildHooks: TTyBuildHooks;
    FDebugHooks: TTyDebugHooks;
    FDeployHooks: TTyDeployHooks;
    FExternalTools: TTyExternalToolArray;
    FLaunchHooks: TTyLaunchHooks;
    FPath: string;
    FSecrets: array of TTyTaskSecret;
    FTasks: TTyTaskArray;
    function GetBuildHooks: TTyBuildHooks;
    function GetDebugHooks: TTyDebugHooks;
    function GetDeployHooks: TTyDeployHooks;
    function GetExternalTool(AIndex: Integer): TTyExternalTool;
    function GetExternalToolCount: Integer;
    function GetLaunchHooks: TTyLaunchHooks;
    function GetCount: Integer;
    function GetSecretCount: Integer;
    function GetTask(AIndex: Integer): TTyTask;
    procedure SetBuildHooks(const AHooks: TTyBuildHooks);
    procedure SetDebugHooks(const AHooks: TTyDebugHooks);
    procedure SetDeployHooks(const AHooks: TTyDeployHooks);
    procedure SetLaunchHooks(const AHooks: TTyLaunchHooks);
  public
    constructor Create(const ASidecarPath: string);
    procedure Add(const ATask: TTyTask);
    procedure AddExternalTool(const ATool: TTyExternalTool);
    procedure Clear;
    function Find(const AName: string): Integer;
    function Load(out AErrorReason: string): Boolean;
    function Redefine(const ATask: TTyTask): Boolean;
    function Save(out AErrorReason: string): Boolean;
    function TryFind(const AName: string; out ATask: TTyTask): Boolean;
    function TaskWithSecrets(const AName: string;
      out ATask: TTyTask): Boolean;
    procedure SetSecret(const ATaskName, AName, AValue: string);
    function TryGetSecret(const ATaskName, AName: string;
      out AValue: string): Boolean;
    property BuildHooks: TTyBuildHooks read GetBuildHooks write SetBuildHooks;
    property DebugHooks: TTyDebugHooks read GetDebugHooks write SetDebugHooks;
    property DeployHooks: TTyDeployHooks read GetDeployHooks
      write SetDeployHooks;
    property LaunchHooks: TTyLaunchHooks read GetLaunchHooks write SetLaunchHooks;
    property Count: Integer read GetCount;
    property ExternalToolCount: Integer read GetExternalToolCount;
    property ExternalTools[AIndex: Integer]: TTyExternalTool
      read GetExternalTool;
    property Path: string read FPath;
    property SecretCount: Integer read GetSecretCount;
    property Tasks[AIndex: Integer]: TTyTask read GetTask; default;
  end;

function TaskSidecarPath(const AWorkspaceRoot: string): string;

implementation

uses
  fpjson, jsonparser;

const
  SidecarReadFailurePrefix = 'The tasks document could not be read: ';
  SidecarWriteFailurePrefix = 'The tasks document could not be written: ';

function TaskSidecarPath(const AWorkspaceRoot: string): string;
begin
  Result := IncludeTrailingPathDelimiter(AWorkspaceRoot) + '.tyfpcode' +
    PathDelim + TasksFileName;
end;

constructor TTyTaskStore.Create(const ASidecarPath: string);
begin
  inherited Create;
  FPath := ASidecarPath;
end;

function TTyTaskStore.GetBuildHooks: TTyBuildHooks;
begin
  Result := FBuildHooks;
end;

procedure TTyTaskStore.SetBuildHooks(const AHooks: TTyBuildHooks);
begin
  FBuildHooks := AHooks;
end;

function TTyTaskStore.GetDeployHooks: TTyDeployHooks;
begin
  Result := FDeployHooks;
end;

function TTyTaskStore.GetDebugHooks: TTyDebugHooks;
begin
  Result := FDebugHooks;
end;

procedure TTyTaskStore.SetDebugHooks(const AHooks: TTyDebugHooks);
begin
  FDebugHooks := AHooks;
end;

procedure TTyTaskStore.SetDeployHooks(const AHooks: TTyDeployHooks);
begin
  FDeployHooks := AHooks;
end;

function TTyTaskStore.GetLaunchHooks: TTyLaunchHooks;
begin
  Result := FLaunchHooks;
end;

procedure TTyTaskStore.SetLaunchHooks(const AHooks: TTyLaunchHooks);
begin
  FLaunchHooks := AHooks;
end;

function TTyTaskStore.GetCount: Integer;
begin
  Result := Length(FTasks);
end;

function TTyTaskStore.GetExternalToolCount: Integer;
begin
  Result := Length(FExternalTools);
end;

function TTyTaskStore.GetExternalTool(AIndex: Integer): TTyExternalTool;
begin
  Result := FExternalTools[AIndex];
end;

function TTyTaskStore.GetSecretCount: Integer;
begin
  Result := Length(FSecrets);
end;

function TTyTaskStore.GetTask(AIndex: Integer): TTyTask;
begin
  Result := FTasks[AIndex];
end;

procedure TTyTaskStore.Add(const ATask: TTyTask);
begin
  SetLength(FTasks, Length(FTasks) + 1);
  FTasks[High(FTasks)] := ATask;
end;

function TTyTaskStore.Redefine(const ATask: TTyTask): Boolean;
var
  Index: Integer;
begin
  Index := Find(ATask.Name);
  Result := Index >= 0;
  if Result then
    FTasks[Index] := ATask;
end;

procedure TTyTaskStore.AddExternalTool(const ATool: TTyExternalTool);
begin
  SetLength(FExternalTools, Length(FExternalTools) + 1);
  FExternalTools[High(FExternalTools)] := ATool;
end;

procedure TTyTaskStore.Clear;
begin
  SetLength(FTasks, 0);
  SetLength(FExternalTools, 0);
  FBuildHooks := Default(TTyBuildHooks);
  FDebugHooks := Default(TTyDebugHooks);
  FDeployHooks := Default(TTyDeployHooks);
  FLaunchHooks := Default(TTyLaunchHooks);
end;

function TTyTaskStore.Find(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTasks) do
    if SameText(FTasks[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyTaskStore.TryFind(const AName: string;
  out ATask: TTyTask): Boolean;
var
  Index: Integer;
begin
  Index := Find(AName);
  Result := Index >= 0;
  if Result then
    ATask := FTasks[Index]
  else
    ATask := Default(TTyTask);
end;

procedure TTyTaskStore.SetSecret(const ATaskName, AName,
  AValue: string);
var
  Index: Integer;
begin
  for Index := 0 to High(FSecrets) do
    if SameText(FSecrets[Index].TaskName, ATaskName) and
      (FSecrets[Index].Name = AName) then
    begin
      FSecrets[Index].Value := AValue;
      Exit;
    end;
  SetLength(FSecrets, Length(FSecrets) + 1);
  FSecrets[High(FSecrets)].TaskName := ATaskName;
  FSecrets[High(FSecrets)].Name := AName;
  FSecrets[High(FSecrets)].Value := AValue;
end;

function TTyTaskStore.TryGetSecret(const ATaskName, AName: string;
  out AValue: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FSecrets) do
    if SameText(FSecrets[Index].TaskName, ATaskName) and
      (FSecrets[Index].Name = AName) then
    begin
      AValue := FSecrets[Index].Value;
      Exit(True);
    end;
  AValue := '';
  Result := False;
end;

function TTyTaskStore.TaskWithSecrets(const AName: string;
  out ATask: TTyTask): Boolean;
var
  Index: Integer;
begin
  Result := TryFind(AName, ATask);
  if not Result then
    Exit;
  for Index := 0 to High(FSecrets) do
    if SameText(FSecrets[Index].TaskName, AName) then
    begin
      SetLength(ATask.Environment, Length(ATask.Environment) + 1);
      ATask.Environment[High(ATask.Environment)].Name :=
        FSecrets[Index].Name;
      ATask.Environment[High(ATask.Environment)].Value :=
        FSecrets[Index].Value;
      ATask.Environment[High(ATask.Environment)].Secret := True;
    end;
end;

function ReadSidecarText(const APath: string): string;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure WriteSidecarText(const APath, AText: string);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(AText) > 0 then
      Stream.WriteBuffer(AText[1], Length(AText));
  finally
    Stream.Free;
  end;
end;

function JsonString(ADocument: TJSONObject; const AKey: string): string;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  if Assigned(Found) and (Found.JSONType = jtString) then
    Result := Found.AsString
  else
    Result := '';
end;

function JsonBound(ADocument: TJSONObject; const AKey: string): Integer;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  if Assigned(Found) and (Found.JSONType = jtNumber) then
    Result := Found.AsInteger
  else
    Result := 0;
end;

function JsonFlag(ADocument: TJSONObject; const AKey: string): Boolean;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  Result := Assigned(Found) and (Found.JSONType = jtBoolean) and
    Found.AsBoolean;
end;

function TaskToJson(const ATask: TTyTask): TJSONObject;
var
  Entry: TJSONObject;
  Index: Integer;
  Inputs: TJSONArray;
  List: TJSONArray;
  OptionAt: Integer;
begin
  Result := TJSONObject.Create;
  Result.Add('name', ATask.Name);
  Result.Add('label', ATask.LabelText);
  Result.Add('origin', TaskOriginName(ATask.Origin));
  Result.Add('group', ATask.Group);
  Result.Add('defaultInGroup', ATask.DefaultInGroup);
  Result.Add('description', ATask.Description);
  Result.Add('contextExpression', ATask.ContextExpression);
  Result.Add('executable', ATask.Executable);
  List := TJSONArray.Create;
  for Index := 0 to High(ATask.Arguments) do
    List.Add(ATask.Arguments[Index]);
  Result.Add('arguments', List);
  Result.Add('shellLine', ATask.ShellLine);
  Result.Add('command', ATask.Command);
  Result.Add('workingDirectory', ATask.WorkingDirectory);
  Result.Add('targetId', ATask.TargetId);
  Result.Add('requiresPty', ATask.RequiresPty);
  Result.Add('closePolicy', ATask.ClosePolicy);
  Result.Add('detached', ATask.AllowDetached);
  List := TJSONArray.Create;
  for Index := 0 to High(ATask.Environment) do
  begin
    if ATask.Environment[Index].Secret then
      Continue;
    Entry := TJSONObject.Create;
    Entry.Add('name', ATask.Environment[Index].Name);
    Entry.Add('value', ATask.Environment[Index].Value);
    List.Add(Entry);
  end;
  Result.Add('environment', List);
  List := TJSONArray.Create;
  for Index := 0 to High(ATask.Matchers) do
  begin
    Entry := TJSONObject.Create;
    Entry.Add('name', ATask.Matchers[Index].Name);
    Entry.Add('pattern', ATask.Matchers[Index].Pattern);
    Entry.Add('maxlines', ATask.Matchers[Index].MaxLines);
    List.Add(Entry);
  end;
  Result.Add('matchers', List);
  List := TJSONArray.Create;
  for Index := 0 to High(ATask.DependsOn) do
    List.Add(ATask.DependsOn[Index]);
  Result.Add('dependsOn', List);
  Result.Add('dependencyOrder', ATask.DependencyOrder);
  Result.Add('presentationPolicy', ATask.PresentationPolicy);
  Result.Add('cancellationPolicy', ATask.CancellationPolicy);
  Result.Add('restartPolicy', ATask.RestartPolicy);
  List := TJSONArray.Create;
  for Index := 0 to High(ATask.DeclaredResources) do
    List.Add(ATask.DeclaredResources[Index]);
  Result.Add('declaredResources', List);
  Inputs := TJSONArray.Create;
  for Index := 0 to High(ATask.Inputs) do
  begin
    Entry := TJSONObject.Create;
    Entry.Add('name', ATask.Inputs[Index].Name);
    Entry.Add('prompt', ATask.Inputs[Index].Prompt);
    Entry.Add('default', ATask.Inputs[Index].DefaultValue);
    Entry.Add('required', ATask.Inputs[Index].Required);
    case ATask.Inputs[Index].Kind of
      tikPassword:
        Entry.Add('kind', 'password');
      tikSingleChoice:
        Entry.Add('kind', 'choice');
      tikMultipleChoice:
        Entry.Add('kind', 'multichoice');
    else
      Entry.Add('kind', 'text');
    end;
    List := TJSONArray.Create;
    for OptionAt := 0 to High(ATask.Inputs[Index].Options) do
      List.Add(ATask.Inputs[Index].Options[OptionAt]);
    Entry.Add('options', List);
    Inputs.Add(Entry);
  end;
  Result.Add('inputs', Inputs);
  Result.Add('readiness', ATask.Readiness.Pattern);
  Result.Add('readinesstimeoutms', ATask.Readiness.TimeoutMs);
  Result.Add('readinessport', ATask.Readiness.Port);
  Result.Add('background', ATask.Background);
  Result.Add('alwaysRun', ATask.AlwaysRun);
  Result.Add('continueIndependent', ATask.ContinueIndependent);
  Result.Add('autoRun', ATask.AutoRun);
  Result.Add('runOnOpen', ATask.OnOpen);
  Result.Add('runOnSave', ATask.OnSave);
  Result.Add('saveDebounceMs', ATask.OnSaveBehavior.DebounceMs);
  case ATask.OnSaveBehavior.Reentry of
    torQueue:
      Result.Add('saveReentry', 'queue');
    torRestart:
      Result.Add('saveReentry', 'restart');
  else
    Result.Add('saveReentry', 'skip');
  end;
  Result.Add('saveMaxParallel', ATask.OnSaveBehavior.MaxParallel);
  Result.Add('saveMaxDurationMs', ATask.OnSaveBehavior.MaxDurationMs);
  Result.Add('saveCancelRunning', ATask.OnSaveBehavior.CancelRunning);
end;

function JsonToTask(AEntry: TJSONData; out ATask: TTyTask;
  out ADetail: string): Boolean;
var
  Arguments: TJSONData;
  Dependencies: TJSONData;
  Entry: TJSONObject;
  Environment: TJSONData;
  Index: Integer;
  Inputs: TJSONData;
  KindText: string;
  Matchers: TJSONData;
  Options: TJSONData;
  OptionAt: Integer;
  OriginText: string;
  Pair: TJSONObject;
  ReentryText: string;
begin
  Result := False;
  ADetail := 'a task entry is not an object';
  if not (AEntry is TJSONObject) then
    Exit;
  Entry := TJSONObject(AEntry);
  ATask := Default(TTyTask);
  ATask.Name := JsonString(Entry, 'name');
  ATask.LabelText := JsonString(Entry, 'label');
  OriginText := JsonString(Entry, 'origin');
  if OriginText = '' then
    ATask.Origin := ttoWorkspace
  else if SameText(OriginText, 'user') then
    ATask.Origin := ttoUser
  else if SameText(OriginText, 'workspace') then
    ATask.Origin := ttoWorkspace
  else if SameText(OriginText, 'extension') then
    ATask.Origin := ttoExtension
  else if SameText(OriginText, 'imported') then
    ATask.Origin := ttoImported
  else
  begin
    ADetail := 'unknown task origin: ' + OriginText;
    Exit;
  end;
  ATask.Group := JsonString(Entry, 'group');
  ATask.DefaultInGroup := JsonFlag(Entry, 'defaultInGroup');
  ATask.Description := JsonString(Entry, 'description');
  ATask.ContextExpression := JsonString(Entry, 'contextExpression');
  ATask.Executable := JsonString(Entry, 'executable');
  Arguments := Entry.Find('arguments');
  if Assigned(Arguments) and (Arguments.JSONType = jtArray) then
  begin
    SetLength(ATask.Arguments, TJSONArray(Arguments).Count);
    for Index := 0 to TJSONArray(Arguments).Count - 1 do
      if TJSONArray(Arguments).Items[Index].JSONType = jtString then
        ATask.Arguments[Index] :=
          TJSONArray(Arguments).Items[Index].AsString
      else
        ATask.Arguments[Index] := '';
  end;
  ATask.ShellLine := JsonString(Entry, 'shellLine');
  ATask.Command := JsonString(Entry, 'command');
  ATask.WorkingDirectory := JsonString(Entry, 'workingDirectory');
  ATask.TargetId := JsonString(Entry, 'targetId');
  ATask.RequiresPty := JsonFlag(Entry, 'requiresPty');
  ATask.ClosePolicy := JsonString(Entry, 'closePolicy');
  ATask.AllowDetached := JsonFlag(Entry, 'detached');
  Environment := Entry.Find('environment');
  if Assigned(Environment) and (Environment.JSONType = jtArray) then
  begin
    SetLength(ATask.Environment, TJSONArray(Environment).Count);
    for Index := 0 to TJSONArray(Environment).Count - 1 do
    begin
      ATask.Environment[Index].Name := '';
      ATask.Environment[Index].Value := '';
      ATask.Environment[Index].Secret := False;
      if TJSONArray(Environment).Items[Index] is TJSONObject then
      begin
        Pair := TJSONObject(TJSONArray(Environment).Items[Index]);
        ATask.Environment[Index].Name := JsonString(Pair, 'name');
        ATask.Environment[Index].Value := JsonString(Pair, 'value');
      end;
    end;
  end;
  Matchers := Entry.Find('matchers');
  if Assigned(Matchers) and (Matchers.JSONType = jtArray) then
  begin
    SetLength(ATask.Matchers, TJSONArray(Matchers).Count);
    for Index := 0 to TJSONArray(Matchers).Count - 1 do
    begin
      ATask.Matchers[Index].Name := '';
      ATask.Matchers[Index].Pattern := '';
      ATask.Matchers[Index].MaxLines := 0;
      if TJSONArray(Matchers).Items[Index] is TJSONObject then
      begin
        Pair := TJSONObject(TJSONArray(Matchers).Items[Index]);
        ATask.Matchers[Index].Name := JsonString(Pair, 'name');
        ATask.Matchers[Index].Pattern := JsonString(Pair, 'pattern');
        ATask.Matchers[Index].MaxLines := JsonBound(Pair, 'maxlines');
      end;
    end;
  end;
  Dependencies := Entry.Find('dependsOn');
  if Assigned(Dependencies) and (Dependencies.JSONType = jtArray) then
  begin
    SetLength(ATask.DependsOn, TJSONArray(Dependencies).Count);
    for Index := 0 to TJSONArray(Dependencies).Count - 1 do
      if TJSONArray(Dependencies).Items[Index].JSONType = jtString then
        ATask.DependsOn[Index] :=
          TJSONArray(Dependencies).Items[Index].AsString
      else
        ATask.DependsOn[Index] := '';
  end;
  ATask.DependencyOrder := JsonString(Entry, 'dependencyOrder');
  ATask.PresentationPolicy := JsonString(Entry, 'presentationPolicy');
  ATask.CancellationPolicy := JsonString(Entry, 'cancellationPolicy');
  ATask.RestartPolicy := JsonString(Entry, 'restartPolicy');
  Dependencies := Entry.Find('declaredResources');
  if Assigned(Dependencies) and (Dependencies.JSONType = jtArray) then
  begin
    SetLength(ATask.DeclaredResources, TJSONArray(Dependencies).Count);
    for Index := 0 to TJSONArray(Dependencies).Count - 1 do
      if TJSONArray(Dependencies).Items[Index].JSONType = jtString then
        ATask.DeclaredResources[Index] :=
          TJSONArray(Dependencies).Items[Index].AsString
      else
        ATask.DeclaredResources[Index] := '';
  end;
  ATask.Readiness.Pattern := JsonString(Entry, 'readiness');
  ATask.Readiness.TimeoutMs := Cardinal(JsonBound(Entry, 'readinesstimeoutms'));
  ATask.Readiness.Port := JsonBound(Entry, 'readinessport');
  ATask.Background := JsonFlag(Entry, 'background');
  ATask.AlwaysRun := JsonFlag(Entry, 'alwaysRun');
  ATask.ContinueIndependent := JsonFlag(Entry, 'continueIndependent');
  ATask.AutoRun := JsonFlag(Entry, 'autoRun');
  ATask.OnOpen := JsonFlag(Entry, 'runOnOpen');
  ATask.OnSave := JsonFlag(Entry, 'runOnSave');
  ATask.OnSaveBehavior.DebounceMs :=
    Cardinal(JsonBound(Entry, 'saveDebounceMs'));
  ReentryText := JsonString(Entry, 'saveReentry');
  if SameText(ReentryText, 'queue') then
    ATask.OnSaveBehavior.Reentry := torQueue
  else if SameText(ReentryText, 'restart') then
    ATask.OnSaveBehavior.Reentry := torRestart
  else
    ATask.OnSaveBehavior.Reentry := torSkip;
  ATask.OnSaveBehavior.MaxParallel := JsonBound(Entry, 'saveMaxParallel');
  ATask.OnSaveBehavior.MaxDurationMs :=
    Cardinal(JsonBound(Entry, 'saveMaxDurationMs'));
  ATask.OnSaveBehavior.CancelRunning :=
    JsonFlag(Entry, 'saveCancelRunning');
  Inputs := Entry.Find('inputs');
  if Assigned(Inputs) and (Inputs.JSONType = jtArray) then
  begin
    SetLength(ATask.Inputs, TJSONArray(Inputs).Count);
    for Index := 0 to TJSONArray(Inputs).Count - 1 do
    begin
      ATask.Inputs[Index] := Default(TTyTaskInput);
      ATask.Inputs[Index].Kind := tikText;
      if not (TJSONArray(Inputs).Items[Index] is TJSONObject) then
        Continue;
      Pair := TJSONObject(TJSONArray(Inputs).Items[Index]);
      ATask.Inputs[Index].Name := JsonString(Pair, 'name');
      ATask.Inputs[Index].Prompt := JsonString(Pair, 'prompt');
      ATask.Inputs[Index].DefaultValue := JsonString(Pair, 'default');
      ATask.Inputs[Index].Required := JsonFlag(Pair, 'required');
      KindText := JsonString(Pair, 'kind');
      if SameText(KindText, 'password') then
        ATask.Inputs[Index].Kind := tikPassword
      else if SameText(KindText, 'choice') then
        ATask.Inputs[Index].Kind := tikSingleChoice
      else if SameText(KindText, 'multichoice') then
        ATask.Inputs[Index].Kind := tikMultipleChoice;
      Options := Pair.Find('options');
      if Assigned(Options) and (Options.JSONType = jtArray) then
      begin
        SetLength(ATask.Inputs[Index].Options, TJSONArray(Options).Count);
        for OptionAt := 0 to TJSONArray(Options).Count - 1 do
          if TJSONArray(Options).Items[OptionAt].JSONType = jtString then
            ATask.Inputs[Index].Options[OptionAt] :=
              TJSONArray(Options).Items[OptionAt].AsString
          else
            ATask.Inputs[Index].Options[OptionAt] := '';
      end;
    end;
  end;
  Result := True;
end;

function ToolToJson(const ATool: TTyExternalTool): TJSONObject;
var
  Entry: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  Result := TJSONObject.Create;
  Result.Add('name', ATool.Name);
  Result.Add('title', ATool.Title);
  Result.Add('icon', ATool.Icon);
  Result.Add('origin', TaskOriginName(ATool.Origin));
  Result.Add('contextExpression', ATool.ContextExpression);
  Result.Add('inputPolicy', ATool.InputPolicy);
  Result.Add('outputPolicy', ATool.OutputPolicy);
  Result.Add('presentationPolicy', ATool.PresentationPolicy);
  Result.Add('placement', ATool.Placement);
  Result.Add('trustRequirement', ATool.TrustRequirement);
  Result.Add('executable', ATool.Executable);
  List := TJSONArray.Create;
  for Index := 0 to High(ATool.Arguments) do
    List.Add(ATool.Arguments[Index]);
  Result.Add('arguments', List);
  Result.Add('workingDirectory', ATool.WorkingDirectory);
  List := TJSONArray.Create;
  for Index := 0 to High(ATool.Environment) do
  begin
    Entry := TJSONObject.Create;
    Entry.Add('name', ATool.Environment[Index].Name);
    Entry.Add('value', ATool.Environment[Index].Value);
    List.Add(Entry);
  end;
  Result.Add('environment', List);
  Result.Add('detached', ATool.Detached);
end;

function JsonToExternalTool(AEntry: TJSONData;
  out ATool: TTyExternalTool; out ADetail: string): Boolean;
var
  Arguments: TJSONData;
  Entry: TJSONObject;
  Environment: TJSONData;
  Index: Integer;
  OriginText: string;
  Pair: TJSONObject;
begin
  Result := False;
  ADetail := 'an external tool entry is not an object';
  if not (AEntry is TJSONObject) then
    Exit;
  Entry := TJSONObject(AEntry);
  ATool := Default(TTyExternalTool);
  ATool.Name := JsonString(Entry, 'name');
  ATool.Title := JsonString(Entry, 'title');
  ATool.Icon := JsonString(Entry, 'icon');
  OriginText := JsonString(Entry, 'origin');
  if OriginText = '' then
    ATool.Origin := ttoUser
  else if SameText(OriginText, 'user') then
    ATool.Origin := ttoUser
  else if SameText(OriginText, 'workspace') then
    ATool.Origin := ttoWorkspace
  else if SameText(OriginText, 'extension') then
    ATool.Origin := ttoExtension
  else if SameText(OriginText, 'imported') then
    ATool.Origin := ttoImported
  else
  begin
    ADetail := 'unknown tool origin: ' + OriginText;
    Exit;
  end;
  ATool.ContextExpression := JsonString(Entry, 'contextExpression');
  ATool.InputPolicy := JsonString(Entry, 'inputPolicy');
  ATool.OutputPolicy := JsonString(Entry, 'outputPolicy');
  ATool.PresentationPolicy := JsonString(Entry, 'presentationPolicy');
  ATool.Placement := JsonString(Entry, 'placement');
  ATool.TrustRequirement := JsonString(Entry, 'trustRequirement');
  ATool.Executable := JsonString(Entry, 'executable');
  Arguments := Entry.Find('arguments');
  if Assigned(Arguments) and (Arguments.JSONType = jtArray) then
  begin
    SetLength(ATool.Arguments, TJSONArray(Arguments).Count);
    for Index := 0 to TJSONArray(Arguments).Count - 1 do
      if TJSONArray(Arguments).Items[Index].JSONType = jtString then
        ATool.Arguments[Index] :=
          TJSONArray(Arguments).Items[Index].AsString
      else
        ATool.Arguments[Index] := '';
  end;
  ATool.WorkingDirectory := JsonString(Entry, 'workingDirectory');
  Environment := Entry.Find('environment');
  if Assigned(Environment) and (Environment.JSONType = jtArray) then
  begin
    SetLength(ATool.Environment, TJSONArray(Environment).Count);
    for Index := 0 to TJSONArray(Environment).Count - 1 do
    begin
      ATool.Environment[Index].Name := '';
      ATool.Environment[Index].Value := '';
      ATool.Environment[Index].Secret := False;
      if TJSONArray(Environment).Items[Index] is TJSONObject then
      begin
        Pair := TJSONObject(TJSONArray(Environment).Items[Index]);
        ATool.Environment[Index].Name := JsonString(Pair, 'name');
        ATool.Environment[Index].Value := JsonString(Pair, 'value');
      end;
    end;
  end;
  ATool.Detached := JsonFlag(Entry, 'detached');
  Result := True;
end;

function TTyTaskStore.Load(out AErrorReason: string): Boolean;
var
  Detail: string;
  Document: TJSONData;
  Entry: TJSONData;
  Hooks: TJSONData;
  Index: Integer;
  Task: TTyTask;
  TaskList: TJSONData;
  Tool: TTyExternalTool;
  ToolList: TJSONData;
begin
  Clear;
  AErrorReason := '';
  Result := False;
  if not FileExists(FPath) then
    Exit(True);
  try
    Document := GetJSON(ReadSidecarText(FPath));
  except
    on E: Exception do
    begin
      AErrorReason := SidecarReadFailurePrefix + FPath + ' - ' + E.Message;
      Exit(False);
    end;
  end;
  try
    if not (Document is TJSONObject) then
    begin
      AErrorReason := SidecarReadFailurePrefix + FPath +
        ' - the document is not an object';
      Exit(False);
    end;
    TaskList := TJSONObject(Document).Find('tasks');
    if not Assigned(TaskList) then
      Exit(True);
    if not (TaskList is TJSONArray) then
    begin
      AErrorReason := SidecarReadFailurePrefix + FPath +
        ' - the tasks entry is not a list';
      Exit(False);
    end;
    Hooks := TJSONObject(Document).Find('buildHooks');
    if Assigned(Hooks) and (Hooks is TJSONObject) then
    begin
      FBuildHooks.PreBuildTask := JsonString(TJSONObject(Hooks), 'preBuildTask');
      FBuildHooks.PostBuildTask := JsonString(TJSONObject(Hooks), 'postBuildTask');
    end;
    Hooks := TJSONObject(Document).Find('launchHooks');
    if Assigned(Hooks) and (Hooks is TJSONObject) then
    begin
      FLaunchHooks.PreLaunchTask := JsonString(TJSONObject(Hooks), 'preLaunchTask');
      FLaunchHooks.PostRunTask := JsonString(TJSONObject(Hooks), 'postRunTask');
    end;
    Hooks := TJSONObject(Document).Find('deployHooks');
    if Assigned(Hooks) and (Hooks is TJSONObject) then
    begin
      FDeployHooks.PreDeployTask := JsonString(TJSONObject(Hooks), 'preDeployTask');
      FDeployHooks.PostDeployTask := JsonString(TJSONObject(Hooks), 'postDeployTask');
    end;
    Hooks := TJSONObject(Document).Find('debugHooks');
    if Assigned(Hooks) and (Hooks is TJSONObject) then
    begin
      FDebugHooks.PostDebugTask := JsonString(TJSONObject(Hooks), 'postDebugTask');
    end;
    ToolList := TJSONObject(Document).Find('externalTools');
    if Assigned(ToolList) then
    begin
      if not (ToolList is TJSONArray) then
      begin
        AErrorReason := SidecarReadFailurePrefix + FPath +
          ' - the external tools entry is not a list';
        Exit(False);
      end;
      for Index := 0 to TJSONArray(ToolList).Count - 1 do
      begin
        Entry := TJSONArray(ToolList).Items[Index];
        if not JsonToExternalTool(Entry, Tool, Detail) then
        begin
          AErrorReason := SidecarReadFailurePrefix + FPath +
            ' - ' + Detail;
          Exit(False);
        end;
        AddExternalTool(Tool);
      end;
    end;
    for Index := 0 to TJSONArray(TaskList).Count - 1 do
    begin
      Entry := TJSONArray(TaskList).Items[Index];
      if not JsonToTask(Entry, Task, Detail) then
      begin
        AErrorReason := SidecarReadFailurePrefix + FPath +
          ' - ' + Detail;
        Exit(False);
      end;
      Add(Task);
    end;
  finally
    Document.Free;
  end;
  Result := True;
end;

function TTyTaskStore.Save(out AErrorReason: string): Boolean;
var
  Debug: TJSONObject;
  Deploy: TJSONObject;
  Directory: string;
  Document: TJSONObject;
  Hooks: TJSONObject;
  Index: Integer;
  RunHooks: TJSONObject;
  List: TJSONArray;
  Temporary: string;
begin
  AErrorReason := '';
  Result := False;
  Document := TJSONObject.Create;
  try
    Document.Add('schema', TasksSchema);
    List := TJSONArray.Create;
    for Index := 0 to High(FTasks) do
      List.Add(TaskToJson(FTasks[Index]));
    Document.Add('tasks', List);
    Hooks := TJSONObject.Create;
    Hooks.Add('preBuildTask', FBuildHooks.PreBuildTask);
    Hooks.Add('postBuildTask', FBuildHooks.PostBuildTask);
    Document.Add('buildHooks', Hooks);
    RunHooks := TJSONObject.Create;
    RunHooks.Add('preLaunchTask', FLaunchHooks.PreLaunchTask);
    RunHooks.Add('postRunTask', FLaunchHooks.PostRunTask);
    Document.Add('launchHooks', RunHooks);
    Deploy := TJSONObject.Create;
    Deploy.Add('preDeployTask', FDeployHooks.PreDeployTask);
    Deploy.Add('postDeployTask', FDeployHooks.PostDeployTask);
    Document.Add('deployHooks', Deploy);
    Debug := TJSONObject.Create;
    Debug.Add('postDebugTask', FDebugHooks.PostDebugTask);
    Document.Add('debugHooks', Debug);
    List := TJSONArray.Create;
    for Index := 0 to High(FExternalTools) do
      List.Add(ToolToJson(FExternalTools[Index]));
    Document.Add('externalTools', List);
    try
      Directory := ExtractFileDir(FPath);
      if (Directory <> '') and not ForceDirectories(Directory) then
        raise EInOutError.Create('The sidecar directory could not be made');
      Temporary := FPath + '.new';
      WriteSidecarText(Temporary, Document.AsJSON);
      if not RenameFile(Temporary, FPath) then
        raise EInOutError.Create('The sidecar could not be replaced');
    except
      on E: Exception do
      begin
        AErrorReason := SidecarWriteFailurePrefix + FPath + ' - ' +
          E.Message;
        Exit(False);
      end;
    end;
  finally
    Document.Free;
  end;
  Result := True;
end;

end.
