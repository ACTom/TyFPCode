unit tyfpcode.create.projectfile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyNewProjectKind = (npkWindowed, npkConsole, npkLibrary);

  TTyNewProjectUnit = record
    FileName: string;
    UnitName: string;
    ComponentName: string;
  end;

  TTyNewProject = record
    Name: string;
    Kind: TTyNewProjectKind;
    Packages: TStringArray;
    Units: array of TTyNewProjectUnit;
  end;

const
  NewProjectOutputFolder = 'build/$(TargetOS)-$(TargetCPU)';
  NewProjectModeFolder = NewProjectOutputFolder + '/$(BuildMode)';

function NewProjectFile(const AProject: TTyNewProject): TStringArray;
function NewPackageFile(const AName, AUnitName: string): TStringArray;
function NewIgnoreFile: TStringArray;
function NewProjectIcon: RawByteString;

implementation

uses
  base64;

const
  IconText =
    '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';

function Join(const AParts: array of TStringArray): TStringArray;
var
  Line: string;
  Part: TStringArray;
  Place: Integer;
begin
  Result := nil;
  Place := 0;
  for Part in AParts do
    Inc(Place, Length(Part));
  SetLength(Result, Place);
  Place := 0;
  for Part in AParts do
    for Line in Part do
    begin
      Result[Place] := Line;
      Inc(Place);
    end;
end;

function Shift(const ALines: TStringArray; ASpaces: Integer): TStringArray;
var
  Index: Integer;
begin
  SetLength(Result, Length(ALines));
  for Index := 0 to High(ALines) do
    Result[Index] := StringOfChar(' ', ASpaces) + ALines[Index];
end;

function OutputLines(const AName: string): TStringArray;
begin
  Result := [
    '<Target>',
    '  <Filename Value="' + NewProjectModeFolder + '/' + AName + '"/>',
    '</Target>',
    '<SearchPaths>',
    '  <IncludeFiles Value="$(ProjOutDir)"/>',
    '  <UnitOutputDirectory Value="' + NewProjectModeFolder + '/units"/>',
    '</SearchPaths>'];
end;

function KindLines(AKind: TTyNewProjectKind): TStringArray;
begin
  Result := nil;
  case AKind of
    npkWindowed:
      Result := [
        '<Options>',
        '  <Win32>',
        '    <GraphicApplication Value="True"/>',
        '  </Win32>',
        '</Options>'];
    npkLibrary:
      Result := [
        '<Options>',
        '  <ExecutableType Value="Library"/>',
        '</Options>'];
  end;
end;

function CodeLines(AKind: TTyNewProjectKind;
  const ALines: TStringArray): TStringArray;
var
  Movable: TStringArray;
begin
  Movable := nil;
  if AKind = npkLibrary then
    Movable := ['  <RelocatableUnit Value="True"/>'];
  Result := Join([['<CodeGeneration>'], Movable, Shift(ALines, 2),
    ['</CodeGeneration>']]);
end;

function DebugLines(const AProject: TTyNewProject): TStringArray;
begin
  Result := Join([OutputLines(AProject.Name), [
    '<Parsing>',
    '  <SyntaxOptions>',
    '    <IncludeAssertionCode Value="True"/>',
    '  </SyntaxOptions>',
    '</Parsing>'],
    CodeLines(AProject.Kind, [
    '<Checks>',
    '  <IOChecks Value="True"/>',
    '  <RangeChecks Value="True"/>',
    '  <OverflowChecks Value="True"/>',
    '  <StackChecks Value="True"/>',
    '</Checks>']), [
    '<Linking>',
    '  <Debugging>',
    '    <DebugInfoType Value="dsDwarf3"/>',
    '    <TrashVariables Value="True"/>',
    '  </Debugging>'],
    Shift(KindLines(AProject.Kind), 2), [
    '</Linking>',
    '<Other>',
    '  <CustomOptions Value="-dDEBUG"/>',
    '</Other>']]);
end;

function ReleaseLines(const AProject: TTyNewProject): TStringArray;
begin
  Result := Join([OutputLines(AProject.Name),
    CodeLines(AProject.Kind, [
    '<SmartLinkUnit Value="True"/>',
    '<Optimizations>',
    '  <OptimizationLevel Value="3"/>',
    '</Optimizations>']), [
    '<Linking>',
    '  <Debugging>',
    '    <GenerateDebugInfo Value="False"/>',
    '    <RunWithoutDebug Value="True"/>',
    '    <StripSymbols Value="True"/>',
    '  </Debugging>',
    '  <LinkSmart Value="True"/>'],
    Shift(KindLines(AProject.Kind), 2), [
    '</Linking>',
    '<Other>',
    '  <CustomOptions Value="-dRELEASE"/>',
    '</Other>']]);
end;

function UnitLines(const AProject: TTyNewProject): TStringArray;
var
  Index: Integer;
begin
  Result := [
    '<Unit>',
    '  <Filename Value="' + AProject.Name + '.lpr"/>',
    '  <IsPartOfProject Value="True"/>',
    '</Unit>'];
  for Index := 0 to High(AProject.Units) do
    with AProject.Units[Index] do
      if ComponentName <> '' then
        Result := Join([Result, [
          '<Unit>',
          '  <Filename Value="' + FileName + '"/>',
          '  <IsPartOfProject Value="True"/>',
          '  <ComponentName Value="' + ComponentName + '"/>',
          '  <HasResources Value="True"/>',
          '  <ResourceBaseClass Value="Form"/>',
          '  <UnitName Value="' + UnitName + '"/>',
          '</Unit>']])
      else
        Result := Join([Result, [
          '<Unit>',
          '  <Filename Value="' + FileName + '"/>',
          '  <IsPartOfProject Value="True"/>',
          '  <UnitName Value="' + UnitName + '"/>',
          '</Unit>']]);
