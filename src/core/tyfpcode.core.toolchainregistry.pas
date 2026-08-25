unit tyfpcode.core.toolchainregistry;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.toolchain;

type
  TTyToolchainRegistry = class
  private
    FIdentities: array of TFpcToolchainIdentity;
    function GetCount: Integer;
    function GetIdentity(AIndex: Integer): TFpcToolchainIdentity;
  public
    destructor Destroy; override;
    function Contains(const AId: string): Boolean;
    function IndexOf(const AId: string): Integer;
    function RegisterIdentity(const AIdentity: TFpcToolchainIdentity): string;
    function TryFind(const AId: string;
      out AIdentity: TFpcToolchainIdentity): Boolean;
    function TryFirstValid(out AIdentity: TFpcToolchainIdentity): Boolean;
    procedure Clear;
    property Count: Integer read GetCount;
    property Identities[AIndex: Integer]: TFpcToolchainIdentity
      read GetIdentity; default;
  end;

implementation

type
  ETyToolchainRegistryError = class(Exception);

destructor TTyToolchainRegistry.Destroy;
begin
  SetLength(FIdentities, 0);
  inherited Destroy;
end;

function TTyToolchainRegistry.GetCount: Integer;
begin
  Result := Length(FIdentities);
end;

function TTyToolchainRegistry.GetIdentity(
  AIndex: Integer): TFpcToolchainIdentity;
begin
  if (AIndex < 0) or (AIndex >= Length(FIdentities)) then
    raise ETyToolchainRegistryError.Create(
      'Toolchain identity index out of range: ' + IntToStr(AIndex));
  Result := FIdentities[AIndex];
end;

function TTyToolchainRegistry.IndexOf(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FIdentities) do
    if SameText(FIdentities[I].Id, AId) then
      Exit(I);
  Result := -1;
end;

function TTyToolchainRegistry.Contains(const AId: string): Boolean;
begin
  Result := IndexOf(AId) >= 0;
end;

function TTyToolchainRegistry.RegisterIdentity(
  const AIdentity: TFpcToolchainIdentity): string;
var
  Existing: Integer;
begin
  if AIdentity.Id = '' then
    raise ETyToolchainRegistryError.Create(
      'A Toolchain identity without an ID cannot be registered.');
  Existing := IndexOf(AIdentity.Id);
  if Existing >= 0 then
    Exit(FIdentities[Existing].Id);
  SetLength(FIdentities, Length(FIdentities) + 1);
  FIdentities[High(FIdentities)] := AIdentity;
  Result := AIdentity.Id;
end;

function TTyToolchainRegistry.TryFind(const AId: string;
  out AIdentity: TFpcToolchainIdentity): Boolean;
var
  Found: Integer;
begin
  AIdentity := Default(TFpcToolchainIdentity);
  Found := IndexOf(AId);
  Result := Found >= 0;
  if Result then
    AIdentity := FIdentities[Found];
end;

function TTyToolchainRegistry.TryFirstValid(
  out AIdentity: TFpcToolchainIdentity): Boolean;
var
  I: Integer;
begin
  AIdentity := Default(TFpcToolchainIdentity);
  for I := 0 to High(FIdentities) do
    if FIdentities[I].IsValid then
    begin
      AIdentity := FIdentities[I];
      Exit(True);
    end;
  Result := False;
end;

procedure TTyToolchainRegistry.Clear;
begin
  SetLength(FIdentities, 0);
end;

end.
