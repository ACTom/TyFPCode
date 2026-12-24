unit test_lpioptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.options,
  tyfpcode.lazarus.lpioptions;

type
  TLpiOptionTests = class(TTestCase)
  private
    FOptions: TTyLpiOptions;
    FStore: ITyOptionStore;
    procedure Load(const AText: string);
    procedure Put(const AId, AValue: string);
  protected
    procedure TearDown; override;
  published
    procedure EveryOptionHasATitleAndAValidDefault;
    procedure EveryOptionIsWrittenAndTakenOutAgain;
    procedure AnOptionOfTheProjectIsKept;
    procedure AllModesAreChangedTogether;
    procedure OneModeIsChangedAlone;
    procedure AValueThatDiffersIsNamed;
    procedure AListKeepsWhatOnlyOneModeHas;
    procedure ChangingItBackIsNoChange;
    procedure ARefusedValueChangesNothing;
    procedure PathsAreWrittenRelativeAndWithTheDelimiterOfTheFile;
    procedure AModeIsAddedAsACopy;
    procedure TheFirstModeGetsCompany;
    procedure AModeIsRenamedEverywhere;
    procedure TheNextModeTakesThePlaceOfTheFirst;
    procedure TheLastModeStays;
    procedure RunParametersAreKeptInAMode;
    procedure OldRunParametersAreFound;
    procedure EnvironmentVariablesAreListed;
    procedure HiddenMessagesAreNumbers;
    procedure PackagesComeAndGo;
    procedure ChangesAreAppliedToTheFileAsItIsNow;
    procedure AValueLazarusInventedIsOffered;
    procedure WhatOnlyLazarusEditsIsCounted;
    procedure RemovingAModeKeepsTheOverridesOfACountedList;
    procedure OverridesOfTheSessionAreNoModes;
    procedure OnlyNumbersHideMessages;
    procedure AModeWithoutOptionsGetsTheirVersion;
    procedure ACopiedModeKeepsItsLines;
    procedure OldFilesAreReadAsLazarusReadsThem;
    procedure WhatOldFilesKeepOtherwiseIsRefused;
  end;

implementation

uses
  tyfpcode.lazarus.lpibook, tyfpcode.lazarus.lpitext;

const
  OneMode =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10 +
    '    <General>'#10 +
    '      <Title Value="demo"/>'#10 +
    '    </General>'#10 +
    '    <RequiredPackages>'#10 +
    '      <Item>'#10 +
    '        <PackageName Value="LCL"/>'#10 +
    '      </Item>'#10 +
    '    </RequiredPackages>'#10 +
    '    <Units>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="demo.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '      </Unit>'#10 +
    '    </Units>'#10 +
    '  </ProjectOptions>'#10 +
    '  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10 +
    '    <PathDelim Value="\"/>'#10 +
    '    <Other>'#10 +
    '      <CustomOptions Value="-dBASE"/>'#10 +
    '    </Other>'#10 +
    '  </CompilerOptions>'#10 +
    '</CONFIG>'#10;

  Modes =
    '    <BuildModes>'#10 +
    '      <Item Name="Default" Default="True"/>'#10 +
    '      <Item Name="Debug">'#10 +
    '        <CompilerOptions>'#10 +
    '          <Version Value="11"/>'#10 +
    '          <PathDelim Value="\"/>'#10 +
    '          <CodeGeneration>'#10 +
    '            <Checks>'#10 +
    '              <RangeChecks Value="True"/>'#10 +
    '            </Checks>'#10 +
    '          </CodeGeneration>'#10 +
    '          <Other>'#10 +
    '            <CustomOptions Value="-dBASE'#10'-dDEBUG"/>'#10 +
    '          </Other>'#10 +
    '        </CompilerOptions>'#10 +
    '      </Item>'#10 +
    '      <SharedMatrixOptions Count="1">'#10 +
    '        <Item1 ID="1" Modes="Default,Debug" Value="-gl"/>'#10 +
    '      </SharedMatrixOptions>'#10 +
    '    </BuildModes>'#10;

