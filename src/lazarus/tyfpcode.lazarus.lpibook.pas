unit tyfpcode.lazarus.lpibook;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.core.options;

const
  PageApplication = 'application';
  PageForms = 'forms';
  PageVersion = 'version';
  PageTranslation = 'translation';
  PagePackages = 'packages';
  PageRun = 'run';
  PageProjectFile = 'projectfile';
  CompilerPages = 'compiler.';
  PagePaths = CompilerPages + 'paths';
  PageTarget = CompilerPages + 'target';
  PageParsing = CompilerPages + 'parsing';
  PageCode = CompilerPages + 'code';
  PageDebugging = CompilerPages + 'debugging';
  PageLinking = CompilerPages + 'linking';
  PageMessages = CompilerPages + 'messages';
  PageCustom = CompilerPages + 'custom';
  PageCommands = CompilerPages + 'commands';

  AnyMode = '*/';
  RunMode = 'Run/';
  OptTitle = 'ProjectOptions/General/Title/Value';
  OptScaled = 'ProjectOptions/General/Scaled/Value';
  OptIcon = 'ProjectOptions/General/Icon/Value';
  OptManifest = 'ProjectOptions/General/UseXPManifest/Value';
  OptDpiAware = 'ProjectOptions/General/XPManifest/DpiAware/Value';
  OptExecutionLevel =
    'ProjectOptions/General/XPManifest/ExecutionLevel/Value';
  OptUseVersion = 'ProjectOptions/VersionInfo/UseVersionInfo/Value';
  OptMajor = 'ProjectOptions/VersionInfo/MajorVersionNr/Value';
  OptCompany = 'ProjectOptions/VersionInfo/StringTable/CompanyName';
  OptParameters = RunMode + 'local/CommandLineParams/Value';
  OptWorkingFolder = RunMode + 'local/WorkingDirectory/Value';
  OptHostProgram = RunMode + 'local/HostApplicationFilename/Value';
  OptEnvironment = RunMode + 'environment/UserOverrides';
  OptProgramFile = AnyMode + 'Target/Filename/Value';
  OptUnitFolders = AnyMode + 'SearchPaths/OtherUnitFiles/Value';
  OptIncludeFolders = AnyMode + 'SearchPaths/IncludeFiles/Value';
  OptUnitOutput = AnyMode + 'SearchPaths/UnitOutputDirectory/Value';
  OptTargetOS = AnyMode + 'CodeGeneration/TargetOS/Value';
  OptSyntaxMode = AnyMode + 'Parsing/SyntaxOptions/SyntaxMode/Value';
  OptAnsiStrings = AnyMode + 'Parsing/SyntaxOptions/UseAnsiStrings/Value';
  OptRangeChecks = AnyMode + 'CodeGeneration/Checks/RangeChecks/Value';
  OptOptimization = AnyMode +
    'CodeGeneration/Optimizations/OptimizationLevel/Value';
  OptDebugInfo = AnyMode + 'Linking/Debugging/GenerateDebugInfo/Value';
  OptDebugKind = AnyMode + 'Linking/Debugging/DebugInfoType/Value';
  OptCustom = AnyMode + 'Other/CustomOptions/Value';
  OptHiddenMessages = AnyMode + 'Other/CompilerMessages/IgnoredMessages';
  OptErrorCount = AnyMode + 'Other/ConfigFile/StopAfterErrCount/Value';
  OptCommandBefore = AnyMode + 'Other/ExecuteBefore/Command/Value';
  OptSession = 'ProjectOptions/General/SessionStorage/Value';

procedure DescribeLpiOptions(ABook: TTyOptionBook);
procedure DescribePackageCompiler(ABook: TTyOptionBook);
procedure DescribePackageTranslation(ABook: TTyOptionBook);

