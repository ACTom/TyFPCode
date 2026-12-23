unit test_projectunits;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.project,
  tyfpcode.app.projectunits;

type
  TProjectUnitsTests = class(TTestCase)
  private
    FProject: TTyProject;
    FReason: string;
    FRoot: string;
    FUnits: TTyProjectUnits;
    procedure Load(const ALpi: string);
    procedure Put(const AName: string; const ALines: array of string);
    function Text(const AName: string): string;
    procedure PutForm(const AUnit, AName, AAncestor: string);
    procedure AssertHas(const AMessage, APart, AText: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AFormJoinsTheProjectAndItsProgram;
    procedure AFrameIsNotCreatedByTheProgram;
    procedure ADataModuleIs;
    procedure AFormThatInheritsKeepsItsKind;
    procedure AUnitInAnotherFolderIsFoundByTheCompiler;
    procedure TheFlagsOfTheProjectAreFollowed;
    procedure AUnitJoinsOnce;
    procedure OnlyAUnitIsUsedByTheProgram;
    procedure AProjectThatCannotBeReadSaysSo;
    procedure APackageIsAddedWhenItIsNeeded;
    procedure TheLclIsNotNamedNextToAnotherPackage;
    procedure RenamingAFormFollowsInTheProject;
    procedure TheFormsOfAProjectAreListed;
    procedure FreeNamesAvoidFilesAndForms;
  end;

implementation

uses
  test_support, tyfpcode.lazarus.lpiprovider;

type
  TFileTexts = class(TInterfacedObject, ITyProjectTexts)
  public
    function Read(const APath: string; out AText: string): Boolean;
    function Write(const APath, AText: string;
      out AReason: string): Boolean;
  end;

const
  EmptyProject =
    '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectOptions>'#10'    <Version Value="12"/>'#10 +
    '    <Units>'#10'      <Unit>'#10 +
    '        <Filename Value="demo.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
    '    </Units>'#10'  </ProjectOptions>'#10'  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10'  </CompilerOptions>'#10'</CONFIG>'#10;

function TFileTexts.Read(const APath: string; out AText: string): Boolean;
begin
  AText := '';
  Result := FileExists(APath);
  if Result then
    AText := ReadTestFile(APath);
end;

function TFileTexts.Write(const APath, AText: string;
  out AReason: string): Boolean;
begin
  AReason := '';
  WriteTestFile(APath, AText);
  Result := True;
end;

procedure TProjectUnitsTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory(
    'tyfpcode-projectunits-'));
  FUnits := TTyProjectUnits.Create(TFileTexts.Create);
  Put('demo.lpr', ['program demo;', 'uses', '  Interfaces, Forms;', 'begin',
    '  Application.Initialize;', '  Application.Run;', 'end.']);
  Load(EmptyProject);
end;

