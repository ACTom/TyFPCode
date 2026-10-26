unit test_termlinks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.term.links;

type
  TTerminalLinkTests = class(TTestCase)
  published
    procedure EveryPercentEscapeStaysVerbatim;
    procedure EveryLocatedPercentEscapeStaysVerbatim;
    procedure EmptyUriIsNone;
    procedure HttpUriIsUrl;
    procedure FileUriIsFile;
    procedure AbsolutePathIsFile;
    procedure ReportNamesKindAndUri;
    procedure NoneUriNeverOpens;
    procedure HttpUriOpensVerbatim;
    procedure FileSchemeOpensWithStrippedPath;
    procedure DrivePathOpensVerbatim;
    procedure AbsolutePathOpensVerbatim;
    procedure DrivePathWithLineAndColumnSplits;
    procedure AbsolutePathWithLineDefaultsColumn;
    procedure SuffixWithoutDigitsOpensWholePath;
    procedure DriveLetterColonIsNotALocation;
    procedure ZeroLineIsNotALocation;
    procedure DrivePathWithParenLineAndColumnSplits;
    procedure AbsolutePathWithParenLineDefaultsColumn;
    procedure ParenWithoutDigitsOpensWholePath;
    procedure ParenZeroLineIsNotALocation;
    procedure ParenExtraCommaIsNotALocation;
    procedure BareRelativeWithLineAndColumnSplits;
    procedure BareRelativeWithParenDefaultsColumn;
    procedure BareWordWithoutLocationStaysNone;
    procedure DotlessLocationStaysNone;
    procedure BareDotlessDirColonStaysNone;
    procedure BareDotlessDirParenStaysNone;
    procedure BareDotlessDirQueryStaysNone;
    procedure UnknownSchemeWithSuffixStaysNone;
    procedure UncPathIsFile;
    procedure UncPathWithLineAndColumnSplits;
    procedure UncPathWithParenDefaultsColumn;
    procedure SingleLeadingBackslashStaysNone;
    procedure BareDoubleBackslashStaysNone;
    procedure FileSchemeUncResolvesToUncPath;
    procedure FileSchemeUncWithColonLocationResolvesAndSplits;
    procedure FileSchemeUncWithParenDefaultsColumn;
    procedure FileSchemeLocalhostResolvesToLocalPath;
    procedure UppercaseFileSchemeClassifiesAsFile;
    procedure MixedCaseFileSchemeClassifiesAsFile;
    procedure UppercaseLocalhostResolvesToLocalPath;
    procedure BareParenPairQueryStaysNone;
    procedure BareParenPairFragmentStaysNone;
    procedure BareParenSingleQueryStaysNone;
    procedure FileSchemeBareHostResolvesToServerRoot;
    procedure SpaceBeforeParenSplitsAndTrims;
    procedure SpacedPathWithSpaceParenSplits;
    procedure ParenInnerSpacesSplit;
    procedure SpaceParenClassifiesAsFile;
    procedure SpaceOnlyInsideParenStaysWhole;
    procedure BareRelativeSpaceParenSplits;
    procedure SpaceBeforeColonSplitsAndTrims;
    procedure SpacedPathWithSpaceColonSplits;
    procedure ColonInnerSpacesSplit;
    procedure SpaceColonClassifiesAsFile;
    procedure SpaceOnlyInsideColonStaysWhole;
    procedure BareRelativeSpaceColonSplits;
    procedure BareMixColonParenStaysWhole;
    procedure DriveMixColonParenStaysWhole;
    procedure SpacedDriveMixColonParenStaysWhole;
    procedure DriveParenWithoutColonStillSplits;
    procedure BareReverseMixStaysWhole;
    procedure DriveReverseMixStaysWhole;
    procedure SpacedDriveReverseMixStaysWhole;
    procedure NonLocationParenWithColonStillSplits;
    procedure BareStackedParenStaysWhole;
    procedure DriveStackedParenStaysWhole;
    procedure SpacedDriveStackedParenStaysWhole;
    procedure NonLocationParenStackStillSplits;
    procedure BareTripleColonStaysWhole;
    procedure DriveTripleColonStaysWhole;
    procedure SpacedDriveTripleColonStaysWhole;
    procedure NonLocationTripleColonStillSplits;
    procedure BareFourSegmentStaysWhole;
    procedure DriveFourSegmentStaysWhole;
    procedure SpacedDriveFourSegmentStaysWhole;
    procedure ExtendedFourSegmentStaysWhole;
    procedure BareFiveSegmentStaysWhole;
    procedure DriveFiveSegmentStaysWhole;
    procedure SpacedDriveFiveSegmentStaysWhole;
    procedure ExtendedFiveSegmentStaysWhole;
    procedure BareSixSegmentStaysWhole;
    procedure DriveSixSegmentStaysWhole;
    procedure SpacedDriveSixSegmentStaysWhole;
    procedure ExtendedSixSegmentStaysWhole;
    procedure BareSevenSegmentStaysWhole;
    procedure DriveSevenSegmentStaysWhole;
    procedure SpacedDriveSevenSegmentStaysWhole;
    procedure ExtendedSevenSegmentStaysWhole;
    procedure BareQuerySuffixSplits;
    procedure BareFragmentSuffixSplits;
    procedure DriveQuerySuffixSplits;
    procedure SingleQuerySuffixSplits;
    procedure FileSchemePercent20Decodes;
    procedure DrivePercent20Decodes;
    procedure BarePercent20Decodes;
    procedure Percent20WithLocationDecodes;
    procedure FileSchemePercent2DDecodes;
    procedure DrivePercent2DDecodes;
    procedure BarePercent2DDecodes;
    procedure DrivePercent5FDecodes;
    procedure FileSchemePercent5FDecodes;
    procedure LowercasePercent5FDecodes;
    procedure DrivePercent5FLowercaseDecodes;
    procedure FileSchemePercent7EDecodes;
    procedure DrivePercent7EDecodes;
    procedure LowercasePercent7EDecodes;
    procedure BarePercent7EDecodes;
    procedure LowercaseHexDecodes;
    procedure FileSchemePercent2BDecodes;
    procedure DrivePercent2BDecodes;
    procedure BarePercent2BDecodes;
    procedure LowercasePercent2BDecodes;
    procedure FileSchemePercent2EDecodes;
    procedure DrivePercent2EDecodes;
    procedure LowercasePercent2EDecodes;
    procedure BarePercent2EDecodes;
    procedure DrivePercent2DLowercaseDecodes;
    procedure BarePercent2DLowercaseDecodes;
    procedure DrivePercent2ELowercaseDecodes;
    procedure BarePercent2ELowercaseDecodes;
    procedure BarePercent5FDecodes;
    procedure BarePercent5FLowercaseDecodes;
    procedure DrivePercent7ELowercaseDecodes;
    procedure BarePercent7ELowercaseDecodes;
    procedure DrivePercent2BLowercaseDecodes;
    procedure BarePercent2BLowercaseDecodes;
    procedure BareColonSpaceInsideDigitsStaysWhole;
    procedure DriveColonSpaceInsideDigitsStaysWhole;
    procedure ColonPairSpaceInsideLineStaysWhole;
    procedure ColonPairSpaceInsideColumnStaysWhole;
    procedure ParenSpaceInsideDigitsStaysWhole;
    procedure ParenCommaSpaceInsideDigitsStaysWhole;
    procedure BareColonTabInsideDigitsStaysWhole;
    procedure DriveColonTabInsideDigitsStaysWhole;
    procedure ColonPairTabInsideLineStaysWhole;
    procedure ColonPairTabInsideColumnStaysWhole;
    procedure ParenTabInsideDigitsStaysWhole;
    procedure ParenCommaTabInsideDigitsStaysWhole;
    procedure HttpPortStaysUrl;
    procedure HttpsPortStaysUrl;
    procedure HttpPortRootStaysUrl;
    procedure HttpPortUpperSchemeStaysUrl;
    procedure HttpIpv6PortStaysUrl;
    procedure HttpIpv6UserinfoStaysUrl;
    procedure HttpIpv6UserPasswordStaysUrl;
    procedure HttpIpv6UserinfoNoPortStaysUrl;
    procedure HttpIpv6UserinfoUpperSchemeStaysUrl;
    procedure HttpIpv6ZoneStaysUrl;
    procedure HttpIpv6ZonePortStaysUrl;
    procedure HttpIpv6ZoneUserinfoStaysUrl;
    procedure HttpIpv6ZoneUpperSchemeStaysUrl;
    procedure HttpIpv6ZoneEncodedStaysUrl;
    procedure HttpIpv6ZoneEncodedPortStaysUrl;
    procedure HttpIpv6ZoneEncodedUserinfoStaysUrl;
    procedure HttpIpv6ZoneEncodedUpperSchemeStaysUrl;
    procedure BareIpv6ZoneStaysNone;
    procedure BareIpv6ZonePortStaysNone;
    procedure BareIpv6ZoneEncodedStaysNone;
    procedure BareIpv6ZoneWithPathStaysNone;
    procedure BareIpv6LoopbackStaysNone;
    procedure BareIpv6WithPortStaysNone;
    procedure BareIpv6FullStaysNone;
    procedure BareIpv6PortQueryStaysNone;
    procedure BareIpv6PortFragmentStaysNone;
    procedure BareIpv6FullQueryStaysNone;
    procedure BareIpv6ZonePortQueryStaysNone;
    procedure BareIpv6ZonePortFragmentStaysNone;
    procedure BareIpv6ZoneEncodedPortQueryStaysNone;
    procedure BareIpv6ZoneEncodedPortFragmentStaysNone;
    procedure BareIpv6ZoneQueryStaysNone;
    procedure BareIpv6ZoneEncodedQueryStaysNone;
    procedure DriveParenPairQueryStaysFile;
    procedure DriveParenPairFragmentStaysFile;
    procedure AbsoluteParenPairQueryStaysFile;
    procedure UncParenPairQueryStaysFile;
    procedure FileSchemeParenPairQueryStaysFile;
    procedure DriveParenSingleQueryStaysFile;
    procedure AbsoluteParenPairFragmentStaysFile;
    procedure UncParenPairFragmentStaysFile;
    procedure FileSchemeParenPairFragmentStaysFile;
    procedure AbsoluteParenSingleQueryStaysFile;
    procedure UncParenSingleQueryStaysFile;
    procedure FileSchemeParenSingleQueryStaysFile;
    procedure AbsoluteQuerySuffixStaysFile;
    procedure AbsoluteFragmentSuffixStaysFile;
    procedure UncQuerySuffixStaysFile;
    procedure UncFragmentSuffixStaysFile;
    procedure FileSchemeQuerySuffixStaysFile;
    procedure FileSchemeFragmentSuffixStaysFile;
    procedure AbsoluteSingleQueryStaysFile;
    procedure AbsoluteSingleFragmentStaysFile;
    procedure UncSingleQueryStaysFile;
    procedure UncSingleFragmentStaysFile;
    procedure FileSchemeSingleQueryStaysFile;
    procedure FileSchemeSingleFragmentStaysFile;
    procedure DriveSingleQueryStaysFile;
    procedure DriveSingleFragmentStaysFile;
    procedure DriveParenSingleFragmentStaysFile;
    procedure AbsoluteParenSingleFragmentStaysFile;
    procedure UncParenSingleFragmentStaysFile;
    procedure FileSchemeParenSingleFragmentStaysFile;
    procedure BareQuerySuffixStaysFile;
    procedure BareFragmentSuffixStaysFile;
    procedure BareSingleQueryStaysFile;
    procedure BareSingleFragmentStaysFile;
    procedure BareQuerySuffixAltStaysFile;
    procedure BareFragmentSuffixAltStaysFile;
    procedure BareParenSingleFragmentStaysNone;
    procedure BareParenPairQueryAltStaysNone;
    procedure BareParenPairFragmentAltStaysNone;
    procedure BareParenSingleQueryAltStaysNone;
    procedure BareParenSingleFragmentAltStaysNone;
    procedure BareParenPairFragmentAlt2StaysNone;
    procedure BareParenPairQueryAlt2StaysNone;
    procedure BareParenPairFragmentAlt3StaysNone;
    procedure BareParenSingleQueryAlt2StaysNone;
    procedure BareParenSingleFragmentAlt2StaysNone;
    procedure BareParenPairQueryAlt3StaysNone;
    procedure BareParenPairFragmentAlt4StaysNone;
    procedure BareParenPairQueryAlt4StaysNone;
    procedure BareParenPairFragmentAlt5StaysNone;
    procedure BareParenSingleQueryAlt3StaysNone;
    procedure BareParenSingleFragmentAlt3StaysNone;
    procedure BareParenPairQueryAlt5StaysNone;
    procedure BareParenPairFragmentAlt6StaysNone;
    procedure BareParenPairQueryAlt6StaysNone;
    procedure BareParenPairFragmentAlt7StaysNone;
    procedure BareParenSingleQueryAlt4StaysNone;
    procedure BareParenSingleFragmentAlt4StaysNone;
    procedure BareParenPairQueryAlt7StaysNone;
    procedure BareParenPairFragmentAlt8StaysNone;
    procedure BareParenPairQueryAlt8StaysNone;
    procedure BareParenPairFragmentAlt9StaysNone;
    procedure BareParenSingleQueryAlt5StaysNone;
    procedure BareParenSingleFragmentAlt5StaysNone;
    procedure BareParenPairQueryAlt9StaysNone;
    procedure BareParenPairFragmentAlt10StaysNone;
    procedure BareParenPairQueryAlt10StaysNone;
    procedure BareParenPairFragmentAlt11StaysNone;
    procedure BareParenSingleQueryAlt6StaysNone;
    procedure BareParenSingleFragmentAlt6StaysNone;
    procedure BareParenPairQueryAlt11StaysNone;
    procedure BareParenPairFragmentAlt12StaysNone;
    procedure BareParenPairQueryAlt12StaysNone;
    procedure BareParenPairFragmentAlt13StaysNone;
    procedure BareParenSingleQueryAlt7StaysNone;
    procedure BareParenSingleFragmentAlt7StaysNone;
    procedure BareParenPairQueryAlt13StaysNone;
    procedure BareParenPairFragmentAlt14StaysNone;
    procedure BareParenPairQueryAlt14StaysNone;
    procedure BareParenPairFragmentAlt15StaysNone;
    procedure BareParenSingleQueryAlt8StaysNone;
    procedure BareParenSingleFragmentAlt8StaysNone;
    procedure BareParenPairQueryAlt15StaysNone;
    procedure BareParenPairFragmentAlt16StaysNone;
    procedure BareParenPairQueryAlt16StaysNone;
    procedure BareParenPairFragmentAlt17StaysNone;
    procedure BareParenSingleQueryAlt9StaysNone;
    procedure BareParenSingleFragmentAlt9StaysNone;
    procedure BareParenPairQueryAlt17StaysNone;
    procedure BareParenPairFragmentAlt18StaysNone;
    procedure BareParenPairQueryAlt18StaysNone;
    procedure BareParenPairFragmentAlt19StaysNone;
    procedure BareParenSingleQueryAlt10StaysNone;
    procedure BareParenSingleFragmentAlt10StaysNone;
    procedure BareParenPairQueryAlt19StaysNone;
    procedure BareParenPairFragmentAlt20StaysNone;
    procedure BareParenPairQueryAlt20StaysNone;
    procedure BareParenPairFragmentAlt21StaysNone;
    procedure BareParenSingleQueryAlt11StaysNone;
    procedure BareParenSingleFragmentAlt11StaysNone;
    procedure BareParenPairQueryAlt21StaysNone;
    procedure BareParenPairFragmentAlt22StaysNone;
    procedure BareParenPairQueryAlt22StaysNone;
    procedure BareParenPairFragmentAlt23StaysNone;
    procedure BareParenSingleQueryAlt12StaysNone;
    procedure BareParenSingleFragmentAlt12StaysNone;
    procedure BareParenPairQueryAlt23StaysNone;
    procedure BareParenPairFragmentAlt24StaysNone;
    procedure BareParenPairQueryAlt24StaysNone;
    procedure BareParenPairFragmentAlt25StaysNone;
    procedure BareParenSingleQueryAlt13StaysNone;
    procedure BareParenSingleFragmentAlt13StaysNone;
    procedure BareParenPairQueryAlt25StaysNone;
    procedure BareParenPairFragmentAlt26StaysNone;
    procedure BareParenPairQueryAlt26StaysNone;
    procedure BareParenPairFragmentAlt27StaysNone;
    procedure BareParenSingleQueryAlt14StaysNone;
    procedure BareParenSingleFragmentAlt14StaysNone;
    procedure BareParenPairQueryAlt27StaysNone;
    procedure BareParenPairFragmentAlt28StaysNone;
    procedure BareParenPairQueryAlt28StaysNone;
    procedure BareParenPairFragmentAlt29StaysNone;
    procedure BareParenSingleQueryAlt15StaysNone;
    procedure BareParenSingleFragmentAlt15StaysNone;
    procedure BareParenPairQueryAlt29StaysNone;
    procedure BareParenPairFragmentAlt30StaysNone;
  end;

implementation

procedure TTerminalLinkTests.EmptyUriIsNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('')));
end;

procedure TTerminalLinkTests.HttpUriIsUrl;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://example.com/docs')));
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('HTTPS://example.com/docs')));
end;

procedure TTerminalLinkTests.HttpPortStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://example.com:8080/docs')));
  AssertEquals('Link url: http://example.com:8080/docs',
    FormatTerminalLinkReport('http://example.com:8080/docs', tlkUrl));
  AssertTrue(TryResolveTerminalLinkOpen('http://example.com:8080/docs', Target, Kind));
  AssertEquals('http://example.com:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpsPortStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('https://example.com:8443/docs')));
  AssertEquals('Link url: https://example.com:8443/docs',
    FormatTerminalLinkReport('https://example.com:8443/docs', tlkUrl));
  AssertTrue(TryResolveTerminalLinkOpen('https://example.com:8443/docs', Target, Kind));
  AssertEquals('https://example.com:8443/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpPortRootStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://example.com:8080')));
  AssertTrue(TryResolveTerminalLinkOpen('http://example.com:8080', Target, Kind));
  AssertEquals('http://example.com:8080', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpPortUpperSchemeStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('HTTP://example.com:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('HTTP://example.com:8080/docs', Target, Kind));
  AssertEquals('HTTP://example.com:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6PortStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://[::1]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://[::1]:8080/docs', Target, Kind));
  AssertEquals('http://[::1]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6UserinfoStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://user@[::1]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://user@[::1]:8080/docs', Target, Kind));
  AssertEquals('http://user@[::1]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6UserPasswordStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://user:pass@[::1]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://user:pass@[::1]:8080/docs', Target, Kind));
  AssertEquals('http://user:pass@[::1]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6UserinfoNoPortStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://user@[2001:db8::1]/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://user@[2001:db8::1]/docs', Target, Kind));
  AssertEquals('http://user@[2001:db8::1]/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6UserinfoUpperSchemeStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('HTTP://user@[::1]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('HTTP://user@[::1]:8080/docs', Target, Kind));
  AssertEquals('HTTP://user@[::1]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZoneStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://[fe80::1%eth0]/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://[fe80::1%eth0]/docs', Target, Kind));
  AssertEquals('http://[fe80::1%eth0]/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZonePortStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://[fe80::1%eth0]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://[fe80::1%eth0]:8080/docs', Target, Kind));
  AssertEquals('http://[fe80::1%eth0]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZoneUserinfoStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://user@[fe80::1%eth0]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://user@[fe80::1%eth0]:8080/docs', Target, Kind));
  AssertEquals('http://user@[fe80::1%eth0]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZoneUpperSchemeStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('HTTP://[fe80::1%eth0]/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('HTTP://[fe80::1%eth0]/docs', Target, Kind));
  AssertEquals('HTTP://[fe80::1%eth0]/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZoneEncodedStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://[fe80::1%25eth0]/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://[fe80::1%25eth0]/docs', Target, Kind));
  AssertEquals('http://[fe80::1%25eth0]/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZoneEncodedPortStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://[fe80::1%25eth0]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://[fe80::1%25eth0]:8080/docs', Target, Kind));
  AssertEquals('http://[fe80::1%25eth0]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZoneEncodedUserinfoStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('http://user@[fe80::1%25eth0]:8080/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('http://user@[fe80::1%25eth0]:8080/docs', Target, Kind));
  AssertEquals('http://user@[fe80::1%25eth0]:8080/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpIpv6ZoneEncodedUpperSchemeStaysUrl;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkUrl),
    Ord(ClassifyTerminalLink('HTTP://[fe80::1%25eth0]/docs')));
  AssertTrue(TryResolveTerminalLinkOpen('HTTP://[fe80::1%25eth0]/docs', Target, Kind));
  AssertEquals('HTTP://[fe80::1%25eth0]/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.BareIpv6ZoneStaysNone;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%eth0]')));
  AssertFalse(TryResolveTerminalLinkOpen('[fe80::1%eth0]', Target, Kind));
