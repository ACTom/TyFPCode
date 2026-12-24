unit test_projectoptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.options,
  tyfpcode.core.project, tyfpcode.app.projectunits,
  tyfpcode.app.projectoptions, tyfpcode.design.formunit;

type
  TProjectOptionsTests = class(TTestCase)
  private
    FOptions: TTyProjectOptions;
    FProject: TTyProject;
    FRoot: string;
    FStore: ITyOptionStore;
    function Form(const AName: string): TTyCreatedForm;
    function Names(const AForms: TTyCreatedForms): string;
    function Text(const AName: string): string;
    procedure AssertHas(const AMessage, APart, AText: string);
    procedure Load;
    procedure Put(const AId, AValue: string);
    procedure Save;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheTitleIsWrittenInTheProgramToo;
    procedure AProjectThatSetsNoTitleKeepsItsProgram;
    procedure TheFormsAreCreatedAsListed;
    procedure FramesAreNotOffered;
    procedure TheIconIsCopied;
    procedure AUnitThatJoinsMeanwhileStays;
    procedure DiscardingForgetsEverything;
    procedure AFileThatIsGoneIsReported;
  end;

implementation

uses
  test_support, tyfpcode.lazarus.lpibook, tyfpcode.lazarus.lpiprovider;

type
  TOptionTexts = class(TInterfacedObject, ITyProjectTexts)
  public
    function Read(const APath: string; out AText: string): Boolean;
    function Write(const APath, AText: string;
      out AReason: string): Boolean;
  end;

const
  ProjectText =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10 +
    '    <Units>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="demo.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '      </Unit>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="a.pas"/>'#10 +
    '        <ComponentName Value="A"/>'#10 +
    '      </Unit>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="b.pas"/>'#10 +
    '        <ComponentName Value="B"/>'#10 +
    '      </Unit>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="f.pas"/>'#10 +
    '        <ComponentName Value="F"/>'#10 +
    '        <ResourceBaseClass Value="Frame"/>'#10 +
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
    '  Application.CreateForm(TA, A);'#10 +
    '  Application.Run;'#10 +
    'end.'#10;

function TOptionTexts.Read(const APath: string; out AText: string): Boolean;
begin
  AText := '';
  Result := FileExists(APath);
  if Result then
    AText := ReadTestFile(APath);
end;

function TOptionTexts.Write(const APath, AText: string;
  out AReason: string): Boolean;
begin
  AReason := '';
  WriteTestFile(APath, AText);
  Result := True;
end;

procedure TProjectOptionsTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-projectoptions-'));
  WriteTestFile(FRoot + 'demo.lpi', ProjectText);
  WriteTestFile(FRoot + 'demo.lpr', ProgramText);
  Load;
end;

procedure TProjectOptionsTests.TearDown;
var
  FailedPath: string;
begin
  FStore := nil;
  FreeAndNil(FProject);
  RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
    FailedPath);
  inherited TearDown;
end;

procedure TProjectOptionsTests.Load;
var
  Reason: string;
begin
  FStore := nil;
  FreeAndNil(FProject);
  AssertTrue(Reason, TTyLpiProvider.TryOpen(FRoot + 'demo.lpi', FProject,
    Reason));
  FOptions := TTyProjectOptions.Create(TOptionTexts.Create, FProject);
  FStore := FOptions;
end;

function TProjectOptionsTests.Text(const AName: string): string;
begin
  Result := ReadTestFile(FRoot + AName);
end;

procedure TProjectOptionsTests.AssertHas(const AMessage, APart,
  AText: string);
begin
  AssertTrue(AMessage + ': ' + AText, Pos(APart, AText) > 0);
end;

procedure TProjectOptionsTests.Put(const AId, AValue: string);
var
  Reason: string;
begin
  AssertTrue(AId + ': ' + Reason, FOptions.SetValue(AId, AValue, Reason));
end;

procedure TProjectOptionsTests.Save;
var
  Reason: string;
begin
  AssertTrue('it is saved: ' + Reason, FOptions.Save(Reason));
  AssertFalse('nothing is left to save', FOptions.Modified);
end;

function TProjectOptionsTests.Form(const AName: string): TTyCreatedForm;
begin
  Result.Name := AName;
  Result.ClassText := 'T' + AName;
end;

function TProjectOptionsTests.Names(const AForms: TTyCreatedForms): string;
var
  Each: TTyCreatedForm;
begin
  Result := '';
  for Each in AForms do
    Result := Result + Each.Name + ';';
