unit test_lpkoptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.options,
  tyfpcode.lazarus.lpioptions;

type
  TLpkOptionTests = class(TTestCase)
  private
    FOptions: TTyLpiOptions;
    FStore: ITyOptionStore;
    procedure Load(const AText: string);
    procedure CheckSetAndSetBack(const AName, AText: string);
    function Known(const APath: string): TTyLpkFile;
  protected
    procedure TearDown; override;
  published
    procedure APackageIsRead;
    procedure EveryOptionIsWrittenAndTakenOutAgain;
    procedure ThePackagesHereStayAsTheyWere;
    procedure OptionsStandWhereLazarusPutsThem;
    procedure FilesComeAndGo;
    procedure AFileIsListedOnce;
    procedure WhatIsDefaultIsNotWritten;
    procedure ACountedListStaysCounted;
    procedure ANewListOfANewerPackageHasNoCount;
    procedure LongTextsKeepTheirLines;
    procedure RequiredPackagesComeAndGo;
    procedure LazarusReadsWhatIsWritten;
  end;

implementation

uses
  FileUtil, Laz2_XMLCfg, tyfpcode.lazarus.lpibook,
  tyfpcode.lazarus.lpkbook, test_support;

const
  Newer =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <Package Version="5">'#10 +
    '    <PathDelim Value="\"/>'#10 +
    '    <Name Value="Sample"/>'#10 +
    '    <Type Value="RunAndDesignTime"/>'#10 +
    '    <CompilerOptions>'#10 +
    '      <Version Value="11"/>'#10 +
    '      <PathDelim Value="\"/>'#10 +
    '      <SearchPaths>'#10 +
    '        <OtherUnitFiles Value="source"/>'#10 +
    '      </SearchPaths>'#10 +
    '    </CompilerOptions>'#10 +
    '    <Version Major="1" Minor="2"/>'#10 +
    '    <Files>'#10 +
    '      <Item>'#10 +
    '        <Filename Value="source\first.pas"/>'#10 +
    '        <HasRegisterProc Value="True"/>'#10 +
    '        <UnitName Value="First"/>'#10 +
    '      </Item>'#10 +
    '    </Files>'#10 +
    '    <RequiredPkgs>'#10 +
    '      <Item>'#10 +
    '        <PackageName Value="LCL"/>'#10 +
    '        <MinVersion Major="4" Valid="True"/>'#10 +
    '      </Item>'#10 +
    '    </RequiredPkgs>'#10 +
    '  </Package>'#10 +
    '</CONFIG>'#10;
  Older =
    '<CONFIG>'#10 +
    '  <Package Version="4">'#10 +
    '    <Name Value="Sample"/>'#10 +
    '    <Files Count="1">'#10 +
    '      <Item1>'#10 +
    '        <Filename Value="first.pas"/>'#10 +
    '        <UnitName Value="First"/>'#10 +
    '      </Item1>'#10 +
    '    </Files>'#10 +
    '  </Package>'#10 +
    '</CONFIG>'#10;

procedure TLpkOptionTests.TearDown;
begin
  FStore := nil;
  inherited TearDown;
end;

