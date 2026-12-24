unit test_mainform_dialogs;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Menus, Forms, Controls, fpcunit, testregistry,
  tyControls.Button, tyfpcode.ui.framedialog, test_design_support;

type
  TMainFormDialogsTests = class(TTyDesignWindowTestCase)
  private
    FFontSizeSeen: Integer;
    FSaved: TTyShowFrameDialog;
    FWaited: Boolean;
    procedure ChangeAndAnswer(AOk: Boolean);
    procedure ChangeAndCancel(AData: PtrInt);
    procedure ChangeAndSayOk(AData: PtrInt);
    procedure ChangeAndEscape(AData: PtrInt);
    procedure FinishTheNewUnit(AData: PtrInt);
    procedure PressKey(ATop: TTyButton);
    procedure Choose(const ATop, ACaption: string);
    procedure OpenDemo;
    function Size: Integer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SettingsAndFlowsOpenInDialogs;
    procedure CancelPutsTheSettingsBack;
    procedure OkKeepsTheSettings;
    procedure EscapeCancels;
    procedure TheWindowWaitsForTheAnswer;
    procedure ANewUnitClosesTheDialogThatWaits;
    procedure AFlowStartsInItsContents;
    procedure ADoubleClickOnATemplateGoesOn;
  end;

implementation

uses
  LCLType, ATSynEdit, tyControls.Edit, tyfpcode.app.preferences,
  tyfpcode.core.options, tyfpcode.ui.deployflow, tyfpcode.ui.newitemflow, test_support;

type
  TTyControlAccess = class(TControl);
  TTyDialogAccess = class(TTyFrameDialog);

const
  DemoLpi =
    '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectOptions>'#10'    <Version Value="12"/>'#10 +
    '    <Units>'#10'      <Unit>'#10 +
    '        <Filename Value="demo.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '      </Unit>'#10'    </Units>'#10 +
    '  </ProjectOptions>'#10'</CONFIG>'#10;

procedure TMainFormDialogsTests.SetUp;
begin
  inherited SetUp;
  FSaved := ShowFrameDialog;
  FWaited := False;
end;

procedure TMainFormDialogsTests.TearDown;
begin
  ShowFrameDialog := FSaved;
  inherited TearDown;
end;

function TMainFormDialogsTests.Size: Integer;
begin
  Result := (Form.FindComponent('CodeEditor') as TATSynEdit).Font.Size;
end;

procedure TMainFormDialogsTests.PressKey(ATop: TTyButton);
begin
  TTyControlAccess(ATop).Click;
end;

