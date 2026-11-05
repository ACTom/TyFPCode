unit test_extcommand;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.command;

type
  TExtCommandTests = class(TTestCase)
  published
    procedure RegisteredCommandInvokesAndRoutes;
    procedure UnknownCommandRefusesByName;
    procedure CrashedExtensionReportsUnavailable;
  end;

implementation

procedure TExtCommandTests.RegisteredCommandInvokesAndRoutes;
var
  Commands: TTyExtensionCommands;
  Reason, Routed, Unused: string;
begin
  Commands := TTyExtensionCommands.Create;
  try
    Commands.RegisterCommand('demo-ext.hello');
    Commands.SetRouting(True);
    AssertTrue('the registered command invokes',
      Commands.TryInvoke('demo-ext.hello', 'req-1', 1000, 500, Reason));
    AssertTrue('the answer routes to its caller',
      Commands.TryAnswer('req-1', 'ok', 1200, Routed, Unused));
    AssertEquals('the routed result is kept', 'ok', Routed);
  finally
    Commands.Free;
  end;
end;

procedure TExtCommandTests.UnknownCommandRefusesByName;
var
  Commands: TTyExtensionCommands;
  Reason: string;
begin
  Commands := TTyExtensionCommands.Create;
  try
    Commands.RegisterCommand('demo-ext.hello');
    Commands.SetRouting(True);
    AssertFalse('an unknown command refuses',
      Commands.TryInvoke('unknown.cmd', 'req-2', 1000, 500, Reason));
    AssertTrue('the refusal names the command',
      Pos('unknown.cmd', Reason) > 0);
  finally
    Commands.Free;
  end;
end;

procedure TExtCommandTests.CrashedExtensionReportsUnavailable;
var
  Commands: TTyExtensionCommands;
  Reason, Routed, Unused: string;
begin
  Commands := TTyExtensionCommands.Create;
  try
    Commands.RegisterCommand('demo-ext.hello');
    Commands.SetRouting(True);
    AssertTrue('the registered command invokes',
      Commands.TryInvoke('demo-ext.hello', 'req-9', 1000, 500, Unused));
    Commands.SetRouting(False);
    AssertFalse('a crashed extension never hangs',
      Commands.TryAnswer('req-9', 'ok', 2000, Routed, Reason));
    AssertTrue('the report names the outage',
      Pos('unavailable', Reason) > 0);
    AssertTrue('the report names the deadline',
      Pos('deadline', Reason) > 0);
  finally
    Commands.Free;
  end;
end;

initialization
  RegisterTest(TExtCommandTests);

end.