end;

function PackageLines(const AProject: TTyNewProject): TStringArray;
var
  Name: string;
begin
  Result := nil;
  if Length(AProject.Packages) = 0 then
    Exit;
  for Name in AProject.Packages do
    Result := Join([Result, [
      '  <Item>',
      '    <PackageName Value="' + Name + '"/>',
      '  </Item>']]);
  Result := Join([['<RequiredPackages>'], Result, ['</RequiredPackages>']]);
end;

function GeneralLines(const AProject: TTyNewProject): TStringArray;
begin
  if AProject.Kind = npkWindowed then
    Exit([
      '<General>',
      '  <SessionStorage Value="InProjectDir"/>',
      '  <Title Value="' + AProject.Name + '"/>',
      '  <Scaled Value="True"/>',
      '  <ResourceType Value="res"/>',
      '  <UseXPManifest Value="True"/>',
      '  <XPManifest>',
      '    <DpiAware Value="True/PM_V2"/>',
      '    <LongPathAware Value="True"/>',
      '    <TextName Value="' + AProject.Name + '"/>',
      '    <TextDesc Value="' + AProject.Name + '"/>',
      '  </XPManifest>',
      '  <Icon Value="0"/>',
      '</General>']);
  Result := [
    '<General>',
    '  <Flags>',
    '    <MainUnitHasCreateFormStatements Value="False"/>',
    '    <MainUnitHasTitleStatement Value="False"/>',
    '    <MainUnitHasScaledStatement Value="False"/>',
    '  </Flags>',
    '  <SessionStorage Value="InProjectDir"/>',
    '  <Title Value="' + AProject.Name + '"/>',
    '  <UseAppBundle Value="False"/>',
    '  <ResourceType Value="res"/>',
    '</General>'];
end;

function NewProjectFile(const AProject: TTyNewProject): TStringArray;
begin
  Result := Join([[
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <ProjectOptions>',
    '    <Version Value="12"/>'],
    Shift(GeneralLines(AProject), 4), [
    '    <VersionInfo>',
    '      <UseVersionInfo Value="True"/>',
    '      <MajorVersionNr Value="1"/>',
    '      <CharSet Value="04B0"/>',
    '      <StringTable FileDescription="' + AProject.Name +
      '" InternalName="' + AProject.Name + '" ProductName="' +
      AProject.Name + '" ProductVersion="1.0.0.0"/>',
    '    </VersionInfo>',
    '    <BuildModes>',
    '      <Item Name="Debug" Default="True"/>',
    '      <Item Name="Release">',
    '        <CompilerOptions>',
    '          <Version Value="11"/>'],
    Shift(ReleaseLines(AProject), 10), [
    '        </CompilerOptions>',
    '      </Item>',
    '    </BuildModes>',
    '    <PublishOptions>',
    '      <Version Value="2"/>',
    '      <UseFileFilters Value="True"/>',
    '    </PublishOptions>',
    '    <RunParams>',
    '      <FormatVersion Value="2"/>',
    '    </RunParams>'],
    Shift(PackageLines(AProject), 4),
    ['    <Units>'],
    Shift(UnitLines(AProject), 6), [
    '    </Units>',
    '  </ProjectOptions>',
    '  <CompilerOptions>',
    '    <Version Value="11"/>'],
    Shift(DebugLines(AProject), 4), [
    '  </CompilerOptions>',
    '  <Debugging>',
    '    <Exceptions>',
    '      <Item>',
    '        <Name Value="EAbort"/>',
    '      </Item>',
    '      <Item>',
    '        <Name Value="ECodetoolError"/>',
    '      </Item>',
    '      <Item>',
    '        <Name Value="EFOpenError"/>',
    '      </Item>',
    '    </Exceptions>',
    '  </Debugging>',
    '</CONFIG>']]);
end;

function NewPackageFile(const AName, AUnitName: string): TStringArray;
begin
  Result := [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <Package Version="5">',
    '    <Name Value="' + AName + '"/>',
    '    <Type Value="RunTime"/>',
    '    <CompilerOptions>',
    '      <Version Value="11"/>',
    '      <SearchPaths>',
    '        <UnitOutputDirectory Value="' + NewProjectOutputFolder + '"/>',
    '      </SearchPaths>',
    '    </CompilerOptions>',
    '    <Description Value="' + AName + '"/>',
    '    <Version Major="1"/>',
    '    <Files>',
    '      <Item>',
    '        <Filename Value="' + AUnitName + '.pas"/>',
    '        <UnitName Value="' + AUnitName + '"/>',
    '      </Item>',
    '    </Files>',
    '    <RequiredPkgs>',
    '      <Item>',
    '        <PackageName Value="FCL"/>',
    '      </Item>',
    '    </RequiredPkgs>',
    '    <UsageOptions>',
    '      <UnitPath Value="$(PkgOutDir)"/>',
    '    </UsageOptions>',
    '    <PublishOptions>',
    '      <Version Value="2"/>',
    '      <UseFileFilters Value="True"/>',
    '    </PublishOptions>',
    '  </Package>',
    '</CONFIG>'];
end;

function NewIgnoreFile: TStringArray;
begin
  Result := [
    '/build/',
    '/backup/',
    '*.lps'];
end;

function NewProjectIcon: RawByteString;
begin
  Result := DecodeStringBase64(IconText);
end;

end.