procedure TMainFormDialogsTests.OpenDemo;
begin
  WriteTestFile(Root + 'demo.lpi', DemoLpi);
  WriteTestFile(Root + 'demo.lpr', 'program demo;'#10'begin'#10'end.'#10);
  AssertTrue('the project opens', Form.OpenDocument(Root + 'demo.lpi'));
  Form.Poll;
end;

procedure TMainFormDialogsTests.Choose(const ATop, ACaption: string);
var
  Item: TMenuItem;
begin
  Item := (Form.FindComponent('MainMenu') as TMainMenu).Items.Find(ATop).
    Find(ACaption);
  AssertNotNull(ATop + ' has ' + ACaption, Item);
  Item.Click;
  Form.Poll;
end;

procedure TMainFormDialogsTests.SettingsAndFlowsOpenInDialogs;
const
  Entries: array[0..4, 0..2] of string = (
    ('&Tools', 'Settings...', 'SettingsFrame'),
    ('&Project', 'Project Options...', 'ProjectOptionsFrame'),
    ('&Project', 'New Project or Item...', 'NewItemFlowFrame'),
    ('&File', 'Export as Lazarus Template...', 'ExportFlowFrame'),
    ('&Run', 'Deploy...', 'DeployFlowFrame'));
var
  Entry, Tabs: Integer;
  Frame: TControl;
  Host: TCustomForm;
  Tidy: string;
begin
  Form.Show;
  OpenDemo;
  Tabs := Form.EditorTabs.Count;
  Tidy := '';
  for Entry := Low(Entries) to High(Entries) do
  begin
    Choose(Entries[Entry, 0], Entries[Entry, 1]);
    Frame := Form.FindComponent(Entries[Entry, 2]) as TControl;
    AssertNotNull(Entries[Entry, 1] + ' shows its page', Frame);
    Host := GetParentForm(Frame);
    if Host = Form then
      Tidy := Tidy + Entries[Entry, 1] + ' stands in the main window. '
    else
    begin
      AssertTrue(Entries[Entry, 1] + ' is shown', Host.Visible);
      KeepPictureOf(Host, 'dialog-' + Entries[Entry, 2]);
      KeepPictureOf((Host as TTyFrameDialog).TitleBar, 'title-' +
        Entries[Entry, 2]);
      Host.Close;
      AssertFalse(Entries[Entry, 1] + ' can be closed', Host.Visible);
    end;
  end;
  AssertEquals('', Tidy);
  AssertEquals('no tab is taken', Tabs, Form.EditorTabs.Count);
end;

procedure TMainFormDialogsTests.ChangeAndAnswer(AOk: Boolean);
begin
  FWaited := fsModal in DialogOf(Form.SettingsFrame).FormState;
  Form.SettingsFrame.OpenPage(PageDisplay);
  TTyCustomEdit(Form.SettingsFrame.RowOf(PrefFontSize).Editor).Text := '17';
  Form.SettingsFrame.RowOf(PrefFontSize).Commit;
  FFontSizeSeen := Size;
  if AOk then
    PressKey(Form.SettingsFrame.OkButton)
  else
    PressKey(Form.SettingsFrame.CancelButton);
end;

procedure TMainFormDialogsTests.ChangeAndCancel(AData: PtrInt);
begin
  ChangeAndAnswer(False);
end;

procedure TMainFormDialogsTests.ChangeAndSayOk(AData: PtrInt);
begin
  ChangeAndAnswer(True);
end;

procedure TMainFormDialogsTests.CancelPutsTheSettingsBack;
var
  Before: Integer;
  Chord: string;
begin
  Before := Size;
  Choose('&Tools', 'Settings...');
  Form.SettingsFrame.OpenPage(PageKeyboard);
  Chord := string.Join('|', Form.KeyAssignments.Snapshot);
  AssertTrue(Form.KeyAssignments.Assign('workbench.build',
    'Ctrl+Alt+Shift+B'));
  AssertTrue('the key is another one', Chord <>
    string.Join('|', Form.KeyAssignments.Snapshot));
  ChangeAndAnswer(False);
  AssertEquals('it acted at once', 17, FFontSizeSeen);
  AssertFalse('the dialog is closed',
    DialogOf(Form.SettingsFrame).Visible);
  AssertEquals('the size is back', Before, Size);
  AssertEquals('so are the keys', Chord,
    string.Join('|', Form.KeyAssignments.Snapshot));
  Choose('&Tools', 'Settings...');
  Form.SettingsFrame.OpenPage(PageDisplay);
  AssertEquals('the dialog shows it too', IntToStr(Before),
    TTyCustomEdit(Form.SettingsFrame.RowOf(PrefFontSize).Editor).Text);
end;

procedure TMainFormDialogsTests.OkKeepsTheSettings;
begin
  Choose('&Tools', 'Settings...');
  Form.SettingsFrame.OpenPage(PageDisplay);
  TTyCustomEdit(Form.SettingsFrame.RowOf(PrefFontSize).Editor).Text := '99';
  PressKey(Form.SettingsFrame.OkButton);
  AssertTrue('a wrong value keeps it open',
    DialogOf(Form.SettingsFrame).Visible);
  ChangeAndAnswer(True);
  AssertFalse(DialogOf(Form.SettingsFrame).Visible);
  AssertEquals(17, Size);
end;

procedure TMainFormDialogsTests.ChangeAndEscape(AData: PtrInt);
var
  Pressed: Word;
begin
  Form.SettingsFrame.OpenPage(PageDisplay);
  TTyCustomEdit(Form.SettingsFrame.RowOf(PrefFontSize).Editor).Text := '17';
  Form.SettingsFrame.RowOf(PrefFontSize).Commit;
  FFontSizeSeen := Size;
  Pressed := VK_ESCAPE;
  TTyDialogAccess(DialogOf(Form.SettingsFrame)).KeyDown(Pressed, []);
end;

procedure TMainFormDialogsTests.EscapeCancels;
var
  Before: Integer;
begin
  Form.Show;
  Before := Size;
  ShowFrameDialog := @ShowAndWait;
  Application.QueueAsyncCall(@ChangeAndEscape, 0);
  Choose('&Tools', 'Settings...');
  AssertEquals('it had changed', 17, FFontSizeSeen);
  AssertEquals('and is back', Before, Size);
end;

procedure TMainFormDialogsTests.TheWindowWaitsForTheAnswer;
var
  Before: Integer;
begin
  Form.Show;
  Before := Size;
  ShowFrameDialog := @ShowAndWait;
  Application.QueueAsyncCall(@ChangeAndCancel, 0);
  Choose('&Tools', 'Settings...');
  AssertTrue('the window waited', FWaited);
  AssertEquals('Cancel put it back', Before, Size);
  FWaited := False;
  Application.QueueAsyncCall(@ChangeAndSayOk, 0);
  Choose('&Tools', 'Settings...');
  AssertTrue('it waits again', FWaited);
  AssertEquals('OK kept it', 17, Size);
end;

procedure TMainFormDialogsTests.FinishTheNewUnit(AData: PtrInt);
var
  Flow: TTyNewItemFlowFrame;
begin
  Flow := Form.FindComponent('NewItemFlowFrame') as TTyNewItemFlowFrame;
  FWaited := fsModal in DialogOf(Flow).FormState;
  Flow.ChooseTemplate('builtin.unit');
  PressKey(Flow.NextButton);
  PressKey(Flow.NextButton);
  PressKey(Flow.NextButton);
  Form.Poll;
end;

procedure TMainFormDialogsTests.ANewUnitClosesTheDialogThatWaits;
begin
  Form.Show;
  OpenDemo;
  ShowFrameDialog := @ShowAndWait;
  Application.QueueAsyncCall(@FinishTheNewUnit, 0);
  Choose('&Project', 'New Project or Item...');
  AssertTrue('the window waited', FWaited);
  AssertTrue('the unit is written', FileExists(Root + 'unit1.pas'));
end;

procedure TMainFormDialogsTests.AFlowStartsInItsContents;
var
  Deploy: TTyDeployFlowFrame;
  Flow: TTyNewItemFlowFrame;
begin
  Form.Show;
  Choose('&Project', 'New Project or Item...');
  Flow := Form.FindComponent('NewItemFlowFrame') as TTyNewItemFlowFrame;
  AssertEquals('New starts in the list of templates',
    Flow.TemplateGroups.Name, DialogOf(Flow).ActiveControl.Name);
  AssertEquals('New Project or Item', DialogOf(Flow).Caption);
  DialogOf(Flow).Close;
  Choose('&Run', 'Deploy...');
  Deploy := Form.FindComponent('DeployFlowFrame') as TTyDeployFlowFrame;
  AssertEquals('Deploy in its first field', Deploy.TargetNameEdit.Name,
    DialogOf(Deploy).ActiveControl.Name);
end;

procedure TMainFormDialogsTests.ADoubleClickOnATemplateGoesOn;
var
  Flow: TTyNewItemFlowFrame;
begin
  Form.Show;
  Choose('&Project', 'New Project or Item...');
  Flow := Form.FindComponent('NewItemFlowFrame') as TTyNewItemFlowFrame;
  Flow.TemplateGroups.SelectItem(1, 0);
  AssertTrue('a double click is heard',
    Assigned(Flow.TemplateGroups.OnItemDblClick));
  Flow.TemplateGroups.OnItemDblClick(Flow.TemplateGroups, 1, 0);
  AssertEquals('it goes on to the details', 1, Flow.Step);
end;

initialization
  RegisterTest(TMainFormDialogsTests);

end.