end;

procedure TTerminalLinkTests.BareIpv6ZonePortStaysNone;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%eth0]:8080')));
  AssertFalse(TrySplitTerminalFileLocation('[fe80::1%eth0]:8080', SplitPath, SplitLine, SplitColumn));
  AssertEquals('[fe80::1%eth0]:8080', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertFalse(TryResolveTerminalLinkOpen('[fe80::1%eth0]:8080', Target, Kind));
end;

procedure TTerminalLinkTests.BareIpv6ZoneEncodedStaysNone;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%25eth0]')));
  AssertFalse(TryResolveTerminalLinkOpen('[fe80::1%25eth0]', Target, Kind));
end;

procedure TTerminalLinkTests.BareIpv6ZoneWithPathStaysNone;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%eth0]/docs')));
  AssertFalse(TryResolveTerminalLinkOpen('[fe80::1%eth0]/docs', Target, Kind));
end;

procedure TTerminalLinkTests.BareIpv6LoopbackStaysNone;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[::1]')));
  AssertFalse(TryResolveTerminalLinkOpen('[::1]', Target, Kind));
end;

procedure TTerminalLinkTests.BareIpv6WithPortStaysNone;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[::1]:8080')));
  AssertFalse(TrySplitTerminalFileLocation('[::1]:8080', SplitPath, SplitLine, SplitColumn));
  AssertEquals('[::1]:8080', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertFalse(TryResolveTerminalLinkOpen('[::1]:8080', Target, Kind));
end;

procedure TTerminalLinkTests.BareIpv6FullStaysNone;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[2001:db8::1]')));
  AssertFalse(TryResolveTerminalLinkOpen('[2001:db8::1]', Target, Kind));
end;

procedure TTerminalLinkTests.BareIpv6PortQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[::1]:8080?x=1')));
end;

procedure TTerminalLinkTests.BareIpv6PortFragmentStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[::1]:8080#frag')));
end;

procedure TTerminalLinkTests.BareIpv6FullQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[2001:db8::1]?x=1')));
end;

procedure TTerminalLinkTests.BareIpv6ZonePortQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%eth0]:8080?x=1')));
end;

procedure TTerminalLinkTests.BareIpv6ZonePortFragmentStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%eth0]:8080#frag')));
end;

procedure TTerminalLinkTests.BareIpv6ZoneEncodedPortQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%25eth0]:8080?x=1')));
end;

procedure TTerminalLinkTests.BareIpv6ZoneEncodedPortFragmentStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%25eth0]:8080#frag')));
end;

procedure TTerminalLinkTests.BareIpv6ZoneQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%eth0]?x=1')));
end;

procedure TTerminalLinkTests.BareIpv6ZoneEncodedQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('[fe80::1%25eth0]?x=1')));
end;

procedure TTerminalLinkTests.DriveParenPairQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('C:\work\unit.pas(3,2)?x=1')));
end;

procedure TTerminalLinkTests.DriveParenPairFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('C:\work\unit.pas(3,2)#frag')));
end;

procedure TTerminalLinkTests.AbsoluteParenPairQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas(3,2)?x=1')));
end;

procedure TTerminalLinkTests.UncParenPairQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas(3,2)?x=1')));
end;

procedure TTerminalLinkTests.FileSchemeParenPairQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas(3,2)?x=1')));
end;

procedure TTerminalLinkTests.DriveParenSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('C:\work\unit.pas(3)?x=1')));
end;

procedure TTerminalLinkTests.AbsoluteParenPairFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas(3,2)#frag')));
end;

procedure TTerminalLinkTests.UncParenPairFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas(3,2)#frag')));
end;

procedure TTerminalLinkTests.FileSchemeParenPairFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas(3,2)#frag')));
end;

procedure TTerminalLinkTests.AbsoluteParenSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas(3)?x=1')));
end;

procedure TTerminalLinkTests.UncParenSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas(3)?x=1')));
end;

procedure TTerminalLinkTests.FileSchemeParenSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas(3)?x=1')));
end;

procedure TTerminalLinkTests.AbsoluteQuerySuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas:3:2?x=1')));
end;

procedure TTerminalLinkTests.AbsoluteFragmentSuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas:3:2#frag')));
end;

procedure TTerminalLinkTests.UncQuerySuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas:3:2?x=1')));
end;

procedure TTerminalLinkTests.UncFragmentSuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas:3:2#frag')));
end;

procedure TTerminalLinkTests.FileSchemeQuerySuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas:3:2?x=1')));
end;

procedure TTerminalLinkTests.FileSchemeFragmentSuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas:3:2#frag')));
end;

procedure TTerminalLinkTests.AbsoluteSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas:3?x=1')));
end;

procedure TTerminalLinkTests.AbsoluteSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas:3#frag')));
end;

procedure TTerminalLinkTests.UncSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas:3?x=1')));
end;

procedure TTerminalLinkTests.UncSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas:3#frag')));
end;

procedure TTerminalLinkTests.FileSchemeSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas:3?x=1')));
end;

procedure TTerminalLinkTests.FileSchemeSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas:3#frag')));
end;

procedure TTerminalLinkTests.DriveSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('C:\work\unit.pas:3?x=1')));
end;

procedure TTerminalLinkTests.DriveSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('C:\work\unit.pas:3#frag')));
end;

procedure TTerminalLinkTests.DriveParenSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('C:\work\unit.pas(3)#frag')));
end;

procedure TTerminalLinkTests.AbsoluteParenSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas(3)#frag')));
end;

procedure TTerminalLinkTests.UncParenSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('\\server\share\unit.pas(3)#frag')));
end;

procedure TTerminalLinkTests.FileSchemeParenSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas(3)#frag')));
end;

procedure TTerminalLinkTests.BareQuerySuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('bareq.pas:3:2?x=1')));
end;

procedure TTerminalLinkTests.BareFragmentSuffixStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('baref.pas:3:2#frag')));
end;

procedure TTerminalLinkTests.BareSingleQueryStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('baresq.pas:3?x=1')));
end;

procedure TTerminalLinkTests.BareSingleFragmentStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('baresf.pas:3#frag')));
end;

procedure TTerminalLinkTests.BareQuerySuffixAltStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('bareq2.pas:4:5?x=1')));
end;

procedure TTerminalLinkTests.BareFragmentSuffixAltStaysFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('baref2.pas:4:5#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf.pas(3)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAltStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq2.pas(4,5)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAltStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf2.pas(4,5)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAltStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq2.pas(4)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAltStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf2.pas(4)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt2StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf3.pas(5,6)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt2StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq3.pas(6,7)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt3StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf4.pas(6,7)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt2StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq3.pas(6)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt2StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf3.pas(6)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt3StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq4.pas(7,8)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt4StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf5.pas(7,8)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt4StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq5.pas(8,9)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt5StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf6.pas(8,9)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt3StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq4.pas(8)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt3StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf4.pas(8)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt5StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq6.pas(9,10)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt6StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf7.pas(9,10)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt6StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq7.pas(10,11)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt7StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf8.pas(10,11)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt4StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq5.pas(10)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt4StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf5.pas(10)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt7StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq8.pas(11,12)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt8StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf9.pas(11,12)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt8StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq9.pas(12,13)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt9StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf10.pas(12,13)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt5StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq6.pas(12)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt5StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf6.pas(12)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt9StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq10.pas(13,14)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt10StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf11.pas(13,14)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt10StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq11.pas(14,15)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt11StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf12.pas(14,15)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt6StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq7.pas(14)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt6StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf7.pas(14)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt11StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq12.pas(15,16)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt12StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf13.pas(15,16)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt12StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq13.pas(16,17)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt13StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf14.pas(16,17)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt7StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq8.pas(15)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt7StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf8.pas(15)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt13StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq14.pas(17,18)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt14StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf15.pas(17,18)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt14StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq15.pas(18,19)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt15StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf16.pas(18,19)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt8StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq9.pas(16)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt8StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf9.pas(16)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt15StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq16.pas(19,20)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt16StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf17.pas(19,20)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt16StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq17.pas(20,21)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt17StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf18.pas(20,21)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt9StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq10.pas(17)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt9StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf10.pas(17)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt17StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq18.pas(21,22)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt18StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf19.pas(21,22)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt18StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq19.pas(22,23)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt19StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf20.pas(22,23)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt10StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq11.pas(18)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt10StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf11.pas(18)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt19StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq20.pas(23,24)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt20StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf21.pas(23,24)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt20StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq21.pas(24,25)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt21StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf22.pas(24,25)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt11StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq12.pas(19)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt11StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf12.pas(19)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt21StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq22.pas(25,26)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt22StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf23.pas(25,26)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt22StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq23.pas(26,27)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt23StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf24.pas(26,27)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt12StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq13.pas(20)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt12StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf13.pas(20)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt23StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq24.pas(27,28)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt24StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf25.pas(27,28)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt24StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq25.pas(28,29)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt25StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf26.pas(28,29)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt13StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq14.pas(21)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt13StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf14.pas(21)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt25StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq26.pas(29,30)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt26StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf27.pas(29,30)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt26StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq27.pas(30,31)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt27StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf28.pas(30,31)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt14StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq15.pas(22)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt14StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf15.pas(22)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt27StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq28.pas(31,32)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt28StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf29.pas(31,32)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt28StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq29.pas(32,33)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt29StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf30.pas(32,33)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryAlt15StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsq16.pas(23)?x=1')));
end;

procedure TTerminalLinkTests.BareParenSingleFragmentAlt15StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('barepsf16.pas(23)#frag')));
end;

procedure TTerminalLinkTests.BareParenPairQueryAlt29StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppq30.pas(33,34)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentAlt30StaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('bareppf31.pas(33,34)#frag')));
end;

procedure TTerminalLinkTests.FileUriIsFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('file:///C:/work/unit.pas')));
end;

procedure TTerminalLinkTests.AbsolutePathIsFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('C:\work\unit.pas')));
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('/home/user/unit.pas')));
end;

procedure TTerminalLinkTests.ReportNamesKindAndUri;
begin
  AssertEquals('Link url: http://example.com/docs',
    FormatTerminalLinkReport('http://example.com/docs', tlkUrl));
  AssertEquals('Link file: C:\work\unit.pas',
    FormatTerminalLinkReport('C:\work\unit.pas', tlkFile));
  AssertEquals('Link none: ',
    FormatTerminalLinkReport('', tlkNone));
end;

procedure TTerminalLinkTests.NoneUriNeverOpens;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertFalse(TryResolveTerminalLinkOpen('', Target, Kind));
  AssertEquals('', Target);
  AssertEquals(Ord(tlkNone), Ord(Kind));
end;

procedure TTerminalLinkTests.HttpUriOpensVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('http://example.com/docs', Target, Kind));
  AssertEquals('http://example.com/docs', Target);
  AssertEquals(Ord(tlkUrl), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemeOpensWithStrippedPath;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file:///C:/work/unit.pas', Target, Kind));
  AssertEquals('/C:/work/unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePathOpensVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas', Target, Kind));
  AssertEquals('C:\work\unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.AbsolutePathOpensVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('/home/user/unit.pas', Target, Kind));
  AssertEquals('/home/user/unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePathWithLineAndColumnSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\work\unit.pas:12:3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
end;

procedure TTerminalLinkTests.AbsolutePathWithLineDefaultsColumn;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('/home/user/unit.pas:7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.SuffixWithoutDigitsOpensWholePath;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas:abc', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas:abc', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.DriveLetterColonIsNotALocation;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ZeroLineIsNotALocation;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas:0', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas:0', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePathWithParenLineAndColumnSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\work\unit.pas(12,3)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
end;

procedure TTerminalLinkTests.AbsolutePathWithParenLineDefaultsColumn;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('/home/user/unit.pas(7)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.ParenWithoutDigitsOpensWholePath;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas(abc)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas(abc)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ParenZeroLineIsNotALocation;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas(0,3)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas(0,3)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ParenExtraCommaIsNotALocation;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas(12,3,4)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas(12,3,4)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareRelativeWithLineAndColumnSplits;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('unit.pas:12:3')));
  AssertTrue(TryResolveTerminalLinkOpen('unit.pas:12:3', Target, Kind));
  AssertEquals('unit.pas:12:3', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation('unit.pas:12:3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
end;

procedure TTerminalLinkTests.BareRelativeWithParenDefaultsColumn;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('unit.pas(7)')));
  AssertTrue(TrySplitTerminalFileLocation('unit.pas(7)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.BareWordWithoutLocationStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('notes')));
end;

procedure TTerminalLinkTests.DotlessLocationStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('12:34')));
end;

procedure TTerminalLinkTests.BareDotlessDirColonStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('docs/setup:3:2')));
end;

procedure TTerminalLinkTests.BareDotlessDirParenStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('docs/setup(3,2)')));
end;

procedure TTerminalLinkTests.BareDotlessDirQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('docs/setup:3:2?x=1')));
end;

procedure TTerminalLinkTests.UnknownSchemeWithSuffixStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('ftp://host/unit.pas:3')));
end;

