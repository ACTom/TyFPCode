unit tyfpcode.ext.devprofile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtDevProfile = class
  private
    FNormalRoot: string;
    FRoot: string;
    function NormalizedRoot: string;
    function NormalizedNormal: string;
    function IsWithin(const ABase, APath: string): Boolean;
  public
    procedure SetRoot(const ARoot: string);
    procedure SetNormalRoot(const ANormal: string);
    function ExtensionsRoot: string;
    function StateRoot: string;
    function LogsRoot: string;
    function TracesRoot: string;
    function TryJoin(const ABase, ARel: string; out AFull,
      AReason: string): Boolean;
    function IsUnderDev(const APath: string): Boolean;
    function IsUnderNormal(const APath: string): Boolean;
  end;

implementation

procedure TTyExtDevProfile.SetRoot(const ARoot: string);
begin
  FRoot := ARoot;
end;

procedure TTyExtDevProfile.SetNormalRoot(const ANormal: string);
begin
  FNormalRoot := ANormal;
end;

function TTyExtDevProfile.NormalizedRoot: string;
begin
  Result := IncludeTrailingPathDelimiter(ExpandFileName(FRoot));
end;

function TTyExtDevProfile.NormalizedNormal: string;
begin
  if Trim(FNormalRoot) = '' then
    Exit('');
  Result := IncludeTrailingPathDelimiter(ExpandFileName(FNormalRoot));
end;

function TTyExtDevProfile.IsWithin(const ABase, APath: string): Boolean;
var
  Base, Full: string;
begin
  Base := IncludeTrailingPathDelimiter(ExpandFileName(ABase));
  Full := ExpandFileName(APath);
  Result := (Pos(Base, Full) = 1) or (Full = Copy(Base, 1,
    Length(Base) - 1));
end;

function TTyExtDevProfile.ExtensionsRoot: string;
begin
  Result := NormalizedRoot + 'extensions';
end;

function TTyExtDevProfile.StateRoot: string;
begin
  Result := NormalizedRoot + 'state';
end;

function TTyExtDevProfile.LogsRoot: string;
begin
  Result := NormalizedRoot + 'logs';
end;

function TTyExtDevProfile.TracesRoot: string;
begin
  Result := NormalizedRoot + 'traces';
end;

function TTyExtDevProfile.TryJoin(const ABase, ARel: string;
  out AFull, AReason: string): Boolean;
var
  Base: string;
  Index: Integer;
  Part: string;
  Parts: TStringList;
begin
  AFull := '';
  AReason := '';
  if Trim(ARel) = '' then
  begin
    AReason := 'the relative path is empty and was refused.';
    Exit(False);
  end;
  if (ARel[1] = '\') or (ARel[1] = '/') then
  begin
    AReason := 'rooted path "' + ARel + '" escapes and was refused.';
    Exit(False);
  end;
  if (Length(ARel) >= 2) and (ARel[2] = ':') then
  begin
    AReason := 'rooted path "' + ARel + '" escapes and was refused.';
    Exit(False);
  end;
  Parts := TStringList.Create;
  try
    Part := '';
    for Index := 1 to Length(ARel) do
      if (ARel[Index] = '\') or (ARel[Index] = '/') then
      begin
        Parts.Add(Part);
        Part := '';
      end
      else
        Part := Part + ARel[Index];
    Parts.Add(Part);
    for Index := 0 to Parts.Count - 1 do
      if Parts[Index] = '..' then
      begin
        AReason := 'dotdot escape "' + ARel + '" escapes and was refused.';
        Exit(False);
      end;
  finally
    Parts.Free;
  end;
  Base := IncludeTrailingPathDelimiter(ExpandFileName(ABase));
  AFull := ExpandFileName(Base + ARel);
  if not IsWithin(Base, AFull) then
  begin
    AReason := 'path "' + ARel + '" escapes "' + Base +
      '" and was refused.';
    AFull := '';
    Exit(False);
  end;
  Result := True;
end;

function TTyExtDevProfile.IsUnderDev(const APath: string): Boolean;
begin
  if Trim(FRoot) = '' then
    Exit(False);
  Result := IsWithin(NormalizedRoot, APath);
end;

function TTyExtDevProfile.IsUnderNormal(const APath: string): Boolean;
begin
  if Trim(FNormalRoot) = '' then
    Exit(False);
  Result := IsWithin(NormalizedNormal, APath);
end;

end.
