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
    ComponentName: string;
    BaseClass: string;
  end;

  TTyProjectOutput = record
    TargetPath: string;
    UnitFolder: string;
    KeepsName: Boolean;
    IsLibrary: Boolean;
    Cpu: string;
    Os: string;
  end;

  TTyProjectBuildMode = record
    Name: string;
    IsDefault: Boolean;
    HasOptions: Boolean;
    Defines: TStringArray;
    Output: TTyProjectOutput;
  end;

  TTyProjectUnitList = array of TTyProjectUnit;
  TTyProjectBuildModes = array of TTyProjectBuildMode;

  TTyProjectRun = record
    Parameters: string;
    WorkingFolder: string;
    HostProgram: string;
    Environment: TStringArray;
  end;

  TTyProject = class
  private
    FBuildModes: TTyProjectBuildModes;
    FDefines: TStringArray;
    FIncludePaths: TStringArray;
    FOriginalBytes: RawByteString;
    FOutput: TTyProjectOutput;
    FUnitPaths: TStringArray;
    FPackageDefaults: TStringArray;
    FPackages: TStringArray;
    FPath: string;
    FRoot: string;
    FRun: TTyProjectRun;
    FTitle: string;
    FUnits: TTyProjectUnitList;
    function GetBuildMode(AIndex: Integer): TTyProjectBuildMode;
    function GetBuildModeCount: Integer;
    function GetDefine(AIndex: Integer): string;
    function GetDefineCount: Integer;
    function GetIncludePath(AIndex: Integer): string;
    function GetIncludePathCount: Integer;
    function GetUnitPath(AIndex: Integer): string;
    function GetUnitPathCount: Integer;
    function GetPackage(AIndex: Integer): string;
    function GetPackageCount: Integer;
    function GetPackageDefaultPath(AIndex: Integer): string;
    function GetUnit(AIndex: Integer): TTyProjectUnit;
    function GetUnitCount: Integer;
  public
    constructor Create(const APath, ARoot: string;
      const AOriginalBytes: RawByteString);
    procedure Assume(const AOther: TTyProject);
    function DefaultBuildModeName: string;
    function DefinesFor(const AModeName: string): TStringArray;
    function IndexOfUnitPath(const APath: string): Integer;
    function MainUnitPath: string;
    function OutputFor(const AModeName: string): TTyProjectOutput;
    function TargetPathForMode(const AModeName: string): string;
    procedure AddBuildMode(const AName: string; AIsDefault: Boolean);
    procedure AddDefine(const AName: string);
    procedure AddIncludePath(const APath: string);
    procedure SetModeOptions(const ADefines: TStringArray;
      const AOutput: TTyProjectOutput);
    procedure SetOutput(const AOutput: TTyProjectOutput);
    procedure AddPackage(const AName: string;
      const ADefaultPath: string = '');
    procedure AddUnitPath(const APath: string);
    procedure AddUnit(const APath, AUnitName: string; AFileExists: Boolean;
      const AComponentName: string = ''; const ABaseClass: string = '');
    procedure RemoveUnit(AIndex: Integer);
    procedure SetComponentName(AIndex: Integer; const AName: string);
    procedure SetRun(const ARun: TTyProjectRun);
    procedure SetTitle(const AValue: string);
    property BuildModeCount: Integer read GetBuildModeCount;
    property BuildModes[AIndex: Integer]: TTyProjectBuildMode
      read GetBuildMode;
    property DefineCount: Integer read GetDefineCount;
    property Defines[AIndex: Integer]: string read GetDefine;
    property IncludePathCount: Integer read GetIncludePathCount;
    property IncludePaths[AIndex: Integer]: string read GetIncludePath;
    property OriginalBytes: RawByteString read FOriginalBytes;
    property PackageCount: Integer read GetPackageCount;
    property Packages[AIndex: Integer]: string read GetPackage;
    property PackageDefaultPaths[AIndex: Integer]: string
      read GetPackageDefaultPath;
    property Path: string read FPath;
    property Root: string read FRoot;
    property Run: TTyProjectRun read FRun;
    property Title: string read FTitle;
    property UnitCount: Integer read GetUnitCount;
    property UnitPathCount: Integer read GetUnitPathCount;
    property UnitPaths[AIndex: Integer]: string read GetUnitPath;
    property Units[AIndex: Integer]: TTyProjectUnit read GetUnit;
  end;

implementation

uses
  tyfpcode.core.paths;

constructor TTyProject.Create(const APath, ARoot: string;
  const AOriginalBytes: RawByteString);
begin
  inherited Create;
  FPath := APath;
  FRoot := ExcludeTrailingPathDelimiter(ARoot);
  FOriginalBytes := AOriginalBytes;
end;

procedure TTyProject.Assume(const AOther: TTyProject);
begin
  FBuildModes := AOther.FBuildModes;
  FDefines := AOther.FDefines;
  FIncludePaths := AOther.FIncludePaths;
  FOriginalBytes := AOther.FOriginalBytes;
  FOutput := AOther.FOutput;
  FUnitPaths := AOther.FUnitPaths;
  FPackageDefaults := AOther.FPackageDefaults;
  FPackages := AOther.FPackages;
  FRun := AOther.FRun;
  FTitle := AOther.FTitle;
  FUnits := AOther.FUnits;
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

function TTyProject.GetPackageDefaultPath(AIndex: Integer): string;
begin
  Result := FPackageDefaults[AIndex];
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

