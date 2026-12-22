unit tyfpcode.create.manifest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  TemplateSourceBuiltin = 'builtin';
  TemplateSourceUserLocal = 'user-local';
  TemplateSourceWorkspaceLocal = 'workspace-local';
  TemplateSourcePackage = 'package';
  TemplateSourcePackageCenter = 'package-center';
  TemplateSourceLazarusImport = 'lazarus-import';

type
  TTyTemplateAssetKind = (takProject, takItem);

  TTyTemplateInputKind = (
    tikPascalIdentifier,
    tikUnitName,
    tikClassName,
    tikFileName,
    tikPath,
    tikDirectory,
    tikChoice,
    tikBoolean,
    tikNumeric,
    tikTarget,
    tikPackageReference,
    tikSecretReference
  );

  TTyTemplateParameter = record
    Name: string;
    InputKind: TTyTemplateInputKind;
    DisplayName: string;
    Description: string;
    DefaultValue: string;
    Required: Boolean;
    Visible: Boolean;
    Choices: array of string;
  end;

  TTyResolvedParameter = record
    Name: string;
    InputKind: TTyTemplateInputKind;
    Value: string;
  end;

  TTyTemplateManifest = class
  private
    FAssetKind: TTyTemplateAssetKind;
    FAuthor: string;
    FDescription: string;
    FDisplayName: string;
    FLicense: string;
    FLocalizedDescriptions: TStringList;
    FLocalizedDisplayNames: TStringList;
    FParameters: array of TTyTemplateParameter;
    FSource: string;
    FTemplateId: string;
    FTemplateVersion: string;
    FUnavailableReason: string;
    function GetIsAvailable: Boolean;
    function GetParameter(AIndex: Integer): TTyTemplateParameter;
    function GetParameterCount: Integer;
  public
    constructor Create(const ATemplateId, ADisplayName, ASource,
      AVersion: string; AAssetKind: TTyTemplateAssetKind);
    destructor Destroy; override;
    function AddParameter(const AName: string;
      AInputKind: TTyTemplateInputKind; const ADefaultValue,
      ADisplayName: string; ARequired, AVisible: Boolean): Integer;
    function IndexOfParameter(const AName: string): Integer;
    function LocalizedDescription(const ALocale: string): string;
    function LocalizedDisplayName(const ALocale: string): string;
    function PersistedValueFor(const AName, AValue: string): string;
    function TryResolveValue(const AName, AValue: string;
      out AResolved: TTyResolvedParameter; out AError: string): Boolean;
    function TryValidateValue(const AName, AValue: string;
      out AError: string): Boolean;
    procedure SetAuthor(const AValue: string);
    procedure SetDescription(const AValue: string);
    procedure SetDisplayName(const AValue: string);
    procedure SetLicense(const AValue: string);
    procedure SetLocalizedDescription(const ALocale, AValue: string);
    procedure SetLocalizedDisplayName(const ALocale, AValue: string);
    procedure SetParameterChoices(const AName: string;
      const AChoices: array of string);
    procedure SetParameterDefault(const AName, AValue: string);
    procedure SetUnavailableReason(const AValue: string);
    property AssetKind: TTyTemplateAssetKind read FAssetKind;
    property Author: string read FAuthor;
    property Description: string read FDescription;
    property DisplayName: string read FDisplayName;
    property IsAvailable: Boolean read GetIsAvailable;
    property License: string read FLicense;
    property ParameterCount: Integer read GetParameterCount;
    property Parameters[AIndex: Integer]: TTyTemplateParameter
      read GetParameter;
    property Source: string read FSource;
    property TemplateId: string read FTemplateId;
    property TemplateVersion: string read FTemplateVersion;
    property UnavailableReason: string read FUnavailableReason;
  end;

  TTyTemplateCatalog = class
  private
    FConflicts: array of string;
    FManifests: array of TTyTemplateManifest;
    FPinnedId: string;
    function GetConflict(AIndex: Integer): string;
    function GetConflictCount: Integer;
    function GetCount: Integer;
    function GetManifest(AIndex: Integer): TTyTemplateManifest;
    procedure ReplaceManifest(AExisting, AIncoming: TTyTemplateManifest);
    procedure NoteConflict(const ADisplayName: string);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Pin(const ATemplateId: string);
    procedure Register(const AManifest: TTyTemplateManifest);
    function FindByDisplayName(
      const ADisplayName: string): TTyTemplateManifest;
    function FindById(const ATemplateId: string): TTyTemplateManifest;
    function HasConflict(const ADisplayName: string): Boolean;
    function Pinned: TTyTemplateManifest;
    property ConflictCount: Integer read GetConflictCount;
    property Conflicts[AIndex: Integer]: string read GetConflict;
    property Count: Integer read GetCount;
    property Manifests[AIndex: Integer]: TTyTemplateManifest
      read GetManifest; default;
    property PinnedId: string read FPinnedId;
  end;

