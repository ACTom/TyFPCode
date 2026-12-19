unit test_lang_context;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.buildcontext, tyfpcode.core.package,
  tyfpcode.core.project, tyfpcode.core.toolchain, tyfpcode.core.workspacegraph,
  tyfpcode.lang.context,
  tyfpcode.lang.contextbuilder,
  tyfpcode.lazarus.lpiprovider;

type
  TTestPackageShelf = class
  private
    FPackages: array of TTyPackage;
  public
    destructor Destroy; override;
    function Add(const AName, ARoot: string): TTyPackage;
    function Resolve(const AName, ADefaultPath: string): TTyPackage;
  end;

  TLangContextTests = class(TTestCase)
  private
    function OpenCorpusProject: TTyProject;
    function SampleToolchain: TFpcToolchain;
    function ReleaseBuildContext: TTyBuildContext;
  published
    procedure ContextCarriesEveryProjectedPath;
    procedure ContextCarriesEveryProjectedDefine;
    procedure ContextIncludesTheProjectRootItself;
    procedure ContextListsEverySourceDirectoryExactlyOnce;
    procedure ContextIdentityChangesWithTheBuildMode;
    procedure ContextIdentityChangesWithADefine;
    procedure ContextIdentityChangesWithTheToolchain;
    procedure FromProjectWithContextNamesTheConfigurationAndFingerprint;
    procedure FromProjectWithContextThreadsRequiredPackageRoots;
    procedure ContextWithoutACompilerIsIncomplete;
    procedure ContextWithoutAProjectIsIncomplete;
    procedure ContextWhoseRootIsGoneIsIncomplete;
    procedure ALoneFileIsAnalysedFromItsOwnFolder;
    procedure LoneFilesInOneFolderShareAContext;
    procedure ALoneFilesScopeIsThePascalUnitsBesideIt;
    procedure PascalSourcesAreKnownByTheirExtension;
    procedure AProjectReachesTheFoldersOfEveryPackageItNeeds;
  end;

implementation

destructor TTestPackageShelf.Destroy;
var
  Index: Integer;
begin
  for Index := 0 to High(FPackages) do
    FPackages[Index].Free;
  inherited Destroy;
end;

function TTestPackageShelf.Add(const AName, ARoot: string): TTyPackage;
begin
  Result := TTyPackage.Create(ARoot + PathDelim + AName + '.lpk', ARoot, '');
  Result.SetName(AName);
  SetLength(FPackages, Length(FPackages) + 1);
  FPackages[High(FPackages)] := Result;
end;

function TTestPackageShelf.Resolve(const AName,
  ADefaultPath: string): TTyPackage;
var
  Index: Integer;
begin
  for Index := 0 to High(FPackages) do
    if SameText(FPackages[Index].Name, AName) then
      Exit(FPackages[Index]);
  Result := nil;
end;

function TLangContextTests.OpenCorpusProject: TTyProject;
var
  ErrorReason: string;
begin
  AssertTrue('build_modes.lpi must project',
    TTyLpiProvider.TryOpen(LpiFixturePath('build_modes.lpi'), Result,
      ErrorReason));
end;

function TLangContextTests.SampleToolchain: TFpcToolchain;
begin
  Result.Executable := 'C:\fake\fpc.exe';
  Result.Version := '3.2.2';
  Result.TargetCpu := 'x86_64';
  Result.TargetOs := 'win64';
  Result.ErrorReason := '';
end;

function TLangContextTests.ReleaseBuildContext: TTyBuildContext;
begin
  Result.ProjectPath := 'C:\fake\demo.lpi';
  Result.ConfigurationName := 'Release';
  Result.Target := Default(TTyBuildTarget);
  Result.ToolchainId := 'tc-first';
  Result.ToolchainFingerprint := 'fingerprint-first';
end;

procedure TLangContextTests.ContextCarriesEveryProjectedPath;
var
  Context: TTyAnalysisContext;
  Index: Integer;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  try
    Context := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    for Index := 0 to Project.UnitPathCount - 1 do
      AssertTrue('every projected unit path reaches the context: ' +
        Project.UnitPaths[Index],
        Pos(Project.UnitPaths[Index], Context.UnitPaths) > 0);
    for Index := 0 to Project.IncludePathCount - 1 do
      AssertTrue('every projected include path reaches the context: ' +
        Project.IncludePaths[Index],
        Pos(Project.IncludePaths[Index], Context.IncludePaths) > 0);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextCarriesEveryProjectedDefine;
