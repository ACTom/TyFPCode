unit tyfpcode.core.version;

{$mode objfpc}{$H+}

interface

function TyFPCodeVersion: string;
function TyFPCodeFullVersion: string;

implementation

uses
  Classes, SysUtils, fileinfo
  {$IFDEF WINDOWS}, winpeimagereader{$ENDIF}
  {$IFDEF LINUX}, elfreader{$ENDIF}
  {$IFDEF DARWIN}, machoreader{$ENDIF};

const
  UnknownStamp = 'unknown';
  UnknownVersion = '0.0.0.0';
  BuiltGitRevision = {$I %TYFPCODE_GIT_REVISION%};
  BuiltDependencyFingerprint = {$I %TYFPCODE_DEPENDENCY_FINGERPRINT%};

function StampOrUnknown(const AStamp: string): string;
begin
  if AStamp = '' then
    Result := UnknownStamp
  else
    Result := AStamp;
end;

function TyFPCodeVersion: string;
var
  Info: TFileVersionInfo;
begin
  Result := UnknownVersion;
  Info := TFileVersionInfo.Create(nil);
  try
    try
      Info.ReadFileInfo;
      if Info.VersionStrings.Values['FileVersion'] <> '' then
        Result := Info.VersionStrings.Values['FileVersion'];
    except
      on Exception do
        Result := UnknownVersion;
    end;
  finally
    Info.Free;
  end;
end;

function TyFPCodeFullVersion: string;
begin
  Result := TyFPCodeVersion + ' (git ' + StampOrUnknown(BuiltGitRevision) +
    '; dependencies ' + StampOrUnknown(BuiltDependencyFingerprint) + ')';
end;

end.
