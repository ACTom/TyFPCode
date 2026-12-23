unit tyfpcode.core.package;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyPackageFile = record
    Path: string;
    UnitName: string;
    FileExists: Boolean;
    Registers: Boolean;
  end;

  TTyPackage = class
  private
    FFiles: array of TTyPackageFile;
    FName: string;
    FOriginalBytes: RawByteString;
    FPackageKind: string;
    FPath: string;
    FIncludePaths: array of string;
    FRequired: array of string;
    FRequiredDefaults: array of string;
    FRoot: string;
    FUnitPaths: array of string;
    function GetFile(AIndex: Integer): TTyPackageFile;
    function GetFileCount: Integer;
    function GetIncludePath(AIndex: Integer): string;
    function GetIncludePathCount: Integer;
    function GetRequired(AIndex: Integer): string;
    function GetRequiredCount: Integer;
    function GetRequiredDefaultPath(AIndex: Integer): string;
    function GetUnitPath(AIndex: Integer): string;
    function GetUnitPathCount: Integer;
  public
    constructor Create(const APath, ARoot: string;
      const AOriginalBytes: RawByteString);
    procedure AddFile(const APath, AUnitName: string; AFileExists: Boolean;
      ARegisters: Boolean = False);
    procedure AddIncludePath(const APath: string);
    procedure AddRequired(const AName: string;
      const ADefaultPath: string = '');
    procedure AddUnitPath(const APath: string);
    procedure SetName(const AValue: string);
    procedure SetPackageKind(const AValue: string);
    property FileCount: Integer read GetFileCount;
    property Files[AIndex: Integer]: TTyPackageFile read GetFile;
    property IncludePathCount: Integer read GetIncludePathCount;
    property IncludePaths[AIndex: Integer]: string read GetIncludePath;
    property Name: string read FName;
    property OriginalBytes: RawByteString read FOriginalBytes;
    property PackageKind: string read FPackageKind;
    property Path: string read FPath;
    property RequiredCount: Integer read GetRequiredCount;
    property Required[AIndex: Integer]: string read GetRequired;
    property RequiredDefaultPaths[AIndex: Integer]: string
      read GetRequiredDefaultPath;
    property Root: string read FRoot;
    property UnitPathCount: Integer read GetUnitPathCount;
    property UnitPaths[AIndex: Integer]: string read GetUnitPath;
  end;

implementation

constructor TTyPackage.Create(const APath, ARoot: string;
  const AOriginalBytes: RawByteString);
begin
  inherited Create;
  FPath := APath;
  FRoot := ExcludeTrailingPathDelimiter(ARoot);
  FOriginalBytes := AOriginalBytes;
end;

function TTyPackage.GetFile(AIndex: Integer): TTyPackageFile;
begin
  Result := FFiles[AIndex];
end;

function TTyPackage.GetFileCount: Integer;
begin
  Result := Length(FFiles);
end;

function TTyPackage.GetRequired(AIndex: Integer): string;
begin
  Result := FRequired[AIndex];
end;

function TTyPackage.GetRequiredCount: Integer;
begin
  Result := Length(FRequired);
end;

procedure TTyPackage.AddFile(const APath, AUnitName: string;
  AFileExists: Boolean; ARegisters: Boolean);
begin
  SetLength(FFiles, Length(FFiles) + 1);
  FFiles[High(FFiles)].Path := APath;
  FFiles[High(FFiles)].UnitName := AUnitName;
  FFiles[High(FFiles)].FileExists := AFileExists;
  FFiles[High(FFiles)].Registers := ARegisters;
end;

procedure TTyPackage.AddRequired(const AName: string;
  const ADefaultPath: string);
begin
  SetLength(FRequired, Length(FRequired) + 1);
  FRequired[High(FRequired)] := AName;
  SetLength(FRequiredDefaults, Length(FRequiredDefaults) + 1);
  FRequiredDefaults[High(FRequiredDefaults)] := ADefaultPath;
end;

procedure TTyPackage.AddIncludePath(const APath: string);
begin
  SetLength(FIncludePaths, Length(FIncludePaths) + 1);
  FIncludePaths[High(FIncludePaths)] := APath;
end;

procedure TTyPackage.AddUnitPath(const APath: string);
begin
  SetLength(FUnitPaths, Length(FUnitPaths) + 1);
  FUnitPaths[High(FUnitPaths)] := APath;
end;

function TTyPackage.GetIncludePath(AIndex: Integer): string;
begin
  Result := FIncludePaths[AIndex];
end;

function TTyPackage.GetIncludePathCount: Integer;
begin
  Result := Length(FIncludePaths);
end;

function TTyPackage.GetRequiredDefaultPath(AIndex: Integer): string;
begin
  Result := FRequiredDefaults[AIndex];
end;

function TTyPackage.GetUnitPath(AIndex: Integer): string;
begin
  Result := FUnitPaths[AIndex];
end;

function TTyPackage.GetUnitPathCount: Integer;
begin
  Result := Length(FUnitPaths);
end;

procedure TTyPackage.SetName(const AValue: string);
begin
  FName := AValue;
end;

procedure TTyPackage.SetPackageKind(const AValue: string);
begin
  FPackageKind := AValue;
end;

end.