implementation

function IsIdentifierShape(const AValue: string): Boolean;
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

function IsFileNameValue(const AValue: string): Boolean;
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

constructor TTyTemplateManifest.Create(const ATemplateId, ADisplayName,
  ASource, AVersion: string; AAssetKind: TTyTemplateAssetKind);
begin
  inherited Create;
  FTemplateId := ATemplateId;
  FDisplayName := ADisplayName;
  FSource := ASource;
  FTemplateVersion := AVersion;
  FAssetKind := AAssetKind;
  FLocalizedDisplayNames := TStringList.Create;
  FLocalizedDisplayNames.NameValueSeparator := '=';
  FLocalizedDescriptions := TStringList.Create;
  FLocalizedDescriptions.NameValueSeparator := '=';
end;

destructor TTyTemplateManifest.Destroy;
begin
  FLocalizedDisplayNames.Free;
  FLocalizedDescriptions.Free;
  inherited Destroy;
end;

function TTyTemplateManifest.GetIsAvailable: Boolean;
begin
  Result := FUnavailableReason = '';
end;

function TTyTemplateManifest.GetParameterCount: Integer;
begin
  Result := Length(FParameters);
end;

function TTyTemplateManifest.GetParameter(
  AIndex: Integer): TTyTemplateParameter;
begin
  if (AIndex < 0) or (AIndex >= Length(FParameters)) then
    Exit(Default(TTyTemplateParameter));
  Result := FParameters[AIndex];
end;

function TTyTemplateManifest.AddParameter(const AName: string;
  AInputKind: TTyTemplateInputKind; const ADefaultValue,
  ADisplayName: string; ARequired, AVisible: Boolean): Integer;
begin
  SetLength(FParameters, Length(FParameters) + 1);
  Result := High(FParameters);
  FParameters[Result].Name := AName;
  FParameters[Result].InputKind := AInputKind;
  FParameters[Result].DisplayName := ADisplayName;
  FParameters[Result].DefaultValue := ADefaultValue;
  FParameters[Result].Required := ARequired;
  FParameters[Result].Visible := AVisible;
end;

