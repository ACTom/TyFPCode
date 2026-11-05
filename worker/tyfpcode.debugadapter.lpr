program tyfpcode.debugadapter;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes,
  tyfpcode.debug.protocol, tyfpcode.debugadapter.engine;

{$R *.res}

function ArgumentValue(const AName: string): string;
var
  Index: Integer;
  Prefix: string;
begin
  Result := '';
  Prefix := '--' + AName + '=';
  for Index := 1 to ParamCount do
    if Copy(ParamStr(Index), 1, Length(Prefix)) = Prefix then
      Exit(Copy(ParamStr(Index), Length(Prefix) + 1,
        Length(ParamStr(Index)) - Length(Prefix)));
end;

procedure Respond(const AResponse: TTyDebugResponse);
begin
  Write(TTyDebugProtocol.EncodeResponse(AResponse));
  Write(DebugProtocolLineTerminator);
  Flush(Output);
end;

procedure RunLoop(AEngine: TTyDebugAdapterEngine);
var
  Line: string;
  Reason: string;
  Request: TTyDebugRequest;
  Response: TTyDebugResponse;
begin
  while not Eof(Input) do
  begin
    ReadLn(Input, Line);
    if Trim(Line) = '' then
      Continue;
    Response := Default(TTyDebugResponse);
    Response.Outcome := dbgProtocolError;
    if not TTyDebugProtocol.DecodeRequest(Line, Request, Reason) then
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
        Response := Default(TTyDebugResponse);
        Response.Correlation := Request.Correlation;
        Response.Outcome := dbgProtocolError;
        Response.Reason := E.ClassName + ': ' + E.Message;
      end;
    end;
    Respond(Response);
    if Request.Verb = dbgTerminate then
      Break;
  end;
end;

var
  Engine: TTyDebugAdapterEngine;
  SessionId: string;
  Startup: TTyDebugResponse;
begin
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(DebugProtocolName, ' ', DebugProtocolVersion);
    WriteLn('stub backend linked');
    Halt(0);
  end;
  SessionId := ArgumentValue('session');
  if SessionId = '' then
    SessionId := 'debug-1';
  Engine := TTyDebugAdapterEngine.Create(SessionId);
  try
    Startup := Default(TTyDebugResponse);
    Startup.Outcome := dbgOk;
    Startup.SessionId := SessionId;
    Startup.Reason := 'the debug adapter started.';
    Respond(Startup);
    RunLoop(Engine);
  finally
    Engine.Free;
  end;
end.
