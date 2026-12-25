unit test_lpgtext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lazarus.lpgtext;

type
  TLpgTextTests = class(TTestCase)
  private
    FGroup: TTyLpgText;
    procedure Open(const AText: string);
    procedure Check(const AName, AExpected: string);
  protected
    procedure TearDown; override;
  published
    procedure ANewGroupTakesItsFirstTarget;
    procedure ATargetFollowsTheOthersAndTheirWay;
    procedure ATargetIsListedOnce;
    procedure RemovingTakesOnlyItsOwnLines;
    procedure MovingUpAndDownLeavesTheFile;
    procedure TheEndsOfTheListDoNotMove;
    procedure ACountedListStaysCounted;
    procedure CarriageReturnsStay;
    procedure AnotherFileIsNoGroup;
    procedure LazarusReadsWhatIsWritten;
  end;

implementation

uses
  Laz2_XMLCfg;

const
  Two =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2">'#10 +
    '    <Targets>'#10 +
    '      <Target FileName="alpha\alpha.lpi">'#10 +
    '        <BuildModes>'#10 +
    '          <Mode Name="Default" Compile="True"/>'#10 +
    '        </BuildModes>'#10 +
    '      </Target>'#10 +
    '      <Target FileName="beta.lpi" Active="True"/>'#10 +
    '    </Targets>'#10 +
    '  </ProjectGroup>'#10 +
    '</CONFIG>'#10;
  Swapped =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2">'#10 +
    '    <Targets>'#10 +
    '      <Target FileName="beta.lpi" Active="True"/>'#10 +
    '      <Target FileName="alpha\alpha.lpi">'#10 +
    '        <BuildModes>'#10 +
    '          <Mode Name="Default" Compile="True"/>'#10 +
    '        </BuildModes>'#10 +
    '      </Target>'#10 +
    '    </Targets>'#10 +
    '  </ProjectGroup>'#10 +
    '</CONFIG>'#10;
  Counted_ =
    '<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="1">'#10 +
    '    <Targets Count="2">'#10 +
    '      <Target0 FileName="alpha.lpi"/>'#10 +
    '      <Target1 FileName="beta.lpi"/>'#10 +
    '    </Targets>'#10 +
    '  </ProjectGroup>'#10 +
    '</CONFIG>'#10;

procedure TLpgTextTests.TearDown;
begin
  FreeAndNil(FGroup);
  inherited TearDown;
end;

procedure TLpgTextTests.Open(const AText: string);
begin
  FreeAndNil(FGroup);
  FGroup := TTyLpgText.Create(AText);
end;

procedure TLpgTextTests.Check(const AName, AExpected: string);
begin
  AssertEquals(AName, AExpected, FGroup.Text);
end;