var
  Context: TTyAnalysisContext;
  Index: Integer;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  try
    Context := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    AssertTrue('the project declares defines to carry',
      Project.DefineCount > 0);
    for Index := 0 to Project.DefineCount - 1 do
      AssertTrue('every projected define reaches the context: ' +
        Project.Defines[Index],
        Pos(Project.Defines[Index], Context.Defines) > 0);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextIncludesTheProjectRootItself;
var
  Context: TTyAnalysisContext;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  try
    Context := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    AssertTrue('the project root is a unit path',
      Pos(Project.Root, Context.UnitPaths) > 0);
    AssertTrue('the project root is an include path',
      Pos(Project.Root, Context.IncludePaths) > 0);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextListsEverySourceDirectoryExactlyOnce;
var
  Context: TTyAnalysisContext;
  Directories: TStringList;
  Index: Integer;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  Directories := TStringList.Create;
  try
    Context := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    Directories.Delimiter := AnalysisContextPathSeparator;
    Directories.StrictDelimiter := True;
    Directories.DelimitedText := Context.SourceDirectories;
    AssertTrue('the project declares units, so it has a source directory',
      Directories.Count > 0);
    for Index := 0 to Directories.Count - 1 do
      AssertEquals('no source directory is listed twice: ' +
        Directories[Index], Index, Directories.IndexOf(Directories[Index]));
  finally
    Directories.Free;
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextIdentityChangesWithTheBuildMode;
var
  Debug, Release: TTyAnalysisContext;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  try
    Debug := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    Release := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Release');
    AssertTrue('two build modes are two contexts',
      Debug.Identity <> Release.Identity);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextIdentityChangesWithADefine;
var
  Plain, Extra: TTyAnalysisContext;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  try
    Plain := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    Project.AddDefine('ONE_MORE_DEFINE');
    Extra := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    AssertTrue('a different define set is a different context',
      Plain.Identity <> Extra.Identity);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextIdentityChangesWithTheToolchain;
var
  First, Second: TTyAnalysisContext;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  try
    First := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    First.ToolchainFingerprint := 'fingerprint-first';
    Second := First;
    Second.ToolchainFingerprint := 'fingerprint-second';
    AssertTrue('two toolchains are two contexts',
      First.Identity <> Second.Identity);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.FromProjectWithContextNamesTheConfigurationAndFingerprint;
var
  BuildContext: TTyBuildContext;
  Context: TTyAnalysisContext;
  Project: TTyProject;
begin
  Project := OpenCorpusProject;
  try
    BuildContext := ReleaseBuildContext;
    Context := TTyAnalysisContextBuilder.FromProjectWithContext(Project,
      SampleToolchain, BuildContext, nil, '', '');
    AssertEquals('the configuration names the build mode', 'Release',
      Context.BuildMode);
    AssertEquals('the fingerprint reaches the context', 'fingerprint-first',
      Context.ToolchainFingerprint);
    AssertEquals('the compiler still comes from the toolchain',
      'C:\fake\fpc.exe', Context.CompilerPath);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.FromProjectWithContextThreadsRequiredPackageRoots;
var
  BuildContext: TTyBuildContext;
  Context: TTyAnalysisContext;
  Graph: TTyWorkspaceGraph;
  Package: TTyPackage;
  PackageRoot: string;
  Project: TTyProject;
begin
  PackageRoot := ExtractFileDir(ParamStr(0));
  Project := TTyProject.Create('D:' + PathDelim + 'fake' + PathDelim +
    'demo.lpi', 'D:' + PathDelim + 'fake', '');
  Package := TTyPackage.Create(IncludeTrailingPathDelimiter(PackageRoot) +
    'testpkg.lpk', PackageRoot, '');
  Package.SetName('TestPkg');
  Graph := TTyWorkspaceGraph.Create;
  try
    Project.AddPackage('TestPkg');
    Project.AddPackage('GonePkg');
    Graph.AddPackage(Package);
    BuildContext := ReleaseBuildContext;
    Context := TTyAnalysisContextBuilder.FromProjectWithContext(Project,
      SampleToolchain, BuildContext, Graph, '', '');
    AssertTrue('a required package root joins the source scope',
      Pos(PackageRoot, Context.SourceDirectories) > 0);
  finally
    Graph.Free;
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextWithoutACompilerIsIncomplete;
var
  Context: TTyAnalysisContext;
  Project: TTyProject;
  Reason: string;
  Toolchain: TFpcToolchain;