resourcestring
  LpiApplicationPage = 'Application';
  LpiFormsPage = 'Forms';
  LpiVersionPage = 'Version';
  LpiTranslationPage = 'Translation';
  LpiPackagesPage = 'Packages';
  LpiRunPage = 'Run Parameters';
  LpiPathsPage = 'Compiler: Paths';
  LpiTargetPage = 'Compiler: Target';
  LpiParsingPage = 'Compiler: Parsing';
  LpiCodePage = 'Compiler: Code';
  LpiDebuggingPage = 'Compiler: Debugging';
  LpiLinkingPage = 'Compiler: Linking';
  LpiMessagesPage = 'Compiler: Messages';
  LpiCustomPage = 'Compiler: Own Options';
  LpiCommandsPage = 'Compiler: Commands';
  LpiProjectFilePage = 'Project File';

  LpiTitle = 'Title';
  LpiTitleDetail = 'The name of the program, shown on the task bar. The ' +
    'program sets it as Application.Title.';
  LpiScaled = 'Scale the forms';
  LpiScaledDetail = 'Forms grow with the resolution of the screen. The ' +
    'program sets it as Application.Scaled.';
  LpiIcon = 'Icon';
  LpiIconDetail = 'An .ico file. It is copied beside the project when the ' +
    'options are saved.';
  LpiIconFilter = 'Icons (*.ico)|*.ico';
  LpiManifest = 'Manifest for Windows';
  LpiManifestDetail = 'Gives the program themed controls and what is ' +
    'chosen below.';
  LpiDpi = 'Awareness of the resolution';
  LpiDpiDetail = 'What the program tells Windows about screens of a high ' +
    'resolution.';
  LpiDpiNone = 'None, Windows enlarges the window';
  LpiDpiSystem = 'Of the main screen';
  LpiDpiMonitor = 'Of each screen';
  LpiDpiMonitorOld = 'Of each screen, on Windows 8.1 and later';
  LpiDpiMonitorV2 = 'Of each screen, second version';
  LpiLevel = 'Rights';
  LpiLevelDetail = 'What Windows asks for when the program is started.';
  LpiLevelInvoker = 'Those of who starts it';
  LpiLevelHighest = 'The highest the user has';
  LpiLevelAdmin = 'Those of an administrator';
  LpiUiAccess = 'Access to the windows of other programs';
  LpiUiAccessDetail = 'For tools that help with using others. Such a ' +
    'program must be signed.';
  LpiLongPaths = 'Paths longer than 260 characters';
  LpiUtf8 = 'UTF-8 in the calls of Windows';
  LpiUtf8Detail = 'The functions of Windows for ANSI text take UTF-8, on ' +
    'Windows 10 1903 and later.';
  LpiManifestName = 'Name in the manifest';
  LpiManifestText = 'Description in the manifest';

  LpiUseVersion = 'Write the version into the program';
  LpiMajor = 'Major version';
  LpiMinor = 'Minor version';
  LpiRevision = 'Revision';
  LpiBuild = 'Build';
  LpiCountBuilds = 'Count the builds';
  LpiCountBuildsDetail = 'Lazarus adds one to Build each time it builds ' +
    'the project.';
  LpiLanguage = 'Language of the texts';
  LpiLanguageDetail = 'The number Windows gives the language, as four ' +
    'hexadecimal digits: 0409 is English, 0804 is Chinese.';
  LpiDescription = 'Description';
  LpiCompany = 'Company';
  LpiProductName = 'Product name';
  LpiProductVersion = 'Product version';
  LpiCopyright = 'Copyright';
  LpiTrademarks = 'Trademarks';
  LpiInternalName = 'Internal name';
  LpiOriginalName = 'Original file name';
  LpiComments = 'Comments';

  LpiTranslate = 'Collect the texts for translation';
  LpiTranslateDetail = 'Building writes the texts of the units into .pot ' +
    'files.';
  LpiTranslateForms = 'Collect the texts of the forms';
  LpiTranslateFolder = 'Folder of the translations';
  LpiTranslateFolderDetail = 'Relative to the project.';

  LpiParameters = 'Parameters';
  LpiParametersDetail = 'What the program gets on its command line.';
  LpiWorkingFolder = 'Working folder';
  LpiWorkingFolderDetail = 'When empty, the folder of the project.';
  LpiHostProgram = 'Program that starts it';
  LpiHostProgramDetail = 'For a library, or a program that runs inside ' +
    'another one.';
  LpiEnvironment = 'Environment variables';
  LpiEnvironmentDetail = 'One NAME=value for each, on top of those of the ' +
    'system.';

  LpiProgramFile = 'Name of the program';
  LpiProgramFileDetail = 'With its folder, relative to the project. When ' +
    'empty, the name of the main unit.';
  LpiConventions = 'Add the ending the system expects';
  LpiConventionsDetail = 'Such as .exe on Windows, or lib before the name ' +
    'of a library.';
  LpiUnitFolders = 'Folders with units';
  LpiUnitFoldersDetail = 'Relative to the project (-Fu).';
  LpiIncludeFolders = 'Folders with include files';
  LpiIncludeFoldersDetail = 'Relative to the project (-Fi).';
  LpiLibraryFolders = 'Folders with libraries';
  LpiLibraryFoldersDetail = 'Relative to the project (-Fl).';
  LpiUnitOutput = 'Folder of the compiled units';
  LpiUnitOutputDetail = 'Relative to the project (-FU).';
  LpiSourceFolders = 'Other folders with sources';
  LpiSourceFoldersDetail = 'Only for navigating in the sources, the ' +
    'compiler does not get them.';

  LpiTargetOs = 'System';
  LpiTargetOsDetail = 'The system the program is built for (-T).';
  LpiTargetCpu = 'Processor';
  LpiTargetCpuDetail = 'The family of processors the program is built for ' +
    '(-P).';
  LpiAsCompiler = 'That of the compiler';
  LpiProcessor = 'Kind of processor';
  LpiProcessorDetail = 'The oldest one the program runs on, such as ' +
    'COREAVX2 (-Cp).';
  LpiWindowed = 'Windowed program';
  LpiWindowedDetail = 'Windows opens no console for it (-WG).';
  LpiKind = 'What is built';
  LpiKindProgram = 'A program';
  LpiKindLibrary = 'A library';

  LpiSyntax = 'Language mode';
  LpiSyntaxDetail = 'For units without a $MODE of their own (-M).';
  LpiAssembler = 'Assembler';
  LpiAssemblerDetail = 'How assembler in the sources is written.';
  LpiAssemblerDefault = 'As the compiler does';
  LpiCOperators = 'Operators like those of C';
  LpiCOperatorsDetail = 'Allows += -= *= and /= (-Sc).';
  LpiAssertions = 'Compile assertions';
  LpiAssertionsDetail = 'Assert checks its condition (-Sa).';
  LpiLabels = 'Allow label and goto';
  LpiLabelsDetail = '(-Sg)';
  LpiAnsiStrings = 'Strings of any length';
  LpiAnsiStringsDetail = 'string means AnsiString (-Sh).';
  LpiInline = 'Allow inline';
  LpiInlineDetail = 'Routines marked inline are compiled in place (-Si).';
  LpiMacros = 'Macros like those of C';
  LpiMacrosDetail = '(-Sm)';
  LpiInitConstructor = 'Constructors must be called init';
  LpiInitConstructorDetail = '(-Ss)';
  LpiTypedAddress = 'The @ operator gives a typed pointer';
  LpiTypedAddressDetail = '(-Sy)';

  LpiIoChecks = 'Check input and output';
  LpiIoChecksDetail = 'A failed file operation raises an error (-Ci).';
  LpiRangeChecks = 'Check ranges';
  LpiRangeChecksDetail = 'An index or value outside its type raises an ' +
    'error (-Cr).';
  LpiOverflowChecks = 'Check overflows';
  LpiOverflowChecksDetail = 'A calculation that leaves its type raises an ' +
    'error (-Co).';
  LpiStackChecks = 'Check the stack';
  LpiStackChecksDetail = 'A recursion without an end raises an error (-Ct).';
  LpiMethodChecks = 'Check calls of methods';
  LpiMethodChecksDetail = 'Calling a method of an object that is gone ' +
    'raises an error (-CR).';
  LpiOptimization = 'Optimization';
  LpiOptimizationDetail = 'A higher level is faster and harder to debug ' +
    '(-O).';
  LpiOptimize0 = '0, none';
  LpiOptimize1 = '1, does not get in the way of debugging';
  LpiOptimize2 = '2, quick ones too';
  LpiOptimize3 = '3, slow ones too';
  LpiOptimize4 = '4, also those that may change the meaning';
  LpiRegisters = 'Keep variables in registers';
  LpiRegistersDetail = '(-OoREGVAR)';
  LpiUncertain = 'Uncertain optimizations';
  LpiUncertainDetail = '(-OoUNCERTAIN)';
  LpiSmaller = 'Small rather than fast';
  LpiSmallerDetail = '(-Os)';
  LpiSmartUnits = 'Units that can be linked in parts';
  LpiSmartUnitsDetail = 'Needed by smart linking (-CX).';
  LpiRelocatable = 'Code that can be moved';
  LpiRelocatableDetail = '(-WR)';
  LpiHeap = 'Heap';
  LpiHeapDetail = 'In bytes, 0 for the size the compiler chooses (-Ch).';
  LpiStack = 'Stack';
  LpiStackDetail = 'In bytes, 0 for the size the compiler chooses (-Cs).';

  LpiDebugInfo = 'Write debug information';
  LpiDebugInfoDetail = 'Breakpoints, stepping and values need it (-g).';
  LpiDebugKind = 'Kind of debug information';
  LpiDebugAuto = 'What suits the system';
  LpiDebugStabs = 'Stabs (-gs)';
  LpiDebugDwarf2 = 'Dwarf 2 (-gw2)';
  LpiDebugDwarf2Set = 'Dwarf 2 with sets (-gw2 -godwarfsets)';
  LpiDebugDwarf3 = 'Dwarf 3 (-gw3)';
  LpiLineInfo = 'Line numbers in backtraces';
  LpiLineInfoDetail = 'An error names the line it came from (-gl).';
  LpiHeapTrace = 'Report memory that is not freed';
  LpiHeapTraceDetail = 'When the program ends (-gh).';
  LpiTrash = 'Fill variables with rubbish';
  LpiTrashDetail = 'Shows where one is used before it gets a value (-gt).';
  LpiValgrind = 'For Valgrind';
  LpiValgrindDetail = '(-gv)';
  LpiGprof = 'For gprof';
  LpiGprofDetail = '(-pg)';
  LpiStrip = 'Take the symbols out of the program';
  LpiStripDetail = 'Makes it smaller, for what you give away (-Xs).';
  LpiSeparate = 'Debug information in a file of its own';
  LpiSeparateDetail = '(-Xg)';
  LpiNoDebugger = 'Run without the debugger';
  LpiNoDebuggerDetail = 'Lazarus starts the program without debugging it.';

  LpiSmartLink = 'Leave out what is not used';
  LpiSmartLinkDetail = 'Smart linking, makes the program smaller (-XX).';
  LpiPassLinker = 'Give the linker options';
  LpiLinkerOptions = 'Options for the linker';
  LpiLinkerOptionsDetail = 'One on each line. Given when it is switched on ' +
    'above (-k).';

  LpiShowWarnings = 'Warnings';
  LpiShowWarningsDetail = '(-vw)';
  LpiShowNotes = 'Notes';
  LpiShowNotesDetail = '(-vn)';
  LpiShowHints = 'Hints';
  LpiShowHintsDetail = '(-vh)';
  LpiShowLines = 'Line numbers while compiling';
  LpiShowLinesDetail = '(-vl)';
  LpiShowUsed = 'Files that are used';
  LpiShowUsedDetail = '(-vu)';
  LpiShowTried = 'Files that are looked for';
  LpiShowTriedDetail = '(-vt)';
  LpiShowConditionals = 'Conditionals';
  LpiShowConditionalsDetail = '(-vc)';
  LpiShowEverything = 'Everything';
  LpiShowEverythingDetail = '(-va)';
  LpiShowUnusedInMain = 'Unused units of the program file';
  LpiShowSender = 'Unused parameters called Sender';
  LpiHidden = 'Messages left out';
  LpiHiddenDetail = 'The numbers of the messages, such as 5024 for an ' +
    'unused parameter (-vm).';
  LpiStopAfter = 'Stop after this many errors';
  LpiStopAfterDetail = '(-Se)';

  LpiCustom = 'Own options';
  LpiCustomDetail = 'Given to the compiler as they stand, one on each ' +
    'line, such as -dDEBUG for a define.';
  LpiNoConfigFile = 'Ignore fpc.cfg';
  LpiNoConfigFileDetail = '(-n)';
  LpiOwnConfigFile = 'Use another configuration file';
  LpiOwnConfigPath = 'The other configuration file';
  LpiOwnConfigPathDetail = 'Relative to the project (@).';

  LpiBefore = 'Command before building';
  LpiBeforeDetail = 'Runs in the folder of the project. A failure stops ' +
    'the build.';
  LpiBeforeCompile = 'Before compiling';
  LpiBeforeBuild = 'Before building everything again';
  LpiBeforeRun = 'Before a build for running';
  LpiAfter = 'Command after building';
  LpiAfterDetail = 'Runs in the folder of the project when the build went ' +
    'well.';
  LpiAfterCompile = 'After compiling';
  LpiAfterBuild = 'After building everything again';
  LpiAfterRun = 'After a build for running';
  LpiCompilerProgram = 'Compiler';
  LpiCompilerProgramDetail = 'The program of the compiler. ' +
    '$(CompPath) is the one of Lazarus.';

  LpiSession = 'Where the session is kept';
  LpiSessionDetail = 'Open files, places and windows of Lazarus. TyFPCode ' +
    'keeps its own elsewhere.';
  LpiSessionInProject = 'In the project file';
  LpiSessionBeside = 'In a file beside it';
  LpiSessionInLazarus = 'With the settings of Lazarus';
  LpiSessionNowhere = 'Nowhere';
  LpiRunnable = 'The project can be run';
  LpiMainIsPascal = 'The main unit is Pascal';
  LpiMainUses = 'The main unit uses every unit of the project';
  LpiMainForms = 'The main unit creates the forms';
  LpiMainTitle = 'The main unit sets the title';
  LpiMainScaled = 'The main unit sets the scaling';
  LpiAlwaysBuild = 'Build even when nothing changed';
  LpiDesignPackages = 'Use packages that are only for designing';
  LpiLrsInOutput = 'Resource files go to the output folder';

