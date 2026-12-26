program TyFPCodeTests;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Interfaces,
  Classes, SysUtils, Windows, Process, Forms,
  consoletestrunner,
  tyfpcode.core.settings,
  test_support,
  test_designerharness,
  test_design_support,
  test_window_support,
  test_tree_support,
  test_list_support,
  test_problems_view,
  test_mainform_structured,
  test_mainform_overlays,
  test_quickpick,
  test_outputchannels,
  test_mainform_output,
  test_version,
  test_welcomepage,
  test_lexdata,
  test_lexweb,
  test_breadcrumb,
  test_mainform_editortabs,
  test_editortabs,
  test_highlight,
  test_lexcommon,
  test_lexformats,
  test_lexpascal,
  test_lexer,
  test_theme,
  tyfpcode.ui.theme,
  test_mainform_support,
  test_document,
  test_encodings,
  test_linemarks,
  test_breakpointdetail,
  test_testsources,
  test_lpgtext,
  test_lpkoptions,
  test_folds,
  test_patterns,
  test_symbolscan,
  test_nearnames,
  test_tryblocks,
  test_symbolindex,
  test_comparison,
  test_editor_binding,
  test_editor_surface,
  test_toolchain,
  test_diagnostics,
  test_process,
  test_setaside,
  test_buildplan,
  test_build_run,
  test_controller,
  test_fakedesigner_support,
  test_controller_build,
  test_mainform_layout,
  test_mainform_shell,
  test_process_factory,
  test_processtree,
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
  test_paths,
  test_backgroundrefresh,
  test_backgroundsearch,
  test_warmwindows,
  test_backgroundstart,
  test_documentstore,
  test_workspace,
  test_session,
  test_journal,
  test_recovery,
  test_recovery_view,
  test_find,
  test_mainform_session,
  test_lpifile,
  test_lpitext,
  test_lpivalues,
  test_lpioptions,
  test_match,
  test_completion,
  test_parameters,
  test_lpiroundtrip,
  test_project,
  test_project_view,
  test_lazbuildplan,
  test_lazbuild_output,
  test_lang_protocol,
  test_lang_context,
  test_langworker,
  test_designerworker,
  test_debugworker,
  test_debugprograms,
  test_debugvalues,
  test_debugthreads,
  test_debugsteps,
  test_debugtexts,
  test_testsession,
  test_mainform_debug,
  test_mainform_editordesk,
  test_mainform_search,
  test_mainform_symbols,
  test_repositorydesk,
  test_mainform_git,
  test_mainform_debugdesk,
  test_mainform_values,
  test_mainform_threads,
  test_mainform_debugcontrol,
  test_mainform_groups,
  test_mainform_testing,
  test_mainform_switching,
  test_treesurface,
  test_outputsurface,
  test_mainform_design,
  test_mainform_designediting,
  test_mainform_newforms,
  test_mainform_runbar,
  test_newprojects,
  test_programpath,
  test_optionswitches,
  test_mainform_designerpackages,
  test_mainform_idle,
  test_icons,
  test_lang_client,
  test_outline_view,
  test_projectgroup,
  test_package,
  test_workspacegraph,
  test_buildcontext,
  test_launchprofile,
  test_workspacesearch,
  test_workspaceedit,
  test_rename,
  test_search_view,
  test_termsession,
  test_shells,
  test_termtabs,
  test_termlinks,
  test_mainform_terminal,
  test_tasks,
  test_exttoolimport,
  test_gitstatus,
  test_gitcommit,
  test_gitops,
  test_merge,
  test_packagehealth,
  test_deploy,
  test_terminal_view,
  test_terminal_keys,
  test_sourcecontrol_view,
  test_mainform_views,
  test_templatemanifest,
  test_generationplan,
  test_builtintemplates,
  test_platforms,
  test_lazarusimport,
  test_snippets,
  test_snippetkeys,
  test_symbolid,
  test_docsources,
  test_helpflow,
  test_apiexplorer,
  test_fpdoc,
  test_creationhelp_views,
  test_multiviewregistry,
  test_reconcile,
  test_multiviewundo,
  test_multiviewadapter,
  test_splitview,
  test_layout,
  test_formunit,
  test_designprotocol,
  test_designclient,
  test_designscene,
  test_designlayout,
  test_designdetails,
  test_designer,
  test_designerpackages,
  test_projectunits,
  test_projectoptions,
  test_lfmtext,
  test_debugprotocol,
  test_debugvaluetree,
  test_debugpayload,
  test_typedtext,
  test_callstack,
  test_debugclient,
  test_debugbreakpoints,
  test_debugsession,
  test_debugsourcemap,
  test_debugadapter,
  test_debughealth,
  test_testcatalog,
  test_testdiscovery,
  test_testadapter,
  test_testrun,
  test_testdebuglink,
  test_testhistory,
  test_testcoverage,
  test_diagsession,
  test_diagprofile,
  test_diagcollector,
  test_diagheaptrc,
  test_diagsymbol,
  test_diagimport,
  test_diagartifact,
  test_extmanifest,
  test_extprotocol,
  test_exthost,
  test_extcommand,
  test_extsettings,
  test_extprovider,
  test_exttrust,
  test_extsdktemplate,
  test_extbindings,
  test_extdevprofile,
  test_extselfhost,
  test_extinspector,
  test_extmockbroker,
  test_extcontract,
  test_opsassets,
  test_opstoolchains,
  test_opsbroker,
  test_opscli,
  test_opsprofiles,
  test_opssafety,
  test_opscmdline,
  test_opsbootstrap,
  test_opsshutdown,
  test_opsreleasegates,
  test_opsbudgets,
  test_opsfaultinject,
  test_opsdisplay,
  test_opslicense,
  test_opsreleasecheck,
  test_commandcenter,
  test_mainform_commandcenter,
  test_operations,
  test_mainform_operations,
  test_notifications,
  test_mainform_notifications,
  test_keybindings,
  test_keychords,
  test_commands,
  test_linecomment,
  test_places,
  test_preferences,
  test_keyassign,
  test_tidytext,
  test_autosave,
  test_mainform_keybindings,
  test_mainform_commands,
  test_mainform_settings,
  test_mainform_dialogs,
  test_mainform_projectoptions,
  test_mainform_codehints,
  test_presentation,
  test_mainform_toolwindow,
  test_mainform_terminallinks,
  test_tabbodies,
  test_mainform_tabkinds,
  test_leftovers;

