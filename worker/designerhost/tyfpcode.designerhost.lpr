program tyfpcode.designerhost;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, SysUtils, Classes,
  tyfpcode.design.protocol, tyfpcode.designerhost.engine,
  tyfpcode.designerhost.profile;

{$R *.res}

function HasFlag(const AName: string): Boolean;
var
  Index: Integer;
begin
  for Index := 1 to ParamCount do
    if ParamStr(Index) = '--' + AName then
      Exit(True);
  Result := False;
end;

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

procedure Respond(const AResponse: TTyDesignerResponse);
begin
  Write(AResponse.Encode);
  Write(DesignerProtocolLineTerminator);
  Flush(Output);
end;

procedure RunLoop(AEngine: TTyDesignerHostEngine);
var
  Line: string;
  Reason: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
begin
  while not Eof(Input) do
  begin
    ReadLn(Input, Line);
    if Trim(Line) = '' then
      Continue;
    Response := Default(TTyDesignerResponse);
    Response.Outcome := dvoProtocolError;
    if not DecodeDesignerRequest(Line, Request, Reason) then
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
        Response := Default(TTyDesignerResponse);
        Response.Correlation := Request.Correlation;
        Response.Outcome := dvoProtocolError;
        Response.Reason := E.ClassName + ': ' + E.Message;
      end;
    end;
    Respond(Response);
  end;
end;

var
  Engine: TTyDesignerHostEngine;
  GenerationText: string;
  Generation: Int64;
  ProfileKey: string;
  ProfileReason: string;
  SessionId: string;
  Startup: TTyDesignerResponse;
begin
  if HasFlag('selftest') then
  begin
    Application.Initialize;
    RunDesignerHostSelfTest;
    Halt(0);
  end;
  if HasFlag('crash') then
  begin
    WriteLn('DESIGNERHOST-CRASH the injected crash exits before startup');
    Halt(1);
  end;
  Application.Initialize;
  LoadDefaultDesignerProfile(ProfileReason);
  SessionId := ArgumentValue('session');
  if SessionId = '' then
    SessionId := 'designer-1';
  GenerationText := ArgumentValue('generation');
  Generation := StrToInt64Def(GenerationText, 1);
  if Generation <= 0 then
    Generation := 1;
  ProfileKey := ArgumentValue('profile');
  Engine := TTyDesignerHostEngine.Create(SessionId, Generation,
    ProfileKey);
  try
    Startup := Default(TTyDesignerResponse);
    Startup.Outcome := dvoOk;
    Startup.SessionId := Engine.SessionId;
    Startup.SessionGeneration := Engine.SessionGeneration;
    Startup.LfmDocumentVersion := Engine.LfmDocumentVersion;
    Startup.DesignRevision := Engine.DesignRevision;
    Startup.FrameGeneration := Engine.FrameGeneration;
    Startup.Reason := ProfileReason;
    Respond(Startup);
    RunLoop(Engine);
  finally
    Engine.Free;
  end;
end.
