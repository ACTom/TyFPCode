program tyfpcode.diagcollector;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes,
  tyfpcode.diagcollector.engine;

{$R *.res}

procedure Respond(const AResponse: string);
begin
  if AResponse = '' then
    Exit;
  Write(AResponse);
  Write(DiagProtocolLineTerminator);
  Flush(Output);
end;

var
  Engine: TTyDiagCollectorEngine;
  Line: string;
begin
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(DiagProtocolName, ' ', DiagProtocolVersion);
    WriteLn('sampling stub linked');
    Halt(0);
  end;
  Engine := TTyDiagCollectorEngine.Create;
  try
    Respond('the diagnostics collector started.');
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