{$R *.res}
const
  FakeFpcMarkerFileName = 'tyfpcode-fake-fpc.marker';

procedure WriteTreeHelperPid(const APidFileName: string; APid: DWord);
var
  PidFile: TextFile;
begin
  AssignFile(PidFile, APidFileName);
  Rewrite(PidFile);
  try
    WriteLn(PidFile, APid);
  finally
    CloseFile(PidFile);
  end;
end;

procedure RunTreeFlood(AByteCount: LongInt);
var
  Block: string;
  Remaining: LongInt;
begin
  Block := StringOfChar('F', 65536);
  Remaining := AByteCount;
  while Remaining > 0 do
  begin
    if Remaining >= Length(Block) then
    begin
      Write(Block);
      Dec(Remaining, Length(Block));
    end
    else
    begin
      Write(Copy(Block, 1, Remaining));
      Remaining := 0;
    end;
    Flush(Output);
  end;
end;

function TryRunAsTreeHelper: Boolean;
var
  Worker: TProcess;
begin
  Result := False;
  if ParamCount < 1 then
    Exit;
  if (ParamStr(1) <> '--ty-tree-mid') and
    (ParamStr(1) <> '--ty-tree-sleeper') and
    (ParamStr(1) <> '--ty-tree-flood') then
    Exit;
  Result := True;
  if ParamStr(1) = '--ty-tree-sleeper' then
  begin
    Sleep(60000);
    Halt(0);
  end;
  if ParamStr(1) = '--ty-tree-flood' then
  begin
    RunTreeFlood(StrToIntDef(ParamStr(2), 0));
    Halt(0);
  end;
  Sleep(StrToIntDef(ParamStr(3), 1500));
  Worker := TProcess.Create(nil);
  Worker.Executable := ParamStr(0);
  Worker.Parameters.Add('--ty-tree-sleeper');
  Worker.Options := [poUsePipes, poNoConsole];
  Worker.Execute;
  WriteTreeHelperPid(ParamStr(2), Worker.ProcessID);
  Halt(0);
end;

procedure WaitBehindAChild;
var
  Worker: TProcess;
begin
  Worker := TProcess.Create(nil);
  Worker.Executable := ParamStr(0);
  Worker.Parameters.Add('--ty-tree-sleeper');
  Worker.Options := [poUsePipes, poNoConsole];
  Worker.Execute;
  WriteTreeHelperPid(SysUtils.GetEnvironmentVariable(
    'TYFPCODE_FAKE_FPC_PID_FILE'), Worker.ProcessID);
  Sleep(30000);
end;

function FakeFpcValue(const AExecutableName, AParameter: string): string;
var
  Prefix: string;
begin
  Prefix := LowerCase(ChangeFileExt(ExtractFileName(AExecutableName), ''));
  if (Prefix = 'slow-fpc') or (Prefix = 'parent-fpc') then
  begin
    if Prefix = 'parent-fpc' then
      WaitBehindAChild;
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
  if (PidFileName <> '') and (LowerCase(ExtractFileName(ParamStr(0))) <>
    'parent-fpc.exe') then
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
  if TryRunAsTreeHelper then
    Halt(0);
  if TryRunAsFakeFpc then
    Halt(0);
  Forms.Application.Initialize;
  SysUtils.DeleteFile(TyFPCodeUserDataDirectory + UserSettingsFileName);
  Runner := TTestRunner.Create(nil);
  try
    Runner.Initialize;
    ApplyProductTheme(ptDark);
    Runner.Run;
  finally
    Runner.Free;
  end;
end.
