unit test_mainform_designerpackages;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_design_support;

type
  TMainFormDesignerPackagesTests = class(TTyDesignWindowTestCase)
  private
    FOutput: string;
    procedure PutPackage;
    procedure UseOutput;
    procedure WaitForBuild;
  published
    procedure TheButtonOfThePaletteOpensThePage;
    procedure AFormWithAnUnknownClassOffersThePage;
    procedure AChosenPackageBringsItsComponents;
  end;

implementation

uses
  Forms, Controls, tyControls.Alert, tyControls.GlyphButtons,
  tyfpcode.app.designer, tyfpcode.app.designerpackages,
  tyfpcode.ui.designerpackages, tyfpcode.core.paths, test_support;

type
  TTyControlAccess = class(TControl);

const
  BuildDeadlineMs = 900000;
  GaugeLfm = 'object Form1: TForm1'#10'  Left = 300'#10'  Height = 200'#10 +
    '  Top = 200'#10'  Width = 300'#10'  ClientHeight = 200'#10 +
    '  ClientWidth = 300'#10'  object SampleGauge1: TSampleGauge'#10 +
    '    Left = 16'#10'    Height = 20'#10'    Top = 16'#10 +
    '    Width = 80'#10'    Level = 25'#10'  end'#10'end'#10;

procedure TMainFormDesignerPackagesTests.PutPackage;
var
  Source: string;
begin
  Source := IncludeTrailingPathDelimiter(RepositoryRoot) + SetDirSeparators(
    'tests/fixtures/designerpackage/');
  ForceDirectories(Root + 'package');
  CopyTestFile(Source + 'samplepack.lpk', Root + SetDirSeparators(
    'package/samplepack.lpk'));
  CopyTestFile(Source + 'samplegauge.pas', Root + SetDirSeparators(
    'package/samplegauge.pas'));
end;

procedure TMainFormDesignerPackagesTests.UseOutput;
var
  Places: TTyDesignerPlaces;
begin
  FOutput := ExtractFilePath(ParamStr(0)) + '..' + PathDelim +
    'designers-test' + PathDelim;
  FOutput := ExpandFileName(FOutput);
  Form.DesignerConfigFolder := IncludeTrailingPathDelimiter(RepositoryRoot) +
    SetDirSeparators('build/lazarus-config');
  AssertTrue('the pinned configuration is there', DirectoryExists(
    Form.DesignerConfigFolder));
  Places := Form.DesignerHosts.Places;
  Places.OutputFolder := FOutput;
  Form.DesignerHosts.Places := Places;
end;

procedure TMainFormDesignerPackagesTests.WaitForBuild;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + BuildDeadlineMs;
  repeat
    Form.Poll;
    Application.ProcessMessages;
    Sleep(20);
  until not Form.DesignerHosts.Busy or (GetTickCount64 >= Deadline);
  Form.Poll;
end;

procedure TMainFormDesignerPackagesTests.TheButtonOfThePaletteOpensThePage;
begin
  UseOutput;
  OpenDesign(SampleLfm, SampleUnit);
  Palette.PackagesButton.Click;
  Form.Poll;
  Application.ProcessMessages;
  AssertNotNull('the page is there', Form.DesignerPackagesFrame);
  AssertTrue('and shown', Form.DesignerPackagesFrame.Visible);
  AssertEquals('it says what the designer has', PackagesStandard,
    Form.DesignerPackagesFrame.StateAlert.Message);
  AssertFalse('there is nothing to build',
    Form.DesignerPackagesFrame.BuildButton.Enabled);
end;

procedure TMainFormDesignerPackagesTests.
  AFormWithAnUnknownClassOffersThePage;
begin
  UseOutput;
  WriteTestFile(Root + 'unit1.lfm', GaugeLfm);
  WriteTestFile(Root + 'unit1.pas', SampleUnit);
  OpenExisting(Root + 'unit1.pas');
  AssertTrue('the form is refused', Designer.State = tdsRefused);
  AssertEquals('the page is offered first', 'Designer Packages...',
    Canvas.StateAlert.Actions[0].Caption);
  Canvas.StateAlert.OnAction(Canvas.StateAlert,
    Canvas.StateAlert.Actions[0]);
  Form.Poll;
  AssertTrue('and opens', Form.DesignerPackagesFrame.Visible);
end;

procedure TMainFormDesignerPackagesTests.AChosenPackageBringsItsComponents;
var
  Group, Item: Integer;
  Page: TTyDesignerPackagesFrame;
begin
  UseOutput;
  PutPackage;
  WriteTestFile(Root + 'unit1.lfm', GaugeLfm);
  WriteTestFile(Root + 'unit1.pas', SampleUnit);
  OpenExisting(Root + 'unit1.pas');
  AssertTrue('the form needs the package', Designer.State = tdsRefused);
  Palette.PackagesButton.Click;
  Form.Poll;
  Page := Form.DesignerPackagesFrame;
  Page.AddFile(Root + SetDirSeparators('package/samplepack.lpk'));
  AssertEquals('it is chosen', 'samplepack',
    Page.PackageTransfer.Selected[0]);
  AssertEquals('and has to be built', PackagesWanted,
    Page.StateAlert.Message);
  TTyControlAccess(Page.BuildButton).Click;
  AssertTrue('the build runs in the background: ' +
    Form.DesignerHosts.Problem, Form.DesignerHosts.Busy);
  Form.Poll;
  KeepPicture('AChosenPackageBringsItsComponents-building');
  WaitForBuild;
  KeepPicture('AChosenPackageBringsItsComponents-built');
  AssertEquals('it is ready: ' + Form.DesignerHosts.Problem + ' ' +
    Form.DesignerHosts.Errors.Text, PackagesReady, Page.StateAlert.Message);
  AssertTrue('the unit is shown again', Form.OpenDocument(Root +
    'unit1.pas'));
  ModuleSwitch.ItemIndex := 1;
  Form.Poll;
  WaitForDesign;
  AssertTrue('the form opens now: ' + Designer.Reason,
    Designer.State = tdsReady);
  AssertTrue('the palette offers the component', Palette.PlaceOf(
    'TSampleGauge', Group, Item));
  Click('SampleGauge1');
  AssertEquals('its properties are known', '25', PropertyText('Level'));
  TypeValue('Level', '75');
  AssertTrue('and changed', Pos('    Level = 75'#10, LfmText) > 0);
end;

initialization
  RegisterTest(TMainFormDesignerPackagesTests);

end.