procedure TTerminalLinkTests.UncPathIsFile;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('\\server\share\unit.pas')));
  AssertTrue(TryResolveTerminalLinkOpen('\\server\share\unit.pas', Target, Kind));
  AssertEquals('\\server\share\unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.UncPathWithLineAndColumnSplits;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('\\server\share\unit.pas:12:3')));
  AssertTrue(TryResolveTerminalLinkOpen('\\server\share\unit.pas:12:3', Target, Kind));
  AssertEquals('\\server\share\unit.pas:12:3', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation('\\server\share\unit.pas:12:3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\server\share\unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
end;

procedure TTerminalLinkTests.UncPathWithParenDefaultsColumn;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('\\server\share\unit.pas(7)')));
  AssertTrue(TrySplitTerminalFileLocation('\\server\share\unit.pas(7)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\server\share\unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.SingleLeadingBackslashStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('\share\unit.pas:3')));
end;

procedure TTerminalLinkTests.BareDoubleBackslashStaysNone;
begin
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('\\')));
end;

procedure TTerminalLinkTests.FileSchemeUncResolvesToUncPath;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('file://server/share/unit.pas')));
  AssertTrue(TryResolveTerminalLinkOpen('file://server/share/unit.pas', Target, Kind));
  AssertEquals('\\server\share\unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemeUncWithColonLocationResolvesAndSplits;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://server/share/unit.pas:12:3', Target, Kind));
  AssertEquals('\\server\share\unit.pas:12:3', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\server\share\unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemeUncWithParenDefaultsColumn;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://server/share/unit.pas(7)', Target, Kind));
  AssertEquals('\\server\share\unit.pas(7)', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\server\share\unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemeLocalhostResolvesToLocalPath;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://localhost/C:/work/unit.pas', Target, Kind));
  AssertEquals('/C:/work/unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.UppercaseFileSchemeClassifiesAsFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('FILE://C:/work/unit.pas')));
end;

procedure TTerminalLinkTests.MixedCaseFileSchemeClassifiesAsFile;
begin
  AssertEquals(Ord(tlkFile),
    Ord(ClassifyTerminalLink('File://C:/work/unit.pas')));
end;

procedure TTerminalLinkTests.UppercaseLocalhostResolvesToLocalPath;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://LOCALHOST/C:/work/unit.pas', Target, Kind));
  AssertEquals('/C:/work/unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BareParenPairQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('unit.pas(3,2)?x=1')));
end;

procedure TTerminalLinkTests.BareParenPairFragmentStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('unit.pas(3,2)#frag')));
end;

procedure TTerminalLinkTests.BareParenSingleQueryStaysNone;
begin
  AssertEquals(Ord(tlkNone),
    Ord(ClassifyTerminalLink('unit.pas(3)?x=1')));
end;

procedure TTerminalLinkTests.FileSchemeBareHostResolvesToServerRoot;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://server', Target, Kind));
  AssertEquals('\\server', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpaceBeforeParenSplitsAndTrims;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\work\unit.pas (12,3)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
end;

procedure TTerminalLinkTests.SpacedPathWithSpaceParenSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\My Projects\unit.pas (3,2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\My Projects\unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.ParenInnerSpacesSplit;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('/home/user/unit.pas(12, 3)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('/home/user/unit.pas( 7 )', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.SpaceParenClassifiesAsFile;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas (12,3)')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas (12,3)', Target, Kind));
  AssertEquals('C:\work\unit.pas (12,3)', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpaceOnlyInsideParenStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas( )', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas( )', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareRelativeSpaceParenSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas (7)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.SpaceBeforeColonSplitsAndTrims;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\work\unit.pas :12:3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
end;

procedure TTerminalLinkTests.SpacedPathWithSpaceColonSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\My Projects\unit.pas :3:2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\My Projects\unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.ColonInnerSpacesSplit;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('/home/user/unit.pas:12 : 3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas', SplitPath);
  AssertEquals(12, SplitLine);
  AssertEquals(3, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('unit.pas : 7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.SpaceColonClassifiesAsFile;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas :12:3')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas :12:3', Target, Kind));
  AssertEquals('C:\work\unit.pas :12:3', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpaceOnlyInsideColonStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas: :3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas: :3', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareRelativeSpaceColonSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas :7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(7, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.BareMixColonParenStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:3(2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:3(2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas:3(2)')));
end;

procedure TTerminalLinkTests.DriveMixColonParenStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:3(2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:3(2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas:3(2)')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas:3(2)', Target, Kind));
  AssertEquals('C:\work\unit.pas:3(2)', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveMixColonParenStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas :3 (2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas :3 (2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.DriveParenWithoutColonStillSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\work\unit.pas(3,2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas(3,2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:3(2)', SplitPath, SplitLine, SplitColumn));
end;

procedure TTerminalLinkTests.BareReverseMixStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas(3):2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas(3):2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas(3):2')));
end;

procedure TTerminalLinkTests.DriveReverseMixStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas(3):2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas(3):2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas(3):2')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas(3):2', Target, Kind));
  AssertEquals('C:\work\unit.pas(3):2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveReverseMixStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas (3) : 2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas (3) : 2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.NonLocationParenWithColonStillSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas(foo):2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas(foo)', SplitPath);
  AssertEquals(2, SplitLine);
  AssertEquals(1, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas(3):2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas(3):2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas(foo):2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas(foo)', SplitPath);
  AssertEquals(2, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.BareStackedParenStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas(3)(2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas(3)(2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas(3)(2)')));
end;

procedure TTerminalLinkTests.DriveStackedParenStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas(3)(2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas(3)(2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas(3)(2)')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas(3)(2)', Target, Kind));
  AssertEquals('C:\work\unit.pas(3)(2)', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveStackedParenStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas (3) (2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas (3) (2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.NonLocationParenStackStillSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas(foo)(2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas(foo)', SplitPath);
  AssertEquals(2, SplitLine);
  AssertEquals(1, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas(3)(2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas(3)(2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas(foo)(2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas(foo)', SplitPath);
  AssertEquals(2, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.BareTripleColonStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:3:2:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:3:2:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas:3:2:4')));
end;

procedure TTerminalLinkTests.DriveTripleColonStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:3:2:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:3:2:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas:3:2:4')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas:3:2:4', Target, Kind));
  AssertEquals('C:\work\unit.pas:3:2:4', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveTripleColonStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas :3:2:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas :3:2:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.NonLocationTripleColonStillSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas(foo):2:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas(foo)', SplitPath);
  AssertEquals(2, SplitLine);
  AssertEquals(4, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:3:2:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas:3:2:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas(foo):2:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas(foo)', SplitPath);
  AssertEquals(2, SplitLine);
  AssertEquals(4, SplitColumn);
end;

procedure TTerminalLinkTests.BareFourSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas:1:2:3:4')));
end;

procedure TTerminalLinkTests.DriveFourSegmentStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:1:2:3:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:1:2:3:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas:1:2:3:4')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas:1:2:3:4', Target, Kind));
  AssertEquals('C:\work\unit.pas:1:2:3:4', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveFourSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas :1:2:3:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas :1:2:3:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ExtendedFourSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2:3:4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas:1:2:3:4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(2, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4:5', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4:5', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareFiveSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4:5', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4:5', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas:1:2:3:4:5')));
end;

procedure TTerminalLinkTests.DriveFiveSegmentStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:1:2:3:4:5', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:1:2:3:4:5', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas:1:2:3:4:5')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas:1:2:3:4:5', Target, Kind));
  AssertEquals('C:\work\unit.pas:1:2:3:4:5', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveFiveSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas :1:2:3:4:5', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas :1:2:3:4:5', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ExtendedFiveSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2:3:4:5', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas:1:2:3:4:5', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(2, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4:5:6', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4:5:6', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareSixSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4:5:6', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4:5:6', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas:1:2:3:4:5:6')));
end;

procedure TTerminalLinkTests.DriveSixSegmentStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:1:2:3:4:5:6', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:1:2:3:4:5:6', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas:1:2:3:4:5:6')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas:1:2:3:4:5:6', Target, Kind));
  AssertEquals('C:\work\unit.pas:1:2:3:4:5:6', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveSixSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas :1:2:3:4:5:6', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas :1:2:3:4:5:6', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ExtendedSixSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2:3:4:5:6', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas:1:2:3:4:5:6', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(2, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4:5:6:7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4:5:6:7', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareSevenSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4:5:6:7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4:5:6:7', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkNone), Ord(ClassifyTerminalLink('unit.pas:1:2:3:4:5:6:7')));
end;

procedure TTerminalLinkTests.DriveSevenSegmentStaysWhole;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:1:2:3:4:5:6:7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:1:2:3:4:5:6:7', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas:1:2:3:4:5:6:7')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas:1:2:3:4:5:6:7', Target, Kind));
  AssertEquals('C:\work\unit.pas:1:2:3:4:5:6:7', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SpacedDriveSevenSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas :1:2:3:4:5:6:7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas :1:2:3:4:5:6:7', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ExtendedSevenSegmentStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2:3:4:5:6:7', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas:1:2:3:4:5:6:7', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
  AssertTrue(TrySplitTerminalFileLocation('\\?\C:\work\unit.pas:1:2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('\\?\C:\work\unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(2, SplitColumn);
  AssertFalse(TrySplitTerminalFileLocation('unit.pas:1:2:3:4:5:6:7:8', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas:1:2:3:4:5:6:7:8', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareQuerySuffixSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas:3:2?x=1', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.BareFragmentSuffixSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas:3:2#frag', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.DriveQuerySuffixSplits;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('C:\work\unit.pas:3:2?x=1', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
  AssertEquals(Ord(tlkFile), Ord(ClassifyTerminalLink('C:\work\unit.pas:3:2?x=1')));
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\unit.pas:3:2?x=1', Target, Kind));
  AssertEquals('C:\work\unit.pas:3:2?x=1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.SingleQuerySuffixSplits;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TrySplitTerminalFileLocation('unit.pas:3?x=1', SplitPath, SplitLine, SplitColumn));
  AssertEquals('unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent20Decodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/my%20work/my%20unit.pas', Target, Kind));
  AssertEquals('C:/my work/my unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent20Decodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\my%20work\unit.pas', Target, Kind));
  AssertEquals('C:\my work\unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent20Decodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%20work/unit.pas:3:2', Target, Kind));
  AssertEquals('my work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.Percent20WithLocationDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/my%20work/unit.pas:3:2', Target, Kind));
  AssertEquals('C:/my work/unit.pas:3:2', Target);
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/my work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent2DDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2Dunit.pas', Target, Kind));
  AssertEquals('C:/work/my-unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent2DDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%2Dunit.pas', Target, Kind));
  AssertEquals('C:\work\my-unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent2DDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%2Dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my-work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my-work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent5FDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%5Funit.pas', Target, Kind));
  AssertEquals('C:\work\my_unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent5FDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Funit.pas', Target, Kind));
  AssertEquals('C:/work/my_unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.LowercasePercent5FDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5funit.pas', Target, Kind));
  AssertEquals('C:/work/my_unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent5FLowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%5funit.pas', Target, Kind));
  AssertEquals('C:\work\my_unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent7EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Eunit.pas', Target, Kind));
  AssertEquals('C:/work/my~unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent7EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%7Eunit.pas', Target, Kind));
  AssertEquals('C:\work\my~unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.LowercasePercent7EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7eunit.pas', Target, Kind));
  AssertEquals('C:/work/my~unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent7EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%7Ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my~work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my~work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercaseHexDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2dunit.pas', Target, Kind));
  AssertEquals('C:/work/my-unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent2BDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2Bunit.pas', Target, Kind));
  AssertEquals('C:/work/my+unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent2BDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%2Bunit.pas', Target, Kind));
  AssertEquals('C:\work\my+unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent2BDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%2Bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my+work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my+work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent2BDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2bunit.pas', Target, Kind));
  AssertEquals('C:/work/my+unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent2EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2Eunit.pas', Target, Kind));
  AssertEquals('C:/work/my.unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent2EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%2Eunit.pas', Target, Kind));
  AssertEquals('C:\work\my.unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.LowercasePercent2EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2eunit.pas', Target, Kind));
  AssertEquals('C:/work/my.unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent2EDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%2Ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my.work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my.work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent2DLowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%2dunit.pas', Target, Kind));
  AssertEquals('C:\work\my-unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent2DLowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%2dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my-work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my-work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent2ELowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%2eunit.pas', Target, Kind));
  AssertEquals('C:\work\my.unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent2ELowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%2ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my.work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my.work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.BarePercent5FDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%5Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my_work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my_work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.BarePercent5FLowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%5fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my_work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my_work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent7ELowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%7eunit.pas', Target, Kind));
  AssertEquals('C:\work\my~unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent7ELowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%7ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my~work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my~work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent2BLowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%2bunit.pas', Target, Kind));
  AssertEquals('C:\work\my+unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent2BLowercaseDecodes;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%2bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my+work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my+work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.BareColonSpaceInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('mywork/unit.pas:1 2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('mywork/unit.pas:1 2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.DriveColonSpaceInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:1 2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:1 2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ColonPairSpaceInsideLineStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas:1 2:3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas:1 2:3', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ColonPairSpaceInsideColumnStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas:12:3 4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas:12:3 4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ParenSpaceInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas(1 2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas(1 2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ParenCommaSpaceInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas(12,3 4)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas(12,3 4)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.BareColonTabInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('mywork/unit.pas:1'#9'2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('mywork/unit.pas:1'#9'2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.DriveColonTabInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('C:\work\unit.pas:1'#9'2', SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\unit.pas:1'#9'2', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ColonPairTabInsideLineStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas:1'#9'2:3', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas:1'#9'2:3', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ColonPairTabInsideColumnStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas:12:3'#9'4', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas:12:3'#9'4', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ParenTabInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas(1'#9'2)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas(1'#9'2)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

procedure TTerminalLinkTests.ParenCommaTabInsideDigitsStaysWhole;
var
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertFalse(TrySplitTerminalFileLocation('/home/user/unit.pas(12,3'#9'4)', SplitPath, SplitLine, SplitColumn));
  AssertEquals('/home/user/unit.pas(12,3'#9'4)', SplitPath);
  AssertEquals(0, SplitLine);
  AssertEquals(0, SplitColumn);
end;

type
  TTyVerbatimCase = record
    Input: string;
    Target: string;
  end;

  TTyLocatedVerbatimCase = record
    Input: string;
    Target: string;
    Path: string;
    Line: Integer;
    Column: Integer;
  end;

const
  VerbatimCases: array[0..405] of TTyVerbatimCase = (
    (Input: 'file://C:/work/unit.pas'; Target: 'C:/work/unit.pas'),
    (Input: 'C:/work/my+unit.pas'; Target: 'C:/work/my+unit.pas'),
    (Input: 'file://C:/work/my%3Aunit.pas'; Target: 'C:/work/my%3Aunit.pas'),
    (Input: 'C:\work\my%3Aunit.pas'; Target: 'C:\work\my%3Aunit.pas'),
    (Input: 'file://C:/work/my%3aunit.pas'; Target: 'C:/work/my%3aunit.pas'),
    (Input: 'file://C:/work/my%2Funit.pas'; Target: 'C:/work/my%2Funit.pas'),
    (Input: 'C:\work\my%2Funit.pas'; Target: 'C:\work\my%2Funit.pas'),
    (Input: 'file://C:/work/my%2funit.pas'; Target: 'C:/work/my%2funit.pas'),
    (Input: 'file://C:/work/my%23unit.pas'; Target: 'C:/work/my%23unit.pas'),
    (Input: 'C:\work\my%23unit.pas'; Target: 'C:\work\my%23unit.pas'),
    (Input: 'file://C:/work/my%23unit.pas'; Target: 'C:/work/my%23unit.pas'),
    (Input: 'file://C:/work/my%3Funit.pas'; Target: 'C:/work/my%3Funit.pas'),
    (Input: 'C:\work\my%3Funit.pas'; Target: 'C:\work\my%3Funit.pas'),
    (Input: 'file://C:/work/my%3funit.pas'; Target: 'C:/work/my%3funit.pas'),
    (Input: 'file://C:/work/my%00unit.pas'; Target: 'C:/work/my%00unit.pas'),
    (Input: 'C:\work\my%00unit.pas'; Target: 'C:\work\my%00unit.pas'),
    (Input: 'file://C:/work/my%00unit.pas'; Target: 'C:/work/my%00unit.pas'),
    (Input: 'file://C:/work/my%25unit.pas'; Target: 'C:/work/my%25unit.pas'),
    (Input: 'C:\work\my%25unit.pas'; Target: 'C:\work\my%25unit.pas'),
    (Input: 'file://C:/work/my%25unit.pas'; Target: 'C:/work/my%25unit.pas'),
    (Input: 'file://C:/work/my%unit.pas'; Target: 'C:/work/my%unit.pas'),
    (Input: 'C:\work\my%unit.pas'; Target: 'C:\work\my%unit.pas'),
    (Input: 'file://C:/work/my%41unit.pas'; Target: 'C:/work/my%41unit.pas'),
    (Input: 'file://C:/work/my%61unit.pas'; Target: 'C:/work/my%61unit.pas'),
    (Input: 'file://C:/work/myunit%.pas'; Target: 'C:/work/myunit%.pas'),
    (Input: 'C:\work\myunit%.pas'; Target: 'C:\work\myunit%.pas'),
    (Input: 'file://C:/work/my%4unit.pas'; Target: 'C:/work/my%4unit.pas'),
    (Input: 'file://C:/work/my%4Gunit.pas'; Target: 'C:/work/my%4Gunit.pas'),
    (Input: 'file://C:/work/my%42unit.pas'; Target: 'C:/work/my%42unit.pas'),
    (Input: 'C:\work\my%42unit.pas'; Target: 'C:\work\my%42unit.pas'),
    (Input: 'file://C:/work/my%62unit.pas'; Target: 'C:/work/my%62unit.pas'),
    (Input: 'file://C:/work/my%43unit.pas'; Target: 'C:/work/my%43unit.pas'),
    (Input: 'C:\work\my%43unit.pas'; Target: 'C:\work\my%43unit.pas'),
    (Input: 'file://C:/work/my%63unit.pas'; Target: 'C:/work/my%63unit.pas'),
    (Input: 'file://C:/work/my%44unit.pas'; Target: 'C:/work/my%44unit.pas'),
    (Input: 'C:\work\my%44unit.pas'; Target: 'C:\work\my%44unit.pas'),
    (Input: 'file://C:/work/my%64unit.pas'; Target: 'C:/work/my%64unit.pas'),
    (Input: 'file://C:/work/my%45unit.pas'; Target: 'C:/work/my%45unit.pas'),
    (Input: 'C:\work\my%45unit.pas'; Target: 'C:\work\my%45unit.pas'),
    (Input: 'file://C:/work/my%65unit.pas'; Target: 'C:/work/my%65unit.pas'),
    (Input: 'file://C:/work/my%46unit.pas'; Target: 'C:/work/my%46unit.pas'),
    (Input: 'C:\work\my%46unit.pas'; Target: 'C:\work\my%46unit.pas'),
    (Input: 'file://C:/work/my%66unit.pas'; Target: 'C:/work/my%66unit.pas'),
    (Input: 'file://C:/work/my%47unit.pas'; Target: 'C:/work/my%47unit.pas'),
    (Input: 'C:\work\my%47unit.pas'; Target: 'C:\work\my%47unit.pas'),
    (Input: 'file://C:/work/my%67unit.pas'; Target: 'C:/work/my%67unit.pas'),
    (Input: 'file://C:/work/my%48unit.pas'; Target: 'C:/work/my%48unit.pas'),
    (Input: 'C:\work\my%48unit.pas'; Target: 'C:\work\my%48unit.pas'),
    (Input: 'file://C:/work/my%68unit.pas'; Target: 'C:/work/my%68unit.pas'),
    (Input: 'file://C:/work/my%49unit.pas'; Target: 'C:/work/my%49unit.pas'),
    (Input: 'C:\work\my%49unit.pas'; Target: 'C:\work\my%49unit.pas'),
    (Input: 'file://C:/work/my%69unit.pas'; Target: 'C:/work/my%69unit.pas'),
    (Input: 'file://C:/work/my%4Aunit.pas'; Target: 'C:/work/my%4Aunit.pas'),
    (Input: 'C:\work\my%4Aunit.pas'; Target: 'C:\work\my%4Aunit.pas'),
    (Input: 'file://C:/work/my%6Aunit.pas'; Target: 'C:/work/my%6Aunit.pas'),
    (Input: 'file://C:/work/my%4Bunit.pas'; Target: 'C:/work/my%4Bunit.pas'),
    (Input: 'C:\work\my%4Bunit.pas'; Target: 'C:\work\my%4Bunit.pas'),
    (Input: 'file://C:/work/my%6Bunit.pas'; Target: 'C:/work/my%6Bunit.pas'),
    (Input: 'file://C:/work/my%4Cunit.pas'; Target: 'C:/work/my%4Cunit.pas'),
    (Input: 'C:\work\my%4Cunit.pas'; Target: 'C:\work\my%4Cunit.pas'),
    (Input: 'file://C:/work/my%6Cunit.pas'; Target: 'C:/work/my%6Cunit.pas'),
    (Input: 'file://C:/work/my%4Dunit.pas'; Target: 'C:/work/my%4Dunit.pas'),
    (Input: 'C:\work\my%4Dunit.pas'; Target: 'C:\work\my%4Dunit.pas'),
    (Input: 'file://C:/work/my%6Dunit.pas'; Target: 'C:/work/my%6Dunit.pas'),
    (Input: 'file://C:/work/my%4Eunit.pas'; Target: 'C:/work/my%4Eunit.pas'),
    (Input: 'C:\work\my%4Eunit.pas'; Target: 'C:\work\my%4Eunit.pas'),
    (Input: 'file://C:/work/my%6Eunit.pas'; Target: 'C:/work/my%6Eunit.pas'),
    (Input: 'file://C:/work/my%4Funit.pas'; Target: 'C:/work/my%4Funit.pas'),
    (Input: 'C:\work\my%4Funit.pas'; Target: 'C:\work\my%4Funit.pas'),
    (Input: 'file://C:/work/my%6Funit.pas'; Target: 'C:/work/my%6Funit.pas'),
    (Input: 'file://C:/work/my%50unit.pas'; Target: 'C:/work/my%50unit.pas'),
    (Input: 'C:\work\my%50unit.pas'; Target: 'C:\work\my%50unit.pas'),
    (Input: 'file://C:/work/my%70unit.pas'; Target: 'C:/work/my%70unit.pas'),
    (Input: 'file://C:/work/my%51unit.pas'; Target: 'C:/work/my%51unit.pas'),
    (Input: 'C:\work\my%51unit.pas'; Target: 'C:\work\my%51unit.pas'),
    (Input: 'file://C:/work/my%71unit.pas'; Target: 'C:/work/my%71unit.pas'),
    (Input: 'file://C:/work/my%52unit.pas'; Target: 'C:/work/my%52unit.pas'),
    (Input: 'C:\work\my%52unit.pas'; Target: 'C:\work\my%52unit.pas'),
    (Input: 'file://C:/work/my%72unit.pas'; Target: 'C:/work/my%72unit.pas'),
    (Input: 'file://C:/work/my%53unit.pas'; Target: 'C:/work/my%53unit.pas'),
    (Input: 'C:\work\my%53unit.pas'; Target: 'C:\work\my%53unit.pas'),
    (Input: 'file://C:/work/my%73unit.pas'; Target: 'C:/work/my%73unit.pas'),
    (Input: 'file://C:/work/my%54unit.pas'; Target: 'C:/work/my%54unit.pas'),
    (Input: 'C:\work\my%54unit.pas'; Target: 'C:\work\my%54unit.pas'),
    (Input: 'file://C:/work/my%74unit.pas'; Target: 'C:/work/my%74unit.pas'),
    (Input: 'file://C:/work/my%55unit.pas'; Target: 'C:/work/my%55unit.pas'),
    (Input: 'C:\work\my%55unit.pas'; Target: 'C:\work\my%55unit.pas'),
    (Input: 'file://C:/work/my%75unit.pas'; Target: 'C:/work/my%75unit.pas'),
    (Input: 'file://C:/work/my%56unit.pas'; Target: 'C:/work/my%56unit.pas'),
    (Input: 'C:\work\my%56unit.pas'; Target: 'C:\work\my%56unit.pas'),
    (Input: 'file://C:/work/my%76unit.pas'; Target: 'C:/work/my%76unit.pas'),
    (Input: 'file://C:/work/my%57unit.pas'; Target: 'C:/work/my%57unit.pas'),
    (Input: 'C:\work\my%57unit.pas'; Target: 'C:\work\my%57unit.pas'),
    (Input: 'file://C:/work/my%77unit.pas'; Target: 'C:/work/my%77unit.pas'),
    (Input: 'file://C:/work/my%58unit.pas'; Target: 'C:/work/my%58unit.pas'),
    (Input: 'C:\work\my%58unit.pas'; Target: 'C:\work\my%58unit.pas'),
    (Input: 'file://C:/work/my%78unit.pas'; Target: 'C:/work/my%78unit.pas'),
    (Input: 'file://C:/work/my%59unit.pas'; Target: 'C:/work/my%59unit.pas'),
    (Input: 'C:\work\my%59unit.pas'; Target: 'C:\work\my%59unit.pas'),
    (Input: 'file://C:/work/my%79unit.pas'; Target: 'C:/work/my%79unit.pas'),
    (Input: 'file://C:/work/my%5Aunit.pas'; Target: 'C:/work/my%5Aunit.pas'),
    (Input: 'C:\work\my%5Aunit.pas'; Target: 'C:\work\my%5Aunit.pas'),
    (Input: 'file://C:/work/my%7Aunit.pas'; Target: 'C:/work/my%7Aunit.pas'),
    (Input: 'file://C:/work/my%5Bunit.pas'; Target: 'C:/work/my%5Bunit.pas'),
    (Input: 'C:\work\my%5Bunit.pas'; Target: 'C:\work\my%5Bunit.pas'),
    (Input: 'file://C:/work/my%7Bunit.pas'; Target: 'C:/work/my%7Bunit.pas'),
    (Input: 'file://C:/work/my%5Cunit.pas'; Target: 'C:/work/my%5Cunit.pas'),
    (Input: 'C:\work\my%5Cunit.pas'; Target: 'C:\work\my%5Cunit.pas'),
    (Input: 'file://C:/work/my%7Cunit.pas'; Target: 'C:/work/my%7Cunit.pas'),
    (Input: 'file://C:/work/my%5Dunit.pas'; Target: 'C:/work/my%5Dunit.pas'),
    (Input: 'C:\work\my%5Dunit.pas'; Target: 'C:\work\my%5Dunit.pas'),
    (Input: 'file://C:/work/my%7Dunit.pas'; Target: 'C:/work/my%7Dunit.pas'),
    (Input: 'file://C:/work/my%5Eunit.pas'; Target: 'C:/work/my%5Eunit.pas'),
    (Input: 'C:\work\my%5Eunit.pas'; Target: 'C:\work\my%5Eunit.pas'),
    (Input: 'file://C:/work/my%5eunit.pas'; Target: 'C:/work/my%5eunit.pas'),
    (Input: 'file://C:/work/my%60unit.pas'; Target: 'C:/work/my%60unit.pas'),
    (Input: 'C:\work\my%60unit.pas'; Target: 'C:\work\my%60unit.pas'),
    (Input: 'C:\work\my%61unit.pas'; Target: 'C:\work\my%61unit.pas'),
    (Input: 'C:\work\my%62unit.pas'; Target: 'C:\work\my%62unit.pas'),
    (Input: 'C:\work\my%63unit.pas'; Target: 'C:\work\my%63unit.pas'),
    (Input: 'C:\work\my%64unit.pas'; Target: 'C:\work\my%64unit.pas'),
    (Input: 'C:\work\my%65unit.pas'; Target: 'C:\work\my%65unit.pas'),
    (Input: 'C:\work\my%66unit.pas'; Target: 'C:\work\my%66unit.pas'),
    (Input: 'C:\work\my%67unit.pas'; Target: 'C:\work\my%67unit.pas'),
    (Input: 'C:\work\my%68unit.pas'; Target: 'C:\work\my%68unit.pas'),
    (Input: 'C:\work\my%69unit.pas'; Target: 'C:\work\my%69unit.pas'),
    (Input: 'C:\work\my%6Aunit.pas'; Target: 'C:\work\my%6Aunit.pas'),
    (Input: 'C:\work\my%6Bunit.pas'; Target: 'C:\work\my%6Bunit.pas'),
    (Input: 'C:\work\my%6Cunit.pas'; Target: 'C:\work\my%6Cunit.pas'),
    (Input: 'C:\work\my%6Dunit.pas'; Target: 'C:\work\my%6Dunit.pas'),
    (Input: 'C:\work\my%6Eunit.pas'; Target: 'C:\work\my%6Eunit.pas'),
    (Input: 'C:\work\my%6Funit.pas'; Target: 'C:\work\my%6Funit.pas'),
    (Input: 'C:\work\my%70unit.pas'; Target: 'C:\work\my%70unit.pas'),
    (Input: 'C:\work\my%71unit.pas'; Target: 'C:\work\my%71unit.pas'),
    (Input: 'C:\work\my%72unit.pas'; Target: 'C:\work\my%72unit.pas'),
    (Input: 'C:\work\my%73unit.pas'; Target: 'C:\work\my%73unit.pas'),
    (Input: 'C:\work\my%74unit.pas'; Target: 'C:\work\my%74unit.pas'),
    (Input: 'C:\work\my%75unit.pas'; Target: 'C:\work\my%75unit.pas'),
    (Input: 'C:\work\my%76unit.pas'; Target: 'C:\work\my%76unit.pas'),
    (Input: 'C:\work\my%77unit.pas'; Target: 'C:\work\my%77unit.pas'),
    (Input: 'C:\work\my%78unit.pas'; Target: 'C:\work\my%78unit.pas'),
    (Input: 'C:\work\my%79unit.pas'; Target: 'C:\work\my%79unit.pas'),
    (Input: 'C:\work\my%7Aunit.pas'; Target: 'C:\work\my%7Aunit.pas'),
    (Input: 'C:\work\my%7Bunit.pas'; Target: 'C:\work\my%7Bunit.pas'),
    (Input: 'C:\work\my%7Cunit.pas'; Target: 'C:\work\my%7Cunit.pas'),
    (Input: 'C:\work\my%7Dunit.pas'; Target: 'C:\work\my%7Dunit.pas'),
    (Input: 'file://C:/work/my%7Funit.pas'; Target: 'C:/work/my%7Funit.pas'),
    (Input: 'C:\work\my%7Funit.pas'; Target: 'C:\work\my%7Funit.pas'),
    (Input: 'file://C:/work/my%80unit.pas'; Target: 'C:/work/my%80unit.pas'),
    (Input: 'C:\work\my%80unit.pas'; Target: 'C:\work\my%80unit.pas'),
    (Input: 'file://C:/work/my%81unit.pas'; Target: 'C:/work/my%81unit.pas'),
    (Input: 'C:\work\my%81unit.pas'; Target: 'C:\work\my%81unit.pas'),
    (Input: 'file://C:/work/my%82unit.pas'; Target: 'C:/work/my%82unit.pas'),
    (Input: 'C:\work\my%82unit.pas'; Target: 'C:\work\my%82unit.pas'),
    (Input: 'file://C:/work/my%83unit.pas'; Target: 'C:/work/my%83unit.pas'),
    (Input: 'C:\work\my%83unit.pas'; Target: 'C:\work\my%83unit.pas'),
    (Input: 'file://C:/work/my%84unit.pas'; Target: 'C:/work/my%84unit.pas'),
    (Input: 'C:\work\my%84unit.pas'; Target: 'C:\work\my%84unit.pas'),
    (Input: 'file://C:/work/my%85unit.pas'; Target: 'C:/work/my%85unit.pas'),
    (Input: 'C:\work\my%85unit.pas'; Target: 'C:\work\my%85unit.pas'),
    (Input: 'file://C:/work/my%86unit.pas'; Target: 'C:/work/my%86unit.pas'),
    (Input: 'C:\work\my%86unit.pas'; Target: 'C:\work\my%86unit.pas'),
    (Input: 'file://C:/work/my%87unit.pas'; Target: 'C:/work/my%87unit.pas'),
    (Input: 'C:\work\my%87unit.pas'; Target: 'C:\work\my%87unit.pas'),
    (Input: 'file://C:/work/my%88unit.pas'; Target: 'C:/work/my%88unit.pas'),
    (Input: 'C:\work\my%88unit.pas'; Target: 'C:\work\my%88unit.pas'),
    (Input: 'file://C:/work/my%89unit.pas'; Target: 'C:/work/my%89unit.pas'),
    (Input: 'C:\work\my%89unit.pas'; Target: 'C:\work\my%89unit.pas'),
    (Input: 'file://C:/work/my%8Aunit.pas'; Target: 'C:/work/my%8Aunit.pas'),
    (Input: 'C:\work\my%8Aunit.pas'; Target: 'C:\work\my%8Aunit.pas'),
    (Input: 'file://C:/work/my%8Bunit.pas'; Target: 'C:/work/my%8Bunit.pas'),
    (Input: 'C:\work\my%8Bunit.pas'; Target: 'C:\work\my%8Bunit.pas'),
    (Input: 'file://C:/work/my%8Cunit.pas'; Target: 'C:/work/my%8Cunit.pas'),
    (Input: 'C:\work\my%8Cunit.pas'; Target: 'C:\work\my%8Cunit.pas'),
    (Input: 'file://C:/work/my%8Dunit.pas'; Target: 'C:/work/my%8Dunit.pas'),
    (Input: 'C:\work\my%8Dunit.pas'; Target: 'C:\work\my%8Dunit.pas'),
    (Input: 'file://C:/work/my%8Eunit.pas'; Target: 'C:/work/my%8Eunit.pas'),
    (Input: 'C:\work\my%8Eunit.pas'; Target: 'C:\work\my%8Eunit.pas'),
    (Input: 'file://C:/work/my%8Funit.pas'; Target: 'C:/work/my%8Funit.pas'),
    (Input: 'C:\work\my%8Funit.pas'; Target: 'C:\work\my%8Funit.pas'),
    (Input: 'file://C:/work/my%90unit.pas'; Target: 'C:/work/my%90unit.pas'),
    (Input: 'C:\work\my%90unit.pas'; Target: 'C:\work\my%90unit.pas'),
    (Input: 'file://C:/work/my%91unit.pas'; Target: 'C:/work/my%91unit.pas'),
    (Input: 'C:\work\my%91unit.pas'; Target: 'C:\work\my%91unit.pas'),
    (Input: 'file://C:/work/my%92unit.pas'; Target: 'C:/work/my%92unit.pas'),
    (Input: 'C:\work\my%92unit.pas'; Target: 'C:\work\my%92unit.pas'),
    (Input: 'file://C:/work/my%93unit.pas'; Target: 'C:/work/my%93unit.pas'),
    (Input: 'C:\work\my%93unit.pas'; Target: 'C:\work\my%93unit.pas'),
    (Input: 'file://C:/work/my%94unit.pas'; Target: 'C:/work/my%94unit.pas'),
    (Input: 'C:\work\my%94unit.pas'; Target: 'C:\work\my%94unit.pas'),
    (Input: 'file://C:/work/my%95unit.pas'; Target: 'C:/work/my%95unit.pas'),
    (Input: 'C:\work\my%95unit.pas'; Target: 'C:\work\my%95unit.pas'),
    (Input: 'file://C:/work/my%96unit.pas'; Target: 'C:/work/my%96unit.pas'),
    (Input: 'C:\work\my%96unit.pas'; Target: 'C:\work\my%96unit.pas'),
    (Input: 'file://C:/work/my%97unit.pas'; Target: 'C:/work/my%97unit.pas'),
    (Input: 'C:\work\my%97unit.pas'; Target: 'C:\work\my%97unit.pas'),
    (Input: 'file://C:/work/my%98unit.pas'; Target: 'C:/work/my%98unit.pas'),
    (Input: 'C:\work\my%98unit.pas'; Target: 'C:\work\my%98unit.pas'),
    (Input: 'file://C:/work/my%99unit.pas'; Target: 'C:/work/my%99unit.pas'),
    (Input: 'C:\work\my%99unit.pas'; Target: 'C:\work\my%99unit.pas'),
    (Input: 'file://C:/work/my%9Aunit.pas'; Target: 'C:/work/my%9Aunit.pas'),
    (Input: 'C:\work\my%9Aunit.pas'; Target: 'C:\work\my%9Aunit.pas'),
    (Input: 'file://C:/work/my%9Bunit.pas'; Target: 'C:/work/my%9Bunit.pas'),
    (Input: 'C:\work\my%9Bunit.pas'; Target: 'C:\work\my%9Bunit.pas'),
    (Input: 'file://C:/work/my%9Cunit.pas'; Target: 'C:/work/my%9Cunit.pas'),
    (Input: 'C:\work\my%9Cunit.pas'; Target: 'C:\work\my%9Cunit.pas'),
    (Input: 'file://C:/work/my%9Dunit.pas'; Target: 'C:/work/my%9Dunit.pas'),
    (Input: 'C:\work\my%9Dunit.pas'; Target: 'C:\work\my%9Dunit.pas'),
    (Input: 'file://C:/work/my%9Eunit.pas'; Target: 'C:/work/my%9Eunit.pas'),
    (Input: 'C:\work\my%9Eunit.pas'; Target: 'C:\work\my%9Eunit.pas'),
    (Input: 'file://C:/work/my%9Funit.pas'; Target: 'C:/work/my%9Funit.pas'),
    (Input: 'C:\work\my%9Funit.pas'; Target: 'C:\work\my%9Funit.pas'),
    (Input: 'file://C:/work/my%A0unit.pas'; Target: 'C:/work/my%A0unit.pas'),
    (Input: 'C:\work\my%A0unit.pas'; Target: 'C:\work\my%A0unit.pas'),
    (Input: 'file://C:/work/my%A1unit.pas'; Target: 'C:/work/my%A1unit.pas'),
    (Input: 'C:\work\my%A1unit.pas'; Target: 'C:\work\my%A1unit.pas'),
    (Input: 'file://C:/work/my%A2unit.pas'; Target: 'C:/work/my%A2unit.pas'),
    (Input: 'C:\work\my%A2unit.pas'; Target: 'C:\work\my%A2unit.pas'),
    (Input: 'file://C:/work/my%A3unit.pas'; Target: 'C:/work/my%A3unit.pas'),
    (Input: 'C:\work\my%A3unit.pas'; Target: 'C:\work\my%A3unit.pas'),
    (Input: 'file://C:/work/my%A4unit.pas'; Target: 'C:/work/my%A4unit.pas'),
    (Input: 'C:\work\my%A4unit.pas'; Target: 'C:\work\my%A4unit.pas'),
    (Input: 'file://C:/work/my%A5unit.pas'; Target: 'C:/work/my%A5unit.pas'),
    (Input: 'C:\work\my%A5unit.pas'; Target: 'C:\work\my%A5unit.pas'),
    (Input: 'file://C:/work/my%A6unit.pas'; Target: 'C:/work/my%A6unit.pas'),
    (Input: 'C:\work\my%A6unit.pas'; Target: 'C:\work\my%A6unit.pas'),
    (Input: 'file://C:/work/my%A7unit.pas'; Target: 'C:/work/my%A7unit.pas'),
    (Input: 'C:\work\my%A7unit.pas'; Target: 'C:\work\my%A7unit.pas'),
    (Input: 'file://C:/work/my%A8unit.pas'; Target: 'C:/work/my%A8unit.pas'),
    (Input: 'C:\work\my%A8unit.pas'; Target: 'C:\work\my%A8unit.pas'),
    (Input: 'file://C:/work/my%A9unit.pas'; Target: 'C:/work/my%A9unit.pas'),
    (Input: 'C:\work\my%A9unit.pas'; Target: 'C:\work\my%A9unit.pas'),
    (Input: 'file://C:/work/my%AAunit.pas'; Target: 'C:/work/my%AAunit.pas'),
    (Input: 'C:\work\my%AAunit.pas'; Target: 'C:\work\my%AAunit.pas'),
    (Input: 'file://C:/work/my%ABunit.pas'; Target: 'C:/work/my%ABunit.pas'),
    (Input: 'C:\work\my%ABunit.pas'; Target: 'C:\work\my%ABunit.pas'),
    (Input: 'file://C:/work/my%ACunit.pas'; Target: 'C:/work/my%ACunit.pas'),
    (Input: 'C:\work\my%ACunit.pas'; Target: 'C:\work\my%ACunit.pas'),
    (Input: 'file://C:/work/my%ADunit.pas'; Target: 'C:/work/my%ADunit.pas'),
    (Input: 'C:\work\my%ADunit.pas'; Target: 'C:\work\my%ADunit.pas'),
    (Input: 'file://C:/work/my%AEunit.pas'; Target: 'C:/work/my%AEunit.pas'),
    (Input: 'C:\work\my%AEunit.pas'; Target: 'C:\work\my%AEunit.pas'),
    (Input: 'file://C:/work/my%AFunit.pas'; Target: 'C:/work/my%AFunit.pas'),
    (Input: 'C:\work\my%AFunit.pas'; Target: 'C:\work\my%AFunit.pas'),
    (Input: 'file://C:/work/my%B0unit.pas'; Target: 'C:/work/my%B0unit.pas'),
    (Input: 'C:\work\my%B0unit.pas'; Target: 'C:\work\my%B0unit.pas'),
    (Input: 'file://C:/work/my%B1unit.pas'; Target: 'C:/work/my%B1unit.pas'),
    (Input: 'C:\work\my%B1unit.pas'; Target: 'C:\work\my%B1unit.pas'),
    (Input: 'file://C:/work/my%B2unit.pas'; Target: 'C:/work/my%B2unit.pas'),
    (Input: 'C:\work\my%B2unit.pas'; Target: 'C:\work\my%B2unit.pas'),
    (Input: 'file://C:/work/my%B3unit.pas'; Target: 'C:/work/my%B3unit.pas'),
    (Input: 'C:\work\my%B3unit.pas'; Target: 'C:\work\my%B3unit.pas'),
    (Input: 'file://C:/work/my%B4unit.pas'; Target: 'C:/work/my%B4unit.pas'),
    (Input: 'C:\work\my%B4unit.pas'; Target: 'C:\work\my%B4unit.pas'),
    (Input: 'file://C:/work/my%B5unit.pas'; Target: 'C:/work/my%B5unit.pas'),
    (Input: 'C:\work\my%B5unit.pas'; Target: 'C:\work\my%B5unit.pas'),
    (Input: 'file://C:/work/my%B6unit.pas'; Target: 'C:/work/my%B6unit.pas'),
    (Input: 'C:\work\my%B6unit.pas'; Target: 'C:\work\my%B6unit.pas'),
    (Input: 'file://C:/work/my%B7unit.pas'; Target: 'C:/work/my%B7unit.pas'),
    (Input: 'C:\work\my%B7unit.pas'; Target: 'C:\work\my%B7unit.pas'),
    (Input: 'file://C:/work/my%B8unit.pas'; Target: 'C:/work/my%B8unit.pas'),
    (Input: 'C:\work\my%B8unit.pas'; Target: 'C:\work\my%B8unit.pas'),
    (Input: 'file://C:/work/my%B9unit.pas'; Target: 'C:/work/my%B9unit.pas'),
    (Input: 'C:\work\my%B9unit.pas'; Target: 'C:\work\my%B9unit.pas'),
    (Input: 'file://C:/work/my%BAunit.pas'; Target: 'C:/work/my%BAunit.pas'),
    (Input: 'C:\work\my%BAunit.pas'; Target: 'C:\work\my%BAunit.pas'),
    (Input: 'file://C:/work/my%BBunit.pas'; Target: 'C:/work/my%BBunit.pas'),
    (Input: 'C:\work\my%BBunit.pas'; Target: 'C:\work\my%BBunit.pas'),
    (Input: 'file://C:/work/my%BCunit.pas'; Target: 'C:/work/my%BCunit.pas'),
    (Input: 'C:\work\my%BCunit.pas'; Target: 'C:\work\my%BCunit.pas'),
    (Input: 'file://C:/work/my%BDunit.pas'; Target: 'C:/work/my%BDunit.pas'),
    (Input: 'C:\work\my%BDunit.pas'; Target: 'C:\work\my%BDunit.pas'),
    (Input: 'file://C:/work/my%BEunit.pas'; Target: 'C:/work/my%BEunit.pas'),
    (Input: 'C:\work\my%BEunit.pas'; Target: 'C:\work\my%BEunit.pas'),
    (Input: 'file://C:/work/my%BFunit.pas'; Target: 'C:/work/my%BFunit.pas'),
    (Input: 'C:\work\my%BFunit.pas'; Target: 'C:\work\my%BFunit.pas'),
    (Input: 'file://C:/work/my%C0unit.pas'; Target: 'C:/work/my%C0unit.pas'),
    (Input: 'C:\work\my%C0unit.pas'; Target: 'C:\work\my%C0unit.pas'),
    (Input: 'file://C:/work/my%C1unit.pas'; Target: 'C:/work/my%C1unit.pas'),
    (Input: 'C:\work\my%C1unit.pas'; Target: 'C:\work\my%C1unit.pas'),
    (Input: 'file://C:/work/my%C2unit.pas'; Target: 'C:/work/my%C2unit.pas'),
    (Input: 'C:\work\my%C2unit.pas'; Target: 'C:\work\my%C2unit.pas'),
    (Input: 'file://C:/work/my%C3unit.pas'; Target: 'C:/work/my%C3unit.pas'),
    (Input: 'C:\work\my%C3unit.pas'; Target: 'C:\work\my%C3unit.pas'),
    (Input: 'file://C:/work/my%C4unit.pas'; Target: 'C:/work/my%C4unit.pas'),
    (Input: 'C:\work\my%C4unit.pas'; Target: 'C:\work\my%C4unit.pas'),
    (Input: 'file://C:/work/my%C5unit.pas'; Target: 'C:/work/my%C5unit.pas'),
    (Input: 'C:\work\my%C5unit.pas'; Target: 'C:\work\my%C5unit.pas'),
    (Input: 'file://C:/work/my%C6unit.pas'; Target: 'C:/work/my%C6unit.pas'),
    (Input: 'C:\work\my%C6unit.pas'; Target: 'C:\work\my%C6unit.pas'),
    (Input: 'file://C:/work/my%C7unit.pas'; Target: 'C:/work/my%C7unit.pas'),
    (Input: 'C:\work\my%C7unit.pas'; Target: 'C:\work\my%C7unit.pas'),
    (Input: 'file://C:/work/my%C8unit.pas'; Target: 'C:/work/my%C8unit.pas'),
    (Input: 'C:\work\my%C8unit.pas'; Target: 'C:\work\my%C8unit.pas'),
    (Input: 'file://C:/work/my%C9unit.pas'; Target: 'C:/work/my%C9unit.pas'),
    (Input: 'C:\work\my%C9unit.pas'; Target: 'C:\work\my%C9unit.pas'),
    (Input: 'file://C:/work/my%CAunit.pas'; Target: 'C:/work/my%CAunit.pas'),
    (Input: 'C:\work\my%CAunit.pas'; Target: 'C:\work\my%CAunit.pas'),
    (Input: 'file://C:/work/my%CBunit.pas'; Target: 'C:/work/my%CBunit.pas'),
    (Input: 'C:\work\my%CBunit.pas'; Target: 'C:\work\my%CBunit.pas'),
    (Input: 'file://C:/work/my%CCunit.pas'; Target: 'C:/work/my%CCunit.pas'),
    (Input: 'C:\work\my%CCunit.pas'; Target: 'C:\work\my%CCunit.pas'),
    (Input: 'file://C:/work/my%CDunit.pas'; Target: 'C:/work/my%CDunit.pas'),
    (Input: 'C:\work\my%CDunit.pas'; Target: 'C:\work\my%CDunit.pas'),
    (Input: 'file://C:/work/my%CEunit.pas'; Target: 'C:/work/my%CEunit.pas'),
    (Input: 'C:\work\my%CEunit.pas'; Target: 'C:\work\my%CEunit.pas'),
    (Input: 'file://C:/work/my%CFunit.pas'; Target: 'C:/work/my%CFunit.pas'),
    (Input: 'C:\work\my%CFunit.pas'; Target: 'C:\work\my%CFunit.pas'),
    (Input: 'file://C:/work/my%D0unit.pas'; Target: 'C:/work/my%D0unit.pas'),
    (Input: 'C:\work\my%D0unit.pas'; Target: 'C:\work\my%D0unit.pas'),
    (Input: 'file://C:/work/my%D1unit.pas'; Target: 'C:/work/my%D1unit.pas'),
    (Input: 'C:\work\my%D1unit.pas'; Target: 'C:\work\my%D1unit.pas'),
    (Input: 'file://C:/work/my%D2unit.pas'; Target: 'C:/work/my%D2unit.pas'),
    (Input: 'C:\work\my%D2unit.pas'; Target: 'C:\work\my%D2unit.pas'),
    (Input: 'file://C:/work/my%D3unit.pas'; Target: 'C:/work/my%D3unit.pas'),
    (Input: 'C:\work\my%D3unit.pas'; Target: 'C:\work\my%D3unit.pas'),
    (Input: 'file://C:/work/my%D4unit.pas'; Target: 'C:/work/my%D4unit.pas'),
    (Input: 'C:\work\my%D4unit.pas'; Target: 'C:\work\my%D4unit.pas'),
    (Input: 'file://C:/work/my%D5unit.pas'; Target: 'C:/work/my%D5unit.pas'),
    (Input: 'C:\work\my%D5unit.pas'; Target: 'C:\work\my%D5unit.pas'),
    (Input: 'file://C:/work/my%D6unit.pas'; Target: 'C:/work/my%D6unit.pas'),
    (Input: 'C:\work\my%D6unit.pas'; Target: 'C:\work\my%D6unit.pas'),
    (Input: 'file://C:/work/my%D7unit.pas'; Target: 'C:/work/my%D7unit.pas'),
    (Input: 'C:\work\my%D7unit.pas'; Target: 'C:\work\my%D7unit.pas'),
    (Input: 'file://C:/work/my%D8unit.pas'; Target: 'C:/work/my%D8unit.pas'),
    (Input: 'C:\work\my%D8unit.pas'; Target: 'C:\work\my%D8unit.pas'),
    (Input: 'file://C:/work/my%D9unit.pas'; Target: 'C:/work/my%D9unit.pas'),
    (Input: 'C:\work\my%D9unit.pas'; Target: 'C:\work\my%D9unit.pas'),
    (Input: 'file://C:/work/my%DAunit.pas'; Target: 'C:/work/my%DAunit.pas'),
    (Input: 'C:\work\my%DAunit.pas'; Target: 'C:\work\my%DAunit.pas'),
    (Input: 'file://C:/work/my%DBunit.pas'; Target: 'C:/work/my%DBunit.pas'),
    (Input: 'C:\work\my%DBunit.pas'; Target: 'C:\work\my%DBunit.pas'),
    (Input: 'file://C:/work/my%DCunit.pas'; Target: 'C:/work/my%DCunit.pas'),
    (Input: 'C:\work\my%DCunit.pas'; Target: 'C:\work\my%DCunit.pas'),
    (Input: 'file://C:/work/my%DDunit.pas'; Target: 'C:/work/my%DDunit.pas'),
    (Input: 'C:\work\my%DDunit.pas'; Target: 'C:\work\my%DDunit.pas'),
    (Input: 'file://C:/work/my%DEunit.pas'; Target: 'C:/work/my%DEunit.pas'),
    (Input: 'C:\work\my%DEunit.pas'; Target: 'C:\work\my%DEunit.pas'),
    (Input: 'file://C:/work/my%DFunit.pas'; Target: 'C:/work/my%DFunit.pas'),
    (Input: 'C:\work\my%DFunit.pas'; Target: 'C:\work\my%DFunit.pas'),
    (Input: 'file://C:/work/my%E0unit.pas'; Target: 'C:/work/my%E0unit.pas'),
    (Input: 'C:\work\my%E0unit.pas'; Target: 'C:\work\my%E0unit.pas'),
    (Input: 'file://C:/work/my%E1unit.pas'; Target: 'C:/work/my%E1unit.pas'),
    (Input: 'C:\work\my%E1unit.pas'; Target: 'C:\work\my%E1unit.pas'),
    (Input: 'file://C:/work/my%E2unit.pas'; Target: 'C:/work/my%E2unit.pas'),
    (Input: 'C:\work\my%E2unit.pas'; Target: 'C:\work\my%E2unit.pas'),
    (Input: 'file://C:/work/my%E3unit.pas'; Target: 'C:/work/my%E3unit.pas'),
    (Input: 'C:\work\my%E3unit.pas'; Target: 'C:\work\my%E3unit.pas'),
    (Input: 'file://C:/work/my%E4unit.pas'; Target: 'C:/work/my%E4unit.pas'),
    (Input: 'C:\work\my%E4unit.pas'; Target: 'C:\work\my%E4unit.pas'),
    (Input: 'file://C:/work/my%E5unit.pas'; Target: 'C:/work/my%E5unit.pas'),
    (Input: 'C:\work\my%E5unit.pas'; Target: 'C:\work\my%E5unit.pas'),
    (Input: 'file://C:/work/my%E6unit.pas'; Target: 'C:/work/my%E6unit.pas'),
    (Input: 'C:\work\my%E6unit.pas'; Target: 'C:\work\my%E6unit.pas'),
    (Input: 'file://C:/work/my%E7unit.pas'; Target: 'C:/work/my%E7unit.pas'),
    (Input: 'C:\work\my%E7unit.pas'; Target: 'C:\work\my%E7unit.pas'),
    (Input: 'file://C:/work/my%E8unit.pas'; Target: 'C:/work/my%E8unit.pas'),
    (Input: 'C:\work\my%E8unit.pas'; Target: 'C:\work\my%E8unit.pas'),
    (Input: 'file://C:/work/my%E9unit.pas'; Target: 'C:/work/my%E9unit.pas'),
    (Input: 'C:\work\my%E9unit.pas'; Target: 'C:\work\my%E9unit.pas'),
    (Input: 'file://C:/work/my%EAunit.pas'; Target: 'C:/work/my%EAunit.pas'),
    (Input: 'C:\work\my%EAunit.pas'; Target: 'C:\work\my%EAunit.pas'),
    (Input: 'file://C:/work/my%EBunit.pas'; Target: 'C:/work/my%EBunit.pas'),
    (Input: 'C:\work\my%EBunit.pas'; Target: 'C:\work\my%EBunit.pas'),
    (Input: 'file://C:/work/my%ECunit.pas'; Target: 'C:/work/my%ECunit.pas'),
    (Input: 'C:\work\my%ECunit.pas'; Target: 'C:\work\my%ECunit.pas'),
    (Input: 'file://C:/work/my%EDunit.pas'; Target: 'C:/work/my%EDunit.pas'),
    (Input: 'C:\work\my%EDunit.pas'; Target: 'C:\work\my%EDunit.pas'),
    (Input: 'file://C:/work/my%EEunit.pas'; Target: 'C:/work/my%EEunit.pas'),
    (Input: 'C:\work\my%EEunit.pas'; Target: 'C:\work\my%EEunit.pas'),
    (Input: 'file://C:/work/my%EFunit.pas'; Target: 'C:/work/my%EFunit.pas'),
    (Input: 'C:\work\my%EFunit.pas'; Target: 'C:\work\my%EFunit.pas'),
    (Input: 'file://C:/work/my%F0unit.pas'; Target: 'C:/work/my%F0unit.pas'),
    (Input: 'C:\work\my%F0unit.pas'; Target: 'C:\work\my%F0unit.pas'),
    (Input: 'file://C:/work/my%F1unit.pas'; Target: 'C:/work/my%F1unit.pas'),
    (Input: 'C:\work\my%F1unit.pas'; Target: 'C:\work\my%F1unit.pas'),
    (Input: 'file://C:/work/my%F2unit.pas'; Target: 'C:/work/my%F2unit.pas'),
    (Input: 'C:\work\my%F2unit.pas'; Target: 'C:\work\my%F2unit.pas'),
    (Input: 'file://C:/work/my%F3unit.pas'; Target: 'C:/work/my%F3unit.pas'),
    (Input: 'C:\work\my%F3unit.pas'; Target: 'C:\work\my%F3unit.pas'),
    (Input: 'file://C:/work/my%F4unit.pas'; Target: 'C:/work/my%F4unit.pas'),
    (Input: 'C:\work\my%F4unit.pas'; Target: 'C:\work\my%F4unit.pas'),
    (Input: 'file://C:/work/my%F5unit.pas'; Target: 'C:/work/my%F5unit.pas'),
    (Input: 'C:\work\my%F5unit.pas'; Target: 'C:\work\my%F5unit.pas'),
    (Input: 'file://C:/work/my%F6unit.pas'; Target: 'C:/work/my%F6unit.pas'),
    (Input: 'C:\work\my%F6unit.pas'; Target: 'C:\work\my%F6unit.pas'),
    (Input: 'file://C:/work/my%F7unit.pas'; Target: 'C:/work/my%F7unit.pas'),
    (Input: 'C:\work\my%F7unit.pas'; Target: 'C:\work\my%F7unit.pas'),
    (Input: 'file://C:/work/my%F8unit.pas'; Target: 'C:/work/my%F8unit.pas'),
    (Input: 'C:\work\my%F8unit.pas'; Target: 'C:\work\my%F8unit.pas'),
    (Input: 'file://C:/work/my%F9unit.pas'; Target: 'C:/work/my%F9unit.pas'),
    (Input: 'C:\work\my%F9unit.pas'; Target: 'C:\work\my%F9unit.pas'),
    (Input: 'file://C:/work/my%FAunit.pas'; Target: 'C:/work/my%FAunit.pas'),
    (Input: 'C:\work\my%FAunit.pas'; Target: 'C:\work\my%FAunit.pas'),
    (Input: 'file://C:/work/my%FBunit.pas'; Target: 'C:/work/my%FBunit.pas'),
    (Input: 'C:\work\my%FBunit.pas'; Target: 'C:\work\my%FBunit.pas'),
    (Input: 'file://C:/work/my%FCunit.pas'; Target: 'C:/work/my%FCunit.pas'),
    (Input: 'C:\work\my%FCunit.pas'; Target: 'C:\work\my%FCunit.pas'),
    (Input: 'file://C:/work/my%FDunit.pas'; Target: 'C:/work/my%FDunit.pas'),
    (Input: 'C:\work\my%FDunit.pas'; Target: 'C:\work\my%FDunit.pas'),
    (Input: 'file://C:/work/my%FEunit.pas'; Target: 'C:/work/my%FEunit.pas'),
    (Input: 'C:\work\my%FEunit.pas'; Target: 'C:\work\my%FEunit.pas'),
    (Input: 'file://C:/work/my%FFunit.pas'; Target: 'C:/work/my%FFunit.pas'),
    (Input: 'C:\work\my%FFunit.pas'; Target: 'C:\work\my%FFunit.pas'),
    (Input: 'file://C:/work/my%40unit.pas'; Target: 'C:/work/my%40unit.pas'),
    (Input: 'C:\work\my%40unit.pas'; Target: 'C:\work\my%40unit.pas')
  );

  LocatedVerbatimCases: array[0..394] of TTyLocatedVerbatimCase = (
    (Input: 'my%3Awork/unit.pas:3:2'; Target: 'my%3Awork/unit.pas:3:2'; Path: 'my%3Awork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%3Aunit.pas:1:1'; Target: 'C:/work/my%3Aunit.pas:1:1'; Path: 'C:/work/my%3Aunit.pas'; Line: 1; Column: 1),
    (Input: 'my%2Fwork/unit.pas:3:2'; Target: 'my%2Fwork/unit.pas:3:2'; Path: 'my%2Fwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%2Funit.pas:1:1'; Target: 'C:/work/my%2Funit.pas:1:1'; Path: 'C:/work/my%2Funit.pas'; Line: 1; Column: 1),
    (Input: 'my%23work/unit.pas:3:2'; Target: 'my%23work/unit.pas:3:2'; Path: 'my%23work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%23unit.pas:1:1'; Target: 'C:/work/my%23unit.pas:1:1'; Path: 'C:/work/my%23unit.pas'; Line: 1; Column: 1),
    (Input: 'my%3Fwork/unit.pas:3:2'; Target: 'my%3Fwork/unit.pas:3:2'; Path: 'my%3Fwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%3Funit.pas:1:1'; Target: 'C:/work/my%3Funit.pas:1:1'; Path: 'C:/work/my%3Funit.pas'; Line: 1; Column: 1),
    (Input: 'my%00work/unit.pas:3:2'; Target: 'my%00work/unit.pas:3:2'; Path: 'my%00work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%00unit.pas:1:1'; Target: 'C:/work/my%00unit.pas:1:1'; Path: 'C:/work/my%00unit.pas'; Line: 1; Column: 1),
    (Input: 'my%25work/unit.pas:3:2'; Target: 'my%25work/unit.pas:3:2'; Path: 'my%25work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%25unit.pas:1:1'; Target: 'C:/work/my%25unit.pas:1:1'; Path: 'C:/work/my%25unit.pas'; Line: 1; Column: 1),
    (Input: 'my%work/unit.pas:3:2'; Target: 'my%work/unit.pas:3:2'; Path: 'my%work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%41unit.pas:1:1'; Target: 'C:/work/my%41unit.pas:1:1'; Path: 'C:/work/my%41unit.pas'; Line: 1; Column: 1),
    (Input: 'myunit%/unit.pas:3:2'; Target: 'myunit%/unit.pas:3:2'; Path: 'myunit%/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%4unit.pas:1:1'; Target: 'C:/work/my%4unit.pas:1:1'; Path: 'C:/work/my%4unit.pas'; Line: 1; Column: 1),
    (Input: 'my%42work/unit.pas:3:2'; Target: 'my%42work/unit.pas:3:2'; Path: 'my%42work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%42unit.pas:1:1'; Target: 'C:/work/my%42unit.pas:1:1'; Path: 'C:/work/my%42unit.pas'; Line: 1; Column: 1),
    (Input: 'my%43work/unit.pas:3:2'; Target: 'my%43work/unit.pas:3:2'; Path: 'my%43work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%43unit.pas:1:1'; Target: 'C:/work/my%43unit.pas:1:1'; Path: 'C:/work/my%43unit.pas'; Line: 1; Column: 1),
    (Input: 'my%44work/unit.pas:3:2'; Target: 'my%44work/unit.pas:3:2'; Path: 'my%44work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%44unit.pas:1:1'; Target: 'C:/work/my%44unit.pas:1:1'; Path: 'C:/work/my%44unit.pas'; Line: 1; Column: 1),
    (Input: 'my%45work/unit.pas:3:2'; Target: 'my%45work/unit.pas:3:2'; Path: 'my%45work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%45unit.pas:1:1'; Target: 'C:/work/my%45unit.pas:1:1'; Path: 'C:/work/my%45unit.pas'; Line: 1; Column: 1),
    (Input: 'my%46work/unit.pas:3:2'; Target: 'my%46work/unit.pas:3:2'; Path: 'my%46work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%46unit.pas:1:1'; Target: 'C:/work/my%46unit.pas:1:1'; Path: 'C:/work/my%46unit.pas'; Line: 1; Column: 1),
    (Input: 'my%47work/unit.pas:3:2'; Target: 'my%47work/unit.pas:3:2'; Path: 'my%47work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%47unit.pas:1:1'; Target: 'C:/work/my%47unit.pas:1:1'; Path: 'C:/work/my%47unit.pas'; Line: 1; Column: 1),
    (Input: 'my%48work/unit.pas:3:2'; Target: 'my%48work/unit.pas:3:2'; Path: 'my%48work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%48unit.pas:1:1'; Target: 'C:/work/my%48unit.pas:1:1'; Path: 'C:/work/my%48unit.pas'; Line: 1; Column: 1),
    (Input: 'my%49work/unit.pas:3:2'; Target: 'my%49work/unit.pas:3:2'; Path: 'my%49work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%49unit.pas:1:1'; Target: 'C:/work/my%49unit.pas:1:1'; Path: 'C:/work/my%49unit.pas'; Line: 1; Column: 1),
    (Input: 'my%4Awork/unit.pas:3:2'; Target: 'my%4Awork/unit.pas:3:2'; Path: 'my%4Awork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%4Aunit.pas:1:1'; Target: 'C:/work/my%4Aunit.pas:1:1'; Path: 'C:/work/my%4Aunit.pas'; Line: 1; Column: 1),
    (Input: 'my%4Bwork/unit.pas:3:2'; Target: 'my%4Bwork/unit.pas:3:2'; Path: 'my%4Bwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%4Bunit.pas:1:1'; Target: 'C:/work/my%4Bunit.pas:1:1'; Path: 'C:/work/my%4Bunit.pas'; Line: 1; Column: 1),
    (Input: 'my%4Cwork/unit.pas:3:2'; Target: 'my%4Cwork/unit.pas:3:2'; Path: 'my%4Cwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%4Cunit.pas:1:1'; Target: 'C:/work/my%4Cunit.pas:1:1'; Path: 'C:/work/my%4Cunit.pas'; Line: 1; Column: 1),
    (Input: 'my%4Dwork/unit.pas:3:2'; Target: 'my%4Dwork/unit.pas:3:2'; Path: 'my%4Dwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%4Dunit.pas:1:1'; Target: 'C:/work/my%4Dunit.pas:1:1'; Path: 'C:/work/my%4Dunit.pas'; Line: 1; Column: 1),
    (Input: 'my%4Ework/unit.pas:3:2'; Target: 'my%4Ework/unit.pas:3:2'; Path: 'my%4Ework/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%4Eunit.pas:1:1'; Target: 'C:/work/my%4Eunit.pas:1:1'; Path: 'C:/work/my%4Eunit.pas'; Line: 1; Column: 1),
    (Input: 'my%4Fwork/unit.pas:3:2'; Target: 'my%4Fwork/unit.pas:3:2'; Path: 'my%4Fwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%4Funit.pas:1:1'; Target: 'C:/work/my%4Funit.pas:1:1'; Path: 'C:/work/my%4Funit.pas'; Line: 1; Column: 1),
    (Input: 'my%50work/unit.pas:3:2'; Target: 'my%50work/unit.pas:3:2'; Path: 'my%50work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%50unit.pas:1:1'; Target: 'C:/work/my%50unit.pas:1:1'; Path: 'C:/work/my%50unit.pas'; Line: 1; Column: 1),
    (Input: 'my%51work/unit.pas:3:2'; Target: 'my%51work/unit.pas:3:2'; Path: 'my%51work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%51unit.pas:1:1'; Target: 'C:/work/my%51unit.pas:1:1'; Path: 'C:/work/my%51unit.pas'; Line: 1; Column: 1),
    (Input: 'my%52work/unit.pas:3:2'; Target: 'my%52work/unit.pas:3:2'; Path: 'my%52work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%52unit.pas:1:1'; Target: 'C:/work/my%52unit.pas:1:1'; Path: 'C:/work/my%52unit.pas'; Line: 1; Column: 1),
    (Input: 'my%53work/unit.pas:3:2'; Target: 'my%53work/unit.pas:3:2'; Path: 'my%53work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%53unit.pas:1:1'; Target: 'C:/work/my%53unit.pas:1:1'; Path: 'C:/work/my%53unit.pas'; Line: 1; Column: 1),
    (Input: 'my%54work/unit.pas:3:2'; Target: 'my%54work/unit.pas:3:2'; Path: 'my%54work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%54unit.pas:1:1'; Target: 'C:/work/my%54unit.pas:1:1'; Path: 'C:/work/my%54unit.pas'; Line: 1; Column: 1),
    (Input: 'my%55work/unit.pas:3:2'; Target: 'my%55work/unit.pas:3:2'; Path: 'my%55work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%55unit.pas:1:1'; Target: 'C:/work/my%55unit.pas:1:1'; Path: 'C:/work/my%55unit.pas'; Line: 1; Column: 1),
    (Input: 'my%56work/unit.pas:3:2'; Target: 'my%56work/unit.pas:3:2'; Path: 'my%56work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%56unit.pas:1:1'; Target: 'C:/work/my%56unit.pas:1:1'; Path: 'C:/work/my%56unit.pas'; Line: 1; Column: 1),
    (Input: 'my%57work/unit.pas:3:2'; Target: 'my%57work/unit.pas:3:2'; Path: 'my%57work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%57unit.pas:1:1'; Target: 'C:/work/my%57unit.pas:1:1'; Path: 'C:/work/my%57unit.pas'; Line: 1; Column: 1),
    (Input: 'my%58work/unit.pas:3:2'; Target: 'my%58work/unit.pas:3:2'; Path: 'my%58work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%58unit.pas:1:1'; Target: 'C:/work/my%58unit.pas:1:1'; Path: 'C:/work/my%58unit.pas'; Line: 1; Column: 1),
    (Input: 'my%59work/unit.pas:3:2'; Target: 'my%59work/unit.pas:3:2'; Path: 'my%59work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%59unit.pas:1:1'; Target: 'C:/work/my%59unit.pas:1:1'; Path: 'C:/work/my%59unit.pas'; Line: 1; Column: 1),
    (Input: 'my%5Awork/unit.pas:3:2'; Target: 'my%5Awork/unit.pas:3:2'; Path: 'my%5Awork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%5Aunit.pas:1:1'; Target: 'C:/work/my%5Aunit.pas:1:1'; Path: 'C:/work/my%5Aunit.pas'; Line: 1; Column: 1),
    (Input: 'my%5Bwork/unit.pas:3:2'; Target: 'my%5Bwork/unit.pas:3:2'; Path: 'my%5Bwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%5Bunit.pas:1:1'; Target: 'C:/work/my%5Bunit.pas:1:1'; Path: 'C:/work/my%5Bunit.pas'; Line: 1; Column: 1),
    (Input: 'my%5Cwork/unit.pas:3:2'; Target: 'my%5Cwork/unit.pas:3:2'; Path: 'my%5Cwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%5Cunit.pas:1:1'; Target: 'C:/work/my%5Cunit.pas:1:1'; Path: 'C:/work/my%5Cunit.pas'; Line: 1; Column: 1),
    (Input: 'my%5Dwork/unit.pas:3:2'; Target: 'my%5Dwork/unit.pas:3:2'; Path: 'my%5Dwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%5Dunit.pas:1:1'; Target: 'C:/work/my%5Dunit.pas:1:1'; Path: 'C:/work/my%5Dunit.pas'; Line: 1; Column: 1),
    (Input: 'my%5Ework/unit.pas:3:2'; Target: 'my%5Ework/unit.pas:3:2'; Path: 'my%5Ework/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%5Eunit.pas:1:1'; Target: 'C:/work/my%5Eunit.pas:1:1'; Path: 'C:/work/my%5Eunit.pas'; Line: 1; Column: 1),
    (Input: 'my%60work/unit.pas:3:2'; Target: 'my%60work/unit.pas:3:2'; Path: 'my%60work/unit.pas'; Line: 3; Column: 2),
    (Input: 'C:\work\my%60unit.pas:3:2'; Target: 'C:\work\my%60unit.pas:3:2'; Path: 'C:\work\my%60unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%60unit.pas:1:1'; Target: 'C:/work/my%60unit.pas:1:1'; Path: 'C:/work/my%60unit.pas'; Line: 1; Column: 1),
    (Input: 'my%61work/unit.pas:3:2'; Target: 'my%61work/unit.pas:3:2'; Path: 'my%61work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%61unit.pas:1:1'; Target: 'C:/work/my%61unit.pas:1:1'; Path: 'C:/work/my%61unit.pas'; Line: 1; Column: 1),
    (Input: 'my%62work/unit.pas:3:2'; Target: 'my%62work/unit.pas:3:2'; Path: 'my%62work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%62unit.pas:1:1'; Target: 'C:/work/my%62unit.pas:1:1'; Path: 'C:/work/my%62unit.pas'; Line: 1; Column: 1),
    (Input: 'my%63work/unit.pas:3:2'; Target: 'my%63work/unit.pas:3:2'; Path: 'my%63work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%63unit.pas:1:1'; Target: 'C:/work/my%63unit.pas:1:1'; Path: 'C:/work/my%63unit.pas'; Line: 1; Column: 1),
    (Input: 'my%64work/unit.pas:3:2'; Target: 'my%64work/unit.pas:3:2'; Path: 'my%64work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%64unit.pas:1:1'; Target: 'C:/work/my%64unit.pas:1:1'; Path: 'C:/work/my%64unit.pas'; Line: 1; Column: 1),
    (Input: 'my%65work/unit.pas:3:2'; Target: 'my%65work/unit.pas:3:2'; Path: 'my%65work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%65unit.pas:1:1'; Target: 'C:/work/my%65unit.pas:1:1'; Path: 'C:/work/my%65unit.pas'; Line: 1; Column: 1),
    (Input: 'my%66work/unit.pas:3:2'; Target: 'my%66work/unit.pas:3:2'; Path: 'my%66work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%66unit.pas:1:1'; Target: 'C:/work/my%66unit.pas:1:1'; Path: 'C:/work/my%66unit.pas'; Line: 1; Column: 1),
    (Input: 'my%67work/unit.pas:3:2'; Target: 'my%67work/unit.pas:3:2'; Path: 'my%67work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%67unit.pas:1:1'; Target: 'C:/work/my%67unit.pas:1:1'; Path: 'C:/work/my%67unit.pas'; Line: 1; Column: 1),
    (Input: 'my%68work/unit.pas:3:2'; Target: 'my%68work/unit.pas:3:2'; Path: 'my%68work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%68unit.pas:1:1'; Target: 'C:/work/my%68unit.pas:1:1'; Path: 'C:/work/my%68unit.pas'; Line: 1; Column: 1),
    (Input: 'my%69work/unit.pas:3:2'; Target: 'my%69work/unit.pas:3:2'; Path: 'my%69work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%69unit.pas:1:1'; Target: 'C:/work/my%69unit.pas:1:1'; Path: 'C:/work/my%69unit.pas'; Line: 1; Column: 1),
    (Input: 'my%6Awork/unit.pas:3:2'; Target: 'my%6Awork/unit.pas:3:2'; Path: 'my%6Awork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%6Aunit.pas:1:1'; Target: 'C:/work/my%6Aunit.pas:1:1'; Path: 'C:/work/my%6Aunit.pas'; Line: 1; Column: 1),
    (Input: 'my%6Bwork/unit.pas:3:2'; Target: 'my%6Bwork/unit.pas:3:2'; Path: 'my%6Bwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%6Bunit.pas:1:1'; Target: 'C:/work/my%6Bunit.pas:1:1'; Path: 'C:/work/my%6Bunit.pas'; Line: 1; Column: 1),
    (Input: 'my%6Cwork/unit.pas:3:2'; Target: 'my%6Cwork/unit.pas:3:2'; Path: 'my%6Cwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%6Cunit.pas:1:1'; Target: 'C:/work/my%6Cunit.pas:1:1'; Path: 'C:/work/my%6Cunit.pas'; Line: 1; Column: 1),
    (Input: 'my%6Dwork/unit.pas:3:2'; Target: 'my%6Dwork/unit.pas:3:2'; Path: 'my%6Dwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%6Dunit.pas:1:1'; Target: 'C:/work/my%6Dunit.pas:1:1'; Path: 'C:/work/my%6Dunit.pas'; Line: 1; Column: 1),
    (Input: 'my%6Ework/unit.pas:3:2'; Target: 'my%6Ework/unit.pas:3:2'; Path: 'my%6Ework/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%6Eunit.pas:1:1'; Target: 'C:/work/my%6Eunit.pas:1:1'; Path: 'C:/work/my%6Eunit.pas'; Line: 1; Column: 1),
    (Input: 'my%6Fwork/unit.pas:3:2'; Target: 'my%6Fwork/unit.pas:3:2'; Path: 'my%6Fwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%6Funit.pas:1:1'; Target: 'C:/work/my%6Funit.pas:1:1'; Path: 'C:/work/my%6Funit.pas'; Line: 1; Column: 1),
    (Input: 'my%70work/unit.pas:3:2'; Target: 'my%70work/unit.pas:3:2'; Path: 'my%70work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%70unit.pas:1:1'; Target: 'C:/work/my%70unit.pas:1:1'; Path: 'C:/work/my%70unit.pas'; Line: 1; Column: 1),
    (Input: 'my%71work/unit.pas:3:2'; Target: 'my%71work/unit.pas:3:2'; Path: 'my%71work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%71unit.pas:1:1'; Target: 'C:/work/my%71unit.pas:1:1'; Path: 'C:/work/my%71unit.pas'; Line: 1; Column: 1),
    (Input: 'my%72work/unit.pas:3:2'; Target: 'my%72work/unit.pas:3:2'; Path: 'my%72work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%72unit.pas:1:1'; Target: 'C:/work/my%72unit.pas:1:1'; Path: 'C:/work/my%72unit.pas'; Line: 1; Column: 1),
    (Input: 'my%73work/unit.pas:3:2'; Target: 'my%73work/unit.pas:3:2'; Path: 'my%73work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%73unit.pas:1:1'; Target: 'C:/work/my%73unit.pas:1:1'; Path: 'C:/work/my%73unit.pas'; Line: 1; Column: 1),
    (Input: 'my%74work/unit.pas:3:2'; Target: 'my%74work/unit.pas:3:2'; Path: 'my%74work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%74unit.pas:1:1'; Target: 'C:/work/my%74unit.pas:1:1'; Path: 'C:/work/my%74unit.pas'; Line: 1; Column: 1),
    (Input: 'my%75work/unit.pas:3:2'; Target: 'my%75work/unit.pas:3:2'; Path: 'my%75work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%75unit.pas:1:1'; Target: 'C:/work/my%75unit.pas:1:1'; Path: 'C:/work/my%75unit.pas'; Line: 1; Column: 1),
    (Input: 'my%76work/unit.pas:3:2'; Target: 'my%76work/unit.pas:3:2'; Path: 'my%76work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%76unit.pas:1:1'; Target: 'C:/work/my%76unit.pas:1:1'; Path: 'C:/work/my%76unit.pas'; Line: 1; Column: 1),
    (Input: 'my%77work/unit.pas:3:2'; Target: 'my%77work/unit.pas:3:2'; Path: 'my%77work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%77unit.pas:1:1'; Target: 'C:/work/my%77unit.pas:1:1'; Path: 'C:/work/my%77unit.pas'; Line: 1; Column: 1),
    (Input: 'my%78work/unit.pas:3:2'; Target: 'my%78work/unit.pas:3:2'; Path: 'my%78work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%78unit.pas:1:1'; Target: 'C:/work/my%78unit.pas:1:1'; Path: 'C:/work/my%78unit.pas'; Line: 1; Column: 1),
    (Input: 'my%79work/unit.pas:3:2'; Target: 'my%79work/unit.pas:3:2'; Path: 'my%79work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%79unit.pas:1:1'; Target: 'C:/work/my%79unit.pas:1:1'; Path: 'C:/work/my%79unit.pas'; Line: 1; Column: 1),
    (Input: 'my%7Awork/unit.pas:3:2'; Target: 'my%7Awork/unit.pas:3:2'; Path: 'my%7Awork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%7Aunit.pas:1:1'; Target: 'C:/work/my%7Aunit.pas:1:1'; Path: 'C:/work/my%7Aunit.pas'; Line: 1; Column: 1),
    (Input: 'my%7Bwork/unit.pas:3:2'; Target: 'my%7Bwork/unit.pas:3:2'; Path: 'my%7Bwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%7Bunit.pas:1:1'; Target: 'C:/work/my%7Bunit.pas:1:1'; Path: 'C:/work/my%7Bunit.pas'; Line: 1; Column: 1),
    (Input: 'my%7Cwork/unit.pas:3:2'; Target: 'my%7Cwork/unit.pas:3:2'; Path: 'my%7Cwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%7Cunit.pas:1:1'; Target: 'C:/work/my%7Cunit.pas:1:1'; Path: 'C:/work/my%7Cunit.pas'; Line: 1; Column: 1),
    (Input: 'my%7Dwork/unit.pas:3:2'; Target: 'my%7Dwork/unit.pas:3:2'; Path: 'my%7Dwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%7Dunit.pas:1:1'; Target: 'C:/work/my%7Dunit.pas:1:1'; Path: 'C:/work/my%7Dunit.pas'; Line: 1; Column: 1),
    (Input: 'my%7Fwork/unit.pas:3:2'; Target: 'my%7Fwork/unit.pas:3:2'; Path: 'my%7Fwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%7Funit.pas:1:1'; Target: 'C:/work/my%7Funit.pas:1:1'; Path: 'C:/work/my%7Funit.pas'; Line: 1; Column: 1),
    (Input: 'my%80work/unit.pas:3:2'; Target: 'my%80work/unit.pas:3:2'; Path: 'my%80work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%80unit.pas:1:1'; Target: 'C:/work/my%80unit.pas:1:1'; Path: 'C:/work/my%80unit.pas'; Line: 1; Column: 1),
    (Input: 'my%81work/unit.pas:3:2'; Target: 'my%81work/unit.pas:3:2'; Path: 'my%81work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%81unit.pas:1:1'; Target: 'C:/work/my%81unit.pas:1:1'; Path: 'C:/work/my%81unit.pas'; Line: 1; Column: 1),
    (Input: 'my%82work/unit.pas:3:2'; Target: 'my%82work/unit.pas:3:2'; Path: 'my%82work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%82unit.pas:1:1'; Target: 'C:/work/my%82unit.pas:1:1'; Path: 'C:/work/my%82unit.pas'; Line: 1; Column: 1),
    (Input: 'my%83work/unit.pas:3:2'; Target: 'my%83work/unit.pas:3:2'; Path: 'my%83work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%83unit.pas:1:1'; Target: 'C:/work/my%83unit.pas:1:1'; Path: 'C:/work/my%83unit.pas'; Line: 1; Column: 1),
    (Input: 'my%84work/unit.pas:3:2'; Target: 'my%84work/unit.pas:3:2'; Path: 'my%84work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%84unit.pas:1:1'; Target: 'C:/work/my%84unit.pas:1:1'; Path: 'C:/work/my%84unit.pas'; Line: 1; Column: 1),
    (Input: 'my%85work/unit.pas:3:2'; Target: 'my%85work/unit.pas:3:2'; Path: 'my%85work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%85unit.pas:1:1'; Target: 'C:/work/my%85unit.pas:1:1'; Path: 'C:/work/my%85unit.pas'; Line: 1; Column: 1),
    (Input: 'my%86work/unit.pas:3:2'; Target: 'my%86work/unit.pas:3:2'; Path: 'my%86work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%86unit.pas:1:1'; Target: 'C:/work/my%86unit.pas:1:1'; Path: 'C:/work/my%86unit.pas'; Line: 1; Column: 1),
    (Input: 'my%87work/unit.pas:3:2'; Target: 'my%87work/unit.pas:3:2'; Path: 'my%87work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%87unit.pas:1:1'; Target: 'C:/work/my%87unit.pas:1:1'; Path: 'C:/work/my%87unit.pas'; Line: 1; Column: 1),
    (Input: 'my%88work/unit.pas:3:2'; Target: 'my%88work/unit.pas:3:2'; Path: 'my%88work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%88unit.pas:1:1'; Target: 'C:/work/my%88unit.pas:1:1'; Path: 'C:/work/my%88unit.pas'; Line: 1; Column: 1),
    (Input: 'my%89work/unit.pas:3:2'; Target: 'my%89work/unit.pas:3:2'; Path: 'my%89work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%89unit.pas:1:1'; Target: 'C:/work/my%89unit.pas:1:1'; Path: 'C:/work/my%89unit.pas'; Line: 1; Column: 1),
    (Input: 'my%8Awork/unit.pas:3:2'; Target: 'my%8Awork/unit.pas:3:2'; Path: 'my%8Awork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%8Aunit.pas:1:1'; Target: 'C:/work/my%8Aunit.pas:1:1'; Path: 'C:/work/my%8Aunit.pas'; Line: 1; Column: 1),
    (Input: 'my%8Bwork/unit.pas:3:2'; Target: 'my%8Bwork/unit.pas:3:2'; Path: 'my%8Bwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%8Bunit.pas:1:1'; Target: 'C:/work/my%8Bunit.pas:1:1'; Path: 'C:/work/my%8Bunit.pas'; Line: 1; Column: 1),
    (Input: 'my%8Cwork/unit.pas:3:2'; Target: 'my%8Cwork/unit.pas:3:2'; Path: 'my%8Cwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%8Cunit.pas:1:1'; Target: 'C:/work/my%8Cunit.pas:1:1'; Path: 'C:/work/my%8Cunit.pas'; Line: 1; Column: 1),
    (Input: 'my%8Dwork/unit.pas:3:2'; Target: 'my%8Dwork/unit.pas:3:2'; Path: 'my%8Dwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%8Dunit.pas:1:1'; Target: 'C:/work/my%8Dunit.pas:1:1'; Path: 'C:/work/my%8Dunit.pas'; Line: 1; Column: 1),
    (Input: 'my%8Ework/unit.pas:3:2'; Target: 'my%8Ework/unit.pas:3:2'; Path: 'my%8Ework/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%8Eunit.pas:1:1'; Target: 'C:/work/my%8Eunit.pas:1:1'; Path: 'C:/work/my%8Eunit.pas'; Line: 1; Column: 1),
    (Input: 'my%8Fwork/unit.pas:3:2'; Target: 'my%8Fwork/unit.pas:3:2'; Path: 'my%8Fwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%8Funit.pas:1:1'; Target: 'C:/work/my%8Funit.pas:1:1'; Path: 'C:/work/my%8Funit.pas'; Line: 1; Column: 1),
    (Input: 'my%90work/unit.pas:3:2'; Target: 'my%90work/unit.pas:3:2'; Path: 'my%90work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%90unit.pas:1:1'; Target: 'C:/work/my%90unit.pas:1:1'; Path: 'C:/work/my%90unit.pas'; Line: 1; Column: 1),
    (Input: 'my%91work/unit.pas:3:2'; Target: 'my%91work/unit.pas:3:2'; Path: 'my%91work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%91unit.pas:1:1'; Target: 'C:/work/my%91unit.pas:1:1'; Path: 'C:/work/my%91unit.pas'; Line: 1; Column: 1),
    (Input: 'my%92work/unit.pas:3:2'; Target: 'my%92work/unit.pas:3:2'; Path: 'my%92work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%92unit.pas:1:1'; Target: 'C:/work/my%92unit.pas:1:1'; Path: 'C:/work/my%92unit.pas'; Line: 1; Column: 1),
    (Input: 'my%93work/unit.pas:3:2'; Target: 'my%93work/unit.pas:3:2'; Path: 'my%93work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%93unit.pas:1:1'; Target: 'C:/work/my%93unit.pas:1:1'; Path: 'C:/work/my%93unit.pas'; Line: 1; Column: 1),
    (Input: 'my%94work/unit.pas:3:2'; Target: 'my%94work/unit.pas:3:2'; Path: 'my%94work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%94unit.pas:1:1'; Target: 'C:/work/my%94unit.pas:1:1'; Path: 'C:/work/my%94unit.pas'; Line: 1; Column: 1),
    (Input: 'my%95work/unit.pas:3:2'; Target: 'my%95work/unit.pas:3:2'; Path: 'my%95work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%95unit.pas:1:1'; Target: 'C:/work/my%95unit.pas:1:1'; Path: 'C:/work/my%95unit.pas'; Line: 1; Column: 1),
    (Input: 'my%96work/unit.pas:3:2'; Target: 'my%96work/unit.pas:3:2'; Path: 'my%96work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%96unit.pas:1:1'; Target: 'C:/work/my%96unit.pas:1:1'; Path: 'C:/work/my%96unit.pas'; Line: 1; Column: 1),
    (Input: 'my%97work/unit.pas:3:2'; Target: 'my%97work/unit.pas:3:2'; Path: 'my%97work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%97unit.pas:1:1'; Target: 'C:/work/my%97unit.pas:1:1'; Path: 'C:/work/my%97unit.pas'; Line: 1; Column: 1),
    (Input: 'my%98work/unit.pas:3:2'; Target: 'my%98work/unit.pas:3:2'; Path: 'my%98work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%98unit.pas:1:1'; Target: 'C:/work/my%98unit.pas:1:1'; Path: 'C:/work/my%98unit.pas'; Line: 1; Column: 1),
    (Input: 'my%99work/unit.pas:3:2'; Target: 'my%99work/unit.pas:3:2'; Path: 'my%99work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%99unit.pas:1:1'; Target: 'C:/work/my%99unit.pas:1:1'; Path: 'C:/work/my%99unit.pas'; Line: 1; Column: 1),
    (Input: 'my%9Awork/unit.pas:3:2'; Target: 'my%9Awork/unit.pas:3:2'; Path: 'my%9Awork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%9Aunit.pas:1:1'; Target: 'C:/work/my%9Aunit.pas:1:1'; Path: 'C:/work/my%9Aunit.pas'; Line: 1; Column: 1),
    (Input: 'my%9Bwork/unit.pas:3:2'; Target: 'my%9Bwork/unit.pas:3:2'; Path: 'my%9Bwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%9Bunit.pas:1:1'; Target: 'C:/work/my%9Bunit.pas:1:1'; Path: 'C:/work/my%9Bunit.pas'; Line: 1; Column: 1),
    (Input: 'my%9Cwork/unit.pas:3:2'; Target: 'my%9Cwork/unit.pas:3:2'; Path: 'my%9Cwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%9Cunit.pas:1:1'; Target: 'C:/work/my%9Cunit.pas:1:1'; Path: 'C:/work/my%9Cunit.pas'; Line: 1; Column: 1),
    (Input: 'my%9Dwork/unit.pas:3:2'; Target: 'my%9Dwork/unit.pas:3:2'; Path: 'my%9Dwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%9Dunit.pas:1:1'; Target: 'C:/work/my%9Dunit.pas:1:1'; Path: 'C:/work/my%9Dunit.pas'; Line: 1; Column: 1),
    (Input: 'my%9Ework/unit.pas:3:2'; Target: 'my%9Ework/unit.pas:3:2'; Path: 'my%9Ework/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%9Eunit.pas:1:1'; Target: 'C:/work/my%9Eunit.pas:1:1'; Path: 'C:/work/my%9Eunit.pas'; Line: 1; Column: 1),
    (Input: 'my%9Fwork/unit.pas:3:2'; Target: 'my%9Fwork/unit.pas:3:2'; Path: 'my%9Fwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%9Funit.pas:1:1'; Target: 'C:/work/my%9Funit.pas:1:1'; Path: 'C:/work/my%9Funit.pas'; Line: 1; Column: 1),
    (Input: 'my%A0work/unit.pas:3:2'; Target: 'my%A0work/unit.pas:3:2'; Path: 'my%A0work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A0unit.pas:1:1'; Target: 'C:/work/my%A0unit.pas:1:1'; Path: 'C:/work/my%A0unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A1work/unit.pas:3:2'; Target: 'my%A1work/unit.pas:3:2'; Path: 'my%A1work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A1unit.pas:1:1'; Target: 'C:/work/my%A1unit.pas:1:1'; Path: 'C:/work/my%A1unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A2work/unit.pas:3:2'; Target: 'my%A2work/unit.pas:3:2'; Path: 'my%A2work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A2unit.pas:1:1'; Target: 'C:/work/my%A2unit.pas:1:1'; Path: 'C:/work/my%A2unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A3work/unit.pas:3:2'; Target: 'my%A3work/unit.pas:3:2'; Path: 'my%A3work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A3unit.pas:1:1'; Target: 'C:/work/my%A3unit.pas:1:1'; Path: 'C:/work/my%A3unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A4work/unit.pas:3:2'; Target: 'my%A4work/unit.pas:3:2'; Path: 'my%A4work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A4unit.pas:1:1'; Target: 'C:/work/my%A4unit.pas:1:1'; Path: 'C:/work/my%A4unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A5work/unit.pas:3:2'; Target: 'my%A5work/unit.pas:3:2'; Path: 'my%A5work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A5unit.pas:1:1'; Target: 'C:/work/my%A5unit.pas:1:1'; Path: 'C:/work/my%A5unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A6work/unit.pas:3:2'; Target: 'my%A6work/unit.pas:3:2'; Path: 'my%A6work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A6unit.pas:1:1'; Target: 'C:/work/my%A6unit.pas:1:1'; Path: 'C:/work/my%A6unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A7work/unit.pas:3:2'; Target: 'my%A7work/unit.pas:3:2'; Path: 'my%A7work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A7unit.pas:1:1'; Target: 'C:/work/my%A7unit.pas:1:1'; Path: 'C:/work/my%A7unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A8work/unit.pas:3:2'; Target: 'my%A8work/unit.pas:3:2'; Path: 'my%A8work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A8unit.pas:1:1'; Target: 'C:/work/my%A8unit.pas:1:1'; Path: 'C:/work/my%A8unit.pas'; Line: 1; Column: 1),
    (Input: 'my%A9work/unit.pas:3:2'; Target: 'my%A9work/unit.pas:3:2'; Path: 'my%A9work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%A9unit.pas:1:1'; Target: 'C:/work/my%A9unit.pas:1:1'; Path: 'C:/work/my%A9unit.pas'; Line: 1; Column: 1),
    (Input: 'my%AAwork/unit.pas:3:2'; Target: 'my%AAwork/unit.pas:3:2'; Path: 'my%AAwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%AAunit.pas:1:1'; Target: 'C:/work/my%AAunit.pas:1:1'; Path: 'C:/work/my%AAunit.pas'; Line: 1; Column: 1),
    (Input: 'my%ABwork/unit.pas:3:2'; Target: 'my%ABwork/unit.pas:3:2'; Path: 'my%ABwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%ABunit.pas:1:1'; Target: 'C:/work/my%ABunit.pas:1:1'; Path: 'C:/work/my%ABunit.pas'; Line: 1; Column: 1),
    (Input: 'my%ACwork/unit.pas:3:2'; Target: 'my%ACwork/unit.pas:3:2'; Path: 'my%ACwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%ACunit.pas:1:1'; Target: 'C:/work/my%ACunit.pas:1:1'; Path: 'C:/work/my%ACunit.pas'; Line: 1; Column: 1),
    (Input: 'my%ADwork/unit.pas:3:2'; Target: 'my%ADwork/unit.pas:3:2'; Path: 'my%ADwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%ADunit.pas:1:1'; Target: 'C:/work/my%ADunit.pas:1:1'; Path: 'C:/work/my%ADunit.pas'; Line: 1; Column: 1),
    (Input: 'my%AEwork/unit.pas:3:2'; Target: 'my%AEwork/unit.pas:3:2'; Path: 'my%AEwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%AEunit.pas:1:1'; Target: 'C:/work/my%AEunit.pas:1:1'; Path: 'C:/work/my%AEunit.pas'; Line: 1; Column: 1),
    (Input: 'my%AFwork/unit.pas:3:2'; Target: 'my%AFwork/unit.pas:3:2'; Path: 'my%AFwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%AFunit.pas:1:1'; Target: 'C:/work/my%AFunit.pas:1:1'; Path: 'C:/work/my%AFunit.pas'; Line: 1; Column: 1),
    (Input: 'my%B0work/unit.pas:3:2'; Target: 'my%B0work/unit.pas:3:2'; Path: 'my%B0work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B0unit.pas:1:1'; Target: 'C:/work/my%B0unit.pas:1:1'; Path: 'C:/work/my%B0unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B1work/unit.pas:3:2'; Target: 'my%B1work/unit.pas:3:2'; Path: 'my%B1work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B1unit.pas:1:1'; Target: 'C:/work/my%B1unit.pas:1:1'; Path: 'C:/work/my%B1unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B2work/unit.pas:3:2'; Target: 'my%B2work/unit.pas:3:2'; Path: 'my%B2work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B2unit.pas:1:1'; Target: 'C:/work/my%B2unit.pas:1:1'; Path: 'C:/work/my%B2unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B3work/unit.pas:3:2'; Target: 'my%B3work/unit.pas:3:2'; Path: 'my%B3work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B3unit.pas:1:1'; Target: 'C:/work/my%B3unit.pas:1:1'; Path: 'C:/work/my%B3unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B4work/unit.pas:3:2'; Target: 'my%B4work/unit.pas:3:2'; Path: 'my%B4work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B4unit.pas:1:1'; Target: 'C:/work/my%B4unit.pas:1:1'; Path: 'C:/work/my%B4unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B5work/unit.pas:3:2'; Target: 'my%B5work/unit.pas:3:2'; Path: 'my%B5work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B5unit.pas:1:1'; Target: 'C:/work/my%B5unit.pas:1:1'; Path: 'C:/work/my%B5unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B6work/unit.pas:3:2'; Target: 'my%B6work/unit.pas:3:2'; Path: 'my%B6work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B6unit.pas:1:1'; Target: 'C:/work/my%B6unit.pas:1:1'; Path: 'C:/work/my%B6unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B7work/unit.pas:3:2'; Target: 'my%B7work/unit.pas:3:2'; Path: 'my%B7work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B7unit.pas:1:1'; Target: 'C:/work/my%B7unit.pas:1:1'; Path: 'C:/work/my%B7unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B8work/unit.pas:3:2'; Target: 'my%B8work/unit.pas:3:2'; Path: 'my%B8work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B8unit.pas:1:1'; Target: 'C:/work/my%B8unit.pas:1:1'; Path: 'C:/work/my%B8unit.pas'; Line: 1; Column: 1),
    (Input: 'my%B9work/unit.pas:3:2'; Target: 'my%B9work/unit.pas:3:2'; Path: 'my%B9work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%B9unit.pas:1:1'; Target: 'C:/work/my%B9unit.pas:1:1'; Path: 'C:/work/my%B9unit.pas'; Line: 1; Column: 1),
    (Input: 'my%BAwork/unit.pas:3:2'; Target: 'my%BAwork/unit.pas:3:2'; Path: 'my%BAwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%BAunit.pas:1:1'; Target: 'C:/work/my%BAunit.pas:1:1'; Path: 'C:/work/my%BAunit.pas'; Line: 1; Column: 1),
    (Input: 'my%BBwork/unit.pas:3:2'; Target: 'my%BBwork/unit.pas:3:2'; Path: 'my%BBwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%BBunit.pas:1:1'; Target: 'C:/work/my%BBunit.pas:1:1'; Path: 'C:/work/my%BBunit.pas'; Line: 1; Column: 1),
    (Input: 'my%BCwork/unit.pas:3:2'; Target: 'my%BCwork/unit.pas:3:2'; Path: 'my%BCwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%BCunit.pas:1:1'; Target: 'C:/work/my%BCunit.pas:1:1'; Path: 'C:/work/my%BCunit.pas'; Line: 1; Column: 1),
    (Input: 'my%BDwork/unit.pas:3:2'; Target: 'my%BDwork/unit.pas:3:2'; Path: 'my%BDwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%BDunit.pas:1:1'; Target: 'C:/work/my%BDunit.pas:1:1'; Path: 'C:/work/my%BDunit.pas'; Line: 1; Column: 1),
    (Input: 'my%BEwork/unit.pas:3:2'; Target: 'my%BEwork/unit.pas:3:2'; Path: 'my%BEwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%BEunit.pas:1:1'; Target: 'C:/work/my%BEunit.pas:1:1'; Path: 'C:/work/my%BEunit.pas'; Line: 1; Column: 1),
    (Input: 'my%BFwork/unit.pas:3:2'; Target: 'my%BFwork/unit.pas:3:2'; Path: 'my%BFwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%BFunit.pas:1:1'; Target: 'C:/work/my%BFunit.pas:1:1'; Path: 'C:/work/my%BFunit.pas'; Line: 1; Column: 1),
    (Input: 'my%C0work/unit.pas:3:2'; Target: 'my%C0work/unit.pas:3:2'; Path: 'my%C0work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C0unit.pas:1:1'; Target: 'C:/work/my%C0unit.pas:1:1'; Path: 'C:/work/my%C0unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C1work/unit.pas:3:2'; Target: 'my%C1work/unit.pas:3:2'; Path: 'my%C1work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C1unit.pas:1:1'; Target: 'C:/work/my%C1unit.pas:1:1'; Path: 'C:/work/my%C1unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C2work/unit.pas:3:2'; Target: 'my%C2work/unit.pas:3:2'; Path: 'my%C2work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C2unit.pas:1:1'; Target: 'C:/work/my%C2unit.pas:1:1'; Path: 'C:/work/my%C2unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C3work/unit.pas:3:2'; Target: 'my%C3work/unit.pas:3:2'; Path: 'my%C3work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C3unit.pas:1:1'; Target: 'C:/work/my%C3unit.pas:1:1'; Path: 'C:/work/my%C3unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C4work/unit.pas:3:2'; Target: 'my%C4work/unit.pas:3:2'; Path: 'my%C4work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C4unit.pas:1:1'; Target: 'C:/work/my%C4unit.pas:1:1'; Path: 'C:/work/my%C4unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C5work/unit.pas:3:2'; Target: 'my%C5work/unit.pas:3:2'; Path: 'my%C5work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C5unit.pas:1:1'; Target: 'C:/work/my%C5unit.pas:1:1'; Path: 'C:/work/my%C5unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C6work/unit.pas:3:2'; Target: 'my%C6work/unit.pas:3:2'; Path: 'my%C6work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C6unit.pas:1:1'; Target: 'C:/work/my%C6unit.pas:1:1'; Path: 'C:/work/my%C6unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C7work/unit.pas:3:2'; Target: 'my%C7work/unit.pas:3:2'; Path: 'my%C7work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C7unit.pas:1:1'; Target: 'C:/work/my%C7unit.pas:1:1'; Path: 'C:/work/my%C7unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C8work/unit.pas:3:2'; Target: 'my%C8work/unit.pas:3:2'; Path: 'my%C8work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C8unit.pas:1:1'; Target: 'C:/work/my%C8unit.pas:1:1'; Path: 'C:/work/my%C8unit.pas'; Line: 1; Column: 1),
    (Input: 'my%C9work/unit.pas:3:2'; Target: 'my%C9work/unit.pas:3:2'; Path: 'my%C9work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%C9unit.pas:1:1'; Target: 'C:/work/my%C9unit.pas:1:1'; Path: 'C:/work/my%C9unit.pas'; Line: 1; Column: 1),
    (Input: 'my%CAwork/unit.pas:3:2'; Target: 'my%CAwork/unit.pas:3:2'; Path: 'my%CAwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%CAunit.pas:1:1'; Target: 'C:/work/my%CAunit.pas:1:1'; Path: 'C:/work/my%CAunit.pas'; Line: 1; Column: 1),
    (Input: 'my%CBwork/unit.pas:3:2'; Target: 'my%CBwork/unit.pas:3:2'; Path: 'my%CBwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%CBunit.pas:1:1'; Target: 'C:/work/my%CBunit.pas:1:1'; Path: 'C:/work/my%CBunit.pas'; Line: 1; Column: 1),
    (Input: 'my%CCwork/unit.pas:3:2'; Target: 'my%CCwork/unit.pas:3:2'; Path: 'my%CCwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%CCunit.pas:1:1'; Target: 'C:/work/my%CCunit.pas:1:1'; Path: 'C:/work/my%CCunit.pas'; Line: 1; Column: 1),
    (Input: 'my%CDwork/unit.pas:3:2'; Target: 'my%CDwork/unit.pas:3:2'; Path: 'my%CDwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%CDunit.pas:1:1'; Target: 'C:/work/my%CDunit.pas:1:1'; Path: 'C:/work/my%CDunit.pas'; Line: 1; Column: 1),
    (Input: 'my%CEwork/unit.pas:3:2'; Target: 'my%CEwork/unit.pas:3:2'; Path: 'my%CEwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%CEunit.pas:1:1'; Target: 'C:/work/my%CEunit.pas:1:1'; Path: 'C:/work/my%CEunit.pas'; Line: 1; Column: 1),
    (Input: 'my%CFwork/unit.pas:3:2'; Target: 'my%CFwork/unit.pas:3:2'; Path: 'my%CFwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%CFunit.pas:1:1'; Target: 'C:/work/my%CFunit.pas:1:1'; Path: 'C:/work/my%CFunit.pas'; Line: 1; Column: 1),
    (Input: 'my%D0work/unit.pas:3:2'; Target: 'my%D0work/unit.pas:3:2'; Path: 'my%D0work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D0unit.pas:1:1'; Target: 'C:/work/my%D0unit.pas:1:1'; Path: 'C:/work/my%D0unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D1work/unit.pas:3:2'; Target: 'my%D1work/unit.pas:3:2'; Path: 'my%D1work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D1unit.pas:1:1'; Target: 'C:/work/my%D1unit.pas:1:1'; Path: 'C:/work/my%D1unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D2work/unit.pas:3:2'; Target: 'my%D2work/unit.pas:3:2'; Path: 'my%D2work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D2unit.pas:1:1'; Target: 'C:/work/my%D2unit.pas:1:1'; Path: 'C:/work/my%D2unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D3work/unit.pas:3:2'; Target: 'my%D3work/unit.pas:3:2'; Path: 'my%D3work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D3unit.pas:1:1'; Target: 'C:/work/my%D3unit.pas:1:1'; Path: 'C:/work/my%D3unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D4work/unit.pas:3:2'; Target: 'my%D4work/unit.pas:3:2'; Path: 'my%D4work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D4unit.pas:1:1'; Target: 'C:/work/my%D4unit.pas:1:1'; Path: 'C:/work/my%D4unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D5work/unit.pas:3:2'; Target: 'my%D5work/unit.pas:3:2'; Path: 'my%D5work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D5unit.pas:1:1'; Target: 'C:/work/my%D5unit.pas:1:1'; Path: 'C:/work/my%D5unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D6work/unit.pas:3:2'; Target: 'my%D6work/unit.pas:3:2'; Path: 'my%D6work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D6unit.pas:1:1'; Target: 'C:/work/my%D6unit.pas:1:1'; Path: 'C:/work/my%D6unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D7work/unit.pas:3:2'; Target: 'my%D7work/unit.pas:3:2'; Path: 'my%D7work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D7unit.pas:1:1'; Target: 'C:/work/my%D7unit.pas:1:1'; Path: 'C:/work/my%D7unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D8work/unit.pas:3:2'; Target: 'my%D8work/unit.pas:3:2'; Path: 'my%D8work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D8unit.pas:1:1'; Target: 'C:/work/my%D8unit.pas:1:1'; Path: 'C:/work/my%D8unit.pas'; Line: 1; Column: 1),
    (Input: 'my%D9work/unit.pas:3:2'; Target: 'my%D9work/unit.pas:3:2'; Path: 'my%D9work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%D9unit.pas:1:1'; Target: 'C:/work/my%D9unit.pas:1:1'; Path: 'C:/work/my%D9unit.pas'; Line: 1; Column: 1),
    (Input: 'my%DAwork/unit.pas:3:2'; Target: 'my%DAwork/unit.pas:3:2'; Path: 'my%DAwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%DAunit.pas:1:1'; Target: 'C:/work/my%DAunit.pas:1:1'; Path: 'C:/work/my%DAunit.pas'; Line: 1; Column: 1),
    (Input: 'my%DBwork/unit.pas:3:2'; Target: 'my%DBwork/unit.pas:3:2'; Path: 'my%DBwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%DBunit.pas:1:1'; Target: 'C:/work/my%DBunit.pas:1:1'; Path: 'C:/work/my%DBunit.pas'; Line: 1; Column: 1),
    (Input: 'my%DCwork/unit.pas:3:2'; Target: 'my%DCwork/unit.pas:3:2'; Path: 'my%DCwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%DCunit.pas:1:1'; Target: 'C:/work/my%DCunit.pas:1:1'; Path: 'C:/work/my%DCunit.pas'; Line: 1; Column: 1),
    (Input: 'my%DDwork/unit.pas:3:2'; Target: 'my%DDwork/unit.pas:3:2'; Path: 'my%DDwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%DDunit.pas:1:1'; Target: 'C:/work/my%DDunit.pas:1:1'; Path: 'C:/work/my%DDunit.pas'; Line: 1; Column: 1),
    (Input: 'my%DEwork/unit.pas:3:2'; Target: 'my%DEwork/unit.pas:3:2'; Path: 'my%DEwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%DEunit.pas:1:1'; Target: 'C:/work/my%DEunit.pas:1:1'; Path: 'C:/work/my%DEunit.pas'; Line: 1; Column: 1),
    (Input: 'my%DFwork/unit.pas:3:2'; Target: 'my%DFwork/unit.pas:3:2'; Path: 'my%DFwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%DFunit.pas:1:1'; Target: 'C:/work/my%DFunit.pas:1:1'; Path: 'C:/work/my%DFunit.pas'; Line: 1; Column: 1),
    (Input: 'my%E0work/unit.pas:3:2'; Target: 'my%E0work/unit.pas:3:2'; Path: 'my%E0work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E0unit.pas:1:1'; Target: 'C:/work/my%E0unit.pas:1:1'; Path: 'C:/work/my%E0unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E1work/unit.pas:3:2'; Target: 'my%E1work/unit.pas:3:2'; Path: 'my%E1work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E1unit.pas:1:1'; Target: 'C:/work/my%E1unit.pas:1:1'; Path: 'C:/work/my%E1unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E2work/unit.pas:3:2'; Target: 'my%E2work/unit.pas:3:2'; Path: 'my%E2work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E2unit.pas:1:1'; Target: 'C:/work/my%E2unit.pas:1:1'; Path: 'C:/work/my%E2unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E3work/unit.pas:3:2'; Target: 'my%E3work/unit.pas:3:2'; Path: 'my%E3work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E3unit.pas:1:1'; Target: 'C:/work/my%E3unit.pas:1:1'; Path: 'C:/work/my%E3unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E4work/unit.pas:3:2'; Target: 'my%E4work/unit.pas:3:2'; Path: 'my%E4work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E4unit.pas:1:1'; Target: 'C:/work/my%E4unit.pas:1:1'; Path: 'C:/work/my%E4unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E5work/unit.pas:3:2'; Target: 'my%E5work/unit.pas:3:2'; Path: 'my%E5work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E5unit.pas:1:1'; Target: 'C:/work/my%E5unit.pas:1:1'; Path: 'C:/work/my%E5unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E6work/unit.pas:3:2'; Target: 'my%E6work/unit.pas:3:2'; Path: 'my%E6work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E6unit.pas:1:1'; Target: 'C:/work/my%E6unit.pas:1:1'; Path: 'C:/work/my%E6unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E7work/unit.pas:3:2'; Target: 'my%E7work/unit.pas:3:2'; Path: 'my%E7work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E7unit.pas:1:1'; Target: 'C:/work/my%E7unit.pas:1:1'; Path: 'C:/work/my%E7unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E8work/unit.pas:3:2'; Target: 'my%E8work/unit.pas:3:2'; Path: 'my%E8work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E8unit.pas:1:1'; Target: 'C:/work/my%E8unit.pas:1:1'; Path: 'C:/work/my%E8unit.pas'; Line: 1; Column: 1),
    (Input: 'my%E9work/unit.pas:3:2'; Target: 'my%E9work/unit.pas:3:2'; Path: 'my%E9work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%E9unit.pas:1:1'; Target: 'C:/work/my%E9unit.pas:1:1'; Path: 'C:/work/my%E9unit.pas'; Line: 1; Column: 1),
    (Input: 'my%EAwork/unit.pas:3:2'; Target: 'my%EAwork/unit.pas:3:2'; Path: 'my%EAwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%EAunit.pas:1:1'; Target: 'C:/work/my%EAunit.pas:1:1'; Path: 'C:/work/my%EAunit.pas'; Line: 1; Column: 1),
    (Input: 'my%EBwork/unit.pas:3:2'; Target: 'my%EBwork/unit.pas:3:2'; Path: 'my%EBwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%EBunit.pas:1:1'; Target: 'C:/work/my%EBunit.pas:1:1'; Path: 'C:/work/my%EBunit.pas'; Line: 1; Column: 1),
    (Input: 'my%ECwork/unit.pas:3:2'; Target: 'my%ECwork/unit.pas:3:2'; Path: 'my%ECwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%ECunit.pas:1:1'; Target: 'C:/work/my%ECunit.pas:1:1'; Path: 'C:/work/my%ECunit.pas'; Line: 1; Column: 1),
    (Input: 'my%EDwork/unit.pas:3:2'; Target: 'my%EDwork/unit.pas:3:2'; Path: 'my%EDwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%EDunit.pas:1:1'; Target: 'C:/work/my%EDunit.pas:1:1'; Path: 'C:/work/my%EDunit.pas'; Line: 1; Column: 1),
    (Input: 'my%EEwork/unit.pas:3:2'; Target: 'my%EEwork/unit.pas:3:2'; Path: 'my%EEwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%EEunit.pas:1:1'; Target: 'C:/work/my%EEunit.pas:1:1'; Path: 'C:/work/my%EEunit.pas'; Line: 1; Column: 1),
    (Input: 'my%EFwork/unit.pas:3:2'; Target: 'my%EFwork/unit.pas:3:2'; Path: 'my%EFwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%EFunit.pas:1:1'; Target: 'C:/work/my%EFunit.pas:1:1'; Path: 'C:/work/my%EFunit.pas'; Line: 1; Column: 1),
    (Input: 'my%F0work/unit.pas:3:2'; Target: 'my%F0work/unit.pas:3:2'; Path: 'my%F0work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F0unit.pas:1:1'; Target: 'C:/work/my%F0unit.pas:1:1'; Path: 'C:/work/my%F0unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F1work/unit.pas:3:2'; Target: 'my%F1work/unit.pas:3:2'; Path: 'my%F1work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F1unit.pas:1:1'; Target: 'C:/work/my%F1unit.pas:1:1'; Path: 'C:/work/my%F1unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F2work/unit.pas:3:2'; Target: 'my%F2work/unit.pas:3:2'; Path: 'my%F2work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F2unit.pas:1:1'; Target: 'C:/work/my%F2unit.pas:1:1'; Path: 'C:/work/my%F2unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F3work/unit.pas:3:2'; Target: 'my%F3work/unit.pas:3:2'; Path: 'my%F3work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F3unit.pas:1:1'; Target: 'C:/work/my%F3unit.pas:1:1'; Path: 'C:/work/my%F3unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F4work/unit.pas:3:2'; Target: 'my%F4work/unit.pas:3:2'; Path: 'my%F4work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F4unit.pas:1:1'; Target: 'C:/work/my%F4unit.pas:1:1'; Path: 'C:/work/my%F4unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F5work/unit.pas:3:2'; Target: 'my%F5work/unit.pas:3:2'; Path: 'my%F5work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F5unit.pas:1:1'; Target: 'C:/work/my%F5unit.pas:1:1'; Path: 'C:/work/my%F5unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F6work/unit.pas:3:2'; Target: 'my%F6work/unit.pas:3:2'; Path: 'my%F6work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F6unit.pas:1:1'; Target: 'C:/work/my%F6unit.pas:1:1'; Path: 'C:/work/my%F6unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F7work/unit.pas:3:2'; Target: 'my%F7work/unit.pas:3:2'; Path: 'my%F7work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F7unit.pas:1:1'; Target: 'C:/work/my%F7unit.pas:1:1'; Path: 'C:/work/my%F7unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F8work/unit.pas:3:2'; Target: 'my%F8work/unit.pas:3:2'; Path: 'my%F8work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F8unit.pas:1:1'; Target: 'C:/work/my%F8unit.pas:1:1'; Path: 'C:/work/my%F8unit.pas'; Line: 1; Column: 1),
    (Input: 'my%F9work/unit.pas:3:2'; Target: 'my%F9work/unit.pas:3:2'; Path: 'my%F9work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%F9unit.pas:1:1'; Target: 'C:/work/my%F9unit.pas:1:1'; Path: 'C:/work/my%F9unit.pas'; Line: 1; Column: 1),
    (Input: 'my%FAwork/unit.pas:3:2'; Target: 'my%FAwork/unit.pas:3:2'; Path: 'my%FAwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%FAunit.pas:1:1'; Target: 'C:/work/my%FAunit.pas:1:1'; Path: 'C:/work/my%FAunit.pas'; Line: 1; Column: 1),
    (Input: 'my%FBwork/unit.pas:3:2'; Target: 'my%FBwork/unit.pas:3:2'; Path: 'my%FBwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%FBunit.pas:1:1'; Target: 'C:/work/my%FBunit.pas:1:1'; Path: 'C:/work/my%FBunit.pas'; Line: 1; Column: 1),
    (Input: 'my%FCwork/unit.pas:3:2'; Target: 'my%FCwork/unit.pas:3:2'; Path: 'my%FCwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%FCunit.pas:1:1'; Target: 'C:/work/my%FCunit.pas:1:1'; Path: 'C:/work/my%FCunit.pas'; Line: 1; Column: 1),
    (Input: 'my%FDwork/unit.pas:3:2'; Target: 'my%FDwork/unit.pas:3:2'; Path: 'my%FDwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%FDunit.pas:1:1'; Target: 'C:/work/my%FDunit.pas:1:1'; Path: 'C:/work/my%FDunit.pas'; Line: 1; Column: 1),
    (Input: 'my%FEwork/unit.pas:3:2'; Target: 'my%FEwork/unit.pas:3:2'; Path: 'my%FEwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%FEunit.pas:1:1'; Target: 'C:/work/my%FEunit.pas:1:1'; Path: 'C:/work/my%FEunit.pas'; Line: 1; Column: 1),
    (Input: 'my%FFwork/unit.pas:3:2'; Target: 'my%FFwork/unit.pas:3:2'; Path: 'my%FFwork/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%FFunit.pas:1:1'; Target: 'C:/work/my%FFunit.pas:1:1'; Path: 'C:/work/my%FFunit.pas'; Line: 1; Column: 1),
    (Input: 'my%40work/unit.pas:3:2'; Target: 'my%40work/unit.pas:3:2'; Path: 'my%40work/unit.pas'; Line: 3; Column: 2),
    (Input: 'file://C:/work/my%40unit.pas:1:1'; Target: 'C:/work/my%40unit.pas:1:1'; Path: 'C:/work/my%40unit.pas'; Line: 1; Column: 1)
  );

procedure TTerminalLinkTests.EveryPercentEscapeStaysVerbatim;
var
  Index: Integer;
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  for Index := Low(VerbatimCases) to High(VerbatimCases) do
  begin
    AssertTrue(VerbatimCases[Index].Input,
      TryResolveTerminalLinkOpen(VerbatimCases[Index].Input, Target, Kind));
    AssertEquals(VerbatimCases[Index].Input, VerbatimCases[Index].Target,
      Target);
    AssertEquals(VerbatimCases[Index].Input, Ord(tlkFile), Ord(Kind));
  end;
end;

procedure TTerminalLinkTests.EveryLocatedPercentEscapeStaysVerbatim;
var
  Index: Integer;
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  for Index := Low(LocatedVerbatimCases) to High(LocatedVerbatimCases) do
  begin
    AssertTrue(LocatedVerbatimCases[Index].Input,
      TryResolveTerminalLinkOpen(LocatedVerbatimCases[Index].Input, Target, Kind));
    AssertEquals(LocatedVerbatimCases[Index].Input,
      LocatedVerbatimCases[Index].Target, Target);
    AssertEquals(LocatedVerbatimCases[Index].Input, Ord(tlkFile), Ord(Kind));
    AssertTrue(LocatedVerbatimCases[Index].Input,
      TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
    AssertEquals(LocatedVerbatimCases[Index].Input,
      LocatedVerbatimCases[Index].Path, SplitPath);
    AssertEquals(LocatedVerbatimCases[Index].Input,
      LocatedVerbatimCases[Index].Line, SplitLine);
    AssertEquals(LocatedVerbatimCases[Index].Input,
      LocatedVerbatimCases[Index].Column, SplitColumn);
  end;
end;

initialization
  RegisterTest(TTerminalLinkTests);

end.