procedure TProjectUnitsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FreeAndNil(FProject);
  FreeAndNil(FUnits);
  Removed := RemoveTestTree(FRoot, GetTickCount64 +
    TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the test tree is removed: ' + FailedPath, Removed);
end;

procedure TProjectUnitsTests.Load(const ALpi: string);
begin
  FreeAndNil(FProject);
  WriteTestFile(FRoot + 'demo.lpi', ALpi);
  AssertTrue('the project opens', TTyLpiProvider.TryOpen(FRoot + 'demo.lpi',
    FProject, FReason));
end;

procedure TProjectUnitsTests.Put(const AName: string;
  const ALines: array of string);
var
  Line, Whole: string;
begin
  Whole := '';
  for Line in ALines do
    Whole := Whole + Line + #10;
  ForceDirectories(ExtractFilePath(FRoot + AName));
  WriteTestFile(FRoot + AName, Whole);
end;

function TProjectUnitsTests.Text(const AName: string): string;
begin
  Result := ReadTestFile(FRoot + AName);
end;

procedure TProjectUnitsTests.PutForm(const AUnit, AName, AAncestor: string);
begin
  Put(AUnit + '.pas', ['unit ' + ExtractFileName(AUnit) + ';', 'interface',
    'type', '  T' + AName + ' = class(' + AAncestor + ')', '  end;', 'var',
    '  ' + AName + ': T' + AName + ';', 'implementation', '{$R *.lfm}',
    'end.']);
  Put(AUnit + '.lfm', ['object ' + AName + ': T' + AName, 'end']);
end;

procedure TProjectUnitsTests.AssertHas(const AMessage, APart,
  AText: string);
begin
  AssertTrue(AMessage + ' in:'#10 + AText, Pos(APart, AText) > 0);
end;

procedure TProjectUnitsTests.AFormJoinsTheProjectAndItsProgram;
begin
  PutForm('unit2', 'Form2', 'TTyForm');
  AssertTrue(FReason, FUnits.AddUnit(FProject, FRoot + 'unit2.pas', 'unit2',
    FReason));
  AssertHas('the project lists it', '        <Filename Value="unit2.pas"/>' +
    #10'        <IsPartOfProject Value="True"/>'#10 +
    '        <ComponentName Value="Form2"/>'#10 +
    '        <HasResources Value="True"/>'#10 +
    '        <ResourceBaseClass Value="Form"/>'#10, Text('demo.lpi'));
  AssertHas('the program uses it', '  Interfaces, Forms, unit2;'#10,
    Text('demo.lpr'));
  AssertHas('and creates it', '  Application.Initialize;'#10 +
    '  Application.CreateForm(TForm2, Form2);'#10'  Application.Run;'#10,
    Text('demo.lpr'));
  AssertEquals('the open project knows it too', 'Form2',
    FProject.Units[FProject.IndexOfUnitPath(FRoot + 'unit2.pas')]
    .ComponentName);
  Load(Text('demo.lpi'));
  AssertTrue('and still does when it is opened again',
    FProject.IndexOfUnitPath(FRoot + 'unit2.pas') >= 0);
end;

procedure TProjectUnitsTests.AFrameIsNotCreatedByTheProgram;
begin
  PutForm('part', 'Part', 'TFrame');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'part.pas', 'part', FReason));
  AssertHas('it is listed as a frame',
    '        <ResourceBaseClass Value="Frame"/>'#10, Text('demo.lpi'));
  AssertHas('used', 'Forms, part;', Text('demo.lpr'));
  AssertEquals('not created', 0, Pos('CreateForm', Text('demo.lpr')));
end;

procedure TProjectUnitsTests.ADataModuleIs;
begin
  PutForm('data', 'Data1', 'TDataModule');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'data.pas', 'data', FReason));
  AssertHas('it is listed as a data module',
    '        <ResourceBaseClass Value="DataModule"/>'#10, Text('demo.lpi'));
  AssertHas('and created', '  Application.CreateForm(TData1, Data1);'#10,
    Text('demo.lpr'));
end;

procedure TProjectUnitsTests.AFormThatInheritsKeepsItsKind;
begin
  PutForm('data', 'Store', 'TDataModule');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'data.pas', 'data', FReason));
  PutForm('more', 'More', 'data.TStore');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'more.pas', 'more', FReason));
  AssertEquals('of its ancestor', 'DataModule',
    FProject.Units[FProject.IndexOfUnitPath(FRoot + 'more.pas')].BaseClass);
end;

procedure TProjectUnitsTests.AUnitInAnotherFolderIsFoundByTheCompiler;
begin
  PutForm('views/part', 'Part', 'TForm');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'views' + PathDelim +
    'part.pas', 'part', FReason));
  AssertHas('its folder is searched', '<OtherUnitFiles Value="views"/>',
    Text('demo.lpi'));
  AssertHas('its path is relative', '<Filename Value="views/part.pas"/>',
    Text('demo.lpi'));
end;

procedure TProjectUnitsTests.TheFlagsOfTheProjectAreFollowed;
var
  Before: string;
begin
  Load(StringReplace(EmptyProject, '    <Units>'#10,
    '    <General>'#10'      <Flags>'#10 +
    '        <MainUnitHasCreateFormStatements Value="False"/>'#10 +
    '        <MainUnitHasUsesSectionForAllUnits Value="False"/>'#10 +
    '      </Flags>'#10'    </General>'#10'    <Units>'#10, []));
  Before := Text('demo.lpr');
  PutForm('unit2', 'Form2', 'TForm');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'unit2.pas', 'unit2',
    FReason));
  AssertEquals('the program is left alone', Before, Text('demo.lpr'));
end;

procedure TProjectUnitsTests.OnlyAUnitIsUsedByTheProgram;
begin
  Put('defs.inc', ['const', '  Limit = 5;']);
  Put('other.lpr', ['program other;', 'begin', 'end.']);
  Put('plain.pas', ['{ first } unit plain;', 'interface',
    'implementation', 'end.']);
  AssertTrue(FReason, FUnits.AddUnit(FProject, FRoot + 'defs.inc', 'defs',
    FReason));
  AssertTrue(FReason, FUnits.AddUnit(FProject, FRoot + 'other.lpr', 'other',
    FReason));
  AssertHas('the file belongs to the project', 'defs.inc',
    Text('demo.lpi'));
  AssertEquals('the program does not use an include file', 0,
    Pos('defs', Text('demo.lpr')));
  AssertEquals('nor a program', 0, Pos('other', Text('demo.lpr')));
  AssertTrue(FReason, FUnits.AddUnit(FProject, FRoot + 'plain.pas', 'plain',
    FReason));
  AssertHas('a unit is used', 'plain', Text('demo.lpr'));
end;

procedure TProjectUnitsTests.AUnitJoinsOnce;
var
  Once: string;
begin
  PutForm('unit2', 'Form2', 'TForm');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'unit2.pas', 'unit2',
    FReason));
  Once := Text('demo.lpi') + Text('demo.lpr');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'unit2.pas', 'unit2',
    FReason));
  AssertEquals(Once, Text('demo.lpi') + Text('demo.lpr'));
