program TyFPCode;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils,
  Interfaces, Forms,
  tyfpcode.mainform,
  tyfpcode.ui.language,
  tyfpcode.ui.theme,
  tyfpcode.core.version;

{$R *.res}

begin
  if (ParamCount = 1) and (ParamStr(1) = '--version') then
  begin
    {$IFDEF WINDOWS}
    Rewrite(Output);
    {$ENDIF}
    WriteLn(TyFPCodeFullVersion);
    Halt(0);
  end;
  ApplyProductLanguage(RequestedLanguage);
  Application.Initialize;
  ApplyProductTheme(StoredProductTheme);
  Application.CreateForm(TMainForm, MainForm);
  if (ParamCount >= 1) and (Copy(ParamStr(ParamCount), 1, 1) <> '-') then
    MainForm.OpenFromCommandLine(ParamStr(ParamCount));
  Application.Run;
end.
