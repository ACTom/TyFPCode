unit tyfpcode.app.welcomepage;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.capability;

type
  TTyWelcomeAction = (waNone, waOpenFile, waNewFromTemplate, waOpenRecent,
    waRecover, waDiscardRecovery);

  TTyWelcomePalette = record
    Muted, Ready, Warning, Error: string;
  end;

  TTyWelcomeRecovery = record
    Path, Reason, Delta: string;
  end;

  TTyWelcomeFacts = record
    Version: string;
    RecentPaths: array of string;
    Capabilities: array[TTyCapabilityId] of TTyCapabilityReport;
    ToolchainDetail: string;
    Recoverable: array of TTyWelcomeRecovery;
  end;

  TTyWelcomeSections = record
    Header, Start, Recent, Toolchain, Shortcuts, Recovery: string;
  end;

resourcestring
  WelcomeTagline = 'A Pascal-first IDE for Free Pascal and Lazarus';
  WelcomeStartHeading = 'Start';
  WelcomeOpenFile = 'Open File...';
  WelcomeNewFromTemplate = 'New from Template...';
  WelcomeRecentHeading = 'Recent';
  WelcomeNoRecentFiles = 'Files you open appear here.';
  WelcomeToolchainHeading = 'Toolchain';
  WelcomeShortcutsHeading = 'Shortcuts';
  WelcomeStatusReady = 'Ready';
  WelcomeStatusLimited = 'Limited';
  WelcomeStatusNeedsSetup = 'Needs setup';
  WelcomeStatusMissing = 'Missing';
  WelcomeStatusIncompatible = 'Incompatible';
  WelcomeStatusUnsupported = 'Unsupported';
  WelcomeShortcutCommandCenter = 'Command Center';
  WelcomeShortcutSideBar = 'Side bar';
  WelcomeShortcutPanel = 'Panel';
  WelcomeShortcutNextTab = 'Next tab';
  WelcomeShortcutCodeAndForm = 'Code and form';
  WelcomeRecoveryHeading = 'Recover';
  WelcomeRecoverLink = 'Recover';
  WelcomeDiscardLink = 'Discard';

function BuildWelcomePage(const AFacts: TTyWelcomeFacts;
  const APalette: TTyWelcomePalette): TTyWelcomeSections;
function WelcomeHtmlEscape(const AText: string): string;
function ParseWelcomeLink(const AHref: string; out AAction: TTyWelcomeAction;
  out AIndex: Integer): Boolean;

implementation

const
  WelcomeRecentLimit = 10;
  WelcomeLinkOpenFile = 'tyfpcode:open-file';
  WelcomeLinkNewFromTemplate = 'tyfpcode:new-from-template';
  WelcomeLinkRecentPrefix = 'tyfpcode:recent:';
  WelcomeLinkRecoverPrefix = 'tyfpcode:recover/';
  WelcomeLinkDiscardRecoveryPrefix = 'tyfpcode:discard-recovery/';
  WelcomeGap = '&nbsp;&nbsp;';
  WelcomeLineBreak = '<br>';