function TTyProject.DefinesFor(const AModeName: string): TStringArray;
var
  Index: Integer;
begin
  for Index := 0 to High(FBuildModes) do
    if SameText(FBuildModes[Index].Name, AModeName) and
      FBuildModes[Index].HasOptions then
      Exit(FBuildModes[Index].Defines);
  SetLength(Result, Length(FDefines));
  for Index := 0 to High(FDefines) do
    Result[Index] := FDefines[Index];
end;

procedure TTyProject.RemoveUnit(AIndex: Integer);
begin
  Delete(FUnits, AIndex, 1);
end;

function TTyProject.IndexOfUnitPath(const APath: string): Integer;
var
  Index: Integer;
  Wanted: string;
begin
  Wanted := ExpandedPath(APath);
  for Index := 0 to High(FUnits) do
    if SameExpandedPath(FUnits[Index].Path, Wanted) then
      Exit(Index);
  Result := -1;
end;

function TTyProject.MainUnitPath: string;
begin
  if Length(FUnits) = 0 then
    Exit('');
  Result := FUnits[0].Path;
end;

function TTyProject.OutputFor(const AModeName: string): TTyProjectOutput;
var
  Folder: string;
  Index: Integer;
begin
  Result := FOutput;
  for Index := 0 to High(FBuildModes) do
    if SameText(FBuildModes[Index].Name, AModeName) and
      FBuildModes[Index].HasOptions then
      Result := FBuildModes[Index].Output;
  if (Result.TargetPath <> '') or (MainUnitPath = '') then
    Exit;
  Folder := Result.UnitFolder;
  if Folder = '' then
    Folder := FRoot;
  Result.TargetPath := IncludeTrailingPathDelimiter(Folder) +
    ChangeFileExt(ExtractFileName(MainUnitPath), '');
end;

function TTyProject.TargetPathForMode(const AModeName: string): string;
begin
  Result := OutputFor(AModeName).TargetPath;
end;

procedure TTyProject.AddBuildMode(const AName: string; AIsDefault: Boolean);
begin
  SetLength(FBuildModes, Length(FBuildModes) + 1);
  FBuildModes[High(FBuildModes)].Name := AName;
  FBuildModes[High(FBuildModes)].IsDefault := AIsDefault;
end;

procedure TTyProject.SetModeOptions(const ADefines: TStringArray;
  const AOutput: TTyProjectOutput);
begin
  FBuildModes[High(FBuildModes)].HasOptions := True;
  FBuildModes[High(FBuildModes)].Defines := ADefines;
  FBuildModes[High(FBuildModes)].Output := AOutput;
end;

procedure TTyProject.SetOutput(const AOutput: TTyProjectOutput);
begin
  FOutput := AOutput;
end;

function TTyProject.GetDefine(AIndex: Integer): string;
begin
  Result := FDefines[AIndex];
end;

function TTyProject.GetDefineCount: Integer;
begin
  Result := Length(FDefines);
end;

function TTyProject.GetIncludePath(AIndex: Integer): string;
begin
  Result := FIncludePaths[AIndex];
end;

function TTyProject.GetIncludePathCount: Integer;
begin
  Result := Length(FIncludePaths);
end;

function TTyProject.GetUnitPath(AIndex: Integer): string;
begin
  Result := FUnitPaths[AIndex];
end;

function TTyProject.GetUnitPathCount: Integer;
begin
  Result := Length(FUnitPaths);
end;

procedure TTyProject.AddDefine(const AName: string);
begin
  SetLength(FDefines, Length(FDefines) + 1);
  FDefines[High(FDefines)] := AName;
end;

procedure TTyProject.AddIncludePath(const APath: string);
begin
  SetLength(FIncludePaths, Length(FIncludePaths) + 1);
  FIncludePaths[High(FIncludePaths)] := APath;
end;

procedure TTyProject.AddUnitPath(const APath: string);
begin
  SetLength(FUnitPaths, Length(FUnitPaths) + 1);
  FUnitPaths[High(FUnitPaths)] := APath;
end;

procedure TTyProject.AddPackage(const AName: string;
  const ADefaultPath: string);
begin
  SetLength(FPackages, Length(FPackages) + 1);
  FPackages[High(FPackages)] := AName;
  SetLength(FPackageDefaults, Length(FPackageDefaults) + 1);
  FPackageDefaults[High(FPackageDefaults)] := ADefaultPath;
end;

procedure TTyProject.SetComponentName(AIndex: Integer; const AName: string);
begin
  FUnits[AIndex].ComponentName := AName;
end;

procedure TTyProject.AddUnit(const APath, AUnitName: string;
  AFileExists: Boolean; const AComponentName: string;
  const ABaseClass: string);
begin
  SetLength(FUnits, Length(FUnits) + 1);
  FUnits[High(FUnits)].Path := APath;
  FUnits[High(FUnits)].UnitName := AUnitName;
  FUnits[High(FUnits)].FileExists := AFileExists;
  FUnits[High(FUnits)].ComponentName := AComponentName;
  FUnits[High(FUnits)].BaseClass := ABaseClass;
end;

procedure TTyProject.SetRun(const ARun: TTyProjectRun);
begin
  FRun := ARun;
end;

procedure TTyProject.SetTitle(const AValue: string);
begin
  FTitle := AValue;
end;

end.