function TTyTemplateManifest.IndexOfParameter(
  const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FParameters) do
    if SameText(FParameters[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyTemplateManifest.LocalizedDisplayName(
  const ALocale: string): string;
begin
  Result := FLocalizedDisplayNames.Values[ALocale];
  if Result = '' then
    Result := FDisplayName;
end;

function TTyTemplateManifest.LocalizedDescription(
  const ALocale: string): string;
begin
  Result := FLocalizedDescriptions.Values[ALocale];
  if Result = '' then
    Result := FDescription;
end;

function TTyTemplateManifest.PersistedValueFor(const AName,
  AValue: string): string;
var
  Index: Integer;
begin
  Index := IndexOfParameter(AName);
  if (Index >= 0) and
    (FParameters[Index].InputKind = tikSecretReference) then
    Exit('');
  Result := AValue;
end;

function TTyTemplateManifest.TryValidateValue(const AName, AValue: string;
  out AError: string): Boolean;
var
  Choice: string;
  DummyFloat: Double;
  DummyInt: Integer;
  Found: Boolean;
  Index: Integer;
begin
  Index := IndexOfParameter(AName);
  if Index < 0 then
  begin
    AError := 'Unknown template parameter "' + AName + '".';
    Exit(False);
  end;
  if AValue = '' then
  begin
    if FParameters[Index].Required then
    begin
      AError := 'Parameter "' + AName + '" requires a value.';
      Exit(False);
    end;
    AError := '';
    Exit(True);
  end;
  case FParameters[Index].InputKind of
    tikPascalIdentifier:
      if not IsIdentifierShape(AValue) then
      begin
        AError := 'Value "' + AValue +
          '" is not a valid Pascal identifier.';
        Exit(False);
      end;
    tikUnitName:
      if not IsIdentifierShape(AValue) then
      begin
        AError := 'Value "' + AValue +
          '" is not a valid Pascal unit name.';
        Exit(False);
      end;
    tikClassName:
      if not IsIdentifierShape(AValue) then
      begin
        AError := 'Value "' + AValue +
          '" is not a valid Pascal class name.';
        Exit(False);
      end;
    tikFileName:
      if not IsFileNameValue(AValue) then
      begin
        AError := 'Value "' + AValue + '" is not a valid file name.';
        Exit(False);
      end;
    tikPath:
      begin
      end;
    tikDirectory:
      begin
      end;
    tikChoice:
      if Length(FParameters[Index].Choices) > 0 then
      begin
        Found := False;
        for Choice in FParameters[Index].Choices do
          if Choice = AValue then
          begin
            Found := True;
            Break;
          end;
        if not Found then
        begin
          AError := 'Value "' + AValue +
            '" is not one of the declared choices for "' + AName + '".';
          Exit(False);
        end;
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
    tikTarget:
      begin
      end;
    tikPackageReference:
      begin
      end;
    tikSecretReference:
      begin
      end;
  end;
  AError := '';
  Result := True;
end;

function TTyTemplateManifest.TryResolveValue(const AName, AValue: string;
  out AResolved: TTyResolvedParameter; out AError: string): Boolean;
var
  Index: Integer;
begin
  if not TryValidateValue(AName, AValue, AError) then
  begin
    AResolved := Default(TTyResolvedParameter);
    Exit(False);
  end;
  Index := IndexOfParameter(AName);
  AResolved.Name := AName;
  AResolved.InputKind := FParameters[Index].InputKind;
  AResolved.Value := AValue;
  Result := True;
end;

procedure TTyTemplateManifest.SetAuthor(const AValue: string);
begin
  FAuthor := AValue;
end;

procedure TTyTemplateManifest.SetDescription(const AValue: string);
begin
  FDescription := AValue;
end;

procedure TTyTemplateManifest.SetDisplayName(const AValue: string);
begin
  FDisplayName := AValue;
end;

procedure TTyTemplateManifest.SetLicense(const AValue: string);
begin
  FLicense := AValue;
end;

procedure TTyTemplateManifest.SetLocalizedDescription(const ALocale,
  AValue: string);
begin
  FLocalizedDescriptions.Values[ALocale] := AValue;
end;

procedure TTyTemplateManifest.SetLocalizedDisplayName(const ALocale,
  AValue: string);
begin
  FLocalizedDisplayNames.Values[ALocale] := AValue;
end;

procedure TTyTemplateManifest.SetParameterChoices(const AName: string;
  const AChoices: array of string);
var
  Index: Integer;
  Slot: Integer;
begin
  Index := IndexOfParameter(AName);
  if Index < 0 then
    Exit;
  SetLength(FParameters[Index].Choices, Length(AChoices));
  for Slot := 0 to High(AChoices) do
    FParameters[Index].Choices[Slot] := AChoices[Slot];
end;

procedure TTyTemplateManifest.SetParameterDefault(const AName,
  AValue: string);
var
  Index: Integer;
begin
  Index := IndexOfParameter(AName);
  if Index >= 0 then
    FParameters[Index].DefaultValue := AValue;
end;

procedure TTyTemplateManifest.SetUnavailableReason(const AValue: string);
begin
  FUnavailableReason := AValue;
end;

constructor TTyTemplateCatalog.Create;
begin
  inherited Create;
end;

destructor TTyTemplateCatalog.Destroy;
begin
  Clear;
  inherited Destroy;
end;

function TTyTemplateCatalog.GetConflictCount: Integer;
begin
  Result := Length(FConflicts);
end;

function TTyTemplateCatalog.GetConflict(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= Length(FConflicts)) then
    Exit('');
  Result := FConflicts[AIndex];
end;

function TTyTemplateCatalog.GetCount: Integer;
begin
  Result := Length(FManifests);
end;

function TTyTemplateCatalog.GetManifest(
  AIndex: Integer): TTyTemplateManifest;
begin
  if (AIndex < 0) or (AIndex >= Length(FManifests)) then
    Exit(nil);
  Result := FManifests[AIndex];
end;

procedure TTyTemplateCatalog.NoteConflict(const ADisplayName: string);
var
  Index: Integer;
begin
  for Index := 0 to High(FConflicts) do
    if SameText(FConflicts[Index], ADisplayName) then
      Exit;
  SetLength(FConflicts, Length(FConflicts) + 1);
  FConflicts[High(FConflicts)] := ADisplayName;
end;

procedure TTyTemplateCatalog.Clear;
var
  Index: Integer;
begin
  for Index := 0 to High(FManifests) do
    FManifests[Index].Free;
  SetLength(FManifests, 0);
  SetLength(FConflicts, 0);
  FPinnedId := '';
end;

procedure TTyTemplateCatalog.ReplaceManifest(AExisting,
  AIncoming: TTyTemplateManifest);
var
  Index: Integer;
begin
  for Index := 0 to High(FManifests) do
    if FManifests[Index] = AExisting then
    begin
      AExisting.Free;
      FManifests[Index] := AIncoming;
      Exit;
    end;
end;

procedure TTyTemplateCatalog.Register(const AManifest: TTyTemplateManifest);
var
  Existing: TTyTemplateManifest;
begin
  Existing := FindById(AManifest.TemplateId);
  if Existing <> nil then
  begin
    ReplaceManifest(Existing, AManifest);
    Exit;
  end;
  if FindByDisplayName(AManifest.DisplayName) <> nil then
  begin
    SetLength(FManifests, Length(FManifests) + 1);
    FManifests[High(FManifests)] := AManifest;
    NoteConflict(AManifest.DisplayName);
    Exit;
  end;
  SetLength(FManifests, Length(FManifests) + 1);
  FManifests[High(FManifests)] := AManifest;
end;

function TTyTemplateCatalog.FindById(
  const ATemplateId: string): TTyTemplateManifest;
var
  Index: Integer;
begin
  for Index := 0 to High(FManifests) do
    if FManifests[Index].TemplateId = ATemplateId then
      Exit(FManifests[Index]);
  Result := nil;
end;

function TTyTemplateCatalog.FindByDisplayName(
  const ADisplayName: string): TTyTemplateManifest;
var
  Index: Integer;
begin
  for Index := 0 to High(FManifests) do
    if SameText(FManifests[Index].DisplayName, ADisplayName) then
      Exit(FManifests[Index]);
  Result := nil;
end;

function TTyTemplateCatalog.HasConflict(
  const ADisplayName: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FConflicts) do
    if SameText(FConflicts[Index], ADisplayName) then
      Exit(True);
  Result := False;
end;

procedure TTyTemplateCatalog.Pin(const ATemplateId: string);
begin
  FPinnedId := ATemplateId;
end;

function TTyTemplateCatalog.Pinned: TTyTemplateManifest;
begin
  if FPinnedId = '' then
    Exit(nil);
  Result := FindById(FPinnedId);
end;

end.
