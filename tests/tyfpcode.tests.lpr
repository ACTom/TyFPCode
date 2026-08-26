program TyFPCodeTests;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Interfaces,
  Classes, SysUtils, Windows,
  consoletestrunner,
  test_support,
  test_document,
  test_editor_binding,
  test_editor_surface,
  test_toolchain,
  test_diagnostics,
  test_process,
  test_buildplan,
  test_build_run,
  test_controller,
  test_controller_build,
  test_mainform_layout,
  test_process_factory,
  test_capability,
  test_toolchain_identity,
  test_toolchain_registry,
  test_discovery,
  test_discovery_real,
  test_settings,
  test_toolchain_source,
  test_startcenter_view,
  test_startcenter_model,
  test_mainform_startcenter,
  test_documentstore,
  test_workspace,
  test_session,
  test_journal,
  test_recovery,
  test_recovery_view,
  test_find,
  test_mainform_session,
  test_lpifile,
  test_lpiroundtrip,
  test_project,
  test_project_view,
  test_lazbuildplan,
  test_lazbuild_output,
  test_lang_protocol,
  test_lang_context,
  test_langworker,
  test_lang_client,
  test_outline_view;
const
  FakeFpcMarkerFileName = 'tyfpcode-fake-fpc.marker';

function FakeFpcValue(const AExecutableName, AParameter: string): string;
var
  Prefix: string;
begin
  Prefix := LowerCase(ChangeFileExt(ExtractFileName(AExecutableName), ''));
  if Prefix = 'slow-fpc' then
  begin
    Sleep(30000);
    Result := '';
    Exit;
  end;
  if Prefix = 'explicit-fpc' then
    Prefix := 'explicit'
  else if Prefix = 'env-fpc' then
    Prefix := 'environment'
  else
    Prefix := 'path';
  if AParameter = '-iV' then
  begin
    if Prefix = 'explicit' then
      Result := '9.1.2'
    else if Prefix = 'environment' then
      Result := '8.2.0'
    else
      Result := '7.3.0';
  end
  else if AParameter = '-iTP' then
    Result := Prefix + '-cpu'
  else if AParameter = '-iTO' then
    Result := Prefix + '-os'
  else
    Result := '';
end;

function TryRunAsFakeFpc: Boolean;
var
  LogFileName, PidFileName: string;
  LogFile: TextFile;
  Value: string;
begin
  LogFileName := SysUtils.GetEnvironmentVariable('TYFPCODE_FAKE_FPC_LOG');
  Result := (LogFileName <> '') and (ParamCount = 1);
  if Result and
    not FileExists(ExtractFilePath(LogFileName) + FakeFpcMarkerFileName) then
    Halt(2);
  if not Result then
    Exit;
  PidFileName :=
    SysUtils.GetEnvironmentVariable('TYFPCODE_FAKE_FPC_PID_FILE');
  if PidFileName <> '' then
  begin
    AssignFile(LogFile, PidFileName);
    Rewrite(LogFile);
    try
      WriteLn(LogFile, Windows.GetCurrentProcessId);
    finally
      CloseFile(LogFile);
    end;
  end;
  AssignFile(LogFile, LogFileName);
  if FileExists(LogFileName) then
    Append(LogFile)
  else
    Rewrite(LogFile);
  try
    WriteLn(LogFile, ExtractFileName(ParamStr(0)) + '|' + ParamStr(1));
  finally
    CloseFile(LogFile);
  end;
  Value := FakeFpcValue(ParamStr(0), ParamStr(1));
  if Value = '' then
    Halt(2);
  WriteLn(Value);
end;

var
  Runner: TTestRunner;

begin
  if TryRunAsFakeFpc then
    Halt(0);
  Runner := TTestRunner.Create(nil);
  try
    Runner.Initialize;
    Runner.Run;
  finally
    Runner.Free;
  end;
end.
