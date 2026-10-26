unit tyfpcode.core.buildcontext;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

type
  TTyBuildTarget = record
    TargetCpu: string;
    TargetOs: string;
    WidgetSet: string;
    SubTarget: string;
    function HasDetails: Boolean;
  end;

  TTyBuildContext = record
    ProjectPath: string;
    ConfigurationName: string;
    Target: TTyBuildTarget;
    ToolchainId: string;
    ToolchainFingerprint: string;
    ProfileName: string;
    function Identity: string;
  end;

implementation

function TTyBuildTarget.HasDetails: Boolean;
begin
  Result := (TargetCpu <> '') or (TargetOs <> '') or (WidgetSet <> '') or
    (SubTarget <> '');
end;

function TTyBuildContext.Identity: string;
begin
  Result := ProjectPath + '|' + ConfigurationName + '|' +
    Target.TargetCpu + '|' + Target.TargetOs + '|' + Target.WidgetSet + '|' +
    Target.SubTarget + '|' + ToolchainFingerprint;
end;

end.