implementation

uses
  SysUtils;

const
  General = 'ProjectOptions/General/';
  Manifest = General + 'XPManifest/';
  Flags = General + 'Flags/';
  Version = 'ProjectOptions/VersionInfo/';
  VersionText = Version + 'StringTable/';
  Syntax = AnyMode + 'Parsing/SyntaxOptions/';
  Code = AnyMode + 'CodeGeneration/';
  Checks = Code + 'Checks/';
  Debugging = AnyMode + 'Linking/Debugging/';
  Linker = AnyMode + 'Linking/Options/';
  Other = AnyMode + 'Other/';
  Verbosity = Other + 'Verbosity/';
  ConfigFile = Other + 'ConfigFile/';
  Biggest = MaxInt;

procedure DescribeApplication(ABook: TTyOptionBook);
begin
  ABook.Page(PageApplication, LpiApplicationPage, 'app-window');
  ABook.Text(OptTitle, LpiTitle, LpiTitleDetail, '');
  ABook.FileName(OptIcon, LpiIcon, LpiIconDetail, LpiIconFilter);
  ABook.Switch(OptScaled, LpiScaled, LpiScaledDetail, False);
  ABook.Switch(OptManifest, LpiManifest, LpiManifestDetail, False);
  ABook.Choice(OptDpiAware, LpiDpi, LpiDpiDetail, 'False', ['False',
    'True', 'Per-monitor', 'True/PM', 'True/PM_V2'], [LpiDpiNone,
    LpiDpiSystem, LpiDpiMonitor, LpiDpiMonitorOld, LpiDpiMonitorV2]);
  ABook.Choice(Manifest + 'ExecutionLevel/Value', LpiLevel, LpiLevelDetail,
    'asInvoker', ['asInvoker', 'highestAvailable', 'requireAdministrator'],
    [LpiLevelInvoker, LpiLevelHighest, LpiLevelAdmin]);
  ABook.Switch(Manifest + 'UIAccess/Value', LpiUiAccess, LpiUiAccessDetail,
    False);
  ABook.Switch(Manifest + 'LongPathAware/Value', LpiLongPaths, '', False);
  ABook.Switch(Manifest + 'AnsiUTF8/Value', LpiUtf8, LpiUtf8Detail, False);
  ABook.Text(Manifest + 'TextName/Value', LpiManifestName, '',
    'CompanyName.ProductName.AppName');
  ABook.Text(Manifest + 'TextDesc/Value', LpiManifestText, '',
    'Your application description.');
