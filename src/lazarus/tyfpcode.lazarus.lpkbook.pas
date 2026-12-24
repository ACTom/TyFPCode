unit tyfpcode.lazarus.lpkbook;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.core.options;

const
  PagePackage = 'package';
  PageAbout = 'about';
  PageFiles = 'files';
  PackagePart = 'Package';
  PackageCompilerPart = PackagePart + '/CompilerOptions';
  PackageFilesList = PackagePart + '/Files';
  PackageRequiredList = PackagePart + '/RequiredPkgs';
  PkgName = PackagePart + '/Name/Value';
  PkgKind = PackagePart + '/Type/Value';
  PkgAuthor = PackagePart + '/Author/Value';
  PkgDescription = PackagePart + '/Description/Value';
  PkgLicense = PackagePart + '/License/Value';
  PkgMajor = PackagePart + '/Version/Major';
  PkgMinor = PackagePart + '/Version/Minor';
  PkgRelease = PackagePart + '/Version/Release';
  PkgBuild = PackagePart + '/Version/Build';

  FileKindUnit = 'Unit';
  FileKindForm = 'LFM';
  FileKindResource = 'LRS';
  FileKindInclude = 'Include';
  FileKindText = 'Text';
  FileKindBinary = 'Binary';

procedure DescribeLpkOptions(ABook: TTyOptionBook);

resourcestring
  LpkPackagePage = 'Package';
  LpkAboutPage = 'Description';
  LpkFilesPage = 'Files';
  LpkKind = 'Kind';
  LpkKindDetail = 'A package for the designer registers components in ' +
    'Lazarus. A package that is only for run time cannot be installed.';
  LpkKindRunTime = 'Run time';
  LpkKindDesignTime = 'Design time';
  LpkKindBoth = 'Run time and design time';
  LpkKindRunTimeOnly = 'Run time only, never installed';
  LpkAuthor = 'Author';
  LpkUpdate = 'Compile it again';
  LpkUpdateDetail = 'When Lazarus and lazbuild compile the package while ' +
    'they build something that needs it.';
  LpkUpdateNeeded = 'When something changed';
  LpkUpdateAll = 'When everything is rebuilt';
  LpkUpdateNever = 'Only by itself';
  LpkMajor = 'Major version';
  LpkMinor = 'Minor version';
  LpkRelease = 'Release';
  LpkBuild = 'Build';
  LpkCountBuilds = 'Count the builds';
  LpkCountBuildsDetail = 'Lazarus adds one to Build each time it builds ' +
    'the package.';

implementation

uses
  tyfpcode.lazarus.lpibook;

const
  BiggestVersion = 9999;

procedure DescribeLpkOptions(ABook: TTyOptionBook);
begin
  ABook.Page(PagePackage, LpkPackagePage, 'package');
  ABook.Choice(PkgKind, LpkKind, LpkKindDetail, 'RunTime', ['RunTime',
    'DesignTime', 'RunAndDesignTime', 'RunTimeOnly'], [LpkKindRunTime,
    LpkKindDesignTime, LpkKindBoth, LpkKindRunTimeOnly]);
  ABook.Choice(PackagePart + '/AutoUpdate/Value', LpkUpdate,
    LpkUpdateDetail, 'AsNeeded', ['AsNeeded', 'OnRebuildingAll',
    'Manually'], [LpkUpdateNeeded, LpkUpdateAll, LpkUpdateNever]);
  ABook.Text(PkgAuthor, LpkAuthor, '', '');
  ABook.Number(PkgMajor, LpkMajor, '', 0, 0, BiggestVersion);
  ABook.Number(PkgMinor, LpkMinor, '', 0, 0, BiggestVersion);
  ABook.Number(PkgRelease, LpkRelease, '', 0, 0, BiggestVersion);
  ABook.Number(PkgBuild, LpkBuild, '', 0, 0, BiggestVersion);
  ABook.Switch(PackagePart + '/AutoIncrementVersionOnBuild/Value',
    LpkCountBuilds, LpkCountBuildsDetail, True);
  ABook.Page(PageAbout, LpkAboutPage, 'file-text');
  ABook.Page(PageFiles, LpkFilesPage, 'files');
  ABook.Page(PagePackages, LpiPackagesPage, 'package-plus');
  DescribePackageTranslation(ABook);
  DescribePackageCompiler(ABook);
end;

end.
