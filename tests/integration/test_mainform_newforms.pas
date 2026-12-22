unit test_mainform_newforms;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Menus, fpcunit, testregistry, test_design_support,
  tyControls.Button, tyfpcode.ui.newitemflow;

type
  TMainFormNewFormsTests = class(TTyDesignWindowTestCase)
  private
    procedure AssertHas(const AMessage, APart, AText: string);
    procedure ChooseFromFileMenu(const ACaption: string);
    procedure OpenDemo;
    procedure ShowDesignOf(const AName: string);
    procedure StartItem(const ATemplate: string);
    procedure BuildIt;
    procedure StartApplication(const AName: string);
    procedure PlaceComponent(const AClass: string; ALeft, ATop: Integer);
    procedure Press(AButton: TTyButton);
    function Flow: TTyNewItemFlowFrame;
    function OnDisk(const AName: string): string;
  published
    procedure ANewFormJoinsTheProjectAndOpensInTheDesigner;
    procedure ANewFrameIsPlacedFromThePalette;
    procedure ANewDataModuleTakesComponentsThatAreNotSeen;
    procedure AFormInheritsFromOneOfTheProject;
    procedure ARenamedFormIsFollowedWhenItIsSaved;
    procedure ThePackageOfAComponentJoinsTheProject;
    procedure WithoutAProjectTheFlowAsksForTheFolder;
    procedure ANewApplicationIsDesignedAndBuilt;
    procedure ManyComponentsWithEveryKindOfEventCompile;
  end;

implementation

uses
  Forms, Controls, test_support, tyControls.ListGroupPanel,
  tyControls.Memo, tyfpcode.design.details,
  tyfpcode.app.controller, tyfpcode.app.designer, tyfpcode.app.editortabs,
  tyfpcode.design.scene;

type
  TTyControlAccess = class(TControl);

const
  DemoLpi =
    '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectOptions>'#10'    <Version Value="12"/>'#10 +
    '    <RequiredPackages>'#10'      <Item>'#10 +
    '        <PackageName Value="LCL"/>'#10'      </Item>'#10 +
    '    </RequiredPackages>'#10'    <Units>'#10'      <Unit>'#10 +
    '        <Filename Value="demo.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
    '      <Unit>'#10'        <Filename Value="unit1.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '        <ComponentName Value="Form1"/>'#10 +
    '        <HasResources Value="True"/>'#10 +
    '        <ResourceBaseClass Value="Form"/>'#10'      </Unit>'#10 +
    '    </Units>'#10'  </ProjectOptions>'#10'  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10'  </CompilerOptions>'#10'</CONFIG>'#10;
  DemoLpr =
    'program demo;'#10#10'{$mode objfpc}{$H+}'#10#10'uses'#10 +
    '  Interfaces, Forms, unit1;'#10#10'begin'#10 +
    '  Application.Initialize;'#10 +
    '  Application.CreateForm(TForm1, Form1);'#10 +
    '  Application.Run;'#10'end.'#10;

procedure TMainFormNewFormsTests.AssertHas(const AMessage, APart,
  AText: string);
