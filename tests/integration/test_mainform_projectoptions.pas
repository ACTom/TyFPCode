unit test_mainform_projectoptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyControls.TabSet,
  tyfpcode.app.controller,
  tyfpcode.lazarus.lpibook, tyfpcode.ui.optionrow,
  tyfpcode.ui.optionsframe, test_controller, test_design_support;

type
  TMainFormProjectOptionsTests = class(TTyDesignWindowTestCase)
  private
    FDialogs: TFakeAppDialogs;
    function Frame: TTyOptionsFrame;
    function Strip: TTyTabSet;
    function TabIndex: Integer;
    function Written(const AName: string): string;
    procedure AssertHas(const AMessage, APart, AText: string);
    procedure ChooseMode(const AName: string);
    procedure OpenOptions(const APage: string = '');
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure TypeInto(const AId, AText: string);
  protected
    procedure SetUp; override;
  published
    procedure TheOptionsOpenFromTheMenu;
    procedure RunParametersHaveAnEntryOfTheirOwn;
    procedure AChangeIsMarkedAndSaved;
    procedure SavingTellsTheWindow;
    procedure RevertTakesTheChangesBack;
    procedure ClosingAsksForWhatIsNotSaved;
    procedure ClosingTheWindowAsksToo;
    procedure ClosingTheProjectAsksToo;
    procedure OpeningAnotherProjectAsksToo;
    procedure ANumberThatDiffersIsLeftAlone;
    procedure BuildingSavesTheOptionsFirst;
    procedure TheCompilerPagesFollowTheMode;
    procedure AModeIsAddedRenamedAndRemoved;
    procedure FormsAreOrderedInTheirList;
    procedure PackagesAreAddedFromThoseLazarusKnows;
    procedure AFileChangedMeanwhileKeepsBothChanges;
    procedure AnotherProjectBringsItsOwnOptions;
    procedure ShortOptionsShareARow;
    procedure ANarrowPageStacksThem;
    procedure ARefusedValueMakesRoomForItsReason;
    procedure EveryPageLooksRight;
  end;

implementation

uses
  LCLType, Menus, tyControls.Base, tyControls.Edit,
  tyControls.ToggleSwitch, tyfpcode.core.options,
  test_support;

const
  ProjectText =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10 +
    '    <General>'#10 +
    '      <Title Value="demo"/>'#10 +
    '    </General>'#10 +
    '    <BuildModes>'#10 +
    '      <Item Name="Default" Default="True"/>'#10 +
    '      <Item Name="Release">'#10 +
    '        <CompilerOptions>'#10 +
    '          <Version Value="11"/>'#10 +
    '        </CompilerOptions>'#10 +
    '      </Item>'#10 +
    '    </BuildModes>'#10 +
    '    <RequiredPackages>'#10 +
    '      <Item>'#10 +
    '        <PackageName Value="LCL"/>'#10 +
    '      </Item>'#10 +
    '    </RequiredPackages>'#10 +
    '    <Units>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="demo.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '      </Unit>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="a.pas"/>'#10 +
    '        <ComponentName Value="FormA"/>'#10 +
    '      </Unit>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="b.pas"/>'#10 +
    '        <ComponentName Value="FormB"/>'#10 +
    '      </Unit>'#10 +
    '    </Units>'#10 +
    '  </ProjectOptions>'#10 +
    '  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10 +
    '  </CompilerOptions>'#10 +
    '</CONFIG>'#10;
  ProgramText =
    'program demo;'#10 +
    'begin'#10 +
    '  Application.Initialize;'#10 +
    '  Application.CreateForm(TFormA, FormA);'#10 +
    '  Application.Run;'#10 +
    'end.'#10;

procedure TMainFormProjectOptionsTests.SetUp;
begin
  inherited SetUp;
  FDialogs := TFakeAppDialogs.Create;
  Form.SetDialogsForTest(FDialogs);
  FDialogs.UnsavedChoice := tucDiscard;
  while Form.Controller.Documents.Count > 0 do
    Form.Controller.CloseDocument(Form.Controller.Documents.Count - 1);
  WriteTestFile(Root + 'demo.lpi', ProjectText);
  WriteTestFile(Root + 'demo.lpr', ProgramText);
  AssertTrue('the project opens', Form.OpenDocument(Root + 'demo.lpi'));
  Form.Poll;
