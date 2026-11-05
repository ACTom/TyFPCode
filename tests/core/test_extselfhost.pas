unit test_extselfhost;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.selfhost;

type
  TExtSelfHostTests = class(TTestCase)
  published
    procedure LaunchDescriptorCarriesDemoPlusProfilePlusSession;
    procedure AttachDescriptorCarriesPid;
    procedure InvalidDescriptorsRefuseByName;
  end;

implementation

procedure TExtSelfHostTests.LaunchDescriptorCarriesDemoPlusProfilePlusSession;
var
  Host: TTyExtSelfHost;
  Descriptor: TTyExtLaunchDescriptor;
  Reason: string;
begin
  Host := TTyExtSelfHost.Create;
  try
    AssertTrue('valid launch builds',
      Host.TryLaunch('C:' + PathDelim + 'demo' + PathDelim +
        'tyfpcode-extdemo.exe',
        'C:' + PathDelim + 'dev', 'session-1', Descriptor, Reason));
    AssertTrue('launch carries the demo path',
      Pos('tyfpcode-extdemo', Descriptor.DemoPath) > 0);
    AssertTrue('launch carries the dev profile',
      Pos('dev', Descriptor.DevRoot) > 0);
    AssertTrue('launch carries the session',
      Pos('session-1', Descriptor.Session) > 0);
    AssertTrue('launch describes itself',
      Pos('session-1', Host.DescribeLaunch(Descriptor)) > 0);
  finally
    Host.Free;
  end;
end;

procedure TExtSelfHostTests.AttachDescriptorCarriesPid;
var
  Host: TTyExtSelfHost;
  Descriptor: TTyExtAttachDescriptor;
  Reason: string;
begin
  Host := TTyExtSelfHost.Create;
  try
    AssertTrue('valid attach builds',
      Host.TryAttach(1234, 'session-2', Descriptor, Reason));
    AssertEquals('attach carries the pid', 1234, Descriptor.Pid);
    AssertTrue('attach describes the pid',
      Pos('1234', Host.DescribeAttach(Descriptor)) > 0);
  finally
    Host.Free;
  end;
end;

procedure TExtSelfHostTests.InvalidDescriptorsRefuseByName;
var
  Host: TTyExtSelfHost;
  Attach: TTyExtAttachDescriptor;
  Launch: TTyExtLaunchDescriptor;
  Reason: string;
begin
  Host := TTyExtSelfHost.Create;
  try
    AssertFalse('empty demo path refuses',
      Host.TryLaunch('', 'C:' + PathDelim + 'dev', 'session-1',
        Launch, Reason));
    AssertTrue('the refusal names the demo path',
      Pos('demo', LowerCase(Reason)) > 0);
    AssertFalse('zero pid refuses',
      Host.TryAttach(0, 'session-2', Attach, Reason));
    AssertTrue('the refusal names the pid',
      Pos('pid', LowerCase(Reason)) > 0);
  finally
    Host.Free;
  end;
end;

initialization
  RegisterTest(TExtSelfHostTests);

end.