end;

procedure DescribeVersion(ABook: TTyOptionBook);
begin
  ABook.Page(PageVersion, LpiVersionPage, 'tag');
  ABook.Switch(OptUseVersion, LpiUseVersion, '', False);
  ABook.Number(OptMajor, LpiMajor, '', 0, 0, 65535);
  ABook.Number(Version + 'MinorVersionNr/Value', LpiMinor, '', 0, 0, 65535);
  ABook.Number(Version + 'RevisionNr/Value', LpiRevision, '', 0, 0, 65535);
  ABook.Number(Version + 'BuildNr/Value', LpiBuild, '', 0, 0, 65535);
  ABook.Switch(Version + 'AutoIncrementBuild/Value', LpiCountBuilds,
    LpiCountBuildsDetail, False);
  ABook.Text(Version + 'Language/Value', LpiLanguage, LpiLanguageDetail,
    '0409');
  ABook.Text(VersionText + 'FileDescription', LpiDescription, '', '');
  ABook.Text(OptCompany, LpiCompany, '', '');
  ABook.Text(VersionText + 'ProductName', LpiProductName, '', '');
  ABook.Text(VersionText + 'ProductVersion', LpiProductVersion, '', '');
  ABook.Text(VersionText + 'LegalCopyright', LpiCopyright, '', '');
  ABook.Text(VersionText + 'LegalTrademarks', LpiTrademarks, '', '');
  ABook.Text(VersionText + 'InternalName', LpiInternalName, '', '');
  ABook.Text(VersionText + 'OriginalFilename', LpiOriginalName, '', '');
  ABook.Text(VersionText + 'Comments', LpiComments, '', '');