end;

procedure TProjectOptionsTests.TheTitleIsWrittenInTheProgramToo;
begin
  Put(OptTitle, 'It''s');
  Put(OptScaled, OptionOn);
  AssertEquals('nothing is written before saving', ProjectText,
    Text('demo.lpi'));
  Save;
  AssertHas('the project', '      <Title Value="It&apos;s"/>'#10 +
    '      <Scaled Value="True"/>'#10, Text('demo.lpi'));
  AssertHas('the program', '  Application.Title:=''It''''s'';'#10 +
    '  Application.Scaled:=True;'#10'  Application.Initialize;'#10,
    Text('demo.lpr'));
  Put(OptTitle, '');
  Put(OptScaled, OptionOff);
  Save;
  AssertEquals('and out again', ProjectText, Text('demo.lpi'));
  AssertEquals(ProgramText, Text('demo.lpr'));
end;

procedure TProjectOptionsTests.AProjectThatSetsNoTitleKeepsItsProgram;
begin
  Put('ProjectOptions/General/Flags/MainUnitHasTitleStatement/Value',
    OptionOff);
  Put(OptTitle, 'demo');
  Save;
  AssertEquals(ProgramText, Text('demo.lpr'));
end;

procedure TProjectOptionsTests.TheFormsAreCreatedAsListed;
begin
  AssertEquals('A;', Names(FOptions.Forms));
  AssertEquals('B;', Names(FOptions.OtherForms));
  FOptions.SetForms([Form('B'), Form('A')]);
  AssertTrue(FOptions.Modified);
  AssertEquals('', Names(FOptions.OtherForms));
  Save;
  AssertHas('the main form is the first', '  Application.CreateForm(TB, ' +
    'B);'#10'  Application.CreateForm(TA, A);'#10, Text('demo.lpr'));
  AssertEquals('the project file has no say in it', ProjectText,
    Text('demo.lpi'));
end;

procedure TProjectOptionsTests.FramesAreNotOffered;
begin
  FOptions.SetForms([]);
  AssertEquals('A;B;', Names(FOptions.OtherForms));
end;

procedure TProjectOptionsTests.TheIconIsCopied;
var
  Reason: string;
begin
  WriteTestFile(FRoot + 'other.ico', 'picture');
  AssertFalse(FOptions.SetValue(OptIcon, FRoot + 'none.ico', Reason));
  AssertEquals('There is no such file.', Reason);
  Put(OptIcon, FRoot + 'other.ico');
  AssertEquals(FRoot + 'other.ico', FStore.Value(OptIcon));
  Save;
  AssertEquals('picture', Text('demo.ico'));
  AssertHas('the project', '<Icon Value="0"/>', Text('demo.lpi'));
  AssertEquals(FRoot + 'demo.ico', FStore.Value(OptIcon));
  Put(OptIcon, '');
  Save;
  AssertEquals(ProjectText, Text('demo.lpi'));
end;

procedure TProjectOptionsTests.AUnitThatJoinsMeanwhileStays;
begin
  Put(OptTitle, 'demo');
  WriteTestFile(FRoot + 'demo.lpi', StringReplace(ProjectText,
    'Value="a.pas"', 'Value="renamed.pas"', []));
  Save;
  AssertHas('what changed meanwhile', 'renamed.pas', Text('demo.lpi'));
  AssertHas('and what was changed here', '<Title Value="demo"/>',
    Text('demo.lpi'));
end;

procedure TProjectOptionsTests.DiscardingForgetsEverything;
begin
  Put(OptTitle, 'demo');
  Put(OptIcon, FRoot + 'demo.lpr');
  FOptions.SetForms([]);
  FOptions.Discard;
  AssertFalse(FOptions.Modified);
  AssertEquals('', FStore.Value(OptTitle));
  AssertEquals('', FStore.Value(OptIcon));
  AssertEquals('A;', Names(FOptions.Forms));
end;

procedure TProjectOptionsTests.AFileThatIsGoneIsReported;
var
  Reason: string;
begin
  Put(OptTitle, 'demo');
  AssertTrue(DeleteFile(FRoot + 'demo.lpi'));
  AssertFalse(FOptions.Save(Reason));
  AssertEquals('The project file ' + FRoot + 'demo.lpi could not be read.',
    Reason);
  AssertTrue('the changes are kept', FOptions.Modified);
end;

initialization
  RegisterTest(TProjectOptionsTests);

end.
