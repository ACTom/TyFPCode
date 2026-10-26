unit tyfpcode.ops.profiles;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsProfiles = class
  private
    FScopes: array of string;
    FKeys: array of string;
    FValues: array of string;
    FNormalRoot: string;
    FTempRoot: string;
    FPortableRoot: string;
    function ScopeRank(const AScope: string): Integer;
    function IndexOf(const AScope, AKey: string): Integer;
    function Normalized(const APath: string): string;
    function IsWithin(const ABase, APath: string): Boolean;
  public
    procedure SetScopeValue(const AScope, AKey, AValue: string);
    function HasScopeValue(const AScope, AKey: string): Boolean;
    function TryResolve(const AKey: string; out AValue,
      AProvenance: string): Boolean;
    procedure SetNormalRoot(const ARoot: string);
    procedure SetTempRoot(const ARoot: string);
    function TryWriteTemp(const ARel, AContent: string;
      out AReason: string): Boolean;
    function IsTempUnderNormal: Boolean;
    function IsNormalUnderTemp: Boolean;
    function TryMigrate(AValidateOk: Boolean;
      out AReason: string): Boolean;
    procedure SetPortableRoot(const ARoot: string);
    function IsPortableReference(const APath: string): Boolean;
  end;

implementation

function TTyOpsProfiles.ScopeRank(const AScope: string): Integer;
begin
  if SameText(AScope, 'session') then Exit(6);
  if SameText(AScope, 'configuration') then Exit(5);
  if SameText(AScope, 'project') then Exit(4);
  if SameText(AScope, 'workspace') then Exit(3);
  if SameText(AScope, 'user') then Exit(2);
  if SameText(AScope, 'policy') then Exit(1);
  Result := 0;
end;

function TTyOpsProfiles.IndexOf(const AScope, AKey: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FScopes) do
    if SameText(FScopes[I], AScope) and SameText(FKeys[I], AKey) then
      Exit(I);
  Result := -1;
end;

function TTyOpsProfiles.Normalized(const APath: string): string;
begin
  Result := IncludeTrailingPathDelimiter(ExpandFileName(APath));
end;

function TTyOpsProfiles.IsWithin(const ABase, APath: string): Boolean;
var
  Base, Full: string;
begin
  Base := Normalized(ABase);
  Full := ExpandFileName(APath);
  Result := (Pos(Base, Full) = 1) or (Full = Copy(Base, 1, Length(Base) - 1));
end;

procedure TTyOpsProfiles.SetScopeValue(const AScope, AKey,
  AValue: string);
var
  At: Integer;
begin
  At := IndexOf(AScope, AKey);
  if At >= 0 then
  begin
    FValues[At] := AValue;
    Exit;
  end;
  At := Length(FScopes);
  SetLength(FScopes, At + 1);
  SetLength(FKeys, At + 1);
  SetLength(FValues, At + 1);
  FScopes[At] := LowerCase(AScope);
  FKeys[At] := AKey;
  FValues[At] := AValue;
end;

function TTyOpsProfiles.HasScopeValue(const AScope, AKey: string): Boolean;
begin
  Result := IndexOf(AScope, AKey) >= 0;
end;

function TTyOpsProfiles.TryResolve(const AKey: string; out AValue,
  AProvenance: string): Boolean;
var
  I, Best: Integer;
begin
  AValue := '';
  AProvenance := '';
  Best := -1;
  for I := 0 to High(FKeys) do
    if SameText(FKeys[I], AKey) then
      if (Best < 0) or (ScopeRank(FScopes[I]) > ScopeRank(FScopes[Best])) then
        Best := I;
  if Best < 0 then
    Exit(False);
  AValue := FValues[Best];
  AProvenance := FScopes[Best];
  Result := True;
end;

procedure TTyOpsProfiles.SetNormalRoot(const ARoot: string);
begin
  FNormalRoot := ARoot;
end;

procedure TTyOpsProfiles.SetTempRoot(const ARoot: string);
begin
  FTempRoot := ARoot;
end;

function TTyOpsProfiles.TryWriteTemp(const ARel, AContent: string;
  out AReason: string): Boolean;
begin
  if Trim(FTempRoot) = '' then
  begin
    AReason := 'the temporary profile root is empty and was refused.';
    Exit(False);
  end;
  if Trim(ARel) = '' then
  begin
    AReason := 'the relative path is empty and was refused.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

function TTyOpsProfiles.IsTempUnderNormal: Boolean;
begin
  if (Trim(FTempRoot) = '') or (Trim(FNormalRoot) = '') then
    Exit(False);
  Result := IsWithin(FNormalRoot, FTempRoot);
end;

function TTyOpsProfiles.IsNormalUnderTemp: Boolean;
begin
  if (Trim(FTempRoot) = '') or (Trim(FNormalRoot) = '') then
    Exit(False);
  Result := IsWithin(FTempRoot, FNormalRoot);
end;

function TTyOpsProfiles.TryMigrate(AValidateOk: Boolean;
  out AReason: string): Boolean;
begin
  if not AValidateOk then
  begin
    AReason := 'migration validation failed so migration was refused.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

procedure TTyOpsProfiles.SetPortableRoot(const ARoot: string);
begin
  FPortableRoot := ARoot;
end;

function TTyOpsProfiles.IsPortableReference(const APath: string): Boolean;
begin
  if Trim(APath) = '' then
    Exit(False);
  if (APath[1] = '\') or (APath[1] = '/') then
    Exit(False);
  if (Length(APath) >= 2) and (APath[2] = ':') then
    Exit(False);
  if Pos('..', APath) > 0 then
    Exit(False);
  Result := True;
end;

end.
