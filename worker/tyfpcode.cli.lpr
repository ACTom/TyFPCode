program tyfpcode.cli;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes,
  tyfpcode.cli.engine;

{$R *.res}

var
  Engine: TTyCliEngine;
  Human, Json: string;
  Command: string;
  WantJson: Boolean;
  I: Integer;
begin
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(CliProtocolName, ' ', CliProtocolVersion);
    WriteLn('headless linked no gui');
    Halt(0);
  end;
  Command := '';
  WantJson := False;
  for I := 1 to ParamCount do
  begin
    if SameText(ParamStr(I), '--json') then
      WantJson := True
    else if SameText(ParamStr(I), '--no-interactive') then
      Continue
    else if Command = '' then
      Command := ParamStr(I)
    else
      Command := Command + ' ' + ParamStr(I);
  end;
  if Trim(Command) = '' then
  begin
    WriteLn('usage: tyfpcode-cli <doctor|build|test|project list|template instantiate> [--json] [--no-interactive]');
    Halt(2);
  end;
  Engine := TTyCliEngine.Create;
  try
    if Engine.TryRun(Command, True, Human, Json) then
    begin
      if WantJson then
        WriteLn(Json)
      else
        WriteLn(Human);
      Halt(Engine.ExitCodeFor(True));
    end
    else
    begin
      if WantJson then
        WriteLn(Json)
      else
        WriteLn(Human);
      Halt(Engine.ExitCodeFor(False));
    end;
  finally
    Engine.Free;
  end;
end.
