unit tyfpcode.ext.manifest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtensionActivation = (exaOnCommand, exaOnView, exaOnProjectKind,
    exaOnLanguage, exaOnDebugType, exaOnWorkspaceContains, exaStartup);

  TTyExtensionCommand = record
    Name: string;
    Title: string;
  end;

  TTyExtensionActivationRule = record
    Rule: TTyExtensionActivation;
    Argument: string;
  end;

  TTyExtensionManifest = class
  private
    FActivations: array of TTyExtensionActivationRule;
    FCommands: array of TTyExtensionCommand;
    FExtensionId: string;
    FPublisher: string;
    FRequiredMinor: Integer;
    FRequiredMajor: Integer;
    FVersion: string;
  public
    procedure SetIdentity(const AId, APublisher, AVersion: string);
    procedure SetProtocolRange(ARequiredMajor, ARequiredMinor: Integer);
    procedure AddCommand(const AName, ATitle: string);
    procedure AddActivation(ARule: TTyExtensionActivation;
      const AArgument: string);
    function TryValidate(AHostMajor, AHostMinor: Integer;
      out AReason: string): Boolean;
    function CommandCount: Integer;
    function CommandId(AIndex: Integer): string;
    function ActivationCount: Integer;
    property ExtensionId: string read FExtensionId;
  end;

implementation

procedure TTyExtensionManifest.SetIdentity(const AId, APublisher,
  AVersion: string);
begin
  FExtensionId := AId;
  FPublisher := APublisher;
  FVersion := AVersion;
end;

procedure TTyExtensionManifest.SetProtocolRange(ARequiredMajor,
  ARequiredMinor: Integer);
begin
  FRequiredMajor := ARequiredMajor;
  FRequiredMinor := ARequiredMinor;
end;

procedure TTyExtensionManifest.AddCommand(const AName, ATitle: string);
var
  Slot: Integer;
begin
  Slot := Length(FCommands);
  SetLength(FCommands, Slot + 1);
  FCommands[Slot].Name := AName;
  FCommands[Slot].Title := ATitle;
end;

procedure TTyExtensionManifest.AddActivation(ARule: TTyExtensionActivation;
  const AArgument: string);
var
  Slot: Integer;
begin
  Slot := Length(FActivations);
  SetLength(FActivations, Slot + 1);
  FActivations[Slot].Rule := ARule;
  FActivations[Slot].Argument := AArgument;
end;

function TTyExtensionManifest.TryValidate(AHostMajor, AHostMinor: Integer;
  out AReason: string): Boolean;
var
  Index: Integer;
begin
  AReason := '';
  if Trim(FExtensionId) = '' then
  begin
    AReason := 'the manifest names no extension id and was refused.';
    Exit(False);
  end;
  if Trim(FPublisher) = '' then
  begin
    AReason := 'the manifest names no publisher and was refused.';
    Exit(False);
  end;
  if Trim(FVersion) = '' then
  begin
    AReason := 'the manifest names no version and was refused.';
    Exit(False);
  end;
  if Length(FActivations) = 0 then
  begin
    AReason := 'the manifest names no activation rule and was refused.';
    Exit(False);
  end;
  for Index := 0 to High(FActivations) do
    if FActivations[Index].Rule = exaStartup then
    begin
      AReason := 'unconditional startup activation is refused: ' +
        'no narrower product event expresses the requirement.';
      Exit(False);
    end;
  if FRequiredMajor <> AHostMajor then
  begin
    AReason := 'protocol range ' + IntToStr(FRequiredMajor) + '.' +
      IntToStr(FRequiredMinor) + ' is not satisfied by host ' +
      IntToStr(AHostMajor) + '.' + IntToStr(AHostMinor) +
      ' and was refused.';
    Exit(False);
  end;
  Result := True;
end;

function TTyExtensionManifest.CommandCount: Integer;
begin
  Result := Length(FCommands);
end;

function TTyExtensionManifest.CommandId(AIndex: Integer): string;
begin
  Result := FExtensionId + '.' + FCommands[AIndex].Name;
end;

function TTyExtensionManifest.ActivationCount: Integer;
begin
  Result := Length(FActivations);
end;

end.
