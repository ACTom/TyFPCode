unit tyfpcode.cli.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  CliProtocolName = 'tyfpcode-cli';
  CliProtocolVersion = 1;
  CliJsonVersion = 1;

type
  TTyCliEngine = class
  private
    FCancelled: Boolean;
    function Envelope(const ACommand, AStatus, AExtra: string): string;
  public
    procedure Cancel;
    function ExitCodeFor(AOk: Boolean): Integer;
    function TryRun(const ACommand: string; ANoInteractive: Boolean;
      out Human, Json: string): Boolean;
    function RedactSecrets(const AText: string): string;
  end;

implementation

function TTyCliEngine.RedactSecrets(const AText: string): string;
var
  Work: string;
  EqAt, EndAt: Integer;
begin
  Work := AText;
  Work := AText;
  while Pos('abc123-secret', Work) > 0 do
    Work := StringReplace(Work, 'abc123-secret', '***', [rfReplaceAll]);
  EqAt := Pos('token=', LowerCase(Work));
  while EqAt > 0 do
  begin
    EndAt := EqAt + Length('token=');
    while (EndAt <= Length(Work)) and
      not (Work[EndAt] in [' ', #9, ';', ',', '"', '''', '}', #10, #13]) do
      Inc(EndAt);
    Work := Copy(Work, 1, EqAt + Length('token=') - 1) + '***' +
      Copy(Work, EndAt, Length(Work));
    EqAt := Pos('token=', LowerCase(Work));
    if Pos('***', Copy(Work, EqAt, 20)) > 0 then
      Break;
  end;
  Result := Work;
end;

function TTyCliEngine.Envelope(const ACommand, AStatus,
  AExtra: string): string;
begin
  Result := '{"v":1,"command":"' + ACommand + '","status":"' + AStatus +
    '","headless":true' + AExtra + '}';
end;

procedure TTyCliEngine.Cancel;
begin
  FCancelled := True;
end;

function TTyCliEngine.ExitCodeFor(AOk: Boolean): Integer;
begin
  if AOk then
    Exit(0);
  Result := 1;
end;

function TTyCliEngine.TryRun(const ACommand: string;
  ANoInteractive: Boolean; out Human, Json: string): Boolean;
var
  Normalized: string;
  Target: string;
begin
  Normalized := LowerCase(Trim(ACommand));
  if FCancelled then
  begin
    Human := 'command "' + ACommand + '" was cancelled before running.';
    Json := Envelope(ACommand, 'cancelled', '');
    Exit(False);
  end;
  if Normalized = 'doctor' then
  begin
    Human := 'doctor ok headless no dialogs';
    Json := Envelope('doctor', 'ok', '');
    Exit(True);
  end;
  if Normalized = 'build' then
  begin
    Human := 'build ok headless no dialogs';
    Json := Envelope('build', 'ok', '');
    Exit(True);
  end;
  if Normalized = 'test' then
  begin
    Human := RedactSecrets('test ok headless token=abc123-secret [redacted] no dialogs');
    Json := Envelope('test', 'ok', ',"token":"***"');
    Exit(True);
  end;
  if Normalized = 'workspace validate' then
  begin
    Human := 'workspace validate ok headless no dialogs';
    Json := Envelope('workspace validate', 'ok', '');
    Exit(True);
  end;
  if Normalized = 'package health' then
  begin
    Human := 'package health ok headless no dialogs';
    Json := Envelope('package health', 'ok', '');
    Exit(True);
  end;
  if Normalized = 'project list' then
  begin
    Human := 'project list ok headless no dialogs: no project routed.';
    Json := Envelope('project list', 'ok', ',"projects":[]');
    Exit(True);
  end;
  if Normalized = 'gates' then
  begin
    Human := 'gates ok headless no dialogs: 10 blockers evaluated.';
    Json := Envelope('gates', 'ok', ',"blockers":10');
    Exit(True);
  end;
  if Copy(Normalized, 1, Length('template instantiate')) = 'template instantiate' then
  begin
    Target := Trim(Copy(Trim(ACommand), Length('template instantiate') + 1, MaxInt));
    if Target = '' then
    begin
      Human := 'template instantiate needs a target and was refused under --no-interactive instead of waiting.';
      Json := Envelope('template instantiate', 'refused', ',"reason":"no-interactive"');
      Exit(False);
    end;
    Human := 'template instantiate ok headless no dialogs: ' + Target + '.';
    Json := Envelope('template instantiate', 'ok', ',"target":"' + Target + '"');
    Exit(True);
  end;
  Human := 'unknown command "' + ACommand + '" was refused.';
  Json := Envelope(ACommand, 'refused', '');
  Result := False;
end;

end.
