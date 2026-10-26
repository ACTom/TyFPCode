unit tyfpcode.core.projectgroup;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyProjectGroupTarget = record
    Path: string;
    FileExists: Boolean;
    BuildModes: array of string;
  end;

  TTyProjectGroup = class
  private
    FOriginalBytes: RawByteString;
    FPath: string;
    FRoot: string;
    FTargets: array of TTyProjectGroupTarget;
    function GetTarget(AIndex: Integer): TTyProjectGroupTarget;
    function GetTargetCount: Integer;
  public
    constructor Create(const APath, ARoot: string;
      const AOriginalBytes: RawByteString);
    procedure AddTarget(const APath: string; AFileExists: Boolean;
      const AModes: array of string);
    property OriginalBytes: RawByteString read FOriginalBytes;
    property Path: string read FPath;
    property Root: string read FRoot;
    property TargetCount: Integer read GetTargetCount;
    property Targets[AIndex: Integer]: TTyProjectGroupTarget read GetTarget;
  end;

implementation

constructor TTyProjectGroup.Create(const APath, ARoot: string;
  const AOriginalBytes: RawByteString);
begin
  inherited Create;
  FPath := APath;
  FRoot := ExcludeTrailingPathDelimiter(ARoot);
  FOriginalBytes := AOriginalBytes;
end;

function TTyProjectGroup.GetTarget(AIndex: Integer): TTyProjectGroupTarget;
begin
  Result := FTargets[AIndex];
end;

function TTyProjectGroup.GetTargetCount: Integer;
begin
  Result := Length(FTargets);
end;

procedure TTyProjectGroup.AddTarget(const APath: string; AFileExists: Boolean;
  const AModes: array of string);
var
  Index: Integer;
begin
  SetLength(FTargets, Length(FTargets) + 1);
  FTargets[High(FTargets)].Path := APath;
  FTargets[High(FTargets)].FileExists := AFileExists;
  SetLength(FTargets[High(FTargets)].BuildModes, Length(AModes));
  for Index := 0 to High(AModes) do
    FTargets[High(FTargets)].BuildModes[Index] := AModes[Index];
end;

end.