{$IFDEF WINDOWS}
  ProjectFolder = 'C:\work\demo\';
{$ELSE}
  ProjectFolder = '/work/demo/';
{$ENDIF}

function TwoModes: string;
begin
  Result := StringReplace(OneMode, '    <RequiredPackages>', Modes +
    '    <RequiredPackages>', []);
end;

procedure TLpiOptionTests.Load(const AText: string);
begin
  FStore := nil;
  FOptions := TTyLpiOptions.Create(AText, ProjectFolder);
  FStore := FOptions;
end;

procedure TLpiOptionTests.TearDown;
begin
  FStore := nil;
  inherited TearDown;
end;

procedure TLpiOptionTests.Put(const AId, AValue: string);
var
  Reason: string;
begin
  AssertTrue(AId + ' takes ' + AValue + ': ' + Reason,
    FOptions.SetValue(AId, AValue, Reason));
end;

procedure TLpiOptionTests.EveryOptionHasATitleAndAValidDefault;
var
  Ids: TStringList;
  Option: TTyOption;
  Page: TTyOptionPage;
  Pages, Reason: string;
begin
  Load(OneMode);
  Pages := '';
  for Page in FStore.Pages do
    Pages := Pages + Page.Id + ';';
  Ids := TStringList.Create;
  try
    for Option in FStore.Options do
    begin
      AssertTrue(Option.Id + ' has a title', Option.Title <> '');
      AssertTrue(Option.Id + ' is on a page',
        Pos(Option.Page + ';', Pages) > 0);
      AssertTrue(Option.Id + ': ' + Reason,
        CheckOption(Option, Option.Default, Reason));
      AssertEquals(Option.Id + ' is new', -1, Ids.IndexOf(Option.Id));
      Ids.Add(Option.Id);
    end;
    AssertTrue('there are many', Ids.Count > 100);
  finally
    Ids.Free;
  end;
end;

procedure TLpiOptionTests.EveryOptionIsWrittenAndTakenOutAgain;
var
  Fresh: TTyLpiOptions;
  Option: TTyOption;
  Other: string;
begin
  Load(TwoModes);
  FOptions.Mode := 'Debug';
  for Option in FStore.Options do
  begin
    if not FStore.IsDefault(Option.Id) or (Option.Kind = okFile) then
      Continue;
    case Option.Kind of
      okSwitch: Other := SwitchText(Option.Default = OptionOff);
      okNumber: Other := '7';
      okChoice: Other := Option.Choices[1 - Ord(Option.Choices[1] =
        Option.Default)];
      okList: Other := 'A=1'#10'B=2';
    else
      Other := 'other' + PathDelim + 'one';
    end;
    if Option.Id = OptHiddenMessages then
      Other := '5024'#10'6058';
    Put(Option.Id, Other);
    AssertTrue(Option.Id + ' makes a change', FOptions.Modified);
    AssertEquals(Option.Id + ' is read back', Other,
      FStore.Value(Option.Id));
    Fresh := TTyLpiOptions.Create(FOptions.AppliedTo(TwoModes),
      ProjectFolder);
    try
      AssertEquals('by a fresh reader too', Other, Fresh.ValueIn('Debug',
        Option.Id));
    finally
      Fresh.Free;
    end;
    FStore.Reset(Option.Id);
    AssertFalse(Option.Id + ' leaves the file as it was',
      FOptions.Modified);
  end;
end;