end;

procedure DescribeTranslation(ABook: TTyOptionBook);
begin
  ABook.Page(PageTranslation, LpiTranslationPage, 'languages');
  ABook.Switch('ProjectOptions/i18n/EnableI18N/Value', LpiTranslate,
    LpiTranslateDetail, False);
  ABook.Switch('ProjectOptions/i18n/EnableI18N/LFM', LpiTranslateForms, '',
    True);
  ABook.Path('ProjectOptions/i18n/OutDir/Value', LpiTranslateFolder,
    LpiTranslateFolderDetail, '');
end;

procedure DescribeRun(ABook: TTyOptionBook);
begin
  ABook.Page(PageRun, LpiRunPage, 'play');
  ABook.Text(OptParameters, LpiParameters, LpiParametersDetail, '');
  ABook.Path(OptWorkingFolder, LpiWorkingFolder, LpiWorkingFolderDetail,
    '');
  ABook.Text(OptHostProgram, LpiHostProgram, LpiHostProgramDetail, '');
  ABook.List(OptEnvironment, LpiEnvironment, LpiEnvironmentDetail);
end;

procedure DescribePackageTranslation(ABook: TTyOptionBook);
begin
  ABook.Page(PageTranslation, LpiTranslationPage, 'languages');
  ABook.Switch('Package/i18n/EnableI18N/Value', LpiTranslate,
    LpiTranslateDetail, False);
  ABook.Switch('Package/i18n/EnableI18NForLFM/Value', LpiTranslateForms,
    '', False);
  ABook.Path('Package/i18n/OutDir/Value', LpiTranslateFolder,
    LpiTranslateFolderDetail, '');
end;

procedure DescribeFolders(ABook: TTyOptionBook);
begin
  ABook.PathList(OptUnitFolders, LpiUnitFolders, LpiUnitFoldersDetail);
  ABook.PathList(OptIncludeFolders, LpiIncludeFolders,
    LpiIncludeFoldersDetail);
  ABook.PathList(AnyMode + 'SearchPaths/Libraries/Value',
    LpiLibraryFolders, LpiLibraryFoldersDetail);
  ABook.Path(OptUnitOutput, LpiUnitOutput, LpiUnitOutputDetail, '');
  ABook.PathList(AnyMode + 'SearchPaths/SrcPath/Value', LpiSourceFolders,
    LpiSourceFoldersDetail);
