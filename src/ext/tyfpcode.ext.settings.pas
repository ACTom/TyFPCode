unit tyfpcode.ext.settings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtSettingValue = (esvText, esvNumber, esvFlag);

  TTyExtSettingSchema = record
    Key: string;
    ValueKind: TTyExtSettingValue;
    DefaultText: string;
  end;

  TTyExtensionSettings = class
  private
    FExtensionId: string;
    FSchemas: array of TTyExtSettingSchema;
    function IndexOfSchema(const AKey: string): Integer;
    function IsSecretKey(const AKey: string): Boolean;
  public
    constructor Create(const AExtensionId: string);
    procedure AddTextSetting(const AKey, ADefault: string);
    procedure AddNumberSetting(const AKey, ADefault: string);
    procedure AddFlagSetting(const AKey, ADefault: string);
    function NamespacedKey(const AKey: string): string;
    function DefaultFor(const AKey: string): string;
    function TryValidate(const AKey, ACandidate: string;
      out AReason: string): Boolean;
  end;

implementation

constructor TTyExtensionSettings.Create(const AExtensionId: string);
begin
  inherited Create;
  FExtensionId := AExtensionId;
end;

function TTyExtensionSettings.IndexOfSchema(const AKey: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSchemas) do
    if FSchemas[Index].Key = AKey then
      Exit(Index);
  Result := -1;
end;

function TTyExtensionSettings.IsSecretKey(const AKey: string): Boolean;
var
  Lowered: string;
begin
  Lowered := LowerCase(AKey);
  Result := (Pos('secret', Lowered) > 0) or (Pos('token', Lowered) > 0) or
    (Pos('password', Lowered) > 0);
end;

procedure TTyExtensionSettings.AddTextSetting(const AKey, ADefault: string);
var
  Slot: Integer;
begin
  Slot := Length(FSchemas);
  SetLength(FSchemas, Slot + 1);
  FSchemas[Slot].Key := AKey;
  FSchemas[Slot].ValueKind := esvText;
  FSchemas[Slot].DefaultText := ADefault;
end;

procedure TTyExtensionSettings.AddNumberSetting(const AKey,
  ADefault: string);
var
  Slot: Integer;
begin
  Slot := Length(FSchemas);
  SetLength(FSchemas, Slot + 1);
  FSchemas[Slot].Key := AKey;
  FSchemas[Slot].ValueKind := esvNumber;
  FSchemas[Slot].DefaultText := ADefault;
end;

procedure TTyExtensionSettings.AddFlagSetting(const AKey, ADefault: string);
var
  Slot: Integer;
begin
  Slot := Length(FSchemas);
  SetLength(FSchemas, Slot + 1);
  FSchemas[Slot].Key := AKey;
  FSchemas[Slot].ValueKind := esvFlag;
  FSchemas[Slot].DefaultText := ADefault;
end;

function TTyExtensionSettings.NamespacedKey(const AKey: string): string;
begin
  Result := FExtensionId + '.' + AKey;
end;

function TTyExtensionSettings.DefaultFor(const AKey: string): string;
var
  At: Integer;
begin
  At := IndexOfSchema(AKey);
  if At < 0 then
    Exit('');
  Result := FSchemas[At].DefaultText;
end;

function TTyExtensionSettings.TryValidate(const AKey, ACandidate: string;
  out AReason: string): Boolean;
var
  At: Integer;
  Dummy: Int64;
begin
  At := IndexOfSchema(AKey);
  if At < 0 then
  begin
    AReason := 'unknown setting "' + AKey + '" was refused.';
    Exit(False);
  end;
  if IsSecretKey(AKey) then
  begin
    AReason := 'secret "' + AKey +
      '" never belongs in settings and was refused.';
    Exit(False);
  end;
  case FSchemas[At].ValueKind of
    esvNumber:
      if not TryStrToInt64(Trim(ACandidate), Dummy) then
      begin
        AReason := 'setting "' + AKey + '" needs a number and "' +
          ACandidate + '" was refused.';
        Exit(False);
      end;
    esvFlag:
      if (LowerCase(Trim(ACandidate)) <> 'true') and
        (LowerCase(Trim(ACandidate)) <> 'false') then
      begin
        AReason := 'setting "' + AKey + '" needs true or false and "' +
          ACandidate + '" was refused.';
        Exit(False);
      end;
  end;
  AReason := '';
  Result := True;
end;

end.
