unit tyfpcode.ext.selfhost;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtLaunchDescriptor = record
    DemoPath: string;
    DevRoot: string;
    Session: string;
  end;

  TTyExtAttachDescriptor = record
    Pid: LongInt;
    Session: string;
  end;

  TTyExtSelfHost = class
  public
    function TryLaunch(const ADemoPath, ADevRoot, ASession: string;
      out ADescriptor: TTyExtLaunchDescriptor;
      out AReason: string): Boolean;
    function TryAttach(APid: LongInt; const ASession: string;
      out ADescriptor: TTyExtAttachDescriptor;
      out AReason: string): Boolean;
    function DescribeLaunch(
      const ADescriptor: TTyExtLaunchDescriptor): string;
    function DescribeAttach(
      const ADescriptor: TTyExtAttachDescriptor): string;
  end;

implementation

function TTyExtSelfHost.TryLaunch(const ADemoPath, ADevRoot,
  ASession: string; out ADescriptor: TTyExtLaunchDescriptor;
  out AReason: string): Boolean;
begin
  if Trim(ADemoPath) = '' then
  begin
    AReason := 'the demo path is empty and was refused.';
    Exit(False);
  end;
  if Trim(ADevRoot) = '' then
  begin
    AReason := 'the dev profile root is empty and was refused.';
    Exit(False);
  end;
  if Trim(ASession) = '' then
  begin
    AReason := 'the session is empty and was refused.';
    Exit(False);
  end;
  ADescriptor.DemoPath := ADemoPath;
  ADescriptor.DevRoot := ADevRoot;
  ADescriptor.Session := ASession;
  AReason := '';
  Result := True;
end;

function TTyExtSelfHost.TryAttach(APid: LongInt;
  const ASession: string; out ADescriptor: TTyExtAttachDescriptor;
  out AReason: string): Boolean;
begin
  if APid <= 0 then
  begin
    AReason := 'pid ' + IntToStr(APid) +
      ' is not positive and was refused.';
    Exit(False);
  end;
  if Trim(ASession) = '' then
  begin
    AReason := 'the session is empty and was refused.';
    Exit(False);
  end;
  ADescriptor.Pid := APid;
  ADescriptor.Session := ASession;
  AReason := '';
  Result := True;
end;

function TTyExtSelfHost.DescribeLaunch(
  const ADescriptor: TTyExtLaunchDescriptor): string;
begin
  Result := 'launch "' + ADescriptor.DemoPath + '" under "' +
    ADescriptor.DevRoot + '" session "' + ADescriptor.Session + '".';
end;

function TTyExtSelfHost.DescribeAttach(
  const ADescriptor: TTyExtAttachDescriptor): string;
begin
  Result := 'attach pid ' + IntToStr(ADescriptor.Pid) +
    ' session "' + ADescriptor.Session + '".';
end;

end.