begin
  Project := OpenCorpusProject;
  try
    Toolchain := SampleToolchain;
    Toolchain.Executable := '';
    Context := TTyAnalysisContextBuilder.FromProject(Project, Toolchain,
      'Debug');
    AssertFalse('no compiler means no analysis', Context.IsComplete(Reason));
    AssertEquals('and the reason says so', AnalysisContextNeedsCompiler,
      Reason);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.ContextWithoutAProjectIsIncomplete;
var
  Context: TTyAnalysisContext;
  Reason: string;
begin
  Context := TTyAnalysisContextBuilder.FromProject(nil, SampleToolchain,
    'Debug');
  AssertFalse('no project means no analysis', Context.IsComplete(Reason));
  AssertEquals('and the reason says so', AnalysisContextNeedsProject, Reason);
end;

procedure TLangContextTests.ContextWhoseRootIsGoneIsIncomplete;
var
  Context: TTyAnalysisContext;
  Project: TTyProject;
  Reason: string;
begin
  Project := OpenCorpusProject;
  try
    Context := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    Context.ProjectRoot := Context.ProjectRoot + '-there-is-no-such-folder';
    AssertFalse('a vanished project root means no analysis',
      Context.IsComplete(Reason));
    AssertTrue('and the reason names the directory',
      Pos('-there-is-no-such-folder', Reason) > 0);
  finally
    Project.Free;
  end;
end;

procedure TLangContextTests.ALoneFileIsAnalysedFromItsOwnFolder;
var
  Context: TTyAnalysisContext;
  FailedPath, Folder, Reason: string;
