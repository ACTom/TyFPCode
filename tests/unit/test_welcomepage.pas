unit test_welcomepage;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.capability,
  tyfpcode.app.welcomepage;

type
  TWelcomePageTests = class(TTestCase)
  private
    function Facts: TTyWelcomeFacts;
    function Palette: TTyWelcomePalette;
    procedure AssertHas(const AMessage, ANeedle, AHaystack: string);
  published
    procedure ARecentPathIsEscapedAndLinkedByIndex;
    procedure AtMostTenRecentFiles;
    procedure NoRecentFilesSaysSo;
    procedure EachCapabilityShowsItsStatusInItsColour;
    procedure LinksParseOnlyWhenTheyAreOurs;
    procedure TheHeaderNamesTheVersion;
    procedure TheRecoverySectionEscapesWhatItShowsAndStaysOutOfTheOthers;
  end;

implementation

function TWelcomePageTests.Facts: TTyWelcomeFacts;
var
  Capability: TTyCapabilityId;
begin
  Result := Default(TTyWelcomeFacts);
  Result.Version := '0.9.394.0';
  Result.ToolchainDetail := 'fpc-3.2.2 - FPC 3.2.2 x86_64-win64';
  for Capability := Low(TTyCapabilityId) to High(TTyCapabilityId) do
    Result.Capabilities[Capability] := MakeCapabilityReport(Capability,
      tchReady, 'Works.', '');
end;

function TWelcomePageTests.Palette: TTyWelcomePalette;
begin
  Result.Muted := '#777777';
  Result.Ready := '#00AA00';
  Result.Warning := '#AAAA00';
  Result.Error := '#CC0000';
end;

procedure TWelcomePageTests.AssertHas(const AMessage, ANeedle,
  AHaystack: string);
begin
  AssertTrue(AMessage + ': "' + ANeedle + '" in "' + AHaystack + '"',
    Pos(ANeedle, AHaystack) > 0);
end;

procedure TWelcomePageTests.ARecentPathIsEscapedAndLinkedByIndex;
var
  Given: TTyWelcomeFacts;
  Page: TTyWelcomeSections;
begin
  Given := Facts;
  SetLength(Given.RecentPaths, 1);
  Given.RecentPaths[0] := 'D:\a&b\<x>.pas';
  Page := BuildWelcomePage(Given, Palette);
  AssertHas('the file name is escaped', '&lt;x&gt;.pas', Page.Recent);
  AssertHas('and so is its folder', 'D:\a&amp;b', Page.Recent);
  AssertHas('the link carries the index', 'href="tyfpcode:recent:0"', Page.Recent);
  AssertEquals('no raw markup from the path', 0, Pos('<x>', Page.Recent));
end;

procedure TWelcomePageTests.AtMostTenRecentFiles;
var
  Given: TTyWelcomeFacts;
  Page: TTyWelcomeSections;
  Index: Integer;
begin
  Given := Facts;
  SetLength(Given.RecentPaths, 12);
  for Index := 0 to 11 do
    Given.RecentPaths[Index] := 'C:\p\f' + IntToStr(Index) + '.pas';
  Page := BuildWelcomePage(Given, Palette);
  AssertHas('the tenth is listed', 'tyfpcode:recent:9"', Page.Recent);
  AssertEquals('the eleventh is not', 0, Pos('tyfpcode:recent:10"', Page.Recent));
end;

procedure TWelcomePageTests.NoRecentFilesSaysSo;
begin
  AssertHas('an empty list says what will appear', WelcomeNoRecentFiles,
    BuildWelcomePage(Facts, Palette).Recent);
end;

procedure TWelcomePageTests.EachCapabilityShowsItsStatusInItsColour;
var
  Given: TTyWelcomeFacts;
  Page: TTyWelcomeSections;
begin
  Given := Facts;
  Given.Capabilities[tciBuild] := MakeCapabilityReport(tciBuild, tchMissing,
    'No compiler.', 'Install Free Pascal & retry.');
  Page := BuildWelcomePage(Given, Palette);
  AssertHas('a missing capability is in the error colour',
    '<font color=#CC0000>' + WelcomeStatusMissing, Page.Toolchain);
  AssertHas('with its name', CapabilityDisplayName(tciBuild), Page.Toolchain);
  AssertHas('and its repair hint, escaped', 'Install Free Pascal &amp; retry.',
    Page.Toolchain);
  AssertHas('a ready capability is in the ready colour',
    '<font color=#00AA00>' + WelcomeStatusReady, Page.Toolchain);
  AssertHas('the toolchain is named', 'FPC 3.2.2 x86_64-win64', Page.Toolchain);
end;

procedure TWelcomePageTests.LinksParseOnlyWhenTheyAreOurs;
var
  Action: TTyWelcomeAction;
  Index: Integer;
begin
  AssertTrue('a recent link parses', ParseWelcomeLink('tyfpcode:recent:3',
    Action, Index));
  AssertTrue('as opening a recent file', Action = waOpenRecent);
  AssertEquals('with its index', 3, Index);
  AssertTrue('open file parses', ParseWelcomeLink('tyfpcode:open-file',
    Action, Index));
  AssertTrue('as opening a file', Action = waOpenFile);
  AssertTrue('a template link parses', ParseWelcomeLink(
    'tyfpcode:new-from-template', Action, Index));
  AssertTrue('as a template', Action = waNewFromTemplate);
  AssertFalse('a web address is not ours', ParseWelcomeLink('http://x',
    Action, Index));
  AssertFalse('a negative index is refused', ParseWelcomeLink(
    'tyfpcode:recent:-1', Action, Index));
  AssertFalse('so is a non-number', ParseWelcomeLink('tyfpcode:recent:x',
    Action, Index));
end;

procedure TWelcomePageTests.TheHeaderNamesTheVersion;
var
  Page: TTyWelcomeSections;
begin
  Page := BuildWelcomePage(Facts, Palette);
  AssertHas('the product', 'TyFPCode', Page.Header);
  AssertHas('its version', '0.9.394.0', Page.Header);
  AssertHas('start offers to open a file', 'href="tyfpcode:open-file"', Page.Start);
  AssertHas('shortcuts name the command center', 'Ctrl+Shift+P', Page.Shortcuts);
end;

procedure TWelcomePageTests.
  TheRecoverySectionEscapesWhatItShowsAndStaysOutOfTheOthers;
var
  Given: TTyWelcomeFacts;
  Page, Plain: TTyWelcomeSections;
begin
  Given := Facts;
  Plain := BuildWelcomePage(Given, Palette);
  AssertEquals('without work there is no section', '', Plain.Recovery);
  SetLength(Given.Recoverable, 1);
  Given.Recoverable[0].Path := 'D:a&b<x>.pas';
  Given.Recoverable[0].Reason := 'The <file> changed.';
  Given.Recoverable[0].Delta := '2 unsaved lines more';
  Page := BuildWelcomePage(Given, Palette);
  AssertHas('the name is escaped', '&lt;x&gt;.pas', Page.Recovery);
  AssertHas('and so is the reason', 'The &lt;file&gt; changed.',
    Page.Recovery);
  AssertEquals('no raw markup from either', 0, Pos('<x>', Page.Recovery));
  AssertEquals('the other sections do not change', Plain.Start, Page.Start);
  AssertEquals('nor the recent list', Plain.Recent, Page.Recent);
end;

initialization
  RegisterTest(TWelcomePageTests);
end.
