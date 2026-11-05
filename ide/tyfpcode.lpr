program TyFPCode;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils,
  Interfaces, Forms,
  tyfpcode.mainform,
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
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  if (ParamCount = 1) and (Copy(ParamStr(1), 1, 1) <> '-') then
    MainForm.OpenFromCommandLine(ParamStr(1));
  Application.Run;
end.
