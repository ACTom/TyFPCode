unit test_mainform_design;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, LCLType, fpcunit, testregistry,
  tyControls.Segmented, tyControls.ValueListEditor,
  tyfpcode.core.settings, tyfpcode.mainform, tyfpcode.app.editortabs,
  tyfpcode.ui.designcanvas, test_support;

type
  TMainFormDesignTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function Canvas: TTyDesignCanvasFrame;
    function Inspector: TTyValueListEditor;
    function ModuleSwitch: TTySegmented;
    function OpenMainFormCopy: string;
    procedure ChooseDesign;
    procedure PressKey(AKey: Word; AShift: TShiftState);
    function WaitForPicture: Boolean;
    function WaitForInspector: Boolean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OpeningAFormUnitStaysOnCode;
    procedure TheSwitchOffersCodeDesignAndLfm;
    procedure ChoosingDesignDrawsTheRealForm;
    procedure ClickingAControlSelectsItAndShowsItsProperties;
    procedure F12SwitchesBetweenCodeAndDesign;
  end;

implementation

uses
  Forms;

const
  DesignTimeoutMs = QWord(60000);

procedure TMainFormDesignTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-designform-'));
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormDesignTests.TearDown;
var
  FailedPath, StateDirectory: string;
  Removed: Boolean;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 10000, FailedPath);
  inherited TearDown;
  AssertTrue('the design form test tree is removed: ' + FailedPath, Removed);
end;

function TMainFormDesignTests.Canvas: TTyDesignCanvasFrame;
begin
  Result := FForm.FindComponent('DesignCanvas') as TTyDesignCanvasFrame;
  AssertNotNull('the window has a design canvas', Result);
end;

function TMainFormDesignTests.Inspector: TTyValueListEditor;
begin
  Result := FForm.FindComponent('DesignInspectorGrid') as TTyValueListEditor;
  AssertNotNull('the window has an object inspector', Result);
end;

function TMainFormDesignTests.ModuleSwitch: TTySegmented;
begin
  Result := FForm.FindComponent('ModuleSwitch') as TTySegmented;
  AssertNotNull('the window has a module switch', Result);
end;

function TMainFormDesignTests.OpenMainFormCopy: string;
begin
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.lfm',
    FRoot + 'tyfpcode.mainform.lfm');
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.pas',
    FRoot + 'tyfpcode.mainform.pas');
  Result := FRoot + 'tyfpcode.mainform.pas';
  FForm.Show;
  AssertTrue('the form unit opens', FForm.OpenDocument(Result));
  FForm.Poll;
  AssertTrue('as a module tab', FForm.EditorTabs[FForm.EditorTabs.Active].Kind =
    etkModule);
end;

procedure TMainFormDesignTests.ChooseDesign;
begin
  ModuleSwitch.ItemIndex := 1;
  FForm.Poll;
end;

procedure TMainFormDesignTests.PressKey(AKey: Word; AShift: TShiftState);
var
  Key: Word;
begin
  Key := AKey;
  FForm.OnKeyDown(FForm, Key, AShift);
end;

function TMainFormDesignTests.WaitForPicture: Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + DesignTimeoutMs;
  while not Canvas.HasPicture and (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Application.ProcessMessages;
    Sleep(20);
  end;
  Result := Canvas.HasPicture;
end;

function TMainFormDesignTests.WaitForInspector: Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + DesignTimeoutMs;
  while (Inspector.RowCount < 1) and (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Application.ProcessMessages;
    Sleep(20);
  end;
  Result := Inspector.RowCount >= 1;
end;

procedure TMainFormDesignTests.OpeningAFormUnitStaysOnCode;
begin
  OpenMainFormCopy;
  AssertTrue('the tab shows the code', FForm.EditorTabs[
    FForm.EditorTabs.Active].View = mvCode);
  AssertEquals('and no designer starts on its own', 'None',
    FForm.DesignerStateName);
end;

procedure TMainFormDesignTests.TheSwitchOffersCodeDesignAndLfm;
begin
  OpenMainFormCopy;
  AssertEquals('three views', 3, ModuleSwitch.Items.Count);
  AssertEquals('Code first', 'Code', ModuleSwitch.Items[0]);
  AssertEquals('Design in the middle, where Delphi users look', 'Design',
    ModuleSwitch.Items[1]);
  AssertEquals('LFM last', 'LFM', ModuleSwitch.Items[2]);
end;

procedure TMainFormDesignTests.ChoosingDesignDrawsTheRealForm;
begin
  OpenMainFormCopy;
  ChooseDesign;
  AssertTrue('the tab shows the design', FForm.EditorTabs[
    FForm.EditorTabs.Active].View = mvDesign);
  AssertTrue('the real form is drawn: ' + FForm.DesignerStateName,
    WaitForPicture);
  AssertTrue('in the canvas', Canvas.Visible);
  AssertEquals('as wide as the form', 1100, Canvas.PictureWidth);
  AssertEquals('as high as the form', 760, Canvas.PictureHeight);
  AssertEquals('the scene names the form', 'MainForm', Canvas.Scene.RootName);
  AssertFalse('the code editor steps aside',
    (FForm.FindComponent('CodeEditor') as TControl).Visible);
end;

procedure TMainFormDesignTests.ClickingAControlSelectsItAndShowsItsProperties;
var
  Index: Integer;
  Found: Boolean;
begin
  OpenMainFormCopy;
  ChooseDesign;
  AssertTrue('the real form is drawn', WaitForPicture);
  Found := False;
  for Index := 0 to High(Canvas.Scene.Items) do
    if Canvas.Scene.Items[Index].Name = 'CommandCenterButton' then
    begin
      Found := True;
      AssertEquals('a click on it picks it', 'CommandCenterButton',
        Canvas.ClickAt(Canvas.Scene.Items[Index].X + 4,
        Canvas.Scene.Items[Index].Y + 4));
    end;
  AssertTrue('the scene places the command center button', Found);
  AssertTrue('the inspector shows its properties', WaitForInspector);
  Found := False;
  for Index := 0 to Inspector.RowCount - 1 do
    if Inspector.Keys[Index] = 'Width' then
      Found := True;
  AssertTrue('its width among them', Found);
end;

procedure TMainFormDesignTests.F12SwitchesBetweenCodeAndDesign;
begin
  OpenMainFormCopy;
  PressKey(VK_F12, []);
  AssertTrue('F12 shows the design', FForm.EditorTabs[
    FForm.EditorTabs.Active].View = mvDesign);
  AssertEquals('and the switch says so', 1, ModuleSwitch.ItemIndex);
  PressKey(VK_F12, []);
  AssertTrue('F12 again shows the code', FForm.EditorTabs[
    FForm.EditorTabs.Active].View = mvCode);
end;

initialization
  RegisterTest(TMainFormDesignTests);
end.