begin
  AssertTrue(AMessage + ' in:'#10 + AText, Pos(APart, AText) > 0);
end;

function TMainFormNewFormsTests.OnDisk(const AName: string): string;
begin
  Result := StringReplace(ReadTestFile(Root + AName), #13, '',
    [rfReplaceAll]);
end;

function TMainFormNewFormsTests.Flow: TTyNewItemFlowFrame;
begin
  Result := Form.FindComponent('NewItemFlowFrame') as TTyNewItemFlowFrame;
end;

procedure TMainFormNewFormsTests.ChooseFromFileMenu(const ACaption: string);
var
  Index: Integer;
  Top: TMenuItem;
begin
  Top := (Form.FindComponent('MainMenu') as TMainMenu).Items[0];
  for Index := 0 to Top.Count - 1 do
    if Top[Index].Caption = ACaption then
    begin
      Top[Index].Click;
      Form.Poll;
      Application.ProcessMessages;
      Form.Poll;
      Exit;
    end;
  Fail('the File menu has no ' + ACaption);
end;

procedure TMainFormNewFormsTests.Press(AButton: TTyButton);
begin
  TTyControlAccess(AButton).Click;
end;

procedure TMainFormNewFormsTests.OpenDemo;
begin
  WriteTestFile(Root + 'demo.lpi', DemoLpi);
  WriteTestFile(Root + 'demo.lpr', DemoLpr);
  WriteTestFile(Root + 'unit1.pas', SampleUnit);
  WriteTestFile(Root + 'unit1.lfm', SampleLfm);
  Form.Show;
  AssertTrue('the project opens', Form.OpenDocument(Root + 'demo.lpi'));
  Form.Poll;
end;

procedure TMainFormNewFormsTests.ShowDesignOf(const AName: string);
begin
  WaitForDesign;
  AssertEquals('the designer shows ' + AName + ' ' + Designer.Reason,
    AName, Designer.Scene.RootName);
end;

procedure TMainFormNewFormsTests.StartItem(const ATemplate: string);
var
  Group, Item: Integer;
begin
  ChooseFromFileMenu('New Item...');
  for Group := 0 to Flow.TemplateGroups.GroupCount - 1 do
    for Item := 0 to Flow.TemplateGroups.ItemCount(Group) - 1 do
      if Flow.TemplateGroups.ItemCaption(Group, Item) = ATemplate then
      begin
        Flow.TemplateGroups.SelectItem(Group, Item);
        AssertTrue(ATemplate + ' can be chosen', Flow.NextButton.Enabled);
        Press(Flow.NextButton);
        Exit;
      end;
  Fail('the flow does not offer ' + ATemplate);
end;

procedure TMainFormNewFormsTests.PlaceComponent(const AClass: string; ALeft,
  ATop: Integer);
var
  Group, Item: Integer;
begin
  AssertTrue('the palette offers ' + AClass, Palette.PlaceOf(AClass, Group,
    Item));
  Palette.Palette.Expanded[Group] := True;
  Palette.Palette.SelectItem(Group, Item);
  AssertEquals(AClass + ' is on the pointer', AClass, Canvas.ArmedClass);
  MouseDown(ALeft, ATop);
  MouseUp(ALeft, ATop);
  Settle;
end;

procedure TMainFormNewFormsTests.ANewFormJoinsTheProjectAndOpensInTheDesigner;
begin
  OpenDemo;
  ChooseFromFileMenu('New Form');
  AssertTrue('the unit is there', FileExists(Root + 'unit2.pas'));
  AssertHas('the project lists it', '        <Filename Value="unit2.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '        <ComponentName Value="Form2"/>'#10, OnDisk('demo.lpi'));
  AssertHas('and its package', '<PackageName Value="tycontrols"/>',
    OnDisk('demo.lpi'));
  AssertHas('the program uses it', 'Interfaces, Forms, unit1, unit2;',
    OnDisk('demo.lpr'));
  AssertHas('and creates it', '  Application.CreateForm(TForm2, Form2);'#10,
    OnDisk('demo.lpr'));
  AssertTrue('its tab shows the design',
    Form.EditorTabs[Form.EditorTabs.Active].View = mvDesign);
  ShowDesignOf('Form2');
  AssertEquals('of its own class', 'TForm2', Designer.Scene.RootClass);
  PlaceComponent('TTyButton', 40, 40);
  AssertHas('and takes a component', 'object TyButton1: TTyButton', LfmText);
  AssertTrue('the project knows the unit',
    Form.Controller.Project.IndexOfUnitPath(Root + 'unit2.pas') >= 0);
  ChooseFromFileMenu('New Form');
  AssertTrue('the next one has the next name',
    FileExists(Root + 'unit3.pas'));
  ShowDesignOf('Form3');
end;

procedure TMainFormNewFormsTests.ANewFrameIsPlacedFromThePalette;
begin
  OpenDemo;
  ChooseFromFileMenu('New Frame');
  ShowDesignOf('Frame1');
  AssertEquals('a frame is not created by the program', 0,
    Pos('TFrame1', OnDisk('demo.lpr')));
  PlaceComponent('TButton', 24, 24);
  AssertHas('the frame has a button', 'object Button1: TButton', LfmText);
  Form.Controller.SaveModule;
  AssertTrue('the other form opens', Form.OpenDocument(Root + 'unit1.pas'));
  ModuleSwitch.ItemIndex := 1;
  Form.Poll;
  ShowDesignOf('Form1');
  PlaceComponent('TFrame1', 40, 160);
  AssertHas('the frame stands on the form', '  inline Frame1_1: TFrame1',
    StringReplace(LfmText, 'inline Frame1:', 'inline Frame1_1:', []));
  AssertHas('its unit is used', 'unit2', Copy(UnitText, 1,
    Pos('type', UnitText)));
  AssertEquals('and what is in it is drawn', 'TButton', Designer.Scene.Items[
    DesignSceneIndexOf(Designer.Scene, Designer.Primary + '.Button1')]
    .ClassName);
end;

procedure TMainFormNewFormsTests.ANewDataModuleTakesComponentsThatAreNotSeen;
begin
  OpenDemo;
  ChooseFromFileMenu('New Data Module');
  ShowDesignOf('DataModule1');
  AssertHas('the program creates it',
    '  Application.CreateForm(TDataModule1, DataModule1);'#10,
    OnDisk('demo.lpr'));
  AssertHas('the project calls it a data module',
    '<ResourceBaseClass Value="DataModule"/>', OnDisk('demo.lpi'));
  PlaceComponent('TTimer', 40, 40);
  AssertHas('it takes a timer', 'object Timer1: TTimer', LfmText);
end;

procedure TMainFormNewFormsTests.AFormInheritsFromOneOfTheProject;
begin
  OpenDemo;
  StartItem('Inherited Form');
  AssertNotNull('its ancestor is a choice', Flow.InputChoice('Ancestor'));
  AssertEquals('among the forms of the project', 'TForm1',
    Flow.InputChoice('Ancestor').TitleOf(0));
  AssertEquals('said with their unit', 'unit1',
    Flow.InputChoice('Ancestor').SubtitleOf(0));
  Press(Flow.NextButton);
  Press(Flow.NextButton);
  Form.Poll;
  Application.ProcessMessages;
  Form.Poll;
  ShowDesignOf('Form2');
  AssertHas('the unit declares the ancestor', 'TForm2 = class(TForm1)',
    UnitText);
  AssertTrue('what it inherits is shown',
    DesignSceneIndexOf(Designer.Scene, 'Button1') >= 0);
  Click('Button1');
  TypeValue('Caption', 'Other');
  AssertHas('and changed here', '  inherited Button1: TButton'#10 +
    '    Caption = ''Other'''#10, LfmText);
end;

procedure TMainFormNewFormsTests.ARenamedFormIsFollowedWhenItIsSaved;
begin
  OpenDemo;
  AssertTrue(Form.OpenDocument(Root + 'unit1.pas'));
  ModuleSwitch.ItemIndex := 1;
  Form.Poll;
  ShowDesignOf('Form1');
  TypeValue('Name', 'Options');
  AssertHas('nothing is written before', 'CreateForm(TForm1, Form1)',
    OnDisk('demo.lpr'));
  AssertTrue('the form is saved', Form.Controller.SaveModule);
  AssertHas('the program creates it under its new name',
    '  Application.CreateForm(TOptions, Options);'#10, OnDisk('demo.lpr'));
  AssertHas('the project knows it', '<ComponentName Value="Options"/>',
    OnDisk('demo.lpi'));
end;

procedure TMainFormNewFormsTests.ThePackageOfAComponentJoinsTheProject;
begin
  OpenDemo;
  AssertTrue(Form.OpenDocument(Root + 'unit1.pas'));
  ModuleSwitch.ItemIndex := 1;
  Form.Poll;
  ShowDesignOf('Form1');
  PlaceComponent('TCheckBox', 240, 120);
  AssertEquals('a component of the LCL needs nothing new', DemoLpi,
    OnDisk('demo.lpi'));
  PlaceComponent('TSynEdit', 240, 160);
  AssertHas('another one brings its package',
    '<PackageName Value="SynEdit"/>', OnDisk('demo.lpi'));
  AssertEquals('the one that owns its unit, not the one for the IDE', 0,
    Pos('SynEditDsgn', OnDisk('demo.lpi')));
  PlaceComponent('TTyButton', 300, 160);
  AssertHas('TyControls as well', '<PackageName Value="tycontrols"/>',
    OnDisk('demo.lpi'));
end;

procedure TMainFormNewFormsTests.WithoutAProjectTheFlowAsksForTheFolder;
begin
  Form.Show;
  Form.Poll;
  ChooseFromFileMenu('New Form');
  AssertTrue('the flow is shown', Form.EditorTabs.IndexOfFlow(
    NewItemTabId) >= 0);
  AssertEquals('with the form chosen', 'builtin.form', Flow.ChosenId);
end;

procedure TMainFormNewFormsTests.StartApplication(const AName: string);
begin
  Form.Show;
  StartItem('LCL Application');
  Flow.InputEdit('ProjectName').Text := AName;
  Flow.TargetFolderEdit.Text := ExcludeTrailingPathDelimiter(Root);
  Press(Flow.NextButton);
  Press(Flow.NextButton);
  Form.Poll;
  Application.ProcessMessages;
  Form.Poll;
  AssertNotNull('the project is open', Form.Controller.Project);
  AssertEquals(AName + '.lpi', ExtractFileName(
    Form.Controller.Project.Path));
  ShowDesignOf('Form1');
end;

procedure TMainFormNewFormsTests.
  ManyComponentsWithEveryKindOfEventCompile;
const
  Classes_: array[0..39] of string = ('TButton', 'TLabel', 'TEdit', 'TMemo',
    'TCheckBox', 'TRadioButton', 'TListBox', 'TComboBox', 'TScrollBar',
    'TGroupBox', 'TRadioGroup', 'TPanel', 'TActionList', 'TMainMenu',
    'TPopupMenu', 'TBitBtn', 'TSpeedButton', 'TImage', 'TStringGrid',
    'TSplitter', 'TTrackBar', 'TProgressBar', 'TTreeView', 'TListView',
    'TStatusBar', 'TPageControl', 'TImageList', 'TUpDown', 'TOpenDialog',
    'TFindDialog', 'TTimer', 'TTrayIcon', 'TDBGrid', 'TDataSource',
    'TBufDataset', 'TSQLQuery', 'TSynEdit', 'TChart', 'TDateTimePicker',
    'TProcess');
var
  Events, Index, Row: Integer;
  Names, Seen: TStringList;
begin
  StartApplication('Many');
  Events := 0;
  Names := TStringList.Create;
  Seen := TStringList.Create;
  try
    for Index := 0 to High(Classes_) do
    begin
      Designer.CreateComponent(Classes_[Index], 'Form1',
        8 + (Index mod 8) * 56, 8 + (Index div 8) * 56, 0, 0);
      Settle;
      AssertEquals(Classes_[Index] + ' is placed: ' + Designer.Message, '',
        Designer.Message);
      Names.Clear;
      for Row := 0 to High(Designer.Rows.Rows) do
        if (Designer.Rows.Rows[Row].Kind = drkEvent) and
          (Designer.Rows.Rows[Row].Depth = 0) and
          (Seen.IndexOf(Designer.Rows.Rows[Row].Signature) < 0) then
        begin
          Seen.Add(Designer.Rows.Rows[Row].Signature);
          Names.Add(Designer.Rows.Rows[Row].Name);
        end;
      for Row := 0 to Names.Count - 1 do
        Designer.SetEvent(Names[Row], Designer.NewHandlerName(Names[Row]));
      Settle;
      AssertEquals(Classes_[Index] + ' takes its handlers: ' +
        Designer.Message, '', Designer.Message);
      Inc(Events, Names.Count);
    end;
  finally
    Seen.Free;
    Names.Free;
  end;
  AssertTrue('every kind of event: ' + IntToStr(Events), Events > 90);
  AssertHas('the packages came along', '<PackageName Value="SynEdit"/>',
    OnDisk('Many.lpi'));
  BuildIt;
  AssertTrue('into a program', FileExists(Root + 'Many.exe'));
end;

procedure TMainFormNewFormsTests.BuildIt;
var
  Deadline: QWord;
begin
  AssertTrue('the build starts', Form.Controller.Build);
  Deadline := GetTickCount64 + 180000;
  while (Form.Controller.OperationState <> aosIdle) and
    (GetTickCount64 < Deadline) do
  begin
    Form.Poll;
    Application.ProcessMessages;
    Sleep(10);
  end;
  if Form.Controller.LastExitCode <> 0 then
  begin
    WriteLn((Form.FindComponent('OutputMemo') as TTyMemo).Text);
    KeepPicture(TestName + '-output');
  end;
  AssertEquals('what was designed compiles', 0,
    Form.Controller.LastExitCode);
end;

procedure TMainFormNewFormsTests.ANewApplicationIsDesignedAndBuilt;
begin
  StartApplication('Hello');
  PlaceComponent('TButton', 40, 40);
  DoubleClick('Button1');
  AssertHas('its handler is made',
    'procedure TForm1.Button1Click(Sender: TObject);', UnitText);
  BuildIt;
  AssertTrue('into a program', FileExists(Root + 'Hello.exe'));
end;

initialization
  RegisterTest(TMainFormNewFormsTests);

end.
