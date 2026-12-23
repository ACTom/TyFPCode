program tyfpcode.designerhost;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, SysUtils, Classes, tyfpcode.design.protocol,
  tyfpcode.designerhost.engine, tyfpcode.designerhost.profile,
  tyfpcode.designerhost.classes, tyfpcode.designerhost.forms,
  tyfpcode.designerhost.bridge, tyfpcode.designerhost.images,
  tyfpcode.designerhost.painter,
  tyfpcode.designerhost.inspector, tyfpcode.designerhost.changes,
  tyfpcode.designerhost.loop, tyfpcode.designerhost.selftest;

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
      Exit(Copy(ParamStr(Index), Length(Prefix) + 1, MaxInt));
end;

var
  Engine: TTyDesignerHostEngine;
  Loop: TTyDesignerHostLoop;
  Startup: TTyDesignerResponse;
begin
  if HasFlag('crash') then
  begin
    WriteLn('DESIGNERHOST-CRASH the injected crash exits before startup');
    Halt(1);
  end;
  Application.Title := 'TyFPCode Designer';
  Application.MainFormOnTaskBar := True;
  Application.Initialize;
  Engine := TTyDesignerHostEngine.Create(ArgumentValue('session'),
    StrToInt64Def(ArgumentValue('generation'), 1));
  try
    LoadLazarusImages(LazarusFolderFrom(ArgumentValue('lazarus')));
    DesignRegistry.Load;
    if HasFlag('rewrite') then
    begin
      RewriteForms(Engine);
      Exit;
    end;
    if HasFlag('selftest') then
    begin
      if not RunSelfTest(Engine) then
        ExitCode := 1;
      Exit;
    end;
    Loop := TTyDesignerHostLoop.Create(Engine);
    try
      Startup := Default(TTyDesignerResponse);
      Startup.Outcome := dvoOk;
      Startup.SessionId := Engine.SessionId;
      Startup.SessionGeneration := Engine.SessionGeneration;
      Startup.Reason := DesignRegistry.Problems.CommaText;
      Loop.Respond(Startup);
      Loop.Run;
    finally
      Loop.Free;
    end;
  finally
    Engine.Free;
  end;
end.
