unit test_package;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.package, tyfpcode.lazarus.lpkprovider;

type
  TPackageTests = class(TTestCase)
  published
    procedure PackageReadsNameKindFilesAndRequires;
    procedure PackageResolvesFilePathsAgainstThePackageRoot;
    procedure PackageToleratesAMultiLineAttributeValue;
    procedure PackageReadsAFileListThatDeclaresNoCount;
    procedure PackageKeepsTheOriginalBytesForUnrepresentedContent;
    procedure PackageOfMalformedXmlReportsAndYieldsNoPackage;
    procedure PackageReadsItsSearchPathsAndWhereItsRequirementsAre;
    procedure PackageLinksPreferTheUserLinkThenTheLazarusOne;
  end;

implementation

procedure TPackageTests.PackageReadsNameKindFilesAndRequires;
var
  ErrorReason: string;
  Package: TTyPackage;
begin
  AssertTrue('minimal.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), Package,
      ErrorReason));
  try
    AssertEquals('The name comes from Package/Name', 'TestPkg',
      Package.Name);
    AssertEquals('The kind comes from Package/Type', 'RunTime',
      Package.PackageKind);
    AssertEquals('minimal.lpk declares three files', 3, Package.FileCount);
    AssertEquals('The first file carries its declared unit name', 'UnitOne',
      Package.Files[0].UnitName);
    AssertEquals('minimal.lpk requires two packages', 2,
      Package.RequiredCount);
    AssertEquals('The first required package is LazUtils', 'LazUtils',
      Package.Required[0]);
    AssertEquals('The second required package is FCL', 'FCL',
      Package.Required[1]);
  finally
    Package.Free;
  end;
end;

procedure TPackageTests.PackageResolvesFilePathsAgainstThePackageRoot;
var
  ErrorReason: string;
  Package: TTyPackage;
begin
  AssertTrue('minimal.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), Package,
      ErrorReason));
  try
    AssertEquals('The first file is unitone.pas', 'unitone.pas',
      ExtractFileName(Package.Files[0].Path));
    AssertTrue('Both declared units exist beside the fixture',
      Package.Files[0].FileExists and Package.Files[1].FileExists);
    AssertFalse('The missing unit is reported as unresolved',
      Package.Files[2].FileExists);
    AssertEquals('The unresolved file keeps its declared name',
      'missingunit.pas', ExtractFileName(Package.Files[2].Path));
  finally
    Package.Free;
  end;
end;

procedure TPackageTests.PackageToleratesAMultiLineAttributeValue;
var
  ErrorReason: string;
  Package: TTyPackage;
begin
  AssertTrue('license_crlf.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('license_crlf.lpk'), Package,
      ErrorReason));
  try
    AssertEquals('The name is read past the multi-line value', 'CrlfPkg',
      Package.Name);
    AssertEquals('The file list is read past the multi-line value', 1,
      Package.FileCount);
    AssertEquals('The requires list is read past the multi-line value', 1,
      Package.RequiredCount);
  finally
    Package.Free;
  end;
end;

procedure TPackageTests.PackageReadsItsSearchPathsAndWhereItsRequirementsAre;
var
  ErrorReason, FailedPath, Path, Root: string;
  Package: TTyPackage;
