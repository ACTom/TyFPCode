program tyfpcode.docworker;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes,
  tyfpcode.doc.protocol, tyfpcode.docworker.engine;

{$R *.res}

procedure Respond(const AResponse: TTyDocResponse);
begin
  Write(AResponse.Encode);
  Write(DocProtocolLineTerminator);
  Flush(Output);
end;

procedure RunLoop(AEngine: TTyDocWorkerEngine);
var
  Line: string;
  Reason: string;
  Request: TTyDocRequest;
  Response: TTyDocResponse;
begin
  while not Eof(Input) do
  begin
    ReadLn(Input, Line);
    if Trim(Line) = '' then
      Continue;
    Response := Default(TTyDocResponse);
    Response.Outcome := doProtocolError;
    if not DecodeDocRequest(Line, Request, Reason) then
    begin
      Response.Reason := Reason;
      Respond(Response);
      Continue;
    end;
    try
      Response := AEngine.Handle(Request);
    except
      on E: Exception do
      begin
        Response := Default(TTyDocResponse);
        Response.Correlation := Request.Correlation;
        Response.Outcome := doProtocolError;
        Response.Reason := E.ClassName + ': ' + E.Message;
      end;
    end;
    Respond(Response);
    if Request.Kind = drkShutdown then
      Break;
  end;
end;

var
  Engine: TTyDocWorkerEngine;
  Startup: TTyDocResponse;
begin
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(DocProtocolName, ' ', DocProtocolVersion);
    WriteLn('codetools linked: FALSE');
    Halt(0);
  end;

  Engine := TTyDocWorkerEngine.Create;
  try
    Startup := Default(TTyDocResponse);
    Startup.Outcome := doOk;
    Respond(Startup);
    RunLoop(Engine);
  finally
    Engine.Free;
  end;
end.
