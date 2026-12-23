unit test_platforms;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  TPlatformsTests = class(TTestCase)
  private
    FRoot: string;
    function Install(const AFolder, AHost: string; const ACompilers,
      AUnits: array of string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure APlatformNeedsItsCompilerAndItsUnits;
    procedure TheFirstCompilerThatHasAPlatformBuildsIt;
    procedure TheOwnPlatformOfACompilerIsAlwaysThere;
    procedure CompilersAreFoundInTheUsualFolders;
    procedure PlatformsHaveReadableNames;
    procedure ProgramsAreNamedLikeTheirSystem;
    procedure TheMachineRunsItsOwnPrograms;
    procedure MacrosOfAPathAreFilledIn;
  end;

implementation

uses
  tyfpcode.build.platforms, test_support;

procedure TPlatformsTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory(
    'tyfpcode-platforms-'));
end;

procedure TPlatformsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the folders are removed: ' + FailedPath, Removed);
end;

function TPlatformsTests.Install(const AFolder, AHost: string;
  const ACompilers, AUnits: array of string): string;
var
  Bin, Name: string;
begin
  Bin := FRoot + AFolder + PathDelim + 'bin' + PathDelim + AHost + PathDelim;
  ForceDirectories(Bin);
  for Name in ACompilers do
    WriteTestFile(Bin + Name + '.exe', '');
  for Name in AUnits do
  begin
    ForceDirectories(FRoot + AFolder + PathDelim + 'units' + PathDelim +
      Name + PathDelim + 'rtl');
    WriteTestFile(FRoot + AFolder + PathDelim + 'units' + PathDelim + Name +
      PathDelim + 'rtl' + PathDelim + 'system.ppu', '');
  end;
  Result := Bin + 'fpc.exe';
  WriteTestFile(Result, '');
end;

function NamesOf(const APlatforms: TTyPlatforms): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(APlatforms) do
    Result := Result + ' ' + APlatforms[Index].Name;
end;

procedure TPlatformsTests.APlatformNeedsItsCompilerAndItsUnits;
var
  Compiler: string;
begin
  Compiler := Install('up' + PathDelim + 'fpc', 'i386-win32',
    ['ppc386', 'ppcrossx64', 'ppcrossa64'],
    ['i386-win32', 'x86_64-win64', 'x86_64-linux', 'aarch64-linux',
    'x86_64-darwin', 'arm-linux']);
  AssertEquals('everything with both, in the order people read them',
    ' i386-win32 x86_64-win64 x86_64-linux aarch64-linux x86_64-darwin',
    NamesOf(FindPlatforms([Compiler])));
end;

procedure TPlatformsTests.TheFirstCompilerThatHasAPlatformBuildsIt;
var
  Bound, Cross: string;
  Platforms: TTyPlatforms;
begin
  Bound := Install('lazarus' + PathDelim + 'fpc' + PathDelim + '3.2.2',
    'x86_64-win64', ['ppcx64'], ['x86_64-win64']);
  Cross := Install('up' + PathDelim + 'fpc', 'i386-win32', ['ppc386',
    'ppcrossx64'], ['i386-win32', 'x86_64-win64', 'x86_64-linux']);
  Platforms := FindPlatforms([Bound, Cross]);
  AssertEquals(' i386-win32 x86_64-win64 x86_64-linux', NamesOf(Platforms));
  AssertEquals('the other one adds what is missing', Cross,
    Platforms[0].Compiler);
  AssertEquals('the first keeps its own', Bound, Platforms[1].Compiler);
  AssertEquals(Cross, Platforms[2].Compiler);
end;

procedure TPlatformsTests.TheOwnPlatformOfACompilerIsAlwaysThere;
var
  Platforms: TTyPlatforms;
begin
  Platforms := WithOwnPlatform(FindPlatforms(['C:\nowhere\fpc.exe']),
    'C:\nowhere\fpc.exe', 'x86_64', 'win64');
  AssertEquals(' x86_64-win64', NamesOf(Platforms));
  AssertEquals('C:\nowhere\fpc.exe', Platforms[0].Compiler);
  AssertEquals('and only once', ' x86_64-win64', NamesOf(WithOwnPlatform(
    Platforms, 'C:\nowhere\fpc.exe', 'x86_64', 'win64')));
