unit tyfpcode.core.version;

{$mode objfpc}{$H+}

interface

function TyFPCodeFullVersion: string;

implementation

{$I tyfpcode.version.inc}

function TyFPCodeFullVersion: string;
begin
  Result := TyFPCodeVersion + ' (git ' + TyFPCodeGitRevision + '; dependencies ' +
    TyFPCodeDependencyFingerprint + ')';
end;

end.