end;

procedure DescribePaths(ABook: TTyOptionBook);
begin
  ABook.Page(PagePaths, LpiPathsPage, 'folder-tree');
  ABook.Text(OptProgramFile, LpiProgramFile, LpiProgramFileDetail, '');
  ABook.Switch(AnyMode + 'Target/Filename/ApplyConventions',
    LpiConventions, LpiConventionsDetail, True);
  DescribeFolders(ABook);
end;

procedure DescribeTarget(ABook: TTyOptionBook);
begin
  ABook.Page(PageTarget, LpiTargetPage, 'cpu');
  ABook.Choice(OptTargetOS, LpiTargetOs, LpiTargetOsDetail, '', ['',
    'win64', 'win32', 'linux', 'darwin', 'freebsd', 'openbsd', 'netbsd',
    'android', 'ios', 'wince', 'embedded'], [LpiAsCompiler, 'Windows 64',
    'Windows 32', 'Linux', 'macOS', 'FreeBSD', 'OpenBSD', 'NetBSD',
    'Android', 'iOS', 'Windows CE', 'Embedded']);
  ABook.Choice(Code + 'TargetCPU/Value', LpiTargetCpu, LpiTargetCpuDetail,
    '', ['', 'x86_64', 'i386', 'aarch64', 'arm', 'powerpc64', 'powerpc',
    'riscv64', 'riscv32', 'sparc64', 'mips', 'mipsel', 'loongarch64'],
    [LpiAsCompiler, 'x86_64', 'i386', 'aarch64', 'arm', 'powerpc64',
    'powerpc', 'riscv64', 'riscv32', 'sparc64', 'mips', 'mipsel',
    'loongarch64']);
  ABook.Choice(Linker + 'ExecutableType/Value', LpiKind, '', 'Program',
    ['Program', 'Library'], [LpiKindProgram, LpiKindLibrary]);
  ABook.Text(Code + 'TargetProcessor/Value', LpiProcessor,
    LpiProcessorDetail, '');
  ABook.Switch(Linker + 'Win32/GraphicApplication/Value', LpiWindowed,
    LpiWindowedDetail, False);
end;

procedure DescribeParsing(ABook: TTyOptionBook);
begin
  ABook.Page(PageParsing, LpiParsingPage, 'braces');
  ABook.Choice(OptSyntaxMode, LpiSyntax, LpiSyntaxDetail, 'ObjFPC',
    ['ObjFPC', 'Delphi', 'DelphiUnicode', 'FPC', 'TP', 'MacPas', 'ISO',
    'ExtendedPascal'], ['Object Pascal (ObjFPC)', 'Delphi',
    'Delphi with UnicodeString', 'Free Pascal', 'Turbo Pascal', 'Mac Pascal',
    'ISO 7185', 'ISO 10206']);
  ABook.Choice(AnyMode + 'Parsing/Style/Value', LpiAssembler,
    LpiAssemblerDetail, '0', ['0', '1', '2'], [LpiAssemblerDefault,
    'Intel (-Rintel)', 'AT&T (-Ratt)']);
  ABook.Switch(Syntax + 'CStyleOperator/Value', LpiCOperators,
    LpiCOperatorsDetail, True);
  ABook.Switch(Syntax + 'IncludeAssertionCode/Value', LpiAssertions,
    LpiAssertionsDetail, False);
  ABook.Switch(Syntax + 'AllowLabel/Value', LpiLabels, LpiLabelsDetail,
    True);
  ABook.Switch(Syntax + 'UseAnsiStrings/Value', LpiAnsiStrings,
    LpiAnsiStringsDetail, True);
  ABook.Switch(Syntax + 'CPPInline/Value', LpiInline, LpiInlineDetail,
    True);
  ABook.Switch(Syntax + 'CStyleMacros/Value', LpiMacros, LpiMacrosDetail,
    False);
  ABook.Switch(Syntax + 'InitConstructor/Value', LpiInitConstructor,
    LpiInitConstructorDetail, False);
  ABook.Switch(Syntax + 'TypedAddress/Value', LpiTypedAddress,
    LpiTypedAddressDetail, False);
end;

