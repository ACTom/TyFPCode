unit test_lpivalues;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lazarus.lpitext;

type
  TLpiValueTests = class(TTestCase)
  private
    FLpi: TTyLpiText;
    procedure Load(const AText: string);
    procedure AssertText(const AMessage: string;
      const ALines: array of string);
  protected
    procedure TearDown; override;
  published
    procedure AValueIsReadWithItsDefault;
    procedure AListIsReadByNumber;
    procedure ANewElementStandsWhereLazarusPutsIt;
    procedure ANewPathIsNested;
    procedure TakingAValueOutLeavesNothingEmpty;
    procedure AValueSetAndSetBackLeavesTheText;
    procedure TextIsEscapedAsLazarusDoes;
    procedure LinesStayLines;
    procedure ABlockIsCopied;
    procedure AListGrowsAndShrinks;
    procedure AListWithCountsKeepsThem;
    procedure LazarusReadsWhatIsWritten;
    procedure EveryOptionIsWrittenAsLazarusWritesIt;
    procedure TheProjectsAroundKeepTheirText;
  end;

implementation

uses
  FileUtil, tyfpcode.core.options, tyfpcode.lazarus.lpibook, laz2_DOM, laz2_XMLRead, laz2_XMLWrite, Laz2_XMLCfg, test_support;

const
  Plain: array[0..22] of string = (
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <ProjectOptions>',
    '    <Version Value="12"/>',
    '    <General>',
    '      <Title Value="demo"/>',
    '    </General>',
    '    <BuildModes>',
    '      <Item Name="Default" Default="True"/>',
    '      <Item Name="Debug">',
    '        <CompilerOptions>',
    '          <Version Value="11"/>',
    '        </CompilerOptions>',
    '      </Item>',
    '    </BuildModes>',
    '    <Units>',
    '    </Units>',
    '  </ProjectOptions>',
    '  <CompilerOptions>',
    '    <Version Value="11"/>',
    '  </CompilerOptions>',
    '</CONFIG>',
    '');

