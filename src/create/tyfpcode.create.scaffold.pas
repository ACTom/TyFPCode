unit tyfpcode.create.scaffold;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.create.manifest, tyfpcode.create.plan;

const
  ScaffoldCapabilityControl = 'editor-control';
  ScaffoldCapabilityBuffer = 'text-buffer';
  ScaffoldCapabilityProject = 'project-graph';
  ScaffoldCapabilityDirectory = 'unrestricted-directory';
  ScaffoldOrigin = 'scaffold';
  ScaffoldVersion = '1.0';

type
  ETyScaffoldError = class(Exception);

  TTyScaffoldSandbox = class
  public
    function RequestControl(const AName: string;
      out AError: string): Boolean;
    function RequestBuffer(const AName: string;
      out AError: string): Boolean;
    function RequestProject(const AName: string;
      out AError: string): Boolean;
    function RequestDirectory(const APath: string;
      out AError: string): Boolean;
  end;

  TTyScaffoldProvider = class
  private
    FInputs: array of TTyResolvedParameter;
    FOrigin: string;
    FSandbox: TTyScaffoldSandbox;
    FTemplateId: string;
    FTemplateVersion: string;
    function FindInput(const AName: string): Integer;
  protected
    procedure EmitPlan(APlan: TTyGenerationPlan); virtual; abstract;
    function RequireInput(const AName: string; out AValue: string;
      out AError: string): Boolean;
  public
    constructor Create(const ATemplateId, ATemplateVersion,
      AOrigin: string);
    destructor Destroy; override;
    function SetInput(const AName: string; AKind: TTyTemplateInputKind;
      const AValue: string; out AError: string): Boolean;
    function InputCount: Integer;
    function Input(AIndex: Integer): TTyResolvedParameter;
    function BuildPlan(out APlan: TTyGenerationPlan;
      out AError: string): Boolean;
    function RequestControl(const AName: string;
      out AError: string): Boolean;
    function RequestBuffer(const AName: string;
      out AError: string): Boolean;
    function RequestProject(const AName: string;
      out AError: string): Boolean;
    function RequestDirectory(const APath: string;
      out AError: string): Boolean;
    property TemplateId: string read FTemplateId;
    property TemplateVersion: string read FTemplateVersion;
    property Origin: string read FOrigin;
    property Sandbox: TTyScaffoldSandbox read FSandbox;
  end;

  TTyPascalUnitScaffold = class(TTyScaffoldProvider)
  protected
    procedure EmitPlan(APlan: TTyGenerationPlan); override;
  end;

implementation

function IsScaffoldIdentifier(const AValue: string): Boolean;
var
  Index: Integer;
begin
  if (AValue = '') or (Length(AValue) > 255) then
    Exit(False);
  if not (AValue[1] in ['A'..'Z', 'a'..'z', '_']) then
    Exit(False);
  for Index := 2 to Length(AValue) do
    if not (AValue[Index] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) then
      Exit(False);
  Result := True;
end;

function IsScaffoldFileName(const AValue: string): Boolean;
var
  Index: Integer;