procedure TLpkOptionTests.Load(const AText: string);
begin
  FOptions := TTyLpiOptions.Create(AText, 'D:\work\');
  FStore := FOptions;
end;

function TLpkOptionTests.Known(const APath: string): TTyLpkFile;
begin
  for Result in FOptions.Files do
    if SameText(Result.Path, SetDirSeparators(APath)) then
      Exit;
  Fail('the package does not list ' + APath);
end;

procedure TLpkOptionTests.APackageIsRead;
begin
  Load(Newer);
  AssertTrue('it is a package', FOptions.IsPackage);
  AssertEquals('RunAndDesignTime', FOptions.Value(PkgKind));
  AssertEquals('1', FOptions.Value(PkgMajor));
  AssertEquals('2', FOptions.Value(PkgMinor));
  AssertEquals('0', FOptions.Value(PkgRelease));
  AssertEquals('source', FOptions.Value(OptUnitFolders));
  AssertEquals(1, Length(FOptions.Files));
  AssertEquals('First', FOptions.Files[0].UnitName);
  AssertTrue(FOptions.Files[0].Registers);
  AssertTrue('a unit is used', FOptions.Files[0].IsUsed);
  AssertEquals(FileKindUnit, FOptions.Files[0].Kind);
  AssertEquals('LCL', FOptions.Packages[0].Name);
  AssertEquals('4.0', FOptions.Packages[0].MinVersion);
  AssertFalse('a project is none', TTyLpiOptions.Create('<CONFIG>'#10 +
    '  <ProjectOptions/>'#10'</CONFIG>'#10, '').IsPackage);
end;

procedure TLpkOptionTests.CheckSetAndSetBack(const AName, AText: string);
var
  Option: TTyOption;
  Other: string;
begin
  Load(AText);
  for Option in FOptions.Options do
  begin
    case Option.Kind of
      okSwitch: Other := SwitchText(FOptions.Value(Option.Id) <> OptionOn);
      okNumber: Other := IntToStr(StrToIntDef(FOptions.Value(Option.Id),
        0) + 1);
      okChoice:
        if FOptions.Value(Option.Id) = Option.Choices[0] then
          Other := Option.Choices[1]
        else
          Other := Option.Choices[0];
    else
      Other := '77';
    end;
    Load(AText);
    FOptions.Put(Option.Id, Other);
    AssertEquals(AName + ' takes ' + Option.Id, Other,
      FOptions.Value(Option.Id));
    AssertTrue(AName + ' changes by ' + Option.Id, FOptions.Modified);
    Load(FOptions.AppliedTo(AText));
    AssertEquals(AName + ' keeps ' + Option.Id, Other,
      FOptions.Value(Option.Id));
  end;
  for Option in FOptions.Options do
  begin
    Load(AText);
    Other := FOptions.Value(Option.Id);
    FOptions.Put(Option.Id, Option.Default);
    FOptions.Put(Option.Id, Other);
    AssertEquals(AName + ' is as before after ' + Option.Id, AText,
      FOptions.AppliedTo(AText));
  end;
end;

procedure TLpkOptionTests.EveryOptionIsWrittenAndTakenOutAgain;
begin
  CheckSetAndSetBack('a package', Newer);
  CheckSetAndSetBack('an older package', Older);
end;

procedure TLpkOptionTests.ThePackagesHereStayAsTheyWere;
var
  Files: TStringList;
  Name, Text: string;
  Checked: Integer;
begin
  Checked := 0;
  Files := FindAllFiles(RepositoryRoot + 'deps', '*.lpk', True);
  try
    AssertTrue('there are some', Files.Count > 5);
    for Name in Files do
    begin
      Text := ReadTestFile(Name);
      Load(Text);
      if not FOptions.IsPackage or (Pos('<Package Version="5"',
        Text) = 0) then
        Continue;
      FOptions.PutText(PkgDescription, FOptions.TextAt(PkgDescription) + '.');
      FOptions.AddFile(Default(TTyLpkFile));
      FOptions.Discard;
      AssertEquals(Name, Text, FOptions.AppliedTo(Text));
      CheckSetAndSetBack(ExtractFileName(Name), Text);
      Inc(Checked);
      if Checked = 4 then
        Exit;
    end;
  finally
    Files.Free;
  end;
end;

procedure TLpkOptionTests.OptionsStandWhereLazarusPutsThem;
begin
  Load(Newer);
  FOptions.Put(PkgAuthor, 'Somebody');
  FOptions.Put(OptRangeChecks, OptionOn);
  FOptions.PutText(PkgLicense, 'MIT');
  AssertEquals('each before what follows it',
    StringReplace(StringReplace(StringReplace(Newer,
    '    <CompilerOptions>'#10, '    <Author Value="Somebody"/>'#10 +
    '    <CompilerOptions>'#10, []),
    '      </SearchPaths>'#10, '      </SearchPaths>'#10 +
    '      <CodeGeneration>'#10'        <Checks>'#10 +
    '          <RangeChecks Value="True"/>'#10'        </Checks>'#10 +
    '      </CodeGeneration>'#10, []),
    '    <Version Major', '    <License Value="MIT"/>'#10 +
    '    <Version Major', []), FOptions.AppliedTo(Newer));
end;

function UnitFile(const APath, AUnit: string): TTyLpkFile;
begin
  Result.Path := APath;
  Result.UnitName := AUnit;
  Result.Kind := FileKindUnit;
  Result.Registers := False;
  Result.IsUsed := True;
end;

procedure TLpkOptionTests.FilesComeAndGo;
var
  Added: TTyLpkFile;
  Text: string;
begin
  Load(Newer);
  Added := UnitFile('source/second.pas', 'Second');
  Added.Registers := True;
  FOptions.AddFile(Added);
  Added := UnitFile('source/second.lfm', '');
  Added.Kind := FileKindForm;
  Added.IsUsed := False;
  FOptions.AddFile(Added);
  Text := FOptions.AppliedTo(Newer);
  AssertEquals('as Lazarus writes them', StringReplace(Newer,
    '    </Files>', '      <Item>'#10 +
    '        <Filename Value="source\second.pas"/>'#10 +
    '        <HasRegisterProc Value="True"/>'#10 +
    '        <UnitName Value="Second"/>'#10'      </Item>'#10 +
    '      <Item>'#10'        <Filename Value="source\second.lfm"/>'#10 +
    '        <Type Value="LFM"/>'#10'      </Item>'#10'    </Files>', []),
    Text);
  Added := Known('source/second.pas');
  Added.Registers := False;
  FOptions.ChangeFile(Added);
  AssertFalse('the change shows', Known('source/second.pas').Registers);
  FOptions.DropFile('source\second.pas');
  FOptions.DropFile('source/second.lfm');
  AssertEquals('and out again', Newer, FOptions.AppliedTo(Newer));
  AssertFalse(FOptions.Modified);
end;

procedure TLpkOptionTests.AFileIsListedOnce;
begin
  Load(Newer);
  FOptions.AddFile(UnitFile('Source/First.pas', 'First'));
  AssertEquals(1, Length(FOptions.Files));
  FOptions.DropFile('nothere.pas');
  AssertFalse(FOptions.Modified);
end;

procedure TLpkOptionTests.WhatIsDefaultIsNotWritten;
var
  Changed: TTyLpkFile;
begin
  Load(Newer);
  Changed := Known('source/first.pas');
  Changed.IsUsed := False;
  FOptions.ChangeFile(Changed);
  AssertTrue(Pos('<AddToUsesPkgSection Value="False"/>'#10 +
    '        <UnitName', FOptions.AppliedTo(Newer)) > 0);
  Changed.IsUsed := True;
  FOptions.ChangeFile(Changed);
  AssertEquals(Newer, FOptions.AppliedTo(Newer));
end;

procedure TLpkOptionTests.ACountedListStaysCounted;
var
  Text: string;
begin
  Load(Older);
  FOptions.AddFile(UnitFile('second.pas', 'Second'));
  FOptions.AddPackage('LCL');
  Text := FOptions.AppliedTo(Older);
  AssertTrue('the count', Pos('<Files Count="2">', Text) > 0);
  AssertTrue('the number', Pos('<Item2>', Text) > 0);
  AssertTrue('a new list is counted too: ' + Text,
    Pos('<RequiredPkgs Count="1">'#10'      <Item1>', Text) > 0);
  FOptions.DropFile('second.pas');
  FOptions.DropPackage('LCL');
  AssertEquals(Older, FOptions.AppliedTo(Older));
end;

procedure TLpkOptionTests.ANewListOfANewerPackageHasNoCount;
const
  Bare = '<CONFIG>'#10'  <Package Version="5">'#10 +
    '    <Name Value="Bare"/>'#10'  </Package>'#10'</CONFIG>'#10;
var
  Text: string;
begin
  Load(Bare);
  FOptions.AddFile(UnitFile('first.pas', 'First'));
  FOptions.AddPackage('LCL');
  Text := FOptions.AppliedTo(Bare);
  AssertTrue(Text, Pos('    <Files>'#10'      <Item>'#10, Text) > 0);
  AssertTrue(Text, Pos('    <RequiredPkgs>'#10'      <Item>'#10,
    Text) > 0);
end;

procedure TLpkOptionTests.LongTextsKeepTheirLines;
const
  Lines = 'First & second'#10#10'  <third>';
var
  Text: string;
begin
  Load(StringReplace(Newer, #10, #13#10, [rfReplaceAll]));
  FOptions.PutText(PkgDescription, Lines);
  Text := FOptions.AppliedTo(StringReplace(Newer, #10, #13#10,
    [rfReplaceAll]));
  AssertTrue('escaped, with the line ends of the file',
    Pos('<Description Value="First &amp; second'#13#10#13#10 +
    '  &lt;third>"/>', Text) > 0);
  Load(Text);
  AssertEquals(Lines, FOptions.TextAt(PkgDescription));
  FOptions.PutText(PkgDescription, '');
  AssertEquals(StringReplace(Newer, #10, #13#10, [rfReplaceAll]),
    FOptions.AppliedTo(Text));
end;

procedure TLpkOptionTests.RequiredPackagesComeAndGo;
begin
  Load(Newer);
  FOptions.AddPackage('SynEdit');
  AssertEquals(2, Length(FOptions.Packages));
  AssertTrue(Pos('        <PackageName Value="SynEdit"/>'#10 +
    '      </Item>'#10'    </RequiredPkgs>',
    FOptions.AppliedTo(Newer)) > 0);
  FOptions.AddPackage('lcl');
  AssertEquals('known already', 2, Length(FOptions.Packages));
  FOptions.DropPackage('SynEdit');
  AssertEquals(Newer, FOptions.AppliedTo(Newer));
end;

procedure TLpkOptionTests.LazarusReadsWhatIsWritten;
var
  Config: TXMLConfig;
  Counted: Boolean;
  Place, Source: string;
  Stream: TStringStream;
begin
  for Source in [Newer, Older] do
  begin
    Load(Source);
    FOptions.AddFile(UnitFile('second.pas', 'Second'));
    FOptions.AddPackage('SynEdit');
    FOptions.Put(PkgMajor, '7');
    Stream := TStringStream.Create(FOptions.AppliedTo(Source));
    Config := TXMLConfig.Create(nil);
    try
      Config.ReadFromStream(Stream);
      AssertEquals(7, Config.GetValue('Package/Version/Major', 0));
      Counted := Config.IsLegacyList('Package/Files/');
      AssertEquals(2, Config.GetListItemCount('Package/Files/', 'Item',
        Counted));
      Place := 'Package/Files/' + Config.GetListItemXPath('Item', 1,
        Counted, True) + '/';
      AssertEquals('second.pas', Config.GetValue(Place + 'Filename/Value',
        ''));
      Counted := Config.IsLegacyList('Package/RequiredPkgs/');
      Place := 'Package/RequiredPkgs/' + Config.GetListItemXPath('Item',
        Config.GetListItemCount('Package/RequiredPkgs/', 'Item',
        Counted) - 1, Counted, True) + '/';
      AssertEquals('SynEdit', Config.GetValue(Place + 'PackageName/Value',
        ''));
    finally
      Config.Free;
      Stream.Free;
    end;
  end;
end;

initialization
  RegisterTest(TLpkOptionTests);
end.
