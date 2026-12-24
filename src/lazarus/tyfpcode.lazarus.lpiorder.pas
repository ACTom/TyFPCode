unit tyfpcode.lazarus.lpiorder;

{$mode objfpc}{$H+}

interface

const
  OrderUnknown = -1;

function OrderAmong(const AParent, AName: string): Integer;

implementation

uses
  SysUtils;

type
  TTyChildOrder = record
    Parent: string;
    Children: string;
  end;

const
  ModeOptions = 'ProjectOptions/BuildModes/#/CompilerOptions';
  RootOptions = 'CompilerOptions';
  LegacyRun = 'ProjectOptions/RunParams/local';
  ModeRun = 'ProjectOptions/RunParams/Modes/#/local';

  PackageCompiler = 'Package/CompilerOptions';

  ChildOrders: array[0..33] of TTyChildOrder = (
    (Parent: ''; Children: 'ProjectOptions CompilerOptions Debugging'),
    (Parent: 'ProjectOptions'; Children: 'Version PathDelim General LazDoc ' +
      'i18n VersionInfo CustomData MacroValues BuildModes PublishOptions ' +
      'RunParams RequiredPackages Units OtherDefines JumpHistory'),
    (Parent: 'ProjectOptions/General'; Children: 'Flags SessionStorage ' +
      'MainUnit AutoCreateForms Title Scaled UseAppBundle NSPrincipalClass ' +
      'ResourceType UseXPManifest XPManifest Icon Resources'),
    (Parent: 'ProjectOptions/General/Flags'; Children: 'SaveClosedFiles ' +
      'SaveOnlyProjectUnits MainUnitIsPascalSource ' +
      'MainUnitHasUsesSectionForAllUnits MainUnitHasCreateFormStatements ' +
      'MainUnitHasTitleStatement MainUnitHasScaledStatement Runnable ' +
      'AlwaysBuild UseDesignTimePackages LRSInOutputDirectory ' +
      'UseDefaultCompilerOptions SaveJumpHistory SaveFoldState ' +
      'CompatibilityMode'),
    (Parent: 'ProjectOptions/General/XPManifest'; Children: 'DpiAware ' +
      'ExecutionLevel UIAccess LongPathAware AnsiUTF8 TextName TextDesc'),
    (Parent: 'ProjectOptions/i18n'; Children: 'EnableI18N OutDir ' +
      'ExcludedIdentifiers ExcludedOriginals'),
    (Parent: 'ProjectOptions/VersionInfo'; Children: 'UseVersionInfo ' +
      'AutoIncrementBuild MajorVersionNr MinorVersionNr RevisionNr BuildNr ' +
      'Language CharSet Attributes StringTable'),
    (Parent: 'ProjectOptions/RunParams'; Children: 'local environment ' +
      'FormatVersion Modes'),
    (Parent: 'ProjectOptions/RunParams/Modes/#'; Children: 'local ' +
      'environment'),
    (Parent: ModeRun; Children: 'HostApplicationFilename ' +
      'CommandLineParams LaunchingApplication WorkingDirectory Display ' +
      'UseConsoleWinPos UseConsoleWinSize UseConsoleWinBuffer ' +
      'ConsoleWinPos ConsoleWinSize ConsoleWinBuffer RedirectStdIn ' +
      'RedirectStdOut RedirectStdErr FileNameStdIn FileNameStdOut ' +
      'FileNameStdErr'),
    (Parent: 'ProjectOptions/RunParams/Modes/#/environment'; Children:
      'UserOverrides IncludeSystemVariables'),
    (Parent: 'ProjectOptions/RunParams/environment'; Children:
      'UserOverrides IncludeSystemVariables'),
    (Parent: 'ProjectOptions/RequiredPackages/#'; Children: 'PackageName ' +
      'MaxVersion MinVersion DefaultFilename'),
    (Parent: 'ProjectOptions/BuildModes/#'; Children: 'MacroValues ' +
      'CompilerOptions'),
    (Parent: RootOptions; Children: 'Version PathDelim Target SearchPaths ' +
      'Conditionals BuildMacros Parsing CodeGeneration Linking Other ' +
      'CompileReasons'),
    (Parent: RootOptions + '/Target'; Children: 'FileExt Filename'),
    (Parent: RootOptions + '/SearchPaths'; Children: 'IncludeFiles ' +
      'Libraries OtherUnitFiles UnitOutputDirectory ObjectPath SrcPath'),
    (Parent: RootOptions + '/Parsing'; Children: 'Style SyntaxOptions'),
    (Parent: RootOptions + '/Parsing/SyntaxOptions'; Children:
      'SyntaxMode CStyleOperator IncludeAssertionCode AllowLabel ' +
      'UseAnsiStrings CPPInline CStyleMacros InitConstructor TypedAddress'),
    (Parent: RootOptions + '/CodeGeneration'; Children: 'SmartLinkUnit ' +
      'RelocatableUnit Checks EmulateFloatingPointOpCodes HeapSize ' +
      'StackSize VerifyObjMethodCallValidity TargetProcessor TargetCPU ' +
      'TargetOS Subtarget Optimizations SmallerCode'),
    (Parent: RootOptions + '/CodeGeneration/Checks'; Children: 'IOChecks ' +
      'RangeChecks OverflowChecks StackChecks'),
    (Parent: RootOptions + '/CodeGeneration/Optimizations'; Children:
      'OptimizationLevel VariablesInRegisters UncertainOptimizations'),
    (Parent: RootOptions + '/Linking'; Children: 'Debugging LinkSmart ' +
      'Options'),
    (Parent: RootOptions + '/Linking/Debugging'; Children:
      'GenerateDebugInfo RunWithoutDebug DebugInfoType UseLineInfoUnit ' +
      'UseHeaptrc TrashVariables UseValgrind GenGProfCode StripSymbols ' +
      'UseExternalDbgSyms'),
    (Parent: RootOptions + '/Linking/Options'; Children:
      'PassLinkerOptions LinkerOptions Win32 ExecutableType'),
    (Parent: RootOptions + '/Other'; Children: 'Verbosity WriteFPCLogo ' +
      'ConfigFile CompilerMessages CustomOptions OtherDefines ' +
      'CompilerPath ExecuteBefore ExecuteAfter CreateMakefileOnBuild'),
    (Parent: RootOptions + '/Other/Verbosity'; Children: 'ShowWarn ' +
      'ShowNotes ShowHints ShowLineNum ShowAll ShowDebugInfo ' +
      'ShowUsedFiles ShowTriedFiles ShowCompProc ShowCond ShowExecInfo ' +
      'ShowHintsForUnusedUnitsInMainSrc ShowHintsForSenderNotUsed'),
    (Parent: RootOptions + '/Other/ConfigFile'; Children:
      'StopAfterErrCount DontUseConfigFile WriteConfigFile ' +
      'WriteConfigFilePath CustomConfigFile ConfigFilePath ' +
      'UseCommentsInCustomOptions'),
    (Parent: RootOptions + '/Other/CompilerMessages'; Children:
      'IgnoredMessages NonIgnoredMessages'),
    (Parent: RootOptions + '/Other/ExecuteBefore'; Children: 'Command ' +
      'Parsers CompileReasons'),
    (Parent: RootOptions + '/Other/ExecuteAfter'; Children: 'Command ' +
      'Parsers CompileReasons'),
    (Parent: 'Package'; Children: 'PathDelim Name Type BuildMethod ' +
      'AddToProjectUsesSection Author AutoUpdate CompilerOptions ' +
      'Description License Version Files AutoIncrementVersionOnBuild ' +
      'CompatibilityMode IconFile OutputStateFile LazDoc i18n ' +
      'RequiredPkgs UsageOptions PublishOptions Provides CustomOptions'),
    (Parent: 'Package/Files/#'; Children: 'Filename Type HasRegisterProc ' +
      'AddToUsesPkgSection DisableI18NForLFM UnitName ResourceBaseClass ' +
      'ResourceBaseClassname CustomOptions'),
    (Parent: 'Package/i18n'; Children: 'EnableI18N OutDir ' +
      'EnableI18NForLFM')
  );

function OrderAmong(const AParent, AName: string): Integer;
var
  Index: Integer;
  Names: TStringArray;
  Parent: string;
begin
  Parent := AParent;
  if Copy(Parent, 1, Length(ModeOptions)) = ModeOptions then
    Parent := RootOptions + Copy(Parent, Length(ModeOptions) + 1,
      Length(Parent))
  else if Copy(Parent, 1, Length(PackageCompiler)) = PackageCompiler then
    Parent := RootOptions + Copy(Parent, Length(PackageCompiler) + 1,
      Length(Parent))
  else if Parent = LegacyRun then
    Parent := ModeRun;
  for Index := 0 to High(ChildOrders) do
    if ChildOrders[Index].Parent = Parent then
    begin
      Names := ChildOrders[Index].Children.Split([' ']);
      for Result := 0 to High(Names) do
        if Names[Result] = AName then
          Exit;
    end;
  Result := OrderUnknown;
end;

end.