begin
  Root := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-lpk-paths-'));
  try
    Path := Root + 'demo.lpk';
    WriteTestFile(Path, '<?xml version="1.0" encoding="UTF-8"?>'#10 +
      '<CONFIG><Package Version="5"><Name Value="demo"/>' +
      '<CompilerOptions><SearchPaths>' +
      '<IncludeFiles Value="include"/>' +
      '<OtherUnitFiles Value="forms;$(LCLWidgetType);$(NoSuchMacro)\x"/>' +
      '</SearchPaths></CompilerOptions>' +
      '<RequiredPkgs Count="2">' +
      '<Item1><PackageName Value="sibling"/>' +
      '<DefaultFilename Value="sibling.lpk"/></Item1>' +
      '<Item2><PackageName Value="LCLBase"/></Item2>' +
      '</RequiredPkgs></Package></CONFIG>'#10);
    AssertTrue('the package opens',
      TTyLpkProvider.TryOpen(Path, Package, ErrorReason));
    try
      AssertEquals('two unit paths survive; one names an unknown macro', 2,
        Package.UnitPathCount);
      AssertEquals('a plain path resolves against the package folder',
        Root + 'forms', Package.UnitPaths[0]);
      AssertEquals('the widget type is this platform''s',
        Root + 'win32', Package.UnitPaths[1]);
      AssertEquals('one include path', 1, Package.IncludePathCount);
      AssertEquals('resolved the same way', Root + 'include',
        Package.IncludePaths[0]);
      AssertEquals('a requirement names where its package is',
        Root + 'sibling.lpk', Package.RequiredDefaultPaths[0]);
      AssertEquals('or nowhere', '', Package.RequiredDefaultPaths[1]);
    finally
      Package.Free;
    end;
  finally
    RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  end;
end;

procedure TPackageTests.PackageLinksPreferTheUserLinkThenTheLazarusOne;
var
  Config, FailedPath, Lazarus, Root: string;
  Links: TTyPackageLinks;
begin
  Root := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-pkglinks-'));
  try
    Lazarus := Root + 'lazarus' + PathDelim;
    Config := Root + 'config' + PathDelim;
    ForceDirectories(Lazarus + 'packager' + PathDelim + 'globallinks');
    ForceDirectories(Lazarus + 'comp');
    ForceDirectories(Config + 'mine');
    WriteTestFile(Lazarus + 'comp' + PathDelim + 'shared.lpk', '<CONFIG/>');
    WriteTestFile(Lazarus + 'comp' + PathDelim + 'onlyglobal.lpk', '<CONFIG/>');
    WriteTestFile(Config + 'mine' + PathDelim + 'shared.lpk', '<CONFIG/>');
    WriteTestFile(Lazarus + 'packager' + PathDelim + 'globallinks' +
      PathDelim + 'shared-1.2.lpl', '$(LazarusDir)/comp/shared.lpk'#10);
    WriteTestFile(Lazarus + 'packager' + PathDelim + 'globallinks' +
      PathDelim + 'onlyglobal-0.lpl', '$(LazarusDir)/comp/onlyglobal.lpk'#10);
    WriteTestFile(Config + 'packagefiles.xml',
      '<?xml version="1.0" encoding="UTF-8"?>'#10 +
      '<CONFIG><UserPkgLinks Version="3" Count="3">' +
      '<Item1><Name Value="Shared"/><Filename Value="' + Config + 'mine' +
      PathDelim + 'shared.lpk"/><LastUsed Value="2026/12/01 10:00:00"/></Item1>' +
      '<Item2><Name Value="onlyglobal"/><Filename Value="' + Config +
      'gone' + PathDelim + 'onlyglobal.lpk"/>' +
      '<LastUsed Value="2026/12/02 10:00:00"/></Item2>' +
      '<Item3><Name Value="userless"/><Filename Value="' + Config + 'mine' +
      PathDelim + 'shared.lpk"/><LastUsed Value="2026/12/03 10:00:00"/></Item3>' +
      '</UserPkgLinks></CONFIG>'#10);
    Links := TTyPackageLinks.Create(Lazarus, Config);
    try
      AssertEquals('a user link wins, whatever the case of its name',
        Config + 'mine' + PathDelim + 'shared.lpk', Links.Locate('shared'));
      AssertEquals('a user link to a file that is gone gives way to ' +
        'Lazarus''s own', Lazarus + 'comp' + PathDelim + 'onlyglobal.lpk',
        Links.Locate('OnlyGlobal'));
      AssertEquals('a package only the user links is found',
        Config + 'mine' + PathDelim + 'shared.lpk', Links.Locate('userless'));
      AssertEquals('an unknown name finds nothing', '',
        Links.Locate('nowhere'));
    finally
      Links.Free;
    end;
  finally
    RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  end;
end;

procedure TPackageTests.PackageReadsAFileListThatDeclaresNoCount;
var
  ErrorReason: string;
  FailedPath: string;
  Package: TTyPackage;
  Path: string;
  Root: string;
begin
  Root := CreateTestDirectory('tyfpcode-lpk-nocount-');
  try
    Path := IncludeTrailingPathDelimiter(Root) + 'bare.lpk';
    WriteTestFile(Path,
      '<?xml version="1.0" encoding="UTF-8"?>' + #13#10 +
      '<CONFIG>' + #13#10 +
      '  <Package Version="4">' + #13#10 +
      '    <Name Value="BarePkg"/>' + #13#10 +
      '    <Files>' + #13#10 +
      '      <Item>' + #13#10 +
      '        <Filename Value="bareunit.pas"/>' + #13#10 +
      '        <UnitName Value="BareUnit"/>' + #13#10 +
      '      </Item>' + #13#10 +
      '    </Files>' + #13#10 +
      '    <RequiredPkgs>' + #13#10 +
      '      <Item>' + #13#10 +
      '        <PackageName Value="LazUtils"/>' + #13#10 +
      '      </Item>' + #13#10 +
      '    </RequiredPkgs>' + #13#10 +
      '  </Package>' + #13#10 +
      '</CONFIG>' + #13#10);
    Package := nil;
    AssertTrue('A count-less package must open',
      TTyLpkProvider.TryOpen(Path, Package, ErrorReason));
    try
      AssertEquals('The bare file list yields one file', 1,
        Package.FileCount);
      AssertEquals('The bare file carries its unit name', 'BareUnit',
        Package.Files[0].UnitName);
      AssertEquals('The bare requires list yields one package', 1,
        Package.RequiredCount);
    finally
      Package.Free;
    end;
  finally
    AssertTrue('The fixture tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TPackageTests.PackageKeepsTheOriginalBytesForUnrepresentedContent;
var
  ErrorReason: string;
  Package: TTyPackage;
begin
  AssertTrue('minimal.lpk must open',
    TTyLpkProvider.TryOpen(LpkFixturePath('minimal.lpk'), Package,
      ErrorReason));
  try
    AssertEquals('The original bytes must be kept verbatim',
      ReadTestFile(LpkFixturePath('minimal.lpk')), Package.OriginalBytes);
  finally
    Package.Free;
  end;
end;

procedure TPackageTests.PackageOfMalformedXmlReportsAndYieldsNoPackage;
var
  ErrorReason: string;
  FailedPath: string;
  Package: TTyPackage;
  Path: string;
  Root: string;
begin
  Root := CreateTestDirectory('tyfpcode-lpk-malformed-');
  try
    Path := IncludeTrailingPathDelimiter(Root) + 'broken.lpk';
    WriteTestFile(Path, '<?xml version="1.0"?>' + #13#10 + '<CONFIG>' + #13#10);
    Package := nil;
    AssertFalse('A malformed package must not open',
      TTyLpkProvider.TryOpen(Path, Package, ErrorReason));
    AssertNull('A malformed package yields no package', Package);
    AssertTrue('The reason must name the file',
      Pos('broken.lpk', ErrorReason) > 0);
  finally
    AssertTrue('The fixture tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

initialization
  RegisterTest(TPackageTests);

end.