end;

procedure TPlatformsTests.CompilersAreFoundInTheUsualFolders;
var
  Cross, Versioned: string;
  Found: TStringArray;
begin
  Versioned := Install('lazarus' + PathDelim + 'fpc' + PathDelim + '3.2.2',
    'x86_64-win64', ['ppcx64'], ['x86_64-win64']);
  Cross := Install('fpcupdeluxe' + PathDelim + 'fpc', 'i386-win32',
    ['ppc386'], ['i386-win32']);
  Found := CompilersIn([FRoot + 'fpcupdeluxe', FRoot + 'missing',
    FRoot + 'lazarus']);
  AssertEquals('two installations', 2, Length(Found));
  AssertEquals(Cross, Found[0]);
  AssertEquals('with a version in between too', Versioned, Found[1]);
end;

procedure TPlatformsTests.PlatformsHaveReadableNames;
begin
  AssertEquals('Windows 32-bit', PlatformCaption('i386', 'win32'));
  AssertEquals('Windows 64-bit', PlatformCaption('x86_64', 'win64'));
  AssertEquals('Linux x64', PlatformCaption('x86_64', 'linux'));
  AssertEquals('Linux ARM64', PlatformCaption('aarch64', 'linux'));
  AssertEquals('macOS ARM64', PlatformCaption('aarch64', 'darwin'));
  AssertEquals('anything else says what it is', 'riscv64-linux',
    PlatformCaption('riscv64', 'linux'));
end;

procedure TPlatformsTests.ProgramsAreNamedLikeTheirSystem;
begin
  AssertEquals('app.exe', ProgramFileName('app', 'win32', False));
  AssertEquals('app', ProgramFileName('app', 'linux', False));
  AssertEquals('parts.dll', ProgramFileName('parts', 'win64', True));
  AssertEquals('libparts.so', ProgramFileName('parts', 'linux', True));
  AssertEquals('libparts.dylib', ProgramFileName('parts', 'darwin', True));
  AssertEquals('an ending that is written is not doubled', 'app.exe',
    ProgramFileName('app.exe', 'win64', False));
  AssertEquals('a dot in the name is no ending of a program',
    'my.app.exe', ProgramFileName('my.app', 'win64', False));
end;

procedure TPlatformsTests.TheMachineRunsItsOwnPrograms;
begin
  {$IFDEF WIN64}
  AssertTrue(RunsHere('x86_64', 'win64'));
  AssertTrue(RunsHere('i386', 'win32'));
  AssertFalse(RunsHere('x86_64', 'linux'));
  AssertFalse(RunsHere('aarch64', 'win64'));
  {$ELSE}
  AssertFalse(RunsHere('i386', 'win32'));
  {$ENDIF}
end;

procedure TPlatformsTests.MacrosOfAPathAreFilledIn;
begin
  AssertEquals('build/linux-aarch64/Release/app', FillBuildMacros(
    'build/$(TargetOS)-$(TargetCPU)/$(BuildMode)/app', 'Release', 'aarch64',
    'linux'));
  AssertEquals('whatever the case', 'win64', FillBuildMacros('$(targetos)',
    '', 'x86_64', 'win64'));
  AssertEquals('the widgetset follows the system', 'gtk2 win32 cocoa',
    FillBuildMacros('$(LCLWidgetType)', '', 'x86_64', 'linux') + ' ' +
    FillBuildMacros('$(LCLWidgetType)', '', 'i386', 'win32') + ' ' +
    FillBuildMacros('$(LCLWidgetType)', '', 'x86_64', 'darwin'));
  AssertEquals('an unknown one stays', '$(Mine)/app', FillBuildMacros(
    '$(Mine)/app', 'Debug', 'x86_64', 'win64'));
end;

initialization
  RegisterTest(TPlatformsTests);
end.