procedure DescribeCode(ABook: TTyOptionBook);
begin
  ABook.Page(PageCode, LpiCodePage, 'binary');
  ABook.Choice(OptOptimization, LpiOptimization, LpiOptimizationDetail,
    '1', ['0', '1', '2', '3', '4'], [LpiOptimize0, LpiOptimize1,
    LpiOptimize2, LpiOptimize3, LpiOptimize4]);
  ABook.Switch(Checks + 'IOChecks/Value', LpiIoChecks, LpiIoChecksDetail,
    False);
  ABook.Switch(OptRangeChecks, LpiRangeChecks, LpiRangeChecksDetail, False);
  ABook.Switch(Checks + 'OverflowChecks/Value', LpiOverflowChecks,
    LpiOverflowChecksDetail, False);
  ABook.Switch(Checks + 'StackChecks/Value', LpiStackChecks,
    LpiStackChecksDetail, False);
  ABook.Switch(Code + 'VerifyObjMethodCallValidity/Value', LpiMethodChecks,
    LpiMethodChecksDetail, False);
  ABook.Switch(Code + 'Optimizations/VariablesInRegisters/Value',
    LpiRegisters, LpiRegistersDetail, False);
  ABook.Switch(Code + 'Optimizations/UncertainOptimizations/Value',
    LpiUncertain, LpiUncertainDetail, False);
  ABook.Switch(Code + 'SmallerCode/Value', LpiSmaller, LpiSmallerDetail,
    False);
  ABook.Switch(Code + 'SmartLinkUnit/Value', LpiSmartUnits,
    LpiSmartUnitsDetail, False);
  ABook.Switch(Code + 'RelocatableUnit/Value', LpiRelocatable,
    LpiRelocatableDetail, False);
  ABook.Number(Code + 'HeapSize/Value', LpiHeap, LpiHeapDetail, 0, 0,
    Biggest);
  ABook.Number(Code + 'StackSize/Value', LpiStack, LpiStackDetail, 0, 0,
    Biggest);
end;

procedure DescribeDebugging(ABook: TTyOptionBook);
begin
  ABook.Page(PageDebugging, LpiDebuggingPage, 'bug');
  ABook.Choice(Debugging + 'DebugInfoType/Value', LpiDebugKind, '',
    'dsAuto', ['dsAuto', 'dsStabs', 'dsDwarf2', 'dsDwarf2Set', 'dsDwarf3'],
    [LpiDebugAuto, LpiDebugStabs, LpiDebugDwarf2, LpiDebugDwarf2Set,
    LpiDebugDwarf3]);
  ABook.Switch(OptDebugInfo, LpiDebugInfo, LpiDebugInfoDetail, True);
  ABook.Switch(Debugging + 'UseLineInfoUnit/Value', LpiLineInfo,
    LpiLineInfoDetail, True);
  ABook.Switch(Debugging + 'UseHeaptrc/Value', LpiHeapTrace,
    LpiHeapTraceDetail, False);
  ABook.Switch(Debugging + 'TrashVariables/Value', LpiTrash, LpiTrashDetail,
    False);
  ABook.Switch(Debugging + 'UseValgrind/Value', LpiValgrind,
    LpiValgrindDetail, False);
  ABook.Switch(Debugging + 'GenGProfCode/Value', LpiGprof, LpiGprofDetail,
    False);
  ABook.Switch(Debugging + 'StripSymbols/Value', LpiStrip, LpiStripDetail,
    False);
  ABook.Switch(Debugging + 'UseExternalDbgSyms/Value', LpiSeparate,
    LpiSeparateDetail, False);
  ABook.Switch(Debugging + 'RunWithoutDebug/Value', LpiNoDebugger,
    LpiNoDebuggerDetail, False);
end;

procedure DescribeLinking(ABook: TTyOptionBook);
begin
  ABook.Page(PageLinking, LpiLinkingPage, 'link');
  ABook.Switch(AnyMode + 'Linking/LinkSmart/Value', LpiSmartLink,
    LpiSmartLinkDetail, False);
  ABook.Switch(Linker + 'PassLinkerOptions/Value', LpiPassLinker, '',
    False);
  ABook.List(Linker + 'LinkerOptions/Value', LpiLinkerOptions,
    LpiLinkerOptionsDetail);
end;

procedure DescribeMessages(ABook: TTyOptionBook);
begin
  ABook.Page(PageMessages, LpiMessagesPage, 'message-square-text');
  ABook.Switch(Verbosity + 'ShowWarn/Value', LpiShowWarnings,
    LpiShowWarningsDetail, True);
  ABook.Switch(Verbosity + 'ShowNotes/Value', LpiShowNotes,
    LpiShowNotesDetail, True);
  ABook.Switch(Verbosity + 'ShowHints/Value', LpiShowHints,
    LpiShowHintsDetail, True);
  ABook.Switch(Verbosity + 'ShowHintsForUnusedUnitsInMainSrc/Value',
    LpiShowUnusedInMain, '', False);
  ABook.Switch(Verbosity + 'ShowHintsForSenderNotUsed/Value',
    LpiShowSender, '', False);
  ABook.Switch(Verbosity + 'ShowLineNum/Value', LpiShowLines,
    LpiShowLinesDetail, False);
  ABook.Switch(Verbosity + 'ShowUsedFiles/Value', LpiShowUsed,
    LpiShowUsedDetail, False);
  ABook.Switch(Verbosity + 'ShowTriedFiles/Value', LpiShowTried,
    LpiShowTriedDetail, False);
  ABook.Switch(Verbosity + 'ShowCond/Value', LpiShowConditionals,
    LpiShowConditionalsDetail, False);
  ABook.Switch(Verbosity + 'ShowAll/Value', LpiShowEverything,
    LpiShowEverythingDetail, False);
  ABook.Number(ConfigFile + 'StopAfterErrCount/Value', LpiStopAfter,
    LpiStopAfterDetail, 1, 1, 9999);
  ABook.List(OptHiddenMessages, LpiHidden, LpiHiddenDetail);