end;

function TMainFormProjectOptionsTests.Frame: TTyOptionsFrame;
begin
  Result := Form.ProjectOptionsFrame;
end;

function TMainFormProjectOptionsTests.Strip: TTyTabSet;
begin
  Result := Form.FindComponent('DocumentTabs') as TTyTabSet;
end;

function TMainFormProjectOptionsTests.TabIndex: Integer;
begin
  Result := Form.EditorTabs.IndexOfFlow('project-options');
end;

function TMainFormProjectOptionsTests.Written(const AName: string): string;
begin
  Result := ReadTestFile(Root + AName);
end;

procedure TMainFormProjectOptionsTests.AssertHas(const AMessage, APart,
  AText: string);
begin
  AssertTrue(AMessage + ': ' + AText, Pos(APart, AText) > 0);
end;

procedure TMainFormProjectOptionsTests.Press(AKey: Word;
  AShift: TShiftState);
var
  Pressed: Word;
begin
  Pressed := AKey;
  Form.OnKeyDown(Form, Pressed, AShift);
end;

procedure TMainFormProjectOptionsTests.OpenOptions(const APage: string);
begin
  Press(VK_F11, [ssCtrl, ssShift]);
  AssertTrue('the options are open', TabIndex >= 0);
  if APage <> '' then
    Frame.OpenPage(APage);
end;

procedure TMainFormProjectOptionsTests.ChooseMode(const AName: string);
begin
  Form.ModeBar.ModeCombo.ItemIndex :=
    Form.ModeBar.ModeCombo.Items.IndexOf(AName);
  Form.ModeBar.ModeCombo.OnChange(Form.ModeBar.ModeCombo);
  Form.Poll;
end;

procedure TMainFormProjectOptionsTests.TypeInto(const AId, AText: string);
var
  Row: TTyOptionRowFrame;
begin
  Row := Frame.RowOf(AId);
  AssertNotNull(AId + ' has a row', Row);
  TTyCustomEdit(Row.Editor).Text := AText;
  Row.Commit;
  Form.Poll;
end;

procedure TMainFormProjectOptionsTests.TheOptionsOpenFromTheMenu;
var
  Menu: TMainMenu;
