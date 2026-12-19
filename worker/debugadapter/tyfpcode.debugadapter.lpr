program tyfpcode.debugadapter;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, Classes,
  tyfpcode.debug.protocol, tyfpcode.debugadapter.engine,
  tyfpcode.debugadapter.fpengine;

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

procedure RunStubLoop(AEngine: TTyDebugAdapterEngine;
  AWriter: TTyDebugWriter);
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
      AWriter.Send(Response);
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
    AWriter.Send(Response);
    if Request.Verb = dbgTerminate then
      Break;
  end;
end;

procedure RunDebuggerLoop(const ASessionId: string; AWriter: TTyDebugWriter);
var
  Engine: TTyFpDebugEngine;
  Line: string;
  Reason: string;
  Request: TTyDebugRequest;
  Response: TTyDebugResponse;
  Terminated: Boolean;
begin
  Terminated := False;
  Engine := TTyFpDebugEngine.Create(ASessionId, AWriter);
  try
    while not Eof(Input) do
    begin
      ReadLn(Input, Line);
      if Trim(Line) = '' then
        Continue;
      if not TTyDebugProtocol.DecodeRequest(Line, Request, Reason) then
      begin
        Response := Default(TTyDebugResponse);
        Response.Outcome := dbgProtocolError;
        Response.SessionId := ASessionId;
        Response.Reason := Reason;
        AWriter.Send(Response);
        Continue;
      end;
      Engine.Submit(Request);
      if Request.Verb = dbgTerminate then
      begin
        Terminated := True;
        Break;
      end;
    end;
    if not Terminated then
      Engine.Shutdown;
    Engine.WaitFor;
  finally
    Engine.Free;
  end;
end;

var
  Backend: string;
  SessionId: string;
  Startup: TTyDebugResponse;
  StubEngine: TTyDebugAdapterEngine;
  Writer: TTyDebugWriter;
begin
  SetMultiByteConversionCodePage(CP_UTF8);
  SetMultiByteRTLFileSystemCodePage(CP_UTF8);
  SetTextCodePage(Input, CP_UTF8);
  SetTextCodePage(Output, CP_UTF8);
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(DebugProtocolName, ' ', DebugProtocolVersion);
    WriteLn('debugger backend linked: ', DebuggerBackendName);
    Halt(0);
  end;
  SessionId := ArgumentValue('session');
  if SessionId = '' then
    SessionId := 'debug-1';
  Backend := ArgumentValue('backend');
  Writer := TTyDebugWriter.Create;
  try
    Startup := Default(TTyDebugResponse);
    Startup.Outcome := dbgOk;
    Startup.SessionId := SessionId;
    Startup.Reason := 'the debug adapter started.';
    Writer.Send(Startup);
    if Backend = 'stub' then
    begin
      StubEngine := TTyDebugAdapterEngine.Create(SessionId);
      try
        RunStubLoop(StubEngine, Writer);
      finally
        StubEngine.Free;
      end;
    end
    else
      RunDebuggerLoop(SessionId, Writer);
  finally
    Writer.Free;
  end;
end.
