unit test_mainform_groups;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_window_support;

type
  TMainFormGroupTests = class(TTyCommandWindowTestCase)
  private
    FAnswer: TStringArray;
    FAsked: string;
    FNewFile: string;
    function BuildIsOver: Boolean;
    function GiveFiles(const ATitle, AFilter, AFolder: string;
      AMany: Boolean): TStringArray;
    function GiveNewFile(const ATitle, AFilter, ASuggested: string): string;
    function MenuTexts: string;
    function TreeTexts: string;
    procedure Choose(const APath: string);
    procedure MakeProject(const AName: string);
    procedure MakePackage;
    procedure OpenGroup;
  protected
    procedure SetUp; override;
  published
    procedure ASecondProjectAsksForAGroupFirst;
    procedure TheTreeMenuOffersWhatFits;
    procedure ProjectsMoveAndLeaveFromTheMenu;
    procedure AProjectOutsideStandsOutside;
    procedure TheGroupIsThereAfterARestart;
    procedure PackageOptionsAreChangedInTheDialog;
    procedure CancelLeavesThePackage;
    procedure FilesComeAndGoInTheTree;
    procedure AMissingProjectLeavesTheGroup;
    procedure ClosingTheGroupLeavesNoPackage;
    procedure AUnitFromAnotherFolderIsFound;
    procedure TheDialogFindsUnitsOfOtherFoldersToo;
    procedure APackageIsCompiledFromTheMenu;
    procedure ACommandWithoutAPackageSaysWhy;
  end;

implementation

uses
  FileUtil, Menus, tyControls.TreeView, tyfpcode.build.outputchannels, tyfpcode.app.controller,
  tyfpcode.lazarus.lpibook, tyfpcode.lazarus.lpkbook,
  tyfpcode.lazarus.lpioptions,
  tyfpcode.ui.projectview, tyfpcode.ui.optionrow, test_support;

procedure TMainFormGroupTests.SetUp;
begin
  inherited SetUp;
  Form.GroupDesk.OnAskFiles := @GiveFiles;
  Form.GroupDesk.OnAskNewFile := @GiveNewFile;
  FAsked := '';
  FAnswer := nil;
  FNewFile := '';
end;

function TMainFormGroupTests.GiveFiles(const ATitle, AFilter,
  AFolder: string; AMany: Boolean): TStringArray;
begin
  FAsked := FAsked + ATitle + '|';
  Result := FAnswer;
end;

function TMainFormGroupTests.GiveNewFile(const ATitle, AFilter,
  ASuggested: string): string;
begin
  FAsked := FAsked + ATitle + ' ' + ExtractFileName(ASuggested) + '|';
  Result := FNewFile;
end;