begin
  Folder := ExcludeTrailingPathDelimiter(ExpandFileName(
    CreateTestDirectory('tyfpcode-lone-')));
  try
    Context := TTyAnalysisContextBuilder.FromLoneFile(
      Folder + PathDelim + 'solo.pas', SampleToolchain,
      Default(TTyBuildContext), '', '');
    AssertEquals('no project is named', '', Context.ProjectPath);
    AssertEquals('the root is the file''s own folder', Folder,
      Context.ProjectRoot);
    AssertEquals('units are found there', Folder, Context.UnitPaths);
    AssertEquals('and include files', Folder, Context.IncludePaths);
    AssertEquals('it is the one source directory', Folder,
      Context.SourceDirectories);
    AssertEquals('the bound compiler analyses it', 'C:\fake\fpc.exe',
      Context.CompilerPath);
    AssertTrue('such a context is complete: ' + Reason,
      Context.IsComplete(Reason));
  finally
    RemoveTestTree(Folder, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  end;
end;

procedure TLangContextTests.LoneFilesInOneFolderShareAContext;
var
  First, Other, Second: TTyAnalysisContext;
begin
  First := TTyAnalysisContextBuilder.FromLoneFile('C:\work\a\one.pas',
    SampleToolchain, Default(TTyBuildContext), '', '');
  Second := TTyAnalysisContextBuilder.FromLoneFile('C:\work\a\two.pas',
    SampleToolchain, Default(TTyBuildContext), '', '');
  Other := TTyAnalysisContextBuilder.FromLoneFile('C:\work\b\one.pas',
    SampleToolchain, Default(TTyBuildContext), '', '');
  AssertEquals('two files in one folder share a context, so a switch ' +
    'between them keeps the worker', First.Identity, Second.Identity);
  AssertTrue('a file in another folder has a context of its own',
    First.Identity <> Other.Identity);
end;

procedure TLangContextTests.ALoneFilesScopeIsThePascalUnitsBesideIt;
var
  FailedPath, Folder: string;
begin
  Folder := IncludeTrailingPathDelimiter(ExpandFileName(
    CreateTestDirectory('tyfpcode-lonescope-')));
  try
    WriteTestFile(Folder + 'gamma.lpr', 'program gamma;');
    WriteTestFile(Folder + 'alpha.pas', 'unit alpha;');
    WriteTestFile(Folder + 'beta.pp', 'unit beta;');
    WriteTestFile(Folder + 'notes.txt', 'notes');
    WriteTestFile(Folder + 'shared.inc', '{ shared }');
    ForceDirectories(Folder + 'nested');
    WriteTestFile(Folder + 'nested' + PathDelim + 'delta.pas', 'unit delta;');
    AssertEquals('the units beside it, in name order, and nothing else',
      Folder + 'alpha.pas' + AnalysisContextPathSeparator + Folder +
      'beta.pp' + AnalysisContextPathSeparator + Folder + 'gamma.lpr',
      TTyAnalysisContextBuilder.LoneFileScope(Folder + 'alpha.pas'));
  finally
    RemoveTestTree(Folder, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  end;
end;

procedure TLangContextTests.PascalSourcesAreKnownByTheirExtension;
begin
  AssertTrue('a unit', IsPascalSourcePath('C:\work\Main.PAS'));
  AssertTrue('a .pp unit', IsPascalSourcePath('main.pp'));
  AssertTrue('a .p unit', IsPascalSourcePath('main.p'));
  AssertTrue('a program', IsPascalSourcePath('main.lpr'));
  AssertTrue('a Delphi program', IsPascalSourcePath('main.dpr'));
  AssertTrue('an include file', IsPascalSourcePath('main.inc'));
  AssertFalse('a form', IsPascalSourcePath('main.lfm'));
  AssertFalse('a project', IsPascalSourcePath('main.lpi'));
  AssertFalse('a text file', IsPascalSourcePath('notes.txt'));
end;

procedure TLangContextTests.AProjectReachesTheFoldersOfEveryPackageItNeeds;
var
  Base, Own: TTyPackage;
  Context: TTyAnalysisContext;
  Project: TTyProject;
  Shelf: TTestPackageShelf;

  function Holds(const AList, APath: string): Boolean;
  begin
    Result := Pos(';' + LowerCase(APath) + ';',
      ';' + LowerCase(AList) + ';') > 0;
  end;

begin
  Shelf := TTestPackageShelf.Create;
  Project := TTyProject.Create('C:\work\app\app.lpi', 'C:\work\app', '');
  try
    Project.AddPackage('own', 'C:\work\packages\own.lpk');
    Project.AddPackage('missing');
    Own := Shelf.Add('own', 'C:\work\packages');
    Own.AddUnitPath('C:\work\src\core');
    Own.AddIncludePath('C:\work\src\inc');
    Own.AddFile('C:\work\src\app\a.pas', 'a', True);
    Own.AddRequired('base');
    Base := Shelf.Add('base', 'C:\lib\base');
    Base.AddFile('C:\lib\base\b.pas', 'b', True);
    Base.AddRequired('own');
    Context := TTyAnalysisContextBuilder.FromProject(Project,
      SampleToolchain, 'Debug');
    TTyAnalysisContextBuilder.AddRequiredPackageFolders(Context, Project,
      @Shelf.Resolve);
    AssertTrue('a package''s declared unit path is searched: ' +
      Context.UnitPaths, Holds(Context.UnitPaths, 'C:\work\src\core'));
    AssertTrue('and the folder of each of its files',
      Holds(Context.UnitPaths, 'C:\work\src\app'));
    AssertTrue('a package it needs in turn is reached too',
      Holds(Context.UnitPaths, 'C:\lib\base'));
    AssertTrue('its include path is searched for include files',
      Holds(Context.IncludePaths, 'C:\work\src\inc'));
    AssertTrue('the package folders are source directories, so their own ' +
      'units resolve what they use', Holds(Context.SourceDirectories,
      'C:\work\src\core') and Holds(Context.SourceDirectories,
      'C:\lib\base'));
    AssertEquals('a folder reached twice is listed once', 1,
      Length(Context.UnitPaths) - Length(StringReplace(Context.UnitPaths,
      'C:\lib\base', 'C:\lib\bas', [rfReplaceAll])));
  finally
    Project.Free;
    Shelf.Free;
  end;
end;

initialization
  RegisterTest(TLangContextTests);

end.
