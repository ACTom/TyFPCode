program tyfpcode.extdemo;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes,
  tyfpcode.extdemo.engine;

{$R *.res}

procedure Respond(const AResponse: string);
begin
  if AResponse = '' then
    Exit;
  Write(AResponse);
  Write(ExtDemoLineTerminator);
  Flush(Output);
end;

var
  Engine: TTyExtDemoEngine;
  Line: string;
begin
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(ExtDemoProtocolName, ' ', ExtDemoProtocolVersion);
    WriteLn('demo linked');
    Halt(0);
  end;
  Engine := TTyExtDemoEngine.Create;
  try
    Respond('the extension demo started.');
    while not Eof(Input) do
    begin
      ReadLn(Input, Line);
      if Trim(Line) = '' then
        Continue;
      if Trim(Line) = 'QUIT' then
        Break;
      try
        Respond(Engine.HandleLine(Line));
      except
        on E: Exception do
          Respond(E.ClassName + ': ' + E.Message);
      end;
    end;
  finally
    Engine.Free;
  end;
end.
