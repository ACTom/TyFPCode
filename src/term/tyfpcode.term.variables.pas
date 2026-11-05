unit tyfpcode.term.variables;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.term.task;

const
  VariableUnknownTokenPrefix = 'The task names an unknown variable: ';

type
  TTyVariableOrigin = (tvoWorkspace, tvoProject, tvoFile, tvoEnvironment,
    tvoConfiguration, tvoTarget, tvoArtifact, tvoToolchain, tvoSelection);

  TTyVariableType = (tvtPath, tvtText);

  TTyResolvedValue = record
    Value: string;
    PreviewText: string;
    ValueType: TTyVariableType;
    Origin: TTyVariableOrigin;
    ProvenanceTrail: array of string;
    Sensitive: Boolean;
  end;

  TTyVariableContext = record
    WorkspaceFolder: string;
    ProjectDir: string;
    ActiveFile: string;
    Configuration: string;
    TargetText: string;
    BuildArtifact: string;
    ToolchainFPC: string;
    SelectionText: string;
    InputValues: TTyTaskInputValueArray;
  end;

  TTyTaskPreview = record
    TaskName: string;
    Executable: string;
    Arguments: array of string;
    ArgumentsText: string;
    WorkingDirectory: string;
    HiddenSecrets: string;
    Provenance: string;
    Resolved: TTyTask;
  end;

function VariableOriginName(AOrigin: TTyVariableOrigin): string;
function ResolveTaskText(const AText: string;
  const AContext: TTyVariableContext; out AResolved: TTyResolvedValue;
  out AError: string): Boolean;
function ResolveSecretText(const AName, AValue: string;
  out AResolved: TTyResolvedValue; out AError: string): Boolean;

implementation

function VariableOriginName(AOrigin: TTyVariableOrigin): string;
begin
  case AOrigin of
    tvoWorkspace: Result := 'workspace';
    tvoProject: Result := 'project';
    tvoFile: Result := 'file';
    tvoEnvironment: Result := 'environment';
    tvoConfiguration: Result := 'configuration';
    tvoTarget: Result := 'target';
    tvoArtifact: Result := 'artifact';
    tvoToolchain: Result := 'toolchain';
    tvoSelection: Result := 'selection';
  end;
end;

function LookupVariable(const AToken: string;
  const AContext: TTyVariableContext; out AResolved: TTyResolvedValue;
  out ATokenText: string): Boolean;
var
  Index: Integer;
  Name: string;
begin
  Result := True;
  ATokenText := '${' + AToken + '}';
  if (Length(AToken) > 6) and SameText(Copy(AToken, 1, 6), 'input:') then
  begin
    Name := Copy(AToken, 7, Length(AToken) - 6);
    for Index := 0 to High(AContext.InputValues) do
      if SameText(AContext.InputValues[Index].Name, Name) then
      begin
        AResolved.Value := AContext.InputValues[Index].Value;
        AResolved.ValueType := tvtText;
        AResolved.Origin := tvoEnvironment;
        AResolved.Sensitive := AContext.InputValues[Index].Sensitive;
        if AResolved.Sensitive then
          AResolved.PreviewText := '${input:' + Name + '}'
        else
          AResolved.PreviewText := AResolved.Value;
        Exit;
      end;
    Exit(False);
  end;
  if SameText(AToken, 'workspaceFolder') then
  begin
    AResolved.Value := AContext.WorkspaceFolder;
    AResolved.PreviewText := AContext.WorkspaceFolder;
    AResolved.ValueType := tvtPath;
    AResolved.Origin := tvoWorkspace;
    AResolved.Sensitive := False;
    Exit;
  end;
  if SameText(AToken, 'projectDir') then
  begin
    AResolved.Value := AContext.ProjectDir;
    AResolved.PreviewText := AContext.ProjectDir;
    AResolved.ValueType := tvtPath;
    AResolved.Origin := tvoProject;
    AResolved.Sensitive := False;
    Exit;
  end;
  if SameText(AToken, 'activeFile') then
  begin
    AResolved.Value := AContext.ActiveFile;
    AResolved.PreviewText := AContext.ActiveFile;
    AResolved.ValueType := tvtPath;
    AResolved.Origin := tvoFile;
    AResolved.Sensitive := False;
    Exit;
  end;
  if SameText(AToken, 'selection') then
  begin
    AResolved.Value := AContext.SelectionText;
    AResolved.PreviewText := AContext.SelectionText;
    AResolved.ValueType := tvtText;
    AResolved.Origin := tvoSelection;
    AResolved.Sensitive := False;
    Exit;
  end;
  if SameText(AToken, 'configuration') then
  begin
    AResolved.Value := AContext.Configuration;
    AResolved.PreviewText := AContext.Configuration;
    AResolved.ValueType := tvtText;
    AResolved.Origin := tvoConfiguration;
    AResolved.Sensitive := False;
    Exit;
  end;
  if SameText(AToken, 'target') then
  begin
    AResolved.Value := AContext.TargetText;
    AResolved.PreviewText := AContext.TargetText;
    AResolved.ValueType := tvtText;
    AResolved.Origin := tvoTarget;
    AResolved.Sensitive := False;
    Exit;
  end;
  if SameText(AToken, 'buildArtifact') then
  begin
    AResolved.Value := AContext.BuildArtifact;
    AResolved.PreviewText := AContext.BuildArtifact;
    AResolved.ValueType := tvtPath;
    AResolved.Origin := tvoArtifact;
    AResolved.Sensitive := False;
    Exit;
  end;
  if (Length(AToken) > 10) and SameText(Copy(AToken, 1, 10),
    'toolchain:') then
  begin
    Name := Copy(AToken, 11, Length(AToken) - 10);
    if not SameText(Name, 'FPC') then
      Exit(False);
    AResolved.Value := AContext.ToolchainFPC;
    AResolved.PreviewText := AContext.ToolchainFPC;
    AResolved.ValueType := tvtPath;
    AResolved.Origin := tvoToolchain;
    AResolved.Sensitive := False;
    Exit;
  end;
  if (Length(AToken) > 4) and SameText(Copy(AToken, 1, 4), 'env:') then
  begin
    Name := Copy(AToken, 5, Length(AToken) - 4);
    AResolved.Value := GetEnvironmentVariable(Name);
    AResolved.PreviewText := AResolved.Value;
    AResolved.ValueType := tvtText;
    AResolved.Origin := tvoEnvironment;
    AResolved.Sensitive := False;
    Exit;
  end;
  Result := False;
