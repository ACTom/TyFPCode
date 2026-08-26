unit tyfpcode.core.project;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyProjectUnit = record
    Path: string;
    UnitName: string;
    FileExists: Boolean;
  end;

  TTyProjectBuildMode = record
    Name: string;
    IsDefault: Boolean;
    TargetPath: string;
  end;

  TTyProject = class
  private
    FBuildModes: array of TTyProjectBuildMode;
    FOriginalBytes: RawByteString;
    FPackages: array of string;
    FPath: string;
    FRoot: string;
    FTargetPath: string;
    FTitle: string;
    FUnits: array of TTyProjectUnit;
    function GetBuildMode(AIndex: Integer): TTyProjectBuildMode;
    function GetBuildModeCount: Integer;
    function GetPackage(AIndex: Integer): string;
    function GetPackageCount: Integer;
    function GetUnit(AIndex: Integer): TTyProjectUnit;
    function GetUnitCount: Integer;
  public
    constructor Create(const APath, ARoot: string;
      const AOriginalBytes: RawByteString);
    function DefaultBuildModeName: string;
    function IndexOfUnitPath(const APath: string): Integer;
    function MainUnitPath: string;
    function TargetPathForMode(const AModeName: string): string;
    procedure AddBuildMode(const AName: string; AIsDefault: Boolean;
      const ATargetPath: string);
    procedure AddPackage(const AName: string);
    procedure AddUnit(const APath, AUnitName: string; AFileExists: Boolean);
    procedure SetTargetPath(const AValue: string);
    procedure SetTitle(const AValue: string);
    property BuildModeCount: Integer read GetBuildModeCount;
    property BuildModes[AIndex: Integer]: TTyProjectBuildMode
      read GetBuildMode;
    property OriginalBytes: RawByteString read FOriginalBytes;
    property PackageCount: Integer read GetPackageCount;
    property Packages[AIndex: Integer]: string read GetPackage;
    property Path: string read FPath;
    property Root: string read FRoot;
    property TargetPath: string read FTargetPath;
    property Title: string read FTitle;
    property UnitCount: Integer read GetUnitCount;
    property Units[AIndex: Integer]: TTyProjectUnit read GetUnit;
  end;

implementation

constructor TTyProject.Create(const APath, ARoot: string;
  const AOriginalBytes: RawByteString);
begin
  inherited Create;
  FPath := APath;
  FRoot := ExcludeTrailingPathDelimiter(ARoot);
  FOriginalBytes := AOriginalBytes;
end;

function TTyProject.GetBuildMode(AIndex: Integer): TTyProjectBuildMode;
begin
  Result := FBuildModes[AIndex];
end;

function TTyProject.GetBuildModeCount: Integer;
begin
  Result := Length(FBuildModes);
end;

function TTyProject.GetPackage(AIndex: Integer): string;
begin
  Result := FPackages[AIndex];
end;

function TTyProject.GetPackageCount: Integer;
begin
  Result := Length(FPackages);
end;

function TTyProject.GetUnit(AIndex: Integer): TTyProjectUnit;
begin
  Result := FUnits[AIndex];
end;

function TTyProject.GetUnitCount: Integer;
begin
  Result := Length(FUnits);
end;

function TTyProject.DefaultBuildModeName: string;
var
  Index: Integer;
begin
  for Index := 0 to High(FBuildModes) do
    if FBuildModes[Index].IsDefault then
      Exit(FBuildModes[Index].Name);
  if Length(FBuildModes) > 0 then
    Exit(FBuildModes[0].Name);
  Result := '';
end;

function TTyProject.IndexOfUnitPath(const APath: string): Integer;
var
  Index: Integer;
  Wanted: string;
begin
  Wanted := ExpandFileName(APath);
  for Index := 0 to High(FUnits) do
    if SameFileName(FUnits[Index].Path, Wanted) then
      Exit(Index);
  Result := -1;
end;

function TTyProject.MainUnitPath: string;
begin
  if Length(FUnits) = 0 then
    Exit('');
  Result := FUnits[0].Path;
end;

function TTyProject.TargetPathForMode(const AModeName: string): string;
var
  Index: Integer;
begin
  for Index := 0 to High(FBuildModes) do
    if SameText(FBuildModes[Index].Name, AModeName) and
      (FBuildModes[Index].TargetPath <> '') then
      Exit(FBuildModes[Index].TargetPath);
  Result := FTargetPath;
end;

procedure TTyProject.AddBuildMode(const AName: string; AIsDefault: Boolean;
  const ATargetPath: string);
begin
  SetLength(FBuildModes, Length(FBuildModes) + 1);
  FBuildModes[High(FBuildModes)].Name := AName;
  FBuildModes[High(FBuildModes)].IsDefault := AIsDefault;
  FBuildModes[High(FBuildModes)].TargetPath := ATargetPath;
end;

procedure TTyProject.AddPackage(const AName: string);
begin
  SetLength(FPackages, Length(FPackages) + 1);
  FPackages[High(FPackages)] := AName;
end;

procedure TTyProject.AddUnit(const APath, AUnitName: string;
  AFileExists: Boolean);
begin
  SetLength(FUnits, Length(FUnits) + 1);
  FUnits[High(FUnits)].Path := APath;
  FUnits[High(FUnits)].UnitName := AUnitName;
  FUnits[High(FUnits)].FileExists := AFileExists;
end;

procedure TTyProject.SetTargetPath(const AValue: string);
begin
  FTargetPath := AValue;
end;

procedure TTyProject.SetTitle(const AValue: string);
begin
  FTitle := AValue;
end;

end.