begin
  Menu := Form.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Project').Click;
  Menu.Items.Find('&Project').Find('Project Options...').Click;
  AssertEquals('a tab of its own', TabIndex, Form.EditorTabs.Active);
  AssertEquals('Options: demo', Form.EditorTabs.Caption(TabIndex));
  AssertEquals('on the first page', PageApplication, Frame.Page);
  AssertEquals('demo', TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
  AssertFalse('nothing to save', Frame.SaveButton.Enabled);
end;

procedure TMainFormProjectOptionsTests.RunParametersHaveAnEntryOfTheirOwn;
begin
  AssertTrue(Form.Commands.Run('workbench.runparameters'));
  AssertEquals(PageRun, Frame.Page);
  TypeInto(OptParameters, '--fast');
  AssertTrue(Form.Commands.Run('workbench.save'));
  AssertEquals('the next run uses them', '--fast',
    Form.Controller.Project.Run.Parameters);
end;

procedure TMainFormProjectOptionsTests.AChangeIsMarkedAndSaved;
begin
  OpenOptions;
  TypeInto(OptTitle, 'better');
  AssertTrue('the tab is marked',
    Strip.TabState(TabIndex).Modified);
  AssertTrue('it can be saved', Frame.SaveButton.Enabled);
  AssertEquals('There are changes that are not saved.',
    Frame.ChangesLabel.Caption);
  AssertEquals('not before it is asked for', ProjectText,
    Written('demo.lpi'));
  Press(VK_S, [ssCtrl]);
  Form.Poll;
  AssertEquals('one line changed', StringReplace(ProjectText,
    'Title Value="demo"', 'Title Value="better"', []),
    Written('demo.lpi'));
  AssertHas('the program follows', 'Application.Title:=''better'';',
    Written('demo.lpr'));
  AssertFalse('the mark goes',
    Strip.TabState(TabIndex).Modified);
  AssertFalse(Frame.SaveButton.Enabled);
  AssertEquals('', Frame.ChangesLabel.Caption);
end;

procedure TMainFormProjectOptionsTests.SavingTellsTheWindow;
begin
  OpenOptions(PagePaths);
  TypeInto(OptProgramFile, 'bin' + PathDelim + 'other');
  Frame.SaveButton.OnClick(Frame.SaveButton);
  AssertHas('the next build goes there', 'bin' + PathDelim + 'other',
    Form.Controller.Project.TargetPathForMode('Default'));
end;

procedure TMainFormProjectOptionsTests.RevertTakesTheChangesBack;
begin
  OpenOptions;
  TypeInto(OptTitle, 'better');
  Frame.RevertButton.OnClick(Frame.RevertButton);
  Form.Poll;
  AssertEquals('demo', TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
  AssertFalse(Frame.RevertButton.Enabled);
end;

procedure TMainFormProjectOptionsTests.ClosingAsksForWhatIsNotSaved;
begin
  OpenOptions;
  TypeInto(OptTitle, 'better');
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('it stays', Form.CloseTab(TabIndex));
  AssertEquals('better', TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
  FDialogs.UnsavedChoice := tucSave;
  AssertTrue(Form.CloseTab(TabIndex));
  AssertEquals('it is gone', -1, TabIndex);
  AssertHas('and saved', 'Title Value="better"', Written('demo.lpi'));
  OpenOptions;
  TypeInto(OptTitle, 'worse');
  FDialogs.UnsavedChoice := tucDiscard;
  AssertTrue(Form.CloseTab(TabIndex));
  AssertHas('thrown away', 'Title Value="better"', Written('demo.lpi'));
  OpenOptions;
  AssertEquals('better', TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
end;

procedure TMainFormProjectOptionsTests.ClosingTheWindowAsksToo;
var
  CanClose: Boolean;
begin
  OpenOptions;
  TypeInto(OptTitle, 'better');
  FDialogs.UnsavedChoice := tucCancel;
  CanClose := True;
  Form.OnCloseQuery(Form, CanClose);
  AssertFalse(CanClose);
  AssertEquals('what was typed is still there', 'better',
    TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
end;

procedure TMainFormProjectOptionsTests.BuildingSavesTheOptionsFirst;
begin
  OpenOptions;
  TypeInto(OptTitle, 'better');
  AssertTrue('the build may go on', Form.Controller.OnSaveInputs());
  AssertHas('in time for the compiler', 'Title Value="better"',
    Written('demo.lpi'));
  AssertEquals('without a question', 0, FDialogs.UnsavedPrompts);
end;

procedure TMainFormProjectOptionsTests.TheCompilerPagesFollowTheMode;
var
  Switch: TTyToggleSwitch;
begin
  OpenOptions;
  AssertFalse('the modes do not matter here', Frame.ToolHost.Visible);
  Frame.OpenPage(PageCode);
  AssertTrue('here they do', Frame.ToolHost.Visible);
  AssertEquals('All build modes Default Release', string.Join(' ',
    Form.ModeBar.ModeCombo.Items.ToStringArray));
  AssertEquals('the active one is shown', 'Default',
    Form.ModeBar.ModeCombo.Text);
  ChooseMode('Release');
  Switch := Frame.RowOf(OptRangeChecks).Editor as TTyToggleSwitch;
  Switch.Checked := True;
  Form.Poll;
  ChooseMode('Default');
  AssertFalse('not in this one', Switch.Checked);
  ChooseMode('All build modes');
  AssertHas('it says that they differ', '(differs between the build modes)',
    Frame.RowOf(OptRangeChecks).TitleLabel.Caption);
end;

procedure TMainFormProjectOptionsTests.AModeIsAddedRenamedAndRemoved;
begin
  OpenOptions(PageCode);
  ChooseMode('Release');
  Form.ModeBar.AddButton.OnClick(nil);
  AssertTrue('a name is asked for', Form.ModeBar.NameEdit.Visible);
  Form.ModeBar.NameEdit.Text := 'default';
  Form.ModeBar.AcceptButton.OnClick(nil);
  AssertEquals('There is already a build mode default.',
    Form.ModeBar.ReasonLabel.Caption);
  Form.ModeBar.NameEdit.Text := 'Fast';
  Form.ModeBar.AcceptButton.OnClick(nil);
  AssertFalse('done', Form.ModeBar.NameEdit.Visible);
  AssertEquals('Fast', Form.ModeBar.ModeCombo.Text);
  Form.ModeBar.RenameButton.OnClick(nil);
  AssertEquals('Fast', Form.ModeBar.NameEdit.Text);
  Form.ModeBar.NameEdit.Text := 'Faster';
  Form.ModeBar.AcceptButton.OnClick(nil);
  ChooseMode('Release');
  Form.ModeBar.RemoveButton.OnClick(nil);
  AssertEquals('All build modes Default Faster', string.Join(' ',
    Form.ModeBar.ModeCombo.Items.ToStringArray));
  Press(VK_S, [ssCtrl]);
  AssertEquals('the window knows them', 2,
    Form.Controller.Project.BuildModeCount);
  AssertEquals('Faster', Form.Controller.Project.BuildModes[1].Name);
end;

procedure TMainFormProjectOptionsTests.FormsAreOrderedInTheirList;
begin
  OpenOptions(PageForms);
  AssertTrue(Form.ProjectFormsFrame.Visible);
  with Form.ProjectFormsFrame do
  begin
    AssertEquals('FormA  (main form)', FormsList.Items[0]);
    AssertEquals('FormB', FormsList.Items[1]);
    AssertTrue(FormsList.Checked[0]);
    AssertFalse('that one is not created', FormsList.Checked[1]);
    FormsList.Checked[1] := True;
    FormsList.OnClickCheck(FormsList);
    FormsList.ItemIndex := 1;
    FormsList.OnClick(FormsList);
    AssertTrue(UpButton.Enabled);
    MainButton.OnClick(MainButton);
    AssertEquals('FormB  (main form)', FormsList.Items[0]);
    AssertEquals('it stays selected', 0, FormsList.ItemIndex);
  end;
  Press(VK_S, [ssCtrl]);
  AssertHas('in the program', '  Application.CreateForm(TFormB, FormB);'#10 +
    '  Application.CreateForm(TFormA, FormA);'#10, Written('demo.lpr'));
end;

procedure TMainFormProjectOptionsTests.
  PackagesAreAddedFromThoseLazarusKnows;
begin
  OpenOptions(PagePackages);
  with Form.ProjectPackagesFrame do
  begin
    AssertEquals(1, RequiredList.Items.Count);
    AssertTrue('there are many to choose from', KnownList.Items.Count > 20);
    AssertEquals('what is needed is not offered', -1,
      KnownList.Items.IndexOf('lcl'));
    Filter('synedit');
    AssertTrue('found', AddButton.Enabled);
    AddButton.OnClick(AddButton);
    AssertEquals(2, RequiredList.Items.Count);
  end;
  Press(VK_S, [ssCtrl]);
  AssertHas('with the name it gives itself', '<PackageName Value="SynEdit"/>',
    Written('demo.lpi'));
  AssertEquals(2, Form.Controller.Project.PackageCount);
  with Form.ProjectPackagesFrame do
  begin
    Surface.SelectRow(1);
    AssertTrue(RemoveButton.Enabled);
    RemoveButton.OnClick(RemoveButton);
  end;
  Press(VK_S, [ssCtrl]);
  AssertEquals(ProjectText, Written('demo.lpi'));
end;

procedure TMainFormProjectOptionsTests.
  AFileChangedMeanwhileKeepsBothChanges;
var
  Deadline: QWord;
begin
  OpenOptions;
  TypeInto(OptTitle, 'better');
  Sleep(20);
  WriteTestFile(Root + 'demo.lpi', StringReplace(ProjectText,
    'Name="Release"', 'Name="Shipping"', []));
  Deadline := GetTickCount64 + 5000;
  repeat
    Form.Poll;
    Sleep(20);
  until (Form.Controller.Project.BuildModes[1].Name = 'Shipping') or
    (GetTickCount64 > Deadline);
  AssertEquals('the file is read again', 'Shipping',
    Form.Controller.Project.BuildModes[1].Name);
  Form.Poll;
  AssertEquals('what was typed stays', 'better',
    TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
  Press(VK_S, [ssCtrl]);
  AssertHas('one change', 'Name="Shipping"', Written('demo.lpi'));
  AssertHas('and the other', 'Title Value="better"', Written('demo.lpi'));
end;

procedure TMainFormProjectOptionsTests.ClosingTheProjectAsksToo;
begin
  OpenOptions;
  TypeInto(OptTitle, 'better');
  FDialogs.UnsavedChoice := tucCancel;
  Form.Commands.Run('workbench.closeproject');
  Form.Poll;
  AssertNotNull('the project stays', Form.Controller.Project);
  AssertTrue('with its options', TabIndex >= 0);
  AssertEquals('better', TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
  FDialogs.UnsavedChoice := tucSave;
  Form.Commands.Run('workbench.closeproject');
  Form.Poll;
  AssertNull('it goes', Form.Controller.Project);
  if Assigned(Form.ProjectPackagesFrame) then
    Form.ProjectPackagesFrame.FilterBox.OnInvokeSearch(nil);
  AssertEquals(-1, TabIndex);
  AssertHas('and is saved', 'Title Value="better"', Written('demo.lpi'));
end;

procedure TMainFormProjectOptionsTests.OpeningAnotherProjectAsksToo;
begin
  OpenOptions;
  WriteTestFile(Root + 'other.lpi', StringReplace(ProjectText,
    'Title Value="demo"', 'Title Value="other"', []));
  TypeInto(OptTitle, 'better');
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse(Form.OpenDocument(Root + 'other.lpi'));
  AssertEquals('the project stays', Root + 'demo.lpi',
    Form.Controller.Project.Path);
  FDialogs.UnsavedChoice := tucSave;
  AssertTrue(Form.OpenDocument(Root + 'other.lpi'));
  AssertHas('it is saved', 'Title Value="better"', Written('demo.lpi'));
end;

procedure TMainFormProjectOptionsTests.ANumberThatDiffersIsLeftAlone;
var
  Reason: string;
  Row: TTyOptionRowFrame;
begin
  OpenOptions;
  Form.Show;
  AssertTrue(Form.ProjectOptions.Lpi.AddMode('Other', 'Default', Reason));
  AssertTrue(Form.ProjectOptions.SetValue(OptErrorCount, '5', Reason));
  Form.ProjectOptions.Lpi.Mode := '';
  Form.Poll;
  Frame.OpenPage(PageMessages);
  Form.Poll;
  Row := Frame.RowOf(OptErrorCount);
  AssertEquals('nothing is shown', '', TTyCustomEdit(Row.Editor).Text);
  Form.ActiveControl := Row.Editor;
  Form.ActiveControl := Frame.SearchBox;
  AssertEquals('each mode keeps its own', '5',
    Form.ProjectOptions.Lpi.ValueIn('Other', OptErrorCount));
  AssertEquals('1', Form.ProjectOptions.Lpi.ValueIn(
    Form.ProjectOptions.Lpi.Modes[0], OptErrorCount));
  AssertFalse(Row.ReasonLabel.Visible);
end;

procedure TMainFormProjectOptionsTests.AnotherProjectBringsItsOwnOptions;
begin
  OpenOptions;
  WriteTestFile(Root + 'other.lpi', StringReplace(ProjectText,
    'Title Value="demo"', 'Title Value="other"', []));
  AssertTrue(Form.OpenDocument(Root + 'other.lpi'));
  Form.Poll;
  Press(VK_F11, [ssCtrl, ssShift]);
  AssertEquals('Options: other', Form.EditorTabs.Caption(TabIndex));
  AssertEquals('other', TTyCustomEdit(Frame.RowOf(OptTitle).Editor).Text);
end;

procedure TMainFormProjectOptionsTests.ShortOptionsShareARow;
const
  Info = 'ProjectOptions/VersionInfo/';
  Numbers: array[0..3] of string = (OptMajor, Info +
    'MinorVersionNr/Value', Info + 'RevisionNr/Value', Info +
    'BuildNr/Value');
var
  First, Row: TTyOptionRowFrame;
  Id: string;
  Switches: Integer;
begin
  Form.Show;
  Form.Width := 1400;
  OpenOptions(PageVersion);
  Form.Poll;
  KeepPictureOf(Form, 'options-version-wide');
  First := Frame.RowOf(OptMajor);
  for Id in Numbers do
    AssertEquals(Id + ' stands beside the major version', First.Top,
      Frame.RowOf(Id).Top);
  Row := Frame.RowOf(OptUseVersion);
  AssertTrue(Format('a switch takes one line, not %d', [Row.Height]),
    Row.Height <= 40);
  Row := Frame.RowOf(OptCompany);
  AssertTrue(Format('so does a text, not %d', [Row.Height]),
    Row.Height <= 40);
  Frame.OpenPage(PageCode);
  Form.Poll;
  KeepPictureOf(Form, 'options-code-wide');
  Switches := 0;
  for Id in Frame.ShownIds do
    if Frame.RowOf(Id).Left > Frame.RowOf(Frame.ShownIds[0]).Left then
      Inc(Switches);
  AssertTrue('switches stand beside each other', Switches >= 3);
  Form.Width := 1100;
  Form.Poll;
  Frame.OpenPage(PageVersion);
  Form.Poll;
  AssertEquals('two and two when there is less room', First.Top,
    Frame.RowOf(Numbers[1]).Top);
  AssertTrue('the others follow below',
    Frame.RowOf(Numbers[2]).Top > First.Top);
end;

procedure TMainFormProjectOptionsTests.ANarrowPageStacksThem;
var
  Page: TTyOptionPage;
  Wide: Integer;
begin
  Form.Show;
  OpenOptions;
  for Wide in [170, 130, 90, 70] do
  begin
    Form.Width := Wide * 10;
    Form.Poll;
    for Page in Form.ProjectOptions.Pages do
    begin
      Frame.OpenPage(Page.Id);
      Form.Poll;
      AssertTidy(Frame, Format('%s at %d', [Page.Id, Form.Width]));
    end;
  end;
end;

procedure TMainFormProjectOptionsTests.ARefusedValueMakesRoomForItsReason;
var
  Row: TTyOptionRowFrame;
  Before: Integer;
begin
  Form.Show;
  Form.Width := 1100;
  OpenOptions(PageVersion);
  Form.Poll;
  Row := Frame.RowOf(OptMajor);
  Before := Row.Height;
  TypeInto(OptMajor, '70000');
  AssertTrue('the reason is there', Row.ReasonLabel.Visible);
  AssertTrue('and has room', Row.Height > Before);
  AssertTidy(Frame, 'with a reason');
  TypeInto(OptMajor, '7');
  AssertFalse('the reason goes', Row.ReasonLabel.Visible);
  AssertEquals('with its room', Before, Row.Height);
end;

procedure TMainFormProjectOptionsTests.EveryPageLooksRight;
var
  Page: TTyOptionPage;
begin
  Form.Show;
  OpenOptions;
  for Page in Form.ProjectOptions.Pages do
  begin
    Frame.OpenPage(Page.Id);
    Form.Poll;
    AssertTrue(Page.Id + ' shows something', (Length(Frame.ShownIds) > 0) or
      Frame.PageHost.Visible);
    AssertTidy(Frame, Page.Id);
    KeepPictureOf(Form, 'options-' + Page.Id);
  end;
end;

initialization
  RegisterTest(TMainFormProjectOptionsTests);

end.