end;

procedure TProjectUnitsTests.AProjectThatCannotBeReadSaysSo;
begin
  PutForm('unit2', 'Form2', 'TForm');
  WriteTestFile(FRoot + 'demo.lpi', '<CONFIG><ProjectOptions>');
  AssertFalse(FUnits.AddUnit(FProject, FRoot + 'unit2.pas', 'unit2',
    FReason));
  AssertHas('with the reason', 'does not close ProjectOptions', FReason);
  AssertEquals('and the program stays', 0, Pos('unit2', Text('demo.lpr')));
end;

procedure TProjectUnitsTests.APackageIsAddedWhenItIsNeeded;
var
  Once: string;
begin
  AssertTrue(FUnits.AddPackage(FProject, 'SynEdit', FReason));
  AssertHas('it is required', '<PackageName Value="SynEdit"/>',
    Text('demo.lpi'));
  Once := Text('demo.lpi');
  AssertTrue(FUnits.AddPackage(FProject, 'synedit', FReason));
  AssertEquals('once', Once, Text('demo.lpi'));
end;

procedure TProjectUnitsTests.TheLclIsNotNamedNextToAnotherPackage;
begin
  AssertTrue(FUnits.AddPackage(FProject, 'LCLBase', FReason));
  AssertHas('a project without packages requires the LCL',
    '<PackageName Value="LCL"/>', Text('demo.lpi'));
  Load(EmptyProject);
  AssertTrue(FUnits.AddPackage(FProject, 'tycontrols', FReason));
  AssertTrue(FUnits.AddPackage(FProject, 'LCL', FReason));
  AssertEquals('a package of components brings it', 0,
    Pos('"LCL"', Text('demo.lpi')));
end;

procedure TProjectUnitsTests.RenamingAFormFollowsInTheProject;
begin
  PutForm('unit2', 'Form2', 'TForm');
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'unit2.pas', 'unit2',
    FReason));
  AssertTrue(FUnits.RenameForm(FProject, FRoot + 'unit2.pas', 'Form2',
    'Options', FReason));
  AssertHas('in the project', '<ComponentName Value="Options"/>',
    Text('demo.lpi'));
  AssertHas('and the program',
    '  Application.CreateForm(TOptions, Options);'#10, Text('demo.lpr'));
  AssertEquals('and what is open', 'Options',
    FProject.Units[FProject.IndexOfUnitPath(FRoot + 'unit2.pas')]
    .ComponentName);
  AssertTrue('a unit of no project is no error',
    FUnits.RenameForm(FProject, FRoot + 'other.pas', 'A', 'B', FReason));
end;

procedure TProjectUnitsTests.TheFormsOfAProjectAreListed;
var
  Listed: TTyProjectForms;
begin
  PutForm('unit2', 'Form2', 'TForm');
  PutForm('part', 'Part', 'TTyFrame');
  Put('plain.pas', ['unit plain;', 'interface', 'implementation', 'end.']);
  Load(StringReplace(EmptyProject, '    </Units>'#10,
    '      <Unit>'#10'        <Filename Value="unit2.pas"/>'#10 +
    '        <ComponentName Value="Form2"/>'#10 +
    '        <ResourceBaseClass Value="Form"/>'#10'      </Unit>'#10 +
    '      <Unit>'#10'        <Filename Value="part.pas"/>'#10 +
    '      </Unit>'#10'      <Unit>'#10 +
    '        <Filename Value="plain.pas"/>'#10'      </Unit>'#10 +
    '    </Units>'#10, []));
  Listed := FUnits.Forms(FProject);
  AssertEquals('units without a form are not', 2, Length(Listed));
  AssertEquals('TForm2 unit2 Form', Listed[0].ClassText + ' ' +
    Listed[0].UnitText + ' ' + Listed[0].BaseClass);
  AssertEquals('what the project does not say is read from the files',
    'TPart part Frame', Listed[1].ClassText + ' ' + Listed[1].UnitText +
    ' ' + Listed[1].BaseClass);
end;

procedure TProjectUnitsTests.FreeNamesAvoidFilesAndForms;
begin
  AssertEquals('unit1', FUnits.FreeName(FProject, FRoot, 'unit'));
  PutForm('unit1', 'Form1', 'TForm');
  AssertEquals('a file is in the way', 'unit2',
    FUnits.FreeName(FProject, FRoot, 'unit'));
  AssertTrue(FUnits.AddUnit(FProject, FRoot + 'unit1.pas', 'unit1',
    FReason));
  AssertEquals('a form of the project is', 'Form2',
    FUnits.FreeName(FProject, FRoot, 'Form'));
  AssertEquals('without a project the folder counts', 'Form1',
    FUnits.FreeName(nil, FRoot, 'Form'));
end;

initialization
  RegisterTest(TProjectUnitsTests);

end.
