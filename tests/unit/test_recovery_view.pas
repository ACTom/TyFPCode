unit test_recovery_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.capability,
  tyfpcode.app.recovery, tyfpcode.app.welcomepage;

type
  TRecoverySectionTests = class(TTestCase)
  private
    function Palette: TTyWelcomePalette;
    function PageWith(const AFiles: array of string): TTyWelcomeSections;
  published
    procedure TheRecoverySectionListsEachDocument;
    procedure NoRecoverySectionWithoutWork;
    procedure RecoveryLinksParse;
    procedure APositiveLineDeltaReadsAsMoreAndANegativeOneAsFewer;
    procedure AZeroLineDeltaSaysSoRatherThanSayingMore;
    procedure EveryStateHasItsOwnReasonText;
    procedure ASectionOverManyDocumentsLinksEachOneByIndex;
  end;

implementation

function TRecoverySectionTests.Palette: TTyWelcomePalette;
begin
  Result.Muted := '#777777';
  Result.Ready := '#00AA00';
  Result.Warning := '#AAAA00';
  Result.Error := '#CC0000';
end;

function TRecoverySectionTests.PageWith(
  const AFiles: array of string): TTyWelcomeSections;
var
  Capability: TTyCapabilityId;
  Facts: TTyWelcomeFacts;
  Index: Integer;
begin
  Facts := Default(TTyWelcomeFacts);
  Facts.Version := '0.9.394.0';
  for Capability := Low(TTyCapabilityId) to High(TTyCapabilityId) do
    Facts.Capabilities[Capability] := MakeCapabilityReport(Capability,
      tchReady, 'Works.', '');
  SetLength(Facts.Recoverable, Length(AFiles));
  for Index := 0 to High(AFiles) do
  begin
    Facts.Recoverable[Index].Path := 'C:\work\' + AFiles[Index];
    Facts.Recoverable[Index].Reason := RecoveryStateMessage(trsFileUnchanged);
    Facts.Recoverable[Index].Delta := RecoveryDeltaText(Index + 1);
  end;
  Result := BuildWelcomePage(Facts, Palette);
end;

procedure TRecoverySectionTests.TheRecoverySectionListsEachDocument;
var
  Page: TTyWelcomeSections;
begin
  Page := PageWith(['first.pas', 'second&co.pas']);
  AssertTrue('the first document is named', Pos('first.pas', Page.Recovery) > 0);
  AssertTrue('the second is named and escaped',
    Pos('second&amp;co.pas', Page.Recovery) > 0);
  AssertTrue('the reason is shown',
    Pos(RecoveryMessageFileUnchanged, Page.Recovery) > 0);
  AssertTrue('and the delta',
    Pos('1 unsaved lines more', Page.Recovery) > 0);
  AssertTrue('Recover links the first row',
    Pos('href="tyfpcode:recover/0"', Page.Recovery) > 0);
  AssertTrue('Discard links the second row',
    Pos('href="tyfpcode:discard-recovery/1"', Page.Recovery) > 0);
end;

procedure TRecoverySectionTests.NoRecoverySectionWithoutWork;
begin
  AssertEquals('nothing to recover, no section', '',
    PageWith([]).Recovery);
end;

procedure TRecoverySectionTests.RecoveryLinksParse;
var
  Action: TTyWelcomeAction;
  Index: Integer;
begin
  AssertTrue('recover parses',
    ParseWelcomeLink('tyfpcode:recover/3', Action, Index));
  AssertTrue('as a recover', Action = waRecover);
  AssertEquals('with its index', 3, Index);
  AssertTrue('discard parses',
    ParseWelcomeLink('tyfpcode:discard-recovery/0', Action, Index));
  AssertTrue('as a discard', Action = waDiscardRecovery);
  AssertEquals('with its index', 0, Index);
  AssertFalse('a missing index is refused',
    ParseWelcomeLink('tyfpcode:recover/', Action, Index));
  AssertFalse('a negative index is refused',
    ParseWelcomeLink('tyfpcode:discard-recovery/-1', Action, Index));
  AssertFalse('a word is refused',
    ParseWelcomeLink('tyfpcode:recover/all', Action, Index));
  AssertTrue('and nothing is asked of a refused link', Action = waNone);
end;

procedure TRecoverySectionTests.
  APositiveLineDeltaReadsAsMoreAndANegativeOneAsFewer;
begin
  AssertEquals('a positive delta reads as more', '2 unsaved lines more',
    RecoveryDeltaText(2));
  AssertEquals('a negative delta reads as fewer', '3 unsaved lines fewer',
    RecoveryDeltaText(-3));
end;

procedure TRecoverySectionTests.AZeroLineDeltaSaysSoRatherThanSayingMore;
begin
  AssertEquals('the delta text is the same line count', RecoveryDeltaSame,
    RecoveryDeltaText(0));
  AssertEquals('and it is never a count of lines', 0,
    Pos('0 unsaved lines', RecoveryDeltaText(0)));
end;

procedure TRecoverySectionTests.EveryStateHasItsOwnReasonText;
begin
  AssertEquals(RecoveryMessageFileMissing,
    RecoveryStateMessage(trsFileMissing));
  AssertEquals(RecoveryMessageFileUnchanged,
    RecoveryStateMessage(trsFileUnchanged));
  AssertEquals(RecoveryMessageFileChanged,
    RecoveryStateMessage(trsFileChanged));
  AssertEquals('even a resolved row explains why it needs nothing',
    RecoveryMessageIdentical, RecoveryStateMessage(trsIdentical));
end;

procedure TRecoverySectionTests.ASectionOverManyDocumentsLinksEachOneByIndex;
var
  Files: array of string;
  Index: Integer;
  Page: TTyWelcomeSections;
begin
  SetLength(Files, 40);
  for Index := 0 to High(Files) do
    Files[Index] := Format('unit%d.pas', [Index]);
  Page := PageWith(Files);
  AssertTrue('the last document is listed',
    Pos('unit39.pas', Page.Recovery) > 0);
  AssertTrue('and linked by its own index',
    Pos('href="tyfpcode:recover/39"', Page.Recovery) > 0);
  AssertEquals('there is no 40th link', 0,
    Pos('tyfpcode:recover/40', Page.Recovery));
end;

initialization
  RegisterTest(TRecoverySectionTests);

end.
