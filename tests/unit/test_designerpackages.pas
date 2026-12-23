unit test_designerpackages;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.app.designerpackages, test_controller;

type
  TDesignerPackagesTests = class(TTestCase)
  private
    FFactory: TFakeProcessFactory;
    FFactoryRef: ITyProcessFactory;
    FHosts: TTyDesignerHosts;
    FRoot: string;
    function Sample: TTyDesignerPackages;
    function BuildFolder: string;
    procedure ChooseSample;
    procedure FinishBuild(AExitCode: Integer; const ALines: string = '');
    procedure PutPackage(const AName, AType, AUnitText: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure WhatLazarusInstalledWithComponentsIsOffered;
    procedure PackagesThatCannotBeInstalledAreRefused;
    procedure TheProjectOfTheDesignerRequiresThePackages;
    procedure ADesignerThatPassesItsCheckIsUsed;
    procedure AFailedBuildKeepsTheOneBefore;
    procedure ADesignerThatFailsItsCheckIsNotUsed;
    procedure APackageThatChangedIsBuiltAgain;
    procedure OlderBuildsAreForgotten;
    procedure WithoutSourcesItSaysSo;
    procedure NothingChosenIsTheStandardDesigner;
    procedure TheChoiceIsKeptAsText;
  end;

implementation

uses
  tyfpcode.core.project, tyfpcode.lazarus.lpiprovider, test_support;

const
  GaugeUnit = 'unit %s;'#10'interface'#10'procedure Register;'#10 +
    'implementation'#10'procedure Register;'#10'begin'#10 +
    '  RegisterComponents(''Samples'', []);'#10'end;'#10'end.'#10;
  MenuUnit = 'unit %s;'#10'interface'#10'procedure Register;'#10 +
    'implementation'#10'procedure Register;'#10'begin'#10 +
    '  RegisterIDEMenuCommand(nil, '''', '''');'#10'end;'#10'end.'#10;

procedure TDesignerPackagesTests.SetUp;
var
  Places: TTyDesignerPlaces;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory(
    'tyfpcode-designerpackages-'));
  ForceDirectories(FRoot + 'config');
  WriteTestFile(FRoot + 'lazbuild.exe', 'x');
  WriteTestFile(FRoot + 'standard.exe', 'standard');
  Places := Default(TTyDesignerPlaces);
  Places.SourceFolder := FindDesignerSources(ExtractFilePath(ParamStr(0)));
  Places.StandardHost := FRoot + 'standard.exe';
  Places.OutputFolder := FRoot + 'designers';
  Places.LazBuild := FRoot + 'lazbuild.exe';
  Places.LazarusFolder := FRoot + 'lazarus' + PathDelim;
  Places.ConfigFolder := FRoot + 'config';
  FFactory := TFakeProcessFactory.Create;
  FFactoryRef := FFactory;
  FHosts := TTyDesignerHosts.Create(FFactoryRef, Places);
  PutPackage('samplepack', 'RunAndDesignTime', GaugeUnit);
end;