end;

function ExpandText(const AText: string;
  const AContext: TTyVariableContext;
  out AResolved: TTyResolvedValue; out AError: string): Boolean;
var
  CloseAt: Integer;
  Cursor: Integer;
  OpenAt: Integer;
  Pair: string;
  Seen: Integer;
  Single: TTyResolvedValue;
  Token: string;
  TokenText: string;
begin
  Result := False;
  AError := '';
  AResolved.Value := '';
  AResolved.PreviewText := '';
  AResolved.ValueType := tvtText;
  AResolved.Origin := tvoWorkspace;
  SetLength(AResolved.ProvenanceTrail, 0);
  AResolved.Sensitive := False;
  Cursor := 1;
  while Cursor <= Length(AText) do
  begin
    OpenAt := Pos('${', Copy(AText, Cursor, Length(AText) - Cursor + 1));
    if OpenAt = 0 then
    begin
      AResolved.Value := AResolved.Value +
        Copy(AText, Cursor, Length(AText) - Cursor + 1);
      AResolved.PreviewText := AResolved.PreviewText +
        Copy(AText, Cursor, Length(AText) - Cursor + 1);
      Break;
    end;
    OpenAt := OpenAt + Cursor - 1;
    AResolved.Value := AResolved.Value +
      Copy(AText, Cursor, OpenAt - Cursor);
    AResolved.PreviewText := AResolved.PreviewText +
      Copy(AText, Cursor, OpenAt - Cursor);
    CloseAt := OpenAt + 2;
    while (CloseAt <= Length(AText)) and (AText[CloseAt] <> '}') do
      Inc(CloseAt);
    if CloseAt > Length(AText) then
    begin
      AError := VariableUnknownTokenPrefix + Copy(AText, OpenAt,
        Length(AText) - OpenAt + 1);
      Exit;
    end;
    Token := Copy(AText, OpenAt + 2, CloseAt - OpenAt - 2);
    if not LookupVariable(Token, AContext, Single, TokenText) then
    begin
      AError := VariableUnknownTokenPrefix + '${' + Token + '}';
      Exit;
    end;
    AResolved.Value := AResolved.Value + Single.Value;
    AResolved.PreviewText := AResolved.PreviewText + Single.PreviewText;
    AResolved.ValueType := Single.ValueType;
    AResolved.Origin := Single.Origin;
    Pair := TokenText + '=' + VariableOriginName(Single.Origin);
    Seen := High(AResolved.ProvenanceTrail);
    while (Seen >= 0) and
      (AResolved.ProvenanceTrail[Seen] <> Pair) do
      Dec(Seen);
    if Seen < 0 then
    begin
      SetLength(AResolved.ProvenanceTrail,
        Length(AResolved.ProvenanceTrail) + 1);
      AResolved.ProvenanceTrail[High(AResolved.ProvenanceTrail)] := Pair;
    end;
    AResolved.Sensitive := AResolved.Sensitive or Single.Sensitive;
    Cursor := CloseAt + 1;
  end;
  Result := True;
end;

function ResolveTaskText(const AText: string;
  const AContext: TTyVariableContext; out AResolved: TTyResolvedValue;
  out AError: string): Boolean;
begin
  Result := ExpandText(AText, AContext, AResolved, AError);
end;

function ResolveSecretText(const AName, AValue: string;
  out AResolved: TTyResolvedValue; out AError: string): Boolean;
begin
  AResolved.Value := AValue;
  AResolved.PreviewText := '${env:' + AName + '}';
  AResolved.ValueType := tvtText;
  AResolved.Origin := tvoEnvironment;
  SetLength(AResolved.ProvenanceTrail, 0);
  AResolved.Sensitive := True;
  AError := '';
  Result := True;
end;

end.