procedure TLpiOptionTests.AnOptionOfTheProjectIsKept;
begin
  Load(OneMode);
  AssertEquals('demo', FStore.Value(OptTitle));
  AssertFalse(FStore.IsDefault(OptTitle));
  AssertEquals(OptionOff, FStore.Value(OptScaled));
  Put(OptScaled, OptionOn);
  AssertTrue(Pos('      <Title Value="demo"/>'#10 +
    '      <Scaled Value="True"/>'#10, FOptions.AppliedTo(OneMode)) > 0);
end;

procedure TLpiOptionTests.AllModesAreChangedTogether;
begin
  Load(TwoModes);
  AssertEquals('all are shown', '', FOptions.Mode);
  Put(OptOptimization, '3');
  AssertEquals('3', FOptions.ValueIn('Default', OptOptimization));
  AssertEquals('3', FOptions.ValueIn('Debug', OptOptimization));
end;

procedure TLpiOptionTests.OneModeIsChangedAlone;
begin
  Load(TwoModes);
  FOptions.Mode := 'Debug';
  Put(OptOptimization, '0');
  AssertEquals('0', FOptions.ValueIn('Debug', OptOptimization));
  AssertEquals('1', FOptions.ValueIn('Default', OptOptimization));
end;

procedure TLpiOptionTests.AValueThatDiffersIsNamed;
begin
  Load(TwoModes);
  AssertEquals('', FStore.Value(OptRangeChecks));
  AssertEquals(LpiDiffers, FStore.Remark(OptRangeChecks));
  Put(OptRangeChecks, OptionOn);
  AssertEquals('they agree now', '', FStore.Remark(OptRangeChecks));
  AssertEquals(OptionOn, FOptions.ValueIn('Default', OptRangeChecks));
  FOptions.Mode := 'Debug';
  AssertEquals(OptionOn, FStore.Value(OptRangeChecks));
end;

procedure TLpiOptionTests.AListKeepsWhatOnlyOneModeHas;
begin
  Load(TwoModes);
  AssertEquals('what they share is shown', '-dBASE',
    FStore.Value(OptCustom));
  Put(OptCustom, '-dBASE'#10'-dMORE');
  AssertEquals('-dBASE'#10'-dMORE',
    FOptions.ValueIn('Default', OptCustom));
  AssertEquals('-dBASE'#10'-dDEBUG'#10'-dMORE',
    FOptions.ValueIn('Debug', OptCustom));
  Put(OptCustom, '-dMORE');
  AssertEquals('-dDEBUG'#10'-dMORE', FOptions.ValueIn('Debug', OptCustom));
end;

procedure TLpiOptionTests.ChangingItBackIsNoChange;
begin
  Load(TwoModes);
  Put(OptTitle, 'other');
  AssertTrue(FOptions.Modified);
  Put(OptTitle, 'demo');
  AssertFalse('as it was', FOptions.Modified);
  Put(OptTitle, 'other');
  FOptions.Discard;
  AssertEquals('demo', FStore.Value(OptTitle));
  AssertFalse(FOptions.Modified);
end;

procedure TLpiOptionTests.ARefusedValueChangesNothing;
var
  Reason: string;
begin
  Load(OneMode);
  AssertFalse(FOptions.SetValue(OptMajor, 'one', Reason));
  AssertEquals('Type a whole number.', Reason);
  AssertFalse(FOptions.Modified);
end;

procedure TLpiOptionTests.
  PathsAreWrittenRelativeAndWithTheDelimiterOfTheFile;
var
  Written: string;
begin
  Load(OneMode);
  Put(OptUnitFolders, ProjectFolder + 'src' + PathDelim + 'deep'#10 +
    '$(ProjPath)' + PathDelim + 'more');
  Written := FOptions.AppliedTo(OneMode);
  AssertTrue(Written, Pos('<OtherUnitFiles Value="src\deep;' +
    '$(ProjPath)\more"/>', Written) > 0);
  AssertEquals('src' + PathDelim + 'deep'#10'$(ProjPath)' + PathDelim +
    'more', FStore.Value(OptUnitFolders));
  Load(StringReplace(OneMode, '    <PathDelim Value="\"/>'#10, '', []));
  Put(OptUnitFolders, 'src' + PathDelim + 'deep');
  AssertTrue(Pos('<OtherUnitFiles Value="src/deep"/>',
    FOptions.AppliedTo(StringReplace(OneMode,
    '    <PathDelim Value="\"/>'#10, '', []))) > 0);
end;

procedure TLpiOptionTests.AModeIsAddedAsACopy;
var
  Reason, Text: string;
begin
  Load(TwoModes);
  AssertFalse(FOptions.AddMode('debug', 'Default', Reason));
  AssertEquals('There is already a build mode debug.', Reason);
  AssertFalse(FOptions.AddMode(' ', 'Default', Reason));
  AssertEquals('Type a name for the build mode.', Reason);
  AssertTrue(FOptions.AddMode('Release', 'Debug', Reason));
  AssertEquals('Default,Debug,Release',
    string.Join(',', FOptions.Modes));
  AssertEquals('it is shown', 'Release', FOptions.Mode);
  AssertEquals(OptionOn, FStore.Value(OptRangeChecks));
  Put(OptRangeChecks, OptionOff);
  AssertEquals('the other one keeps its own', OptionOn,
    FOptions.ValueIn('Debug', OptRangeChecks));
  Text := FOptions.AppliedTo(TwoModes);
  AssertTrue('before what applies to several modes',
    Pos('Name="Release"', Text) < Pos('<SharedMatrixOptions', Text));
end;

procedure TLpiOptionTests.TheFirstModeGetsCompany;
var
  Reason: string;
begin
  Load(OneMode);
  AssertEquals('Default', string.Join(',', FOptions.Modes));
  AssertTrue(FOptions.AddMode('Release', 'Default', Reason));
  AssertTrue(FOptions.AppliedTo(OneMode), Pos(
    '    <BuildModes>'#10 +
    '      <Item Name="Default" Default="True"/>'#10 +
    '      <Item Name="Release">'#10 +
    '        <CompilerOptions>'#10 +
    '          <Version Value="11"/>'#10 +
    '          <PathDelim Value="\"/>'#10 +
    '          <Other>'#10 +
    '            <CustomOptions Value="-dBASE"/>'#10 +
    '          </Other>'#10 +
    '        </CompilerOptions>'#10 +
    '      </Item>'#10 +
    '    </BuildModes>'#10, FOptions.AppliedTo(OneMode)) > 0);
end;

procedure TLpiOptionTests.AModeIsRenamedEverywhere;
var
  Reason: string;
begin
  Load(TwoModes);
  FOptions.Mode := 'Debug';
  AssertFalse(FOptions.RenameMode('Debug', 'Default', Reason));
  AssertTrue(FOptions.RenameMode('Debug', 'Slow', Reason));
  AssertEquals('it stays shown', 'Slow', FOptions.Mode);
  Put(OptRangeChecks, OptionOff);
  AssertEquals(OptionOff, FOptions.ValueIn('Slow', OptRangeChecks));
  AssertTrue('what applies to it names it', Pos('Modes="Default,Slow"',
    FOptions.AppliedTo(TwoModes)) > 0);
end;

procedure TLpiOptionTests.TheNextModeTakesThePlaceOfTheFirst;
var
  Reason, Text: string;
begin
  Load(TwoModes);
  AssertTrue(FOptions.RemoveMode('Default', Reason));
  AssertEquals('Debug', string.Join(',', FOptions.Modes));
  AssertEquals(OptionOn, FStore.Value(OptRangeChecks));
  Text := FOptions.AppliedTo(TwoModes);
  AssertTrue(Text, Pos(
    '    <BuildModes>'#10 +
    '      <Item Name="Debug" Default="True"/>'#10, Text) > 0);
  AssertTrue('its options are the first ones now', Pos(
    '  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10 +
    '    <PathDelim Value="\"/>'#10 +
    '    <CodeGeneration>'#10, Text) > 0);
end;

procedure TLpiOptionTests.TheLastModeStays;
var
  Reason: string;
begin
  Load(TwoModes);
  AssertTrue(FOptions.RemoveMode('Debug', Reason));
  AssertFalse(FOptions.RemoveMode('Default', Reason));
  AssertEquals('A project needs one build mode.', Reason);
end;

procedure TLpiOptionTests.RunParametersAreKeptInAMode;
begin
  Load(OneMode);
  Put(OptParameters, '--fast "a b"');
  AssertTrue(FOptions.AppliedTo(OneMode), Pos(
    '    <RunParams>'#10 +
    '      <FormatVersion Value="2"/>'#10 +
    '      <Modes>'#10 +
    '        <Mode Name="default">'#10 +
    '          <local>'#10 +
    '            <CommandLineParams Value="--fast &quot;a b&quot;"/>'#10 +
    '          </local>'#10 +
    '        </Mode>'#10 +
    '      </Modes>'#10 +
    '    </RunParams>'#10 +
    '    <RequiredPackages>'#10, FOptions.AppliedTo(OneMode)) > 0);
  AssertEquals('--fast "a b"', LpiValue(FOptions.AppliedTo(OneMode),
    OptParameters));
end;

procedure TLpiOptionTests.OldRunParametersAreFound;
begin
  Load(StringReplace(StringReplace(OneMode, '<Version Value="12"/>',
    '<Version Value="10"/>', []), '    <RequiredPackages>',
    '    <RunParams>'#10 +
    '      <local>'#10 +
    '        <CommandLineParams Value="old"/>'#10 +
    '      </local>'#10 +
    '    </RunParams>'#10 +
    '    <RequiredPackages>', []));
  AssertEquals('old', FStore.Value(OptParameters));
  Put(OptParameters, 'new');
  AssertEquals('new', FStore.Value(OptParameters));
end;

procedure TLpiOptionTests.EnvironmentVariablesAreListed;
var
  Text: string;
begin
  Load(OneMode);
  Put(OptEnvironment, 'LANG=de'#10'EMPTY='#10'PATH=C:\a=b');
  Text := FOptions.AppliedTo(OneMode);
  AssertTrue(Text, Pos(
    '            <UserOverrides Count="3">'#10 +
    '              <Variable0 Name="LANG" Value="de"/>'#10 +
    '              <Variable1 Name="EMPTY"/>'#10 +
    '              <Variable2 Name="PATH" Value="C:\a=b"/>'#10, Text) > 0);
  AssertEquals('LANG=de'#10'EMPTY='#10'PATH=C:\a=b',
    LpiValue(Text, OptEnvironment));
end;

procedure TLpiOptionTests.HiddenMessagesAreNumbers;
begin
  Load(OneMode);
  Put(OptHiddenMessages, '5024'#10'6058');
  AssertTrue(FOptions.AppliedTo(OneMode), Pos(
    '      <CompilerMessages>'#10 +
    '        <IgnoredMessages idx5024="True" idx6058="True"/>'#10 +
    '      </CompilerMessages>'#10 +
    '      <CustomOptions', FOptions.AppliedTo(OneMode)) > 0);
  Put(OptHiddenMessages, '6058');
  AssertEquals('6058', FStore.Value(OptHiddenMessages));
end;

procedure TLpiOptionTests.PackagesComeAndGo;
begin
  Load(OneMode);
  AssertEquals(1, Length(FOptions.Packages));
  AssertEquals('LCL', FOptions.Packages[0].Name);
  FOptions.AddPackage('SynEdit');
  FOptions.AddPackage('synedit');
  AssertEquals('once', 2, Length(FOptions.Packages));
  FOptions.DropPackage('LCL');
  AssertEquals('SynEdit', FOptions.Packages[0].Name);
  FOptions.Discard;
  FOptions.AddPackage('SynEdit');
  FOptions.DropPackage('SynEdit');
  AssertFalse('as it was', FOptions.Modified);
end;

procedure TLpiOptionTests.ChangesAreAppliedToTheFileAsItIsNow;
var
  Now_: string;
begin
  Load(TwoModes);
  Put(OptTitle, 'other');
  FOptions.Mode := 'Debug';
  Put(OptOptimization, '2');
  Now_ := StringReplace(TwoModes, '    <Units>'#10, '    <Units>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="joined.pas"/>'#10 +
    '      </Unit>'#10, []);
  AssertTrue('the unit that joined stays', Pos('joined.pas',
    FOptions.AppliedTo(Now_)) > 0);
  FOptions.Rebase(Now_);
  AssertTrue('the changes are still open', FOptions.Modified);
  AssertEquals('other', FStore.Value(OptTitle));
  FOptions.Rebase(FOptions.AppliedTo(Now_));
  AssertFalse('and done once they are in the file', FOptions.Modified);
end;

procedure TLpiOptionTests.AValueLazarusInventedIsOffered;
var
  Text: string;
begin
  Text := StringReplace(OneMode, '    <Other>', '    <CodeGeneration>'#10 +
    '      <TargetOS Value="haiku"/>'#10 +
    '    </CodeGeneration>'#10'    <Other>', []);
  Load(Text);
  AssertEquals('haiku', FStore.Value(OptTargetOS));
  Put(OptTargetOS, 'linux');
  Put(OptTargetOS, 'haiku');
  AssertFalse(FOptions.Modified);
end;

procedure TLpiOptionTests.WhatOnlyLazarusEditsIsCounted;
begin
  Load(TwoModes);
  FOptions.Mode := 'Debug';
  AssertEquals('(additions, macros and conditions that only Lazarus ' +
    'edits: 1)', FStore.Remark(OptCustom));
  Load(OneMode);
  AssertEquals('', FStore.Remark(OptCustom));
end;

function Counted: string;
begin
  Result := StringReplace(TwoModes, '<Version Value="12"/>',
    '<Version Value="11"/>', []);
  Result := StringReplace(Result, '<BuildModes>', '<BuildModes Count="2">',
    []);
  Result := StringReplace(Result, '<Item Name="Default"',
    '<Item1 Name="Default"', []);
  Result := StringReplace(Result, '<Item Name="Debug">',
    '<Item2 Name="Debug">', []);
  Result := StringReplace(Result, '        </CompilerOptions>'#10 +
    '      </Item>', '        </CompilerOptions>'#10'      </Item2>', []);
end;

procedure TLpiOptionTests.RemovingAModeKeepsTheOverridesOfACountedList;
var
  Reason, Text: string;
begin
  Load(Counted);
  AssertEquals('Default,Debug', string.Join(',', FOptions.Modes));
  AssertTrue(FOptions.RemoveMode('Default', Reason));
  Text := FOptions.AppliedTo(Counted);
  AssertTrue('the overrides keep their name: ' + Text,
    Pos('<SharedMatrixOptions Count="1">', Text) > 0);
  AssertTrue('the other mode is the first', Pos('<Item1 Name="Debug"', Text)
    > 0);
  AssertTrue(Pos('<BuildModes Count="1">', Text) > 0);
  Load(Text);
  AssertEquals('Debug', string.Join(',', FOptions.Modes));
end;

procedure TLpiOptionTests.OverridesOfTheSessionAreNoModes;
var
  Reason, Text: string;
begin
  Text := StringReplace(TwoModes, '    </BuildModes>',
    '      <SessionMatrixOptions Count="1">'#10 +
    '        <Item1 ID="2" Modes="Debug" Value="-gh"/>'#10 +
    '      </SessionMatrixOptions>'#10'    </BuildModes>', []);
  Load(Text);
  AssertEquals('Default,Debug', string.Join(',', FOptions.Modes));
  FOptions.Mode := '';
  Put(OptRangeChecks, OptionOn);
  AssertTrue(FOptions.AddMode('New', 'Default', Reason));
  Text := FOptions.AppliedTo(Text);
  AssertTrue('nothing is written into them: ' + Text,
    Pos('      <SessionMatrixOptions Count="1">'#10 +
    '        <Item1 ID="2" Modes="Debug" Value="-gh"/>'#10 +
    '      </SessionMatrixOptions>'#10, Text) > 0);
  AssertTrue('the new mode has its name', Pos('<Item Name="New"', Text) > 0);
end;

procedure TLpiOptionTests.OnlyNumbersHideMessages;
var
  Reason: string;
begin
  Load(OneMode);
  Put(OptHiddenMessages, '5024, 5025;6058');
  AssertEquals('5024'#10'5025'#10'6058', FStore.Value(OptHiddenMessages));
  AssertFalse(FOptions.SetValue(OptHiddenMessages, '5024'#10'unused',
    Reason));
  AssertEquals('Messages are told by their numbers, such as 5024.', Reason);
  AssertFalse(FOptions.SetValue(OptHiddenMessages, '-5', Reason));
  AssertEquals('nothing changed', '5024'#10'5025'#10'6058',
    FStore.Value(OptHiddenMessages));
end;

procedure TLpiOptionTests.AModeWithoutOptionsGetsTheirVersion;
var
  Text: string;
begin
  Text := StringReplace(OneMode, '    <RequiredPackages>',
    '    <BuildModes>'#10'      <Item Name="Default" Default="True"/>'#10 +
    '      <Item Name="Bare"/>'#10'    </BuildModes>'#10 +
    '    <RequiredPackages>', []);
  Load(Text);
  FOptions.Mode := 'Bare';
  Put(OptRangeChecks, OptionOn);
  AssertTrue(FOptions.AppliedTo(Text), Pos(
    '        <CompilerOptions>'#10 +
    '          <Version Value="11"/>'#10 +
    '          <CodeGeneration>'#10, FOptions.AppliedTo(Text)) > 0);
  Put(OptRangeChecks, OptionOff);
  AssertEquals('and back again', Text, FOptions.AppliedTo(Text));
end;

procedure TLpiOptionTests.ACopiedModeKeepsItsLines;
var
  Reason: string;
begin
  Load(TwoModes);
  AssertTrue(FOptions.AddMode('Copy', 'Debug', Reason));
  AssertEquals('-dBASE'#10'-dDEBUG', FOptions.ValueIn('Copy', OptCustom));
  AssertTrue(FOptions.RemoveMode('Default', Reason));
  AssertEquals('-dBASE'#10'-dDEBUG', FOptions.ValueIn('Debug', OptCustom));
  AssertEquals('-dBASE'#10'-dDEBUG', FOptions.ValueIn('Copy', OptCustom));
end;

function Old(AProject, AOptions: Integer; const AMore: string): string;
begin
  Result := StringReplace(OneMode, '<Version Value="12"/>',
    Format('<Version Value="%d"/>', [AProject]), []);
  Result := StringReplace(Result, '    <Version Value="11"/>'#10 +
    '    <PathDelim', Format('    <Version Value="%d"/>'#10'    <PathDelim',
    [AOptions]), []);
  Result := StringReplace(Result, '      <Title Value="demo"/>'#10,
    '      <Title Value="demo"/>'#10 + AMore, []);
end;

procedure TLpiOptionTests.OldFilesAreReadAsLazarusReadsThem;
begin
  Load(Old(9, 11, '      <UseXPManifest Value="True"/>'#10 +
    '      <XPManifest>'#10'        <DpiAware Value="True"/>'#10 +
    '        <ExecutionLevel Value="2"/>'#10'      </XPManifest>'#10));
  AssertEquals('True', FStore.Value(OptDpiAware));
  AssertEquals('requireAdministrator', FStore.Value(OptExecutionLevel));
  Load(Old(12, 8, ''));
  AssertEquals('short strings were the default', OptionOff,
    FStore.Value(OptAnsiStrings));
  AssertEquals('line numbers brought the debug information', OptionOn,
    FStore.Value(OptDebugInfo));
end;

procedure TLpiOptionTests.WhatOldFilesKeepOtherwiseIsRefused;

  function Other(const AId: string): string;
  var
    Option: TTyOption;
  begin
    for Option in FStore.Options do
      if Option.Id = AId then
      begin
        if Option.Kind = okSwitch then
          Exit(SwitchText(FStore.Value(AId) <> OptionOn));
        Exit(Option.Choices[High(Option.Choices)]);
      end;
    Result := '';
  end;

const
  Kept: array[0..4] of string = (OptDpiAware, OptExecutionLevel,
    OptAnsiStrings, OptDebugInfo, OptDebugKind);
var
  Id, Reason: string;
begin
  Load(Old(9, 8, ''));
  for Id in Kept do
  begin
    AssertFalse(Id, FOptions.SetValue(Id, Other(Id), Reason));
    AssertTrue(Reason, Pos('older Lazarus', Reason) > 0);
  end;
  Put(OptRangeChecks, OptionOn);
  Put(OptTitle, 'other');
  Load(Old(9, 4, ''));
  AssertFalse('hardly anything is where it was', FOptions.SetValue(
    OptRangeChecks, OptionOn, Reason));
  Put(OptTitle, 'other');
end;

initialization
  RegisterTest(TLpiOptionTests);

end.