procedure TLpgTextTests.ANewGroupTakesItsFirstTarget;
begin
  Open(NewLpgText);
  AssertTrue(FGroup.IsGroup);
  AssertEquals('it lists nothing', 0, Length(FGroup.Targets));
  AssertTrue(FGroup.Add('ide\main.lpi', ['Debug', 'Release']));
  Check('as Lazarus writes it',
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2">'#10 +
    '    <Targets>'#10 +
    '      <Target FileName="ide/main.lpi">'#10 +
    '        <BuildModes>'#10 +
    '          <Mode Name="Debug"/>'#10 +
    '          <Mode Name="Release"/>'#10 +
    '        </BuildModes>'#10 +
    '      </Target>'#10 +
    '    </Targets>'#10 +
    '  </ProjectGroup>'#10 +
    '</CONFIG>'#10);
end;

procedure TLpgTextTests.ATargetFollowsTheOthersAndTheirWay;
begin
  Open(Two);
  AssertTrue(FGroup.Add('sub/gamma.lpk', nil));
  Check('at the end, with the slashes of the file', StringReplace(Two,
    '    </Targets>', '      <Target FileName="sub\gamma.lpk"/>'#10 +
    '    </Targets>', []));
  AssertEquals(3, Length(FGroup.Targets));
  AssertEquals('sub\gamma.lpk', FGroup.Targets[2]);
end;

procedure TLpgTextTests.ATargetIsListedOnce;
begin
  Open(Two);
  AssertTrue(FGroup.Add('Alpha/alpha.lpi', ['Default']));
  Check('it was there', Two);
end;

procedure TLpgTextTests.RemovingTakesOnlyItsOwnLines;
begin
  Open(Two);
  AssertFalse('an unknown one', FGroup.Remove('gamma.lpi'));
  AssertTrue(FGroup.Remove('beta.lpi'));
  Check('one line', StringReplace(Two,
    '      <Target FileName="beta.lpi" Active="True"/>'#10, '', []));
  AssertTrue(FGroup.Remove('alpha/alpha.lpi'));
  AssertEquals(0, Length(FGroup.Targets));
  AssertTrue('still a group', FGroup.IsGroup);
  AssertTrue('that takes another', FGroup.Add('beta.lpi', nil));
  AssertEquals('beta.lpi', FGroup.Targets[0]);
end;

procedure TLpgTextTests.MovingUpAndDownLeavesTheFile;
begin
  Open(Two);
  AssertTrue(FGroup.Move('beta.lpi', True));
  Check('beta is first', Swapped);
  AssertTrue(FGroup.Move('beta.lpi', False));
  Check('and back', Two);
end;

procedure TLpgTextTests.TheEndsOfTheListDoNotMove;
begin
  Open(Two);
  AssertFalse(FGroup.Move('alpha\alpha.lpi', True));
  AssertFalse(FGroup.Move('beta.lpi', False));
  AssertFalse(FGroup.Move('gamma.lpi', True));
  Check('nothing changed', Two);
end;

procedure TLpgTextTests.ACountedListStaysCounted;
begin
  Open(Counted_);
  AssertTrue(FGroup.Add('gamma.lpi', ['Default']));
  Check('the number and the count', StringReplace(StringReplace(Counted_,
    'Count="2"', 'Count="3"', []), '    </Targets>',
    '      <Target2 FileName="gamma.lpi"/>'#10'    </Targets>', []));
  AssertTrue(FGroup.Move('gamma.lpi', True));
  AssertEquals('gamma.lpi', FGroup.Targets[1]);
  AssertTrue('numbers stay in order', Pos('<Target1 FileName="gamma.lpi"/>',
    FGroup.Text) > 0);
  AssertTrue(Pos('<Target2 FileName="beta.lpi"/>', FGroup.Text) > 0);
  AssertTrue(FGroup.Remove('gamma.lpi'));
  Check('as it was', Counted_);
end;

procedure TLpgTextTests.CarriageReturnsStay;
var
  Windows: string;
begin
  Windows := StringReplace(Two, #10, #13#10, [rfReplaceAll]);
  Open(Windows);
  FGroup.Add('gamma.lpi', ['Default']);
  AssertEquals('no line ends otherwise', 0, Pos(#10, StringReplace(
    FGroup.Text, #13#10, '', [rfReplaceAll])));
  FGroup.Remove('gamma.lpi');
  Check('as it was', Windows);
end;

procedure TLpgTextTests.AnotherFileIsNoGroup;
begin
  Open('<CONFIG>'#10'  <Package Version="5"/>'#10'</CONFIG>'#10);
  AssertFalse(FGroup.IsGroup);
  AssertFalse(FGroup.Add('beta.lpi', nil));
end;

procedure TLpgTextTests.LazarusReadsWhatIsWritten;
var
  Config: TXMLConfig;
  Counted: Boolean;
  Place, Source: string;
  Stream: TStringStream;
begin
  for Source in TStringArray.Create(NewLpgText, Two, Counted_) do
  begin
    Open(Source);
    AssertTrue(FGroup.Add('gamma.lpi', ['Debug', 'Release']));
    Stream := TStringStream.Create(FGroup.Text);
    Config := TXMLConfig.Create(nil);
    try
      Config.ReadFromStream(Stream);
      Counted := (Config.GetValue('ProjectGroup/FileVersion', 0) <= 1) or
        Config.IsLegacyList('ProjectGroup/Targets/');
      AssertEquals(Length(FGroup.Targets), Config.GetListItemCount(
        'ProjectGroup/Targets/', 'Target', Counted));
      Place := 'ProjectGroup/Targets/' + Config.GetListItemXPath('Target',
        High(FGroup.Targets), Counted, False) + '/';
      AssertEquals('gamma.lpi', Config.GetValue(Place + 'FileName', ''));
      if not Counted then
      begin
        AssertEquals(2, Config.GetListItemCount(Place + 'BuildModes/',
          'Mode', False));
        AssertEquals('Release', Config.GetValue(Place + 'BuildModes/' +
          Config.GetListItemXPath('Mode', 1, False, False) + '/Name', ''));
      end;
    finally
      Config.Free;
      Stream.Free;
    end;
  end;
end;

initialization
  RegisterTest(TLpgTextTests);
end.