function WelcomeHtmlEscape(const AText: string): string;
begin
  Result := StringReplace(AText, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

function Coloured(const AColour, AText: string): string;
begin
  Result := '<font color=' + AColour + '>' + AText + '</font>';
end;

function Heading(const AText: string): string;
begin
  Result := '<b>' + WelcomeHtmlEscape(AText) + '</b>' + WelcomeLineBreak;
end;

function Link(const AHref, AText: string): string;
begin
  Result := '<a href="' + AHref + '">' + WelcomeHtmlEscape(AText) + '</a>';
end;

function StatusWord(AHealth: TTyCapabilityHealth;
  const APalette: TTyWelcomePalette): string;
begin
  case AHealth of
    tchReady: Result := Coloured(APalette.Ready, WelcomeStatusReady);
    tchDegraded: Result := Coloured(APalette.Warning, WelcomeStatusLimited);
    tchNeedsConfiguration:
      Result := Coloured(APalette.Warning, WelcomeStatusNeedsSetup);
    tchMissing: Result := Coloured(APalette.Error, WelcomeStatusMissing);
    tchIncompatible:
      Result := Coloured(APalette.Error, WelcomeStatusIncompatible);
  else
    Result := Coloured(APalette.Muted, WelcomeStatusUnsupported);
  end;
end;

function Shortcut(const AKeys, AMeaning: string;
  const APalette: TTyWelcomePalette): string;
begin
  Result := Coloured(APalette.Muted, WelcomeHtmlEscape(AKeys)) + WelcomeGap +
    WelcomeHtmlEscape(AMeaning) + WelcomeLineBreak;
end;

function BuildWelcomePage(const AFacts: TTyWelcomeFacts;
  const APalette: TTyWelcomePalette): TTyWelcomeSections;
var
  Index: Integer;
  Capability: TTyCapabilityId;
  Report: TTyCapabilityReport;
  Path: string;
begin
  Result.Header := '<font size=20><b>TyFPCode</b></font>' + WelcomeLineBreak +
    Coloured(APalette.Muted, WelcomeHtmlEscape(WelcomeTagline) + WelcomeGap +
    WelcomeHtmlEscape(AFacts.Version));

  Result.Start := Heading(WelcomeStartHeading) +
    Link(WelcomeLinkOpenFile, WelcomeOpenFile) + WelcomeLineBreak +
    Link(WelcomeLinkNewFromTemplate, WelcomeNewFromTemplate);

  Result.Recent := Heading(WelcomeRecentHeading);
  if Length(AFacts.RecentPaths) = 0 then
    Result.Recent := Result.Recent + Coloured(APalette.Muted,
      WelcomeHtmlEscape(WelcomeNoRecentFiles))
  else
    for Index := 0 to High(AFacts.RecentPaths) do
    begin
      if Index = WelcomeRecentLimit then
        Break;
      Path := AFacts.RecentPaths[Index];
      Result.Recent := Result.Recent +
        Link(WelcomeLinkRecentPrefix + IntToStr(Index), ExtractFileName(Path)) +
        WelcomeGap + Coloured(APalette.Muted,
        WelcomeHtmlEscape(ExtractFileDir(Path))) + WelcomeLineBreak;
    end;

  Result.Recovery := '';
  if Length(AFacts.Recoverable) > 0 then
  begin
    Result.Recovery := Heading(WelcomeRecoveryHeading);
    for Index := 0 to High(AFacts.Recoverable) do
      Result.Recovery := Result.Recovery + '<b>' + WelcomeHtmlEscape(
        ExtractFileName(AFacts.Recoverable[Index].Path)) + '</b>' + WelcomeGap +
        Coloured(APalette.Muted, WelcomeHtmlEscape(
        AFacts.Recoverable[Index].Delta)) + WelcomeLineBreak +
        Coloured(APalette.Muted, WelcomeHtmlEscape(
        AFacts.Recoverable[Index].Reason)) + WelcomeLineBreak +
        Link(WelcomeLinkRecoverPrefix + IntToStr(Index), WelcomeRecoverLink) +
        WelcomeGap + Link(WelcomeLinkDiscardRecoveryPrefix + IntToStr(Index),
        WelcomeDiscardLink) + WelcomeLineBreak;
  end;

  Result.Toolchain := Heading(WelcomeToolchainHeading);
  if AFacts.ToolchainDetail <> '' then
    Result.Toolchain := Result.Toolchain + Coloured(APalette.Muted,
      WelcomeHtmlEscape(AFacts.ToolchainDetail)) + WelcomeLineBreak;
  for Capability := Low(TTyCapabilityId) to High(TTyCapabilityId) do
  begin
    Report := AFacts.Capabilities[Capability];
    Result.Toolchain := Result.Toolchain + StatusWord(Report.Health, APalette) +
      WelcomeGap + '<b>' + WelcomeHtmlEscape(CapabilityDisplayName(Capability)) +
      '</b>' + WelcomeGap + WelcomeHtmlEscape(Report.Reason) + WelcomeLineBreak;
    if not Report.IsAvailable and (Report.RepairHint <> '') then
      Result.Toolchain := Result.Toolchain + Coloured(APalette.Muted,
        WelcomeHtmlEscape(Report.RepairHint)) + WelcomeLineBreak;
  end;

  Result.Shortcuts := Heading(WelcomeShortcutsHeading) +
    Shortcut('Ctrl+Shift+P', WelcomeShortcutCommandCenter, APalette) +
    Shortcut('Ctrl+B', WelcomeShortcutSideBar, APalette) +
    Shortcut('Ctrl+Shift+J', WelcomeShortcutPanel, APalette) +
    Shortcut('Ctrl+Tab', WelcomeShortcutNextTab, APalette) +
    Shortcut('F12', WelcomeShortcutCodeAndForm, APalette);
end;

function ParseLinkIndex(const AHref, APrefix: string;
  out AIndex: Integer): Boolean;
var
  Tail: string;
begin
  AIndex := -1;
  Tail := Copy(AHref, Length(APrefix) + 1, MaxInt);
  Result := (Tail <> '') and TryStrToInt(Tail, AIndex) and (AIndex >= 0) and
    (Tail[1] <> '+');
  if not Result then
    AIndex := -1;
end;

function ParseWelcomeLink(const AHref: string; out AAction: TTyWelcomeAction;
  out AIndex: Integer): Boolean;
begin
  AAction := waNone;
  AIndex := -1;
  Result := True;
  if AHref = WelcomeLinkOpenFile then
    AAction := waOpenFile
  else if AHref = WelcomeLinkNewFromTemplate then
    AAction := waNewFromTemplate
  else if Copy(AHref, 1, Length(WelcomeLinkRecentPrefix)) =
    WelcomeLinkRecentPrefix then
  begin
    Result := ParseLinkIndex(AHref, WelcomeLinkRecentPrefix, AIndex);
    if Result then
      AAction := waOpenRecent;
  end
  else if Copy(AHref, 1, Length(WelcomeLinkRecoverPrefix)) =
    WelcomeLinkRecoverPrefix then
  begin
    Result := ParseLinkIndex(AHref, WelcomeLinkRecoverPrefix, AIndex);
    if Result then
      AAction := waRecover;
  end
  else if Copy(AHref, 1, Length(WelcomeLinkDiscardRecoveryPrefix)) =
    WelcomeLinkDiscardRecoveryPrefix then
  begin
    Result := ParseLinkIndex(AHref, WelcomeLinkDiscardRecoveryPrefix, AIndex);
    if Result then
      AAction := waDiscardRecovery;
  end
  else
    Result := False;
end;

end.
