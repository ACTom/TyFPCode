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
