unit test_lpitext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lazarus.lpitext;

type
  TLpiTextTests = class(TTestCase)
  private
    FLpi: TTyLpiText;
    procedure Load(const AText: string);
  protected
    procedure TearDown; override;
  published
    procedure AFormJoinsAProjectThatListsWithoutNumbers;
    procedure AFormJoinsAProjectThatCountsItsUnits;
    procedure AUnitWithoutAFormHasNoComponent;
    procedure AUnitNameIsKeptWhenItDiffersFromTheFile;
    procedure AUnitIsAddedOnce;
    procedure AProjectWithoutUnitsGetsTheList;
    procedure AnEmptyListIsOpened;
    procedure ThePathDelimiterOfTheProjectIsUsed;
    procedure APackageJoinsTheListOnce;
    procedure TheFirstPackageStandsBeforeTheUnits;
    procedure AFolderJoinsTheSearchPathOfEveryMode;
    procedure AFolderIsAddedOnce;
    procedure AProjectWithoutSearchPathsGetsThem;
    procedure TheComponentOfAUnitIsRenamed;
    procedure FlagsAreReadWithTheirDefaults;
    procedure CommentsAreNoElements;
    procedure NamesAreEscaped;
    procedure WindowsLineEndsStay;
    procedure TextThatIsNoProjectIsRefused;
  end;

implementation

const
  Plain =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10 +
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
    '    </Units>'#10 +
    '  </ProjectOptions>'#10 +
    '  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10 +
    '    <SearchPaths>'#10 +
    '      <IncludeFiles Value="$(ProjOutDir)"/>'#10 +
    '      <UnitOutputDirectory Value="lib"/>'#10 +
    '    </SearchPaths>'#10 +
    '  </CompilerOptions>'#10 +
    '</CONFIG>'#10;
  Counted =
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="9"/>'#10 +
    '    <PathDelim Value="\"/>'#10 +
    '    <BuildModes Count="2">'#10 +
    '      <Item1 Name="Default" Default="True"/>'#10 +
    '      <Item2 Name="Release">'#10 +
    '        <CompilerOptions>'#10 +
    '          <Version Value="11"/>'#10 +
    '          <PathDelim Value="\"/>'#10 +
    '          <SearchPaths>'#10 +
    '            <OtherUnitFiles Value="shared"/>'#10 +
    '          </SearchPaths>'#10 +
    '        </CompilerOptions>'#10 +
    '      </Item2>'#10 +
    '    </BuildModes>'#10 +
    '    <RequiredPackages Count="1">'#10 +
    '      <Item1><PackageName Value="LCL"/></Item1>'#10 +
    '    </RequiredPackages>'#10 +
    '    <Units Count="2">'#10 +
    '      <Unit0>'#10 +
    '        <Filename Value="demo.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '      </Unit0>'#10 +
    '      <Unit1>'#10 +
    '        <Filename Value="views\main.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '        <ComponentName Value="Form1"/>'#10 +
    '      </Unit1>'#10 +
    '    </Units>'#10 +
    '  </ProjectOptions>'#10 +
    '  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10 +
    '    <PathDelim Value="\"/>'#10 +
    '  </CompilerOptions>'#10 +
    '</CONFIG>'#10;

procedure TLpiTextTests.Load(const AText: string);
begin
  FreeAndNil(FLpi);
  FLpi := TTyLpiText.Create(AText);
end;

procedure TLpiTextTests.TearDown;
begin
  FreeAndNil(FLpi);
  inherited TearDown;
end;

