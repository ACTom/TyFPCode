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
  end;

  TTyPackage = class
  private
    FFiles: array of TTyPackageFile;
    FName: string;
    FOriginalBytes: RawByteString;
    FPackageKind: string;
    FPath: string;
    FRequired: array of string;
    FRoot: string;
    function GetFile(AIndex: Integer): TTyPackageFile;
    function GetFileCount: Integer;
    function GetRequired(AIndex: Integer): string;
    function GetRequiredCount: Integer;
  public
    constructor Create(const APath, ARoot: string;
      const AOriginalBytes: RawByteString);
    procedure AddFile(const APath, AUnitName: string; AFileExists: Boolean);
    procedure AddRequired(const AName: string);
    procedure SetName(const AValue: string);
    procedure SetPackageKind(const AValue: string);
    property FileCount: Integer read GetFileCount;
    property Files[AIndex: Integer]: TTyPackageFile read GetFile;
    property Name: string read FName;
    property OriginalBytes: RawByteString read FOriginalBytes;
    property PackageKind: string read FPackageKind;
    property Path: string read FPath;
    property RequiredCount: Integer read GetRequiredCount;
    property Required[AIndex: Integer]: string read GetRequired;
    property Root: string read FRoot;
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
  AFileExists: Boolean);
begin
  SetLength(FFiles, Length(FFiles) + 1);
  FFiles[High(FFiles)].Path := APath;
  FFiles[High(FFiles)].UnitName := AUnitName;
  FFiles[High(FFiles)].FileExists := AFileExists;
end;

procedure TTyPackage.AddRequired(const AName: string);
begin
  SetLength(FRequired, Length(FRequired) + 1);
  FRequired[High(FRequired)] := AName;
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