procedure TDesignerPackagesTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FreeAndNil(FHosts);
  FFactoryRef := nil;
  Removed := RemoveTestTree(FRoot, GetTickCount64 +
    TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the test tree is removed: ' + FailedPath, Removed);
end;

procedure TDesignerPackagesTests.PutPackage(const AName, AType,
  AUnitText: string);
begin
  ForceDirectories(FRoot + 'packages');
  WriteTestFile(FRoot + 'packages' + PathDelim + AName + '.lpk',
    '<?xml version="1.0"?>'#10'<CONFIG>'#10'  <Package Version="5">'#10 +
    '    <Name Value="' + AName + '"/>'#10'    <Type Value="' + AType +
    '"/>'#10'    <Files>'#10'      <Item>'#10'        <Filename Value="' +
    AName + 'unit.pas"/>'#10'        <HasRegisterProc Value="True"/>'#10 +
    '        <UnitName Value="' + AName + 'unit"/>'#10'      </Item>'#10 +
    '    </Files>'#10'  </Package>'#10'</CONFIG>'#10);
  WriteTestFile(FRoot + 'packages' + PathDelim + AName + 'unit.pas',
    Format(AUnitText, [AName + 'unit']));
end;

function TDesignerPackagesTests.Sample: TTyDesignerPackages;
begin
  Result := nil;
  SetLength(Result, 1);
  Result[0].Name := 'samplepack';
  Result[0].Path := FRoot + 'packages' + PathDelim + 'samplepack.lpk';
end;

procedure TDesignerPackagesTests.ChooseSample;
begin
  FHosts.Choose(Sample);
  AssertTrue('the designer with it is not there yet',
    FHosts.State = dbsWanted);
  FHosts.Build;
  AssertEquals('it is built: ' + FHosts.Problem, '', FHosts.Problem);
  AssertTrue(FHosts.State = dbsBuilding);
end;

function TDesignerPackagesTests.BuildFolder: string;
begin
  Result := IncludeTrailingPathDelimiter(
    FFactory.LastRunner.Spec.WorkingDirectory);
end;

procedure TDesignerPackagesTests.FinishBuild(AExitCode: Integer;
  const ALines: string);
begin
  if AExitCode = 0 then
    WriteTestFile(BuildFolder + 'tyfpcode-designerhost.exe', 'built');
  if ALines <> '' then
    FFactory.LastRunner.QueueChunk(ALines);
  FFactory.LastRunner.QueueExit(AExitCode);
  FHosts.Poll;
  FHosts.Poll;
end;

procedure TDesignerPackagesTests.WhatLazarusInstalledWithComponentsIsOffered;
var
  Offered: TTyDesignerPackages;
begin
  PutPackage('menupack', 'DesignTime', MenuUnit);
  WriteTestFile(FRoot + 'config' + PathDelim + 'staticpackages.inc',
    '// In case of duplicate identifier errors, see lazarus.pp'#10 +
    'samplepack,'#10'menupack,'#10'tycontrols_dt,'#10'nowhere,'#10);
  WriteTestFile(FRoot + 'config' + PathDelim + 'packagefiles.xml',
    '<CONFIG>'#10'  <UserPkgLinks>'#10'    <Item>'#10 +
    '      <Name Value="samplepack"/>'#10'      <Filename Value="' + FRoot +
    'packages' + PathDelim + 'samplepack.lpk"/>'#10'    </Item>'#10 +
    '    <Item>'#10'      <Name Value="menupack"/>'#10 +
    '      <Filename Value="' + FRoot + 'packages' + PathDelim +
    'menupack.lpk"/>'#10'    </Item>'#10'  </UserPkgLinks>'#10 +
    '</CONFIG>'#10);
  Offered := FHosts.Installed;
  AssertEquals('only what brings components', 1, Length(Offered));
  AssertEquals('samplepack', Offered[0].Name);
  AssertEquals('with its file', Sample[0].Path, Offered[0].Path);
end;

procedure TDesignerPackagesTests.PackagesThatCannotBeInstalledAreRefused;
var
  Package: TTyDesignerPackage;
  Reason: string;
begin
  AssertTrue('a package for both: ' + Reason, FHosts.Read(Sample[0].Path,
    Package, Reason));
  AssertEquals('samplepack', Package.Name);
  PutPackage('onlyrun', 'RunTime', GaugeUnit);
  AssertFalse('a run-time package', FHosts.Read(FRoot + 'packages' +
    PathDelim + 'onlyrun.lpk', Package, Reason));
  AssertEquals(Format(DesignerPackageRunTimeOnly, ['onlyrun']), Reason);
  PutPackage('SQLDBLaz', 'RunAndDesignTime', GaugeUnit);
  AssertFalse('one the designer has', FHosts.Read(FRoot + 'packages' +
    PathDelim + 'SQLDBLaz.lpk', Package, Reason));
  AssertEquals(Format(DesignerPackageStandard, ['SQLDBLaz']), Reason);
  AssertFalse('no package at all', FHosts.Read(FRoot + 'standard.exe',
    Package, Reason));
end;

procedure TDesignerPackagesTests.TheProjectOfTheDesignerRequiresThePackages;
var
  Index: Integer;
  Packages, Paths, Reason: string;
  Project: TTyProject;
begin
  ChooseSample;
  AssertEquals('lazbuild builds it', FRoot + 'lazbuild.exe',
    FFactory.LastRunner.Spec.Executable);
  AssertEquals('with the configuration of Lazarus', '--pcp=' + FRoot +
    'config', FFactory.LastRunner.Spec.Arguments[0]);
  AssertEquals(BuildFolder + 'tyfpcode.designerhost.lpi',
    FFactory.LastRunner.Spec.Arguments[1]);
  AssertTrue(TTyLpiProvider.TryOpen(BuildFolder +
    'tyfpcode.designerhost.lpi', Project, Reason));
  try
    Packages := '';
    for Index := 0 to Project.PackageCount - 1 do
      Packages := Packages + '|' + Project.Packages[Index];
    Paths := '';
    for Index := 0 to Project.UnitPathCount - 1 do
      Paths := Paths + '|' + Project.UnitPaths[Index];
    AssertTrue('the packages of the designer stay: ' + Packages,
      (Pos('|tycontrols|', Packages) > 0) and
      (Pos('|TAChartLazarusPkg|', Packages) > 0));
    AssertEquals('the chosen one comes from its file', Sample[0].Path,
      Project.PackageDefaultPaths[Project.PackageCount - 1]);
    AssertTrue('its own units are found: ' + Paths, Pos(SetDirSeparators(
      '/worker/designerhost'), Paths) > 0);
  finally
    Project.Free;
  end;
  AssertTrue('the package is linked', Pos('  Interfaces,'#10 +
    '  samplepack,'#10'  Forms,', StringReplace(ReadTestFile(BuildFolder +
    'tyfpcode.designerhost.lpr'), #13, '', [rfReplaceAll])) > 0);
  AssertTrue('with its resources', FileExists(BuildFolder +
    'tyfpcode.designerhost.res'));
end;

procedure TDesignerPackagesTests.ADesignerThatPassesItsCheckIsUsed;
begin
  ChooseSample;
  FinishBuild(0);
  AssertTrue('it is checked first', FHosts.State = dbsChecking);
  AssertEquals('by itself', '--selftest',
    FFactory.LastRunner.Spec.Arguments[0]);
  AssertEquals('and not used before', FRoot + 'standard.exe',
    FHosts.HostPath);
  FFactory.LastRunner.QueueExit(0);
  FHosts.Poll;
  FHosts.Poll;
  AssertTrue('it is ready: ' + FHosts.Problem, FHosts.State = dbsReady);
  AssertEquals('and used', BuildFolder + 'tyfpcode-designerhost.exe',
    FHosts.HostPath);
  FHosts.Choose(nil);
  AssertEquals('the standard one comes back', FRoot + 'standard.exe',
    FHosts.HostPath);
  FHosts.Choose(Sample);
  AssertTrue('and the built one is still there', FHosts.State = dbsReady);
end;

procedure TDesignerPackagesTests.AFailedBuildKeepsTheOneBefore;
begin
  ChooseSample;
  FinishBuild(2, 'Compiling x'#10'x.pas(3,4) Error: Identifier not found'#10 +
    'x.pas(9) Fatal: There were 1 errors'#10);
  AssertTrue('it failed', FHosts.State = dbsFailed);
  AssertEquals(Format(DesignerPackagesNotBuilt, [2]), FHosts.Problem);
  AssertEquals('the compiler is quoted', 'x.pas(3,4) Error: Identifier ' +
    'not found', FHosts.Errors[0]);
  AssertEquals(2, FHosts.Errors.Count);
  AssertEquals('the standard designer stays', FRoot + 'standard.exe',
    FHosts.HostPath);
end;

procedure TDesignerPackagesTests.ADesignerThatFailsItsCheckIsNotUsed;
begin
  ChooseSample;
  FinishBuild(0);
  FFactory.LastRunner.QueueChunk('DESIGNERHOST-ROUNDTRIP MISMATCH'#10);
  FFactory.LastRunner.QueueExit(1);
  FHosts.Poll;
  FHosts.Poll;
  AssertTrue('it failed', FHosts.State = dbsFailed);
  AssertEquals(Format(DesignerPackagesNotSound, [1]), FHosts.Problem);
  AssertEquals('what it said last is kept',
    'DESIGNERHOST-ROUNDTRIP MISMATCH', FHosts.Errors[0]);
  AssertEquals(FRoot + 'standard.exe', FHosts.HostPath);
end;

procedure TDesignerPackagesTests.APackageThatChangedIsBuiltAgain;
var
  First: string;
begin
  ChooseSample;
  First := BuildFolder;
  WriteTestFile(Sample[0].Path, ReadTestFile(Sample[0].Path) + #10);
  FHosts.Choose(Sample);
  AssertTrue('another build is wanted', FHosts.State = dbsWanted);
  FHosts.Build;
  AssertTrue('in a folder of its own', First <> BuildFolder);
end;

procedure TDesignerPackagesTests.OlderBuildsAreForgotten;
var
  Older: string;
begin
  Older := FRoot + 'designers' + PathDelim + StringOfChar('a', 32);
  ForceDirectories(Older);
  ForceDirectories(FRoot + 'designers' + PathDelim + 'packages');
  WriteTestFile(Older + PathDelim + 'x', 'x');
  ChooseSample;
  FinishBuild(0);
  AssertTrue('not before the new one is good', DirectoryExists(Older));
  FFactory.LastRunner.QueueExit(0);
  FHosts.Poll;
  FHosts.Poll;
  AssertFalse('then it goes', DirectoryExists(Older));
  AssertTrue('what builds share stays', DirectoryExists(FRoot +
    'designers' + PathDelim + 'packages'));
end;

procedure TDesignerPackagesTests.WithoutSourcesItSaysSo;
var
  Places: TTyDesignerPlaces;
begin
  Places := FHosts.Places;
  Places.SourceFolder := '';
  FHosts.Places := Places;
  FHosts.Choose(Sample);
  FHosts.Build;
  AssertEquals(DesignerPackagesNoSources, FHosts.Problem);
  AssertEquals('nothing runs', 0, FFactory.CreatedCount);
  AssertEquals('no folder above holds them', '',
    FindDesignerSources(FRoot));
end;

procedure TDesignerPackagesTests.NothingChosenIsTheStandardDesigner;
begin
  FHosts.Choose(nil);
  FHosts.Build;
  AssertTrue(FHosts.State = dbsStandard);
  AssertEquals(FRoot + 'standard.exe', FHosts.HostPath);
  AssertEquals('nothing runs', 0, FFactory.CreatedCount);
end;

procedure TDesignerPackagesTests.TheChoiceIsKeptAsText;
var
  Back: TTyDesignerPackages;
begin
  Back := DesignerPackagesFromText(DesignerPackagesToText(Sample) +
    '|broken|other>C:\a b\other.lpk');
  AssertEquals(2, Length(Back));
  AssertEquals('samplepack', Back[0].Name);
  AssertEquals(Sample[0].Path, Back[0].Path);
  AssertEquals('C:\a b\other.lpk', Back[1].Path);
  AssertEquals('nothing is nothing', 0,
    Length(DesignerPackagesFromText('')));
end;

initialization
  RegisterTest(TDesignerPackagesTests);

end.