procedure TLpiTextTests.AFormJoinsAProjectThatListsWithoutNumbers;
begin
  Load(Plain);
  AssertTrue('added: ' + FLpi.Problem,
    FLpi.AddUnit('unit2.pas', 'unit2', 'Form2', 'Form'));
  AssertEquals('as Lazarus writes it', StringReplace(Plain,
    '      </Unit>'#10'    </Units>'#10,
    '      </Unit>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="unit2.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '        <ComponentName Value="Form2"/>'#10 +
    '        <HasResources Value="True"/>'#10 +
    '        <ResourceBaseClass Value="Form"/>'#10 +
    '      </Unit>'#10'    </Units>'#10, []), FLpi.Text);
end;

procedure TLpiTextTests.AFormJoinsAProjectThatCountsItsUnits;
begin
  Load(Counted);
  AssertTrue(FLpi.AddUnit('unit2.pas', 'unit2', 'Frame2', 'Frame'));
  AssertTrue('the count grows', Pos('<Units Count="3">'#10, FLpi.Text) > 0);
  AssertTrue('the unit has the next number', Pos(
    '      </Unit1>'#10'      <Unit2>'#10 +
    '        <Filename Value="unit2.pas"/>'#10, FLpi.Text) > 0);
  AssertTrue('and closes with it', Pos(
    '        <ResourceBaseClass Value="Frame"/>'#10'      </Unit2>'#10 +
    '    </Units>'#10, FLpi.Text) > 0);
end;

procedure TLpiTextTests.AUnitWithoutAFormHasNoComponent;
begin
  Load(Plain);
  AssertTrue(FLpi.AddUnit('helper.pas', 'helper', '', ''));
  AssertTrue(Pos('        <Filename Value="helper.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10,
    FLpi.Text) > 0);
end;

procedure TLpiTextTests.AUnitNameIsKeptWhenItDiffersFromTheFile;
begin
  Load(Plain);
  AssertTrue(FLpi.AddUnit('helper.pas', 'Helper', '', ''));
  AssertTrue(Pos('        <IsPartOfProject Value="True"/>'#10 +
    '        <UnitName Value="Helper"/>'#10'      </Unit>'#10,
    FLpi.Text) > 0);
end;

procedure TLpiTextTests.AUnitIsAddedOnce;
begin
  Load(Counted);
  AssertTrue(FLpi.AddUnit('Views/Main.pas', 'main', 'Form1', 'Form'));
  AssertEquals(Counted, FLpi.Text);
end;

procedure TLpiTextTests.AProjectWithoutUnitsGetsTheList;
begin
  Load('<CONFIG>'#10'  <ProjectOptions>'#10'    <Version Value="12"/>'#10 +
    '  </ProjectOptions>'#10'</CONFIG>'#10);
  AssertTrue(FLpi.AddUnit('a.pas', 'a', '', ''));
  AssertEquals('<CONFIG>'#10'  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10'    <Units>'#10'      <Unit>'#10 +
    '        <Filename Value="a.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
    '    </Units>'#10'  </ProjectOptions>'#10'</CONFIG>'#10, FLpi.Text);
end;

procedure TLpiTextTests.AnEmptyListIsOpened;
begin
  Load('<CONFIG>'#10'  <ProjectOptions>'#10'    <Units Count="0"/>'#10 +
    '  </ProjectOptions>'#10'</CONFIG>'#10);
  AssertTrue(FLpi.AddUnit('a.pas', 'a', '', ''));
  AssertEquals('<CONFIG>'#10'  <ProjectOptions>'#10 +
    '    <Units Count="1">'#10'      <Unit0>'#10 +
    '        <Filename Value="a.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit0>'#10 +
    '    </Units>'#10'  </ProjectOptions>'#10'</CONFIG>'#10, FLpi.Text);
end;

procedure TLpiTextTests.ThePathDelimiterOfTheProjectIsUsed;
begin
  Load(Counted);
  AssertTrue(FLpi.AddUnit('views/other.pas', 'other', '', ''));
  AssertTrue(Pos('<Filename Value="views\other.pas"/>', FLpi.Text) > 0);
  Load(Plain);
  AssertTrue(FLpi.AddUnit('views\other.pas', 'other', '', ''));
  AssertTrue(Pos('<Filename Value="views/other.pas"/>', FLpi.Text) > 0);
end;

procedure TLpiTextTests.APackageJoinsTheListOnce;
begin
  Load(Plain);
  AssertTrue(FLpi.AddPackage('TyControls'));
  AssertEquals(StringReplace(Plain, '    </RequiredPackages>'#10,
    '      <Item>'#10'        <PackageName Value="TyControls"/>'#10 +
    '      </Item>'#10'    </RequiredPackages>'#10, []), FLpi.Text);
  AssertTrue('again', FLpi.AddPackage('tycontrols'));
  AssertTrue('and LCL is there', FLpi.AddPackage('lcl'));
  AssertEquals('nothing is there twice', Length(Plain) +
    Length('      <Item>'#10'        <PackageName Value="TyControls"/>'#10 +
    '      </Item>'#10), Length(FLpi.Text));
  Load(Counted);
  AssertTrue(FLpi.AddPackage('SynEdit'));
  AssertTrue('a counted list keeps its numbers', Pos(
    '    <RequiredPackages Count="2">'#10 +
    '      <Item1><PackageName Value="LCL"/></Item1>'#10'      <Item2>'#10 +
    '        <PackageName Value="SynEdit"/>'#10'      </Item2>'#10,
    FLpi.Text) > 0);
end;

procedure TLpiTextTests.TheFirstPackageStandsBeforeTheUnits;
begin
  Load('<CONFIG>'#10'  <ProjectOptions>'#10'    <Units>'#10 +
    '    </Units>'#10'  </ProjectOptions>'#10'</CONFIG>'#10);
  AssertTrue(FLpi.AddPackage('LCL'));
  AssertEquals('<CONFIG>'#10'  <ProjectOptions>'#10 +
    '    <RequiredPackages>'#10'      <Item>'#10 +
    '        <PackageName Value="LCL"/>'#10'      </Item>'#10 +
    '    </RequiredPackages>'#10'    <Units>'#10'    </Units>'#10 +
    '  </ProjectOptions>'#10'</CONFIG>'#10, FLpi.Text);
end;

procedure TLpiTextTests.AFolderJoinsTheSearchPathOfEveryMode;
begin
  Load(Counted);
  AssertTrue(FLpi.AddUnitFolder('views'));
  AssertTrue('a mode with paths of its own', Pos(
    '            <OtherUnitFiles Value="shared;views"/>'#10,
    FLpi.Text) > 0);
  AssertTrue('and the project', Pos(
    '    <PathDelim Value="\"/>'#10'    <SearchPaths>'#10 +
    '      <OtherUnitFiles Value="views"/>'#10'    </SearchPaths>'#10 +
    '  </CompilerOptions>'#10, FLpi.Text) > 0);
end;

procedure TLpiTextTests.AFolderIsAddedOnce;
var
  Once: string;
begin
  Load(Plain);
  AssertTrue(FLpi.AddUnitFolder('views/parts'));
  AssertTrue('in a list that had none', Pos(
    '      <IncludeFiles Value="$(ProjOutDir)"/>'#10 +
    '      <OtherUnitFiles Value="views/parts"/>'#10 +
    '      <UnitOutputDirectory Value="lib"/>'#10, FLpi.Text) > 0);
  Once := FLpi.Text;
  AssertTrue(FLpi.AddUnitFolder('Views\parts\'));
  AssertEquals(Once, FLpi.Text);
end;

procedure TLpiTextTests.AProjectWithoutSearchPathsGetsThem;
begin
  Load('<CONFIG>'#10'  <ProjectOptions>'#10'  </ProjectOptions>'#10 +
    '</CONFIG>'#10);
  AssertTrue(FLpi.AddUnitFolder('views'));
  AssertEquals('<CONFIG>'#10'  <ProjectOptions>'#10 +
    '  </ProjectOptions>'#10'  <CompilerOptions>'#10 +
    '    <SearchPaths>'#10'      <OtherUnitFiles Value="views"/>'#10 +
    '    </SearchPaths>'#10'  </CompilerOptions>'#10'</CONFIG>'#10,
    FLpi.Text);
end;

procedure TLpiTextTests.TheComponentOfAUnitIsRenamed;
begin
  Load(Counted);
  AssertTrue(FLpi.RenameComponent('views/main.pas', 'MainForm'));
  AssertEquals(StringReplace(Counted, 'ComponentName Value="Form1"',
    'ComponentName Value="MainForm"', []), FLpi.Text);
  AssertFalse('a unit the project does not list',
    FLpi.RenameComponent('nowhere.pas', 'Form9'));
end;

procedure TLpiTextTests.FlagsAreReadWithTheirDefaults;
begin
  Load(Plain);
  AssertTrue('a project without flags', FLpi.Flag('MainUnitHasUses', True));
  Load(StringReplace(Plain, '    <Version Value="12"/>'#10,
    '    <Version Value="12"/>'#10'    <General>'#10'      <Flags>'#10 +
    '        <MainUnitHasUses Value="False"/>'#10'      </Flags>'#10 +
    '    </General>'#10, []));
  AssertFalse('a flag that is off', FLpi.Flag('MainUnitHasUses', True));
  AssertTrue('and one that is not named', FLpi.Flag('Other', True));
end;

procedure TLpiTextTests.CommentsAreNoElements;
begin
  Load('<CONFIG>'#10'  <!-- <ProjectOptions> <Units> -->'#10 +
    '  <ProjectOptions>'#10'    <Title Value="a > b"/>'#10 +
    '    <Units>'#10'    </Units>'#10'  </ProjectOptions>'#10 +
    '</CONFIG>'#10);
  AssertTrue(FLpi.Problem, FLpi.AddUnit('a.pas', 'a', '', ''));
  AssertTrue(Pos('    <Units>'#10'      <Unit>'#10, FLpi.Text) > 0);
end;

procedure TLpiTextTests.NamesAreEscaped;
begin
  Load(Plain);
  AssertTrue(FLpi.AddUnit('a&b.pas', 'a&b', '', ''));
  AssertTrue(Pos('<Filename Value="a&amp;b.pas"/>', FLpi.Text) > 0);
  AssertTrue('and found again', FLpi.AddUnit('a&b.pas', 'a&b', '', ''));
  AssertEquals('once', 0, Pos('a&amp;b', Copy(FLpi.Text,
    Pos('a&amp;b', FLpi.Text) + 1, MaxInt)));
end;

procedure TLpiTextTests.WindowsLineEndsStay;
begin
  Load(StringReplace(Plain, #10, #13#10, [rfReplaceAll]));
  AssertTrue(FLpi.AddUnit('unit2.pas', 'unit2', 'Form2', 'Form'));
  AssertEquals('no line end of another kind', 0, Pos(#10,
    StringReplace(FLpi.Text, #13#10, '', [rfReplaceAll])));
end;

procedure TLpiTextTests.TextThatIsNoProjectIsRefused;
begin
  Load('<CONFIG><ProjectOptions><Units></ProjectOptions></CONFIG>');
  AssertFalse('an element that is not closed',
    FLpi.AddUnit('a.pas', 'a', '', ''));
  AssertTrue('says why', FLpi.Problem <> '');
  AssertEquals('and stays as it was',
    '<CONFIG><ProjectOptions><Units></ProjectOptions></CONFIG>', FLpi.Text);
  Load('<CONFIG/>');
  AssertFalse('no project', FLpi.AddPackage('LCL'));
end;

initialization
  RegisterTest(TLpiTextTests);

end.