procedure TMainFormGroupTests.MakeProject(const AName: string);
begin
  ForceDirectories(Root + AName);
  CopyTestFile(LpiFixturePath('lazarus_generated.lpi'), Root + AName +
    PathDelim + AName + '.lpi');
  WriteTestFile(Root + AName + PathDelim + 'generated.lpr',
    'program generated;'#10'begin'#10'end.'#10);
end;

procedure TMainFormGroupTests.MakePackage;
begin
  ForceDirectories(Root + 'lib');
  WriteTestFile(Root + 'lib' + PathDelim + 'sample.lpk',
    '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <Package Version="5">'#10'    <Name Value="sample"/>'#10 +
    '    <Type Value="RunTime"/>'#10 +
    '    <Description Value="One.'#10#10'Two."/>'#10 +
    '    <Files>'#10'      <Item>'#10 +
    '        <Filename Value="first.pas"/>'#10 +
    '        <UnitName Value="First"/>'#10'      </Item>'#10 +
    '    </Files>'#10'  </Package>'#10'</CONFIG>'#10);
  WriteTestFile(Root + 'lib' + PathDelim + 'first.pas',
    'unit First;'#10'{$mode objfpc}'#10'interface'#10'implementation'#10 +
    'end.'#10);
  WriteTestFile(Root + 'lib' + PathDelim + 'second.pas',
    'unit Second;'#10'{$mode objfpc}'#10'interface'#10 +
    'procedure Register;'#10'implementation'#10'procedure Register;'#10 +
    'begin'#10'end;'#10'end.'#10);
end;

procedure TMainFormGroupTests.OpenGroup;
begin
  MakeProject('alpha');
  MakeProject('beta');
  MakePackage;
  WriteTestFile(Root + 'work.lpg', '<?xml version="1.0" ' +
    'encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2">'#10'    <Targets>'#10 +
    '      <Target FileName="alpha/alpha.lpi"/>'#10 +
    '      <Target FileName="beta/beta.lpi"/>'#10 +
    '      <Target FileName="lib/sample.lpk"/>'#10'    </Targets>'#10 +
    '  </ProjectGroup>'#10'</CONFIG>'#10);
  AssertTrue('the group opens', Form.OpenDocument(Root + 'work.lpg'));
  Form.Poll;
end;

function TMainFormGroupTests.TreeTexts: string;
var
  Node: PTyTreeNode;
  Path: string;
  Kind: TTyProjectNodeKind;
begin
  Result := '';
  Node := Form.ProjectsFrame.ProjectsTree.GetFirst;
  while Assigned(Node) do
  begin
    if Form.ProjectsFrame.TryNodeAt(Node, Kind, Path) and
      (Kind in [pnkGroup, pnkProject, pnkPackage]) then
      Result := Result + StringOfChar('-',
        Form.ProjectsFrame.ProjectsTree.GetNodeLevel(Node)) +
        ExtractFileName(Path) + '|';
    Node := Form.ProjectsFrame.ProjectsTree.GetNext(Node);
  end;
end;

procedure TMainFormGroupTests.Choose(const APath: string);
var
  Node: PTyTreeNode;
  Path: string;
  Kind: TTyProjectNodeKind;
begin
  Node := Form.ProjectsFrame.ProjectsTree.GetFirst;
  while Assigned(Node) do
  begin
    if Form.ProjectsFrame.TryNodeAt(Node, Kind, Path) and
      SameFileName(ExtractFileName(Path), APath) and
      (Kind in [pnkGroup, pnkProject, pnkPackage, pnkFile,
      pnkProblem]) then
    begin
      Form.ProjectsFrame.ProjectsTree.Selected := Node;
      Form.ProjectsFrame.ProjectMenu.OnPopup(
        Form.ProjectsFrame.ProjectMenu);
      Exit;
    end;
    Node := Form.ProjectsFrame.ProjectsTree.GetNext(Node);
  end;
  Fail('the tree does not show ' + APath);
end;

function TMainFormGroupTests.MenuTexts: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to Form.ProjectsFrame.ProjectMenu.Items.Count - 1 do
    if Form.ProjectsFrame.ProjectMenu.Items[Index].Visible then
      Result := Result + Form.ProjectsFrame.ProjectMenu.Items[Index].
        Caption + '|';
end;

procedure TMainFormGroupTests.ASecondProjectAsksForAGroupFirst;
begin
  MakeProject('alpha');
  MakeProject('beta');
  AssertTrue(Form.OpenDocument(Root + 'alpha' + PathDelim + 'alpha.lpi'));
  Run('workbench.group.add');
  AssertEquals('it asks for the group alone',
    'New Project Group alpha.lpg|', FAsked);
  AssertEquals('and stays without one', '', Form.Controller.GroupPath);
  FAsked := '';
  FNewFile := Root + 'fresh.lpg';
  FAnswer := [Root + 'beta' + PathDelim + 'beta.lpi'];
  Run('workbench.group.add');
  AssertEquals('then for the projects',
    'New Project Group alpha.lpg|Add to the Project Group|', FAsked);
  AssertEquals('both are in it', 'fresh.lpg|-alpha.lpi|-beta.lpi|',
    TreeTexts);
end;

procedure TMainFormGroupTests.TheTreeMenuOffersWhatFits;
begin
  OpenGroup;
  AssertEquals('work.lpg|-alpha.lpi|-beta.lpi|-sample.lpk|', TreeTexts);
  Choose('beta.lpi');
  AssertEquals('a project', 'Activate|Set as Startup|Compile|Build|Open|-|' +
    'Options...|-|Add Project to Group...|Remove from Group|Move Up|' +
    'Move Down|', MenuTexts);
  Choose('sample.lpk');
  AssertEquals('a package', 'Compile|Build|Open|-|Options...|' +
    'Add File...|-|Remove from Group|Move Up|Move Down|', MenuTexts);
  AssertFalse('it is the last', Form.ProjectsFrame.MoveDownItem.Enabled);
  AssertTrue(Form.ProjectsFrame.MoveUpItem.Enabled);
  Choose('first.pas');
  AssertEquals('a file', 'Open|-|Remove File|', MenuTexts);
  Choose('work.lpg');
  AssertEquals('the group', 'Add Project to Group...|', MenuTexts);
end;

procedure TMainFormGroupTests.ProjectsMoveAndLeaveFromTheMenu;
begin
  OpenGroup;
  Choose('beta.lpi');
  Form.ProjectsFrame.MoveUpItem.OnClick(Form.ProjectsFrame.MoveUpItem);
  AssertEquals('it is first', 'work.lpg|-beta.lpi|-alpha.lpi|-sample.lpk|',
    TreeTexts);
  Choose('beta.lpi');
  Form.ProjectsFrame.RemoveFromGroupItem.OnClick(nil);
  AssertEquals('it is gone', 'work.lpg|-alpha.lpi|-sample.lpk|', TreeTexts);
  AssertTrue('from the file', Pos('beta', ReadTestFile(Root +
    'work.lpg')) = 0);
  AssertTrue('its own files stay', FileExists(Root + 'beta' + PathDelim +
    'beta.lpi'));
end;

procedure TMainFormGroupTests.AProjectOutsideStandsOutside;
begin
  OpenGroup;
  MakeProject('gamma');
  AssertTrue(Form.OpenDocument(Root + 'gamma' + PathDelim + 'gamma.lpi'));
  AssertEquals('beside the group',
    'work.lpg|-alpha.lpi|-beta.lpi|-sample.lpk|gamma.lpi|', TreeTexts);
  Choose('gamma.lpi');
  AssertTrue('the menu offers to take it in',
    Form.ProjectsFrame.JoinGroupItem.Visible);
  Form.ProjectsFrame.JoinGroupItem.OnClick(nil);
  AssertEquals('work.lpg|-alpha.lpi|-beta.lpi|-sample.lpk|-gamma.lpi|',
    TreeTexts);
  Run('workbench.group.close');
  AssertEquals('the open project stays', 'gamma.lpi|', Copy(TreeTexts, 3,
    MaxInt));
end;

procedure TMainFormGroupTests.TheGroupIsThereAfterARestart;
begin
  MakeProject('alpha');
  AssertTrue(Form.OpenDocument(Root + 'alpha' + PathDelim + 'alpha.lpi'));
  FNewFile := Root + 'alpha' + PathDelim + 'fresh.lpg';
  Run('workbench.group.new');
  AssertEquals('fresh.lpg|-alpha.lpi|', TreeTexts);
  Restart;
  AssertTrue(Form.OpenDocument(Root + 'alpha' + PathDelim +
    'generated.lpr'));
  AssertEquals('fresh.lpg|-alpha.lpi|', TreeTexts);
end;

procedure TMainFormGroupTests.PackageOptionsAreChangedInTheDialog;
var
  Text: string;
begin
  OpenGroup;
  ShowWindow(1200, 900);
  Choose('sample.lpk');
  Form.ProjectsFrame.OptionsItem.OnClick(nil);
  AssertTrue('the dialog opens', Form.GroupDesk.Dialog.Visible);
  AssertEquals('Package Options: sample', Form.GroupDesk.Dialog.Caption);
  Form.GroupDesk.OptionsFrame.OpenPage(PagePackage);
  KeepPictureOf(Form.GroupDesk.Dialog, 'package-options');
  Form.GroupDesk.Options.Put(PkgMajor, '3');
  Form.GroupDesk.OptionsFrame.OpenPage(PageAbout);
  AssertEquals('One.'#10#10'Two.', AdjustLineBreaks(
    Form.GroupDesk.AboutFrame.AboutEdit.Text, tlbsLF));
  Form.GroupDesk.AboutFrame.LicenseEdit.Text := 'MIT'#13#10'& more';
  Form.GroupDesk.AboutFrame.LicenseEdit.Modified := True;
  KeepPictureOf(Form.GroupDesk.Dialog, 'package-about');
  Form.GroupDesk.OptionsFrame.OpenPage(PageFiles);
  FAnswer := [Root + 'lib' + PathDelim + 'second.pas'];
  Form.GroupDesk.FilesFrame.AddButton.Click;
  AssertEquals('a second file is listed', 2,
    Form.GroupDesk.FilesFrame.FilesList.Items.Count);
  Form.GroupDesk.FilesFrame.Choose('second.pas');
  AssertTrue('it registers', Form.GroupDesk.FilesFrame.RegistersCheck.
    Checked);
  KeepPictureOf(Form.GroupDesk.Dialog, 'package-files');
  Form.GroupDesk.FilesFrame.UsedCheck.Checked := False;
  Form.GroupDesk.OptionsFrame.OpenPage(PagePackages);
  Form.GroupDesk.Options.AddPackage('LCL');
  Form.Poll;
  Form.GroupDesk.OptionsFrame.OkButton.Click;
  AssertFalse('OK closes it', Form.GroupDesk.Dialog.Visible);
  Text := ReadTestFile(Root + 'lib' + PathDelim + 'sample.lpk');
  AssertTrue('version', Pos('<Version Major="3"/>', Text) > 0);
  AssertTrue('licence: ' + Text, Pos('<License Value="MIT'#10 +
    '&amp; more"/>', Text) > 0);
  AssertTrue('the description is as it was', Pos('<Description ' +
    'Value="One.'#10#10'Two."/>', Text) > 0);
  AssertTrue('the file', Pos('<HasRegisterProc Value="True"/>'#10 +
    '        <AddToUsesPkgSection Value="False"/>', Text) > 0);
  AssertTrue('the requirement', Pos('<PackageName Value="LCL"/>',
    Text) > 0);
  Choose('second.pas');
end;

procedure TMainFormGroupTests.CancelLeavesThePackage;
var
  Before: string;
begin
  OpenGroup;
  Before := ReadTestFile(Root + 'lib' + PathDelim + 'sample.lpk');
  Choose('sample.lpk');
  Run('workbench.package.options');
  Form.GroupDesk.Options.Put(PkgMajor, '3');
  Form.GroupDesk.OptionsFrame.CancelButton.Click;
  AssertFalse(Form.GroupDesk.Dialog.Visible);
  AssertEquals(Before, ReadTestFile(Root + 'lib' + PathDelim +
    'sample.lpk'));
  Run('workbench.package.options');
  AssertEquals('nothing is left of it', '0',
    Form.GroupDesk.Options.Value(PkgMajor));
end;

procedure TMainFormGroupTests.FilesComeAndGoInTheTree;
begin
  OpenGroup;
  Choose('sample.lpk');
  FAnswer := [Root + 'lib' + PathDelim + 'second.pas'];
  Form.ProjectsFrame.AddFileItem.OnClick(nil);
  Choose('second.pas');
  Form.ProjectsFrame.RemoveFileItem.OnClick(nil);
  AssertEquals('it is out', 1, Form.Controller.Graph.Packages[0].FileCount);
  AssertTrue('but not deleted', FileExists(Root + 'lib' + PathDelim +
    'second.pas'));
end;

function TMainFormGroupTests.BuildIsOver: Boolean;
begin
  Result := Form.Controller.OperationState = aosIdle;
end;

procedure TMainFormGroupTests.AMissingProjectLeavesTheGroup;
begin
  MakeProject('alpha');
  WriteTestFile(Root + 'work.lpg', '<?xml version="1.0" ' +
    'encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2">'#10'    <Targets>'#10 +
    '      <Target FileName="alpha/alpha.lpi"/>'#10 +
    '      <Target FileName="gone/gone.lpi"/>'#10'    </Targets>'#10 +
    '  </ProjectGroup>'#10'</CONFIG>'#10);
  AssertTrue('the group opens', Form.OpenDocument(Root + 'work.lpg'));
  Form.Poll;
  Choose('gone.lpi');
  AssertTrue('it can be moved', Form.ProjectsFrame.MoveUpItem.Enabled);
  AssertTrue('and taken out',
    Form.ProjectsFrame.RemoveFromGroupItem.Visible);
  Form.ProjectsFrame.RemoveFromGroupItem.OnClick(nil);
  AssertTrue('the file no longer names it', Pos('gone',
    ReadTestFile(Root + 'work.lpg')) = 0);
end;

procedure TMainFormGroupTests.ClosingTheGroupLeavesNoPackage;
begin
  MakeProject('alpha');
  MakeProject('beta');
  MakePackage;
  WriteTestFile(Root + 'beta' + PathDelim + 'beta.lpi', StringReplace(
    ReadTestFile(Root + 'beta' + PathDelim + 'beta.lpi'),
    '<Units Count="1">', '<RequiredPackages Count="1"><Item1>' +
    '<PackageName Value="sample"/></Item1></RequiredPackages>' +
    '<Units Count="1">', []));
  WriteTestFile(Root + 'work.lpg', '<?xml version="1.0" ' +
    'encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2">'#10'    <Targets>'#10 +
    '      <Target FileName="lib/sample.lpk"/>'#10 +
    '      <Target FileName="alpha/alpha.lpi"/>'#10 +
    '      <Target FileName="beta/beta.lpi"/>'#10'    </Targets>'#10 +
    '  </ProjectGroup>'#10'</CONFIG>'#10);
  AssertTrue('the group opens', Form.OpenDocument(Root + 'work.lpg'));
  Form.Poll;
  AssertEquals('the package is there', 1,
    Form.Controller.Graph.PackageCount);
  Form.Controller.CloseGroup;
  AssertEquals('and goes with its group', 0,
    Form.Controller.Graph.PackageCount);
end;

procedure TMainFormGroupTests.TheDialogFindsUnitsOfOtherFoldersToo;
var
  Other: string;
begin
  OpenGroup;
  Other := Root + 'lib' + PathDelim + 'more' + PathDelim;
  ForceDirectories(Other);
  WriteTestFile(Other + 'third.pas', 'unit Third;'#10'interface'#10 +
    'implementation'#10'end.'#10);
  Choose('sample.lpk');
  Form.ProjectsFrame.OptionsItem.OnClick(nil);
  Form.GroupDesk.OptionsFrame.OpenPage(PageFiles);
  FAnswer := [Other + 'third.pas'];
  Form.GroupDesk.FilesFrame.AddButton.Click;
  AssertEquals('more', Form.GroupDesk.Options.Value(OptUnitFolders));
  Form.GroupDesk.OptionsFrame.CancelButton.Click;
end;

procedure TMainFormGroupTests.AUnitFromAnotherFolderIsFound;
var
  Other: string;
begin
  OpenGroup;
  Other := Root + 'lib' + PathDelim + 'more' + PathDelim;
  ForceDirectories(Other);
  WriteTestFile(Other + 'third.pas', 'unit Third;'#10'interface'#10 +
    'implementation'#10'end.'#10);
  WriteTestFile(Other + 'fourth.pas', 'unit Fourth;'#10'interface'#10 +
    'implementation'#10'end.'#10);
  WriteTestFile(Other + 'part.inc', 'const Part = 1;'#10);
  Choose('sample.lpk');
  FAnswer := [Other + 'third.pas', Other + 'fourth.pas',
    Other + 'part.inc', Root + 'lib' + PathDelim + 'second.pas'];
  Form.ProjectsFrame.AddFileItem.OnClick(nil);
  AssertTrue('the folder of the units, once', Pos(
    '<OtherUnitFiles Value="more"/>', ReadTestFile(Root + 'lib' +
    PathDelim + 'sample.lpk')) > 0);
  AssertTrue('the folder of the include file', Pos(
    '<IncludeFiles Value="more"/>', ReadTestFile(Root + 'lib' +
    PathDelim + 'sample.lpk')) > 0);
end;

procedure TMainFormGroupTests.APackageIsCompiledFromTheMenu;
var
  Options: TTyLpiOptions;
  Package, Reason: string;
  Units: TStringList;
begin
  OpenGroup;
  Package := Root + 'lib' + PathDelim + 'sample.lpk';
  WriteTestFile(Root + 'lib' + PathDelim + 'first.pas',
    'unit First;'#10'{$mode objfpc}'#10'{$ifndef FROMOPTIONS}'#10 +
    '{$error the options did not reach the compiler}'#10'{$endif}'#10 +
    'interface'#10'implementation'#10'end.'#10);
  Options := Form.Controller.NewPackageOptions(Package);
  try
    Options.Put(OptCustom, '-dFROMOPTIONS');
    AssertTrue(Form.Controller.SavePackageOptions(Package, Options,
      Reason));
  finally
    Options.Free;
  end;
  Choose('sample.lpk');
  Form.ProjectsFrame.BuildItem.OnClick(nil);
  AssertFalse('it is compiled: ' + Dialogs.Messages.Text, BuildIsOver);
  PollFor('compiling the package', @BuildIsOver);
  AssertTrue('it compiles',
    Form.Controller.LastBuildSucceeded);
  Units := FindAllFiles(Root + 'lib', 'first.ppu', True);
  try
    AssertEquals('the unit is there', 1, Units.Count);
  finally
    Units.Free;
  end;
end;

procedure TMainFormGroupTests.ACommandWithoutAPackageSaysWhy;
begin
  MakeProject('alpha');
  AssertTrue(Form.OpenDocument(Root + 'alpha' + PathDelim + 'alpha.lpi'));
  AssertEquals('Select a package in Projects first.',
    Command('workbench.package.options').Reason);
  AssertEquals('No project group is open.',
    Command('workbench.group.remove').Reason);
end;

initialization
  RegisterTest(TMainFormGroupTests);
end.
