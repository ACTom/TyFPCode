unit test_mainform_design;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, LCLType, fpcunit, testregistry,
  test_design_support;

type
  TMainFormDesignTests = class(TTyDesignWindowTestCase)
  private
    function OpenMainFormCopy: string;
  published
    procedure OpeningAFormUnitStaysOnCode;
    procedure TheSwitchOffersCodeDesignAndLfm;
    procedure ChoosingDesignDrawsTheRealForm;
    procedure DesignBringsItsWindowsAndTakesThemAway;
    procedure ClickingAControlShowsItsProperties;
  end;

implementation

uses
  Types, Forms, tyControls.ToolWindows, tyfpcode.app.editortabs,
  tyfpcode.app.designer, test_support;

function TMainFormDesignTests.OpenMainFormCopy: string;
begin
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.lfm',
    Root + 'tyfpcode.mainform.lfm');
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.pas',
    Root + 'tyfpcode.mainform.pas');
  Result := Root + 'tyfpcode.mainform.pas';
end;

procedure TMainFormDesignTests.OpeningAFormUnitStaysOnCode;
begin
  WriteTestFile(Root + 'unit1.lfm', SampleLfm);
  WriteTestFile(Root + 'unit1.pas', SampleUnit);
  Form.Show;
  AssertTrue('the form unit opens', Form.OpenDocument(Root + 'unit1.pas'));
  Form.Poll;
  AssertTrue('the tab shows the code', Form.EditorTabs[
    Form.EditorTabs.Active].View = mvCode);
  AssertTrue('nothing is designed yet', Designer.State = tdsClosed);
  AssertTrue('the host is on its way', Designer.Client.IsRunning);
end;

procedure TMainFormDesignTests.TheSwitchOffersCodeDesignAndLfm;
begin
  AssertEquals('three views', 3, ModuleSwitch.Items.Count);
  AssertEquals('Code first', 'Code', ModuleSwitch.Items[0]);
  AssertEquals('Design in the middle, where Delphi users look', 'Design',
    ModuleSwitch.Items[1]);
  AssertEquals('LFM last', 'LFM', ModuleSwitch.Items[2]);
end;

procedure TMainFormDesignTests.ChoosingDesignDrawsTheRealForm;
begin
  OpenExisting(OpenMainFormCopy);
  AssertTrue('the form is ready: ' + Designer.Reason,
    Designer.State = tdsReady);
  AssertTrue('it is drawn', Canvas.HasPicture);
  AssertEquals('as wide as the form', 1100, Canvas.PictureWidth);
  AssertEquals('as high as the form', 760, Canvas.PictureHeight);
  AssertEquals('the scene names the form', 'MainForm',
    Designer.Scene.RootName);
  AssertFalse('the code editor steps aside',
    (Form.FindComponent('CodeEditor') as TControl).Visible);
end;

procedure TMainFormDesignTests.DesignBringsItsWindowsAndTakesThemAway;
var
  Left_, Right_: TTyToolWindowBar;
  Stood: string;
begin
  Left_ := Form.FindComponent('LeftBar') as TTyToolWindowBar;
  Right_ := Form.FindComponent('RightBar') as TTyToolWindowBar;
  Form.Show;
  Stood := Left_.ActiveWindow.Name;
  OpenDesign(SampleLfm, SampleUnit);
  AssertEquals('the inspector stands left', 'ObjectInspectorWin',
    Left_.ActiveWindow.Name);
  AssertEquals('the components stand right', 'ComponentsWin',
    Right_.ActiveWindow.Name);
  AssertTrue('both are seen', Inspector.IsVisible and Palette.IsVisible);
  ModuleSwitch.ItemIndex := 0;
  Form.Poll;
  AssertEquals('Code brings back what stood there', Stood,
    Left_.ActiveWindow.Name);
  AssertEquals('and the right side is empty again', 0, Right_.WindowCount);
  ModuleSwitch.ItemIndex := 1;
  Form.Poll;
  AssertEquals('Design shows its windows again', 'ComponentsWin',
    Right_.ActiveWindow.Name);
end;

procedure TMainFormDesignTests.ClickingAControlShowsItsProperties;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  AssertEquals('a click picks the button', 'Button1', Designer.Primary);
  AssertEquals('its caption is shown', 'Button1', PropertyText('Caption'));
  AssertEquals('and its width', '75', PropertyText('Width'));
  AssertTrue('Lazarus shows many more than ten rows: ' +
    IntToStr(Length(Designer.Rows.Rows)), Length(Designer.Rows.Rows) > 50);
end;

initialization
  RegisterTest(TMainFormDesignTests);
end.
