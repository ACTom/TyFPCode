program tyfpcode.langworker;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes, CodeToolManager,
  tyfpcode.lang.context, tyfpcode.lang.protocol, tyfpcode.worker.engine;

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

function ContextFromArguments: TTyAnalysisContext;
begin
  Result.ProjectPath := ArgumentValue('project');
  Result.ProjectRoot := ArgumentValue('root');
  Result.CompilerPath := ArgumentValue('compiler');
  Result.CompilerVersion := ArgumentValue('compiler-version');
  Result.TargetCpu := ArgumentValue('cpu');
  Result.TargetOs := ArgumentValue('os');
  Result.BuildMode := ArgumentValue('build-mode');
  Result.UnitPaths := ArgumentValue('unit-paths');
  Result.IncludePaths := ArgumentValue('include-paths');
  Result.Defines := ArgumentValue('defines');
  Result.SourceDirectories := ArgumentValue('source-directories');
  Result.FpcSourceDirectory := ArgumentValue('fpc-source');
  Result.LazarusDirectory := ArgumentValue('lazarus');
end;

procedure Respond(const AResponse: TTyLangResponse);
begin
  Write(AResponse.Encode);
  Write(ProtocolLineTerminator);
  Flush(Output);
end;

procedure RunLoop(AEngine: TTyWorkerEngine);
var
  Line: string;
  Reason: string;
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  while not Eof(Input) do
  begin
    ReadLn(Input, Line);
    if Trim(Line) = '' then
      Continue;
    FillChar(Response, SizeOf(Response), 0);
    Response.Reason := '';
    Response.Items := nil;
    if not DecodeRequest(Line, Request, Reason) then
    begin
      Response.Outcome := loProtocolError;
      Response.Reason := Reason;
      Respond(Response);
      Continue;
    end;
    try
      Response := AEngine.Handle(Request);
    except
      on E: Exception do
      begin
        FillChar(Response, SizeOf(Response), 0);
        Response.Items := nil;
        Response.Correlation := Request.Correlation;
        Response.Outcome := loProtocolError;
        Response.Reason := E.ClassName + ': ' + E.Message;
      end;
    end;
    Respond(Response);
    if Request.Kind = lrkShutdown then
      Break;
  end;
end;

var
  Context: TTyAnalysisContext;
  Engine: TTyWorkerEngine;
  Failure: string;
  Startup: TTyLangResponse;
begin
  SetTextCodePage(Input, CP_UTF8);
  SetTextCodePage(Output, CP_UTF8);
  if (ParamCount = 1) and (ParamStr(1) = '--selftest') then
  begin
    WriteLn(ProtocolName, ' ', ProtocolVersion);
    WriteLn('codetools linked: ', Assigned(CodeToolBoss));
    Halt(0);
  end;

  Engine := TTyWorkerEngine.Create;
  try
    Context := ContextFromArguments;
    FillChar(Startup, SizeOf(Startup), 0);
    Startup.Items := nil;
    if Engine.Initialise(Context, Failure) then
      Startup.Outcome := loOk
    else
    begin
      Startup.Outcome := loContextIncomplete;
      Startup.Reason := Failure;
    end;
    Respond(Startup);
    RunLoop(Engine);
  finally
    Engine.Free;
  end;
end.
