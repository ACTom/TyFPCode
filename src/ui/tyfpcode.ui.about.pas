unit tyfpcode.ui.about;

{$mode objfpc}{$H+}

interface

type
  TTyAboutProc = procedure(const AText: string);

function AboutText(const AVersion, ACompiler: string): string;

var
  ShowAboutBox: TTyAboutProc;

resourcestring
  AboutCaption = 'About TyFPCode';
  AboutTitle = 'TyFPCode';
  AboutVersionFormat = 'Version %s';
  AboutBuiltFormat = 'Built with Free Pascal %s for %s-%s, LCL %s';
  AboutCompilerFormat = 'Compiles with Free Pascal %s';
  AboutLicence = 'Free software under the GNU General Public License, ' +
    'version 2 or later. The controls are TyControls.';

implementation

uses
  SysUtils, Dialogs, LCLVersion, tyControls.Dialogs.TaskDialog;

function AboutText(const AVersion, ACompiler: string): string;
begin
  Result := Format(AboutVersionFormat, [AVersion]) +
    LineEnding + Format(AboutBuiltFormat, [{$I %FPCVERSION%},
    {$I %FPCTARGETCPU%}, LowerCase({$I %FPCTARGETOS%}), lcl_version]);
  if ACompiler <> '' then
    Result := Result + LineEnding + Format(AboutCompilerFormat,
      [ACompiler]);
end;

procedure ShowWithTaskDialog(const AText: string);
var
  Dialog: TTyTaskDialog;
begin
  Dialog := TTyTaskDialog.Create(nil);
  try
    Dialog.Caption := AboutCaption;
    Dialog.Title := AboutTitle;
    Dialog.Text := AText;
    Dialog.FooterText := AboutLicence;
    Dialog.CommonButtons := [tcbClose];
    Dialog.DefaultButton := tcbClose;
    Dialog.Execute;
  finally
    Dialog.Free;
  end;
end;

initialization
  ShowAboutBox := @ShowWithTaskDialog;

end.
