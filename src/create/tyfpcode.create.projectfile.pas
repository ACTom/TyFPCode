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
  base64, zstream;

const
  IconBytes = 21653;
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
var
  Packed_: TStringStream;
  Reader: TDecompressionStream;
  Taken: Integer;
begin
  Result := '';
  Packed_ := TStringStream.Create(DecodeStringBase64(IconText));
  Reader := TDecompressionStream.Create(Packed_);
  try
    SetLength(Result, IconBytes);
    Taken := Reader.Read(Result[1], IconBytes);
    SetLength(Result, Taken);
  finally
    Reader.Free;
    Packed_.Free;
  end;
end;

end.