function PlainText: string;
begin
  Result := string.Join(#10, Plain);
end;

procedure TLpiValueTests.TearDown;
begin
  FreeAndNil(FLpi);
  inherited TearDown;
end;

procedure TLpiValueTests.Load(const AText: string);
begin
  FreeAndNil(FLpi);
  FLpi := TTyLpiText.Create(AText);
  AssertEquals('the text is read', '', FLpi.Problem);
end;

procedure TLpiValueTests.AssertText(const AMessage: string;
  const ALines: array of string);
begin
  AssertTrue(AMessage + LineEnding + FLpi.Text, Pos(string.Join(#10,
    ALines), FLpi.Text) > 0);
end;

procedure TLpiValueTests.AValueIsReadWithItsDefault;
begin
  Load(PlainText);
  AssertEquals('demo', FLpi.ValueAt('ProjectOptions/General/Title/Value'));
  AssertEquals('False', FLpi.ValueAt('ProjectOptions/General/Scaled/Value',
    'False'));
  AssertEquals('', FLpi.ValueAt('No/Such/Value'));
end;

procedure TLpiValueTests.AListIsReadByNumber;
begin
  Load(PlainText);
  AssertEquals(2, FLpi.CountAt('ProjectOptions/BuildModes'));
  AssertEquals('Debug', FLpi.ValueAt('ProjectOptions/BuildModes/#2/Name'));
  AssertEquals('11', FLpi.ValueAt(
    'ProjectOptions/BuildModes/#2/CompilerOptions/Version/Value'));
  AssertEquals('there is no third', '',
    FLpi.ValueAt('ProjectOptions/BuildModes/#3/Name'));
end;

procedure TLpiValueTests.ANewElementStandsWhereLazarusPutsIt;
begin
  Load(PlainText);
  FLpi.SetValueAt('ProjectOptions/General/Scaled/Value', 'True');
  FLpi.SetValueAt('ProjectOptions/General/SessionStorage/Value', 'None');
  AssertText('before and after the title', [
    '    <General>',
    '      <SessionStorage Value="None"/>',
    '      <Title Value="demo"/>',
    '      <Scaled Value="True"/>',
    '    </General>']);
  FLpi.SetValueAt('ProjectOptions/VersionInfo/UseVersionInfo/Value',
    'True');
  AssertText('between the general part and the modes', [
    '    </General>',
    '    <VersionInfo>',
    '      <UseVersionInfo Value="True"/>',
    '    </VersionInfo>',
    '    <BuildModes>']);
end;

procedure TLpiValueTests.ANewPathIsNested;
begin
  Load(PlainText);
  FLpi.SetValueAt('ProjectOptions/BuildModes/#2/CompilerOptions/' +
    'CodeGeneration/Checks/IOChecks/Value', 'True');
  AssertText('in the mode', [
    '          <Version Value="11"/>',
    '          <CodeGeneration>',
    '            <Checks>',
    '              <IOChecks Value="True"/>',
    '            </Checks>',
    '          </CodeGeneration>',
    '        </CompilerOptions>']);
  FLpi.SetValueAt('CompilerOptions/Target/Filename/ApplyConventions',
    'False');
  FLpi.SetValueAt('CompilerOptions/Target/Filename/Value', 'bin/demo');
  AssertText('two values of one element', [
    '    <Target>',
    '      <Filename Value="bin/demo" ApplyConventions="False"/>',
    '    </Target>']);
end;

procedure TLpiValueTests.TakingAValueOutLeavesNothingEmpty;
begin
  Load(PlainText);
  FLpi.DeleteValueAt('ProjectOptions/General/Title/Value');
  AssertEquals('the part goes with its last value', 0,
    Pos('General', FLpi.Text));
  FLpi.DeleteValueAt('ProjectOptions/General/Title/Value');
  AssertText('what is around stays', [
    '    <Version Value="12"/>',
    '    <BuildModes>']);
end;

procedure TLpiValueTests.AValueSetAndSetBackLeavesTheText;
const
  Paths: array[0..5] of string = (
    'ProjectOptions/General/Scaled/Value',
    'ProjectOptions/i18n/EnableI18N/LFM',
    'CompilerOptions/Linking/Options/Win32/GraphicApplication/Value',
    'ProjectOptions/BuildModes/#2/CompilerOptions/SearchPaths/' +
      'IncludeFiles/Value',
    'ProjectOptions/RunParams/FormatVersion/Value',
    'CompilerOptions/Other/CompilerMessages/IgnoredMessages/idx5024');
var
  Path: string;
begin
  for Path in Paths do
  begin
    Load(PlainText);
    FLpi.SetValueAt(Path, 'x');
    AssertEquals(Path + ' is there', 'x', FLpi.ValueAt(Path));
    FLpi.DeleteValueAt(Path);
    AssertEquals(Path + ' left nothing', PlainText, FLpi.Text);
  end;
end;

procedure TLpiValueTests.TextIsEscapedAsLazarusDoes;
const
  Hard = 'a & b < c > d "e" ''f''';
begin
  Load(PlainText);
  FLpi.SetValueAt('ProjectOptions/General/Title/Value', Hard);
  AssertText('escaped', ['      <Title Value="a &amp; b &lt; c > d ' +
    '&quot;e&quot; &apos;f&apos;"/>']);
  AssertEquals(Hard, FLpi.ValueAt('ProjectOptions/General/Title/Value'));
end;

procedure TLpiValueTests.LinesStayLines;
begin
  Load(StringReplace(PlainText, #10, #13#10, [rfReplaceAll]));
  FLpi.SetValueAt('CompilerOptions/Other/CustomOptions/Value',
    '-dONE'#10'-dTWO');
  AssertTrue('with the line ends of the file',
    Pos('Value="-dONE'#13#10'-dTWO"/>'#13#10, FLpi.Text) > 0);
  AssertEquals('-dONE'#10'-dTWO',
    FLpi.ValueAt('CompilerOptions/Other/CustomOptions/Value'));
end;

procedure TLpiValueTests.ABlockIsCopied;
begin
  Load(PlainText);
  FLpi.SetValueAt('CompilerOptions/Target/Filename/Value', 'demo');
  FLpi.PutBlockAt('ProjectOptions/BuildModes/#2/CompilerOptions',
    FLpi.BlockAt('CompilerOptions'));
  AssertText('with the indentation of its new place', [
    '      <Item Name="Debug">',
    '        <CompilerOptions>',
    '          <Version Value="11"/>',
    '          <Target>',
    '            <Filename Value="demo"/>',
    '          </Target>',
    '        </CompilerOptions>',
    '      </Item>']);
end;

procedure TLpiValueTests.AListGrowsAndShrinks;
begin
  Load(PlainText);
  FLpi.AppendAt('ProjectOptions/RequiredPackages', 'Item', 1,
    ['<PackageName Value="LCL"/>']);
  AssertText('the list stands before the units', [
    '    </BuildModes>',
    '    <RequiredPackages>',
    '      <Item>',
    '        <PackageName Value="LCL"/>',
    '      </Item>',
    '    </RequiredPackages>',
    '    <Units>']);
  FLpi.DropAt('ProjectOptions/RequiredPackages', 'Item', 1, 1);
  AssertEquals(PlainText, FLpi.Text);
end;

procedure TLpiValueTests.AListWithCountsKeepsThem;
var
  Old: string;
begin
  Old := StringReplace(PlainText, '<Version Value="12"/>',
    '<Version Value="11"/>', []);
  Load(Old);
  FLpi.AppendAt('ProjectOptions/RequiredPackages', 'Item', 1,
    ['<PackageName Value="LCL"/>']);
  FLpi.AppendAt('ProjectOptions/RequiredPackages', 'Item', 1,
    ['<PackageName Value="SynEdit"/>']);
  AssertText('numbered and counted', [
    '    <RequiredPackages Count="2">',
    '      <Item1>',
    '        <PackageName Value="LCL"/>',
    '      </Item1>',
    '      <Item2>']);
  FLpi.DropAt('ProjectOptions/RequiredPackages', 'Item', 1, 1);
  AssertText('numbered again', [
    '    <RequiredPackages Count="1">',
    '      <Item1>',
    '        <PackageName Value="SynEdit"/>']);
  FLpi.DropAt('ProjectOptions/RequiredPackages', 'Item', 1, 1);
  AssertEquals(Old, FLpi.Text);
end;

function SortedText(ANode: TDOMNode): string;
var
  Child: TDOMNode;
  Index: Integer;
  Parts: TStringList;
begin
  Parts := TStringList.Create;
  try
    Parts.Sorted := True;
    Parts.Duplicates := dupAccept;
    if ANode is TDOMElement then
      for Index := 0 to ANode.Attributes.Length - 1 do
        Parts.Add('@' + ANode.Attributes[Index].NodeName + '=' +
          ANode.Attributes[Index].NodeValue);
    Child := ANode.FirstChild;
    while Assigned(Child) do
    begin
      if Child is TDOMElement then
        Parts.Add(SortedText(Child));
      Child := Child.NextSibling;
    end;
    Result := ANode.NodeName + '(' + Parts.CommaText + ')';
  finally
    Parts.Free;
  end;
end;

function DocumentOf(const AText: string): string;
var
  Document: TXMLDocument;
  Stream: TStringStream;
begin
  Stream := TStringStream.Create(AText);
  try
    ReadXMLFile(Document, Stream, [xrfAllowLowerThanInAttributeValue,
      xrfAllowSpecialCharsInAttributeValue]);
    try
      Result := StringReplace(SortedText(Document.DocumentElement),
        #13, '', [rfReplaceAll]);
    finally
      Document.Free;
    end;
  finally
    Stream.Free;
  end;
end;

procedure TLpiValueTests.LazarusReadsWhatIsWritten;
const
  Changes: array[0..9, 0..2] of string = (
    ('ProjectOptions/General/Title/Value', 'a & "b" ''c''', ''),
    ('ProjectOptions/General/Title/Value', '', ''),
    ('ProjectOptions/General/Scaled/Value', 'True', 'False'),
    ('ProjectOptions/i18n/EnableI18N/LFM', 'False', 'True'),
    ('ProjectOptions/VersionInfo/BuildNr/Value', '7', '0'),
    ('CompilerOptions/Other/CustomOptions/Value', '-dA'#10'-dB', ''),
    ('CompilerOptions/Parsing/SyntaxOptions/SyntaxMode/Value', 'Delphi',
      'ObjFPC'),
    ('CompilerOptions/Parsing/SyntaxOptions/SyntaxMode/Value', 'ObjFPC',
      'ObjFPC'),
    ('CompilerOptions/Target/Filename/Value', 'bin/x', ''),
    ('CompilerOptions/Target/Filename/ApplyConventions', 'False', 'True'));
var
  Config: TXMLConfig;
  FailedPath, Path, Root: string;
  Index: Integer;
begin
  Root := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-lpivalues-'));
  try
    Path := Root + 'demo.lpi';
    Load(PlainText);
    WriteTestFile(Path, PlainText);
    Config := TXMLConfig.Create(Path);
    try
      for Index := 0 to High(Changes) do
      begin
        Config.SetDeleteValue(Changes[Index, 0], Changes[Index, 1],
          Changes[Index, 2]);
        if Changes[Index, 1] = Changes[Index, 2] then
          FLpi.DeleteValueAt(Changes[Index, 0])
        else
          FLpi.SetValueAt(Changes[Index, 0], Changes[Index, 1]);
        Config.Flush;
        AssertEquals('after ' + Changes[Index, 0] + '=' +
          Changes[Index, 1], DocumentOf(ReadTestFile(Path)),
          DocumentOf(FLpi.Text));
      end;
    finally
      Config.Free;
    end;
  finally
    RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  end;
end;

procedure TLpiValueTests.EveryOptionIsWrittenAsLazarusWritesIt;
var
  Book: TTyOptionBook;
  Config: TXMLConfig;
  FailedPath, Other, Path, Root: string;
  Option: TTyOption;
begin
  Root := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-lpivalues-'));
  Book := TTyOptionBook.Create;
  Load(PlainText);
  WriteTestFile(Root + 'demo.lpi', PlainText);
  Config := TXMLConfig.Create(Root + 'demo.lpi');
  try
    DescribeLpiOptions(Book);
    for Option in Book.Options do
    begin
      if (Pos(RunMode, Option.Id) = 1) or (Option.Id = OptHiddenMessages)
        then
        Continue;
      Path := StringReplace(Option.Id, AnyMode, 'CompilerOptions/', []);
      Other := 'other';
      if Option.Kind = okSwitch then
        Other := SwitchText(Option.Default = OptionOff);
      Config.SetDeleteValue(Path, Other, Option.Default);
      FLpi.SetValueAt(Path, Other);
    end;
    Config.Flush;
    AssertEquals('all of them at once', DocumentOf(ReadTestFile(Root +
      'demo.lpi')), DocumentOf(FLpi.Text));
    for Option in Book.Options do
      FLpi.DeleteValueAt(StringReplace(Option.Id, AnyMode,
        'CompilerOptions/', []));
    AssertEquals('and out again', StringReplace(PlainText,
      '    <General>'#10'      <Title Value="demo"/>'#10 +
      '    </General>'#10, '', []), FLpi.Text);
  finally
    Config.Free;
    Book.Free;
    RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  end;
end;

procedure TLpiValueTests.TheProjectsAroundKeepTheirText;
var
  Checked, Exact: Integer;
  Kept, LazBuild, Name, Original, Root: string;
  Names: TStringList;
const
  ExeSuffix = {$IFDEF WINDOWS}'.exe'{$ELSE}''{$ENDIF};
  Paths: array[0..29] of string = (
    'ProjectOptions/PathDelim', 'ProjectOptions/General/SessionStorage',
    'ProjectOptions/General/Title', 'ProjectOptions/General/Scaled',
    'ProjectOptions/General/ResourceType',
    'ProjectOptions/General/UseXPManifest',
    'ProjectOptions/General/XPManifest/DpiAware',
    'ProjectOptions/General/Icon', 'ProjectOptions/i18n/OutDir',
    'ProjectOptions/VersionInfo/UseVersionInfo',
    'ProjectOptions/VersionInfo/MinorVersionNr',
    'ProjectOptions/RunParams/FormatVersion',
    'CompilerOptions/PathDelim', 'CompilerOptions/Target/Filename',
    'CompilerOptions/SearchPaths/IncludeFiles',
    'CompilerOptions/SearchPaths/OtherUnitFiles',
    'CompilerOptions/SearchPaths/UnitOutputDirectory',
    'CompilerOptions/Parsing/SyntaxOptions/SyntaxMode',
    'CompilerOptions/CodeGeneration/SmartLinkUnit',
    'CompilerOptions/CodeGeneration/Checks/RangeChecks',
    'CompilerOptions/CodeGeneration/Optimizations/OptimizationLevel',
    'CompilerOptions/CodeGeneration/TargetOS',
    'CompilerOptions/Linking/Debugging/GenerateDebugInfo',
    'CompilerOptions/Linking/Debugging/DebugInfoType',
    'CompilerOptions/Linking/Debugging/UseHeaptrc',
    'CompilerOptions/Linking/LinkSmart',
    'CompilerOptions/Linking/Options/Win32/GraphicApplication',
    'CompilerOptions/Other/CustomOptions',
    'ProjectOptions/BuildModes/#2/CompilerOptions/Target/Filename',
    'ProjectOptions/BuildModes/#2/CompilerOptions/Linking/Debugging/' +
      'StripSymbols');
var
  Path: string;
begin
  Checked := 0;
  Exact := 0;
  Names := TStringList.Create;
  try
    Root := ExpandFileName(ExtractFilePath(LpiFixturePath('x')) +
      '../../../');
    FindAllFiles(Names, Root + 'ide', '*.lpi', False);
    FindAllFiles(Names, Root + 'worker', '*.lpi', True);
    FindAllFiles(Names, Root + 'deps' + PathDelim + 'tycontrols', '*.lpi',
      True);
    LazBuild := FileSearch('lazbuild' + ExeSuffix,
      SysUtils.GetEnvironmentVariable('PATH'));
    if (LazBuild = '') and FileExists('C:\lazarus\lazbuild.exe') then
      LazBuild := 'C:\lazarus\lazbuild.exe';
    if LazBuild <> '' then
      FindAllFiles(Names, ExtractFilePath(LazBuild) + 'examples', '*.lpi',
        True);
    AssertTrue('there are projects to read', Names.Count > 10);
    for Name in Names do
    begin
      Original := ReadTestFile(Name);
      Load(Original);
      if not FLpi.HasAt('ProjectOptions') or (StrToIntDef(FLpi.ValueAt(
        'ProjectOptions/Version/Value'), 0) < 11) then
        Continue;
      for Path in Paths do
      begin
        if (Length(FLpi.NamesAt(Path)) <> 1) or
          (FLpi.NamesAt(Path)[0] <> 'Value') then
          Continue;
        Kept := FLpi.ValueAt(Path + '/Value');
        FLpi.DeleteValueAt(Path + '/Value');
        AssertFalse(Name + ' ' + Path + ' is taken out', FLpi.HasAt(Path));
        FLpi.SetValueAt(Path + '/Value', Kept);
        Inc(Checked);
        if FLpi.Text = Original then
        begin
          Inc(Exact);
          Continue;
        end;
        AssertEquals(Name + ' ' + Path, DocumentOf(Original),
          DocumentOf(FLpi.Text));
        AssertEquals('a file Lazarus wrote is laid out as before: ' + Name +
          ' ' + Path, 0, Pos(Root + 'ide', Name));
        Load(Original);
      end;
    end;
    AssertTrue(Format('%d of %d values stand where they stood', [Exact,
      Checked]), (Checked > 100) and (Exact > Checked * 9 div 10));
  finally
    Names.Free;
  end;
end;

initialization
  RegisterTest(TLpiValueTests);

end.