begin
  if (AValue = '') or (AValue = '.') or (AValue = '..') then
    Exit(False);
  for Index := 1 to Length(AValue) do
    if (AValue[Index] < #32) or (AValue[Index] in ['<', '>', ':', '"',
      '/', '\', '|', '?', '*']) then
      Exit(False);
  Result := True;
end;

function TTyScaffoldSandbox.RequestControl(const AName: string;
  out AError: string): Boolean;
begin
  AError := 'Scaffold providers have no capability "' +
    ScaffoldCapabilityControl + '": TyControls controls like "' +
    AName + '" are never handed to providers.';
  Result := False;
end;

function TTyScaffoldSandbox.RequestBuffer(const AName: string;
  out AError: string): Boolean;
begin
  AError := 'Scaffold providers have no capability "' +
    ScaffoldCapabilityBuffer + '": ATSynEdit buffers like "' +
    AName + '" are never handed to providers.';
  Result := False;
end;

function TTyScaffoldSandbox.RequestProject(const AName: string;
  out AError: string): Boolean;
begin
  AError := 'Scaffold providers have no capability "' +
    ScaffoldCapabilityProject + '": Project objects like "' +
    AName + '" are never handed to providers.';
  Result := False;
end;

function TTyScaffoldSandbox.RequestDirectory(const APath: string;
  out AError: string): Boolean;
begin
  AError := 'Scaffold providers have no capability "' +
    ScaffoldCapabilityDirectory + '": unrestricted target-directory ' +
    'handles like "' + APath + '" are never handed to providers.';
  Result := False;
end;

constructor TTyScaffoldProvider.Create(const ATemplateId,
  ATemplateVersion, AOrigin: string);
begin
  inherited Create;
  FTemplateId := ATemplateId;
  FTemplateVersion := ATemplateVersion;
  FOrigin := AOrigin;
  FSandbox := TTyScaffoldSandbox.Create;
end;

destructor TTyScaffoldProvider.Destroy;
begin
  FSandbox.Free;
  inherited Destroy;
end;

function TTyScaffoldProvider.FindInput(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FInputs) do
    if SameText(FInputs[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyScaffoldProvider.RequireInput(const AName: string;
  out AValue: string; out AError: string): Boolean;
var
  Slot: Integer;
begin
  Slot := FindInput(AName);
  if (Slot < 0) or (FInputs[Slot].Value = '') then
  begin
    AError := 'Parameter "' + AName + '" requires a value.';
    Exit(False);
  end;
  AValue := FInputs[Slot].Value;
  AError := '';
  Result := True;
end;

function TTyScaffoldProvider.SetInput(const AName: string;
  AKind: TTyTemplateInputKind; const AValue: string;
  out AError: string): Boolean;
var
  DummyFloat: Double;
  DummyInt: Integer;
  Resolved: TTyResolvedParameter;
  Slot: Integer;
begin
  if AName = '' then
  begin
    AError := 'Scaffold input requires a name.';
    Exit(False);
  end;
  case AKind of
    tikPascalIdentifier:
      if not IsScaffoldIdentifier(AValue) then
      begin
        AError := 'Value "' + AValue +
          '" is not a valid Pascal identifier.';
        Exit(False);
      end;
    tikUnitName:
      if not IsScaffoldIdentifier(AValue) then
      begin
        AError := 'Value "' + AValue +
          '" is not a valid Pascal unit name.';
        Exit(False);
      end;
    tikClassName:
      if not IsScaffoldIdentifier(AValue) then
      begin
        AError := 'Value "' + AValue +
          '" is not a valid Pascal class name.';
        Exit(False);
      end;
    tikFileName:
      if not IsScaffoldFileName(AValue) then
      begin
        AError := 'Value "' + AValue + '" is not a valid file name.';
        Exit(False);
      end;
    tikBoolean:
      if not (SameText(AValue, 'true') or SameText(AValue, 'false') or
        (AValue = '1') or (AValue = '0')) then
      begin
        AError := 'Value "' + AValue +
          '" is not a valid boolean value.';
        Exit(False);
      end;
    tikNumeric:
      if not TryStrToInt(AValue, DummyInt) then
        if not TryStrToFloat(AValue, DummyFloat) then
        begin
          AError := 'Value "' + AValue +
            '" is not a valid numeric value.';
          Exit(False);
        end;
  end;
  Resolved.Name := AName;
  Resolved.InputKind := AKind;
  Resolved.Value := AValue;
  Slot := FindInput(AName);
  if Slot >= 0 then
    FInputs[Slot] := Resolved
  else
  begin
    SetLength(FInputs, Length(FInputs) + 1);
    FInputs[High(FInputs)] := Resolved;
  end;
  AError := '';
  Result := True;
end;

function TTyScaffoldProvider.InputCount: Integer;
begin
  Result := Length(FInputs);
end;

function TTyScaffoldProvider.Input(
  AIndex: Integer): TTyResolvedParameter;
begin
  if (AIndex < 0) or (AIndex >= Length(FInputs)) then
    Exit(Default(TTyResolvedParameter));
  Result := FInputs[AIndex];
end;

function TTyScaffoldProvider.BuildPlan(out APlan: TTyGenerationPlan;
  out AError: string): Boolean;
var
  Index: Integer;
begin
  APlan := nil;
  APlan := TTyGenerationPlan.Create(FTemplateId, FTemplateVersion,
    FOrigin);
  try
    for Index := 0 to High(FInputs) do
      APlan.AddResolvedParameter(FInputs[Index]);
    EmitPlan(APlan);
    APlan.Resolve;
  except
    on E: Exception do
    begin
      APlan.Free;
      APlan := nil;
      AError := E.Message;
      Exit(False);
    end;
  end;
  AError := '';
  Result := True;
end;

function TTyScaffoldProvider.RequestControl(const AName: string;
  out AError: string): Boolean;
begin
  Result := FSandbox.RequestControl(AName, AError);
end;

function TTyScaffoldProvider.RequestBuffer(const AName: string;
  out AError: string): Boolean;
begin
  Result := FSandbox.RequestBuffer(AName, AError);
end;

function TTyScaffoldProvider.RequestProject(const AName: string;
  out AError: string): Boolean;
begin
  Result := FSandbox.RequestProject(AName, AError);
end;

function TTyScaffoldProvider.RequestDirectory(const APath: string;
  out AError: string): Boolean;
begin
  Result := FSandbox.RequestDirectory(APath, AError);
end;

procedure TTyPascalUnitScaffold.EmitPlan(APlan: TTyGenerationPlan);
var
  Error: string;
  ScaffoldUnit: string;
begin
  if not RequireInput('UnitName', ScaffoldUnit, Error) then
    raise ETyScaffoldError.Create(Error);
  APlan.AddTextFile(ScaffoldUnit + '.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit ' + ScaffoldUnit + ';' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils;' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddGraphEdit(ScaffoldUnit + '.pas', ScaffoldUnit);
  APlan.AddPostAction(PostActionOpenDocument, ScaffoldUnit + '.pas');
end;

end.