end;

procedure DescribeCustom(ABook: TTyOptionBook);
begin
  ABook.Page(PageCustom, LpiCustomPage, 'terminal');
  ABook.List(OptCustom, LpiCustom, LpiCustomDetail);
  ABook.Switch(ConfigFile + 'DontUseConfigFile/Value', LpiNoConfigFile,
    LpiNoConfigFileDetail, False);
  ABook.Switch(ConfigFile + 'CustomConfigFile/Value', LpiOwnConfigFile, '',
    False);
  ABook.Text(ConfigFile + 'ConfigFilePath/Value', LpiOwnConfigPath,
    LpiOwnConfigPathDetail, 'extrafpc.cfg');
  ABook.Text(Other + 'CompilerPath/Value', LpiCompilerProgram,
    LpiCompilerProgramDetail, '$(CompPath)');
end;

procedure DescribeCommands(ABook: TTyOptionBook);

  procedure Reasons(const APart, ACompile, ABuild, ARun: string);
  begin
    ABook.Switch(APart + 'CompileReasons/Compile', ACompile, '', True);
    ABook.Switch(APart + 'CompileReasons/Build', ABuild, '', True);
    ABook.Switch(APart + 'CompileReasons/Run', ARun, '', True);
  end;

begin
  ABook.Page(PageCommands, LpiCommandsPage, 'square-chevron-right');
  ABook.Text(OptCommandBefore, LpiBefore, LpiBeforeDetail, '');
  Reasons(Other + 'ExecuteBefore/', LpiBeforeCompile, LpiBeforeBuild,
    LpiBeforeRun);
  ABook.Text(Other + 'ExecuteAfter/Command/Value', LpiAfter, LpiAfterDetail,
    '');
  Reasons(Other + 'ExecuteAfter/', LpiAfterCompile, LpiAfterBuild,
    LpiAfterRun);
end;

procedure DescribeProjectFile(ABook: TTyOptionBook);
begin
  ABook.Page(PageProjectFile, LpiProjectFilePage, 'file-cog');
  ABook.Choice(OptSession, LpiSession, LpiSessionDetail, 'InProjectInfo',
    ['InProjectInfo', 'InProjectDir', 'InIDEConfig', 'None'],
    [LpiSessionInProject, LpiSessionBeside, LpiSessionInLazarus,
    LpiSessionNowhere]);
  ABook.Switch(Flags + 'Runnable/Value', LpiRunnable, '', True);
  ABook.Switch(Flags + 'AlwaysBuild/Value', LpiAlwaysBuild, '', False);
  ABook.Switch(Flags + 'MainUnitIsPascalSource/Value', LpiMainIsPascal, '',
    True);
  ABook.Switch(Flags + 'MainUnitHasUsesSectionForAllUnits/Value',
    LpiMainUses, '', True);
  ABook.Switch(Flags + 'MainUnitHasCreateFormStatements/Value',
    LpiMainForms, '', True);
  ABook.Switch(Flags + 'MainUnitHasTitleStatement/Value', LpiMainTitle, '',
    True);
  ABook.Switch(Flags + 'MainUnitHasScaledStatement/Value', LpiMainScaled,
    '', True);
  ABook.Switch(Flags + 'UseDesignTimePackages/Value', LpiDesignPackages, '',
    False);
  ABook.Switch(Flags + 'LRSInOutputDirectory/Value', LpiLrsInOutput, '',
    True);
end;

procedure DescribePackageCompiler(ABook: TTyOptionBook);
begin
  ABook.Page(PagePaths, LpiPathsPage, 'folder-tree');
  DescribeFolders(ABook);
  DescribeParsing(ABook);
  DescribeCode(ABook);
  DescribeDebugging(ABook);
  DescribeMessages(ABook);
  DescribeCustom(ABook);
  DescribeCommands(ABook);
end;

procedure DescribeLpiOptions(ABook: TTyOptionBook);
begin
  DescribeApplication(ABook);
  ABook.Page(PageForms, LpiFormsPage, 'layout-list');
  DescribeVersion(ABook);
  DescribeTranslation(ABook);
  ABook.Page(PagePackages, LpiPackagesPage, 'package');
  DescribeRun(ABook);
  DescribePaths(ABook);
  DescribeTarget(ABook);
  DescribeParsing(ABook);
  DescribeCode(ABook);
  DescribeDebugging(ABook);
  DescribeLinking(ABook);
  DescribeMessages(ABook);
  DescribeCustom(ABook);
  DescribeCommands(ABook);
  DescribeProjectFile(ABook);
end;

end.
