unit tyfpcode.ui.packageabout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.RichEdit, tyfpcode.lazarus.lpioptions;

type
  TTyPackageAboutFrame = class(TTyFrame)
    AboutPanel: TTyPanel;
    AboutLabel: TTyLabel;
    AboutEdit: TTyRichEdit;
    LicensePanel: TTyPanel;
    LicenseLabel: TTyLabel;
    LicenseEdit: TTyRichEdit;
  private
    FOptions: TTyLpiOptions;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(AOptions: TTyLpiOptions);
    procedure Commit;
    procedure Unbind;
  end;

implementation

uses
  tyfpcode.lazarus.lpkbook;

{$R *.lfm}

constructor TTyPackageAboutFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  AboutEdit.PlainText := True;
  LicenseEdit.PlainText := True;
end;

procedure Fill(AEdit: TTyRichEdit; const AText: string);
begin
  AEdit.Text := AText;
  AEdit.Modified := False;
end;

procedure TTyPackageAboutFrame.Bind(AOptions: TTyLpiOptions);
begin
  FOptions := AOptions;
  Fill(AboutEdit, AOptions.TextAt(PkgDescription));
  Fill(LicenseEdit, AOptions.TextAt(PkgLicense));
end;

procedure TTyPackageAboutFrame.Commit;

  procedure Take(AEdit: TTyRichEdit; const APath: string);
  begin
    if AEdit.Modified then
      FOptions.PutText(APath, StringReplace(AEdit.Text, #13#10, #10,
        [rfReplaceAll]));
  end;

begin
  if not Assigned(FOptions) then
    Exit;
  Take(AboutEdit, PkgDescription);
  Take(LicenseEdit, PkgLicense);
end;

procedure TTyPackageAboutFrame.Unbind;
begin
  FOptions := nil;
end;

end.
