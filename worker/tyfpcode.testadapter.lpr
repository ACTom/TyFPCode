program tyfpcode.testadapter;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes,
  tyfpcode.testadapter.engine;

{$R *.res}

procedure Respond(const AResponse: string);
begin
  if AResponse = '' then
    Exit;
  Write(AResponse);
  Write(TestProtocolLineTerminator);
  Flush(Output);
end;

var
  Engine: TTyTestAdapterEngine;
  Line: string;
begin
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(TestProtocolName, ' ', TestProtocolVersion);
    WriteLn('stub provider linked');
    Halt(0);
  end;
  Engine := TTyTestAdapterEngine.Create;
  try
    Respond('the test adapter started.');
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
